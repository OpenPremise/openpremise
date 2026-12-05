//! fastapi.application: one fact for each known syn.call whose callee resolves (syn.binding_site) to
//! `fastapi.FastAPI` or `fastapi.applications.FastAPI`, in a file that has a module name; the place its call. Its
//! values: the file's module name and whether it is a package's `__init__`; whether an argument is written; what the
//! call is bound to (the whole value of a module-level assignment to one name, or `other`); whether that name is
//! the one the cited rows' modules bind (`name_values`, tried.rs); whether the construction is written as the bare
//! name the rows' statements give (`names_form`); whether every name a top-level def of the module binds is bound
//! once there (`function_names`); whether every statement of the module's own body is one of the closed list the
//! rows' statements give (`module_statements`, read over the file's statements as a WHOLE LIST), whether the input
//! holds one Python file (`input_files`) and whether the module holds a top-level list (`module_lists`): what the
//! route's closed-module word is made from (mod.rs, `closed_word`), each saying what it counts; and `surface_form`, read
//! from every use of the application's name in the input and from every import and dynamic site of the input:
//! `registrations_only` only where each use is the receiver of a decorator's call of get, post, put, patch or
//! delete AND facts tell that nothing else reaches the application (`reached`); `other` where one use is anything
//! else or something else may reach it; `unread` where the name is not bound once, a file of the input was not
//! accepted, or a binding site, an import or an import's target of the input is not known. Its gaps:
//! `construction_not_named` (field name), `binding_count_unread` (field binding_count; `name_not_told` in its place
//! where the count stands and is not told), `python_fact_absent` (field
//! surface_form, where this tree's kinds declare no syn.dynamic_site), and one `registration_unread` for each file
//! not accepted. Stops: those of the folder (mod.rs).

use std::collections::BTreeSet;

use super::{Bound, Draft, Facts, FIVE, finish, str_v, tried};
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

pub const KIND: &str = "fastapi.application";

/// The step.
pub fn make(given: &Handed) -> Returned {
    super::input(given)?;
    let facts = Facts::new(given);
    let mut out = super::files_unread(&facts, KIND)?;
    out.extend(super::callee_gaps(&facts, KIND)?);
    let all_read = super::every_file_read(&facts)?;
    let receivers = registration_receivers(&facts)?;
    let taken = super::dependency::depends_arguments(&facts)?;
    let files = input_files(&facts)?;
    for c in facts.known("syn.call") {
        if !super::calls(&facts, c, &super::Q_FASTAPI)? {
            continue;
        }
        let (path, _) = facts.place(c)?;
        let Some(m) = super::module_of(&facts, path)? else { continue };
        let mut d = Draft::known(KIND, super::place_of(&facts, c)?);
        d.put("module", facts.v(m, "module")?.clone());
        d.put("module_form", str_v(if facts.b(m, "is_package_init")? == Some(true) { "package_init" } else { "module" }));
        d.put("call", Value::Str(facts.id(c)?));
        let none = facts.i(c, "positional")? == Some(0)
            && facts.i(c, "keywords")? == Some(0)
            && facts.b(c, "has_star")? == Some(false)
            && facts.b(c, "has_double_star")? == Some(false);
        d.put("arguments_form", str_v(if none { "none" } else { "some" }));
        let b = super::bound(&facts, c)?;
        let mut gaps = super::bound_values(facts.kinds, &mut d, &b)?;
        d.put("name_values", str_v(tried::name(b.name.as_deref())));
        d.put("function_names", str_v(function_names(&facts, path)?));
        let mut seen = Seen::default();
        let statements = module_statements(&facts, path, c, &b, &taken, &mut seen)?;
        d.put("module_statements", str_v(statements));
        d.put("input_files", str_v(files));
        // what the module holds beyond the closed list's forms, each saying what it counts: which imports it
        // takes is read by the route's maker (mod.rs, `closed_word`) and admitted by the names table, not here
        d.put("module_lists", str_v(if statements == "unread" { "unread" } else if seen.list { "some" } else { "none" }));
        let written = match super::callee(&facts, c)? {
            Some(r) => super::bare(&facts, r, "FastAPI")?,
            None => Some(false),
        };
        // the binding of the constructor's name is not told: not read, never the word of another spelling
        d.put("names_form", str_v(match written {
            Some(true) => "row_form",
            Some(false) => "other",
            None => "unread",
        }));
        let (word, absent) = surface(&facts, &b, all_read, &receivers, facts.s(m, "module")?, path)?;
        d.put("surface_form", str_v(word));
        if absent {
            gaps.push(super::gap_on_field(facts.kinds, &d, "fastapi.python_fact_absent", "surface_form", "unsupported")?);
        }
        out.push(d);
        out.extend(gaps);
    }
    finish(given.kinds, out)
}

