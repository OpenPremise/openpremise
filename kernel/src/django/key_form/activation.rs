//! Statements entered while loading the selected Django application. Follow a
//! local import at its evaluation point. Continue past it only if that module's
//! top-level setup can complete and the requested exports have been established.

use std::collections::{BTreeMap, BTreeSet};

use super::super::{
    Facts, binding_statement, settings_binding, urls_read,
};
use super::reached;
use crate::k2::{NodeId, Tree};
use crate::trunk::step::{PyInput, Status, Stop};

pub(super) type Statements = BTreeMap<String, BTreeSet<[i64; 4]>>;

#[derive(Default)]
pub(super) struct Application {
    pub entered: Statements,
    pub settings_loaded: bool,
    pub settings_under_condition: bool,
}

// The release readings cover the stock signing app and the two supporting
// apps used in these profiles. An opaque app's configuration or ready hook
// can stop registry population before URL dispatch.
pub(super) fn registry_read(items: &[&str]) -> bool {
    let mut labels = BTreeSet::new();
    for &item in items {
        let label = match item {
            "django.contrib.auth" | "django.contrib.auth.apps.AuthConfig" => "auth",
            "django.contrib.contenttypes"
            | "django.contrib.contenttypes.apps.ContentTypesConfig" => "contenttypes",
            "django.contrib.sessions" | "django.contrib.sessions.apps.SessionsConfig" => "sessions",
            _ => return false,
        };
        if !labels.insert(label) {
            return false;
        }
    }
    !labels.contains("auth") || labels.contains("contenttypes")
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum Binding {
    Value,
    Text,
    Scalar,
    List(usize),
    Tuple,
    Os,
    Environ,
}

type Names = BTreeMap<String, Binding>;

struct Target<'a> {
    module: &'a str,
    file: Option<&'a str>,
}

