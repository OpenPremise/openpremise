//! THE TWO READINGS OF THE RULE OF WRITES, over the facts document the Python half writes: functions from the
//! facts, a credited def's binding and the asking line's closed lists to what they find, each with its file, line
//! and form. They decide no word; a line that asks them reads what they return. No line asks them yet.
//!
//! `stores` (R-STORES): every attribute store or deletion written in a module the answer reads, with its target's
//! root form and its attribute, and its marks: W2a where the root is the credited name, the module itself or the
//! module table by any spelling; W2b where the attribute is on the line's list; W3 where the attribute is a
//! function's own changeable part by the reference, through any root. THE LOCAL ROOT: a store on a function's local
//! is returned as a read target and marked none only where every binding of that name in that function is a `def`,
//! a `lambda` or a `class` statement of it; a local bound any other way (a parameter, a loop's target, an
//! assignment, a `with` or `except` target) is marked by its attribute exactly as root `other` is, W2b and W3 by the
//! lists, and so are `self` and `cls`. What the local is bound by is read from the half's binding facts in that
//! function's scope; a binding fact written not known stops the reading (`Unread`).
//!
//! `handings` (R-HANDINGS): every site of the credited def's binding that is a call's argument (other than a call
//! of the line's registration forms), an assigned value, or an element of a list, tuple, set or dict display. Not
//! returned: a call OF the name, a decorator application, a site at the line's read places, and a name the site of
//! another binding resolves to (a local that shares the name, a parameter that shadows it).
//!
//! WHAT THEY READ. syn.reference (context, form, root_form, root, last, parts, parent_role, scope), syn.binding_site
//! (reference, site, qualified), syn.binding (construct, scope, name), syn.scope (kind), syn.enclosure at distance 1
//! (ancestor, ancestor_class, role), syn.call_argument (value, call), syn.call (dotted) and pysyn.module_name
//! (module). A fact of those kinds whose status is not `known`, and which a reading would read, stops it: it returns
//! `Unread` with that fact's id and nothing found, never a guessed form.
//!
//! THE ROOT OF A SUBSCRIPT. The half writes a store whose target begins at a subscript (`s.modules[k].a = v`) as
//! `other_root` with root form `other`, and the subscript itself as a load reference whose parent is the store's
//! Attribute (its `value`). The reading joins the two: the store's node is the enclosure's ancestor, at the same
//! hash. The module table is the subscript's chain `modules` on a name bound to `sys`, or a name bound to
//! `sys.modules`, by the binding site's `qualified`.

use crate::json::Value;

/// The function object's writable attributes and the cell object's writable attribute the closure's cells are
/// reached through, each with its line in the 3.14.8 reference's data model (Doc/reference/datamodel.rst).
pub const W3_LIST: [(&str, &str); 12] = [
    ("__doc__", "datamodel.rst:623"),
    ("__name__", "datamodel.rst:626"),
    ("__qualname__", "datamodel.rst:630"),
    ("__module__", "datamodel.rst:636"),
    ("__defaults__", "datamodel.rst:640"),
    ("__code__", "datamodel.rst:645"),
    ("__dict__", "datamodel.rst:649"),
    ("__annotations__", "datamodel.rst:653"),
    ("__annotate__", "datamodel.rst:664"),
    ("__kwdefaults__", "datamodel.rst:670"),
    ("__type_params__", "datamodel.rst:674"),
    ("cell_contents", "datamodel.rst:597"),
];

/// The standard library's part of W2b: what the coroutine test, signature and unwrap read (Lib/inspect.py) and what
/// the wrapper-updating function sets (Lib/functools.py), each with its line in the 3.14.8 source archive.
pub const STDLIB_W2B: [(&str, &str); 21] = [
    ("__func__", "inspect.py:297"),
    ("__code__", "inspect.py:303"),
    ("_is_coroutine_marker", "inspect.py:319"),
    ("__wrapped__", "inspect.py:691"),
    ("__name__", "inspect.py:2090"),
    ("__code__", "inspect.py:2091"),
    ("__defaults__", "inspect.py:2092"),
    ("__kwdefaults__", "inspect.py:2093"),
    ("__self__", "inspect.py:2285"),
    ("__text_signature__", "inspect.py:2307"),
    ("__func__", "inspect.py:2448"),
    ("__signature__", "inspect.py:2468"),
    ("__partialmethod__", "inspect.py:2480"),
    ("__module__", "functools.py:32"),
    ("__qualname__", "functools.py:32"),
    ("__doc__", "functools.py:32"),
    ("__annotate__", "functools.py:33"),
    ("__type_params__", "functools.py:33"),
    ("__dict__", "functools.py:34"),
    ("__wrapped__", "functools.py:61"),
    ("__name__", "functools.py:32"),
];

