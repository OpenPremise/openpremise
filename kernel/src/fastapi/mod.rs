//! The FastAPI profile's fact-makers, the folder named by its kinds file's prefix `fastapi`: the list of steps
//! (`STEPS`), in the order of making, and one module a maker. The profile's input is the Python half's (`Input::Py`):
//! a maker reads the declaration's bytes (by the tree's refusing parse), the checked vocabulary list and the facts the
//! steps before it made (the Python half's among them, read by kind and by operand name through the checked list),
//! and nothing else: no source, no tree, no table of the driver, no rule set, no file and no clock. It calls no
//! function of the evaluator, holds no state between calls, gives no fact an id and no gap an index, and changes no
//! fact an earlier step made. A naming operand's value is given by the one id function of trunk/step.rs.
//!
//! HOW A FACT IS FOUND. Never by a node's number beside another's. A node under another is found by the Python
//! half's syn.enclosure fact (its ancestor, its role, its distance 1): the callee of a call (role `func`), an item of
//! a list display (role `elts`), the value of an assignment (role `value`), the raised expression (role `exc`), a
//! test (role `test`), an annotation (role `annotation`). A name is resolved by its syn.binding_site alone, and a
//! name a `from` import binds by the import's own link fact.
//!
//! The test of an `if` is tied to it the same way: by the enclosure of the comparison (inner the comparison's node,
//! ancestor its statement, role `test`, distance 1) and by nothing else (body.rs, `test_of`). No fact of this
//! folder is found by a place operand.
//!
//! WHAT REACHES AN APPLICATION. A fact of a registration is made only where its receiver is written as the
//! application's one name. So an application's surface reads `registrations_only` only where facts tell that
//! nothing else reaches it: no other use of its name, no plain or star import of a module of the input, no
//! from-import of its name or of its module, no dynamic site in the input (application.rs, `reached`). Where one
//! stands the surface reads `other`, and where no fact tells, `unread`; no route of that application is then of a
//! form a rule holds on.
//!
//! WHAT IS WRITTEN WHERE A THING IS NOT KNOWN. A form word is never null: a form the folder does not know is written
//! as its own word (`other`, `unread`, `outside_form`, `outside_list`), never as a guard and never as a form a rule
//! holds on. A value that is not known is null under a gap of a construct of the profile's kinds file, on the one
//! gap kind of the handed files. A form word that reads `unread` because the Python half writes no fact that tells
//! it at this tree stands under a gap of `fastapi.python_fact_absent` naming the operand. A file the Python half did
//! not accept withholds every kind of this folder for that file (`fastapi.registration_unread`, extent file).
//!
//! THE TRIED VALUES. A decided form says what is written; it does not say the values a cited row was run with.
//! Where a difference from the rows' modules has values (the application's name, the path's shape, a guard's
//! status, detail and header, the method, the count of parameters), a maker writes whether the checked value is
//! one of those tried (tried.rs), and the route's `tried_values` reads `inside` only where each is.
//!
//! Nothing the customer wrote stops a maker. A maker stops only on a fault of ours: the driver hands it another
//! stage's input; the checked list holds a kind this code writes with other operands, or does not hold it; a fact it
//! reads names an operand its kind does not declare.

#![allow(dead_code)] // the facts word reaches the driver; a helper no step of it calls yet is kept

use std::collections::{BTreeMap, BTreeSet};

use self::index::Index;

use crate::eval::kinds::{KindDecl, KindList, Sort};
use crate::json::{self, Value};
use crate::trunk::step::{self, Entry, Handed, Input, Made, PyInput, Returned, Status, Stop};

mod absence;
mod application;
mod body;
mod declared_carrier;
mod declared_public_route;
mod dependency;
mod dispatch;
mod include_router;
mod index;
#[cfg(test)]
mod index_tests;
mod middleware;
mod mount;
mod route;
mod router;
mod tried;

/// The steps' names: a closed list in code, never taken from an input.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Name {
    Application,
    Router,
    DeclaredPublicRoute,
    DeclaredCarrier,
    Dependency,
    Route,
    Include,
    Mount,
    Middleware,
}

impl Name {
    /// The step's name as the driver's lines write it.
    pub const fn word(self) -> &'static str {
        match self {
            Name::Application => "fastapi_application",
            Name::Router => "fastapi_router",
            Name::DeclaredPublicRoute => "fastapi_declared_public_route",
            Name::DeclaredCarrier => "fastapi_declared_carrier",
            Name::Dependency => "fastapi_dependency",
            Name::Route => "fastapi_route",
            Name::Include => "fastapi_include",
            Name::Mount => "fastapi_mount",
            Name::Middleware => "fastapi_middleware",
        }
    }
}

/// The Python half's steps this folder's makers read, by their names in kernel/src/pysyn/mod.rs.
const PY: &[&str] = &["outcome", "modules", "scopes", "shape", "bindings_source", "imports", "bindings_second_run", "census", "links", "resolve"];
const WITH_OWNERS: &[&str] = &[
    "outcome", "modules", "scopes", "shape", "bindings_source", "imports", "bindings_second_run", "census", "links", "resolve",
    "fastapi_application", "fastapi_router",
];
const WITH_CARRIERS: &[&str] = &[
    "outcome", "modules", "scopes", "shape", "bindings_source", "imports", "bindings_second_run", "census", "links", "resolve",
    "fastapi_application", "fastapi_router", "fastapi_declared_carrier",
];
const WITH_DEPENDENCIES: &[&str] = &[
    "outcome", "modules", "scopes", "shape", "bindings_source", "imports", "bindings_second_run", "census", "links", "resolve",
    "fastapi_application", "fastapi_router", "fastapi_dependency",
];

/// The list of steps, in the order of making. The list is handed after the Python half's.
pub const STEPS: &[Entry] = &[
    Entry { name: Name::Application.word(), module: "fastapi/application.rs", step: application::make, reads: PY },
    Entry { name: Name::Router.word(), module: "fastapi/router.rs", step: router::make, reads: PY },
    Entry {
        name: Name::DeclaredPublicRoute.word(),
        module: "fastapi/declared_public_route.rs",
        step: declared_public_route::make,
        reads: &[],
    },
    Entry {
        name: Name::DeclaredCarrier.word(),
        module: "fastapi/declared_carrier.rs",
        step: declared_carrier::make,
        reads: &[],
    },
    Entry { name: Name::Dependency.word(), module: "fastapi/dependency.rs", step: dependency::make, reads: WITH_CARRIERS },
    Entry { name: Name::Route.word(), module: "fastapi/route.rs", step: route::make, reads: WITH_DEPENDENCIES },
    Entry { name: Name::Include.word(), module: "fastapi/include_router.rs", step: include_router::make, reads: WITH_OWNERS },
    Entry { name: Name::Mount.word(), module: "fastapi/mount.rs", step: mount::make, reads: WITH_OWNERS },
    Entry { name: Name::Middleware.word(), module: "fastapi/middleware.rs", step: middleware::make, reads: WITH_OWNERS },
];

/// THE MODULE's CLOSED FORM, one word an application, carried by each of its routes as `module_closed`: what the
/// application's module is, OBSERVED, and no decision of which imports are admitted. The tests, in this order:
/// `more_files` where the input holds another Python file (`input_files` more); `other_statement` where a statement
/// of the module's own body is none of the closed list (`module_statements` other: an from-import is of the list
/// by its form alone, whatever module and names it takes); `other_import` where an import statement stands
/// anywhere else in the module (under a def, a class, an `if`, a `try` or a `with`); else the names the module's
/// imports take, as they stand: `imports:` and, sorted and joined by a comma, the pairs `module.name` its
/// from-imports take and the module names `module` its plain imports take (no pair: a plain import takes no name
/// out of its module). Which
/// names are admitted is not this word's: the rule lines read it against the names table of the cases folder.
/// None where the application's files or statements are not read (`unread`), where the list of the module's
/// statements, or of the bindings or imports of an import statement, is not whole or a fact of it is not known:
/// the route's maker writes it null under `fastapi.width_unread`. The word says nothing of the application's own
/// form or of its registrations' forms: those are the route's form word's and the width word's.
pub(super) fn closed_word(facts: &Facts, app: &Made) -> Result<Option<String>, Stop> {
    let (statements, files) = (facts.s(app, "module_statements")?, facts.s(app, "input_files")?);
    if statements == Some("unread") || files == Some("unread") || statements.is_none() || files.is_none() {
        return Ok(None);
    }
    if files != Some("one") {
        return Ok(Some("more_files".to_string()));
    }
    if statements != Some("closed_list") {
        return Ok(Some("other_statement".to_string()));
    }
    // no import statement anywhere else in the module: read over the module's every statement, the list whole
    let Some(path) = facts.s(app, "path")? else { return Ok(None) };
    if !statements_whole(facts, path)?
        || facts.listed("syn.binding", Some(path)) != Listed::Whole
        || facts.listed("syn.import", Some(path)) != Listed::Whole
    {
        return Ok(None);
    }
    let mut nested = false;
    let mut taken = BTreeSet::new();
    for s in facts.of("syn.statement") {
        if facts.s(s, "path")? != Some(path) {
            continue;
        }
        if !matches!(s.status, Status::Known) {
            return Ok(None);
        }
        // a statement whose class is not told is not read as no import
        match facts.s(s, "statement_class")? {
            None => return Ok(None),
            Some("Import" | "ImportFrom") if !own_body(facts, s)? => nested = true,
            Some("Import") => {
                // the module this import takes, as it stands: one entry, the module's name alone
                for bind in facts.bindings_of_statement(facts.id(s)?.as_str())? {
                    let bind = match bind {
                        Taken::Told(b) => b,
                        Taken::NotTold(_) | Taken::None => return Ok(None),
                    };
                    let (bp, bn) = facts.place(bind)?;
                    let Some(i) = facts.at("syn.import", bp, bn)? else { return Ok(None) };
                    match facts.s(i, "module")? {
                        Some(m) => {
                            taken.insert(m.to_string());
                        }
                        None => return Ok(None),
                    }
                }
            }
            Some("ImportFrom") => {
                // the names this from-import takes, each from its import fact: one not told leaves the word null
                for bind in facts.bindings_of_statement(facts.id(s)?.as_str())? {
                    // a binding not told: the names are not read, and the word is null (no word of place)
                    let bind = match bind {
                        Taken::Told(b) => b,
                        Taken::NotTold(_) | Taken::None => return Ok(None),
                    };
                    let (bp, bn) = facts.place(bind)?;
                    let Some(i) = facts.at("syn.import", bp, bn)? else { return Ok(None) };
                    match (facts.s(i, "module")?, facts.s(i, "imported")?) {
                        (Some(m), Some(n)) => {
                            taken.insert(format!("{m}.{n}"));
                        }
                        _ => return Ok(None),
                    }
                }
            }
            Some(_) => {}
        }
    }
    if nested {
        return Ok(Some("other_import".to_string()));
    }
    Ok(Some(format!("imports:{}", taken.into_iter().collect::<Vec<_>>().join(","))))
}

/// The five method attributes a decided form takes.
pub(super) const FIVE: [&str; 5] = ["get", "post", "put", "patch", "delete"];
pub(super) const Q_FASTAPI: [&str; 2] = ["fastapi.FastAPI", "fastapi.applications.FastAPI"];
pub(super) const Q_ROUTER: [&str; 2] = ["fastapi.APIRouter", "fastapi.routing.APIRouter"];
pub(super) const Q_DEPENDS: [&str; 2] = ["fastapi.Depends", "fastapi.param_functions.Depends"];
pub(super) const Q_SECURITY: [&str; 2] = ["fastapi.Security", "fastapi.param_functions.Security"];
pub(super) const Q_ERROR: [&str; 2] = ["fastapi.HTTPException", "fastapi.exceptions.HTTPException"];
pub(super) const Q_REQUEST: [&str; 3] = ["fastapi.Request", "fastapi.requests.Request", "starlette.requests.Request"];
/// The framework's three markers of a parameter the framework fills from the request (absence.rs).
pub(super) const Q_HEADER: [&str; 2] = ["fastapi.Header", "fastapi.param_functions.Header"];
pub(super) const Q_COOKIE: [&str; 2] = ["fastapi.Cookie", "fastapi.param_functions.Cookie"];
pub(super) const Q_QUERY: [&str; 2] = ["fastapi.Query", "fastapi.param_functions.Query"];

