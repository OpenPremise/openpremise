//! Bind a source invocation only at the application export selected by the declaration.
use super::{Ctx, Made, PyInput, STRING_BOUND, Value, json, module_dunder_issue, module_scope, pure_literal_id};
use crate::k2::{NodeId, Tree};
use std::collections::{BTreeMap, BTreeSet};

pub(in crate::flask) struct Startup {
    pub(in crate::flask::route) default_sites: Vec<crate::flask::AssumedSite>,
    pub(super) export: String,
    pub(in crate::flask) path: String,
    pub(in crate::flask) target: i64,
    pub(in crate::flask) witness: String,
}

// The syntax fact indices use preorder numbering, not arena IDs.
fn source_tree<'p>(p: &'p PyInput, path: &str) -> Option<&'p Tree> {
    let id = p.loaded.view.trees.get(&path.to_string())?;
    p.loaded.arenas.get(id)
}

fn direct_assignment(tree: &Tree, st: NodeId, name: &str) -> Option<(NodeId, NodeId)> {
    if tree.ty(st) != "Assign" {
        return None;
    }
    let targets = tree.list(st, "targets");
    let &[target] = targets.as_slice() else { return None };
    let value = tree.node(st, "value")?;
    (tree.ty(target) == "Name" && tree.str_of(target, "id") == Some(name) && tree.ty(value) == "Call").then_some((target, value))
}

fn pure_docstring(tree: &Tree, st: NodeId) -> bool {
    tree.ty(st) == "Expr"
        && tree
            .node(st, "value")
            .is_some_and(|v| tree.ty(v) == "Constant" && tree.str_of(v, "value").is_some())
}

/// Resolve a narrow deployment lookup at function-definition time. An arbitrary call
/// can perform registration or alter the application before its factory is invoked.
pub(super) fn deployment_default(cx: &Ctx, p: &PyInput, path: &str, node: i64, def: &Made) -> Option<crate::flask::AssumedSite> {
    let x = &cx.x;
    let tree = source_tree(p, path)?;
    let index = crate::pysyn::node_index::number(tree)?;
    let at = index.iter().find(|(_, n)| i64::from(**n) == node).map(|(&id, _)| NodeId(id))?;
    let (rid, source) = match tree.ty(at) {
        "Call" => {
            let (_, call) = cx.call_at(path, node)?;
            let args = tree.list(at, "args");
            if !cx.callee_outside(call) || cx.callee_resolved(call).as_deref() != Some("os.environ.get")
                || !tree.list(at, "keywords").is_empty() || !(1..=2).contains(&args.len())
                || !args.iter().all(|n| tree.ty(*n) == "Constant" && tree.str_of(*n, "value").is_some())
                || x.of("pysyn.module_name").iter().any(|(_, f)| x.s(f, "module") == Some("os"))
            {
                return None;
            }
            (cx.callee_of(call)?.0, call)
        }
        "Name" | "Attribute" => {
            let mut refs = x.of("syn.reference").iter().filter(|(_, r)| x.s(r, "path") == Some(path) && x.i(r, "node") == Some(node));
            let (rid, r) = refs.next()?;
            if refs.next().is_some() { return None; }
            let qualified = cx.resolved(rid, r)?;
            let (module, class) = qualified.rsplit_once('.')?;
            let (class_path, scope) = module_scope(cx, module)?;
            if class_path == path || cx.binding_count(&scope, class) != Some(1) { return None; }
            let classes = source_tree(p, &class_path)?;
            if !classes.list(NodeId(0), "body").iter().any(|&st| passive_config_class(classes, st) && classes.str_of(st, "name") == Some(class)) {
                return None;
            }
            (rid.as_str(), *r)
        }
        _ => return None,
    };
    let binding = x.by_id(x.s(cx.site(rid)?, "site")?)?;
    if x.s(binding, "scope") != x.s(def, "bound_in") || cx.binding_count(x.s(binding, "scope")?, x.s(binding, "name")?) != Some(1)
        || x.i(binding, "node")? >= x.i(def, "node")?
    {
        return None;
    }
    Some(crate::flask::AssumedSite { shape: crate::flask::SHAPE_FACTORY_DEFAULT, path: path.to_owned(), line: x.i(source, "line")? })
}