/// The asking line's closed lists.
pub struct Lists<'a> {
    /// W2b: the attributes the line reads off a credited def (the standard library's part and the line's own)
    pub w2b: &'a [&'a str],
    /// the dotted names of the calls the line registers a def by: an argument of one is no handing-on
    pub registration: &'a [&'a str],
    /// the line's read places, each a path and a line: a site there is no handing-on
    pub read_places: &'a [(&'a str, i64)],
    /// the paths of the modules the answer reads
    pub paths: &'a [&'a str],
    /// the form's names: the names the line credits (a guard, a registration's function, the application's name)
    /// and the framework names its sentences read; a closed list the line hands in, which this module does not fix
    pub form_names: &'a [&'a str],
}

/// The root form of a store's target.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Root {
    Credited,
    Module,
    ModuleTable,
    Call,
    Subscript,
    SelfOrCls,
    Local,
    Other,
}

impl Root {
    pub fn word(self) -> &'static str {
        match self {
            Root::Credited => "credited",
            Root::Module => "module",
            Root::ModuleTable => "module_table",
            Root::Call => "call",
            Root::Subscript => "subscript",
            Root::SelfOrCls => "self_cls",
            Root::Local => "local",
            Root::Other => "other",
        }
    }
}

/// One store or deletion found.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Store {
    pub path: String,
    pub line: i64,
    pub delete: bool,
    pub root: Root,
    pub attribute: String,
    pub w2a: bool,
    pub w2b: bool,
    pub w3: bool,
    /// REBIND: the store's attribute is one of the line's form names, on every root (self or cls and a local
    /// among them: a local can hold the module object). A load is never marked.
    ///
    /// FastAPI's asking line is the only line that reads this mark. Django's and Flask's lines do not read it until
    /// the rule about the store's root is in it and counted.
    pub rebind: bool,
}

/// The form of a handing-on.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Handed {
    Argument,
    Assigned,
    Element,
}

impl Handed {
    pub fn word(self) -> &'static str {
        match self {
            Handed::Argument => "argument",
            Handed::Assigned => "assigned",
            Handed::Element => "element",
        }
    }
}

/// One handing-on found.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Handing {
    pub path: String,
    pub line: i64,
    pub form: Handed,
}

/// A fact a reading needed and could not read: its id (or the kind and place it was asked by).
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Unread(pub String);

/// The facts document, read once: each fact's id, kind, status and values.
pub struct Doc<'a> {
    facts: Vec<Fact<'a>>,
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
    /// The document's facts, from its list; an entry that is not a fact object is a stop of the reading.
    pub fn new(list: &'a [Value]) -> Result<Doc<'a>, Unread> {
        let mut facts = Vec::with_capacity(list.len());
        for f in list {
            let (Some(id), Some(kind), Some(status), Some(values)) =
                (f.get("id").and_then(Value::as_str), f.get("kind").and_then(Value::as_str),
                 f.get("status").and_then(Value::as_str), f.get("values"))
            else {
                return Err(Unread("an entry of the facts list that is no fact".to_string()));
            };
            facts.push(Fact { id, kind, known: status == "known", values });
        }
        Ok(Doc { facts })
    }

    fn of(&self, kind: &'a str) -> impl Iterator<Item = &Fact<'a>> {
        self.facts.iter().filter(move |f| f.kind == kind)
    }

    fn by_id(&self, id: &str) -> Option<&Fact<'a>> {
        self.facts.iter().find(|f| f.id == id)
    }

    /// The known fact of `kind` whose operand `field` is `value`, the first; a fact of that kind not known is read
    /// as possibly the one asked, so it stops the reading.
    fn one(&self, kind: &'a str, field: &str, value: &str) -> Result<Option<&Fact<'a>>, Unread> {
        let mut out = None;
        for f in self.of(kind) {
            if !f.known {
                return Err(Unread(f.id.to_string()));
            }
            if out.is_none() && f.s(field) == Some(value) {
                out = Some(f);
            }
        }
        Ok(out)
    }

    fn known(&self, id: &str) -> Result<&Fact<'a>, Unread> {
        match self.by_id(id) {
            Some(f) if f.known => Ok(f),
            _ => Err(Unread(id.to_string())),
        }
    }

    /// The enclosure at distance 1 a reference names as its parent role: its ancestor's class and the role.
    fn parent(&self, r: &Fact<'a>) -> Result<(&'a str, &'a str, &'a str), Unread> {
        let id = r.s("parent_role").ok_or_else(|| Unread(r.id.to_string()))?;
        let e = self.known(id)?;
        match (e.s("ancestor"), e.s("ancestor_class"), e.s("role")) {
            (Some(a), Some(c), Some(role)) => Ok((a, c, role)),
            _ => Err(Unread(id.to_string())),
        }
    }

    /// The binding site of a reference, where one is written: the binding site kind's fact at the reference's own
    /// place (the same identity, so the same hash), known; a site written not known stops the reading.
    fn site_of(&self, r: &Fact<'a>) -> Result<Option<&Fact<'a>>, Unread> {
        let id = format!("syn.binding_site:{}", hash(r.id));
        match self.by_id(&id) {
            None => Ok(None),
            Some(f) if f.known && f.s("reference") == Some(r.id) => Ok(Some(f)),
            Some(_) => Err(Unread(id)),
        }
    }

    /// The module the path is, by its module name fact.
    fn module_of(&self, path: &str) -> Result<Option<&'a str>, Unread> {
        Ok(self.one("pysyn.module_name", "path", path)?.and_then(|m| m.s("module")))
    }
}

