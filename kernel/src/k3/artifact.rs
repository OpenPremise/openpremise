//! The K3 artifact (cap:40-336): the leaves in the capture's order, each ref formed at the path the capture forms it
//! at (the first path for `ref()`, cap:48-54; the current path for the tables and constructor middlewares, but the
//! first path for `direct_return_ctor`'s returned node), written with `json::ordered` and one closing newline.

use std::collections::HashMap;

use super::common::nk;
use super::compose::{
    Binding, Objs, call_bindings, composer_loop, constructor_middlewares, decorator_key, find_middleware_bindings,
    find_unknown_registration_forms, include_calls, is_bound_registration, is_parameter_registration, is_registration,
    mount_calls,
};
use super::deps::{
    copying_call, depends_chain, depends_guard, dependency_guards, named_dependency_list, param_defaults,
    plain_dependency,
};
use super::domains::{Site, domain_sites};
use super::objects::{DirectReturn, app_objects, direct_return_ctor, is_factory, local_apps, r3124_factory, r3124_local, resolve_local};
use super::routes::{FlagScope, call_through, chains, includes, registration_decorator, registrations, settings_flag_scope};
use super::view::{K3View, gget};
use super::{
    ARTIFACT_KEYS, BASIS_KEYS, Bound, CONDITION_KEYS, Condition, Edge, EdgeKind, Include, K3Result, Link,
    NOTES_KEYS, NodeKey, Notes, OBJECT_KEYS, ObjKey, ObjKind, PREFIX_NOTE_KEYS, PrefixNote, REFUSAL_KEYS,
    REGISTRATION_KEYS, Refusal, Registration, TABLE_KEYS, py,
};
use crate::json::{self, Value};
use crate::k2::{NodeId, PyDict};

/// A per-path helper table: path -> `[[site, answer]...]`, exactly its domain's sites in order.
pub type Table<T> = PyDict<String, Vec<(Site, T)>>;

/// `depends_chain`: `[[gid, [gid...]]]`, first seen (cap:251, 279-285).
pub type DependsChain = Vec<(Value, Vec<Value>)>;

/// `[[gid...], [refusal...]]` (cap:291).
#[derive(Clone, Debug)]
pub struct GuardsAndRefusals {
    pub guards: Vec<Value>,
    pub refusals: Vec<Refusal>,
}

/// The 20 helper tables (cap:246-320), in TABLE_KEYS order.
pub struct Tables {
    pub is_factory: Table<bool>,
    pub local_apps: Table<Vec<String>>,
    pub call_bindings: Table<Vec<Binding>>,
    pub call_bindings_every: Table<Vec<Binding>>,
    pub r3124: Table<Option<(String, NodeId)>>,
    pub param_defaults: Table<Vec<(String, NodeId)>>,
    pub decorator_keys: Table<Option<ObjKey>>,
    pub registration_decorator: Table<bool>,
    pub call_through: Table<bool>,
    pub composer_loop: Table<bool>,
    pub is_registration: Table<bool>,
    pub depends_guard: Table<Option<Value>>,
    pub dependency_guards: Table<GuardsAndRefusals>,
    pub direct_return_ctor: Table<Option<DirectReturn>>,
    pub r3124_factory: Table<bool>,
    pub named_dependency_list: Table<Option<NodeId>>,
    pub copying_call: Table<bool>,
    pub plain_dependency: Table<bool>,
    pub is_bound_registration: Table<(bool, bool)>,
    pub is_parameter_registration: Table<bool>,
}

