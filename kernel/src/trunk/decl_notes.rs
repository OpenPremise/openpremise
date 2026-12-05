//! The maker `decl_notes`: the entry's declaration step's notes as facts of the trunk's three kinds, one fact a note,
//! one fact a default entry and one fact where the step took a leading byte order mark off, from what the step gave
//! back with its notes (`PyInput.declaration_notes`, see trunk/declared_form.rs): the two lists, in their order, and
//! the boolean `leading_mark_removed`; and from nothing else.
//! - `trunk.decl_note`: operands in order `member` (text, identity), `note` (text, value, one of the closed words
//!   `default_taken`, `not_given`, `added`, `moved`, `not_carried`), `other_name` (text, value, nullable),
//!   `left_out_by_pattern` and `left_out_by_cap` (integers, value, nullable). Its id is made from the member's name.
//! - `trunk.decl_default`: operands in order `member` (text, identity), `place` (integer, identity, the entry's place
//!   in the list from 0) and `entry` (text, value).
//! - `trunk.decl_mark`: one operand, `place` (text, identity, not nullable, its one closed word `leading`). ONE FACT,
//!   `place` `leading`, where the step's boolean is true; none where it is false. It is written from the step's
//!   boolean alone: this maker does not look at the declaration's bytes or at any sum of them.
//!
//! THE KIND's OWN LINES (the kinds file's form gives a kind no member for one, so they stand here): A NULL in
//! `other_name`, `left_out_by_pattern` or `left_out_by_cap` MEANS THE NOTE's WORD DOES NOT USE THAT OPERAND, AND NEVER
//! "NOT KNOWN"; THIS MAKER NEVER WRITES A NOTE OR A DEFAULT ENTRY NOT KNOWN; a reader takes an operand only after it has
//! read the note's word. OF `trunk.decl_mark`: READ WHOLE, NO FACT OF THE KIND AND NO GAP THAT WITHHOLDS IT IS THE
//! READING "NO MARK WAS TAKEN OFF"; AN ANSWER READS THAT FROM NO FACT AND NO GAP, NEVER FROM FINDING NO FACT ALONE.
//!
//! The three identity-form stacks write no note; the step's Flask arm writes both lists, but no line of the facts
//! word hands this maker a Flask declaration today, so for the stacks it is handed it writes no fact of the first two
//! kinds, and one fact of the third exactly where the step took a mark off; it writes no gap, stands first in the
//! Python half's list and moves no gap's number. It reads the checked vocabulary list and what the input carries of the step's notes (the two lists and the boolean),
//! and nothing else: no entry, no step's facts, no file, no table, not the declaration's bytes. Its closed list of
//! stops, each a fault of ours that cannot be: a note list it does not hold (each note's word one of the five,
//! `other_name` given for `moved` alone, the two counts both or neither and for `default_taken` alone, no member
//! twice, since a note's id is made from its member alone; the step's arm holds its table so that no declaration can
//! raise it); either of the first two kinds not declared with exactly its operands
//! in their order, of their types, sorts and nullability; where the step took a mark off, `trunk.decl_mark` not
//! declared so, or its operand's closed words not exactly `leading` (a laid vocabulary without that kind stops nothing
//! where no mark was taken off); the driver handing it another stage's input.

use crate::eval::kinds::{KindDecl, KindList, OperandType, Sort};
use crate::json::Value;
use crate::trunk::step::{Handed, Input, Made, Returned, Status, Stop};

/// The three kinds made.
const NOTE_KIND: &str = "trunk.decl_note";
const DEFAULT_KIND: &str = "trunk.decl_default";
const MARK_KIND: &str = "trunk.decl_mark";

/// Each kind's operands in their order: name, type, sort, nullable.
const NOTE_OPERANDS: [(&str, OperandType, Sort, bool); 5] = [
    ("member", OperandType::String, Sort::Identity, false),
    ("note", OperandType::String, Sort::Value, false),
    ("other_name", OperandType::String, Sort::Value, true),
    ("left_out_by_pattern", OperandType::Integer, Sort::Value, true),
    ("left_out_by_cap", OperandType::Integer, Sort::Value, true),
];
const DEFAULT_OPERANDS: [(&str, OperandType, Sort, bool); 3] = [
    ("member", OperandType::String, Sort::Identity, false),
    ("place", OperandType::Integer, Sort::Identity, false),
    ("entry", OperandType::String, Sort::Value, false),
];
const MARK_OPERANDS: [(&str, OperandType, Sort, bool); 1] = [("place", OperandType::String, Sort::Identity, false)];
/// The mark's operand's one closed word.
const MARK_PLACE: &str = "leading";

