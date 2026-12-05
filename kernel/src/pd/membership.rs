//! The maker of pd.sd_membership: one fact a read row of the snapshot's `memberships` (mod.rs, `memberships`: the list
//! shown, the row an object whose `member` and `roleid` are texts), from the snapshot alone. `row` is the row's place
//! in the list (0 first); `role` its `roleid`, the role GRANTED; `role_held`, never null, the first that applies of
//! `not_known` (the role list's word `roles_read` is not `complete`, or the role is the withheld-value text, which is
//! no name: a row whose `member` or `roleid` is that text is read, and the list is then not read whole), `held` (the
//! name stands on a read row of the snapshot's role list, mod.rs `role_list`, the one test pd.sd_role's maker reads;
//! this maker reads no declaration, so a declaration not read, which stops that maker, moves nothing here), `absent`.
//! A row that is not read is no fact.

use crate::json::Value;
use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.sd_membership";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 3] = ["row", "role", "role_held"];

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &OPERANDS)?;
    let p = super::input(given.input)?;
    let snap = super::snapshot(p);
    let (roles_read, names) = super::role_list(snap.as_deref());
    let (_, rows) = super::memberships(snap.as_deref());
    Ok(rows
        .into_iter()
        .map(|(i, role)| {
            let held = role_held(roles_read, &names, role);
            super::made(KIND, vec![Value::Int(i.to_string()), super::word(role), super::word(held)])
        })
        .collect())
}

/// One read row's `role_held`, from the role list's word and names and the row's granted role: `not_known` where the
/// list is not read whole or the role is the withheld-value text (no name), `held` where the role list reads that
/// name, `absent` otherwise.
pub(super) fn role_held(roles_read: &str, names: &[&str], role: &str) -> &'static str {
    if roles_read != "complete" || super::withheld(role) {
        "not_known"
    } else if names.contains(&role) {
        "held"
    } else {
        "absent"
    }
}