fn passive_config_class(tree: &Tree, st: NodeId) -> bool {
    tree.ty(st) == "ClassDef" && ["decorator_list", "bases", "keywords", "type_params"].iter().all(|field| tree.list(st, field).is_empty())
        && tree.list(st, "body").iter().all(|&line| {
            if tree.ty(line) == "Pass" || pure_docstring(tree, line) { return true; }
            let targets = tree.list(line, "targets");
            tree.ty(line) == "Assign"
                && matches!(targets.as_slice(), [name] if tree.ty(*name) == "Name" && tree.str_of(*name, "id").is_some_and(super::is_upper_config_name))
                && tree.node(line, "value").is_some_and(|v| tree.ty(v) == "Constant")
        })
}

// Leave an untraced effect, an intervening raise, a conditional import, or a rebound export open.
// Only imports of an input module or Flask itself are read in the startup module.
fn startup_import(cx: &Ctx, path: &str, node: i64) -> bool {
    let x = &cx.x;
    let Some((_, st)) = cx.statement_at(path, node) else { return false };
    let Some(place) = cx.place(st) else { return false };
    let imports: Vec<_> = x.of("syn.import").iter().filter(|(_, i)| cx.inside(i, &place)).collect();
    !imports.is_empty()
        && imports.iter().all(|(_, i)| {
            x.s(i, "form") != Some("star")
                && (!super::imported_repo_modules(cx, i).is_empty()
                    || (x.i(i, "level") == Some(0) && (x.s(i, "module") == Some("flask")
                        || (x.s(i, "module") == Some("os") && x.s(i, "imported").is_none()))))
        })
}

