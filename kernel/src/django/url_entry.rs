//! django.url_entry, and the gap django.entry_form_outside (extent fact, at the item's place). For each urlconf_list
//! fact, its module's list found again by the shared reader (`urls_read::read_list`, the reading that made the
//! fact), and for each item of its display, `index` from 0, one fact where the shared reader reads the item as an
//! entry (`urls_read::read_entry`), the gap otherwise. `urlconf` is the list fact's id by the one id function. The
//! module's file was read: the list's step asked its outcome before it wrote the list. Stops: those of the folder
//! (mod.rs), and a list fact whose list this step does not find again (a fault of ours).

use super::urls_read;
use super::{Facts, Gap, bare_gap, finish, gap, int, str_v};
use crate::json::Value;
use crate::trunk::step::{Handed, Returned, Stop};

pub const KIND: &str = "django.url_entry";

const FORM_OUTSIDE: &str = "django.entry_form_outside";

/// The step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let facts = Facts::runtime(given);
    let mut out = Vec::new();
    for l in facts.of(super::urlconf_list::KIND) {
        let m = facts.s(l, "module")?.ok_or(Stop)?;
        let path = facts.s(l, "path")?.ok_or(Stop)?;
        let scope = super::module_scope(&facts, path)?.ok_or(Stop)?;
        let list = urls_read::read_list(&facts, path, &scope)?.map_err(|_| Stop)?;
        let urlconf = facts.id(l)?;
        for (i, it) in list.items.iter().enumerate() {
            match urls_read::read_entry(&facts, p, path, &scope, it)? {
                Ok(e) => {
                    let [line, col, end_line, end_col] = super::span(&facts, e.call)?;
                    let (Some(line), Some(col), Some(end_line), Some(end_col)) = (line, col, end_line, end_col) else {
                        return Err(Stop);
                    };
                    out.push(super::Draft::known(
                        KIND,
                        vec![
                            ("module", str_v(m)),
                            ("index", int(i as i64)),
                            ("urlconf", Value::Str(urlconf.clone())),
                            ("path", str_v(path)),
                            ("line", int(line)),
                            ("col", int(col)),
                            ("end_line", int(end_line)),
                            ("end_col", int(end_col)),
                            ("constructor", str_v(e.constructor)),
                            ("route_value", str_v(e.route)),
                            ("route_form", str_v(if e.constructor == "re_path" { "regex" } else { "route" })),
                            ("target", str_v(if e.include_call.is_some() { "include" } else { "view" })),
                        ],
                    ));
                }
                Err(reason) => {
                    let mut g: Gap = bare_gap(FORM_OUTSIDE, KIND, "fact", reason);
                    g.place = it.place(&facts)?;
                    out.push(gap(facts.kinds, g)?);
                }
            }
        }
    }
    finish(given.kinds, out)
}
