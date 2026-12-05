//! The maker of po.major, step 9, THE SERVER's MAJOR AS A TEXT: one fact, always written, its `doc` the word
//! `snapshot`. `text` is V, the decimal text with no leading zero of the release number po.major_doc's word reads,
//! divided by 10000, where that word is `observed` or `out_of_range`, and null where it is `not_observed` or
//! `disagreeing`. ONE READING: the word and the text come from the one call of the folder's reading (mod.rs,
//! `major_read`), which reads the key once for both; this maker does not read the key a second time and holds no
//! text the word does not give. No row reads it; the claims writer does.

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "po.major";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["doc", "text"])?;
    let p = super::input(given.input)?;
    let (_, text) = super::major_read(p)?;
    Ok(vec![Made {
        kind: KIND.to_string(),
        status: Status::Known,
        values: vec![Value::Str("snapshot".to_string()), text.map_or(Value::Null, Value::Str)],
    }])
}
