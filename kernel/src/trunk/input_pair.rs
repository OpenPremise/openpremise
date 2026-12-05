//! The maker `input_pair`: at most one fact of `trunk.input_pair` a document, the PAIR of the input folder as listed
//! and the declaration handed beside it, in the form the entry's declaration step made of it (for the three
//! identity-form stacks the handed bytes after one leading byte order mark is taken off), as one text, so that no
//! rule can test the two apart. Its one operand
//! `pair_sha256` is a value, 64 lower-case hex characters; the kind has no identity operand, so the fact's id is its
//! kind's alone, as the listing's is.
//!
//! THE KIND'S OWN SENTENCE (the kinds file's form gives a kind no member for one, so it stands here): the folder as
//! listed and the declaration in its made form are this pair; it says bytes and paths and nothing of what either means;
//! NO FACT IS NO WORD.
//!
//! THE PAIR, to the byte: the sha256 of exactly these 130 bytes: the listing's sum as `trunk.input_listing` writes
//! it (the sha256 of the canonical list, 64 lower-case hex characters), one line feed, the sha256 of the declaration's
//! MADE FORM (`PyInput.declaration_made`, the bytes the entry's declaration step gave back and the second stage's
//! load was given; for the three identity-form stacks the handed bytes after one leading mark), 64 lower-case hex
//! characters, one line feed. NEITHER HALF IS AN OPERAND, so no rule can read a half from this fact. The declaration
//! is always the one handed beside the folder: nothing of the folder is looked at for it, and a file of the folder
//! named `declaration.json` is a listed file and no more.
//!
//! The list is made by the listing maker's own function (`input_listing::canonical_list`), called over the same
//! entries, so the two facts cannot part.
//!
//! THE PAIR IS WRITTEN ONLY FOR A FOLDER WHOSE WALK IS TOLD AND LEFT NOTHING OUT. The step comes after the walk's
//! (pysyn/mod.rs, `STEPS`: listing, walk, pair) and names it in its `reads`; it takes, from the facts made before it,
//! THE ONE FACT OF `trunk.walk_left_out` OR THE ONE GAP OF `trunk.walk_left_out_not_told` that the walk's maker wrote,
//! and it reads the snapshot's member nowhere: two readings of one member is how two makers part. Then, in this order:
//! - the canonical list cannot be made (the listing's five causes): no fact and exactly one gap of
//!   `trunk.input_pair_not_summed`, its reason the listing gap's own word for the same entries; never a guessed line,
//!   and no second gap whatever the walk says;
//! - the walk's fact known and all four of its counts 0: the pair, as above;
//! - the walk's fact known and a count above 0 (one or more of them): no fact and exactly one gap of
//!   `trunk.input_holds_entries_not_listed`, reason `incomplete_traversal`, `met_by` the walk's fact (its id by the one
//!   id function, `met_by_kind` its kind): the folder holds entries the walk passed over without listing, so the
//!   listed files are not the whole folder;
//! - no walk fact and the walk's gap: no fact and exactly one gap of `trunk.input_pair_not_summed`, its reason the
//!   walk's gap's own word (`unread` where the snapshot has no member, `unsupported` where it is not of its form).
//! So a document made over a snapshot of a tool that tells no walk HAS NO PAIR. Neither a walk fact nor its gap among
//! the facts made (or more than one of them) is a fault of ours and the step's stop, never a pair.
//! Each gap is of extent input and withholds `trunk.input_pair` alone; the listing fact is true of the folder with or
//! without a declaration or a walk, so no gap withholds anything of the listing. The declaration is always handed on
//! the Python line (the type holds its bytes), so "no declaration handed" is no state of this input; a later half
//! whose input can lack one writes the standing gap with the reason `unread`.
//!
//! A GAP OF THE INPUT'S EXTENT, as the listing's: this maker reads no file's tree, so it calls neither
//! `outcome::input_gap` nor `links::input_derived`. It reads the checked vocabulary list, the entries, the
//! declaration's bytes and the walk's one fact or gap among the facts made, and nothing else: no other step's facts,
//! no file, no table, no clock. It holds no state between calls and gives no fact an id and no gap an index (the walk
//! fact's id it writes in `met_by` is the one id function's, the id the driver gives that fact). Its closed list of
//! stops, each a fault of ours that cannot be: its kind not declared with exactly the one value operand `pair_sha256`;
//! either of its two constructs not declared over its kind; the list holding not exactly one kind that carries a
//! construct operand, or that kind's construct operand naming no ground operand whose kind operand stands; the driver
//! handing it another stage's input; the entries not handed (step.rs, `Entries`); not exactly one walk fact or walk
//! gap among the facts made, or a walk fact not known, not of four counts, or not of integers.