/// The kinds of this folder a file that is not read withholds.
pub(super) const WITHHELD: [&str; 7] = [
    "fastapi.application",
    "fastapi.router",
    "fastapi.route",
    "fastapi.dependency",
    "fastapi.include",
    "fastapi.mount",
    "fastapi.middleware",
];

/// The gap kind's operand the driver gives and a step does not return.
const INDEX: &str = "index";

/// The profile's input, or a stop where the driver hands another stage's.
pub(super) fn input<'a>(given: &'a Handed) -> Result<&'a PyInput, Stop> {
    match given.input {
        Input::Py(p) => Ok(p),
        _ => Err(Stop),
    }
}

/// The declaration's members, where its bytes are one JSON object with no key twice; none otherwise.
pub(super) fn declaration(p: &PyInput) -> Option<Vec<(String, Value)>> {
    match json::parse_unique(&p.declaration) {
        Ok(Value::Obj(m)) => Some(m),
        _ => None,
    }
}

/// The kinds of the Python half from whose facts this folder's makers gather a node's children, or in which they
/// look a node up, by an operand of sort value. A fact of one of them that is not known holds those operands null,
/// so a gathering would pass it over and read the short list as whole. A binding site, an import, an import's
/// target and a link that are not known are read by their own operands' lines and are not listed.
const GATHERED: [&str; 16] = [
    "syn.statement",
    "syn.import",
    "syn.binding",
    "syn.enclosure",
    "syn.call",
    "syn.call_argument",
    "syn.exit",
    "syn.literal",
    "syn.definition",
    "syn.decorator",
    "syn.parameter",
    "syn.reference",
    "syn.node",
    "syn.scope",
    "pysyn.comparison",
    "pysyn.module_name",
];

/// The path a fact of the Python half stands at, where its kind has one.
/// The kinds of the Python half these makers take: every kind a source line of this folder names as the kind of
/// `of`, `known`, `at`, `by_id` or `with_node_id`, and the sixteen of the rule of a file. The folder's kinds program
/// holds this list to the sources' own text, so that a maker that starts to take another kind cannot leave it short.
pub(super) const TAKEN: [&str; 23] = [
    "pysyn.comparison",
    "pysyn.import_link",
    "pysyn.module_name",
    "pysyn.scope_declaration",
    "syn.binding",
    "syn.binding_count",
    "syn.binding_site",
    "syn.call",
    "syn.call_argument",
    "syn.decorator",
    "syn.definition",
    "syn.dynamic_site",
    "syn.enclosure",
    "syn.exit",
    "syn.file_outcome",
    "syn.import",
    "syn.import_target",
    "syn.literal",
    "syn.node",
    "syn.parameter",
    "syn.reference",
    "syn.scope",
    "syn.statement",
];

/// How a WIDE gap is read: a gap of the half that names no fact and withholds a taken kind for more than one fact.
/// The class is the trunk's to say, a line a construct, an extent and a kind; a gap in no line of `WIDE` is
/// `Nothing`, the careful side.
#[derive(Clone, Copy, PartialEq, Eq)]
pub(super) enum Wide {
    /// Nothing of the kind is written within the extent: each file within it is a file not told.
    Nothing,
    /// The list is not whole: the facts of the kind that stand known are true and are read; a reading that takes
    /// the kind as a whole list is not told.
    NotWhole,
    /// The facts within the extent were written known by an earlier step and are dropped from the finished
    /// document: each is not told. This folder reads nothing finer than a file beneath a gap, so it reads as
    /// `Nothing`: each file within the extent is a file not told.
    Dropped,
    /// The facts within the extent are written not known, each under a gap of its own that names it: those are
    /// met one by one already, and the list is not whole.
    NotKnownBeneath,
}

/// The lines of the trunk's table that are not `Nothing`: the construct, the kind withheld, the extents the line
/// was classed at, and the class. The folder's kinds program holds every construct of the tree's kind files that
/// may withhold a taken kind wide to a line of its own table, of which these are the ones not read by default.
pub(super) const WIDE: [(&str, &str, &[&str], Wide); 11] = [
    ("pysyn.root_reads_no_file", "pysyn.module_name", &["input"], Wide::NotWhole),
    ("pysyn.root_not_text", "pysyn.module_name", &["input"], Wide::NotWhole),
    ("pysyn.value_over_bound", "pysyn.module_name", &["input"], Wide::NotWhole),
    ("pysyn.star_import", "syn.binding", &["scope"], Wide::NotWhole),
    ("pysyn.submodule_bound_from_outside", "syn.binding", &["name_in_scope", "scope"], Wide::Dropped),
    ("pysyn.submodule_side_unread", "syn.binding", &["name_in_scope"], Wide::Dropped),
    ("pysyn.namespace_write_dynamic", "syn.binding", &["scope", "name_in_scope", "input"], Wide::Dropped),
    ("pysyn.import_dynamic", "syn.import_target", &["input"], Wide::Dropped),
    ("pysyn.import_system_changed", "pysyn.module_name", &["input"], Wide::Dropped),
    ("pysyn.import_dynamic", "pysyn.import_link", &["input"], Wide::NotKnownBeneath),
    ("pysyn.import_dynamic", "syn.binding_site", &["input"], Wide::NotKnownBeneath),
];

/// THE CLOSED LIST of the gaps on syn.binding that are read AT THEIR OWN EXTENT, through the count: the construct
/// and the extents, a scope or a name in a scope. It is a list and no class: this reading takes less than the
/// file's does, so nothing joins it by likeness; a construct joins by a line here and a row. It rests on this:
/// every maker that takes a binding asks the count of its name, or a site, before it uses it (the folder's print
/// of the readers of a binding); and the half's site maker writes a site not known beneath a gap on bindings.
pub(super) const AT_THEIR_EXTENT: [(&str, &[&str]); 4] = [
    ("pysyn.star_import", &["scope"]),
    ("pysyn.submodule_bound_from_outside", &["name_in_scope", "scope"]),
    ("pysyn.submodule_side_unread", &["name_in_scope"]),
    ("pysyn.namespace_write_dynamic", &["scope", "name_in_scope"]),
];

/// The class of a wide gap by its construct, the kind it withholds and its extent.
fn wide_class(construct: &str, kind: &str, extent: &str) -> Wide {
    WIDE.iter()
        .find(|(c, k, extents, _)| *c == construct && *k == kind && extents.contains(&extent))
        .map_or(Wide::Nothing, |line| line.3)
}

/// WHAT A TAKE OF A BINDING GIVES. A maker of this folder comes to a binding only through the three functions of
/// the accessor that give this (`binding_at`, `binding_by_id`, `bindings_of_statement`): no other code of the
/// folder names the binding kind's id as a take, and the folder's kinds program stops where one does.
#[derive(Clone, Copy)]
pub(super) enum Taken<'a> {
    /// The binding. The count of its name in its scope is told.
    Told(&'a Made),
    /// A binding that is NOT TOLD: the count of its name in its scope is not told (a gap of the closed list
    /// covers the key, or the count's fact is not known or named by a gap), or no binding fact stands at the place
    /// and a gap of the closed list covers a scope of that file. The ground: the count's fact where one stands.
    NotTold(Option<&'a Made>),
    /// No binding there.
    None,
}

/// What the handed gaps say of a kind's list, over the input or at one file.
#[derive(Clone, Copy, PartialEq, Eq)]
pub(super) enum Listed {
    /// A file within the place is a file not told: nothing of the kind is read there.
    NotTold,
    /// The facts that stand are read, and the list is not whole: an absence, a count or a closure over it is not
    /// told.
    NotWhole,
    /// The list is whole.
    Whole,
}

/// A text operand of a handed fact by its name; none where the kind does not declare it or the value is no text.
fn text_of<'m>(kinds: &KindList, f: &'m Made, name: &str) -> Option<&'m str> {
    let names = operands(kinds, &f.kind)?;
    let i = names.iter().position(|n| *n == name)?;
    f.values.get(i)?.as_str()
}

/// The id of a handed fact that is no gap, by the one id function; none where it gives none.
fn id_of(kinds: &KindList, f: &Made) -> Option<String> {
    let decl = kind_decl(kinds, &f.kind)?;
    let names = operands(kinds, &f.kind)?;
    let mut identity = Vec::new();
    for o in decl.operands.iter().filter(|o| o.sort == Sort::Identity) {
        let i = names.iter().position(|n| *n == o.name)?;
        identity.push(f.values.get(i).cloned()?);
    }
    step::fact_id(kinds, &f.kind, &identity).ok()
}

fn path_of<'m>(kinds: &KindList, f: &'m Made) -> Option<&'m str> {
    let names = operands(kinds, &f.kind)?;
    let i = names.iter().position(|n| *n == "path" || *n == "site_path")?;
    f.values.get(i)?.as_str()
}

/// The facts made before a step, read by kind and by operand name through the checked list. A FILE THAT IS NOT
/// TOLD: one in which a fact of a gathered kind is not known. Every fact of the Python half at such a file is left
/// out, its outcome fact and the half's gaps aside, so that the makers read the file as one the half did not
/// accept: no fact of this folder is made for it, and each maker writes the gap that withholds its kind there
/// (`files_unread`). A FILE IS ALSO NOT TOLD where a WIDE gap of the half says so (`Wide`): a gap that names no
/// fact and withholds a taken kind, read once here by its construct, extent and kind.
pub(super) struct Facts<'a> {
    pub kinds: &'a KindList,
    by_kind: BTreeMap<&'a str, Vec<&'a Made>>,
    /// Each file that is not told, with its ground: the first fact of a gathered kind that is not known in it, or
    /// the wide gap that makes it so.
    untold: Vec<(&'a str, &'a Made)>,
    /// A wide gap withholds a taken kind for every file and the input holds no file to name: nothing is told.
    nothing_told: bool,
    /// Each kind whose list a wide gap says is not whole, with the file it says so of (none: every file).
    not_whole: Vec<(&'a str, Option<&'a str>)>,
    /// Each scope, and name of it (none: every name), whose bindings a wide gap of the table covers: the count of
    /// such a name is not told (`count_untold`), whether a count's fact stands or the half made none.
    bindings_untold: Vec<(&'a str, Option<&'a str>)>,
    /// The files that hold a scope a gap of the closed list covers, in whole or in one name; and whether such a
    /// gap names a scope whose file this code cannot find. A take by a place that finds no binding there is not
    /// told: a place does not say which scope the absent binding stood in, so every scope of the file counts.
    covered_files: Vec<&'a str>,
    covered_everywhere: bool,
    /// The handed facts, and for each the place it holds in its kind's list (`by_kind`), none where it is left out:
    /// a fact's id is found in its kind's index of ids by it (`id`).
    made: &'a [Made],
    slot: Vec<Option<usize>>,
    /// The lookups' indexes (index.rs), each built at its first ask.
    index: Index<'a>,
}