struct Loading<'a> {
    input: &'a PyInput,
    imports: BTreeMap<(&'a str, [i64; 4]), Target<'a>>,
    parents: BTreeMap<&'a str, &'a str>,
    completed: BTreeMap<String, Option<Names>>,
    entered: Statements,
    selected_import: Option<(&'a str, i64)>,
}

pub(super) fn from_settings<'a>(
    facts: &Facts<'a>,
    input: &'a PyInput,
    roots: &[String],
    entry: Option<(&'a str, &'a str)>,
    registry_read: bool,
    selected_import: Option<(&'a str, i64)>,
) -> Result<Application, Stop> {
    let Some((settings, file)) = entry else {
        return Ok(Application::default());
    };
    let mut imports = BTreeMap::new();
    for &target in facts.of("syn.import_target") {
        if target.status != Status::Known {
            continue;
        }
        let (Some(owner), Some(module)) =
            (facts.s(target, "site_path")?, facts.s(target, "module")?)
        else {
            continue;
        };
        let [Some(l), Some(c), Some(el), Some(ec)] = super::super::span(facts, target)? else {
            continue;
        };
        let path = facts.s(target, "path")?;
        if facts.b(target, "outside_input")? == Some(path.is_none()) {
            imports.insert((owner, [l, c, el, ec]), Target { module, file: path });
        }
    }

    // Stop at the actual import root. A parent directory above it may itself
    // have an initializer, which Python does not execute for this module.
    let mut modules = Vec::new();
    let mut packages = BTreeMap::new();
    for &row in facts.of("pysyn.module_name") {
        if row.status != Status::Known {
            continue;
        }
        let (Some(path), Some(name)) = (facts.s(row, "path")?, facts.s(row, "module")?) else {
            continue;
        };
        let origin = match facts.b(row, "is_package_init")? {
            Some(true) => {
                let Some(dir) = path.strip_suffix("/__init__.py") else {
                    continue;
                };
                packages.insert((name, dir), path);
                dir
            }
            Some(false) => path,
            None => continue,
        };
        modules.push((name, path, origin));
    }
    let mut parents = BTreeMap::new();
    for (name, path, origin) in modules {
        if let (Some((parent, _)), Some((dir, _))) =
            (name.rsplit_once('.'), origin.rsplit_once('/'))
        {
            if let Some(&init) = packages.get(&(parent, dir)) {
                parents.insert(path, init);
            }
        }
    }
    let mut loading = Loading {
        input,
        imports,
        parents,
        completed: BTreeMap::new(),
        entered: BTreeMap::new(),
        selected_import: None,
    };
    // settings_module_read has already established the reachable default and
    // startup dispatch for an inferred module. Only actual settings imports
    // can contribute additional signing-key evidence below.
    let settings_loaded = loading.module(file, 0).is_some();
    if settings_loaded && registry_read {
        for &row in facts.of("django.settings_binding") {
            if row.status == Status::Known
                && facts.s(row, "path")? == Some(file)
                && facts.s(row, "settings_module")? == Some(settings)
                && facts.s(row, "name")? == Some(urls_read::ROOT_URLCONF)
                && facts.s(row, "form")? == Some("str")
            {
                let Some(st) = binding_statement(facts, row)? else {
                    continue;
                };
                if reached(facts, file, st)? == Some(true) {
                    if let Some(name) = facts.s(row, "value_str")? {
                        if let Some(urls) = settings_binding::file_of(facts, roots, name)? {
                            loading.module(urls, 0);
                        }
                    }
                }
            }
        }
    }
    // A WSGI/ASGI filename or defaults call alone never proves that this was
    // the deployed launcher. Its imports participate when its module is entered.
    let entered = loading.entered;
    let settings_under_condition = if !settings_loaded && registry_read && selected_import.is_some()
    {
        loading.entered = Statements::new();
        loading.completed.clear();
        loading.selected_import = selected_import;
        loading.module(file, 0).is_some()
    } else {
        false
    };
    Ok(Application {
        entered,
        settings_loaded,
        settings_under_condition,
    })
}

impl Loading<'_> {
    fn module(&mut self, file: &str, depth: usize) -> Option<Names> {
        if depth > 48 {
            return None;
        }
        if let Some(seen) = self.completed.get(file) {
            return seen.clone();
        }
        self.completed.insert(file.to_string(), None);
        if let Some(&parent) = self.parents.get(file) {
            self.module(parent, depth + 1)?;
        }
        let input = self.input;
        let tree = input
            .loaded
            .arenas
            .get(input.loaded.view.trees.get(&file.to_owned())?)?;
        let mut names = Names::new();
        for st in tree.list(NodeId(0), "body") {
            self.entered
                .entry(file.to_owned())
                .or_default()
                .insert(tree.pos(st)?);
            match tree.ty(st) {
                "Import" | "ImportFrom" => {
                    for alias in tree.list(st, "names") {
                        let name = tree.str_of(alias, "name")?;
                        if self.selected_import == Some((file, tree.line(alias))) && name == "*" {
                            // Under the single named condition this import supplies the key.
                            // It cannot certify a name established before the star.
                            names.clear();
                            names.insert("len".to_string(), Binding::Value);
                            names.insert(super::KEY.to_owned(), Binding::Value);
                            continue;
                        }
                        let target = self.imports.get(&(file, tree.pos(alias)?))?;
                        let from = tree.ty(st) == "ImportFrom";
                        let value = if let Some(dest) = target.file {
                            let exports = self.module(dest, depth + 1)?;
                            if from {
                                *exports.get(name)?
                            } else {
                                Binding::Value
                            }
                        } else {
                            external(target.module, from, name)?
                        };
                        let local = tree
                            .str_of(alias, "asname")
                            .unwrap_or(name.split('.').next()?);
                        names.insert(local.to_string(), value);
                    }
                }
                _ => passive(tree, st, &mut names, 0)?,
            }
        }
        self.completed.insert(file.to_string(), Some(names.clone()));
        Some(names)
    }
}

// The calling reader checks stock Django against its release footing and local
// shadow inventory. Other external initialization or exports need another read.
fn external(module: &str, from: bool, name: &str) -> Option<Binding> {
    match (module, from, name) {
        ("os", false, "os") => Some(Binding::Os),
        ("os", true, "environ") => Some(Binding::Environ),
        ("django.core.signing", true, item) if super::SIGNING_CALLABLES.contains(&item) => {
            Some(Binding::Value)
        }
        ("django.urls", true, "path" | "re_path" | "include")
        | ("django.core.wsgi", true, "get_wsgi_application")
        | ("django.core.asgi", true, "get_asgi_application")
        | ("django.http", true, "HttpResponse")
        | ("django.contrib.auth.decorators", true, "login_required")
        | ("django.core", true, "signing")
        | ("django.core.signing", false, "django.core.signing") => Some(Binding::Value),
        _ => None,
    }
}

