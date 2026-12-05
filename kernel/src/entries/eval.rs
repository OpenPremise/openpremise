//! The `eval` subcommand: `assure-kernel eval --served true|false --rules R --facts F --out A`, with each vocabulary
//! file handed in as `--kinds SHA256=PATH` (opened to served claims) or `--migration-kinds SHA256=PATH` (marked
//! migration-only), and each words file the rule set needs as `--words SHA256=PATH`, the flag given once for each file
//! (none or more), handed on in the order given. It reads the flags and the files, calls `eval::document::run` once with their bytes and values,
//! writes what comes back to A (by A.tmp, renamed over A), and on a stop prints its one line and exits 2 with nothing
//! written. It takes the facts document as a file and calls no maker and no driver. It decides nothing.
//!
//! THE INPUT BOUND, FAIL-CLOSED. Every file the word reads is held to a bound before a byte of it is read, and is read
//! with that bound: the facts document to `FACTS_BOUND`, 16777216 bytes (16 MiB, sixteen times the served intake's
//! bound for a facts file; the synthetic route benchmark's 46,000 facts), and the rule set, each vocabulary file and
//! each words file to `FILE_BOUND`, 67108864 bytes each (the largest rule set the tree holds is near 4.2 MB). A file
//! longer than its bound, by its length asked first or by a read that finds a byte past the bound (a file that grew
//! after its length was asked), stops the word with one line, `eval: <facts|rules|kinds|words>: over its bound of N
//! bytes`, exit 2, and nothing written; a file is never truncated and never read in part. `--facts-bound BYTES`, given
//! at most once, a whole number from 1 written with no sign and no leading zero, sets the facts document's bound for
//! the one run instead (a large local benchmark); the other bounds are fixed.

use crate::eval::document;
use crate::eval::kinds::Entry;
use crate::k1::Fail;
use std::ffi::OsString;
use std::path::{Path, PathBuf};

const USAGE: &str = "eval: usage: assure-kernel eval --served true|false --rules R --facts F --out A [--kinds SHA256=PATH]... [--migration-kinds SHA256=PATH]... [--words SHA256=PATH]... [--facts-bound BYTES]";
/// The facts document's bound, in bytes, where `--facts-bound` sets none: 16 MiB.
pub const FACTS_BOUND: u64 = 16_777_216;
/// The bound of each other file the word reads (the rule set, each vocabulary file, each words file), in bytes: 64 MiB.
pub const FILE_BOUND: u64 = 67_108_864;
const RULES_UNREADABLE: &str = "eval: input: the rule set cannot be read";
const FACTS_UNREADABLE: &str = "eval: input: the facts document cannot be read";
const KINDS_UNREADABLE: &str = "eval: input: a vocabulary file cannot be read";
const WORDS_UNREADABLE: &str = "eval: input: the words file cannot be read";
const OUT_UNWRITABLE: &str = "eval: out: cannot be written";

fn fail(line: &str) -> Fail {
    Fail(line.to_string())
}

/// The stop of a file over its bound, named by its flag's word.
fn over(word: &str, bound: u64) -> Fail {
    Fail(format!("eval: {word}: over its bound of {bound} bytes"))
}

/// `--facts-bound`'s value: a whole number from 1, digits only, no leading zero, within u64; else none.
fn bound_value(v: &OsString) -> Option<u64> {
    let s = v.to_str()?;
    if s.is_empty() || !s.bytes().all(|b| b.is_ascii_digit()) || s.starts_with('0') {
        return None;
    }
    s.parse::<u64>().ok()
}

/// A file's length held to its bound before it is read: over it, the stop; a length that cannot be asked is left to
/// the read, which says the file cannot be read.
fn held(path: &Path, word: &str, bound: u64) -> Result<(), Fail> {
    match std::fs::metadata(path) {
        Ok(m) if m.len() > bound => Err(over(word, bound)),
        _ => Ok(()),
    }
}

/// A file read with its bound: at most one byte past it is taken, and a read past it is the stop, so a file that grew
/// after its length was held is never read whole.
fn read_held(path: &Path, word: &str, bound: u64, unreadable: &str) -> Result<Vec<u8>, Fail> {
    let bytes = crate::facts_lines::read_bounded(path, bound).map_err(|_| fail(unreadable))?;
    if bytes.len() as u64 > bound {
        return Err(over(word, bound));
    }
    Ok(bytes)
}

/// `SHA256=PATH`: the digest, then the path.
fn handed(v: OsString) -> Result<(String, PathBuf), Fail> {
    let s = v.into_string().map_err(|_| fail(USAGE))?;
    match s.split_once('=') {
        Some((d, p)) if !p.is_empty() => Ok((d.to_string(), PathBuf::from(p))),
        _ => Err(fail(USAGE)),
    }
}

