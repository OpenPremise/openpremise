//! The maker of po.relation, step 10: one fact for each row of the snapshot's `objects` list, in the list's order,
//! `index` the row's place from 0; where the snapshot gives no row (it is not handed or reads as no JSON object, or
//! `objects` is absent, no list or an empty list) one fact alone, its `index`, `schema`, `relname` and `owner` null
//! and every row word `no_row`. A row that is no object has its place, null texts and the row word
//! `row_not_object` on every word. Of a row that is an object, the words, each the first that applies:
//!
//! - `schema`, `relname`, `owner`: the row's member where it is a text; null otherwise.
//! - `relkind_word`: `absent`; `not_text` (null among them); the reading of the text, as the served reader's three
//!   lists of relation kinds name it: `table` (`r` or `table`), `partitioned_table` (`p` or `partitioned table`),
//!   `foreign_table` (`f` or `foreign table`), `view` (`v` or `view`), `materialized_view` (`m` or
//!   `materialized view`), `sequence` (`S` or `sequence`); else `unclassified`.
//! - `owner_word`: `absent`, `null`, `not_text`, `withheld` (the collector's withheld text, mod.rs `name_withheld`:
//!   no role, and `owner` is null), `text`. A row whose `schema` or `relname` is that text has both written null.
//! - `rowsecurity`, `forcerowsecurity` (the members `relrowsecurity`, `relforcerowsecurity`): `absent`, `null`,
//!   `true`, `false`, `not_boolean`.
//! - `security_invoker`, `security_barrier`: of the member `reloptions`: `absent`; `options_null`; `not_list`; `set`
//!   where an item is a text that, lower-cased and with every space taken out, is `NAME=true`, `NAME=on` or `NAME=1`
//!   (the served reader's three forms, read by it for `security_invoker` alone; `security_barrier` is read here by
//!   the same three); for both, `other_value` where an item so read begins `NAME=` and is none of the three (the
//!   server stores the value as written and parses it by parse_bool, which takes more spellings than the three, so
//!   such a value is said, never read as not set); `item_not_text` where an item is no text; else `not_set`.
//! - `bases_word` (`bases_read`): `on_relation` where the row's kind is not a view's or a materialized view's (`v`,
//!   `view`, `m`, `materialized view`) and its `base_tables` is present and not null; else, on a view's or a
//!   materialized view's row that has the member `base_relations` (the served reader's preference): `empty` or
//!   `listed` where it is a list of objects each with a `schema` and a `relname` that are texts, else
//!   `relations_not_read`; else of the member `base_tables`: `absent`; `null`; `not_list`; `item_not_text`;
//!   `empty`; `listed`. The bases themselves are po.relation_base's facts (relation_base.rs).
//! - `acl_word`: `name_not_text` where the row's `schema` or `relname` is no text, `key_twice` where another row
//!   holds its (schema, relname) (po.relation_acl_item makes no item of either row: the word says the list was
//!   skipped, never read whole); then of the member `relacl`: `absent`; `null` (the built-in default list);
//!   `not_list`; `empty`; `item_not_read` where an item is no text or is not read by the access item's grammar
//!   (mod.rs, `access_item`: an item cut at its equals sign and fixed text in an item's place among them); else
//!   `read_whole`.
//! - `kin_word`: of the snapshot's `inherits` (`kin_read`): `inherits_absent`; `inherits_unread`; `no_name` where
//!   the row's `schema` or `relname` is no text; `parent_and_child`, `parent`, `child` where the row's (schema,
//!   relname) stands in a link of `inherits` on that side (a link read is a link, whatever the side file says);
//!   else `not_linked` where `inherits_word` reads the list whole (`observed` or `observed_empty`), and
//!   `not_linked_not_whole` where it does not: the absence of a link is read only from a whole list.
//!
//! `inherits_word` and `objects_word`, each the same on every fact, are the bundle's own words that the lists
//! `inherits` and `objects` were read whole (`list_word`); `section_word`, the same on every fact, is the served
//! reader's own gate of the section (`section_word`). Names are exact: no letter case is folded and nothing is
//! trimmed, but in the two options.

