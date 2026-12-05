//! The maker of po.priv_doc, step 12, PRIV-1's one document: one fact, always written, its `doc` the word
//! `declaration`. `declaration`, the declaration's word, the first that applies: `not_handed`; `unreadable` (no JSON
//! to this folder's reader); `not_object`; `key_absent` (no `privilege_queries`); `not_list`; `empty`; `over_cap`
//! (more than 32 rows); `row_not_read` (a row of no form, po.priv_query's `form`); `lists_not_read` (a list the
//! binding reads is not read whole); `row_not_bound` (a row the snapshot does not bind); else `usable`. `queries`,
//! the count of the list's rows (0 where there is no list). `lists` and `why`: the first list not read whole and the
//! word of its test, `none` and `none` where all are (priv_read.rs, the module's text). `answer`: `not_held` where a
//! declared query is not held (the witness names each such, `ROLE PRIVILEGE on OBJECT` as declared, joined by `; `
//! in the list's order, as the served reader's fails reason names them), whatever the
//! others read, as the served reader checks a not-held query first; else `not_read` where one is not read, or where
//! the lists are not read; else `held` where every one is held; and `no_usable_declaration` for every other word of
//! the declaration. `witness` is null but on `not_held`. `unread`: the word of the first query not read, `none`
//! where none is.

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

/// The kind this maker makes.
const KIND: &str = "po.priv_doc";

pub fn make(given: &Handed) -> Returned {
    super::known(
        given.kinds,
        KIND,
        &["doc", "declaration", "queries", "lists", "why", "answer", "witness", "unread"],
    )?;
    let p = super::input(given.input)?;
    let r = super::priv_read::read(p)?;
    // a count that does not fit the operand's integer is a count of ours that cannot be
    let count = i64::try_from(r.count).map_err(|_| Stop)?;
    Ok(vec![Made {
        kind: KIND.to_string(),
        status: Status::Known,
        values: vec![
            Value::Str("declaration".to_string()),
            Value::Str(r.declaration.to_string()),
            Value::Int(count.to_string()),
            Value::Str(r.lists.to_string()),
            Value::Str(r.why.to_string()),
            Value::Str(r.answer.to_string()),
            r.witness.map_or(Value::Null, Value::Str),
            Value::Str(r.unread.to_string()),
        ],
    }])
}
