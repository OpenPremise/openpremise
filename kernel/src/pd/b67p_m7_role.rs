//! The maker of pd.b67p_m7_role, step 6: one fact a role of the snapshot's own list, beside pd.role: a fact for each
//! name pd.role's maker writes a fact for, by the same tests read from the snapshot alone (mod.rs, `role_list`): none
//! where the snapshot is not one JSON object with no key twice or the list is not shown, none for a row that is not
//! read, none for a name on more than one row. `b67p_at` is the name; `b67p_len` its length in code points;
//! `b67p_pg` whether it begins with `pg_`; `b67p_major` the major's word, one of the ten, by the one rule
//! (mod.rs, `major_word`), the same on every fact of the document. The facts come from the snapshot, and the major
//! from the declaration: a declaration that is not one JSON object with no key twice is the plain stop (mod.rs,
//! `declaration`).

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "pd.b67p_m7_role";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 4] = ["b67p_at", "b67p_len", "b67p_pg", "b67p_major"];

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &OPERANDS)?;
    let p = super::input(given.input)?;
    let snap = super::snapshot(p);
    let (_, names) = super::role_list(snap.as_deref());
    let major = super::major_word(Some(&super::declaration(p)?), super::server_major(p));
    Ok(names
        .into_iter()
        .map(|n| Made {
            kind: KIND.to_string(),
            status: Status::Known,
            values: vec![
                Value::Str(n.to_string()),
                Value::Int(n.chars().count().to_string()),
                Value::Bool(n.starts_with("pg_")),
                Value::Str(major.to_string()),
            ],
        })
        .collect())
}