use super::Node;
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

/// The kind this maker makes.
const KIND: &str = "po.relation";

/// The kind's operands, in their order.
pub(super) const OPERANDS: [&str; 16] = [
    "index",
    "schema",
    "relname",
    "relkind_word",
    "owner",
    "owner_word",
    "rowsecurity",
    "forcerowsecurity",
    "security_invoker",
    "security_barrier",
    "bases_word",
    "acl_word",
    "kin_word",
    "inherits_word",
    "objects_word",
    "section_word",
];

/// The served reader's relation kinds: a view, a materialized view and the table-like kinds, each by its letter and
/// its name, and the sequence, which the reader's gate admits beside them.
const VIEW_KINDS: [&str; 2] = ["v", "view"];
const MATVIEW_KINDS: [&str; 2] = ["m", "materialized view"];

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &OPERANDS)?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let sidecar = super::object(&p.sidecar);
    let word = objects_word(snapshot.as_deref(), sidecar.as_deref());
    let inherits = list_word(snapshot.as_deref(), sidecar.as_deref(), "inherits", "pg_inherits");
    let section = section_word(snapshot.as_deref());
    let kin = kin_read(snapshot.as_deref());
    let whole = WHOLE_WORDS.contains(&inherits);
    let rows = objects(snapshot.as_deref()).unwrap_or(&[]);
    let keys: Vec<Option<(&str, &str)>> = rows.iter().map(row_key).collect();
    let tail = |values: &mut Vec<Value>| {
        values.push(Value::Str(inherits.to_string()));
        values.push(Value::Str(word.to_string()));
        values.push(Value::Str(section.to_string()));
    };
    if rows.is_empty() {
        let mut values = vec![Value::Null, Value::Null, Value::Null, w("no_row"), Value::Null];
        values.extend((0..8).map(|_| w("no_row")));
        tail(&mut values);
        return Ok(vec![Made { kind: KIND.to_string(), status: Status::Known, values }]);
    }
    let mut made: Vec<Made> = Vec::new();
    for (index, (row, key)) in rows.iter().zip(&keys).enumerate() {
        // a place that does not fit the operand's integer is a count of ours that cannot be
        let index = Value::Int(i64::try_from(index).map_err(|_| Stop)?.to_string());
        let held = match key {
            None => Held::NoName,
            Some(k) if keys.iter().filter(|o| o.as_ref() == Some(k)).count() > 1 => Held::Twice,
            Some(_) => Held::Once,
        };
        let mut values = match row {
            Node::Obj(m) => row_values(m, &kin, whole, held),
            _ => {
                let mut v = vec![Value::Null, Value::Null, w("row_not_object"), Value::Null];
                v.extend((0..8).map(|_| w("row_not_object")));
                v
            }
        };
        values.insert(0, index);
        tail(&mut values);
        made.push(Made { kind: KIND.to_string(), status: Status::Known, values });
    }
    Ok(made)
}

/// The two words of `list_word` that read a list whole: the collector's word and the list agree.
pub(super) const WHOLE_WORDS: [&str; 2] = ["observed", "observed_empty"];

/// How a row's (schema, relname) stands among the rows: a pair no other row holds, a pair another row holds too, or
/// no pair (the schema or the name no text, or the row no object).
#[derive(Clone, Copy)]
enum Held {
    Once,
    Twice,
    NoName,
}

/// A row's (schema, relname) where the row is an object and both are texts; none otherwise.
pub(super) fn row_key(row: &Node) -> Option<(&str, &str)> {
    Some((row.get("schema")?.as_str()?, row.get("relname")?.as_str()?))
}

/// A closed word as a value.
fn w(word: &str) -> Value {
    Value::Str(word.to_string())
}

/// A member as a text value where it is a text; null otherwise.
fn text(m: &[(String, Node)], key: &str) -> Value {
    super::get(m, key).and_then(Node::as_str).map_or(Value::Null, |t| Value::Str(t.to_string()))
}

