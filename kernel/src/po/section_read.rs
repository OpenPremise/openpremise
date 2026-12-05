//! The maker of po.section_read, THE SECTION GATE: one fact a section of the snapshot this folder gates (`SECTIONS`),
//! always written, keyed by the section's name. `word` says whether the section was read whole, the first that
//! applies, in the order of the served reader's gate:
//!
//! - for `collection`, an object: `absent` where the snapshot does not read as a JSON object or has no key
//!   `collection`; `not_object` where it is no object; `column_absent` where `role`, `privileges` or
//!   `unreadable_views` is absent; `column_null` where one of them is null; `views_not_list` where `unreadable_views`
//!   is no list; `role_not_name` where `role` is no text or the empty text; else `complete`.
//! - for every other section, a list of rows: `views_unknown` where the snapshot does not read as a JSON object, or
//!   `collection.unreadable_views` is absent or no list (an unknown list of views not read is not the empty list);
//!   `view_unreadable` where that list holds the text of the section's view; `major_not_read` where a column of the
//!   section is collected at some majors only and the major's word is not `observed`; `absent` where the snapshot has
//!   no key of the section's name; `not_list` where its value is no list; then, row by row in the list's order,
//!   `row_not_object` where a row is no object, `column_absent` where a column collected at the major is not a key of
//!   the row, `column_null` where such a column that is not nullable holds null; then `key_not_text` where a row's
//!   value at a column the catalog keeps unique is no text, and `key_not_unique` where two rows hold one text there;
//!   else `complete`. The `subscriptions` section reads as the empty list where the snapshot has no key
//!   `subscriptions` and its `subscriptions_observed` is the empty list (the served loader's rule).
//!
//! Where the snapshot's gate above reads a list section whole, the section reads whole ONLY ON THE COLLECTOR'S WORD:
//! the side file's `entries` holds exactly one object whose `key` is the text of the section's item (`ENTRY`: the
//! section's name, and `subscriptions_observed` for `subscriptions`), its `status` read AGAINST the list the snapshot
//! holds. The first that applies: `entries_unread` where the side file is not handed, does not read as a JSON object,
//! or its `entries` is absent or no list; `not_listed` where no item is keyed so; `twice` where two or more are; that
//! item's status where it is `declared_absent`, `unreadable`, `missing` or `unsupported`, and `other` where it is no
//! word of the collector's six; `observed_no_rows` where it is `observed` beside the empty list, `empty_beside_rows`
//! where it is `observed_empty` beside a list that holds a row (a crossed pair); `rows_differ` where the item has a
//! key `rows` whose value is not the whole number of the list's rows; else `complete`. Silence is never whole. An
//! item that is no object is no item of any section (as relation.rs `objects_word` reads them). The `collection`
//! object is the collector's own statement and has no item. No row of a list is skipped: a row the gate cannot read
//! is the section's word, never a row passed over.
//!
//! `rows` is `none` where the word is `complete` and the list holds no row, `some` where it is `complete` and holds
//! one or more (the `collection` object is one row), and `not_read` for every other word. Names are compared as
//! written: no letter case is folded and nothing is trimmed. The columns, nullability, majors, views and unique keys
//! are the served reader's table of what the collector writes, for these sections.

use super::Node;
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "po.section_read";

/// One column of a section: its name, whether a null in it is an observed null, and the first major it is collected
/// at (every column here is collected up to 18).
pub(super) struct Column(pub(super) &'static str, pub(super) bool, pub(super) u8);

/// A gated section: its name, the key of the collector's entries item for it (empty for `collection`, which has
/// none), the view its query reads first, its columns and the columns the catalog keeps unique.
pub(super) struct Section {
    pub(super) name: &'static str,
    pub(super) entry: &'static str,
    pub(super) view: &'static str,
    pub(super) columns: &'static [Column],
    pub(super) unique: &'static [&'static str],
}

pub(super) const C: bool = false;
pub(super) const N: bool = true;