/// The root form of a chain store's Name root, by its binding site.
fn name_root(d: &Doc<'_>, r: &Fact<'_>, credited: &str, module: Option<&str>) -> Result<Root, Unread> {
    let Some(bs) = d.site_of(r)? else { return Ok(Root::Other) };
    if bs.s("site") == Some(credited) {
        return Ok(Root::Credited);
    }
    if let (Some(q), Some(m)) = (bs.s("qualified"), module) {
        if q == m {
            return Ok(Root::Module);
        }
    }
    let Some(site) = bs.s("site") else { return Ok(Root::Other) };
    let b = d.known(site)?;
    let scope = b.s("scope").ok_or_else(|| Unread(site.to_string()))?;
    let kind = d.known(scope)?.s("scope_kind");
    let in_function = matches!(kind, Some("function" | "lambda"));
    if in_function && b.s("construct") == Some("parameter") && matches!(r.s("root"), Some("self" | "cls")) {
        return Ok(Root::SelfOrCls);
    }
    if in_function && r.s("scope") == Some(scope) {
        return Ok(Root::Local);
    }
    Ok(Root::Other)
}

/// THE LOCAL ROOT: whether every binding, in the function its binding site names, of the name a chain store's
/// Name root loads is a `def`, a `lambda` or a `class` statement; a binding fact not known stops the reading.
fn def_bound_local(d: &Doc<'_>, r: &Fact<'_>) -> Result<bool, Unread> {
    let bs = d.site_of(r)?.ok_or_else(|| Unread(r.id.to_string()))?;
    let site = bs.s("site").ok_or_else(|| Unread(bs.id.to_string()))?;
    let scope = d.known(site)?.s("scope").ok_or_else(|| Unread(site.to_string()))?;
    let name = r.s("root").ok_or_else(|| Unread(r.id.to_string()))?;
    let mut any = false;
    for b in d.of("syn.binding") {
        if !b.known {
            return Err(Unread(b.id.to_string()));
        }
        if b.s("scope") != Some(scope) || b.s("name") != Some(name) {
            continue;
        }
        any = true;
        if !matches!(b.s("construct"), Some("function_def" | "class_def" | "lambda")) {
            return Ok(false);
        }
    }
    Ok(any)
}

/// The root form of a store whose root side is no Name: a call, a subscript (the module table by its spelling), or
/// other.
fn other_root(d: &Doc<'_>, r: &Fact<'_>) -> Result<Root, Unread> {
    match r.s("root_form") {
        Some("call") => return Ok(Root::Call),
        Some("other") => {}
        _ => return Ok(Root::Other),
    }
    // the subscript at the root side: a load reference whose parent is an Attribute at this store's node, through
    // the chain of Attributes the store's target is
    let mut at = format!("syn.node:{}", hash(r.id));
    loop {
        let mut next = None;
        for e in d.of("syn.enclosure") {
            if !e.known {
                return Err(Unread(e.id.to_string()));
            }
            if e.s("ancestor") == Some(at.as_str()) && e.i("distance") == Some(1)
                && e.s("ancestor_class") == Some("Attribute") && e.s("role") == Some("value")
            {
                next = e.s("inner");
                break;
            }
        }
        let Some(inner) = next else { return Ok(Root::Other) };
        let rid = format!("syn.reference:{}", hash(inner));
        if let Some(sub) = d.by_id(&rid) {
            if !sub.known {
                return Err(Unread(rid));
            }
            if sub.s("form") != Some("subscript_on_chain") {
                return Ok(Root::Other);
            }
            return Ok(if table(d, sub)? { Root::ModuleTable } else { Root::Subscript });
        }
        // an inner Attribute writes no reference of its own: go on down the chain
        at = inner.to_string();
    }
}