/// The values of a row that is an object, `index` aside, in the kind's order up to `kin_word`.
fn row_values(m: &[(String, Node)], kin: &Kin, whole: bool, held: Held) -> Vec<Value> {
    // a schema or a name that is the collector's withheld text names no relation: both are written null
    let withheld = |k: &str| super::get(m, k).and_then(Node::as_str).is_some_and(super::name_withheld);
    let named = !withheld("schema") && !withheld("relname");
    let name = |k: &str| if named { text(m, k) } else { Value::Null };
    vec![
        name("schema"),
        name("relname"),
        w(relkind_word(super::get(m, "relkind"))),
        if withheld("owner") { Value::Null } else { text(m, "owner") },
        w(match super::get(m, "owner") {
            None => "absent",
            Some(Node::Str(t)) if super::name_withheld(t) => "withheld",
            Some(Node::Null) => "null",
            Some(Node::Str(_)) => "text",
            Some(_) => "not_text",
        }),
        w(flag_word(super::get(m, "relrowsecurity"))),
        w(flag_word(super::get(m, "relforcerowsecurity"))),
        w(option_word(super::get(m, "reloptions"), "security_invoker")),
        w(option_word(super::get(m, "reloptions"), "security_barrier")),
        w(bases_read(m).0),
        w(match held {
            Held::NoName => "name_not_text",
            Held::Twice => "key_twice",
            Held::Once => acl_word(super::get(m, "relacl")),
        }),
        w(kin_word(m, kin, whole)),
    ]
}

/// The word of a row's `relkind`.
fn relkind_word(kind: Option<&Node>) -> &'static str {
    match kind {
        None => "absent",
        Some(Node::Str(t)) => match t.as_str() {
            "r" | "table" => "table",
            "p" | "partitioned table" => "partitioned_table",
            "f" | "foreign table" => "foreign_table",
            "v" | "view" => "view",
            "m" | "materialized view" => "materialized_view",
            "S" | "sequence" => "sequence",
            _ => "unclassified",
        },
        Some(_) => "not_text",
    }
}

/// The word of a row's flag.
fn flag_word(flag: Option<&Node>) -> &'static str {
    match flag {
        None => "absent",
        Some(Node::Null) => "null",
        Some(Node::Bool(true)) => "true",
        Some(Node::Bool(false)) => "false",
        Some(_) => "not_boolean",
    }
}

/// The word of the option `name` in a row's `reloptions`.
fn option_word(options: Option<&Node>, name: &str) -> &'static str {
    let items = match options {
        None => return "absent",
        Some(Node::Null) => return "options_null",
        Some(Node::Arr(a)) => a,
        Some(_) => return "not_list",
    };
    let forms = [format!("{name}=true"), format!("{name}=on"), format!("{name}=1")];
    // the served reader's own reading: lower-cased as a whole text, every space taken out
    let set = |t: &str| {
        let read: String = t.to_lowercase().chars().filter(|c| *c != ' ').collect();
        forms.contains(&read)
    };
    let named = |t: &str| {
        let read: String = t.to_lowercase().chars().filter(|c| *c != ' ').collect();
        read.starts_with(&format!("{name}="))
    };
    if items.iter().any(|i| i.as_str().is_some_and(set)) {
        "set"
    } else if items.iter().any(|i| i.as_str().is_some_and(named)) {
        "other_value"
    } else if items.iter().any(|i| i.as_str().is_none()) {
        "item_not_text"
    } else {
        "not_set"
    }
}

/// Whether a row's `relkind` is a view's or a materialized view's.
fn view_like(m: &[(String, Node)]) -> bool {
    let kind = super::get(m, "relkind").and_then(Node::as_str);
    kind.is_some_and(|k| VIEW_KINDS.contains(&k) || MATVIEW_KINDS.contains(&k))
}

/// A base of a view as read: its schema (none for a bare name of `base_tables`), its name, and the member it was read
/// from (`base_relations` or `base_tables`).
pub(super) type Base<'a> = (Option<&'a str>, &'a str, &'static str);