/// The sections this folder gates, `collection` first, in the order of the facts.
const SECTIONS: &[Section] = &[
    Section { name: "collection", entry: "", view: "", columns: &[], unique: &[] },
    Section {
        name: "databases",
        entry: "databases",
        view: "pg_database",
        columns: &[
            Column("datname", C, 14),
            Column("owner", C, 14),
            Column("datallowconn", C, 14),
            Column("datistemplate", C, 14),
            Column("datacl", N, 14),
            Column("is_current", C, 14),
        ],
        unique: &["datname"],
    },
    Section {
        name: "replication_slots",
        entry: "replication_slots",
        view: "pg_replication_slots",
        columns: &[
            Column("slot_name", C, 14),
            Column("plugin", N, 14),
            Column("slot_type", C, 14),
            Column("database", N, 14),
            Column("temporary", C, 14),
            Column("active", C, 14),
            Column("wal_status", N, 14),
            Column("safe_wal_size", N, 14),
            Column("restart_lsn", N, 14),
        ],
        unique: &["slot_name"],
    },
    Section {
        name: "publications",
        entry: "publications",
        view: "pg_publication",
        columns: &[
            Column("pubname", C, 14),
            Column("pubowner", C, 14),
            Column("puballtables", C, 14),
            Column("pubinsert", C, 14),
            Column("pubupdate", C, 14),
            Column("pubdelete", C, 14),
            Column("pubtruncate", C, 14),
            Column("pubviaroot", C, 14),
        ],
        unique: &["pubname"],
    },
    Section {
        name: "subscriptions",
        entry: "subscriptions_observed",
        view: "pg_subscription",
        columns: &[
            Column("subname", C, 14),
            Column("subowner", C, 14),
            Column("subenabled", C, 14),
            Column("subconninfo", C, 14),
            Column("subslotname", N, 14),
            Column("subsynccommit", C, 14),
            Column("subpublications", C, 14),
            Column("database", N, 14),
            Column("subpasswordrequired", C, 16),
            Column("subrunasowner", C, 16),
        ],
        unique: &[],
    },
    Section {
        name: "subscription_rels",
        entry: "subscription_rels",
        view: "pg_subscription_rel",
        columns: &[Column("subname", C, 14), Column("relname", C, 14), Column("schema", C, 14), Column("srsubstate", C, 14)],
        unique: &[],
    },
    Section {
        name: "pg_settings",
        entry: "pg_settings",
        view: "pg_settings",
        columns: &[
            Column("name", C, 14),
            Column("setting", C, 14),
            Column("unit", N, 14),
            Column("source", C, 14),
            Column("sourcefile", N, 14),
            Column("sourceline", N, 14),
            Column("boot_val", N, 14),
            Column("reset_val", N, 14),
            Column("pending_restart", C, 14),
        ],
        unique: &["name"],
    },
];

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["section", "word", "rows"])?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let sidecar = super::object(&p.sidecar);
    let major = observed_major(p)?;
    Ok(SECTIONS
        .iter()
        .map(|s| {
            let word = gate(snapshot.as_deref(), sidecar.as_deref(), s, major.as_deref());
            Made {
                kind: KIND.to_string(),
                status: Status::Known,
                values: [s.name, word, rows_word(snapshot.as_deref(), s.name, word)]
                    .iter()
                    .map(|w| Value::Str(w.to_string()))
                    .collect(),
            }
        })
        .collect())
}

/// The major as a whole number where the major's word is `observed` (14 to 18); none otherwise. A stop of ours where
/// the rosters do not read (mod.rs, `major_read`).
pub(super) fn observed_major(p: &crate::trunk::step::PoInput) -> Result<Option<String>, crate::trunk::step::Stop> {
    let (word, text) = super::major_read(p)?;
    Ok(if word == "observed" { text } else { None })
}

/// The word of the named section (one of `SECTIONS`) beside the side file; `absent` for a name this folder does not
/// gate, which no caller hands.
pub(super) fn word_of(
    snapshot: Option<&[(String, Node)]>,
    sidecar: Option<&[(String, Node)]>,
    name: &str,
    major: Option<&str>,
) -> &'static str {
    SECTIONS.iter().find(|s| s.name == name).map_or("absent", |s| gate(snapshot, sidecar, s, major))
}

