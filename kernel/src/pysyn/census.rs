//! The binding count's maker, at the fifth step: from the binding facts the first step made and the gaps handed, for
//! each scope and name, one count fact, or nothing where a gap withholds the bindings of that scope or that name. A
//! count, one pass: it takes the binding facts as handed and walks them once, in the order they were made, and its
//! count facts follow the order in which each scope and name first appears among them. It writes no gap of its own
//! but one: where the bindings of a key are withheld, their gap stands in the count's place, and the driver's
//! finished document holds no binding there either; but under a gap of the input's extent of the outcome maker's
//! rows no binding is written at all, and it writes no count and one gap of that extent for the kind (links.rs,
//! `input_derived`), never silence.
//!
//! `count` is the number of the key's binding facts; `constructs` the number of distinct constructs among them;
//! `in_conditional` the number of them that sit, inside the scope, under a part of a construct that the construct
//! can complete normally without having run, as the one function of what binds a name gives it for each form.
//!
//! THE KIND's MEANING. A count is KNOWN with its three numbers, or NOT KNOWN with one gap of extent fact naming it,
//! derived (links.rs, `derived`) from the gap that withholds an entry of its key whole; there is no third state. So
//! where an entry of the key is a binding fact not known, its scope that of the form at its node, the count is
//! written not known, its three numbers null, with one gap: its construct and reason the covering gap's, its place
//! that gap's own place, from the first such entry in the order made. A fault of ours is the step's stop, never a
//! count: an entry not known that no gap withholds whole, or whose gap's construct does not list the count's kind
//! (no gap the document's check would refuse is written); a binding fact, known or not, with no form at its node by
//! the one function of binding forms (its path no tree of the view, or its node no integer, among them); a known
//! binding fact with no scope or no name.
//!
//! THE COUNT's NAME. A count's `name` is the binding's `name`, the rewritten one: a name of the private form inside a
//! class is counted under the name as the compiler rewrites it, never as written.

use super::binding_forms;
use super::bindings::{gap_kind, kind, loaded, made, scope_ref, text, value};
use super::fact_index::Index;
use super::links;
use std::collections::HashMap;
use super::node_index;
use crate::eval::kinds::{ConstructKinds, KindList};
use crate::json::{self, Value};
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

const BINDING: &str = "syn.binding";
const COUNT: &str = "syn.binding_count";
const SCOPE: &str = "syn.scope";

/// One key's tally, in one pass over the binding facts. `path` is the identity operand of the key's first binding
/// fact: the file whose scope the key's scope is, as every binding fact of a scope is of that scope's file.
struct Tally {
    scope: Value,
    path: Option<String>,
    scope_key: Vec<u8>,
    name: String,
    count: usize,
    constructs: Vec<String>,
    in_conditional: usize,
}

/// A count or a number as an integer value.
fn int(n: usize) -> Value {
    Value::Int(n.to_string())
}

/// Whether a known gap withholds the bindings of a key: the whole input, the key's file, the key's scope, or that one
/// name at that scope. A gap of extent fact withholds no key: the fact it covers is written not known. An extent
/// this half does not reach withholds the key, on the strict side.
/// A key's scope is of a file where the key's binding facts' `path`, their identity operand, is that file's path.
/// THE ONE TEST of "the bindings of this key are withheld": the count maker asks it before it writes a count, and a
/// maker that reads the absence of a count asks it before it reads that absence as "binds none".
pub(super) fn withheld(kinds: &KindList, gaps: &[(String, &Made)], scope_key: &[u8], path: Option<&str>, name: &str) -> bool {
    gaps.iter().any(|(extent, g)| match extent.as_str() {
        "fact" => false,
        "name_in_scope" => {
            value(kinds, g, "withholds_scope").is_some_and(|s| json::ordered(s) == scope_key)
                && text(kinds, g, "withholds_name") == Some(name)
        }
        "scope" => value(kinds, g, "withholds_scope").is_some_and(|s| json::ordered(s) == scope_key),
        "file" | "module" => text(kinds, g, "withholds_path").is_some_and(|p| path == Some(p)),
        _ => true,
    })
}

