//! The maker of po.schema_row: one fact a row of the snapshot's `schemas`, written ONLY WHERE po.schema_doc's
//! `schemas_read` is `complete`; else no row fact, for any row. `schema`, the row's `nspname`. `system_word` (mod
//! access_lists, `system_word`): `pg_catalog`, `information_schema`, `pg_toast`, `pg_prefix` (any other name
//! beginning `pg_`) or `user`. `owner_word` and `owner`, of `nspowner`: `database_owner` (the role
//! `pg_database_owner`), `named` with the name, or `not_text` with null. `acl_state`, of `nspacl` (mod access_lists,
//! `acl`): `null` (the owner's default list), `not_list`, `empty`, `item_unreadable`, or `items`. `search_path_word`
//! (mod access_lists, `path_word`): `path_not_read` where po.schema_doc's `search_path_read` is not `read`, else
//! `on_path`, `user_path` (a role's name `$user` stands for) or `off_path`. Names are compared as written.

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

use super::access_lists::{self as al, Section};

/// The kind this maker makes.
const KIND: &str = "po.schema_row";

pub fn make(given: &Handed) -> Returned {
    super::known(
        given.kinds,
        KIND,
        &["schema", "system_word", "owner_word", "owner", "acl_state", "search_path_word"],
    )?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let sidecar = super::object(&p.sidecar);
    let Section::Complete(rows) = al::section(snapshot.as_deref(), sidecar.as_deref(), &al::SCHEMAS) else { return Ok(Vec::new()) };
    let path = al::search_path(snapshot.as_deref(), sidecar.as_deref());
    Ok(rows
        .iter()
        .map(|(name, m)| {
            let (owner_word, owner) = al::owner(super::get(m, "nspowner"), true);
            let (acl_state, _) = al::acl(super::get(m, "nspacl"));
            Made {
                kind: KIND.to_string(),
                status: Status::Known,
                values: vec![
                    Value::Str(name.to_string()),
                    Value::Str(al::system_word(name).to_string()),
                    Value::Str(owner_word.to_string()),
                    owner.map_or(Value::Null, |o| Value::Str(o.to_string())),
                    Value::Str(acl_state.to_string()),
                    Value::Str(al::path_word(name, &path).to_string()),
                ],
            }
        })
        .collect())
}
