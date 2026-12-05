//! The maker of pd.function: ONE FACT A DOCUMENT, identity the literal `declared_function`, its values the document's
//! words of the owner-rights group, each by its one test (mod.rs, `doc`): the functions' one definer (`fn_state`,
//! `fn_owner`), its path (`fn_path_state`, `fn_path_last_temp`) and access list (`fn_acl_state`), the declaration's
//! `authority_complete` and `owner_only_login` (`auth_given`, `ool_given`), the session's path (`sp_state`,
//! `sp_names_temp`), the public schema's access list (`pubacl_state`), and the lists' words (`roles_read`,
//! `schemas_read`, `untr_state`, `untr_listed`, `fpath_read`, `spath_read`, `edges_read`). Where the command line or a
//! settings file is not handed, ONE GAP withholds the kind (mod.rs, `not_handed_gap`), as on pd.schema,
//! pd.schema_acl_item and pd.path_entry, before the declaration is read; a declaration that is not one JSON object with
//! no key twice is then the plain stop (mod.rs, `read_both`).

use crate::json::Value;
use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.function";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 18] = [
    "function",
    "fn_state",
    "fn_owner",
    "fn_path_state",
    "fn_path_last_temp",
    "fn_acl_state",
    "auth_given",
    "ool_given",
    "sp_state",
    "sp_names_temp",
    "pubacl_state",
    "roles_read",
    "schemas_read",
    "untr_state",
    "untr_listed",
    "fpath_read",
    "spath_read",
    "edges_read",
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
    let last_temp = match (&d.fn_path_state, &d.fn_path) {
        (&"set", Some(items)) => Value::Bool(items.last().is_some_and(|l| l == "pg_temp")),
        _ => Value::Null,
    };
    let names_temp = match &d.spath {
        Some(items) => Value::Bool(items.iter().any(|i| i == "pg_temp")),
        None => Value::Null,
    };
    Ok(vec![super::made(
        KIND,
        vec![
            w("declared_function"),
            w(d.fn_state),
            super::text_or_null(d.fn_owner),
            w(d.fn_path_state),
            last_temp,
            w(d.fn_acl_state),
            w(d.auth_given),
            w(d.ool_given),
            w(d.sp_state),
            names_temp,
            w(d.pubacl_state),
            w(d.roles_read),
            w(d.schemas_read),
            w(d.untr_state),
            w(d.untr_listed),
            w(d.fpath_read),
            w(d.spath_read),
            w(d.edges_read),
        ],
    )])
}
