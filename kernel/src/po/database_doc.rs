//! The maker of po.database_doc, the database access list's document: one fact, always written, its `doc` the word
//! `snapshot`. `databases_read`, how the snapshot's `databases` section reads by the served reader's section gate
//! (mod access_lists, `section`): `snapshot_not_read`, `views_unknown`, `view_unreadable` (`pg_database` among the
//! views not read), `section_absent`, `not_list`, `row_not_object`, `column_absent` (a row without one of `datname`,
//! `owner`, `datallowconn`, `datistemplate`, `datacl`, `is_current`), `column_null` (one of them but `datacl` null),
//! `name_not_text`, `name_twice`, then the collector's word for the side file's `databases` item where it is not
//! whole (mod access_lists, `LISTED`), else `complete`. Where it is not `complete` each other operand is
//! `databases_not_read` (the owner null). `current_word` (mod access_lists, `current`): `not_boolean` where a row's
//! `is_current` is no boolean, else `one`, `none` or `many`. Where it is not `one` the next two words are
//! `no_current` and the owner null. `owner_word` and `owner`, the current database's `owner`: `named` with the name,
//! or `not_text` with null. `datacl_state`, its `datacl` (mod access_lists, `acl`): `null` (the owner's default
//! list: CREATE for the owner alone), `not_list`, `empty`, `item_unreadable`, or `items`.

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

use super::access_lists::{self as al, Section};

/// The kind this maker makes.
const KIND: &str = "po.database_doc";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["doc", "databases_read", "current_word", "owner_word", "owner", "datacl_state"])?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let sidecar = super::object(&p.sidecar);
    let words: (&str, &str, &str, Option<&str>, &str) = match al::section(snapshot.as_deref(), sidecar.as_deref(), &al::DATABASES) {
        Section::NotRead(w) => (w, "databases_not_read", "databases_not_read", None, "databases_not_read"),
        Section::Complete(rows) => match al::current(&rows) {
            ("one", Some(m)) => {
                let (ow, o) = al::owner(super::get(m, "owner"), false);
                ("complete", "one", ow, o, al::acl(super::get(m, "datacl")).0)
            }
            (w, _) => ("complete", w, "no_current", None, "no_current"),
        },
    };
    let (read, current, owner_word, owner, datacl) = words;
    Ok(vec![Made {
        kind: KIND.to_string(),
        status: Status::Known,
        values: vec![
            Value::Str("snapshot".to_string()),
            Value::Str(read.to_string()),
            Value::Str(current.to_string()),
            Value::Str(owner_word.to_string()),
            owner.map_or(Value::Null, |o| Value::Str(o.to_string())),
            Value::Str(datacl.to_string()),
        ],
    }])
}