/// Whether every name a function of a module binds at the module's own scope is bound exactly once there: `once`;
/// `more` where one is bound again (by another def, an import or an assignment: the Python half counts every
/// binding of a name in a scope); `unread` where a definition of the file is not known or the half gives no count
/// for a name. A registration reads the names in its function's defaults and its guards' annotations when its
/// decorator runs, so a name bound twice may not be the function a reader of the source takes it for. A def nested
/// in a function, and a method of a class, bind no name of the module's scope and are not counted.
fn function_names(facts: &Facts, path: &str) -> Result<&'static str, Stop> {
    let Some(scope) = super::module_scope(facts, path)? else { return Ok("unread") };
    let mut word = "once";
    for d in facts.of("syn.definition") {
        if facts.s(d, "path")? != Some(path) {
            continue;
        }
        if !matches!(d.status, Status::Known) {
            word = "unread";
            continue;
        }
        if facts.s(d, "definition_kind")? != Some("function") || facts.s(d, "bound_in")? != Some(scope.as_str()) {
            continue;
        }
        match facts.s(d, "name")? {
            Some(name) => match super::binding_count(facts, &scope, name)? {
                Some(1) => {}
                Some(_) => return Ok("more"),
                None => word = "unread",
            },
            None => word = "unread",
        }
    }
    Ok(word)
}

/// Whether the input holds one Python file: `one`; `more` where it holds another, accepted or not, whatever that
/// file reaches; `unread` where a file outcome of the input is not known. The cited rows' statements speak of an
/// application that is one module.
fn input_files(facts: &Facts) -> Result<&'static str, Stop> {
    let mut count = 0;
    for f in facts.of("syn.file_outcome") {
        if !matches!(f.status, Status::Known) {
            return Ok("unread");
        }
        if facts.s(f, "language")? == Some("python") {
            count += 1;
        }
    }
    Ok(if count == 1 { "one" } else { "more" })
}

/// Whether a name is bound exactly once in a scope, by the Python half's count; false where no name or no count.
fn bound_once(facts: &Facts, scope: &str, name: Option<&str>) -> Result<bool, Stop> {
    Ok(match name {
        Some(n) => super::binding_count(facts, scope, n)? == Some(1),
        None => false,
    })
}

/// What the statements of a module's own body hold beyond the closed list: whether it holds a guard (a top-level
/// async def under no decorator, bound once, that a call of Depends takes); and whether an empty list display is
/// assigned at its top level, to whatever target.
#[derive(Default)]
struct Seen {
    guard: bool,
    list: bool,
}