impl<'a> Facts<'a> {
    pub fn new(given: &'a Handed) -> Facts<'a> {
        let mut untold: Vec<(&str, &Made)> = Vec::new();
        for f in given.made {
            if GATHERED.contains(&f.kind.as_str())
                && !matches!(f.status, Status::Known)
                && let Some(path) = path_of(given.kinds, f)
                && !untold.iter().any(|(p, _)| *p == path)
            {
                untold.push((path, f));
            }
        }
        let gap = gap_kind(given.kinds).ok();
        // THE WIDE GAPS, read once. The files of the input: the path of every fact of the half that has one (a
        // file's outcome among them); the files the half did not accept keep their own gap and are not made
        // files not told a second time
        let mut files: Vec<&str> = Vec::new();
        let mut refused: Vec<&str> = Vec::new();
        let mut named: Vec<&str> = Vec::new();
        let mut beside: Vec<&str> = Vec::new();
        for f in given.made {
            let of_the_half = f.kind.starts_with("syn.") || f.kind.starts_with("pysyn.");
            if !of_the_half || Some(f.kind.as_str()) == gap {
                continue;
            }
            let Some(p) = path_of(given.kinds, f) else { continue };
            if !files.contains(&p) {
                files.push(p);
            }
            let known = matches!(f.status, Status::Known);
            if f.kind == "syn.file_outcome" && !(known && text_of(given.kinds, f, "outcome") == Some("accepted")) {
                refused.push(p);
            }
            if f.kind == "pysyn.module_name" && known {
                named.push(p);
            }
            // a file that holds a fact of the half beside its outcome: one these makers would read
            if f.kind != "syn.file_outcome" && !beside.contains(&p) {
                beside.push(p);
            }
        }
        let mut nothing_told = false;
        let mut not_whole: Vec<(&str, Option<&str>)> = Vec::new();
        let mut bindings_untold: Vec<(&str, Option<&str>)> = Vec::new();
        let mut covered_files: Vec<&str> = Vec::new();
        let mut covered_everywhere = false;
        for g in given.made {
            if Some(g.kind.as_str()) != gap {
                continue;
            }
            // A GAP WHOSE WITHHELD KIND OR EXTENT CANNOT BE READ (absent, null or no text) is read as nothing
            // told: it could withhold any list, so every list reads not told (`listed`), never whole past it. The
            // driver refuses such a gap from any step (trunk/driver.rs, `returnable`), so only facts handed some
            // other way could hold one
            let (Some(kind), Some(extent)) = (text_of(given.kinds, g, "withholds_kind"), text_of(given.kinds, g, "extent"))
            else {
                nothing_told = true;
                continue;
            };
            if extent == "fact" || text_of(given.kinds, g, "withholds_fact").is_some() || !TAKEN.contains(&kind) {
                continue;
            }
            // THE BINDINGS OF A SCOPE, OR OF ONE NAME OF A SCOPE, in a line of the closed list: read at the gap's
            // own extent, through the count, and no file is made not told. The half makes no count for a key such a
            // gap covers, and a missing count must not read as "no count made". A gap that names no scope falls
            // to the reading by the file, below
            let construct = text_of(given.kinds, g, "construct").unwrap_or("");
            if kind == "syn.binding"
                && AT_THEIR_EXTENT.iter().any(|(c, extents)| *c == construct && extents.contains(&extent))
                && let Some(scope) = text_of(given.kinds, g, "withholds_scope")
            {
                let name = if extent == "name_in_scope" { text_of(given.kinds, g, "withholds_name") } else { None };
                bindings_untold.push((scope, name));
                let of_file = given
                    .made
                    .iter()
                    .find(|s| s.kind == "syn.scope" && id_of(given.kinds, s).as_deref() == Some(scope))
                    .and_then(|s| path_of(given.kinds, s));
                match of_file {
                    Some(p) if !covered_files.contains(&p) => covered_files.push(p),
                    Some(_) => {}
                    None => covered_everywhere = true,
                }
                continue;
            }
            // the one file the extent names; none where it names every file, or names none this code can find
            let file: Option<&str> = match extent {
                "file" | "module" | "surface" | "surface_name" => text_of(given.kinds, g, "withholds_path"),
                "scope" | "name_in_scope" => text_of(given.kinds, g, "withholds_scope").and_then(|id| {
                    given
                        .made
                        .iter()
                        .find(|s| s.kind == "syn.scope" && id_of(given.kinds, s).as_deref() == Some(id))
                        .and_then(|s| path_of(given.kinds, s))
                }),
                _ => None,
            };
            // a file the gap names that is no file of the input is no file this code can find: every file
            let within: Vec<&str> = match file {
                Some(f) if files.contains(&f) => vec![f],
                _ => files.clone(),
            };
            let class = wide_class(construct, kind, extent);
            let nothing = matches!(class, Wide::Nothing | Wide::Dropped);
            if !nothing {
                not_whole.push((kind, file));
            }
            if nothing && within.is_empty() {
                nothing_told = true;
            }
            for p in within {
                // nothing of the kind is told there; or the list of names is not whole and this file, which holds
                // a fact of the half beside its outcome, has no name
                let no_name = kind == "pysyn.module_name" && beside.contains(&p) && !named.contains(&p);
                if (nothing || no_name) && !refused.contains(&p) && !untold.iter().any(|(u, _)| *u == p) {
                    untold.push((p, g));
                }
            }
        }
        let mut by_kind: BTreeMap<&str, Vec<&Made>> = BTreeMap::new();
        let mut slot: Vec<Option<usize>> = Vec::with_capacity(given.made.len());
        for f in given.made {
            let of_the_half = f.kind.starts_with("syn.") || f.kind.starts_with("pysyn.");
            if of_the_half
                && f.kind != "syn.file_outcome"
                && Some(f.kind.as_str()) != gap
                && path_of(given.kinds, f).is_some_and(|p| untold.iter().any(|(u, _)| *u == p))
            {
                slot.push(None);
                continue;
            }
            let list = by_kind.entry(f.kind.as_str()).or_default();
            slot.push(Some(list.len()));
            list.push(f);
        }
        let index = Index::new(given.kinds, &by_kind);
        Facts {
            kinds: given.kinds,
            by_kind,
            untold,
            nothing_told,
            not_whole,
            bindings_untold,
            covered_files,
            covered_everywhere,
            made: given.made,
            slot,
            index,
        }
    }

    /// Whether a file of the input is a file not told. A reading over the whole input (which names a file takes
    /// from a module; where a name is used) does not see that file's imports and binding sites, and answers not
    /// told while this holds.
    pub fn any_untold(&self) -> bool {
        !self.untold.is_empty() || self.nothing_told
    }

    /// THE BINDING AT A PLACE. Not told where no binding fact stands there and a gap of the closed list covers a
    /// scope of that file: beneath such a gap an absent binding is not "none".
    pub fn binding_at(&self, path: &str, node: i64) -> Result<Taken<'a>, Stop> {
        match self.at("syn.binding", path, node)? {
            Some(b) => self.told_binding(b),
            None if self.covered_everywhere || self.covered_files.iter().any(|p| *p == path) => Ok(Taken::NotTold(None)),
            None => Ok(Taken::None),
        }
    }

    /// THE BINDING OF AN ID (the id a binding site or a construction's draft carries).
    pub fn binding_by_id(&self, id: &str) -> Result<Taken<'a>, Stop> {
        match self.by_id("syn.binding", id)? {
            Some(b) => self.told_binding(b),
            // an id does not say its file: beneath a gap of the closed list anywhere in the input, a binding that
            // is not there is not told
            None if self.covered_everywhere || !self.covered_files.is_empty() => Ok(Taken::NotTold(None)),
            None => Ok(Taken::None),
        }
    }

    /// THE BINDINGS OF ONE STATEMENT, in the order made.
    pub fn bindings_of_statement(&self, statement: &str) -> Result<Vec<Taken<'a>>, Stop> {
        let mut out = Vec::new();
        for b in self.of("syn.binding") {
            if self.s(b, "statement")? == Some(statement) {
                out.push(self.told_binding(b)?);
            }
        }
        Ok(out)
    }

    /// A binding fact as a take gives it: the binding only where the count of its name in its scope is told.
    fn told_binding(&self, b: &'a Made) -> Result<Taken<'a>, Stop> {
        Ok(match (self.s(b, "scope")?, self.s(b, "name")?) {
            (Some(scope), Some(name)) => match count_untold(self, scope, name)? {
                Some(ground) => Taken::NotTold(ground),
                None => Taken::Told(b),
            },
            // a binding with no scope or no name cannot be asked: not told (no known fact of the half holds one)
            _ => Taken::NotTold(None),
        })
    }

    /// Whether a wide gap of the table covers the bindings of a name of a scope (no name: of any name of it).
    pub fn bindings_covered(&self, scope: &str, name: Option<&str>) -> bool {
        self.bindings_untold.iter().any(|(s, n)| *s == scope && (name.is_none() || n.is_none() || *n == name))
    }

    /// THE ONE READING OF THE HANDED GAPS FOR A KIND's LIST: over the whole input (no path), or at one file. Not
    /// told where a file within the place is a file not told; not whole where a wide gap says the kind's list is
    /// not whole there; else whole. A reading that takes a kind as a whole list (an absence, a count, a closure)
    /// asks this first and answers as for a thing not told unless the list is whole.
    pub fn listed(&self, kind: &str, path: Option<&str>) -> Listed {
        if self.nothing_told || self.untold.iter().any(|(p, _)| path.is_none_or(|at| at == *p)) {
            return Listed::NotTold;
        }
        let covers = |file: &Option<&str>| match (file, path) {
            (Some(f), Some(at)) => *f == at,
            _ => true,
        };
        if self.not_whole.iter().any(|(k, file)| *k == kind && covers(file)) {
            return Listed::NotWhole;
        }
        Listed::Whole
    }

    /// The facts of one kind, in the order made.
    pub fn of(&self, kind: &str) -> &[&'a Made] {
        self.by_kind.get(kind).map_or(&[], Vec::as_slice)
    }

    /// The facts of one kind that are known, in the order made.
    pub fn known(&self, kind: &str) -> Vec<&'a Made> {
        self.of(kind).iter().copied().filter(|f| matches!(f.status, Status::Known)).collect()
    }

    /// The value of a fact's operand by its name; a stop where its kind does not declare it.
    pub fn v(&self, f: &'a Made, name: &str) -> Result<&'a Value, Stop> {
        let got = self.v_indexed(f, name);
        #[cfg(test)]
        index_tests::pair("v", index_tests::same_value(&got, &self.v_walked(f, name)));
        got
    }

    /// The base's body of `v`: the kind's operands read on each call.
    pub(super) fn v_walked(&self, f: &'a Made, name: &str) -> Result<&'a Value, Stop> {
        let names = operands(self.kinds, &f.kind).ok_or(Stop)?;
        let i = names.iter().position(|n| *n == name).ok_or(Stop)?;
        f.values.get(i).ok_or(Stop)
    }

    /// The answer of `v` from its index (index.rs).
    fn v_indexed(&self, f: &'a Made, name: &str) -> Result<&'a Value, Stop> {
        // the kind's operands, read once a kind (index.rs); a kind no kept fact is of is read as before
        let i = match self.index.operands.get(f.kind.as_str()) {
            Some(names) => names.as_ref().ok_or(Stop)?.iter().position(|n| *n == name).ok_or(Stop)?,
            None => {
                let names = operands(self.kinds, &f.kind).ok_or(Stop)?;
                names.iter().position(|n| *n == name).ok_or(Stop)?
            }
        };
        f.values.get(i).ok_or(Stop)
    }

    pub fn s(&self, f: &'a Made, name: &str) -> Result<Option<&'a str>, Stop> {
        Ok(self.v(f, name)?.as_str())
    }

    pub fn i(&self, f: &'a Made, name: &str) -> Result<Option<i64>, Stop> {
        Ok(match self.v(f, name)? {
            Value::Int(t) => t.parse::<i64>().ok(),
            _ => None,
        })
    }

    pub fn b(&self, f: &'a Made, name: &str) -> Result<Option<bool>, Stop> {
        Ok(match self.v(f, name)? {
            Value::Bool(b) => Some(*b),
            _ => None,
        })
    }

    /// Whether the checked list declares an operand of a kind: an operand a later tree adds is read where it stands.
    pub fn declares(&self, kind: &str, operand: &str) -> bool {
        operands(self.kinds, kind).is_some_and(|names| names.contains(&operand))
    }

    /// The fact's id, by the one id function: its kind and its identity operands' values in declared order.
    pub fn id(&self, f: &Made) -> Result<String, Stop> {
        let got = self.id_indexed(f);
        #[cfg(test)]
        index_tests::pair("id", index_tests::same_eq(&got, &self.id_computed(f)));
        got
    }

    /// The answer of `id` from its index (index.rs).
    fn id_indexed(&self, f: &Made) -> Result<String, Stop> {
        // a kept fact's id is computed once, in its kind's index of ids
        if let Some((kind, at)) = self.kept(f)
            && let Some(cell) = self.index.ids.get(kind)
        {
            return cell.get_or_init(|| index::ids(self, self.of(kind))).each[at].clone();
        }
        self.id_computed(f)
    }

    /// The place of a handed fact in its kind's kept list, found by its place in the handed slice; none for a fact
    /// left out or not handed.
    fn kept(&self, f: &Made) -> Option<(&'a str, usize)> {
        let size = std::mem::size_of::<Made>();
        let off = (f as *const Made as usize).wrapping_sub(self.made.as_ptr() as usize);
        if size == 0 || off % size != 0 || off / size >= self.made.len() {
            return None;
        }
        let at = self.slot[off / size]?;
        let kept = self.made[off / size].kind.as_str();
        let list = self.by_kind.get(kept)?;
        // the same fact, never another at the same place
        if std::ptr::eq(*list.get(at)?, f) { Some((list[0].kind.as_str(), at)) } else { None }
    }

    /// The fact's id by the one id function, computed (the base's body of `id`).
    pub(super) fn id_computed(&self, f: &Made) -> Result<String, Stop> {
        let decl = kind_decl(self.kinds, &f.kind).ok_or(Stop)?;
        let names = operands(self.kinds, &f.kind).ok_or(Stop)?;
        let mut identity = Vec::new();
        for o in decl.operands.iter().filter(|o| o.sort == Sort::Identity) {
            let i = names.iter().position(|n| *n == o.name).ok_or(Stop)?;
            identity.push(f.values.get(i).cloned().ok_or(Stop)?);
        }
        step::fact_id(self.kinds, &f.kind, &identity)
    }

    /// The known fact of a kind at a place (path, node).
    pub fn at(&self, kind: &str, path: &str, node: i64) -> Result<Option<&'a Made>, Stop> {
        let got = self.at_indexed(kind, path, node);
        #[cfg(test)]
        index_tests::pair("at", index_tests::same_one(&got, &self.at_walked(kind, path, node)));
        got
    }

    /// The answer of `at` from its index (index.rs).
    fn at_indexed(&self, kind: &str, path: &str, node: i64) -> Result<Option<&'a Made>, Stop> {
        let Some(cell) = self.index.known_at.get(kind) else { return Ok(None) };
        match cell.get_or_init(|| index::places(self, self.of(kind), true)) {
            Some(by_path) => Ok(by_path.get(path).and_then(|n| n.get(&node)).map(|&at| self.of(kind)[at])),
            None => self.at_walked(kind, path, node),
        }
    }

    /// The walk of `at`, the base's body: it answers where a fact of the kind would stop the index's reads.
    pub(super) fn at_walked(&self, kind: &str, path: &str, node: i64) -> Result<Option<&'a Made>, Stop> {
        for f in self.of(kind) {
            if matches!(f.status, Status::Known) && self.s(f, "path")? == Some(path) && self.i(f, "node")? == Some(node) {
                return Ok(Some(f));
            }
        }
        Ok(None)
    }

    /// The fact of a kind with this id.
    pub fn by_id(&self, kind: &str, id: &str) -> Result<Option<&'a Made>, Stop> {
        let got = self.by_id_indexed(kind, id);
        #[cfg(test)]
        index_tests::pair("by_id", index_tests::same_one(&got, &self.by_id_walked(kind, id)));
        got
    }

    /// The answer of `by_id` from its index (index.rs).
    fn by_id_indexed(&self, kind: &str, id: &str) -> Result<Option<&'a Made>, Stop> {
        let Some(cell) = self.index.ids.get(kind) else { return Ok(None) };
        let ids = cell.get_or_init(|| index::ids(self, self.of(kind)));
        // the walk stops at the first fact whose id stops, where that comes before the first fact of this id
        match (ids.first.get(id), ids.first_stop) {
            (Some(&at), Some(stop)) if stop < at => Err(ids.each[stop].clone().err().unwrap_or(Stop)),
            (None, Some(stop)) => Err(ids.each[stop].clone().err().unwrap_or(Stop)),
            (Some(&at), _) => Ok(Some(self.of(kind)[at])),
            (None, None) => Ok(None),
        }
    }

    /// The walk of `by_id`, the base's body.
    pub(super) fn by_id_walked(&self, kind: &str, id: &str) -> Result<Option<&'a Made>, Stop> {
        for f in self.of(kind) {
            if self.id(f)? == id {
                return Ok(Some(f));
            }
        }
        Ok(None)
    }

    /// The path and node of a fact that sits at a node.
    pub fn place(&self, f: &'a Made) -> Result<(&'a str, i64), Stop> {
        Ok((self.s(f, "path")?.ok_or(Stop)?, self.i(f, "node")?.ok_or(Stop)?))
    }
}

