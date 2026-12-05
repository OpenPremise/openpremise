//! The capture's `_View` (cap:44): K2's index (`k2::load`) plus what `_View.__init__` reads from the declaration
//! (x:222, x:224) and pipeline.py's declared test paths (:183-193), the factory keys `_app_objects` writes (x:293,
//! x:350), and the two caches the old core keeps on the view (x:1562-1587, x:601-604).

use std::cell::{Cell, OnceCell};
use std::collections::{BTreeSet, HashMap};

use super::common::{FUNCS, nk, partition};
use super::{DeclKey, DeclObject, Guard, K3Result, NodeKey, ObjKey, PyErr, py};
use crate::json::Value;
use crate::k2::view::imports;
use crate::k2::{Loaded, NodeId, PyDict, Tree, TreeId};

/// One call by name of a module-level function (`_call_sites` x:1559-1588): its path, module, call, enclosing
/// module-level def and whether it is a statement of that body.
#[derive(Clone, Debug)]
pub struct CallSite {
    pub path: String,
    pub module: String,
    pub call: NodeKey,
    pub enclosing: Option<NodeKey>,
    pub direct: bool,
}

/// One call of `test_guard_effect` (x:280-285), in call order: its site (`objects`, `middleware` or `include`),
/// the call node the site reads the guards from, the path and the guard ids handed in. Not written to the artifact.
/// First user: the k4 subcommand, not yet in the tree.
#[allow(dead_code)]
#[derive(Clone, Debug)]
pub struct EffectRow {
    pub site: &'static str,
    pub call: NodeKey,
    pub path: String,
    pub ids_in: Vec<Value>,
}

/// The view K3's producers read.
pub struct K3View<'a> {
    /// K2's view, arenas, gap paths, declaration and python.
    pub loaded: &'a Loaded,
    /// `_View.guards`: `dict(_GUARD_DEFAULTS, **g)` for each dict in `declaration.get("guards") or []` (x:222).
    pub guards: Vec<Guard>,
    /// `_View.app_objects` (x:224).
    pub app_objects: PyDict<DeclKey, DeclObject>,
    /// `test_module_paths(declaration)` (pipeline.py:183-193): `_effective_test_paths` is unset in the capture.
    pub test_paths: Vec<String>,
    /// `view.factory_keys`: qualified factory -> (declared key, returned name) (x:293, x:350).
    pub factory_keys: PyDict<String, (ObjKey, Option<String>)>,
    /// `view._u29_call_sites` (x:1562-1587), built once.
    call_sites: OnceCell<PyDict<String, Vec<CallSite>>>,
    /// `view._call_module` (x:601-604), built once: each Call's module, the last path's for a shared tree.
    call_module: OnceCell<HashMap<NodeKey, String>>,
    /// The effect log: one row for each call of `test_guard_effect`, in call order.
    effects: Cell<Vec<EffectRow>>,
}

/// `_GUARD_DEFAULTS` x:40-42, in its order.
fn guard_defaults() -> PyDict<String, Value> {
    let mut d = PyDict::new();
    let arr = || Value::Arr(Vec::new());
    for (k, v) in [
        ("library", Value::Null),
        ("aliases", arr()),
        ("rights", Value::Null),
        ("loader", Value::Null),
        ("position", Value::Null),
        ("methods_exempt", arr()),
        ("exemptions", Value::Null),
        ("reach", Value::Null),
        ("decision", Value::Null),
        ("conditional_on", Value::Null),
        ("recognised", Value::Bool(true)),
        ("refusal", Value::Null),
        ("key", Value::Null),
        ("role", Value::Null),
        ("definition", Value::Null),
        ("optional", Value::Bool(false)),
    ] {
        d.insert(k.to_string(), v);
    }
    d
}

/// The dict items of `declaration.get(key) or []` (a truthy str or dict iterates to strings, which are skipped; K2
/// refuses a truthy non-iterable there).
fn dict_items<'d>(decl: &'d Value, key: &str) -> Vec<&'d [(String, Value)]> {
    match decl.get(key) {
        Some(Value::Arr(items)) => items
            .iter()
            .filter_map(|it| match it {
                Value::Obj(m) => Some(m.as_slice()),
                _ => None,
            })
            .collect(),
        _ => Vec::new(),
    }
}

/// `test_module_paths(declaration)` (pipeline.py:183-193).
fn test_module_paths(decl: &Value) -> Vec<String> {
    let absent = vec![Value::Str("tests/".to_string())];
    let paths: &[Value] = match decl.get("test_only_definitions") {
        None => &absent,
        Some(Value::Arr(a)) => a,
        Some(_) => &[],
    };
    let mut out: BTreeSet<String> = BTreeSet::new();
    for p in paths {
        let Value::Str(p) = p else { continue };
        let mut p = p.as_str();
        while let Some(rest) = p.strip_prefix("./") {
            p = rest;
        }
        let t = p.trim_end_matches('/');
        out.insert(if t.is_empty() { ".".to_string() } else { t.to_string() });
    }
    out.into_iter().collect()
}

