//! django.settings_state: ONE fact for every input, always written, identity `doc` the literal `settings`. Its
//! values from the settings group's facts and gaps (`derived_read::settings`): `settings_read` gap where that group
//! wrote a gap of extent input or the named set (mod.rs `named_set`) does not hold exactly one module that is read,
//! and then every operand that may be null null and `secret_key_bound` false; `settings_module` and `named_by` the
//! module read and who named it (`declaration` or `launcher`); `release` from the trunk's pin fact for django where the
//! checked list declares that kind; `others_off_default` from the one release table handed, where its stated release
//! is the pin's. Stops: those of the folder (mod.rs).

use super::derived_read;
use super::{Draft, Facts, finish, str_v};
use crate::trunk::step::{Handed, Returned};

pub const KIND: &str = "django.settings_state";

/// The step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let facts = Facts::new(given);
    let mut values = vec![("doc", str_v("settings"))];
    values.extend(derived_read::settings(&facts, p)?);
    finish(given.kinds, vec![Draft::known(KIND, values)])
}
