//! django.settings_item: for each settings_binding fact of form list, tuple or dict, one fact for each item of its
//! display, in the display's order, `index` from 0: `binding` the id of that settings_binding fact (by the one id
//! function), `key_str` the item's key for a dict and null otherwise, `value_form` the item's own form word,
//! `value_str` the item's text where its form is str and null otherwise. An item that is itself a display is one fact
//! with its form word; nothing beneath it is written. The display is found again from the binding's facts, BY FACT:
//! the binding's statement (mod.rs `binding_statement`: the one syn.binding of the name at the file's module scope
//! and the statement it names), then that statement's value, the one literal with no parent display that an
//! enclosure fact names under the statement in the role `value` at distance one (mod.rs `value_literal`), and its
//! items by their `parent` and `index`; so this step reads the same facts as the binding's step. No gap: every
//! reading that could fail here failed in the binding's step, which then wrote no binding. Stops: those of the
//! folder (mod.rs), and a binding of a display whose statement or items this step does not find again (a fault of
//! ours).
use super::{Draft, Facts, finish, int, str_v};
use crate::json::Value;
use crate::trunk::step::{Handed, Returned, Stop};

pub const KIND: &str = "django.settings_item";

/// The step.
pub fn make(given: &Handed) -> Returned {
    let facts = Facts::new(given);
    let mut out = Vec::new();
    for b in facts.of(super::settings_binding::KIND) {
        let form = facts.s(b, "form")?.ok_or(Stop)?;
        if !matches!(form, "list" | "tuple" | "dict") {
            continue;
        }
        let st = super::binding_statement(&facts, b)?.ok_or(Stop)?;
        let lit = super::value_literal(&facts, st)?.ok_or(Stop)?;
        let items = super::display_items(&facts, lit)?.ok_or(Stop)?;
        let binding = facts.id(b)?;
        for (i, it) in items.iter().enumerate() {
            let value_form = super::closed_form(&facts, it)?.ok_or(Stop)?;
            out.push(Draft::known(
                KIND,
                vec![
                    ("settings_module", facts.v(b, "settings_module")?.clone()),
                    ("name", facts.v(b, "name")?.clone()),
                    ("index", int(i as i64)),
                    ("binding", Value::Str(binding.clone())),
                    ("key_str", if form == "dict" { facts.v(it, "key_str")?.clone() } else { Value::Null }),
                    ("value_str", if value_form == "str" { facts.v(it, "value_str")?.clone() } else { Value::Null }),
                    ("value_form", str_v(value_form)),
                ],
            ));
        }
    }
    finish(given.kinds, out)
}
