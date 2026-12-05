//! The maker of po.member_named, step 10: one fact a row of the snapshot's `memberships`, by its place in the list
//! from 0, the edge by the NAMES of its two roles, written ONLY WHERE the section reads whole as rows (mod.rs, `rows`:
//! a list whose every item is an object with a text `member` and a text `roleid`, the read po.su4_doc calls
//! `complete`); where it does not, no row fact is written, for any row, and po.member_doc says why. `member` and
//! `role` are the row's `member` and `roleid` as written, letter for letter. `admin` is the word of the row's
//! `admin_option` as sent (mod.rs, `bool_word`: `true`, `false`, `null`, `absent`, `not_boolean`). `inherit` and
//! `set`, of `inherit_option` and `set_option`, which the server has from major 16: `not_in_major` where the major's
//! word (mod.rs, `major_read`) is `observed` and the major 14 or 15; `major_not_read` where the major's word is
//! another; else the word of the value as sent. `grantor` is the row's `grantor` where it is a text, else the empty
//! text, and `grantor_word` says which: `text`, `null`, `absent` or `not_text`. `member_word`, the first that
//! applies: `withheld` where the member is the collector's withheld text, `role_withheld` where the role is (mod.rs,
//! `name_withheld`: such a text is no name, and the edge names no role by it); `collection` where the
//! member is the collection role's name (a role named by the withheld text is not named, mod.rs, `login_role_read`), `side_file_not_read` where it is the name the snapshot gives the collection
//! role and the side file was not read (mod.rs, `role_read`), else `other`.

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

use super::{Node, Role, Rows};

/// The kind this maker makes.
const KIND: &str = "po.member_named";

pub fn make(given: &Handed) -> Returned {
    super::known(
        given.kinds,
        KIND,
        &["index", "member", "role", "admin", "inherit", "set", "grantor", "grantor_word", "member_word"],
    )?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let sidecar = super::object(&p.sidecar);
    let Rows::Complete(rows) = super::rows(snapshot.as_deref(), "memberships", &["member", "roleid"]) else {
        return Ok(Vec::new());
    };
    let role = super::login_role_read(snapshot.as_deref(), sidecar.as_deref());
    let (word, major) = super::major_read(p)?;
    // the options' reading by the major: Some(true) where the server has them, Some(false) where it has not
    let has_options = match (word, major.as_deref()) {
        ("observed", Some("14" | "15")) => Some(false),
        ("observed", Some(_)) => Some(true),
        _ => None,
    };
    let option = |at: Option<&Node>| match has_options {
        Some(true) => super::bool_word(at),
        Some(false) => "not_in_major",
        None => "major_not_read",
    };
    rows.iter()
        .enumerate()
        .map(|(index, row)| {
            // a place that does not fit the operand's integer is a count of ours that cannot be
            let index = i64::try_from(index).map_err(|_| Stop)?;
            let text = |key: &str| super::get(row, key).and_then(Node::as_str).unwrap_or("");
            let member = text("member");
            let (grantor, grantor_word) = match super::get(row, "grantor") {
                Some(Node::Str(t)) if super::name_withheld(t) => ("", "withheld"),
                Some(Node::Str(t)) => (t.as_str(), "text"),
                Some(Node::Null) => ("", "null"),
                None => ("", "absent"),
                Some(_) => ("", "not_text"),
            };
            let member_word = match role {
                _ if super::name_withheld(member) => "withheld",
                _ if super::name_withheld(text("roleid")) => "role_withheld",
                Role::Named(r) if r == member => "collection",
                Role::SideFileNotRead(r) if r == member => "side_file_not_read",
                _ => "other",
            };
            let words = [
                member,
                text("roleid"),
                super::bool_word(super::get(row, "admin_option")),
                option(super::get(row, "inherit_option")),
                option(super::get(row, "set_option")),
                grantor,
                grantor_word,
                member_word,
            ];
            let mut values = vec![Value::Int(index.to_string())];
            values.extend(words.iter().map(|w| Value::Str(w.to_string())));
            Ok(Made { kind: KIND.to_string(), status: Status::Known, values })
        })
        .collect()
}
