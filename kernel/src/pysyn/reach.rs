//! THE REACH READING AT ITS FIRST NARROWING, and the binding test for four names of a module's own namespace, over
//! the facts document the Python half writes: functions from the facts and the paths of the modules the answer reads
//! to what they find, each with its file and line. They decide no word; a line that asks them reads what they
//! return. FastAPI's asking line is the only line that reads this reading. Django's and Flask's lines do not read it
//! until it is counted for them.
//!
//! SEEDS, each over facts the half writes: a name whose binding site's `qualified` has as its top part one of
//! `REACH_MODULES` (the import of such a module, under any alias or as `from` it); a call of one of
//! `REACH_BUILTINS` by its plain name, where the binding site's target is `builtin_name`; a load of one of
//! `REACH_ATTRIBUTES` anywhere on a chain.
//!
//! HANDS BACK A MODULE OBJECT (`hands_back`, one definition, which the attribute mark's later root rule calls too): a
//! call whose callee is `globals`, `vars`, `locals`, `getattr` or `__import__` by its plain builtin name; a call of
//! a function reached through a name bound by an import of `inspect`, `gc`, `sys`, `importlib` or `operator`; or a
//! call of such a call's result (`operator.attrgetter(...)(x)`). Under the flow, too: a call whose callee is a name
//! in reach, or a chain from one, whose seed is one of those modules (`g = inspect.getmodule; g(x)`); and a call of
//! a function of the files read by its name where any return of that function returns a value that reaches.
//!
//! THE ROOT CHAIN of a value: its attribute and item values, down to the name, the call or the other value it begins
//! at, and a call's callee. A call on the chain passes reach only where it hands back a module object; every other
//! call's result is an ordinary value, and so is a literal or any other value but the flow's forms below, each of
//! which hands its operand on unchanged, so that none of them is flow through any call's result.
//!
//! FLOW, per scope, to a fixed point: a name bound in a scope by an assignment, augmented or annotated assignment,
//! named expression, for target, with target or comprehension target, whose value reaches a seed, is in reach in that
//! scope, with the seed its first such binding reached; a reference whose binding site's `scope_found` and name are
//! such a scope and name is in reach. A value reaches where its root chain does, and where it is a conditional
//! expression, a boolean `or` or `and`, or a starred value, any operand of which reaches. Each name of a tuple or
//! list target is in reach where any element of the value's display reaches, not narrowed by position; a for or
//! comprehension target is in reach where any element of its iterable's display reaches. A parameter of a function
//! of the files read is in reach where, at any call of that function by its name, the argument bound to it, by
//! position or keyword, reaches; a starred argument that reaches puts every parameter in reach. A function whose
//! own name is handed on (loaded other than as a call's callee) or not resolved (bound more than once in its scope)
//! has its parameters not told: a store through one makes the mark return `Unread`. Where a value that reaches is
//! stored to an attribute named N of anything, a chain that loads `.N` of anything is in reach, by the name alone.
//!
//! `reach` (THE MARK): every store or deletion, of an attribute or of an item, in a module the answer reads, whose
//! target's root chain is in reach, with its place, its kind and the seed it reached. A call or a load alone is
//! never returned.
//!
//! `namespace_name` (THE FOUR NAMES, `FOUR_NAMES`): a binding of one of the four in a module scope of a file the
//! answer reads, and an attribute store or deletion of one of the four on any root. An item store into a namespace
//! (`globals()[...]`, `m.__dict__[...]`) is returned by the mark through its seed, not here.
//!
//! WHAT THEY READ. syn.reference (context, form, root_form, dotted, last, path, line), syn.binding_site (reference,
//! target, qualified, name, scope_found, site), syn.binding (construct, name, scope, path, line), syn.scope
//! (scope_kind), syn.call, syn.call_argument (call, position, keyword, is_star, is_double_star, value),
//! syn.definition (definition_kind, opens, bound_in, name), syn.parameter (definition, index, name, parameter_kind),
//! syn.statement (statement_class, scope), and syn.enclosure (ancestor, ancestor_class, inner, role, distance), at
//! distance 1 and, where a node is no enclosure's inner, further down. A fact of those kinds whose status is not
//! `known`, and which a reading would read, stops it: it returns `Unread` with that fact's id and nothing found, never
//! a guessed answer, as the write readings do. So does a binding of the flow's constructs whose value the enclosures
//! do not name.
//!
//! WHAT THE HALF DOES NOT WRITE. An attribute between a store's target and a call its root chain begins at
//! (`f().a[k] = v`) writes no reference of its own, so its name is not read; the chain is followed through it.

use std::collections::{BTreeMap, BTreeSet, HashMap};

use super::writes::Unread;
use crate::json::Value;

/// The reach builtins: kernel/src/flask/route.rs:3360 at the base (`REACH_BUILTINS`), sorted, as its comment says,
/// from the pinned interpreter's `dir(builtins)`.
pub const REACH_BUILTINS: [&str; 21] = [
    "__build_class__", "__import__", "__loader__", "__spec__", "breakpoint", "compile", "delattr", "dir", "eval",
    "exec", "getattr", "globals", "hasattr", "help", "locals", "object", "open", "setattr", "super", "type", "vars",
];

