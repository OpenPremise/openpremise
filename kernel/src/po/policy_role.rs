//! The maker of po.policy_role, step 13: one fact a role a policy names, written only where po.policy_item writes
//! its facts (the snapshot's `policies` read whole as rows, mod.rs `rows`) and only for a row whose `polroles` is a
//! list of texts (po.policy_item's `roles_word` `listed`): `policy`, the row's place from 0, `place`, the role's place
//! in the row's list from 0, and `role`, the text as written (the server writes `public` for every role). No fact is
//! written where po.policy_item writes none for a withheld name, nor for a row whose `roles_word` is `withheld`.

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

use super::Rows;

/// The kind this maker makes.
const KIND: &str = "po.policy_role";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["policy", "place", "role"])?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let Rows::Complete(rows) = super::rows(snapshot.as_deref(), "policies", &super::policy_item::POLICY_TEXTS) else {
        return Ok(Vec::new());
    };
    if super::policy_item::withheld_names(&rows) {
        return Ok(Vec::new());
    }
    let mut made = Vec::new();
    for (policy, row) in rows.iter().enumerate() {
        if super::policy_item::roles(row).is_some_and(super::policy_item::roles_withheld) {
            continue;
        }
        for (place, role) in super::policy_item::roles(row).unwrap_or(&[]).iter().enumerate() {
            // a place that does not fit the operand's integer is a count of ours that cannot be
            let int = |i: usize| i64::try_from(i).map(|i| Value::Int(i.to_string())).map_err(|_| Stop);
            made.push(Made {
                kind: KIND.to_string(),
                status: Status::Known,
                values: vec![int(policy)?, int(place)?, Value::Str(role.as_str().unwrap_or("").to_string())],
            });
        }
    }
    Ok(made)
}