/// The words by which a section the snapshot holds whole is not read whole on the collector's entries item.
pub(super) const NOT_WHOLE: [&str; 13] = [
    "entries_unread",
    "not_listed",
    "twice",
    "declared_absent",
    "unreadable",
    "missing",
    "unsupported",
    "other",
    "observed_no_rows",
    "empty_beside_rows",
    "rows_differ",
    "keys_differ",
    "rows_absent",
];

/// The rows of a list section as the gate reads them, `subscriptions` folded from `subscriptions_observed` where the
/// served loader folds it; none where the snapshot holds no list there.
pub(super) fn rows<'a>(snapshot: Option<&'a [(String, Node)]>, name: &str) -> Option<&'a [Node]> {
    let s = snapshot?;
    match super::get(s, name) {
        Some(Node::Arr(a)) => Some(a),
        Some(_) => None,
        None if name == "subscriptions" => match super::get(s, "subscriptions_observed") {
            Some(Node::Arr(a)) if a.is_empty() => Some(a),
            _ => None,
        },
        None => None,
    }
}

fn rows_word(snapshot: Option<&[(String, Node)]>, name: &str, word: &str) -> &'static str {
    if word != "complete" {
        return "not_read";
    }
    if name == "collection" {
        return "some";
    }
    match rows(snapshot, name) {
        Some([]) => "none",
        Some(_) => "some",
        None => "not_read",
    }
}

pub(super) fn gate(snapshot: Option<&[(String, Node)]>, sidecar: Option<&[(String, Node)]>, s: &Section, major: Option<&str>) -> &'static str {
    let word = match snapshot_gate(snapshot, s, major) {
        "complete" if !s.entry.is_empty() => entries_word(sidecar, s.entry, rows(snapshot, s.name).map_or(0, <[Node]>::len)),
        word => word,
    };
    if word == "complete" && s.name == "subscriptions" && keys_differ(snapshot) {
        return "keys_differ";
    }
    word
}

/// Whether the snapshot holds both `subscriptions` and `subscriptions_observed` and they are not the same list: the
/// rows are read from the first while the collector's entries item is keyed by the second, so neither is read whole.
fn keys_differ(snapshot: Option<&[(String, Node)]>) -> bool {
    match (snapshot.and_then(|s| super::get(s, "subscriptions")), snapshot.and_then(|s| super::get(s, "subscriptions_observed"))) {
        (Some(a), Some(b)) => format!("{a:?}") != format!("{b:?}"),
        _ => false,
    }
}

/// THE COLLECTOR'S WORD for a list the snapshot holds whole with `count` rows (COMMON rules 1, 8 and 9, the module's
/// doc): `complete` only on one item keyed `entry` whose status and rows agree with the list.
fn entries_word(sidecar: Option<&[(String, Node)]>, entry: &str, count: usize) -> &'static str {
    use super::listed::Decision as D;
    match super::listed::decide(sidecar, entry, count) {
        D::Whole(_) => "complete",
        D::EntriesUnread => "entries_unread",
        D::NotListed => "not_listed",
        D::Twice => "twice",
        D::Status(w) => w,
        D::Other => "other",
        D::ObservedBesideNone => "observed_no_rows",
        D::EmptyBesideRows => "empty_beside_rows",
        D::RowsAbsent => "rows_absent",
        D::RowsNull | D::RowsNotCount | D::RowsDiffer => "rows_differ",
    }
}

