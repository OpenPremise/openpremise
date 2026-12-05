//! F6, stdhttp.header_read: one fact for each read of a header block `<x>.headers` (an attribute `headers`, context
//! load) in the own nodes of a function of the read set: `<block>.get(...)`, `<block>.get_all(...)` (the Call's place)
//! or `<block>[...]` (the Subscript's place). The block's receiver: `self_headers` where x is the function's first
//! parameter, named `self`, of a def directly in a class body; `param_headers` where x is another parameter of the
//! function of kind positional_only, positional_or_keyword or keyword_only (with its index); `other_headers` for every
//! other x and for a block on any other value. The header name is the first positional argument or the keyword
//! `name` (get, get_all) or the subscript's key, where it is a str literal of ASCII alone, its letters A to Z
//! lowered (no other fold); else (no str literal, or one holding a character outside ASCII) the gap
//! `stdhttp.header_name_unread` at the name's node (the read's where there is none), field name_casefold.
//! A block of receiver self_headers or param_headers loaded in any other way is the gap `stdhttp.header_read_form` at
//! the block's Attribute node, withholding the header_read fact placed there (not known, identity only). A
//! stdhttp.release_name_override fact of owner handler whose name is a T-HEADERS name, on the declared app's class or
//! a class of the read set its written bases reach, withholds every self_headers read in a def of those classes'
//! bodies: the gap `stdhttp.release_method_overridden` at the F9's node, no field, met by the F9. Else, where a
//! stdhttp.release_name_store fact names `headers` (a store, update or delete of an attribute of that name on any
//! receiver), or a gap `stdhttp.release_name_set_computed` stands, every read of receiver self_headers or param_headers
//! is not known under the gap `stdhttp.header_block_stored` at the store's node (no place where only the computed
//! name stands), no field, met by the store where there is one.
//! A read outside every function has no fact. The release's T-HEADER-READS is not read: the method words are the
//! paper's. Stops: those of the folder (mod.rs), and the class list's release tables not handed or not of their form.

use std::collections::BTreeSet;

use super::{Draft, Facts, GapOn, Place, finish, gap, int, str_v};
use crate::json::{self, Value};
use crate::trunk::step::{Handed, Made, PyInput, Returned, Status, Stop};

pub const KIND: &str = "stdhttp.header_read";
pub const NAME_UNREAD: &str = "stdhttp.header_name_unread";
pub const READ_FORM: &str = "stdhttp.header_read_form";
pub const OVERRIDDEN: &str = "stdhttp.release_method_overridden";
/// The header block stored by the project: a store of an attribute named `headers`, or a computed name set, in the
/// read set.
pub const STORED: &str = "stdhttp.header_block_stored";
const STORE: &str = "stdhttp.release_name_store";
const F9: &str = "stdhttp.release_name_override";

/// The names of one table of the class list's release tables (its rows' `name`): T-HEADERS or T-AFTER.
pub(super) fn release_names(p: &PyInput, table: &str) -> Result<BTreeSet<String>, Stop> {
    let bytes = p.tables.get(super::RELEASE_TABLES).ok_or(Stop)?;
    let doc = json::parse_unique(bytes).map_err(|_| Stop)?;
    match doc.get("tables").and_then(|t| t.get(table)).and_then(|t| t.get("rows")) {
        Some(Value::Arr(rows)) => {
            rows.iter().map(|r| r.get("name").and_then(Value::as_str).map(str::to_string).ok_or(Stop)).collect()
        }
        _ => Err(Stop),
    }
}

/// The classes a handler-name override withholds on: each declared app's class, and the classes of the read set its
/// written bases reach; by their syn.definition ids.
pub(super) fn app_classes(facts: &Facts, p: &PyInput) -> Result<BTreeSet<String>, Stop> {
    let rel = super::release(p)?;
    let mut out = BTreeSet::new();
    for a in facts.of("stdhttp.declared_app") {
        if facts.s(a, "kind_word")? != Some("app") {
            continue;
        }
        let Some(cid) = facts.s(a, "class_definition")? else { continue };
        let Some(c) = facts.by_id("syn.definition", cid)? else { continue };
        out.insert(cid.to_string());
        for b in super::walk(facts, &rel, c, &rel.classes)?.read_bases {
            out.insert(facts.id(b)?);
        }
    }
    Ok(out)
}