// An imported module executes before the selected factory returns. Check the module bodies
// reachable through these imports (including parent packages), visiting each input module once.
fn dependency_closure(cx: &Ctx, p: &PyInput, entry: &str, factory: &str) -> Option<()> {
    let x = &cx.x;
    let mut work = vec![entry.to_string(), factory.to_string()];
    let mut seen = BTreeSet::new();
    let mut imports = BTreeMap::<String, BTreeSet<String>>::new();
    while let Some(module) = work.pop() {
        if !seen.insert(module.clone()) {
            continue;
        }
        if let Some((parent, _)) = module.rsplit_once('.')
            && module_scope(cx, parent).is_some()
        {
            work.push(parent.to_string());
        }
        let (path, scope) = module_scope(cx, &module)?;
        let tree = source_tree(p, &path)?;
        let index = crate::pysyn::node_index::number(tree)?;
        if module_dunder_issue(cx, &path, &scope).is_some() {
            return None;
        }
        for (_, imp) in x.of("syn.import").iter().filter(|(_, i)| x.s(i, "path") == Some(path.as_str())) {
            if x.s(imp, "form") == Some("star") {
                return None;
            }
            let targets = super::imported_repo_modules(cx, imp);
            if targets.is_empty() {
                let item = x.s(imp, "imported");
                let known = match x.s(imp, "module") {
                    Some("flask") => matches!(
                        item,
                        None | Some("Flask" | "Blueprint" | "abort" | "session" | "request" | "redirect" | "url_for")
                    ),
                    Some("os") => item.is_none(),
                    Some("functools") => matches!(item, None | Some("wraps")),
                    _ => false,
                };
                if !known || x.i(imp, "level") != Some(0) {
                    return None;
                }
            } else {
                if let Some(item) = x.s(imp, "imported") {
                    let base = targets.first()?;
                    let (_, imported_scope) = module_scope(cx, base)?;
                    if cx.binding_count(&imported_scope, item) != Some(1) && !targets.iter().any(|q| q == &format!("{base}.{item}")) {
                        return None;
                    }
                }
                imports.entry(module.clone()).or_default().extend(targets.iter().cloned());
                work.extend(targets);
            }
        }
        if module == entry || module == factory {
            continue;
        } // resolve/returns_constructed check these two bodies.
        let mut blueprints = BTreeSet::new();
        let mut wrappers = BTreeSet::new();
        // These records model an imported Blueprint module only after successful
        // initialization. Its callable bindings cannot come from later imports.
        let mut initialized_imports = true;
        let mut endpoints = BTreeSet::new();
        for st in tree.list(NodeId(0), "body") {
            if tree.is(st, &["Import", "ImportFrom"]) {
                if !initialized_imports { return None; }
                continue;
            }
            if pure_docstring(tree, st) { continue; }
            initialized_imports = false;
            if passive_config_class(tree, st) { continue; }
            let at = |n: NodeId| index.get(&n.0).copied().map(i64::from);
            if tree.ty(st) == "Assign" {
                let tgts = tree.list(st, "targets");
                let &[lhs] = tgts.as_slice() else { return None };
                let name = tree.str_of(lhs, "id")?;
                let (_, rhs) = direct_assignment(tree, st, name)?;
                let (bid, b) = x
                    .of("syn.binding")
                    .iter()
                    .find(|(_, b)| x.s(b, "path") == Some(path.as_str()) && x.i(b, "node") == at(lhs))?;
                let blueprint = super::inspect_blueprint_binding(cx, bid, b, &module, None, &BTreeSet::new())?;
                if blueprint.ctor_gap.is_some()
                    || cx.call_at(&path, at(rhs)?)?.0 != blueprint.ctor_cid
                    || cx.binding_count(&scope, name) != Some(1)
                {
                    return None;
                }
                blueprints.insert(name.to_string());
                continue;
            }
            if tree.ty(st) != "FunctionDef" {
                return None;
            }
            let args = tree.node(st, "args")?;
            if !tree.list(args, "defaults").is_empty() || !tree.list(args, "kw_defaults").is_empty() {
                return None;
            }
            let decorators = tree.list(st, "decorator_list");
            // Two distinct functions with the same name cannot both be dispatched
            // under one default endpoint. Each credited guard preserves that name.
            if !decorators.is_empty() && !endpoints.insert(tree.str_of(st, "name")?.to_string()) {
                return None;
            }
            let guard_factory = decorators.is_empty() && wrapper_construction(cx, tree, &path, &index, st).is_some();
            for dec in decorators {
                if tree.ty(dec) == "Name" && tree.str_of(dec, "id").is_some_and(|n| wrappers.contains(n)) {
                    continue;
                }
                let callee = tree.node(dec, "func")?;
                let owner = tree.node(callee, "value")?;
                let args = tree.list(dec, "args");
                if tree.ty(dec) != "Call"
                    || tree.ty(callee) != "Attribute"
                    || tree.str_of(callee, "attr") != Some("route")
                    || tree.ty(owner) != "Name"
                    || !blueprints.contains(tree.str_of(owner, "id")?)
                    || args.len() != 1
                    || tree.ty(args[0]) != "Constant"
                    || !tree.str_of(args[0], "value").is_some_and(plain_route)
                    || !tree.list(dec, "keywords").is_empty()
                {
                    return None;
                }
            }
            let preserves_name = tree.list(st, "body").first()
                .is_some_and(|&wrapper| tree.list(wrapper, "decorator_list").len() == 1);
            if guard_factory && preserves_name && cx.binding_count(&scope, tree.str_of(st, "name")?) == Some(1) {
                wrappers.insert(tree.str_of(st, "name")?.to_string());
            }
        }
    }
    // Cyclic imports can observe a partially initialized module. Leave those imports open.
    while !imports.is_empty() {
        let unfinished: BTreeSet<_> = imports.keys().cloned().collect();
        imports.retain(|_, targets| targets.iter().any(|target| unfinished.contains(target)));
        if imports.len() == unfinished.len() {
            return None;
        }
    }
    Some(())
}

