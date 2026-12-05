//! F-MCJ, stdhttp.method_call_join: how the attribute name of a call on a method's first parameter is bound in the
//! class bodies of the way, with the class the receiver is taken to be. One fact for each method-shaped call in a method's own nodes and each qualifier class of
//! the method that holds it; identity the call's syn.call fact and the qualifier's stdhttp.handler_class fact.
//!
//! A METHOD is a `def` or `async def` bound in the body scope of a handler class (a stdhttp.handler_class fact's
//! class) or of a read base of ours its written bases reach (the walk of F1, kernel/src/stdhttp/mod.rs). Its own
//! nodes: the calls whose scope is the method's own scope, or a comprehension scope inside it; a nested def, class or
//! lambda opens a scope of its own and is left out, so a call there has no fact. A method-shaped call: callee an
//! attribute chain of two or more parts rooted at a name; its receiver the callee without its last part, its
//! attribute name the last part. The first parameter: the method's first positional parameter by name; a method
//! with no positional parameter, or with a decorator, has none.
//!
//! THE WAY of a qualifier: its class and each read base its written bases reach, up to the T-CLASSES class. Bound on
//! the way: each syn.binding of the attribute name in the body scope of a class of the way, every binding construct
//! counted; and each def of the name in the release's text: for http.server.BaseHTTPRequestHandler each `defined`
//! entry of the name's row of T-LIBRARY-HANDLER-NAMES, for another T-CLASSES class its do_methods only.
//!
//! `resolved` true: the receiver is exactly the first parameter, the name is bound once on the way, by a plain def
//! (a function_def binding whose syn.definition has decorators 0, is_async false, is_generator false) in a class of
//! ours; `target` that def. `resolved` false: the receiver is exactly the first parameter and the name is bound in no
//! class of ours on the way; `target` null. `false` says only that no class body of the way binds the name; which
//! definition the call then reaches, a method of the release's or none, it does not say. Each only where the
//! qualifier's handler_class fact is known, carries no base_unread gap and no gap of any construct that withholds it
//! whole (extent fact, no field), every base on the way is read, no dynamic site names a class of the way or the name,
//! no cause below stands, and, for true, the way's T-CLASSES class is http.server.BaseHTTPRequestHandler or the name is
//! a do_ name. Otherwise the fact is not known (identity only) under one gap of extent fact at the call's node:
//! `callee_not_plain` (reason unsupported) where the name is bound once on the way in a class of ours by a binding
//! that is not a plain def, and every other condition holds; `declared_callee_not_single` (reason ambiguous) for every
//! other way out.
//!
//! THE CAUSES, in order; the first that stands names the gap's ground, met_by, each the first in source order (path,
//! then node): (1) for every fact, a syn.dynamic_site of the nine forms (CAUSE_FORMS) with no literal name, or of the
//! five forms or the namespace-mapping call with a literal name of the six: CLASS_NAMES (`__class__`, `__bases__`)
//! and FUNCTION_NAMES (a function object's `__code__`, `__defaults__` and `__kwdefaults__`, and a closure cell's
//! `cell_contents`); (2) for every fact, the first in source order of: a syn.reference of context store or update,
//! with a receiver, whose last is `__class__` or `__bases__`; and a syn.reference of context store or update of an
//! attribute (form attribute_chain, or other_root, whose receiver is null), on any receiver, whose last is one of
//! FUNCTION_NAMES; (3) for the facts of the name alone, a syn.reference of context store, update or delete, with a
//! receiver, whose last is the name (a written delete of one of the six is taken by no cause). Where none stands and
//! the fact is not known by `declared_callee_not_single`, met_by is null.
//!
//! A handler that calls a function of the module and hands it the instance has no fact of this kind (no shape of the
//! paper names it). The trunk's bases lookup is not built and not handed: this maker walks the written bases as the
//! paper says for that case.
//!
//! Stops, each a fault of ours: those of the folder (mod.rs): the driver hands another stage's input; the release's
//! tables are not handed or not of their form (T-LIBRARY-HANDLER-NAMES among them); the checked list does not hold a
//! kind this code writes or holds it with other operands; a fact read names an operand its kind does not declare.

use std::collections::{BTreeMap, BTreeSet};

use super::{Draft, Facts, GapOn, Place, finish, gap, gaps_of, handler_class_id, not_known, str_v};
use crate::json::{self, Value};
use crate::trunk::step::{Handed, Made, PyInput, Returned, Status, Stop};

pub const KIND: &str = "stdhttp.method_call_join";

