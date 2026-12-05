//! F8, stdhttp.command_attribute_store: one fact for each syn.reference of the read set in context `store` or
//! `update` whose `last` begins `do_` and which is an attribute (form attribute_chain, or other_root with a last): an
//! attribute of that name stored on a receiver, in any file and any scope; the place the reference's node. No gap of
//! its own: the gap it grounds stands on the declared app object's F11 (declared_app.rs). Stops: those of the folder.

use super::{Draft, Facts, Place, finish, str_v};
use crate::json::Value;
use crate::trunk::step::{Handed, Returned};

pub const KIND: &str = "stdhttp.command_attribute_store";

/// The step.
pub fn make(given: &Handed) -> Returned {
    super::input(given)?;
    let facts = Facts::new(given);
    let mut out = Vec::new();
    for r in facts.of("syn.reference") {
        if !matches!(facts.s(r, "context")?, Some("store") | Some("update")) {
            continue;
        }
        let Some(last) = facts.s(r, "last")? else { continue };
        let Some(command) = last.strip_prefix(super::command_method::PREFIX) else { continue };
        let parts = facts.i(r, "parts")?.unwrap_or(0);
        let receiver_form = match facts.s(r, "form")? {
            Some("attribute_chain") if parts == 2 => "name",
            Some("attribute_chain") => "attribute_chain",
            Some("other_root") => match facts.s(r, "root_form")? {
                Some(w @ ("call" | "literal" | "container_literal" | "lambda")) => w,
                _ => "other",
            },
            _ => continue,
        };
        let is_self = facts.s(r, "root")? == Some("self") && parts == 2;
        let mut values = Place::of(&facts, r)?.values();
        values.extend([
            ("attribute", str_v(last)),
            ("command", str_v(command)),
            ("receiver_is_self", Value::Bool(is_self)),
            ("receiver_form", str_v(receiver_form)),
        ]);
        out.push(Draft::known(KIND, values));
    }
    finish(given.kinds, out)
}