pub fn run(mut it: std::vec::IntoIter<OsString>) -> Result<(), Fail> {
    let mut served: Option<bool> = None;
    let mut rules: Option<PathBuf> = None;
    let mut facts: Option<PathBuf> = None;
    let mut out: Option<PathBuf> = None;
    let mut kinds: Vec<(String, PathBuf, bool)> = Vec::new();
    let mut words: Vec<(String, PathBuf)> = Vec::new();
    let mut facts_bound: Option<u64> = None;
    while let Some(flag) = it.next() {
        let value = it.next().ok_or_else(|| fail(USAGE))?;
        match flag.to_str() {
            Some("--served") if served.is_none() => {
                served = Some(match value.to_str() {
                    Some("true") => true,
                    Some("false") => false,
                    _ => return Err(fail(USAGE)),
                })
            }
            Some("--rules") if rules.is_none() => rules = Some(PathBuf::from(value)),
            Some("--facts") if facts.is_none() => facts = Some(PathBuf::from(value)),
            Some("--out") if out.is_none() => out = Some(PathBuf::from(value)),
            Some("--kinds") => {
                let (d, p) = handed(value)?;
                kinds.push((d, p, true))
            }
            Some("--migration-kinds") => {
                let (d, p) = handed(value)?;
                kinds.push((d, p, false))
            }
            Some("--words") => words.push(handed(value)?),
            Some("--facts-bound") if facts_bound.is_none() => facts_bound = Some(bound_value(&value).ok_or_else(|| fail(USAGE))?),
            _ => return Err(fail(USAGE)),
        }
    }
    let (served, rules, facts, out) = match (served, rules, facts, out) {
        (Some(s), Some(r), Some(f), Some(o)) => (s, r, f, o),
        _ => return Err(fail(USAGE)),
    };
    let facts_bound = facts_bound.unwrap_or(FACTS_BOUND);
    // every file's length to its bound, in the order they are read, before any is read
    held(&rules, "rules", FILE_BOUND)?;
    held(&facts, "facts", facts_bound)?;
    for (_, path, _) in &kinds {
        held(path, "kinds", FILE_BOUND)?;
    }
    for (_, path) in &words {
        held(path, "words", FILE_BOUND)?;
    }
    let rules_bytes = read_held(&rules, "rules", FILE_BOUND, RULES_UNREADABLE)?;
    let facts_bytes = read_held(&facts, "facts", facts_bound, FACTS_UNREADABLE)?;
    let mut list: Vec<Entry> = Vec::new();
    for (sha256, path, open_to_served) in kinds {
        let bytes = read_held(&path, "kinds", FILE_BOUND, KINDS_UNREADABLE)?;
        list.push(Entry { bytes, sha256, open_to_served });
    }
    let mut files: Vec<Entry> = Vec::new();
    for (sha256, path) in words {
        let bytes = read_held(&path, "words", FILE_BOUND, WORDS_UNREADABLE)?;
        files.push(Entry { bytes, sha256, open_to_served: served });
    }
    let doc = document::run(&list, &files, served, &rules_bytes, &facts_bytes).map_err(|line| Fail(line))?;
    let mut tmp = out.as_os_str().to_os_string();
    tmp.push(".tmp");
    let tmp = PathBuf::from(tmp);
    if std::fs::write(&tmp, doc).and_then(|_| std::fs::rename(&tmp, &out)).is_err() {
        let _ = std::fs::remove_file(&tmp);
        return Err(fail(OUT_UNWRITABLE));
    }
    Ok(())
}

#[cfg(test)]
mod bound_tests {
    //! The input bound: a file over its bound stops the word with its one line and nothing written, the bound read by
    //! its length first and again by the read; `--facts-bound` sets the facts document's bound for one run; a value off
    //! its form, or the flag twice, is the usage line. The run under any bound it meets is the run with none.
    use super::*;
    use crate::sha256;

    const RULES: &[u8] = include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/cases/eval-gap/RULES.json"));
    const FACTS: &[u8] = include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/cases/eval-gap/FACTS.json"));
    const TRUNK_KINDS: &[u8] = include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/cases/eval-gap/TRUNK-KINDS.json"));
    const CASE_KINDS: &[u8] = include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/cases/eval-gap/CASE-KINDS.json"));
    const SYN_KINDS: &[u8] = include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/vocab/SYN-KINDS.json"));

