//! The facts word's lines that take each file of their bundle as a flag of its own, read by this file's flag loop:
//! `--profile http-observed`, the observed HTTP profile's, `--profile pg-observed`, the observed PostgreSQL
//! profile's, whose bundle holds a snapshot and a declaration among its files, and `--profile mysql-declared`, the
//! declared MySQL profile's, with the shared filter's word on its submission. Each line is handed what the flag loop
//! read, holds each file to its bound by its length before any is read, reads each file with the same bound (at most
//! one byte past it is taken, and a file past it is refused), reads the vocabulary, the rules, the table and each
//! words file, holds each words file to its sha256, builds the profile's input and calls the trunk's driver (`trunk::facts::run_line`).
//!
//! The flags of every line: `--profile`, each `--vocabulary` with its `--vocabulary-sha256` next after it and,
//! optionally, `--vocabulary-open yes|no`, `--rules`, `--table`, `--served yes|no`, `--out`, `--names-out`, and each
//! words file as `--words` with `--words-sha256` next after it (none or more, in the order handed). Each file of the
//! bundle is a flag of its own and optional: a file not given is handed as not handed, never as empty.
//!
//! `pg-observed`: `--roster P` with `--roster-sha256 H` next after it, the pinned folder's ROSTER.json, REQUIRED, the
//! declared line's pair and form: a line without it is a usage stop before any file is read; P is held to its bound
//! by its length and by the bytes read, as each file is, and its bytes to H before the makers read them (a roster of
//! other bytes is the `roster` stop, one line, no out file written); the makers of the major read the rosters from
//! those bytes alone (po/mod.rs, `rosters`), and the names record records nothing of the roster, as on the declared
//! line. Then `--snapshot`, `--sidecar` (also `--side-file`, the declared line's name for it), `--timing`,
//! `--command-line`, `--declaration`, `--clients-file`, `--access-file`, `--postgresql-conf` and
//! `--postgresql-auto-conf`, each optional and none parsed here; no file of the bundle is required, and the makers say
//! which stand.
//!
//! `mysql-declared`: `--submission` (required) and the shared filter's word on it, handed typed, which the kernel does
//! not run: `--filter-word finds|passes|unread`, `--filter-sha256 H` (64 lowercase hex digits),
//! `--filter-revision N` (the text of its digits) and `--filter-submission-sha256 H` (the sum the filter's word file
//! records for the submission it judged), all four required with the submission: a partial set, or none, is a usage
//! stop. The word is the product's: the entry holds it to its form and to the submission's bytes, refusing a word
//! whose submission sum is not the sha256 of the `--submission` bytes (one line, no out file), and hands it on
//! (`HandedWord`). The filter file's own sum is held to its form only and handed through: the claim shows it as
//! stated, and nothing holds it to a file yet (trunk/step.rs, `HandedWord`).
//!
//! `http-observed`: `--facts-file` (`raw/HTTP-FACTS.json`), `--sidecar` (`raw/COLLECTION-SIDECAR.json`) and
//! `--intake`, the entry's own word on the bundle, whose bytes are handed as given and are no file of the bundle
//! (ho/intake.rs). A file of the bundle nested past the reader's bound is the word's stop, one line, exit 2, and no
//! out file written: the entry stops it before any step (`ho::nesting_refusal`), and no fact is made of it.
//!
//! THE CHECK WORD runs each of these lines whole (kernel/src/check.rs, `loop_line`) by the functions here: the tables
//! of each line's file flags and their bounds, the filter's word held to its form (`filter_word`), and the line's input
//! built from the files read (`http_input`, `pg_input`, `mysql_input`), whose two refusals before any step
//! (`Refusal`) that word words as its own stops. This word's lines are those functions' callers too, so its lines do
//! not move.

use std::ffi::OsString;
use std::path::PathBuf;

use crate::eval::kinds::Entry;
use crate::k1::Fail;
use crate::trunk::driver::Stopped;
use crate::trunk::facts::{self, Outputs, Profile};
use crate::trunk::step::{self, FilterWord, HandedWord, HoInput, Input, MyInput, Optional, PoInput};
use crate::{ho, my, po, setup, sha256};

