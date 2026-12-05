//! The maker of pd.sd_role, the owner-rights group's own kind of a role beside pd.role: one fact a row of the
//! snapshot's `roles` that the folder's one test reads (mod.rs, `role_rows`, the test pd.role's maker calls), so the
//! two kinds stand on the same rows and their shared operands `name` and `roles_read` are written by that one test.
//!
//! `superuser`, `createrole` and `bypassrls` are the row's `rolsuper`, `rolcreaterole` and `rolbypassrls` as truth
//! values, each by the folder's one function (mod.rs, `truth`, the function pd.role's maker writes `superuser` by):
//! null where the row leaves the key out or sends no truth value, never a no. `superuser_sent`, `createrole_sent` and
//! `bypassrls_sent`, never null, say whether the row sends that key as a truth value: written from the value beside
//! them, so false exactly where it is null. Of the document, the same on every fact: `untr_state`, the declaration's
//! `untrusted_roles` word (mod.rs, `untrusted`); `edges_read`, the membership list's word (mod.rs, `memberships`);
//! `sd1_vacuous` (mod.rs, `sd1_vacuous`, the one test pd.sd_database also writes it by), true where the snapshot's
//! functions read `no_definer` (mod.rs, `function`), or `one_definer` with a fact of this kind written under the
//! definer's owner whose `superuser`, `bypassrls` and `createrole` are each sent and false; false in every other case.
//!
//! A declaration that is not one JSON object with no key twice (the refusing parse, mod.rs `declaration`) is the plain
//! stop, as on pd.role's maker. Where the snapshot is not read the role list is `unread` and holds no row, so no fact
//! is made.

use crate::json::Value;
use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.sd_role";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 11] = [
    "name",
    "superuser",
    "createrole",
    "bypassrls",
    "untr_state",
    "roles_read",
    "edges_read",
    "superuser_sent",
    "createrole_sent",
    "bypassrls_sent",
    "sd1_vacuous",
];

/// The row's members the three attributes are read from.
const SUPERUSER: &str = "rolsuper";
const CREATEROLE: &str = "rolcreaterole";
const BYPASSRLS: &str = "rolbypassrls";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &OPERANDS)?;
    let p = super::input(given.input)?;
    let decl = super::declaration(p)?;
    let snap = super::snapshot(p);
    let (roles_read, rows) = super::role_rows(snap.as_deref());
    let (untr_state, _) = super::untrusted(&decl);
    let (edges_read, _) = super::memberships(snap.as_deref());
    let attributes = |row: &Value| (super::truth(row, SUPERUSER), super::truth(row, CREATEROLE), super::truth(row, BYPASSRLS));
    let sd1_vacuous = super::sd1_vacuous(snap.as_deref());
    let sent = |v: &Value| Value::Bool(!matches!(v, Value::Null));
    Ok(rows
        .into_iter()
        .map(|(row, name)| {
            let (superuser, createrole, bypassrls) = attributes(row);
            let flags = [sent(&superuser), sent(&createrole), sent(&bypassrls)];
            let mut values = vec![super::word(name), superuser, createrole, bypassrls];
            values.extend([super::word(untr_state), super::word(roles_read), super::word(edges_read)]);
            values.extend(flags);
            values.push(Value::Bool(sd1_vacuous));
            super::made(KIND, values)
        })
        .collect())
}
