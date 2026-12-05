//! Planted tables of the rule on a line reached past a line that tests a membership or a copy (admit.rs,
//! `line_past`), each loaded whole through the load (`eval::load`), its refusal's line or `loaded` printed and held to
//! the line written here. The file asks nothing of admit.rs but the load, so the same file runs at the base (as a
//! scratch copy) and at the head, and the two prints are compared byte for byte. The kinds and words files are the
//! tree's own line-order case's (kernel/cases/line-order), read at run time from the crate's folder; each plant puts
//! its own table in the first rule of that case's rules file.

use crate::eval::kinds::Entry;
use crate::json::{self, Value};

const CASE: &str = "cases/line-order";

fn entry(name: &str) -> Entry {
    let bytes = std::fs::read(format!("{CASE}/{name}")).expect("a file of the line-order case");
    Entry { sha256: crate::sha256::hex(&bytes), bytes, open_to_served: true }
}

/// The case's rules file with the first rule's table rows put as `rows`, a JSON list of lines written as
/// `(word, [(operand, literal), ...])`.
fn rules_with(lines: &[(&str, &[(&str, &str)])]) -> Vec<u8> {
    let raw = std::fs::read(format!("{CASE}/RULES-LL_holds_plain.json")).expect("the case's rules");
    let mut doc: Value = json::parse(&raw).expect("the case's rules read");
    let rows: Vec<Value> = lines
        .iter()
        .enumerate()
        .map(|(i, (word, when))| {
            let when: Vec<Value> = when
                .iter()
                .map(|(n, v)| {
                    Value::Obj(vec![
                        ("kind".to_string(), Value::Str("literal".to_string())),
                        ("field".to_string(), Value::Obj(vec![("name".to_string(), Value::Str(n.to_string()))])),
                        ("value".to_string(), Value::Str(v.to_string())),
                    ])
                })
                .collect();
            Value::Obj(vec![
                ("rank".to_string(), Value::Int((i + 1).to_string())),
                ("when".to_string(), Value::Arr(when)),
                ("outcome".to_string(), Value::Str("selection".to_string())),
                ("reason_ref".to_string(), Value::Str(word.to_string())),
            ])
        })
        .collect();
    let Value::Arr(rules) = &mut doc else { panic!("the case's rules are a list") };
    let Value::Obj(rule) = &mut rules[0] else { panic!("a rule is an object") };
    let (_, Value::Obj(params)) = rule.iter_mut().find(|(k, _)| k == "parameters").expect("parameters") else { panic!("parameters") };
    let (_, table) = params.iter_mut().find(|(k, _)| k == "table").expect("table");
    *table = Value::Obj(vec![("rows".to_string(), Value::Arr(rows))]);
    json::ordered(&doc)
}

fn load_line(kinds: &str, rules: &[u8]) -> String {
    let list = vec![entry(kinds), entry("KINDS-ANSWERS-LL_holds_plain.json")];
    let words = vec![entry("WORDS-LL_holds_plain.json")];
    match crate::eval::load(&list, &words, true, rules) {
        Ok(_) => "loaded".to_string(),
        Err(r) => r.line(),
    }
}

const MEMBER: &str = "a line whose word reads holds, disproven or none is reached past a line that tests a membership whose list declares a whole word, and the table's text does not show the line sound";
const COPY: &str = "a line whose word reads holds, disproven or none is reached past a line that tests a copy by part of the identity that owes its list's whole, and the table's text does not show the line sound";

fn refused(row: usize, way: &str) -> String {
    format!("eval: refused: row 0 (lr), column parameters: table row {row}: {way}")
}

const LL: &str = "KINDS-FACTS-LL_holds_plain.json";
const LC: &str = "KINDS-FACTS-LC_holds_plain.json";

