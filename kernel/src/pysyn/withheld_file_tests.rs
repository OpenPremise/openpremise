//! The one answer to "does this fact stand in the document?" (shape.rs, `stands`), held at the two makers that name
//! a fact of one of the shape maker's fourteen kinds by an id they build from a node of a file rather than by a
//! handed fact: the dynamic sites' `target` (a `syn.reference`; dynamic.rs, `dynamic_least_set`) and the binding's
//! `statement` (a `syn.statement`; bindings.rs, `bindings_source`). Each is handed one parsed file, `app/m.py`, a
//! binding of `x` and a `delattr` call on it, and a made list that holds either nothing, or the shape maker's own
//! facts of the file (shape.rs, `make`, run over the same input), alone or beside ONE planted gap. With the fact
//! absent from the made list the operand is null; present, it is named: alone, beside a gap of the depth cap for the
//! same path (the gap the shape maker itself writes beside facts it writes, extent file, withholding
//! `syn.enclosure`), and beside a gap of extent input withholding the named kind. The input-extent gap is planted
//! under a construct the outcome maker's rule (outcome.rs, `input_gap`) does not read, so the makers still write
//! their facts and the operand is what is held. Each test is one maker and one case.

use std::path::PathBuf;

use crate::eval::kinds::{self, Entry, KindList};
use crate::json::Value;
use crate::trunk::declared_form::Notes;
use crate::trunk::step::{Caps, Entries, Handed, Input, Made, Member, Optional, PyFile, PyInput, Status};

const PATH: &str = "app/m.py";

/// The file's bytes are 22: `x = 1`, a newline, the call of `delattr` on `x` with the text `a`, a newline.
const SNAPSHOT: &str = r#"{"schema":"assure.py-ast-snapshot/v2","python":"3.14.8","python_implementation":"CPython","files":{"requirements.txt":{"bytes":14,"sha256":"193367d574a9b22c861b0b1a2f39cd500ad17be572866f60b7809879554f582e","content_b64":"ZGphbmdvPT01LjIuNwo="},"app/__init__.py":{"bytes":0,"sha256":"e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855","content_b64":"","tree":{"_type":"Module","body":[],"type_ignores":[]},"logical_line_starts":[],"outcome":{"word":"accepted","line":null,"col":null,"warnings":0}},"app/m.py":{"bytes":22,"sha256":"c5abdd3047e620a986132d27851b2f987e7b845dbe0c3d5c8ca5b11930a61b19","content_b64":"eCA9IDEKZGVsYXR0cih4LCAiYSIpCg==","tree":{"_type":"Module","body":[{"_type":"Assign","targets":[{"_type":"Name","id":"x","ctx":{"_type":"Store"},"lineno":1,"col_offset":0,"end_lineno":1,"end_col_offset":1}],"value":{"_type":"Constant","value":1,"kind":null,"lineno":1,"col_offset":4,"end_lineno":1,"end_col_offset":5},"type_comment":null,"lineno":1,"col_offset":0,"end_lineno":1,"end_col_offset":5},{"_type":"Expr","value":{"_type":"Call","func":{"_type":"Name","id":"delattr","ctx":{"_type":"Load"},"lineno":2,"col_offset":0,"end_lineno":2,"end_col_offset":7},"args":[{"_type":"Name","id":"x","ctx":{"_type":"Load"},"lineno":2,"col_offset":8,"end_lineno":2,"end_col_offset":9},{"_type":"Constant","value":"a","kind":null,"lineno":2,"col_offset":11,"end_lineno":2,"end_col_offset":14}],"keywords":[],"lineno":2,"col_offset":0,"end_lineno":2,"end_col_offset":15},"lineno":2,"col_offset":0,"end_lineno":2,"end_col_offset":15}],"type_ignores":[]},"logical_line_starts":[[1,0],[2,0]],"outcome":{"word":"accepted","line":null,"col":null,"warnings":0}}},"files_path_form":[],"walk_left_out":{"symlinks":0,"under_pycache":0,"not_regular":0,"folders_with_no_listed_file":0}}"#;