/// The K3 artifact (cap:327-335).
pub struct K3Artifact {
    pub python: String,
    pub trees: Vec<String>,
    pub gaps: Vec<String>,
    pub objects: Objs,
    pub factory_keys: PyDict<String, (ObjKey, Option<String>)>,
    pub object_refusals: Vec<Refusal>,
    pub edges: Vec<Edge>,
    pub includes: PyDict<ObjKey, Vec<Include>>,
    pub chains: Vec<(ObjKey, Vec<Vec<Link>>)>,
    pub registrations: Vec<Registration>,
    pub route_refusals: Vec<Refusal>,
    pub tables: Tables,
    pub depends_chain: DependsChain,
    pub unknown_registration_forms: Vec<Refusal>,
    pub constructor_middlewares: Vec<(ObjKey, NodeKey, String)>,
    pub middleware_bindings: PyDict<ObjKey, Vec<Value>>,
}

/// The helper tables over k3.py's domains (cap:246-320).
pub fn tables(v: &K3View, objs: &Objs) -> K3Result<(Tables, DependsChain)> {
    let mut tb = Tables {
        is_factory: PyDict::new(),
        local_apps: PyDict::new(),
        call_bindings: PyDict::new(),
        call_bindings_every: PyDict::new(),
        r3124: PyDict::new(),
        param_defaults: PyDict::new(),
        decorator_keys: PyDict::new(),
        registration_decorator: PyDict::new(),
        call_through: PyDict::new(),
        composer_loop: PyDict::new(),
        is_registration: PyDict::new(),
        depends_guard: PyDict::new(),
        dependency_guards: PyDict::new(),
        direct_return_ctor: PyDict::new(),
        r3124_factory: PyDict::new(),
        named_dependency_list: PyDict::new(),
        copying_call: PyDict::new(),
        plain_dependency: PyDict::new(),
        is_bound_registration: PyDict::new(),
        is_parameter_registration: PyDict::new(),
    };
    let mut chain: DependsChain = Vec::new();
    for (p, tid) in v.loaded.view.trees.iter() {
        let t = &v.loaded.arenas[tid];
        let module = v.module_of(p);
        let s = domain_sites(t);
        let key = |n: NodeId| nk(t, n);
        let path = p.clone();

        let mut rows = Vec::new();
        for &f in &s.f {
            rows.push((Site::Node(f), is_factory(v, &module, &key(f))?));
        }
        tb.is_factory.insert(path.clone(), rows);
        let mut rows = Vec::new();
        for &f in &s.fd {
            rows.push((Site::Node(f), local_apps(t, f)?.into_iter().collect()));
        }
        tb.local_apps.insert(path.clone(), rows);
        let mut rows = Vec::new();
        for &f in &s.f {
            rows.push((Site::Node(f), call_bindings(v, objs, &key(f), &module, false)?));
        }
        tb.call_bindings.insert(path.clone(), rows);
        let mut rows = Vec::new();
        for &f in &s.f {
            rows.push((Site::Node(f), call_bindings(v, objs, &key(f), &module, true)?));
        }
        tb.call_bindings_every.insert(path.clone(), rows);
        let mut rows = Vec::new();
        for &f in &s.f {
            let local = r3124_local(v, &module, &key(f))?;
            rows.push((Site::Node(f), local.map(|(l, c)| (l, c.node))));
        }
        tb.r3124.insert(path.clone(), rows);
        let rows = s
            .fd
            .iter()
            .map(|&f| {
                let pd = param_defaults(t, f)
                    .into_iter()
                    .map(|(a, d)| (t.str_of(a, "arg").unwrap_or("").to_string(), d))
                    .collect();
                (Site::Node(f), pd)
            })
            .collect();
        tb.param_defaults.insert(path.clone(), rows);
        let (mut dk, mut rd, mut ct) = (Vec::new(), Vec::new(), Vec::new());
        for &d in &s.dec {
            let n = py::call_name(t, Some(d))?;
            let k = match n.as_deref() {
                Some(n) if n.contains('.') => decorator_key(v, objs, &module, t, Some(super::common::rsplit1(n).0)),
                _ => None,
            };
            dk.push((Site::Node(d), k));
            rd.push((Site::Node(d), registration_decorator(t, objs, &module, d)?));
            ct.push((Site::Node(d), call_through(v, &module, &key(d))?));
        }
        tb.decorator_keys.insert(path.clone(), dk);
        tb.registration_decorator.insert(path.clone(), rd);
        tb.call_through.insert(path.clone(), ct);
        let mut rows = Vec::new();
        for &lp in &s.l {
            rows.push((Site::Node(lp), composer_loop(t, lp)?));
        }
        tb.composer_loop.insert(path.clone(), rows);
        let mut rows = Vec::new();
        for &c in &s.rc {
            rows.push((Site::Node(c), is_registration(v, &key(c), &module, true)?));
        }
        tb.is_registration.insert(path.clone(), rows);
        let mut rows = Vec::new();
        for &c in &s.dep {
            let g = depends_guard(v, Some(&key(c)))?;
            // `g.get("id") if g else None`
            let gid = g.and_then(|g| gget(&v.guards[g], "id").cloned()).filter(|x| !matches!(x, Value::Null));
            if let (Some(gi), Some(id)) = (g, gid.as_ref())
                && chain.iter().all(|(x, _)| !py::py_eq(x, id))
            {
                chain.push((id.clone(), depends_chain(v, gi, &[])?));
            }
            rows.push((Site::Node(c), gid));
        }
        tb.depends_guard.insert(path.clone(), rows);
        let mut rows = Vec::new();
        for &dv in &s.dk {
            let mut refs = Vec::new();
            let got = dependency_guards(v, Some(&key(dv)), p, t.line(dv), &mut refs)?;
            rows.push((Site::Node(dv), GuardsAndRefusals { guards: got, refusals: refs }));
        }
        tb.dependency_guards.insert(path.clone(), rows);
        let mut rows = Vec::new();
        for &c in &s.dep {
            rows.push((Site::Node(c), plain_dependency(v, &key(c))?));
        }
        tb.plain_dependency.insert(path.clone(), rows);
        let mut rows = Vec::new();
        for &nm in &s.dkn {
            rows.push((Site::Node(nm), named_dependency_list(v, p, &key(nm))?.map(|x| x.node)));
        }
        tb.named_dependency_list.insert(path.clone(), rows);
        let (mut drc, mut r3f) = (Vec::new(), Vec::new());
        for &st in &s.a {
            let value = t.node(st, "value").expect("an A site has a call value");
            drc.push((Site::Node(st), direct_return_ctor(v, &module, &key(value))?));
            let cn = py::call_name(t, Some(value))?;
            let q = match cn.as_deref() {
                Some(c) if !c.is_empty() => resolve_local(v, &module, Some(c)),
                _ => None,
            };
            let f = v.def(q.as_deref().unwrap_or(""));
            let fmod = match q.as_deref() {
                Some(q) => super::common::rsplit1(q).0.to_string(),
                None => module.clone(),
            };
            r3f.push((Site::Node(st), r3124_factory(v, &fmod, p, &key(st), f.as_ref())?));
        }
        tb.direct_return_ctor.insert(path.clone(), drc);
        tb.r3124_factory.insert(path.clone(), r3f);
        let mut rows = Vec::new();
        for &c in &s.c {
            rows.push((Site::Node(c), copying_call(v, p, &key(c))?));
        }
        tb.copying_call.insert(path.clone(), rows);
        // the two scopes find_conditional_registrations binds: the first U29 binding, the R-3124 local
        let mut bound_of: HashMap<NodeId, (Binding, Binding)> = HashMap::new();
        for &f in &s.f {
            let b = call_bindings(v, objs, &key(f), &module, false)?.into_iter().next().unwrap_or_else(PyDict::new);
            let fname = t.str_of(f, "name").unwrap_or("");
            let mut fkb: Binding = PyDict::new();
            if let Some((k, Some(ret))) = v.factory_keys.get(&format!("{module}.{fname}"))
                && !ret.is_empty()
            {
                fkb.insert(ret.clone(), Bound::Obj(k.clone()));
            }
            bound_of.insert(f, (b, fkb));
        }
        let (mut ibr, mut ipr) = (Vec::new(), Vec::new());
        let none = (PyDict::new(), PyDict::new());
        for &(f, c) in &s.bc {
            let (b, fkb) = bound_of.get(&f).unwrap_or(&none);
            ibr.push((Site::Pair(f, c), (is_bound_registration(t, c, b)?, is_bound_registration(t, c, fkb)?)));
            ipr.push((Site::Pair(f, c), is_parameter_registration(v, objs, &key(f), &module, &key(c))?));
        }
        tb.is_bound_registration.insert(path.clone(), ibr);
        tb.is_parameter_registration.insert(path, ipr);
    }
    Ok((tb, chain))
}

