//! The maker `conditional`: one fact of `pysyn.conditional_expression` at every conditional expression's node
//! (`IfExp`) of each file's tree, wherever it stands: its path and node, its four places, and `test`, the node fact
//! of its test. It decides nothing and writes nothing else of the expression. It writes no comparison fact: the
//! shape maker writes the comparison kind's fact for the test as it stands, and names the test's node, so that the
//! node fact `test` names stands.
//!
//! A GAP OF THE INPUT'S EXTENT, AND A FILE WITH NO TREE TO READ. The kind is on the outcome maker's list
//! (outcome.rs, `WITHHELD`), directly after the comparison's, so it reads the rule for a gap of the input's extent
//! as a maker of a listed kind does (outcome.rs, `input_gap`): where such a gap stands, this maker writes nothing,
//! no fact and no gap, and the outcome maker's gap for the kind, of the input's extent, stands. A file with no tree
//! to read gives no fact of this maker, and the outcome maker's gap for the kind, of the file's extent, stands: a
//! file under a gap of extent file for its path that withholds THIS MAKER's OWN KIND gives no fact. A gap withholds
//! the kind it names, at its extent, and no other kind: a file gap that names another kind (the depth cap's, which
//! withholds the enclosure kind for a file with a node past the depth) leaves this maker's facts of the file written.
//!
//! It reads each file's tree through the second stage's accessors, the checked vocabulary list and the gaps made
//! before it, and nothing else: no file, no clock, no table. It holds no state between calls, gives no fact an id
//! and no gap an index. Its facts follow the files' order and, in a file, the node index's order. It writes no gap
//! of its own, so no gap's number moves by it; it stands before the receiver-write and package makers, the last
//! entries of the step list. Its closed list of stops, each a fault of ours that cannot be: its kind or
//! the gap kind not declared with the operands this code writes; a conditional expression with no test or no place;
//! a count that does not fit its type; the driver handing it another stage's input.

use super::{node_index, outcome};
use crate::eval::kinds::{KindDecl, KindList};
use crate::json::Value;
use crate::k2::tree::Tree;
use crate::k2::NodeId;
use crate::trunk::step::{self, Handed, Input, Made, Returned, Status, Stop};

/// The kind made, with its operands in the declared order.
const KIND: &str = "pysyn.conditional_expression";
const OPERANDS: [&str; 7] = ["path", "node", "line", "col", "end_line", "end_col", "test"];

/// The kind `test` names, and the gap kind.
const NODE: &str = "syn.node";
const GAP_KIND: &str = "syn.gap";

fn declared<'k>(kinds: &'k KindList, kind: &str) -> Result<&'k KindDecl, Stop> {
    kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == kind).ok_or(Stop)
}

fn int(v: u32) -> Value {
    Value::Int(format!("{v}"))
}

/// The step.
pub fn make(given: &Handed) -> Returned {
    let Input::Py(p) = given.input else { return Err(Stop) };
    // under a gap of the input's extent of the outcome maker's rows, which withholds this kind for every file:
    // nothing, the outcome maker's gap for the kind carrying it
    if outcome::input_gap(given.kinds, given.made).is_some() {
        return Ok(Vec::new());
    }
    let decl = declared(given.kinds, KIND)?;
    if !decl.operands.iter().map(|o| o.name.as_str()).eq(OPERANDS.iter().copied()) {
        return Err(Stop);
    }
    // the gap kind's operands as a step returns them, `index` left out
    let gap: Vec<&str> =
        declared(given.kinds, GAP_KIND)?.operands.iter().map(|o| o.name.as_str()).filter(|o| *o != "index").collect();
    let at = |name: &str| gap.iter().position(|o| *o == name).ok_or(Stop);
    let (kind_at, extent_at, path_at) = (at("withholds_kind")?, at("extent")?, at("withholds_path")?);
    let text = |m: &'_ Made, i: usize| m.values.get(i).and_then(Value::as_str).map(str::to_string);
    // the paths under a gap of extent file that withholds this maker's own kind, and no other gap's
    let no_tree: Vec<String> = given
        .made
        .iter()
        .filter(|m| m.kind == GAP_KIND && text(m, extent_at).as_deref() == Some("file"))
        .filter(|m| text(m, kind_at).as_deref() == Some(KIND))
        .filter_map(|m| text(m, path_at))
        .collect();
    let mut out = Vec::new();
    for (path, id) in p.loaded.view.trees.iter() {
        let Some(tree) = p.loaded.arenas.get(id) else { continue };
        if no_tree.iter().any(|x| x == path) {
            continue;
        }
        file(given.kinds, path, tree, &mut out)?;
    }
    Ok(out)
}

/// One file's facts, in the node index's order.
fn file(kinds: &KindList, path: &str, t: &Tree, out: &mut Vec<Made>) -> Result<(), Stop> {
    let index = node_index::number(t).ok_or(Stop)?;
    let mut order: Vec<(u32, NodeId)> = index.iter().map(|(a, ix)| (*ix, NodeId(*a))).collect();
    order.sort();
    for (ix, n) in order {
        if t.ty(n) != "IfExp" {
            continue;
        }
        let test = t.node(n, "test").ok_or(Stop)?;
        let test_ix = index.get(&test.0).copied().ok_or(Stop)?;
        let place = t.pos(n).ok_or(Stop)?;
        let test_id = step::fact_id(kinds, NODE, &[Value::Str(path.to_string()), int(test_ix)])?;
        let mut values = vec![Value::Str(path.to_string()), int(ix)];
        values.extend(place.iter().map(|x| Value::Int(format!("{x}"))));
        values.push(Value::Str(test_id));
        out.push(Made { kind: KIND.to_string(), status: Status::Known, values });
    }
    Ok(())
}
