//! The maker of po.extension, step 10: one fact for each name of the kind's closed list of extension names, in the
//! list's order (`NAMES`), always written. It reads, of the snapshot as sent, its `extensions` (the server's list of
//! installed extensions, every schema), its `extension_members` (the members of extensions, read in the connected
//! database only), its `collection.unreadable_views` and its `databases`; of the side file, its `entries` items keyed
//! `extensions` and `extension_members` alone (listed.rs); no roster.
//! Names are compared as written: no letter case is folded and nothing is trimmed.
//!
//! `extname` is the name. `extensions_read`, the first that applies: `snapshot_not_read` where the snapshot is not
//! handed or does not read as a JSON object; `section_absent` where it has no key `extensions`; `not_list` where that
//! is no list; `view_unreadable` where `collection` is an object whose `unreadable_views` is a list holding the text
//! `pg_extension`; `listed` where an item is an object whose `extname` is the text of the name; `row_not_object` or
//! `name_not_text` where the first item that is no object, or is an object whose `extname` is absent or no text, is
//! the one or the other; `views_not_list` where `collection` is an object holding `unreadable_views` that is no list;
//! `views_unknown` where `collection` is absent or no object, or holds no `unreadable_views` (as every other family);
//! then the collector's word for the list where it is not whole, read from the side file's entries item keyed
//! `extensions` against the list (listed.rs): `entries_unread`, `not_listed` (no entries item: the rule's word, not
//! this name's), `twice`, `declared_absent`, `unreadable`, `missing`, `unsupported`, `other`, `empty_beside_rows`,
//! `observed_beside_none`, `rows_differ`; else `absent_from_list`. A listed item counts whatever another item is,
//! whatever the collector says, and whatever the list of views is but one that names `pg_extension`;
//! `absent_from_list` is the one word that reads the list whole, and only on the collector's word.
//!
//! `members_read`, the first that applies: `snapshot_not_read`, `section_absent` and `not_list` of the snapshot's
//! `extension_members` as above; `listed` where an item is an object whose `extname` is the text of the name; the
//! first other item's `row_not_object` or `name_not_text`; then the collector's word for the list where it is not
//! whole, of the entries item keyed `extension_members`, as above; else `absent_from_list`. The list of views is not
//! read for it.
//!
//! `databases_read`, the first that applies, the same on every fact: `snapshot_not_read`, `section_absent` and
//! `not_list` of the snapshot's `databases` as above; of its first item that is no object, whose `datname` is absent or
//! no text, or whose `datname` is the empty text, `row_not_object`, `name_not_text` or `name_empty`; `no_connected` or
//! `many_connected` where no item, or more than one, holds `is_current` as JSON true; else `one_connected`. `others`:
//! `databases_not_read` where `databases_read` is not `one_connected`, or where the collector's word does not read the
//! `databases` list whole (listed.rs: `none` is an absence, read only on a whole list); `some` where an item whose `is_current` is not
//! JSON true holds `datallowconn` as anything but JSON false (absent, null and a text among them); else `none`.

use super::Node;
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "po.extension";

/// The extension names the kind writes a fact for, in the kind's order (bytes, ascending).
const NAMES: [&str; 4] = ["amcheck", "intarray", "pg_trgm", "plperl"];

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["extname", "extensions_read", "members_read", "databases_read", "others"])?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let snapshot = snapshot.as_deref();
    let sidecar = super::object(&p.sidecar);
    let sidecar = sidecar.as_deref();
    let (databases, others) = databases_read(snapshot, sidecar);
    Ok(NAMES
        .iter()
        .map(|name| Made {
            kind: KIND.to_string(),
            status: Status::Known,
            values: [*name, extensions_read(snapshot, sidecar, name), members_read(snapshot, sidecar, name), databases, others]
                .iter()
                .map(|w| Value::Str(w.to_string()))
                .collect(),
        })
        .collect())
}

/// A section of the snapshot as a list, or the word of why it was not read.
fn section<'a>(snapshot: Option<&'a [(String, Node)]>, key: &str) -> Result<&'a [Node], &'static str> {
    let Some(s) = snapshot else { return Err("snapshot_not_read") };
    match super::get(s, key) {
        None => Err("section_absent"),
        Some(Node::Arr(a)) => Ok(a),
        Some(_) => Err("not_list"),
    }
}

