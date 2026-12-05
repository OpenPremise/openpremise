//! The maker of the CENSUS OF SINKS (`flask.machinery`, `flask.sink`, `flask.route_reach`): what in the files sent
//! replaces, adds to or alters the machinery a guard rests on, read in EVERY file sent whichever route reaches it,
//! and the declaration's member `machinery`. It writes facts; the word a rule writes on them, the footing word and
//! the floor an account sets are not this maker's.
//!
//! THE MACHINERY, five parts, as the pinned name table `flask-name-table.json` gives each name (made by program from
//! the release's class bodies: a name the request's path from the WSGI entry calls, instantiates or iterates to call,
//! or a method that writes one): `session` (M1), `pre_view` (M2), `routing` (M3), `wrapping` (M4), `signal` (M5).
//!
//! THE NAMES COME FROM THE TABLE ALONE: a name is read as a sink only where the handed table names it. Where the
//! table is not handed no sink is read by name (no narrower set stands in for it): only the registrations on the
//! application or a blueprint of the files sent are read, as below, and every route's `footing_exception` reads null
//! under `flask.name_table_absent`.
//!
//! SINKS READ BY NAME, on ANY receiver (a name, an alias, `current_app`, the `Flask` class, a call's result, an
//! attribute chain), in ANY file sent: a store of a table name (`store`); a def or class-body binding of one in a
//! class of the input (`definition`); a call of one (`call`), or of a mutating method on one (`mutation`); a
//! decorator naming one (`registration`); a `setattr` whose name is computed (`reflective_store`); the name as a
//! text literal (`literal`); a registrar loaded and not called (`captured`). Each sink names its table name and its
//! receiver (`application`, `blueprint`, `flask_name`, `library_object`, `own_object`).
//!
//! A PATH CLASS's SUBCLASS: the table's `path_classes` (made by program from the release's class bodies, each class
//! by its file and line) are the classes the request's path runs through: the application and blueprint classes,
//! the two contexts, the request and response, the map, its adapter and its rule, the session interface and the
//! sessions, and the JSON provider, each with the names its body and its release bases define or bind and the
//! qualified names it is imported by. A class of the input whose written base resolves to one of them, and whose
//! own body defines or binds ANY name that class defines, is a sink of that class at the binding (`definition`, the
//! name's part on the table, else the class's; `e5_not_read`; `what` `subclass of <class>`), whether the name is a
//! table name or not; a name on the table's `subclass_allowed` for that class, each footed to the release by file
//! and line, is none. A base that resolves to a class of the input is not followed.
//!
//! EVERY OCCURRENCE OF A TABLE NAME IS READ, wherever it stands and whatever its receiver (a name, a chain, a
//! call's result, a subscript). It is a form read here as known (a registration on the application or a blueprint,
//! a def or class-body binding, a store the exceptions classify, a call or mutating method by name, a captured
//! registrar); or one of the table's closed READ LISTS (`read_lists`, each footed to the release by file and line:
//! a call of one of the name's reading methods, an item read used as a value); or it is not read, `e5_not_read`
//! for every route: the value bound, passed, returned, compared or put in a container (`captured`), any method on
//! it or below it not on its read list and any step below it (`mutation`), anything stored into or deleted from it
//! or below it that no form above read (`store`).
//!
//! A STORE ONTO ANYTHING THE APPLICATION DID NOT WRITE, object-blind, in every file sent: an attribute store, a
//! `setattr` or an item store whose RECEIVER's root resolves to a module, or to a class or function of a module, that
//! is no file of the input (a library's, a builtin), or does not resolve (unbound, not handed, or a root that is no
//! name), is `e5_not_read` for every route, whatever name it stores (`form` `store`, `machinery` `none` where the
//! name is no table name, `library` the receiver's top-level module where it resolves). A store on an object the
//! input's own code made (an instance of a class of the input, a local value, a parameter) is not this rule's; nor
//! is a store of the application's configuration (a receiver through `config`) or of the signing key, which stays a
//! fact as before; nor one onto Flask's own `g` or `session`, whose stores the hooks' reading reads.
//!
//! THE RECEIVER MATTERS ONLY WHERE A REGISTRATION IS READ AS A FACT: a hook or route registration on the
//! application or on a Blueprint of the files sent is read as before; one on an object of a library is
//! `registration_unread`, no route of the application, `e5_not_read`, and the listing reads `not_closed`; on any
//! other receiver it withholds. `get` is a registrar only as a decorator or as a call whose result is called: a
//! plain call of `get` is no sink. Reading by name decides only what withholds, never what credits. A sink whose value is one name
//! or class that resolves (in the files sent or to a library's) is `change_read`; a conditional, a call's result
//! or anything else is `change_not_read`.
//!
//! THE EXCEPTIONS: `e1_session` the session interface or session class set to anything but Flask's own;
//! `e2a_credential_key` a hook, error handler or signal receiver whose code writes a declared credential key, read
//! by the key's text on any receiver (an item store, an `update` keyword, a `setdefault` first text), for every
//! route; `e2b_guard_value` the guard-tested `g` attribute set from anything but the declared credential, or a
//! library call that sets it (`login_user`), scoped to a blueprint's own hook's blueprint; a hook that sets every
//! value from the declared credential, or empty, is a fact; a def of the input the hook calls is followed one
//! level, deeper is `e5_not_read`, and so is a computed key on the session or the session handed to a call;
//! `e3_wsgi_wrapped` the WSGI callable wrapped by anything not on the wrappers' table (`wrappers-table.json`,
//! footed by file and line; the release is the `version` of the declaration's `libraries` item `{name, version,
//! lock_locator}` named `werkzeug`, a bare name stating none; a release not stated or not listed is E3, and ProxyFix where the application routes by
//! host or a guard tests address, scheme or host), DispatcherMiddleware and its kin handed the application among
//! them; `e3b_request_response` the request or response class set to a class of the input; `e4_library_session` a
//! hand-out to a library on the session libraries' table, the receiver imported from another module of the input
//! or a call's result included; `e5_not_read` every other sink of the table; `e6_view_replaced` a routing sink whose
//! literal endpoint or URL equals a credited route's ("replaces the view of {endpoint}", "registers again the URL
//! {url}"), scoped to that route, a text that is not one literal being E5. A store of the session-signing key or of
//! a session cookie key is no table name: it opens nothing, and its value enters no fact of this maker.
//!
//! THE CREDITED ROUTES E6 compares with are the route maker's own, by the registration it reads (`registrations`):
//! the routes the application registers by its own decorators, those of each blueprint of the input registered on
//! it (the endpoint `<blueprint>.<view>`), and those registered on the parameter of each def the factory hands it to;
//! a credited route is one whose guard reads true. A store into the view table (`<receiver>.view_functions["<text>"]
//! = <name>`) is E6 where the text is a credited route's endpoint, and `e5_not_read` otherwise, whatever its
//! receiver or key: a store the arm cannot tie to a credited endpoint is no `none`.
//!
//! A ROUTE's BLUEPRINT is the one its registration names: the read registrations serving its `at`, each on the
//! application, on a blueprint of the input registered on it, or on the parameter of a def the factory hands it to,
//! by the binding the route maker reads, never by its URL. One owner tells it; a route of no read registration (the
//! static rule) is the application's. Where two owners serve one `at`, or the blueprint has no name the census holds,
//! the route names none, and every sink scoped to a blueprint is read against it as `e5_not_read`, never left out.
//!
//! `flask.machinery`, one fact: the declaration's member (`as_sent`, `absent`, `other`); `census` `read`,
//! `application_not_read` (the application object not read: every sink is still read by name, and withholds) or
//! `files_not_read` (a file sent and not accepted: never read, never closed, the files named in `files_not_read`);
//! the libraries handed the application or registered on it; three counts; the `listing`; whether the name table
//! was handed. `flask.route_reach`, one fact a route: `reach_closes` `no` where the route maker wrote an opener of
//! the reach rule on any route or a file sent was not accepted, else `yes`; the route's `blueprint`; and THE ROUTE's
//! FOOTING, three operands: `footing_reach` `not` where the route maker wrote the reach rule's opener on this route
//! (`reach_opener`), else `closes`; `footing_key` the declaration's member `machinery` as read (`as_sent`, `absent`,
//! `other`); `footing_exception` `none`, or the first sink by file, line and column whose exception is not `none` and
//! that the route stands under (of the application's scope; of its blueprint's, by the route's blueprint; of the
//! route's own, E6, by the URL it registers again or the endpoint whose view it replaces), written `<exception> at
//! <the sink's at>`. Each of the three reads null where the census did not read (a file sent and not accepted, under
//! the file's word; the application object not read, under `flask.constructor_not_read`), one gap of the route's
//! fact an operand.

use super::*;

const MACHINERY: &str = "flask.machinery";
const SINK: &str = "flask.sink";
const ROUTE_REACH: &str = "flask.route_reach";
const FACTORY_EXT_COND: &str = "flask.factory_extension_condition";
/// The pinned table of libraries that replace the session's machinery (laid empty in the tree).
const SESSION_LIBRARIES: &str = "session-libraries-table.json";
/// Flask's own session interface.
const OWN_INTERFACE: [&str; 2] = ["flask.sessions.SecureCookieSessionInterface", "flask.sessions.SessionInterface"];

/// The registering names of M2, and whether a blueprint's is application-wide.
const HOOKS: [(&str, bool); 17] = [
    ("before_request", false),
    ("after_request", false),
    ("teardown_request", false),
    ("teardown_appcontext", false),
    ("errorhandler", false),
    ("register_error_handler", false),
    ("url_value_preprocessor", false),
    ("url_defaults", false),
    ("before_app_request", true),
    ("after_app_request", true),
    ("teardown_app_request", true),
    ("app_errorhandler", true),
    ("app_url_value_preprocessor", true),
    ("app_url_defaults", true),
    ("before_first_request", false),
    ("context_processor", false),
    ("app_context_processor", true),
];
/// The registering names of M3.
const ROUTES: [&str; 9] = ["route", "get", "post", "put", "delete", "patch", "add_url_rule", "endpoint", "register_blueprint"];
/// A sink found, before it is written.
struct Found {
    path: String,
    line: i64,
    col: i64,
    part: &'static str,
    form: &'static str,
    class: &'static str,
    exception: &'static str,
    value: String,
    blueprint: Option<String>,
    library: String,
    name: String,
    receiver: &'static str,
    what: String,
    route_scope: bool,
}

pub(in crate::flask) fn make(given: &Handed) -> Returned {
    let scope = RuntimeScope::from_handed(given);
    make_scoped(given, &scope)
}

