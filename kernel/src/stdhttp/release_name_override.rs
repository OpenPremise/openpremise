//! F9, stdhttp.release_name_override: one fact for each syn.binding in the body scope of a module-level class of the
//! read set whose written bases reach T-CLASSES (owner `handler`, names F9-HANDLER-NAMES) or T-SERVERS (owner
//! `server`, names T-SERVER-HOOKS), whose name is one of its owner's; a fact per owner. For owner server, the gap
//! `server_dispatch_overridden` at the F9's place, withholding the server_subclass F10 of the same class, met by the
//! F9. Stops: those of the folder (mod.rs).

use super::{Draft, Facts, GapOn, Place, finish, gap, str_v};
use crate::trunk::step::{self, Handed, Returned};

pub const KIND: &str = "stdhttp.release_name_override";

/// The step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let rel = super::release(p)?;
    let facts = Facts::new(given);
    let mut out = Vec::new();
    for d in super::module_classes(&facts)? {
        let Some(scope) = facts.s(d, "opens")? else { continue };
        let def_id = facts.id(d)?;
        for (owner, targets, names) in [("handler", &rel.classes, &rel.handler_names), ("server", &rel.servers, &rel.server_hooks)] {
            if super::walk(&facts, &rel, d, targets)?.reached.is_none() {
                continue;
            }
            for b in super::bindings_in(&facts, scope)? {
                let Some(name) = facts.s(b, "name")? else { continue };
                if !names.contains(name) {
                    continue;
                }
                let at = Place::of(&facts, b)?;
                let mut values = at.values();
                values.extend([
                    ("class", str_v(&def_id)),
                    ("owner", str_v(owner)),
                    ("name", str_v(name)),
                    ("binding", str_v(&facts.id(b)?)),
                ]);
                let fact = Draft::known(KIND, values);
                if owner == "server" {
                    let f9 = super::draft_id(facts.kinds, &fact)?;
                    let f10 = step::fact_id(
                        facts.kinds,
                        "stdhttp.server_construction",
                        &[facts.v(d, "path")?.clone(), facts.v(d, "node")?.clone()],
                    )?;
                    let g = gap(
                        facts.kinds,
                        GapOn {
                            construct: "stdhttp.server_dispatch_overridden",
                            at,
                            withholds_kind: "stdhttp.server_construction",
                            withholds_path: facts.v(d, "path")?.clone(),
                            withholds_fact: f10,
                            withholds_field: None,
                            met_by: Some((KIND, f9)),
                            reason: "unsupported",
                        },
                    )?;
                    out.push(fact);
                    out.push(g);
                } else {
                    out.push(fact);
                }
            }
        }
    }
    finish(given.kinds, out)
}