/// A kind's declaration in the checked list.
pub(super) fn kind_decl<'k>(kinds: &'k KindList, kind: &str) -> Option<&'k KindDecl> {
    kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == kind)
}

/// The gap kind this folder writes: the one kind of the handed list that carries a construct operand.
pub(super) fn gap_kind(kinds: &KindList) -> Result<&str, Stop> {
    let found: Vec<&KindDecl> = kinds
        .files
        .iter()
        .flat_map(|f| f.kinds.iter())
        .filter(|k| k.operands.iter().any(|o| o.construct_kind_operand.is_some() && o.construct_extent_operand.is_some()))
        .collect();
    match found.as_slice() {
        [one] => Ok(one.id.as_str()),
        _ => Err(Stop),
    }
}

/// The declared operands of a kind as a step returns them: for a gap kind every operand but `index`.
pub(super) fn operands<'k>(kinds: &'k KindList, kind: &str) -> Option<Vec<&'k str>> {
    let decl = kind_decl(kinds, kind)?;
    let is_gap = decl.operands.iter().any(|o| o.construct_kind_operand.is_some());
    Some(decl.operands.iter().map(|o| o.name.as_str()).filter(|n| !(is_gap && *n == INDEX)).collect())
}

/// A fact as this folder's makers write it before it is returned: its kind and its operands' values by name.
pub(super) struct Draft {
    pub kind: String,
    pub values: Vec<(&'static str, Value)>,
}

impl Draft {
    pub fn known(kind: &str, values: Vec<(&'static str, Value)>) -> Draft {
        Draft { kind: kind.to_string(), values }
    }

    pub fn get(&self, name: &str) -> &Value {
        self.values.iter().find(|(n, _)| *n == name).map_or(&Value::Null, |(_, v)| v)
    }

    pub fn text(&self, name: &str) -> Option<&str> {
        self.get(name).as_str()
    }

    pub fn int(&self, name: &str) -> Option<i64> {
        match self.get(name) {
            Value::Int(t) => t.parse::<i64>().ok(),
            _ => None,
        }
    }

    pub fn bool(&self, name: &str) -> Option<bool> {
        match self.get(name) {
            Value::Bool(b) => Some(*b),
            _ => None,
        }
    }

    pub fn put(&mut self, name: &'static str, v: Value) {
        match self.values.iter_mut().find(|(n, _)| *n == name) {
            Some(slot) => slot.1 = v,
            None => self.values.push((name, v)),
        }
    }
}

/// The drafts in the shared form, their values in declared order; a stop where the checked list does not hold a
/// kind this code writes, or holds it with operands this code does not write.
pub(super) fn finish(kinds: &KindList, drafts: Vec<Draft>) -> Returned {
    let mut out = Vec::with_capacity(drafts.len());
    for d in drafts {
        let names = operands(kinds, &d.kind).ok_or(Stop)?;
        if d.values.len() != names.len() {
            return Err(Stop);
        }
        let mut values = Vec::with_capacity(names.len());
        for n in &names {
            values.push(d.values.iter().find(|(k, _)| k == n).ok_or(Stop)?.1.clone());
        }
        out.push(Made { kind: d.kind, status: Status::Known, values });
    }
    Ok(out)
}

/// The id of a draft that is no gap, by the one id function.
pub(super) fn draft_id(kinds: &KindList, d: &Draft) -> Result<String, Stop> {
    let decl = kind_decl(kinds, &d.kind).ok_or(Stop)?;
    let identity: Vec<Value> =
        decl.operands.iter().filter(|o| o.sort == Sort::Identity).map(|o| d.get(&o.name).clone()).collect();
    step::fact_id(kinds, &d.kind, &identity)
}

/// The six place operands of a fact that sits at a node, first in a draft's values.
pub(super) fn place_of(facts: &Facts, f: &Made) -> Result<Vec<(&'static str, Value)>, Stop> {
    let mut out = Vec::with_capacity(6);
    for n in ["path", "node", "line", "col", "end_line", "end_col"] {
        out.push((n, facts.v(f, n)?.clone()));
    }
    Ok(out)
}

/// Six null place operands: a gap with no place.
pub(super) fn no_place() -> Vec<(&'static str, Value)> {
    ["path", "node", "line", "col", "end_line", "end_col"].into_iter().map(|n| (n, Value::Null)).collect()
}

/// A gap of this folder: its construct, its place, the kind it withholds, the extent, and where the extent is one
/// fact that fact's id and the operand left null (or read `unread`); `met_by` its ground, a fact's kind and id.
pub(super) struct GapOn<'a> {
    pub construct: &'a str,
    pub place: Vec<(&'static str, Value)>,
    pub withholds_kind: &'a str,
    pub extent: &'a str,
    pub withholds_path: Value,
    pub withholds_fact: Option<String>,
    pub withholds_field: Option<&'a str>,
    pub met_by: Option<(&'a str, String)>,
    pub reason: &'a str,
}

/// The gap's draft, in the gap kind's operands but `index`.
pub(super) fn gap(kinds: &KindList, g: GapOn) -> Result<Draft, Stop> {
    let mut values = g.place;
    values.extend([
        ("construct", str_v(g.construct)),
        ("withholds_kind", str_v(g.withholds_kind)),
        ("extent", str_v(g.extent)),
        ("withholds_path", g.withholds_path),
        ("withholds_scope", Value::Null),
        ("origin_scope", Value::Null),
        ("withholds_name", Value::Null),
        ("withholds_fact", g.withholds_fact.map_or(Value::Null, Value::Str)),
        ("withholds_field", g.withholds_field.map_or(Value::Null, str_v)),
        ("cap", Value::Null),
        ("met_by_kind", g.met_by.as_ref().map_or(Value::Null, |(k, _)| str_v(k))),
        ("met_by", g.met_by.map_or(Value::Null, |(_, id)| Value::Str(id))),
        ("gap_reason", str_v(g.reason)),
        ("language", str_v("python")),
    ]);
    Ok(Draft::known(gap_kind(kinds)?, values))
}

/// A gap at extent fact on one operand of a draft, at the draft's own place.
pub(super) fn gap_on_field(
    kinds: &KindList,
    d: &Draft,
    construct: &str,
    field: &'static str,
    reason: &str,
) -> Result<Draft, Stop> {
    gap_on_field_met(kinds, d, construct, field, reason, None)
}

/// A gap of a field with its ground: the fact of the Python half that is not told, by its kind and its id.
pub(super) fn gap_on_field_met(
    kinds: &KindList,
    d: &Draft,
    construct: &str,
    field: &'static str,
    reason: &str,
    met_by: Option<(&str, String)>,
) -> Result<Draft, Stop> {
    let place = ["path", "node", "line", "col", "end_line", "end_col"].into_iter().map(|n| (n, d.get(n).clone())).collect();
    gap(
        kinds,
        GapOn {
            construct,
            place,
            withholds_kind: &d.kind,
            extent: "fact",
            withholds_path: d.get("path").clone(),
            withholds_fact: Some(draft_id(kinds, d)?),
            withholds_field: Some(field),
            met_by,
            reason,
        },
    )
}

/// For each file the Python half did not accept, one gap that withholds `kind` for that file, its ground the file's
/// syn.file_outcome fact. A word of the outcome this code does not know is read as not accepted, never as a stop.
pub(super) fn files_unread(facts: &Facts, kind: &str) -> Result<Vec<Draft>, Stop> {
    let mut out = Vec::new();
    for f in facts.of("syn.file_outcome") {
        if matches!(f.status, Status::Known) && facts.s(f, "outcome")? == Some("accepted") {
            continue;
        }
        out.push(gap(
            facts.kinds,
            GapOn {
                construct: "fastapi.registration_unread",
                place: no_place(),
                withholds_kind: kind,
                extent: "file",
                withholds_path: facts.v(f, "path")?.clone(),
                withholds_fact: None,
                withholds_field: None,
                met_by: Some(("syn.file_outcome", facts.id(f)?)),
                reason: "unread",
            },
        )?);
    }
    // a file in which a fact of a gathered kind is not known: its ground that fact. A file a wide gap of the half
    // makes not told: a gap has no id a maker can name, so the ground is the one the wide gap itself names, where
    // it names one
    let gap_kind = gap_kind(facts.kinds)?;
    for (path, f) in &facts.untold {
        let met_by = if f.kind == gap_kind {
            match (facts.s(f, "met_by_kind")?, facts.s(f, "met_by")?) {
                (Some(k), Some(id)) => Some((k, id.to_string())),
                _ => None,
            }
        } else {
            Some((f.kind.as_str(), facts.id(f)?))
        };
        out.push(gap(
            facts.kinds,
            GapOn {
                construct: "fastapi.python_fact_not_known",
                place: no_place(),
                withholds_kind: kind,
                extent: "file",
                withholds_path: str_v(path),
                withholds_fact: None,
                withholds_field: None,
                met_by,
                reason: "unread",
            },
        )?);
    }
    Ok(out)
}

/// Whether every file of the input was accepted by the Python half and is told.
pub(super) fn every_file_read(facts: &Facts) -> Result<bool, Stop> {
    if !facts.untold.is_empty() {
        return Ok(false);
    }
    for f in facts.of("syn.file_outcome") {
        if !matches!(f.status, Status::Known) || facts.s(f, "outcome")? != Some("accepted") {
            return Ok(false);
        }
    }
    Ok(true)
}

/// An int value.
pub(super) fn int(n: i64) -> Value {
    Value::Int(n.to_string())
}

/// A text value.
pub(super) fn str_v(s: &str) -> Value {
    Value::Str(s.to_string())
}

/// A text or null.
pub(super) fn opt(s: Option<&str>) -> Value {
    s.map_or(Value::Null, str_v)
}

/// The syn.node id of a place.
pub(super) fn node_id(facts: &Facts, path: &str, node: i64) -> Result<String, Stop> {
    step::fact_id(facts.kinds, "syn.node", &[str_v(path), int(node)])
}

/// The nodes that stand directly under a node at a role (syn.enclosure, distance 1), each with its field index, in
/// the order made.
pub(super) fn under(facts: &Facts, path: &str, ancestor: i64, role: &str) -> Result<Vec<(i64, Option<i64>)>, Stop> {
    let got = under_indexed(facts, path, ancestor, role);
    #[cfg(test)]
    index_tests::pair("under", index_tests::same_eq(&got, &under_walked(facts, path, ancestor, role)));
    got
}

/// The answer of `under` from its index (index.rs).
fn under_indexed(facts: &Facts, path: &str, ancestor: i64, role: &str) -> Result<Vec<(i64, Option<i64>)>, Stop> {
    let want = node_id(facts, path, ancestor)?;
    let Some(by_key) = facts.index.under.get_or_init(|| index::under(facts)) else {
        return under_walked(facts, path, ancestor, role);
    };
    let list = facts.of("syn.enclosure");
    let mut out = Vec::new();
    let found = by_key.get(path).and_then(|a| a.get(want.as_str())).and_then(|r| r.get(role));
    for &at in found.map_or(&[][..], Vec::as_slice) {
        let e = list[at];
        out.push((facts.i(e, "node")?.ok_or(Stop)?, facts.i(e, "field_index")?));
    }
    Ok(out)
}

/// The walk of `under`, the base's body: it answers where an enclosure would stop the index's reads.
pub(super) fn under_walked(facts: &Facts, path: &str, ancestor: i64, role: &str) -> Result<Vec<(i64, Option<i64>)>, Stop> {
    let want = node_id(facts, path, ancestor)?;
    let mut out = Vec::new();
    for e in facts.of("syn.enclosure") {
        if matches!(e.status, Status::Known)
            && facts.s(e, "path")? == Some(path)
            && facts.i(e, "distance")? == Some(1)
            && facts.s(e, "role")? == Some(role)
            && facts.s(e, "ancestor")? == Some(want.as_str())
        {
            out.push((facts.i(e, "node")?.ok_or(Stop)?, facts.i(e, "field_index")?));
        }
    }
    Ok(out)
}

/// The one node directly under a node at a role; none where there is none or more than one.
pub(super) fn one_under(facts: &Facts, path: &str, ancestor: i64, role: &str) -> Result<Option<i64>, Stop> {
    let found = under(facts, path, ancestor, role)?;
    Ok(match found.as_slice() {
        [(n, _)] => Some(*n),
        _ => None,
    })
}

/// Whether a node stands directly under another at a role.
pub(super) fn is_under(facts: &Facts, path: &str, inner: i64, ancestor: i64, role: &str) -> Result<bool, Stop> {
    Ok(under(facts, path, ancestor, role)?.iter().any(|(n, _)| *n == inner))
}

/// The syn.reference that is the callee of a call: the reference at the node under the call at role `func`.
pub(super) fn callee<'a>(facts: &Facts<'a>, call: &'a Made) -> Result<Option<&'a Made>, Stop> {
    let (path, node) = facts.place(call)?;
    match one_under(facts, path, node, "func")? {
        Some(n) => facts.at("syn.reference", path, n),
        None => Ok(None),
    }
}

/// The binding site of a reference, WHERE IT IS TOLD: it stands known and no gap names it. None else: no site at
/// the place, a site not known, or a site a gap names; the three are not told apart here (`told` tells them).
pub(super) fn site<'a>(facts: &Facts<'a>, reference: &'a Made) -> Result<Option<&'a Made>, Stop> {
    let (path, node) = facts.place(reference)?;
    match facts.at("syn.binding_site", path, node)? {
        Some(bs) if site_is_told(facts, bs)? => Ok(Some(bs)),
        _ => Ok(None),
    }
}

/// What the Python half tells of a reference's binding site.
pub(super) enum Told<'a> {
    /// The known binding site at the reference's place, named by no gap.
    Site(&'a Made),
    /// No binding site stands at the place.
    None,
    /// NOT TOLD: the binding site at the place is not known, or a gap names it. The fact itself.
    NotTold(&'a Made),
}

/// THE MODULE's STATEMENTS AS A WHOLE LIST: whether the list of syn.statement of a file is whole, by the one
/// whole-list test of a kind at a file (`kind_whole`). A reading of the module's closed form asks this first and is
/// null (`unread`) unless it is whole.
pub(super) fn statements_whole(facts: &Facts, path: &str) -> Result<bool, Stop> {
    kind_whole(facts, "syn.statement", path)
}

/// THE WHOLE-LIST TEST OF A KIND AT A FILE: whether the list of the kind's facts of a file is whole. Not whole
/// where the handed gaps' one reading (`listed`) says it is not whole or not told there, and besides where a gap of
/// ANY extent withholds that kind at that file or at no file it names (a gap that names one fact: the fact may
/// stand missing, and a list short by it would read as whole; `listed` passes over a gap of extent `fact`), or
/// whose withheld kind cannot be read, or where a fact of the kind at the file is not known. The module's statements ask it (`statements_whole`), and so
/// does the handler's return, for each of syn.statement, syn.exit and syn.literal (route.rs, `handler_return`,
/// `returned_constants`).
pub(super) fn kind_whole(facts: &Facts, kind: &str, path: &str) -> Result<bool, Stop> {
    if facts.listed(kind, Some(path)) != Listed::Whole {
        return Ok(false);
    }
    for g in facts.of(gap_kind(facts.kinds)?) {
        // a gap whose withheld kind cannot be read (absent, null or no text) could withhold this list: not whole
        match text_of(facts.kinds, g, "withholds_kind") {
            None => return Ok(false),
            Some(k) if k != kind => continue,
            Some(_) => {}
        }
        match facts.s(g, "withholds_path")? {
            Some(p) if p != path => {}
            _ => return Ok(false),
        }
    }
    for s in facts.of(kind) {
        if facts.s(s, "path")? == Some(path) && !matches!(s.status, Status::Known) {
            return Ok(false);
        }
    }
    Ok(true)
}

/// Whether a gap names a fact as the one it withholds.
pub(super) fn named_by_a_gap(facts: &Facts, f: &Made) -> Result<bool, Stop> {
    let got = named_by_a_gap_indexed(facts, f);
    #[cfg(test)]
    index_tests::pair("named_by_a_gap", index_tests::same_eq(&got, &named_by_a_gap_walked(facts, f)));
    got
}

/// The answer of `named_by_a_gap` from its index (index.rs).
fn named_by_a_gap_indexed(facts: &Facts, f: &Made) -> Result<bool, Stop> {
    let id = facts.id(f)?;
    let gap = gap_kind(facts.kinds)?;
    match facts.index.withheld.get_or_init(|| index::withheld(facts, gap)) {
        Some(named) => Ok(named.contains(id.as_str())),
        None => named_by_a_gap_walked(facts, f),
    }
}

/// The walk of `named_by_a_gap`, the base's body.
pub(super) fn named_by_a_gap_walked(facts: &Facts, f: &Made) -> Result<bool, Stop> {
    let id = facts.id(f)?;
    for g in facts.of(gap_kind(facts.kinds)?) {
        if facts.s(g, "withholds_fact")? == Some(id.as_str()) {
            return Ok(true);
        }
    }
    Ok(false)
}

/// Whether a binding site is TOLD: it stands known and no gap names it. Asked by the reader of one reference's
/// site (`told`), by the reader of a site by its place (`site`, and `qualified`, `names` and `calls` through it)
/// and by each loop over the sites of the whole input: every reader of a binding site's VALUES in this folder
/// (the accessor's first pass over the facts reads a site's path alone, and takes no site as told). A site a
/// gap names is not told whatever it holds: the half writes such a site not known, and a known one is not
/// trusted here.
pub(super) fn site_is_told(facts: &Facts, bs: &Made) -> Result<bool, Stop> {
    Ok(matches!(bs.status, Status::Known) && !named_by_a_gap(facts, bs)?)
}

/// The three-way answer for a reference: `site` gives the told site and none otherwise, and cannot tell a name
/// with no site from a name whose site is not told. A maker that asks a name and is not told answers not read.
pub(super) fn told<'a>(facts: &Facts<'a>, reference: &'a Made) -> Result<Told<'a>, Stop> {
    let got = told_indexed(facts, reference);
    #[cfg(test)]
    index_tests::pair("told", index_tests::same_told(&got, &told_walked(facts, reference)));
    got
}

/// The answer of `told` from its index (index.rs).
fn told_indexed<'a>(facts: &Facts<'a>, reference: &'a Made) -> Result<Told<'a>, Stop> {
    let (path, node) = facts.place(reference)?;
    let Some(by_path) = facts.index.sites_at.get_or_init(|| index::places(facts, facts.of("syn.binding_site"), false)) else {
        return told_walked(facts, reference);
    };
    Ok(match by_path.get(path).and_then(|n| n.get(&node)) {
        Some(&at) => {
            let bs = facts.of("syn.binding_site")[at];
            if site_is_told(facts, bs)? {
                Told::Site(bs)
            } else {
                Told::NotTold(bs)
            }
        }
        None => Told::None,
    })
}

/// The walk of `told`, the base's body.
pub(super) fn told_walked<'a>(facts: &Facts<'a>, reference: &'a Made) -> Result<Told<'a>, Stop> {
    let (path, node) = facts.place(reference)?;
    for bs in facts.of("syn.binding_site") {
        if facts.s(bs, "path")? == Some(path) && facts.i(bs, "node")? == Some(node) {
            return Ok(if site_is_told(facts, bs)? { Told::Site(bs) } else { Told::NotTold(bs) });
        }
    }
    Ok(Told::None)
}

/// For each file, the first known call whose callee's binding site is not told, with that site. What such a call
/// makes is not told: it may make an application, a router or a dependency's marker.
pub(super) fn callees_not_told<'a>(facts: &Facts<'a>) -> Result<Vec<(&'a str, &'a Made)>, Stop> {
    let mut out: Vec<(&str, &Made)> = Vec::new();
    for c in facts.known("syn.call") {
        let (path, _) = facts.place(c)?;
        if out.iter().any(|(p, _)| *p == path) {
            continue;
        }
        if let Some(r) = callee(facts, c)?
            && let Told::NotTold(bs) = told(facts, r)?
        {
            out.push((path, bs));
        }
    }
    Ok(out)
}

/// For each file that holds a call whose callee is not told, one gap that withholds `kind` for that file, its
/// ground the site. Written by the maker of each kind such a call can make, for its own kind alone; no fact of
/// the file is hidden.
pub(super) fn callee_gaps(facts: &Facts, kind: &str) -> Result<Vec<Draft>, Stop> {
    let mut out = Vec::new();
    for (path, bs) in callees_not_told(facts)? {
        out.push(gap(
            facts.kinds,
            GapOn {
                construct: "fastapi.callee_not_told",
                place: no_place(),
                withholds_kind: kind,
                extent: "file",
                withholds_path: str_v(path),
                withholds_fact: None,
                withholds_field: None,
                met_by: Some(("syn.binding_site", facts.id(bs)?)),
                reason: "unread",
            },
        )?);
    }
    Ok(out)
}

/// The count of a name's bindings in a scope that is NOT TOLD: its fact, where the fact stands and is not known,
/// or a gap names it; none where the count is told or no count is made. `scope` and `name` are the count's
/// identity operands, kept on a fact that is not known, so the fact is found before its status is asked. A caller
/// that would read a count as not once asks this first: not told is not "not once".
///
/// AND where a wide gap of the table covers the bindings of that name in that scope (`bindings_covered`): then the
/// count is not told whether its fact stands known, stands not known, or the half made none. The answer is none
/// where the count is told; else the ground: the count's fact where one stands, none where the half made none.
pub(super) fn count_untold<'a>(facts: &Facts<'a>, scope: &str, name: &str) -> Result<Option<Option<&'a Made>>, Stop> {
    let got = count_untold_indexed(facts, scope, name);
    #[cfg(test)]
    index_tests::pair("count_untold", index_tests::same_count(&got, &count_untold_walked(facts, scope, name)));
    got
}

/// The answer of `count_untold` from its index (index.rs).
fn count_untold_indexed<'a>(facts: &Facts<'a>, scope: &str, name: &str) -> Result<Option<Option<&'a Made>>, Stop> {
    let Some(by_key) = facts.index.counts.get_or_init(|| index::counts(facts)) else {
        return count_untold_walked(facts, scope, name);
    };
    let covered = facts.bindings_covered(scope, Some(name));
    if let Some(&at) = by_key.get(scope).and_then(|n| n.get(name)) {
        let c = facts.of("syn.binding_count")[at];
        // a count whose number is null is not told, whatever its status says
        let untold =
            covered || !matches!(c.status, Status::Known) || named_by_a_gap(facts, c)? || facts.i(c, "count")?.is_none();
        return Ok(if untold { Some(Some(c)) } else { None });
    }
    Ok(if covered { Some(None) } else { None })
}

