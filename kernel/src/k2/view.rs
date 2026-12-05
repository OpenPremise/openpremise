//! extract._View's index block (extract.py:184-220 at 343cd51a) with _imports (:3076-3095) and _absolute_imports
//! (:3098-3114), over the trees K1's parse produced, _every_scope_imports (:1030-1038), _imported_as (:6254-6275)
//! and the BaseSettings class readers (:6244-6350).

use std::collections::{BTreeMap, BTreeSet};

use super::tree::{DEFS, FUNCS};
use super::{Arenas, NodeId, PyDict, Tree, TreeId};

/// extract._View as the old core builds it. Every map here is iterated by some projected leaf, so each keeps
/// insertion order.
pub struct View {
    /// path -> tree, over parse's trees in sorted path order.
    pub trees: PyDict<String, TreeId>,
    /// path -> import root, over the parsed paths only (_import_roots).
    pub roots: PyDict<String, String>,
    /// module -> path, last path wins.
    pub modules: PyDict<String, String>,
    /// module -> its paths, sorted.
    pub module_paths: PyDict<String, Vec<String>>,
    /// qualified name -> (path, node), last writer wins.
    pub defs: PyDict<String, (String, NodeId)>,
    /// (path, line) -> name, last name wins.
    pub assigns: PyDict<(String, i64), String>,
    /// "module.NAME" -> line.
    pub name_lines: PyDict<String, i64>,
    /// module -> gap path.
    pub gap_modules: PyDict<String, String>,
    /// module -> (local -> target), merged across paths of one module with dict.update.
    pub module_imports: PyDict<String, PyDict<String, String>>,
}

/// `p.rpartition("/")[0]`.
fn parent(p: &str) -> &str {
    p.rfind('/').map(|i| &p[..i]).unwrap_or("")
}

/// extract.py:150-162 _import_roots, for one path: the nearest ancestor directory with no `__init__.py`, the walk
/// continuing through a directory without one that sits directly inside a regular package ("" is the clone root).
/// K2's own port, beside K1's private one in k1/parse.rs, so K2 compiles nothing from kernel/src/k1's internals.
fn import_root<'a>(have: &BTreeSet<&str>, p: &'a str) -> &'a str {
    let mut d = parent(p);
    while !d.is_empty()
        && (have.contains(format!("{d}/__init__.py").as_str())
            || have.contains(format!("{}/__init__.py", parent(d)).as_str()))
    {
        d = parent(d);
    }
    d
}

/// extract.py:164-171 _module_of: the dotted path from the import root, `.py` and a final `__init__` dropped.
pub(crate) fn module_of(path: &str, root: &str) -> String {
    let mut p = path.strip_suffix(".py").unwrap_or(path);
    if !root.is_empty() {
        if let Some(rest) = p.strip_prefix(root).and_then(|r| r.strip_prefix('/')) {
            p = rest;
        }
    }
    let mut parts: Vec<&str> = p.split('/').collect();
    if parts.last() == Some(&"__init__") {
        parts.pop();
    }
    parts.join(".")
}

/// _import_roots (:150-161): path -> import root over one set of paths. Read by lookup only.
pub(super) fn import_roots(paths: &[String]) -> PyDict<String, String> {
    let have: BTreeSet<&str> = paths.iter().map(String::as_str).collect();
    let mut out = PyDict::new();
    for p in &have {
        out.insert(p.to_string(), import_root(&have, p).to_string());
    }
    out
}

/// `parts[:stop]` with Python's slice semantics (a negative stop counts from the end).
fn py_prefix(len: usize, stop: i64) -> usize {
    let len_i = len as i64;
    let s = if stop < 0 { (stop + len_i).max(0) } else { stop.min(len_i) };
    s as usize
}