/// `capture(fixture)` (cap:40-336) over the view.
pub fn build(v: &mut K3View) -> K3Result<K3Artifact> {
    let mut object_refusals = Vec::new();
    let objects = app_objects(v, &mut object_refusals)?;
    let v: &K3View = v;
    let factory_keys = v.factory_keys.clone();
    let middleware_bindings = find_middleware_bindings(v, &objects)?;
    let mut route_refusals = Vec::new();
    let mut flags: PyDict<String, FlagScope> = PyDict::new();
    for (p, _) in v.loaded.view.trees.iter() {
        let t = v.tree(p).expect("a view path has a tree");
        flags.insert(p.clone(), settings_flag_scope(t, p)?);
    }
    let mut edges = Vec::new();
    for c in include_calls(v, &objects)? {
        edges.push(Edge { path: c.path, call: c.call, parent: c.parent, child: c.child, kind: EdgeKind::Include });
    }
    for c in mount_calls(v, &objects)? {
        edges.push(Edge { path: c.path, call: c.call, parent: c.parent, child: c.child, kind: EdgeKind::Mount });
    }
    let incs = includes(v, &objects, &flags, &mut route_refusals)?;
    let mut chain_list = Vec::new();
    for (k, _) in objects.iter() {
        chain_list.push((k.clone(), chains(&incs, k)?));
    }
    let regs = registrations(v, &objects, &middleware_bindings, &incs, &flags, &mut route_refusals)?;
    let (tb, depends) = tables(v, &objects)?;
    let mut cm = Vec::new();
    for (p, tid) in v.loaded.view.trees.iter() {
        let t = &v.loaded.arenas[tid];
        let module = v.module_of(p);
        for node in t.list(NodeId(0), "body") {
            for (k, m) in constructor_middlewares(t, &module, node, &objects)? {
                cm.push((k, nk(t, m), p.clone()));
            }
        }
    }
    let unknown = find_unknown_registration_forms(v)?;
    Ok(K3Artifact {
        python: v.loaded.python.clone(),
        trees: v.loaded.view.trees.iter().map(|(p, _)| p.clone()).collect(),
        gaps: v.loaded.gap_paths.clone(),
        objects,
        factory_keys,
        object_refusals,
        edges,
        includes: incs,
        chains: chain_list,
        registrations: regs,
        route_refusals,
        tables: tb,
        depends_chain: depends,
        unknown_registration_forms: unknown,
        constructor_middlewares: cm,
        middleware_bindings,
    })
}

