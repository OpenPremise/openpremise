//! Which observed settings default can select the application at startup.
//! Match the module entry or the synchronous main called by the script guard.
//! A conditional or uncalled setter cannot select the settings of a served view.

use super::Facts;
use crate::k2::{NodeId, Tree};
use crate::trunk::step::{Made, PyInput, Stop};

/// All usable launch sites for a single, consistent observed module. An
/// unrelated script that names the same default cannot justify another site.
pub(super) fn active(facts: &Facts, input: &PyInput) -> Result<Vec<usize>, Stop> {
    if !facts.of(super::decl_settings_module::KIND).is_empty() {
        return Ok(Vec::new());
    }
    let mut module = None;
    let mut rows = Vec::new();
    for (ordinal, &row) in facts.of(super::launcher_default::KIND).iter().enumerate() {
        let Some(value) = facts.s(row, "value_str")? else {
            return Ok(Vec::new());
        };
        if module.replace(value).is_some_and(|other| other != value) {
            return Ok(Vec::new());
        }
        if facts.s(row, "path")?.is_some_and(|p| !p.contains('/'))
            && super::kind_decl(facts.kinds, super::ASSUMED_SHAPE_KIND).is_none()
        {
            continue;
        }
        if selects(facts, input, row)? {
            rows.push(ordinal);
        }
    }
    Ok(rows)
}

fn selects<'a>(facts: &Facts<'a>, input: &PyInput, row: &'a Made) -> Result<bool, Stop> {
    let Some(path) = facts.s(row, "path")? else {
        return Ok(false);
    };
    let Some(tree) = input
        .loaded
        .view
        .trees
        .get(&path.to_owned())
        .and_then(|id| input.loaded.arenas.get(id))
    else {
        return Ok(false);
    };
    let [Some(l), Some(c), Some(el), Some(ec)] = super::span(facts, row)? else {
        return Ok(false);
    };
    let launcher = facts.s(row, "launcher")?;
    if !matches_script(tree, [l, c, el, ec], launcher) {
        return Ok(false);
    }
    let entry_module = match launcher {
        Some("manage") => "django.core.management",
        Some("wsgi") => "django.core.wsgi",
        Some("asgi") => "django.core.asgi",
        _ => return Ok(false),
    };
    if super::library_shadowed(facts, input, entry_module)? {
        return Ok(false);
    }
    if launcher != Some("manage") && path.contains('/') {
        let mut names = Vec::new();
        for module in facts.of("pysyn.module_name") {
            if facts.s(module, "path")? == Some(path) {
                if let Some(name) = facts.s(module, "module")? {
                    names.push(name);
                }
            }
        }
        let [module] = names.as_slice() else { return Ok(false) };
        return parents_read(facts, input, module, path);
    }
    Ok(true)
}

/// Importing a package module executes each regular package initializer
/// before the module. A missing input for a listed initializer or an active
/// initializer makes a guessed deployment path insufficient.
pub(super) fn parents_read(facts: &Facts, input: &PyInput, module: &str, path: &str) -> Result<bool, Stop> {
    let origin = path.strip_suffix("/__init__.py").unwrap_or(path);
    let mut parent = module.rsplit_once('.').map(|(name, _)| name);
    let mut directory = origin.rsplit_once('/').map(|(name, _)| name);
    while let Some(package) = parent {
        let Some(dir) = directory else { return Ok(false) };
        let init = format!("{dir}/__init__.py");
        if let Some(row) = super::outcome(facts, &init)? {
            if facts.s(row, "outcome")? != Some(super::ACCEPTED) {
                return Ok(false);
            }
            let Some(tree) = input
                .loaded
                .view
                .trees
                .get(&init)
                .and_then(|id| input.loaded.arenas.get(id))
            else {
                return Ok(false);
            };
            if !initializer_read(tree) {
                return Ok(false);
            }
        } else if input.loaded.repo_paths.iter().any(|p| p == &init) {
            return Ok(false);
        }
        parent = package.rsplit_once('.').map(|(name, _)| name);
        directory = dir.rsplit_once('/').map(|(name, _)| name);
    }
    Ok(true)
}