/// The F9 facts of owner handler whose name is one of `names`, on one of `classes`, in the order made.
pub(super) fn overrides<'a>(facts: &Facts<'a>, classes: &BTreeSet<String>, names: &BTreeSet<String>) -> Result<Vec<&'a Made>, Stop> {
    let mut out = Vec::new();
    for f in facts.of(F9) {
        if facts.s(f, "owner")? == Some("handler")
            && facts.s(f, "name")?.is_some_and(|n| names.contains(n))
            && facts.s(f, "class")?.is_some_and(|c| classes.contains(c))
        {
            out.push(*f);
        }
    }
    Ok(out)
}

/// The function whose own nodes hold a node of a scope: the scope's owner where it is a function's or a lambda's,
/// through comprehension and generator scopes; none at module level or in a class body.
pub(super) fn function_of<'a>(facts: &Facts<'a>, scope: Option<&str>) -> Result<Option<&'a Made>, Stop> {
    let mut cur = scope.map(str::to_string);
    while let Some(id) = cur {
        let Some(s) = facts.by_id("syn.scope", &id)? else { return Ok(None) };
        match facts.s(s, "scope_kind")? {
            Some("function") | Some("lambda") => {
                let Some(owner) = facts.s(s, "owner")? else { return Ok(None) };
                return facts.by_id("syn.definition", owner);
            }
            Some("comprehension") | Some("generator_expression") => cur = facts.s(s, "parent")?.map(str::to_string),
            _ => return Ok(None),
        }
    }
    Ok(None)
}

/// The receiver's answer where the facts it is read from are not known: the binding site at the chain's node, the
/// binding it names, or a parameter that may be the function's. Never written as a word: the read is then written
/// not known whole.
pub(super) const RECEIVER_UNREAD: &str = "unread";

/// The block's receiver word and parameter index, from the binding site of its root name `x` at the chain's node; each
/// fact found by place or id is asked its status first, and one not known gives `RECEIVER_UNREAD`. A fact the answer
/// rests on that is not found where it should stand (no site at the node while the file's sites are not read whole, a
/// known site naming no binding, a binding named and not found, a parameter binding of the function with no parameter
/// fact of its name) gives `RECEIVER_UNREAD` too: finding none there is not another block.
fn receiver(facts: &Facts, func: &Made, path: &str, node: i64, root: &str, parts: i64) -> Result<(&'static str, Value), Stop> {
    let other = ("other_headers", Value::Null);
    let unread = (RECEIVER_UNREAD, Value::Null);
    let Some(bs) = super::site_of(facts, path, node, root, parts)? else {
        let unread_here =
            super::site_not_known(facts, path, node, parts)? || super::not_read_whole(facts, path, &["syn.binding_site"])?;
        return Ok(if unread_here { unread } else { other });
    };
    if !matches!(bs.status, Status::Known) {
        return Ok(unread);
    }
    if facts.s(bs, "target")? != Some("binding_in_input") {
        return Ok(other);
    }
    let Some(site) = facts.s(bs, "site")? else { return Ok(unread) };
    let Some(b) = facts.by_id("syn.binding", site)? else { return Ok(unread) };
    if !matches!(b.status, Status::Known) {
        return Ok(unread);
    }
    if facts.s(b, "construct")? != Some("parameter") || facts.s(b, "scope")? != facts.s(func, "opens")? {
        return Ok(other);
    }
    let fid = facts.id(func)?;
    for prm in facts.of("syn.parameter") {
        if !matches!(prm.status, Status::Known) && facts.s(prm, "definition")?.is_none_or(|x| x == fid) {
            return Ok(unread);
        }
    }
    for prm in facts.of("syn.parameter") {
        if facts.s(prm, "definition")? != Some(fid.as_str()) || facts.s(prm, "name")? != Some(root) {
            continue;
        }
        if !matches!(facts.s(prm, "parameter_kind")?, Some("positional_only") | Some("positional_or_keyword") | Some("keyword_only")) {
            return Ok(other);
        }
        let index = facts.i(prm, "index")?.ok_or(Stop)?;
        let in_class = match facts.s(func, "bound_in")? {
            Some(sc) => facts.by_id("syn.scope", sc)?.map(|s| facts.s(s, "scope_kind")).transpose()?.flatten() == Some("class"),
            None => false,
        };
        if index == 0 && root == "self" && in_class && facts.s(func, "definition_kind")? == Some("function") {
            return Ok(("self_headers", Value::Null));
        }
        return Ok(("param_headers", int(index)));
    }
    // a parameter binding of the function's own scope with no parameter fact of its name: not read
    Ok(unread)
}