fn s(x: &str) -> Value {
    Value::Str(x.to_string())
}

fn int<T: ToString>(x: T) -> Value {
    Value::Int(x.to_string())
}

fn obj(keys: &[&str], vals: Vec<Value>) -> Value {
    Value::Obj(keys.iter().map(|k| k.to_string()).zip(vals).collect())
}

fn key_v(k: &ObjKey) -> Value {
    Value::Arr(vec![s(&k.module), s(&k.name)])
}

fn opt_key(k: Option<&ObjKey>) -> Value {
    k.map(key_v).unwrap_or(Value::Null)
}

fn refusal_v(r: &Refusal) -> Value {
    obj(&REFUSAL_KEYS, vec![s(r.class), s(r.rule), s(&r.expected), s(&r.actual), s("extract"), s(&r.path)])
}

fn note_v(n: &PrefixNote) -> Value {
    obj(&PREFIX_NOTE_KEYS, vec![s("settings"), s(&n.name), s(""), s(&n.at)])
}

fn cond_v(c: &Condition) -> Value {
    obj(&CONDITION_KEYS, vec![s("settings_flag"), s(&c.test), s(&c.at)])
}

fn notes_v(n: &Notes) -> Value {
    obj(&NOTES_KEYS, vec![Value::Arr(n.prefix.iter().map(note_v).collect()), Value::Arr(n.cond.iter().map(cond_v).collect())])
}

