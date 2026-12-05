//! Interpret the bounded registration grammar in dispatch order. A router's registrations
//! contribute only when mounted on a declared app. A guard on a sibling, or after a route,
//! cannot protect it. Unknown stack structure cannot manufacture a counterexample.
use super::syntax::{arguments, identifier, literal, statements};
use crate::json::Value;
use crate::trunk::step::{Handed, Input, Made, Returned, Status, Stop};
use std::collections::{BTreeMap, BTreeSet};

const DISPATCH: &str = "1773a16c02b4422653479b9c4d211268f7022bdac0d817b5698535bb485dd005";
const RULES: &str = "5022d2b15668853393d837dc4279e490e0ace13ffb610531261a4460b357f630";

#[derive(Clone, Debug, PartialEq, Eq)]
enum Action {
    Initialize,
    SessionSetup,
    SessionGate(String),
    Gate,
    Pass,
    Deny,
    Send,
    WrappedHandlerEntry,
    External(String),
    OpaqueHandler,
    Unsupported,
}

#[derive(Clone)]
enum Binding {
    Express,
    RouterFactory,
    Passport,
    SessionFactory,
    Jwt,
    RequestObject(String),
    Function(Action),
    AsyncWrapper(String),
    Imported(String),
}

#[derive(Clone)]
enum Layer {
    Middleware(String, Vec<Action>),
    Mount(String, String),
    Route(String, String, Vec<Action>, Action, String, usize),
}

fn field<'a>(v: &'a Value, k: &str) -> Option<&'a str> {
    v.get(k)?.as_str()
}
fn list<'a>(v: &'a Value, k: &str) -> Option<&'a [Value]> {
    match v.get(k) {
        Some(Value::Arr(items)) => Some(items),
        None => Some(&[]),
        _ => None,
    }
}

fn path_literal(t: &str) -> Option<&str> {
    let path = literal(t)?;
    (path.starts_with('/')
        && path.len() <= 200
        && !path.contains("//")
        && path
            .bytes()
            .all(|b| b.is_ascii_alphanumeric() || b"/_-".contains(&b)))
    .then_some(path)
}

fn send(body: &[&str], response: &str) -> Option<Action> {
    let body = body.strip_prefix(&["return"]).unwrap_or(body);
    let body = body.strip_suffix(&[";"]).unwrap_or(body);
    match body {
        [r, ".", "sendStatus", "(", status, ")"] if *r == response => match *status {
            "401" | "403" => Some(Action::Deny),
            "200" | "204" => Some(Action::Send),
            _ => None,
        },
        [
            r,
            ".",
            "status",
            "(",
            "401" | "403",
            ")",
            ".",
            "end",
            "(",
            ")",
        ] if *r == response => Some(Action::Deny),
        [r, ".", "send", "(", s, ")"] if *r == response && literal(s).is_some() => {
            Some(Action::Send)
        }
        [r, ".", "json", "(", "{", "}", ")"] if *r == response => Some(Action::Send),
        [r, ".", "end", "(", ")"] if *r == response => Some(Action::Send),
        _ => None,
    }
}

struct Callback<'t, 's> {
    req: &'s str,
    res: &'s str,
    next: Option<&'s str>,
    body: &'t [&'s str],
    block: bool,
}

fn callback_parts<'t, 's>(expr: &'t [&'s str], typed: bool) -> Option<Callback<'t, 's>> {
    let function = expr.first() == Some(&"function");
    let expr = if function { &expr[1..] } else { expr };
    let ["(", params_and_body @ ..] = expr else {
        return None;
    };
    let close = params_and_body.iter().position(|t| *t == ")")?;
    let params = arguments(&params_and_body[..close])?
        .into_iter()
        .map(|tokens| match tokens {
            [name] if identifier(name) => Some(*name),
            [name, ":", "Request" | "Response" | "NextFunction"] if typed && identifier(name) => {
                Some(*name)
            }
            _ => None,
        })
        .collect::<Option<Vec<_>>>()?;
    let body = &params_and_body[close + 1..];
    let body = match body {
        [":", "void" | "Response", rest @ ..] if typed => rest,
        _ => body,
    };
    let body = if function {
        body
    } else {
        body.strip_prefix(&["=>"])?
    };
    let (body, block) = match body {
        ["{", rest @ .., "}"] => (rest, true),
        _ if !function && !body.iter().any(|t| matches!(*t, "return" | "if" | ";")) => {
            (body, false)
        }
        _ => return None,
    };
    let (req, res, next) = match params.as_slice() {
        [q, r] => (*q, *r, None),
        [q, r, n] if q != n && r != n => (*q, *r, Some(*n)),
        _ => return None,
    };
    (req != res).then_some(Callback {
        req,
        res,
        next,
        body,
        block,
    })
}

fn callback(expr: &[&str], typed: bool) -> Option<Action> {
    let Callback {
        req,
        res,
        next,
        body,
        ..
    } = callback_parts(expr, typed)?;
    if let Some(action) = send(body, res) {
        return Some(action);
    }
    let next = next?;
    let advance = |s: &[&str]| {
        let s = s.strip_prefix(&["return"]).unwrap_or(s);
        let s = s.strip_suffix(&[";"]).unwrap_or(s);
        s == [next, "(", ")"]
    };
    if advance(body) {
        return Some(Action::Pass);
    }
    // A status setter leaves the response open. Only the following bare next()
    // determines dispatch for this exact sequence.
    if let [r, ".", "status", "(", "401" | "403", ")", ";", rest @ ..] = body
        && *r == res
        && advance(rest)
    {
        return Some(Action::Pass);
    }
    // Only the authenticated branch may advance. Require an actual early return when
    // the second arm is a following statement, so 'if (...) next(); next()' cannot pass.
    let test = body.strip_prefix(&["if", "("])?;
    let negated = test.first() == Some(&"!");
    let test = test.strip_prefix(&["!"]).unwrap_or(test);
    let (branch, gate) =
        if let Some(rest) = test.strip_prefix(&[req, ".", "isAuthenticated", "(", ")", ")"]) {
            (rest, Action::Gate)
        } else if let [q, ".", "session", ".", member, ")", rest @ ..] = test {
            if *q != req || !matches!(*member, "user" | "userId" | "user_id") {
                return None;
            }
            (rest, Action::SessionGate(format!("{req}.session.{member}")))
        } else {
            return None;
        };
    let (first, rest) = if let Some(b) = branch.strip_prefix(&["{"]) {
        let end = b.iter().position(|x| *x == "}")?;
        (&b[..end], &b[end + 1..])
    } else {
        let end = branch.iter().position(|x| *x == ";")?;
        (&branch[..end], &branch[end + 1..])
    };
    let second = if let Some(other) = rest.strip_prefix(&["else"]) {
        match other {
            ["{", s @ .., "}"] => s,
            _ => other,
        }
    } else {
        if first.first() != Some(&"return") {
            return None;
        }
        rest
    };
    let (check, deny) = if negated {
        (second, first)
    } else {
        (first, second)
    };
    (advance(check) && send(deny, res) == Some(Action::Deny)).then_some(gate)
}

#[derive(Default)]
struct Program {
    objects: BTreeMap<String, Vec<Layer>>,
    modules: BTreeMap<String, BTreeMap<String, Binding>>,
    exports: BTreeMap<String, Binding>,
    loading: BTreeSet<String>,
    layers: usize,
    /// Imports whose initialization or exported value was not read.
    unread_imports: BTreeSet<String>,
    guard_origins: BTreeMap<String, BTreeSet<String>>,
}

struct Inputs<'a> {
    files: BTreeMap<&'a str, &'a str>,
    declared_guards: BTreeSet<(Option<&'a str>, &'a str)>,
}