/// The fold of a header name: the lowering of the ASCII letters A to Z and no other fold. A name holding any
/// character outside ASCII is not folded (None): its name_casefold is null under the name's gap.
fn casefold(s: &str) -> Option<String> {
    if s.is_ascii() { Some(s.to_ascii_lowercase()) } else { None }
}

/// The name a read is bound to: the one Name target of an Assign, an AnnAssign with a value or a NamedExpr whose
/// whole value is the read's node; null otherwise.
fn bound_to(facts: &Facts, path: &str, node: i64) -> Result<Value, Stop> {
    for e in facts.of("syn.enclosure") {
        if facts.s(e, "path")? != Some(path) || facts.i(e, "node")? != Some(node) || facts.i(e, "distance")? != Some(1) {
            continue;
        }
        if facts.s(e, "role")? != Some("value") {
            return Ok(Value::Null);
        }
        let class = facts.s(e, "ancestor_class")?;
        let anc = facts.s(e, "ancestor")?.ok_or(Stop)?;
        match class {
            Some("Assign") | Some("AnnAssign") => {
                let Some(st) = node_of_id(facts, path, anc)? else { return Ok(Value::Null) };
                let Some(stmt) = facts.at("syn.statement", path, st)? else { return Ok(Value::Null) };
                let sid = facts.id(stmt)?;
                let mut names = Vec::new();
                for b in facts.of("syn.binding") {
                    if facts.s(b, "statement")? == Some(sid.as_str())
                        && matches!(facts.s(b, "construct")?, Some("assign") | Some("annotated_assign"))
                    {
                        names.push(b);
                    }
                }
                // one target, a Name: one binding, the statement's first target (the node after the statement's)
                if let [one] = names.as_slice() {
                    if facts.i(one, "node")? == Some(st + 1) {
                        return Ok(facts.v(one, "name")?.clone());
                    }
                }
                return Ok(Value::Null);
            }
            Some("NamedExpr") => {
                let Some(ne) = node_of_id(facts, path, anc)? else { return Ok(Value::Null) };
                for b in facts.of("syn.binding") {
                    if facts.s(b, "path")? == Some(path)
                        && facts.i(b, "node")? == Some(ne + 1)
                        && facts.s(b, "construct")? == Some("named_expression")
                    {
                        return Ok(facts.v(b, "name")?.clone());
                    }
                }
                return Ok(Value::Null);
            }
            _ => return Ok(Value::Null),
        }
    }
    Ok(Value::Null)
}

/// The node a syn.node id names, in a path.
pub(super) fn node_of_id(facts: &Facts, path: &str, id: &str) -> Result<Option<i64>, Stop> {
    for n in facts.of("syn.node") {
        if facts.s(n, "path")? == Some(path) && facts.id(n)? == id {
            return facts.i(n, "node");
        }
    }
    Ok(None)
}

/// The place of the block `<x>.headers` inside a chain written `<x>.headers.<rest>` at the chain's place: the same
/// start, its end the chain's end less the written rest (a chain is written with no space).
fn block_place(chain: &Place, dotted: &str, node: i64) -> Place {
    let mut p = chain.clone();
    p.node = int(node);
    let mut parts = dotted.splitn(3, '.');
    let (_, _, rest) = (parts.next(), parts.next(), parts.next());
    if let (Some(rest), Value::Int(t)) = (rest, &chain.end_col) {
        if let Ok(e) = t.parse::<i64>() {
            p.end_col = int(e - 1 - rest.len() as i64);
        }
    }
    p
}

