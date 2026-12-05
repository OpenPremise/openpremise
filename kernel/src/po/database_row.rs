//! The maker of po.database_row: one fact a row of the snapshot's `databases`, written ONLY WHERE
//! po.database_doc's `databases_read` is `complete`; else no row fact, for any row. `datname`, the row's name;
//! `current_word`, its `is_current`, and `allowconn_word`, its `datallowconn`: `yes`, `no`, or `not_boolean` (mod
//! access_lists, `bool_word`); `owner_word` and `owner`, its `owner`: `named` with the name, or `not_text` with null;
//! `datacl_state`, its `datacl` (mod access_lists, `acl`): `null` (the owner's default list), `not_list`, `empty`,
//! `item_unreadable`, or `items` (each item then a po.database_grant fact keyed by this row's name).

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

use super::access_lists::{self as al, Section};

/// The kind this maker makes.
const KIND: &str = "po.database_row";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["datname", "current_word", "allowconn_word", "owner_word", "owner", "datacl_state"])?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let sidecar = super::object(&p.sidecar);
    let Section::Complete(rows) = al::section(snapshot.as_deref(), sidecar.as_deref(), &al::DATABASES) else { return Ok(Vec::new()) };
    Ok(rows
        .iter()
        .map(|(name, m)| {
            let (owner_word, owner) = al::owner(super::get(m, "owner"), false);
            Made {
                kind: KIND.to_string(),
                status: Status::Known,
                values: vec![
                    Value::Str(name.to_string()),
                    Value::Str(al::bool_word(super::get(m, "is_current")).to_string()),
                    Value::Str(al::bool_word(super::get(m, "datallowconn")).to_string()),
                    Value::Str(owner_word.to_string()),
                    owner.map_or(Value::Null, |o| Value::Str(o.to_string())),
                    Value::Str(al::acl(super::get(m, "datacl")).0.to_string()),
                ],
            }
        })
        .collect())
}
