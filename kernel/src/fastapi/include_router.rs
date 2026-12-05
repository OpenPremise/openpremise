//! fastapi.include: one fact for each known call that is a statement of its own and whose callee is written
//! `NAME.include_router`; the place its call. Its values: the owner the receiver names; the router the first
//! positional argument or `router=` names, a name whose one binding is a fastapi.router fact's; the `prefix=`
//! argument's form and text; the `dependencies=` argument's form and count; the count of its other arguments. Its
//! gaps: `owner_unread`, `child_router_unread`, `prefix_not_literal`, `dependencies_not_listed`, and one
//! `registration_unread` for each file not accepted. Stops: those of the folder (mod.rs).

use super::{Draft, Facts, finish, gap_on_field, int, str_v};
use crate::json::Value;
use crate::trunk::step::{Handed, Returned};

pub const KIND: &str = "fastapi.include";

/// The step.
pub fn make(given: &Handed) -> Returned {
    super::input(given)?;
    let facts = Facts::new(given);
    let mut out = super::files_unread(&facts, KIND)?;
    for c in super::method_calls(&facts, &["include_router"])? {
        let mut d = Draft::known(KIND, super::place_of(&facts, c)?);
        super::put_owner(&facts, &mut d, super::owner_of(&facts, super::callee(&facts, c)?)?)?;
        // the arguments read whole (mod.rs `arguments_whole`): where they are not, no argument is read, the child
        // reads `unread`, the prefix and the list read `other` (null, under their gaps) and one argument more is counted among the others
        let whole = super::arguments_whole(&facts, c)?;
        let args = whole.clone().unwrap_or_default();
        let child_arg = if whole.is_some() { super::argument(&args, &facts, 0, "router")? } else { None };
        let child = super::named_construction(&facts, child_arg, "fastapi.router")?;
        d.put("child_form", str_v(if child.is_some() { "router" } else { "unread" }));
        d.put("child", match child {
            Some(f) => Value::Str(facts.id(f)?),
            None => Value::Null,
        });
        let mut prefix = None;
        let mut others = 0;
        for a in &args {
            let is_child = child_arg.is_some_and(|x| std::ptr::eq(x, *a));
            match facts.s(a, "keyword")? {
                Some("prefix") => prefix = Some(*a),
                Some("dependencies") => {}
                _ if is_child => {}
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
        let mut gaps = Vec::new();
        for (field, construct, reason) in [
            ("owner", "fastapi.owner_unread", "unread"),
            ("child", "fastapi.child_router_unread", "unread"),
            ("prefix", "fastapi.prefix_not_literal", "unsupported"),
            ("dependencies", "fastapi.dependencies_not_listed", "unsupported"),
        ] {
            if matches!(d.get(field), Value::Null) {
                gaps.push(gap_on_field(facts.kinds, &d, construct, field, reason)?);
            }
        }
        out.push(d);
        out.extend(gaps);
    }
    finish(given.kinds, out)
}
