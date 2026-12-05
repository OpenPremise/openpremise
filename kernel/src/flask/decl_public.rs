//! The maker of `flask.decl_public`: one fact for each item of the declaration's `public_routes`, its `route_key`
//! the item's `method`, one space, and the reduced rule of its `path`; two items of one key are one fact. No fact is
//! written where the member is absent, is no list, holds an item that is no object of a string `method` and a string
//! `path`, or holds an item whose fact id passes the kinds list's bound on an id (then no fact at all): the kind's
//! id, a colon and the key over the kinds file's `max_id_length` (mod.rs `public_keys`). It reads the declaration's
//! bytes alone, no fact of an earlier step. Where the member is not of its type, or holds an item whose id is over
//! the bound, it writes one gap of the construct that says which, withholding the kind over the whole input. WHERE
//! THE MEMBER IS ABSENT it writes no fact and one gap of `flask.public_list_not_of_type` over the whole input: a
//! declaration with no list states no list, so the relation is not read whole (the route maker's `public_declared`
//! word `absent` tells the absence from a list present and not of its type). That gap withholds `flask.decl_public`
//! alone: the route maker's gaps of the absence stand each at one route's fact, never at the module's extent.
//! Where no route fact is written, an absent list and a list not of its type write this one gap alike, and one is
//! right: no route is read against either, the gap withholds the same kind over the same input, and the one work
//! that mends both is the declaration's (a `public_routes` list of objects of a string `method` and `path`).
//! Wherever a route is written, its `public_declared` and its gaps' extent tell the two apart.
//!
//! Its stops: the driver hands it another stage's input; the checked list does not hold `flask.decl_public` with
//! exactly the operand `route_key`; the declaration's bytes are not one JSON object (the folder's `declaration`).

use crate::json::Value;
use crate::trunk::step::{Handed, Returned};

use super::{DECL_PUBLIC, Draft, Extent, GapDraft, Public, Word, declaration, finish, gaps, input, public_keys, public_routes};

const KIND: &str = DECL_PUBLIC;

pub(super) fn make(given: &Handed) -> Returned {
    let p = input(given.input)?;
    let decl = declaration(p)?;
    let public = public_routes(&decl);
    let keys = match &public {
        Public::Items(items) => public_keys(given.kinds, items)?,
        Public::Absent | Public::NotOfType => None,
    };
    let word = match public {
        Public::Absent | Public::NotOfType => Some(Word::PublicListNotOfType),
        Public::Items(_) if keys.is_none() => Some(Word::PublicRowOverLength),
        Public::Items(_) => None,
    };
    let drafts: Vec<Draft> = match public {
        Public::Items(_) => keys
            .unwrap_or_default()
            .into_iter()
            .map(|k| Draft { kind: KIND, values: vec![("route_key", Value::Str(k))] })
            .collect(),
        Public::Absent | Public::NotOfType => Vec::new(),
    };
    // the kind's form is held even where nothing is written
    finish(given.kinds, vec![Draft { kind: KIND, values: vec![("route_key", Value::Null)] }])?;
    let mut out = finish(given.kinds, drafts)?;
    let gap = word.map(|word| GapDraft { name: None, word, withholds: KIND, extent: Extent::Input, path: None, fact: None, field: None, off: None });
    out.extend(gaps(given.kinds, gap.into_iter().collect())?);
    Ok(out)
}
