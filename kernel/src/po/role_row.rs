//! The maker of po.role_row, step 10: one fact a row of the snapshot's `roles`, by its place in the list from 0,
//! written wherever the snapshot reads as a JSON object and holds `roles` as a list (mod.rs, `roles`); no fact where it
//! does not. `can_login` and `superuser`, of the row's `rolcanlogin` and `rolsuper`: `true` or `false` where the value
//! is that JSON boolean, `not_read` for any other value, absent among them, and for a row that is no object.
//! `member_word`, of the row's `rolname`: `no_name` where it is no text or the empty text; `withheld` where it is the
//! collector's withheld text, which is no name (mod.rs, `name_withheld`); `collection` where it is the collection
//! role's name (mod.rs, `login_role_read`: a role named by the withheld text is not named); `side_file_not_read` where it is the name the snapshot gives the
//! collection role and the side file was not read; else `other`. Names are compared as written, letter for letter. No
//! role's name is written: the kind feeds the lines that count roles, and the one line that names a role names it in
//! po.cve_precondition.

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

/// The kind this maker makes.
const KIND: &str = "po.role_row";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["index", "can_login", "superuser", "member_word"])?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let sidecar = super::object(&p.sidecar);
    let Some(rows) = super::roles(snapshot.as_deref()) else { return Ok(Vec::new()) };
    let role = super::login_role_read(snapshot.as_deref(), sidecar.as_deref());
    rows.iter()
        .enumerate()
        .map(|(index, r)| {
            // a place that does not fit the operand's integer is a count of ours that cannot be
            let index = i64::try_from(index).map_err(|_| Stop)?;
            Ok(Made {
                kind: KIND.to_string(),
                status: Status::Known,
                values: vec![
                    Value::Int(index.to_string()),
                    Value::Str(flag(r.login).to_string()),
                    Value::Str(flag(r.superuser).to_string()),
                    Value::Str(member(r.name, r.withheld, role).to_string()),
                ],
            })
        })
        .collect()
}

/// The word of a boolean column.
fn flag(b: Option<bool>) -> &'static str {
    match b {
        Some(true) => "true",
        Some(false) => "false",
        None => "not_read",
    }
}

/// The word of a row's name against the collection role.
fn member(name: Option<&str>, withheld: bool, role: super::Role) -> &'static str {
    match (name, role) {
        (None, _) if withheld => "withheld",
        (None, _) => "no_name",
        (Some(n), super::Role::Named(r)) if n == r => "collection",
        (Some(n), super::Role::SideFileNotRead(r)) if n == r => "side_file_not_read",
        _ => "other",
    }
}