fn initializer_read(t: &Tree) -> bool {
    let mut integers = std::collections::BTreeSet::new();
    for st in t.list(NodeId(0), "body") {
        if inert(t, st) {
            continue;
        }
        let targets = t.list(st, "targets");
        let [target] = targets.as_slice() else { return false };
        let (Some(id), Some(value)) = (t.str_of(*target, "id"), t.node(st, "value")) else {
            return false;
        };
        if t.ty(st) != "Assign"
            || t.ty(*target) != "Name"
            || id == "str"
            || id.starts_with("__") && !matches!(id, "__version__" | "__author__" | "__all__")
        {
            return false;
        }
        let sequence = matches!(t.ty(value), "Tuple" | "List");
        let elts = t.list(value, "elts");
        if t.ty(value) != "Constant"
            && !(sequence && elts.iter().all(|&n| t.ty(n) == "Constant"))
            && !version_string(t, value, &integers)
        {
            return false;
        }
        integers.remove(id);
        if sequence
            && elts.len() <= 64
            && elts.iter().all(
                |&n| matches!(t.scalar(n, "value"), Some(crate::json::Value::Int(i)) if i.parse::<i64>().is_ok()),
            )
        {
            integers.insert(id);
        }
    }
    true
}

/// A literal separator joining the built-in decimal strings of a previously
/// bound finite integer sequence has no application-defined calls.
fn version_string(t: &Tree, value: NodeId, integers: &std::collections::BTreeSet<&str>) -> bool {
    let Some(join) = t.node(value, "func") else {
        return false;
    };
    let args = t.list(value, "args");
    let [generator] = args.as_slice() else { return false };
    let iterations = t.list(*generator, "generators");
    let [iteration] = iterations.as_slice() else {
        return false;
    };
    let (Some(target), Some(source), Some(render)) = (
        t.node(*iteration, "target"),
        t.node(*iteration, "iter"),
        t.node(*generator, "elt"),
    ) else {
        return false;
    };
    let Some(local) = t.str_of(target, "id") else {
        return false;
    };
    t.ty(value) == "Call"
        && t.list(value, "keywords").is_empty()
        && t.ty(join) == "Attribute"
        && t.str_of(join, "attr") == Some("join")
        && t.node(join, "value")
            .is_some_and(|s| t.ty(s) == "Constant" && t.str_of(s, "value").is_some_and(|sep| sep.len() <= 24))
        && t.ty(*generator) == "GeneratorExp"
        && t.ty(target) == "Name"
        && local != "str"
        && t.ty(source) == "Name"
        && t.str_of(source, "id").is_some_and(|id| integers.contains(id))
        && matches!(t.scalar(*iteration, "is_async"), Some(crate::json::Value::Int(n)) if n == "0")
        && t.list(*iteration, "ifs").is_empty()
        && executable(t, render, "str")
        && matches!(t.list(render, "args").as_slice(), [n] if name(t, *n, local))
}

fn name(t: &Tree, node: NodeId, expected: &str) -> bool {
    t.ty(node) == "Name" && t.str_of(node, "id") == Some(expected)
}

fn imported(t: &Tree, st: NodeId, module: &str, item: &str) -> bool {
    let names = t.list(st, "names");
    let [alias] = names.as_slice() else { return false };
    t.ty(st) == "ImportFrom"
        && t.str_of(st, "module") == Some(module)
        && matches!(t.scalar(st, "level"), Some(crate::json::Value::Int(n)) if n == "0")
        && t.str_of(*alias, "name") == Some(item)
        && t.str_of(*alias, "asname").is_none()
}

fn executable(t: &Tree, st: NodeId, item: &str) -> bool {
    t.ty(st) == "Call" && t.node(st, "func").is_some_and(|f| name(t, f, item)) && t.list(st, "keywords").is_empty()
}

fn management_import(t: &Tree, st: NodeId) -> bool {
    let standard = |st| imported(t, st, "django.core.management", "execute_from_command_line");
    if standard(st) {
        return true;
    }
    let body = t.list(st, "body");
    let handlers = t.list(st, "handlers");
    let ([load], [handler]) = (body.as_slice(), handlers.as_slice()) else {
        return false;
    };
    // In the generated ImportError arm every path raises. On that arm
    // there is no management dispatch.
    t.ty(st) == "Try"
        && standard(*load)
        && t.list(st, "orelse").is_empty()
        && t.list(st, "finalbody").is_empty()
        && t.node(*handler, "type").is_some_and(|n| name(t, n, "ImportError"))
        && matches!(t.list(*handler, "body").as_slice(), [r] if t.ty(*r) == "Raise")
}