/// The step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let facts = Facts::new(given);
    let kinds = facts.kinds;
    let t_headers = release_names(p, "T-HEADERS")?;
    let classes = app_classes(&facts, p)?;
    let f9s = overrides(&facts, &classes, &t_headers)?;
    let mut reads: Vec<Draft> = Vec::new();
    let mut gaps: Vec<Draft> = Vec::new();
    let mut read_nodes: BTreeSet<(String, i64)> = BTreeSet::new();
    // the reads by get and get_all: a call on the block `<x>.headers` (or on `<chain>.headers`)
    let mut found: Vec<(Draft, Option<Place>, bool)> = Vec::new();
    for c in facts.of("syn.call") {
        if facts.s(c, "callee_form")? != Some("attribute_chain")
            || !matches!(facts.s(c, "last")?, Some("get") | Some("get_all"))
            || facts.s(c, "receiver_last")? != Some("headers")
            || facts.i(c, "parts")?.unwrap_or(0) < 3
        {
            continue;
        }
        let Some(func) = function_of(&facts, facts.s(c, "scope")?)? else { continue };
        let path = facts.s(c, "path")?.ok_or(Stop)?;
        let node = facts.i(c, "node")?.ok_or(Stop)?;
        let parts = facts.i(c, "parts")?.unwrap_or(0);
        let root = facts.s(c, "root")?.unwrap_or("");
        let (recv, index) = if parts == 3 { receiver(&facts, func, path, node + 1, root, parts)? } else { ("other_headers", Value::Null) };
        let cid = facts.id(c)?;
        let mut name: Option<&Made> = None;
        let mut failobj = false;
        for a in facts.of("syn.call_argument") {
            if facts.s(a, "call")? != Some(cid.as_str()) {
                continue;
            }
            let kw = facts.s(a, "keyword")?;
            if (kw.is_none() && facts.i(a, "position")? == Some(0)) || kw == Some("name") {
                name = Some(a);
            }
            if kw == Some("failobj") {
                failobj = true;
            }
        }
        let at = Place::of(&facts, c)?;
        let mut name_value = Value::Null;
        let mut name_gap: Option<Place> = Some(at.clone());
        if let Some(a) = name {
            name_gap = Some(Place::of(&facts, a)?);
            if let Some(lid) = facts.s(a, "literal")? {
                if let Some(l) = facts.by_id("syn.literal", lid)? {
                    if facts.s(l, "literal_type")? == Some("str") {
                        if let Some(folded) = facts.s(l, "value_str")?.and_then(casefold) {
                            name_value = str_v(&folded);
                            name_gap = None;
                        }
                    }
                }
            }
        }
        let default_given = facts.i(c, "positional")?.unwrap_or(0) >= 2 || failobj;
        let method = facts.s(c, "last")?.ok_or(Stop)?.to_string();
        let mut values = at.values();
        values.extend([
            ("function", str_v(&facts.id(func)?)),
            ("receiver", str_v(recv)),
            ("param_index", index),
            ("method", Value::Str(method)),
            ("name_casefold", name_value),
            ("default_given", Value::Bool(default_given)),
            ("bound_to", bound_to(&facts, path, node)?),
        ]);
        read_nodes.insert((path.to_string(), node + 2));
        found.push((Draft::known(KIND, values), name_gap, in_class_of(&facts, func, &classes)?));
    }
    // the reads by subscript: `<x>.headers[...]`, context load
    for r in facts.of("syn.reference") {
        if facts.s(r, "form")? != Some("subscript_on_chain")
            || facts.s(r, "context")? != Some("load")
            || facts.s(r, "last")? != Some("headers")
            || facts.i(r, "parts")?.unwrap_or(0) < 2
        {
            continue;
        }
        let Some(func) = function_of(&facts, facts.s(r, "scope")?)? else { continue };
        let path = facts.s(r, "path")?.ok_or(Stop)?;
        let node = facts.i(r, "node")?.ok_or(Stop)?;
        let parts = facts.i(r, "parts")?.unwrap_or(0);
        let root = facts.s(r, "root")?.unwrap_or("");
        let (recv, index) = if parts == 2 { receiver(&facts, func, path, node, root, parts)? } else { ("other_headers", Value::Null) };
        let at = Place::of(&facts, r)?;
        let (name_value, name_gap) = match facts.s(r, "key_str")?.map(casefold) {
            Some(Some(k)) => (str_v(&k), None),
            // a key that is no str literal, or one holding a character outside ASCII: the name's gap at the key
            _ => {
                // the slice: after the Subscript, the chain's attributes and names and their contexts
                let slice = node + 1 + 2 * parts;
                let key = match facts.at("syn.node", path, slice)? {
                    Some(n) => Some(n),
                    // a str literal key outside ASCII: the literal's own fact at the slice
                    None if facts.s(r, "key_str")?.is_some() => facts.at("syn.literal", path, slice)?,
                    None => None,
                };
                let pl = match key {
                    Some(n) => Place::of(&facts, n)?,
                    None => at.clone(),
                };
                (Value::Null, Some(pl))
            }
        };
        let mut values = at.values();
        values.extend([
            ("function", str_v(&facts.id(func)?)),
            ("receiver", str_v(recv)),
            ("param_index", index),
            ("method", str_v("subscript")),
            ("name_casefold", name_value),
            ("default_given", Value::Bool(false)),
            ("bound_to", bound_to(&facts, path, node)?),
        ]);
        read_nodes.insert((path.to_string(), node + 1));
        found.push((Draft::known(KIND, values), name_gap, in_class_of(&facts, func, &classes)?));
    }
    // the header block stored by the project: a store, update or delete of an attribute named `headers` on any
    // receiver in any file (the store kind), or a name set by a computed setattr (its gap): the block a read on the
    // handler's headers reads may then be the project's, so no such read is written known
    let mut stored: Option<(Place, Option<(&'static str, String)>)> = None;
    for f in facts.of(STORE) {
        if facts.s(f, "attribute")? == Some("headers") {
            stored = Some((Place::of(&facts, f)?, Some((STORE, facts.id(f)?))));
            break;
        }
    }
    if stored.is_none() && !super::gaps_of(&facts, "stdhttp.release_name_set_computed")?.is_empty() {
        stored = Some((Place::none(), None));
    }
    // the store kind not read whole for any file of the input (a gap withholding it at any extent, or a store fact not
    // known): a store of `headers` may stand there unread, so the block is taken as stored, at no place
    if stored.is_none() {
        let mut store_unread = facts.of(STORE).iter().any(|f| !matches!(f.status, Status::Known));
        for g in facts.of(super::gap_kind(kinds)?) {
            if facts.s(g, "withholds_kind")? == Some(STORE) {
                store_unread = true;
            }
        }
        if store_unread {
            stored = Some((Place::none(), None));
        }
    }
    for (mut d, name_gap, in_class) in found {
        let id = super::draft_id(kinds, &d)?;
        let withheld = in_class && matches!(d.get("receiver"), Value::Str(s) if s == "self_headers");
        if withheld {
            if let Some(f9) = f9s.first() {
                gaps.push(gap(kinds, GapOn {
                    construct: OVERRIDDEN,
                    at: Place::of(&facts, f9)?,
                    withholds_kind: KIND,
                    withholds_path: d.get("path").clone(),
                    withholds_fact: id.clone(),
                    withholds_field: None,
                    met_by: Some((F9, facts.id(f9)?)),
                    reason: "unsupported",
                })?);
                super::not_known(kinds, &mut d, "unsupported")?;
                reads.push(d);
                continue;
            }
        }
        let handler_block = matches!(d.get("receiver"), Value::Str(s) if s == "self_headers" || s == "param_headers");
        if let (true, Some((at, met_by))) = (handler_block, &stored) {
            gaps.push(gap(kinds, GapOn {
                construct: STORED,
                at: at.clone(),
                withholds_kind: KIND,
                withholds_path: d.get("path").clone(),
                withholds_fact: id.clone(),
                withholds_field: None,
                met_by: met_by.clone(),
                reason: "unsupported",
            })?);
            super::not_known(kinds, &mut d, "unsupported")?;
            reads.push(d);
            continue;
        }
        if let Some(at) = name_gap {
            gaps.push(gap(kinds, GapOn {
                construct: NAME_UNREAD,
                at,
                withholds_kind: KIND,
                withholds_path: d.get("path").clone(),
                withholds_fact: id,
                withholds_field: Some("name_casefold"),
                met_by: None,
                reason: "unread",
            })?);
        }
        reads.push(d);
    }
    // any other load of a block of receiver self_headers or param_headers: the read's form is not read
    for r in facts.of("syn.reference") {
        if facts.s(r, "context")? != Some("load") || !matches!(facts.s(r, "form")?, Some("attribute_chain") | Some("subscript_on_chain")) {
            continue;
        }
        let Some(dotted) = facts.s(r, "dotted")? else { continue };
        let names: Vec<&str> = dotted.split('.').collect();
        if names.len() < 2 || names[1] != "headers" {
            continue;
        }
        let Some(func) = function_of(&facts, facts.s(r, "scope")?)? else { continue };
        let path = facts.s(r, "path")?.ok_or(Stop)?;
        let node = facts.i(r, "node")?.ok_or(Stop)?;
        let parts = facts.i(r, "parts")?.unwrap_or(0);
        let block = if facts.s(r, "form")? == Some("subscript_on_chain") { node + 1 + (parts - 2) } else { node + parts - 2 };
        if read_nodes.contains(&(path.to_string(), block)) {
            continue;
        }
        let (recv, _) = receiver(&facts, func, path, node, names[0], parts)?;
        // a receiver not read is no other block: the read's form is not read
        if recv == "other_headers" {
            continue;
        }
        let at = block_place(&Place::of(&facts, r)?, dotted, block);
        let mut d = Draft::known(KIND, vec![("path", at.path.clone()), ("node", int(block))]);
        for n in ["line", "col", "end_line", "end_col", "function", "receiver", "param_index", "method", "name_casefold", "default_given", "bound_to"] {
            d.values.push((n, Value::Null));
        }
        super::not_known(kinds, &mut d, "unread")?;
        gaps.push(gap(kinds, GapOn {
            construct: READ_FORM,
            at,
            withholds_kind: KIND,
            withholds_path: d.get("path").clone(),
            withholds_fact: super::draft_id(kinds, &d)?,
            withholds_field: None,
            met_by: None,
            reason: "unread",
        })?);
        read_nodes.insert((path.to_string(), block));
        reads.push(d);
    }
    // a read whose receiver is not read: the fact not known whole, its other gaps dropped, one gap of the construct
    // for a file not read whole at extent fact (no field) in their place
    let mut unread_ids: BTreeSet<String> = BTreeSet::new();
    for d in reads.iter_mut() {
        if d.get("receiver").as_str() == Some(RECEIVER_UNREAD) {
            let id = super::draft_id(kinds, d)?;
            let path = d.get("path").clone();
            let at = Place { path: path.clone(), node: d.get("node").clone(), line: d.get("line").clone(), col: d.get("col").clone(), end_line: d.get("end_line").clone(), end_col: d.get("end_col").clone() };
            super::not_known(kinds, d, "unread")?;
            gaps.push(gap(kinds, GapOn {
                construct: super::LISTING_NOT_READ,
                at,
                withholds_kind: KIND,
                withholds_path: path,
                withholds_fact: id.clone(),
                withholds_field: None,
                met_by: None,
                reason: "unread",
            })?);
            unread_ids.insert(id);
        }
    }
    let gaps: Vec<Draft> = gaps
        .into_iter()
        .filter(|g| {
            g.get("construct").as_str() == Some(super::LISTING_NOT_READ)
                || !g.get("withholds_fact").as_str().is_some_and(|f| unread_ids.contains(f))
        })
        .collect();
    reads.extend(gaps);
    finish(kinds, reads)
}

/// Whether a function is a def directly in the body of one of the classes.
fn in_class_of(facts: &Facts, func: &Made, classes: &BTreeSet<String>) -> Result<bool, Stop> {
    let Some(scope) = facts.s(func, "bound_in")? else { return Ok(false) };
    let Some(s) = facts.by_id("syn.scope", scope)? else { return Ok(false) };
    Ok(facts.s(s, "scope_kind")? == Some("class") && facts.s(s, "owner")?.is_some_and(|o| classes.contains(o)))
}