/// The package parts a relative import resolves from when the module's file is known.
fn relative_base(mod_: &str, path: &str, level: i64, base: &str) -> String {
    let mut parts: Vec<&str> = mod_.split('.').collect();
    if !path.ends_with("__init__.py") {
        parts.pop();
    }
    if level > 1 {
        let stop = py_prefix(parts.len(), parts.len() as i64 - (level - 1));
        parts.truncate(stop);
    }
    if !base.is_empty() {
        parts.push(base);
    }
    parts.join(".")
}

fn level_of(t: &Tree, n: NodeId) -> i64 {
    match t.scalar(n, "level") {
        Some(crate::json::Value::Int(s)) => s.parse().unwrap_or(0),
        _ => 0,
    }
}

/// An alias's (name, asname).
fn alias(t: &Tree, a: NodeId) -> (&str, Option<&str>) {
    (t.str_of(a, "name").unwrap_or(""), t.str_of(a, "asname"))
}

/// _imports(tree, mod, path): `path` None is the second mode (the module read as a package).
pub(crate) fn imports(t: &Tree, mod_: &str, path: Option<&str>) -> PyDict<String, String> {
    let mut out = PyDict::new();
    for node in t.list(NodeId(0), "body") {
        match t.ty(node) {
            "ImportFrom" => {
                let mut base = t.str_of(node, "module").unwrap_or("").to_string();
                let level = level_of(t, node);
                if level != 0 && path.is_some() {
                    base = relative_base(mod_, path.unwrap_or(""), level, &base);
                } else if level != 0 && !mod_.is_empty() && level == 1 {
                    base = if base.is_empty() { mod_.to_string() } else { format!("{mod_}.{base}") };
                }
                for a in t.list(node, "names") {
                    let (name, asname) = alias(t, a);
                    let target = if base.is_empty() { name.to_string() } else { format!("{base}.{name}") };
                    out.insert(asname.unwrap_or(name).to_string(), target);
                }
            }
            "Import" => {
                for a in t.list(node, "names") {
                    let (name, asname) = alias(t, a);
                    out.insert(asname.unwrap_or(name).to_string(), name.to_string());
                }
            }
            _ => {}
        }
    }
    out
}

/// _absolute_imports(tree, mod, path).
pub(crate) fn absolute_imports(t: &Tree, mod_: &str, path: &str) -> PyDict<String, String> {
    let mut out = PyDict::new();
    for node in t.list(NodeId(0), "body") {
        absolute_import_into(t, node, mod_, path, &mut out);
    }
    out
}

/// One statement of _absolute_imports (:3098-3114): an Import or ImportFrom adds its locals to `out`, anything else
/// adds nothing. Inserting in place is `out.update(...)` of that statement's own table: the same keys, positions and
/// last values.
fn absolute_import_into(t: &Tree, node: NodeId, mod_: &str, path: &str, out: &mut PyDict<String, String>) {
    match t.ty(node) {
        "ImportFrom" => {
            let mut base = t.str_of(node, "module").unwrap_or("").to_string();
            let level = level_of(t, node);
            if level != 0 {
                base = relative_base(mod_, path, level, &base);
            }
            for a in t.list(node, "names") {
                let (name, asname) = alias(t, a);
                let target = if base.is_empty() { name.to_string() } else { format!("{base}.{name}") };
                out.insert(asname.unwrap_or(name).to_string(), target);
            }
        }
        "Import" => {
            for a in t.list(node, "names") {
                let (name, asname) = alias(t, a);
                let head = name.split('.').next().unwrap_or("");
                match asname {
                    Some(x) => out.insert(x.to_string(), name.to_string()),
                    None => out.insert(head.to_string(), head.to_string()),
                }
            }
        }
        _ => {}
    }
}

/// extract.py:1030-1038 _every_scope_imports(tree, mod, path) at 343cd51a: _absolute_imports over every Import and
/// ImportFrom in every scope, in ast.walk order, merged with dict.update. Consumer: the rfa_ctl module.
#[allow(dead_code)]
pub(crate) fn every_scope_imports(t: &Tree, mod_: &str, path: &str) -> PyDict<String, String> {
    let mut out = PyDict::new();
    for node in t.walk(NodeId(0)) {
        absolute_import_into(t, node, mod_, path, &mut out);
    }
    out
}

