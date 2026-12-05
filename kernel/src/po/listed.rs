//! THE WHOLE-LIST READING, one for every family whose list must be read whole: the collector's own word for a
//! section of the snapshot, read from the side file's `entries` and AGAINST the list the snapshot holds for it. A list
//! reads whole only on the collector's word: silence is never whole.
//!
//! `word(sidecar, key, count)`, the first that applies: `entries_unread` where the side file is not handed, does not
//! read as a JSON object, or its `entries` is absent or no list; `not_listed` where no item of `entries` is an object
//! whose `key` is the text `key`; `twice` where two or more are; then of that one item: its `status` where it is one
//! of `declared_absent`, `unreadable`, `missing` or `unsupported`, and `other` where it is absent, null, no text or any
//! other text than these and `observed` and `observed_empty`; then THE PAIR: `empty_beside_rows` where the status is
//! `observed_empty` and the list holds a row; `observed_beside_none` where the status is `observed` and the list holds
//! none; then THE ROWS: `rows_absent` where the item holds no `rows` (the collector at the one admitted sum always
//! writes it); `rows_differ` where it is null or not a whole number as written equal to the list's count; else
//! `whole`.
//!
//! THE ONE DECISION (`decide`) is shared by every family that reads a list whole: this module's `word`, the access
//! lists' `listed`, the gated sections' `entries_word` (section_read.rs), the relation family's `list_word`, the
//! schemas' `list_word` and the role list's `roles_whole` (mod.rs). Each says it in its own words.
//!
//! Only `whole` reads the list whole. Each family's maker reads its own section's gate first (the snapshot's words)
//! and this reading after it, so its list word is the gate's word where the snapshot is not read, this word where the
//! collector's is not whole, and the family's own whole word else. The memberships by name and the policies read
//! it after their view word (mod.rs, `pair_list_word`).

use super::{Node, get};

/// The word that reads the list whole.
pub(super) const WHOLE: &str = "whole";

/// Every word of `word` but `WHOLE`, in the order the reading tries them (the status words in the side file's order).
#[cfg(test)]
pub(super) const NOT_WHOLE: [&str; 12] = [
    "entries_unread",
    "not_listed",
    "twice",
    "declared_absent",
    "unreadable",
    "missing",
    "unsupported",
    "other",
    "empty_beside_rows",
    "observed_beside_none",
    "rows_differ",
    "rows_absent",
];

/// The collector's word for the section `key` beside the snapshot's list of `count` rows (the module's head says how):
/// the one decision (`decide`) in this module's words.
pub(super) fn word(sidecar: Option<&[(String, Node)]>, key: &str, count: usize) -> &'static str {
    match decide(sidecar, key, count) {
        Decision::EntriesUnread => "entries_unread",
        Decision::NotListed => "not_listed",
        Decision::Twice => "twice",
        Decision::Status(s) => s,
        Decision::Other => "other",
        Decision::EmptyBesideRows => "empty_beside_rows",
        Decision::ObservedBesideNone => "observed_beside_none",
        Decision::RowsAbsent => "rows_absent",
        Decision::RowsNull | Decision::RowsNotCount | Decision::RowsDiffer => "rows_differ",
        Decision::Whole(_) => WHOLE,
    }
}