/// The word of the first item of `rows` that is no object or holds no text at `extname`; none where every item is
/// one that does.
fn first_unread(rows: &[Node]) -> Option<&'static str> {
    rows.iter().find_map(|r| match r {
        Node::Obj(m) => match super::get(m, "extname") {
            Some(Node::Str(_)) => None,
            _ => Some("name_not_text"),
        },
        _ => Some("row_not_object"),
    })
}

/// Whether an item of `rows` is an object whose `extname` is the text `name`.
fn lists(rows: &[Node], name: &str) -> bool {
    rows.iter().any(|r| r.get("extname").and_then(Node::as_str) == Some(name))
}

/// The snapshot's `collection.unreadable_views`: none where `collection` is no object or holds no such key; else the
/// list, or none within where it is no list.
fn views(snapshot: Option<&[(String, Node)]>) -> Option<Option<&[Node]>> {
    match snapshot.and_then(|s| super::get(s, "collection")) {
        Some(Node::Obj(c)) => super::get(c, "unreadable_views").map(|v| match v {
            Node::Arr(a) => Some(a.as_slice()),
            _ => None,
        }),
        _ => None,
    }
}

/// The word of a name the list does not hold, where nothing of the snapshot stopped its read: `absent_from_list` where
/// the collector's word reads the list `key` whole beside its rows (listed.rs), that word otherwise.
fn absent(sidecar: Option<&[(String, Node)]>, key: &str, rows: &[Node]) -> &'static str {
    match super::listed::word(sidecar, key, rows.len()) {
        super::listed::WHOLE => "absent_from_list",
        word => word,
    }
}

fn extensions_read(snapshot: Option<&[(String, Node)]>, sidecar: Option<&[(String, Node)]>, name: &str) -> &'static str {
    let rows = match section(snapshot, "extensions") {
        Ok(r) => r,
        Err(w) => return w,
    };
    let views = views(snapshot);
    if let Some(Some(v)) = views {
        if v.iter().any(|x| x.as_str() == Some("pg_extension")) {
            return "view_unreadable";
        }
    }
    if lists(rows, name) {
        return "listed";
    }
    if let Some(w) = first_unread(rows) {
        return w;
    }
    match views {
        Some(None) => return "views_not_list",
        // no `collection` object, or no `unreadable_views` in it: whether pg_extension was read is not known
        None => return "views_unknown",
        Some(Some(_)) => {}
    }
    absent(sidecar, "extensions", rows)
}

fn members_read(snapshot: Option<&[(String, Node)]>, sidecar: Option<&[(String, Node)]>, name: &str) -> &'static str {
    let rows = match section(snapshot, "extension_members") {
        Ok(r) => r,
        Err(w) => return w,
    };
    if lists(rows, name) {
        return "listed";
    }
    first_unread(rows).unwrap_or_else(|| absent(sidecar, "extension_members", rows))
}