// Explicitly slice to a finite set of literal package imports and relative module spellings.
// A locally included module is walked through its own bindings; imported app objects cannot
// be inferred from their spelling.
fn relative<'a>(inputs: &Inputs<'a>, file: &str, from: &str) -> Option<Option<&'a str>> {
    let dir = file.rsplit_once('/').map(|(dir, _)| dir).unwrap_or("");
    let mut parts: Vec<&str> = dir.split('/').filter(|s| !s.is_empty()).collect();
    for s in from.split('/') {
        match s {
            "" | "." => (),
            ".." => {
                parts.pop()?;
            }
            s => parts.push(s),
        }
    }
    let base = parts.join("/");
    // Node can consult package mains, loaders, and different extension search lists.
    // A relative dependency in this reader must name the submitted file itself.
    let ext = from.rsplit('/').next()?.rsplit_once('.')?.1;
    if !matches!(ext, "js" | "ts" | "mjs" | "cjs" | "mts" | "cts") {
        return None;
    }
    Some(inputs.files.get_key_value(base.as_str()).map(|(k, _)| *k))
}

// Only the releases whose startup, registration and identity semantics were read.
// A compatible manifest range leaves an installed-version premise; a contrary
// manifest or an incompatible resolved version cannot use this footing.
const RELEASES: [(&str, &str); 3] = [
    ("express", "5.2.1"),
    ("router", "2.2.0"),
    ("passport", "0.7.0"),
];

fn version(text: &str) -> Option<[u32; 3]> {
    let mut parts = text.split('.');
    let mut v = [0; 3];
    for n in &mut v {
        let component = parts.next()?;
        if !component.bytes().all(|c| c.is_ascii_digit())
            || (component.len() > 1 && component.starts_with('0'))
        {
            return None;
        }
        *n = component.parse().ok()?;
    }
    parts.next().is_none().then_some(v)
}

fn includes_read_release(spec: &str, release: &str) -> bool {
    if spec == release {
        return true;
    }
    let (range, lower) = if let Some(s) = spec.strip_prefix('^') {
        ('^', s)
    } else if let Some(s) = spec.strip_prefix('~') {
        ('~', s)
    } else {
        return false;
    };
    let (Some(lower), Some(target)) = (version(lower), version(release)) else {
        return false;
    };
    lower <= target
        && lower[0] == target[0]
        && (range == '^' && lower[0] > 0 || lower[1] == target[1])
        && (range != '^' || lower[0] != 0 || lower[1] != 0 || lower == target)
}

fn check_lock_tree(deps: &Value, depth: usize) -> Option<()> {
    if depth > 32 {
        return None;
    }
    let Value::Obj(packages) = deps else {
        return None;
    };
    for (name, entry) in packages {
        if let Some((_, release)) = RELEASES.iter().find(|(pkg, _)| name == *pkg) {
            if field(entry, "version") != Some(*release) {
                return None;
            }
        }
        if let Some(nested) = entry.get("dependencies") {
            check_lock_tree(nested, depth + 1)?;
        }
    }
    Some(())
}

fn release_domain(inputs: &Inputs, file: &str) -> Option<()> {
    let mut dir = file.rsplit_once('/').map_or("", |(dir, _)| dir);
    loop {
        let prefix = if dir.is_empty() {
            String::new()
        } else {
            format!("{dir}/")
        };
        if let Some(raw) = inputs
            .files
            .get(format!("{prefix}package-lock.json").as_str())
        {
            let lock = crate::json::parse_unique(raw.as_bytes()).ok()?;
            if let Some(entries) = lock.get("packages") {
                let Value::Obj(packages) = entries else {
                    return None;
                };
                for (path, entry) in packages {
                    for (name, release) in RELEASES {
                        if path.ends_with(&format!("node_modules/{name}"))
                            && field(entry, "version") != Some(release)
                        {
                            return None;
                        }
                    }
                }
            }
            if let Some(deps) = lock.get("dependencies") {
                check_lock_tree(deps, 0)?;
            }
        }
        if let Some(raw) = inputs.files.get(format!("{prefix}package.json").as_str()) {
            let manifest = crate::json::parse_unique(raw.as_bytes()).ok()?;
            if manifest.get("overrides").is_some() || manifest.get("resolutions").is_some() {
                return None;
            }
            for k in [
                "dependencies",
                "devDependencies",
                "peerDependencies",
                "optionalDependencies",
            ] {
                for (name, release) in RELEASES {
                    if let Some(spec) = manifest.get(k).and_then(|v| v.get(name)) {
                        if !includes_read_release(spec.as_str()?, release) {
                            return None;
                        }
                    }
                }
            }
        }
        if dir.is_empty() {
            return Some(());
        }
        dir = dir.rsplit_once('/').map_or("", |(parent, _)| parent);
    }
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum Loader {
    CommonJs,
    EsModule,
    Unspecified,
}

fn typescript(file: &str) -> bool {
    file.rsplit_once('.')
        .is_some_and(|(_, extension)| matches!(extension, "ts" | "cts" | "mts"))
}

fn is_source_file(file: &str) -> bool {
    file.rsplit_once('.')
        .is_some_and(|(_, extension)| matches!(extension, "js" | "cjs" | "mjs" | "ts" | "cts" | "mts"))
}

// These exact Express type imports are erased. They never create runtime bindings.
fn express_type_import(st: &[&str], file: &str) -> bool {
    let ["import", "type", "{", names @ .., "}", "from", module] = st else {
        return false;
    };
    if !typescript(file) || literal(module) != Some("express") {
        return false;
    }
    let mut seen = BTreeSet::new();
    arguments(names).is_some_and(|names| {
        names.into_iter().all(|name| {
            matches!(name, [n @ ("Request" | "Response" | "NextFunction")] if seen.insert(*n))
        })
    })
}

// Only explicitly erased specifiers can share the known runtime default import.
fn inline_express_types(names: &[&str], default: &str) -> bool {
    let mut seen = BTreeSet::new();
    arguments(names).is_some_and(|items| {
        !items.is_empty()
            && items.into_iter().all(|item| {
                matches!(item, ["type", n @ ("Request" | "Response" | "NextFunction")]
                if *n != default && seen.insert(*n))
            })
    })
}

fn has_es_syntax(st: &[&str], file: &str, mode: Loader) -> bool {
    matches!(st.first(), Some(&"import" | &"export"))
        && !(mode == Loader::CommonJs && express_type_import(st, file))
}

fn loader(inputs: &Inputs, file: &str) -> Option<Loader> {
    let extension = file.rsplit_once('.')?.1;
    match extension {
        "cjs" | "cts" => return Some(Loader::CommonJs),
        "mjs" | "mts" => return Some(Loader::EsModule),
        "js" | "ts" => (),
        _ => return None,
    }
    let mut directory = file.rsplit_once('/').map_or("", |(dir, _)| dir);
    loop {
        let package = if directory.is_empty() {
            "package.json".to_owned()
        } else {
            format!("{directory}/package.json")
        };
        if let Some(bytes) = inputs.files.get(package.as_str()) {
            let manifest = crate::json::parse_unique(bytes.as_bytes()).ok()?;
            return match manifest.get("type") {
                None => Some(Loader::Unspecified),
                Some(value) => match value.as_str()? {
                    "module" => Some(Loader::EsModule),
                    "commonjs" => Some(Loader::CommonJs),
                    _ => None,
                },
            };
        }
        if directory.is_empty() {
            return Some(Loader::Unspecified);
        }
        directory = directory.rsplit_once('/').map_or("", |(dir, _)| dir);
    }
}

fn import_binding(
    program: &mut Program,
    inputs: &Inputs,
    file: &str,
    mode: Loader,
    module: &str,
    name: Option<&str>,
) -> Option<Binding> {
    if module.starts_with('.') {
        // A missing submitted relative module can stop the entry before registration.
        let path = relative(inputs, file, module)??;
        if mode != Loader::EsModule {
            let child_mode = loader(inputs, path)?;
            if child_mode == Loader::EsModule
                || statements(inputs.files.get(path)?)?
                    .iter()
                    .any(|(_, s)| has_es_syntax(s, path, child_mode))
            {
                return None;
            }
        }
        load(program, inputs, path)?;
        return match name {
            None => program.exports.get(path).cloned(),
            // Only named exports explicitly marked by the module are imported.
            Some(n) => program.exports.get(&format!("{path}#{n}")).cloned(),
        };
    }
    if module.is_empty()
        || module.starts_with('/')
        || !module
            .bytes()
            .all(|b| b.is_ascii_alphanumeric() || b"-/@_.".contains(&b))
    {
        return None;
    }
    if matches!(module, "express" | "passport") {
        release_domain(inputs, file)?;
    }
    if matches!(module, "express-session" | "express-jwt") {
        program
            .unread_imports
            .insert(format!("{module} imported in {file}"));
    }
    Some(match (module, name) {
        ("express", None) => Binding::Express,
        ("express", Some("Router")) => Binding::RouterFactory,
        ("passport", None) => Binding::Passport,
        ("express-session", None) => Binding::SessionFactory,
        ("express-jwt", Some("expressjwt")) => Binding::Jwt,
        _ => {
            let origin = format!(
                "{} from {module} imported in {file}",
                name.unwrap_or("default")
            );
            program.unread_imports.insert(origin.clone());
            Binding::Imported(origin)
        }
    })
}

// Read a static cookie configuration as part of the session setup premise.
// These literals establish no request transport or session identity behavior.
fn session_cookie_options(options: &[&str]) -> bool {
    let Some(options) = arguments(options) else {
        return false;
    };
    let mut names = BTreeSet::new();
    options.into_iter().all(|option| {
        let [name, ":", value] = option else {
            return false;
        };
        names.insert(*name)
            && match (*name, *value) {
                ("httpOnly" | "secure", "true" | "false") => true,
                ("sameSite", value) => matches!(literal(value), Some("strict" | "lax" | "none")),
                _ => false,
            }
    })
}

fn session_options(options: &[&str]) -> bool {
    let Some(options) = arguments(options) else {
        return false;
    };
    let mut names = BTreeSet::new();
    for opt in options {
        let [name, ":", value @ ..] = opt else {
            return false;
        };
        if !names.insert(*name) {
            return false;
        }
        let valid = match (*name, value) {
            ("secret", [v]) => literal(v).is_some_and(|s| !s.is_empty()),
            ("resave" | "saveUninitialized", ["true" | "false"]) => true,
            ("cookie", ["{", options @ .., "}"]) => session_cookie_options(options),
            _ => false,
        };
        if !valid {
            return false;
        }
    }
    names.contains("secret")
}

// Calling this factory only creates a three-argument callback. The Promise lookup
// occurs inside that callback, after Express reaches its registered entry point.
fn async_wrapper(expr: &[&str]) -> bool {
    let [
        "(",
        handler,
        ")",
        "=>",
        "(",
        req,
        ",",
        res,
        ",",
        next,
        ")",
        "=>",
        body @ ..,
    ] = expr
    else {
        return false;
    };
    let mut names = BTreeSet::from(["Promise"]);
    [*handler, *req, *res, *next]
        .into_iter()
        .all(|name| identifier(name) && names.insert(name))
        && body
            == [
                "Promise", ".", "resolve", "(", handler, "(", req, ",", res, ",", next, ")", ")",
                ".", "catch", "(", next, ")",
            ]
}

fn wrapped_handler_entry(expr: &[&str], binds: &BTreeMap<String, Binding>, file: &str) -> bool {
    let [
        wrapper,
        "(",
        "async",
        "(",
        req,
        ",",
        res,
        ")",
        "=>",
        body @ ..,
        ")",
    ] = expr
    else {
        return false;
    };
    if !matches!(binds.get(*wrapper), Some(Binding::AsyncWrapper(origin)) if origin == file)
        || req == res
        || !identifier(req)
        || !identifier(res)
    {
        return false;
    }
    let body = match body {
        ["{", rest @ .., "}"] => rest,
        _ if !body.iter().any(|t| matches!(*t, "return" | ";")) => body,
        _ => return false,
    };
    send(body, res) == Some(Action::Send)
}

// A readable local wrapper may delegate the entire decision to an imported function.
// Require the complete forwarded argument tuple, with no fallthrough around the call.
fn function_binding(
    expr: &[&str],
    binds: &BTreeMap<String, Binding>,
    typed: bool,
) -> Option<Binding> {
    if let Some(a) = callback(expr, typed) {
        return Some(Binding::Function(a));
    }
    let Callback {
        req: q,
        res: r,
        next: Some(n),
        body,
        block,
    } = callback_parts(expr, typed)?
    else {
        return None;
    };
    let body = if block {
        body.strip_prefix(&["return"]).unwrap_or(body)
    } else {
        body
    };
    let body = body.strip_suffix(&[";"]).unwrap_or(body);
    let [name, "(", a, ",", b, ",", c, ")"] = body else {
        return None;
    };
    if (*a, *b, *c) == (q, r, n) && ![q, r, n].contains(name) {
        if let Some(Binding::Imported(origin)) = binds.get(*name) {
            return Some(Binding::Imported(origin.clone()));
        }
    }
    None
}

// Inline and const-bound factory calls carry the same external premise. A named
// import from another package, or any unread configuration, cannot take this path.
fn jwt_factory<'a>(expr: &[&'a str], binds: &BTreeMap<String, Binding>) -> Option<&'a str> {
    let [
        factory,
        "(",
        "{",
        "secret",
        ":",
        secret,
        ",",
        "algorithms",
        ":",
        "[",
        algorithm,
        "]",
        "}",
        ")",
    ] = expr
    else {
        return None;
    };
    (matches!(binds.get(*factory), Some(Binding::Jwt))
        && literal(secret).is_some_and(|v| !v.is_empty())
        && literal(algorithm) == Some("HS256"))
    .then_some(*factory)
}

