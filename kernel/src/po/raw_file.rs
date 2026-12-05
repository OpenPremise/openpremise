//! The maker of po.raw_file, step 1: nine facts, always written, one a file of the collector's bundle, in the kind's
//! order of its words: its `file` word and its `state`, the first that applies: `absent` where the file is not handed
//! (no regular file stands at its path); `text` for one of the three text files handed; `unreadable` for a JSON file
//! whose bytes as sent do not decode as UTF-8, are not one JSON value by the JSON grammar, write a name twice in one
//! object, or write an integer of more than 4300 digits, the sign aside (mod.rs, `read`); `not_object` for a JSON
//! file whose top value is no object; `object` for a JSON file that reads as an object. A text file's bytes are not
//! handed to the JSON reader: its form is tested first.

use super::Node;
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Optional, PoInput, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "po.raw_file";

/// How a file of the bundle is read: as JSON, or as a text whose bytes are not read.
#[derive(Clone, Copy)]
enum Form {
    Json,
    Text,
}

/// The nine files: each its word, its form and its member of the input.
const FILES: [(&str, Form, fn(&PoInput) -> &Optional); 9] = [
    ("catalog_snapshot", Form::Json, |p| &p.snapshot),
    ("collection_sidecar", Form::Json, |p| &p.sidecar),
    ("timing", Form::Json, |p| &p.timing),
    ("command_line", Form::Json, |p| &p.command_line),
    ("declaration", Form::Json, |p| &p.declaration),
    ("clients", Form::Json, |p| &p.clients),
    ("pg_hba_conf", Form::Text, |p| &p.pg_hba_conf),
    ("postgresql_conf", Form::Text, |p| &p.postgresql_conf),
    ("postgresql_auto_conf", Form::Text, |p| &p.postgresql_auto_conf),
];

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["file", "state"])?;
    let p = super::input(given.input)?;
    Ok(FILES
        .iter()
        .map(|(word, form, member)| {
            let file = member(p);
            // the form first: a text file's bytes are not handed to the JSON reader
            let state = match form {
                _ if super::handed(file).is_none() => "absent",
                Form::Text => "text",
                Form::Json => match super::read_json(file) {
                    Some(Some(Node::Obj(_))) => "object",
                    Some(Some(_)) => "not_object",
                    _ => "unreadable",
                },
            };
            Made {
                kind: KIND.to_string(),
                status: Status::Known,
                values: vec![Value::Str(word.to_string()), Value::Str(state.to_string())],
            }
        })
        .collect())
}
