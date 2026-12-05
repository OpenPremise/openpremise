//! The maker of po.schema_acl_item, step 3: one fact for each item of the access list of each schema row read whole,
//! the rows in the list's order and each row's items in theirs. A row is read whole where the snapshot reads as a
//! JSON object and holds `schemas` as a list, the row is an object, its `nspname` is a text no other row holds, and
//! its `nspacl` is a list of one or more texts every one of which the access item's grammar reads (mod.rs,
//! `access_item`). From any other row, and from every item of a list one of whose items is not read, no fact.
//! `schema` is the row's `nspname`; `index` the item's place in `nspacl`, from 0; `create` whether the item's
//! PRIVILEGES hold the letter `C`; `to_all` whether its GRANTEE is the empty text; `schemas_word` the document's word
//! (mod.rs, `schemas_word`), the same on every fact.

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

/// The kind this maker makes.
const KIND: &str = "po.schema_acl_item";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["schema", "index", "create", "to_all", "schemas_word"])?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let sidecar = super::object(&p.sidecar);
    let word = super::schemas_word(snapshot.as_deref(), sidecar.as_deref());
    let rows = super::schemas(snapshot.as_deref()).unwrap_or(&[]);
    let names: Vec<Option<&str>> = rows.iter().map(super::nspname).collect();
    let mut made: Vec<Made> = Vec::new();
    for (row, name) in rows.iter().zip(&names) {
        let name = match name {
            Some(n) if names.iter().filter(|m| **m == Some(*n)).count() == 1 => *n,
            _ => continue,
        };
        let items = match row.get("nspacl").and_then(super::acl_read) {
            Some(items) if !items.is_empty() => items,
            _ => continue,
        };
        for (index, (create, to_all)) in items.into_iter().enumerate() {
            // a place that does not fit the operand's integer is a count of ours that cannot be
            let index = i64::try_from(index).map_err(|_| Stop)?;
            made.push(Made {
                kind: KIND.to_string(),
                status: Status::Known,
                values: vec![
                    Value::Str(name.to_string()),
                    Value::Int(index.to_string()),
                    Value::Bool(create),
                    Value::Bool(to_all),
                    Value::Str(word.to_string()),
                ],
            });
        }
    }
    Ok(made)
}
