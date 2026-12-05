//! The maker of pd.schema: one fact a read row of the snapshot's `schemas` (mod.rs, `schema_rows`: the list shown, the
//! row an object whose `nspname` is a text, a name on two rows no fact). `owner` the row's `nspowner`, null where
//! absent or no text; `acl_state` its `nspacl` by the access list's one test (`null`, `unreadable`, `listed`);
//! `owner_held`, never null, as pd.sd_membership's `role_held` (mod.rs, `held_word`): `not_known` where the role list is
//! not read whole or the owner is the withheld-value text (no name), `held` where a pd.sd_role fact is written for the
//! owner, `absent` otherwise, a null owner among them; then the document's words (mod.rs, `doc`). No fact where the
//! document's words are not made (pd.function's rule).

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.schema";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 11] = [
    "name",
    "owner",
    "acl_state",
    "owner_held",
    "fn_owner",
    "roles_read",
    "untr_state",
    "edges_read",
    "fpath_read",
    "spath_read",
    "schemas_read",
];

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &OPERANDS)?;
    let p = super::input(given.input)?;
    if !super::session_files_handed(p) {
        return super::not_handed_gap(given.kinds, KIND);
    }
    let (decl, snap) = super::read_both(p)?;
    let d = match super::doc(p, &decl, snap.as_deref()) {
        Some(d) => d,
        None => return Ok(Vec::new()),
    };
    let w = super::word;
    Ok(d.schemas
        .iter()
        .map(|(name, row)| {
            let owner = crate::json::get(row, "nspowner").and_then(crate::json::Value::as_str);
            let (acl_state, _) = super::access_list(crate::json::get(row, "nspacl"));
            super::made(
                KIND,
                vec![
                    w(name),
                    super::text_or_null(owner),
                    w(acl_state),
                    w(super::held_word(&d, owner)),
                    super::text_or_null(d.fn_owner),
                    w(d.roles_read),
                    w(d.untr_state),
                    w(d.edges_read),
                    w(d.fpath_read),
                    w(d.spath_read),
                    w(d.schemas_read),
                ],
            )
        })
        .collect())
}