/// The known gaps that withhold the binding kind, each with its extent, for `withheld`. The gap kind's operands that
/// carry a construct's withheld kind and extent are read from its declaration; a declaration without them is a fault
/// of ours and the step's stop, never a list that reads no gap.
pub(super) fn binding_gaps<'m>(kinds: &KindList, handed: &'m [Made]) -> Result<Vec<(String, &'m Made)>, Stop> {
    let gap_kind = gap_kind(kinds)?;
    let (kind_operand, extent_operand) = gap_kind
        .operands
        .iter()
        .find_map(|o| o.construct_kind_operand.clone().zip(o.construct_extent_operand.clone()))
        .ok_or(Stop)?;
    Ok(handed
        .iter()
        .filter(|m| m.kind == gap_kind.id && m.status == Status::Known)
        .filter(|m| text(kinds, m, &kind_operand) == Some(BINDING))
        .filter_map(|m| text(kinds, m, &extent_operand).map(|e| (e.to_string(), m)))
        .collect())
}

/// Whether a construct's line lists a kind among the kinds it withholds: a line whose kinds are every kind lists it;
/// a line that is a list lists it where the kind's id stands in the list. A construct no handed file declares lists
/// none.
fn lists(kinds: &KindList, construct: &str, kind: &str) -> bool {
    kinds.files.iter().flat_map(|f| f.constructs.iter()).find(|c| c.id == construct).is_some_and(|c| match &c.kinds {
        ConstructKinds::Every => true,
        ConstructKinds::List(ws) => ws.iter().any(|w| w == kind),
    })
}