/// Whether every statement of a module's own body is one of the closed list the cited rows' statements give:
/// `closed_list`; `other` where one is anything else; `unread` where a statement of the module is not known or no
/// fact tells an assignment's value. The list:
///   an ImportFrom of no relative level every name of which is bound under the name imported, whatever module
///     and names it takes (which are admitted is read by the rule lines from the cases folder's names table);
///   an Import of one module name, not dotted, under no alias (which module is the names table's too);
///   an Assign of one name whose value is this application's construction, an empty list display, a non-empty str
///     literal, or the bearer scheme's construction read whole (body.rs `scheme_construction`, `form` or
///     `auto_error_false`: every argument a literal), the name not one that begins and ends with two underscores;
///   an AsyncFunctionDef with no decorator whose name is the one argument of a call of Depends somewhere in the
///     input (a guard's def);
///   an AsyncFunctionDef with one decorator, a call of get, post, put, patch or delete written on this application's
///     name (a registration's def).
/// Every name a listed statement binds is bound once in the module's scope, by the Python half's count: an
/// import's names, an assignment's name, a guard's and a registration's function.
/// A statement under an `if`, a `try` or a `with` of the module is no statement of its own body; the statement
/// that owns it is one, and is of no form of the list. The rows' statements say what an application may hold and
/// nothing else, so the form and this test are one list.
fn module_statements(
    facts: &Facts,
    path: &str,
    call: &Made,
    b: &Bound,
    taken: &super::dependency::Places,
    seen: &mut Seen,
) -> Result<&'static str, Stop> {
    let Some(scope) = super::module_scope(facts, path)? else { return Ok("unread") };
    // every "bound once" below asks a count of this scope: where one is not told, the statements are not read
    if super::scope_count_not_told(facts, &scope)? {
        return Ok("unread");
    }
    // THE MODULE's STATEMENTS ARE READ AS A WHOLE LIST: where the handed gaps say the list of the file's
    // statements is not whole or not told, a statement the list lacks may be of any form, so none is read
    if !super::statements_whole(facts, path)? {
        return Ok("unread");
    }
    let (_, call_node) = facts.place(call)?;
    let once = b.name.is_some() && b.count == Some(1);
    let mut word = "closed_list";
    for s in facts.of("syn.statement") {
        if facts.s(s, "path")? != Some(path) {
            continue;
        }
        if !matches!(s.status, Status::Known) {
            return Ok("unread");
        }
        if !super::own_body(facts, s)? {
            continue;
        }
        let (_, node) = facts.place(s)?;
        let id = facts.id(s)?;
        let listed = match facts.s(s, "statement_class")? {
            Some("ImportFrom") => {
                let mut names = 0;
                let mut all = true;
                for taken in facts.bindings_of_statement(id.as_str())? {
                    // a name the statement binds that is not told: the statements are not read
                    let super::Taken::Told(bind) = taken else { return Ok("unread") };
                    names += 1;
                    let (bp, bn) = facts.place(bind)?;
                    let bound = facts.s(bind, "name")?;
                    // OF THE LIST BY ITS FORM ALONE: which module and which names it takes is the names table's
                    all = all
                        && bound_once(facts, &scope, bound)?
                        && match facts.at("syn.import", bp, bn)? {
                            Some(i) => {
                                facts.s(i, "form")? == Some("from_import")
                                    && facts.s(i, "module")?.is_some()
                                    && facts.i(i, "level")? == Some(0)
                                    && facts.s(i, "imported")?.is_some()
                                    && facts.s(i, "imported")? == bound
                                    && facts.s(i, "local")? == bound
                            }
                            None => false,
                        };
                }
                names > 0 && all
            }
            // `import M`, one module name, no alias, no dotted name, bound once: which module it takes is the
            // names table's, as a from-import's names are
            Some("Import") => {
                let mut names = 0;
                let mut all = true;
                for taken in facts.bindings_of_statement(id.as_str())? {
                    let super::Taken::Told(bind) = taken else { return Ok("unread") };
                    names += 1;
                    let (bp, bn) = facts.place(bind)?;
                    let bound = facts.s(bind, "name")?;
                    all = all
                        && bound_once(facts, &scope, bound)?
                        && match facts.at("syn.import", bp, bn)? {
                            Some(i) => {
                                facts.s(i, "form")? == Some("import")
                                    && facts.i(i, "level")? == Some(0)
                                    && facts.s(i, "module")?.is_some_and(|m| !m.contains('.'))
                                    && facts.s(i, "module")? == bound
                                    && facts.s(i, "local")? == bound
                            }
                            None => false,
                        };
                }
                names == 1 && all
            }
            Some("Assign") => {
                let targets = super::under(facts, path, node, "targets")?;
                let Some(value) = super::one_under(facts, path, node, "value")? else { return Ok("unread") };
                let name = match targets.as_slice() {
                    [(t, _)] => match facts.binding_at(path, *t)? {
                        super::Taken::Told(bind) if facts.s(bind, "construct")? == Some("assign") => facts.s(bind, "name")?,
                        super::Taken::NotTold(_) => return Ok("unread"),
                        _ => None,
                    },
                    _ => None,
                };
                // an empty list display assigned at the top level, to whatever target
                let empty = match facts.at("syn.literal", path, value)? {
                    Some(l) => facts.s(l, "literal_type")? == Some("list") && facts.i(l, "items")? == Some(0),
                    None => false,
                };
                seen.list = seen.list || empty;
                // the bearer scheme's construction, READ WHOLE (body.rs `scheme_construction`: every argument held
                // to a literal), or a non-empty str literal (a key)
                let widened = match facts.at("syn.call", path, value)? {
                    Some(call) if value != call_node => match super::body::scheme_construction(facts, call)? {
                        "form" | "auto_error_false" => true,
                        "unread" => return Ok("unread"),
                        _ => false,
                    },
                    Some(_) => false,
                    None => match facts.at("syn.literal", path, value)? {
                        Some(l) => {
                            facts.s(l, "literal_type")? == Some("str")
                                && facts.s(l, "value_str")?.is_some_and(|t| !t.is_empty())
                        }
                        None => false,
                    },
                };
                match name {
                    None => false,
                    Some(_) if value == call_node => once,
                    Some(n) => {
                        (empty || widened)
                            && !(n.starts_with("__") && n.ends_with("__"))
                            && bound_once(facts, &scope, Some(n))?
                    }
                }
            }
            Some("AsyncFunctionDef") => {
                let Some(def) = facts.at("syn.definition", path, node)? else { return Ok("unread") };
                match facts.i(def, "decorators")? {
                    Some(0) => match facts.binding_at(path, node)? {
                        super::Taken::NotTold(_) => return Ok("unread"),
                        super::Taken::None => false,
                        super::Taken::Told(bind) => {
                            let bid = facts.id(bind)?;
                            let bound_once = bound_once(facts, &scope, facts.s(bind, "name")?)?;
                            let mut is_taken = false;
                            // whether the name is taken as a guard is read over every binding site of the input
                            if facts.listed("syn.binding_site", None) != super::Listed::Whole {
                                return Ok("unread");
                            }
                            for bs in facts.of("syn.binding_site") {
                                if !super::site_is_told(facts, bs)? {
                                    return Ok("unread");
                                }
                                if facts.s(bs, "site")? == Some(bid.as_str()) {
                                    let (p, n) = facts.place(bs)?;
                                    is_taken = is_taken || taken.contains(&(p.to_string(), n));
                                }
                            }
                            seen.guard = seen.guard || (bound_once && is_taken);
                            bound_once && is_taken
                        }
                    },
                    Some(1) => {
                        let did = facts.id(def)?;
                        let mut registers = false;
                        for dec in facts.known("syn.decorator") {
                            if facts.s(dec, "definition")? == Some(did.as_str()) {
                                registers = facts.b(dec, "is_call")? == Some(true)
                                    && facts.i(dec, "parts")? == Some(2)
                                    && facts.s(dec, "last")?.is_some_and(|l| FIVE.contains(&l))
                                    && facts.s(dec, "receiver")? == b.name.as_deref();
                            }
                        }
                        let own = match facts.binding_at(path, node)? {
                            super::Taken::Told(bind) => bound_once(facts, &scope, facts.s(bind, "name")?)?,
                            super::Taken::NotTold(_) => return Ok("unread"),
                            super::Taken::None => false,
                        };
                        once && own && registers
                    }
                    _ => false,
                }
            }
            _ => false,
        };
        if !listed {
            word = "other";
        }
    }
    Ok(word)
}

