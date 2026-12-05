//! The maker `package_imported_unread`: one fact of `pysyn.package_imported_unread` a package a document, naming each
//! package the application imports and nobody read. Its identity `package` is the first part of the absolute module
//! a KNOWN import target outside the input names; its one value `imports` is the count of those targets, in every
//! file and every scope (an import in a def or under a try is written and counts).
//!
//! THE KIND'S OWN SENTENCE (the kinds file's form gives a kind no member for one, so it stands here): a fact names a
//! package that a read file imports and that is no file of the input; it judges nothing, and reads no table, so the
//! interpreter's own library's modules are named with the rest (which names an answer leaves out is the reader's of
//! the fact). NO FACT IS NO WORD.
//!
//! THE LIST SAYS ITSELF THAT IT IS NOT WHOLE. Where any import target of the document is not known, under whatever
//! construct, the target may be of any package, so the list is not whole: this maker writes its facts for the
//! targets that are known, as where the list is whole, AND ONE gap of `packages_imported_not_whole`, of the input's
//! extent, withholding this kind alone; `met_by` the first import target not known in the order the targets were
//! made; its reason the one gap that names that target, its own word, or `unread` where none or more than one does.
//! The gap whose reason is copied gives its cap with it: a bound passed is named on every gap that says so.
//! Where no target stands not known and a gap withholds import targets at an extent wider than one fact (an import
//! by a call), the list is not whole either: the same one gap, its reason that gap's own word (the first such
//! gap's) and its ground THAT GAP: a gap has no id a maker can form, so the ground is written as the gap kind with
//! the reference null, as a derived gap's is (links.rs, `ground_of`). One gap a document at most. The known facts stand beside the gap: the list names what it has
//! and says that it is not whole. A line that prints the list reads the gap; no deciding line asks the list.
//!
//! WHAT IT READS. The import-target facts alone (imports.rs), and the gaps among the facts made, for the rule of a
//! gap of the input's extent and for the gap above. A target not known names none; a target inside the input names
//! none. A relative import names none: by the import target's rules it never reads known and outside the input. By
//! the same rules an import that goes through the application's own unread file, or names a module of the input that
//! is not in the folder, has no known target, so no fact of this kind names a module of the input: by construction.
//!
//! A GAP OF THE INPUT'S EXTENT. The kind is on the outcome maker's list (outcome.rs, `WITHHELD`), so it reads the
//! rule as a maker of a listed kind does (`input_gap`): where such a gap stands, this maker writes nothing, and the
//! outcome maker's gap for the kind stands. Its own gap is of none of the outcome maker's rows (`input_gap` reads a
//! row's construct, reason and an outcome fact as the ground), so it silences no maker; and as the last entry no
//! maker reads it.
//!
//! Its facts follow the order in which each package is first named, and its one gap comes after them. It holds no
//! state between calls, gives no fact an id and no gap an index, reads no file, no table and no clock. It is the last
//! entry of the step list, so that its gap is numbered after every other gap and no fact or gap made before it
//! moves. Its closed list of stops, each a fault of ours that cannot be: its kind or the gap kind not declared with
//! the operands this code writes, in this order; a target's identity that the id function refuses; a count that does
//! not fit its type; the driver handing it another stage's input.

use super::modules::{count, finish, gap, val, Draft};
use super::outcome;
use crate::eval::kinds::{KindList, Sort};
use crate::json::Value;
use crate::trunk::step::{self, Handed, Input, Made, Returned, Status, Stop};

const KIND: &str = "pysyn.package_imported_unread";
const IMPORT_TARGET: &str = "syn.import_target";
const GAP: &str = "syn.gap";
const NOT_WHOLE: &str = "pysyn.packages_imported_not_whole";

fn text<'a>(kinds: &KindList, f: &'a Made, name: &str) -> Option<&'a str> {
    val(kinds, f, name).and_then(Value::as_str)
}

