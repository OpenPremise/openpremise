//! The maker of po.function_acl_item: one fact an item of the access list of a row of the snapshot's `functions`,
//! written ONLY WHERE the list is read `complete` and the row's `acl_word` is `listed` (function_read.rs, `acl`);
//! the rows in the list's order and each row's items in theirs. `function` is the row's place in the list, from 0,
//! as po.function_item's `index`; `index` the item's place in `proacl`, from 0; `execute` whether the item's
//! PRIVILEGES hold the letter `X`; `to_all` whether its GRANTEE is the empty text.

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

use super::function_read::{Functions, acl, functions};

/// The kind this maker makes.
const KIND: &str = "po.function_acl_item";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["function", "index", "execute", "to_all"])?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let Functions::Complete(rows) = functions(snapshot.as_deref(), super::object(&p.sidecar).as_deref()) else { return Ok(Vec::new()) };
    let mut made: Vec<Made> = Vec::new();
    for (function, row) in rows.iter().enumerate() {
        let ("listed", items) = acl(row) else { continue };
        // a place that does not fit the operand's integer is a count of ours that cannot be
        let function = i64::try_from(function).map_err(|_| Stop)?;
        for (index, (execute, to_all)) in items.into_iter().enumerate() {
            let index = i64::try_from(index).map_err(|_| Stop)?;
            made.push(Made {
                kind: KIND.to_string(),
                status: Status::Known,
                values: vec![
                    Value::Int(function.to_string()),
                    Value::Int(index.to_string()),
                    Value::Bool(execute),
                    Value::Bool(to_all),
                ],
            });
        }
    }
    Ok(made)
}