impl View {
    /// _View.module_of: _module_of(path, roots[path]).
    pub(crate) fn module_of(&self, path: &str) -> String {
        let root = match self.roots.get(&path.to_string()) {
            Some(r) => r.clone(),
            None => path.rfind('/').map(|i| path[..i].to_string()).unwrap_or_default(),
        };
        module_of(path, &root)
    }

    /// _View.__init__'s index block. `parsed` is parse's trees {path: sha256}; `gap_paths` the parse gaps' paths.
    pub(super) fn build(parsed: &[(String, String)], arenas: &BTreeMap<TreeId, Tree>, gap_paths: &[String]) -> View {
        let all: Vec<String> = parsed.iter().map(|(p, _)| p.clone()).collect();
        let mut sorted: Vec<&(String, String)> = parsed.iter().collect();
        sorted.sort();
        let mut v = View {
            trees: PyDict::new(),
            roots: import_roots(&all),
            modules: PyDict::new(),
            module_paths: PyDict::new(),
            defs: PyDict::new(),
            assigns: PyDict::new(),
            name_lines: PyDict::new(),
            gap_modules: PyDict::new(),
            module_imports: PyDict::new(),
        };
        for (p, sha) in sorted {
            v.trees.insert(p.clone(), TreeId(sha.clone()));
        }
        let paths: Vec<(String, TreeId)> = v.trees.iter().cloned().collect();
        for (p, _) in &paths {
            let m = v.module_of(p);
            v.modules.insert(m, p.clone());
        }
        for (p, _) in &paths {
            let m = v.module_of(p);
            v.module_paths.setdefault(m, Vec::new()).push(p.clone());
        }
        for (p, tid) in &paths {
            let t = &arenas[tid];
            let m = v.module_of(p);
            for node in t.list(NodeId(0), "body") {
                if t.is(node, &DEFS) {
                    let name = t.str_of(node, "name").unwrap_or("");
                    v.defs.insert(format!("{m}.{name}"), (p.clone(), node));
                    if t.ty(node) == "ClassDef" {
                        for sub in t.list(node, "body") {
                            if t.is(sub, &FUNCS) {
                                let sname = t.str_of(sub, "name").unwrap_or("");
                                v.defs.insert(format!("{m}.{name}.{sname}"), (p.clone(), sub));
                            }
                        }
                    }
                } else if t.ty(node) == "Assign" {
                    let targets = t.list(node, "targets");
                    if targets.len() == 1 && t.ty(targets[0]) == "Name" {
                        let id = t.str_of(targets[0], "id").unwrap_or("").to_string();
                        let line = t.line(node);
                        v.assigns.insert((p.clone(), line), id.clone());
                        v.name_lines.insert(format!("{m}.{id}"), line);
                    }
                }
            }
        }
        let mut with_gaps = all.clone();
        with_gaps.extend(gap_paths.iter().cloned());
        let gap_roots = import_roots(&with_gaps);
        for g in gap_paths {
            let root = gap_roots.get(g).cloned().unwrap_or_default();
            v.gap_modules.insert(module_of(g, &root), g.clone());
        }
        for (p, tid) in &paths {
            let m = v.module_of(p);
            let found = absolute_imports(&arenas[tid], &m, p);
            let slot = v.module_imports.setdefault(m, PyDict::new());
            for (k, x) in found.iter() {
                slot.insert(k.clone(), x.clone());
            }
        }
        v
    }