fn action(expr: &[&str], binds: &BTreeMap<String, Binding>, inputs: &Inputs, file: &str) -> Action {
    if let Some(a) = callback(expr, typescript(file)) {
        return a;
    }
    match expr {
        [name] => match binds.get(*name) {
            Some(Binding::Function(a)) => a.clone(),
            Some(Binding::Imported(origin))
                if inputs.declared_guards.contains(&(Some(file), *name))
                    || inputs.declared_guards.contains(&(None, *name)) =>
            {
                Action::External(format!("{name} ({origin})"))
            }
            Some(Binding::Imported(_)) => Action::OpaqueHandler,
            _ => Action::Unsupported,
        },
        [p, ".", "authenticate", "(", strategy, tail @ .., ")"]
            if matches!(binds.get(*p), Some(Binding::Passport))
                && literal(strategy)
                    .is_some_and(|s| matches!(s, "jwt" | "local" | "bearer" | "basic"))
                && (tail.is_empty() || tail == [",", "{", "session", ":", "false", "}"]) =>
        {
            Action::External(format!("{p}.authenticate({strategy})"))
        }
        [e, ".", "json" | "urlencoded", "(", ")"]
            if matches!(binds.get(*e), Some(Binding::Express)) =>
        {
            Action::Pass
        }
        [p, ".", "initialize", "(", ")"] if matches!(binds.get(*p), Some(Binding::Passport)) => {
            Action::Initialize
        }
        [p, ".", "session", "(", ")"] if matches!(binds.get(*p), Some(Binding::Passport)) => {
            Action::SessionSetup
        }
        [factory, "(", "{", options @ .., "}", ")"]
            if matches!(binds.get(*factory), Some(Binding::SessionFactory))
                && session_options(options) =>
        {
            Action::SessionSetup
        }
        _ => jwt_factory(expr, binds)
            .map(|factory| Action::External(format!("{factory}(...)")))
            .unwrap_or(Action::Unsupported),
    }
}