/// Whether a binding is read anywhere but at its own place: by a binding site of the input that names it. None
/// where the sites are not whole or one is not told.
fn used(facts: &Facts, bind: &Made) -> Result<Option<bool>, Stop> {
    if facts.listed("syn.binding_site", None) != super::Listed::Whole {
        return Ok(None);
    }
    let id = facts.id(bind)?;
    let own = facts.place(bind)?;
    for bs in facts.of("syn.binding_site") {
        if !super::site_is_told(facts, bs)? {
            return Ok(None);
        }
        if facts.s(bs, "site")? == Some(id.as_str()) && facts.place(bs)? != own {
            return Ok(Some(true));
        }
    }
    Ok(Some(false))
}

/// The places of the references that are the receiver side of a registering decorator: the callee of a decorator's
/// call whose written name has two parts, the last one of the five method attributes.
fn registration_receivers(facts: &Facts) -> Result<BTreeSet<(String, i64)>, Stop> {
    let mut out = BTreeSet::new();
    for dec in facts.known("syn.decorator") {
        if facts.b(dec, "is_call")? != Some(true)
            || facts.i(dec, "parts")? != Some(2)
            || !facts.s(dec, "last")?.is_some_and(|l| FIVE.contains(&l))
        {
            continue;
        }
        let (path, node) = facts.place(dec)?;
        let Some(call) = facts.at("syn.call", path, node)? else { continue };
        if let Some(r) = super::callee(facts, call)? {
            let (p, n) = facts.place(r)?;
            out.insert((p.to_string(), n));
        }
    }
    Ok(out)
}

