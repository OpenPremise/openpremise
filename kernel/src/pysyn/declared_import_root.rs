//! The maker `declared_import_root`: one fact of `pysyn.declared_import_root` a root the customer's declaration
//! STATES on the application's import path (its member `import_roots`), and none where none is stated. Its identity
//! `place` is the root's place in the list from 0; its value `root` is the item as written (`.` the top). It holds
//! what was stated, not how the application is started: no file of the repository says which folders are on the
//! import path or which file is run as a script, and the stated list is the whole of what the half reads.
//!
//! THE KIND's OWN SENTENCE (the kinds file's form gives a kind no member for one, so it stands here): the facts hold
//! the customer's stated condition, the folders names are read from, in the list's order; the order is read for a
//! file's name alone and says nothing of the interpreter's search order. A document with no fact of the kind says
//! "none stated" only because, where the member is present and could not be read, a gap of
//! `pysyn.import_roots_not_read` withholding this kind stands. The module-name fact's operand `root` is the `app_roots`
//! root that reads the file, NOT an import root.
//!
//! WHAT IT READS. The one shared reading of the member (import_roots.rs, `stated`): the declaration's bytes as handed,
//! by the tree's refusing parse, only the top-level member `import_roots`. ABSENT: no fact, no gap. PRESENT AND OF THE
//! FORM: one fact a root. PRESENT AND NOT OF THE FORM (the first stage refuses such a declaration before any maker;
//! were one handed): no fact and ONE gap of `pysyn.import_roots_not_read`, extent input, reason `unsupported`,
//! withholding this kind; the module names' maker writes its own kind's gap of the construct by the same reading
//! (modules.rs), and the import targets' maker writes its own kind's gap of the construct and every target not
//! known (imports.rs).
//!
//! A GAP OF THE INPUT'S EXTENT (outcome.rs, its head). Like the declared release's, its facts are made from the
//! declaration alone and stand under such a gap; it calls neither `outcome::input_gap` nor `links::input_derived`.
//! It reads the checked vocabulary list and the declaration's bytes, and nothing else. It holds no state between
//! calls, gives no fact an id and numbers no gap. Its stops, each a fault of ours: its kind not declared with the
//! operands this code writes, in this order; the driver handing it another stage's input.

use super::import_roots::{stated, Stated};
use super::modules::{count, finish, gap, Draft};
use crate::eval::kinds::KindList;
use crate::json::Value;
use crate::trunk::step::{Handed, Returned, Status, Stop};

/// The kind made, with its operands in the declared order.
pub const KIND: &str = "pysyn.declared_import_root";
const OPERANDS: [&str; 2] = ["place", "root"];

/// The construct of the member present and not of the form.
pub const NOT_READ: &str = "pysyn.import_roots_not_read";

/// The kind's declaration held to what this code writes: the two operands, in order.
fn held(kinds: &KindList) -> Result<(), Stop> {
    let decl = kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == KIND).ok_or(Stop)?;
    if decl.operands.iter().map(|o| o.name.as_str()).eq(OPERANDS.iter().copied()) { Ok(()) } else { Err(Stop) }
}

/// The step.
pub fn make(given: &Handed) -> Returned {
    match stated(given.input)? {
        Stated::Absent => Ok(Vec::new()),
        Stated::Roots(roots) => {
            held(given.kinds)?;
            let mut out: Vec<Draft> = Vec::with_capacity(roots.len());
            for (i, r) in roots.into_iter().enumerate() {
                out.push(Draft { kind: KIND, status: Status::Known, values: vec![("place", count(i)?), ("root", Value::Str(r))] });
            }
            finish(given.kinds, out)
        }
        Stated::NotRead => {
            held(given.kinds)?;
            finish(given.kinds, vec![gap(NOT_READ, KIND, "input", None, None, None, None, "unsupported", None)])
        }
    }
}