/// THE BASES READ of a row that is an object: its `bases_word` and, where that word is `listed`, its bases in their
/// list's order (none otherwise), as the served reader takes a view's bases (derive_observed.py `base_keys` and
/// `bases_of`): `base_relations` where the row has the key, a list of objects each with a text `schema` and a text
/// `relname` (else that member is not read, and no base is guessed from `base_tables`); `base_tables` else, a list of
/// bare names. On a relation that is no view's or materialized view's kind neither member is read as bases.
pub(super) fn bases_read(m: &[(String, Node)]) -> (&'static str, Vec<Base<'_>>) {
    let tables = super::get(m, "base_tables");
    if !view_like(m) {
        return match tables {
            None => ("absent", Vec::new()),
            Some(Node::Null) => ("null", Vec::new()),
            Some(_) => ("on_relation", Vec::new()),
        };
    }
    if let Some(relations) = super::get(m, "base_relations") {
        let Node::Arr(a) = relations else { return ("relations_not_read", Vec::new()) };
        let read: Option<Vec<Base<'_>>> = a
            .iter()
            .map(|b| {
                let schema = b.get("schema")?.as_str()?;
                let relname = b.get("relname")?.as_str()?;
                Some((Some(schema), relname, "base_relations"))
            })
            .collect();
        return match read {
            None => ("relations_not_read", Vec::new()),
            Some(r) if r.is_empty() => ("empty", r),
            Some(r) => ("listed", r),
        };
    }
    match tables {
        None => ("absent", Vec::new()),
        Some(Node::Null) => ("null", Vec::new()),
        Some(Node::Arr(a)) => {
            let read: Option<Vec<Base<'_>>> = a.iter().map(|b| Some((None, b.as_str()?, "base_tables"))).collect();
            match read {
                None => ("item_not_text", Vec::new()),
                Some(r) if r.is_empty() => ("empty", r),
                Some(r) => ("listed", r),
            }
        }
        Some(_) => ("not_list", Vec::new()),
    }
}

/// The word of a row's `relacl`.
fn acl_word(acl: Option<&Node>) -> &'static str {
    match acl {
        None => "absent",
        Some(Node::Null) => "null",
        Some(Node::Arr(a)) if a.is_empty() => "empty",
        Some(n @ Node::Arr(_)) => match super::acl_read(n) {
            Some(_) => "read_whole",
            None => "item_not_read",
        },
        Some(_) => "not_list",
    }
}

/// The snapshot's `inherits` as the served reader reads it (derive_observed.py `inherits_read`): absent, unread, or
/// its links, each a (child, parent) pair of (schema, relname).
pub(super) enum Kin {
    Absent,
    Unread,
    Links(Vec<((String, String), (String, String))>),
}

/// The six members of a row of `inherits`, exactly.
const INHERITS_COLUMNS: [&str; 6] = ["child", "child_schema", "parent", "parent_schema", "seqno", "detach_pending"];