// An environment subscript has a normal path when that key is supplied by the
// deployment. The value is never read by this checker. Unknown evaluations,
// formatting, overloaded operations and calls stop the walk at that statement.
fn expression(tree: &Tree, n: NodeId, names: &Names, depth: usize) -> Option<Binding> {
    if depth > 24 {
        return None;
    }
    let part = |child| expression(tree, child, names, depth + 1);
    match tree.ty(n) {
        "Constant" => Some(if tree.str_of(n, "value").is_some() {
            Binding::Text
        } else {
            Binding::Scalar
        }),
        "Name" => names.get(tree.str_of(n, "id")?).copied(),
        "List" | "Tuple" => {
            let items = tree.list(n, "elts");
            for &item in &items {
                part(item)?;
            }
            Some(if tree.ty(n) == "List" {
                Binding::List(items.len())
            } else {
                Binding::Tuple
            })
        }
        "BinOp" if tree.ty(tree.node(n, "op")?) == "Add" => {
            match (part(tree.node(n, "left")?)?, part(tree.node(n, "right")?)?) {
                (Binding::List(a), Binding::List(b)) => a.checked_add(b).map(Binding::List),
                (Binding::Text, Binding::Text) => Some(Binding::Text),
                _ => None,
            }
        }
        "Call" => {
            let callee = tree.node(n, "func")?;
            if tree.ty(callee) == "Name"
                && tree.str_of(callee, "id") == Some("len")
                && !names.contains_key("len")
            {
                let args = tree.list(n, "args");
                if args.len() == 1
                    && tree.list(n, "keywords").is_empty()
                    && matches!(
                        part(args[0]),
                        Some(Binding::List(_) | Binding::Tuple | Binding::Text)
                    )
                {
                    return Some(Binding::Scalar);
                }
                return None;
            }
            let method = tree.str_of(callee, "attr")?;
            let owner = part(tree.node(callee, "value")?)?;
            if !matches!(
                (owner, method),
                (Binding::Os, "getenv") | (Binding::Environ, "get")
            ) {
                return None;
            }
            let args = tree.list(n, "args");
            if !(1..=2).contains(&args.len())
                || !tree.str_of(args[0], "value").is_some_and(environment_key)
            {
                return None;
            }
            if let Some(default) = args.get(1) {
                part(*default)?;
            }
            let keywords = tree.list(n, "keywords");
            if !keywords.is_empty() {
                if args.len() != 1
                    || keywords.len() != 1
                    || tree.str_of(keywords[0], "arg") != Some("default")
                    || !matches!((owner, method), (Binding::Os, "getenv"))
                {
                    return None;
                }
                part(tree.node(keywords[0], "value")?)?;
            }
            Some(if args.len() == 1 && keywords.is_empty() {
                Binding::Scalar
            } else {
                Binding::Value
            })
        }
        "Attribute"
            if tree.str_of(n, "attr") == Some("environ")
                && matches!(part(tree.node(n, "value")?), Some(Binding::Os)) =>
        {
            Some(Binding::Environ)
        }
        "Subscript"
            if matches!(part(tree.node(n, "value")?), Some(Binding::Environ))
                && tree
                    .str_of(tree.node(n, "slice")?, "value")
                    .is_some_and(environment_key) =>
        {
            Some(Binding::Text)
        }
        _ => None,
    }
}

fn environment_key(key: &str) -> bool {
    !key.is_empty() && !key.bytes().any(|byte| matches!(byte, 0 | b'='))
}