pub(super) fn make_scoped(given: &Handed, scope: &RuntimeScope) -> Returned {
    let p = input(given.input)?;
    let kinds = given.kinds;
    let x = Facts::runtime(given, scope)?;
    for (k, ops) in READS {
        x.knows(k, ops)?;
    }
    x.knows("syn.definition", &["line", "end_line", "opens"])?;
    x.knows("syn.class_base", &["path", "node", "class", "is_keyword"])?;
    x.knows("syn.dynamic_site", &["form", "line", "col"])?;
    x.knows("flask.route", &["at", "decorator_guard", "inbody_guard", "reach_opener"])?;
    x.knows("pysyn.conditional_expression", &["path", "line", "col"])?;
    // the kinds' forms, held before anything is written
    finish(kinds, vec![machinery_draft("absent", "read", "", 0, 0, 0, "closed", "", "absent")])?;
    finish(kinds, vec![route_reach_draft("", "yes", "", Value::Null, Value::Null, Value::Null)])?;
    let has_factory_ext_kind = kinds.files.iter().flat_map(|f| f.kinds.iter()).any(|k| k.id == FACTORY_EXT_COND);
    if has_factory_ext_kind {
        finish(kinds, vec![factory_ext_draft("none_needed", "")])?;
    }
    let decl = declaration(p)?;
    let stated = match json::get(&decl, "machinery") {
        None => "absent",
        Some(Value::Str(s)) if s == "as_sent" => "as_sent",
        Some(_) => "other",
    };
    let names = name_table(p);
    let name_table_word = if names.is_some() { "handed" } else { "absent" };
    let table_handed = names.is_some();
    // THE NAMES COME FROM THE TABLE ALONE: where it is not handed no sink is read by name, and every route's
    // `footing_exception` reads null under `flask.name_table_absent`
    let names: BTreeMap<String, String> = names.unwrap_or_default();
    let path_classes = path_classes(p);
    // THE REACH RULE as the route maker read it: the opener it wrote on a route, or none
    let off_list = x.of("flask.route").iter().any(|(_, r)| x.s(r, "reach_opener").is_some_and(|o| !o.is_empty()));
    // E5: a file in the runtime scope is not accepted (any outcome but a tree): no `read`, no `closes`.
    let mut unread_files: Vec<String> = x
        .of("syn.file_outcome")
        .iter()
        .filter(|(_, f)| file_word(x.s(f, "outcome")).is_some())
        .map(|(_, f)| x.s(f, "path").unwrap_or("").to_string())
        .collect();
    unread_files.sort();
    unread_files.dedup();
    let files_word = unread_files.join(", ");
    let reach = if off_list || !unread_files.is_empty() { "no" } else { "yes" };

    let mut site_of = BTreeMap::new();
    for (_, bs) in x.of("syn.binding_site") {
        if let Some(r) = x.s(bs, "reference") {
            site_of.insert(r, *bs);
        }
    }
    let mut callee = BTreeMap::new();
    for (_, r) in x.of("syn.reference") {
        if x.s(r, "context") != Some("load") {
            continue;
        }
        if let (Some(path), Some(l), Some(c), Some(d)) = (x.s(r, "path"), x.i(r, "line"), x.i(r, "col"), x.s(r, "dotted")) {
            callee.entry((path.to_string(), l, c, d.to_string())).or_insert(*r);
        }
    }
    let mut args_of: BTreeMap<&str, Vec<&Made>> = BTreeMap::new();
    for (_, a) in x.of("syn.call_argument") {
        if let Some(cid) = x.s(a, "call") {
            args_of.entry(cid).or_default().push(*a);
        }
    }
    let rid_of = x.of("syn.reference").iter().map(|(i, f)| (*f as *const Made as usize, i.clone())).collect();
    let mut cx = Ctx { x, site_of, callee, args_of, app: None, rid_of };
    let mut factory_cond_state: &'static str = "none_needed";
    let mut factory_stated_calls: String = String::new();
    let mut factory_cond_malformed = factory::parse_ext_call_conditions(&decl).is_err();
    let mut factory_direct_regs: Vec<(String, Vec<String>, Option<String>, String, i64)> = Vec::new();
    let mut factory_direct_by_cid: BTreeMap<String, (String, Option<String>, String)> = BTreeMap::new();
    let app_read = match application(&cx, p, &decl) {
        Ok(a) => {
            cx.app = Some(a);
            let a = cx.app.as_ref().ok_or(Stop)?;
            // THE FACTORY's TARGETS & B(3) CONDITION STATE, as the route maker reads them
            let targets = if a.factory.is_some() {
                let setup = setup::analyze(&cx, p);
                let fa = factory::analyze_factory(&cx, p, &decl, a, setup.factory_setup_call.as_deref());
                factory_cond_state = fa.condition_state;
                factory_stated_calls = fa.stated_calls;
                factory_cond_malformed = fa.conditions_malformed;
                for dr in fa.direct_regs {
                    let ep = dr.endpoint.or_else(|| cx.x.s(dr.def, "name").map(str::to_string));
                    let vq = qualified_def(&cx, dr.def).unwrap_or_else(|| cx.x.s(dr.def, "name").unwrap_or("").to_string());
                    factory_direct_by_cid.insert(dr.call_id, (dr.rule.clone(), ep.clone(), vq));
                    factory_direct_regs.push((dr.rule, dr.methods, ep, dr.path, dr.line));
                }
                fa.targets
            } else {
                module_blueprint_targets(&cx, a, &mut Vec::new())
            };
            cx.app.as_mut().ok_or(Stop)?.targets = targets;
            true
        }
        // the application object not read: the census still reads every file BY NAME; nothing on a receiver is
        // read as the application's, so every sink withholds
        Err(_) => false,
    };
    let cx = cx;
    let x = &cx.x;
    let rid_of = |r: &Made| -> Option<&str> { cx.rid_of.get(&(r as *const Made as usize)).map(String::as_str) };
    let scratch = session_libraries(p);
    let wrappers = wrappers_table(p);
    let werkzeug_release = declared_release(&decl, "werkzeug");
    let keys = credential_keys(&decl);
    let g_attrs = guard_g_attrs(&decl);
    let guard_reads_place = guard_tests_place(&cx, &decl);
    let host_routing = routes_by_host(&cx);
    let bps = blueprints(&cx);
    let mut found: Vec<Found> = Vec::new();
    let mut lib_values: BTreeSet<String> = BTreeSet::new();
    let mut listing_open = false;

    // the credited routes: a route the route maker wrote whose guard reads true, by its URL
    let mut credited_urls: BTreeSet<String> = BTreeSet::new();
    for (_, r) in x.of("flask.route") {
        let guarded = x.b(r, "decorator_guard") == Some(true) || x.b(r, "inbody_guard") == Some(true);
        if guarded && let Some(at) = x.s(r, "at") && let Some((_, url)) = at.split_once(' ') {
            credited_urls.insert(url.to_string());
        }
    }

    // the receiver of a registering decorator, call or store: the application (or a factory helper's app parameter),
    // a blueprint, or none
    let is_app_holder = |rid: &str, r: &Made| -> bool {
        cx.is_app_ref(rid, r)
            || cx.app.as_ref().is_some_and(|a| a.targets.iter().any(|t| t.owner.is_some() && cx.names_target(rid, t)))
    };
    let receiver = |rid: &str, r: &Made| -> Option<Option<String>> {
        if is_app_holder(rid, r) {
            return Some(None);
        }
        blueprint_of(&cx, &bps, rid, r).map(Some)
    };
    // the receiver's word, for a sink read by name
    let receiver_word = |rid: &str, r: &Made| -> &'static str {
        if is_app_holder(rid, r) {
            return "application";
        }
        if blueprint_of(&cx, &bps, rid, r).is_some() {
            return "blueprint";
        }
        if cx.site(rid).and_then(|bs| x.s(bs, "target")) == Some("outside_input") {
            let n = cx.resolved(rid, r).unwrap_or_default();
            let top = n.split('.').next().unwrap_or("");
            return if top == "flask" || top == "werkzeug" { "flask_name" } else { "library_object" };
        }
        "own_object"
    };
    let hook_word = |v: Option<&Made>| -> &'static str {
        match v {
            None => "none",
            Some(def) => match hook_reads(&cx, def, &keys, &g_attrs, 1) {
                HookRead::Fact => "none",
                HookRead::Key => "e2a_credential_key",
                HookRead::Guard => "e2b_guard_value",
                HookRead::NotRead => "e5_not_read",
            },
        }
    };

    // A STORE ONTO ANYTHING THE APPLICATION DID NOT WRITE: the receiver's root resolves to a module, or to a name of a
    // module, that is no file of the input (a library's, a builtin), or does not resolve (unbound, not handed, or a
    // root that is no name); never Flask's own `g` and `session`, whose stores the hooks' reading reads
    let foreign = |rid: &str, r: &Made| -> bool {
        if x.s(r, "root_form").is_some_and(|f| f != "name") {
            return true;
        }
        let Some(bs) = cx.site(rid) else { return true };
        match x.s(bs, "target") {
            Some("binding_in_input") | Some("module_in_input") | Some("attribute_or_submodule") => false,
            Some("outside_input") | Some("builtin_name") => {
                let q = x.s(bs, "qualified").unwrap_or("");
                !OWN_DATA.contains(&q)
            }
            _ => true,
        }
    };
    // a store of the application's configuration (a receiver through `config`) or of the signing key stays a fact
    let config_store = |r: &Made| -> bool {
        let d = x.s(r, "dotted").unwrap_or("");
        let parts: Vec<&str> = d.split('.').collect();
        let recv = if x.s(r, "form") == Some("attribute_chain") { &parts[..parts.len().saturating_sub(1)] } else { &parts[..] };
        recv.iter().skip(1).any(|p| *p == "config") || (x.s(r, "form") == Some("attribute_chain") && parts.last() == Some(&"secret_key"))
    };

    // the routes the application registers by decorator: (url, endpoint, place) of each
    let mut own_routes: Vec<(String, String, String, i64)> = Vec::new();
    for (_, d) in x.of("syn.decorator") {
        let (Some(path), Some(line), Some(col), Some(dotted)) = (x.s(d, "path"), x.i(d, "line"), x.i(d, "col"), x.s(d, "dotted")) else {
            continue;
        };
        let last = x.s(d, "last").unwrap_or("");
        if !matches!(last, "route" | "get" | "post" | "put" | "delete" | "patch") || x.i(d, "parts") != Some(2) {
            continue;
        }
        let Some(&r) = cx.callee.get(&(path.to_string(), line, col, dotted.to_string())) else { continue };
        let Some(rid) = rid_of(r) else {
            continue;
        };
        if !cx.is_app_ref(rid, r) {
            continue;
        }
        let def = x.s(d, "definition").and_then(|i| x.by_id(i));
        let Some((cid, _)) = x.of("syn.call").iter().find(|(_, c)| x.s(c, "path") == Some(path) && x.i(c, "line") == Some(line) && x.i(c, "col").is_some_and(|c| c >= col) && x.s(c, "dotted") == Some(dotted)) else { continue };
        let args = cx.args(cid);
        let url = args.iter().find(|a| x.i(a, "position") == Some(0) && x.s(a, "keyword").is_none()).and_then(|a| cx.str_arg(a));
        let ep = args.iter().find(|a| x.s(a, "keyword") == Some("endpoint")).and_then(|a| cx.str_arg(a)).or_else(|| def.and_then(|v| x.s(v, "name")).map(str::to_string));
        if let (Some(u), Some(e)) = (url, ep) {
            own_routes.push((u, e, path.to_string(), line));
        }
    }
    for (url, _, ep, path, line) in &factory_direct_regs {
        if let Some(e) = ep {
            own_routes.push((url.clone(), e.clone(), path.clone(), *line));
        }
    }
    // THE CREDITED ROUTES' REGISTRATIONS, read as the route maker reads them: the routes the application registers
    // by its own decorators, by factory add_url_rule/route(...)(fn), those of each blueprint of the input registered on
    // it, and those registered on the parameter of each def the factory hands it to; each with the `at`s it serves
    // and its endpoint
    let mut regs = registrations(&cx, &bps);
    for (url, methods, ep, _, _) in &factory_direct_regs {
        let mut ats: Vec<String> = methods.iter().map(|m| format!("{m} {url}")).collect();
        if methods.iter().any(|m| m == "GET") && !methods.iter().any(|m| m == "HEAD") {
            ats.push(format!("HEAD {url}"));
        }
        if !methods.iter().any(|m| m == "OPTIONS") {
            ats.push(format!("OPTIONS {url}"));
        }
        regs.push(RegRead { ats, url: url.clone(), endpoint: ep.clone(), owner: Owner::App });
    }
    let guarded_ats: BTreeSet<&str> = x
        .of("flask.route")
        .iter()
        .filter(|(_, r)| x.b(r, "decorator_guard") == Some(true) || x.b(r, "inbody_guard") == Some(true))
        .filter_map(|(_, r)| x.s(r, "at"))
        .collect();
    let mut credited_eps: BTreeSet<String> = own_routes.iter().filter(|(u, _, _, _)| credited_urls.contains(u)).map(|(_, e, _, _)| e.clone()).collect();
    for g in &regs {
        if let Some(ep) = &g.endpoint
            && g.ats.iter().any(|a| guarded_ats.contains(a.as_str()))
        {
            credited_eps.insert(ep.clone());
        }
    }
    // E6 by endpoint and by URL: Some(phrase) where it equals a credited route's and the place is not that route's own
    let e6_endpoint = |ep: &str| -> Option<String> { credited_eps.contains(ep).then(|| format!("replaces the view of {ep}")) };
    let e6_url = |url: &str, path: &str, line: i64| -> Option<String> {
        let own = own_routes.iter().any(|(u, _, p, l)| u == url && p == path && *l == line);
        (credited_urls.contains(url) && !own).then(|| format!("registers again the URL {url}"))
    };

    // DECORATORS
    for (_, d) in x.of("syn.decorator") {
        let (Some(path), Some(line), Some(col), Some(dotted)) = (x.s(d, "path"), x.i(d, "line"), x.i(d, "col"), x.s(d, "dotted")) else {
            continue;
        };
        let last = x.s(d, "last").unwrap_or("");
        let Some(&r) = cx.callee.get(&(path.to_string(), line, col, dotted.to_string())) else { continue };
        let Some(rid) = rid_of(r) else {
            continue;
        };
        let def = x.s(d, "definition").and_then(|i| x.by_id(i));
        let value = def.and_then(|v| qualified_def(&cx, v)).unwrap_or_default();
        let dcall = || x.of("syn.call").iter().find(|(_, c)| x.s(c, "path") == Some(path) && x.i(c, "line") == Some(line) && x.s(c, "dotted") == Some(dotted)).map(|(i, _)| i.as_str());
        let first_text = || dcall().and_then(|cid| cx.args(cid).into_iter().find(|a| x.i(a, "position") == Some(0) && x.s(a, "keyword").is_none())).map(|a| cx.str_arg(a));
        if app_read && x.i(d, "parts") == Some(2) {
            if let Some(bp) = receiver(rid, r) {
                if let Some((_, wide)) = HOOKS.iter().find(|(n, _)| *n == last) {
                    let w = hook_word(def);
                    // E2a outlives the request: every route; E2b on a blueprint's own hook: its routes
                    let blueprint = if *wide || w == "e2a_credential_key" { None } else { bp };
                    let mut f = sink(path, line, col, "pre_view", "registration", true, w, value, blueprint, "");
                    f.name = last.to_string();
                    f.receiver = if bp_some(&f.blueprint) { "blueprint" } else { "application" };
                    found.push(f);
                } else if ROUTES.contains(&last) {
                    let mut f = sink(path, line, col, "routing", "registration", true, "none", value, bp.clone(), "");
                    f.name = last.to_string();
                    f.receiver = if bp.is_some() { "blueprint" } else { "application" };
                    if last == "endpoint" {
                        match first_text() {
                            Some(Some(ep)) => {
                                if let Some(w) = e6_endpoint(&ep) {
                                    f.exception = "e6_view_replaced";
                                    f.what = w;
                                    f.route_scope = true;
                                }
                            }
                            _ => f.exception = "e5_not_read",
                        }
                    } else if bp.is_none() {
                        match first_text() {
                            Some(Some(url)) => {
                                if let Some(w) = e6_url(&url, path, line) {
                                    f.exception = "e6_view_replaced";
                                    f.what = w;
                                    f.route_scope = true;
                                }
                            }
                            Some(None) => f.exception = "e5_not_read",
                            None => {}
                        }
                    }
                    found.push(f);
                }
                continue;
            }
        }
        // a signal's receiver: @<signal>.connect or @<signal>.connect_via(...)
        if (last == "connect" || last == "connect_via") && is_signal(&cx, rid, r) {
            let mut f = sink(path, line, col, "signal", "registration", true, hook_word(def), value, None, "");
            f.name = last.to_string();
            f.receiver = "flask_name";
            found.push(f);
            continue;
        }
        // BY NAME: a decorator naming a table name on any other receiver
        if x.i(d, "parts").is_some_and(|n| n >= 2) && let Some(part) = names.get(last) {
            let rw = receiver_word(rid, r);
            let registrar = HOOKS.iter().any(|(n, _)| *n == last) || ROUTES.contains(&last);
            let mut f = sink(path, line, col, part_word(part), "registration", true, "e5_not_read", value, None, "");
            f.name = last.to_string();
            f.receiver = rw;
            if registrar && rw == "library_object" {
                // a registration on an object not built in the files sent: no route of the application, and what it
                // adds is not read; the listing is not closed
                f.class = "registration_unread";
                listing_open = true;
            } else if HOOKS.iter().any(|(n, _)| *n == last) {
                let w = hook_word(def);
                if w != "none" {
                    f.exception = w;
                }
            }
            found.push(f);
        }
    }

    // CALLS: registrations, signal connections, reflective stores and hand-outs; a decorator's own call
    // (`@app.route(...)`, `@app.errorhandler(404)`) is read with its decorator above, not here, save for what it is
    // handed
    let decorator_calls: BTreeSet<(&str, i64, i64)> = x
        .of("syn.decorator")
        .iter()
        .filter(|(_, d)| x.b(d, "is_call") == Some(true))
        .filter_map(|(_, d)| Some((x.s(d, "path")?, x.i(d, "line")?, x.i(d, "col")?)))
        .collect();
    // a call whose result is called (`thing.get("/x")(view)`): another call at its place whose callee is a call
    let called_again_places: BTreeSet<(&str, i64, i64)> = x
        .of("syn.call")
        .iter()
        .filter(|(_, k)| x.s(k, "callee_form") == Some("call"))
        .filter_map(|(_, k)| Some((x.s(k, "path")?, x.i(k, "line")?, x.i(k, "col")?)))
        .collect();
    let called_again = |path: &str, line: i64, col: i64| -> bool {
        called_again_places.contains(&(path, line, col))
    };
    let mut call_at: BTreeMap<(&str, i64, i64), &str> = BTreeMap::new();
    for (kcid, k) in x.of("syn.call") {
        if let (Some(kp), Some(kl), Some(kc)) = (x.s(k, "path"), x.i(k, "line"), x.i(k, "col")) {
            call_at.entry((kp, kl, kc)).or_insert(kcid.as_str());
        }
    }
    for (cid, c) in x.of("syn.call") {
        let (Some(path), Some(line), Some(col)) = (x.s(c, "path"), x.i(c, "line"), x.i(c, "col")) else { continue };
        let in_decorator = decorator_calls.contains(&(path, line, col));
        let dotted = x.s(c, "dotted").unwrap_or("");
        let last = x.s(c, "attr").or_else(|| dotted.rsplit('.').next()).unwrap_or("");
        let callee_ref = cx.callee_of(c);
        let args = cx.args(cid);
        let arg_at = |pos: i64, kw: &str| -> Option<&Made> {
            args.iter().copied().find(|a| x.s(a, "keyword") == Some(kw)).or_else(|| {
                args.iter().copied().find(|a| x.i(a, "position") == Some(pos) && x.s(a, "keyword").is_none())
            })
        };
        let text_at = |pos: i64, kw: &str| -> Option<Option<String>> { arg_at(pos, kw).map(|a| cx.str_arg(a)) };
        if !in_decorator {
            if app_read
                && let Some((rid, r)) = callee_ref
                && x.i(r, "parts") == Some(2)
                && let Some(bp) = receiver(rid, r)
            {
                let hook = HOOKS.iter().find(|(n, _)| *n == last);
                if hook.is_some() || ROUTES.contains(&last) {
                    if let Some((url, ep, vq)) = factory_direct_by_cid.get(cid) {
                        let mut f = sink(path, line, col, "routing", "call", true, "none", vq.clone(), bp.clone(), "");
                        f.name = last.to_string();
                        f.receiver = if bp.is_some() { "blueprint" } else { "application" };
                        if let Some(w) = e6_url(url, path, line).or_else(|| {
                            let own = own_routes.iter().any(|(u, _, p, l)| u == url && p == path && *l == line);
                            (!own).then(|| ep.as_deref().and_then(e6_endpoint)).flatten()
                        }) {
                            f.exception = "e6_view_replaced";
                            f.what = w;
                            f.route_scope = true;
                        }
                        found.push(f);
                        continue;
                    }
                    let (pos, kw) = match last {
                        "add_url_rule" => (2, "view_func"),
                        "register_error_handler" => (1, "f"),
                        "register_blueprint" => (0, "blueprint"),
                        _ => (0, "f"),
                    };
                    let Some(a) = arg_at(pos, kw) else {
                        continue;
                    };
                    let (read, value, def) = argument_value(&cx, a, &bps);
                    if read && def.is_none() && !value.starts_with("blueprint ") {
                        // a library's value registered on the application: its library is listed
                        lib_values.insert(value.split('.').next().unwrap_or("").to_string());
                    }
                    let part = if hook.is_some() { "pre_view" } else { "routing" };
                    let w = if hook.is_some() { hook_word(def) } else { "none" };
                    let blueprint = match hook {
                        Some((_, true)) => None,
                        _ if w == "e2a_credential_key" => None,
                        _ => bp.clone(),
                    };
                    let exception = if !read { "e5_not_read" } else { w };
                    let mut f = sink(path, line, col, part, "call", read, exception, value, blueprint, "");
                    f.name = last.to_string();
                    f.receiver = if bp.is_some() { "blueprint" } else { "application" };
                    if last == "add_url_rule" && f.exception == "none" {
                        match (text_at(0, "rule"), text_at(1, "endpoint")) {
                            (Some(Some(url)), ep) => {
                                let ep = match ep {
                                    Some(Some(e)) => Some(e),
                                    Some(None) => None,
                                    None => def.and_then(|v| x.s(v, "name")).map(str::to_string),
                                };
                                if let Some(w) = e6_url(&url, path, line).or_else(|| {
                                    let own = own_routes.iter().any(|(u, _, p, l)| u == &url && p == path && *l == line);
                                    (!own).then(|| ep.as_deref().and_then(e6_endpoint)).flatten()
                                }) {
                                    f.exception = "e6_view_replaced";
                                    f.what = w;
                                    f.route_scope = true;
                                }
                            }
                            _ => f.exception = "e5_not_read",
                        }
                    }
                    found.push(f);
                    continue;
                }
            }
            if (last == "connect" || last == "connect_via")
                && let Some((rid, r)) = callee_ref
                && is_signal(&cx, rid, r)
            {
                if let Some(a) = arg_at(0, "receiver") {
                    let (read, value, def) = argument_value(&cx, a, &bps);
                    let w = hook_word(def);
                    let exception = if !read { "e5_not_read" } else { w };
                    let mut f = sink(path, line, col, "signal", "call", read, exception, value, None, "");
                    f.name = last.to_string();
                    f.receiver = "flask_name";
                    found.push(f);
                }
                continue;
            }
            // a reflective store: setattr with a name that is not a literal text, on ANY receiver
            if dotted == "setattr" && callee_ref.is_some_and(|(rid, _)| cx.site(rid).and_then(|bs| x.s(bs, "target")) == Some("builtin_name")) {
                let name_literal = arg_at(1, "").and_then(|a| cx.str_arg(a));
                let target = arg_at(0, "");
                let resolves = target.and_then(|a| arg_ref(&cx, a)).is_some();
                // the receiver of no file of the input, or not resolved: E5 whatever name it stores
                let onto_foreign = match target.and_then(|a| arg_ref(&cx, a)) {
                    Some((trid, tr)) => foreign(trid, tr) && !config_store(tr),
                    None => true,
                };
                match name_literal {
                    Some(name) => {
                        if let Some(part) = names.get(&name) {
                            let mut f = sink(path, line, col, part_word(part), "store", false, "e5_not_read", String::new(), None, "");
                            f.name = name.clone();
                            f.receiver = "own_object";
                            found.push(f);
                        } else if onto_foreign {
                            let (rw, lib) = match target.and_then(|a| arg_ref(&cx, a)) {
                                Some((trid, tr)) => (receiver_word(trid, tr), foreign_library(&cx, trid, tr)),
                                None => ("own_object", String::new()),
                            };
                            let mut f = sink(path, line, col, "none", "store", false, "e5_not_read", String::new(), None, &lib);
                            f.name = name.clone();
                            f.receiver = rw;
                            found.push(f);
                        }
                    }
                    None => {
                        let mut f = sink(path, line, col, "none", "reflective_store", false, "e5_not_read", String::new(), None, "");
                        if !resolves {
                            f.class = "reflective_unresolved";
                        }
                        f.receiver = "own_object";
                        found.push(f);
                    }
                }
                continue;
            }
            // BY NAME: a call of a table name, or of a mutating method on one, on any receiver
            let (rw, parts) = match callee_ref {
                Some((rid, r)) => (receiver_word(rid, r), dotted.split('.').collect::<Vec<_>>()),
                None => ("own_object", Vec::new()),
            };
            let has_receiver = parts.len() >= 2 || x.s(c, "callee_form") == Some("attribute");
            let prev = if parts.len() >= 2 { parts[parts.len() - 2] } else { "" };
            if has_receiver && MUTATORS.contains(&last) && let Some(part) = names.get(prev) {
                let mut f = sink(path, line, col, part_word(part), "mutation", false, "e5_not_read", String::new(), None, "");
                f.name = prev.to_string();
                f.receiver = rw;
                if prev == "view_functions" {
                    // the endpoints written: an update's keywords, a setdefault's or __setitem__'s first text
                    let eps: Vec<Option<String>> = if last == "update" {
                        args.iter().map(|a| x.s(a, "keyword").map(str::to_string)).collect()
                    } else {
                        vec![text_at(0, "").flatten()]
                    };
                    if let Some(w) = eps.iter().flatten().find_map(|e| e6_endpoint(e)) {
                        f.exception = "e6_view_replaced";
                        f.what = w;
                        f.route_scope = true;
                    }
                }
                if prev == "url_map" && last == "add" {
                    // the Rule handed: its first text
                    if let Some(a) = arg_at(0, "")
                        && let (Some(ap), Some(al), Some(ac)) = (x.s(a, "path"), x.i(a, "line"), x.i(a, "col"))
                        && let Some(&rcid) = call_at.get(&(ap, al, ac))
                        && let Some(Some(url)) = cx.args(rcid).into_iter().find(|b| x.i(b, "position") == Some(0) && x.s(b, "keyword").is_none()).map(|b| cx.str_arg(b))
                        && let Some(w) = e6_url(&url, path, line)
                    {
                        f.exception = "e6_view_replaced";
                        f.what = w;
                        f.route_scope = true;
                    }
                }
                found.push(f);
            } else if has_receiver && let Some(part) = names.get(last) && (last != "get" || called_again(path, line, col)) {
                let registrar = HOOKS.iter().any(|(n, _)| *n == last) || ROUTES.contains(&last);
                let mut f = sink(path, line, col, part_word(part), "call", false, "e5_not_read", String::new(), None, "");
                f.name = last.to_string();
                f.receiver = rw;
                if registrar && rw == "library_object" {
                    // what it adds is no route of the application, and is not read
                    f.class = "registration_unread";
                    listing_open = true;
                } else if HOOKS.iter().any(|(n, _)| *n == last)
                    && let Some(a) = arg_at(0, "f")
                {
                    let (read, value, def) = argument_value(&cx, a, &bps);
                    if read {
                        f.class = "change_read";
                        f.value = value;
                        let w = hook_word(def);
                        if w != "none" {
                            f.exception = w;
                        }
                    }
                }
                found.push(f);
            }
        }
        // a hand-out: the application, the session or a Flask module as an argument of a call outside the files
        // sent (read inside a decorator's own call too)
        let handed = args.iter().any(|a| arg_ref(&cx, a).is_some_and(|(rid, r)| x.i(r, "parts") == Some(1) && protected_ref(&cx, rid, r)));
        if handed {
            if let Some(w) = werkzeug_wrapper(&cx, c) {
                // DispatcherMiddleware and its kin: what wraps the application (M4)
                let (exception, value) = wrapper_word(&w, &wrappers, werkzeug_release.as_deref(), host_routing, guard_reads_place);
                let mut f = sink(path, line, col, "wrapping", "hand_out", true, exception, value, None, "");
                f.class = "handed_out";
                f.name = "wsgi_app".to_string();
                f.receiver = "flask_name";
                found.push(f);
            } else if let Some(lib) = library_of_call(&cx, c, cid) {
                let e4 = scratch.iter().any(|l| *l == lib);
                let mut f = sink(path, line, col, "none", "hand_out", true, if e4 { "e4_library_session" } else { "none" }, String::new(), None, &lib);
                f.class = "handed_out";
                f.receiver = "library_object";
                found.push(f);
            }
        }
    }

    // Reading the stock selected endpoint in the verified literal exemption never
    // captures a registrar. Restrict this read to the independently parsed hook.
    let mut endpoint_reads = BTreeSet::new();
    if app_read && x.knows("flask.route", &["operative_gate"]).is_ok() {
        for (_, decorator) in x.of("syn.decorator") {
            if x.s(decorator, "last") != Some("before_request") || x.b(decorator, "is_call") != Some(false)
                || (cx.decorator_on_app(decorator).is_none() && cx.decorator_on_target(decorator).is_none()) {
                continue;
            }
            let Some(id) = x.s(decorator, "definition") else { continue };
            if x.of("syn.decorator").iter().filter(|(_, d)| x.s(d, "definition") == Some(id)).count() != 1 {
                continue;
            }
            if let Some(gate) = x.by_id(id).and_then(|def| super::operative_gate::read(&cx, p, def, true))
                && let Some((line, col)) = gate.endpoint_reference {
                endpoint_reads.insert((gate.path, line, col));
            }
        }
    }
    let known_endpoint_read = |rid: &str, r: &Made, path: &str, line: i64, col: i64| {
        !endpoint_reads.is_empty() && x.s(r, "context") == Some("load")
            && cx.resolved(rid, r).as_deref() == Some("flask.request.endpoint")
            && endpoint_reads.contains(&(path.to_owned(), line, col))
    };
    // STORES of table names, on any receiver, and stores through `__dict__`; a captured registrar
    let call_places: BTreeSet<(&str, i64, i64, &str)> =
        x.of("syn.call").iter().filter_map(|(_, c)| Some((x.s(c, "path")?, x.i(c, "line")?, x.i(c, "col")?, x.s(c, "dotted")?))).collect();
    let decorator_places: BTreeSet<(&str, i64, &str)> =
        x.of("syn.decorator").iter().filter_map(|(_, d)| Some((x.s(d, "path")?, x.i(d, "line")?, x.s(d, "dotted")?))).collect();
    for (rid, r) in x.of("syn.reference") {
        let ctx = x.s(r, "context").unwrap_or("load");
        let (Some(path), Some(line), Some(col), Some(dotted)) = (x.s(r, "path"), x.i(r, "line"), x.i(r, "col"), x.s(r, "dotted")) else {
            continue;
        };
        if known_endpoint_read(rid, r, path, line, col) {
            continue;
        }
        let parts: Vec<&str> = dotted.split('.').collect();
        // an attribute or item store onto a receiver of no file of the input, or one that does not resolve, by no
        // table name: E5 for every route, whatever name it stores
        let store_form = matches!(x.s(r, "form"), Some("attribute_chain") | Some("subscript_on_chain") | Some("other_root"));
        let table_named = parts.iter().skip(1).any(|n| names.contains_key(*n));
        if ctx != "load" && store_form && !table_named && !parts.contains(&"__dict__") && foreign(rid, r) && !config_store(r) {
            let mut f = sink(path, line, col, "none", "store", false, "e5_not_read", String::new(), None, &foreign_library(&cx, rid, r));
            f.name = if x.s(r, "form") == Some("subscript_on_chain") {
                x.s(r, "key_str").unwrap_or("").to_string()
            } else {
                x.s(r, "last").unwrap_or("").to_string()
            };
            f.receiver = receiver_word(rid, r);
            found.push(f);
            continue;
        }
        if parts.len() < 2 {
            continue;
        }
        if ctx == "load" {
            // a registrar loaded and not called: captured (`reg = app.before_request`)
            let last = parts[parts.len() - 1];
            let registrar = HOOKS.iter().any(|(n, _)| *n == last) || ROUTES.contains(&last);
            if registrar && last != "get" && names.contains_key(last) && x.s(r, "parent_role") != Some("func") {
                let called = call_places.contains(&(path, line, col, dotted));
                let decorated = decorator_places.contains(&(path, line, dotted));
                if !called && !decorated {
                    let mut f = sink(path, line, col, part_word(&names[last]), "captured", false, "e5_not_read", String::new(), None, "");
                    f.name = last.to_string();
                    f.receiver = receiver_word(rid, r);
                    found.push(f);
                }
            }
            continue;
        }
        if parts.contains(&"__dict__") {
            if receiver(rid, r).is_some() || protected_ref(&cx, rid, r) {
                found.push(sink(path, line, col, "none", "reflective_store", false, "e5_not_read", String::new(), None, ""));
            }
            continue;
        }
        let Some(name) = parts[1..].iter().find(|n| names.contains_key(**n)).copied() else { continue };
        let part = part_word(&names[name]);
        let rw = receiver_word(rid, r);
        let bp = if app_read { receiver(rid, r).flatten() } else { None };
        let (read, value) = store_value(&cx, r);
        // a conditional on the right of the store: its value is no one name
        let end_col = x.i(r, "end_col").unwrap_or(col);
        let conditional = x.of("pysyn.conditional_expression").iter().any(|(_, k)| x.s(k, "path") == Some(path) && x.i(k, "line") == Some(line) && x.i(k, "col").is_some_and(|c| c > end_col));
        let (read, value) = if conditional { (false, String::new()) } else { (read, value) };
        // the WSGI callable stored as a werkzeug wrapper: read only where the wrapper's own first argument is that same
        // receiver's `wsgi_app` and nothing else; a wrapper of anything else is not read
        let (read, value) =
            if name == "wsgi_app" && read && value.starts_with("werkzeug.") && !wraps_own_callable(&cx, r) { (false, String::new()) } else { (read, value) };
        let mut f = sink(path, line, col, part, "store", read, "e5_not_read", value.clone(), bp, "");
        f.name = name.to_string();
        f.receiver = rw;
        f.exception = store_exception(name, read, &value, &cx, &wrappers, werkzeug_release.as_deref(), host_routing, guard_reads_place);
        if name == "view_functions" && read {
            match x.s(r, "key_str") {
                // the arm's default is not read: a store into the view table that no credited endpoint ties is no
                // `none`, whatever its receiver
                Some(ep) => {
                    if let Some(w) = e6_endpoint(ep) {
                        f.exception = "e6_view_replaced";
                        f.what = w;
                        f.route_scope = true;
                    } else {
                        f.exception = "e5_not_read";
                    }
                }
                None => f.exception = "e5_not_read",
            }
        }
        if name == "wsgi_app" && value.starts_with("werkzeug.") {
            f.what = wrapper_what(&value, werkzeug_release.as_deref());
        }
        // a table name stored onto what the application did not write: never `none`
        if f.exception == "none" && foreign(rid, r) && !config_store(r) {
            f.exception = "e5_not_read";
        }
        found.push(f);
    }

    // THE OCCURRENCE RULE: every occurrence of a table name, on any receiver (a name, a chain, a call's result, a
    // subscript), is read. It is a form read above as known (a registration, a call or a mutating method by name, a
    // store the exceptions classify, a captured registrar), a form of the table's closed READ LISTS (a call of one of
    // the name's reading methods, an item read used as a value), or it is not read: `e5_not_read` for every route.
    // `get` is a registrar only as a decorator or as a call whose result is called; it is no occurrence of its own.
    let read_lists = read_lists(p);
    let store_places: BTreeSet<(String, i64, String)> = x
        .of("syn.reference")
        .iter()
        .filter(|(_, r)| x.s(r, "context").is_some_and(|c| c != "load"))
        .filter_map(|(_, r)| Some((x.s(r, "path")?.to_string(), x.i(r, "line")?, x.s(r, "last")?.to_string())))
        .collect();
    let known_places: BTreeSet<(String, i64, i64)> = found.iter().map(|f| (f.path.clone(), f.line, f.col)).collect();
    for (rid, r) in x.of("syn.reference") {
        let ctx = x.s(r, "context").unwrap_or("load");
        let (Some(path), Some(line), Some(col)) = (x.s(r, "path"), x.i(r, "line"), x.i(r, "col")) else { continue };
        if known_endpoint_read(rid, r, path, line, col) {
            continue;
        }
        let dotted = x.s(r, "dotted").unwrap_or("");
        // the parts after the receiver: a chain's own; a receiver that is no chain of names gives its last part only
        let occ: Vec<&str> = if dotted.is_empty() { vec!["", x.s(r, "last").unwrap_or("")] } else { dotted.split('.').collect() };
        let Some(idx) = (1..occ.len()).find(|i| occ[*i] != "get" && names.contains_key(occ[*i])) else { continue };
        let name = occ[idx];
        let part = part_word(&names[name]);
        let enc = x.s(r, "parent_role").and_then(|e| x.by_id(e));
        let role = enc.and_then(|e| x.s(e, "role")).unwrap_or("");
        let above = enc.and_then(|e| x.s(e, "ancestor_class")).unwrap_or("");
        let rw = if dotted.is_empty() { "own_object" } else { receiver_word(rid, r) };
        if ctx != "load" {
            // stored into or deleted from it or below it, where no form above read the place
            if !known_places.contains(&(path.to_string(), line, col)) {
                let mut f = sink(path, line, col, part, "store", false, "e5_not_read", String::new(), None, "");
                f.name = name.to_string();
                f.receiver = rw;
                found.push(f);
            }
            continue;
        }
        // an inner part of a longer chain is read with the chain
        if above == "Attribute" && role == "value" {
            continue;
        }
        // the load of a name a store on its line stores (the wrapper's argument): the store reads it
        if store_places.contains(&(path.to_string(), line, name.to_string())) {
            continue;
        }
        let (lists_methods, item_read) = read_lists.get(name).map(|(m, i)| (Some(m), *i)).unwrap_or((None, false));
        let last_index = occ.len() - 1;
        let form: &'static str = if idx == last_index {
            let registrar = HOOKS.iter().any(|(n, _)| *n == name) || ROUTES.contains(&name);
            if role == "func" || registrar || decorator_places.contains(&(path, line, dotted)) {
                // a call by name, a registration or a captured registrar: read above
                continue;
            }
            if x.s(r, "form") == Some("subscript_on_chain") || (above == "Subscript" && role == "value") {
                if item_read {
                    continue;
                }
                "mutation"
            } else {
                // the value bound, passed, returned, compared or put in a container
                "captured"
            }
        } else {
            let next = occ[idx + 1];
            if idx + 1 == last_index && role == "func" {
                if lists_methods.is_some_and(|m| m.contains(next)) || MUTATORS.contains(&next) || (part == "signal" && (next == "connect" || next == "connect_via")) {
                    // a reading method of the list; a mutating method, read above
                    continue;
                }
            }
            // a method not on the read list, or a step below the name
            "mutation"
        };
        if known_places.contains(&(path.to_string(), line, col)) {
            continue;
        }
        let mut f = sink(path, line, col, part, form, false, "e5_not_read", String::new(), None, "");
        f.name = name.to_string();
        f.receiver = rw;
        found.push(f);
    }

    let mut node_place: BTreeMap<(&str, i64), (i64, i64)> = BTreeMap::new();
    for (_, n) in x.of("syn.node") {
        if let (Some(np), Some(nn)) = (x.s(n, "path"), x.i(n, "node")) {
            node_place.entry((np, nn)).or_insert((x.i(n, "line").unwrap_or(0), x.i(n, "col").unwrap_or(0)));
        }
    }
    let mut ref_at: BTreeMap<(&str, i64), (&str, &Made)> = BTreeMap::new();
    for (rid, r) in x.of("syn.reference") {
        if let (Some(rp), Some(rn)) = (x.s(r, "path"), x.i(r, "node")) {
            ref_at.entry((rp, rn)).or_insert((rid.as_str(), *r));
        }
    }

    // BY NAME: a def or class-body binding of a table name in a class of the input
    for (_, b) in x.of("syn.binding") {
        let (Some(name), Some(scope)) = (x.s(b, "name"), x.s(b, "scope")) else { continue };
        let Some(part) = names.get(name) else { continue };
        if !x.by_id(scope).is_some_and(|sc| x.s(sc, "scope_kind") == Some("class")) {
            continue;
        }
        let (Some(path), Some(node)) = (x.s(b, "path"), x.i(b, "node")) else { continue };
        let place = node_place.get(&(path, node)).copied();
        let (line, col) = place.unwrap_or((0, 0));
        let construct = x.s(b, "construct").unwrap_or("");
        let def_form = construct == "def" || construct == "class" || construct.contains("def");
        let mut f = sink(path, line, col, part_word(part), "definition", false, "e5_not_read", String::new(), None, "");
        f.name = name.to_string();
        f.receiver = "own_object";
        if !def_form {
            // a class-body store: its value read as a store's
            let (read, value) = class_store_value(&cx, path, line);
            f.class = if read { "change_read" } else { "change_not_read" };
            f.value = value.clone();
            f.exception = store_exception(name, read, &value, &cx, &wrappers, werkzeug_release.as_deref(), host_routing, guard_reads_place);
            if f.exception == "none" {
                f.exception = "e5_not_read";
            }
        }
        found.push(f);
    }

    // A PATH CLASS's SUBCLASS: a class of the input whose written base (no keyword) resolves to one of the table's
    // path classes (`path_classes`, by one of its aliases), and whose own body defines or binds any name that class
    // defines (its body or a base of the release's, as the table lists it), is a sink of that class at the binding:
    // the name's part on the table, else the class's, `definition`, `e5_not_read`; a name on the table's
    // `subclass_allowed` for that class, each footed to the release by file and line, is none
    for (_, cb) in x.of("syn.class_base") {
        if path_classes.is_empty() || x.b(cb, "is_keyword") != Some(false) {
            continue;
        }
        let (Some(path), Some(node), Some(class)) = (x.s(cb, "path"), x.i(cb, "node"), x.s(cb, "class")) else { continue };
        let base_ref = ref_at.get(&(path, node)).copied();
        let Some(q) = base_ref.and_then(|(rid, r)| cx.resolved(rid, r)) else { continue };
        let Some(pc) = path_classes.iter().find(|c| c.aliases.contains(&q)) else { continue };
        let Some(scope) = x.by_id(class).and_then(|d| x.s(d, "opens")) else { continue };
        for (_, b) in x.of("syn.binding") {
            let (Some(name), Some(bpath), Some(bnode)) = (x.s(b, "name"), x.s(b, "path"), x.i(b, "node")) else { continue };
            if x.s(b, "scope") != Some(scope) || !pc.names.contains(name) || pc.allowed.contains(name) {
                continue;
            }
            let place = node_place.get(&(bpath, bnode)).copied();
            let (line, col) = place.unwrap_or((0, 0));
            let part = names.get(name).map(String::as_str).unwrap_or(pc.part.as_str());
            let mut f = sink(bpath, line, col, part_word(part), "definition", false, "e5_not_read", String::new(), None, "");
            f.name = name.to_string();
            f.receiver = "own_object";
            f.what = format!("subclass of {}", pc.class);
            found.push(f);
        }
    }

    // Collect container literal IDs passed as `methods=[...]` to a `route`/`add_url_rule` call,
    // so HTTP method literals like `"get"` inside `methods=["get"]` are not flagged as attribute-name literals.
    let methods_containers: BTreeSet<&str> = x
        .of("syn.call_argument")
        .iter()
        .filter(|(_, a)| {
            x.s(a, "keyword") == Some("methods")
                && x.s(a, "form") == Some("container_literal")
                && x.s(a, "call")
                    .and_then(|cid| x.by_id(cid))
                    .is_some_and(|c| {
                        let m = x.s(c, "attr").or_else(|| x.s(c, "dotted").and_then(|d| d.rsplit('.').next()));
                        matches!(m, Some("route") | Some("add_url_rule"))
                    })
        })
        .filter_map(|(_, a)| x.s(a, "literal"))
        .collect();

    // BY NAME: the name as a text literal
    for (_, l) in x.of("syn.literal") {
        if x.s(l, "literal_type") != Some("str") {
            continue;
        }
        if x.s(l, "parent").is_some_and(|p| methods_containers.contains(p)) {
            continue;
        }
        let Some(v) = x.s(l, "value_str") else { continue };
        let Some(part) = names.get(v) else { continue };
        let (Some(path), Some(line), Some(col)) = (x.s(l, "path"), x.i(l, "line"), x.i(l, "col")) else { continue };
        let mut f = sink(path, line, col, part_word(part), "literal", false, "e5_not_read", String::new(), None, "");
        f.name = v.to_string();
        f.receiver = "own_object";
        found.push(f);
    }

    // the facts: one a sink (two sinks at one place and form are one), and the application's
    let mut seen = BTreeSet::new();
    let mut libraries: BTreeSet<String> = lib_values.into_iter().filter(|l| !l.is_empty() && l != "flask" && l != "werkzeug").collect();
    let (mut exceptions, mut not_read, mut unresolved) = (0i64, 0i64, 0i64);
    let mut out: Vec<Draft> = Vec::new();
    // THE BLUEPRINT OF EACH ROUTE, from its registration: whose the read registrations serving its `at` are; one
    // owner tells it, none is the application's (a route of no read registration, as the static rule's), and two
    // owners or a blueprint with no name the census holds tell none
    let mut owners: BTreeMap<&str, BTreeSet<&Owner>> = BTreeMap::new();
    for g in &regs {
        for a in &g.ats {
            owners.entry(a.as_str()).or_default().insert(&g.owner);
        }
    }
    // the endpoints of the routes the application registers by decorator, by URL: where an E6 sink names one
    // and of every credited route's registration (a blueprint's by `<blueprint>.<endpoint>`)
    let mut url_of_ep: BTreeMap<&str, &str> = own_routes.iter().map(|(u, e, _, _)| (e.as_str(), u.as_str())).collect();
    for g in &regs {
        if let Some(ep) = &g.endpoint {
            url_of_ep.entry(ep.as_str()).or_insert(g.url.as_str());
        }
    }
    // each sink once, by its place and form, in the order of its place: the first one with an exception that a route
    // stands under is that route's footing
    let mut placed: Vec<&Found> = Vec::new();
    {
        let mut once = BTreeSet::new();
        for f in &found {
            if once.insert(format!("{}:{}:{} {} {}", f.path, f.line, f.col, f.part, f.form)) {
                placed.push(f);
            }
        }
    }
    placed.sort_by(|a, b| (&a.path, a.line, a.col, a.part, a.form).cmp(&(&b.path, b.line, b.col, b.part, b.form)));
    let census_read = unread_files.is_empty() && app_read;
    let mut gap_drafts: Vec<GapDraft> = Vec::new();
    for (_, rt) in x.of("flask.route") {
        let Some(at) = x.s(rt, "at") else { continue };
        let (blueprint, told) = match owners.get(at).map(|o| o.iter().collect::<Vec<_>>()).as_deref() {
            None => (String::new(), true),
            Some([Owner::App]) => (String::new(), true),
            Some([Owner::Blueprint(b)]) => (b.clone(), true),
            Some(_) => (String::new(), false),
        };
        let url = at.split_once(' ').map(|(_, u)| u).unwrap_or("");
        let fact = crate::trunk::step::fact_id(kinds, ROUTE_REACH, &[Value::Str(at.to_string())])?;
        let (fr, fk, fe) = if census_read {
            let opened = x.s(rt, "reach_opener").is_some_and(|o| !o.is_empty());
            // a route whose blueprint is not told reads every sink scoped to a blueprint as not read, never leaves one out
            let untold = |f: &Found| !told && !f.route_scope && f.blueprint.is_some();
            let first = placed.iter().find(|f| {
                untold(f)
                    || (f.exception != "none"
                        && if f.route_scope {
                            f.what.strip_prefix("registers again the URL ").is_some_and(|u| u == url)
                                || f.what.strip_prefix("replaces the view of ").and_then(|e| url_of_ep.get(e)).is_some_and(|u| *u == url)
                        } else {
                            match &f.blueprint {
                                Some(b) => *b == blueprint,
                                None => true,
                            }
                        })
            });
            let fe = if !table_handed {
                gap_drafts.push(GapDraft { name: None, word: Word::NameTableAbsent, withholds: ROUTE_REACH, extent: Extent::Fact, path: None, fact: Some(fact.clone()), field: Some("footing_exception"), off: None });
                Value::Null
            } else {
                match first {
                    Some(f) => {
                        let w = if untold(f) { "e5_not_read" } else { f.exception };
                        Value::Str(format!("{} at {}:{}:{} {} {}", w, f.path, f.line, f.col, f.part, f.form))
                    }
                    None => s("none"),
                }
            };
            (s(if opened { "not" } else { "closes" }), s(stated), fe)
        } else {
            // the census did not read: a file sent and not accepted, or the application object not read
            let words: Vec<Word> = if unread_files.is_empty() {
                vec![Word::ConstructorNotRead]
            } else {
                x.of("syn.file_outcome").iter().filter_map(|(_, f)| file_word(x.s(f, "outcome"))).collect::<BTreeSet<_>>().into_iter().collect()
            };
            for w in words {
                for field in FOOTINGS {
                    gap_drafts.push(GapDraft { name: None, word: w, withholds: ROUTE_REACH, extent: Extent::Fact, path: None, fact: Some(fact.clone()), field: Some(field), off: None });
                }
            }
            (Value::Null, Value::Null, Value::Null)
        };
        out.push(route_reach_draft(at, reach, &blueprint, fr, fk, fe));
    }
    for f in &found {
        let at = format!("{}:{}:{} {} {}", f.path, f.line, f.col, f.part, f.form);
        if !seen.insert(at.clone()) {
            continue;
        }
        if f.class == "handed_out" && !f.library.is_empty() {
            libraries.insert(f.library.clone());
        }
        if f.exception != "none" {
            exceptions += 1;
        }
        if f.class == "change_not_read" {
            not_read += 1;
        }
        if f.class == "reflective_unresolved" {
            unresolved += 1;
        }
        out.push(Draft {
            kind: SINK,
            values: vec![
                ("at", Value::Str(at)),
                ("path", Value::Str(f.path.clone())),
                ("line", Value::Int(f.line.to_string())),
                ("machinery", s(f.part)),
                ("form", s(f.form)),
                ("class", s(f.class)),
                ("exception", s(f.exception)),
                ("value", Value::Str(f.value.clone())),
                ("scope", s(if f.route_scope { "route" } else if f.blueprint.is_some() { "blueprint" } else { "application" })),
                ("blueprint", Value::Str(f.blueprint.clone().unwrap_or_default())),
                ("library", Value::Str(f.library.clone())),
                ("name", Value::Str(f.name.clone())),
                ("receiver", s(f.receiver)),
                ("what", Value::Str(f.what.clone())),
            ],
        });
    }
    let libs: Vec<String> = libraries.into_iter().collect();
    let census = if !unread_files.is_empty() {
        "files_not_read"
    } else if !app_read {
        "application_not_read"
    } else {
        "read"
    };
    out.push(machinery_draft(
        stated,
        census,
        &libs.join(", "),
        exceptions,
        not_read,
        unresolved,
        // never closed where a file sent was not read
        if listing_open || !unread_files.is_empty() { "not_closed" } else { "closed" },
        &files_word,
        name_table_word,
    ));
    // A closed registration on the selected direct app witnesses completed module startup.
    // Its empty startup binding distinguishes that case from a selected factory invocation.
    let emit_factory_ext = factory_cond_malformed || cx.app.as_ref().is_some_and(|app| {
        app.factory.is_some() || x.of("flask.route").iter().any(|(_, route)| {
            matches!(route.status, crate::trunk::step::Status::Known)
                && x.s(route, "view_form") == Some("repository")
                && x.s(route, "listed") == Some("closed")
                && x.s(route, "factory_startup_binding") == Some("")
                && x.s(route, "factory_ext_condition") == Some("none_needed")
        })
    });
    if has_factory_ext_kind && emit_factory_ext {
        out.push(factory_ext_draft(factory_cond_state, &factory_stated_calls));
        if factory_cond_malformed {
            gap_drafts.push(GapDraft {
                name: None,
                word: Word::FactoryExternalCallConditionsNotOfType,
                withholds: FACTORY_EXT_COND,
                extent: Extent::Input,
                path: None,
                fact: None,
                field: None,
                off: None,
            });
        }
    }
    let mut made = finish(kinds, out)?;
    made.extend(gaps(kinds, gap_drafts)?);
    Ok(made)
}

