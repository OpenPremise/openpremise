//! fastapi.middleware: one fact for each known call that is a statement of its own and whose callee is written
//! `NAME.add_middleware` (form add_middleware_call), and for each decorator that is a call written
//! `NAME.middleware` (form middleware_decorator); the place its call. Its values: the owner the receiver names; for
//! the call form the first positional argument's form, its written name and, where it is one name, the qualified
//! name it resolves to; for the decorator form the definition it stands on; the count of the call's keyword arguments. Its gaps:
//! `owner_unread`, `middleware_class_unread` (the call form, where the class is not written as a name or is not
//! resolved), and one `registration_unread` for each file not accepted. Stops: those of the folder (mod.rs).

use super::{Draft, Facts, finish, gap_on_field, opt, str_v};
use crate::json::Value;
use crate::trunk::step::{Handed, Returned};

pub const KIND: &str = "fastapi.middleware";

/// The step.
pub fn make(given: &Handed) -> Returned {
    super::input(given)?;
    let facts = Facts::new(given);
    let mut out = super::files_unread(&facts, KIND)?;
    for c in super::method_calls(&facts, &["add_middleware"])? {
        let mut d = Draft::known(KIND, super::place_of(&facts, c)?);
        d.put("form", str_v("add_middleware_call"));
        super::put_owner(&facts, &mut d, super::owner_of(&facts, super::callee(&facts, c)?)?)?;
        // the arguments read whole (mod.rs `arguments_whole`): where they are not, the class reads `other` and its
        // names null under their gaps
        let whole = super::arguments_whole(&facts, c)?;
        let args = whole.clone().unwrap_or_default();
        let mut class = None;
        for a in &args {
            if facts.i(a, "position")? == Some(0) && facts.b(a, "is_star")? == Some(false) {
                class = Some(*a);
            }
        }
        let form = match class {
            _ if whole.is_none() => "other",
            None => "absent",
            Some(a) => match facts.s(a, "form")? {
                Some("name") => "name",
                Some("attribute_chain") => "attribute_chain",
                _ => "other",
            },
        };
        d.put("class_form", str_v(form));
        let mut dotted = None;
        let mut qualified = None;
        if let (Some(a), "name" | "attribute_chain") = (class, form) {
            dotted = facts.s(a, "dotted")?;
            let (path, node) = facts.place(a)?;
            if form == "name" {
                if let Some(r) = facts.at("syn.reference", path, node)? {
                    qualified = super::qualified(&facts, r)?;
                }
            }
        }
        d.put("class_dotted", opt(dotted));
        d.put("class_qualified", opt(qualified.as_deref()));
        d.put("handler", Value::Null);
        d.put("keywords", facts.v(c, "keywords")?.clone());
        let mut gaps = Vec::new();
        if matches!(d.get("owner"), Value::Null) {
            gaps.push(gap_on_field(facts.kinds, &d, "fastapi.owner_unread", "owner", "unread")?);
        }
        for field in ["class_dotted", "class_qualified"] {
            if matches!(d.get(field), Value::Null) {
                gaps.push(gap_on_field(facts.kinds, &d, "fastapi.middleware_class_unread", field, "unread")?);
            }
        }
        out.push(d);
        out.extend(gaps);
    }
    for dec in facts.known("syn.decorator") {
        if facts.b(dec, "is_call")? != Some(true) || facts.i(dec, "parts")? != Some(2) || facts.s(dec, "last")? != Some("middleware") {
            continue;
        }
        let (path, node) = facts.place(dec)?;
        let Some(c) = facts.at("syn.call", path, node)? else { continue };
        let mut d = Draft::known(KIND, super::place_of(&facts, c)?);
        d.put("form", str_v("middleware_decorator"));
        super::put_owner(&facts, &mut d, super::owner_of(&facts, super::callee(&facts, c)?)?)?;
        d.put("class_form", str_v("absent"));
        d.put("class_dotted", Value::Null);
        d.put("class_qualified", Value::Null);
        d.put("handler", facts.v(dec, "definition")?.clone());
        d.put("keywords", facts.v(c, "keywords")?.clone());
        let gap = if matches!(d.get("owner"), Value::Null) {
            Some(gap_on_field(facts.kinds, &d, "fastapi.owner_unread", "owner", "unread")?)
        } else {
            None
        };
        out.push(d);
        out.extend(gap);
    }
    finish(given.kinds, out)
}
