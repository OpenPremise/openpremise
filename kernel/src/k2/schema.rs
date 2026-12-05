//! The snapshot schema table, handed as data: kernel/schema/PY-AST-SNAPSHOT.json, the snapshot tool's schema word's
//! output, handed on the facts word's Python line as the pinned table of its own name (`TABLE_NAME`) and held there to
//! its sha256 as every pinned table is. Nothing compiles it in; with no such table handed the walk tests nothing.
//!
//! Its form is held before the walk, and exactly three things are looked at: the file's own `schema` word
//! (`TABLE_SCHEMA`); its `snapshot_schema`, equal to the snapshot's own `schema`, the word the first stage has held by
//! equality for that snapshot (kernel/src/k1/mod.rs: one of its two words; a table of another snapshot form is never
//! read against this snapshot's trees); and `nodes`, an object of class names, each an object with a boolean
//! `positions`. A name given twice is not a stop: json.rs keeps one entry of a repeated key, with its last value, so
//! the walk reads the last (the test in `read` that a name is new never fires); the table is ours and pinned by sum,
//! and the pinned bytes name no class twice. No other member is looked at, so a member a later making of the tool
//! adds is no stop. The table's member `positions` is not read: the four fields are the walk's own (tree.rs
//! `POSITIONS`), in its order.
//! Any other bytes are the table's stop, one line naming it: `k2: pinned-table PY-AST-SNAPSHOT.json: not of its
//! form: WHAT`.

use std::collections::HashMap;

use crate::json::{self, Value};
use crate::k1::Fail;

/// The name the table is handed by, the file's own.
pub(crate) const TABLE_NAME: &str = "PY-AST-SNAPSHOT.json";

/// The table's own schema word.
const TABLE_SCHEMA: &str = "assure.py-ast-snapshot.schema/v1";

/// The classes the table names, each with whether it carries the four position fields.
pub(crate) struct Schema {
    positions: HashMap<String, bool>,
}

impl Schema {
    /// Whether the class carries the four position fields; None where the table does not name it.
    pub(super) fn positions(&self, class: &str) -> Option<bool> {
        self.positions.get(class).copied()
    }
}

fn stop(what: &str) -> Fail {
    Fail(format!("k2: pinned-table {TABLE_NAME}: not of its form: {what}"))
}

/// The table's three things, held against the snapshot's own schema word.
pub(super) fn read(bytes: &[u8], snapshot_word: &str) -> Result<Schema, Fail> {
    let doc = match json::parse(bytes) {
        Ok(d @ Value::Obj(_)) => d,
        _ => return Err(stop("not one JSON object")),
    };
    if doc.get("schema").and_then(Value::as_str) != Some(TABLE_SCHEMA) {
        return Err(stop(&format!("schema is not {TABLE_SCHEMA}")));
    }
    if doc.get("snapshot_schema").and_then(Value::as_str) != Some(snapshot_word) {
        return Err(stop("snapshot_schema is not the snapshot's schema word"));
    }
    let nodes_form = || stop("nodes is not an object of classes each with a boolean positions");
    let Some(Value::Obj(nodes)) = doc.get("nodes") else { return Err(nodes_form()) };
    let mut positions = HashMap::with_capacity(nodes.len());
    for (class, entry) in nodes {
        let Some(Value::Bool(p)) = entry.get("positions") else { return Err(nodes_form()) };
        if !matches!(entry, Value::Obj(_)) || positions.insert(class.clone(), *p).is_some() {
            return Err(nodes_form());
        }
    }
    Ok(Schema { positions })
}