/// The three footing operands of a route, as the census reads them.
const FOOTINGS: [&str; 3] = ["footing_reach", "footing_key", "footing_exception"];

fn bp_some(b: &Option<String>) -> bool {
    b.is_some()
}

/// Flask's own objects for the application's data, whose stores the hooks' reading reads (E2a, E2b): no store onto
/// them is a store onto what the application did not write.
const OWN_DATA: [&str; 4] = ["flask.g", "flask.session", "flask.globals.g", "flask.globals.session"];

/// The library a store's receiver is of: the top-level module of its root's qualified name, where it resolves
/// outside the input; empty otherwise.
fn foreign_library(cx: &Ctx, rid: &str, _r: &Made) -> String {
    match cx.site(rid) {
        Some(bs) if cx.x.s(bs, "target") == Some("outside_input") => {
            cx.x.s(bs, "qualified").unwrap_or("").split('.').next().unwrap_or("").to_string()
        }
        _ => String::new(),
    }
}

/// The mutating methods: a call of one on a table name is a sink.
const MUTATORS: [&str; 9] = ["append", "extend", "insert", "update", "setdefault", "add", "__setitem__", "pop", "clear"];
/// The pinned name table (made by program from the release's class bodies) and the wrappers' table.
const NAME_TABLE: &str = "flask-name-table.json";
const WRAPPERS: &str = "wrappers-table.json";
/// Flask's own request and response classes.
const OWN_REQUEST_RESPONSE: [&str; 6] =
    ["flask.Request", "flask.Response", "flask.wrappers.Request", "flask.wrappers.Response", "werkzeug.wrappers.Request", "werkzeug.wrappers.Response"];