fn load(program: &mut Program, inputs: &Inputs, file: &str) -> Option<()> {
    if program.modules.contains_key(file) {
        return Some(());
    }
    if program.loading.len() >= 32 || !program.loading.insert(file.to_string()) {
        return None;
    }
    let mut bindings: BTreeMap<String, Binding> = BTreeMap::new();
    let statements = statements(inputs.files.get(file)?)?;
    let mut mode = loader(inputs, file)?;
    let es_syntax = statements
        .iter()
        .any(|(_, st)| has_es_syntax(st, file, mode));
    if es_syntax {
        if mode == Loader::CommonJs {
            return None;
        }
        mode = Loader::EsModule;
    }
    let count = statements.len();
    let typed = typescript(file);
    for (ordinal, (line, statement)) in statements.into_iter().enumerate() {
        let st = statement.as_slice();
        if typed && express_type_import(st, file) {
            continue;
        }
        let export = st.first() == Some(&"export");
        // Module instantiation precedes every registration, including those written
        // before an import. A require or module.exports has no such binding in ESM.
        if mode == Loader::EsModule
            && (st.starts_with(&["module", ".", "exports"]) || st.contains(&"require"))
        {
            return None;
        }
        let st = st.strip_prefix(&["export"]).unwrap_or(st);
        let binding = match st {
            [s] if !export && matches!(literal(s), Some("use strict")) => continue,
            ["default", n] if export => {
                if program
                    .exports
                    .insert(file.into(), bindings.get(*n)?.clone())
                    .is_some()
                {
                    return None;
                }
                continue;
            }
            ["module", ".", "exports", "=", n] if !export => {
                program
                    .exports
                    .insert(file.into(), bindings.get(*n)?.clone());
                continue;
            }
            ["default", rhs @ ..] if export => {
                if program
                    .exports
                    .insert(file.into(), function_binding(rhs, &bindings, typed)?)
                    .is_some()
                {
                    return None;
                }
                continue;
            }
            ["module", ".", "exports", "=", rhs @ ..] if !export => {
                program
                    .exports
                    .insert(file.into(), function_binding(rhs, &bindings, typed)?);
                continue;
            }
            ["import", n, ",", "{", names @ .., "}", "from", module]
                if !export
                    && typed
                    && literal(module) == Some("express")
                    && inline_express_types(names, n) =>
            {
                (
                    *n,
                    import_binding(program, inputs, file, mode, "express", None)?,
                )
            }
            ["import", n, "from", m] if !export => (
                *n,
                import_binding(program, inputs, file, mode, literal(m)?, None)?,
            ),
            ["import", "{", n, "}", "from", m] if !export => (
                *n,
                import_binding(program, inputs, file, mode, literal(m)?, Some(n))?,
            ),
            ["import", "{", n, "as", a, "}", "from", m] if !export => (
                *a,
                import_binding(program, inputs, file, mode, literal(m)?, Some(n))?,
            ),
            ["const", n, "=", "require", "(", m, ")"] => (
                *n,
                import_binding(program, inputs, file, mode, literal(m)?, None)?,
            ),
            ["const", "{", n, "}", "=", "require", "(", m, ")"] => (
                *n,
                import_binding(program, inputs, file, mode, literal(m)?, Some(n))?,
            ),
            ["const", n, "=", rhs @ ..] => {
                let object = match rhs {
                    ["require", "(", m, ")", "(", ")"]
                        if literal(m) == Some("express") && !bindings.contains_key("require") =>
                    {
                        release_domain(inputs, file)?;
                        Some("app")
                    }
                    ["require", "(", m, ")", ".", "Router", "(", ")"]
                        if literal(m) == Some("express") && !bindings.contains_key("require") =>
                    {
                        release_domain(inputs, file)?;
                        Some("router")
                    }
                    [factory, "(", ")"] => match bindings.get(*factory) {
                        Some(Binding::Express) => Some("app"),
                        Some(Binding::RouterFactory) => Some("router"),
                        _ => None,
                    },
                    [e, ".", "Router", "(", ")"]
                        if matches!(bindings.get(*e), Some(Binding::Express)) =>
                    {
                        Some("router")
                    }
                    _ => None,
                };
                let value = if let Some(kind) = object {
                    let key = format!("{file}#{kind}#{n}");
                    program.objects.insert(key.clone(), Vec::new());
                    Binding::RequestObject(key)
                } else if async_wrapper(rhs) {
                    Binding::AsyncWrapper(file.into())
                } else if let Some(factory) = jwt_factory(rhs, &bindings) {
                    Binding::Function(Action::External(format!(
                        "{n} ({factory}(...) at {file}:{line})"
                    )))
                } else {
                    function_binding(rhs, &bindings, typed)?
                };
                (*n, value)
            }
            ["function", n, rest @ ..] => {
                let mut expr = vec!["function"];
                expr.extend_from_slice(rest);
                (*n, function_binding(&expr, &bindings, typed)?)
            }
            [obj, ".", method, "(", args @ .., ")"] if !export => {
                let Binding::RequestObject(id) = bindings.get(*obj)? else {
                    return None;
                };
                let args = arguments(args)?;
                if *method == "listen" {
                    if ordinal + 1 != count
                        || !id.contains("#app#")
                        || !matches!(args.as_slice(), [[port]] if !port.starts_with('0') && port.parse::<u16>().is_ok())
                    {
                        return None;
                    }
                    continue;
                }
                let path = args.first().and_then(|a| match *a {
                    [t] => path_literal(t),
                    _ => None,
                });
                let layers = if *method == "use" {
                    let chain = &args[usize::from(path.is_some())..];
                    if chain.is_empty() {
                        return None;
                    }
                    let path = path.unwrap_or("/").to_string();
                    let mut layers = Vec::new();
                    for operand in chain {
                        if let [n] = *operand
                            && let Some(Binding::RequestObject(child)) = bindings.get(*n)
                        {
                            layers.push(Layer::Mount(path.clone(), child.clone()));
                        } else {
                            let a = action(operand, &bindings, inputs, file);
                            // An arbitrary app.use may be an entire uninspected router/endpoint.
                            if matches!(
                                a,
                                Action::OpaqueHandler | Action::Unsupported | Action::Send
                            ) {
                                return None;
                            }
                            layers.push(Layer::Middleware(path.clone(), vec![a]));
                        }
                    }
                    layers
                } else if matches!(
                    *method,
                    "get" | "post" | "put" | "patch" | "delete" | "head" | "options"
                ) {
                    let (handler, before) = args.get(1..)?.split_last()?;
                    let handler = if wrapped_handler_entry(handler, &bindings, file) {
                        Action::WrappedHandlerEntry
                    } else {
                        action(handler, &bindings, inputs, file)
                    };
                    let before: Vec<_> = before
                        .iter()
                        .map(|e| action(e, &bindings, inputs, file))
                        .collect();
                    if matches!(handler, Action::Unsupported)
                        || before.contains(&Action::Unsupported)
                    {
                        return None;
                    }
                    vec![Layer::Route(
                        method.to_ascii_uppercase(),
                        path?.into(),
                        before,
                        handler,
                        file.to_owned(),
                        line,
                    )]
                } else {
                    return None;
                };
                program.layers += layers.len();
                program.objects.get_mut(id)?.extend(layers);
                if program.layers > 4096 {
                    return None;
                }
                continue;
            }
            _ => return None,
        };
        if matches!(binding.0, "require" | "module" | "exports" | "process")
            || !identifier(binding.0)
            || bindings
                .insert(binding.0.into(), binding.1.clone())
                .is_some()
        {
            return None;
        }
        if let Binding::Imported(origin) = &binding.1 {
            program
                .guard_origins
                .entry(binding.0.to_owned())
                .or_default()
                .insert(format!("{file}: {origin}"));
        }
        if export {
            program
                .exports
                .insert(format!("{file}#{}", binding.0), binding.1);
        }
    }
    // All module bindings are visible to the delayed callback when it runs.
    if bindings.contains_key("Promise")
        && bindings
            .values()
            .any(|binding| matches!(binding, Binding::AsyncWrapper(origin) if origin == file))
    {
        return None;
    }
    program.loading.remove(file);
    program.modules.insert(file.into(), bindings);
    Some(())
}

#[derive(Default)]
struct Rollup {
    routes: BTreeMap<(String, String), &'static str>,
    places: BTreeMap<&'static str, BTreeSet<String>>,
    guards: BTreeSet<String>,
    witness: Option<(String, String, String, usize)>,
    dispatch: BTreeMap<&'static str, &'static str>,
    chains: String,
    visits: usize,
}

fn join(prefix: &str, path: &str) -> String {
    let joined = format!(
        "{}/{}",
        prefix.trim_end_matches('/'),
        path.trim_matches('/')
    );
    if joined == "/" {
        joined
    } else {
        joined.trim_end_matches('/').to_string()
    }
}

fn applies(prefix: &str, path: &str) -> bool {
    let prefix = prefix.trim_end_matches('/').to_ascii_lowercase();
    let path = path.to_ascii_lowercase();
    path == prefix
        || path
            .strip_prefix(&prefix)
            .is_some_and(|rest| rest.starts_with('/'))
}