/// THE KIN READ, the first that applies, of the served reader's own tests in its order. The views are the
/// collection's `unreadable_views` where `collection` is an object and holds it, the empty list where it is an object
/// without it or no object. Where the snapshot has no key `inherits`: unread where the views are a list holding the
/// text `pg_inherits`, else absent. Where it has: unread where the views are no list or hold that text, `inherits`
/// is no list, a row is no object or its members are not exactly the six, one of the four names is no text, the
/// empty text or starts with a collector marker after trimming whitespace and U+001C through U+001F,
/// `seqno` is not an integer as written of 1 or more, or `detach_pending` is no boolean,
/// a link names one relation as child and parent, a child holds one `seqno` twice or
/// one link stands twice, or the links hold a loop; else the links. A snapshot not read gives absent: no key was read.
pub(super) fn kin_read(snapshot: Option<&[(String, Node)]>) -> Kin {
    let Some(s) = snapshot else { return Kin::Absent };
    let empty: &[Node] = &[];
    let views: Option<&[Node]> = match super::get(s, "collection") {
        Some(Node::Obj(c)) => match super::get(c, "unreadable_views") {
            None => Some(empty),
            Some(Node::Arr(a)) => Some(a),
            Some(_) => None,
        },
        _ => Some(empty),
    };
    let lists_inherits = |v: &[Node]| v.iter().any(|x| x.as_str() == Some("pg_inherits"));
    let Some(section) = super::get(s, "inherits") else {
        return if views.is_some_and(lists_inherits) { Kin::Unread } else { Kin::Absent };
    };
    match views {
        Some(v) if !lists_inherits(v) => {}
        _ => return Kin::Unread,
    }
    let Node::Arr(rows) = section else { return Kin::Unread };
    let mut links: Vec<((String, String), (String, String))> = Vec::new();
    let mut seqs: Vec<((String, String), String)> = Vec::new();
    for row in rows {
        let Node::Obj(m) = row else { return Kin::Unread };
        if m.len() != INHERITS_COLUMNS.len() || !INHERITS_COLUMNS.iter().all(|c| super::get(m, c).is_some()) {
            return Kin::Unread;
        }
        let mut names: Vec<String> = Vec::new();
        for column in ["child", "child_schema", "parent", "parent_schema"] {
            match super::get(m, column) {
                Some(Node::Str(t)) if !t.is_empty() && !withheld(t) => names.push(t.clone()),
                _ => return Kin::Unread,
            }
        }
        let seqno = match super::get(m, "seqno") {
            Some(Node::Num(t)) if positive_integer(t) => super::canonical(t),
            _ => return Kin::Unread,
        };
        if !matches!(super::get(m, "detach_pending"), Some(Node::Bool(_))) {
            return Kin::Unread;
        }
        let child = (names[1].clone(), names[0].clone());
        let parent = (names[3].clone(), names[2].clone());
        let seq = (child.clone(), seqno);
        if child == parent || seqs.contains(&seq) || links.iter().any(|(c, p)| *c == child && *p == parent) {
            return Kin::Unread;
        }
        seqs.push(seq);
        links.push((child, parent));
    }
    if has_loop(&links) { Kin::Unread } else { Kin::Links(links) }
}

fn withheld(t: &str) -> bool {
    let t = t.trim_matches(|c: char| c.is_whitespace() || ('\u{1c}'..='\u{1f}').contains(&c));
    t.starts_with("<withheld") || t.starts_with("[collect_pg:")
}

/// Whether a number's written text is an integer as written (no fraction, no exponent, no sign) of 1 or more.
fn positive_integer(t: &str) -> bool {
    !t.is_empty() && t.bytes().all(|b| b.is_ascii_digit()) && super::canonical(t) != "0"
}

/// Whether some relation reaches itself from parent to child along the links.
fn has_loop(links: &[((String, String), (String, String))]) -> bool {
    let nodes: Vec<&(String, String)> = links.iter().map(|(_, p)| p).collect();
    nodes.iter().any(|start| {
        let mut seen: Vec<&(String, String)> = vec![start];
        let mut todo: Vec<&(String, String)> = vec![start];
        while let Some(at) = todo.pop() {
            for (child, parent) in links {
                if parent == at {
                    if child == *start {
                        return true;
                    }
                    if !seen.contains(&child) {
                        seen.push(child);
                        todo.push(child);
                    }
                }
            }
        }
        false
    })
}

/// The word of a row's place among the links.
fn kin_word(m: &[(String, Node)], kin: &Kin, whole: bool) -> &'static str {
    let links = match kin {
        Kin::Absent => return "inherits_absent",
        Kin::Unread => return "inherits_unread",
        Kin::Links(l) => l,
    };
    let (Some(schema), Some(relname)) =
        (super::get(m, "schema").and_then(Node::as_str), super::get(m, "relname").and_then(Node::as_str))
    else {
        return "no_name";
    };
    let me = |r: &(String, String)| r.0 == schema && r.1 == relname;
    let parent = links.iter().any(|(_, p)| me(p));
    let child = links.iter().any(|(c, _)| me(c));
    match (parent, child) {
        (true, true) => "parent_and_child",
        (true, false) => "parent",
        (false, true) => "child",
        (false, false) if whole => "not_linked",
        (false, false) => "not_linked_not_whole",
    }
}