/// The reach modules: kernel/src/flask/route.rs:3361 at the base (`REACH_MODULES`), sorted, as its comment says,
/// from the pinned interpreter's `sys.stdlib_module_names`; and `linecache`, the one entry added (the line cache's
/// table the interpreter's source lookup reads).
pub const REACH_MODULES: [&str; 51] = [
    "_ctypes", "_frozen_importlib", "_frozen_importlib_external", "_imp", "_pickle", "annotationlib", "bdb",
    "builtins", "cProfile", "code", "codecs", "codeop", "collections", "compileall", "copy", "copyreg", "ctypes",
    "dataclasses", "dis", "doctest", "encodings", "gc", "idlelib", "importlib", "inspect", "logging", "marshal",
    "multiprocessing", "operator", "pdb", "pickle", "pkgutil", "profile", "py_compile", "pydoc", "rlcompleter", "runpy",
    "shelve", "site", "string", "subprocess", "sys", "threading", "timeit", "trace", "traceback", "types", "typing",
    "unittest", "zipimport", "linecache",
];

/// The reflective attributes: kernel/src/flask/route.rs:3362 at the base (`REACH_ATTRIBUTES`), sorted, as its
/// comment says, from the data model's special names.
pub const REACH_ATTRIBUTES: [&str; 53] = [
    "__annotate__", "__annotations__", "__base__", "__bases__", "__builtins__", "__cached__", "__call__", "__class__",
    "__class_getitem__", "__closure__", "__code__", "__defaults__", "__delattr__", "__delete__", "__dict__", "__dir__",
    "__func__", "__get__", "__getattr__", "__getattribute__", "__globals__", "__init__", "__init_subclass__",
    "__instancecheck__", "__kwdefaults__", "__loader__", "__module__", "__mro__", "__mro_entries__", "__new__",
    "__objclass__", "__path__", "__prepare__", "__self__", "__set__", "__set_name__", "__setattr__", "__spec__",
    "__static_attributes__", "__subclasscheck__", "__subclasses__", "__traceback__", "__type_params__", "__weakref__",
    "co_consts", "f_back", "f_builtins", "f_code", "f_globals", "f_locals", "mro", "tb_frame", "tb_next",
];

/// The builtins whose call hands back a module object or a namespace, by their plain names.
pub const HANDS_BACK_BUILTINS: [&str; 5] = ["globals", "vars", "locals", "getattr", "__import__"];

/// The modules a function reached through a name bound by their import hands back a module object or a namespace.
pub const HANDS_BACK_MODULES: [&str; 5] = ["inspect", "gc", "sys", "importlib", "operator"];

/// The four names of a module's own namespace, each with its source line: the sixth hand's notes, section 8 (the
/// notes' sha256 004f44d55d0eb39e33c64bdd24784dcf43d58eb25a5d937f87c18f60c5fb1360), and the seventh hand's notes,
/// section 2 (the notes' sha256 948f83b677efa791ab0db8a309d76d4dd7862cfebd15062d6361e2e6b2f1167b), for a file name
/// beginning `<frozen `.
pub const FOUR_NAMES: [(&str, &str); 4] = [
    ("__spec__", "sixth hand's notes:125"),
    ("__loader__", "sixth hand's notes:125"),
    ("__name__", "sixth hand's notes:122"),
    ("__file__", "seventh hand's notes:30"),
];

/// The constructs a name's binding flows reach by, each with the enclosing class and role its target stands in and
/// the role of the value.
const FLOW: [(&str, &str, &str, &str); 8] = [
    ("assign", "Assign", "targets", "value"),
    ("augmented_assign", "AugAssign", "target", "value"),
    ("annotated_assign", "AnnAssign", "target", "value"),
    ("named_expression", "NamedExpr", "target", "value"),
    ("for_target", "For", "target", "iter"),
    ("for_target", "AsyncFor", "target", "iter"),
    ("with_target", "withitem", "optional_vars", "context_expr"),
    ("comprehension_target", "comprehension", "target", "iter"),
];

/// The seed a root chain reached.
#[derive(Clone, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub enum Seed {
    Module(String),
    Builtin(String),
    Attribute(String),
}

impl Seed {
    pub fn word(&self) -> String {
        match self {
            Seed::Module(m) => format!("module:{m}"),
            Seed::Builtin(b) => format!("builtin:{b}"),
            Seed::Attribute(a) => format!("attribute:{a}"),
        }
    }
}

/// The kind of a store's target.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Kind {
    Attribute,
    Item,
}

impl Kind {
    pub fn word(self) -> &'static str {
        match self {
            Kind::Attribute => "attribute",
            Kind::Item => "item",
        }
    }
}

/// One store or deletion the mark returns.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Marked {
    pub path: String,
    pub line: i64,
    pub delete: bool,
    pub kind: Kind,
    pub seed: Seed,
}

/// The form of a use of one of the four names.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Use {
    Binding,
    Store,
    Delete,
}

impl Use {
    pub fn word(self) -> &'static str {
        match self {
            Use::Binding => "binding",
            Use::Store => "store",
            Use::Delete => "del",
        }
    }
}

/// One binding or store of the four names.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Named {
    pub path: String,
    pub line: i64,
    pub form: Use,
    pub name: String,
}

/// The facts document, read once: each fact's id, kind, status and values, in the document's order, with the
/// enclosures at distance 1 by their ancestor, and those further down by their ancestor too.
pub struct Doc<'a> {
    facts: Vec<Fact<'a>>,
    by_id: HashMap<&'a str, usize>,
    under: HashMap<&'a str, Vec<usize>>,
    above: HashMap<&'a str, usize>,
    deep: HashMap<&'a str, Vec<usize>>,
}