/// The words of `databases_read` and `others`.
fn databases_read(snapshot: Option<&[(String, Node)]>, sidecar: Option<&[(String, Node)]>) -> (&'static str, &'static str) {
    const NOT: &str = "databases_not_read";
    let rows = match section(snapshot, "databases") {
        Ok(r) => r,
        Err(w) => return (w, NOT),
    };
    let mut current = 0usize;
    let mut others = false;
    for row in rows {
        let Node::Obj(m) = row else { return ("row_not_object", NOT) };
        match super::get(m, "datname") {
            Some(Node::Str(t)) if t.is_empty() => return ("name_empty", NOT),
            Some(Node::Str(_)) => {}
            _ => return ("name_not_text", NOT),
        }
        if matches!(super::get(m, "is_current"), Some(Node::Bool(true))) {
            current += 1;
        } else if !matches!(super::get(m, "datallowconn"), Some(Node::Bool(false))) {
            others = true;
        }
    }
    match current {
        0 => ("no_connected", NOT),
        // `others` is an absence where it is `none`: read only on a databases list the collector's word reads whole
        1 if super::listed::word(sidecar, "databases", rows.len()) != super::listed::WHOLE => ("one_connected", NOT),
        1 => ("one_connected", if others { "some" } else { "none" }),
        _ => ("many_connected", NOT),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    use crate::eval::kinds::KindList;
    use crate::trunk::step::{Input, Optional, PoInput};

    /// The checked list of this one kind, its operands' names alone: `known` reads no more.
    fn one_kind() -> KindList {
        use crate::eval::kinds::{KindDecl, KindFile, Operand, OperandType, Sort, Writer};
        let operand = |name: &str| Operand {
            name: name.to_string(),
            ty: OperandType::String,
            nullable: false,
            words: None,
            sort: Sort::Value,
            copy_of: None,
            names: None,
            kind_operand: None,
            construct_kind_operand: None,
            construct_extent_operand: None,
            construct_ground_operand: None,
            work: Vec::new(),
        };
        let names = ["extname", "extensions_read", "members_read", "databases_read", "others"];
        KindList {
            files: vec![KindFile {
                name: "po".to_string(),
                prefixes: vec!["po".to_string()],
                lean: None,
                max_id_length: None,
                kinds: vec![KindDecl {
                    id: KIND.to_string(),
                    lean: String::new(),
                    writer: Writer::FactMaker,
                    operands: names.iter().map(|n| operand(n)).collect(),
                    listing: crate::eval::lookup::Listing::Source,
                    lookups: Vec::new(),
                    empty: None,
                }],
                constructs: Vec::new(),
                sha256: String::new(),
                migration_only: false,
            }],
        }
    }

    /// The facts `make` writes of a planted snapshot (none where `None`), one line a fact: its values as texts.
    fn made(snapshot: Option<&str>) -> Vec<String> {
        let input = Input::Po(PoInput {
            roster: Vec::new(),
            snapshot: snapshot.map_or(Optional::NotHanded, |s| Optional::Handed(s.as_bytes().to_vec())),
            // the collector's whole word for each list the snapshot holds: these tests read the snapshot, and the side
            // file's cases are planted in whole_list_tests.rs
            sidecar: crate::po::listed::whole_side(snapshot, &["extensions", "extension_members", "databases"])
                .map_or(Optional::NotHanded, |s| Optional::Handed(s.into_bytes())),
            timing: Optional::NotHanded,
            command_line: Optional::NotHanded,
            declaration: Optional::NotHanded,
            clients: Optional::NotHanded,
            pg_hba_conf: Optional::NotHanded,
            postgresql_conf: Optional::NotHanded,
            postgresql_auto_conf: Optional::NotHanded,
        });
        let kinds = one_kind();
        let caps = std::collections::BTreeMap::new();
        let given = Handed { input: &input, kinds: &kinds, caps: &caps, made: &[], prepared: &[] };
        make(&given)
            .ok()
            .expect("the maker does not stop")
            .iter()
            .map(|m| {
                assert_eq!(m.kind, KIND);
                assert_eq!(m.status, Status::Known);
                let v: Vec<String> = m
                    .values
                    .iter()
                    .map(|v| match v {
                        Value::Str(t) => t.clone(),
                        _ => panic!("a value of another type"),
                    })
                    .collect();
                v.join(" ")
            })
            .collect()
    }

    /// The fact of one name among the four.
    fn of(snapshot: Option<&str>, name: &str) -> String {
        made(snapshot).into_iter().find(|l| l.split(' ').next() == Some(name)).expect("a fact a name")
    }

    /// The control's databases: the connected one, `postgres` and `template1` connectable, `template0` not.
    const DBS: &str = r#""databases":[{"datname":"app","is_current":true,"datallowconn":true},
        {"datname":"postgres","is_current":false,"datallowconn":true},
        {"datname":"template0","is_current":false,"datallowconn":false},
        {"datname":"template1","is_current":false,"datallowconn":true}]"#;

    /// One connected database and no other that takes a connection.
    const ONE_DB: &str = r#""databases":[{"datname":"app","is_current":true,"datallowconn":true},
        {"datname":"template0","is_current":false,"datallowconn":false}]"#;

    #[test]
    fn four_facts_always_one_a_name_in_the_lists_order() {
        // the snapshot not handed, no JSON, no object: nothing of it was read
        let unread = "snapshot_not_read snapshot_not_read snapshot_not_read databases_not_read";
        for s in [None, Some("{"), Some("[]"), Some(r#"{"a":1,"a":2}"#)] {
            assert_eq!(
                made(s),
                [
                    format!("amcheck {unread}"),
                    format!("intarray {unread}"),
                    format!("pg_trgm {unread}"),
                    format!("plperl {unread}"),
                ],
                "{s:?}"
            );
        }
    }

    #[test]
    fn the_planted_control_reads_a_member_and_two_other_databases() {
        let views = r#""collection":{"unreadable_views":["pg_file_settings"]}"#;
        let members = r#""extension_members":[{"extname":"pg_trgm","name":"similarity"}]"#;
        let s = format!("{{{views},{members},{DBS}}}");
        assert_eq!(
            made(Some(&s)),
            [
                "amcheck section_absent absent_from_list one_connected some",
                "intarray section_absent absent_from_list one_connected some",
                "pg_trgm section_absent listed one_connected some",
                "plperl section_absent absent_from_list one_connected some",
            ]
        );
    }

    #[test]
    fn the_extensions_list_says_listed_absent_from_list_or_why_it_was_not_read() {
        let with = |ext: &str, coll: &str| format!(r#"{{{coll}"extensions":{ext},{ONE_DB}}}"#);
        let views = |v: &str| format!(r#""collection":{{"unreadable_views":{v}}},"#);
        let ok = views(r#"["pg_hba_file_rules"]"#);
        let rows = r#"[{"extname":"amcheck","schema":"public"},{"extname":"plpgsql","schema":"pg_catalog"}]"#;
        assert_eq!(of(Some(&with(rows, &ok)), "amcheck"), "amcheck listed section_absent one_connected none");
        assert_eq!(of(Some(&with(rows, &ok)), "plperl"), "plperl absent_from_list section_absent one_connected none");
        // no collection block: whether pg_extension was read is not known, as every other family says (a name the
        // list holds is still listed)
        assert_eq!(of(Some(&with(rows, "")), "plperl"), "plperl views_unknown section_absent one_connected none");
        assert_eq!(of(Some(&with("[]", "")), "amcheck"), "amcheck views_unknown section_absent one_connected none");
        assert_eq!(of(Some(&with(rows, "")), "amcheck"), "amcheck listed section_absent one_connected none");
        // the list not a list
        for ext in [r#"{}"#, "null", r#""amcheck""#] {
            assert_eq!(of(Some(&with(ext, &ok)), "amcheck"), "amcheck not_list section_absent one_connected none");
        }
        // pg_extension unreadable: the list says nothing, a listed row neither
        let gone = views(r#"["pg_extension"]"#);
        assert_eq!(of(Some(&with(rows, &gone)), "amcheck"), "amcheck view_unreadable section_absent one_connected none");
        // a row of another form: listed where another row lists the name; else the first such row's word
        let bad = r#"[{"extname":"amcheck"},"plperl",{"extname":1},{"schema":"public"}]"#;
        assert_eq!(of(Some(&with(bad, &ok)), "amcheck"), "amcheck listed section_absent one_connected none");
        assert_eq!(of(Some(&with(bad, &ok)), "plperl"), "plperl row_not_object section_absent one_connected none");
        let bad2 = r#"[{"extname":null},"plperl"]"#;
        assert_eq!(of(Some(&with(bad2, &ok)), "plperl"), "plperl name_not_text section_absent one_connected none");
        let bad3 = r#"[{"schema":"public"}]"#;
        assert_eq!(of(Some(&with(bad3, &ok)), "plperl"), "plperl name_not_text section_absent one_connected none");
        // a list of views of another form: a listed row counts, no absence is read
        for v in [r#""pg_extension""#, "null", "{}"] {
            let s = with(rows, &views(v));
            assert_eq!(of(Some(&s), "amcheck"), "amcheck listed section_absent one_connected none", "{v}");
            assert_eq!(of(Some(&s), "plperl"), "plperl views_not_list section_absent one_connected none", "{v}");
        }
        // a view named by another value than its text is not that view; the name is exact
        let s = with(rows, &views(r#"[1,"PG_EXTENSION"]"#));
        assert_eq!(of(Some(&s), "amcheck"), "amcheck listed section_absent one_connected none");
        let s = with(r#"[{"extname":"AMCHECK"},{"extname":"amcheck "}]"#, &ok);
        assert_eq!(of(Some(&s), "amcheck"), "amcheck absent_from_list section_absent one_connected none");
    }

    #[test]
    fn the_members_list_says_listed_absent_from_list_or_why_it_was_not_read() {
        let with = |m: &str| format!(r#"{{"extension_members":{m},{ONE_DB}}}"#);
        let rows = r#"[{"extname":"intarray","name":"icount"},{"extname":"intarray","name":"sort"}]"#;
        assert_eq!(of(Some(&with(rows)), "intarray"), "intarray section_absent listed one_connected none");
        assert_eq!(of(Some(&with(rows)), "pg_trgm"), "pg_trgm section_absent absent_from_list one_connected none");
        assert_eq!(of(Some(&with("[]")), "pg_trgm"), "pg_trgm section_absent absent_from_list one_connected none");
        assert_eq!(of(Some(&with("{}")), "pg_trgm"), "pg_trgm section_absent not_list one_connected none");
        let bad = r#"[{"extname":"intarray"},7,{"extname":["pg_trgm"]}]"#;
        assert_eq!(of(Some(&with(bad)), "intarray"), "intarray section_absent listed one_connected none");
        assert_eq!(of(Some(&with(bad)), "pg_trgm"), "pg_trgm section_absent row_not_object one_connected none");
        let bad2 = r#"[{"extname":["pg_trgm"]},7]"#;
        assert_eq!(of(Some(&with(bad2)), "pg_trgm"), "pg_trgm section_absent name_not_text one_connected none");
        // an unreadable pg_extension says nothing of the members
        let s = format!(r#"{{"collection":{{"unreadable_views":["pg_extension"]}},"extension_members":{rows},{ONE_DB}}}"#);
        assert_eq!(of(Some(&s), "intarray"), "intarray section_absent listed one_connected none");
    }

    #[test]
    fn the_databases_say_one_connected_and_whether_another_takes_a_connection() {
        let with = |d: &str| format!(r#"{{"databases":{d}}}"#);
        let word = |d: &str| of(Some(&with(d)), "amcheck");
        let cur = r#"{"datname":"app","is_current":true,"datallowconn":true}"#;
        assert_eq!(word(&format!("[{cur}]")), "amcheck section_absent section_absent one_connected none");
        // another database counts where its datallowconn is anything but false: absent, null, a text
        for allow in [r#","datallowconn":true"#, "", r#","datallowconn":null"#, r#","datallowconn":"false""#] {
            let d = format!(r#"[{cur},{{"datname":"b","is_current":false{allow}}}]"#);
            assert_eq!(word(&d), "amcheck section_absent section_absent one_connected some", "{allow}");
        }
        let d = format!(r#"[{{"datname":"t0","datallowconn":false}},{cur}]"#);
        assert_eq!(word(&d), "amcheck section_absent section_absent one_connected none");
        // the connected database is the one whose is_current is true; no other value is
        let d = r#"[{"datname":"a","is_current":"true"},{"datname":"b","is_current":1}]"#;
        assert_eq!(word(d), "amcheck section_absent section_absent no_connected databases_not_read");
        assert_eq!(word("[]"), "amcheck section_absent section_absent no_connected databases_not_read");
        let d = r#"[{"datname":"a","is_current":true},{"datname":"b","is_current":true}]"#;
        assert_eq!(word(d), "amcheck section_absent section_absent many_connected databases_not_read");
        // a row of another form: the first such row's word, before any count
        let d = format!(r#"[{cur},"b",{{"datallowconn":true}}]"#);
        assert_eq!(word(&d), "amcheck section_absent section_absent row_not_object databases_not_read");
        let d = format!(r#"[{{"datname":7}},{cur},"b"]"#);
        assert_eq!(word(&d), "amcheck section_absent section_absent name_not_text databases_not_read");
        let d = format!(r#"[{cur},{{"is_current":false}}]"#);
        assert_eq!(word(&d), "amcheck section_absent section_absent name_not_text databases_not_read");
        let d = format!(r#"[{cur},{{"datname":"","datallowconn":false}}]"#);
        assert_eq!(word(&d), "amcheck section_absent section_absent name_empty databases_not_read");
        assert_eq!(word("{}"), "amcheck section_absent section_absent not_list databases_not_read");
        assert_eq!(word("null"), "amcheck section_absent section_absent not_list databases_not_read");
        assert_eq!(of(Some("{}"), "amcheck"), "amcheck section_absent section_absent section_absent databases_not_read");
    }

    #[test]
    fn the_maker_stops_on_another_form_of_its_kind_or_another_stage() {
        let mut kinds = one_kind();
        kinds.files[0].kinds[0].operands.pop();
        let input = Input::Po(PoInput {
            roster: Vec::new(),
            snapshot: Optional::NotHanded,
            sidecar: Optional::NotHanded,
            timing: Optional::NotHanded,
            command_line: Optional::NotHanded,
            declaration: Optional::NotHanded,
            clients: Optional::NotHanded,
            pg_hba_conf: Optional::NotHanded,
            postgresql_conf: Optional::NotHanded,
            postgresql_auto_conf: Optional::NotHanded,
        });
        let caps = std::collections::BTreeMap::new();
        assert!(make(&Handed { input: &input, kinds: &kinds, caps: &caps, made: &[], prepared: &[] }).is_err());
    }
}