/// The id the driver gives a made fact, from its identity operands by the one id function.
fn id_of(kinds: &KindList, f: &Made) -> Result<String, Stop> {
    let decl = kinds.files.iter().flat_map(|k| k.kinds.iter()).find(|k| k.id == f.kind).ok_or(Stop)?;
    let identity: Vec<Value> = decl
        .operands
        .iter()
        .filter(|o| o.sort == Sort::Identity)
        .map(|o| val(kinds, f, &o.name).cloned().unwrap_or(Value::Null))
        .collect();
    step::fact_id(kinds, &f.kind, &identity)
}

/// The one gap that says the list is not whole, where it is not: its reason and its ground (the first import target
/// not known, by its id), or, where no target stands not known, the first gap that withholds import targets at an
/// extent wider than one fact, its reason that gap's and its ground that gap, which the caller writes by its kind
/// alone (no id is returned for it). None where the list is whole.
fn not_whole(kinds: &KindList, made: &[Made]) -> Result<Option<(String, Option<String>, Option<String>)>, Stop> {
    let gaps: Vec<&Made> = made.iter().filter(|g| g.kind == GAP).collect();
    if let Some(t) = made.iter().find(|f| f.kind == IMPORT_TARGET && f.status != Status::Known) {
        let id = id_of(kinds, t)?;
        let naming: Vec<&&Made> = gaps.iter().filter(|g| text(kinds, g, "withholds_fact") == Some(id.as_str())).collect();
        // the reason and the cap are one gap's, together: where no one gap names the target, `unread` and no cap
        let (reason, cap) = match naming.as_slice() {
            [one] => (text(kinds, one, "gap_reason").unwrap_or("unread"), text(kinds, one, "cap").map(str::to_string)),
            _ => ("unread", None),
        };
        return Ok(Some((reason.to_string(), cap, Some(id))));
    }
    Ok(gaps
        .iter()
        .find(|g| text(kinds, g, "withholds_kind") == Some(IMPORT_TARGET) && text(kinds, g, "extent").is_some_and(|e| e != "fact"))
        .map(|g| (text(kinds, g, "gap_reason").unwrap_or("unread").to_string(), text(kinds, g, "cap").map(str::to_string), None)))
}

/// The step.
pub fn make(given: &Handed) -> Returned {
    let Input::Py(_) = given.input else { return Err(Stop) };
    let kinds = given.kinds;
    // under a gap of the input's extent of the outcome maker's rows, which withholds this kind: nothing, the outcome
    // maker's gap for the kind carrying it
    if outcome::input_gap(kinds, given.made).is_some() {
        return Ok(Vec::new());
    }
    let mut packages: Vec<(String, usize)> = Vec::new();
    for t in given.made.iter().filter(|f| f.kind == IMPORT_TARGET && f.status == Status::Known) {
        if !matches!(val(kinds, t, "outside_input"), Some(Value::Bool(true))) {
            continue;
        }
        let Some(first) = val(kinds, t, "module").and_then(Value::as_str).and_then(|m| m.split('.').next()) else { continue };
        if first.is_empty() {
            continue;
        }
        match packages.iter_mut().find(|(p, _)| p == first) {
            Some((_, n)) => *n += 1,
            None => packages.push((first.to_string(), 1)),
        }
    }
    let mut out = Vec::with_capacity(packages.len());
    for (p, n) in packages {
        out.push(Draft { kind: KIND, status: Status::Known, values: vec![("package", Value::Str(p)), ("imports", count(n)?)] });
    }
    // the list not whole: the one gap, after the known facts
    if let Some((reason, cap, met)) = not_whole(kinds, given.made)? {
        // the ground's kind: the import target not known, named by its id below; or, where none stands not known, the
        // gap that withholds the targets, which has no id a maker can form: its kind, the reference null
        let ground = if met.is_some() { IMPORT_TARGET } else { GAP };
        let mut g = gap(NOT_WHOLE, KIND, "input", None, None, None, cap.as_deref(), &reason, Some(ground));
        if let Some(at) = met {
            for (k, v) in g.values.iter_mut() {
                if *k == "met_by" {
                    *v = Value::Str(at.clone());
                }
            }
        }
        out.push(g);
    }
    finish(kinds, out)
}