/// The library calls that set the guard-tested value (the library guards' table's row: Flask-Login's).
const SETS_GUARDED: [&str; 2] = ["flask_login.login_user", "flask_login.utils.login_user"];

/// The table's names, each with its part (M1-M5); none where the table is not handed.
fn name_table(p: &crate::trunk::step::PyInput) -> Option<BTreeMap<String, String>> {
    let t = table(p, NAME_TABLE)?;
    let Some(Value::Obj(m)) = json::get(&t, "names") else { return None };
    Some(m.iter().filter_map(|(k, v)| if let Value::Str(s) = v { Some((k.clone(), s.clone())) } else { None }).collect())
}

/// A path class of the table (`path_classes`): its qualified name, its aliases, its part, the names it defines and
/// the names a subclass of it may bind with no sink (`subclass_allowed` entries naming the class).
struct PathClass {
    class: String,
    aliases: BTreeSet<String>,
    part: String,
    names: BTreeSet<String>,
    allowed: BTreeSet<String>,
}

/// THE PATH CLASSES of the table; none where the table is not handed or holds none.
fn path_classes(p: &crate::trunk::step::PyInput) -> Vec<PathClass> {
    let Some(t) = table(p, NAME_TABLE) else { return Vec::new() };
    let texts = |v: Option<&Value>| -> BTreeSet<String> {
        match v {
            Some(Value::Arr(a)) => a.iter().filter_map(|x| x.as_str().map(str::to_string)).collect(),
            _ => BTreeSet::new(),
        }
    };
    let allowed: Vec<(String, String)> = match json::get(&t, "subclass_allowed") {
        Some(Value::Arr(a)) => a
            .iter()
            .filter_map(|e| Some((e.get("class")?.as_str()?.to_string(), e.get("name")?.as_str()?.to_string())))
            .collect(),
        _ => Vec::new(),
    };
    let Some(Value::Arr(rows)) = json::get(&t, "path_classes") else { return Vec::new() };
    rows.iter()
        .filter_map(|r| {
            let class = r.get("class")?.as_str()?.to_string();
            let allowed = allowed.iter().filter(|(c, _)| *c == class).map(|(_, n)| n.clone()).collect();
            Some(PathClass {
                aliases: texts(r.get("aliases")),
                part: r.get("part")?.as_str()?.to_string(),
                names: texts(r.get("names")),
                allowed,
                class,
            })
        })
        .collect()
}

