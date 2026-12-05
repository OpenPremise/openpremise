//! The maker of pd.sd_database: ONE FACT A DOCUMENT, identity the literal `current`, the snapshot's current database
//! as its `databases` section holds it, by the folder's one test (mod.rs, `current_database`, the test the session's
//! path also reads): `db_current` (`one`, `none`, `several`, or `unread` where the section is not shown, is no list,
//! or holds a row that is no object or whose `is_current` is no truth value); `db_owner`, the row marked current's
//! `owner` where `db_current` is `one` and it is a text, null otherwise; `db_owner_held`, as pd.schema's `owner_held`:
//! `not_known` where the role list is not read whole, `db_current` is not `one`, or `db_owner` is the withheld-value
//! text (no name), `held` where a pd.sd_role fact is written under `db_owner`, `absent` otherwise (an owner that is no
//! text among them); `db_acl_state`, the current row's `datacl`, the first that applies: `no_database` (`db_current`
//! not `one`), `null` (null or left out), `not_of_type` (no list, or an item that is no text), `unreadable` (a text THE
//! ACCESS ITEM's GRAMMAR does not read, mod.rs `access_item`, an item whose grantee is the withheld-value text among
//! them), `given`; `holders_read`, `complete` where `db_current` is `one` and `db_acl_state` is `given` or `null`,
//! `not_known` otherwise. Then the document's words, each by its one test as pd.function and pd.sd_role
//! write them: `roles_read`, `edges_read`, `untr_state`, `untr_listed`, `fpath_read`, `spath_read`, `sd1_vacuous`.
//! The current database's `datname` is read for the session's path and is not an operand here.
//!
//! As on pd.function, whose words it carries: where the command line or a settings file is not handed, ONE GAP
//! withholds the kind (mod.rs, `not_handed_gap`), before the declaration is read; a declaration that is not one JSON
//! object with no key twice is then the plain stop (mod.rs, `read_both`).

use crate::json::{self, Value};
use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.sd_database";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 13] = [
    "db",
    "db_current",
    "db_owner",
    "db_owner_held",
    "db_acl_state",
    "holders_read",
    "roles_read",
    "edges_read",
    "untr_state",
    "untr_listed",
    "fpath_read",
    "spath_read",
    "sd1_vacuous",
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
    let (db_current, row) = super::current_database(snap.as_deref());
    let owner = row.and_then(|r| json::get(r, "owner")).and_then(Value::as_str);
    let owner_held = if db_current != "one" { "not_known" } else { super::held_word(&d, owner) };
    let acl_state = super::database_acl(row).0;
    let holders_read = if db_current == "one" && matches!(acl_state, "given" | "null") { "complete" } else { "not_known" };
    let w = super::word;
    Ok(vec![super::made(
        KIND,
        vec![
            w("current"),
            w(db_current),
            super::text_or_null(owner),
            w(owner_held),
            w(acl_state),
            w(holders_read),
            w(d.roles_read),
            w(d.edges_read),
            w(d.untr_state),
            w(d.untr_listed),
            w(d.fpath_read),
            w(d.spath_read),
            Value::Bool(super::sd1_vacuous(snap.as_deref())),
        ],
    )])
}
