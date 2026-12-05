//! The withheld text at a lookup key, its own tests: the test on texts (`is_withheld_text`), the asker's side
//! (`left_null`), and the print of the set the test takes off a text's two ends. The fill's planted documents stand in
//! kernel/cases/member-way and kernel/cases/copy-count-ways.

use super::{is_withheld_text, left_null, Left, Member, Way};
use crate::eval::types::{Fact, FactValue, Status};

const MARK: &str = "<withheld: structured value>";

/// The texts of the model's own test of texts, each with the word the test gives it.
#[test]
fn withheld_texts() {
    let read = |s: &str, want: bool| assert_eq!(is_withheld_text(s), want, "{s:?}");
    read(MARK, true);
    read("<withheld option>", true);
    read("[collect_pg: withheld]", true);
    read("<withheld>", true);
    read(&format!(" \t\n\r{MARK} \t\n\r"), true);
    read(&format!("\u{a0}{MARK}"), true);
    read(&format!("\u{1c}{MARK}"), true);
    read(&format!("\u{1f}{MARK}"), true);
    read(&format!("\u{200b}{MARK}"), false);
    read("key1", false);
    read("withheld", false);
    read("", false);
}

fn ask(cve: &str) -> Fact {
    Fact {
        id: "a1".to_string(),
        kind: "wk.ask".to_string(),
        status: Status::Known,
        reason: None,
        certificate: None,
        evidence: Vec::new(),
        producer: "plant".to_string(),
        values: vec![("cve".to_string(), FactValue::Str(cve.to_string()))],
    }
}

/// The asker's side alone: true where the asker's key is the withheld text, false for a name.
#[test]
fn asker_side() {
    let m = Member {
        name: "wk_listed".to_string(),
        way: Way::Member,
        in_kind: "wk.in".to_string(),
        key: vec![(Left::Operand("cve".to_string()), "cve".to_string())],
        some: "listed".to_string(),
        none: "unlisted".to_string(),
        whole: None,
    };
    assert!(left_null(&ask(MARK), &m));
    assert!(!left_null(&ask("key1"), &m));
}

/// THE SET's PRINT: every `char` from U+0000 to U+10FFFF that the test takes off a text's ends, found as the chars
/// before the marker the test reads withheld, printed on one line of code points. The model's list is held to it; it
/// holds no U+200B, the planted fault of the set.
#[test]
fn trimmed_set() {
    let set: Vec<char> = (0u32..=0x10FFFF)
        .filter_map(char::from_u32)
        .filter(|c| is_withheld_text(&format!("{c}{MARK}")))
        .collect();
    let line: Vec<String> = set.iter().map(|c| format!("U+{:04X}", *c as u32)).collect();
    println!("WITHHELD-TRIM-SET {} {}", set.len(), line.join(" "));
    assert!(!set.contains(&'\u{200b}'), "U+200B is in the trimmed set");
}