/// THE READ LISTS: per table name, the methods whose call only reads it and whether an item read of it used as a
/// value only reads it, each footed to the release in the table's `read_lists`; none where the table is not handed.
fn read_lists(p: &crate::trunk::step::PyInput) -> BTreeMap<String, (BTreeSet<String>, bool)> {
    let mut out = BTreeMap::new();
    let Some(t) = table(p, NAME_TABLE) else { return out };
    let Some(Value::Obj(m)) = json::get(&t, "read_lists") else { return out };
    for (name, v) in m {
        let methods: BTreeSet<String> = match v.get("methods") {
            Some(Value::Arr(a)) => a.iter().filter_map(|i| i.get("name").and_then(Value::as_str).map(str::to_string)).collect(),
            _ => BTreeSet::new(),
        };
        let item = matches!(v.get("item_read"), Some(Value::Obj(_)));
        out.insert(name.clone(), (methods, item));
    }
    out
}

fn part_word(m: &str) -> &'static str {
    match m {
        "M1" => "session",
        "M2" => "pre_view",
        "M3" => "routing",
        "M4" => "wrapping",
        "M5" => "signal",
        _ => "none",
    }
}

/// The wrappers' rows: (qualified class, releases).
fn wrappers_table(p: &crate::trunk::step::PyInput) -> Vec<(String, Vec<String>)> {
    let Some(t) = table(p, WRAPPERS) else { return Vec::new() };
    let Some(Value::Arr(rows)) = json::get(&t, "rows") else { return Vec::new() };
    let mut out = Vec::new();
    for r in rows {
        let Value::Obj(m) = r else { continue };
        let Some(Value::Arr(names)) = json::get(m, "names") else { continue };
        let rel: Vec<String> = match json::get(m, "releases") {
            Some(Value::Arr(a)) => a.iter().filter_map(|v| if let Value::Str(s) = v { Some(s.clone()) } else { None }).collect(),
            _ => Vec::new(),
        };
        for n in names {
            if let Value::Str(s) = n {
                out.push((s.clone(), rel.clone()));
            }
        }
    }
    out
}