/// The walk of `count_untold`, the base's body.
pub(super) fn count_untold_walked<'a>(facts: &Facts<'a>, scope: &str, name: &str) -> Result<Option<Option<&'a Made>>, Stop> {
    let covered = facts.bindings_covered(scope, Some(name));
    for c in facts.of("syn.binding_count") {
        if facts.s(c, "scope")? == Some(scope) && facts.s(c, "name")? == Some(name) {
            // a count whose number is null is not told, whatever its status says
            let untold = covered
                || !matches!(c.status, Status::Known)
                || named_by_a_gap(facts, c)?
                || facts.i(c, "count")?.is_none();
            return Ok(if untold { Some(Some(c)) } else { None });
        }
    }
    Ok(if covered { Some(None) } else { None })
}

/// Whether the count of a name's bindings in a scope is not told.
pub(super) fn count_not_told(facts: &Facts, scope: &str, name: &str) -> Result<bool, Stop> {
    Ok(count_untold(facts, scope, name)?.is_some())
}

/// Whether any count of a scope's names is not told.
pub(super) fn scope_count_not_told(facts: &Facts, scope: &str) -> Result<bool, Stop> {
    // a wide gap covers the bindings of the scope, or of one name of it: a count of the scope is not told
    if facts.bindings_covered(scope, None) {
        return Ok(true);
    }
    for c in facts.of("syn.binding_count") {
        if facts.s(c, "scope")? == Some(scope)
            && (!matches!(c.status, Status::Known) || named_by_a_gap(facts, c)? || facts.i(c, "count")?.is_none())
        {
            return Ok(true);
        }
    }
    Ok(false)
}