    /// The body of gap_path (extract.py:230-245): the longest prefix first, a gap module before a parsed one, a re-export
    /// followed through module_imports one hop per call.
    pub(super) fn gap_path_of(&self, dotted: &str, depth: u32) -> Option<String> {
        if dotted.is_empty() || self.gap_modules.len() == 0 || depth > 8 {
            return None;
        }
        let parts: Vec<&str> = dotted.split('.').collect();
        for i in (1..=parts.len()).rev() {
            let prefix = parts[..i].join(".");
            if let Some(g) = self.gap_modules.get(&prefix) {
                return Some(g.clone());
            }
            if self.modules.contains(&prefix) {
                if i == parts.len() || self.defs.contains(&format!("{prefix}.{}", parts[i])) {
                    return None;
                }
                let target = self.module_imports.get(&prefix).and_then(|d| d.get(&parts[i].to_string()));
                return match target {
                    Some(t) if !t.is_empty() => {
                        let mut next = vec![t.as_str()];
                        next.extend_from_slice(&parts[i + 1..]);
                        self.gap_path(&next.join("."), depth + 1)
                    }
                    _ => None,
                };
            }
        }
        None
    }
}

/// `_SETTINGS_BASES` (extract.py:6244 at 343cd51a): pydantic's BaseSettings by its two import homes, as (module, name)
/// pairs. Consumer: rfa_cred FA-085.
#[allow(dead_code)]
pub(crate) const SETTINGS_BASES: [(&str, &str); 2] =
    [("pydantic_settings", "BaseSettings"), ("pydantic", "BaseSettings")];

/// `a.asname or a.name`.
fn bound_name(t: &Tree, a: NodeId) -> &str {
    match alias(t, a) {
        (_, Some(x)) if !x.is_empty() => x,
        (name, _) => name,
    }
}

/// `a.asname or a.name.split(".")[0]`.
fn bound_head(t: &Tree, a: NodeId) -> &str {
    match alias(t, a) {
        (_, Some(x)) if !x.is_empty() => x,
        (name, _) => name.split('.').next().unwrap_or(""),
    }
}

/// `_imported_as(view, path, node, names)` (extract.py:6254-6275 at 343cd51a): `node` of `path`'s tree, a Name or
/// `mod.attr` on a Name, resolves through `path`'s module-level imports to one of `names` ((module, name) pairs). A
/// module-level def, class or assignment of the name is not the import; a relative `from` import adds nothing.
/// Consumer: rfa_cred FA-085.
#[allow(dead_code)]
pub(crate) fn imported_as(view: &View, arenas: &Arenas, path: &str, node: NodeId, names: &[(&str, &str)]) -> bool {
    let Some(t) = view.trees.get(&path.to_string()).and_then(|id| arenas.get(id)) else {
        return false;
    };
    let mut froms: PyDict<String, (String, String)> = PyDict::new();
    let mut mods: PyDict<String, String> = PyDict::new();
    let mut local: BTreeSet<String> = BTreeSet::new();
    for st in t.list(NodeId(0), "body") {
        match t.ty(st) {
            "ImportFrom" if level_of(t, st) == 0 => {
                let module = t.str_of(st, "module").unwrap_or("");
                for a in t.list(st, "names") {
                    froms.insert(bound_name(t, a).to_string(), (module.to_string(), alias(t, a).0.to_string()));
                }
            }
            "Import" => {
                for a in t.list(st, "names") {
                    mods.insert(bound_name(t, a).to_string(), alias(t, a).0.to_string());
                }
            }
            "ClassDef" | "FunctionDef" | "AsyncFunctionDef" => {
                local.insert(t.str_of(st, "name").unwrap_or("").to_string());
            }
            "Assign" | "AnnAssign" => {
                let targets =
                    if t.ty(st) == "Assign" { t.list(st, "targets") } else { t.node(st, "target").into_iter().collect() };
                for x in targets {
                    if t.ty(x) == "Name" {
                        local.insert(t.str_of(x, "id").unwrap_or("").to_string());
                    }
                }
            }
            _ => {}
        }
    }
    let listed = |m: &str, n: &str| names.iter().any(|(a, b)| *a == m && *b == n);
    match t.ty(node) {
        "Name" => {
            let id = t.str_of(node, "id").unwrap_or("").to_string();
            !local.contains(&id) && froms.get(&id).is_some_and(|(m, n)| listed(m, n))
        }
        "Attribute" => match t.node(node, "value") {
            Some(v) if t.ty(v) == "Name" => {
                let id = t.str_of(v, "id").unwrap_or("").to_string();
                let attr = t.str_of(node, "attr").unwrap_or("");
                !local.contains(&id) && !froms.contains(&id) && mods.get(&id).is_some_and(|m| listed(m, attr))
            }
            _ => false,
        },
        _ => false,
    }
}

