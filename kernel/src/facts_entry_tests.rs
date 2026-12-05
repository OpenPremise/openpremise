//! The facts word's lines of kernel/src/facts_lines.rs, held to expected readings that
//! are written in a file before the run (`kernel/cases/<profile>-entry/EXPECTED.txt`). Each case is a folder of the
//! bundle's files; the word's out file is read by the eval word and the claims word, and the reading and the count of
//! each kind of fact made are held to the file's lines. A case whose line is `refused LINE` is held to the word's
//! one line and to no out file written. The cases' kinds, rules and table are small files of their own (the
//! profile's real ones are another unit's).

use std::ffi::OsString;
use std::path::{Path, PathBuf};

use crate::{run, run_facts, sha256};

fn root() -> PathBuf {
    PathBuf::from(std::env::var_os("CARGO_MANIFEST_DIR").expect("CARGO_MANIFEST_DIR is not set; run the tests under cargo"))
}

fn sum(path: &Path) -> String {
    sha256::hex(&std::fs::read(path).unwrap())
}

fn os(args: &[String]) -> Vec<OsString> {
    args.iter().map(OsString::from).collect()
}

/// A scratch folder of this run, empty.
fn scratch(name: &str) -> PathBuf {
    let dir = std::env::temp_dir().join(format!("assure-kernel-facts-entry-{}-{name}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    dir
}

/// The flags every case hands in common: the tree's two vocabulary files, the case folder's kinds files, rules,
/// table and words.
fn common(case_dir: &Path) -> Vec<String> {
    let vocab = root().join("vocab");
    let mut a: Vec<String> = Vec::new();
    for (path, open) in [
        (vocab.join("SYN-KINDS.json"), true),
        (vocab.join("TRUNK-KINDS.json"), true),
        (case_dir.join("KINDS.maker.json"), false),
        (case_dir.join("KINDS.answers.json"), false),
    ] {
        a.extend(["--vocabulary".to_string(), path.display().to_string()]);
        a.extend(["--vocabulary-sha256".to_string(), sum(&path)]);
        if open {
            a.extend(["--vocabulary-open".to_string(), "yes".to_string()]);
        }
    }
    let words = case_dir.join("WORDS.json");
    a.extend(["--rules".to_string(), case_dir.join("RULES.json").display().to_string()]);
    a.extend(["--table".to_string(), case_dir.join("BUILT-MAKERS.json").display().to_string()]);
    a.extend(["--served".to_string(), "no".to_string()]);
    a.extend(["--words".to_string(), words.display().to_string(), "--words-sha256".to_string(), sum(&words)]);
    a
}

/// The roster pair the observed PostgreSQL line requires: the crate's pinned ROSTER.json of the profile, by the path
/// taken at run time as every other path of this file is, with its sha256.
fn pg_roster() -> Vec<String> {
    let roster = root().join("profiles").join("pg-observed").join("ROSTER.json");
    vec!["--roster".to_string(), roster.display().to_string(), "--roster-sha256".to_string(), sum(&roster)]
}

/// The reading of the claims word's one claim, from its counts.
fn reading(claims: &[u8]) -> String {
    let doc = crate::json::parse(claims).unwrap();
    let counts = doc.get("counts").unwrap();
    for word in ["holds", "disproven", "not_established"] {
        if let Some(crate::json::Value::Int(n)) = counts.get(word)
            && n == "1"
        {
            return word.to_string();
        }
    }
    "none".to_string()
}

/// The count of each kind of fact in the out file, in the kind's order, as `kind=n`.
fn kinds(document: &[u8]) -> String {
    let doc = crate::json::parse(document).unwrap();
    let crate::json::Value::Arr(facts) = doc else { panic!("the out file is no list") };
    let mut counts: std::collections::BTreeMap<String, usize> = std::collections::BTreeMap::new();
    for f in &facts {
        let kind = f.get("kind").and_then(crate::json::Value::as_str).unwrap().to_string();
        *counts.entry(kind).or_default() += 1;
    }
    counts.iter().map(|(k, n)| format!("{k}={n}")).collect::<Vec<_>>().join(" ")
}

/// Run every case of `cases/<dir>`: `profile` is the word, `flag_of` the flag of a file of a case's folder by its
/// name, and `extra` the flags a case hands beside its files.
pub fn hold(dir: &str, profile: &str, flag_of: &dyn Fn(&str) -> Option<&'static str>, extra: &dyn Fn(&str) -> Vec<String>) {
    let case_dir = root().join("cases").join(dir);
    let expected = std::fs::read_to_string(case_dir.join("EXPECTED.txt")).unwrap();
    let mut cases: Vec<&str> = expected.lines().map(|l| l.split(' ').next().unwrap()).collect();
    cases.dedup();
    for case in cases {
        let work = scratch(&format!("{dir}-{case}"));
        let (out, names) = (work.join("a.json"), work.join("n.json"));
        let mut args: Vec<String> = vec!["--profile".to_string(), profile.to_string()];
        let mut files: Vec<PathBuf> = std::fs::read_dir(case_dir.join(case)).unwrap().map(|e| e.unwrap().path()).collect();
        files.sort();
        for f in files {
            if let Some(flag) = f.file_name().and_then(|n| n.to_str()).and_then(flag_of) {
                args.extend([flag.to_string(), f.display().to_string()]);
            }
        }
        args.extend(extra(case));
        if profile == "pg-observed" {
            args.extend(pg_roster());
        }
        args.extend(common(&case_dir));
        args.extend(["--out".to_string(), out.display().to_string(), "--names-out".to_string(), names.display().to_string()]);
        let ended = run_facts(os(&args).into_iter());
        let mut got: Vec<String> = Vec::new();
        match ended {
            Err(e) => {
                got.push(format!("{case} refused {}", e.0));
                assert!(!out.exists() && !names.exists(), "{case}: an out file stands after a refusal");
            }
            Ok(_) => {
                assert!(out.exists() && names.exists(), "{case}: an admitted run left an out file unwritten");
                let document = std::fs::read(&out).unwrap();
                got.push(format!("{case} facts {}", kinds(&document)));
                let vocab = root().join("vocab");
                let mut eval: Vec<String> = vec!["eval".into(), "--served".into(), "false".into()];
                eval.extend(["--rules".into(), case_dir.join("RULES.json").display().to_string()]);
                eval.extend(["--facts".into(), out.display().to_string()]);
                eval.extend(["--out".into(), work.join("answer.json").display().to_string()]);
                for p in [vocab.join("SYN-KINDS.json"), vocab.join("TRUNK-KINDS.json"), case_dir.join("KINDS.maker.json"), case_dir.join("KINDS.answers.json"), case_dir.join("WORDS.json")] {
                    let flag = if p.ends_with("WORDS.json") { "--words" } else { "--kinds" };
                    eval.extend([flag.to_string(), format!("{}={}", sum(&p), p.display())]);
                }
                run(os(&eval)).unwrap_or_else(|e| panic!("{case}: eval: {}", e.0));
                let footings = work.join("footings.json");
                std::fs::copy(case_dir.join("FOOTINGS.json"), &footings).unwrap();
                let claims = work.join("claims.json");
                let c: Vec<String> = vec![
                    "claims".into(),
                    "--answer".into(),
                    work.join("answer.json").display().to_string(),
                    "--table".into(),
                    case_dir.join("CLAIMS-TABLE.json").display().to_string(),
                    "--footings".into(),
                    footings.display().to_string(),
                    "--out".into(),
                    claims.display().to_string(),
                ];
                run(os(&c)).unwrap_or_else(|e| panic!("{case}: claims: {}", e.0));
                got.insert(0, format!("{case} reading {}", reading(&std::fs::read(&claims).unwrap())));
            }
        }
        let want: Vec<&str> = expected.lines().filter(|l| l.split(' ').next() == Some(case)).collect();
        assert_eq!(got.iter().map(String::as_str).collect::<Vec<_>>(), want, "case {case}");
        let _ = std::fs::remove_dir_all(&work);
    }
}

#[test]
fn http_observed_cases() {
    hold(
        "http-observed-entry",
        "http-observed",
        &|name| match name {
            "HTTP-FACTS.json" => Some("--facts-file"),
            "COLLECTION-SIDECAR.json" => Some("--sidecar"),
            "INTAKE.json" => Some("--intake"),
            _ => None,
        },
        &|_| Vec::new(),
    );
}

/// The line of a refused run of `args`.
fn refused(args: &[&str]) -> String {
    let args: Vec<String> = args.iter().map(|s| s.to_string()).collect();
    match run_facts(os(&args).into_iter()) {
        Err(e) => e.0,
        Ok(_) => "no refusal".to_string(),
    }
}

#[test]
fn http_observed_flag_discipline() {
    let got = refused(&["--profile", "http-observed", "--snapshot", "s"]);
    assert!(got.starts_with("facts: usage: an unknown flag"), "{got}");
    let got = refused(&["--profile", "http-observed", "--sidecar", "a", "--sidecar", "b"]);
    assert!(got.starts_with("facts: usage: a flag given twice"), "{got}");
    let got = refused(&["--profile", "http-observed", "--sidecar"]);
    assert!(got.starts_with("facts: usage: a flag without its value"), "{got}");
    let got = refused(&["--profile", "http-observed", "--vocabulary", "v", "--sidecar", "a"]);
    assert!(got.starts_with("facts: usage: each --vocabulary takes one --vocabulary-sha256"), "{got}");
    let got = refused(&["--profile", "http-observed", "--served", "maybe"]);
    assert!(got.starts_with("facts: usage: --served is yes or no"), "{got}");
    let got = refused(&["--profile", "http-observed"]);
    assert!(got.starts_with("facts: usage: --rules, --table, --served, --out and --names-out are required"), "{got}");
    // a flag of the declared PostgreSQL line is no flag of this line, and this line's flags are no flags of that one
    let got = refused(&["--profile", "pg-declared", "--facts-file", "f"]);
    assert!(got.starts_with("facts: usage: an unknown flag"), "{got}");
}

#[test]
fn http_observed_file_over_its_bound() {
    let work = scratch("http-bound");
    let big = work.join("big.json");
    std::fs::write(&big, vec![b' '; 1_048_577]).unwrap();
    let case_dir = root().join("cases").join("http-observed-entry");
    let mut args: Vec<String> = vec!["--profile".into(), "http-observed".into(), "--sidecar".into(), big.display().to_string()];
    args.extend(common(&case_dir));
    args.extend(["--out".into(), work.join("a").display().to_string(), "--names-out".into(), work.join("n").display().to_string()]);
    let got = run_facts(os(&args).into_iter()).err().map(|e| e.0);
    assert_eq!(got.as_deref(), Some("facts: sidecar: over its bound of 1048576 bytes"));
    assert!(!work.join("a").exists() && !work.join("n").exists());
    let _ = std::fs::remove_dir_all(&work);
}

/// The line of a run of the observed HTTP line handed `flag` with a file of `len` bytes, and whether each out file
/// stands: the `--out` file, then the `--names-out` file.
fn http_over(flag: &str, len: usize) -> (Option<String>, bool, bool) {
    let work = scratch(&format!("http-bound{flag}"));
    let big = work.join("big.json");
    std::fs::write(&big, vec![b' '; len]).unwrap();
    let case_dir = root().join("cases").join("http-observed-entry");
    let mut args: Vec<String> = vec!["--profile".into(), "http-observed".into(), flag.into(), big.display().to_string()];
    args.extend(common(&case_dir));
    args.extend(["--out".into(), work.join("a").display().to_string(), "--names-out".into(), work.join("n").display().to_string()]);
    let got = run_facts(os(&args).into_iter()).err().map(|e| e.0);
    let (a, n) = (work.join("a").exists(), work.join("n").exists());
    let _ = std::fs::remove_dir_all(&work);
    (got, a, n)
}

#[test]
fn http_observed_facts_file_and_intake_bounds() {
    assert_eq!(http_over("--facts-file", 1_048_577), (Some("facts: facts-file: over its bound of 1048576 bytes".into()), false, false));
    assert_eq!(http_over("--sidecar", 1_048_577), (Some("facts: sidecar: over its bound of 1048576 bytes".into()), false, false));
    assert_eq!(http_over("--intake", 1_048_577), (Some("facts: intake: over its bound of 1048576 bytes".into()), false, false));
    // a file at its bound is read: the refusal, if any, is not the bound's
    for flag in ["--facts-file", "--sidecar", "--intake"] {
        let (got, _, _) = http_over(flag, 1_048_576);
        assert!(!got.as_deref().unwrap_or("").contains("over its bound"), "{flag}: {got:?}");
    }
}

/// The check word runs the three lines of this word's flag loop: each word is taken as a line of its own, so a run
/// without --out stops on that line's own usage, and a run with it reads past the line's flags to the pinned folder,
/// whose absence is the word's stop (the readings over the laid folders are kernel/cases/check-<word>/EXPECTED.txt).
#[test]
fn check_word_runs_the_facts_lines() {
    let work = scratch("check-runs");
    let (out, none) = (work.join("claims.json").display().to_string(), work.join("no-folder").display().to_string());
    for word in ["http-observed", "pg-observed", "mysql-declared"] {
        let filter: Vec<String> = match word {
            "mysql-declared" => {
                let sub = work.join("submission.json");
                std::fs::write(&sub, b"{}").unwrap();
                let s = sha256::hex(b"{}");
                vec!["--submission".into(), sub.display().to_string(), "--filter-word".into(), "passes".into()]
                    .into_iter()
                    .chain(["--filter-sha256".into(), s.clone(), "--filter-revision".into(), "1".into()])
                    .chain(["--filter-submission-sha256".into(), s])
                    .collect()
            }
            _ => Vec::new(),
        };
        let mut args: Vec<String> = vec!["--profile".into(), word.into()];
        args.extend(filter.iter().cloned());
        let got = crate::check::run(os(&args).into_iter()).err().map(|e| e.0).unwrap_or_default();
        assert!(got.starts_with("check: usage: --out is required"), "{word}: {got}");
        args.extend(["--out".into(), out.clone(), "--pinned".into(), none.clone()]);
        let got = crate::check::run(os(&args).into_iter()).err().map(|e| e.0).unwrap_or_default();
        assert_eq!(got, "check: refused: pinned_absent", "{word}");
    }
    let _ = std::fs::remove_dir_all(&work);
}

#[test]
fn pg_observed_cases() {
    hold(
        "pg-observed-entry",
        "pg-observed",
        &|name| match name {
            "catalog_snapshot.json" => Some("--snapshot"),
            "COLLECTION-SIDECAR.json" => Some("--sidecar"),
            "TIMING.json" => Some("--timing"),
            "command_line.json" => Some("--command-line"),
            "declaration.json" => Some("--declaration"),
            "clients.json" => Some("--clients-file"),
            "pg_hba.conf" => Some("--access-file"),
            "postgresql.conf" => Some("--postgresql-conf"),
            "postgresql.auto.conf" => Some("--postgresql-auto-conf"),
            _ => None,
        },
        &|_| Vec::new(),
    );
}

#[test]
fn pg_observed_flag_discipline() {
    // the declared line's name for the side file is taken, once, as the same flag
    let got = refused(&["--profile", "pg-observed", "--sidecar", "a", "--side-file", "b"]);
    assert!(got.starts_with("facts: usage: a flag given twice"), "{got}");
    let got = refused(&["--profile", "pg-observed", "--roster", "r"]);
    assert!(got.starts_with("facts: usage: --roster takes --roster-sha256 next after it"), "{got}");
    let got = refused(&["--profile", "pg-observed", "--facts-file", "f"]);
    assert!(got.starts_with("facts: usage: an unknown flag"), "{got}");
    // each file is held to its bound by its length, in the order handed, before any is read
    let work = scratch("pg-bound");
    let big = work.join("big.json");
    std::fs::write(&big, vec![b' '; 1_048_577]).unwrap();
    let case_dir = root().join("cases").join("pg-observed-entry");
    let mut args: Vec<String> = vec!["--profile".into(), "pg-observed".into(), "--timing".into(), big.display().to_string()];
    args.extend(pg_roster());
    args.extend(common(&case_dir));
    args.extend(["--out".into(), work.join("a").display().to_string(), "--names-out".into(), work.join("n").display().to_string()]);
    let got = run_facts(os(&args).into_iter()).err().map(|e| e.0);
    assert_eq!(got.as_deref(), Some("facts: timing: over its bound of 1048576 bytes"));
    assert!(!work.join("a").exists() && !work.join("n").exists(), "an out file stands after a refusal");
    let _ = std::fs::remove_dir_all(&work);
}

/// The filter's word each case of the MySQL folder is handed with, by the case's name.
/// The submission's sum is the sha256 of the case's submission file, but for `sum-mismatch`, whose word was said of
/// other bytes.
fn filter_of(case: &str) -> Vec<String> {
    let word = match case {
        "filter-finds" => "finds",
        // `unread` on an unreadable submission agrees with the reader; `unread-readable` is the word on a submission
        // the reader reads, which disagrees with it: the kind's maker stops
        "unread" | "unread-readable" => "unread",
        // a word that disagrees with the reader's own first test of the file: the kind's maker stops
        _ => "passes",
    };
    let sum = sha256::hex(b"the filter file");
    let submission = root().join("cases").join("mysql-declared-entry").join(case).join("submission.json");
    let submission_sum = match case {
        "sum-mismatch" => sha256::hex(b"another submission"),
        _ => sha256::hex(&std::fs::read(submission).unwrap()),
    };
    vec![
        "--filter-word".into(),
        word.into(),
        "--filter-sha256".into(),
        sum,
        "--filter-revision".into(),
        "1".into(),
        "--filter-submission-sha256".into(),
        submission_sum,
    ]
}

#[test]
fn mysql_declared_cases() {
    hold(
        "mysql-declared-entry",
        "mysql-declared",
        &|name| match name {
            "submission.json" => Some("--submission"),
            _ => None,
        },
        &filter_of,
    );
}

#[test]
fn mysql_declared_flag_discipline() {
    let any = sha256::hex(b"a submission");
    let filter = |w: &str, h: &str, r: &str| -> Vec<String> {
        ["--filter-word", w, "--filter-sha256", h, "--filter-revision", r, "--filter-submission-sha256", &any]
            .map(String::from)
            .to_vec()
    };
    let run = |extra: Vec<String>| -> String {
        let mut args: Vec<String> = vec!["--profile".into(), "mysql-declared".into()];
        args.extend(extra);
        match run_facts(os(&args).into_iter()) {
            Err(e) => e.0,
            Ok(_) => "no refusal".to_string(),
        }
    };
    let good = sha256::hex(b"f");
    // the four filter flags are required, together: a partial set and none are each refused
    let together = "facts: usage: --filter-word, --filter-sha256, --filter-revision and --filter-submission-sha256 are required, the four together";
    let got = run(vec!["--filter-word".into(), "passes".into()]);
    assert!(got.starts_with(together), "{got}");
    let mut three = filter("passes", &good, "1");
    three.truncate(6);
    let got = run(three);
    assert!(got.starts_with(together), "{got}");
    let got = run(vec!["--submission".into(), "s".into()]);
    assert!(got.starts_with(together), "{got}");
    let mut f = filter("passes", &good, "1");
    f[7] = "ABC".into();
    let got = run(f);
    assert!(got.starts_with("facts: usage: --filter-submission-sha256 is 64 lowercase hex digits"), "{got}");
    let got = run(filter("maybe", &good, "1"));
    assert!(got.starts_with("facts: usage: --filter-word is finds, passes or unread"), "{got}");
    let got = run(filter("passes", &good.to_uppercase(), "1"));
    assert!(got.starts_with("facts: usage: --filter-sha256 is 64 lowercase hex digits"), "{got}");
    let got = run(filter("passes", "abc", "1"));
    assert!(got.starts_with("facts: usage: --filter-sha256 is 64 lowercase hex digits"), "{got}");
    let got = run(filter("passes", &good, "1a"));
    assert!(got.starts_with("facts: usage: --filter-revision is the text of its digits"), "{got}");
    let got = run(filter("passes", &good, ""));
    assert!(got.starts_with("facts: usage: --filter-revision is the text of its digits"), "{got}");
    // the submission is required, the declared line's flags are no flags of this line, a flag is given once
    let mut f = filter("passes", &good, "1");
    f.extend(["--rules".into(), "r".into(), "--table".into(), "t".into(), "--served".into(), "no".into()]);
    f.extend(["--out".into(), "a".into(), "--names-out".into(), "n".into(), "--vocabulary".into(), "v".into()]);
    f.extend(["--vocabulary-sha256".into(), good.clone()]);
    assert_eq!(run(f), "facts: usage: --submission is required (".to_string() + crate::facts_lines::USAGE + ")");
    let mut f = filter("passes", &good, "1");
    f.extend(["--snapshot".into(), "s".into()]);
    assert!(run(f).starts_with("facts: usage: an unknown flag"));
    let mut f = filter("passes", &good, "1");
    f.extend(["--filter-word".into(), "finds".into()]);
    assert!(run(f).starts_with("facts: usage: a flag given twice"));
}

/// A run of the MySQL line on the `holds` case's submission (or `submission`), handed `submission_sum` as the word's
/// submission sum: its refusal, if any, and whether each out file stands: the `--out` file, then the `--names-out` file.
fn mysql_with(word: &str, submission: Option<&Path>, submission_sum: &str) -> (Option<String>, bool, bool) {
    let case_dir = root().join("cases").join("mysql-declared-entry");
    let work = scratch(&format!("mysql-sum-{word}-{}", &submission_sum[..8]));
    let file = submission.map(Path::to_path_buf).unwrap_or_else(|| case_dir.join("holds").join("submission.json"));
    let mut args: Vec<String> = vec!["--profile".into(), "mysql-declared".into(), "--submission".into(), file.display().to_string()];
    args.extend(["--filter-word".into(), word.into(), "--filter-sha256".into(), sha256::hex(b"the filter file")]);
    args.extend(["--filter-revision".into(), "1".into(), "--filter-submission-sha256".into(), submission_sum.into()]);
    args.extend(common(&case_dir));
    args.extend(["--out".into(), work.join("a").display().to_string(), "--names-out".into(), work.join("n").display().to_string()]);
    let got = run_facts(os(&args).into_iter()).err().map(|e| e.0);
    let (a, n) = (work.join("a").exists(), work.join("n").exists());
    let _ = std::fs::remove_dir_all(&work);
    (got, a, n)
}

#[test]
fn mysql_declared_submission_sum() {
    let holds = root().join("cases").join("mysql-declared-entry").join("holds").join("submission.json");
    let matching = sum(&holds);
    // `passes` with the submission's own sum is admitted, and both out files are written
    assert_eq!(mysql_with("passes", None, &matching), (None, true, true));
    // a sum of other bytes is refused, one line, and neither out file is written
    let (got, a, n) = mysql_with("passes", None, &sha256::hex(b"another submission"));
    assert_eq!(
        got.as_deref(),
        Some("facts: refused: filter_submission_mismatch: --filter-submission-sha256 is not the sha256 of the --submission bytes")
    );
    assert!(!a && !n, "an out file stands after a refusal: out {a}, names {n}");
}

#[test]
fn mysql_declared_submission_bound() {
    let work = scratch("mysql-bound");
    let big = work.join("submission.json");
    std::fs::write(&big, vec![b' '; 4_194_305]).unwrap();
    let (got, a, n) = mysql_with("passes", Some(&big), &sum(&big));
    assert_eq!(got.as_deref(), Some("facts: submission: over its bound of 4194304 bytes"));
    assert!(!a && !n, "an out file stands after a refusal: out {a}, names {n}");
    let _ = std::fs::remove_dir_all(&work);
}

/// The Python line's bound for a snapshot, written here as a figure of its own so that a move of the row `snapshot`
/// of `trunk::facts::PY_BOUNDS` fails this file: 24 MiB.
const PY_SNAPSHOT_BOUND: u64 = 25_165_824;

/// A snapshot of the snapshot tool's form with an empty file map, padded with spaces after its one object to
/// exactly `len` bytes, written at `path`; its sha256. The test's one buffer of that length is dropped here.
fn padded_snapshot(path: &Path, len: u64) -> String {
    let mut bytes = b"{\"schema\":\"assure.py-ast-snapshot/v2\",\"python\":\"3.14.8\",\"python_implementation\":\"CPython\",\"files\":{}}".to_vec();
    bytes.resize(usize::try_from(len).unwrap(), b' ');
    std::fs::write(path, &bytes).unwrap();
    sha256::hex(&bytes)
}

/// One byte more at the end of the file at `path`, appended, with no second buffer of its length.
fn one_byte_more(path: &Path) {
    use std::io::Write;
    std::fs::OpenOptions::new().append(true).open(path).unwrap().write_all(b" ").unwrap();
}

/// The binary's own worker (`work`, which `main` runs) for these arguments: its stop line, which `main` writes with
/// exit 2, or none.
fn worker_stop(args: &[String]) -> Option<String> {
    crate::work(os(args)).err().map(|e| e.0)
}

/// T1. The row `snapshot` of the Python line's bounds is the figure written in this file.
#[test]
fn py_snapshot_bound_is_its_figure() {
    let rows: Vec<u64> = crate::trunk::facts::PY_BOUNDS.iter().filter(|(w, _)| *w == "snapshot").map(|(_, b)| *b).collect();
    assert_eq!(rows, vec![PY_SNAPSHOT_BOUND], "the row snapshot of PY_BOUNDS");
}

/// T2. The facts word's Python line (`run_facts`, then `run_facts_python`) at the bound and one byte over, by a file
/// of the crate's scratch folder: at the bound the snapshot is read and held to its sha256, and the stop is the next
/// file's (a vocabulary file that is not there); one byte over, the word's own line, no out file written.
#[test]
fn py_facts_snapshot_at_its_bound_and_one_byte_over() {
    let started = std::time::Instant::now();
    let work = scratch("py-snapshot-bound");
    let snapshot = work.join("snapshot.json");
    let digest = padded_snapshot(&snapshot, PY_SNAPSHOT_BOUND);
    let declaration = work.join("decl.json");
    std::fs::write(
        &declaration,
        "{\"schema\": \"assure.identity.declaration/v1\", \"stack\": \"python/stdlib-http\", \"app_roots\": [\"app\"], \"credentials\": []}\n",
    )
    .unwrap();
    let (out, names) = (work.join("a"), work.join("n"));
    let not_there = work.join("not-there.json").display().to_string();
    let args: Vec<String> = [
        "facts", "--profile", "python/stdlib-http",
        "--snapshot", &snapshot.display().to_string(), "--snapshot-sha256", &digest,
        "--declaration", &declaration.display().to_string(), "--declaration-sha256", &sum(&declaration),
        "--vocabulary", &not_there, "--vocabulary-sha256", &sha256::hex(b""),
        "--table", &not_there, "--table-sha256", &sha256::hex(b""),
        "--served", "no", "--out", &out.display().to_string(), "--names-out", &names.display().to_string(),
    ]
    .iter()
    .map(|s| s.to_string())
    .collect();
    // at the bound: read, its sha256 held, and the stop is the vocabulary file's, the file after it
    assert_eq!(worker_stop(&args).as_deref(), Some("facts: vocabulary: unreadable"), "at the bound");
    assert!(!out.exists() && !names.exists());
    // one byte over: the facts word's own line, exit 2 by main, no out file
    one_byte_more(&snapshot);
    assert_eq!(
        worker_stop(&args).as_deref(),
        Some("facts: snapshot: over its bound of 25165824 bytes"),
        "one byte over"
    );
    assert!(!out.exists() && !names.exists(), "an out file stands after the stop");
    let _ = std::fs::remove_dir_all(&work);
    eprintln!("py_facts_snapshot_at_its_bound_and_one_byte_over: {} ms", started.elapsed().as_millis());
}

/// T3. The listing word (`run_listing`) at the bound and one byte over: at the bound S is read and its sum written;
/// one byte over, the word's own line and no out file.
#[test]
fn listing_snapshot_at_its_bound_and_one_byte_over() {
    let started = std::time::Instant::now();
    let work = scratch("listing-snapshot-bound");
    let snapshot = work.join("snapshot.json");
    let _ = padded_snapshot(&snapshot, PY_SNAPSHOT_BOUND);
    let out = work.join("listing.sum");
    let args: Vec<String> = ["listing", "--snapshot", &snapshot.display().to_string(), "--out", &out.display().to_string()]
        .iter()
        .map(|s| s.to_string())
        .collect();
    // at the bound: read, listed and summed; the out file is one sum and a line feed
    assert_eq!(worker_stop(&args), None, "at the bound");
    assert_eq!(std::fs::read(&out).map(|b| b.len()).ok(), Some(65), "the out file at the bound");
    std::fs::remove_file(&out).unwrap();
    // one byte over: the listing word's own line, exit 2 by main, no out file
    one_byte_more(&snapshot);
    assert_eq!(
        worker_stop(&args).as_deref(),
        Some("listing: snapshot: over its bound of 25165824 bytes"),
        "one byte over"
    );
    assert!(!out.exists(), "an out file stands after the stop");
    let _ = std::fs::remove_dir_all(&work);
    eprintln!("listing_snapshot_at_its_bound_and_one_byte_over: {} ms", started.elapsed().as_millis());
}