/// A guard's value at a key (`g.get(key)`).
pub(super) fn gget<'g>(g: &'g Guard, key: &str) -> Option<&'g Value> {
    g.0.get(&key.to_string())
}

impl<'a> K3View<'a> {
    /// The view over K2's load (x:222, x:224; pipeline.py:183-193).
    pub fn new(loaded: &'a Loaded) -> K3Result<K3View<'a>> {
        let decl = &loaded.decl;
        let mut guards = Vec::new();
        for g in dict_items(decl, "guards") {
            let mut d = guard_defaults();
            for (k, x) in g {
                d.insert(k.clone(), x.clone());
            }
            guards.push(Guard(d));
        }
        let mut app_objects: PyDict<DeclKey, DeclObject> = PyDict::new();
        for o in dict_items(decl, "app_objects") {
            let module = crate::json::get(o, "module");
            let name = crate::json::get(o, "name");
            let key = DeclKey(py::atom(module)?, py::atom(name)?);
            // a dict keeps its first key object
            app_objects.setdefault(key, DeclObject { name: name.cloned().unwrap_or(Value::Null) });
        }
        Ok(K3View {
            loaded,
            guards,
            app_objects,
            test_paths: test_module_paths(decl),
            factory_keys: PyDict::new(),
            call_sites: OnceCell::new(),
            call_module: OnceCell::new(),
            effects: Cell::new(Vec::new()),
        })
    }

    /// The tree parsed at a path.
    pub fn tree(&self, path: &str) -> Option<&Tree> {
        self.loaded.view.trees.get(&path.to_string()).and_then(|id| self.loaded.arenas.get(id))
    }

    /// The tree a node lives in.
    pub fn tree_of(&self, key: &NodeKey) -> &Tree {
        &self.loaded.arenas[&key.tree]
    }

    /// `view.module_of(path)` (x:227-228; K2's View::module_of).
    pub fn module_of(&self, path: &str) -> String {
        self.loaded.view.module_of(path)
    }

    /// The first sorted path holding a tree: the capture's `node_path` (cap:48-51).
    pub fn first_path(&self, tree: &TreeId) -> &str {
        self.loaded.view.trees.iter().find(|(_, t)| t == tree).map(|(p, _)| p.as_str()).unwrap_or("")
    }

    /// `view.defs.get(q)` as a node (x:199-210, last writer).
    pub fn def(&self, q: &str) -> Option<NodeKey> {
        let (path, node) = self.loaded.view.defs.get(&q.to_string())?;
        let tree = self.loaded.view.trees.get(path)?;
        Some(NodeKey { tree: tree.clone(), node: *node })
    }

    /// `_node_module(view, node)` x:599-605.
    pub fn node_module(&self, call: &NodeKey) -> Option<String> {
        let index = self.call_module.get_or_init(|| {
            let mut index = HashMap::new();
            for (p, tid) in self.loaded.view.trees.iter() {
                let t = &self.loaded.arenas[tid];
                let m = self.module_of(p);
                for n in t.walk(NodeId(0)) {
                    if t.ty(n) == "Call" {
                        index.insert(nk(t, n), m.clone());
                    }
                }
            }
            index
        });
        index.get(call).cloned()
    }

    /// `_call_sites(view)` x:1559-1588, per path literally (a shared tree's calls are listed once per path).
    pub fn call_sites(&self) -> K3Result<&PyDict<String, Vec<CallSite>>> {
        if let Some(s) = self.call_sites.get() {
            return Ok(s);
        }
        let defs = &self.loaded.view.defs;
        let mut sites: PyDict<String, Vec<CallSite>> = PyDict::new();
        for (path, tid) in self.loaded.view.trees.iter() {
            let tree = &self.loaded.arenas[tid];
            let module = self.module_of(path);
            let imps = imports(tree, &module, Some(path));
            for top in tree.list(NodeId(0), "body") {
                let enc = if tree.is(top, &FUNCS) { Some(top) } else { None };
                let stmts = match enc {
                    Some(e) => tree.list(e, "body"),
                    None => vec![top],
                };
                let direct: Vec<NodeId> = stmts
                    .into_iter()
                    .filter(|st| tree.is(*st, &["Expr", "Assign", "AnnAssign", "Return"]))
                    .filter_map(|st| tree.node(st, "value"))
                    .collect();
                for call in tree.walk(top) {
                    if tree.ty(call) != "Call" {
                        continue;
                    }
                    let Some(n) = py::call_name(tree, Some(call))? else { continue };
                    if n.is_empty() {
                        continue;
                    }
                    let (head, rest) = partition(&n);
                    let mut q: Option<String> = None;
                    let own = format!("{module}.{n}");
                    if defs.contains(&own) {
                        q = Some(own);
                    } else if let Some(target) = imps.get(&head.to_string()).filter(|x| !x.is_empty()) {
                        q = Some(if rest.is_empty() { target.clone() } else { format!("{target}.{rest}") });
                    }
                    if let Some(q) = q.filter(|q| defs.contains(q)) {
                        sites.setdefault(q, Vec::new()).push(CallSite {
                            path: path.clone(),
                            module: module.clone(),
                            call: nk(tree, call),
                            enclosing: enc.map(|e| nk(tree, e)),
                            direct: direct.contains(&call),
                        });
                    }
                }
            }
        }
        let _ = self.call_sites.set(sites);
        Ok(self.call_sites.get().expect("just set"))
    }

    /// `view.guard_by_name(name, forms)` x:247-257: the index of the first guard matching, in Python's order of
    /// evaluation.
    pub fn guard_by_name(&self, name: Option<&str>, forms: &[&str]) -> K3Result<Option<usize>> {
        let name = match name {
            Some(n) if !n.is_empty() => n,
            _ => return Ok(None),
        };
        let short = super::common::last_seg(name);
        for (i, g) in self.guards.iter().enumerate() {
            // `g.get("form") not in forms`: a set test, so an unhashable form raises
            match gget(g, "form") {
                Some(Value::Arr(_)) | Some(Value::Obj(_)) => return Err(PyErr::Type.into()),
                Some(Value::Str(f)) if forms.contains(&f.as_str()) => {}
                _ => continue,
            }
            let gname = gget(g, "name").and_then(Value::as_str);
            if gname == Some(name) || gname == Some(short) {
                return Ok(Some(i));
            }
            // `(g.get("definition") or "").split(".")[-1] == short`
            match gget(g, "definition") {
                Some(d) if d.truthy() => match d {
                    Value::Str(s) => {
                        if super::common::last_seg(s) == short {
                            return Ok(Some(i));
                        }
                    }
                    _ => return Err(PyErr::Attribute.into()),
                },
                _ => {
                    if short.is_empty() {
                        return Ok(Some(i));
                    }
                }
            }
            // `short in (g.get("aliases") or [])`
            match gget(g, "aliases") {
                Some(a) if a.truthy() => {
                    let hit = match a {
                        Value::Str(s) => s.contains(short),
                        Value::Arr(items) => items.iter().any(|x| x.as_str() == Some(short)),
                        Value::Obj(m) => m.iter().any(|(k, _)| k == short),
                        _ => return Err(PyErr::Type.into()),
                    };
                    if hit {
                        return Ok(Some(i));
                    }
                }
                _ => {}
            }
        }
        Ok(None)
    }

    /// `view.definition_node(guard)` x:259-264.
    pub fn definition_node(&self, guard: usize) -> K3Result<Option<NodeKey>> {
        let g = &self.guards[guard];
        // `self.defs.get(guard.get("definition") or "")`: an unhashable key raises, another non-str misses
        let node = match gget(g, "definition") {
            Some(d) if d.truthy() => match d {
                Value::Str(s) => self.def(s),
                Value::Arr(_) | Value::Obj(_) => return Err(PyErr::Type.into()),
                _ => None,
            },
            _ => self.def(""),
        };
        if let Some(n) = &node
            && self.tree_of(n).ty(n.node) == "ClassDef"
            && gget(g, "form").and_then(Value::as_str) == Some("dependency")
        {
            let d = gget(g, "definition").and_then(Value::as_str).unwrap_or("");
            return Ok(self.def(&format!("{d}.__call__")).or(node));
        }
        Ok(node)
    }

    /// `_test_guard_effect(view, path, guards)` x:280-285 with pipeline.py:196-198 over the declared test paths.
    /// Each call adds one row to the effect log.
    pub fn test_guard_effect(
        &self,
        path: &str,
        guards: Vec<crate::json::Value>,
        site: &'static str,
        call: &NodeKey,
    ) -> Vec<crate::json::Value> {
        let mut rows = self.effects.take();
        rows.push(EffectRow { site, call: call.clone(), path: path.to_string(), ids_in: guards.clone() });
        self.effects.set(rows);
        let test = self
            .test_paths
            .iter()
            .any(|root| root == "." || path == root || path.starts_with(&format!("{root}/")));
        if !guards.is_empty() && test { Vec::new() } else { guards }
    }

    /// The effect log so far, in call order.
    /// First user: the k4 subcommand, not yet in the tree.
    #[allow(dead_code)]
    pub fn effect_log(&self) -> Vec<EffectRow> {
        let rows = self.effects.take();
        let out = rows.clone();
        self.effects.set(rows);
        out
    }
}
