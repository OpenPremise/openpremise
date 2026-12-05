//! The maker of po.repl_item, THE REPLICATION LISTS' ITEMS: one fact a row of each of the snapshot's sections
//! `replication_slots`, `publications`, `subscriptions` and `subscription_rels`, by its place in the list from 0,
//! written ONLY WHERE po.section_read's word of that section is `complete` (the snapshot's list read whole and the
//! collector's entries item saying so); where it is any other word no item of the
//! section is written. `name` is the row's key as a text: `slot_name`, `pubname` or `subname`, null where it is no
//! text; `schema` and `relname` are those of a `subscription_rels` row, null on the other lists or where no text.
//! `word`: `logical` where a slot's `slot_type` is the text `logical`, `not_logical` otherwise; `listed` for a
//! publication and a subscription relation; for a subscription, of its `subconninfo`: `conninfo_text` where it is a
//! text the collector did not withhold, `conninfo_withheld` where it withheld it (po.repl_doc, `withheld`),
//! `conninfo_not_text` otherwise; but `withheld` where a name of the row (`name`, `schema`, `relname`) is the
//! collector's withheld text (mod.rs, `name_withheld`), and then all three are null: a withheld text names nothing.
//! Names are kept as written.

use super::Node;
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

/// The kind this maker makes.
const KIND: &str = "po.repl_item";

/// The sections, in the order of the facts, and the column of each one's key.
const LISTS: &[(&str, &str)] =
    &[("replication_slots", "slot_name"), ("publications", "pubname"), ("subscriptions", "subname"), ("subscription_rels", "subname")];

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["list", "index", "name", "schema", "relname", "word"])?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let sidecar = super::object(&p.sidecar);
    let major = super::section_read::observed_major(p)?;
    let s = snapshot.as_deref();
    let mut out = Vec::new();
    for (list, key) in LISTS {
        if super::section_read::word_of(s, sidecar.as_deref(), list, major.as_deref()) != "complete" {
            continue;
        }
        for (index, row) in super::section_read::rows(s, list).unwrap_or(&[]).iter().enumerate() {
            let index = i64::try_from(index).map_err(|_| Stop)?;
            let text = |k: &str| row.get(k).and_then(Node::as_str).map_or(Value::Null, |t| Value::Str(t.to_string()));
            let rel = *list == "subscription_rels";
            let names = [text(key), if rel { text("schema") } else { Value::Null }, if rel { text("relname") } else { Value::Null }];
            let withheld = names.iter().any(|v| matches!(v, Value::Str(t) if super::name_withheld(t)));
            let mut values = vec![Value::Str(list.to_string()), Value::Int(index.to_string())];
            if withheld {
                values.extend([Value::Null, Value::Null, Value::Null, Value::Str("withheld".to_string())]);
            } else {
                values.extend(names);
                values.push(Value::Str(word(list, row).to_string()));
            }
            out.push(Made { kind: KIND.to_string(), status: Status::Known, values });
        }
    }
    Ok(out)
}

fn word(list: &str, row: &Node) -> &'static str {
    match list {
        "replication_slots" => {
            if row.get("slot_type").and_then(Node::as_str) == Some("logical") { "logical" } else { "not_logical" }
        }
        "subscriptions" => match row.get("subconninfo").and_then(Node::as_str) {
            Some(t) if super::repl_doc::withheld(t) => "conninfo_withheld",
            Some(_) => "conninfo_text",
            None => "conninfo_not_text",
        },
        _ => "listed",
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn node(t: &str) -> Node {
        super::super::read(t.as_bytes()).unwrap()
    }

    /// EXPECTED, written before the maker: the word of each planted row.
    #[test]
    fn each_item_carries_its_word() {
        assert_eq!(word("replication_slots", &node(r#"{"slot_type":"logical"}"#)), "logical");
        assert_eq!(word("replication_slots", &node(r#"{"slot_type":"physical"}"#)), "not_logical");
        assert_eq!(word("replication_slots", &node(r#"{"slot_type":1}"#)), "not_logical");
        assert_eq!(word("subscriptions", &node(r#"{"subconninfo":"host=a"}"#)), "conninfo_text");
        assert_eq!(word("subscriptions", &node(r#"{"subconninfo":"<withheld>"}"#)), "conninfo_withheld");
        assert_eq!(word("subscriptions", &node(r#"{"subconninfo":null}"#)), "conninfo_not_text");
        assert_eq!(word("publications", &node(r#"{}"#)), "listed");
        assert_eq!(word("subscription_rels", &node(r#"{}"#)), "listed");
    }
}