/// `_is_settings_class(view, path, cls)` (extract.py:6247-6251 at 343cd51a): a base of `cls` (a ClassDef of `path`'s
/// tree) is pydantic's BaseSettings through `path`'s own imports. Consumer: rfa_cred FA-085.
#[allow(dead_code)]
pub(crate) fn is_settings_class(view: &View, arenas: &Arenas, path: &str, cls: NodeId) -> bool {
    let Some(t) = view.trees.get(&path.to_string()).and_then(|id| arenas.get(id)) else {
        return false;
    };
    t.list(cls, "bases").into_iter().any(|b| imported_as(view, arenas, path, b, &SETTINGS_BASES))
}

/// `_settings_class_named(view, path, name, depth)` (extract.py:6302-6344 at 343cd51a): the BaseSettings subclass
/// `name` names in `path`, as (its file, its ClassDef there): a module-level class, or one `from x import name`
/// followed into the one repository module that defines it, at most three hops. `name` must be bound exactly once at
/// module level in each module on the way. Consumer: rfa_cred FA-085.
#[allow(dead_code)]
pub(crate) fn settings_class_named(
    view: &View,
    arenas: &Arenas,
    path: &str,
    name: &str,
    depth: u32,
) -> Option<(String, NodeId)> {
    let t = view.trees.get(&path.to_string()).and_then(|id| arenas.get(id))?;
    if depth > 3 {
        return None;
    }
    let imports_it = |n: NodeId| t.list(n, "names").into_iter().any(|a| bound_head(t, a) == name);
    let mut binds = Vec::new();
    for node in t.list(NodeId(0), "body") {
        let hit = match t.ty(node) {
            "ClassDef" | "FunctionDef" | "AsyncFunctionDef" => t.str_of(node, "name") == Some(name),
            "Import" | "ImportFrom" => imports_it(node),
            // any binding of `name` nested in a compound statement (a Store, a def or class, an import)
            _ => t.walk(node).into_iter().any(|n| match t.ty(n) {
                "Name" => t.str_of(n, "id") == Some(name) && matches!(t.ctx(n), "Store" | "Del"),
                "ClassDef" | "FunctionDef" | "AsyncFunctionDef" => t.str_of(n, "name") == Some(name),
                "Import" | "ImportFrom" => imports_it(n),
                _ => false,
            }),
        };
        if hit {
            binds.push(node);
        }
    }
    if binds.len() != 1 {
        return None;
    }
    let node = binds[0];
    if t.ty(node) == "ClassDef" {
        return is_settings_class(view, arenas, path, node).then(|| (path.to_string(), node));
    }
    if t.ty(node) != "ImportFrom" {
        return None;
    }
    let orig = t.list(node, "names").into_iter().find(|&a| bound_name(t, a) == name).map(|a| alias(t, a).0)?;
    let base = from_base(view, t, path, node);
    match view.module_paths.get(&base) {
        Some(targets) if targets.len() == 1 => settings_class_named(view, arenas, &targets[0], orig, depth + 1),
        _ => None,
    }
}

/// `_settings_class_of(view, path, call)` (extract.py:6296-6299 at 343cd51a): the BaseSettings subclass a `Cls(...)`
/// call of `path`'s tree instantiates, through `settings_class_named`. Consumer: rfa_cred FA-085.
#[allow(dead_code)]
pub(crate) fn settings_class_of(view: &View, arenas: &Arenas, path: &str, call: NodeId) -> Option<(String, NodeId)> {
    let t = view.trees.get(&path.to_string()).and_then(|id| arenas.get(id))?;
    let func = t.node(call, "func")?;
    if t.ty(func) != "Name" {
        return None;
    }
    settings_class_named(view, arenas, path, t.str_of(func, "id").unwrap_or(""), 0)
}