/// The snapshot's `objects` list where the snapshot reads as a JSON object and holds it as a list; none otherwise.
pub(super) fn objects(snapshot: Option<&[(String, Node)]>) -> Option<&[Node]> {
    match snapshot.and_then(|s| super::get(s, "objects")) {
        Some(Node::Arr(a)) => Some(a),
        _ => None,
    }
}

/// The bundle's own word that the snapshot's `objects` list was read whole: `list_word` of the list `objects` and
/// the view `pg_class`.
pub(super) fn objects_word(snapshot: Option<&[(String, Node)]>, sidecar: Option<&[(String, Node)]>) -> &'static str {
    list_word(snapshot, sidecar, "objects", "pg_class")
}

/// THE LIST WORD, the bundle's own word that the snapshot's list `key` was read whole, read as `schemas_word` reads
/// the `schemas` section (mod.rs) and then the collector's word against the list (the pair), the first that
/// applies: `views_unknown` where the snapshot does not read as a JSON object, or its `collection` is absent or no
/// object, or `collection.unreadable_views` is absent, no list, or a list holding an item that is no text;
/// `view_unreadable` where that list of texts holds the text `view`; `entries_unread` where the side file is not
/// handed, does not read as a JSON object, or its `entries` is absent or no list; `not_listed` where no item of
/// `entries` is an object whose `key` is the text `key`; `twice` where two or more are; `other` where that item's
/// `status` is none of the six words (absent, null or no text among them); the status as sent where it is one of
/// the four that are not `observed` or `observed_empty`. Of those two: `list_unread` where the snapshot's `key` is
/// absent or no list; `crossed_empty` where the status is `observed` and the list is empty; `crossed_rows` where it
/// is `observed_empty` and the list has rows; `rows_absent` where the item has no member `rows`; `rows_differ` where
/// it is null or not an integer as written equal to the list's count; else the status: the one pair read whole. The
/// decision after the view words is the one function's (listed.rs, `decide`).
pub(super) fn list_word(
    snapshot: Option<&[(String, Node)]>,
    sidecar: Option<&[(String, Node)]>,
    key: &str,
    view: &str,
) -> &'static str {
    let views = match snapshot.and_then(|s| super::get(s, "collection")) {
        Some(Node::Obj(c)) => match super::get(c, "unreadable_views") {
            Some(Node::Arr(a)) if a.iter().all(|v| v.as_str().is_some()) => a,
            _ => return "views_unknown",
        },
        _ => return "views_unknown",
    };
    if views.iter().any(|v| v.as_str() == Some(view)) {
        return "view_unreadable";
    }
    use super::listed::Decision as D;
    let list = match snapshot.and_then(|s| super::get(s, key)) {
        Some(Node::Arr(list)) => Some(list),
        _ => None,
    };
    match super::listed::decide(sidecar, key, list.map_or(0, Vec::len)) {
        D::EntriesUnread => "entries_unread",
        D::NotListed => "not_listed",
        D::Twice => "twice",
        D::Status(w) => w,
        D::Other => "other",
        _ if list.is_none() => "list_unread",
        D::ObservedBesideNone => "crossed_empty",
        D::EmptyBesideRows => "crossed_rows",
        D::RowsAbsent => "rows_absent",
        D::RowsNull | D::RowsNotCount | D::RowsDiffer => "rows_differ",
        D::Whole(status) => status,
    }
}


/// The section's columns in the served reader's order, each with whether a null is read there.
const COLUMNS: [(&str, bool); 9] = [
    ("relname", false),
    ("schema", false),
    ("relkind", false),
    ("owner", false),
    ("relacl", true),
    ("relrowsecurity", false),
    ("relforcerowsecurity", false),
    ("reloptions", true),
    ("base_tables", true),
];