// A path and the actions registered on it. The outer router's remaining middleware is
// deliberately absent when its child starts dispatch.
type Before = Vec<(String, Vec<Action>)>;

#[derive(Clone, Copy)]
enum Effect {
    Advance,
    Identity,
    External,
    Stop,
    Handler,
}

fn reaches(chain: &[Effect], signed: bool, external_next: bool) -> bool {
    for step in chain {
        match step {
            Effect::Stop => return false,
            Effect::Identity if !signed => return false,
            Effect::External if !external_next => return false,
            Effect::Handler => return true,
            _ => (),
        }
    }
    false
}

fn dispatch(chain: &[Effect]) -> &'static str {
    if reaches(chain, false, false) {
        "unsigned_reaches"
    } else if !reaches(chain, true, true) {
        "unknown"
    } else if !reaches(chain, false, true) && reaches(chain, true, false) {
        "identity_separates"
    } else {
        "external_separates"
    }
}

fn visit(
    program: &Program,
    object: &str,
    prefix: &str,
    before: &mut Before,
    active: &mut Vec<String>,
    public: &BTreeSet<(String, String)>,
    out: &mut Rollup,
) -> Option<()> {
    if active.len() >= 32 || active.iter().any(|x| x == object) {
        return None;
    }
    active.push(object.into());
    for layer in program.objects.get(object)? {
        out.visits += 1;
        if out.visits > 8192 {
            return None;
        }
        match layer {
            Layer::Middleware(p, actions) => before.push((join(prefix, p), actions.clone())),
            Layer::Mount(p, child) => visit(
                program,
                child,
                &join(prefix, p),
                before,
                active,
                public,
                out,
            )?,
            Layer::Route(method, p, route_actions, handler, source, line) => {
                let path = join(prefix, p);
                // A GET registration serves HEAD on the same path, unless a
                // preceding explicit HEAD route already handled that operation.
                let implicit_head = method == "GET"
                    && !out
                        .routes
                        .contains_key(&("HEAD".to_owned(), path.to_ascii_lowercase()));
                for method in
                    std::iter::once(method.as_str()).chain(implicit_head.then_some("HEAD"))
                {
                    let key = (method.to_owned(), path.to_ascii_lowercase());
                    // Different route objects can shadow one another. Never use a later layer
                    // as an exposed witness when an earlier handler could have consumed the request.
                    if out.routes.contains_key(&key) {
                        return None;
                    }
                    let mut initialized = false;
                    let mut session = false;
                    let mut opaque = BTreeSet::new();
                    let mut uncertain = false;
                    let mut effects = Vec::new();
                    for action in before
                        .iter()
                        .filter(|(scope, _)| applies(scope, &path))
                        .flat_map(|(_, a)| a)
                        .chain(route_actions)
                    {
                        effects.push(match action {
                            Action::Initialize => {
                                initialized = true;
                                Effect::Advance
                            }
                            Action::SessionSetup => {
                                session = true;
                                Effect::Advance
                            }
                            Action::SessionGate(binding) if session => {
                                opaque.insert(("session", binding.clone()));
                                Effect::External
                            }
                            Action::External(name) => {
                                opaque.insert(("middleware", name.clone()));
                                Effect::External
                            }
                            Action::Pass => Effect::Advance,
                            Action::Gate if initialized => Effect::Identity,
                            Action::Deny => Effect::Stop,
                            _ => {
                                uncertain = true;
                                Effect::Stop
                            }
                        });
                    }
                    match handler {
                        Action::Send | Action::WrappedHandlerEntry => effects.push(Effect::Handler),
                        Action::OpaqueHandler if !opaque.is_empty() => {
                            effects.push(Effect::Handler)
                        }
                        _ => uncertain = true,
                    }
                    let behavior = dispatch(&effects);
                    let state = if public.contains(&key) {
                        "public"
                    } else if uncertain || (!program.unread_imports.is_empty() && opaque.is_empty())
                    {
                        "unread"
                    } else {
                        match behavior {
                            "unsigned_reaches" if !session => "exposed",
                            "identity_separates" if !session => "guarded",
                            "external_separates" => "custom",
                            _ => "unread",
                        }
                    };
                    out.dispatch.insert(
                        state,
                        if state == "unread" {
                            "unknown"
                        } else {
                            behavior
                        },
                    );
                    if state != "public" {
                        let trace: String = if state == "unread" {
                            "?".into()
                        } else {
                            effects
                                .iter()
                                .map(|a| match a {
                                    Effect::Advance => 'p',
                                    Effect::Identity => 'i',
                                    Effect::External => 'e',
                                    Effect::Stop => 'd',
                                    Effect::Handler => 'h',
                                })
                                .collect()
                        };
                        if !out.chains.is_empty() {
                            out.chains.push('\n');
                        }
                        out.chains
                            .push_str(&format!("{method}\t{path}\t{source}\t{line}\t{trace}"));
                        if out.chains.len() > 4096 {
                            return None;
                        }
                    }
                    out.routes.insert(key, state);
                    if state != "public" {
                        out.places
                            .entry(state)
                            .or_default()
                            .insert(format!("{method} {path} ({object})"));
                    }
                    if state == "exposed" && out.witness.is_none() {
                        out.witness =
                            Some((method.to_owned(), path.clone(), source.clone(), *line));
                    }
                    if state == "custom" {
                        if session {
                            opaque.insert((
                                "session_setup",
                                "the registered session middleware".to_owned(),
                            ));
                        }
                        let dependencies = program
                            .unread_imports
                            .iter()
                            .cloned()
                            .collect::<Vec<_>>()
                            .join("; ");
                        for (subject, guard) in opaque {
                            let condition = crate::json::canonical(&Value::Arr(vec![
                                Value::Str(subject.into()),
                                Value::Str(guard),
                                Value::Str(format!("{method} {path} at {source}:{line}")),
                                Value::Str(dependencies.clone()),
                            ]));
                            out.guards.insert(String::from_utf8(condition).ok()?);
                        }
                    }
                }
            }
        }
    }
    active.pop();
    Some(())
}

type Witness = (String, String, String, usize);