fn snapshot_gate(snapshot: Option<&[(String, Node)]>, s: &Section, major: Option<&str>) -> &'static str {
    if s.name == "collection" {
        return collection(snapshot);
    }
    let views = match snapshot.and_then(|m| super::get(m, "collection")).and_then(|c| c.get("unreadable_views")) {
        Some(Node::Arr(a)) => a,
        _ => return "views_unknown",
    };
    if views.iter().any(|v| v.as_str() == Some(s.view)) {
        return "view_unreadable";
    }
    let by_major = s.columns.iter().any(|c| c.2 != 14);
    let major: Option<u8> = major.and_then(|m| m.parse().ok());
    if by_major && major.is_none() {
        return "major_not_read";
    }
    let snapshot = snapshot.unwrap_or(&[]);
    let folded = super::get(snapshot, s.name).is_none() && rows(Some(snapshot), s.name).is_some();
    if super::get(snapshot, s.name).is_none() && !folded {
        return "absent";
    }
    let Some(list) = rows(Some(snapshot), s.name) else { return "not_list" };
    let columns: Vec<&Column> = s.columns.iter().filter(|c| major.is_none_or(|m| c.2 <= m)).collect();
    for row in list {
        let Node::Obj(m) = row else { return "row_not_object" };
        for c in &columns {
            match super::get(m, c.0) {
                None => return "column_absent",
                Some(Node::Null) if !c.1 => return "column_null",
                _ => {}
            }
        }
    }
    let mut seen: Vec<Vec<&str>> = Vec::new();
    for row in list {
        let mut key = Vec::new();
        for k in s.unique {
            match row.get(k).and_then(Node::as_str) {
                Some(t) => key.push(t),
                None => return "key_not_text",
            }
        }
        if !key.is_empty() {
            if seen.contains(&key) {
                return "key_not_unique";
            }
            seen.push(key);
        }
    }
    "complete"
}

/// The word of the `collection` object.
fn collection(snapshot: Option<&[(String, Node)]>) -> &'static str {
    let block = match snapshot.and_then(|m| super::get(m, "collection")) {
        None => return "absent",
        Some(Node::Obj(b)) => b,
        Some(_) => return "not_object",
    };
    for column in ["role", "privileges", "unreadable_views"] {
        match super::get(block, column) {
            None => return "column_absent",
            Some(Node::Null) => return "column_null",
            _ => {}
        }
    }
    if !matches!(super::get(block, "unreadable_views"), Some(Node::Arr(_))) {
        return "views_not_list";
    }
    match super::get(block, "role").and_then(Node::as_str) {
        Some(r) if !r.is_empty() => "complete",
        _ => "role_not_name",
    }
}

#[cfg(test)]
pub(super) mod tests {
    use super::*;
    use crate::trunk::step::Optional;

    /// The (word, rows) pair of the named section of a snapshot's bytes at a major, the side file's `entries` the
    /// collector's whole word for every list the snapshot holds (`whole`).
    fn read(snapshot: &str, name: &str, major: Option<&str>) -> (&'static str, &'static str) {
        read_side(snapshot, Some(&whole(snapshot)), name, major)
    }

    /// The pair read beside the side file's bytes (none: the side file not handed).
    fn read_side(snapshot: &str, side: Option<&str>, name: &str, major: Option<&str>) -> (&'static str, &'static str) {
        let obj = super::super::object(&Optional::Handed(snapshot.as_bytes().to_vec()));
        let side = side.map_or(Optional::NotHanded, |t| Optional::Handed(t.as_bytes().to_vec()));
        let side = super::super::object(&side);
        let word = word_of(obj.as_deref(), side.as_deref(), name, major);
        (word, rows_word(obj.as_deref(), name, word))
    }