// Reading an imported guard as a decorator executes its constructor immediately. Its body must
// only define a nested function (optionally using the standard wraps(view)) and return that function.
pub(in crate::flask::route) fn wrapper_construction(cx: &Ctx, tree: &Tree, path: &str, index: &BTreeMap<u32, u32>, st: NodeId) -> Option<()> {
    let body = tree.list(st, "body");
    let &[nested, ret] = body.as_slice() else { return None };
    if tree.ty(nested) != "FunctionDef" || tree.ty(ret) != "Return" {
        return None;
    }
    let value = tree.node(ret, "value")?;
    if tree.ty(value) != "Name" || tree.str_of(value, "id") != tree.str_of(nested, "name") {
        return None;
    }
    let args = tree.node(nested, "args")?;
    if !tree.list(args, "defaults").is_empty() || !tree.list(args, "kw_defaults").is_empty() {
        return None;
    }
    let parameters = tree.node(st, "args")?;
    if !tree.list(parameters, "posonlyargs").is_empty()
        || !tree.list(parameters, "kwonlyargs").is_empty()
        || tree.node(parameters, "vararg").is_some()
        || tree.node(parameters, "kwarg").is_some()
    {
        return None;
    }
    let params = tree.list(parameters, "args");
    let &[view] = params.as_slice() else { return None };
    let decs = tree.list(nested, "decorator_list");
    for dec in decs {
        let (_, call) = cx.call_at(path, i64::from(*index.get(&dec.0)?))?;
        if !cx.callee_outside(call) || cx.callee_resolved(call).as_deref() != Some("functools.wraps") {
            return None;
        }
        let args = tree.list(dec, "args");
        let &[a] = args.as_slice() else { return None };
        if tree.ty(a) != "Name" || tree.str_of(a, "id") != tree.str_of(view, "arg") || !tree.list(dec, "keywords").is_empty() {
            return None;
        }
    }
    Some(())
}

// The AST and the binding-site fact must agree on the immediate callee; no function attribute,
// package re-export chain, or multiply bound name can stand in for the selected definition.
fn selected_callee(cx: &Ctx, call: &Made, module: &str, name: &str, def: &Made, caller_scope: &str) -> Option<String> {
    let x = &cx.x;
    let (rid, r) = cx.callee_of(call)?;
    let site = cx.site(rid)?;
    let binding = x.by_id(x.s(site, "site")?)?;
    let local = x.s(binding, "name")?;
    if x.s(binding, "scope") != Some(caller_scope) || cx.binding_count(caller_scope, local) != Some(1) {
        return None;
    }
    let local_node = x.i(binding, "node")?;
    let local_path = x.s(binding, "path")?;
    let binding_line = x.i(binding, "line")?;
    if binding_line >= x.i(call, "line")? {
        return None;
    }
    let same_def = x.s(binding, "construct") == Some("function_def")
        && x.s(r, "form") == Some("name")
        && x.s(def, "path") == Some(local_path)
        && x.i(def, "node") == Some(local_node);
    if !same_def {
        let qualified = format!("{module}.{name}");
        if cx.resolved(rid, r).as_deref() != Some(qualified.as_str()) {
            return None;
        }
        let (_, import) = x
            .of("syn.import")
            .iter()
            .find(|(_, i)| x.s(i, "path") == Some(local_path) && x.i(i, "node") == Some(local_node))?;
        let plain_import = x.i(r, "parts") == Some(1)
            && x.s(r, "form") == Some("name")
            && x.s(site, "target") == Some("attribute_or_submodule")
            && x.s(import, "imported") == Some(name);
        let module_attribute = x.i(r, "parts") == Some(2)
            && x.s(r, "form") == Some("attribute_chain")
            && x.s(site, "target") == Some("module_in_input")
            && x.s(r, "last") == Some(name);
        if !(plain_import || module_attribute) || !super::imported_repo_modules(cx, import).iter().any(|m| m == module) {
            return None;
        }
    }
    Some(rid.to_string())
}