const DECLARATION: &str = r#"{"schema": "assure.identity.declaration/v1", "id": "case-withheld-file", "stack": "python/django", "app_roots": ["app"], "credentials": "none", "libraries": [{"name": "django", "version": "5.2.7", "lock_locator": "requirements.txt:1"}], "interpreter_release": "3.14.8", "config_surfaces": [], "public_routes": [], "excluded_dispatchers": [], "import_roots": ["."]}"#;

fn root() -> PathBuf {
    PathBuf::from(std::env::var_os("CARGO_MANIFEST_DIR").expect("CARGO_MANIFEST_DIR is not set; run the tests under cargo"))
}

/// The tree's three vocabulary files, checked as one list.
fn kinds() -> KindList {
    let mut entries = Vec::new();
    for name in ["SYN-KINDS.json", "TRUNK-KINDS.json", "PYSYN-KINDS.json"] {
        let bytes = std::fs::read(root().join("vocab").join(name)).expect("a vocabulary file");
        entries.push(Entry { sha256: crate::sha256::hex(&bytes), bytes, open_to_served: true });
    }
    kinds::check(&entries).map_err(|r| r.line()).expect("the vocabulary list")
}

fn input() -> Input {
    let loaded = crate::k2::load(SNAPSHOT.as_bytes(), DECLARATION.as_bytes()).map_err(|f| f.0).expect("the load");
    let file = |p: &str| PyFile {
        path: Some(p.to_string()),
        path_byte_count: p.len() as u64,
        path_sha256: crate::sha256::hex(p.as_bytes()),
        word: "accepted".to_string(),
        line: None,
        col: None,
        warnings: 0,
    };
    Input::Py(PyInput {
        files: vec![file("app/__init__.py"), file(PATH)],
        loaded,
        declaration: DECLARATION.as_bytes().to_vec(),
        declaration_made: DECLARATION.as_bytes().to_vec(),
        declaration_notes: Notes::default(),
        tables: Default::default(),
        record: Optional::NotHanded,
        pinned_interpreter_release: Optional::NotHanded,
        entries: Entries::NotHanded,
        walk_left_out: Member::NotHanded,
    })
}

fn decl_names(kinds: &KindList, kind: &str) -> Vec<String> {
    let k = kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == kind).expect("a declared kind");
    k.operands.iter().map(|o| o.name.clone()).filter(|n| !(kind == "syn.gap" && n == "index")).collect()
}

/// The one planted gap: its construct, its extent, the path it withholds and the kind.
fn gap(kinds: &KindList, construct: &str, extent: &str, path: Option<&str>, kind: &str) -> Made {
    let s = |x: &str| Value::Str(x.to_string());
    let values = decl_names(kinds, "syn.gap")
        .iter()
        .map(|n| match n.as_str() {
            "construct" => s(construct),
            "withholds_kind" => s(kind),
            "extent" => s(extent),
            "withholds_path" => path.map(s).unwrap_or(Value::Null),
            "gap_reason" => s(if extent == "input" { "bound_exhausted" } else { "unread" }),
            "language" => s("python"),
            _ => Value::Null,
        })
        .collect();
    Made { kind: "syn.gap".to_string(), status: Status::Known, values }
}

/// The value of one operand of every fact of one kind the step wrote, in its order.
fn operand(kinds: &KindList, out: &[Made], kind: &str, name: &str) -> Vec<Value> {
    let i = decl_names(kinds, kind).iter().position(|n| n == name).expect("a declared operand");
    out.iter().filter(|m| m.kind == kind).map(|m| m.values[i].clone()).collect()
}

/// The shape maker's own facts of the input, as it writes them where the caps hand it its depth.
fn shaped(kinds: &KindList, input: &Input) -> Vec<Made> {
    let caps = Caps::from([("syn.enclosure_depth".to_string(), 32)]);
    let h = Handed { input, kinds, caps: &caps, made: &[], prepared: &[] };
    let out = super::shape::make(&h).map_err(|_| "a stop").expect("the shape maker");
    assert!(out.iter().any(|m| m.kind == "syn.reference") && out.iter().any(|m| m.kind == "syn.statement"));
    out
}

