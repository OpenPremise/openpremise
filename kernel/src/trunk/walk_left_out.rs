//! The maker `walk_left_out`: at most one fact of `trunk.walk_left_out` a document, WHAT THE SNAPSHOT TOOL's WALK
//! LEFT OUT, as four counts read from the snapshot's one top-level member `walk_left_out` and from nothing else. The
//! kind has no identity operand, so the fact's id is its kind's alone. Its four operands are values, each a count, a
//! non-negative integer within the value form's own bound (eval/values.rs, `int_in_bounds`), in this order:
//! - `symlinks`: symbolic links the walk met and did not follow or list;
//! - `under_pycache`: regular files under a folder named `__pycache__` at any depth;
//! - `not_regular`: entries that are no regular file, no folder and no symbolic link;
//! - `folders_with_no_listed_file`: folders under which the walk listed no file at any depth (the tool's text
//!   defines it; a folder holding only left-out entries is one).
//!
//! THE KIND'S OWN SENTENCE (the kinds file's form gives a kind no member for one, so it stands here): these are the
//! counts the tool's walk says it passed over; it says nothing of what those entries hold; four zeros say the walk
//! passed over nothing of the four sorts, and nothing of sorts the tool does not count.
//!
//! THIS MAKER WALKS NO FOLDER AND COUNTS NOTHING ITSELF: the facts word hands it the member as read by the reader the
//! load itself uses (step.rs, `Member`), or not handed where the snapshot has no such member. The member's name and
//! form are the tool's part.
//!
//! NOT TOLD: where the member is not handed, or is not an object of exactly those four names, each a non-negative
//! integer within that bound, and no fifth name: no fact and exactly one gap of `trunk.walk_left_out_not_told`, extent input,
//! withholding `trunk.walk_left_out` alone; its reason `unread` where the member is not handed and `unsupported` where
//! it is not of its form. So a snapshot made by a tool that does not write the member reads NOT TOLD, and a line that
//! asks the four counts fails closed on it.
//!
//! A GAP OF THE INPUT'S EXTENT, as the listing's: this maker reads no file's tree and no fact of another maker, so it
//! calls neither `outcome::input_gap` nor `links::input_derived`. It reads the checked vocabulary list and the handed
//! member, and nothing else: no entry, no step's facts, no file, no table, no clock. It holds no state between calls
//! and gives no fact an id and no gap an index. Its closed list of stops, each a fault of ours that cannot be: its kind
//! not declared with exactly the four value operands of type integer, none nullable, in this order; its construct not
//! declared over its kind; the list holding not exactly one kind that carries a construct operand; the driver handing
//! it another stage's input.

use crate::eval::kinds::{ConstructKinds, KindDecl, KindList, OperandType, Sort};
use crate::json::Value;
use crate::trunk::step::{Handed, Input, Made, Member, Returned, Status, Stop};
use crate::trunk::table;

/// The kind made, its four operands in their order, and the gap construct written where the counts are not told.
const KIND: &str = "trunk.walk_left_out";
const OPERANDS: [&str; 4] = ["symlinks", "under_pycache", "not_regular", "folders_with_no_listed_file"];
const CONSTRUCT: &str = "trunk.walk_left_out_not_told";

/// The gap's extent: the whole input.
const EXTENT: &str = "input";

/// The gap kind's operands this code fills by their own names, beside the ones its construct operand's keys name.
const GAP_REASON_OPERAND: &str = "gap_reason";
const INDEX_OPERAND: &str = "index";
const LANGUAGE_OPERAND: &str = "language";

/// The language word of the Python half, the one half whose input holds the snapshot's member today.
const PYTHON: &str = "python";

