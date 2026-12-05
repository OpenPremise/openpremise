//! fastapi.mount: one fact for each known call that is a statement of its own and whose callee is written
//! `NAME.mount`; the place its call. Its values: the owner the receiver names; the path argument's form and text
//! (the first positional argument or `path=`); and the mounted object (the second positional argument or `app=`): a
//! name whose one binding is a fastapi.application fact's (`application`), a call (`other`), anything else
//! (`unread`). Its gaps: `owner_unread`, `path_not_literal`, `mount_target_unread`, and one `registration_unread`
//! for each file not accepted. Stops: those of the folder (mod.rs).

use super::{Draft, Facts, finish, gap_on_field, str_v};
use crate::json::Value;
use crate::trunk::step::{Handed, Returned};

pub const KIND: &str = "fastapi.mount";

/// The step.
pub fn make(given: &Handed) -> Returned {
    super::input(given)?;
    let facts = Facts::new(given);
    let mut out = super::files_unread(&facts, KIND)?;
    for c in super::method_calls(&facts, &["mount"])? {
        let mut d = Draft::known(KIND, super::place_of(&facts, c)?);
        super::put_owner(&facts, &mut d, super::owner_of(&facts, super::callee(&facts, c)?)?)?;
        // the arguments read whole (mod.rs `arguments_whole`): where they are not, the path reads `other` (null)
        // and the target `unread`
        let whole = super::arguments_whole(&facts, c)?;
        let args = whole.clone().unwrap_or_default();
        let (form, text) = if whole.is_some() {
            super::text_form(&facts, super::argument(&args, &facts, 0, "path")?)?
        } else {
            ("other", Value::Null)
        };
        d.put("path_form", str_v(form));
        d.put("mount_path", if form == "str_literal" { text } else { Value::Null });
        let target_arg = if whole.is_some() { super::argument(&args, &facts, 1, "app")? } else { None };
        let target = super::named_construction(&facts, target_arg, "fastapi.application")?;
        let is_call = match target_arg {
            Some(a) => facts.s(a, "form")? == Some("call"),
            None => false,
        };
        d.put("target_form", str_v(if target.is_some() { "application" } else if is_call { "other" } else { "unread" }));
        d.put("target", match target {
            Some(f) => Value::Str(facts.id(f)?),
            None => Value::Null,
        });
        let mut gaps = Vec::new();
        for (field, construct, reason) in [
            ("owner", "fastapi.owner_unread", "unread"),
            ("mount_path", "fastapi.path_not_literal", "unsupported"),
            ("target", "fastapi.mount_target_unread", "unread"),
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