/// The receivers of every add_middleware call that is a statement of its own and of every middleware decorator
/// (middleware.rs reads the same two forms): each the place of the callee's reference, as
/// `registration_receivers` gives a registration's.
fn middleware_receivers(facts: &Facts) -> Result<BTreeSet<(String, i64)>, Stop> {
    let mut out = BTreeSet::new();
    for c in super::method_calls(facts, &["add_middleware"])? {
        if let Some(r) = super::callee(facts, c)? {
            let (p, n) = facts.place(r)?;
            out.insert((p.to_string(), n));
        }
    }
    for dec in facts.known("syn.decorator") {
        if facts.b(dec, "is_call")? != Some(true) || facts.i(dec, "parts")? != Some(2) || facts.s(dec, "last")? != Some("middleware") {
            continue;
        }
        let (path, node) = facts.place(dec)?;
        let Some(call) = facts.at("syn.call", path, node)? else { continue };
        if let Some(r) = super::callee(facts, call)? {
            let (p, n) = facts.place(r)?;
            out.insert((p.to_string(), n));
        }
    }
    Ok(out)
}

/// The construction call of an application fact.
fn construction<'a>(facts: &Facts<'a>, app: &Made) -> Result<Option<&'a Made>, Stop> {
    match facts.s(app, "call")? {
        Some(id) => facts.by_id("syn.call", id),
        None => Ok(None),
    }
}

/// THE SURFACE WITH THE MIDDLEWARE SET ASIDE: the application's `surface_form` read again by the same test
/// (`surface`), every receiver of an add_middleware call and of a middleware decorator taken as a registration's.
/// `unread` where the construction or its module is not found.
pub(super) fn surface_beside_middleware(facts: &Facts, app: &Made) -> Result<&'static str, Stop> {
    let Some(c) = construction(facts, app)? else { return Ok("unread") };
    let (path, _) = facts.place(c)?;
    let Some(m) = super::module_of(facts, path)? else { return Ok("unread") };
    let b = super::bound(facts, c)?;
    let mut receivers = registration_receivers(facts)?;
    receivers.extend(middleware_receivers(facts)?);
    let (word, _) = surface(facts, &b, super::every_file_read(facts)?, &receivers, facts.s(m, "module")?, path)?;
    Ok(word)
}

/// THE CONSTRUCTION's ARGUMENTS WITH THE MIDDLEWARE SET ASIDE, read whole (mod.rs `arguments_whole`): whether
/// every argument is a keyword `middleware` (no positional, no star of either kind), and whether one such keyword
/// stands. None where the call or its arguments are not told.
pub(super) fn arguments_beside_middleware(facts: &Facts, app: &Made) -> Result<Option<(bool, bool)>, Stop> {
    let Some(c) = construction(facts, app)? else { return Ok(None) };
    let (Some(star), Some(double)) = (facts.b(c, "has_star")?, facts.b(c, "has_double_star")?) else {
        return Ok(None);
    };
    let Some(args) = super::arguments_whole(facts, c)? else { return Ok(None) };
    let mut keyword = false;
    let mut other = star || double;
    for a in &args {
        match facts.s(a, "keyword")? {
            Some("middleware") => keyword = true,
            _ => other = true,
        }
    }
    Ok(Some((!other, keyword)))
}