struct Fact<'a> {
    id: &'a str,
    kind: &'a str,
    known: bool,
    values: &'a Value,
}

impl<'a> Fact<'a> {
    fn s(&self, k: &str) -> Option<&'a str> {
        self.values.get(k).and_then(Value::as_str)
    }
    fn i(&self, k: &str) -> Option<i64> {
        match self.values.get(k) {
            Some(Value::Int(x)) => x.parse().ok(),
            _ => None,
        }
    }
}

/// The hash part of an id (`kind:hash`).
fn hash(id: &str) -> &str {
    id.split_once(':').map_or(id, |(_, h)| h)
}

impl<'a> Doc<'a> {
    /// The document's facts, from its list; an entry that is not a fact object, or an enclosure not known, is a stop
    /// of the reading (every chain is followed by the enclosures).
    pub fn new(list: &'a [Value]) -> Result<Doc<'a>, Unread> {
        let mut d = Doc { facts: Vec::with_capacity(list.len()), by_id: HashMap::new(), under: HashMap::new(),
                          above: HashMap::new(), deep: HashMap::new() };
        for f in list {
            let (Some(id), Some(kind), Some(status), Some(values)) =
                (f.get("id").and_then(Value::as_str), f.get("kind").and_then(Value::as_str),
                 f.get("status").and_then(Value::as_str), f.get("values"))
            else {
                return Err(Unread("an entry of the facts list that is no fact".to_string()));
            };
            let n = d.facts.len();
            d.facts.push(Fact { id, kind, known: status == "known", values });
            d.by_id.entry(id).or_insert(n);
        }
        for n in 0..d.facts.len() {
            let e = &d.facts[n];
            if e.kind != "syn.enclosure" {
                continue;
            }
            if !e.known {
                return Err(Unread(e.id.to_string()));
            }
            if e.i("distance") != Some(1) {
                if let Some(a) = e.s("ancestor") {
                    d.deep.entry(hash(a)).or_default().push(n);
                }
                continue;
            }
            if let (Some(a), Some(inner)) = (e.s("ancestor"), e.s("inner")) {
                d.under.entry(hash(a)).or_default().push(n);
                d.above.entry(hash(inner)).or_insert(n);
            }
        }
        Ok(d)
    }

    /// The fact of `kind` at the node of `h`, where one is written: known, or the reading stops.
    fn at(&self, kind: &str, h: &str) -> Result<Option<&Fact<'a>>, Unread> {
        let id = format!("{kind}:{h}");
        match self.by_id.get(id.as_str()).map(|&n| &self.facts[n]) {
            None => Ok(None),
            Some(f) if f.known => Ok(Some(f)),
            Some(_) => Err(Unread(id)),
        }
    }

    fn known(&self, id: &str) -> Result<&Fact<'a>, Unread> {
        match self.by_id.get(id).map(|&n| &self.facts[n]) {
            Some(f) if f.known => Ok(f),
            _ => Err(Unread(id.to_string())),
        }
    }

    /// The node under the node of `h` in one of `roles`, where the ancestor's class is one of `classes`: its hash.
    /// Where the half writes no enclosure at distance 1 to it (a conditional expression or a boolean operation is
    /// no enclosure's inner), it is found from one further down in that role, climbed by the enclosures at distance
    /// 1 to the node directly under `h`.
    fn child(&self, h: &str, classes: &[&str], roles: &[&str]) -> Option<&'a str> {
        let ok = |e: &Fact<'a>| {
            e.s("ancestor_class").is_some_and(|c| classes.contains(&c))
                && e.s("role").is_some_and(|r| roles.contains(&r))
        };
        let near = self.under.get(h).and_then(|v| {
            v.iter().map(|&n| &self.facts[n]).find_map(|e| if ok(e) { e.s("inner").map(hash) } else { None })
        });
        if near.is_some() {
            return near;
        }
        self.deep.get(h)?.iter().map(|&n| &self.facts[n]).filter(|e| ok(e)).find_map(|e| {
            let mut at = hash(e.s("inner")?);
            for _ in 1..e.i("distance")? {
                let up = &self.facts[*self.above.get(at)?];
                if hash(up.s("ancestor")?) == h {
                    return None;
                }
                at = hash(up.s("ancestor")?);
            }
            // the node reached must be directly under `h`, which no enclosure at distance 1 names
            if self.above.get(at).is_none() { Some(at) } else { None }
        })
    }

    /// Every node under the node of `h` in one of `roles`, where the ancestor's class is one of `classes`: the hashes.
    fn children(&self, h: &str, classes: &[&str], roles: &[&str]) -> Vec<&'a str> {
        let Some(under) = self.under.get(h) else { return Vec::new() };
        under
            .iter()
            .map(|&n| &self.facts[n])
            .filter(|e| {
                e.s("ancestor_class").is_some_and(|c| classes.contains(&c))
                    && e.s("role").is_some_and(|r| roles.contains(&r))
            })
            .filter_map(|e| e.s("inner").map(hash))
            .collect()
    }

    /// The binding site of a reference, where one is written: the binding site kind's fact at the reference's own
    /// place, known; a site written not known stops the reading.
    fn site_of(&self, r: &Fact<'a>) -> Result<Option<&Fact<'a>>, Unread> {
        match self.at("syn.binding_site", hash(r.id))? {
            Some(f) if f.s("reference") == Some(r.id) => Ok(Some(f)),
            Some(f) => Err(Unread(f.id.to_string())),
            None => Ok(None),
        }
    }
}