/// The usage text of the lines of this file, as the facts word's usage line appends it.
pub const USAGE: &str = "assure-kernel facts --profile http-observed [--facts-file F] [--sidecar F] [--intake F] [--declaration F] --vocabulary V --vocabulary-sha256 H [--vocabulary-open yes|no]... --rules R --table T --served yes|no --out A --names-out N [--words W --words-sha256 H]...; assure-kernel facts --profile pg-observed --roster P --roster-sha256 H [--snapshot F] [--sidecar F] [--timing F] [--command-line F] [--declaration F] [--clients-file F] [--access-file F] [--postgresql-conf F] [--postgresql-auto-conf F] and the flags of the line above; assure-kernel facts --profile mysql-declared --submission F [--declaration F] --filter-word finds|passes|unread --filter-sha256 H --filter-revision N --filter-submission-sha256 H and the flags of the line above";

/// The profile words that these lines take, and so the facts word's flag loop does not.
pub fn takes(word: &str) -> bool {
    matches!(Profile::of(word), Some(Profile::HttpObserved | Profile::PgObserved | Profile::MysqlDeclared))
}

/// A file flag of a line: its flag, the word its bound's refusal and its read's refusal name it by, and its bound in
/// bytes.
pub(crate) type FileFlag = (&'static str, &'static str, u64);

/// The observed HTTP line's file flags: the facts file, the side file, the entry's word on the bundle. The facts file
/// and the side file are each held to the served intake's bound for them, 1048576 bytes; the intake word's bound is
/// the line's own.
pub(crate) const HTTP_FILES: [FileFlag; 4] = [
    ("--facts-file", "facts-file", 1_048_576),
    ("--sidecar", "sidecar", 1_048_576),
    ("--intake", "intake", 1_048_576),
    ("--declaration", "declaration", 1_048_576),
];

/// The observed PostgreSQL line's file flags, in the input's order. The side file is `--sidecar`, and `--side-file`,
/// the declared line's flag for the same file, is taken as it.
pub(crate) const PG_FILES: [FileFlag; 9] = [
    ("--snapshot", "snapshot", 4_194_304),
    ("--sidecar", "sidecar", 4_194_304),
    ("--timing", "timing", 1_048_576),
    ("--command-line", "command-line", 1_048_576),
    ("--declaration", "declaration", 1_048_576),
    ("--clients-file", "clients-file", 1_048_576),
    ("--access-file", "access-file", 1_048_576),
    ("--postgresql-conf", "postgresql-conf", 1_048_576),
    ("--postgresql-auto-conf", "postgresql-auto-conf", 1_048_576),
];

/// The observed PostgreSQL line's flags as its flag loop reads them: the bundle's nine files and the roster, held to
/// the declared line's bound for it, 1048576 bytes (trunk/facts.rs, `BOUNDS`). The names record's inputs are the nine
/// alone (`PG_FILES`).
const PG_READ: [FileFlag; 10] = [
    PG_FILES[0],
    PG_FILES[1],
    PG_FILES[2],
    PG_FILES[3],
    PG_FILES[4],
    PG_FILES[5],
    PG_FILES[6],
    PG_FILES[7],
    PG_FILES[8],
    ("--roster", "roster", 1_048_576),
];

/// The observed PostgreSQL line's flag of a text: the roster's sha256, next after `--roster`.
const PG_TEXTS: [&str; 1] = ["--roster-sha256"];

/// The usage reason of the roster's pair, the declared line's own words.
const ROSTER_REASON: &str = "--roster takes --roster-sha256 next after it";

/// The declared MySQL line's one file flag: the submission, `raw/submission.json`.
pub(crate) const MYSQL_FILES: [FileFlag; 2] =
    [("--submission", "submission", 4_194_304), ("--declaration", "declaration", 1_048_576)];