/// THE ONE DECISION of a list whole, used by every family (COMMON rules 1, 8 and 9 and the role list's rows): the
/// first that applies of the side file's item keyed `key` beside the snapshot's list of `count` rows. Each family
/// says it in its own words; the decision is this one function's.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(super) enum Decision {
    /// The side file not handed, no JSON object, or its `entries` absent or no list.
    EntriesUnread,
    /// No item of `entries` is an object keyed `key`.
    NotListed,
    /// Two or more are.
    Twice,
    /// The item's status is one of `declared_absent`, `unreadable`, `missing` or `unsupported`.
    Status(&'static str),
    /// The item's status is absent, null, no text or any other text.
    Other,
    /// `observed_empty` beside a list holding a row.
    EmptyBesideRows,
    /// `observed` beside a list holding none.
    ObservedBesideNone,
    /// The item holds no `rows` (the collector at the one admitted sum always writes it).
    RowsAbsent,
    /// The item's `rows` is null.
    RowsNull,
    /// The item's `rows` is no whole number as written.
    RowsNotCount,
    /// The item's `rows` is a whole number unequal to the list's count.
    RowsDiffer,
    /// Whole: `observed` beside rows or `observed_empty` beside none, `rows` the count; the status that made it so.
    Whole(&'static str),
}

/// The one decision (`Decision`) for the section `key` beside the snapshot's list of `count` rows.
pub(super) fn decide(sidecar: Option<&[(String, Node)]>, key: &str, count: usize) -> Decision {
    let entries = match sidecar.and_then(|s| get(s, "entries")) {
        Some(Node::Arr(a)) => a,
        _ => return Decision::EntriesUnread,
    };
    let items: Vec<&Vec<(String, Node)>> = entries
        .iter()
        .filter_map(|e| match e {
            Node::Obj(m) if get(m, "key").and_then(Node::as_str) == Some(key) => Some(m),
            _ => None,
        })
        .collect();
    let item = match items.as_slice() {
        [] => return Decision::NotListed,
        [one] => *one,
        _ => return Decision::Twice,
    };
    let status = match get(item, "status").and_then(Node::as_str) {
        Some("observed") => "observed",
        Some("observed_empty") => "observed_empty",
        Some("declared_absent") => return Decision::Status("declared_absent"),
        Some("unreadable") => return Decision::Status("unreadable"),
        Some("missing") => return Decision::Status("missing"),
        Some("unsupported") => return Decision::Status("unsupported"),
        _ => return Decision::Other,
    };
    match (status, count) {
        ("observed_empty", n) if n > 0 => return Decision::EmptyBesideRows,
        ("observed", 0) => return Decision::ObservedBesideNone,
        _ => {}
    }
    match get(item, "rows") {
        None => Decision::RowsAbsent,
        Some(Node::Null) => Decision::RowsNull,
        Some(Node::Num(t)) if !t.is_empty() && t.bytes().all(|b| b.is_ascii_digit()) => {
            if t.parse::<usize>().ok() == Some(count) { Decision::Whole(status) } else { Decision::RowsDiffer }
        }
        Some(_) => Decision::RowsNotCount,
    }
}

/// For the planted tests of a maker's snapshot reading: a side file whose `entries` give the collector's whole word for
/// each section of `keys` the planted snapshot holds as a list (`observed` beside rows, `observed_empty` beside none,
/// `rows` its count); none where the snapshot does not read as a JSON object. The whole-list cases themselves are
/// planted in whole_list_tests.rs.
#[cfg(test)]
pub(super) fn whole_side(snapshot: Option<&str>, keys: &[&str]) -> Option<String> {
    let s = super::object(&crate::trunk::step::Optional::Handed(snapshot?.as_bytes().to_vec()))?;
    let items: Vec<String> = keys
        .iter()
        .filter_map(|k| match get(&s, k) {
            Some(Node::Arr(a)) => {
                let status = if a.is_empty() { "observed_empty" } else { "observed" };
                Some(format!(r#"{{"key":"{k}","status":"{status}","rows":{}}}"#, a.len()))
            }
            _ => None,
        })
        .collect();
    Some(format!(r#"{{"entries":[{}]}}"#, items.join(",")))
}

/// For the planted tests written before the rows rule: the side file `side` with `rows` the snapshot's count added to
/// each item written exactly `{"key":K,"status":S}` (S `observed` or `observed_empty`) whose key K the snapshot holds
/// as a list. An item that carries `rows`, or is written in any other form, is left as it is.
#[cfg(test)]
pub(super) fn with_rows(snapshot: &str, side: &str) -> String {
    let Some(s) = super::object(&crate::trunk::step::Optional::Handed(snapshot.as_bytes().to_vec())) else {
        return side.to_string();
    };
    let mut out = side.to_string();
    for (k, v) in &s {
        if let Node::Arr(a) = v {
            for status in ["observed", "observed_empty"] {
                let bare = format!(r#"{{"key":"{k}","status":"{status}"}}"#);
                let counted = format!(r#"{{"key":"{k}","status":"{status}","rows":{}}}"#, a.len());
                out = out.replace(&bare, &counted);
            }
        }
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    /// The side file of the given `entries` items' text, read as the makers read it.
    fn side(items: &str) -> Vec<(String, Node)> {
        let text = format!(r#"{{"entries":[{items}]}}"#);
        super::super::object(&crate::trunk::step::Optional::Handed(text.into_bytes())).expect("an object")
    }

    fn of(items: &str, count: usize) -> &'static str {
        word(Some(&side(items)), "pg_settings", count)
    }

    #[test]
    fn every_word_is_reached_in_its_order() {
        assert_eq!(word(None, "pg_settings", 1), "entries_unread");
        let not_list = super::super::object(&crate::trunk::step::Optional::Handed(br#"{"entries":{}}"#.to_vec()));
        assert_eq!(word(not_list.as_deref(), "pg_settings", 1), "entries_unread");
        assert_eq!(of("", 1), "not_listed");
        assert_eq!(of(r#"{"key":"functions","status":"observed"},"pg_settings""#, 1), "not_listed");
        assert_eq!(of(r#"{"key":"pg_settings","status":"observed"},{"key":"pg_settings","status":"observed"}"#, 1), "twice");
        for s in ["declared_absent", "unreadable", "missing", "unsupported"] {
            assert_eq!(of(&format!(r#"{{"key":"pg_settings","status":"{s}","rows":1}}"#), 1), s);
        }
        assert_eq!(of(r#"{"key":"pg_settings","status":"Observed"}"#, 1), "other");
        assert_eq!(of(r#"{"key":"pg_settings","status":null}"#, 1), "other");
        assert_eq!(of(r#"{"key":"pg_settings"}"#, 1), "other");
        // the two crossed pairs
        assert_eq!(of(r#"{"key":"pg_settings","status":"observed_empty","rows":0}"#, 2), "empty_beside_rows");
        assert_eq!(of(r#"{"key":"pg_settings","status":"observed","rows":0}"#, 0), "observed_beside_none");
        // the rows differing, or not a count
        assert_eq!(of(r#"{"key":"pg_settings","status":"observed","rows":3}"#, 2), "rows_differ");
        assert_eq!(of(r#"{"key":"pg_settings","status":"observed","rows":"2"}"#, 2), "rows_differ");
        assert_eq!(of(r#"{"key":"pg_settings","status":"observed","rows":2.0}"#, 2), "rows_differ");
        assert_eq!(of(r#"{"key":"pg_settings","status":"observed_empty","rows":1}"#, 0), "rows_differ");
        // the whole pairs
        assert_eq!(of(r#"{"key":"pg_settings","status":"observed","rows":2}"#, 2), WHOLE);
        // the rows null or absent: not whole (the collector at the one admitted sum always writes them)
        assert_eq!(of(r#"{"key":"pg_settings","status":"observed","rows":null}"#, 2), "rows_differ");
        assert_eq!(of(r#"{"key":"pg_settings","status":"observed"}"#, 2), "rows_absent");
        assert_eq!(of(r#"{"key":"pg_settings","status":"observed_empty","rows":0}"#, 0), WHOLE);
        assert_eq!(of(r#"{"key":"pg_settings","status":"observed_empty"}"#, 0), "rows_absent");
        assert_eq!(NOT_WHOLE.len(), 12);
    }
}