/// The top part of a binding site's qualified name, where the site is an import's.
fn imported_top<'a>(bs: &Fact<'a>) -> Option<&'a str> {
    if bs.s("target") != Some("outside_input") {
        return None;
    }
    bs.s("qualified").map(|q| q.split('.').next().unwrap_or(q))
}

/// What the flow holds in reach: the scopes' names, each with the seed its binding reached; the functions of the
/// files read whose return reaches, by their definition's hash; and the attribute names a value that reaches is
/// stored to.
#[derive(Default)]
struct InReach<'a> {
    names: BTreeMap<(&'a str, &'a str), BTreeSet<Seed>>,
    returns: BTreeMap<&'a str, BTreeSet<Seed>>,
    holders: BTreeMap<&'a str, BTreeSet<Seed>>,
}

/// Every seed a Name reference reaches: an import of a reach module, and every seed in reach for its scope and name.
fn name_seeds<'a>(d: &Doc<'a>, r: &Fact<'a>, live: &InReach<'a>) -> Result<BTreeSet<Seed>, Unread> {
    let mut out = BTreeSet::new();
    let Some(bs) = d.site_of(r)? else { return Ok(out) };
    if let Some(top) = imported_top(bs) {
        if REACH_MODULES.contains(&top) {
            out.insert(Seed::Module(top.to_string()));
        }
    }
    if let (Some(scope), Some(name)) = (bs.s("scope_found"), bs.s("name")) {
        if let Some(seeds) = live.names.get(&(scope, name)) {
            out.extend(seeds.iter().cloned());
        }
    }
    Ok(out)
}

/// Every seed a chain reference reaches: its root name's seeds, every reflective attribute it loads, and every
/// attribute it loads that a value in reach is stored to.
fn chain_seeds<'a>(d: &Doc<'a>, r: &Fact<'a>, loaded: &[&str], live: &InReach<'a>) -> Result<BTreeSet<Seed>, Unread> {
    let mut out = name_seeds(d, r, live)?;
    for a in loaded {
        if REACH_ATTRIBUTES.contains(a) {
            out.insert(Seed::Attribute((*a).to_string()));
        }
        if let Some(seeds) = live.holders.get(a) {
            out.extend(seeds.iter().cloned());
        }
    }
    Ok(out)
}

/// The attributes a chain reference loads: every part after its root, but the last where the reference stores or
/// deletes it (an attribute chain's own target).
fn loaded<'a>(r: &Fact<'a>) -> Result<Vec<&'a str>, Unread> {
    let dotted = r.s("dotted").ok_or_else(|| Unread(r.id.to_string()))?;
    let mut parts: Vec<&str> = dotted.split('.').skip(1).collect();
    if r.s("form") == Some("attribute_chain") && r.s("context") != Some("load") {
        parts.pop();
    }
    Ok(parts)
}

/// HANDS BACK A MODULE OBJECT: whether the call at the node of `h` is one, by the one definition of the module's
/// doc comment.
pub fn hands_back(d: &Doc<'_>, h: &str) -> Result<bool, Unread> {
    let Some(callee) = d.child(h, &["Call"], &["func"]) else { return Ok(false) };
    if d.at("syn.call", callee)?.is_some() {
        return hands_back(d, callee);
    }
    let Some(r) = d.at("syn.reference", callee)? else { return Ok(false) };
    if !matches!(r.s("form"), Some("name" | "attribute_chain")) {
        return Ok(false);
    }
    let Some(bs) = d.site_of(r)? else { return Ok(false) };
    if r.s("form") == Some("name") && bs.s("target") == Some("builtin_name")
        && bs.s("name").is_some_and(|n| HANDS_BACK_BUILTINS.contains(&n))
    {
        return Ok(true);
    }
    Ok(imported_top(bs).is_some_and(|t| HANDS_BACK_MODULES.contains(&t)))
}

/// HANDS BACK A MODULE OBJECT under the flow: by the one definition, or where the callee, or the call whose result
/// is called, is a name in reach, or a chain from one, whose seed is a hands-back module, or a function of the
/// files read whose return reaches.
fn hands_back_in<'a>(d: &Doc<'a>, h: &str, live: &InReach<'a>) -> Result<bool, Unread> {
    if hands_back(d, h)? {
        return Ok(true);
    }
    let Some(callee) = d.child(h, &["Call"], &["func"]) else { return Ok(false) };
    if d.at("syn.call", callee)?.is_some() {
        return hands_back_in(d, callee, live);
    }
    let Some(r) = d.at("syn.reference", callee)? else { return Ok(false) };
    if !matches!(r.s("form"), Some("name" | "attribute_chain")) {
        return Ok(false);
    }
    let Some(bs) = d.site_of(r)? else { return Ok(false) };
    if r.s("form") == Some("name") && returned_seeds(bs, live).is_some_and(|s| !s.is_empty()) {
        return Ok(true);
    }
    let (Some(scope), Some(name)) = (bs.s("scope_found"), bs.s("name")) else { return Ok(false) };
    Ok(live
        .names
        .get(&(scope, name))
        .is_some_and(|seeds| seeds.iter().any(|s| matches!(s, Seed::Module(m) if HANDS_BACK_MODULES.contains(&m.as_str())))))
}