fn link_v(l: &Link) -> Value {
    Value::Arr(vec![
        key_v(&l.key),
        s(&l.extra),
        Value::Arr(l.guards.clone()),
        l.notes.as_ref().map(notes_v).unwrap_or(Value::Obj(Vec::new())),
    ])
}

fn binding_v(b: &Binding) -> Value {
    Value::Arr(
        b.iter()
            .map(|(n, k)| {
                let kv = match k {
                    Bound::Obj(k) => key_v(k),
                    Bound::Root => Value::Null,
                };
                Value::Arr(vec![s(n), kv])
            })
            .collect(),
    )
}

/// Refs by path, each computed once.
struct Refs<'v, 'a> {
    v: &'v K3View<'a>,
    by_path: HashMap<String, Vec<Value>>,
}

impl Refs<'_, '_> {
    /// A node's ref at a path (`rmaps[path][id(n)]`).
    fn at(&mut self, path: &str, n: NodeId) -> Value {
        if !self.by_path.contains_key(path) {
            let t = self.v.tree(path).expect("a view path has a tree");
            self.by_path.insert(path.to_string(), t.refs(path));
        }
        self.by_path[path][n.0 as usize].clone()
    }

    /// The capture's `ref(n)`: the first sorted path holding the node's tree (cap:48-54).
    fn first(&mut self, k: &NodeKey) -> Value {
        let p = self.v.first_path(&k.tree).to_string();
        self.at(&p, k.node)
    }

    fn site(&mut self, path: &str, site: &Site) -> Value {
        match site {
            Site::Node(n) => self.at(path, *n),
            Site::Pair(a, b) => Value::Arr(vec![self.at(path, *a), self.at(path, *b)]),
        }
    }

    fn table<T>(&mut self, tb: &Table<T>, mut answer: impl FnMut(&mut Self, &str, &T) -> Value) -> Value {
        Value::Obj(
            tb.iter()
                .map(|(p, rows)| {
                    let rows = rows.iter().map(|(st, a)| Value::Arr(vec![self.site(p, st), answer(self, p, a)])).collect();
                    (p.clone(), Value::Arr(rows))
                })
                .collect(),
        )
    }
}

