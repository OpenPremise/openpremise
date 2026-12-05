//! The maker of po.function_doc: one fact, the snapshot's, of THE LIST'S WORD (function_read.rs): `complete` where
//! the snapshot's `functions` section is read whole, else the word that says why it is not, the cases told apart as
//! the served reader's section gate tells them apart. Written for every input, the snapshot handed or not.

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

use super::function_read::{Functions, functions};

/// The kind this maker makes.
const KIND: &str = "po.function_doc";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["doc", "functions_read"])?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let word = match functions(snapshot.as_deref(), super::object(&p.sidecar).as_deref()) {
        Functions::Complete(_) => "complete",
        Functions::Not(w) => w,
    };
    Ok(vec![Made {
        kind: KIND.to_string(),
        status: Status::Known,
        values: vec![Value::Str("snapshot".to_string()), Value::Str(word.to_string())],
    }])
}