/// Every seed the return of the function a binding site names reaches, where the site is a function's of the files
/// read whose return reaches.
fn returned_seeds<'a, 'b>(bs: &Fact<'a>, live: &'b InReach<'a>) -> Option<&'b BTreeSet<Seed>> {
    live.returns.get(hash(bs.s("site")?))
}

/// Every seed the root chain of the value at the node of `h` reaches.
fn value_seeds<'a>(d: &Doc<'a>, h: &'a str, live: &InReach<'a>) -> Result<BTreeSet<Seed>, Unread> {
    let mut out = BTreeSet::new();
    if let Some(r) = d.at("syn.reference", h)? {
        return match r.s("form") {
            Some("name") => name_seeds(d, r, live),
            Some("attribute_chain" | "subscript_on_chain") => chain_seeds(d, r, &loaded(r)?, live),
            Some("other_root") => {
                if r.s("context") == Some("load") {
                    if let Some(a) = r.s("last").filter(|a| REACH_ATTRIBUTES.contains(a)) {
                        out.insert(Seed::Attribute(a.to_string()));
                    }
                    if let Some(seeds) = r.s("last").and_then(|a| live.holders.get(a)) {
                        out.extend(seeds.iter().cloned());
                    }
                }
                if let Some(inner) = d.child(h, &["Attribute", "Subscript"], &["value"]) {
                    out.extend(value_seeds(d, inner, live)?);
                }
                Ok(out)
            }
            _ => Ok(out),
        };
    }
    if d.at("syn.call", h)?.is_some() {
        let Some(callee) = d.child(h, &["Call"], &["func"]) else { return Ok(out) };
        if let Some(r) = d.at("syn.reference", callee)? {
            if r.s("form") == Some("name") {
                if let Some(bs) = d.site_of(r)? {
                    if bs.s("target") == Some("builtin_name") {
                        if let Some(n) = bs.s("name").filter(|n| REACH_BUILTINS.contains(n)) {
                            out.insert(Seed::Builtin(n.to_string()));
                        }
                    }
                    if let Some(seeds) = returned_seeds(bs, live) {
                        out.extend(seeds.iter().cloned());
                    }
                }
            }
        }
        if hands_back_in(d, h, live)? {
            out.extend(value_seeds(d, callee, live)?);
        }
        return Ok(out);
    }
    // a conditional expression, a boolean operation or a starred value hands any operand on unchanged
    for inner in d.children(h, &["IfExp", "BoolOp", "Starred"], &["body", "orelse", "values", "value"]) {
        out.extend(value_seeds(d, inner, live)?);
    }
    // an inner Attribute or Subscript writes no reference of its own: go on down the chain
    if let Some(inner) = d.child(h, &["Attribute", "Subscript"], &["value"]) {
        out.extend(value_seeds(d, inner, live)?);
    }
    Ok(out)
}

/// Every seed any element of the display at the node of `h` reaches, nested displays and starred elements within it
/// too, and every seed the value itself reaches.
fn display_seeds<'a>(d: &Doc<'a>, h: &'a str, live: &InReach<'a>) -> Result<BTreeSet<Seed>, Unread> {
    let mut out = BTreeSet::new();
    for inner in d.children(h, &["Tuple", "List", "Set"], &["elts"]) {
        out.extend(display_seeds(d, inner, live)?);
    }
    out.extend(value_seeds(d, h, live)?);
    Ok(out)
}

/// The value of a binding of the flow's constructs: its node's hash, by the enclosures from its target up, and
/// whether the value's display is read element by element (an unpacked target, or a for or comprehension target);
/// none where the statement holds no value (an annotation alone).
fn value_of<'a>(d: &Doc<'a>, b: &Fact<'a>, construct: &str) -> Result<Option<(&'a str, bool)>, Unread> {
    value_above(d, hash(b.id), Some(construct)).ok_or_else(|| Unread(b.id.to_string()))
}

/// The value the target at the node of `h` is bound or stored to, by the enclosures from it up, under the flow's
/// constructs (`construct`'s alone where one is given); `None` where no construct's target holds it.
fn value_above<'a>(d: &Doc<'a>, h: &'a str, construct: Option<&str>) -> Option<Option<(&'a str, bool)>> {
    let mut at = h;
    let mut unpacked = false;
    for _ in 0..64 {
        let &n = d.above.get(at)?;
        let e = &d.facts[n];
        let (Some(class), Some(role), Some(anc)) = (e.s("ancestor_class"), e.s("role"), e.s("ancestor")) else {
            return None;
        };
        if let Some(&(c, _, _, vrole)) =
            FLOW.iter().find(|(c, k, t, _)| construct.is_none_or(|x| x == *c) && *k == class && *t == role)
        {
            let each = unpacked || matches!(c, "for_target" | "comprehension_target");
            return Some(d.child(hash(anc), &[class], &[vrole]).map(|v| (v, each)));
        }
        if !matches!(class, "Tuple" | "List" | "Starred") {
            return None;
        }
        unpacked |= class != "Starred";
        at = hash(anc);
    }
    None
}

/// A parameter of a function of the files read: its function's scope, its name, its index and its kind.
type Param<'a> = (&'a str, &'a str, Option<i64>, &'a str);

/// An argument at a call of a function of the files read by its name: the function's definition hash, the
/// argument's value, whether it is starred, its keyword and its position.
type Arg<'a> = (&'a str, &'a str, bool, Option<&'a str>, Option<i64>);