    /// A side file whose `entries` holds, for each gated list the snapshot holds as a list, the one item the
    /// collector writes when it read the list whole: `observed` with its count, or `observed_empty` with 0.
    pub(in crate::po) fn whole(snapshot: &str) -> String {
        let obj = super::super::object(&Optional::Handed(snapshot.as_bytes().to_vec()));
        let mut items = Vec::new();
        for s in SECTIONS.iter().filter(|s| !s.entry.is_empty()) {
            if let Some(list) = rows(obj.as_deref(), s.name) {
                let status = if list.is_empty() { "observed_empty" } else { "observed" };
                items.push(format!(r#"{{"key":"{}","status":"{status}","rows":{}}}"#, s.entry, list.len()));
            }
        }
        format!(r#"{{"entries":[{}]}}"#, items.join(","))
    }

    const COLL: &str = r#""collection":{"role":"assure","privileges":[],"unreadable_views":[]}"#;
    const SLOT: &str = r#"{"slot_name":"s1","plugin":null,"slot_type":"physical","database":null,"temporary":false,"active":true,"wal_status":null,"safe_wal_size":null,"restart_lsn":null}"#;

    /// EXPECTED, written before the gate: each planted snapshot's word and rows.
    #[test]
    fn the_gate_tells_every_way_a_section_is_not_read_apart() {
        let m = Some("16");
        // the empty list read whole, and one row
        assert_eq!(read(&format!("{{{COLL},\"replication_slots\":[]}}"), "replication_slots", m), ("complete", "none"));
        assert_eq!(read(&format!("{{{COLL},\"replication_slots\":[{SLOT}]}}"), "replication_slots", m), ("complete", "some"));
        // not collected
        assert_eq!(read(&format!("{{{COLL}}}"), "replication_slots", m), ("absent", "not_read"));
        assert_eq!(read(&format!("{{{COLL},\"replication_slots\":{{}}}}"), "replication_slots", m), ("not_list", "not_read"));
        assert_eq!(read(&format!("{{{COLL},\"replication_slots\":[1]}}"), "replication_slots", m), ("row_not_object", "not_read"));
        assert_eq!(
            read(&format!("{{{COLL},\"replication_slots\":[{{\"slot_name\":\"s\"}}]}}"), "replication_slots", m),
            ("column_absent", "not_read")
        );
        let null_type = SLOT.replace(r#""slot_type":"physical""#, r#""slot_type":null"#);
        assert_eq!(read(&format!("{{{COLL},\"replication_slots\":[{null_type}]}}"), "replication_slots", m), ("column_null", "not_read"));
        // a nullable column's null is an observed null
        assert_eq!(read(&format!("{{{COLL},\"replication_slots\":[{SLOT},{}]}}", SLOT.replace("s1", "s2")), "replication_slots", m), ("complete", "some"));
        assert_eq!(read(&format!("{{{COLL},\"replication_slots\":[{SLOT},{SLOT}]}}"), "replication_slots", m), ("key_not_unique", "not_read"));
        let num_key = SLOT.replace(r#""s1""#, "1");
        assert_eq!(read(&format!("{{{COLL},\"replication_slots\":[{num_key}]}}"), "replication_slots", m), ("key_not_text", "not_read"));
        // the views the collection role could not read
        let views = |v: &str| format!(r#"{{"collection":{{"role":"assure","privileges":[],"unreadable_views":{v}}},"replication_slots":[]}}"#);
        assert_eq!(read(&views(r#"["pg_replication_slots"]"#), "replication_slots", m), ("view_unreadable", "not_read"));
        assert_eq!(read(&views(r#"["pg_class",3]"#), "replication_slots", m), ("complete", "none"));
        assert_eq!(read(&views("null"), "replication_slots", m), ("views_unknown", "not_read"));
        assert_eq!(read(r#"{"replication_slots":[]}"#, "replication_slots", m), ("views_unknown", "not_read"));
        assert_eq!(read("[]", "replication_slots", m), ("views_unknown", "not_read"));
    }

    #[test]
    fn subscriptions_fold_their_observed_key_and_read_their_columns_by_major() {
        assert_eq!(read(&format!("{{{COLL},\"subscriptions_observed\":[]}}"), "subscriptions", Some("16")), ("complete", "none"));
        assert_eq!(read(&format!("{{{COLL},\"subscriptions_observed\":[{{}}]}}"), "subscriptions", Some("16")), ("absent", "not_read"));
        assert_eq!(read(&format!("{{{COLL},\"subscriptions\":[]}}"), "subscriptions", None), ("major_not_read", "not_read"));
        let sub = r#"{"subname":"a","subowner":"o","subenabled":true,"subconninfo":"x","subslotname":null,"subsynccommit":"off","subpublications":["p"],"database":null}"#;
        assert_eq!(read(&format!("{{{COLL},\"subscriptions\":[{sub}]}}"), "subscriptions", Some("15")), ("complete", "some"));
        assert_eq!(read(&format!("{{{COLL},\"subscriptions\":[{sub}]}}"), "subscriptions", Some("16")), ("column_absent", "not_read"));
        // a section of no by-major column reads at an unread major
        assert_eq!(read(&format!("{{{COLL},\"publications\":[]}}"), "publications", None), ("complete", "none"));
    }

    /// EXPECTED, written before the entries gate (rules 1, 8 and 9): a list reads whole only on the collector's one
    /// entries item for it, its status read against the list the snapshot holds.
    #[test]
    fn a_list_is_whole_only_on_the_collectors_one_word_for_it() {
        let m = Some("16");
        let empty = format!("{{{COLL},\"replication_slots\":[]}}");
        let one = format!("{{{COLL},\"replication_slots\":[{SLOT}]}}");
        let side = |items: &str| format!(r#"{{"entries":[{items}]}}"#);
        let item = |status: &str, rows: &str| format!(r#"{{"key":"replication_slots","status":{status}{rows}}}"#);
        // the two whole pairs
        assert_eq!(read_side(&empty, Some(&side(&item(r#""observed_empty""#, r#","rows":0"#))), "replication_slots", m), ("complete", "none"));
        assert_eq!(read_side(&one, Some(&side(&item(r#""observed""#, r#","rows":1"#))), "replication_slots", m), ("complete", "some"));
        // no rows: not whole (the collector at the one admitted sum always writes them); null rows likewise
        assert_eq!(read_side(&one, Some(&side(&item(r#""observed""#, ""))), "replication_slots", m), ("rows_absent", "not_read"));
        assert_eq!(read_side(&one, Some(&side(&item(r#""observed""#, r#","rows":null"#))), "replication_slots", m), ("rows_differ", "not_read"));
        // rule 1: no item, two items, the side file or its entries not read; silence is never whole
        assert_eq!(read_side(&empty, Some(&side("")), "replication_slots", m), ("not_listed", "not_read"));
        let other = r#"{"key":"publications","status":"observed_empty","rows":0}"#;
        assert_eq!(read_side(&empty, Some(&side(other)), "replication_slots", m), ("not_listed", "not_read"));
        let i = item(r#""observed_empty""#, r#","rows":0"#);
        assert_eq!(read_side(&empty, Some(&side(&format!("{i},{i}"))), "replication_slots", m), ("twice", "not_read"));
        assert_eq!(read_side(&empty, None, "replication_slots", m), ("entries_unread", "not_read"));
        assert_eq!(read_side(&empty, Some("[]"), "replication_slots", m), ("entries_unread", "not_read"));
        assert_eq!(read_side(&empty, Some("{}"), "replication_slots", m), ("entries_unread", "not_read"));
        assert_eq!(read_side(&empty, Some(r#"{"entries":{}}"#), "replication_slots", m), ("entries_unread", "not_read"));
        // an item that is no object is no item of the section (relation.rs `objects_word` reads them so)
        assert_eq!(read_side(&empty, Some(&side(&format!("3,{i}"))), "replication_slots", m), ("complete", "none"));
        // the collector's other words, and a status that is none of its words
        for w in ["declared_absent", "unreadable", "missing", "unsupported"] {
            assert_eq!(read_side(&empty, Some(&side(&item(&format!("\"{w}\""), ""))), "replication_slots", m), (w, "not_read"));
        }
        assert_eq!(read_side(&empty, Some(&side(&item(r#""seen""#, ""))), "replication_slots", m), ("other", "not_read"));
        assert_eq!(read_side(&empty, Some(&side(&item("null", ""))), "replication_slots", m), ("other", "not_read"));
        assert_eq!(read_side(&empty, Some(&side(r#"{"key":"replication_slots"}"#)), "replication_slots", m), ("other", "not_read"));
        // rule 8: each crossed pair, and rows that are not the list's count
        assert_eq!(read_side(&empty, Some(&side(&item(r#""observed""#, ""))), "replication_slots", m), ("observed_no_rows", "not_read"));
        assert_eq!(read_side(&one, Some(&side(&item(r#""observed_empty""#, ""))), "replication_slots", m), ("empty_beside_rows", "not_read"));
        assert_eq!(read_side(&one, Some(&side(&item(r#""observed""#, r#","rows":2"#))), "replication_slots", m), ("rows_differ", "not_read"));
        assert_eq!(read_side(&one, Some(&side(&item(r#""observed""#, r#","rows":null"#))), "replication_slots", m), ("rows_differ", "not_read"));
        assert_eq!(read_side(&one, Some(&side(&item(r#""observed""#, r#","rows":"1""#))), "replication_slots", m), ("rows_differ", "not_read"));
        assert_eq!(read_side(&empty, Some(&side(&item(r#""observed_empty""#, r#","rows":1"#))), "replication_slots", m), ("rows_differ", "not_read"));
        // the snapshot's own gate is read first: its word stands whatever the entries item says
        let whole_one = side(&item(r#""observed""#, r#","rows":1"#));
        assert_eq!(read_side(&format!("{{{COLL}}}"), Some(&whole_one), "replication_slots", m), ("absent", "not_read"));
        assert_eq!(read_side(&format!("{{{COLL},\"replication_slots\":[1]}}"), Some(&whole_one), "replication_slots", m), ("row_not_object", "not_read"));
        assert_eq!(read_side(&format!("{{{COLL},\"replication_slots\":[{SLOT},{SLOT}]}}"), Some(&whole_one), "replication_slots", m), ("key_not_unique", "not_read"));
        // subscriptions: the collector's item is keyed subscriptions_observed, the snapshot's list folded or not
        let subs = |items: &str| side(items);
        let so = r#"{"key":"subscriptions_observed","status":"observed_empty","rows":0}"#;
        assert_eq!(read_side(&format!("{{{COLL},\"subscriptions_observed\":[]}}"), Some(&subs(so)), "subscriptions", m), ("complete", "none"));
        assert_eq!(read_side(&format!("{{{COLL},\"subscriptions\":[]}}"), Some(&subs(so)), "subscriptions", m), ("complete", "none"));
        let s_only = r#"{"key":"subscriptions","status":"observed_empty","rows":0}"#;
        assert_eq!(read_side(&format!("{{{COLL},\"subscriptions_observed\":[]}}"), Some(&subs(s_only)), "subscriptions", m), ("not_listed", "not_read"));
        // every list section reads its own item: databases and pg_settings too
        let db = r#""databases":[{"datname":"app","owner":"o","datallowconn":true,"datistemplate":false,"datacl":null,"is_current":true}]"#;
        assert_eq!(read_side(&format!("{{{COLL},{db}}}"), Some(&side("")), "databases", m), ("not_listed", "not_read"));
        assert_eq!(read_side(&format!("{{{COLL},\"pg_settings\":[]}}"), Some(&side("")), "pg_settings", m), ("not_listed", "not_read"));
        // the collection object is the collector's own statement: it has no entries item and needs none
        assert_eq!(read_side(&format!("{{{COLL}}}"), None, "collection", None), ("complete", "some"));
    }

    #[test]
    fn the_collection_object_says_what_is_missing() {
        assert_eq!(read(&format!("{{{COLL}}}"), "collection", None), ("complete", "some"));
        assert_eq!(read("{}", "collection", None), ("absent", "not_read"));
        assert_eq!(read(r#"{"collection":[]}"#, "collection", None), ("not_object", "not_read"));
        assert_eq!(read(r#"{"collection":{"role":"a","unreadable_views":[]}}"#, "collection", None), ("column_absent", "not_read"));
        assert_eq!(read(r#"{"collection":{"role":"a","privileges":null,"unreadable_views":[]}}"#, "collection", None), ("column_null", "not_read"));
        assert_eq!(read(r#"{"collection":{"role":"a","privileges":[],"unreadable_views":{}}}"#, "collection", None), ("views_not_list", "not_read"));
        assert_eq!(read(r#"{"collection":{"role":"","privileges":[],"unreadable_views":[]}}"#, "collection", None), ("role_not_name", "not_read"));
    }
}
