//! The write readings' own cases (kernel/cases/write-readings): each case's facts, as the half wrote them for its
//! planted module (FACTS.json, the facts the readings read), read by both readings with `guard`'s binding credited,
//! the standard library's part of W2b, the registration form `Depends` and the handler's line as the read place.
//! Each case's return, printed in EXPECTED.txt's form, must be its line there, which was written before the
//! readings were, or the line of EXPECTED-AMENDED.txt that replaces it (written after the first run, with its why).

use std::path::PathBuf;

use super::writes::{Lists, STDLIB_W2B, handings, stores};
use crate::json::{self, Value};

fn cases() -> PathBuf {
    PathBuf::from(std::env::var_os("CARGO_MANIFEST_DIR").expect("CARGO_MANIFEST_DIR is not set; run under cargo"))
        .join("cases")
        .join("write-readings")
}

/// The credited def's binding: `guard`'s, at the module's line 6.
fn credited(facts: &[Value]) -> String {
    let found: Vec<&str> = facts
        .iter()
        .filter(|f| f.get("kind").and_then(Value::as_str) == Some("syn.binding"))
        .filter(|f| {
            let v = f.get("values").expect("values");
            v.get("name").and_then(Value::as_str) == Some("guard") && matches!(v.get("line"), Some(Value::Int(l)) if l == "6")
        })
        .filter_map(|f| f.get("id").and_then(Value::as_str))
        .collect();
    assert_eq!(found.len(), 1, "one binding of guard at line 6");
    found[0].to_string()
}

/// The handler's line, where the control's last six lines stand after the added ones (CHANGES.txt's last line).
fn handler_line(changes: &str) -> i64 {
    let last = changes.lines().last().expect("a last line");
    let at = last.rsplit(" at ").next().expect("the control's new place");
    at.split('-').next().expect("a first line").parse::<i64>().expect("a number") + 3
}

fn one(name: &str) -> String {
    read_with(name, &[])
}

/// A case's return, read with the line's form names as given.
fn read_with(name: &str, form_names: &[&str]) -> String {
    let dir = cases().join(name);
    let doc = json::parse(&std::fs::read(dir.join("FACTS.json")).expect("FACTS.json")).expect("a facts document");
    let Value::Arr(facts) = doc else { panic!("a list of facts") };
    let changes = std::fs::read_to_string(dir.join("CHANGES.txt")).expect("CHANGES.txt");
    let w2b: Vec<&str> = STDLIB_W2B.iter().map(|(a, _)| *a).collect();
    let places = [("app/main.py", handler_line(&changes))];
    let lists =
        Lists { w2b: &w2b, registration: &["Depends"], read_places: &places, paths: &["app/main.py"], form_names };
    let id = credited(&facts);
    let (s, h) = match (stores(&facts, &id, &lists), handings(&facts, &id, &lists)) {
        (Ok(s), Ok(h)) => (s, h),
        (s, h) => {
            let s = if s.is_ok() { "stores read" } else { "stores unread" };
            let h = if h.is_ok() { "handings read" } else { "handings unread" };
            return format!("{name}: {s} | {h}");
        }
    };
    let s = if s.is_empty() {
        "stores none".to_string()
    } else {
        s.iter()
            .map(|x| {
                let mut m = Vec::new();
                for (on, w) in [(x.w2a, "W2a"), (x.w2b, "W2b"), (x.w3, "W3"), (x.rebind, "REBIND")] {
                    if on {
                        m.push(w);
                    }
                }
                let marks = if m.is_empty() { "none".to_string() } else { m.join(",") };
                format!("{} {}:{} root={} attr={} marks={}", if x.delete { "del" } else { "store" }, x.path, x.line,
                        x.root.word(), x.attribute, marks)
            })
            .collect::<Vec<_>>()
            .join("; ")
    };
    let h = if h.is_empty() {
        "handings none".to_string()
    } else {
        h.iter().map(|x| format!("handing {}:{} form={}", x.path, x.line, x.form.word())).collect::<Vec<_>>().join("; ")
    };
    format!("{name}: {s} | {h}")
}

#[test]
fn every_case_reads_as_written() {
    let expected = std::fs::read_to_string(cases().join("EXPECTED.txt")).expect("EXPECTED.txt");
    let amended = std::fs::read_to_string(cases().join("EXPECTED-AMENDED.txt")).expect("EXPECTED-AMENDED.txt");
    let mut wrong = Vec::new();
    let mut n = 0;
    for line in expected.lines() {
        let line = match line.split_once(": ") {
            Some((name, _)) => amended.lines().find(|l| l.starts_with(&format!("{name}: "))).unwrap_or(line),
            None => line,
        };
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
    assert_eq!(n, 23, "every case is read");
    assert!(wrong.is_empty(), "{}", wrong.join("\n"));
}

/// The form's names the rebind mark's cases are read with (EXPECTED-REBIND.txt).
const FORM_NAMES: [&str; 6] = ["Depends", "HTTPException", "Request", "FastAPI", "app", "guard"];

#[test]
fn every_rebind_case_reads_as_written() {
    let expected = std::fs::read_to_string(cases().join("EXPECTED-REBIND.txt")).expect("EXPECTED-REBIND.txt");
    let mut wrong = Vec::new();
    let mut n = 0;
    for line in expected.lines() {
        let Some((name, _)) = line.split_once(": ") else { continue };
        if name.contains(' ') || !cases().join(name).is_dir() {
            continue;
        }
        n += 1;
        let got = read_with(name, &FORM_NAMES);
        println!("{got}");
        if got != line {
            wrong.push(format!("expected {line}\n     got {got}"));
        }
    }
    assert_eq!(n, 6, "every rebind case is read");
    assert!(wrong.is_empty(), "{}", wrong.join("\n"));
}
