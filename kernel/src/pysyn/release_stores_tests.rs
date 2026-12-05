//! The release-store mark's own cases (kernel/cases/release-stores): each case's facts, as the half wrote them for
//! its planted module (FACTS.json), read by the mark with app/main.py the module the answer reads. Each case's
//! return, printed in EXPECTED.txt's form, must be its line there, which was written before the mark was, or the
//! AMENDED line EXPECTED-AMENDED-1.txt lays beside it, written before the releases' list was filled; and each of
//! that file's PLANT lines, a plant written `marked or unread` printed NOT MARKED where it reads none. The
//! builtins module's case prints the reach reading and the half's gaps on the added lines beside it. And the mark's
//! list against its sources. The interpreter's table of library names is handed to the mark by its path, at run
//! time, and held to its pinned sum before it is read.

use std::path::PathBuf;

use super::reach::reach;
use super::release_stores::{BUILTINS, RELEASE_IMPORT_NAMES, library_names, release_store};
use crate::json::{self, Value};

/// The interpreter's table of library names, by its path under the kernel's folder, and its pinned sum.
const LIBRARY_TABLE: [&str; 3] = ["tables", "3.14.8", "interpreter-library-names.json"];
const LIBRARY_TABLE_SHA256: &str = "d71178cdf011c7cedc743dceaa909f1b9d13a706d57f7df5f9f0cd7ddf47fe11";

fn root() -> PathBuf {
    PathBuf::from(std::env::var_os("CARGO_MANIFEST_DIR").expect("CARGO_MANIFEST_DIR is not set; run under cargo"))
}

fn cases() -> PathBuf {
    root().join("cases").join("release-stores")
}

/// The table's bytes, read from its path and held to its pinned sum before any of them is read: a sum that differs
/// fails the test with the two sums printed.
fn library_table() -> Vec<u8> {
    let path = LIBRARY_TABLE.iter().fold(root(), |p, part| p.join(part));
    let bytes = std::fs::read(&path).expect("the interpreter's table of library names");
    let got = crate::sha256::hex(&bytes);
    assert_eq!(got, LIBRARY_TABLE_SHA256, "the table at {} is not the table pinned: sha256 {got}, pinned {}",
               path.display(), LIBRARY_TABLE_SHA256);
    bytes
}

fn one(name: &str, table: &[u8]) -> String {
    let doc = json::parse(&std::fs::read(cases().join(name).join("FACTS.json")).expect("FACTS.json"))
        .expect("a facts document");
    let Value::Arr(facts) = doc else { panic!("a list of facts") };
    let paths = ["app/main.py"];
    let mark = match release_store(&facts, &paths, table) {
        Err(_) => "unread".to_string(),
        Ok(m) if m.is_empty() => "release_store none".to_string(),
        Ok(m) => {
            let all: Vec<String> = m
                .iter()
                .map(|x| format!("{} {}:{} kind={} package={} list={} root={} word={}",
                                 if x.delete { "del" } else { "store" }, x.path, x.line, x.kind.word(), x.package,
                                 x.list.word(), x.root, x.word.word()))
                .collect();
            format!("release_store {}", all.join("; "))
        }
    };
    if !name.starts_with("t-") {
        return format!("{name}: {mark}");
    }
    let r = match reach(&facts, &paths) {
        Err(_) => "reach unread".to_string(),
        Ok(m) if m.is_empty() => "reach none".to_string(),
        Ok(m) => {
            let all: Vec<String> = m
                .iter()
                .map(|x| format!("{} {}:{} kind={} seed={}", if x.delete { "del" } else { "store" }, x.path, x.line,
                                 x.kind.word(), x.seed.word()))
                .collect();
            format!("reach {}", all.join("; "))
        }
    };
    // the added lines, from the case's CHANGES.txt (`+app/main.py:LINE ...`)
    let changes = std::fs::read_to_string(cases().join(name).join("CHANGES.txt")).expect("CHANGES.txt");
    let added: Vec<i64> = changes
        .lines()
        .filter_map(|l| l.strip_prefix("+app/main.py:"))
        .filter_map(|l| l.split(' ').next().and_then(|n| n.parse().ok()))
        .collect();
    let mut gaps: Vec<(i64, String)> = Vec::new();
    for f in &facts {
        if f.get("kind").and_then(Value::as_str) != Some("syn.gap") {
            continue;
        }
        let Some(v) = f.get("values") else { continue };
        if v.get("path").and_then(Value::as_str) != Some("app/main.py") {
            continue;
        }
        let line = match v.get("line") {
            Some(Value::Int(x)) => x.parse().unwrap_or(0),
            _ => 0,
        };
        if !added.contains(&line) {
            continue;
        }
        let c = v.get("construct").and_then(Value::as_str).unwrap_or("").to_string();
        if !gaps.contains(&(line, c.clone())) {
            gaps.push((line, c));
        }
    }
    gaps.sort();
    let g: Vec<String> = gaps.iter().map(|(l, c)| format!("{c} app/main.py:{l}")).collect();
    format!("{name}: {mark} | {r} | gaps {}", g.join("; "))
}

