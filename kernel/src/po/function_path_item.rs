//! The maker of po.function_path_item: one fact a name of the own search_path of a row of the snapshot's
//! `functions`, written ONLY WHERE the list is read `complete` and the row's `path_word` is `set` (function_read.rs,
//! `own_path`); the rows in the list's order and each path's names in theirs. `function` is the row's place in the
//! list, from 0, as po.function_item's `index`; `index` the name's place in the path, from 0; `name` the name as the
//! identifier splitter reads it (`$user` kept as written: who it names is the reading of a later unit).

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

use super::function_read::{Functions, functions, own_path};

/// The kind this maker makes.
const KIND: &str = "po.function_path_item";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["function", "index", "name"])?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let Functions::Complete(rows) = functions(snapshot.as_deref(), super::object(&p.sidecar).as_deref()) else { return Ok(Vec::new()) };
    let mut made: Vec<Made> = Vec::new();
    for (function, row) in rows.iter().enumerate() {
        let ("set", names) = own_path(row) else { continue };
        // a place that does not fit the operand's integer is a count of ours that cannot be
        let function = i64::try_from(function).map_err(|_| Stop)?;
        for (index, name) in names.into_iter().enumerate() {
            let index = i64::try_from(index).map_err(|_| Stop)?;
            made.push(Made {
                kind: KIND.to_string(),
                status: Status::Known,
                values: vec![Value::Int(function.to_string()), Value::Int(index.to_string()), Value::Str(name)],
            });
        }
    }
    Ok(made)
}