use crate::eval::kinds::{ConstructKinds, KindDecl, KindList, Sort};
use crate::json::Value;
use crate::sha256;
use crate::trunk::input_listing::canonical_list;
use crate::trunk::step::{fact_id, Entries, Handed, Input, Listed, Made, Returned, Status, Stop};
use crate::trunk::table;

/// The kind made, its one operand, and the gap construct written where there is no pair: for the listing's causes
/// and for a walk that is not told.
const KIND: &str = "trunk.input_pair";
const OPERAND: &str = "pair_sha256";
const CONSTRUCT: &str = "trunk.input_pair_not_summed";

/// The gap construct written where the walk is told and a count is above 0, and its reason.
const LEFT_OUT: &str = "trunk.input_holds_entries_not_listed";
const INCOMPLETE: &str = "incomplete_traversal";

/// What the walk's maker writes (walk_left_out.rs): its kind, of four counts, and its construct.
const WALK_KIND: &str = "trunk.walk_left_out";
const WALK_COUNTS: usize = 4;
const WALK_CONSTRUCT: &str = "trunk.walk_left_out_not_told";

/// The gap's extent: the whole input.
const EXTENT: &str = "input";

/// The gap kind's operands this code fills by their own names, beside the ones its construct operand's keys name.
const GAP_REASON_OPERAND: &str = "gap_reason";
const INDEX_OPERAND: &str = "index";
const LANGUAGE_OPERAND: &str = "language";

/// The language word of the Python half, the one half whose input holds the snapshot's entries today.
const PYTHON: &str = "python";

/// The pair's 130 bytes: the listing's sum, a line feed, the declaration's sha256, a line feed.
fn pair_text(list: &[u8], declaration: &[u8]) -> Vec<u8> {
    let mut text = Vec::with_capacity(130);
    text.extend_from_slice(sha256::hex(list).as_bytes());
    text.push(b'\n');
    text.extend_from_slice(sha256::hex(declaration).as_bytes());
    text.push(b'\n');
    text
}

/// The checked list's declaration of a kind, by its id.
fn decl<'k>(kinds: &'k KindList, id: &str) -> Option<&'k KindDecl> {
    kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == id)
}

/// The one gap of `construct`, its values in the gap kind's declared order, `index` the driver's; `ground` the met_by
/// fact's kind and id where the gap names one, else both null.
fn gap(gap_kind: &KindDecl, construct: &str, reason: &str, language: &str, ground: Option<(&str, &str)>) -> Made {
    let ops = &gap_kind.operands;
    let named = ops.iter().find(|o| o.construct_kind_operand.is_some() && o.construct_extent_operand.is_some());
    let ground_op = named.and_then(|o| o.construct_ground_operand.as_deref());
    let ground_kind_op = ground_op.and_then(|g| ops.iter().find(|o| o.name == g)).and_then(|o| o.kind_operand.as_deref());
    let values = ops
        .iter()
        .filter(|o| o.name != INDEX_OPERAND)
        .map(|o| {
            if o.construct_kind_operand.is_some() && o.construct_extent_operand.is_some() {
                Value::Str(construct.to_string())
            } else if ops.iter().any(|c| c.construct_kind_operand.as_deref() == Some(o.name.as_str())) {
                Value::Str(KIND.to_string())
            } else if ops.iter().any(|c| c.construct_extent_operand.as_deref() == Some(o.name.as_str())) {
                Value::Str(EXTENT.to_string())
            } else if o.name == GAP_REASON_OPERAND {
                Value::Str(reason.to_string())
            } else if o.name == LANGUAGE_OPERAND {
                Value::Str(language.to_string())
            } else if let (Some((kind, _)), Some(k)) = (ground, ground_kind_op)
                && o.name == k
            {
                Value::Str(kind.to_string())
            } else if let (Some((_, id)), Some(g)) = (ground, ground_op)
                && o.name == g
            {
                Value::Str(id.to_string())
            } else {
                Value::Null
            }
        })
        .collect();
    Made { kind: gap_kind.id.clone(), status: Status::Known, values }
}

/// What the walk's maker wrote, as this maker reads it from the facts made.
enum Walk {
    /// Its fact, known, every count 0.
    Nothing,
    /// Its fact, known, a count above 0.
    LeftOut,
    /// No fact and its gap, with that gap's own reason word.
    NotTold(String),
}