// Each explicit literal is tied to a parameter by its position or keyword. The remaining slots
// must have a previously verified literal default. Store the actual fact IDs used in the proof.
fn bound_arguments(cx: &Ctx, cid: &str, call: &Made, params: &[&Made]) -> Option<Vec<Value>> {
    let x = &cx.x;
    let mut bound = BTreeMap::new();
    let npos = usize::try_from(x.i(call, "positional")?).ok()?;
    let nkey = usize::try_from(x.i(call, "keywords")?).ok()?;
    if x.b(call, "has_star") != Some(false) || x.b(call, "has_double_star") != Some(false) {
        return None;
    }
    for (aid, a) in x.of("syn.call_argument").iter().filter(|(_, a)| x.s(a, "call") == Some(cid)) {
        if x.b(a, "is_star") != Some(false) || x.b(a, "is_double_star") != Some(false) {
            return None;
        }
        let literal = x.s(a, "literal")?;
        if !pure_literal_id(cx, literal, true) {
            return None;
        }
        let slot = match (x.i(a, "position"), x.s(a, "keyword")) {
            (Some(pos), None) => {
                let idx = usize::try_from(pos).ok()?;
                if idx >= npos
                    || !matches!(
                        x.s(*params.get(idx)?, "parameter_kind"),
                        Some("positional_only" | "positional_or_keyword")
                    )
                {
                    return None;
                }
                idx
            }
            (None, Some(key)) => params.iter().position(|p| {
                x.s(p, "name") == Some(key) && matches!(x.s(p, "parameter_kind"), Some("keyword_only" | "positional_or_keyword"))
            })?,
            _ => return None,
        };
        if bound.insert(slot, aid.as_str()).is_some() {
            return None;
        }
    }
    if bound.len() != npos.checked_add(nkey)? {
        return None;
    }
    let mut values = Vec::new();
    for (idx, &prm) in params.iter().enumerate() {
        if usize::try_from(x.i(prm, "index")?).ok()? != idx {
            return None;
        }
        let source = match bound.get(&idx) {
            Some(&arg) => arg,
            None if x.b(prm, "has_default") == Some(true) => x.s(prm, "default")?,
            _ => return None,
        };
        values.push(Value::Arr(vec![Value::Str(x.s(prm, "name")?.into()), Value::Str(source.into())]));
    }
    Some(values)
}

pub(super) fn resolve(
    cx: &Ctx,
    p: &PyInput,
    start_module: &str,
    export_name: &str,
    module: &str,
    name: &str,
    def_id: &str,
    def: &Made,
    params: &[&Made],
    declared: Option<&Value>,
) -> Option<Startup> {
    let x = &cx.x;
    let (path, scope) = module_scope(cx, start_module)?;
    if cx.binding_count(&scope, export_name) != Some(1) || module_dunder_issue(cx, &path, &scope).is_some() {
        return None;
    }
    let (bid, b) = x.of("syn.binding").iter().find(|(_, b)| {
        x.s(b, "scope") == Some(scope.as_str()) && x.s(b, "name") == Some(export_name) && x.s(b, "construct") == Some("assign")
    })?;
    let stmt = x.by_id(x.s(b, "statement")?)?;
    if !cx.top_level(stmt) {
        return None;
    }
    let tree = source_tree(p, &path)?;
    let index = crate::pysyn::node_index::number(tree)?;
    let at = |n: NodeId| index.get(&n.0).copied().map(i64::from);
    let mut result = None;
    for st in tree.list(NodeId(0), "body") {
        let n = at(st)?;
        if n == x.i(stmt, "node")? {
            let (lhs, rhs) = direct_assignment(tree, st, export_name)?;
            if at(lhs) != x.i(b, "node") {
                return None;
            }
            result = Some(cx.call_at(&path, at(rhs)?)?);
        } else if tree.is(st, &["Import", "ImportFrom"]) {
            if !startup_import(cx, &path, n) {
                return None;
            }
        } else if !(pure_docstring(tree, st) || (x.s(def, "path") == Some(path.as_str()) && x.i(def, "node") == Some(n))) {
            return None;
        }
    }
    let (cid, call) = result?;
    let callee = selected_callee(cx, call, module, name, def, &scope)?;
    // The lexical binding site may be after the invocation. Globals read by the
    // selected factory in this module must already be initialized at its call.
    if x.s(def, "path") == Some(path.as_str()) {
        let body = cx.place(def)?;
        let at_call = x.i(stmt, "node")?;
        for (rid, reference) in x.of("syn.reference") {
            if x.s(reference, "context") != Some("load") || !cx.inside(reference, &body) {
                continue;
            }
            if let Some(binding) = cx.site(rid).and_then(|s| x.s(s, "site")).and_then(|id| x.by_id(id))
                && x.s(binding, "scope") == Some(scope.as_str())
                && !x.i(binding, "node").is_some_and(|node| node < at_call)
            {
                return None;
            }
        }
    }
    let bindings = bound_arguments(cx, cid, call, params)?;
    if let Some(declared) = declared {
        let Value::Arr(values) = declared else { return None };
        if values.len() != usize::try_from(x.i(call, "positional")?).ok()? || x.i(call, "keywords") != Some(0) {
            return None;
        }
        for arg in cx.args(cid) {
            let idx = usize::try_from(x.i(arg, "position")?).ok()?;
            let lit = x.by_id(x.s(arg, "literal")?)?;
            let expected = values.get(idx)?;
            let same = match (x.s(lit, "literal_type")?, expected) {
                ("str", Value::Str(s)) => x.s(lit, "value_str") == Some(s.as_str()),
                ("bool", Value::Bool(b)) => x.b(lit, "value_bool") == Some(*b),
                ("int", Value::Int(i)) => matches!(x.v(lit, "value_int"), Value::Int(actual) if actual == i),
                ("none", Value::Null) => true,
                _ => false,
            };
            if !same {
                return None;
            }
        }
    }
    dependency_closure(cx, p, start_module, module)?;
    // An untracked reference to the exported app could register more routes after construction.
    let qualified = format!("{start_module}.{export_name}");
    if x.of("syn.reference").iter().any(|(rid, r)| {
        let own_store = x.s(r, "path") == Some(path.as_str()) && x.i(r, "node") == x.i(b, "node") && x.s(r, "context") == Some("store");
        !own_store
            && (cx.site(rid).and_then(|s| x.s(s, "site")) == Some(bid.as_str())
                || cx
                    .resolved(rid, r)
                    .is_some_and(|q| q == qualified || q.strip_prefix(&qualified).is_some_and(|suffix| suffix.starts_with('.'))))
    }) || x.of("syn.import").iter().any(|(_, i)| {
        (x.s(i, "imported") == Some(export_name) || x.s(i, "form") == Some("star"))
            && super::imported_repo_modules(cx, i).iter().any(|m| m == start_module)
    }) {
        return None;
    }
    let witness = Value::Obj(vec![
        ("export".into(), Value::Str(bid.clone())),
        ("call".into(), Value::Str(cid.into())),
        ("callee".into(), Value::Str(callee)),
        ("definition".into(), Value::Str(def_id.into())),
        ("arguments".into(), Value::Arr(bindings)),
    ]);
    let witness = String::from_utf8(json::ordered(&witness)).ok()?;
    let target = x.i(b, "node")?;
    (witness.len() <= STRING_BOUND).then_some(Startup {
        default_sites: Vec::new(),
        export: bid.clone(),
        path,
        target,
        witness,
    })
}