/// The artifact as bytes: ARTIFACT_KEYS order, every inner object in the capture's order.
pub fn write(v: &K3View, a: &K3Artifact) -> Vec<u8> {
    let mut r = Refs { v, by_path: HashMap::new() };
    let b = Value::Bool;
    let objects = Value::Arr(
        a.objects
            .iter()
            .map(|(k, o)| {
                let kind = if o.kind == ObjKind::App { "app" } else { "router" };
                Value::Arr(vec![
                    key_v(k),
                    obj(
                        &OBJECT_KEYS,
                        vec![
                            s(&o.module),
                            s(&o.name),
                            s(kind),
                            s(&o.path),
                            int(o.line),
                            s(&o.prefix),
                            Value::Arr(o.prefix_notes.iter().map(note_v).collect()),
                            Value::Arr(o.group_guards.clone()),
                        ],
                    ),
                ])
            })
            .collect(),
    );
    let factory_keys = Value::Arr(
        a.factory_keys
            .iter()
            .map(|(q, (k, n))| {
                Value::Arr(vec![s(q), Value::Arr(vec![key_v(k), n.as_deref().map(s).unwrap_or(Value::Null)])])
            })
            .collect(),
    );
    let edges = Value::Arr(
        a.edges
            .iter()
            .map(|e| {
                let kind = if e.kind == EdgeKind::Include { "include" } else { "mount" };
                Value::Arr(vec![s(&e.path), r.first(&e.call), opt_key(e.parent.as_ref()), key_v(&e.child), s(kind)])
            })
            .collect(),
    );
    let includes_v = Value::Arr(
        a.includes
            .iter()
            .map(|(c, es)| {
                let es = es
                    .iter()
                    .map(|i| {
                        Value::Arr(vec![opt_key(i.parent.as_ref()), s(&i.extra), Value::Arr(i.guards.clone()), notes_v(&i.notes)])
                    })
                    .collect();
                Value::Arr(vec![key_v(c), Value::Arr(es)])
            })
            .collect(),
    );
    let chains_v = Value::Arr(
        a.chains
            .iter()
            .map(|(k, cs)| {
                let cs = cs.iter().map(|c| Value::Arr(c.iter().map(link_v).collect())).collect();
                Value::Arr(vec![key_v(k), Value::Arr(cs)])
            })
            .collect(),
    );
    let regs = Value::Arr(
        a.registrations
            .iter()
            .map(|g| {
                let listing = g
                    .listing
                    .iter()
                    .map(|e| Value::Arr(vec![e.gid.clone().unwrap_or(Value::Null), b(e.bypassed)]))
                    .collect();
                obj(
                    &REGISTRATION_KEYS,
                    vec![
                        r.first(&g.handler),
                        r.first(&g.decorator),
                        g.slot.map(int).unwrap_or(Value::Null),
                        s(&g.obj),
                        s(&g.attr),
                        opt_key(g.chain_key.as_ref()),
                        Value::Arr(g.chain.iter().map(link_v).collect()),
                        s(&g.raw_path),
                        s(&g.full_path),
                        s(&g.method),
                        s(g.registration),
                        Value::Arr(g.prefix_source.iter().map(note_v).collect()),
                        Value::Arr(g.registration_condition.iter().map(cond_v).collect()),
                        Value::Arr(g.request_params.iter().map(|x| s(x)).collect()),
                        Value::Arr(listing),
                        int(g.route_index),
                        Value::Arr(g.guards_effective.clone()),
                        s(&g.id),
                        Value::Arr(vec![s(&g.sort_key.module), int(g.sort_key.line), s(&g.sort_key.method), s(&g.sort_key.full_path)]),
                    ],
                )
            })
            .collect(),
    );
    let refusals = |rs: &[Refusal]| Value::Arr(rs.iter().map(refusal_v).collect());
    let tb = &a.tables;
    let mut tables: Vec<(String, Value)> = Vec::new();
    for name in TABLE_KEYS {
        let val = match name {
            "is_factory" => r.table(&tb.is_factory, |_, _, x| b(*x)),
            "local_apps" => r.table(&tb.local_apps, |_, _, x| Value::Arr(x.iter().map(|n| s(n)).collect())),
            "call_bindings" => r.table(&tb.call_bindings, |_, _, x| Value::Arr(x.iter().map(binding_v).collect())),
            "call_bindings_every" => {
                r.table(&tb.call_bindings_every, |_, _, x| Value::Arr(x.iter().map(binding_v).collect()))
            }
            "r3124" => r.table(&tb.r3124, |r, p, x| match x {
                Some((l, c)) => Value::Arr(vec![s(l), r.at(p, *c)]),
                None => Value::Null,
            }),
            "param_defaults" => r.table(&tb.param_defaults, |r, p, x| {
                Value::Arr(x.iter().map(|(a, d)| Value::Arr(vec![s(a), r.at(p, *d)])).collect())
            }),
            "decorator_keys" => r.table(&tb.decorator_keys, |_, _, x| opt_key(x.as_ref())),
            "registration_decorator" => r.table(&tb.registration_decorator, |_, _, x| b(*x)),
            "call_through" => r.table(&tb.call_through, |_, _, x| b(*x)),
            "composer_loop" => r.table(&tb.composer_loop, |_, _, x| b(*x)),
            "is_registration" => r.table(&tb.is_registration, |_, _, x| b(*x)),
            "depends_guard" => r.table(&tb.depends_guard, |_, _, x| x.clone().unwrap_or(Value::Null)),
            "dependency_guards" => r.table(&tb.dependency_guards, |_, _, x| {
                Value::Arr(vec![Value::Arr(x.guards.clone()), refusals(&x.refusals)])
            }),
            // the site's ref is the current path's; the returned node's is the first path's (`ref()`)
            "direct_return_ctor" => r.table(&tb.direct_return_ctor, |r, _, x| match x {
                None => Value::Null,
                Some(d) => Value::Arr(vec![
                    d.ret.as_ref().map(|k| r.first(k)).unwrap_or(Value::Null),
                    d.why.as_deref().map(s).unwrap_or(Value::Null),
                ]),
            }),
            "r3124_factory" => r.table(&tb.r3124_factory, |_, _, x| b(*x)),
            "named_dependency_list" => r.table(&tb.named_dependency_list, |r, p, x| match x {
                Some(n) => r.at(p, *n),
                None => Value::Null,
            }),
            "copying_call" => r.table(&tb.copying_call, |_, _, x| b(*x)),
            "plain_dependency" => r.table(&tb.plain_dependency, |_, _, x| b(*x)),
            "is_bound_registration" => {
                r.table(&tb.is_bound_registration, |_, _, x| Value::Arr(vec![b(x.0), b(x.1)]))
            }
            "is_parameter_registration" => r.table(&tb.is_parameter_registration, |_, _, x| b(*x)),
            _ => panic!("TABLE_KEYS"),
        };
        tables.push((name.to_string(), val));
    }
    let depends_chain = Value::Arr(
        a.depends_chain.iter().map(|(g, c)| Value::Arr(vec![g.clone(), Value::Arr(c.clone())])).collect(),
    );
    let cm = Value::Arr(
        a.constructor_middlewares.iter().map(|(k, m, p)| Value::Arr(vec![key_v(k), r.at(p, m.node)])).collect(),
    );
    let mb = Value::Arr(
        a.middleware_bindings.iter().map(|(k, ids)| Value::Arr(vec![key_v(k), Value::Arr(ids.clone())])).collect(),
    );
    let basis = obj(
        &BASIS_KEYS,
        vec![Value::Arr(a.trees.iter().map(|p| s(p)).collect()), Value::Arr(a.gaps.iter().map(|p| s(p)).collect())],
    );
    let mut top: Vec<(String, Value)> = Vec::new();
    for k in ARTIFACT_KEYS {
        let val = match k {
            "python" => s(&a.python),
            "basis" => basis.clone(),
            "objects" => objects.clone(),
            "factory_keys" => factory_keys.clone(),
            "object_refusals" => refusals(&a.object_refusals),
            "edges" => edges.clone(),
            "includes" => includes_v.clone(),
            "chains" => chains_v.clone(),
            "registrations" => regs.clone(),
            "route_refusals" => refusals(&a.route_refusals),
            "depends_chain" => depends_chain.clone(),
            "unknown_registration_forms" => refusals(&a.unknown_registration_forms),
            "constructor_middlewares" => cm.clone(),
            "middleware_bindings" => mb.clone(),
            // a helper table, taken by its name: a key with neither an arm here nor a table aborts naming it
            _ => match tables.iter().position(|(name, _)| name == k) {
                Some(i) => tables.remove(i).1,
                None => panic!("the artifact key {k} has no table"),
            },
        };
        top.push((k.to_string(), val));
    }
    if let Some((name, _)) = tables.first() {
        panic!("the table {name} has no artifact key");
    }
    let mut out = json::ordered(&Value::Obj(top));
    out.push(b'\n');
    out
}
