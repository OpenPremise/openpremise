//! The maker of pd.b67p_m7_dname, step 7: one fact for each entry of the declaration's `administrators` and
//! `applications` lists, in the list's order, the first list first, FROM A LIST WHOSE DECLARED WORD IS `declared` AND
//! FROM NO OTHER. The word is the one test the declared names' makers read (mod.rs, `declared_list`), asked here and
//! written nowhere else: a list that is absent, not of its type (no list, or a list with a member that is no text), or
//! holds an item over length gives no fact of this kind from any of its entries, a text entry among them. Each list is
//! taken by itself. `b67p_at`, the list, the key and the place made one identity operand: the list's key, then the
//! entry's place from 0 in brackets (`administrators[0]`); an entry written at two places is two facts. `b67p_list` the
//! list's key; `b67p_name` the entry as sent, a text; `b67p_held` true on every fact this maker writes, and a null
//! `b67p_name` is never written; `b67p_roles_read` the role list's whole word on the document, as pd.role's maker
//! writes it (mod.rs, `role_list`). A declaration that is not one JSON object with no key twice is the plain stop
//! (mod.rs, `declaration`).

use crate::json::{self, Value};
use crate::trunk::step::{Handed, Made, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "pd.b67p_m7_dname";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 5] = ["b67p_at", "b67p_list", "b67p_name", "b67p_roles_read", "b67p_held"];

/// The two declared lists it reads, in this order.
const LISTS: [&str; 2] = ["administrators", "applications"];

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &OPERANDS)?;
    let p = super::input(given.input)?;
    let decl = super::declaration(p)?;
    let snap = super::snapshot(p);
    let (roles_read, _) = super::role_list(snap.as_deref());
    let mut made = Vec::new();
    for list in LISTS {
        let (word, _) = super::declared_list(&decl, list);
        if word != "declared" {
            continue;
        }
        let entries = match json::get(&decl, list) {
            Some(Value::Arr(a)) => a,
            _ => continue,
        };
        for (i, name) in entries.iter().enumerate().filter_map(|(i, e)| e.as_str().map(|n| (i, n))) {
            made.push(Made {
                kind: KIND.to_string(),
                status: Status::Known,
                values: vec![
                    Value::Str(format!("{list}[{i}]")),
                    Value::Str(list.to_string()),
                    Value::Str(name.to_string()),
                    Value::Str(roles_read.to_string()),
                    Value::Bool(true),
                ],
            });
        }
    }
    Ok(made)
}