/// The parameters of the function of `def` an argument is bound to: every one for a starred argument; by keyword the
/// one of that name, else the keywords' catch-all; by position the one at that index, else the positions' catch-all.
fn bound_to<'a>(params: &[(&'a str, Param<'a>)], a: &Arg<'a>) -> Vec<(&'a str, &'a str)> {
    let (def, _, star, keyword, position) = *a;
    let of: Vec<&Param<'a>> = params.iter().filter(|(x, _)| *x == def).map(|(_, p)| p).collect();
    let pick = |f: &dyn Fn(&Param<'a>) -> bool| -> Vec<(&'a str, &'a str)> {
        of.iter().filter(|p| f(p)).map(|p| (p.0, p.1)).collect()
    };
    if star {
        return pick(&|_| true);
    }
    let named = match (keyword, position) {
        (Some(k), _) => pick(&|p| p.1 == k && p.3 != "positional_only"),
        (None, Some(i)) => pick(&|p| p.2 == Some(i) && matches!(p.3, "positional_only" | "positional_or_keyword")),
        (None, None) => Vec::new(),
    };
    if !named.is_empty() {
        return named;
    }
    match (keyword, position) {
        (Some(_), _) => pick(&|p| p.3 == "var_keyword"),
        (None, Some(_)) => pick(&|p| p.3 == "var_positional"),
        (None, None) => Vec::new(),
    }
}

/// FLOW: the names in reach in each scope, the functions whose return reaches and the attribute names a value that
/// reaches is stored to, to a fixed point; and the parameters not told, each by its function's scope and its name.
fn flow<'a>(d: &Doc<'a>) -> Result<(InReach<'a>, Vec<(&'a str, &'a str)>), Unread> {
    let stop = |f: &Fact<'_>| Unread(f.id.to_string());
    let mut bound = Vec::new();
    let mut count: HashMap<(&'a str, &'a str), usize> = HashMap::new();
    for b in d.facts.iter().filter(|f| f.kind == "syn.binding") {
        if !b.known {
            return Err(stop(b));
        }
        if let (Some(scope), Some(name)) = (b.s("scope"), b.s("name")) {
            *count.entry((scope, name)).or_default() += 1;
        }
        let Some(c) = b.s("construct").filter(|c| FLOW.iter().any(|(x, _, _, _)| x == c)) else { continue };
        let (Some(scope), Some(name)) = (b.s("scope"), b.s("name")) else { return Err(stop(b)) };
        if let Some((value, each)) = value_of(d, b, c)? {
            bound.push((scope, name, value, each));
        }
    }
    // the functions of the files read, by their definition's hash: the scope each opens, where its name is bound
    let mut defs: HashMap<&'a str, (&'a str, &'a str, &'a str)> = HashMap::new();
    let mut params: Vec<(&'a str, Param<'a>)> = Vec::new();
    let (mut calls, mut args, mut rets, mut holds) = (HashMap::new(), Vec::new(), Vec::new(), Vec::new());
    let mut handed: Vec<&'a str> = Vec::new();
    for f in &d.facts {
        if matches!(f.kind, "syn.definition" | "syn.parameter" | "syn.call" | "syn.call_argument" | "syn.statement")
            && !f.known
        {
            return Err(stop(f));
        }
        if f.kind == "syn.definition" && f.s("definition_kind") == Some("function") {
            let (Some(opens), Some(bound_in), Some(name)) = (f.s("opens"), f.s("bound_in"), f.s("name")) else {
                return Err(stop(f));
            };
            defs.insert(hash(f.id), (opens, bound_in, name));
        }
    }
    for f in &d.facts {
        match f.kind {
            "syn.parameter" => {
                let Some(&(opens, _, _)) = f.s("definition").and_then(|x| defs.get(hash(x))) else { continue };
                let (Some(name), Some(kind)) = (f.s("name"), f.s("parameter_kind")) else { return Err(stop(f)) };
                params.push((hash(f.s("definition").unwrap_or_default()), (opens, name, f.i("index"), kind)));
            }
            "syn.call" => {
                let Some(callee) = d.child(hash(f.id), &["Call"], &["func"]) else { continue };
                let Some(r) = d.at("syn.reference", callee)? else { continue };
                if r.s("form") != Some("name") {
                    continue;
                }
                let Some(bs) = d.site_of(r)? else { continue };
                if let Some(def) = bs.s("site").map(hash).filter(|h| defs.contains_key(h)) {
                    calls.insert(hash(f.id), def);
                }
            }
            "syn.reference" if f.s("form") == Some("name") && f.s("context") == Some("load") => {
                let Some(bs) = d.site_of(f)? else { continue };
                let Some(def) = bs.s("site").map(hash).filter(|h| defs.contains_key(h)) else { continue };
                let callee = d.above.get(hash(f.id)).map(|&n| &d.facts[n]).is_some_and(|e| {
                    e.s("ancestor_class") == Some("Call") && e.s("role") == Some("func")
                });
                if !callee {
                    handed.push(def);
                }
            }
            "syn.reference" if matches!(f.s("context"), Some("store" | "update")) => {
                let Some(n) = f.s("last").filter(|_| target_kind(f) == Some(Kind::Attribute)) else { continue };
                if let Some(Some((value, each))) = value_above(d, hash(f.id), None) {
                    holds.push((n, value, each));
                }
            }
            "syn.statement" if f.s("statement_class") == Some("Return") => {
                let Some(def) = defs.iter().find(|(_, x)| Some(x.0) == f.s("scope")).map(|(h, _)| *h) else {
                    continue;
                };
                if let Some(value) = d.child(hash(f.id), &["Return"], &["value"]) {
                    rets.push((def, value));
                }
            }
            _ => {}
        }
    }
    for f in d.facts.iter().filter(|f| f.kind == "syn.call_argument") {
        let Some(&def) = f.s("call").and_then(|c| calls.get(hash(c))) else { continue };
        let Some(value) = f.s("value").map(hash) else { return Err(stop(f)) };
        let flag = |k: &str| matches!(f.values.get(k), Some(Value::Bool(true)));
        args.push((def, value, flag("is_star") || flag("is_double_star"), f.s("keyword"), f.i("position")));
    }
    // a function whose name is handed on or bound more than once in its scope: its parameters are not told
    let untold: Vec<(&'a str, &'a str)> = params
        .iter()
        .filter(|(def, _)| handed.contains(def) || defs.get(def).is_some_and(|x| count.get(&(x.1, x.2)) > Some(&1)))
        .map(|(_, p)| (p.0, p.1))
        .collect();
    let mut live = InReach::default();
    loop {
        let mut grew = false;
        for &(scope, name, value, each) in &bound {
            let seeds = if each { display_seeds(d, value, &live)? } else { value_seeds(d, value, &live)? };
            if !seeds.is_empty() {
                let entry = live.names.entry((scope, name)).or_default();
                for s in seeds {
                    if entry.insert(s) {
                        grew = true;
                    }
                }
            }
        }
        for a in &args {
            let to = bound_to(&params, a);
            if to.is_empty() {
                continue;
            }
            let seeds = value_seeds(d, a.1, &live)?;
            if !seeds.is_empty() {
                for k in to {
                    let entry = live.names.entry(k).or_default();
                    for s in &seeds {
                        if entry.insert(s.clone()) {
                            grew = true;
                        }
                    }
                }
            }
        }
        for &(def, value) in &rets {
            let seeds = value_seeds(d, value, &live)?;
            if !seeds.is_empty() {
                let entry = live.returns.entry(def).or_default();
                for s in seeds {
                    if entry.insert(s) {
                        grew = true;
                    }
                }
            }
        }
        for &(n, value, each) in &holds {
            let seeds = if each { display_seeds(d, value, &live)? } else { value_seeds(d, value, &live)? };
            if !seeds.is_empty() {
                let entry = live.holders.entry(n).or_default();
                for s in seeds {
                    if entry.insert(s) {
                        grew = true;
                    }
                }
            }
        }
        if !grew {
            return Ok((live, untold));
        }
    }
}

