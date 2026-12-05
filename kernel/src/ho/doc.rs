//! The maker of ho.doc, step 2: one fact, always written, its `doc` the word `bundle`: the bundle's own words of
//! coverage. `selection_read` is the read of the facts' `selected_scope.endpoint_tokens` (mod.rs, `selection`);
//! `records_read` the read of the facts' `endpoints` (mod.rs, `records_read`); `withheld_read` the read of the side
//! file's `redaction_withheld` (mod.rs, `withheld`).

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "ho.doc";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["doc", "selection_read", "records_read", "withheld_read"])?;
    let files = super::Files::of(super::input(given.input)?);
    let words = ["bundle", super::selection(&files).0, super::records_read(&files), super::withheld(&files).0];
    Ok(vec![Made {
        kind: KIND.to_string(),
        status: Status::Known,
        values: words.iter().map(|w| Value::Str(w.to_string())).collect(),
    }])
}