/// `_settings_literal(k)` (extract.py:6347-6350 at 343cd51a): a `NAME="literal"` keyword, its value a non-empty str or
/// bytes Constant. Consumer: rfa_cred FA-085.
#[allow(dead_code)]
pub(crate) fn settings_literal(t: &Tree, k: NodeId) -> bool {
    if t.str_of(k, "arg").is_none() {
        return false;
    }
    match t.node(k, "value") {
        Some(v) if t.ty(v) == "Constant" => match t.scalar(v, "value") {
            Some(crate::json::Value::Str(s)) => !s.is_empty(),
            Some(b @ crate::json::Value::Obj(_)) => {
                b.get("_bytes").and_then(crate::json::Value::as_str).is_some_and(|h| !h.is_empty())
            }
            _ => false,
        },
        _ => false,
    }
}

/// The module an ImportFrom of `path`'s tree names, its relative base computed as `_module_assignment`
/// (extract.py:2296-2303) and `_settings_class_named` (:6332-6339) both compute it: an empty module has no parts.
fn from_base(view: &View, t: &Tree, path: &str, node: NodeId) -> String {
    let module = t.str_of(node, "module").filter(|m| !m.is_empty());
    let level = level_of(t, node);
    if level == 0 {
        return module.unwrap_or("").to_string();
    }
    let mod_ = view.module_of(path);
    let mut parts: Vec<&str> = if mod_.is_empty() { Vec::new() } else { mod_.split('.').collect() };
    if !path.ends_with("__init__.py") {
        parts.pop();
    }
    if level > 1 {
        let stop = py_prefix(parts.len(), parts.len() as i64 - (level - 1));
        parts.truncate(stop);
    }
    parts.extend(module);
    parts.join(".")
}

/// `_module_assignment(view, path, name, depth)` (extract.py:2275-2309 at 343cd51a): the single module-level
/// `NAME = value` (or annotated `NAME: T = value`) of `path`, as (its path, the statement's line, the value node in that
/// path's tree), following one `from x import NAME` into the first repository path of that module, at most three hops.
/// None when the name is unbound, bound twice, both assigned and imported, or imported from outside the repository.
/// Consumer: k4a, rfa_cred FA-085.
#[allow(dead_code)]
pub(crate) fn module_assignment(
    view: &View,
    arenas: &Arenas,
    path: &str,
    name: &str,
    depth: u32,
) -> Option<(String, i64, NodeId)> {
    let t = view.trees.get(&path.to_string()).and_then(|id| arenas.get(id))?;
    if depth > 3 {
        return None;
    }
    let mut hits: Vec<(String, i64, NodeId)> = Vec::new();
    let mut imported: Option<(NodeId, &str)> = None;
    for node in t.list(NodeId(0), "body") {
        match t.ty(node) {
            "Assign" => {
                if t.list(node, "targets").into_iter().any(|x| t.ty(x) == "Name" && t.str_of(x, "id") == Some(name))
                    && let Some(v) = t.node(node, "value")
                {
                    hits.push((path.to_string(), t.line(node), v));
                }
            }
            "AnnAssign" => {
                if let Some(x) = t.node(node, "target")
                    && t.ty(x) == "Name"
                    && t.str_of(x, "id") == Some(name)
                    && let Some(v) = t.node(node, "value")
                {
                    hits.push((path.to_string(), t.line(node), v));
                }
            }
            "ImportFrom" => {
                for a in t.list(node, "names") {
                    if bound_name(t, a) == name {
                        imported = Some((node, alias(t, a).0));
                    }
                }
            }
            _ => {}
        }
    }
    if hits.len() == 1 && imported.is_none() {
        return hits.pop();
    }
    let (node, orig) = match imported {
        Some(x) if hits.is_empty() => x,
        _ => return None,
    };
    let base = from_base(view, t, path, node);
    let target = view.module_paths.get(&base).and_then(|ps| ps.first())?;
    module_assignment(view, arenas, target, orig, depth + 1)
}