#[test]
fn every_release_store_case_reads_as_written() {
    let table = library_table();
    let expected = std::fs::read_to_string(cases().join("EXPECTED.txt")).expect("EXPECTED.txt");
    let amended = std::fs::read_to_string(cases().join("EXPECTED-AMENDED-1.txt")).expect("EXPECTED-AMENDED-1.txt");
    // the amendment: each FIRST line beside the AMENDED line that takes its place, and the plants' lines
    let mut moved: Vec<(&str, &str, bool)> = Vec::new();
    let mut plants: Vec<&str> = Vec::new();
    let mut known: Vec<&str> = Vec::new();
    let mut first: Option<&str> = None;
    for line in amended.lines() {
        if let Some(f) = line.strip_prefix("FIRST ") {
            assert!(first.is_none(), "a FIRST line with no AMENDED line beside it");
            first = Some(f);
        } else if let Some(a) = line.strip_prefix("AMENDED ") {
            let f = first.take().expect("an AMENDED line with no FIRST line before it");
            let case = |l: &str| l.split_once(": ").map(|x| x.0.to_string());
            assert_eq!(case(f), case(a), "FIRST and AMENDED name one case");
            moved.push((f, a, false));
        } else if let Some(p) = line.strip_prefix("PLANT ") {
            plants.push(p);
        } else if let Some(k) = line.strip_prefix("KNOWN NOT MARKED ") {
            known.push(k.split_once(": ").expect("a KNOWN NOT MARKED line names its plant").0);
        }
    }
    assert!(first.is_none(), "a FIRST line with no AMENDED line beside it");
    let mut lines: Vec<&str> = Vec::new();
    for line in expected.lines() {
        match moved.iter_mut().find(|m| m.0 == line) {
            Some(m) => {
                m.2 = true;
                lines.push(m.1);
            }
            None => lines.push(line),
        }
    }
    assert!(moved.iter().all(|m| m.2), "every FIRST line is EXPECTED.txt's line, byte for byte");
    lines.extend(plants.iter());
    let mut wrong = Vec::new();
    let mut not_marked = Vec::new();
    let mut n = 0;
    for line in lines {
        let Some((name, want)) = line.split_once(": ") else { continue };
        if name.contains(' ') || !cases().join(name).is_dir() {
            continue;
        }
        n += 1;
        let got = one(name, &table);
        println!("{got}");
        if want == "marked or unread" {
            // a plant: marked (a store returned) or unread; a plant that reads none is printed, not mended here
            if got == format!("{name}: release_store none") {
                not_marked.push(name);
            } else if !got.starts_with(&format!("{name}: release_store store ")) && got != format!("{name}: unread") {
                wrong.push(format!("expected {line}\n     got {got}"));
            }
        } else if got != line {
            wrong.push(format!("expected {line}\n     got {got}"));
        }
    }
    for name in &not_marked {
        println!("NOT MARKED {name}: release_store none (written marked or unread)");
    }
    assert_eq!(n, 41, "every case is read");
    assert!(wrong.is_empty(), "{}", wrong.join("\n"));
    // the plants that read none at this head, by name, sorted: a fourth, or a mend of one, is a reviewed change here
    not_marked.sort_unstable();
    known.sort_unstable();
    println!("NOT MARKED, asserted: {not_marked:?}");
    assert_eq!(not_marked, ["h1-from", "h1-import", "h2-param"], "the plants not marked at this head");
    assert_eq!(known, not_marked, "EXPECTED-AMENDED-1.txt's KNOWN NOT MARKED lines are the plants not marked");
}

/// The interpreter's list is the handed table's names, word for word, and `builtins` is on it; the releases' list
/// is `fastapi` and `starlette`, each with its wheel by name and sum and that wheel's RECORD.
#[test]
fn release_store_lists_are_their_sources() {
    let bytes = library_table();
    let table = json::parse(&bytes).expect("the table");
    let Some(Value::Arr(names)) = table.get("names") else { panic!("the table's names") };
    let names: Vec<String> = names.iter().map(|n| n.as_str().expect("a name").to_string()).collect();
    assert_eq!(library_names(&bytes).expect("the handed table"), names);
    assert_eq!(BUILTINS, "builtins");
    let names: Vec<&str> = RELEASE_IMPORT_NAMES.iter().map(|e| e.0).collect();
    assert_eq!(names, ["fastapi", "starlette"]);
    for (name, wheel, member) in RELEASE_IMPORT_NAMES {
        let (file, sum) = wheel.split_once(" sha256 ").expect("a wheel by name and sum");
        assert!(file.starts_with(&format!("{name}-")) && file.ends_with("-py3-none-any.whl"), "{file}");
        assert!(sum.len() == 64 && sum.bytes().all(|b| b.is_ascii_hexdigit()), "{sum}");
        let dist = file.split('-').take(2).collect::<Vec<_>>().join("-");
        assert_eq!(member, format!("{dist}.dist-info/RECORD"));
    }
}

/// Bytes handed as the table that are not a table of names stop the mark: it returns unread, never a list.
#[test]
fn release_store_stops_on_a_table_that_does_not_read() {
    assert!(library_names(b"{}").is_err());
    assert!(release_store(&[], &["app/main.py"], b"not a table").is_err());
}