/// Whether a subscript's chain is the module table: `modules` on a name bound to `sys`, or a name bound to
/// `sys.modules`.
fn table(d: &Doc<'_>, sub: &Fact<'_>) -> Result<bool, Unread> {
    let Some(bs) = d.site_of(sub)? else { return Ok(false) };
    let q = bs.s("qualified");
    let parts = sub.i("parts");
    Ok((q == Some("sys") && parts == Some(2) && sub.s("last") == Some("modules"))
        || (q == Some("sys.modules") && parts == Some(1)))
}

/// R-STORES: every attribute store or deletion in a module the answer reads, in the document's order.
pub fn stores(list: &[Value], credited: &str, lists: &Lists<'_>) -> Result<Vec<Store>, Unread> {
    let d = Doc::new(list)?;
    let mut out = Vec::new();
    for r in d.of("syn.reference") {
        let Some(path) = r.s("path") else { continue };
        if !lists.paths.contains(&path) {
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
        // an attribute's target: a chain of two parts or more, or a root that is no Name with an attribute last
        let root = match r.s("form") {
            Some("attribute_chain") => name_root(&d, r, credited, d.module_of(path)?)?,
            // the half sets `last` on an `other_root` reference only where its target is an Attribute
            Some("other_root") if r.s("last").is_some() => other_root(&d, r)?,
            _ => continue,
        };
        let Some(attribute) = r.s("last") else { continue };
        let none = root == Root::Local && def_bound_local(&d, r)?;
        out.push(Store {
            path: path.to_string(),
            line: r.i("line").unwrap_or(0),
            delete,
            root,
            attribute: attribute.to_string(),
            w2a: !none && matches!(root, Root::Credited | Root::Module | Root::ModuleTable),
            w2b: !none && lists.w2b.contains(&attribute),
            w3: !none && W3_LIST.iter().any(|(a, _)| *a == attribute),
            rebind: lists.form_names.contains(&attribute),
        });
    }
    Ok(out)
}

/// R-HANDINGS: every site of the credited def's binding that hands it on, in the document's order.
pub fn handings(list: &[Value], credited: &str, lists: &Lists<'_>) -> Result<Vec<Handing>, Unread> {
    let d = Doc::new(list)?;
    let own = d.known(credited)?;
    let own_place = (own.s("path"), own.i("line"), own.i("col"));
    let mut out = Vec::new();
    for bs in d.of("syn.binding_site") {
        let Some(path) = bs.s("path") else { continue };
        if !lists.paths.contains(&path) {
            continue;
        }
        if !bs.known {
            return Err(Unread(bs.id.to_string()));
        }
        if bs.s("site") != Some(credited) {
            continue;
        }
        let line = bs.i("line").unwrap_or(0);
        if (Some(path), Some(line), bs.i("col")) == own_place || lists.read_places.contains(&(path, line)) {
            continue;
        }
        let Some(rid) = bs.s("reference") else { return Err(Unread(bs.id.to_string())) };
        let r = d.known(rid)?;
        if r.s("form") != Some("name") || r.s("context") != Some("load") {
            continue;
        }
        let (_, class, role) = d.parent(r)?;
        let form = match (class, role) {
            ("Call", "args") | ("keyword", "value") => {
                let node = format!("syn.node:{}", hash(rid));
                let Some(arg) = d.one("syn.call_argument", "value", &node)? else { continue };
                let call = arg.s("call").ok_or_else(|| Unread(arg.id.to_string()))?;
                let c = d.known(call)?;
                if c.s("dotted").is_some_and(|x| lists.registration.contains(&x)) {
                    continue;
                }
                Handed::Argument
            }
            ("Assign" | "AnnAssign" | "AugAssign" | "NamedExpr", "value") => Handed::Assigned,
            ("List" | "Tuple" | "Set", "elts") | ("Dict", "keys" | "values") => Handed::Element,
            _ => continue,
        };
        out.push(Handing { path: path.to_string(), line, form });
    }
    Ok(out)
}