/// What a line's flag loop read.
struct Read {
    files: Vec<(&'static str, PathBuf)>,
    /// The flags of a line that take a text, not a file, each once.
    values: Vec<(&'static str, OsString)>,
    groups: Vec<(PathBuf, String, bool)>,
    words: Vec<(PathBuf, Option<String>)>,
    rules: Option<PathBuf>,
    table: Option<PathBuf>,
    served: Option<bool>,
    out: Option<OsString>,
    names_out: Option<OsString>,
}

/// Where the loop stands: after a `--vocabulary`, after its `--vocabulary-sha256`, after a `--words`, after a
/// `--roster`, or elsewhere.
#[derive(Clone, Copy, PartialEq, Eq)]
enum Place {
    Elsewhere,
    AfterFile,
    AfterDigest,
    AfterWords,
    AfterRoster,
}

fn usage(reason: &str) -> Fail {
    Fail(format!("facts: usage: {reason} ({USAGE})"))
}

/// The flag loop of a line. A flag given twice, a flag without its value, an unknown flag and a group out of its
/// order are each a usage stop; the value of `--served` and of `--vocabulary-open` is `yes` or `no`. `--roster`, on a
/// line that takes it, takes `--roster-sha256` next after it.
fn read_flags(
    specs: &[FileFlag],
    texts: &[&'static str],
    aliases: &[(&str, &'static str)],
    it: Vec<OsString>,
) -> Result<Read, Fail> {
    let group_reason = "each --vocabulary takes one --vocabulary-sha256 and then at most one --vocabulary-open";
    let words_reason = "--words takes --words-sha256 next after it";
    let mut r = Read {
        files: Vec::new(),
        values: Vec::new(),
        groups: Vec::new(),
        words: Vec::new(),
        rules: None,
        table: None,
        served: None,
        out: None,
        names_out: None,
    };
    let mut place = Place::Elsewhere;
    let mut profile_given = false;
    let mut it = it.into_iter();
    while let Some(flag) = it.next() {
        let name = flag.to_str().ok_or_else(|| usage("an unknown flag"))?;
        let name = [
            "--profile",
            "--vocabulary",
            "--vocabulary-sha256",
            "--vocabulary-open",
            "--rules",
            "--table",
            "--served",
            "--out",
            "--names-out",
            "--words",
            "--words-sha256",
        ]
        .into_iter()
        .chain(specs.iter().map(|s| s.0))
        .chain(texts.iter().copied())
        .find(|n| *n == name)
        .or_else(|| aliases.iter().find(|a| a.0 == name).map(|a| a.1))
        .ok_or_else(|| usage("an unknown flag"))?;
        let given = match name {
            "--profile" => profile_given,
            "--rules" => r.rules.is_some(),
            "--table" => r.table.is_some(),
            "--served" => r.served.is_some(),
            "--out" => r.out.is_some(),
            "--names-out" => r.names_out.is_some(),
            "--words-sha256" => r.words.last().is_some_and(|w| w.1.is_some()),
            f => r.files.iter().any(|(g, _)| *g == f) || r.values.iter().any(|(g, _)| *g == f),
        };
        if given {
            return Err(usage("a flag given twice"));
        }
        let value = it.next().ok_or_else(|| usage("a flag without its value"))?;
        let word = match name {
            "--served" | "--vocabulary-open" => match value.to_str() {
                Some("yes") => Some(true),
                Some("no") => Some(false),
                _ => return Err(usage(&format!("{name} is yes or no"))),
            },
            _ => None,
        };
        let in_place = match name {
            "--vocabulary-sha256" => place == Place::AfterFile,
            "--vocabulary-open" => place == Place::AfterDigest,
            "--words-sha256" => place == Place::AfterWords,
            "--roster-sha256" => place == Place::AfterRoster,
            _ => !matches!(place, Place::AfterFile | Place::AfterWords | Place::AfterRoster),
        };
        if !in_place {
            return Err(usage(match (place, name) {
                (Place::AfterWords, _) | (_, "--words-sha256") => words_reason,
                (Place::AfterRoster, _) | (_, "--roster-sha256") => ROSTER_REASON,
                _ => group_reason,
            }));
        }
        match name {
            "--profile" => profile_given = true,
            "--vocabulary" => r.groups.push((PathBuf::from(&value), String::new(), false)),
            "--vocabulary-sha256" => {
                if let Some(g) = r.groups.last_mut() {
                    g.1 = value.to_string_lossy().into_owned()
                }
            }
            "--vocabulary-open" => {
                if let Some(g) = r.groups.last_mut() {
                    g.2 = word == Some(true)
                }
            }
            "--rules" => r.rules = Some(PathBuf::from(&value)),
            "--table" => r.table = Some(PathBuf::from(&value)),
            "--served" => r.served = word,
            "--out" => r.out = Some(value),
            "--names-out" => r.names_out = Some(value),
            "--words" => r.words.push((PathBuf::from(&value), None)),
            "--words-sha256" => {
                if let Some(w) = r.words.last_mut() {
                    w.1 = Some(value.to_string_lossy().into_owned())
                }
            }
            f if texts.contains(&f) => r.values.push((f, value)),
            f => r.files.push((f, PathBuf::from(&value))),
        }
        place = match name {
            "--vocabulary" => Place::AfterFile,
            "--vocabulary-sha256" => Place::AfterDigest,
            "--words" => Place::AfterWords,
            "--roster" => Place::AfterRoster,
            _ => Place::Elsewhere,
        };
    }
    match place {
        Place::AfterFile => return Err(usage(group_reason)),
        Place::AfterWords => return Err(usage(words_reason)),
        Place::AfterRoster => return Err(usage(ROSTER_REASON)),
        _ => {}
    }
    Ok(r)
}

/// What a line reads beside the flags' files: the vocabulary, the rules, the table and each words file, and what it
/// writes.
struct Common {
    list: Vec<Entry>,
    served: bool,
    rules: Vec<u8>,
    table: Vec<u8>,
    words: Vec<Entry>,
    outputs: Outputs,
}

/// The required flags, then each file of the bundle held to its bound by its length, then each read held to its
/// bound again, then the vocabulary, the rules, the table and each words file read and each words file held to its
/// sha256, in that order, before any work. Returns what the line reads in common and each bundle file's bytes by its
/// flag.
fn load(specs: &[FileFlag], r: Read, required: &[&str]) -> Result<(Common, Vec<(&'static str, Vec<u8>)>), Fail> {
    let cmd = "facts";
    let (Some(rules), Some(table), Some(served), Some(out), Some(names_out)) =
        (r.rules, r.table, r.served, r.out, r.names_out)
    else {
        return Err(usage("--rules, --table, --served, --out and --names-out are required"));
    };
    if r.groups.is_empty() {
        return Err(usage("no --vocabulary"));
    }
    if out == names_out {
        return Err(usage("--out and --names-out are one path"));
    }
    for flag in required {
        if !r.files.iter().any(|(f, _)| f == flag) {
            return Err(usage(&format!("{flag} is required")));
        }
    }
    let bound_of = |flag: &str| specs.iter().find(|s| s.0 == flag).map(|s| (s.1, s.2)).unwrap_or(("file", 0));
    // each file's length to its bound, in the order given, before any is read
    for (flag, path) in &r.files {
        let (word, bound) = bound_of(flag);
        if let Ok(m) = std::fs::metadata(path)
            && m.len() > bound
        {
            return Err(facts::over(word, bound));
        }
    }
    // a file is read with its bound, so a file that grew after its length was held is never read whole: at most one
    // byte past the bound is taken, and a file past it is refused as over its bound
    let mut files = Vec::new();
    for (flag, path) in &r.files {
        let (word, bound) = bound_of(flag);
        let bytes = read_bounded(path, bound).map_err(|_| setup(cmd, word, "unreadable"))?;
        if bytes.len() as u64 > bound {
            return Err(facts::over(word, bound));
        }
        files.push((*flag, bytes));
    }
    let mut list: Vec<Entry> = Vec::new();
    for (v, h, open) in r.groups {
        let bytes = std::fs::read(&v).map_err(|_| setup(cmd, "vocabulary", "unreadable"))?;
        list.push(Entry { bytes, sha256: h, open_to_served: open });
    }
    let rules_bytes = std::fs::read(&rules).map_err(|_| setup(cmd, "rules", "unreadable"))?;
    let table_bytes = std::fs::read(&table).map_err(|_| setup(cmd, "table", "unreadable"))?;
    let mut words: Vec<Entry> = Vec::new();
    for (path, digest) in r.words {
        let bytes = std::fs::read(&path).map_err(|_| setup(cmd, "words", "unreadable"))?;
        let sha256 = digest.unwrap_or_default();
        if sha256::hex(&bytes) != sha256 {
            return Err(setup(cmd, "words", "not the bytes its sha256 names"));
        }
        words.push(Entry { bytes, sha256, open_to_served: served });
    }
    let common = Common { list, served, rules: rules_bytes, table: table_bytes, words, outputs: Outputs { out, names_out } };
    Ok((common, files))
}

/// The bytes of the file at `path`, at most `bound` and one more: the caller refuses a read longer than `bound`.
pub(crate) fn read_bounded(path: &std::path::Path, bound: u64) -> std::io::Result<Vec<u8>> {
    use std::io::Read as _;
    let mut bytes = Vec::new();
    std::fs::File::open(path)?.take(bound.saturating_add(1)).read_to_end(&mut bytes)?;
    Ok(bytes)
}

/// A file of the bundle as the input hands it: its bytes where its flag was given, else not handed.
fn optional(files: &[(&'static str, Vec<u8>)], flag: &str) -> Optional {
    match files.iter().find(|(f, _)| *f == flag) {
        Some((_, b)) => Optional::Handed(b.clone()),
        None => Optional::NotHanded,
    }
}

/// The sha256 of each file handed, by its flag's word without the dashes, null where none was handed.
fn sums(specs: &[FileFlag], files: &[(&'static str, Vec<u8>)]) -> Vec<(&'static str, Option<String>)> {
    specs
        .iter()
        .map(|s| (s.1, files.iter().find(|(f, _)| *f == s.0).map(|(_, b)| sha256::hex(b))))
        .collect()
}

/// The line of the profile `profile`, handed the flags after the facts word's own name.
pub fn run(profile: Profile, args: Vec<OsString>) -> Result<Vec<Stopped>, Fail> {
    match profile {
        Profile::HttpObserved => run_http(args),
        Profile::PgObserved => run_pg(args),
        Profile::MysqlDeclared => run_mysql(args),
        _ => Err(usage("--profile names no line of this file")),
    }
}

/// What the entry builds from a line's files before the facts stage: the profile's word, its input, its one list of
/// steps and the names record's inputs. The facts word and the check word (kernel/src/check.rs) each build it here.
pub(crate) struct LineInput {
    pub profile: &'static str,
    pub input: Input,
    pub steps: &'static [&'static [step::Entry]],
    pub inputs: Vec<(&'static str, Option<String>)>,
}

/// The entry's two refusals of a line's files before any step, each of which the word that called words as its own:
/// a file of the observed HTTP bundle nested past the reader's bound (`ho::nesting_refusal`), and a filter's word
/// whose submission sum is not the sha256 of the submission's bytes.
pub(crate) enum Refusal {
    Nested(ho::NestingRefusal),
    SubmissionMismatch,
}

const HO_STEPS: &[&[step::Entry]] = &[ho::STEPS];
const PO_STEPS: &[&[step::Entry]] = &[po::STEPS];
const MY_STEPS: &[&[step::Entry]] = &[my::STEPS];

/// The observed HTTP line's input from its files, by flag, each read and held to its bound: a file nested past the
/// reader's bound is refused before any step.
pub(crate) fn http_input(files: &[(&'static str, Vec<u8>)]) -> Result<LineInput, Refusal> {
    let input = HoInput {
        facts: optional(files, "--facts-file"),
        sidecar: optional(files, "--sidecar"),
        intake: optional(files, "--intake"),
    };
    if let Some(r) = ho::nesting_refusal(&input) {
        return Err(Refusal::Nested(r));
    }
    Ok(LineInput { profile: facts::HTTP_OBSERVED, input: Input::Ho(input), steps: HO_STEPS, inputs: sums(&HTTP_FILES, files) })
}

/// The observed PostgreSQL line's input from its files, by flag (the side file by `--sidecar`), none parsed here, and
/// the roster's bytes, which the caller has held to their sum: the makers of the major read the rosters from them.
pub(crate) fn pg_input(files: &[(&'static str, Vec<u8>)], roster: Vec<u8>) -> LineInput {
    let input = PoInput {
        roster,
        snapshot: optional(files, "--snapshot"),
        sidecar: optional(files, "--sidecar"),
        timing: optional(files, "--timing"),
        command_line: optional(files, "--command-line"),
        declaration: optional(files, "--declaration"),
        clients: optional(files, "--clients-file"),
        pg_hba_conf: optional(files, "--access-file"),
        postgresql_conf: optional(files, "--postgresql-conf"),
        postgresql_auto_conf: optional(files, "--postgresql-auto-conf"),
    };
    LineInput { profile: facts::PG_OBSERVED, input: Input::Po(input), steps: PO_STEPS, inputs: sums(&PG_FILES, files) }
}

/// The line's run of the facts stage on the input built.
fn run_input(line: LineInput, common: &Common) -> Result<Vec<Stopped>, Fail> {
    facts::run_line(
        line.profile,
        line.input,
        line.steps,
        &line.inputs,
        &common.list,
        common.served,
        common.rules.clone(),
        &common.table,
        &common.words,
        &common.outputs,
    )
}

/// The observed HTTP line: the facts file, the side file and the entry's word, each optional and none parsed here;
/// a file nested past the reader's bound stops the word before any step.
fn run_http(args: Vec<OsString>) -> Result<Vec<Stopped>, Fail> {
    let read = read_flags(&HTTP_FILES, &[], &[], args)?;
    let (common, files) = load(&HTTP_FILES, read, &[])?;
    match http_input(&files) {
        Ok(line) => run_input(line, &common),
        Err(Refusal::Nested(r)) => Err(Fail(format!("facts: {}: {}: nested more than {} levels deep", r.file, r.word, r.bound))),
        Err(Refusal::SubmissionMismatch) => Err(mismatch()),
    }
}

/// The observed PostgreSQL line: the roster, required, and the nine files of the collector's bundle, each optional;
/// none is parsed here. The roster is held to its sha256 after every file is read and before any step.
fn run_pg(args: Vec<OsString>) -> Result<Vec<Stopped>, Fail> {
    let read = read_flags(&PG_READ, &PG_TEXTS, &[("--side-file", "--sidecar")], args)?;
    // the roster is required: without it the line stops here, before any file is read
    if !read.files.iter().any(|(f, _)| *f == "--roster") {
        return Err(usage("--profile pg-observed takes --roster"));
    }
    let digest = read.values.iter().find(|(f, _)| *f == "--roster-sha256").map(|(_, v)| v.to_string_lossy().into_owned());
    let (common, files) = load(&PG_READ, read, &[])?;
    let roster = files.iter().find(|(f, _)| *f == "--roster").map(|(_, b)| b.clone()).unwrap_or_default();
    if sha256::hex(&roster) != digest.unwrap_or_default() {
        return Err(setup("facts", "roster", "not the bytes its sha256 names"));
    }
    run_input(pg_input(&files, roster), &common)
}

/// The shared filter's flags: its word, the sha256 of the filter file that judged, that file's revision and the sha256
/// of the submission the word was said of, all four required with the submission (the profile allows no missing word,
/// so a partial set and none are each a usage stop); the word is `finds`, `passes` or `unread`, each sum 64 lowercase
/// hex digits and the revision the text of its digits (1 to 20). The kernel does not run the filter: the product
/// hands its word, and the entry holds it to the submission's bytes by the submission's sum (`run_mysql`).
pub(crate) const FILTER_FLAGS: [&str; 4] = ["--filter-word", "--filter-sha256", "--filter-revision", "--filter-submission-sha256"];

/// Whether `text` is 64 lowercase hex digits.
fn is_sum(text: &str) -> bool {
    text.len() == 64 && text.bytes().all(|b| b.is_ascii_digit() || (b'a'..=b'f').contains(&b))
}

/// The filter's word as handed, held to its form: the four values together (a partial set, or none, is refused), the
/// word `finds`, `passes` or `unread`, each sum 64 lowercase hex digits and the revision the text of its digits (1 to
/// 20). The refusal is its reason, which the word that called words in its own usage line; the facts word's flag loop
/// and the check word (kernel/src/check.rs) each hold the word here.
pub(crate) fn filter_word(
    word: Option<String>,
    sum: Option<String>,
    revision: Option<String>,
    submission_sum: Option<String>,
) -> Result<(HandedWord, String), &'static str> {
    let (Some(word), Some(sum), Some(revision), Some(submission_sum)) = (word, sum, revision, submission_sum) else {
        return Err(
            "--filter-word, --filter-sha256, --filter-revision and --filter-submission-sha256 are required, the four together",
        );
    };
    let word = match word.as_str() {
        "finds" => FilterWord::Finds,
        "passes" => FilterWord::Passes,
        "unread" => FilterWord::Unread,
        _ => return Err("--filter-word is finds, passes or unread"),
    };
    if !is_sum(&sum) {
        return Err("--filter-sha256 is 64 lowercase hex digits");
    }
    if !is_sum(&submission_sum) {
        return Err("--filter-submission-sha256 is 64 lowercase hex digits");
    }
    if revision.is_empty() || revision.len() > 20 || !revision.bytes().all(|b| b.is_ascii_digit()) {
        return Err("--filter-revision is the text of its digits, 1 to 20");
    }
    Ok((HandedWord { word, filter_sha256: sum, filter_revision: revision }, submission_sum))
}

/// The declared MySQL line's input from its one file and the filter's word held to its form: the word is held to the
/// submission's bytes, and a word said of other bytes is refused before any step.
pub(crate) fn mysql_input(
    files: &[(&'static str, Vec<u8>)],
    word: HandedWord,
    submission_sum: &str,
) -> Result<LineInput, Refusal> {
    let submission = files.iter().find(|(f, _)| *f == "--submission").map(|(_, b)| b.clone()).unwrap_or_default();
    if sha256::hex(&submission) != submission_sum {
        return Err(Refusal::SubmissionMismatch);
    }
    let mut inputs = sums(&MYSQL_FILES, files);
    inputs.push(("filter_revision", Some(word.filter_revision.clone())));
    inputs.push(("filter_sha256", Some(word.filter_sha256.clone())));
    inputs.push(("filter_word", Some(word_text(word.word).to_string())));
    let input = MyInput { submission, word };
    Ok(LineInput { profile: facts::MYSQL_DECLARED, input: Input::My(input), steps: MY_STEPS, inputs })
}

/// The facts word's line for a word said of other bytes than the submission's.
fn mismatch() -> Fail {
    Fail(
        "facts: refused: filter_submission_mismatch: --filter-submission-sha256 is not the sha256 of the --submission bytes"
            .to_string(),
    )
}

/// The declared MySQL line: the submission, required, and the filter's word handed typed.
fn run_mysql(args: Vec<OsString>) -> Result<Vec<Stopped>, Fail> {
    let read = read_flags(&MYSQL_FILES, &FILTER_FLAGS, &[], args)?;
    let value = |flag: &str| read.values.iter().find(|(f, _)| *f == flag).map(|(_, v)| v.to_string_lossy().into_owned());
    let (word, submission_sum) = filter_word(
        value("--filter-word"),
        value("--filter-sha256"),
        value("--filter-revision"),
        value("--filter-submission-sha256"),
    )
    .map_err(usage)?;
    let (common, files) = load(&MYSQL_FILES, read, &["--submission"])?;
    // the word is held to the submission's bytes: a word said of other bytes is our stop, before any step and with no
    // out file written
    match mysql_input(&files, word, &submission_sum) {
        Ok(line) => run_input(line, &common),
        Err(_) => Err(mismatch()),
    }
}

/// The filter's word as the names record writes it.
fn word_text(w: FilterWord) -> &'static str {
    match w {
        FilterWord::Finds => "finds",
        FilterWord::Passes => "passes",
        FilterWord::Unread => "unread",
    }
}