fn summary(
    snapshot: &Value,
    decl: &Value,
) -> Option<(
    &'static str,
    String,
    String,
    Option<Witness>,
    &'static str,
    String,
)> {
    if field(snapshot, "schema") != Some("assure.express.sources/v1")
        || !matches!(snapshot.get("complete"), Some(Value::Bool(true)))
        || !matches!(decl.get("registrations_complete"), Some(Value::Bool(true)))
    {
        return None;
    }
    let mut files = BTreeMap::new();
    let all = list(snapshot, "files")?;
    if all.len() > 4096 {
        return None;
    }
    for file in all {
        let path = field(file, "path")?;
        let source = field(file, "text")?;
        if path.len() > 512
            || path.split('/').any(|p| matches!(p, "" | "." | ".."))
            || path.chars().any(|c| c.is_control() || c == '\\')
            || files.insert(path, source).is_some()
        {
            return None;
        }
    }
    let mut guards = BTreeSet::new();
    for g in list(decl, "guards")? {
        if field(g, "form") == Some("middleware")
            && field(g, "requires") == Some("identity_present")
        {
            if let Some(name) = field(g, "name")
                && identifier(name)
            {
                let file = match g.get("file") {
                    None => None,
                    Some(v) => Some(v.as_str()?),
                };
                guards.insert((file, name));
            }
        }
    }
    let mut public = BTreeSet::new();
    for route in list(decl, "public_routes")? {
        let path = field(route, "path")?;
        let method = field(route, "method")?;
        if !path.starts_with('/')
            || path.contains("//")
            || !matches!(
                method,
                "GET" | "HEAD" | "POST" | "PUT" | "PATCH" | "DELETE" | "OPTIONS"
            )
        {
            return None;
        }
        public.insert((method.into(), join("", path).to_ascii_lowercase()));
    }
    let inputs = Inputs {
        files,
        declared_guards: guards,
    };
    let mut program = Program::default();
    let mut roots = BTreeSet::new();
    let mut entry_files = BTreeSet::new();
    for app in list(decl, "app_objects")? {
        let kind = field(app, "kind")?;
        if kind == "router" {
            continue;
        }
        if kind != "app" {
            return None;
        }
        let file = field(app, "file")?;
        let name = field(app, "var")?;
        entry_files.insert(file);
        load(&mut program, &inputs, file)?;
        let Some(Binding::RequestObject(key)) = program.modules.get(file)?.get(name) else {
            return None;
        };
        if key != &format!("{file}#app#{name}") {
            return None;
        }
        roots.insert(key.clone());
    }
    if roots.is_empty() {
        return None;
    }
    // An unqualified declaration can select only one lexical imported binding.
    for (file, name) in &inputs.declared_guards {
        if file.is_none()
            && program
                .guard_origins
                .get(*name)
                .is_some_and(|origins| origins.len() > 1)
        {
            return None;
        }
    }
    let mut out = Rollup::default();
    for root in roots {
        out.routes.clear(); // Each declared application has a separate dispatch stack.
        visit(
            &program,
            &root,
            "",
            &mut Vec::new(),
            &mut Vec::new(),
            &public,
            &mut out,
        )?;
    }
    let unread_files: Vec<&str> = inputs
        .files
        .keys()
        .copied()
        .filter(|path| is_source_file(path) && !program.modules.contains_key(*path))
        .collect();
    if !unread_files.is_empty()
        && !out.places.contains_key("exposed")
        && !out.places.contains_key("unread")
        && (out.places.contains_key("custom") || out.places.contains_key("guarded"))
    {
        if let Some(guarded) = out.places.remove("guarded") {
            out.places.entry("custom").or_default().extend(guarded);
        }
        if !out.dispatch.contains_key("custom") {
            if let Some(&d) = out.dispatch.get("guarded") {
                out.dispatch.insert("custom", d);
            }
        }
        let place = entry_files.into_iter().collect::<Vec<_>>().join(", ");
        let condition = crate::json::canonical(&Value::Arr(vec![
            Value::Str("unread_files".into()),
            Value::Str(unread_files.join(", ")),
            Value::Str(place),
            Value::Str(String::new()),
        ]));
        out.guards.insert(String::from_utf8(condition).ok()?);
    }
    for state in ["exposed", "unread", "custom", "guarded"] {
        if let Some(places) = out.places.get(state) {
            let places = places.iter().cloned().collect::<Vec<_>>().join(", ");
            let detail = if state == "custom" {
                format!("[{}]", out.guards.into_iter().collect::<Vec<_>>().join(","))
            } else {
                String::new()
            };
            if places.len() > 2048 || detail.len() > 1024 {
                return None;
            }
            return Some((
                state,
                places,
                detail,
                out.witness,
                out.dispatch[state],
                out.chains,
            ));
        }
    }
    Some((
        "no_case",
        String::new(),
        String::new(),
        None,
        "unknown",
        String::new(),
    ))
}

pub fn make(handed: &Handed) -> Returned {
    let Input::Express {
        sources,
        declaration,
    } = handed.input
    else {
        return Err(Stop);
    };
    let (state, places, detail, witness, dispatch, chains) = summary(sources, declaration)
        .unwrap_or_else(|| {
            (
                "unread",
                String::new(),
                "Incomplete source or unsupported registration structure".into(),
                None,
                "unknown",
                "?".into(),
            )
        });
    let (method, route, source, line) = match witness {
        Some((m, p, f, n)) => (
            Value::Str(m),
            Value::Str(p),
            Value::Str(f),
            Value::Int(n.to_string()),
        ),
        None => (Value::Null, Value::Null, Value::Null, Value::Null),
    };
    Ok(vec![Made {
        kind: "express.guard".into(),
        status: Status::Known,
        values: vec![
            Value::Str(state.into()),
            Value::Str(places),
            Value::Str(detail),
            Value::Str(RULES.into()),
            method,
            route,
            source,
            line,
            Value::Str(dispatch.into()),
            Value::Str(DISPATCH.into()),
            Value::Str(chains),
        ],
    }])
}

#[cfg(test)]
mod tests {
    use super::*;

    const APP: &str = "import express from 'express'; const app=express(); ";
    const REPLY: &str = "(req,res)=>res.send('ok')";
    const DECL: &[u8] = br#"{"registrations_complete":true,"app_objects":[{"kind":"app","file":"app.ts","var":"app"}],"guards":[{"name":"requireUser","form":"middleware","requires":"identity_present"}]}"#;

