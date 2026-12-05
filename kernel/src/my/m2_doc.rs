//! The maker of my.m2_doc: one fact for an admitted submission, none for a document not admitted. `anon_sent` what
//! `declared_policy.anonymous_access_allowed` holds (`not_sent` where `declared_policy` is no object or lacks the
//! key); `m2d_policy_sent` what the submission holds at `declared_policy`; `mysql_user_read` of `mysql_user` and
//! `user_rows_read` of `grant_tables.user`, each `not_sent`, `other_type`, `no_row` (a list with no item) or
//! `complete`; `user_source` what the submission's own list `sources` says of the user table's read (below);
//! `wild_sent`, `wildlist_sent` and `dual_sent` what `declared_policy.wildcard_hosts_allowed`,
//! `declared_policy.wildcard_host_accounts` and `declared_policy.dual_password_accounts` hold, each `not_sent` where
//! `declared_policy` is no object or lacks the key.

use super::{Doc, Node, admitted, known};
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

const KIND: &str = "my.m2_doc";

const OPERANDS: [&str; 9] = [
    "doc",
    "anon_sent",
    "m2d_policy_sent",
    "mysql_user_read",
    "user_rows_read",
    "user_source",
    "wild_sent",
    "wildlist_sent",
    "dual_sent",
];

pub fn make(given: &Handed) -> Returned {
    known(given.kinds, KIND, &OPERANDS)?;
    let doc = match admitted(given.input)? {
        Some(d) => d,
        None => return Ok(Vec::new()),
    };
    let user_rows = match doc.get(0, "grant_tables") {
        None => "not_sent",
        Some(g) if doc.sent(g, false) != "object" => "other_type",
        Some(g) => doc.list_read(doc.get(g, "user")),
    };
    let s = |w: &str| Value::Str(w.to_string());
    Ok(vec![Made {
        kind: KIND.to_string(),
        status: Status::Known,
        values: vec![
            s("submission"),
            s(doc.anon_sent()),
            s(doc.sent_at(0, "declared_policy", false)),
            s(doc.mysql_user_read()),
            s(user_rows),
            s(user_source(&doc)),
            s(doc.policy_sent("wildcard_hosts_allowed")),
            s(doc.policy_sent("wildcard_host_accounts")),
            s(doc.policy_sent("dual_password_accounts")),
        ],
    }])
}

/// The four words of `status` written as themselves.
const STATUS_WORDS: [&str; 4] = ["supplied", "unreadable", "absent", "not_collected"];

/// What the submission's own list `sources` says of the user table's read: `sources_not_a_list` where the submission
/// has no key `sources` or it is no list; `not_listed` where no item of it is an object whose `name` is the text
/// `mysql.user`; `twice` where two or more are; else, of that one item's `status`, the word itself where it is one of
/// the four, and `other` for any other value, a value that is no text and a missing key among them. An item that is
/// no object is passed over. The item is found by that exact name, as sent; nothing is folded or trimmed.
fn user_source(doc: &Doc) -> &'static str {
    let items = match doc.get(0, "sources").and_then(|v| doc.items(v)) {
        Some(i) => i,
        None => return "sources_not_a_list",
    };
    let is_text = |at: Option<usize>, word: &str| match at.map(|v| &doc.nodes[v]) {
        Some(Node::Str(t)) => t.iter().copied().eq(word.encode_utf16()),
        _ => false,
    };
    let mut named = items.iter().copied().filter(|&it| is_text(doc.get(it, "name"), "mysql.user"));
    let one = match (named.next(), named.next()) {
        (None, _) => return "not_listed",
        (Some(one), None) => one,
        (Some(_), Some(_)) => return "twice",
    };
    let status = doc.get(one, "status");
    STATUS_WORDS.iter().copied().find(|w| is_text(status, w)).unwrap_or("other")
}
