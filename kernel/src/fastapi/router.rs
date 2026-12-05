//! fastapi.router: one fact for each known syn.call whose callee resolves to `fastapi.APIRouter` or
//! `fastapi.routing.APIRouter`, in a file that has a module name; the place its call. Its values: the file's module
//! name; what the call is bound to; the `prefix=` argument's form and text; the `dependencies=` argument's form and
//! count; and the count of its other arguments. Its gaps: `construction_not_named` (field name),
//! `binding_count_unread` (field binding_count; `name_not_told` in its place where the count stands and is not
//! told), `prefix_not_literal` (field prefix), `dependencies_not_listed`
//! (field dependencies), and one `registration_unread` for each file not accepted. Stops: those of the folder.

use super::{Draft, Facts, finish, gap_on_field, int, str_v};
use crate::json::Value;
use crate::trunk::step::{Handed, Returned};

pub const KIND: &str = "fastapi.router";

/// The step.
pub fn make(given: &Handed) -> Returned {
    super::input(given)?;
    let facts = Facts::new(given);
    let mut out = super::files_unread(&facts, KIND)?;
    out.extend(super::callee_gaps(&facts, KIND)?);
    for c in facts.known("syn.call") {
        if !super::calls(&facts, c, &super::Q_ROUTER)? {
            continue;
        }
        let (path, _) = facts.place(c)?;
        let Some(m) = super::module_of(&facts, path)? else { continue };
        let mut d = Draft::known(KIND, super::place_of(&facts, c)?);
        d.put("module", facts.v(m, "module")?.clone());
        d.put("call", Value::Str(facts.id(c)?));
        let b = super::bound(&facts, c)?;
        let mut gaps = super::bound_values(facts.kinds, &mut d, &b)?;
        // the arguments read whole (mod.rs `arguments_whole`): where they are not, no argument is read, the prefix
        // and the list read `other` (null, under their gaps) and one argument more is counted among the others
        let whole = super::arguments_whole(&facts, c)?;
        let args = whole.clone().unwrap_or_default();
        let mut prefix = None;
        let mut others = 0;
        for a in &args {
            match facts.s(a, "keyword")? {
                Some("prefix") => prefix = Some(*a),
                Some("dependencies") => {}
                _ => others += 1,
            }
        }
        let (form, text) = if whole.is_some() { super::text_form(&facts, prefix)? } else { ("other", Value::Null) };
        d.put("prefix_form", str_v(form));
        d.put("prefix", text);
        let (form, count, _) = if whole.is_some() { super::dependencies_form(&facts, &args)? } else { ("other", Value::Null, None) };
        if whole.is_none() {
            others += 1;
        }
        d.put("dependencies_form", str_v(form));
        d.put("dependencies", count);
        d.put("other_arguments", int(others));
        if matches!(d.get("prefix"), Value::Null) {
            gaps.push(gap_on_field(facts.kinds, &d, "fastapi.prefix_not_literal", "prefix", "unsupported")?);
        }
        if matches!(d.get("dependencies"), Value::Null) {
            gaps.push(gap_on_field(facts.kinds, &d, "fastapi.dependencies_not_listed", "dependencies", "unsupported")?);
        }
        out.push(d);
        out.extend(gaps);
    }
    finish(given.kinds, out)
}