/// A store's or deletion's target, of an attribute or an item: its kind, by its reference's form.
fn target_kind(r: &Fact<'_>) -> Option<Kind> {
    match r.s("form") {
        Some("attribute_chain") => Some(Kind::Attribute),
        Some("subscript_on_chain") => Some(Kind::Item),
        // the half sets `last` on an `other_root` reference only where its target is an Attribute
        Some("other_root") => Some(if r.s("last").is_some() { Kind::Attribute } else { Kind::Item }),
        _ => None,
    }
}

/// THE MARK: every store or deletion, of an attribute or an item, in a module the answer reads, whose target's root
/// chain is in reach, in the document's order.
pub fn reach(list: &[Value], paths: &[&str]) -> Result<Vec<Marked>, Unread> {
    let d = Doc::new(list)?;
    let (live, untold) = flow(&d)?;
    let mut out = Vec::new();
    for r in d.facts.iter().filter(|f| f.kind == "syn.reference") {
        let Some(path) = r.s("path") else { continue };
        if !paths.contains(&path) {
            continue;
        }
        if !r.known {
            return Err(Unread(r.id.to_string()));
        }
        let delete = match r.s("context") {
            Some("store" | "update") => false,
            Some("delete") => true,
            _ => continue,
        };
        let Some(kind) = target_kind(r) else { continue };
        if r.s("form") != Some("other_root") {
            if let Some(bs) = d.site_of(r)? {
                if let (Some(scope), Some(name)) = (bs.s("scope_found"), bs.s("name")) {
                    if untold.contains(&(scope, name)) {
                        return Err(Unread(r.id.to_string()));
                    }
                }
            }
        }
        let seeds = match r.s("form") {
            Some("other_root") => match d.child(hash(r.id), &["Attribute", "Subscript"], &["value"]) {
                Some(inner) => value_seeds(&d, inner, &live)?,
                None => BTreeSet::new(),
            },
            _ => chain_seeds(&d, r, &loaded(r)?, &live)?,
        };
        if let Some(seed) = seeds.into_iter().next() {
            out.push(Marked { path: path.to_string(), line: r.i("line").unwrap_or(0), delete, kind, seed });
        }
    }
    Ok(out)
}

/// THE FOUR NAMES: every binding of one in a module scope of a file the answer reads, and every attribute store or
/// deletion of one on any root there, in the document's order.
pub fn namespace_name(list: &[Value], paths: &[&str]) -> Result<Vec<Named>, Unread> {
    let d = Doc::new(list)?;
    let four = |n: &str| FOUR_NAMES.iter().any(|(x, _)| *x == n);
    let mut out = Vec::new();
    for f in &d.facts {
        if !matches!(f.kind, "syn.binding" | "syn.reference") {
            continue;
        }
        let Some(path) = f.s("path") else { continue };
        if !paths.contains(&path) {
            continue;
        }
        if !f.known {
            return Err(Unread(f.id.to_string()));
        }
        let line = f.i("line").unwrap_or(0);
        if f.kind == "syn.binding" {
            let Some(name) = f.s("name").filter(|n| four(n)) else { continue };
            let scope = f.s("scope").ok_or_else(|| Unread(f.id.to_string()))?;
            if d.known(scope)?.s("scope_kind") == Some("module") {
                out.push(Named { path: path.to_string(), line, form: Use::Binding, name: name.to_string() });
            }
            continue;
        }
        let form = match f.s("context") {
            Some("store" | "update") => Use::Store,
            Some("delete") => Use::Delete,
            _ => continue,
        };
        if target_kind(f) != Some(Kind::Attribute) {
            continue;
        }
        if let Some(name) = f.s("last").filter(|n| four(n)) {
            out.push(Named { path: path.to_string(), line, form, name: name.to_string() });
        }
    }
    Ok(out)
}

