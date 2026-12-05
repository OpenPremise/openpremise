//! The maker of ho.cache_entry, step 8: one fact for each item of a record's `facts.cache_control`, made only where
//! the selection reads `complete` (mod.rs, `selection`), from the record of a selected endpoint alone (mod.rs,
//! `record`), and only where that list reads `listed`, every item one of the collector's three shapes (mod.rs,
//! `cache_items`). An id that stands on two records gives no fact (mod.rs, `on_two_records`). `endpoint` is the
//! selection's key, the record's `endpoint_id`; `index` the item's place in the list, from 0; `entry_status` and
//! `no_store` the shape's two words (mod.rs, `cache_shape`): `no_store` is a text word, `true`, `false` or `absent`,
//! never a JSON boolean.

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

/// The kind this maker makes.
const KIND: &str = "ho.cache_entry";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["endpoint", "index", "entry_status", "no_store"])?;
    let files = super::Files::of(super::input(given.input)?);
    let (selection, keys) = super::selection(&files);
    if selection != "complete" {
        return Ok(Vec::new());
    }
    let mut made = Vec::new();
    for id in keys {
        if super::on_two_records(&files, id) {
            continue;
        }
        let (word, items) = super::cache_items(super::record(&files, id));
        if word != "listed" {
            continue;
        }
        for (index, (status, no_store)) in items.into_iter().enumerate() {
            // a place that does not fit the operand's integer is a count of ours that cannot be
            let index = i64::try_from(index).map_err(|_| Stop)?;
            made.push(Made {
                kind: KIND.to_string(),
                status: Status::Known,
                values: vec![
                    Value::Str(id.to_string()),
                    Value::Int(index.to_string()),
                    Value::Str(status.to_string()),
                    Value::Str(no_store.to_string()),
                ],
            });
        }
    }
    Ok(made)
}
