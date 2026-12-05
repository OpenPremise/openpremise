//! fastapi.declared_public_route: one fact for each entry of the declaration's `public_routes`, placed by its JSON
//! pointer: the method in upper case and the path as sent, WHERE THE MEMBER IS READ: the declaration is one JSON
//! object with no key twice and the member is a list every entry of which is an object with a text `method` and a
//! text `path`. An absent member is the customer stating none: no fact and no gap. A member that is present and
//! not of that form (no list, or one entry of another shape) is not read, whole: no fact, and ONE GAP at the
//! input's extent that withholds this kind; never a shorter list read as whole. Bytes that the declaration's
//! reader refuses (`json::parse_unique`: no JSON, a key twice, containers nested deeper than its bound, an integer
//! longer than its bound) or that are no object: no member is read, no fact, and the gap; the entry reads the
//! declaration by the same reader and refuses such bytes first, and this maker does not lean on that. The gap's
//! construct says which (`Public::construct`), and it is written whether the input holds a route or none, and
//! only where no fact is: a list a gap withholds is not whole, and whether a route no fact names is listed then
//! reads not known. The route's maker says it besides on each route, whose `public_list` is null under the same
//! construct.
//! Stops: those of the folder (mod.rs).

use super::{Draft, GapOn, finish, str_v};
use crate::json::{self, Value};
use crate::trunk::step::{Handed, PyInput, Returned};

pub const KIND: &str = "fastapi.declared_public_route";

/// What the declaration says of its public routes.
pub(super) enum Public {
    /// The declaration's reader refuses the bytes, or they are no object: no member is read.
    NotOneObject,
    /// One object with no such member: the customer states none.
    Absent,
    /// The member is present and is no list, or one entry is no object with a text method and a text path.
    NotOfType,
    /// The member read whole: each entry's method and path, in the list's order.
    Items(Vec<(String, String)>),
}

impl Public {
    /// The construct of the gap where the member is not read; none where it is read or absent. One construct for
    /// the kind's own gap at the input's extent and for each route's gap of a field.
    pub(super) fn construct(&self) -> Option<&'static str> {
        match self {
            Public::NotOneObject => Some("fastapi.declaration_not_one_object"),
            Public::NotOfType => Some("fastapi.public_list_not_of_type"),
            Public::Absent | Public::Items(_) => None,
        }
    }

    /// The word of a route's `public_list`; none where the member is not read.
    pub(super) fn word(&self) -> Option<&'static str> {
        match self {
            Public::Items(_) => Some("declared"),
            Public::Absent => Some("absent"),
            Public::NotOneObject | Public::NotOfType => None,
        }
    }
}

/// The declaration's public routes, read whole or not at all.
pub(super) fn read(p: &PyInput) -> Public {
    let Some(decl) = super::declaration(p) else { return Public::NotOneObject };
    let Some(member) = json::get(&decl, "public_routes") else { return Public::Absent };
    let Value::Arr(entries) = member else { return Public::NotOfType };
    let mut items = Vec::new();
    for e in entries {
        let Value::Obj(m) = e else { return Public::NotOfType };
        let (Some(method), Some(path)) =
            (json::get(m, "method").and_then(Value::as_str), json::get(m, "path").and_then(Value::as_str))
        else {
            return Public::NotOfType;
        };
        items.push((method.to_string(), path.to_string()));
    }
    Public::Items(items)
}

/// The step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let public = read(p);
    let mut out = Vec::new();
    if let Public::Items(items) = &public {
        for (i, (method, path)) in items.iter().enumerate() {
            out.push(Draft::known(
                KIND,
                vec![
                    ("pointer", str_v(&format!("/public_routes/{i}"))),
                    ("method", str_v(&method.to_uppercase())),
                    ("path_template", str_v(path)),
                ],
            ));
        }
    }
    // the member is present and not read, or no member is read: this kind is withheld over the whole input
    if let Some(construct) = public.construct() {
        out.push(super::gap(
            given.kinds,
            GapOn {
                construct,
                place: super::no_place(),
                withholds_kind: KIND,
                extent: "input",
                withholds_path: Value::Null,
                withholds_fact: None,
                withholds_field: None,
                met_by: None,
                reason: "unread",
            },
        )?);
    }
    finish(given.kinds, out)
}