    fn read(js: &str, extra: &[(&str, &str)]) -> &'static str {
        let mut files = vec![("app.ts", js)];
        files.extend_from_slice(extra);
        let files = files
            .into_iter()
            .map(|(p, s)| {
                Value::Obj(vec![
                    ("path".into(), Value::Str(p.into())),
                    ("text".into(), Value::Str(s.into())),
                ])
            })
            .collect();
        let snapshot = Value::Obj(vec![
            (
                "schema".into(),
                Value::Str("assure.express.sources/v1".into()),
            ),
            ("complete".into(), Value::Bool(true)),
            ("files".into(), Value::Arr(files)),
        ]);
        summary(&snapshot, &crate::json::parse_unique(DECL).unwrap()).map_or("unread", |s| s.0)
    }

    #[test]
    fn an_import_and_a_declared_name_alone_do_not_protect_a_route() {
        let prefix = format!("{APP}import requireUser from 'some-identity-provider'; ");
        assert_eq!(
            read(&format!("{prefix}app.post('/posts',{REPLY});"), &[]),
            "unread"
        );
        assert_eq!(
            read(
                &format!("{prefix}app.post('/posts',requireUser,{REPLY});"),
                &[]
            ),
            "custom"
        );
        assert_eq!(
            read(
                &format!("{APP}app.post('/posts',requireUser,{REPLY});"),
                &[]
            ),
            "unread"
        );
    }

    #[test]
    fn named_jwt_factory_retains_the_external_premise() {
        let pre = format!("{APP}import {{ expressjwt as makeGuard }} from 'express-jwt'; ");
        let options = "{secret:'fixture',algorithms:['HS256']}";
        let route = format!("app.get('/me',requireToken,{REPLY});");
        assert_eq!(
            read(
                &format!("{pre}app.get('/me',makeGuard({options}),{REPLY});"),
                &[]
            ),
            "custom"
        );
        assert_eq!(
            read(
                &format!("{pre}const requireToken=makeGuard({options}); {route}"),
                &[]
            ),
            "custom"
        );
        assert_eq!(
            read(
                &format!("{pre}const requireToken=makeGuard({options}); app.get('/me',{REPLY});"),
                &[]
            ),
            "unread"
        );
        let impostor = pre.replace("'express-jwt'", "'another-provider'");
        assert_eq!(
            read(
                &format!("{impostor}const requireToken=makeGuard({options}); {route}"),
                &[]
            ),
            "unread"
        );
        let optional = "{secret:'fixture',algorithms:['HS256'],credentialsRequired:false}";
        assert_eq!(
            read(
                &format!("{pre}const requireToken=makeGuard({optional}); {route}"),
                &[]
            ),
            "unread"
        );
    }

    #[test]
    fn initialization_and_lexical_binding_gate_the_same_registration() {
        let ok = format!("{APP}app.get('/x',{REPLY});");
        assert_eq!(read(&ok, &[]), "exposed");
        for pre in [
            "throw Error();",
            "process.exit(1);",
            "return;",
            "await setup();",
            "if (flag) return;",
            "export 'use strict';",
        ] {
            assert_eq!(
                read(&format!("{APP}{pre}app.get('/x',{REPLY});"), &[]),
                "unread"
            );
        }
        let left = "import {Router} from 'express';import requireUser from 'first';const r=Router(); r.get('/a',requireUser,(q,s)=>s.end()); export default r;";
        let right = "import {Router} from 'express';import requireUser from 'second';const r=Router(); r.get('/b',requireUser,(q,s)=>s.end()); export default r;";
        let src =
            format!("{APP}import a from './a.ts';import b from './b.ts';app.use(a);app.use(b);");
        assert_eq!(read(&src, &[("a.ts", left), ("b.ts", right)]), "unread");
    }

    #[test]
    fn local_guard_binding_is_checked_when_the_source_is_supplied() {
        let src = format!(
            "{APP}import requireUser from './guard.ts'; app.get('/x',requireUser,{REPLY});"
        );
        assert_eq!(read(&src, &[]), "unread");
        assert_eq!(
            read(&src, &[("guard.ts", "export default (q,r,n)=>n();")]),
            "exposed"
        );
        assert_eq!(
            read(
                &src,
                &[("guard.ts", "export default (q,r,n)=>r.sendStatus(403);")]
            ),
            "unread"
        );
    }

    #[test]
    fn session_restoration_alone_proves_neither_side() {
        let pre = format!(
            "{APP}import session from 'express-session';import passport from 'passport';app.use(session({{secret:'configured',resave:false,saveUninitialized:false}}));app.use(passport.initialize());app.use(passport.session());"
        );
        assert_eq!(
            read(&format!("{pre}app.get('/me',{REPLY});"), &[]),
            "unread"
        );
        let gate = "(q,r,n)=>{if(q.isAuthenticated())return n();return r.sendStatus(401);}";
        assert_eq!(
            read(&format!("{pre}app.get('/me',{gate},{REPLY});"), &[]),
            "unread"
        );
        let identity = "(q,r,n)=>{if(q.session.userId)return n();return r.sendStatus(401);}";
        assert_eq!(
            read(&format!("{pre}app.get('/me',{identity},{REPLY});"), &[]),
            "custom"
        );
        assert_eq!(
            read(&format!("{APP}app.get('/me',{identity},{REPLY});"), &[]),
            "unread"
        );
    }

    #[test]
    fn assigning_a_denial_status_then_calling_next_still_reaches_the_handler() {
        for body in ["r.status(401); return n();", "r.status(403); n();"] {
            let src = format!("{APP}app.get('/x',(q,r,n)=>{{{body}}},{REPLY});");
            assert_eq!(read(&src, &[]), "exposed");
        }
        for body in [
            "r.status(401);",
            "return r.status(401); n();",
            "q.status(401); n();",
            "r.status(401); n('route');",
            "r.status(401).end(); n();",
        ] {
            let src = format!("{APP}app.get('/x',(q,r,n)=>{{{body}}},{REPLY});");
            assert_eq!(read(&src, &[]), "unread", "{body}");
        }
    }

    #[test]
    fn literal_cookie_settings_leave_session_identity_conditional() {
        let source = |cookie: &str, middleware: &str| {
            format!(
                "{APP}import session from 'express-session';\
                 app.use(session({{secret:'configured',resave:false,saveUninitialized:false,cookie:{{{cookie}}}}}));\
                 app.get('/me',{middleware}{REPLY});"
            )
        };
        let identity = "(q,r,n)=>{if(!q.session.userId)return r.sendStatus(401);return n();},";
        let cookie = "httpOnly:true,secure:true,sameSite:'lax'";
        assert_eq!(read(&source(cookie, identity), &[]), "custom");
        assert_eq!(read(&source(cookie, ""), &[]), "unread");
        for ambiguous in [
            "httpOnly:true,secure:true,secure:false",
            "httpOnly:true,secure:dynamic",
            "httpOnly:true,['secure']:true",
            "httpOnly:true,...options",
            "httpOnly:true,sameSite:unknown()",
        ] {
            assert_eq!(
                read(&source(ambiguous, identity), &[]),
                "unread",
                "{ambiguous}"
            );
        }
    }

    #[test]
    fn visible_wrapper_must_forward_the_decision() {
        let pre = format!("{APP}import actualGuard from 'provider'; ");
        let route = format!("app.get('/me',requireUser,{REPLY});");
        assert_eq!(
            read(
                &format!(
                    "{pre}function requireUser(q,r,n){{ return actualGuard(q,r,n); }}
{route}"
                ),
                &[]
            ),
            "custom"
        );
        assert_eq!(
            read(
                &format!(
                    "{pre}function requireUser(q,r,n){{ return n(); }}
{route}"
                ),
                &[]
            ),
            "unread"
        );
    }

    #[test]
    fn typescript_callbacks_keep_the_same_request_effects() {
        let types = "import type {Request, Response, NextFunction} from 'express';";
        let init = "import passport from 'passport';app.use(passport.initialize());";
        let gate = "function requireUser(q: Request, r: Response, n: NextFunction) {
            if(q.isAuthenticated())return n();return r.sendStatus(401);
        }";
        let reply = "(q: Request,r: Response): Response=>r.sendStatus(204)";
        let route = format!("app.get('/fixture',requireUser,{reply});");
        assert_eq!(
            read(&format!("{APP}{types}{init}{gate}\n{route}"), &[]),
            "guarded"
        );
        assert_eq!(
            read(
                &format!(
                    "{APP}{types}import actualGuard from 'provider';
                    const requireUser=(q: Request,r: Response,n: NextFunction): void=>
                        actualGuard(q,r,n);{route}"
                ),
                &[]
            ),
            "custom"
        );
        assert_eq!(
            read(
                &format!("{APP}{types}app.get('/fixture',Request,{reply});"),
                &[]
            ),
            "unread"
        );
        let local_gate = "module.exports = function(q: Request, r: Response, n: NextFunction) {
            if(q.isAuthenticated())return n();return r.sendStatus(401);
        };";
        let entry = format!("{APP}{init}import requireUser from './gate.cts';{route}");
        assert_eq!(
            read(&entry, &[("gate.cts", &format!("{types}{local_gate}"))]),
            "guarded"
        );
        let js_entry = format!("{APP}{init}import requireUser from './gate.cjs';{route}");
        assert_eq!(read(&js_entry, &[("gate.cjs", local_gate)]), "unread");
    }

    #[test]
    fn explicit_types_can_share_the_runtime_express_import() {
        let route = "const app=express();app.get('/x',(q: Request,r: Response)=>r.end());";
        for (specifiers, expected) in [
            ("type Request,type Response,type NextFunction", "exposed"),
            ("type Request,RuntimeValue", "unread"),
            ("type Response,type Response", "unread"),
        ] {
            let source = format!("import express,{{{specifiers}}} from 'express';{route}");
            assert_eq!(read(&source, &[]), expected);
        }
    }

    #[test]
    fn typescript_callbacks_refuse_unread_signatures() {
        for reply in [
            "(q: Request,r: Response=other)=>r.sendStatus(204)",
            "(q: Request,r?: Response)=>r.sendStatus(204)",
            "(q: Request,q: Response)=>q.sendStatus(204)",
            "(q: Request,r: Response): Other=>r.sendStatus(204)",
            "(q: Request,r: Response,n: NextFunction,extra)=>r.sendStatus(204)",
            "(q: Request,r: Response,n: NextFunction)=>notNext(q,r,n)",
        ] {
            assert_eq!(
                read(&format!("{APP}app.get('/fixture',{reply});"), &[]),
                "unread"
            );
        }
        assert_eq!(
            read(
                &format!(
                    "{APP}import type {{ Request }} from './missing.ts';app.get('/fixture',{REPLY});"
                ),
                &[]
            ),
            "unread"
        );
    }

    #[test]
    fn opaque_handler_after_reachable_middleware() {
        let start = format!(
            "{APP}import requireUser from 'some-identity-provider'; import handler from 'actions'; "
        );
        assert_eq!(
            read(&format!("{start}app.get('/me',requireUser,handler);"), &[]),
            "custom"
        );
        assert_eq!(
            read(&format!("{start}app.get('/me',handler);"), &[]),
            "unread"
        );
        assert_eq!(
            read(&format!("{start}app.get('/me',requireUser,missing);"), &[]),
            "unread"
        );
    }

    #[test]
    fn inline_commonjs_router_factory_is_read_only_for_the_pinned_shape() {
        let registration = format!("r.get('/draft',{REPLY}); app.use('/studio',r);");
        let read_factory = |factory, suffix| {
            let js = format!(
                "const app=require('express')(); const r={factory}; {registration}{suffix}"
            );
            read(&js, &[("package.json", r#"{"type":"commonjs"}"#)])
        };
        assert_eq!(read_factory("require('express').Router()", ""), "exposed");
        assert_eq!(
            read_factory("require('local-factory').Router()", ""),
            "unread"
        );
        assert_eq!(
            read_factory("require('express').Router({mergeParams:true})", ""),
            "unread"
        );
        assert_eq!(
            read_factory(
                "require('express').Router()",
                "function require(req,res,next){return next();}"
            ),
            "unread"
        );
    }

    const ASYNC_FACTORY: &str =
        "const wrap=(handler)=>(q,r,n)=>\nPromise.resolve(handler(q,r,n)).catch(n);";
    const WRAPPED_REPLY: &str = "wrap(async (q,r)=>r.sendStatus(204))";

    #[test]
    fn a_local_async_factory_can_establish_only_terminal_callback_entry() {
        assert_eq!(
            read(
                &format!("{APP}{ASYNC_FACTORY}app.get('/x',{WRAPPED_REPLY});"),
                &[]
            ),
            "exposed"
        );
        let init = "import passport from 'passport';app.use(passport.initialize());";
        let gate = "(q,r,n)=>{if(!q.isAuthenticated())return r.sendStatus(401);return n();}";
        assert_eq!(
            read(
                &format!("{APP}{init}{ASYNC_FACTORY}app.get('/x',{gate},{WRAPPED_REPLY});"),
                &[]
            ),
            "guarded"
        );
        assert_eq!(
            read(
                &format!("{APP}{ASYNC_FACTORY}app.get('/x',{WRAPPED_REPLY},{REPLY});"),
                &[]
            ),
            "unread"
        );
        assert_eq!(
            read(
                &format!("{APP}{ASYNC_FACTORY}app.use({WRAPPED_REPLY});app.get('/x',{REPLY});"),
                &[]
            ),
            "unread"
        );
    }

    #[test]
    fn changed_async_factories_and_unsupported_inline_callbacks_are_unread() {
        for factory in [
            "import wrap from 'some-factory';".to_owned(),
            ASYNC_FACTORY.replace("(q,r,n)=>", "(q,r,n,e)=>"),
            ASYNC_FACTORY.replace("(q,r,n)=>", "(handler,r,n)=>"),
            ASYNC_FACTORY.replace("handler(q,r,n)", "handler(r,q,n)"),
            ASYNC_FACTORY.replace("catch(n)", "catch(r)"),
            ASYNC_FACTORY.replace("=>\nPromise", "=>boot()\nPromise"),
            format!("{ASYNC_FACTORY}const Promise=(q,r)=>r.end();"),
            format!("{ASYNC_FACTORY}const wrap=(q,r)=>r.end();"),
        ] {
            assert_eq!(
                read(
                    &format!("{APP}{factory}app.get('/x',{WRAPPED_REPLY});"),
                    &[]
                ),
                "unread",
                "{factory}"
            );
        }
        for reply in [
            "wrap((q,r)=>r.end())",
            "wrap(async\n(q,r)=>r.end())",
            "wrap(async /* line\nbreak */(q,r)=>r.end())",
            "wrap(async (q,r,n)=>n())",
            "wrap(async (q,r)=>{const original=r; original.end();})",
            "wrap(async (q,r)=>{throw err;})",
            "wrap(async (q,r)=>r.end(), other)",
        ] {
            assert_eq!(
                read(&format!("{APP}{ASYNC_FACTORY}app.get('/x',{reply});"), &[]),
                "unread",
                "{reply}"
            );
        }
        assert_eq!(
            read(
                &format!("{APP}app.get('/x',{WRAPPED_REPLY});{ASYNC_FACTORY}"),
                &[]
            ),
            "unread"
        );
        assert_eq!(
            read(
                &format!(
                    "{APP}{ASYNC_FACTORY}app.get('/x',{WRAPPED_REPLY});app.get('/x',{REPLY});"
                ),
                &[]
            ),
            "unread"
        );
    }

    #[test]
    fn prefix_mount_order_and_router_fallthrough_are_preserved() {
        let root = format!("{APP}import r from './routes.ts'; ");
        let router = "import {Router} from 'express'; import requireUser from 'identity-package'; const r=Router(); r.use(requireUser); export default r;";
        let files = &[("routes.ts", router)];
        assert_eq!(
            read(
                &format!("{root}app.use('/v1',r); app.get('/v1/me',{REPLY});"),
                files
            ),
            "custom"
        );
        assert_eq!(
            read(
                &format!("{root}app.get('/v1/me',{REPLY}); app.use('/v1',r);"),
                files
            ),
            "unread"
        );
        assert_eq!(
            read(
                &format!("{root}app.use('/v1',r); app.get('/v10/me',{REPLY});"),
                files
            ),
            "unread"
        );
        assert_eq!(
            read(&format!("{root}app.get('/v1/me',{REPLY});"), files),
            "unread"
        );
    }

    #[test]
    fn unsupported_release_or_early_exit_never_decides() {
        let route = format!("{APP}app.get('/x',{REPLY});");
        assert_eq!(
            read(
                &route,
                &[("package.json", r#"{"dependencies":{"express":"^5.1.0"}}"#)]
            ),
            "exposed"
        );
        assert_eq!(
            read(
                &route,
                &[("package.json", r#"{"dependencies":{"express":"3.21.2"}}"#)]
            ),
            "unread"
        );
        for manifest in [
            r#"{"dependencies":{"express":"^4.22.3"}}"#,
            r#"{"dependencies":{"express":"5.3.0"}}"#,
            r#"{"dependencies":{"router":"~2.3.0"}}"#,
            r#"{"dependencies":{"passport":"^0.6.0"}}"#,
        ] {
            assert_eq!(read(&route, &[("package.json", manifest)]), "unread");
        }
        for lock in [
            r#"{"packages":{"node_modules/router":{"version":"2.2.1"}}}"#,
            r#"{"packages":{"node_modules/x/node_modules/passport":{"version":"0.6.0"}}}"#,
            r#"{"dependencies":{"x":{"version":"1.0.0","dependencies":{"express":{"version":"4.22.3"}}}}}"#,
        ] {
            assert_eq!(read(&route, &[("package-lock.json", lock)]), "unread");
        }
        assert_eq!(
            read(&format!("{APP}if (false) app.get('/x',{REPLY});"), &[]),
            "unread"
        );
        assert_eq!(
            read(
                &format!("{APP}app.get('/x',(q,r,n)=>r.sendStatus(401),{REPLY});"),
                &[]
            ),
            "unread"
        );
    }

    #[test]
    fn explicit_guard_requires_both_arms_and_an_initialized_predicate() {
        let init = "import passport from 'passport';app.use(passport.initialize());";
        let guard = "(q,r,n)=>{if(!q.isAuthenticated()){return r.sendStatus(401);}return n();}";
        assert_eq!(
            read(&format!("{APP}{init}app.get('/x',{guard},{REPLY});"), &[]),
            "guarded"
        );
        assert_eq!(
            read(&format!("{APP}app.get('/x',{guard},{REPLY});"), &[]),
            "unread"
        );
        assert_eq!(
            read(
                &format!(
                    "{APP}{init}app.get('/x',(q,r,n)=>{{if(q.isAuthenticated()) n();n();}},{REPLY});"
                ),
                &[]
            ),
            "unread"
        );
    }

    #[test]
    fn unread_submitted_source_file_requires_named_assumption_instead_of_plain_guarded() {
        let init = "import passport from 'passport';app.use(passport.initialize());";
        let guard = "(q,r,n)=>{if(!q.isAuthenticated()){return r.sendStatus(401);}return n();}";
        let guarded_app = format!("{APP}{init}app.get('/x',{guard},{REPLY});");
        let extra = &[("routes/extra.ts", "export function mount(a){ a.get('/open', (q,r)=>r.send('ok')); }")];
        assert_eq!(read(&guarded_app, &[]), "guarded");
        assert_eq!(read(&guarded_app, extra), "custom");
        // Non-source manifest files alone stay plain guarded
        assert_eq!(read(&guarded_app, &[("package.json", r#"{"dependencies":{"express":"^5.1.0"}}"#)]), "guarded");
        // An exposed route in the loaded closure stays exposed even beside an unread source file
        assert_eq!(read(&format!("{APP}app.get('/x',{REPLY});"), extra), "exposed");
    }
}
