//! The maker of ho.raw_file, step 1: two facts, always written, one a JSON file of the collector's bundle, in the
//! kind's order of its words: its `file` word and its `state`, the first that applies: `absent` where the file is not
//! handed (no regular file stands at its path); `unreadable` where its bytes as sent do not decode as UTF-8 or are not
//! one JSON value by the JSON grammar (mod.rs, `read`); `not_object` where its top value is no object; `object` where
//! it reads as a JSON object.

use super::Node;
use crate::json::Value;
use crate::trunk::step::{Handed, HoInput, Made, Optional, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "ho.raw_file";

/// The two files: each its word and its member of the input.
const FILES: [(&str, fn(&HoInput) -> &Optional); 2] =
    [("http_facts", |p| &p.facts), ("collection_sidecar", |p| &p.sidecar)];

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["file", "state"])?;
    let p = super::input(given.input)?;
    Ok(FILES
        .iter()
        .map(|(word, member)| {
            let state = match super::read_json(member(p)) {
                None => "absent",
                Some(None) => "unreadable",
                Some(Some(Node::Obj(_))) => "object",
                Some(Some(_)) => "not_object",
            };
            Made {
                kind: KIND.to_string(),
                status: Status::Known,
                values: vec![Value::Str(word.to_string()), Value::Str(state.to_string())],
            }
        })
        .collect())
}