/// The release a declaration's `libraries` item states, where one does: the item `{name, version, lock_locator}`
/// whose name is the library's, its `version` as written (a bare name states none).
fn declared_release(decl: &[(String, Value)], lib: &str) -> Option<String> {
    let Some(Value::Arr(items)) = json::get(decl, "libraries") else { return None };
    items.iter().find_map(|i| match i {
        Value::Obj(m) => match (json::get(m, "name"), json::get(m, "version")) {
            (Some(Value::Str(n)), Some(Value::Str(v))) if n == lib && !v.is_empty() => Some(v.clone()),
            _ => None,
        },
        _ => None,
    })
}

/// Whether the application routes by host: `host_matching` handed to the constructor, or a route's `host`.
fn routes_by_host(cx: &Ctx) -> bool {
    cx.x.of("syn.call_argument").iter().any(|(_, a)| matches!(cx.x.s(a, "keyword"), Some("host_matching") | Some("host") | Some("subdomain_matching")))
}

/// Whether a declared guard's def reads the request's address, scheme or host.
fn guard_tests_place(cx: &Ctx, decl: &[(String, Value)]) -> bool {
    const PLACE: [&str; 8] = ["remote_addr", "scheme", "host", "is_secure", "host_url", "url_root", "access_route", "environ"];
    let x = &cx.x;
    let Some(Value::Arr(gs)) = json::get(decl, "guards") else { return false };
    gs.iter().any(|g| {
        let Value::Obj(m) = g else { return false };
        let Some(Value::Str(q)) = json::get(m, "definition") else { return false };
        let Some(def) = def_of(cx, q) else { return false };
        let (Some(path), Some(l0), Some(l1)) = (x.s(def, "path"), x.i(def, "line"), x.i(def, "end_line")) else { return true };
        x.of("syn.reference").iter().any(|(rid, r)| {
            x.s(r, "path") == Some(path)
                && x.i(r, "line").is_some_and(|l| l >= l0 && l <= l1)
                && cx.resolved(rid, r).is_some_and(|n| n.strip_prefix("flask.request.").is_some_and(|a| PLACE.contains(&a.split('.').next().unwrap_or(""))))
        })
    })
}

/// A call of a werkzeug wrapper (a class of `werkzeug.middleware`, or of `werkzeug.contrib`): its qualified name.
fn werkzeug_wrapper(cx: &Ctx, c: &Made) -> Option<String> {
    let (rid, _) = cx.callee_of(c)?;
    if cx.site(rid).and_then(|bs| cx.x.s(bs, "target")) != Some("outside_input") {
        return None;
    }
    let n = cx.callee_resolved(c)?;
    (n.starts_with("werkzeug.middleware.") || n.starts_with("werkzeug.contrib.")).then_some(n)
}

/// A wrapper's exception and value: none where its row lists the release declared and nothing the row's
/// condition names stands (ProxyFix: routing by host, a guard testing address, scheme or host).
fn wrapper_word(n: &str, rows: &[(String, Vec<String>)], release: Option<&str>, host: bool, place: bool) -> (&'static str, String) {
    if n.starts_with("werkzeug.contrib.") {
        return ("e5_not_read", n.to_string());
    }
    let Some((_, rel)) = rows.iter().find(|(q, _)| q == n) else { return ("e3_wsgi_wrapped", n.to_string()) };
    let Some(r) = release else { return ("e3_wsgi_wrapped", format!("{n} at a release not stated")) };
    if !rel.iter().any(|x| x == r) {
        return ("e3_wsgi_wrapped", format!("{n} at werkzeug {r}"));
    }
    if n.ends_with(".ProxyFix") && (host || place) {
        return ("e3_wsgi_wrapped", n.to_string());
    }
    ("none", n.to_string())
}

fn wrapper_what(value: &str, release: Option<&str>) -> String {
    match release {
        Some(r) => format!("{value} at werkzeug {r}"),
        None => format!("{value} at a release not stated"),
    }
}

/// A store's exception by the name it stores, on any receiver.
#[allow(clippy::too_many_arguments)]
fn store_exception(name: &str, read: bool, value: &str, cx: &Ctx, rows: &[(String, Vec<String>)], release: Option<&str>, host: bool, place: bool) -> &'static str {
    if !read {
        return "e5_not_read";
    }
    match name {
        "session_interface" | "session_class" => {
            if OWN_INTERFACE.contains(&value) || value == "flask.sessions.SecureCookieSession" {
                "none"
            } else {
                "e1_session"
            }
        }
        "wsgi_app" => {
            if value.starts_with("werkzeug.") {
                wrapper_word(value, rows, release, host, place).0
            } else {
                "e3_wsgi_wrapped"
            }
        }
        "request_class" | "response_class" => {
            if OWN_REQUEST_RESPONSE.contains(&value) {
                "none"
            } else if input_definition(cx, value) && def_of(cx, value).is_some_and(|d| cx.x.s(d, "definition_kind") == Some("class")) {
                "e3b_request_response"
            } else {
                "e5_not_read"
            }
        }
        // the registries and the view table, written whole: not read; the URL map and every method of the path
        // replaced: not read
        "view_functions" => "none",
        _ => "e5_not_read",
    }
}

/// A class-body store's value: the store's line read as a store's.
fn class_store_value(cx: &Ctx, path: &str, line: i64) -> (bool, String) {
    let x = &cx.x;
    let Some((_, r)) = x.of("syn.reference").iter().find(|(_, r)| x.s(r, "path") == Some(path) && x.i(r, "line") == Some(line) && x.s(r, "context") == Some("store")) else {
        return (false, String::new());
    };
    store_value(cx, r)
}

/// Whose a read registration's routes are: the application's (its own, or a parameter's the factory hands it to),
/// a blueprint's by its name, or a blueprint the census holds no name of.
#[derive(Clone, PartialEq, Eq, PartialOrd, Ord)]
enum Owner {
    App,
    Blueprint(String),
    Untold,
}

/// A REGISTRATION READ as the route maker reads it (`registration`, on the application or on a target of the
/// factory's): the `at`s it serves (each method, the HEAD a GET adds and the OPTIONS the framework adds), its URL
/// (the rule joined to the target's prefix), its endpoint (the view's name, `<blueprint>.<name>` on a blueprint; none
/// where the blueprint has no name the census holds) and whose it is.
struct RegRead {
    ats: Vec<String>,
    url: String,
    endpoint: Option<String>,
    owner: Owner,
}

