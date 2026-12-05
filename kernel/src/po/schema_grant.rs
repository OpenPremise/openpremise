//! The maker of po.schema_grant: one fact an item of the access list of each schema row, written ONLY WHERE
//! po.schema_doc's `schemas_read` is `complete` and the row's `acl_state` is `items` (every item read by the access
//! item's grammar); the rows in the list's order and each row's items in theirs. `schema`, the row's `nspname`;
//! `index`, the item's place in `nspacl` from 0; `create`, whether its PRIVILEGES hold `C`; `grantee_word` (mod
//! access_lists, `grantee_word`): `public` (the empty grantee), `database_owner` or `named`; `grantee`, the grantee's
//! name, unquoted as the served reader unquotes it, null for PUBLIC. Beside po.schema_acl_item, which it leaves as it
//! is: this kind carries the grantee.

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

use super::access_lists::{self as al, Section};

/// The kind this maker makes.
const KIND: &str = "po.schema_grant";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["schema", "index", "create", "grantee_word", "grantee"])?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let sidecar = super::object(&p.sidecar);
    let Section::Complete(rows) = al::section(snapshot.as_deref(), sidecar.as_deref(), &al::SCHEMAS) else { return Ok(Vec::new()) };
    let mut made = Vec::new();
    for (name, m) in &rows {
        for (index, (create, grantee)) in al::acl(super::get(m, "nspacl")).1.into_iter().enumerate() {
            // a place that does not fit the operand's integer is a count of ours that cannot be
            let index = i64::try_from(index).map_err(|_| Stop)?;
            made.push(Made {
                kind: KIND.to_string(),
                status: Status::Known,
                values: vec![
                    Value::Str(name.to_string()),
                    Value::Int(index.to_string()),
                    Value::Bool(create),
                    Value::Str(al::grantee_word(grantee.as_deref()).to_string()),
                    grantee.filter(|g| !super::name_withheld(g)).map_or(Value::Null, Value::Str),
                ],
            });
        }
    }
    Ok(made)
}
