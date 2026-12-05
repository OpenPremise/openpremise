//! The maker of po.policy_doc, step 14, the snapshot's policies section: one fact, always written, its `doc` the
//! word `snapshot`. `policies_read`: `unread` where the snapshot does not read as a JSON object or holds no list at
//! `policies`; `row_unreadable` where an item is no object or its `polname`, `polrelid` or `schema` is no text;
//! `name_withheld` where one of those is the collector's withheld text (po.policy_item, `withheld_names`); else
//! `complete` (mod.rs, `rows`). `list_word`, the collector's word that the list was read whole, read against the
//! list the snapshot holds (mod.rs, `pair_list_word`, the key `policies` and the view `pg_policy`).
//!
//! `any_policy`, the precondition of CVE-2024-10976, at least one row-security policy, as the served reader reads it
//! (cve_rules.py `pre_2024_10976`): `present` where an item of the list is an object with a text `polname`,
//! `any_witness` the first such name in the list's order that is not the collector's withheld text (mod.rs,
//! `name_withheld`: never a witness); else `not_read`, `any_not_read` the first that applies:
//! `policies_not_read` (no list), `name_withheld` (a row's name is that text), `row_unreadable` (a row not read), `side_file_not_read` (the side file does not
//! read as a JSON object) or `list_not_whole` (the list word is not `observed` or `observed_empty`: a crossed pair
//! or a `rows` other than the count among them); else `absent`,
//! `any_not_read` the word `none`: an empty list read whole. The witness is the empty text but where the word is
//! `present`.

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

use super::{Node, Rows};

/// The kind this maker makes.
const KIND: &str = "po.policy_doc";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["doc", "policies_read", "list_word", "any_policy", "any_not_read", "any_witness"])?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let sidecar = super::object(&p.sidecar);
    let read = match super::rows(snapshot.as_deref(), "policies", &super::policy_item::POLICY_TEXTS) {
        Rows::Unread => "unread",
        Rows::RowUnreadable => "row_unreadable",
        Rows::Complete(r) if super::policy_item::withheld_names(&r) => "name_withheld",
        Rows::Complete(_) => "complete",
    };
    let list = super::pair_list_word(snapshot.as_deref(), sidecar.as_deref(), "policies", "pg_policy");
    let section = super::section(snapshot.as_deref(), "policies");
    fn polname(r: &Node) -> Option<&str> {
        r.get("polname").and_then(Node::as_str)
    }
    let named = section.and_then(|a| a.iter().filter_map(polname).find(|n| !super::name_withheld(n)));
    let withheld = section.is_some_and(|a| a.iter().filter_map(polname).any(super::name_withheld));
    let (any, why, witness) = match (section, named) {
        (_, Some(name)) => ("present", "none", name),
        (None, _) => ("not_read", "policies_not_read", ""),
        _ if withheld => ("not_read", "name_withheld", ""),
        _ if read == "row_unreadable" => ("not_read", "row_unreadable", ""),
        _ if sidecar.is_none() => ("not_read", "side_file_not_read", ""),
        _ if !super::whole(list) => ("not_read", "list_not_whole", ""),
        _ => ("absent", "none", ""),
    };
    Ok(vec![Made {
        kind: KIND.to_string(),
        status: Status::Known,
        values: ["snapshot", read, list, any, why, witness].iter().map(|w| Value::Str(w.to_string())).collect(),
    }])
}