/// What reaches an application but its own name in its own module, as the facts of the input tell it.
enum Reach {
    /// Facts tell that nothing does.
    Nothing,
    /// Something does or may: an import or a dynamic site of the listed forms stands in the input.
    Something,
    /// An import or its target is not known, or is of a form this code does not know.
    NotTold,
    /// This tree's kinds declare no syn.dynamic_site: no fact tells whether the input holds a computed lookup.
    Absent,
}

/// Whether anything but the application's own name in its own module reaches it. An application is an attribute
/// of its module; these makers make a fact of a registration only where the receiver is written as the
/// application's one name, so every other road to it must be told shut by a fact, or the surface is not
/// `registrations_only`. The roads, each read off the Python half's facts over the WHOLE input:
///   a plain import of a module of the input (`import M`, `import M as X`): it binds a module or a package of the
///     input, through which the application may be written `M.app`; these makers follow nothing through it, so ANY
///     such import counts, whichever module it names (the over-careful side);
///   a from-import that takes the application's name from its module;
///   a from-import that takes as a name the application's module or a package above it;
///   a star import of a module of the input, and any import form this code does not know: not told;
///   a dynamic site (the Python half's closed list of written forms of a computed lookup), anywhere in the input.
/// An import whose target is outside the input reaches no module of the input. A gap of the Python half that
/// withholds the kind of an import, of an import's target or of a dynamic site means the facts held here are not
/// the whole list: not told, never "none".
///
/// WHAT THIS DOES NOT TELL. "No dynamic site" says that none of the half's listed forms is written, and nothing
/// wider: a computed lookup written in none of them gives no fact. That the application is reached by no such
/// lookup is a term a holds stands under, stated in the profile's operand table; it is not established here.
fn reached(facts: &Facts, name: &str, module: Option<&str>, path: &str) -> Result<Reach, Stop> {
    if super::kind_decl(facts.kinds, "syn.dynamic_site").is_none() {
        return Ok(Reach::Absent);
    }
    // what reaches the application is read over every import, target and dynamic site of the input: each list is
    // asked whole first. The loop below stays: it also meets a gap of one fact's extent on these kinds
    for kind in ["syn.import", "syn.import_target", "syn.dynamic_site"] {
        if facts.listed(kind, None) != super::Listed::Whole {
            return Ok(Reach::NotTold);
        }
    }
    for g in facts.of(super::gap_kind(facts.kinds)?) {
        if matches!(facts.s(g, "withholds_kind")?, Some("syn.import" | "syn.import_target" | "syn.dynamic_site")) {
            return Ok(Reach::NotTold);
        }
    }
    let Some(module) = module else { return Ok(Reach::NotTold) };
    let mut something = !facts.of("syn.dynamic_site").is_empty();
    let mut targeted: BTreeSet<&str> = BTreeSet::new();
    for t in facts.of("syn.import_target") {
        if !matches!(t.status, Status::Known) {
            return Ok(Reach::NotTold);
        }
        let Some(import) = facts.s(t, "import")? else { return Ok(Reach::NotTold) };
        targeted.insert(import);
        match facts.b(t, "outside_input")? {
            Some(true) => continue,
            Some(false) => {}
            None => return Ok(Reach::NotTold),
        }
        let Some(i) = facts.by_id("syn.import", import)? else { return Ok(Reach::NotTold) };
        match facts.s(i, "form")? {
            Some("import") | Some("import_as") => something = true,
            Some("from_import") | Some("from_import_as") => {
                let (Some(from), Some(imported)) = (facts.s(t, "module")?, facts.s(i, "imported")?) else {
                    return Ok(Reach::NotTold);
                };
                let taken = format!("{from}.{imported}");
                let its_name = imported == name && (from == module || facts.s(t, "path")? == Some(path));
                let its_module = taken == module || module.strip_prefix(taken.as_str()).is_some_and(|r| r.starts_with('.'));
                something = something || its_name || its_module;
            }
            _ => return Ok(Reach::NotTold),
        }
    }
    // every import of the input has its target told
    for i in facts.of("syn.import") {
        if !matches!(i.status, Status::Known) || !targeted.contains(facts.id(i)?.as_str()) {
            return Ok(Reach::NotTold);
        }
    }
    Ok(if something { Reach::Something } else { Reach::Nothing })
}

