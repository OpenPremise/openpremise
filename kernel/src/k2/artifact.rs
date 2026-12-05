//! The K2 artifact, built as the old producer's capture builds it: the view and its tables, the gap paths over D_gap,
//! every tree's facts over N(path), every scope's facts over S(path), and _body_index (extract.py:1870-1888 at
//! 343cd51a). Each inner object keeps the capture's insertion order.

use std::collections::{BTreeMap, HashMap};

use super::queries;
use super::tree::{DEFS, FUNCS};
use super::view::{absolute_imports, import_roots, imports};
use super::{ARTIFACT_KEYS, Arenas, NAME_KEYS, NodeId, PyDict, SCOPE_KEYS, TREE_KEYS, Tree, TreeId, View};
use super::{bindings, bindings_of, module_bindings, scope_bindings};
use crate::json::{self, Value};
use crate::k1::Fail;
use super::view::module_of;

fn s(x: &str) -> Value {
    Value::Str(x.to_string())
}

fn int<T: ToString>(x: T) -> Value {
    Value::Int(x.to_string())
}

fn obj(keys: &[&str], vals: Vec<Value>) -> Value {
    Value::Obj(keys.iter().map(|k| k.to_string()).zip(vals).collect())
}

fn pairs(d: &PyDict<String, String>) -> Value {
    Value::Arr(d.iter().map(|(k, v)| Value::Arr(vec![s(k), s(v)])).collect())
}

fn strs(v: &[String]) -> Value {
    Value::Arr(v.iter().map(|x| s(x)).collect())
}

fn bad(reason: &str) -> Fail {
    Fail(format!("k2: k1 artifact: {reason}"))
}

/// A node list as refs, singletons dropped (k2.py node_list).
fn node_list(t: &Tree, rm: &[Value], ids: &[NodeId]) -> Value {
    Value::Arr(ids.iter().filter(|n| !t.singleton[n.0 as usize]).map(|n| rm[n.0 as usize].clone()).collect())
}

fn take_obj(v: Option<Value>) -> Vec<(String, Value)> {
    match v {
        Some(Value::Obj(m)) => m,
        _ => Vec::new(),
    }
}

/// For K2, K3 and CTL: K1's artifact as the View, the arenas, the parse gaps' paths and K1's ingest record (Null when
/// absent). The one place the arenas and the View are built; `build` and `load` both call it. Each tree is walked
/// against the snapshot schema table where one is handed (`schema`, the load's alone), under the path it is built for.
pub(super) fn view_of(
    k1: Value,
    schema: Option<&super::schema::Schema>,
) -> Result<(View, Arenas, Vec<String>, Value), Fail> {
    let mut top = take_obj(Some(k1));
    let mut take = |key: &str| top.iter().position(|(k, _)| k == key).map(|i| top.swap_remove(i).1);
    let ingest = take("ingest").unwrap_or(Value::Null);
    let parse = take("parse").ok_or_else(|| bad("no parse record"))?;
    let mut node_forms: BTreeMap<String, Value> = take_obj(take("trees")).into_iter().collect();
    let mut parsed: Vec<(String, String)> = Vec::new();
    for (p, sha) in take_obj(parse.get("trees").cloned()) {
        match sha {
            Value::Str(d) => parsed.push((p, d)),
            _ => return Err(bad("a parse tree digest that is not a string")),
        }
    }
    let gap_paths: Vec<String> = match parse.get("gaps") {
        Some(Value::Arr(a)) => a.iter().filter_map(|g| g.get("path").and_then(Value::as_str).map(str::to_string)).collect(),
        _ => Vec::new(),
    };
    // identical bytes share one tree, the last parse of them (pipeline.py's TREE_CACHE keyed by sha256)
    let mut arenas: Arenas = BTreeMap::new();
    for (p, sha) in parsed.iter().rev() {
        let form = node_forms.remove(p).ok_or_else(|| bad("a parsed path without its tree"))?;
        let id = TreeId(sha.clone());
        if !arenas.contains_key(&id) {
            arenas.insert(id.clone(), super::tree::build(id, form, schema.map(|t| (p.as_str(), t)))?);
        }
    }
    let view = View::build(&parsed, &arenas, &gap_paths);
    Ok((view, arenas, gap_paths, ingest))
}

