//! The maker of pd.role, step 4: one fact a row of the snapshot's `roles`, where that list is shown, by the one test
//! the makers that copy the list's word read too (mod.rs, `role_rows`).
//!
//! THE LIST IS SHOWN only where the snapshot holds `roles` as a list, its catalog `pg_roles` is not named in the
//! snapshot's `collection.unreadable_views`, and that member is itself a list of texts; where it is not shown no fact
//! is made (the word `unread`, which then stands on no fact). A row is read where it is an object whose name is a
//! text: its `rolname` where it holds that key, else its `name`. A row that is not read is no fact. A name that stands
//! on more than one read row is no fact, from any of its rows, and no gap. `roles_read`, the list's whole word, the
//! same on every fact written, takes the first that applies of `unread`, `row_no_name` (a row is not read),
//! `name_twice` (a name stands on more than one row) and `no_role` (the list is shown and holds no row; no fact then
//! carries it); `complete` otherwise.
//!
//! `superuser` is the row's `rolsuper` as a truth value, null where the row leaves it out or sends no truth value;
//! `first_super` the collector's `bootstrap` (the role's object id being 10) the same way, with `first_super_held` true
//! exactly where `first_super` is written. Of the declaration, on every fact alike: `su1_major`, the major (the
//! declaration's `major`, or the server's reported major where it holds none) as one of the ten words, by the one
//! rule pd.server_release's `major` reads (mod.rs, `major_word`), a major that is none of the five majors among them; `admins_declared` and `apps_declared`, the state word of
//! `administrators` (`applications`) by the one test the declared names' makers read (mod.rs, `declared_list`):
//! `declared` only where every item of the list became a fact, `absent`, `not_of_type`, `item_over_length`. A
//! declaration that is not one JSON object with no key twice is the plain stop (mod.rs, `declaration`); where the
//! snapshot is not one JSON object with no key twice (the refusing parse, mod.rs `snapshot`), no fact is made.

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "pd.role";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 8] = [
    "name",
    "superuser",
    "first_super",
    "first_super_held",
    "su1_major",
    "admins_declared",
    "apps_declared",
    "roles_read",
];

/// The row's members `superuser` and `first_super` are read from.
const SUPERUSER: &str = "rolsuper";
const FIRST_SUPER: &str = "bootstrap";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &OPERANDS)?;
    let p = super::input(given.input)?;
    let decl = super::declaration(p)?;
    let snap = match super::snapshot(p) {
        Some(s) => s,
        None => return Ok(Vec::new()),
    };
    let (roles_read, rows) = super::role_rows(Some(&snap));
    let su1_major = super::major_word(Some(&decl), super::server_major(p));
    let (admins, _) = super::declared_list(&decl, "administrators");
    let (apps, _) = super::declared_list(&decl, "applications");
    let word = |s: &str| Value::Str(s.to_string());
    let mut made = Vec::new();
    for (row, name) in rows {
        let mut values = vec![word(name)];
        values.push(super::truth(row, SUPERUSER));
        let first = super::truth(row, FIRST_SUPER);
        let held = !matches!(first, Value::Null);
        values.push(first);
        values.push(Value::Bool(held));
        values.push(word(su1_major));
        values.push(word(admins));
        values.push(word(apps));
        values.push(word(roles_read));
        made.push(Made { kind: KIND.to_string(), status: Status::Known, values });
    }
    Ok(made)
}
