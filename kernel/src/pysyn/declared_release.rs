//! The maker `declared_release`: at most one fact of `pysyn.declared_interpreter_release` a document, the
//! interpreter release the declaration STATES the application runs under, or in its place one gap that says the
//! release was stated and is not read. Its identity `doc` is the one word `declaration`; its value `release` is the
//! member's text as the MADE FORM holds it (for the three identity-form stacks the made form is the customer's bytes,
//! so the text is as the customer wrote it). It holds what was stated, not what ran, and it judges no release: a
//! release nobody has footed is written as stated.
//!
//! THE KIND'S OWN SENTENCE (the kinds file's form gives a kind no member for one, so it stands here): the fact holds
//! what the customer stated in the declaration, not what ran; no row of a rule set binds or tests it, it is read as
//! the one fact of its kind and its absence is no word; a release stated and not read is the gap of the construct
//! `pysyn.declared_release_not_read`, never the fact's absence alone.
//!
//! WHAT IT READS. The declaration's made form (`PyInput.declaration_made`, the bytes the entry's declaration step
//! gave back; for the three identity-form stacks the handed bytes after one leading mark), by the tree's refusing parse
//! (`json::parse_unique`), as the standard-library and the Flask profiles' makers read theirs; it takes no byte order
//! mark off; only the member of the top-level object named by `MEMBER`, and nothing deeper. It writes the fact where
//! that member is a text that, split at its full stops, is exactly three parts, each one or more ASCII digits (the
//! test the tree makes of its pinned tables' own release; leading zeros are in, nothing is trimmed, no part is read as
//! a number), and is no longer than the evaluator's bound on a text (`STRING_MAX_BYTES`: a fact holding a longer text
//! would be refused by the first pass). Where no such member stands at the top level it writes nothing: no fact and
//! no gap. Where the member stands and is not read, it writes NO FACT AND ONE GAP of the construct `NOT_READ`, which
//! withholds the fact's kind at the extent `input` and names the member's place (`/interpreter_release`) in the gap's
//! field operand, its language `python` and every other operand null: the reason `unsupported` where the member is no
//! text (a whole number, null, a list, an object) or a text not of the form, the form tested first, so a text both
//! not of the form and over the bound is `unsupported`; the reason `bound_exhausted`, with the string bound's id
//! (`value.string_bytes`, the caps file's row of `STRING_MAX_BYTES`) in the gap's cap, where the text is of the form
//! and over the bound. The bound tested is the evaluator's constant, not a handed figure: were a handed figure for
//! that id ever lower than the constant, this maker would write the fact for a text between the two, where the makers
//! that read the handed figure write their gap.
//!
//! A GAP OF THE INPUT'S EXTENT (outcome.rs, its head). This maker reads no file's tree and no fact of another maker:
//! its fact is made from the declaration alone and stands under such a gap, as the facts made from a listed path
//! alone stand. So it calls neither `outcome::input_gap` nor `links::input_derived`. Its own gap is written by the
//! module-name maker's function (`modules::gap`) and put in the shared form by `modules::finish`.
//!
//! It reads the checked vocabulary list and the declaration's made form, and nothing else: no step's facts, no file,
//! no table, no clock. It holds no state between calls and gives no fact an id; the driver numbers its gap. Its closed
//! list of stops, each a fault of ours that cannot be: its kind not declared with the operands this code writes, in
//! this order, or its identity's closed word not `declaration`; the gap kind not declared with the operands the gap
//! code writes, in that order (`modules::finish`); the made form not one JSON object with no key twice (the entry
//! holds those same bytes to be an object by the same reader before the load, so no declaration raises it, and the
//! half's sentence that nothing the customer wrote stops a maker stays true); the driver handing it another stage's
//! input.

use super::modules::{self, STRING_CAP};
use crate::eval::kinds::KindList;
use crate::eval::values::STRING_MAX_BYTES;
use crate::json::{self, Value};
use crate::trunk::step::{Handed, Input, Made, Returned, Status, Stop};

/// The declaration's member read, at its top level.
// PROVISIONAL: the name is the product owner's to fix (his entry of 2026-11-13T08:41:32Z); only this line moves then.
pub const MEMBER: &str = "interpreter_release";

/// The kind made, with its operands in the declared order, and the identity's one word.
const KIND: &str = "pysyn.declared_interpreter_release";
const OPERANDS: [&str; 2] = ["doc", "release"];
const DOC_WORD: &str = "declaration";

/// The construct of the one gap written where the member stands and is not read, and the gap's extent.
const NOT_READ: &str = "pysyn.declared_release_not_read";
const EXTENT: &str = "input";

/// The kind's declaration held to what this code writes: the two operands in order, `doc` with the one word.
fn held(kinds: &KindList) -> Result<(), Stop> {
    let decl = kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == KIND).ok_or(Stop)?;
    if !decl.operands.iter().map(|o| o.name.as_str()).eq(OPERANDS.iter().copied()) {
        return Err(Stop);
    }
    match decl.operands[0].words.as_deref() {
        Some([w]) if w == DOC_WORD => Ok(()),
        _ => Err(Stop),
    }
}

/// A release's form: split at its full stops, exactly three parts, each one or more ASCII digits.
pub fn three_numbers(text: &str) -> bool {
    let parts: Vec<&str> = text.split('.').collect();
    parts.len() == 3 && parts.iter().all(|x| !x.is_empty() && x.bytes().all(|b| b.is_ascii_digit()))
}

/// The step.
pub fn make(given: &Handed) -> Returned {
    let Input::Py(p) = given.input else { return Err(Stop) };
    held(given.kinds)?;
    let Ok(Value::Obj(members)) = json::parse_unique(&p.declaration_made) else { return Err(Stop) };
    let reason = match json::get(&members, MEMBER) {
        None => return Ok(Vec::new()),
        Some(Value::Str(release)) if three_numbers(release) && release.len() <= STRING_MAX_BYTES => {
            let values = vec![Value::Str(DOC_WORD.to_string()), Value::Str(release.clone())];
            return Ok(vec![Made { kind: KIND.to_string(), status: Status::Known, values }]);
        }
        Some(Value::Str(release)) if three_numbers(release) => "bound_exhausted",
        Some(_) => "unsupported",
    };
    let cap = (reason == "bound_exhausted").then_some(STRING_CAP);
    let field = format!("/{MEMBER}");
    let gap = modules::gap(NOT_READ, KIND, EXTENT, None, None, Some(&field), cap, reason, None);
    modules::finish(given.kinds, vec![gap])
}