/// `_settings_default(view, path, value)` (extract.py:6278-6293 at 343cd51a): a BaseSettings field's value of
/// `path`'s tree read as (readable, literal default). No value, a Constant, or pydantic's `Field(...)` with a Constant
/// (or no) first positional or `default=` is readable; literal when that default is a non-empty str or bytes. A
/// `default_factory`, a `**` keyword, another call or any other expression is not readable. Consumer: rfa_cred FA-085.
#[allow(dead_code)]
pub(crate) fn settings_default(view: &View, arenas: &Arenas, path: &str, value: Option<NodeId>) -> (bool, bool) {
    let Some(mut v) = value else {
        return (true, false);
    };
    let Some(t) = view.trees.get(&path.to_string()).and_then(|id| arenas.get(id)) else {
        return (false, false);
    };
    if t.ty(v) == "Call"
        && t.node(v, "func").is_some_and(|f| imported_as(view, arenas, path, f, &[("pydantic", "Field")]))
    {
        if t.list(v, "keywords").into_iter().any(|k| matches!(t.str_of(k, "arg"), None | Some("default_factory"))) {
            return (false, false);
        }
        match t.list(v, "args").first().copied().or_else(|| super::py::kw(t, v, "default")) {
            Some(d) => v = d,
            None => return (true, false),
        }
    }
    if t.ty(v) == "Constant" {
        let literal = match t.scalar(v, "value") {
            Some(crate::json::Value::Str(s)) => !s.is_empty(),
            Some(b @ crate::json::Value::Obj(_)) => {
                b.get("_bytes").and_then(crate::json::Value::as_str).is_some_and(|h| !h.is_empty())
            }
            _ => false,
        };
        return (true, literal);
    }
    (false, false)
}

/// `_settings_field(view, path, obj, attr)` (extract.py:6353-6377 at 343cd51a): for `obj.attr` where `obj = Cls()`
/// (followed through `from x import obj`) and `Cls` is a BaseSettings subclass (`settings_class_of`), the
/// `"path:line"` of the `attr: T` field line in `Cls`'s file, or of the call's one `attr="literal"` keyword; None when
/// the reader cannot establish it. Consumer: rfa_cred FA-085.
#[allow(dead_code)]
pub(crate) fn settings_field(view: &View, arenas: &Arenas, path: &str, obj: &str, attr: &str) -> Option<String> {
    let (hpath, _, call) = module_assignment(view, arenas, path, obj, 0)?;
    let ht = view.trees.get(&hpath).and_then(|id| arenas.get(id))?;
    if ht.ty(call) != "Call" || !ht.list(call, "args").is_empty() {
        return None;
    }
    let (cpath, cls) = settings_class_of(view, arenas, &hpath, call)?;
    let ct = view.trees.get(&cpath).and_then(|id| arenas.get(id))?;
    let named = |x: NodeId| ct.ty(x) == "Name" && ct.str_of(x, "id") == Some(attr);
    let binds: Vec<NodeId> = ct
        .list(cls, "body")
        .into_iter()
        .filter(|&n| match ct.ty(n) {
            "AnnAssign" => ct.node(n, "target").is_some_and(named),
            "Assign" => ct.list(n, "targets").into_iter().any(named),
            _ => false,
        })
        .collect();
    if binds.len() != 1
        || ct.ty(binds[0]) != "AnnAssign"
        || !settings_default(view, arenas, &cpath, ct.node(binds[0], "value")).0
    {
        return None;
    }
    let kws = ht.list(call, "keywords");
    if !kws.is_empty() {
        if kws.len() != 1 || ht.str_of(kws[0], "arg") != Some(attr) || !settings_literal(ht, kws[0]) {
            return None;
        }
        return Some(format!("{hpath}:{}", ht.line(kws[0])));
    }
    Some(format!("{cpath}:{}", ct.line(binds[0])))
}