/// The made list of a case: nothing (`present` false), or the shape maker's facts, with the gap planted after them.
fn made(kinds: &KindList, input: &Input, present: bool, planted: Option<Made>) -> Vec<Made> {
    let mut made = if present { shaped(kinds, input) } else { Vec::new() };
    made.extend(planted);
    made
}

/// The `target` of every site the dynamic sites' second entry writes, handed the case's made list.
fn target(present: bool, planted: impl Fn(&KindList) -> Option<Made>) -> Vec<Value> {
    let kinds = kinds();
    let input = input();
    let caps = Caps::new();
    let made = made(&kinds, &input, present, planted(&kinds));
    let h = Handed { input: &input, kinds: &kinds, caps: &caps, made: &made, prepared: &[] };
    let sites = super::dynamic::dynamic_least_set(&h).map_err(|_| "a stop").expect("the dynamic sites' step");
    operand(&kinds, &sites, "syn.dynamic_site", "target")
}

/// The `statement` of every binding the bindings' first entry writes, handed the case's made list.
fn statement(present: bool, planted: impl Fn(&KindList) -> Option<Made>) -> Vec<Value> {
    let kinds = kinds();
    let input = input();
    let caps = Caps::new();
    let made = made(&kinds, &input, present, planted(&kinds));
    let h = Handed { input: &input, kinds: &kinds, caps: &caps, made: &made, prepared: &[] };
    let bindings = super::bindings::bindings_source(&h).map_err(|_| "a stop").expect("the bindings' step");
    operand(&kinds, &bindings, "syn.binding", "statement")
}

fn all_named(v: &[Value]) -> bool {
    !v.is_empty() && v.iter().all(|x| matches!(x, Value::Str(_)))
}

fn all_null(v: &[Value]) -> bool {
    !v.is_empty() && v.iter().all(|x| matches!(x, Value::Null))
}

fn none(_: &KindList) -> Option<Made> {
    None
}

/// The depth cap's gap as the shape maker writes it: extent file, this path, withholding `syn.enclosure`.
fn cap_reached(k: &KindList) -> Option<Made> {
    Some(gap(k, "pysyn.cap_reached", "file", Some(PATH), "syn.enclosure"))
}

/// A gap of extent input withholding the kind the operand names, one of the fourteen.
fn input_gap(kind: &'static str) -> impl Fn(&KindList) -> Option<Made> {
    move |k| Some(gap(k, "pysyn.value_over_bound", "input", None, kind))
}

// (i) the named fact absent from the made list: null

#[test]
fn target_absent_from_made_is_null() {
    let t = target(false, none);
    assert!(all_null(&t), "target {t:?}");
}

#[test]
fn statement_absent_from_made_is_null() {
    let s = statement(false, none);
    assert!(all_null(&s), "statement {s:?}");
}

// (ii) present: named

#[test]
fn target_present_in_made_is_named() {
    let t = target(true, none);
    assert!(all_named(&t), "target {t:?}");
}

#[test]
fn statement_present_in_made_is_named() {
    let s = statement(true, none);
    assert!(all_named(&s), "statement {s:?}");
}

// (iii) present beside the depth cap's gap for the same path: named, since the fact stands

#[test]
fn target_present_beside_a_cap_reached_gap_is_named() {
    let t = target(true, cap_reached);
    assert!(all_named(&t), "target {t:?}");
}

#[test]
fn statement_present_beside_a_cap_reached_gap_is_named() {
    let s = statement(true, cap_reached);
    assert!(all_named(&s), "statement {s:?}");
}

// (iv) present beside a gap of extent input withholding the named kind: named, since the fact stands

#[test]
fn target_present_beside_an_input_gap_is_named() {
    let t = target(true, input_gap("syn.reference"));
    assert!(all_named(&t), "target {t:?}");
}

#[test]
fn statement_present_beside_an_input_gap_is_named() {
    let s = statement(true, input_gap("syn.statement"));
    assert!(all_named(&s), "statement {s:?}");
}