/// The qualified name a reference resolves to outside the input: its root's, and the rest of the written name.
pub(super) fn qualified(facts: &Facts, reference: &Made) -> Result<Option<String>, Stop> {
    let Some(bs) = site(facts, reference)? else { return Ok(None) };
    if facts.s(bs, "target")? != Some("outside_input") {
        return Ok(None);
    }
    let (Some(dotted), Some(root)) = (facts.s(reference, "dotted")?, facts.s(reference, "root")?) else {
        return Ok(None);
    };
    // the rest of the written name after its root; where the name does not begin with its root, none
    let Some(rest) = dotted.strip_prefix(root) else { return Ok(None) };
    Ok(facts.s(bs, "qualified")?.map(|q| format!("{q}{rest}")))
}

/// Whether a reference is written as the bare name `name` and resolves to that name of the package `fastapi`: the
/// spelling the cited rows' statements give (`from fastapi import NAME`, no alias), the import that binds it a
/// statement of the module's own body. An alias, a dotted name through a plain import and an import from a
/// submodule reach the same object and are not this spelling; an import under an `if`, a `try` or a `with` of the
/// module may import nothing, and is not the statements' import.
/// THREE ANSWERS: yes, no, and none where the binding the name resolves to is not told.
pub(super) fn bare(facts: &Facts, reference: &Made, name: &str) -> Result<Option<bool>, Stop> {
    if facts.s(reference, "form")? != Some("name")
        || facts.s(reference, "dotted")? != Some(name)
        || qualified(facts, reference)?.as_deref() != Some(format!("fastapi.{name}").as_str())
    {
        return Ok(Some(false));
    }
    // the one binding the name resolves to, and the statement that binding stands in
    let bs = match told(facts, reference)? {
        Told::Site(bs) => bs,
        Told::NotTold(_) => return Ok(None),
        Told::None => return Ok(Some(false)),
    };
    let binding = match facts.s(bs, "site")? {
        Some(id) => match facts.binding_by_id(id)? {
            Taken::Told(b) => b,
            Taken::NotTold(_) => return Ok(None),
            Taken::None => return Ok(Some(false)),
        },
        None => return Ok(Some(false)),
    };
    Ok(Some(match facts.s(binding, "statement")? {
        Some(id) => match facts.by_id("syn.statement", id)? {
            Some(s) => own_body(facts, s)?,
            None => false,
        },
        None => false,
    }))
}

/// Whether a statement is one of its module's own body: owned by no other statement and no definition.
pub(super) fn own_body(facts: &Facts, s: &Made) -> Result<bool, Stop> {
    Ok(facts.s(s, "body_field")? == Some("module")
        && matches!(facts.v(s, "owner_statement")?, Value::Null)
        && matches!(facts.v(s, "owner_definition")?, Value::Null))
}

/// Whether a definition is a statement of its module's own body: its statement is owned by no other statement and
/// no definition. A def under an `if`, a `try` or a `with` of the module is bound in the module's scope and is not
/// one: the cited rows' statements make a registration and a guard at the module's top level.
pub(super) fn module_statement(facts: &Facts, definition: &Made) -> Result<bool, Stop> {
    let (path, node) = facts.place(definition)?;
    match facts.at("syn.statement", path, node)? {
        Some(s) => own_body(facts, s),
        None => Ok(false),
    }
}

/// Whether a reference resolves to one of the names.
pub(super) fn names(facts: &Facts, reference: &Made, any: &[&str]) -> Result<bool, Stop> {
    Ok(qualified(facts, reference)?.is_some_and(|q| any.contains(&q.as_str())))
}

/// Whether a call's callee resolves to one of the names.
pub(super) fn calls(facts: &Facts, call: &Made, any: &[&str]) -> Result<bool, Stop> {
    match callee(facts, call)? {
        Some(r) => names(facts, r, any),
        None => Ok(false),
    }
}

/// The one syn.binding of the input a reference of form name resolves to: its site, where the name has one site.
pub(super) fn binding_of<'a>(facts: &Facts<'a>, reference: &'a Made) -> Result<Taken<'a>, Stop> {
    if facts.s(reference, "form")? != Some("name") {
        return Ok(Taken::None);
    }
    let bs = match told(facts, reference)? {
        Told::Site(bs) => bs,
        // the site is not known, or a gap names it: what the name is bound to is not told
        Told::NotTold(bs) => return Ok(Taken::NotTold(Some(bs))),
        Told::None => return Ok(Taken::None),
    };
    if facts.s(bs, "target")? != Some("binding_in_input") || facts.i(bs, "sites")? != Some(1) {
        return Ok(Taken::None);
    }
    match facts.s(bs, "site")? {
        Some(id) => facts.binding_by_id(id),
        None => Ok(Taken::None),
    }
}

/// The pysyn.module_name fact of a path.
pub(super) fn module_of<'a>(facts: &Facts<'a>, path: &str) -> Result<Option<&'a Made>, Stop> {
    let got = module_of_indexed(facts, path);
    #[cfg(test)]
    index_tests::pair("module_of", index_tests::same_one(&got, &module_of_walked(facts, path)));
    got
}

/// The answer of `module_of` from its index (index.rs).
fn module_of_indexed<'a>(facts: &Facts<'a>, path: &str) -> Result<Option<&'a Made>, Stop> {
    match facts.index.modules.get_or_init(|| index::first_by(facts, "pysyn.module_name", "path", true)) {
        Some(by_path) => Ok(by_path.get(path).map(|&at| facts.of("pysyn.module_name")[at])),
        None => module_of_walked(facts, path),
    }
}

/// The walk of `module_of`, the base's body.
pub(super) fn module_of_walked<'a>(facts: &Facts<'a>, path: &str) -> Result<Option<&'a Made>, Stop> {
    for m in facts.of("pysyn.module_name") {
        if matches!(m.status, Status::Known) && facts.s(m, "path")? == Some(path) {
            return Ok(Some(m));
        }
    }
    Ok(None)
}

/// The id of a path's module scope.
pub(super) fn module_scope(facts: &Facts, path: &str) -> Result<Option<String>, Stop> {
    let got = module_scope_indexed(facts, path);
    #[cfg(test)]
    index_tests::pair("module_scope", index_tests::same_eq(&got, &module_scope_walked(facts, path)));
    got
}

/// The answer of `module_scope` from its index (index.rs).
fn module_scope_indexed(facts: &Facts, path: &str) -> Result<Option<String>, Stop> {
    match facts.index.module_scopes.get_or_init(|| index::module_scopes(facts)) {
        Some(by_path) => match by_path.get(path) {
            Some(&at) => Ok(Some(facts.id(facts.of("syn.scope")[at])?)),
            None => Ok(None),
        },
        None => module_scope_walked(facts, path),
    }
}

/// The walk of `module_scope`, the base's body.
pub(super) fn module_scope_walked(facts: &Facts, path: &str) -> Result<Option<String>, Stop> {
    for s in facts.of("syn.scope") {
        if facts.s(s, "path")? == Some(path) && facts.s(s, "scope_kind")? == Some("module") {
            return Ok(Some(facts.id(s)?));
        }
    }
    Ok(None)
}

/// The count of bindings of a name in a scope (syn.binding_count's `count`); none where no count is made, and
/// none, by a test of its own before the count is read, where the count is not told (`count_untold`).
pub(super) fn binding_count(facts: &Facts, scope: &str, name: &str) -> Result<Option<i64>, Stop> {
    let got = binding_count_indexed(facts, scope, name);
    #[cfg(test)]
    index_tests::pair("binding_count", index_tests::same_eq(&got, &binding_count_walked(facts, scope, name)));
    got
}

/// The answer of `binding_count` from its index (index.rs).
fn binding_count_indexed(facts: &Facts, scope: &str, name: &str) -> Result<Option<i64>, Stop> {
    let Some(by_key) = facts.index.counts.get_or_init(|| index::counts(facts)) else {
        return binding_count_walked(facts, scope, name);
    };
    if let Some(&at) = by_key.get(scope).and_then(|n| n.get(name)) {
        let c = facts.of("syn.binding_count")[at];
        if !matches!(c.status, Status::Known) || named_by_a_gap(facts, c)? || facts.bindings_covered(scope, Some(name)) {
            return Ok(None);
        }
        return facts.i(c, "count");
    }
    Ok(None)
}

/// The walk of `binding_count`, the base's body.
pub(super) fn binding_count_walked(facts: &Facts, scope: &str, name: &str) -> Result<Option<i64>, Stop> {
    for c in facts.of("syn.binding_count") {
        if facts.s(c, "scope")? == Some(scope) && facts.s(c, "name")? == Some(name) {
            if !matches!(c.status, Status::Known)
                || named_by_a_gap(facts, c)?
                || facts.bindings_covered(scope, Some(name))
            {
                return Ok(None);
            }
            return facts.i(c, "count");
        }
    }
    Ok(None)
}