/// `_CONFIG_READERS` (extract.py:3697 at 343cd51a): settings-library classes whose instances fall back to a default,
/// with the default's positional index. Consumer: rfa_cred FA-085.
const CONFIG_READERS: [(&str, u32); 3] =
    [("starlette.config.Config", 2), ("decouple.Config", 1), ("decouple.AutoConfig", 1)];

/// `_CONFIG_FUNCTIONS` (extract.py:3698 at 343cd51a): the same for a function read by name. Consumer: rfa_cred FA-085.
const CONFIG_FUNCTIONS: [(&str, u32); 1] = [("decouple.config", 1)];

/// `_config_default_index(view, path, call)` (extract.py:3701-3722 at 343cd51a): the positional index of the default
/// when `call` (of `path`'s tree) is a settings-library read: decouple's `config(...)` imported by name, or a name bound
/// once at module level to starlette's `Config(...)` or decouple's `Config(...)` / `AutoConfig(...)`, each resolved
/// through the module's imports. None for any other call and for one with a `*` or `**` argument. Consumer: rfa_cred
/// FA-085.
#[allow(dead_code)]
pub(crate) fn config_default_index(view: &View, arenas: &Arenas, path: &str, call: NodeId) -> Option<u32> {
    let t = view.trees.get(&path.to_string()).and_then(|id| arenas.get(id))?;
    if t.ty(call) != "Call" {
        return None;
    }
    let func = t.node(call, "func").filter(|&f| t.ty(f) == "Name")?;
    if t.list(call, "args").into_iter().any(|a| t.ty(a) == "Starred")
        || t.list(call, "keywords").into_iter().any(|k| t.str_of(k, "arg").is_none())
    {
        return None;
    }
    let empty = PyDict::new();
    let imports = view.module_imports.get(&view.module_of(path)).unwrap_or(&empty);
    let name = t.str_of(func, "id").unwrap_or("");
    let body = t.list(NodeId(0), "body");
    // a def or class of the name, then each assigned value, then each annotated value (None when it has none)
    let mut bound: Vec<Option<NodeId>> = body
        .iter()
        .filter(|&&n| t.is(n, &DEFS) && t.str_of(n, "name") == Some(name))
        .map(|&n| Some(n))
        .collect();
    let is_name = |x: NodeId| t.ty(x) == "Name" && t.str_of(x, "id") == Some(name);
    bound.extend(
        body.iter()
            .filter(|&&n| t.ty(n) == "Assign" && t.list(n, "targets").into_iter().any(is_name))
            .map(|&n| t.node(n, "value")),
    );
    bound.extend(
        body.iter()
            .filter(|&&n| t.ty(n) == "AnnAssign" && t.node(n, "target").is_some_and(is_name))
            .map(|&n| t.node(n, "value")),
    );
    let lookup = |table: &[(&str, u32)], key: &str| table.iter().find(|(k, _)| *k == key).map(|(_, i)| *i);
    if let Some(target) = imports.get(&name.to_string()) {
        return if bound.is_empty() { lookup(&CONFIG_FUNCTIONS, target) } else { None };
    }
    let ctor = match bound.as_slice() {
        [Some(v)] if t.ty(*v) == "Call" => super::py::name(t, t.node(*v, "func")).unwrap_or_default(),
        _ => return None,
    };
    let (head, rest) = match ctor.split_once('.') {
        Some((h, r)) => (h, r),
        None => (ctor.as_str(), ""),
    };
    let target = imports.get(&head.to_string()).filter(|x| !x.is_empty())?;
    lookup(&CONFIG_READERS, &if rest.is_empty() { target.clone() } else { format!("{target}.{rest}") })
}

impl View {
    /// `_View.gap_path(dotted, depth)`: the gap file a dotted name is defined in, through at most eight re-export
    /// hops. Depth 8 resolves and depth 9 is None.
    pub fn gap_path(&self, dotted: &str, depth: u32) -> Option<String> {
        self.gap_path_of(dotted, depth)
    }
}