/// The two constructs of this list, with their reasons.
const NOT_SINGLE: (&str, &str) = ("stdhttp.declared_callee_not_single", "ambiguous");
const NOT_PLAIN: (&str, &str) = ("stdhttp.callee_not_plain", "unsupported");

/// The T-CLASSES class whose text is tabled whole in T-LIBRARY-HANDLER-NAMES.
const LIBRARY_CLASS: &str = "http.server.BaseHTTPRequestHandler";

/// The first list's gap on a handler_class fact, at a field or whole, that makes the qualifier not read. Every other
/// gap that withholds the fact whole is read by its extent and field, of whatever construct.
const BASE_UNREAD: &str = "stdhttp.base_unread";

/// The handler_class kind's id, as a gap's withholds_kind names it.
const HANDLER_CLASS: &str = "stdhttp.handler_class";

/// The dynamic sites' forms that are a cause where no literal name stands: the trunk's five residue forms
/// (kernel/src/pysyn/links.rs) and the four the trunk's dynamic maker writes for the namespace-mapping built-ins and
/// for the three built-ins that run or compile a text (kernel/src/pysyn/dynamic.rs).
const CAUSE_FORMS: [&str; 9] = [
    "setattr_call",
    "delattr_call",
    "dict_use",
    "builtin_name_load",
    "attr_method_use",
    "namespace_mapping_call",
    "exec_call",
    "eval_call",
    "compile_call",
];

/// The forms whose literal name is a cause where it is one of the six (`every_name`): the five and the
/// namespace-mapping call.
const LITERAL_FORMS: [&str; 6] =
    ["setattr_call", "delattr_call", "dict_use", "builtin_name_load", "attr_method_use", "namespace_mapping_call"];

/// The two names whose store reaches every fact: the instance's class attribute and a class's bases.
const CLASS_NAMES: [&str; 2] = ["__class__", "__bases__"];

/// The four names whose store reaches every fact beside the two: a function object's code attribute, its two
/// default-value attributes, and the contents attribute of a cell of a function object's closure.
const FUNCTION_NAMES: [&str; 4] = ["__code__", "__defaults__", "__kwdefaults__", "cell_contents"];

/// The keyword defaults' name: its value is a mapping that can be changed in place once it is read.
const KWDEFAULTS: &str = "__kwdefaults__";

/// The get-attribute built-in's site form; a cause only where its literal name is KWDEFAULTS.
const GETATTR: &str = "getattr_call";

/// Whether a reference reads the keyword defaults' mapping: a reference of context load, store or update, on any
/// receiver, that is an attribute whose last is the name, or a chain that holds the name as a part after its root
/// and before its last (a method of it called, an attribute of it); or A DELETED ITEM of the mapping: a subscript of
/// context delete on a chain (the mapping is read to delete the item, and is changed in place). A written delete of
/// the attribute itself is not taken. The trunk writes no fact for an inner node of a chain, so the chain's own
/// reference stands for it. A plain name is no attribute.
fn kwdefaults_read(facts: &Facts, r: &Made) -> Result<bool, Stop> {
    let form = facts.s(r, "form")?;
    if form == Some("name") || form.is_none() {
        return Ok(false);
    }
    let context = facts.s(r, "context")?;
    // a subscript of context delete deletes an item: its value, the mapping, is read
    let item_deleted = context == Some("delete") && form == Some("subscript_on_chain");
    if !(matches!(context, Some("load") | Some("store") | Some("update")) || item_deleted) {
        return Ok(false);
    }
    if facts.s(r, "last")? == Some(KWDEFAULTS) {
        return Ok(true);
    }
    Ok(facts.s(r, "dotted")?.is_some_and(|d| {
        let parts: Vec<&str> = d.split('.').collect();
        parts.len() > 2 && parts[1..parts.len() - 1].contains(&KWDEFAULTS)
    }))
}

/// Whether a name is one of the six whose store, or literal name in a site, reaches every fact.
fn every_name(n: &str) -> bool {
    CLASS_NAMES.contains(&n) || FUNCTION_NAMES.contains(&n)
}

/// The first of a kind's facts in source order (path, then node) that a test holds for; with its id.
fn first_of<'a>(
    facts: &Facts<'a>,
    kind: &str,
    mut test: impl FnMut(&'a Made) -> Result<bool, Stop>,
) -> Result<Option<(&'a str, i64, &'a Made)>, Stop> {
    let mut best: Option<(&str, i64, &Made)> = None;
    for f in facts.of(kind) {
        if !test(f)? {
            continue;
        }
        let (Some(path), Some(node)) = (facts.s(f, "path")?, facts.i(f, "node")?) else { continue };
        if best.is_none_or(|(p0, n0, _)| (path, node) < (p0, n0)) {
            best = Some((path, node, *f));
        }
    }
    Ok(best)
}