/// The four counts in the kind's order, each as its canonical decimal, where the member is an object of exactly the
/// four names, each a non-negative integer within the value form's bound; else none. A count past that bound is no
/// fact: the evaluator's first pass would refuse a document that held it.
fn counts(member: &Value) -> Option<Vec<Value>> {
    let Value::Obj(m) = member else { return None };
    if m.len() != OPERANDS.len() || m.iter().any(|(k, _)| !OPERANDS.contains(&k.as_str())) {
        return None;
    }
    OPERANDS
        .iter()
        .map(|name| match crate::json::get(m, name) {
            Some(Value::Int(t)) if !t.starts_with('-') => t
                .parse::<u64>()
                .ok()
                .map(|n| n.to_string())
                .filter(|d| crate::eval::values::int_in_bounds(d))
                .map(Value::Int),
            _ => None,
        })
        .collect()
}

/// A complete named file inventory for import resolution and its framework consumers.
/// Empty directories have no file to select. The other three counters cover unnamed entries.
pub(crate) fn all_files_named(member: &Member) -> bool {
    let Member::Handed(value) = member else { return false };
    counts(value).is_some_and(|values| {
        OPERANDS.iter().zip(values).all(|(name, value)| {
            *name == "folders_with_no_listed_file" || matches!(value, Value::Int(n) if n == "0")
        })
    })
}

/// The checked list's declaration of a kind, by its id.
fn decl<'k>(kinds: &'k KindList, id: &str) -> Option<&'k KindDecl> {
    kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == id)
}

/// The one gap, its values in the gap kind's declared order, `index` the driver's.
fn gap(gap_kind: &KindDecl, reason: &str, language: &str) -> Made {
    let ops = &gap_kind.operands;
    let values = ops
        .iter()
        .filter(|o| o.name != INDEX_OPERAND)
        .map(|o| {
            if o.construct_kind_operand.is_some() && o.construct_extent_operand.is_some() {
                Value::Str(CONSTRUCT.to_string())
            } else if ops.iter().any(|c| c.construct_kind_operand.as_deref() == Some(o.name.as_str())) {
                Value::Str(KIND.to_string())
            } else if ops.iter().any(|c| c.construct_extent_operand.as_deref() == Some(o.name.as_str())) {
                Value::Str(EXTENT.to_string())
            } else if o.name == GAP_REASON_OPERAND {
                Value::Str(reason.to_string())
            } else if o.name == LANGUAGE_OPERAND {
                Value::Str(language.to_string())
            } else {
                Value::Null
            }
        })
        .collect();
    Made { kind: gap_kind.id.clone(), status: Status::Known, values }
}

/// The fact, or no fact and its one gap, from the handed member; `language` the calling half's word.
pub fn of_member(kinds: &KindList, member: &Member, language: &str) -> Returned {
    let kind = decl(kinds, KIND).ok_or(Stop)?;
    let declared = kind.operands.len() == OPERANDS.len()
        && kind.operands.iter().zip(OPERANDS).all(|(o, name)| {
            o.name == name && o.sort == Sort::Value && o.ty == OperandType::Integer && !o.nullable
        });
    if !declared {
        return Err(Stop);
    }
    let construct = kinds.files.iter().flat_map(|f| f.constructs.iter()).find(|c| c.id == CONSTRUCT).ok_or(Stop)?;
    if !matches!(&construct.kinds, ConstructKinds::List(ks) if ks.iter().any(|k| k == KIND)) {
        return Err(Stop);
    }
    let carrying: Vec<&KindDecl> =
        kinds.files.iter().flat_map(|f| f.kinds.iter()).filter(|k| table::carries_construct(k)).collect();
    let [gap_kind] = carrying.as_slice() else { return Err(Stop) };
    Ok(match member {
        Member::NotHanded => vec![gap(gap_kind, "unread", language)],
        Member::Handed(value) => match counts(value) {
            Some(values) => vec![Made { kind: KIND.to_string(), status: Status::Known, values }],
            None => vec![gap(gap_kind, "unsupported", language)],
        },
    })
}

/// The maker's step, in the Python half's list, directly after the listing's and before the pair's, which reads it.
pub fn make(given: &Handed) -> Returned {
    match given.input {
        Input::Py(p) => of_member(given.kinds, &p.walk_left_out, PYTHON),
        _ => Err(Stop),
    }
}