#[cfg(test)]
mod tests {
    use super::*;

    fn fact(id: &str, kind: &str, values: Vec<(&str, Value)>) -> Value {
        Value::Obj(vec![
            ("id".into(), Value::Str(id.into())),
            ("kind".into(), Value::Str(kind.into())),
            ("status".into(), Value::Str("known".into())),
            ("values".into(), Value::Obj(values.into_iter().map(|(k, v)| (k.into(), v)).collect())),
        ])
    }

    fn s(t: &str) -> Value { Value::Str(t.into()) }
    fn i(n: usize) -> Value { Value::Int(n.to_string()) }

    #[test]
    fn binding_order_does_not_hide_hands_back_module_seed() {
        let build = |importlib_first: bool| -> Vec<Value> {
            let (first_v, second_v) = if importlib_first { ("v_imp", "v_log") } else { ("v_log", "v_imp") };
            vec![
                fact("syn.scope:s0", "syn.scope", vec![("scope_kind", s("module"))]),
                // Two assignments to x: x = logging and x = importlib
                fact("syn.binding:b1", "syn.binding", vec![("scope", s("syn.scope:s0")), ("name", s("x")), ("construct", s("assign"))]),
                fact("syn.binding:b2", "syn.binding", vec![("scope", s("syn.scope:s0")), ("name", s("x")), ("construct", s("assign"))]),
                fact("syn.reference:v_log", "syn.reference", vec![("form", s("name")), ("context", s("load"))]),
                fact("syn.binding_site:v_log", "syn.binding_site", vec![
                    ("reference", s("syn.reference:v_log")), ("target", s("outside_input")), ("qualified", s("logging")),
                ]),
                fact("syn.reference:v_imp", "syn.reference", vec![("form", s("name")), ("context", s("load"))]),
                fact("syn.binding_site:v_imp", "syn.binding_site", vec![
                    ("reference", s("syn.reference:v_imp")), ("target", s("outside_input")), ("qualified", s("importlib")),
                ]),
                fact("syn.enclosure:eb1", "syn.enclosure", vec![
                    ("ancestor", s("stmt:a1")), ("inner", s("syn.binding:b1")),
                    ("ancestor_class", s("Assign")), ("role", s("targets")), ("distance", i(1)),
                ]),
                fact("syn.enclosure:ev1", "syn.enclosure", vec![
                    ("ancestor", s("stmt:a1")), ("inner", s(&format!("syn.reference:{first_v}"))),
                    ("ancestor_class", s("Assign")), ("role", s("value")), ("distance", i(1)),
                ]),
                fact("syn.enclosure:eb2", "syn.enclosure", vec![
                    ("ancestor", s("stmt:a2")), ("inner", s("syn.binding:b2")),
                    ("ancestor_class", s("Assign")), ("role", s("targets")), ("distance", i(1)),
                ]),
                fact("syn.enclosure:ev2", "syn.enclosure", vec![
                    ("ancestor", s("stmt:a2")), ("inner", s(&format!("syn.reference:{second_v}"))),
                    ("ancestor_class", s("Assign")), ("role", s("value")), ("distance", i(1)),
                ]),
                // Call x("m").attr = 1 -> attribute store through call whose callee is x
                fact("syn.call:c1", "syn.call", vec![]),
                fact("syn.reference:r_callee", "syn.reference", vec![("form", s("name")), ("context", s("load"))]),
                fact("syn.binding_site:r_callee", "syn.binding_site", vec![
                    ("reference", s("syn.reference:r_callee")), ("scope_found", s("syn.scope:s0")), ("name", s("x")),
                ]),
                fact("syn.enclosure:efunc", "syn.enclosure", vec![
                    ("ancestor", s("syn.call:c1")), ("inner", s("syn.reference:r_callee")),
                    ("ancestor_class", s("Call")), ("role", s("func")), ("distance", i(1)),
                ]),
                fact("syn.reference:r_store", "syn.reference", vec![
                    ("path", s("app.py")), ("line", i(10)), ("form", s("other_root")),
                    ("context", s("store")), ("last", s("attr")),
                ]),
                fact("syn.enclosure:eattr", "syn.enclosure", vec![
                    ("ancestor", s("syn.reference:r_store")), ("inner", s("syn.call:c1")),
                    ("ancestor_class", s("Attribute")), ("role", s("value")), ("distance", i(1)),
                ]),
            ]
        };
        let m_imp_first = reach(&build(true), &["app.py"]).unwrap();
        let m_log_first = reach(&build(false), &["app.py"]).unwrap();
        assert_eq!(m_imp_first.len(), 1);
        assert_eq!(m_imp_first[0].seed, Seed::Module("importlib".to_string()));
        assert_eq!(m_imp_first, m_log_first);
    }
}
