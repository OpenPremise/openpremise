//! F1, stdhttp.handler_class: one fact for each module-level class of the read set whose written bases reach a class
//! of T-CLASSES, and for each declared app object's class whatever its bases reach (also at each class statement of
//! the declared name where the trunk withholds the count of its bindings); the place its ClassDef node. Its
//! gaps: `base_unread` at each base on the way that is not read (fields release_base and base_hops, one gap each);
//! `class_made_by_code` at a decorator of the class or of a read base, at a `metaclass=` keyword, or at a def of
//! `__init_subclass__` in a read base; `attribute_lookup_overridden` at a binding of `__getattr__` or
//! `__getattribute__` in the class's body or a read base's; `attribute_store_overridden` at a binding of
//! `__setattr__` or `__delattr__` there. Each of the last three withholds the whole fact. A file
//! with no module name gives no fact. Stops: those of the folder (mod.rs).

use super::{Draft, Facts, GapOn, Place, finish, gap, handler_class_id, int, not_known, str_v};
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Stop};

pub const KIND: &str = "stdhttp.handler_class";

/// The step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let rel = super::release(p)?;
    let facts = Facts::new(given);
    let mut out = Vec::new();
    for (d, w) in super::written_handler_classes(&facts, p, &rel)? {
        let path = facts.s(d, "path")?.ok_or(Stop)?;
        let module = super::module_of(&facts, path)?.ok_or(Stop)?;
        let id = handler_class_id(&facts, d)?;
        let at = Place::of(&facts, d)?;
        let mut values = at.values();
        values.extend([
            ("module", str_v(module)),
            ("name", facts.v(d, "name")?.clone()),
            ("definition", Value::Str(facts.id(d)?)),
            ("release_base", w.reached.as_ref().map_or(Value::Null, |(q, _)| str_v(q))),
            ("base_hops", w.reached.as_ref().map_or(Value::Null, |(_, h)| int(*h))),
        ]);
        let mut fact = Draft::known(KIND, values);
        let mut gaps = Vec::new();
        let on = |construct: &'static str, at: Place, field: Option<&'static str>, reason: &'static str| GapOn {
            construct,
            at,
            withholds_kind: KIND,
            withholds_path: str_v(path),
            withholds_fact: id.clone(),
            withholds_field: field,
            met_by: None,
            reason,
        };
        // the class and its read bases
        let mut classes: Vec<&Made> = vec![d];
        classes.extend(w.read_bases.iter().copied());
        let mut withheld = false;
        for (k, c) in classes.iter().enumerate() {
            let cid = facts.id(c)?;
            for dec in facts.of("syn.decorator") {
                if facts.s(dec, "definition")? == Some(cid.as_str()) {
                    gaps.push(gap(facts.kinds, on("stdhttp.class_made_by_code", Place::of(&facts, dec)?, None, "unsupported"))?);
                    withheld = true;
                }
            }
            for b in facts.of("syn.class_base") {
                if facts.s(b, "class")? == Some(cid.as_str())
                    && facts.b(b, "is_keyword")? == Some(true)
                    && facts.s(b, "keyword")? == Some("metaclass")
                {
                    gaps.push(gap(facts.kinds, on("stdhttp.class_made_by_code", Place::of(&facts, b)?, None, "unsupported"))?);
                    withheld = true;
                }
            }
            let Some(scope) = facts.s(c, "opens")? else { continue };
            if k > 0 {
                for f in super::defs_in(&facts, scope, "__init_subclass__", &["function"])? {
                    gaps.push(gap(facts.kinds, on("stdhttp.class_made_by_code", Place::of(&facts, f)?, None, "unsupported"))?);
                    withheld = true;
                }
            }
            for b in super::bindings_in(&facts, scope)? {
                if matches!(facts.s(b, "name")?, Some("__getattr__") | Some("__getattribute__")) {
                    gaps.push(gap(
                        facts.kinds,
                        on("stdhttp.attribute_lookup_overridden", Place::of(&facts, b)?, None, "unsupported"),
                    )?);
                    withheld = true;
                }
                // the set-attribute and delete-attribute members, read as the two get-attribute members are
                if matches!(facts.s(b, "name")?, Some("__setattr__") | Some("__delattr__")) {
                    gaps.push(gap(
                        facts.kinds,
                        on("stdhttp.attribute_store_overridden", Place::of(&facts, b)?, None, "unsupported"),
                    )?);
                    withheld = true;
                }
            }
        }
        for b in &w.unread {
            for field in ["base_hops", "release_base"] {
                gaps.push(gap(facts.kinds, on("stdhttp.base_unread", Place::of(&facts, b)?, Some(field), "unread"))?);
            }
            fact.set("release_base", Value::Null);
            fact.set("base_hops", Value::Null);
        }
        if withheld {
            not_known(facts.kinds, &mut fact, "unsupported")?;
        }
        out.push(fact);
        out.extend(gaps);
    }
    finish(given.kinds, out)
}