/// THE ONE READING OF A CALL's ARGUMENTS AS WHOLE, in the order made: every reading of these makers that takes a
/// call's arguments goes through it, and none walks the argument facts by itself. It asks (a) that the call's fact
/// is known and tells its positional count and its keyword count, and (b) that the argument facts that name the
/// call, each known, are exactly as many as the call's positional count plus its keyword count. None where either
/// does not hold: the list is not whole (an argument fact a gap of one fact withholds stands missing, and a short
/// list would read as whole), and the caller answers `unread`, or its own word for a thing not told. A call with a
/// star or a double star argument has argument facts the two counts do not count (the half counts neither), so its
/// arguments are not read whole here: a caller that reads such a call as of another form asks `has_star` and
/// `has_double_star` first.
pub(super) fn arguments_whole<'a>(facts: &Facts<'a>, call: &Made) -> Result<Option<Vec<&'a Made>>, Stop> {
    let got = arguments_whole_indexed(facts, call);
    #[cfg(test)]
    index_tests::pair("arguments_whole", index_tests::same_list(&got, &arguments_whole_walked(facts, call)));
    got
}

/// The answer of `arguments_whole` from its index (index.rs).
fn arguments_whole_indexed<'a>(facts: &Facts<'a>, call: &Made) -> Result<Option<Vec<&'a Made>>, Stop> {
    if facts.index.arguments.get_or_init(|| index::all_by(facts, "syn.call_argument", "call", false)).is_none() {
        return arguments_whole_walked(facts, call);
    }
    if !matches!(call.status, Status::Known) {
        return Ok(None);
    }
    let (Some(positional), Some(keywords)) = (facts.i(call, "positional")?, facts.i(call, "keywords")?) else {
        return Ok(None);
    };
    let id = facts.id(call)?;
    let mut out = Vec::new();
    if let Some(Some(by_call)) = facts.index.arguments.get()
        && let Some(list) = by_call.get(id.as_str())
    {
        let all = facts.of("syn.call_argument");
        for &at in list {
            let a = all[at];
            if !matches!(a.status, Status::Known) {
                return Ok(None);
            }
            out.push(a);
        }
    }
    if out.len() as i64 != positional + keywords {
        return Ok(None);
    }
    Ok(Some(out))
}

/// The walk of `arguments_whole`, the base's body.
pub(super) fn arguments_whole_walked<'a>(facts: &Facts<'a>, call: &Made) -> Result<Option<Vec<&'a Made>>, Stop> {
    if !matches!(call.status, Status::Known) {
        return Ok(None);
    }
    let (Some(positional), Some(keywords)) = (facts.i(call, "positional")?, facts.i(call, "keywords")?) else {
        return Ok(None);
    };
    let id = facts.id(call)?;
    let mut out = Vec::new();
    for a in facts.of("syn.call_argument") {
        if facts.s(a, "call")? == Some(id.as_str()) {
            if !matches!(a.status, Status::Known) {
                return Ok(None);
            }
            out.push(*a);
        }
    }
    if out.len() as i64 != positional + keywords {
        return Ok(None);
    }
    Ok(Some(out))
}

/// A call's argument at a position, or by a keyword where none stands at the position.
pub(super) fn argument<'a>(args: &[&'a Made], facts: &Facts<'a>, position: i64, keyword: &str) -> Result<Option<&'a Made>, Stop> {
    for a in args {
        if facts.i(a, "position")? == Some(position) && !facts.b(a, "is_star")?.unwrap_or(false) {
            return Ok(Some(a));
        }
    }
    for a in args {
        if facts.s(a, "keyword")? == Some(keyword) {
            return Ok(Some(a));
        }
    }
    Ok(None)
}

/// The syn.literal an argument names, where its form is a literal or a container display.
pub(super) fn literal_of<'a>(facts: &Facts<'a>, arg: &'a Made) -> Result<Option<&'a Made>, Stop> {
    match facts.s(arg, "literal")? {
        Some(id) => facts.by_id("syn.literal", id),
        None => Ok(None),
    }
}

/// A str literal's text, where the argument is one str literal.
pub(super) fn str_literal<'a>(facts: &Facts<'a>, arg: &'a Made) -> Result<Option<&'a str>, Stop> {
    if facts.s(arg, "form")? != Some("literal") {
        return Ok(None);
    }
    match literal_of(facts, arg)? {
        Some(l) if facts.s(l, "literal_type")? == Some("str") => facts.s(l, "value_str"),
        _ => Ok(None),
    }
}

/// The form word and the text of an argument that is to be one str literal: (`absent`, the empty text) where there
/// is none; (`str_literal`, its text); (`other`, null).
pub(super) fn text_form<'a>(facts: &Facts<'a>, arg: Option<&'a Made>) -> Result<(&'static str, Value), Stop> {
    Ok(match arg {
        None => ("absent", str_v("")),
        Some(a) => match str_literal(facts, a)? {
            Some(t) => ("str_literal", str_v(t)),
            None => ("other", Value::Null),
        },
    })
}

/// The form word and the count of a `dependencies=` argument: (`absent`, 0); (`list_literal`, its items); (`other`,
/// null) where it is no list display or holds a spread.
pub(super) fn dependencies_form<'a>(facts: &Facts<'a>, args: &[&'a Made]) -> Result<(&'static str, Value, Option<&'a Made>), Stop> {
    let mut found = None;
    for a in args {
        if facts.s(a, "keyword")? == Some("dependencies") {
            found = Some(*a);
        }
    }
    let Some(a) = found else { return Ok(("absent", int(0), None)) };
    if facts.s(a, "form")? == Some("container_literal") {
        if let Some(l) = literal_of(facts, a)? {
            if facts.s(l, "literal_type")? == Some("list") && facts.b(l, "has_spread")? == Some(false) {
                if let Some(n) = facts.i(l, "items")? {
                    return Ok(("list_literal", int(n), Some(l)));
                }
            }
        }
    }
    Ok(("other", Value::Null, None))
}

/// What a construction (an application or a router) is bound to: the form word, the name, the binding's id and the
/// count of the name's bindings in the module's scope. `module_name` where the call is the whole value of a
/// module-level assignment to one name.
pub(super) struct Bound {
    pub form: &'static str,
    pub name: Option<String>,
    pub binding: Option<String>,
    pub count: Option<i64>,
    /// Where the count is not told: the ground of the gap on `binding_count`, the id of the count's fact where one
    /// stands, none where the half made none beneath a gap that covers the name's bindings.
    pub count_untold: Option<Option<String>>,
}

pub(super) fn bound<'a>(facts: &Facts<'a>, call: &'a Made) -> Result<Bound, Stop> {
    let other = Bound { form: "other", name: None, binding: None, count: None, count_untold: None };
    let (path, node) = facts.place(call)?;
    let Some(st) = facts.s(call, "statement")? else { return Ok(other) };
    let Some(s) = facts.by_id("syn.statement", st)? else { return Ok(other) };
    if facts.s(s, "statement_class")? != Some("Assign")
        || facts.s(s, "body_field")? != Some("module")
        || !matches!(facts.v(s, "owner_statement")?, Value::Null)
        || !matches!(facts.v(s, "owner_definition")?, Value::Null)
    {
        return Ok(other);
    }
    let (_, snode) = facts.place(s)?;
    if !is_under(facts, path, node, snode, "value")? {
        return Ok(other);
    }
    let targets = under(facts, path, snode, "targets")?;
    let [(target, _)] = targets.as_slice() else { return Ok(other) };
    let Some(r) = facts.at("syn.reference", path, *target)? else { return Ok(other) };
    if facts.s(r, "form")? != Some("name") {
        return Ok(other);
    }
    let b = match facts.binding_at(path, *target)? {
        Taken::Told(b) => b,
        // THE BINDING AT THE TARGET IS NOT TOLD (its count is not told, or no binding fact stands there beneath a
        // gap on the bindings of a scope of this file): the construction is the whole value of a module-level
        // assignment to one name, by the statement and the reference; the name is the one written; its count is
        // not told. It is never called a construction bound to no name, and no operand of a binding is read
        Taken::NotTold(count) => {
            let ground = match count {
                Some(c) => Some(facts.id(c)?),
                None => None,
            };
            let name = facts.s(r, "dotted")?.map(str::to_string);
            return Ok(Bound { form: "module_name", name, binding: None, count: None, count_untold: Some(ground) });
        }
        Taken::None => return Ok(other),
    };
    if facts.s(b, "construct")? != Some("assign") {
        return Ok(other);
    }
    let name = facts.s(b, "name")?.ok_or(Stop)?.to_string();
    // the count is asked whether it is told before it is read: a count not told is no count, and its gap says so
    let (count, count_untold) = match facts.s(b, "scope")? {
        Some(scope) => match count_untold(facts, scope, &name)? {
            Some(Some(c)) => (None, Some(Some(facts.id(c)?))),
            Some(None) => (None, Some(None)),
            None => (binding_count(facts, scope, &name)?, None),
        },
        None => (None, None),
    };
    Ok(Bound { form: "module_name", name: Some(name), binding: Some(facts.id(b)?), count, count_untold })
}

/// The values a construction's draft takes from what it is bound to, with the gaps of a name or a count not known.
pub(super) fn bound_values(kinds: &KindList, d: &mut Draft, b: &Bound) -> Result<Vec<Draft>, Stop> {
    d.put("bound_form", str_v(b.form));
    d.put("name", opt(b.name.as_deref()));
    d.put("binding_count", b.count.map_or(Value::Null, int));
    let mut gaps = Vec::new();
    if b.name.is_none() && b.count_untold.is_some() {
        // bound to one name by the statement, the name's spelling and its count not told: never "bound to no name"
        let ground = b.count_untold.as_ref().and_then(|c| c.as_ref()).map(|id| ("syn.binding_count", id.clone()));
        gaps.push(gap_on_field_met(kinds, d, "fastapi.name_not_told", "name", "unread", ground)?);
    } else if b.name.is_none() {
        gaps.push(gap_on_field(kinds, d, "fastapi.construction_not_named", "name", "unsupported")?);
    } else if let Some(count) = &b.count_untold {
        // (a name that is itself not written: the same gap names the operand `name`)
        // the count is not told: the gap of a name not told, its ground the count's fact where one stands
        let ground = count.as_ref().map(|id| ("syn.binding_count", id.clone()));
        gaps.push(gap_on_field_met(kinds, d, "fastapi.name_not_told", "binding_count", "unread", ground)?);
    } else if b.count.is_none() {
        gaps.push(gap_on_field(kinds, d, "fastapi.binding_count_unread", "binding_count", "unread")?);
    }
    Ok(gaps)
}

/// What a receiver names.
#[derive(Clone, Copy)]
pub(super) enum Owner<'a> {
    /// A construction: its kind and its fact.
    Is(&'static str, &'a Made),
    /// No construction of the input.
    None,
    /// NOT TOLD: the binding the receiver's root resolves to is not told.
    NotTold,
}

/// The construction a receiver names: the fact of `kinds_of` (applications, then routers) whose one binding the
/// reference at the node resolves to. Three answers.
pub(super) fn owner_of<'a>(facts: &Facts<'a>, reference: Option<&'a Made>) -> Result<Owner<'a>, Stop> {
    let Some(r) = reference else { return Ok(Owner::None) };
    if facts.i(r, "parts")? != Some(2) {
        return Ok(Owner::None);
    }
    // an owner is named only by a binding that is told
    let b = match root_binding(facts, r)? {
        Taken::Told(b) => b,
        Taken::NotTold(_) => return Ok(Owner::NotTold),
        Taken::None => return Ok(Owner::None),
    };
    let id = facts.id(b)?;
    for kind in ["fastapi.application", "fastapi.router"] {
        for f in facts.known(kind) {
            if facts.s(f, "name")?.is_none() || facts.i(f, "binding_count")? != Some(1) {
                continue;
            }
            let call = facts.s(f, "call")?.ok_or(Stop)?;
            let Some(c) = facts.by_id("syn.call", call)? else { continue };
            if bound(facts, c)?.binding.as_deref() == Some(id.as_str()) {
                return Ok(Owner::Is(kind, f));
            }
        }
    }
    Ok(Owner::None)
}

/// The one syn.binding of the input the root name of a reference resolves to, where the root has one site.
pub(super) fn root_binding<'a>(facts: &Facts<'a>, reference: &'a Made) -> Result<Taken<'a>, Stop> {
    let bs = match told(facts, reference)? {
        Told::Site(bs) => bs,
        // the site is not known, or a gap names it: what the name is bound to is not told
        Told::NotTold(bs) => return Ok(Taken::NotTold(Some(bs))),
        Told::None => return Ok(Taken::None),
    };
    if facts.s(bs, "target")? != Some("binding_in_input") || facts.i(bs, "sites")? != Some(1) {
        return Ok(Taken::None);
    }
    match facts.s(bs, "site")? {
        Some(id) => facts.binding_by_id(id),
        None => Ok(Taken::None),
    }
}

