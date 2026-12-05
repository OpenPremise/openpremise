//! The maker of po.policy_item, step 12: one fact a row of the snapshot's `policies` (the server's row-security
//! policies, pg_policy), by its place in the list from 0, written ONLY WHERE the section reads whole as rows (mod.rs,
//! `rows`: a list whose every item is an object with a text `polname`, a text `polrelid` and a text `schema`); where
//! it does not, no fact is written, for any row, and po.policy_doc says why. `schema`, `relation` and `name` are the
//! row's `schema`, `polrelid` and `polname` as written. `command`, of the row's `polcmd`, the server's letter:
//! `select` (`r`), `insert` (`a`), `update` (`w`), `delete` (`d`), `all` (`*`), else `other`. `mode`, of the row's
//! `polpermissive`: `permissive` where it is true, `restrictive` where it is false, `not_boolean` otherwise.
//! `roles_word`, of the row's `polroles`: `listed` where it is a list of texts with at least one item (each is a
//! po.policy_role fact), `empty` where it is a list with none, `withheld` where an item is the collector's withheld
//! text (mod.rs, `name_withheld`: no role, and no po.policy_role fact is written for the row), `unreadable` otherwise.
//! A ROW WHOSE `schema`, `polrelid` OR `polname` IS THE WITHHELD TEXT names no policy: no fact is written, for any
//! row, and po.policy_doc's `policies_read` says `name_withheld` (`withheld_names`).

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

use super::{Node, Rows};

/// The kind this maker makes.
const KIND: &str = "po.policy_item";

/// The texts a policy row must hold to be read.
pub(super) const POLICY_TEXTS: [&str; 3] = ["polname", "polrelid", "schema"];

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["index", "schema", "relation", "name", "command", "mode", "roles_word"])?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let Rows::Complete(rows) = super::rows(snapshot.as_deref(), "policies", &POLICY_TEXTS) else {
        return Ok(Vec::new());
    };
    if withheld_names(&rows) {
        return Ok(Vec::new());
    }
    rows.iter()
        .enumerate()
        .map(|(index, row)| {
            // a place that does not fit the operand's integer is a count of ours that cannot be
            let index = i64::try_from(index).map_err(|_| Stop)?;
            let text = |key: &str| super::get(row, key).and_then(Node::as_str).unwrap_or("");
            let command = match super::get(row, "polcmd").and_then(Node::as_str) {
                Some("r") => "select",
                Some("a") => "insert",
                Some("w") => "update",
                Some("d") => "delete",
                Some("*") => "all",
                _ => "other",
            };
            let mode = match super::get(row, "polpermissive") {
                Some(Node::Bool(true)) => "permissive",
                Some(Node::Bool(false)) => "restrictive",
                _ => "not_boolean",
            };
            let roles = match roles(row) {
                Some(r) if roles_withheld(r) => "withheld",
                Some([]) => "empty",
                Some(_) => "listed",
                None => "unreadable",
            };
            let words = [text("schema"), text("polrelid"), text("polname"), command, mode, roles];
            let mut values = vec![Value::Int(index.to_string())];
            values.extend(words.iter().map(|w| Value::Str(w.to_string())));
            Ok(Made { kind: KIND.to_string(), status: Status::Known, values })
        })
        .collect()
}

/// Whether a row read whole names a policy by the collector's withheld text: its `schema`, `polrelid` or `polname`.
pub(super) fn withheld_names(rows: &[&[(String, Node)]]) -> bool {
    rows.iter().any(|row| POLICY_TEXTS.iter().any(|k| super::get(row, k).and_then(Node::as_str).is_some_and(super::name_withheld)))
}

/// Whether a policy's list of role texts holds the collector's withheld text.
pub(super) fn roles_withheld(roles: &[Node]) -> bool {
    roles.iter().any(|r| r.as_str().is_some_and(super::name_withheld))
}

/// A policy row's `polroles` where it is a list of texts; none otherwise.
pub(super) fn roles(row: &[(String, Node)]) -> Option<&[Node]> {
    match super::get(row, "polroles") {
        Some(Node::Arr(a)) if a.iter().all(|v| v.as_str().is_some()) => Some(a),
        _ => None,
    }
}