/// (name, kinds file, the table, the line expected).
fn plants() -> Vec<(&'static str, &'static str, Vec<(&'static str, &'static [(&'static str, &'static str)])>, String)> {
    vec![
        // refused by (c) at a late line: rows 1 and 2 are shown sound by two literals of `flavor`; row 3 is not
        ("c_late", LL, vec![
            ("fails", &[("m", "in"), ("flavor", "a")]),
            ("holds", &[("flavor", "b")]),
            ("sound", &[("flavor", "b"), ("n_read", "complete")]),
            ("holds", &[("n_read", "unread")]),
            ("not_observed", &[]),
        ], refused(3, MEMBER)),
        // a guard line for m's list stands only below the line
        ("guard_below", LL, vec![
            ("fails", &[("m", "in")]),
            ("holds", &[("flavor", "a")]),
            ("not_observed", &[("m_read", "unread")]),
        ], refused(1, MEMBER)),
        // admitted only by (d): the guard stands above; without it (c) and (e) fail
        ("d_only", LL, vec![
            ("not_observed", &[("m_read", "unread")]),
            ("fails", &[("m", "in")]),
            ("holds", &[("flavor", "a")]),
        ], "loaded".to_string()),
        // the same table without its guard: refused
        ("d_only_unguarded", LL, vec![
            ("fails", &[("m", "in")]),
            ("holds", &[("flavor", "a")]),
        ], refused(1, MEMBER)),
        // admitted only by (e): the earlier line reads the later line's own word
        ("e_only", LL, vec![
            ("holds", &[("m", "in")]),
            ("holds", &[("flavor", "a")]),
        ], "loaded".to_string()),
        // a non-binding line that tests m is kept for the lines below it
        ("kept_from_non_binding", LL, vec![
            ("not_observed", &[("m", "in")]),
            ("holds", &[("flavor", "a")]),
        ], refused(1, MEMBER)),
        // a copy lookup: refused by its own way
        ("copy", LC, vec![
            ("fails", &[("c", "p"), ("c_read", "complete")]),
            ("holds", &[("flavor", "a")]),
            ("not_observed", &[]),
        ], refused(1, COPY)),
        // a copy lookup, the later line testing the copy too (b): admitted
        ("copy_b", LC, vec![
            ("fails", &[("c", "p"), ("c_read", "complete")]),
            ("holds", &[("c", "q"), ("c_read", "complete")]),
        ], "loaded".to_string()),
        // a member lookup, the later line testing it at its some word (b): admitted
        ("member_b", LL, vec![
            ("fails", &[("m", "in")]),
            ("holds", &[("m", "in"), ("flavor", "a")]),
        ], "loaded".to_string()),
        // a member lookup, (c) by the other membership: the later line tests y at its some word, the earlier at its
        // none word (with y's whole, so the none rule is met)
        ("member_c_other", LL, vec![
            ("fails", &[("m", "in"), ("y", "out"), ("n_read", "complete")]),
            ("holds", &[("y", "in")]),
        ], "loaded".to_string()),
        // two refusals in one table, the first named
        ("two_refusals", LL, vec![
            ("fails", &[("m", "in")]),
            ("not_observed", &[]),
            ("holds", &[("flavor", "a")]),
            ("sound", &[("flavor", "b")]),
        ], refused(2, MEMBER)),
        // two bound lookups refuse one line: the first in the lookups' order (the copy) is named
        ("two_ways_one_line", LC, vec![
            ("fails", &[("c", "p"), ("c_read", "complete"), ("m", "in")]),
            ("holds", &[("flavor", "a")]),
        ], refused(1, COPY)),
    ]
}

#[test]
fn line_past_planted() {
    let mut differ: Vec<String> = Vec::new();
    for (name, kinds, table, want) in plants() {
        let got = load_line(kinds, &rules_with(&table));
        println!("PLANTED {name}: {got}");
        if got != want {
            differ.push(format!("{name}: expected {want}, got {got}"));
        }
    }
    assert!(differ.is_empty(), "planted tables differ:\n{}", differ.join("\n"));
}