// Prove completion of small, ordinary configuration statements with built-in
// operands. An unfamiliar operation stops this path. Branches must both finish.
fn passive(tree: &Tree, st: NodeId, names: &mut Names, depth: usize) -> Option<()> {
    if depth > 24 {
        return None;
    }
    match tree.ty(st) {
        "Pass" => {}
        "Assign" => {
            let value = expression(tree, tree.node(st, "value")?, names, 0)?;
            for target in tree.list(st, "targets") {
                if tree.ty(target) == "Name" {
                    names.insert(tree.str_of(target, "id")?.to_string(), value);
                } else {
                    list_index(tree, target, names)?;
                }
            }
        }
        "Delete" => {
            for target in tree.list(st, "targets") {
                list_index(tree, target, names)?;
                // Module names may alias the same list. Keep a lower bound on
                // the length of every list after removing an item.
                for value in names.values_mut() {
                    if let Binding::List(n) = value {
                        *n = n.saturating_sub(1);
                    }
                }
            }
        }
        "AugAssign" => {
            let name = tree.str_of(tree.node(st, "target")?, "id")?;
            if tree.ty(tree.node(st, "op")?) != "Add"
                || names.get(name) != Some(&Binding::Text)
                || expression(tree, tree.node(st, "value")?, names, 0)? != Binding::Text
            {
                return None;
            }
        }
        "Expr" => {
            let value = tree.node(st, "value")?;
            if tree.ty(value) == "Call"
                && tree
                    .node(value, "func")
                    .is_some_and(|f| matches!(tree.str_of(f, "attr"), Some("append" | "insert")))
            {
                let method = tree.node(value, "func")?;
                let name = tree.str_of(tree.node(method, "value")?, "id")?;
                if !matches!(names.get(name), Some(Binding::List(_)))
                    || !tree.list(value, "keywords").is_empty()
                {
                    return None;
                }
                let args = tree.list(value, "args");
                match (tree.str_of(method, "attr"), args.as_slice()) {
                    (Some("append"), [item]) => {
                        expression(tree, *item, names, 0)?;
                    }
                    (Some("insert"), [at, item]) if integer(tree, *at).is_some() => {
                        expression(tree, *item, names, 0)?;
                    }
                    _ => return None,
                }
            } else {
                expression(tree, value, names, 0)?;
            }
        }
        "If" => {
            if !matches!(
                expression(tree, tree.node(st, "test")?, names, 0)?,
                Binding::Scalar | Binding::Text | Binding::List(_) | Binding::Tuple
            ) {
                return None;
            }
            let mut other = names.clone();
            for stmt in tree.list(st, "body") {
                passive(tree, stmt, names, depth + 1)?;
            }
            for stmt in tree.list(st, "orelse") {
                passive(tree, stmt, &mut other, depth + 1)?;
            }
            names.retain(|key, value| other.get(key) == Some(&*value));
        }
        "Try" => {
            // A literal binding cannot invoke the handler. Avoid making a
            // reach claim about code in an exception handler.
            for stmt in tree.list(st, "body") {
                if tree.ty(stmt) != "Assign"
                    || tree.ty(tree.node(stmt, "value")?) != "Constant"
                    || !tree
                        .list(stmt, "targets")
                        .iter()
                        .all(|&n| tree.ty(n) == "Name")
                {
                    return None;
                }
                passive(tree, stmt, names, depth + 1)?;
            }
            for field in ["orelse", "finalbody"] {
                for stmt in tree.list(st, field) {
                    passive(tree, stmt, names, depth + 1)?;
                }
            }
        }
        "FunctionDef" | "AsyncFunctionDef" => {
            let args = tree.node(st, "args")?;
            if !tree.list(st, "decorator_list").is_empty()
                || !tree.list(st, "type_params").is_empty()
                || !tree.list(args, "defaults").is_empty()
                || !tree.list(args, "kw_defaults").is_empty()
                || tree.node(st, "returns").is_some()
                || tree
                    .walk(args)
                    .iter()
                    .any(|&n| tree.ty(n) == "arg" && tree.node(n, "annotation").is_some())
            {
                return None;
            }
            names.insert(tree.str_of(st, "name")?.to_string(), Binding::Value);
        }
        "ClassDef" => {
            if ["bases", "keywords", "decorator_list", "type_params"]
                .iter()
                .any(|f| !tree.list(st, f).is_empty())
            {
                return None;
            }
            let mut body_names = Names::new();
            for stmt in tree.list(st, "body") {
                if !matches!(tree.ty(stmt), "Pass" | "FunctionDef" | "AsyncFunctionDef") {
                    return None;
                }
                if let Some(name) = tree.str_of(stmt, "name") {
                    if name.starts_with("__") && !matches!(name, "__getattr__" | "__dir__") {
                        return None;
                    }
                }
                passive(tree, stmt, &mut body_names, depth + 1)?;
            }
            names.insert(tree.str_of(st, "name")?.to_string(), Binding::Value);
        }
        _ => return None,
    }
    Some(())
}

fn integer(tree: &Tree, n: NodeId) -> Option<usize> {
    match tree.scalar(n, "value")? {
        crate::json::Value::Int(text) => text.parse().ok(),
        _ => None,
    }
}

fn list_index(tree: &Tree, target: NodeId, names: &Names) -> Option<()> {
    if tree.ty(target) != "Subscript" {
        return None;
    }
    let name = tree.str_of(tree.node(target, "value")?, "id")?;
    let Binding::List(length) = names.get(name)? else {
        return None;
    };
    (integer(tree, tree.node(target, "slice")?)? < *length).then_some(())
}