// Route-inert expressions may still prevent startup from returning (for example, 1 / 0).
// Only operations whose evaluation reaches the next statement can witness a source-produced app.
fn plain_route(path: &str) -> bool {
    path.starts_with('/') && path.bytes().all(|c| c.is_ascii_alphanumeric() || b"/-._~".contains(&c))
}

fn startup_statement(cx: &Ctx, tree: &Tree, path: &str, index: &BTreeMap<u32, u32>, st: NodeId, app: &str, params: &BTreeSet<&str>) -> Option<()> {
    let bound_value =
        |n| tree.ty(n) == "Constant" || (tree.ty(n) == "Name" && tree.str_of(n, "id").is_some_and(|name| params.contains(name)));
    let on_app = |n, field| {
        tree.ty(n) == "Attribute"
            && tree.str_of(n, "attr") == Some(field)
            && tree
                .node(n, "value")
                .is_some_and(|a| tree.ty(a) == "Name" && tree.str_of(a, "id") == Some(app))
    };
    match tree.ty(st) {
        "Assign" => {
            let targets = tree.list(st, "targets");
            let &[target] = targets.as_slice() else { return None };
            (tree.ty(target) == "Subscript"
                && on_app(tree.node(target, "value")?, "config")
                && tree.str_of(tree.node(target, "slice")?, "value").is_some()
                && bound_value(tree.node(st, "value")?))
            .then_some(())
        }
        "Expr" if pure_docstring(tree, st) => Some(()),
        "Expr" => {
            let call = tree.node(st, "value")?;
            let args = tree.list(call, "args");
            let &[arg] = args.as_slice() else { return None };
            if tree.ty(arg) == "Name" && tree.str_of(arg, "id") == Some(app)
                && cx.call_at(path, i64::from(*index.get(&call.0)?)).is_some_and(|(cid, c)| super::passive_init(cx, cid, c))
            { return Some(()); }
            if tree.ty(call) != "Call" || !on_app(tree.node(call, "func")?, "register_blueprint") || tree.ty(arg) != "Name" {
                return None;
            }
            tree.list(call, "keywords")
                .iter()
                .all(|&k| {
                    tree.str_of(k, "arg") == Some("url_prefix")
                        && tree.node(k, "value").and_then(|n| tree.str_of(n, "value")).is_some_and(plain_route)
                })
                .then_some(())
        }
        "If" => {
            let test = tree.node(st, "test")?;
            let ops = tree.list(test, "ops");
            let rhs = tree.list(test, "comparators");
            if !(bound_value(test)
                || (tree.ty(test) == "Compare"
                    && ops.len() == 1
                    && tree.is(ops[0], &["Eq", "NotEq"])
                    && bound_value(tree.node(test, "left")?)
                    && rhs.len() == 1
                    && bound_value(rhs[0])))
            {
                return None;
            }
            for child in tree.list(st, "body").into_iter().chain(tree.list(st, "orelse")) {
                startup_statement(cx, tree, path, index, child, app, params)?;
            }
            Some(())
        }
        "Pass" => Some(()),
        _ => None,
    }
}

