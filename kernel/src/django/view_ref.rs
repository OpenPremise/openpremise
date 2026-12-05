//! django.view_ref, and the gap django.view_unresolved (extent fact, at the second argument's place). For each
//! url_entry fact whose target is view, its entry found again by the shared reader, and one fact where its second
//! argument reaches one function definition (`urls_read::read_view`: the paper's forms (a) and (b)), the gap
//! otherwise. Wherever the definition is looked for in another module, that module's file's outcome is asked first
//! (`urls_read::def_in`): a file not read gives the gap with the reason of the file's own gap, never a reading of its
//! silence. `entry` is the url_entry fact's id and `definition` the syn.definition fact's id, by the one id
//! function; `qualified` the defining module's dotted name, a full stop and the function's name; `def_path` and
//! `def_line` the definition's file and line (the line of `def`); `is_async` the definition's. Stops: those of the
//! folder (mod.rs), and an entry this step does not find again (a fault of ours).

use super::urls_read;
use super::{Facts, Gap, bare_gap, finish, gap, int, str_v};
use crate::json::Value;
use crate::trunk::step::{Handed, Returned, Stop};

pub const KIND: &str = "django.view_ref";

const UNRESOLVED: &str = "django.view_unresolved";

/// The step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let facts = Facts::runtime(given);
    let roots = super::roots(p);
    let mut out = Vec::new();
    for en in facts.of(super::url_entry::KIND) {
        if facts.s(en, "target")? != Some("view") {
            continue;
        }
        let m = facts.s(en, "module")?.ok_or(Stop)?;
        let index = facts.i(en, "index")?.ok_or(Stop)?;
        let path = facts.s(en, "path")?.ok_or(Stop)?;
        let scope = super::module_scope(&facts, path)?.ok_or(Stop)?;
        let list = urls_read::read_list(&facts, path, &scope)?.map_err(|_| Stop)?;
        let item = list.items.get(index as usize).ok_or(Stop)?;
        let e = urls_read::read_entry(&facts, p, path, &scope, item)?.map_err(|_| Stop)?;
        let function = urls_read::read_view(&facts, &roots, m, path, &scope, e.arg1)?;
        let resolved = match function {
            Ok(v) => {
                let name = facts.s(v.def, "name")?.ok_or(Stop)?;
                Ok((v.def, format!("{}.{name}", v.module), v.path, "function_def"))
            }
            Err(reason) => {
                let supports_class = super::kind_decl(facts.kinds, KIND)
                    .and_then(|kind| kind.operands.iter().find(|op| op.name == "view_kind"))
                    .and_then(|op| op.words.as_ref())
                    .is_some_and(|words| words.iter().any(|word| word == "class_def"));
                match if supports_class {
                    super::role_guard::entry_class_target(&facts, &roots, m, path, &scope, e.arg1)?
                } else { None } {
                    Some((def, qualified, path)) => Ok((def, qualified, path, "class_def")),
                    None => Err(reason),
                }
            }
        };
        match resolved {
            Ok((def, qualified, def_path, view_kind)) => {
                out.push(super::Draft::known(
                    KIND,
                    vec![
                        ("module", str_v(m)),
                        ("index", int(index)),
                        ("entry", Value::Str(facts.id(en)?)),
                        ("view_kind", str_v(view_kind)),
                        ("definition", Value::Str(facts.id(def)?)),
                        ("qualified", Value::Str(qualified)),
                        ("def_path", str_v(def_path)),
                        ("def_line", facts.v(def, "line")?.clone()),
                        ("is_async", if view_kind == "class_def" { Value::Bool(false) } else { facts.v(def, "is_async")?.clone() }),
                    ],
                ));
            }
            Err(reason) => {
                let mut g: Gap = bare_gap(UNRESOLVED, KIND, "fact", reason);
                g.place = urls_read::place_of(&facts, e.arg1)?;
                out.push(gap(facts.kinds, g)?);
            }
        }
    }
    finish(given.kinds, out)
}
