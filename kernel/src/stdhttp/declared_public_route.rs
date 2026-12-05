//! F12, stdhttp.declared_public_route: one fact per entry of the declaration's `public_routes`, placed by its JSON
//! pointer: its `method` and `path` as sent. Where the member is present and not read whole (no list, an entry no
//! object, an entry's `method` or `path` absent or no text), no fact of the kind and one gap at the input's extent
//! that withholds the kind (`declaration_member_not_read`); the member absent is the empty list, no fact and no gap.
//! Stops: those of the folder (mod.rs).

use super::{Draft, Member, Want, finish, str_v, text};
use crate::trunk::step::{Handed, Returned, Stop};

pub const KIND: &str = "stdhttp.declared_public_route";

/// The step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let decl = super::declaration(p)?;
    let entries = match super::list_member(&decl, "public_routes", &[("method", Want::Text), ("path", Want::Text)]) {
        Member::Read(e) => e,
        Member::NotGiven => Vec::new(),
        Member::NotRead => {
            let g = super::gap_of_input_kind(given.kinds, super::MEMBER_NOT_READ, KIND, "unread")?;
            return finish(given.kinds, vec![g]);
        }
    };
    let mut out = Vec::new();
    for (i, e) in entries {
        let (Some(method), Some(path)) = (text(e, "method"), text(e, "path")) else { return Err(Stop) };
        out.push(Draft::known(
            KIND,
            vec![("pointer", str_v(&format!("/public_routes/{i}"))), ("method", str_v(method)), ("path_template", str_v(path))],
        ));
    }
    finish(given.kinds, out)
}
