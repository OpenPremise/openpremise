//! The maker of po.database_grant: one fact an item of the `datacl` of each database row, written ONLY WHERE
//! po.database_doc's `databases_read` is `complete` and the row's `datacl_state` (po.database_row) is `items` (every
//! item read by the access item's grammar); the rows in the list's order and each row's items in theirs. Every
//! database is read, the current one and the others, as the served reader of CVE-2023-39417 reads every connectable
//! database's list; po.database_row says which is current and which takes connections. A null `datacl` (the owner's
//! default list) makes no item fact: po.database_row says `null`. `datname`, the row's name; `index`, the item's
//! place from 0; `create`, whether its PRIVILEGES hold `C`; `grantee_word` (mod access_lists, `grantee_word`):
//! `public`, `database_owner` or `named`; `grantee`, the grantee's name, unquoted as the served reader unquotes it,
//! null for PUBLIC.

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

use super::access_lists::{self as al, Section};

/// The kind this maker makes.
const KIND: &str = "po.database_grant";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["datname", "index", "create", "grantee_word", "grantee"])?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let sidecar = super::object(&p.sidecar);
    let Section::Complete(rows) = al::section(snapshot.as_deref(), sidecar.as_deref(), &al::DATABASES) else { return Ok(Vec::new()) };
    let mut made = Vec::new();
    for (name, m) in &rows {
        for (index, (create, grantee)) in al::acl(super::get(m, "datacl")).1.into_iter().enumerate() {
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
