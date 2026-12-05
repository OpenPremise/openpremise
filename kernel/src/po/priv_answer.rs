//! The maker of po.priv_answer, step 11: one fact a declared query, by its place in the declaration's list from 0,
//! written only where every row is bound (po.priv_doc's `declaration` reads `usable`); no fact otherwise. `answer`:
//! `held`, `not_held` or `not_read`, as the served M1 explorer answers the query over the lists read whole
//! (priv_read.rs, `answer`). `how`, where held: `direct` (a grant to the role or to all), `inherited` (to a role it
//! inherits), `superuser` (a superuser it is or can become), `after_set` (to a role it can become and inherit from);
//! `none` otherwise. `witness`, where held: the access item that grants it, as written; the owner's name where the
//! object's list is null (the owner's default); the superuser's name; null otherwise. `unread`, where not read: the
//! word of what was not read: `acl_not_list`, `acl_item_not_read`, `acl_grantor_not_a_role`,
//! `acl_public_grant_option`, `acl_name_withheld` (an item granting the privilege names the collector's withheld
//! text as its grantee or grantor, and no item answers held), and the served explorer's two gaps, `database_owner_grant` (its missing_premise) and
//! `broad_data_role` (its missing_method); `none` otherwise.

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

/// The kind this maker makes.
const KIND: &str = "po.priv_answer";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["index", "answer", "how", "witness", "unread"])?;
    let p = super::input(given.input)?;
    let read = super::priv_read::read(p)?;
    read.answers
        .iter()
        .enumerate()
        .map(|(index, a)| {
            // a place that does not fit the operand's integer is a count of ours that cannot be
            let index = i64::try_from(index).map_err(|_| Stop)?;
            Ok(Made {
                kind: KIND.to_string(),
                status: Status::Known,
                values: vec![
                    Value::Int(index.to_string()),
                    Value::Str(a.answer.to_string()),
                    Value::Str(a.how.to_string()),
                    a.witness.as_ref().map_or(Value::Null, |w| Value::Str(w.clone())),
                    Value::Str(a.unread.to_string()),
                ],
            })
        })
        .collect()
}
