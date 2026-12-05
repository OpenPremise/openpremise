//! django.include_edge, and the gap django.include_target_unread of extent fact (at the include call's place). For
//! each url_entry fact whose target is include, its entry found again by the shared reader (its module's list, the
//! item at its index, the entry's include call), and one fact where the include call names a resolved child module
//! (`urls_read::read_include`), the gap otherwise. `entry` is the url_entry fact's id by the one id
//! function. The gap of extent module for a child that has no file or was not read withholds the child's list and
//! is made by the list's step (urlconf_list.rs), since it withholds that kind. Stops: those of the folder (mod.rs),
//! and an entry this step does not find again (a fault of ours).

use super::urls_read;
use super::{Facts, Gap, bare_gap, finish, gap, int, str_v};
use crate::json::Value;
use crate::trunk::step::{Handed, Returned, Stop};

pub const KIND: &str = "django.include_edge";

const TARGET_UNREAD: &str = "django.include_target_unread";

/// The step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let facts = Facts::runtime(given);
    let roots = super::roots(p);
    let mut out = Vec::new();
    for en in facts.of(super::url_entry::KIND) {
        if facts.s(en, "target")? != Some("include") {
            continue;
        }
        let m = facts.s(en, "module")?.ok_or(Stop)?;
        let index = facts.i(en, "index")?.ok_or(Stop)?;
        let path = facts.s(en, "path")?.ok_or(Stop)?;
        let scope = super::module_scope(&facts, path)?.ok_or(Stop)?;
        let list = urls_read::read_list(&facts, path, &scope)?.map_err(|_| Stop)?;
        let item = list.items.get(index as usize).ok_or(Stop)?;
        let e = urls_read::read_entry(&facts, p, path, &scope, item)?.map_err(|_| Stop)?;
        let inc = e.include_call.ok_or(Stop)?;
        match urls_read::read_include(&facts, &roots, path, &scope, inc)? {
            Some(child) => out.push(super::Draft::known(
                KIND,
                vec![
                    ("module", str_v(m)),
                    ("index", int(index)),
                    ("entry", Value::Str(facts.id(en)?)),
                    ("child", str_v("module")),
                    ("child_module", str_v(&child)),
                ],
            )),
            None => {
                let mut g: Gap = bare_gap(TARGET_UNREAD, KIND, "fact", urls_read::UNSUPPORTED);
                g.place = urls_read::place_of(&facts, inc)?;
                out.push(gap(facts.kinds, g)?);
            }
        }
    }
    finish(given.kinds, out)
}