fn script_guard(t: &Tree, st: NodeId) -> bool {
    let Some(test) = t.node(st, "test") else { return false };
    t.ty(st) == "If"
        && t.ty(test) == "Compare"
        && t.list(st, "orelse").is_empty()
        && t.node(test, "left").is_some_and(|n| name(t, n, "__name__"))
        && matches!(t.list(test, "ops").as_slice(), [op] if t.ty(*op) == "Eq")
        && matches!(t.list(test, "comparators").as_slice(), [v] if t.ty(*v) == "Constant"
            && t.str_of(*v, "value") == Some("__main__"))
}

fn imports(t: &Tree, st: NodeId) -> bool {
    t.ty(st) == "Import"
        && t.list(st, "names")
            .iter()
            .all(|&a| matches!(t.str_of(a, "name"), Some("os" | "sys")) && t.str_of(a, "asname").is_none())
}

fn inert(t: &Tree, st: NodeId) -> bool {
    t.ty(st) == "Pass"
        || t.ty(st) == "Expr"
            && t.node(st, "value")
                .is_some_and(|v| t.ty(v) == "Constant" && t.str_of(v, "value").is_some())
}

fn matches_script(t: &Tree, pos: [i64; 4], launcher: Option<&str>) -> bool {
    let mut body = t.list(NodeId(0), "body");
    body.retain(|&st| !inert(t, st));
    let mut os_bound = false;
    let mut sys_bound = false;
    let prefix = body.iter().take_while(|&&st| imports(t, st)).count();
    for st in body.drain(..prefix) {
        for a in t.list(st, "names") {
            os_bound |= t.str_of(a, "name") == Some("os");
            sys_bound |= t.str_of(a, "name") == Some("sys");
        }
    }
    if !os_bound {
        return false;
    }
    // manage.py conventionally calls a zero-argument main under __main__.
    if launcher == Some("manage")
        && let [def, guard] = body.as_slice()
        && t.ty(*def) == "FunctionDef"
        && t.str_of(*def, "name") == Some("main")
    {
        let Some(args) = t.node(*def, "args") else { return false };
        if !t.list(*def, "decorator_list").is_empty()
            || !t.list(*def, "type_params").is_empty()
            || t.node(*def, "returns").is_some()
            || ["posonlyargs", "args", "kwonlyargs", "defaults", "kw_defaults"]
                .iter()
                .any(|f| !t.list(args, f).is_empty())
            || t.node(args, "vararg").is_some()
            || t.node(args, "kwarg").is_some()
            || !script_guard(t, *guard)
            || !matches!(t.list(*guard, "body").as_slice(), [s] if t.ty(*s) == "Expr"
                && t.node(*s, "value").is_some_and(|call| executable(t, call, "main") && t.list(call,"args").is_empty()))
        {
            return false;
        }
        body = t.list(*def, "body");
        body.retain(|&st| !inert(t, st));
    } else if launcher == Some("manage")
        && let [guard] = body.as_slice()
        && script_guard(t, *guard)
    {
        body = t.list(*guard, "body");
        body.retain(|&st| !inert(t, st));
    }
    let (module, factory) = match launcher {
        Some("wsgi") => ("django.core.wsgi", "get_wsgi_application"),
        Some("asgi") => ("django.core.asgi", "get_asgi_application"),
        Some("manage") => ("django.core.management", "execute_from_command_line"),
        _ => return false,
    };
    let mut selected = false;
    let mut bound = false;
    let mut dispatched = false;
    for st in body {
        if t.ty(st) == "Expr"
            && t.pos(st) == Some(pos)
            && t.node(st, "value")
                .is_some_and(|v| t.ty(v) == "Call" && t.pos(v) == Some(pos))
        {
            if selected || dispatched {
                return false;
            }
            selected = true;
        } else if imported(t, st, module, factory) || launcher == Some("manage") && management_import(t, st) {
            if bound || dispatched {
                return false;
            }
            bound = true;
        } else {
            let Some(call) = t.node(st, "value") else { return false };
            if dispatched || !selected || !bound || !executable(t, call, factory) {
                return false;
            }
            if launcher == Some("manage") {
                if !sys_bound
                    || t.ty(st) != "Expr"
                    || !matches!(t.list(call, "args").as_slice(), [arg] if
                    t.ty(*arg) == "Attribute" && t.str_of(*arg, "attr") == Some("argv")
                    && t.node(*arg, "value").is_some_and(|v| name(t, v, "sys")))
                {
                    return false;
                }
            } else if t.ty(st) != "Assign"
                || !t.list(call, "args").is_empty()
                || !matches!(t.list(st,"targets").as_slice(), [target] if name(t,*target,"application"))
            {
                return false;
            }
            dispatched = true;
        }
    }
    selected && dispatched
}
