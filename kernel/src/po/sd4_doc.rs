//! The maker of po.sd4_doc, step 2: one fact, always written, its `doc` the word `snapshot`. `schemas_word` is the
//! bundle's own word that the snapshot's `schemas` section was read whole (mod.rs, `schemas_word`). `schemas_read` is
//! the state of the snapshot's `schemas` list, the first that applies: `unread` where the snapshot does not read as a
//! JSON object or holds no `schemas` list; `no_row` where the list has no item; `row_unreadable` where an item is no
//! object or its `nspname` is absent or no text; `name_twice` where two items hold one text at `nspname`;
//! `no_catalog_row` where no item's `nspname` is the text `pg_catalog`; `complete` otherwise. `pubacl_state` is the
//! state of the public schema's access list, the first that applies: `schemas_not_read` where `schemas_read` is any
//! word but `complete`, the list not having been read whole; `no_schema` where `schemas_read` is `complete` and no
//! item is an object whose `nspname` is the text `public`; then, of that item's
//! `nspacl`: `absent` where the item has no key `nspacl`; `null` where it is JSON null; `unreadable` where it is
//! no list, or an item is no text or is not read by the access item's grammar; `empty` where it is a list with no
//! item; `listed` otherwise. Names are exact: no letter case is folded and nothing is trimmed.

use super::Node;
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "po.sd4_doc";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["doc", "schemas_word", "schemas_read", "pubacl_state"])?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let sidecar = super::object(&p.sidecar);
    let word = super::schemas_word(snapshot.as_deref(), sidecar.as_deref());
    let rows = super::schemas(snapshot.as_deref());
    let read = schemas_read(rows);
    let pubacl = pubacl_state(read, rows);
    Ok(vec![Made {
        kind: KIND.to_string(),
        status: Status::Known,
        values: ["snapshot", word, read, pubacl].iter().map(|w| Value::Str(w.to_string())).collect(),
    }])
}

/// The word of `schemas_read`, of the snapshot's `schemas` list where it was read as a list.
fn schemas_read(rows: Option<&[Node]>) -> &'static str {
    match rows {
        None => "unread",
        Some([]) => "no_row",
        Some(r) if r.iter().any(|row| super::nspname(row).is_none()) => "row_unreadable",
        Some(r) => {
            let names: Vec<&str> = r.iter().filter_map(super::nspname).collect();
            if names.iter().enumerate().any(|(i, n)| names[..i].contains(n)) {
                "name_twice"
            } else if !names.contains(&"pg_catalog") {
                "no_catalog_row"
            } else {
                "complete"
            }
        }
    }
}

/// The word of `pubacl_state`: `schemas_not_read` where `read` (the word of `schemas_read`) is not `complete`; else the
/// state of the public schema's access list.
fn pubacl_state(read: &str, rows: Option<&[Node]>) -> &'static str {
    let Some(r) = rows.filter(|_| read == "complete") else { return "schemas_not_read" };
    let public: Vec<&Node> = r.iter().filter(|row| super::nspname(row) == Some("public")).collect();
    match public.as_slice() {
        [] => "no_schema",
        // `complete` holds no name twice, so one public item is the most there can be
        [one, ..] => match one.get("nspacl") {
            None => "absent",
            Some(Node::Null) => "null",
            Some(acl) => match super::acl_read(acl) {
                None => "unreadable",
                Some(items) if items.is_empty() => "empty",
                Some(_) => "listed",
            },
        },
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::trunk::step::Optional;

    /// The word pair (`schemas_read`, `pubacl_state`) of a snapshot's bytes.
    fn words(snapshot: &str) -> (&'static str, &'static str) {
        let o = Optional::Handed(snapshot.as_bytes().to_vec());
        let obj = super::super::object(&o);
        let rows = super::super::schemas(obj.as_deref());
        let read = schemas_read(rows);
        (read, pubacl_state(read, rows))
    }

    #[test]
    fn unread_schemas_say_schemas_not_read() {
        // not a JSON object
        assert_eq!(words("[1]"), ("unread", "schemas_not_read"));
        // a name written twice in one object is no JSON to the reader
        assert_eq!(words(r#"{"schemas":[],"schemas":[]}"#), ("unread", "schemas_not_read"));
        // a byte-order mark is no JSON
        assert_eq!(words("\u{feff}{\"schemas\":[]}"), ("unread", "schemas_not_read"));
        // no list of schemas
        assert_eq!(words(r#"{"schemas":{}}"#), ("unread", "schemas_not_read"));
        assert_eq!(words(r#"{"schemas":[]}"#), ("no_row", "schemas_not_read"));
        assert_eq!(words(r#"{"schemas":[1]}"#), ("row_unreadable", "schemas_not_read"));
        // a public item is there, but the list is not read whole
        assert_eq!(
            words(r#"{"schemas":[{"nspname":"public","nspacl":["=U/x"]},{"nspname":"public"}]}"#),
            ("name_twice", "schemas_not_read")
        );
        assert_eq!(
            words(r#"{"schemas":[{"nspname":"public","nspacl":null}]}"#),
            ("no_catalog_row", "schemas_not_read")
        );
    }

    #[test]
    fn read_schemas_keep_their_words() {
        let cat = r#"{"nspname":"pg_catalog"}"#;
        assert_eq!(words(&format!(r#"{{"schemas":[{cat}]}}"#)), ("complete", "no_schema"));
        assert_eq!(words(&format!(r#"{{"schemas":[{cat},{{"nspname":"public"}}]}}"#)), ("complete", "absent"));
        assert_eq!(
            words(&format!(r#"{{"schemas":[{cat},{{"nspname":"public","nspacl":null}}]}}"#)),
            ("complete", "null")
        );
        assert_eq!(
            words(&format!(r#"{{"schemas":[{cat},{{"nspname":"public","nspacl":[]}}]}}"#)),
            ("complete", "empty")
        );
        assert_eq!(
            words(&format!(r#"{{"schemas":[{cat},{{"nspname":"public","nspacl":"x"}}]}}"#)),
            ("complete", "unreadable")
        );
    }
}