/// The attributes a decorator registers by, and those a call that is a statement of its own registers by.
pub(super) const DECORATOR_ATTRS: [&str; 12] =
    ["get", "post", "put", "patch", "delete", "head", "options", "trace", "api_route", "websocket", "route", "websocket_route"];
pub(super) const CALL_ATTRS: [&str; 4] = ["add_api_route", "add_api_websocket_route", "add_route", "add_websocket_route"];

/// One registration: its call, how it is written, the attribute, and for a decorator the definition it stands on.
pub(super) struct Registration<'a> {
    pub call: &'a Made,
    pub form: &'static str,
    pub attribute: &'a str,
    pub definition: Option<&'a Made>,
}

/// The known calls that are statements of their own and whose callee is written `NAME.ATTR`, ATTR one of `attrs`.
pub(super) fn method_calls<'a>(facts: &Facts<'a>, attrs: &[&str]) -> Result<Vec<&'a Made>, Stop> {
    let mut out = Vec::new();
    for c in facts.known("syn.call") {
        if facts.s(c, "callee_form")? != Some("attribute_chain")
            || facts.i(c, "parts")? != Some(2)
            || !facts.s(c, "attr")?.is_some_and(|a| attrs.contains(&a))
        {
            continue;
        }
        let (path, node) = facts.place(c)?;
        let Some(s) = (match facts.s(c, "statement")? {
            Some(id) => facts.by_id("syn.statement", id)?,
            None => None,
        }) else {
            continue;
        };
        let (_, snode) = facts.place(s)?;
        if facts.s(s, "statement_class")? == Some("Expr") && is_under(facts, path, node, snode, "value")? {
            out.push(c);
        }
    }
    Ok(out)
}

/// Every registration of the input: a decorator that is a call of a registering attribute, or a call that is a
/// statement of its own of an adding attribute. The receiver is not asked to resolve.
pub(super) fn registrations<'a>(facts: &Facts<'a>) -> Result<Vec<Registration<'a>>, Stop> {
    let mut out = Vec::new();
    for dec in facts.known("syn.decorator") {
        if facts.b(dec, "is_call")? != Some(true) || facts.i(dec, "parts")? != Some(2) {
            continue;
        }
        let Some(attribute) = facts.s(dec, "last")? else { continue };
        if !DECORATOR_ATTRS.contains(&attribute) {
            continue;
        }
        let (path, node) = facts.place(dec)?;
        let Some(call) = facts.at("syn.call", path, node)? else { continue };
        let definition = match facts.s(dec, "definition")? {
            Some(id) => facts.by_id("syn.definition", id)?,
            None => None,
        };
        out.push(Registration { call, form: "decorator", attribute, definition });
    }
    for call in method_calls(facts, &CALL_ATTRS)? {
        out.push(Registration { call, form: "method_call", attribute: facts.s(call, "attr")?.ok_or(Stop)?, definition: None });
    }
    Ok(out)
}

/// The handler of a registration: the definition a decorator stands on; for a call, the def its second positional
/// argument or `endpoint=` names, a name bound once at the top of its module by a def.
pub(super) fn handler_of<'a>(facts: &Facts<'a>, reg: &Registration<'a>) -> Result<Option<&'a Made>, Stop> {
    Ok(handler_told(facts, reg)?.0)
}

/// The handler of a registration and, where there is none BECAUSE the count of the endpoint's name is not told,
/// that count's fact: the ground of the gap on the route's `handler`.
pub(super) fn handler_told<'a>(
    facts: &Facts<'a>,
    reg: &Registration<'a>,
) -> Result<(Option<&'a Made>, Option<Option<&'a Made>>), Stop> {
    if reg.form == "decorator" {
        return Ok((reg.definition, None));
    }
    // the arguments read whole (`arguments_whole`): where they are not, no endpoint is read and there is no handler
    let Some(args) = arguments_whole(facts, reg.call)? else { return Ok((None, None)) };
    let Some(a) = argument(&args, facts, 1, "endpoint")? else { return Ok((None, None)) };
    if facts.s(a, "form")? != Some("name") {
        return Ok((None, None));
    }
    let (path, node) = facts.place(a)?;
    let Some(r) = facts.at("syn.reference", path, node)? else { return Ok((None, None)) };
    let b = match binding_of(facts, r)? {
        Taken::Told(b) => b,
        // the endpoint's name is not told: no handler, and the gap on `handler` says a name is not told
        Taken::NotTold(ground) => return Ok((None, Some(ground))),
        Taken::None => return Ok((None, None)),
    };
    let (bpath, bnode) = facts.place(b)?;
    let (Some(scope), Some(name)) = (facts.s(b, "scope")?, facts.s(b, "name")?) else { return Ok((None, None)) };
    if facts.s(b, "construct")? != Some("function_def") || module_scope(facts, bpath)?.as_deref() != Some(scope) {
        return Ok((None, None));
    }
    // whether the name is bound once is asked only of a count that is told
    if let Some(ground) = count_untold(facts, scope, name)? {
        return Ok((None, Some(ground)));
    }
    if binding_count(facts, scope, name)? != Some(1) {
        return Ok((None, None));
    }
    Ok((facts.at("syn.definition", bpath, bnode)?, None))
}

/// The parameters of a definition, by their index.
pub(super) fn parameters<'a>(facts: &Facts<'a>, d: &Made) -> Result<Vec<&'a Made>, Stop> {
    let got = parameters_indexed(facts, d);
    #[cfg(test)]
    index_tests::pair("parameters", index_tests::same_vec(&got, &parameters_walked(facts, d)));
    got
}

/// The answer of `parameters` from its index (index.rs).
fn parameters_indexed<'a>(facts: &Facts<'a>, d: &Made) -> Result<Vec<&'a Made>, Stop> {
    let id = facts.id(d)?;
    let Some(by_definition) = facts.index.parameters.get_or_init(|| index::all_by(facts, "syn.parameter", "definition", true))
    else {
        return parameters_walked(facts, d);
    };
    let mut out: Vec<(i64, &Made)> = Vec::new();
    let all = facts.of("syn.parameter");
    for &at in by_definition.get(id.as_str()).map_or(&[][..], Vec::as_slice) {
        let p = all[at];
        out.push((facts.i(p, "index")?.ok_or(Stop)?, p));
    }
    out.sort_by_key(|(i, _)| *i);
    Ok(out.into_iter().map(|(_, p)| p).collect())
}

/// The walk of `parameters`, the base's body.
pub(super) fn parameters_walked<'a>(facts: &Facts<'a>, d: &Made) -> Result<Vec<&'a Made>, Stop> {
    let id = facts.id(d)?;
    let mut out: Vec<(i64, &Made)> = Vec::new();
    for p in facts.known("syn.parameter") {
        if facts.s(p, "definition")? == Some(id.as_str()) {
            out.push((facts.i(p, "index")?.ok_or(Stop)?, p));
        }
    }
    out.sort_by_key(|(i, _)| *i);
    Ok(out.into_iter().map(|(_, p)| p).collect())
}

/// The owner operands of a draft from what its receiver names, with the word for each kind.
pub(super) fn put_owner(facts: &Facts, d: &mut Draft, owner: Owner) -> Result<(), Stop> {
    match owner {
        Owner::Is(kind, f) => {
            d.put("owner_form", str_v(if kind == "fastapi.application" { "application" } else { "router" }));
            d.put("owner_kind", str_v(kind));
            d.put("owner", Value::Str(facts.id(f)?));
        }
        // no owner read, and an owner NOT TOLD: the not-read word, and null under the caller's gap of the owner
        Owner::None | Owner::NotTold => {
            d.put("owner_form", str_v("unread"));
            d.put("owner_kind", Value::Null);
            d.put("owner", Value::Null);
        }
    }
    Ok(())
}

/// The construction of a kind a name argument names: the fact whose one binding the argument's name resolves to.
pub(super) fn named_construction<'a>(facts: &Facts<'a>, arg: Option<&'a Made>, kind: &str) -> Result<Option<&'a Made>, Stop> {
    let Some(a) = arg else { return Ok(None) };
    if facts.s(a, "form")? != Some("name") {
        return Ok(None);
    }
    let (path, node) = facts.place(a)?;
    let Some(r) = facts.at("syn.reference", path, node)? else { return Ok(None) };
    // a construction is named only by a binding that is told: not told, none is read (the caller's gap says so)
    let Taken::Told(b) = binding_of(facts, r)? else { return Ok(None) };
    let id = facts.id(b)?;
    for f in facts.known(kind) {
        if facts.s(f, "name")?.is_none() || facts.i(f, "binding_count")? != Some(1) {
            continue;
        }
        let Some(c) = facts.by_id("syn.call", facts.s(f, "call")?.ok_or(Stop)?)? else { continue };
        if bound(facts, c)?.binding.as_deref() == Some(id.as_str()) {
            return Ok(Some(f));
        }
    }
    Ok(None)
}

/// The one syn.binding a reference of form name resolves to, where the name has one site and the site's target is
/// one of `targets` (`binding_in_input` for a name bound in its own file; `attribute_or_submodule` for a name a
/// `from` import of a module of the input binds).
pub(super) fn site_binding<'a>(facts: &Facts<'a>, reference: &'a Made, targets: &[&str]) -> Result<Taken<'a>, Stop> {
    if facts.s(reference, "form")? != Some("name") {
        return Ok(Taken::None);
    }
    let bs = match told(facts, reference)? {
        Told::Site(bs) => bs,
        // the site is not known, or a gap names it: what the name is bound to is not told
        Told::NotTold(bs) => return Ok(Taken::NotTold(Some(bs))),
        Told::None => return Ok(Taken::None),
    };
    if !facts.s(bs, "target")?.is_some_and(|t| targets.contains(&t)) || facts.i(bs, "sites")? != Some(1) {
        return Ok(Taken::None);
    }
    match facts.s(bs, "site")? {
        Some(id) => facts.binding_by_id(id),
        None => Ok(Taken::None),
    }
}

/// Whether a from-import of the input takes a name from a module, the module given by its name and by its file:
/// yes or no; none where an import or an import's target of the input is not known, or an import is of a form
/// this code does not know (a star import among them): not told. A plain import of a module binds no name of it.
pub(super) fn taken_by_from_import(facts: &Facts, name: &str, module: Option<&str>, path: &str) -> Result<Option<bool>, Stop> {
    // a file not told keeps its imports out of view, and a list of imports or of their targets that is not whole
    // may lack the one that takes the name: what is taken is not told
    if facts.listed("syn.import", None) != Listed::Whole || facts.listed("syn.import_target", None) != Listed::Whole {
        return Ok(None);
    }
    let mut taken = false;
    let mut targeted: BTreeSet<&str> = BTreeSet::new();
    for t in facts.of("syn.import_target") {
        if !matches!(t.status, Status::Known) {
            return Ok(None);
        }
        let Some(import) = facts.s(t, "import")? else { return Ok(None) };
        targeted.insert(import);
        match facts.b(t, "outside_input")? {
            Some(true) => continue,
            Some(false) => {}
            None => return Ok(None),
        }
        let Some(i) = facts.by_id("syn.import", import)? else { return Ok(None) };
        match facts.s(i, "form")? {
            Some("import") | Some("import_as") => {}
            Some("from_import") | Some("from_import_as") => {
                let its_module = facts.s(t, "path")? == Some(path) || (module.is_some() && facts.s(t, "module")? == module);
                if its_module && facts.s(i, "imported")? == Some(name) {
                    taken = true;
                }
            }
            _ => return Ok(None),
        }
    }
    for i in facts.of("syn.import") {
        if !matches!(i.status, Status::Known) || !targeted.contains(facts.id(i)?.as_str()) {
            return Ok(None);
        }
    }
    Ok(Some(taken))
}

/// Whether a fact made before stands under a gap of `fastapi.python_fact_absent`: a form word of it reads `unread`
/// because the Python half writes no fact that tells it at this tree.
pub(super) fn fact_absent(facts: &Facts, id: &str) -> Result<bool, Stop> {
    for g in facts.of(gap_kind(facts.kinds)?) {
        if facts.s(g, "construct")? == Some("fastapi.python_fact_absent") && facts.s(g, "withholds_fact")? == Some(id) {
            return Ok(true);
        }
    }
    Ok(false)
}