/// The checked list's declaration of a kind, by its id.
fn decl<'k>(kinds: &'k KindList, id: &str) -> Option<&'k KindDecl> {
    kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == id)
}

/// The kind declared with exactly these operands, in this order; else the stop.
fn held(kinds: &KindList, id: &str, operands: &[(&str, OperandType, Sort, bool)]) -> Result<(), Stop> {
    let kind = decl(kinds, id).ok_or(Stop)?;
    let same = kind.operands.len() == operands.len()
        && kind
            .operands
            .iter()
            .zip(operands)
            .all(|(o, (name, ty, sort, nullable))| o.name == *name && o.ty == *ty && o.sort == *sort && o.nullable == *nullable);
    if same { Ok(()) } else { Err(Stop) }
}

/// `trunk.decl_mark` held as `held` holds a kind, and its operand's closed words exactly `leading`; else the stop.
fn held_mark(kinds: &KindList) -> Result<(), Stop> {
    held(kinds, MARK_KIND, &MARK_OPERANDS)?;
    let kind = decl(kinds, MARK_KIND).ok_or(Stop)?;
    match kind.operands.first().and_then(|o| o.words.as_deref()) {
        Some([w]) if w == MARK_PLACE => Ok(()),
        _ => Err(Stop),
    }
}

/// The notes held before any is written: each note's word one of the kind's five closed words; `other_name` given
/// for the word `moved` alone; the two counts both given or both null, and given for the word `default_taken`
/// alone; no member twice (a note's id is made from its member alone). A breach is this maker's stop, a fault of
/// ours: the step's arm holds its table so that no declaration can raise it.
fn held_notes(notes: &[crate::trunk::declared_form::Note]) -> Result<(), Stop> {
    for (i, n) in notes.iter().enumerate() {
        let word_ok = crate::trunk::declared_form::NOTE_WORDS.contains(&n.note);
        let other_ok = n.other_name.is_none() || n.note == "moved";
        let counts_ok = match (n.left_out_by_pattern, n.left_out_by_cap) {
            (None, None) => true,
            (Some(_), Some(_)) => n.note == "default_taken",
            _ => false,
        };
        let once = notes[..i].iter().all(|m| m.member != n.member);
        if !(word_ok && other_ok && counts_ok && once) {
            return Err(Stop);
        }
    }
    Ok(())
}

/// A count as the value form writes it, or null where the note's word does not use it.
fn count(n: Option<u64>) -> Value {
    n.map_or(Value::Null, |n| Value::Int(n.to_string()))
}

/// The maker's step, first in the Python half's list.
pub fn make(given: &Handed) -> Returned {
    let Input::Py(p) = given.input else { return Err(Stop) };
    held(given.kinds, NOTE_KIND, &NOTE_OPERANDS)?;
    held(given.kinds, DEFAULT_KIND, &DEFAULT_OPERANDS)?;
    let notes = &p.declaration_notes;
    held_notes(&notes.notes)?;
    let mut made = Vec::new();
    for n in &notes.notes {
        made.push(Made {
            kind: NOTE_KIND.to_string(),
            status: Status::Known,
            values: vec![
                Value::Str(n.member.clone()),
                Value::Str(n.note.to_string()),
                n.other_name.clone().map_or(Value::Null, Value::Str),
                count(n.left_out_by_pattern),
                count(n.left_out_by_cap),
            ],
        });
    }
    for d in &notes.default_entries {
        made.push(Made {
            kind: DEFAULT_KIND.to_string(),
            status: Status::Known,
            values: vec![Value::Str(d.member.clone()), Value::Int(d.place.to_string()), Value::Str(d.entry.clone())],
        });
    }
    // the mark's one fact, from the step's boolean alone; its kind is held only where the fact is to be written
    if notes.leading_mark_removed {
        held_mark(given.kinds)?;
        made.push(Made {
            kind: MARK_KIND.to_string(),
            status: Status::Known,
            values: vec![Value::Str(MARK_PLACE.to_string())],
        });
    }
    Ok(made)
}