/// The scope kinds a method's own nodes reach through: a comprehension's scope is no def, class or lambda.
const THROUGH: [&str; 2] = ["comprehension", "generator_expression"];

/// T-LIBRARY-HANDLER-NAMES: each name with the count of its `defined` entries. A stop where it is not of its form.
fn library_names(p: &PyInput) -> Result<BTreeMap<String, i64>, Stop> {
    let bytes = p.tables.get(super::RELEASE_TABLES).ok_or(Stop)?;
    let doc = json::parse_unique(bytes).map_err(|_| Stop)?;
    let rows = match doc.get("tables").and_then(|t| t.get("T-LIBRARY-HANDLER-NAMES")).and_then(|t| t.get("rows")) {
        Some(Value::Arr(a)) => a,
        _ => return Err(Stop),
    };
    let mut out = BTreeMap::new();
    for r in rows {
        let name = r.get("name").and_then(Value::as_str).ok_or(Stop)?.to_string();
        let n = match r.get("defined") {
            Some(Value::Arr(a)) => a.len() as i64,
            _ => return Err(Stop),
        };
        *out.entry(name).or_insert(0) += n;
    }
    Ok(out)
}

/// The step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let rel = super::release(p)?;
    let lib = library_names(p)?;
    let facts = Facts::new(given);

    // the scopes, by id: kind and parent
    let mut scopes: BTreeMap<String, (Option<&str>, Option<&str>)> = BTreeMap::new();
    for s in facts.of("syn.scope") {
        scopes.insert(facts.id(s)?, (facts.s(s, "scope_kind")?, facts.s(s, "parent")?));
    }
    // cause 1: the first dynamic site of the nine forms with no literal name, or of the six forms with a literal name
    // of the six names, or a get-attribute call whose literal name is the keyword defaults' (that one name alone)
    let site = first_of(&facts, "syn.dynamic_site", |d| {
        let form = facts.s(d, "form")?.unwrap_or("");
        Ok(match facts.s(d, "name_literal")? {
            None => CAUSE_FORMS.contains(&form),
            Some(n) => (LITERAL_FORMS.contains(&form) && every_name(n)) || (form == GETATTR && n == KWDEFAULTS),
        })
    })?
    .map(|(_, _, d)| ("syn.dynamic_site", d));
    // cause 2: the first, in source order, of: a store or update of either class name on a receiver, or on a root
    // that is no chain of names (other_root, whose receiver is then null); a store or update of an attribute whose
    // last is one of the four function names on any receiver (an attribute rooted in a name, or in another node);
    // and a reference that reads the keyword defaults (`kwdefaults_read`); a plain name is no store on a receiver
    let class_store = first_of(&facts, "syn.reference", |r| {
        if kwdefaults_read(&facts, r)? {
            return Ok(true);
        }
        if !matches!(facts.s(r, "context")?, Some("store") | Some("update")) {
            return Ok(false);
        }
        let Some(last) = facts.s(r, "last")? else { return Ok(false) };
        let form = facts.s(r, "form")?;
        Ok((CLASS_NAMES.contains(&last) && (facts.s(r, "receiver")?.is_some() || form == Some("other_root")))
            || (FUNCTION_NAMES.contains(&last) && matches!(form, Some("attribute_chain") | Some("other_root"))))
    })?
    .map(|(_, _, r)| ("syn.reference", r));
    let every = site.or(class_store);
    // cause 3: the first store, update or delete of each name on a receiver, in source order (path, then node); a
    // delete of one of the six names is taken by no cause
    let mut stores: BTreeMap<&str, (&str, i64, &Made)> = BTreeMap::new();
    for r in facts.of("syn.reference") {
        let ctx = facts.s(r, "context")?;
        if !matches!(ctx, Some("store") | Some("update") | Some("delete")) || facts.s(r, "receiver")?.is_none() {
            continue;
        }
        let (Some(last), Some(path), Some(node)) = (facts.s(r, "last")?, facts.s(r, "path")?, facts.i(r, "node")?) else {
            continue;
        };
        if ctx == Some("delete") && every_name(last) {
            continue;
        }
        let first = stores.get(last).is_none_or(|(p0, n0, _)| (path, node) < (*p0, *n0));
        if first {
            stores.insert(last, (path, node, *r));
        }
    }
    // what the dynamic sites name: their name literals and their receivers as written
    let mut dynamic: BTreeSet<&str> = BTreeSet::new();
    for d in facts.of("syn.dynamic_site") {
        if let Some(n) = facts.s(d, "name_literal")? {
            dynamic.insert(n);
        }
        if let Some(t) = facts.s(d, "target")?
            && let Some(r) = facts.by_id("syn.reference", t)?
            && let Some(x) = facts.s(r, "dotted")?
        {
            dynamic.insert(x);
        }
    }
    // the handler_class facts a base_unread gap withholds, whole or a field of; and those any gap withholds whole
    let mut covered: BTreeSet<&str> = BTreeSet::new();
    for g in gaps_of(&facts, BASE_UNREAD)? {
        if let Some(w) = facts.s(g, "withholds_fact")? {
            covered.insert(w);
        }
    }
    for g in facts.of(super::gap_kind(facts.kinds)?) {
        if facts.s(g, "withholds_kind")? == Some(HANDLER_CLASS)
            && facts.s(g, "extent")? == Some("fact")
            && facts.s(g, "withholds_field")?.is_none()
            && let Some(w) = facts.s(g, "withholds_fact")?
        {
            covered.insert(w);
        }
    }

    let mut out = Vec::new();
    for (h, w) in super::written_handler_classes(&facts, p, &rel)? {
        let qualifier = handler_class_id(&facts, h)?;
        let known = match facts.by_id(super::handler_class::KIND, &qualifier)? {
            Some(f) => matches!(f.status, Status::Known),
            None => false,
        } && !covered.contains(qualifier.as_str());
        let mut way: Vec<&Made> = vec![h];
        way.extend(w.read_bases.iter().copied());
        let mut way_scopes: Vec<&str> = Vec::new();
        let mut dynamic_class = false;
        for c in &way {
            if let Some(s) = facts.s(c, "opens")? {
                way_scopes.push(s);
            }
            if facts.s(c, "name")?.is_some_and(|n| dynamic.contains(n)) {
                dynamic_class = true;
            }
        }
        let release = w.reached.as_ref().map(|(q, _)| q.as_str());
        for c in &way {
            let Some(cscope) = facts.s(c, "opens")? else { continue };
            for m in facts.of("syn.definition") {
                if facts.s(m, "definition_kind")? != Some("function") || facts.s(m, "bound_in")? != Some(cscope) {
                    continue;
                }
                let Some(mscope) = facts.s(m, "opens")? else { continue };
                let first = first_parameter(&facts, m)?;
                let function = facts.id(m)?;
                for call in facts.of("syn.call") {
                    if !own(&scopes, facts.s(call, "scope")?, mscope) {
                        continue;
                    }
                    if facts.s(call, "callee_form")? != Some("attribute_chain") || facts.i(call, "parts")?.is_none_or(|n| n < 2) {
                        continue;
                    }
                    let (Some(_root), Some(name)) = (facts.s(call, "root")?, facts.s(call, "last")?) else { continue };
                    let receiver = facts.s(call, "receiver")?;
                    let ctx = Ctx {
                        receiver_first: first.is_some() && receiver == first,
                        open: known && w.unread.is_empty() && !dynamic_class && !dynamic.contains(name),
                        ground: every.or(stores.get(name).map(|(_, _, r)| ("syn.reference", *r))),
                    };
                    out.extend(one(&facts, call, &qualifier, &function, name, &ctx, &way_scopes, release, &lib, &rel)?);
                }
            }
        }
    }
    finish(given.kinds, out)
}