/// The one fact or the one gap of the walk's maker among the facts made; anything else is the step's stop.
fn walk(gap_kind: &KindDecl, made: &[Made]) -> Result<Walk, Stop> {
    let names: Vec<&str> = gap_kind.operands.iter().filter(|o| o.name != INDEX_OPERAND).map(|o| o.name.as_str()).collect();
    let construct_at = gap_kind
        .operands
        .iter()
        .filter(|o| o.name != INDEX_OPERAND)
        .position(|o| o.construct_kind_operand.is_some() && o.construct_extent_operand.is_some())
        .ok_or(Stop)?;
    let reason_at = names.iter().position(|n| *n == GAP_REASON_OPERAND).ok_or(Stop)?;
    let facts: Vec<&Made> = made.iter().filter(|m| m.kind == WALK_KIND).collect();
    let gaps: Vec<&Made> = made
        .iter()
        .filter(|m| m.kind == gap_kind.id && m.values.get(construct_at).and_then(Value::as_str) == Some(WALK_CONSTRUCT))
        .collect();
    match (facts.as_slice(), gaps.as_slice()) {
        ([f], []) => {
            if f.status != Status::Known || f.values.len() != WALK_COUNTS {
                return Err(Stop);
            }
            let mut above = false;
            for v in &f.values {
                match v {
                    Value::Int(t) if t == "0" => {}
                    Value::Int(_) => above = true,
                    _ => return Err(Stop),
                }
            }
            Ok(if above { Walk::LeftOut } else { Walk::Nothing })
        }
        ([], [g]) => match g.values.get(reason_at).and_then(Value::as_str) {
            Some(reason) => Ok(Walk::NotTold(reason.to_string())),
            None => Err(Stop),
        },
        _ => Err(Stop),
    }
}

/// The fact, or no fact and its one gap, from the entries, the declaration's bytes and the facts made before it (the
/// walk's one fact or gap among them); `language` the calling half's word.
pub fn of_entries(kinds: &KindList, entries: &[Listed], declaration: &[u8], made: &[Made], language: &str) -> Returned {
    let kind = decl(kinds, KIND).ok_or(Stop)?;
    match kind.operands.as_slice() {
        [o] if o.name == OPERAND && o.sort == Sort::Value && !o.nullable => {}
        _ => return Err(Stop),
    }
    for id in [CONSTRUCT, LEFT_OUT] {
        let construct = kinds.files.iter().flat_map(|f| f.constructs.iter()).find(|c| c.id == id).ok_or(Stop)?;
        if !matches!(&construct.kinds, ConstructKinds::List(ks) if ks.iter().any(|k| k == KIND)) {
            return Err(Stop);
        }
    }
    let carrying: Vec<&KindDecl> =
        kinds.files.iter().flat_map(|f| f.kinds.iter()).filter(|k| table::carries_construct(k)).collect();
    let [gap_kind] = carrying.as_slice() else { return Err(Stop) };
    let ground_named = gap_kind
        .operands
        .iter()
        .find(|o| o.construct_kind_operand.is_some() && o.construct_extent_operand.is_some())
        .and_then(|o| o.construct_ground_operand.as_deref())
        .and_then(|g| gap_kind.operands.iter().find(|o| o.name == g))
        .is_some_and(|o| o.kind_operand.is_some());
    if !ground_named {
        return Err(Stop);
    }
    let walk = walk(gap_kind, made)?;
    let list = match canonical_list(entries) {
        Ok(list) => list,
        Err(reason) => return Ok(vec![gap(gap_kind, CONSTRUCT, reason, language, None)]),
    };
    Ok(match walk {
        Walk::Nothing => vec![Made {
            kind: KIND.to_string(),
            status: Status::Known,
            values: vec![Value::Str(sha256::hex(&pair_text(&list, declaration)))],
        }],
        Walk::LeftOut => {
            let id = fact_id(kinds, WALK_KIND, &[])?;
            vec![gap(gap_kind, LEFT_OUT, INCOMPLETE, language, Some((WALK_KIND, &id)))]
        }
        Walk::NotTold(reason) => vec![gap(gap_kind, CONSTRUCT, &reason, language, None)],
    })
}

/// The maker's step, in the Python half's list, directly after the walk's, which it reads.
pub fn make(given: &Handed) -> Returned {
    match given.input {
        Input::Py(p) => match &p.entries {
            Entries::Handed(entries) => of_entries(given.kinds, entries, &p.declaration_made, given.made, PYTHON),
            Entries::NotHanded => Err(Stop),
        },
        _ => Err(Stop),
    }
}