// Tie the bare returned local to the direct constructor call, excluding conditional RHSs,
// unpacking and chained assignments which could otherwise share its statement.
pub(super) fn returns_constructed(
    p: &PyInput,
    cx: &Ctx,
    startup: &Startup,
    def: &Made,
    binding: &Made,
    cid: &str,
    name: &str,
) -> Option<()> {
    let x = &cx.x;
    let path = x.s(def, "path")?;
    let tree = source_tree(p, path)?;
    let index = crate::pysyn::node_index::number(tree)?;
    let d = tree
        .list(NodeId(0), "body")
        .into_iter()
        .find(|d| index.get(&d.0).map(|v| i64::from(*v)) == x.i(def, "node"))?;
    if tree.list(NodeId(0), "body").iter().any(|&st| {
        st != d
            && !(tree
                .list(st, "targets")
                .first()
                .is_some_and(|lhs| path == startup.path && index.get(&lhs.0).map(|n| i64::from(*n)) == Some(startup.target))
                || pure_docstring(tree, st)
                || (tree.is(st, &["Import", "ImportFrom"])
                    && index.get(&st.0).is_some_and(|n| startup_import(cx, path, i64::from(*n)))))
    }) {
        return None;
    }
    let body = tree.list(d, "body");
    let ret = *body.last()?;
    let value = tree.node(ret, "value")?;
    if tree.ty(ret) != "Return" || tree.ty(value) != "Name" || tree.str_of(value, "id") != Some(name) {
        return None;
    }
    let stmt = x.by_id(x.s(binding, "statement")?)?;
    let ctor_at = body
        .iter()
        .position(|n| index.get(&n.0).map(|v| i64::from(*v)) == x.i(stmt, "node"))?;
    let (_, rhs) = direct_assignment(tree, body[ctor_at], name)?;
    let args = tree.list(rhs, "args");
    let &[import_name] = args.as_slice() else { return None };
    if x.i(x.by_id(cid)?, "node") != Some(i64::from(*index.get(&rhs.0)?))
        || tree.ty(import_name) != "Name"
        || tree.str_of(import_name, "id") != Some("__name__")
        || !tree.list(rhs, "keywords").iter().all(|&k| {
            tree.str_of(k, "arg") == Some("static_folder")
                && tree
                    .node(k, "value")
                    .is_some_and(|n| tree.ty(n) == "Constant" && matches!(tree.scalar(n, "value"), Some(Value::Null) | None))
        })
        || !body[..ctor_at].iter().all(|&st| pure_docstring(tree, st) || tree.ty(st) == "Pass")
    {
        return None;
    }
    let args = tree.node(d, "args")?;
    let params: BTreeSet<_> = ["posonlyargs", "args", "kwonlyargs"]
        .iter()
        .flat_map(|kind| tree.list(args, kind))
        .filter_map(|prm| tree.str_of(prm, "arg"))
        .collect();
    for &st in &body[ctor_at + 1..body.len() - 1] {
        startup_statement(cx, tree, path, &index, st, name, &params)?;
    }
    Some(())
}