    /// A scratch folder of this test, empty, with the eval-gap case's files laid in it.
    fn laid(name: &str) -> PathBuf {
        let dir = std::env::temp_dir().join(format!("assure-kernel-eval-bound-{}-{name}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).unwrap();
        for (n, b) in [("RULES.json", RULES), ("FACTS.json", FACTS), ("TRUNK.json", TRUNK_KINDS), ("CASE.json", CASE_KINDS), ("SYN.json", SYN_KINDS)] {
            std::fs::write(dir.join(n), b).unwrap();
        }
        dir
    }

    /// The word's arguments over the laid folder, the rule set and facts document named, then `extra`.
    fn args(dir: &Path, rules: &str, facts: &str, extra: &[&str]) -> Vec<OsString> {
        let mut a: Vec<String> = vec!["--served".into(), "false".into()];
        a.extend(["--rules".into(), dir.join(rules).display().to_string()]);
        a.extend(["--facts".into(), dir.join(facts).display().to_string()]);
        a.extend(["--out".into(), dir.join("out.json").display().to_string()]);
        for n in ["SYN.json", "TRUNK.json", "CASE.json"] {
            let p = dir.join(n);
            a.extend(["--kinds".into(), format!("{}={}", sha256::hex(&std::fs::read(&p).unwrap()), p.display())]);
        }
        a.extend(extra.iter().map(|s| s.to_string()));
        a.into_iter().map(OsString::from).collect()
    }

    fn ran(r: Result<(), Fail>) {
        if let Err(Fail(line)) = r {
            panic!("the word stopped where a run was expected: {line}");
        }
    }

    fn stop(r: Result<(), Fail>) -> String {
        match r {
            Err(Fail(line)) => line,
            Ok(()) => panic!("the word ran where a stop was expected"),
        }
    }

    #[test]
    fn a_facts_document_over_its_bound_is_refused_whole_and_nothing_is_written() {
        let dir = laid("facts-over");
        ran(run(args(&dir, "RULES.json", "FACTS.json", &[]).into_iter()));
        let whole = std::fs::read(dir.join("out.json")).unwrap();
        std::fs::remove_file(dir.join("out.json")).unwrap();
        let n = FACTS.len() as u64;
        // one byte under the document's length: refused by its length, before it is read
        let under = (n - 1).to_string();
        assert_eq!(
            stop(run(args(&dir, "RULES.json", "FACTS.json", &["--facts-bound", &under]).into_iter())),
            format!("eval: facts: over its bound of {} bytes", n - 1)
        );
        assert!(!dir.join("out.json").exists() && !dir.join("out.json.tmp").exists());
        // exactly its length: the run, byte for byte the run with the default bound
        let exact = n.to_string();
        ran(run(args(&dir, "RULES.json", "FACTS.json", &["--facts-bound", &exact]).into_iter()));
        assert_eq!(std::fs::read(dir.join("out.json")).unwrap(), whole);
        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn the_default_bounds_are_sixteen_and_sixty_four_mebibytes_and_a_file_past_one_is_refused_unread() {
        assert_eq!((FACTS_BOUND, FILE_BOUND), (16 * 1024 * 1024, 64 * 1024 * 1024));
        let dir = laid("default-over");
        // a sparse file one byte past each bound: its length is asked first, so no byte of it is read
        let big = std::fs::File::create(dir.join("BIG-FACTS.json")).unwrap();
        big.set_len(FACTS_BOUND + 1).unwrap();
        assert_eq!(
            stop(run(args(&dir, "RULES.json", "BIG-FACTS.json", &[]).into_iter())),
            "eval: facts: over its bound of 16777216 bytes"
        );
        let big = std::fs::File::create(dir.join("BIG-RULES.json")).unwrap();
        big.set_len(FILE_BOUND + 1).unwrap();
        assert_eq!(
            stop(run(args(&dir, "BIG-RULES.json", "FACTS.json", &[]).into_iter())),
            "eval: rules: over its bound of 67108864 bytes"
        );
        assert!(!dir.join("out.json").exists());
        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn a_read_past_the_bound_is_refused_where_the_length_was_held_under_it() {
        // the read's own bound, as a file that grew after its length was asked meets it
        let dir = laid("grew");
        let p = dir.join("FACTS.json");
        let n = FACTS.len() as u64;
        assert_eq!(read_held(&p, "facts", n, FACTS_UNREADABLE).ok().as_deref(), Some(FACTS));
        assert_eq!(read_held(&p, "facts", n - 1, FACTS_UNREADABLE).err().map(|f| f.0), Some(format!("eval: facts: over its bound of {} bytes", n - 1)));
        assert_eq!(read_held(&dir.join("NONE.json"), "facts", n, FACTS_UNREADABLE).err().map(|f| f.0), Some(FACTS_UNREADABLE.to_string()));
        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn a_facts_bound_off_its_form_or_given_twice_is_the_usage_line() {
        let dir = laid("form");
        for bad in [&["--facts-bound", "0"][..], &["--facts-bound", "012"], &["--facts-bound", "-1"], &["--facts-bound", "+5"],
            &["--facts-bound", "1e6"], &["--facts-bound", ""], &["--facts-bound", "18446744073709551616"],
            &["--facts-bound", "100", "--facts-bound", "100"], &["--facts-bound"]]
        {
            assert_eq!(stop(run(args(&dir, "RULES.json", "FACTS.json", bad).into_iter())), USAGE, "{bad:?}");
        }
        assert!(!dir.join("out.json").exists());
        ran(run(args(&dir, "RULES.json", "FACTS.json", &["--facts-bound", "18446744073709551615"]).into_iter()));
        let _ = std::fs::remove_dir_all(&dir);
    }
}
