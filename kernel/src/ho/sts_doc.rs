//! The maker of ho.sts_doc, step 6: one fact, ALWAYS WRITTEN, even where the facts file is absent or does not read;
//! its `doc` the word `bundle`. Its two words are the ones it shares by name with ho.doc, written by the functions
//! of mod.rs that the maker of ho.doc calls: `selection_read` the read of the facts' `selected_scope.endpoint_tokens`
//! (mod.rs, `selection`), `records_read` the read of the facts' `endpoints` (mod.rs, `records_read`).

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "ho.sts_doc";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["doc", "selection_read", "records_read"])?;
    let files = super::Files::of(super::input(given.input)?);
    let words = ["bundle", super::selection(&files).0, super::records_read(&files)];
    Ok(vec![Made {
        kind: KIND.to_string(),
        status: Status::Known,
        values: words.iter().map(|w| Value::Str(w.to_string())).collect(),
    }])
}