/// THE READ REGISTRATIONS of the application, by the binding the route maker reads: a decorator of the six names on
/// the application, or on a blueprint of the input registered on it or the parameter of a def the factory hands it
/// to (`decorator_on_target`).
fn registrations(cx: &Ctx, bps: &[(String, String, String)]) -> Vec<RegRead> {
    let x = &cx.x;
    let mut out = Vec::new();
    for (_, d) in x.of("syn.decorator") {
        let last = x.s(d, "last").unwrap_or("");
        if !SIX.contains(&last) {
            continue;
        }
        let Some(v) = x.s(d, "definition").and_then(|i| x.by_id(i)) else { continue };
        let (read, prefix, owner) = if cx.decorator_on_app(d).is_some() {
            (registration(cx, d, v, last, cx.view_ok(v), false), None, Owner::App)
        } else if let Some((_, t)) = cx.decorator_on_target(d) {
            let view_read = cx.view_on_target(v, t);
            let owner = match &t.owner {
                Some(_) => Owner::App,
                None => bps.iter().find(|(b, _, _)| *b == t.binding).map(|(_, _, n)| Owner::Blueprint(n.clone())).unwrap_or(Owner::Untold),
            };
            (registration(cx, d, v, last, view_read, t.prefix.is_some()), t.prefix.clone(), owner)
        } else {
            continue;
        };
        let Some((rule, methods)) = read else { continue };
        let url = join_prefix(prefix.as_deref(), &rule);
        let mut ats: Vec<String> = methods.iter().map(|m| format!("{m} {url}")).collect();
        if methods.iter().any(|m| m == "GET") && !methods.iter().any(|m| m == "HEAD") {
            ats.push(format!("HEAD {url}"));
        }
        if !methods.iter().any(|m| m == "OPTIONS") {
            ats.push(format!("OPTIONS {url}"));
        }
        let name = x.s(v, "name").map(str::to_string);
        let endpoint = match &owner {
            Owner::App => name,
            Owner::Blueprint(b) => name.map(|n| format!("{b}.{n}")),
            Owner::Untold => None,
        };
        out.push(RegRead { ats, url, endpoint, owner });
    }
    out
}

/// What a hook's code does, read by the key's text, object-blind.
#[derive(PartialEq, Clone, Copy)]
enum HookRead {
    Fact,
    Key,
    Guard,
    NotRead,
}

/// A hook's def read: a write of a declared credential key (an item store, an `update` keyword, a `setdefault`
/// first text, on any receiver); a guard-tested `g` attribute set from anything but the declared credential; a
/// library call that sets the guard-tested value; the session written by a computed key, or handed to a call;
/// and a call of a def of the input, followed `depth` levels, deeper not read.
fn hook_reads(cx: &Ctx, def: &Made, keys: &BTreeSet<String>, g_attrs: &BTreeSet<String>, depth: u32) -> HookRead {
    let x = &cx.x;
    let (Some(path), Some(l0), Some(l1)) = (x.s(def, "path"), x.i(def, "line"), x.i(def, "end_line")) else { return HookRead::NotRead };
    let inside = |p: Option<&str>, l: Option<i64>| p == Some(path) && l.is_some_and(|l| l >= l0 && l <= l1);
    let mut worst = HookRead::Fact;
    let take = |w: HookRead, worst: &mut HookRead| {
        let rank = |h: HookRead| match h {
            HookRead::Fact => 0,
            HookRead::NotRead => 1,
            HookRead::Guard => 2,
            HookRead::Key => 3,
        };
        if rank(w) > rank(*worst) {
            *worst = w;
        }
    };
    // the lines that read the declared credential (a load or a call's text naming a declared key)
    let mut credential_lines: BTreeSet<i64> = BTreeSet::new();
    for (_, r) in x.of("syn.reference") {
        if inside(x.s(r, "path"), x.i(r, "line")) && x.s(r, "context") == Some("load") && x.s(r, "key_str").is_some_and(|k| keys.contains(k)) {
            credential_lines.insert(x.i(r, "line").unwrap_or(0));
        }
    }
    for (_, a) in x.of("syn.call_argument") {
        if inside(x.s(a, "path"), x.i(a, "line")) && cx.str_arg(a).is_some_and(|k| keys.contains(&k)) {
            credential_lines.insert(x.i(a, "line").unwrap_or(0));
        }
    }
    for (rid, r) in x.of("syn.reference") {
        if !inside(x.s(r, "path"), x.i(r, "line")) || x.s(r, "context") == Some("load") {
            continue;
        }
        if x.s(r, "key_str").is_some_and(|k| keys.contains(k)) {
            take(HookRead::Key, &mut worst);
            continue;
        }
        let session = !matches!(session_name(cx, rid, r), Session::None);
        if session && x.s(r, "key_str").is_none() {
            take(HookRead::NotRead, &mut worst);
            continue;
        }
        let g = cx.resolved(rid, r).is_some_and(|n| n.strip_prefix("flask.g.").is_some_and(|a| g_attrs.contains(a.split('.').next().unwrap_or(""))));
        if g && !credential_lines.contains(&x.i(r, "line").unwrap_or(0)) {
            // set from the declared credential, or empty, is a fact
            let line = x.i(r, "line").unwrap_or(0);
            let empty = x.of("syn.literal").iter().any(|(_, l)| x.s(l, "path") == Some(path) && x.i(l, "line") == Some(line) && x.s(l, "literal_type") == Some("none"));
            if !empty {
                take(HookRead::Guard, &mut worst);
            }
        }
    }
    for (cid, c) in x.of("syn.call") {
        if !inside(x.s(c, "path"), x.i(c, "line")) {
            continue;
        }
        let attr = x.s(c, "attr").unwrap_or("");
        let args = cx.args(cid);
        if attr == "update" && args.iter().any(|a| x.s(a, "keyword").is_some_and(|k| keys.contains(k))) {
            take(HookRead::Key, &mut worst);
        }
        if attr == "setdefault" && args.iter().find(|a| x.i(a, "position") == Some(0)).and_then(|a| cx.str_arg(a)).is_some_and(|k| keys.contains(&k)) {
            take(HookRead::Key, &mut worst);
        }
        if cx.callee_resolved(c).is_some_and(|n| SETS_GUARDED.contains(&n.as_str())) {
            take(HookRead::Guard, &mut worst);
        }
        // the session handed to a call, or updated by what is not one literal keyword
        if args.iter().any(|a| arg_ref(cx, a).is_some_and(|(rid, r)| !matches!(session_name(cx, rid, r), Session::None))) {
            take(HookRead::NotRead, &mut worst);
        }
        if let Some((rid, r)) = cx.callee_of(c)
            && !matches!(session_name(cx, rid, r), Session::None)
            && MUTATORS.contains(&attr)
            && args.iter().any(|a| x.s(a, "keyword").is_none())
        {
            take(HookRead::NotRead, &mut worst);
        }
        // a def of the input called: followed ONE level; a def it calls in turn is not read
        if let Some(q) = cx.callee_of(c).and_then(|(rid, r)| name_of(cx, rid, r))
            && input_definition(cx, &q)
            && let Some(inner) = def_of(cx, &q)
            && !std::ptr::eq(inner, def)
        {
            if depth == 0 {
                take(HookRead::NotRead, &mut worst);
            } else {
                take(hook_reads(cx, inner, keys, g_attrs, depth - 1), &mut worst);
            }
        }
    }
    worst
}

#[allow(clippy::too_many_arguments)]
fn sink(
    path: &str,
    line: i64,
    col: i64,
    part: &'static str,
    form: &'static str,
    read: bool,
    exception: &'static str,
    value: String,
    blueprint: Option<String>,
    library: &str,
) -> Found {
    Found {
        path: path.to_string(),
        line,
        col,
        part,
        form,
        class: if read { "change_read" } else { "change_not_read" },
        exception,
        value,
        blueprint,
        library: library.to_string(),
        name: String::new(),
        receiver: "application",
        what: String::new(),
        route_scope: false,
    }
}

#[allow(clippy::too_many_arguments)]
fn machinery_draft(
    stated: &str,
    census: &str,
    libraries: &str,
    exceptions: i64,
    not_read: i64,
    unresolved: i64,
    listing: &str,
    files_not_read: &str,
    name_table: &str,
) -> Draft {
    Draft {
        kind: MACHINERY,
        values: vec![
            ("doc", s("declaration")),
            ("machinery", s(stated)),
            ("census", s(census)),
            ("libraries", Value::Str(libraries.to_string())),
            ("exceptions", Value::Int(exceptions.to_string())),
            ("not_read", Value::Int(not_read.to_string())),
            ("reflective_unresolved", Value::Int(unresolved.to_string())),
            ("listing", s(listing)),
            ("files_not_read", Value::Str(files_not_read.to_string())),
            ("name_table", s(name_table)),
        ],
    }
}

fn route_reach_draft(at: &str, reach: &str, blueprint: &str, footing_reach: Value, footing_key: Value, footing_exception: Value) -> Draft {
    Draft {
        kind: ROUTE_REACH,
        values: vec![
            ("at", Value::Str(at.to_string())),
            ("reach_closes", s(reach)),
            ("blueprint", Value::Str(blueprint.to_string())),
            ("footing_reach", footing_reach),
            ("footing_key", footing_key),
            ("footing_exception", footing_exception),
        ],
    }
}

fn factory_ext_draft(condition_state: &str, stated_calls: &str) -> Draft {
    Draft {
        kind: FACTORY_EXT_COND,
        values: vec![
            ("doc", s("declaration")),
            ("condition_state", s(condition_state)),
            ("stated_calls", Value::Str(stated_calls.to_string())),
        ],
    }
}

/// The libraries the handed table names as replacing the session's machinery; none where it is not handed.
fn session_libraries(p: &crate::trunk::step::PyInput) -> Vec<String> {
    match table(p, SESSION_LIBRARIES).as_ref().and_then(|t| json::get(t, "rows")) {
        Some(Value::Arr(rows)) => rows
            .iter()
            .filter_map(|r| match r {
                Value::Obj(m) => match json::get(m, "library") {
                    Some(Value::Str(l)) => Some(l.clone()),
                    _ => None,
                },
                _ => None,
            })
            .collect(),
        _ => Vec::new(),
    }
}

/// The keys the declaration names as a credential's: its four session members and each guard's `key`.
fn credential_keys(decl: &[(String, Value)]) -> BTreeSet<String> {
    let mut out = BTreeSet::new();
    if let Some(Value::Str(k)) = json::get(decl, "session_identity_key") {
        out.insert(k.clone());
    }
    for m in ["session_state_keys", "session_elevation_keys", "second_factor_keys"] {
        if let Some(Value::Arr(items)) = json::get(decl, m) {
            for i in items {
                if let Value::Str(k) = i {
                    out.insert(k.clone());
                }
            }
        }
    }
    if let Some(Value::Arr(gs)) = json::get(decl, "guards") {
        for g in gs {
            if let Value::Obj(m) = g
                && let Some(Value::Str(k)) = json::get(m, "key")
            {
                out.insert(k.clone());
            }
        }
    }
    out
}

/// The attributes of `g` a declared guard tests (`g_attr`).
fn guard_g_attrs(decl: &[(String, Value)]) -> BTreeSet<String> {
    let mut out = BTreeSet::new();
    if let Some(Value::Arr(gs)) = json::get(decl, "guards") {
        for g in gs {
            if let Value::Obj(m) = g
                && let Some(Value::Str(k)) = json::get(m, "g_attr")
            {
                out.insert(k.clone());
            }
        }
    }
    out
}

/// The Blueprint objects of the files sent: each binding assigned a call of the Blueprint class (or written
/// `Blueprint`), by its binding's id and its qualified name, with its name (the call's first text, else the
/// binding's name).
fn blueprints(cx: &Ctx) -> Vec<(String, String, String)> {
    let x = &cx.x;
    let mut out = Vec::new();
    for (cid, c) in x.of("syn.call") {
        let written = x.s(c, "dotted").is_some_and(|d| d == "Blueprint" || d == "flask.Blueprint");
        let resolved = cx.callee_resolved(c).is_some_and(|n| BLUEPRINT_CLASS.contains(&n.as_str()));
        if !(written || resolved) {
            continue;
        }
        let Some(st) = x.s(c, "statement") else { continue };
        let first = cx.args(cid).into_iter().find(|a| x.i(a, "position") == Some(0)).and_then(|a| cx.str_arg(a));
        for (bid, b) in x.of("syn.binding") {
            if x.s(b, "statement") != Some(st) || x.s(b, "construct") != Some("assign") {
                continue;
            }
            let name = x.s(b, "name").unwrap_or("").to_string();
            let module = x
                .of("pysyn.module_name")
                .iter()
                .find(|(_, m)| x.s(m, "path") == x.s(b, "path"))
                .and_then(|(_, m)| x.s(m, "module"))
                .unwrap_or("");
            out.push((bid.clone(), format!("{module}.{name}"), first.clone().unwrap_or(name)));
        }
    }
    out
}

