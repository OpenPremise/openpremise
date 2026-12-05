//! The maker of pd.schema_acl_item: one fact an item of a read schema's `nspacl`, only where that schema's list is
//! `listed` (mod.rs, `access_list`, by THE ACCESS ITEM's GRAMMAR, which reads no item whose grantee is the
//! withheld-value text, quoted or not: that schema's list is then `unreadable` and no fact is made from it). `schema`
//! and `index` (0 first) its identity; `grantee` (a quoted name its inside; THE EMPTY TEXT for the item with no
//! grantee); `create` and `usage`, whether its privilege letters hold `C`, `U`; `to_all`, never null, whether it has
//! no grantee: every account; `grantee_held`, never null: `not_known` where the role list is not read whole; `held`
//! where the item is for every account, or a pd.sd_role fact is written for its unquoted grantee (mod.rs,
//! `held_word`); `absent` otherwise, A QUOTED GRANTEE AMONG THEM whether or not a
//! role of that name stands (the lane's open item 5: not established where it could have held, never the other way);
//! then the document's words. No fact where the document's words are not made (pd.function's rule).

use crate::json::Value;
use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.schema_acl_item";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 15] = [
    "schema",
    "index",
    "grantee",
    "create",
    "usage",
    "to_all",
    "grantee_held",
    "fn_owner",
    "roles_read",
    "untr_state",
    "untr_listed",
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
    let mut made = Vec::new();
    for (name, row) in &d.schemas {
        let (state, items) = super::access_list(crate::json::get(row, "nspacl"));
        if state != "listed" {
            continue;
        }
        for (i, it) in items.iter().enumerate() {
            let held = if d.roles_read != "complete" {
                "not_known"
            } else if it.to_all {
                "held"
            } else if it.quoted {
                "absent"
            } else {
                super::held_word(&d, Some(&it.grantee))
            };
            made.push(super::made(
                KIND,
                vec![
                    w(name),
                    Value::Int(i.to_string()),
                    w(&it.grantee),
                    Value::Bool(it.letters.contains('C')),
                    Value::Bool(it.letters.contains('U')),
                    Value::Bool(it.to_all),
                    w(held),
                    super::text_or_null(d.fn_owner),
                    w(d.roles_read),
                    w(d.untr_state),
                    w(d.untr_listed),
                    w(d.edges_read),
                    w(d.fpath_read),
                    w(d.spath_read),
                    w(d.schemas_read),
                ],
            ));
        }
    }
    Ok(made)
}
