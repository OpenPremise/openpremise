//! F15, stdhttp.release_name_store: one fact for each syn.reference of the read set in context `store`, `update` or
//! `delete` which is an attribute (form attribute_chain, or other_root with a last) and whose `last` is a name of the
//! closed list, the `name` column of F9-HANDLER-NAMES of the release tables handed: an attribute of that name stored or
//! deleted on any receiver, in any file and any scope; the place the reference's node. `function`: the syn.definition
//! of the innermost def or async def whose body holds the store, null at a module's or a class body's own level. Its
//! gap: `release_name_set_computed`, at extent input, at each syn.dynamic_site of form setattr_call or delattr_call
//! whose name is not a literal or is a literal name of the closed list, withholding the listing of this kind (no one
//! fact), its ground that dynamic site. THE SECOND CLOSED LIST: beside the closed list, a store, update or delete of
//! one of the four members that take over attribute access (`MEMBERS`) as an attribute on any receiver, in any file
//! and any scope, is one fact, its operands as for a name of the closed list; a setattr or delattr call whose name
//! is a literal one of the four is the gap too. Stops: those of the folder (mod.rs).

use super::{Draft, Facts, Place, finish, gap_of_input, str_v};
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Stop};

pub const KIND: &str = "stdhttp.release_name_store";

/// THE SECOND CLOSED LIST: the four members that take over attribute access, `__getattr__` (the get-attribute member),
/// `__getattribute__` (the get-attribute-of-every-name member), `__setattr__` (the set-attribute member) and
/// `__delattr__` (the delete-attribute member). They are the language's names, not the release's: held here and in no
/// table of the release tables, so that no other reader of F9-HANDLER-NAMES reads them.
const MEMBERS: [&str; 4] = ["__getattr__", "__getattribute__", "__setattr__", "__delattr__"];

/// The step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let rel = super::release(p)?;
    let facts = Facts::new(given);
    let mut out = Vec::new();
    for r in facts.of("syn.reference") {
        let Some(context) = facts.s(r, "context")? else { continue };
        if !matches!(context, "store" | "update" | "delete") {
            continue;
        }
        let Some(last) = facts.s(r, "last")? else { continue };
        // the closed list (the release's handler names) or the second closed list (the four); the name says which
        if !rel.handler_names.contains(last) && !MEMBERS.contains(&last) {
            continue;
        }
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
        let function = match facts.s(r, "scope")? {
            Some(scope) => innermost_def(&facts, scope)?.map_or(Value::Null, Value::Str),
            None => Value::Null,
        };
        let mut values = Place::of(&facts, r)?.values();
        values.extend([
            ("attribute", str_v(last)),
            ("context", str_v(context)),
            ("receiver_is_self", Value::Bool(is_self)),
            ("receiver_form", str_v(receiver_form)),
            ("function", function),
        ]);
        out.push(Draft::known(KIND, values));
    }
    for d in facts.of("syn.dynamic_site") {
        if !matches!(facts.s(d, "form")?, Some("setattr_call") | Some("delattr_call")) {
            continue;
        }
        let computed = match facts.s(d, "name_literal")? {
            None => true,
            Some(name) => rel.handler_names.contains(name) || MEMBERS.contains(&name),
        };
        if computed {
            let ground = ("syn.dynamic_site", facts.id(d)?);
            out.push(gap_of_input(
                facts.kinds,
                "stdhttp.release_name_set_computed",
                Place::of(&facts, d)?,
                KIND,
                ground,
                "unread",
            )?);
        }
    }
    finish(given.kinds, out)
}

/// The id of the syn.definition of the innermost def or async def whose body is the scope or holds it: up the scopes'
/// parents through lambdas, comprehensions and the rest, to a function scope (the def that opens it) or to a module's
/// or a class body's (none).
fn innermost_def(facts: &Facts, scope: &str) -> Result<Option<String>, Stop> {
    let mut at = scope.to_string();
    // a scope's parents end at its module; the bound is the count of scopes, so a fault of ours cannot loop
    for _ in 0..=facts.of("syn.scope").len() {
        let s: &Made = facts.by_id("syn.scope", &at)?.ok_or(Stop)?;
        match facts.s(s, "scope_kind")? {
            Some("function") => {
                for def in facts.of("syn.definition") {
                    if facts.s(def, "opens")? == Some(at.as_str()) && facts.s(def, "definition_kind")? == Some("function")
                    {
                        return Ok(Some(facts.id(def)?));
                    }
                }
                return Err(Stop);
            }
            Some("module") | Some("class") => return Ok(None),
            _ => match facts.s(s, "parent")? {
                Some(parent) => at = parent.to_string(),
                None => return Ok(None),
            },
        }
    }
    Err(Stop)
}