/// The body index's two tables, before rendering: `owner` keyed by node identity (a shared tree's node is one key, and
/// a later path replaces its value in place), and `by_last` from `view.defs`, each in the order `build` renders it.
pub(crate) fn body_index(
    view: &View,
    arenas: &Arenas,
) -> (PyDict<(TreeId, NodeId), String>, PyDict<String, Vec<(TreeId, NodeId)>>) {
    let mut owner: PyDict<(TreeId, NodeId), String> = PyDict::new();
    for (p, tid) in view.trees.iter() {
        let t = &arenas[tid];
        for node in t.list(NodeId(0), "body") {
            if t.is(node, &DEFS) {
                owner.insert((t.id.clone(), node), p.clone());
                if t.ty(node) == "ClassDef" {
                    for sub in t.list(node, "body") {
                        if t.is(sub, &FUNCS) {
                            owner.insert((t.id.clone(), sub), p.clone());
                        }
                    }
                }
            }
        }
    }
    let mut by_last: PyDict<String, Vec<(TreeId, NodeId)>> = PyDict::new();
    for (q, (p, n)) in view.defs.iter() {
        let last = q.rsplit('.').next().unwrap_or("").to_string();
        let tid = view.trees.get(p).cloned().expect("a view path");
        by_last.setdefault(last, Vec::new()).push((tid, *n));
    }
    (owner, by_last)
}

