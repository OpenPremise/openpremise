//! F14, stdhttp.declared_carrier: one fact per entry of the declaration's `credentials`, placed by its JSON pointer:
//! its `id`, its `carrier` (a word of the kind's closed list), and its `carrier_name` case-folded. Where the member is
//! not read whole (no list, an entry no object, an entry's `id` or `carrier_name` absent or no text, its `carrier`
//! absent or not a word of the list), no fact of the kind and one gap at the input's extent that withholds the kind
//! (`declaration_member_not_read`); where the member is absent, the same under `declaration_member_not_given`.
//! Stops: those of the folder (mod.rs).

use super::{Draft, Member, Want, finish, str_v, text};
use crate::trunk::step::{Handed, Returned, Stop};

pub const KIND: &str = "stdhttp.declared_carrier";

/// The step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let decl = super::declaration(p)?;
    let wants = [("id", Want::Text), ("carrier_name", Want::Text), ("carrier", Want::Word(&["header", "query", "body"]))];
    let entries = match super::list_member(&decl, "credentials", &wants) {
        Member::Read(e) => e,
        Member::NotRead => {
            let g = super::gap_of_input_kind(given.kinds, super::MEMBER_NOT_READ, KIND, "unread")?;
            return finish(given.kinds, vec![g]);
        }
        Member::NotGiven => {
            let g = super::gap_of_input_kind(given.kinds, super::MEMBER_NOT_GIVEN, KIND, "missing_input")?;
            return finish(given.kinds, vec![g]);
        }
    };
    let mut out = Vec::new();
    for (i, e) in entries {
        let (Some(carrier), Some(id), Some(name)) = (text(e, "carrier"), text(e, "id"), text(e, "carrier_name")) else {
            return Err(Stop);
        };
        out.push(Draft::known(
            KIND,
            vec![
                ("pointer", str_v(&format!("/credentials/{i}"))),
                ("credential", str_v(id)),
                ("carrier", str_v(carrier)),
                ("carrier_name_casefold", str_v(&casefold(name))),
            ],
        ));
    }
    finish(given.kinds, out)
}

/// The text case-folded: each character's lower case, with the full folds of the characters whose fold is not their
/// lower case among the Latin ones (`ß` and its capital to `ss`, the long `s` to `s`).
fn casefold(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    for c in s.chars() {
        match c {
            'ß' | 'ẞ' => out.push_str("ss"),
            'ſ' => out.push('s'),
            _ => out.extend(c.to_lowercase()),
        }
    }
    out
}
