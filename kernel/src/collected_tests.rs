//! The check word's collected line over the case folder kernel/cases/check-collected: a Go net/http route guard laid
//! by tools/profile_folder.py from a pack of data alone (tools/tests/collected/), its one maker kind collected, run on
//! three facts documents. Every reading here is the generic eval and claims over the pinned rules: no step of this
//! crate names the stack. The pinned folder is the compiler's lay byte for byte (tools/tests/test_oppack_extensibility.py).

use std::ffi::OsString;
use std::path::{Path, PathBuf};

use crate::check::{self, Ending};
use crate::json::{self, Value};

const OBLIGATION: &str = "GO-NETHTTP-ROUTE-GUARD";

fn case(name: &str) -> PathBuf {
    Path::new("cases/check-collected").join(name)
}

/// A scratch folder of this run, empty, under the run's temporary folder.
fn scratch(name: &str) -> PathBuf {
    let dir = std::env::temp_dir().join(format!("assure-kernel-check-collected-{}-{name}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    dir
}

fn args(facts: &Path, pinned: &Path, out: &Path, more: &[&str]) -> std::vec::IntoIter<OsString> {
    let mut a: Vec<OsString> = ["--profile", "go/nethttp", "--facts-file"].iter().map(OsString::from).collect();
    a.push(facts.into());
    a.push("--pinned".into());
    a.push(pinned.into());
    a.push("--out".into());
    a.push(out.into());
    a.extend(more.iter().map(OsString::from));
    a.into_iter()
}

/// The claims document's word for the obligation and its basis, where the claim has one.
fn reading(claims: &[u8]) -> (String, Option<String>) {
    let doc = json::parse_unique(claims).expect("claims document");
    let Value::Obj(top) = &doc else { panic!("claims document is not an object") };
    let Some(Value::Arr(lines)) = json::get(top, "claims") else { panic!("no claims list") };
    let line = lines
        .iter()
        .find_map(|l| match l {
            Value::Obj(m) if json::get(m, "obligation_id").and_then(Value::as_str) == Some(OBLIGATION) => Some(m),
            _ => None,
        })
        .expect("the obligation's line");
    let text = |k: &str| json::get(line, k).and_then(Value::as_str).map(str::to_string);
    (text("word").expect("a word"), text("basis"))
}

fn run_case(facts: &str, name: &str) -> (PathBuf, Result<Ending, String>) {
    let dir = scratch(name);
    let out = dir.join("claims.json");
    let got = check::run(args(&case(&format!("facts/{facts}")), &case("pinned"), &out, &[])).map(|(e, _)| e).map_err(|f| f.0);
    (dir, got)
}

#[test]
fn collected_facts_read_holds_disproven_and_not_established() {
    for (facts, want) in [("holds.json", "holds"), ("disproven.json", "disproven"), ("not-established.json", "not_established")] {
        let (dir, got) = run_case(facts, facts.trim_end_matches(".json"));
        assert!(matches!(got, Ok(Ending::Answer)), "{facts}: {got:?}");
        let claims = std::fs::read(dir.join("claims.json")).unwrap();
        assert_eq!(reading(&claims).0, want, "{facts}");
        for beside in ["facts.json", "names.json", "answer.json"] {
            assert!(dir.join(beside).is_file(), "{facts}: {beside}");
        }
        // the facts as handed, byte for byte, and the record of who collected them
        let handed = std::fs::read(case(&format!("facts/{facts}"))).unwrap();
        assert_eq!(std::fs::read(dir.join("facts.json")).unwrap(), handed);
        let names = String::from_utf8(std::fs::read(dir.join("names.json")).unwrap()).unwrap();
        let sum = crate::sha256::hex(&handed);
        assert_eq!(
            names,
            format!(
                "{{\"collectors\":[{{\"kind\":\"gn.route\",\"name\":\"go-nethttp-routes\",\"sha256\":\
                 \"962dc125ba3bede5a05f1df35dee45dc371b9d5f1eeaa8aef6a6252ecd94d25e\"}}],\"facts_sha256\":\"{sum}\",\
                 \"profile\":\"go/nethttp\",\"schema\":\"assure-core.check.collected/v1\"}}\n"
            )
        );
        let answer = String::from_utf8(std::fs::read(dir.join("answer.json")).unwrap()).unwrap();
        assert!(answer.contains(&format!("\"facts_sha256\":\"{sum}\"")), "{facts}: the answer stamps the handed facts");
        let _ = std::fs::remove_dir_all(dir);
    }
}

#[test]
fn a_collected_run_is_the_same_bytes_twice() {
    let (one, a) = run_case("disproven.json", "twice-a");
    let (two, b) = run_case("disproven.json", "twice-b");
    assert!(a.is_ok() && b.is_ok());
    for f in ["claims.json", "answer.json", "names.json", "facts.json"] {
        assert_eq!(std::fs::read(one.join(f)).unwrap(), std::fs::read(two.join(f)).unwrap(), "{f}");
    }
    let _ = (std::fs::remove_dir_all(one), std::fs::remove_dir_all(two));
}

/// A folder holding the pinned case with one file replaced and the manifest's sum of it moved to match.
fn pinned_with(name: &str, file: &str, bytes: &[u8]) -> PathBuf {
    let dir = scratch(name).join("pinned");
    std::fs::create_dir_all(&dir).unwrap();
    for entry in std::fs::read_dir(case("pinned")).unwrap() {
        let p = entry.unwrap().path();
        std::fs::copy(&p, dir.join(p.file_name().unwrap())).unwrap();
    }
    let old = crate::sha256::hex(&std::fs::read(dir.join(file)).unwrap());
    std::fs::write(dir.join(file), bytes).unwrap();
    let manifest = std::fs::read_to_string(dir.join("MANIFEST.json")).unwrap();
    std::fs::write(dir.join("MANIFEST.json"), manifest.replace(&old, &crate::sha256::hex(bytes))).unwrap();
    dir
}

fn stop_of(facts: &Path, pinned: &Path, name: &str, more: &[&str]) -> String {
    let out = scratch(name).join("claims.json");
    match check::run(args(facts, pinned, &out, more)) {
        Err(f) => {
            let left: Vec<_> = std::fs::read_dir(out.parent().unwrap()).unwrap().collect();
            assert!(left.is_empty(), "{name}: a stop leaves nothing written");
            f.0
        }
        Ok(_) => "no stop".to_string(),
    }
}

#[test]
fn a_cut_with_a_line_the_kernel_makes_is_refused_whole() {
    let table = std::fs::read_to_string(case("pinned/BUILT-MAKERS.json")).unwrap();
    for (name, line) in [
        ("built", r#"{"kind": "gn.route", "state": "built", "maker": {"module": "ho/doc.rs"}}"#),
        ("not-built", r#"{"kind": "gn.route", "state": "not_built"}"#),
        ("no-sum", r#"{"kind": "gn.route", "state": "collected", "maker": {"collector": {"name": "go-nethttp-routes", "sha256": "abc"}}}"#),
    ] {
        let start = table.find("  {\"kind\"").unwrap();
        let end = table[start..].find('\n').unwrap() + start;
        let changed = format!("{}  {line}{}", &table[..start], &table[end..]);
        let pinned = pinned_with(&format!("cut-{name}"), "BUILT-MAKERS.json", changed.as_bytes());
        let got = stop_of(&case("facts/holds.json"), &pinned, &format!("cut-{name}-run"), &[]);
        assert!(got.starts_with("facts: refused: collected: line 0 of the pinned cut"), "{name}: {got}");
    }
}

#[test]
fn a_fact_of_a_kind_no_collected_line_makes_is_refused() {
    let dir = scratch("foreign-kind");
    let facts = std::fs::read_to_string(case("facts/holds.json")).unwrap().replacen("\"kind\": \"gn.route\"", "\"kind\": \"gna.route\"", 1);
    std::fs::write(dir.join("facts.json"), facts).unwrap();
    let got = stop_of(&dir.join("facts.json"), &case("pinned"), "foreign-kind-run", &[]);
    assert_eq!(got, "facts: refused: collected: fact 0 is of kind gna.route, which no collected line of the pinned cut makes");
    std::fs::write(dir.join("facts.json"), "{}").unwrap();
    let got = stop_of(&dir.join("facts.json"), &case("pinned"), "not-a-list-run", &[]);
    assert_eq!(got, "facts: refused: collected: the facts document is not a JSON list of facts");
}

#[test]
fn the_facts_file_is_held_to_its_bound_and_the_line_to_its_flags() {
    let dir = scratch("bound");
    std::fs::write(dir.join("big.json"), vec![b' '; 1_048_577]).unwrap();
    let got = stop_of(&dir.join("big.json"), &case("pinned"), "bound-run", &[]);
    assert_eq!(got, "facts: facts-file: over its bound of 1048576 bytes");
    for flag in ["--snapshot", "--sidecar", "--record"] {
        let got = stop_of(&case("facts/holds.json"), &case("pinned"), "flag-run", &[flag, "x"]);
        assert!(got.starts_with(&format!("check: usage: {flag} is not taken by the collected line of --profile go/nethttp")), "{got}");
    }
}

#[test]
fn the_pinned_profile_must_be_the_word() {
    let dir = scratch("other-word");
    let out = dir.join("claims.json");
    let mut a: Vec<OsString> = ["--profile", "go/other", "--facts-file"].iter().map(OsString::from).collect();
    a.extend([case("facts/holds.json").into(), "--pinned".into(), case("pinned").into(), "--out".into(), out.into()]);
    let got = check::run(a.into_iter()).map(|_| ()).map_err(|f| f.0);
    assert_eq!(got, Err("check: refused: profile_not_the_pinned".to_string()));
}

#[test]
fn a_word_of_the_closed_list_never_reaches_the_collected_line() {
    // pg-observed takes no --facts-file: the loop's own usage stop, as before the collected line
    let out = scratch("closed-list-word").join("claims.json");
    let mut a: Vec<OsString> = ["--profile", "pg-observed", "--facts-file"].iter().map(OsString::from).collect();
    a.extend([case("facts/holds.json").into(), "--out".into(), out.into()]);
    let got = check::run(a.into_iter()).map(|_| ()).map_err(|f| f.0).unwrap_err();
    assert!(got.starts_with("check: usage: --facts-file is a flag of another line, not taken by --profile pg-observed"), "{got}");
    // a word outside the list with no facts file stops as it did
    let mut a: Vec<OsString> = ["--profile", "go/nethttp", "--out"].iter().map(OsString::from).collect();
    a.push(scratch("no-facts").join("claims.json").into());
    let got = check::run(a.into_iter()).map(|_| ()).map_err(|f| f.0).unwrap_err();
    assert!(got.starts_with("check: usage: --profile names no profile of the facts word"), "{got}");
}