/// THE SECTION's GATE, as the served reader gates `objects` (derive_observed.py `_section_check` and its unique
/// test), the collection's views aside (`objects_word` says those), the first that applies: `snapshot_unread` where
/// the snapshot does not read as a JSON object; `absent` where it has no key `objects`; `not_list`; then, of the
/// first row that fails, in the list's order and, within a row, in this order: `row_not_object`; `column_absent`
/// where a column of the nine is absent, `column_null` where one of the six that read no null is null (the
/// columns in their order, `COLUMNS`); `name_not_text` where `relname`, `schema` or `relkind` is no text;
/// `name_withheld` where `relname` or `schema` is the collector's withheld text (mod.rs, `name_withheld`);
/// `relkind_unclassified` where `relkind` is no kind of the served reader's lists nor a sequence's;
/// `bases_on_relation` where `base_tables` is not null on a row whose kind is not a view's or a materialized view's;
/// then `not_unique` where two rows hold one (schema, relname); `empty` where the list has no row; else `complete`.
pub(super) fn section_word(snapshot: Option<&[(String, Node)]>) -> &'static str {
    let Some(s) = snapshot else { return "snapshot_unread" };
    let rows = match super::get(s, "objects") {
        None => return "absent",
        Some(Node::Arr(a)) => a,
        Some(_) => return "not_list",
    };
    let mut keys: Vec<(&str, &str)> = Vec::new();
    for row in rows {
        let Node::Obj(m) = row else { return "row_not_object" };
        for (column, nullable) in COLUMNS {
            match super::get(m, column) {
                None => return "column_absent",
                Some(Node::Null) if !nullable => return "column_null",
                _ => {}
            }
        }
        let name = |c: &str| super::get(m, c).and_then(Node::as_str);
        let (Some(relname), Some(schema), Some(_)) = (name("relname"), name("schema"), name("relkind")) else {
            return "name_not_text";
        };
        if super::name_withheld(relname) || super::name_withheld(schema) {
            return "name_withheld";
        }
        if relkind_word(super::get(m, "relkind")) == "unclassified" {
            return "relkind_unclassified";
        }
        if !view_like(m) && !matches!(super::get(m, "base_tables"), Some(Node::Null)) {
            return "bases_on_relation";
        }
        keys.push((schema, relname));
    }
    if keys.iter().enumerate().any(|(i, k)| keys[..i].contains(k)) {
        return "not_unique";
    }
    if rows.is_empty() { "empty" } else { "complete" }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn link(child: &str, parent: &str) -> Kin {
        let row = Node::Obj(vec![
            ("child".into(), Node::Str(child.into())),
            ("child_schema".into(), Node::Str("public".into())),
            ("parent".into(), Node::Str(parent.into())),
            ("parent_schema".into(), Node::Str("public".into())),
            ("seqno".into(), Node::Num("1".into())),
            ("detach_pending".into(), Node::Bool(false)),
        ]);
        kin_read(Some(&[("inherits".into(), Node::Arr(vec![row]))]))
    }

    fn word(name: &str, kin: &Kin) -> &'static str {
        kin_word(&[("schema".into(), Node::Str("public".into())), ("relname".into(), Node::Str(name.into()))], kin, true)
    }

    #[test]
    fn withheld_parent_or_child_makes_inherits_unread() {
        let twin = link("t", "p");
        assert_eq!(word("t", &twin), "child");
        assert_eq!(word("p", &twin), "parent");
        for text in [
            "<withheld: structured value>",
            "\u{1c}<withheld: structured value>",
            "\u{1f}<withheld: structured value>",
            "\u{a0}<withheld: structured value>",
            " <withheld: structured value>",
            "\t<withheld: structured value>",
            "[collect_pg: ...]",
        ] {
            for (kin, peer) in [(link("t", text), "t"), (link(text, "p"), "p")] {
                assert!(matches!(kin, Kin::Unread), "{peer}: {text:?}");
                assert_eq!(word(peer, &kin), "inherits_unread", "{peer}: {text:?}");
            }
        }
    }

    #[test]
    fn zero_width_space_keeps_the_parent_or_child_name() {
        let text = "\u{200b}<withheld: structured value>";
        let twin = link("t", "p");
        let parent = link("t", text);
        let child = link(text, "p");
        assert_eq!(word("p", &twin), "parent");
        assert_eq!(word("t", &twin), "child");
        assert_eq!(word(text, &parent), word("p", &twin));
        assert_eq!(word("t", &parent), word("t", &twin));
        assert_eq!(word(text, &child), word("t", &twin));
        assert_eq!(word("p", &child), word("p", &twin));
    }
}