/// What a call's fact reads beside its name.
struct Ctx<'a> {
    /// The receiver is exactly the method's first parameter.
    receiver_first: bool,
    /// The qualifier known with no gap on it, every base on the way read, no dynamic site naming a class of the way or
    /// the name.
    open: bool,
    /// The ground of the first cause that stands for this fact: its kind and its fact.
    ground: Option<(&'a str, &'a Made)>,
}

/// The fact of one call and one qualifier, with its gap where it is not known.
#[allow(clippy::too_many_arguments)]
fn one(
    facts: &Facts,
    call: &Made,
    qualifier: &str,
    function: &str,
    name: &str,
    ctx: &Ctx,
    way_scopes: &[&str],
    release: Option<&str>,
    lib: &BTreeMap<String, i64>,
    rel: &super::Release,
) -> Result<Vec<Draft>, Stop> {
    let call_id = facts.id(call)?;
    let mut fact = Draft::known(
        KIND,
        vec![
            ("call", Value::Str(call_id)),
            ("qualifier_class", str_v(qualifier)),
            ("function", str_v(function)),
            ("target", Value::Null),
            ("resolved", Value::Null),
        ],
    );
    // the way out, where the fact is not known
    let mut out: Option<(&str, &str)> = None;
    // a private-form name written in a class body: the language looks it up under a name rewritten by the class the
    // call is written in, which a pairing by the written name does not find; the join is not known
    if super::private_form(name) {
        out = Some((super::PRIVATE_IN_CLASS, "unsupported"));
    } else if !ctx.receiver_first || !ctx.open || ctx.ground.is_some() {
        out = Some(NOT_SINGLE);
    } else {
        // bound on the way: in the classes of ours, and in the release's text
        let mut ours: Vec<&Made> = Vec::new();
        for s in way_scopes {
            for b in super::bindings_in(facts, s)? {
                if facts.s(b, "name")? == Some(name) {
                    ours.push(b);
                }
            }
        }
        let do_name = name.starts_with(super::command_method::PREFIX);
        let in_text: i64 = match release {
            Some(LIBRARY_CLASS) => lib.get(name).copied().unwrap_or(0),
            Some(q) => rel
                .do_methods
                .get(q)
                .map_or(0, |ms| ms.iter().filter(|(c, _, _)| format!("{}{c}", super::command_method::PREFIX) == name).count() as i64),
            None => 0,
        };
        let tabled = release == Some(LIBRARY_CLASS) || do_name;
        match ours.as_slice() {
            [] => fact.set("resolved", Value::Bool(false)),
            [one] if in_text == 0 => {
                if !tabled {
                    out = Some(NOT_SINGLE);
                } else if let Some(def) = plain_def(facts, one)? {
                    fact.set("resolved", Value::Bool(true));
                    fact.set("target", Value::Str(facts.id(def)?));
                } else {
                    out = Some(NOT_PLAIN);
                }
            }
            _ => out = Some(NOT_SINGLE),
        }
    }
    let Some((construct, reason)) = out else { return Ok(vec![fact]) };
    let withheld = super::draft_id(facts.kinds, &fact)?;
    not_known(facts.kinds, &mut fact, reason)?;
    let met_by = match ctx.ground {
        Some((k, r)) if construct == NOT_SINGLE.0 => Some((k, facts.id(r)?)),
        _ => None,
    };
    let g = gap(
        facts.kinds,
        GapOn {
            construct,
            at: Place::of(facts, call)?,
            withholds_kind: KIND,
            withholds_path: facts.v(call, "path")?.clone(),
            withholds_fact: withheld,
            withholds_field: None,
            met_by,
            reason,
        },
    )?;
    Ok(vec![fact, g])
}

