//! The maker of my.m2_urow: one fact for each item of `grant_tables.user`, `index` its place counted from 0, where
//! the submission is admitted, `grant_tables` is an object and its `user` a list; none otherwise (my.m2_doc's
//! `user_rows_read` says which). An item that is no object is still one fact at its place, its `m2u_entry_sent`
//! saying what it is, every text and number of it null and every `_sent` of its keys `not_sent`. `host` and
//! `host_wild` are of the item's `Host`, `m2u_hs` of its `has_secondary_password`; `m2u_wild`, `m2u_wild_sent`,
//! `m2u_wildlist` and `m2u_duallist` are of `declared_policy`, and `mysql_user_read` is the document's word for
//! `mysql_user`, each the same on every fact of the document; `m2u_lock_keys` how many of six names the item holds;
//! `m2u_entry_keys`, the same on every fact of the document, `user_list_not_read` where `mysql_user` is not sent or is
//! no list (a submission that was not read gives no fact), `one_not_text` where `mysql_user` is a list and some item of
//! it is no object, or holds no text at `User`, or holds no text at `Host` (a key not sent among them), and `each_text`
//! otherwise (a read list whose items all hold their texts, a list with no item included).
//! The membership `m2u_entry` on the paper is filled by the read, not here.

use super::{Doc, Node, admitted, item_values, known, lock_keys};
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

const KIND: &str = "my.m2_urow";

const OPERANDS: [&str; 24] = [
    "index",
    "user",
    "user_sent",
    "host_sent",
    "fla_sent",
    "plt_sent",
    "pl_sent",
    "m2u_entry_sent",
    "m2u_locked_sent",
    "m2u_plugin_sent",
    "m2u_hs_sent",
    "m2u_anon",
    "m2u_anon_sent",
    "user_len",
    "host",
    "host_wild",
    "m2u_wild",
    "m2u_wild_sent",
    "m2u_wildlist",
    "m2u_hs",
    "m2u_duallist",
    "mysql_user_read",
    "m2u_lock_keys",
    "m2u_entry_keys",
];

pub fn make(given: &Handed) -> Returned {
    known(given.kinds, KIND, &OPERANDS)?;
    let doc = match admitted(given.input)? {
        Some(d) => d,
        None => return Ok(Vec::new()),
    };
    let items = match doc.get(0, "grant_tables").and_then(|g| doc.get(g, "user")).and_then(|v| doc.items(v)) {
        Some(a) => a,
        None => return Ok(Vec::new()),
    };
    let keys = entry_keys(&doc);
    items
        .iter()
        .enumerate()
        .map(|(i, at)| {
            let mut values = item_values(&doc, i, *at, false)?;
            values.push(Value::Str(doc.mysql_user_read().to_string()));
            values.push(lock_keys(&doc, *at));
            values.push(Value::Str(keys.to_string()));
            Ok(Made { kind: KIND.to_string(), status: Status::Known, values })
        })
        .collect()
}

/// The word of `m2u_entry_keys`, of the document's `mysql_user`: `user_list_not_read` where it is not sent or is no
/// list; `one_not_text` where it is a list and some item of it is no object, or holds no text at `User`, or holds no
/// text at `Host`; `each_text` otherwise.
fn entry_keys(doc: &Doc) -> &'static str {
    let text = |at: usize, key: &str| matches!(doc.get(at, key).map(|v| &doc.nodes[v]), Some(Node::Str(_)));
    match doc.get(0, "mysql_user").and_then(|v| doc.items(v)) {
        None => "user_list_not_read",
        Some(items) if items.iter().any(|at| !(text(*at, "User") && text(*at, "Host"))) => "one_not_text",
        Some(_) => "each_text",
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn word(submission: &str) -> &'static str {
        entry_keys(&super::super::read(submission.as_bytes()).expect("the planted submission reads"))
    }

    #[test]
    fn an_unread_user_list_says_user_list_not_read() {
        assert_eq!(word("{}"), "user_list_not_read");
        assert_eq!(word(r#"{"mysql_user":null}"#), "user_list_not_read");
        assert_eq!(word(r#"{"mysql_user":"x"}"#), "user_list_not_read");
        assert_eq!(word(r#"{"mysql_user":{}}"#), "user_list_not_read");
    }

    #[test]
    fn a_read_user_list_keeps_its_words() {
        assert_eq!(word(r#"{"mysql_user":[]}"#), "each_text");
        assert_eq!(word(r#"{"mysql_user":[{"User":"a","Host":"h"}]}"#), "each_text");
        assert_eq!(word(r#"{"mysql_user":[{"User":"a"}]}"#), "one_not_text");
        assert_eq!(word(r#"{"mysql_user":[1]}"#), "one_not_text");
    }
}