/// THE ENTRY: the count facts.
pub fn census(h: &Handed<'_>) -> Returned {
    let input = loaded(h)?;
    let kinds = h.kinds;
    let count_kind = kind(kinds, COUNT)?;
    // a list with no gap kind is the step's stop, before anything is read
    gap_kind(kinds)?;
    // under a gap of the input's extent of the outcome maker's rows: no count and one gap for the kind
    if let Some(g) = links::input_derived(kinds, h.made, COUNT).map_err(links::stop)? {
        return Ok(vec![g]);
    }
    // the known gaps that withhold the binding kind, each with its extent
    let gaps = binding_gaps(kinds, h.made)?;
    let scope_kind = kind(kinds, SCOPE)?;
    // the part each form of each file sits under, by its node, from the one function over that file's tree; and the
    // scope it binds in, which a binding fact not known does not write (its operands of sort value are null)
    let mut conditional: Vec<(String, Vec<(String, bool)>)> = Vec::new();
    let mut scope_of_form: Vec<(String, String, Value)> = Vec::new();
    for (path, tree_id) in input.view.trees.iter() {
        if let Some(tree) = input.arenas.get(tree_id) {
            let package_init = path.rsplit('/').next() == Some("__init__.py");
            let forms = binding_forms::binding_forms(tree, package_init);
            // a binding fact writes its node as the one pre-order index (node_index.rs), not the arena number
            let index = node_index::number(tree).ok_or(Stop)?;
            let mut at = Vec::new();
            for f in &forms {
                let node = index.get(&f.node.0).ok_or(Stop)?.to_string();
                scope_of_form.push((path.clone(), node.clone(), scope_ref(kinds, scope_kind, path, &index, f.scope)?));
                at.push((node, f.in_conditional));
            }
            conditional.push((path.clone(), at));
        }
    }
    // the gap kind's keys, and the handed facts read with their ids, for the gap that covers an entry not known
    let gap = links::gap_kind(kinds).map_err(links::stop)?;
    let keys = links::gap_keys(gap).map_err(links::stop)?;
    let all = links::read_handed(h).map_err(links::stop)?;
    // the one index over the facts read, built once for the step (fact_index.rs)
    let ix = Index::new(&all, &gap.id, &keys);
    let in_conditional_of = |path: Option<&str>, node: Option<&Value>| -> Option<bool> {
        let node = match node {
            Some(Value::Int(n)) => n,
            _ => return None,
        };
        conditional
            .iter()
            .find(|(p, _)| Some(p.as_str()) == path)
            .and_then(|(_, fs)| fs.iter().find(|(n, _)| n == node).map(|(_, c)| *c))
    };
    // one pass over the binding facts as handed
    let mut tallies: Vec<Tally> = Vec::new();
    // each tally's place by its scope's key and its name: `tallies.iter().position` (base census.rs:179) by a map,
    // a key inserted only where none stands, so its place is the first and the one
    let mut tally_at: HashMap<(Vec<u8>, String), usize> = HashMap::new();
    // each entry not known, in the order made: its form's scope and the gap that withholds it whole
    let mut unknown: Vec<(Vec<u8>, &links::Read<'_>)> = Vec::new();
    for (b, read) in h.made.iter().zip(all.iter()).filter(|(m, _)| m.kind == BINDING) {
        if b.status != Status::Known {
            // an entry not known: its scope by its form's node, its name not written, so it may be an entry of
            // every key of that scope; no form at its node is two functions of ours parting, the step's stop
            let (path, node) = (text(kinds, b, "path"), value(kinds, b, "node"));
            let Some((_, _, s)) = scope_of_form.iter().find(|(p, n, _)| {
                Some(p.as_str()) == path && matches!(node, Some(Value::Int(x)) if x == n)
            }) else {
                return Err(Stop);
            };
            // its gap: the one that withholds it whole, whose construct's line lists the count's kind; with none,
            // the step's stop, whether or not a key of that scope is tallied
            let Some(g) = ix.gap_of(&keys, read.id()) else { return Err(Stop) };
            if !g.text(keys.construct).is_some_and(|c| lists(kinds, c, COUNT)) {
                return Err(Stop);
            }
            unknown.push((json::ordered(s), g));
            continue;
        }
        // a known binding fact with no scope or no name: no maker of ours writes one, the step's stop
        let Some(scope) = value(kinds, b, "scope").cloned() else { return Err(Stop) };
        let scope_key = json::ordered(&scope);
        let Some(name) = text(kinds, b, "name").map(str::to_string) else { return Err(Stop) };
        // a known binding fact with no form at its node: two functions of ours part, the step's stop
        let Some(cond) = in_conditional_of(text(kinds, b, "path"), value(kinds, b, "node")) else { return Err(Stop) };
        let i = match tally_at.get(&(scope_key.clone(), name.clone())).copied() {
            Some(i) => i,
            None => {
                tally_at.insert((scope_key.clone(), name.clone()), tallies.len());
                tallies.push(Tally {
                    scope,
                    path: text(kinds, b, "path").map(str::to_string),
                    scope_key,
                    name,
                    count: 0,
                    constructs: Vec::new(),
                    in_conditional: 0,
                });
                tallies.len().saturating_sub(1)
            }
        };
        if let Some(t) = tallies.get_mut(i) {
            t.count += 1;
            if let Some(c) = text(kinds, b, "construct") {
                if !t.constructs.iter().any(|x| x == c) {
                    t.constructs.push(c.to_string());
                }
            }
            if cond {
                t.in_conditional += 1;
            }
        }
    }
    let mut out = Vec::new();
    let mut count_gaps = Vec::new();
    for t in tallies {
        if withheld(kinds, &gaps, &t.scope_key, t.path.as_deref(), &t.name) {
            continue;
        }
        let given = vec![
            ("scope", t.scope.clone()),
            ("name", Value::Str(t.name.clone())),
            ("count", int(t.count)),
            ("constructs", int(t.constructs.len())),
            ("in_conditional", int(t.in_conditional)),
            ("language", Value::Str("python".to_string())),
        ];
        // the first entry not known of the key's scope, in the order made: the count not known, its numbers null,
        // with one gap derived from that entry's gap, at that gap's own place
        match unknown.iter().find(|(s, _)| *s == t.scope_key) {
            Some((_, g)) => {
                let me = links::own_id(kinds, count_kind, &given).map_err(links::stop)?;
                let d = links::derived(&gap.id, &keys, g, COUNT, g.place(), me, None);
                out.push(made(count_kind, links::not_known(&d).map_err(links::stop)?, given)?);
                count_gaps.push(links::gap_fact(gap, &keys, &d).map_err(links::stop)?);
            }
            None => out.push(made(count_kind, Status::Known, given)?),
        }
    }
    out.extend(count_gaps);
    Ok(out)
}
