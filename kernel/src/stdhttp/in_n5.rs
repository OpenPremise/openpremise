//! stdhttp.in_n5, the files block's derived kind: one fact for each of the trunk's syn.file_outcome facts (one a
//! file); no state fact. `path` and `outcome` the file fact's own operands; `used` a MEMBERSHIP of F-USED as the
//! paper's line says it: `some` where a known fact of a kind of the four base groups (class, dispatch, guard,
//! join) stands in the file by that fact's own `path` (not withheld whole, its `path` not withheld by a gap); else
//! null, NEVER `none`: the importers half is not built (no handed kind says which operand of an import fact names
//! the file it resolves to), so a file with no base fact may import one that has. Stops: those of the folder
//! (mod.rs).

use super::derived::{self, Doc, text};
use crate::json::Value;
use super::finish;
use crate::trunk::step::{Handed, Returned, Stop};

pub const KIND: &str = "stdhttp.in_n5";
const FO: &str = "syn.file_outcome";
/// The kinds of the four base groups (class, dispatch, guard, join), as the derived list's paper names the groups.
const BASE_KINDS: &[&str] = &[
    "stdhttp.handler_class",
    "stdhttp.command_method",
    "stdhttp.request_path_override",
    "stdhttp.command_attribute_store",
    "stdhttp.release_name_override",
    "stdhttp.server_construction",
    "stdhttp.declared_app",
    "stdhttp.declared_public_route",
    "stdhttp.declared_guard",
    "stdhttp.declared_carrier",
    "stdhttp.command_binding_count",
    "stdhttp.construction_count",
    "stdhttp.dispatch_branch",
    "stdhttp.dispatch_branch_literal",
    "stdhttp.pre_guard_statement",
    "stdhttp.response_write",
    "stdhttp.selected_pair",
    "stdhttp.call_enclosure",
    "stdhttp.branch_answer_path",
    "stdhttp.pre_guard_helper",
    "stdhttp.guard_call_reach",
    "stdhttp.pre_guard_statement_count",
    "stdhttp.exempt_branch_count",
    "stdhttp.guard_call_count",
    "stdhttp.dispatcher_error_call_and_raise_count",
    "stdhttp.dispatcher_repository_call_count",
    "stdhttp.header_read",
    "stdhttp.guard_shape",
    "stdhttp.guard_statement_count",
    "stdhttp.method_call_join",
];

/// `used` for a file's path: `some` where a known base fact stands in it by its own `path`; else null.
fn used(doc: &Doc, path: &Value) -> Result<Value, Stop> {
    if path.as_str().is_none() {
        return Ok(Value::Null);
    }
    for k in BASE_KINDS {
        let Some(names) = super::operands(doc.facts.kinds, k) else { continue };
        if !names.contains(&"path") {
            continue;
        }
        for f in doc.of(k) {
            if doc.withheld_whole(f)? || doc.field_withheld(f, "path")? {
                continue;
            }
            if derived::same(&doc.get(f, "path")?, path) {
                return Ok(text("some"));
            }
        }
    }
    Ok(Value::Null)
}

pub fn make(given: &Handed) -> Returned {
    let doc = Doc::new(given)?;
    let mut drafts = Vec::new();
    for f in doc.of(FO) {
        drafts.push(derived::row(&doc, KIND, doc.id(f)?, vec![("path", doc.get(f, "path")?), ("used", used(&doc, &doc.get(f, "path")?)?), ("outcome", doc.get(f, "outcome")?)])?);
    }
    finish(doc.facts.kinds, drafts)
}
