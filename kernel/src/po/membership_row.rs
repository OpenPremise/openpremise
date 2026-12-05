//! The maker of po.membership_row, step 8: one fact a row of the snapshot's `memberships`, by its place in the list
//! from 0, written ONLY WHERE po.su4_doc's `memberships_read` is `complete` (mod.rs, `memberships`); where it is
//! `unread` or `row_unreadable` no row fact is written, for any row. A text the collector withheld (mod.rs,
//! `name_withheld`) is no name: it equals no role's, member's or collection role's name, itself included. `role_word`,
//! of the row's `roleid` (mod.rs, `role_word`): `withheld`, `database_owner`, `danger`, `data`, `monitor_three`,
//! `builtin_other` (any other text beginning `pg_`) or `other`, the first that applies. `member_word`, of the row's
//! `member` (mod.rs, `member_word`): `withheld`, `database_owner`, `collection` (the collection role's name, where it
//! is named), `side_file_not_read` (the name the snapshot gives the collection role, where the side file was not read,
//! so that nothing was read that could unname it), `monitor` or `other`. `collection_word`, the same on every row
//! (mod.rs, `collection_word`): `not_named`, `side_file_not_read` where the snapshot names the collection role and the
//! side file was not read, `withheld` where the collection role is the withheld text, `named_has_members` where some
//! row's `roleid` is the collection role's name, `members_unknown` where none is and some row's `roleid` is the withheld
//! text, else `named_no_members`. The collection role is withheld where the snapshot or the side file names it by the
//! withheld text, whichever of the two that is (mod.rs, `member_role_read`). Names are compared as written, letter for
//! letter.

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

use super::Memberships;

/// The kind this maker makes.
const KIND: &str = "po.membership_row";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["index", "role_word", "member_word", "collection_word"])?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let sidecar = super::object(&p.sidecar);
    let Memberships::Complete(rows) = super::memberships(snapshot.as_deref()) else { return Ok(Vec::new()) };
    if super::memberships_missing_observed_privilege(&rows, snapshot.as_deref(), sidecar.as_deref()) {
        return Ok(Vec::new());
    }
    let role = super::member_role_read(snapshot.as_deref(), sidecar.as_deref());
    let collection = super::collection_word(&rows, role);
    rows.iter()
        .enumerate()
        .map(|(index, (member, roleid))| {
            // a place that does not fit the operand's integer is a count of ours that cannot be
            let index = i64::try_from(index).map_err(|_| Stop)?;
            Ok(Made {
                kind: KIND.to_string(),
                status: Status::Known,
                values: vec![
                    Value::Int(index.to_string()),
                    Value::Str(super::role_word(roleid).to_string()),
                    Value::Str(super::member_word(member, role).to_string()),
                    Value::Str(collection.to_string()),
                ],
            })
        })
        .collect()
}