/// The surface word of an application bound once to a name, and whether it is `unread` because this tree's Python
/// half writes no fact that tells it (the maker then writes the gap).
fn surface(
    facts: &Facts,
    b: &Bound,
    all_read: bool,
    receivers: &BTreeSet<(String, i64)>,
    module: Option<&str>,
    path: &str,
) -> Result<(&'static str, bool), Stop> {
    let (Some(name), Some(binding), Some(1)) = (&b.name, &b.binding, b.count) else { return Ok(("unread", false)) };
    if !all_read {
        return Ok(("unread", false));
    }
    // every use of the name, and every link of another scope, is read over the whole input: asked whole first
    if facts.listed("syn.binding_site", None) != super::Listed::Whole
        || facts.listed("pysyn.import_link", None) != super::Listed::Whole
    {
        return Ok(("unread", false));
    }
    // the application's own binding: not told, or not there, the surface is not read
    let super::Taken::Told(own) = facts.binding_by_id(binding)? else { return Ok(("unread", false)) };
    let own_place = facts.place(own)?;
    let mut word = "registrations_only";
    for bs in facts.of("syn.binding_site") {
        if !super::site_is_told(facts, bs)? {
            return Ok(("unread", false));
        }
        if facts.s(bs, "site")? != Some(binding.as_str()) {
            continue;
        }
        let place = facts.place(bs)?;
        if place == own_place {
            continue;
        }
        if !receivers.contains(&(place.0.to_string(), place.1)) {
            word = "other";
        }
    }
    // the link of the application's name at the scope that binds it: where the Python half does not know it, or a
    // gap names it, what reads the name is not told, whatever the binding sites say
    let scope = facts.s(own, "scope")?;
    for link in facts.of("pysyn.import_link") {
        if facts.s(link, "name")? != Some(name.as_str()) || facts.s(link, "scope")? != scope {
            continue;
        }
        if !matches!(link.status, Status::Known) {
            return Ok(("unread", false));
        }
        let id = facts.id(link)?;
        for g in facts.of(super::gap_kind(facts.kinds)?) {
            if facts.s(g, "withholds_fact")? == Some(id.as_str()) {
                return Ok(("unread", false));
            }
        }
    }
    // a name another scope reads (a def's or a class's body) is a use this folder does not follow. A link's scope
    // and name are its identity operands, kept on a link that is not known; its site is read only of a link that
    // is known and that no gap names. A link of another scope and of this name that is not told: not told
    for link in facts.of("pysyn.import_link") {
        if facts.s(link, "scope")? == scope {
            continue;
        }
        if !matches!(link.status, Status::Known) || super::named_by_a_gap(facts, link)? {
            if facts.s(link, "name")? == Some(name.as_str()) {
                return Ok(("unread", false));
            }
            continue;
        }
        if facts.s(link, "site")? == Some(binding.as_str()) {
            word = "other";
        }
    }
    Ok(match reached(facts, name, module, path)? {
        Reach::Nothing => (word, false),
        Reach::Something => ("other", false),
        Reach::NotTold => ("unread", false),
        Reach::Absent => ("unread", true),
    })
}

/// The application fact whose call is this syn.call.
pub(super) fn of_call<'a>(facts: &Facts<'a>, call: &Made) -> Result<Option<&'a Made>, Stop> {
    let id = facts.id(call)?;
    for f in facts.known(KIND) {
        if facts.s(f, "call")? == Some(id.as_str()) {
            return Ok(Some(f));
        }
    }
    Ok(None)
}
