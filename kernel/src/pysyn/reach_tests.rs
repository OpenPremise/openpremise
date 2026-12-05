//! The reach reading's own cases (kernel/cases/reach-stores): each case's facts, as the half wrote them for its
//! planted module (FACTS.json), read by the mark and by the four names' test, with app/main.py the module the answer
//! reads. Each case's return, printed in EXPECTED.txt's form, must be its line there, which was written before the
//! reading was. And the reading's lists, each against its source.

use std::path::PathBuf;

use super::reach::{FOUR_NAMES, REACH_ATTRIBUTES, REACH_BUILTINS, REACH_MODULES, namespace_name, reach};
use crate::json::{self, Value};

fn cases() -> PathBuf {
    PathBuf::from(std::env::var_os("CARGO_MANIFEST_DIR").expect("CARGO_MANIFEST_DIR is not set; run under cargo"))
        .join("cases")
        .join("reach-stores")
}

fn one(name: &str) -> String {
    let doc = json::parse(&std::fs::read(cases().join(name).join("FACTS.json")).expect("FACTS.json"))
        .expect("a facts document");
    let Value::Arr(facts) = doc else { panic!("a list of facts") };
    let paths = ["app/main.py"];
    let (Ok(m), Ok(n)) = (reach(&facts, &paths), namespace_name(&facts, &paths)) else {
        return format!("{name}: unread");
    };
    let m = if m.is_empty() {
        "reach none".to_string()
    } else {
        let all: Vec<String> = m
            .iter()
            .map(|x| format!("{} {}:{} kind={} seed={}", if x.delete { "del" } else { "store" }, x.path, x.line,
                             x.kind.word(), x.seed.word()))
            .collect();
        format!("reach {}", all.join("; "))
    };
    let n = if n.is_empty() {
        "namespace none".to_string()
    } else {
        let all: Vec<String> =
            n.iter().map(|x| format!("{} {}:{} name={}", x.form.word(), x.path, x.line, x.name)).collect();
        format!("namespace {}", all.join("; "))
    };
    format!("{name}: {m} | {n}")
}

#[test]
fn every_reach_case_reads_as_written() {
    let expected = std::fs::read_to_string(cases().join("EXPECTED.txt")).expect("EXPECTED.txt");
    let mut wrong = Vec::new();
    let mut n = 0;
    for line in expected.lines() {
        let Some((name, _)) = line.split_once(": ") else { continue };
        if name.contains(' ') || !cases().join(name).is_dir() {
            continue;
        }
        n += 1;
        let got = one(name);
        println!("{got}");
        if got != line {
            wrong.push(format!("expected {line}\n     got {got}"));
        }
    }
    assert_eq!(n, 24, "every case is read");
    assert!(wrong.is_empty(), "{}", wrong.join("\n"));
}

/// The shared reader's lists preserve the historical Flask examples. The Flask
/// table now gives unclassified names their own conservative policy.
#[test]
fn reach_lists_are_the_flask_examples() {
    let dir = PathBuf::from(std::env::var_os("CARGO_MANIFEST_DIR").expect("CARGO_MANIFEST_DIR"));
    let bytes = std::fs::read(dir.join("tables/flask/reach-roots-table.json")).expect("reach table");
    let table = json::parse_unique(&bytes).expect("the Flask reach table");
    let list = |name: &str| -> Vec<String> {
        let Some(Value::Arr(words)) = table.get("reflective").and_then(|r| r.get(name)) else { panic!("missing examples") };
        words.iter().map(|v| v.as_str().expect("a name").to_owned()).collect()
    };
    assert_eq!(list("builtins"), REACH_BUILTINS.map(String::from).to_vec());
    assert_eq!(list("attributes"), REACH_ATTRIBUTES.map(String::from).to_vec());
    let mut modules = list("modules");
    modules.push("linecache".to_string());
    assert_eq!(modules, REACH_MODULES.map(String::from).to_vec());
    let four: Vec<&str> = FOUR_NAMES.iter().map(|(n, _)| *n).collect();
    assert_eq!(four, ["__spec__", "__loader__", "__name__", "__file__"]);
}
