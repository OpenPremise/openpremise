//! The maker of po.priv_query, step 10: one fact a row of the declaration's `privilege_queries`, by its place in the
//! list from 0, written where the declaration reads as a JSON object holding there a list of 1 to 32 items (the served
//! reader's cap, priv_read.rs `CAP`); no fact where it does not, and po.priv_doc says why. `role`, `object` and
//! `privilege` are the row's three members where each is a text, as written, null otherwise. `form`: `row_not_object`,
//! `role_not_text`, `object_not_text`, `privilege_not_text` (the first of the three that is no text), else `read`.
//! `bind`, the row's binding to the snapshot as the served reader binds it (priv_read.rs, `bind`), the first that
//! applies: `form_not_read` on every row where any row's form is not `read` (the served reader then drops the key
//! whole); `not_read` on every row where a list the binding reads is not read whole (po.priv_doc's `lists` says
//! which); else `role_withheld` (the role the collector's withheld text, mod.rs `name_withheld`: no name),
//! `role_not_a_role`, `collection_role_set_aside`, `object_not_a_relation`, `object_name_shared`,
//! `object_owner_withheld`, `object_owner_not_a_role`, `privilege_not_a_table_privilege`, or `bound`.

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

/// The kind this maker makes.
const KIND: &str = "po.priv_query";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["index", "role", "object", "privilege", "form", "bind"])?;
    let p = super::input(given.input)?;
    let read = super::priv_read::read(p)?;
    let text = |t: &Option<String>| t.as_ref().map_or(Value::Null, |t| Value::Str(t.clone()));
    read.queries
        .iter()
        .enumerate()
        .map(|(index, q)| {
            // a place that does not fit the operand's integer is a count of ours that cannot be
            let index = i64::try_from(index).map_err(|_| Stop)?;
            Ok(Made {
                kind: KIND.to_string(),
                status: Status::Known,
                values: vec![
                    Value::Int(index.to_string()),
                    text(&q.role),
                    text(&q.object),
                    text(&q.privilege),
                    Value::Str(q.form.to_string()),
                    Value::Str(q.bind.to_string()),
                ],
            })
        })
        .collect()
}