/// The blueprint a reference's root names, where it names one of the files sent.
fn blueprint_of(cx: &Ctx, bps: &[(String, String, String)], rid: &str, r: &Made) -> Option<String> {
    let site = cx.site(rid).and_then(|bs| cx.x.s(bs, "site"));
    let resolved = cx.resolved(rid, r);
    let dotted = cx.x.s(r, "dotted").unwrap_or("");
    let root = cx.x.s(r, "root").unwrap_or("");
    bps.iter()
        .find(|(bid, q, _)| {
            site == Some(bid.as_str())
                || resolved.as_ref().is_some_and(|n| {
                    let head = n.strip_suffix(dotted.strip_prefix(root).unwrap_or("")).unwrap_or(n);
                    n == q || head == q
                })
        })
        .map(|(_, _, name)| name.clone())
}

/// Whether a reference's resolved name is one of Flask's signals.
fn is_signal(cx: &Ctx, rid: &str, r: &Made) -> bool {
    let Some(n) = cx.resolved(rid, r) else { return false };
    let head = n.rsplit_once('.').map(|(h, _)| h).unwrap_or("");
    SIGNALS30.contains(&head) || head.starts_with("flask.signals.")
}

/// A reference to the application object, the session or a Flask module (or below one).
fn protected_ref(cx: &Ctx, rid: &str, r: &Made) -> bool {
    if cx.is_app_ref(rid, r) {
        return true;
    }
    if !matches!(session_name(cx, rid, r), Session::None) {
        return true;
    }
    let outside = cx.site(rid).and_then(|bs| cx.x.s(bs, "target")) == Some("outside_input");
    outside && cx.resolved(rid, r).is_some_and(|n| n == "flask" || n.starts_with("flask."))
}

/// The load reference an argument names (its form a name or an attribute chain), where there is one.
fn arg_ref<'a>(cx: &'a Ctx<'a>, a: &'a Made) -> Option<(&'a str, &'a Made)> {
    let x = &cx.x;
    if !matches!(x.s(a, "form"), Some("name") | Some("attribute_chain")) {
        return None;
    }
    if let Some(vn) = x.s(a, "value").and_then(|id| x.by_id(id)).filter(|n| n.kind == "syn.node")
        && let (Some(p), Some(nd)) = (x.s(vn, "path"), x.i(vn, "node"))
    {
        let mut found = x.of("syn.reference").iter().filter(|(_, r)| x.s(r, "path") == Some(p) && x.i(r, "node") == Some(nd));
        if let (Some((rid, r)), None) = (found.next(), found.next()) {
            return Some((rid.as_str(), *r));
        }
    }
    let key = (x.s(a, "path")?.to_string(), x.i(a, "line")?, x.i(a, "col")?, x.s(a, "dotted")?.to_string());
    let r = *cx.callee.get(&key)?;
    let rid = cx.rid_of.get(&(r as *const Made as usize))?.as_str();
    Some((rid, r))
}

/// The qualified name of a def of the files sent (`<module>.<name>`), where it is bound at its module's top level.
fn qualified_def(cx: &Ctx, def: &Made) -> Option<String> {
    let x = &cx.x;
    let path = x.s(def, "path")?;
    let module = x.of("pysyn.module_name").iter().find(|(_, m)| x.s(m, "path") == Some(path)).and_then(|(_, m)| x.s(m, "module"))?;
    Some(format!("{module}.{}", x.s(def, "name")?))
}

/// A reference's name: the resolved name where the binding site gives one, else, for a name a module scope of the
/// files sent binds, that module's name, the name and the rest of the dotted.
fn name_of(cx: &Ctx, rid: &str, r: &Made) -> Option<String> {
    if let Some(q) = cx.resolved(rid, r) {
        return Some(q);
    }
    let x = &cx.x;
    let bs = cx.site(rid)?;
    if x.s(bs, "target") != Some("binding_in_input") {
        return None;
    }
    let scope = x.by_id(x.s(bs, "scope_found")?)?;
    if x.s(scope, "scope_kind") != Some("module") {
        return None;
    }
    let path = x.s(scope, "path")?;
    let module = x.of("pysyn.module_name").iter().find(|(_, m)| x.s(m, "path") == Some(path)).and_then(|(_, m)| x.s(m, "module"))?;
    let dotted = x.s(r, "dotted")?;
    Some(format!("{module}.{dotted}"))
}

/// The def of the files sent a qualified name names.
fn def_of<'a>(cx: &Ctx<'a>, q: &str) -> Option<&'a Made> {
    let x = &cx.x;
    x.of("syn.definition").iter().map(|(_, d)| *d).find(|d| qualified_def(cx, d).as_deref() == Some(q))
}

/// An argument's value: whether it resolves (to a def or class of the files sent, a blueprint of the files sent,
/// or a library's name), the name it resolves to, and the def where it is one.
fn argument_value<'a>(cx: &'a Ctx<'a>, a: &'a Made, bps: &[(String, String, String)]) -> (bool, String, Option<&'a Made>) {
    let Some((rid, r)) = arg_ref(cx, a) else { return (false, String::new(), None) };
    if let Some(bp) = blueprint_of(cx, bps, rid, r) {
        return (true, format!("blueprint {bp}"), None);
    }
    let Some(q) = name_of(cx, rid, r) else { return (false, String::new(), None) };
    if input_definition(cx, &q) {
        return (true, q.clone(), def_of(cx, &q));
    }
    let outside = cx.site(rid).and_then(|bs| cx.x.s(bs, "target")) == Some("outside_input");
    if outside {
        return (true, q, None);
    }
    (false, String::new(), None)
}

/// A store's value: the one call or name that IS the whole value of the assignment the store is a target of (an
/// `Assign` or `AnnAssign`, `<target> = <value>`, the statement's own value and nothing around it), read where it
/// resolves to a def or class of the files sent or to a library's name. Any other value (a boolean operation, an
/// operator, a conditional, a container, a call inside another call or under a receiver) and any other store (an
/// augmented one, a loop or `with` target) is not read.
fn store_value(cx: &Ctx, r: &Made) -> (bool, String) {
    let x = &cx.x;
    if x.s(r, "context") == Some("delete") {
        return (true, "deleted".to_string());
    }
    let Some((path, node)) = whole_value(cx, r) else { return (false, String::new()) };
    let call = x.of("syn.call").iter().find(|(_, c)| x.s(c, "path") == Some(path.as_str()) && x.i(c, "node") == Some(node));
    if let Some((_, c)) = call {
        let Some((rid, cr)) = cx.callee_of(c) else { return (false, String::new()) };
        let Some(q) = name_of(cx, rid, cr) else { return (false, String::new()) };
        let outside = cx.site(rid).and_then(|bs| x.s(bs, "target")) == Some("outside_input");
        return if input_definition(cx, &q) || outside { (true, q) } else { (false, String::new()) };
    }
    let load = x
        .of("syn.reference")
        .iter()
        .find(|(_, l)| x.s(l, "context") == Some("load") && x.s(l, "path") == Some(path.as_str()) && x.i(l, "node") == Some(node));
    if let Some((rid, l)) = load
        && let Some(q) = name_of(cx, rid, l)
    {
        let outside = cx.site(rid).and_then(|bs| x.s(bs, "target")) == Some("outside_input");
        if input_definition(cx, &q) || outside {
            return (true, q);
        }
    }
    (false, String::new())
}

/// The node that is the whole value of the assignment a store is a target of: the `value` of the `Assign` or
/// `AnnAssign` whose target (at distance one) the store's reference is, by path and node; none for any other store.
fn whole_value(cx: &Ctx, r: &Made) -> Option<(String, i64)> {
    let x = &cx.x;
    let (path, node) = (x.s(r, "path")?, x.i(r, "node")?);
    let encl = x.of("syn.enclosure");
    let (_, t) = encl.iter().find(|(_, e)| {
        x.s(e, "path") == Some(path)
            && x.i(e, "node") == Some(node)
            && x.i(e, "distance") == Some(1)
            && matches!(x.s(e, "ancestor_class"), Some("Assign") | Some("AnnAssign"))
            && matches!(x.s(e, "role"), Some("targets") | Some("target"))
    })?;
    let a = x.s(t, "ancestor")?;
    let (_, v) = encl.iter().find(|(_, e)| x.s(e, "path") == Some(path) && x.s(e, "ancestor") == Some(a) && x.s(e, "role") == Some("value") && x.i(e, "distance") == Some(1))?;
    Some((path.to_string(), x.i(v, "node")?))
}

/// A store of the WSGI callable whose whole value is a call: whether that call's own first argument is the same
/// receiver's `wsgi_app` (the store's own dotted, loaded) and nothing else: one positional argument at position 0,
/// an attribute chain, not starred.
fn wraps_own_callable(cx: &Ctx, r: &Made) -> bool {
    let x = &cx.x;
    let (Some((path, node)), Some(dotted)) = (whole_value(cx, r), x.s(r, "dotted")) else { return false };
    let Some((cid, _)) = x.of("syn.call").iter().find(|(_, c)| x.s(c, "path") == Some(path.as_str()) && x.i(c, "node") == Some(node)) else {
        return false;
    };
    let first: Vec<&Made> = cx.args(cid).into_iter().filter(|a| x.i(a, "position") == Some(0) && x.s(a, "keyword").is_none()).collect();
    matches!(first.as_slice(), [a] if x.s(a, "form") == Some("attribute_chain") && x.s(a, "dotted") == Some(dotted) && x.b(a, "is_star") != Some(true))
}

/// The library a call's callee is of: its resolved name's top-level module where its binding site is outside the
/// files sent (not flask's or werkzeug's own); for a method of a name the files sent bind to a call of such a name,
/// in its own module or in another module of the input it is imported from, that call's library; for a method of a
/// call's result (`Session().init_app(app)`), the inner call's library.
fn library_of_call(cx: &Ctx, c: &Made, _cid: &str) -> Option<String> {
    let x = &cx.x;
    let top = |q: &str| q.split('.').next().unwrap_or("").to_string();
    let own = |t: &str| t == "flask" || t == "werkzeug";
    let Some((rid, r)) = cx.callee_of(c) else {
        // a method of a call's result: the call that starts at the same place
        if x.s(c, "receiver_form") != Some("call") {
            return None;
        }
        let (path, line, col) = (x.s(c, "path")?, x.i(c, "line")?, x.i(c, "col")?);
        let (_, inner) = x
            .of("syn.call")
            .iter()
            .filter(|(_, k)| x.s(k, "path") == Some(path) && x.i(k, "line") == Some(line) && x.i(k, "col") == Some(col) && !std::ptr::eq(*k, c))
            .find(|(_, k)| cx.callee_outside(k))?;
        let t = top(&cx.callee_resolved(inner)?);
        return (!own(&t)).then_some(t);
    };
    let target = cx.site(rid).and_then(|bs| x.s(bs, "target"));
    if target == Some("outside_input") {
        let t = top(&cx.resolved(rid, r)?);
        return (!own(&t)).then_some(t);
    }
    if matches!(target, Some("binding_in_input") | Some("attribute_or_submodule")) && x.i(r, "parts").is_some_and(|n| n >= 2) {
        let b = cx.site(rid).and_then(|bs| x.s(bs, "site")).and_then(|i| x.by_id(i))?;
        let st = if x.s(b, "construct") == Some("assign") && target == Some("binding_in_input") {
            x.s(b, "statement")?.to_string()
        } else {
            // imported from another module of the input: that module's one top-level assign of the name
            let q = cx.site(rid).and_then(|bs| x.s(bs, "qualified"))?;
            let (module, name) = q.rsplit_once('.')?;
            let mpath = x.of("pysyn.module_name").iter().find(|(_, m)| x.s(m, "module") == Some(module)).and_then(|(_, m)| x.s(m, "path"))?;
            let (_, ab) = x.of("syn.binding").iter().find(|(_, ab)| {
                x.s(ab, "path") == Some(mpath)
                    && x.s(ab, "name") == Some(name)
                    && x.s(ab, "construct") == Some("assign")
                    && x.s(ab, "scope").and_then(|sc| x.by_id(sc)).is_some_and(|sc| x.s(sc, "scope_kind") == Some("module"))
            })?;
            x.s(ab, "statement")?.to_string()
        };
        let (_, inner) = x.of("syn.call").iter().filter(|(_, k)| x.s(k, "statement") == Some(st.as_str())).min_by_key(|(_, k)| x.i(k, "col"))?;
        let (irid, ir) = cx.callee_of(inner)?;
        if cx.site(irid).and_then(|bs| x.s(bs, "target")) != Some("outside_input") {
            return None;
        }
        let t = top(&cx.resolved(irid, ir)?);
        return (!own(&t)).then_some(t);
    }
    None
}
