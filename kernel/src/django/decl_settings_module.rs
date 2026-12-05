//! django.decl_settings_module: one fact for each item of the declaration's `config_surfaces` list that is an object
//! whose `assertion` is a text beginning `DJANGO_SETTINGS_MODULE=`: the item's JSON pointer and the text after that
//! prefix, as written (empty included). An item that is no object, or whose assertion is no text or does not begin
//! so, gives no fact; a declaration with no such list, or one the tree's refusing parse refuses, gives none. No gap.
//! Stops: those of the folder (mod.rs).

use super::{Draft, finish, str_v};
use crate::json::{self, Value};
use crate::trunk::step::{Handed, Returned};

pub const KIND: &str = "django.decl_settings_module";

/// The assertion's prefix: the name and one equals sign.
const PREFIX: &str = "DJANGO_SETTINGS_MODULE=";

/// The step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let Some(decl) = super::declaration(p) else { return Ok(Vec::new()) };
    let mut out = Vec::new();
    if let Some(Value::Arr(items)) = json::get(&decl, "config_surfaces") {
        for (i, item) in items.iter().enumerate() {
            let Value::Obj(m) = item else { continue };
            let Some(Value::Str(a)) = json::get(m, "assertion") else { continue };
            let Some(module) = a.strip_prefix(PREFIX) else { continue };
            out.push(Draft::known(
                KIND,
                vec![("pointer", str_v(&format!("/config_surfaces/{i}"))), ("module", str_v(module))],
            ));
        }
    }
    finish(given.kinds, out)
}