/// The artifact from K1's artifact, the snapshot's `python` and the declaration.
pub(super) fn build(python: String, k1: Value, decl: &Value) -> Result<Vec<u8>, Fail> {
    let (view, arenas, gap_paths, _ingest) = view_of(k1, None)?;
    // the domains: an input binding the absent name is refused here, before anything is written
    let dom = super::domains::domains(&view, &arenas, decl)?;
    let paths: Vec<(String, TreeId)> = view.trees.iter().cloned().collect();
    let rmaps: BTreeMap<String, Vec<Value>> = paths.iter().map(|(p, tid)| (p.clone(), arenas[tid].refs(p))).collect();
    let tree_of = |p: &str| &arenas[&view.trees.get(&p.to_string()).cloned().expect("a view path")];

    // modules, gap_modules_files
    let modules = Value::Arr(
        paths
            .iter()
            .map(|(p, _)| {
                let root = view.roots.get(p).cloned().unwrap_or_default();
                obj(&["path", "import_root", "module"], vec![s(p), s(&root), s(&view.module_of(p))])
            })
            .collect(),
    );
    // every parsed path is in view.trees, and import_roots reads its paths as a set
    let mut with_gaps: Vec<String> = view.trees.iter().map(|(p, _)| p.clone()).collect();
    with_gaps.extend(gap_paths.iter().cloned());
    let gap_roots = import_roots(&with_gaps);
    let gap_files = Value::Arr(
        gap_paths
            .iter()
            .map(|g| {
                let root = gap_roots.get(g).cloned().unwrap_or_default();
                obj(&["path", "import_root", "module"], vec![s(g), s(&root), s(&module_of(g, &root))])
            })
            .collect(),
    );

    // view; def_ref is the ref the last defs key holding a node gave it
    let mut def_ref: HashMap<(TreeId, NodeId), Value> = HashMap::new();
    let mut defs = Vec::new();
    for (q, (p, n)) in view.defs.iter() {
        let r = rmaps[p][n.0 as usize].clone();
        let tid = view.trees.get(p).cloned().expect("a view path");
        def_ref.insert((tid, *n), r.clone());
        defs.push(Value::Arr(vec![s(q), r]));
    }
    let view_v = obj(
        &["module_paths", "modules", "defs", "assigns", "name_lines", "gap_modules", "module_imports"],
        vec![
            Value::Arr(view.module_paths.iter().map(|(m, ps)| Value::Arr(vec![s(m), strs(ps)])).collect()),
            Value::Arr(view.modules.iter().map(|(m, p)| Value::Arr(vec![s(m), s(p)])).collect()),
            Value::Arr(defs),
            Value::Arr(view.assigns.iter().map(|((p, l), n)| Value::Arr(vec![s(p), int(l), s(n)])).collect()),
            Value::Arr(view.name_lines.iter().map(|(q, l)| Value::Arr(vec![s(q), int(l)])).collect()),
            Value::Arr(view.gap_modules.iter().map(|(m, p)| Value::Arr(vec![s(m), s(p)])).collect()),
            Value::Arr(view.module_imports.iter().map(|(m, d)| Value::Arr(vec![s(m), pairs(d)])).collect()),
        ],
    );

    // gap_path over D_gap, each from depth 0
    let gap_path = Value::Arr(
        dom.d_gap
            .iter()
            .map(|d| Value::Arr(vec![s(d), view.gap_path(d, 0).map(|g| s(&g)).unwrap_or(Value::Null)]))
            .collect(),
    );

    // trees.<path>
    let mut trees_out = Vec::new();
    for (p, _) in &paths {
        let t = tree_of(p);
        let rm = &rmaps[p];
        let m = view.module_of(p);
        // sorted by json.dumps(ref) text, as the capture sorts them
        let mut msn: Vec<(String, Value)> = queries::module_scope_nodes(t)
            .into_iter()
            .enumerate()
            .filter(|&(i, on)| on && !t.singleton[i])
            .map(|(i, _)| {
                let mut key = String::new();
                super::tree::py_dumps_ascii(&rm[i], &mut key);
                (key, rm[i].clone())
            })
            .collect();
        msn.sort_by(|a, b| a.0.cmp(&b.0));
        let aliases = Value::Arr(
            queries::all_aliases(t).iter().map(|(a, vs)| Value::Arr(vec![s(a), node_list(t, rm, vs)])).collect(),
        );
        let bound = Value::Arr(
            queries::bound_target_sites(t)
                .into_iter()
                .map(|x| Value::Arr(vec![rm[x.0 as usize].clone(), strs(&queries::bound_targets(t, x))]))
                .collect(),
        );
        let names = Value::Arr(
            dom.n[p]
                .iter()
                .map(|n| {
                    let mb = module_bindings(t, n).map(int).unwrap_or(Value::Null);
                    let entry = obj(
                        &NAME_KEYS,
                        vec![
                            int(bindings_of(t, n)),
                            mb,
                            int(scope_bindings(t, NodeId(0), n)),
                            node_list(t, rm, &bindings(t, n)),
                        ],
                    );
                    Value::Arr(vec![s(n), entry])
                })
                .collect(),
        );
        let leaves = vec![
            pairs(&imports(t, &m, Some(p))),
            pairs(&imports(t, &m, None)),
            pairs(&absolute_imports(t, &m, p)),
            node_list(t, rm, &queries::module_scope(t)),
            Value::Arr(msn.into_iter().map(|(_, r)| r).collect()),
            aliases,
            bound,
            names,
        ];
        trees_out.push((p.clone(), obj(&TREE_KEYS, leaves)));
    }

    // scopes.<path>: each entry holds only the keys of its node class, in SCOPE_KEYS order
    let mut scopes_out = Vec::new();
    for (p, _) in &paths {
        let t = tree_of(p);
        let rm = &rmaps[p];
        let mut entries = Vec::new();
        for &sc in &dom.s[p] {
            let func = t.is(sc, &FUNCS);
            let def = t.is(sc, &DEFS);
            let lambda_or_func = func || t.ty(sc) == "Lambda";
            let mut f: Vec<(String, Value)> = Vec::new();
            let mut put = |k: usize, v: Value| f.push((SCOPE_KEYS[k].to_string(), v));
            if func {
                put(0, strs(&queries::param_names(t, sc)));
            }
            if def {
                put(1, node_list(t, rm, &queries::body_statements(t, sc)));
            }
            if lambda_or_func {
                put(2, strs(&queries::names_bound_in(t, sc)));
            }
            if func {
                let counts = dom.n[p]
                    .iter()
                    .filter_map(|n| {
                        let c = scope_bindings(t, sc, n);
                        (c > 0).then(|| Value::Arr(vec![s(n), int(c)]))
                    })
                    .collect();
                put(3, Value::Arr(counts));
            }
            if def {
                let mut own = Vec::new();
                for st in t.list(sc, "body") {
                    if let Value::Arr(rs) = node_list(t, rm, &queries::walk_own(t, st)) {
                        own.extend(rs);
                    }
                }
                put(4, Value::Arr(own));
            }
            if func {
                put(5, node_list(t, rm, &queries::own_nodes(t, sc)));
                put(6, node_list(t, rm, &queries::owned(t, sc)));
            }
            entries.push(Value::Arr(vec![rm[sc.0 as usize].clone(), Value::Obj(f)]));
        }
        scopes_out.push((p.clone(), Value::Arr(entries)));
    }

    // body_index: owner keyed by node identity (a shared tree's node is one key), by_last from view.defs
    let (owner, by_last) = body_index(&view, &arenas);
    let body_index = obj(
        &["owner", "by_last"],
        vec![
            Value::Arr(
                owner.iter().map(|((_, n), p)| Value::Arr(vec![rmaps[p][n.0 as usize].clone(), s(p)])).collect(),
            ),
            Value::Arr(
                by_last
                    .iter()
                    .map(|(last, ns)| Value::Arr(vec![s(last), Value::Arr(ns.iter().map(|k| def_ref[k].clone()).collect())]))
                    .collect(),
            ),
        ],
    );

    let basis = obj(
        &["trees", "gaps"],
        vec![Value::Arr(paths.iter().map(|(p, _)| s(p)).collect()), strs(&gap_paths)],
    );
    let artifact = obj(
        &ARTIFACT_KEYS,
        vec![
            s(&python),
            basis,
            modules,
            gap_files,
            view_v,
            gap_path,
            Value::Obj(trees_out),
            Value::Obj(scopes_out),
            body_index,
        ],
    );
    let mut out = json::ordered(&artifact);
    out.push(b'\n');
    Ok(out)
}