/// Whether a call's scope is a method's own: the method's scope, or a comprehension's inside it.
fn own(scopes: &BTreeMap<String, (Option<&str>, Option<&str>)>, scope: Option<&str>, method: &str) -> bool {
    let mut s = scope;
    while let Some(id) = s {
        if id == method {
            return true;
        }
        match scopes.get(id) {
            Some((Some(kind), parent)) if THROUGH.contains(kind) => s = *parent,
            _ => return false,
        }
    }
    false
}

/// The method's first positional parameter by name; none where it has none or carries a decorator.
fn first_parameter<'a>(facts: &Facts<'a>, def: &Made) -> Result<Option<&'a str>, Stop> {
    if facts.i(def, "decorators")?.unwrap_or(0) > 0 {
        return Ok(None);
    }
    let id = facts.id(def)?;
    let mut best: Option<(i64, &str)> = None;
    for q in facts.of("syn.parameter") {
        if facts.s(q, "definition")? != Some(id.as_str())
            || !matches!(facts.s(q, "parameter_kind")?, Some("positional_only") | Some("positional_or_keyword"))
        {
            continue;
        }
        let (Some(i), Some(n)) = (facts.i(q, "index")?, facts.s(q, "name")?) else { continue };
        if best.is_none_or(|(b, _)| i < b) {
            best = Some((i, n));
        }
    }
    Ok(best.map(|(_, n)| n))
}

/// The syn.definition of a binding that is a plain def: a function_def binding, no decorator, not async, no
/// generator; none otherwise.
fn plain_def<'a>(facts: &Facts<'a>, b: &Made) -> Result<Option<&'a Made>, Stop> {
    if facts.s(b, "construct")? != Some("function_def") || facts.b(b, "decorated")? == Some(true) {
        return Ok(None);
    }
    let (Some(path), Some(node)) = (facts.s(b, "path")?, facts.i(b, "node")?) else { return Ok(None) };
    let Some(def) = facts.at("syn.definition", path, node)? else { return Ok(None) };
    let plain = facts.s(def, "definition_kind")? == Some("function")
        && facts.i(def, "decorators")? == Some(0)
        && facts.b(def, "is_async")? == Some(false)
        && facts.b(def, "is_generator")? == Some(false);
    Ok(if plain { Some(def) } else { None })
}
