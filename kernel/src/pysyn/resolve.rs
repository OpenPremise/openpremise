//! The maker of the binding site (`syn.binding_site`): for each known reference whose root form is a name, the scope
//! in which the language finds the name, by the lookup up the scope chain, and, where that scope binds it exactly
//! once, that binding; then the one link of the name at that scope, by its key. TOTAL over those references: one
//! binding site each; a reference for which it has neither what it reads (its scope fact, its root, a count's number
//! in a form it can read) nor a gap that withholds it is a fault of ours, and the step stops there. Under a gap of
//! the input's extent of the outcome maker's rows no reference is written, and it writes no binding site and one gap
//! of that extent for the kind (links.rs, `input_derived`), never silence. Where the walk meets, at any scope of its chain, both ends included, a gap on what it needed or
//! a fact it reads that is not known and may be an entry there, or meets a link that is not known, the binding site is
//! written not known with one gap of extent fact naming it, its construct and its reason the met gap's. Three reads
//! are written not known with a gap of their own at the read's place, after the walk and before any lookup's answer
//! is used, in this order: one in the own parts of a definition that has type parameters and stands directly in a
//! class body (the language lets it see the class body's names, a walk not built here); one whose chain holds a
//! statement naming a type parameter `global` or `nonlocal`; and one of a name of the private form (two leading
//! underscores, not two trailing, no point: binding_forms.rs, `private_form`) whose own scope is in a class's code
//! (`in_class_code`), which the language looks up under the name rewritten with the class's name while this step
//! looks it up as written (`pysyn.private_name_read_in_class`). It reads only
//! the facts the steps before it made, in the form `links.rs` states, and holds no state. Its facts follow the order
//! of the handed references. A name that no scope of the input binds is a module's own name where the handed table
//! of a module's first names lists it for the file's way (`package_initialiser` for a package's initialiser,
//! `module` for every other file); with that table not handed, a name spelled with two underscores before and after
//! it is not known with a gap of its own. Any other such name that the language does not make itself is a builtin's
//! where the handed table of the interpreter's own builtin names lists it in `names`, and unbound where that table
//! is handed and does not list it there (a table handed with no name is a table: every such name is unbound); with
//! that table not handed, such a name is not known with a gap of its own. With that table not handed, a read at
//! the top of a module of a name that module binds is not known with that same gap, the whole site, unless the
//! scope outside every file binds the name: whether the read falls through to the builtins cannot be said. Each
//! table is read once a step, and a table not of its form stops the step, as a fault of ours.
//!
//! A SITE IS NEVER KNOWN WHERE ITS LINK IS NOT KNOWN. One test answers whether a link the site reads is not known
//! (`unread_link`), and the link is read through it wherever it is read: a link not known is never read for its
//! target, its texts or its id. Where the test says so the binding site is not known: under the link's gap where one
//! stands (one gap of extent fact, its construct and its reason the met gap's), and where none stands in the same
//! form the link has, a fact whose ground is missing, with no gap. No word for the target is then written from a
//! link not known.
//!
//! A SITE IS NEVER KNOWN BENEATH A GAP OVER ITS OWN KIND. The kinds the walk asks `met` about hold the site's own
//! kind, so a gap an earlier step wrote that withholds binding sites at an extent covering the read (the whole
//! input, its file, its scope) is met at the first scope of the chain, before any path that writes a site known,
//! and the site is written not known with one gap of extent fact naming it, its construct and its reason the met
//! gap's, the first such gap in the document's order; the paths that end a site not known before the walk stand.

use super::links::{
    BINDING, BOUND_EXHAUSTED, COUNT, DECLARATION, DYNAMIC, Gap, LINK, REFERENCE, ROW_21, Read, Reading, SCOPE,
    Stop, TEXT_CAP, derived, gap_fact, gap_keys, gap_kind, kind, made, not_known, over, input_derived, own_id,
    read_handed, stop, text, walk,
};
use super::binding_forms::private_form;
use super::fact_index::Index;
use crate::eval::kinds::KindDecl;
use crate::eval::types::Reason;
use crate::json::{self, Value};
use crate::trunk::step::{self, Handed, Input, Made, Returned, Status};
use std::collections::BTreeSet;

/// The binding-site kind.
const SITE: &str = "syn.binding_site";

/// The definition kind, read through the class blocks the chain skips.
const DEFINITION: &str = "syn.definition";

/// The kinds a gap met on the walk may withhold: what the walk reads, and the site's own kind, so that a gap an
/// earlier step wrote over binding sites at an extent covering the read is asked before a site is written known.
const WALKED: [&str; 7] = [SCOPE, DECLARATION, BINDING, COUNT, DEFINITION, DYNAMIC, SITE];

/// The scope kinds that may stand between a read in a definition's own parts and the scope the language opens for
/// the definition's type parameters: those parts' own scopes, and a lambda's or a comprehension's written in them.
const OWN_PARTS: [&str; 7] = [
    "annotation",
    "type_alias",
    "type_parameter_bound",
    "type_parameter_default",
    "lambda",
    "comprehension",
    "generator_expression",
];

/// The gap of a read in the own parts of a definition that has type parameters and stands directly in a class
/// body: the language lets that read see the class body's names, a walk this step does not build.
const IN_CLASS_BODY: &str = "pysyn.type_parameters_in_class_body";

/// The gap of a read whose chain holds a statement naming a type parameter as not local, which the language
/// refuses.
const NOT_LOCAL: &str = "pysyn.type_parameter_named_not_local";

/// The gap of a read of a name of the private form in a class's code (`in_class_code`): the language looks the read
/// up under the name rewritten with the class's name, a lookup this step does not build. The import target's maker
/// writes a target under it too (imports.rs).
pub(super) const PRIVATE_IN_CLASS: &str = "pysyn.private_name_read_in_class";

/// The reason the three gaps give.
const UNSUPPORTED: &str = "unsupported";

/// The class cell a method reads.
const CLASS_CELL: &str = "__class__";

/// The Python input's table of the names a module's namespace holds before any statement of it runs, by its file's
/// name, and its schema word.
const MODULE_OWN_NAMES: &str = "module-own-names.json";
const MODULE_OWN_SCHEMA: &str = "assure-core.vocab.module-own-names/v1";

/// That table's members, exactly these, and the members of its `ways`, exactly these.
const MODULE_OWN_KEYS: [&str; 3] = ["schema", "interpreter_release", "ways"];
const MODULE_OWN_WAYS: [&str; 5] = ["module", "package_initialiser", "submodule", "script", "package_run_as_main"];

/// The gap of a read of a name spelled with two underscores before and after it that no scope on the way binds,
/// where no table of a module's first names is handed: the name may be one the module holds before it runs.
const OWN_NAMES_NOT_HANDED: &str = "pysyn.module_own_names_not_handed";

/// The Python input's table of the interpreter's own builtin names, by its file's name, and its schema word.
const BUILTIN_NAMES: &str = "interpreter-builtin-names.json";
const BUILTIN_SCHEMA: &str = "assure-core.vocab.interpreter-builtin-names/v1";

/// The table's members, exactly these.
const BUILTIN_KEYS: [&str; 4] = ["schema", "interpreter_release", "names", "site_names"];

/// The gap of a read of a name that no scope on the way binds, that is no class cell and no module's own name, where
/// no table of the interpreter's own builtin names is handed: the name may be a builtin's.
const BUILTIN_NAMES_NOT_HANDED: &str = "pysyn.builtin_names_not_handed";

/// The reason that gap gives: the table is absent.
const MISSING_INPUT: &str = "missing_input";

/// The names the handed table's `names` holds; none where no table is handed. The table is read by the tree's
/// refusing parse and held to its form: one object of exactly the four members, `schema` the word,
/// `interpreter_release` three numbers joined by points, `names` and `site_names` each a list of texts in sorted
/// order with no text twice, and no text in both. Any other bytes are a fault of ours (the entry holds the table to
/// its sha256): the step's stop, never a table that binds nothing. The release is not judged here, and a name of
/// `site_names` alone binds nothing: it is a builtin only where the application starts with the site module.
fn builtin_names(input: &Input) -> Result<Option<BTreeSet<String>>, step::Stop> {
    let Input::Py(p) = input else { return Ok(None) };
    let Some(bytes) = p.tables.get(BUILTIN_NAMES) else { return Ok(None) };
    let doc = json::parse_unique(bytes).map_err(|_| step::Stop)?;
    let Value::Obj(members) = &doc else { return Err(step::Stop) };
    if members.len() != BUILTIN_KEYS.len() || members.iter().any(|(k, _)| !BUILTIN_KEYS.contains(&k.as_str())) {
        return Err(step::Stop);
    }
    if doc.get("schema").and_then(Value::as_str) != Some(BUILTIN_SCHEMA) {
        return Err(step::Stop);
    }
    let release = doc.get("interpreter_release").and_then(Value::as_str).ok_or(step::Stop)?;
    let parts: Vec<&str> = release.split('.').collect();
    if parts.len() != 3 || parts.iter().any(|x| x.is_empty() || !x.bytes().all(|b| b.is_ascii_digit())) {
        return Err(step::Stop);
    }
    let list = |key: &str| -> Result<Vec<String>, step::Stop> {
        let Some(Value::Arr(items)) = doc.get(key) else { return Err(step::Stop) };
        let mut out: Vec<String> = Vec::new();
        for it in items {
            let Value::Str(t) = it else { return Err(step::Stop) };
            if out.last().is_some_and(|l| l.as_str() >= t.as_str()) {
                return Err(step::Stop);
            }
            out.push(t.clone());
        }
        Ok(out)
    };
    let names: BTreeSet<String> = list("names")?.into_iter().collect();
    if list("site_names")?.iter().any(|t| names.contains(t)) {
        return Err(step::Stop);
    }
    Ok(Some(names))
}

/// The names the handed table of a module's first names lists: its `module` list and its `package_initialiser`
/// list; none where no table is handed. The table is read by the tree's refusing parse and held to its form as the
/// builtin names' table is: one object of exactly the three members, `schema` the word, `interpreter_release` three
/// numbers joined by points, and `ways` one object of exactly the five lists, each a list of texts in sorted order
/// with no text twice. Any other bytes are the step's stop, a fault of ours. The release is not judged here.
pub(super) fn module_own_names(input: &Input) -> Result<Option<(BTreeSet<String>, BTreeSet<String>)>, step::Stop> {
    let Input::Py(p) = input else { return Ok(None) };
    let Some(bytes) = p.tables.get(MODULE_OWN_NAMES) else { return Ok(None) };
    let doc = json::parse_unique(bytes).map_err(|_| step::Stop)?;
    let Value::Obj(members) = &doc else { return Err(step::Stop) };
    if members.len() != MODULE_OWN_KEYS.len() || members.iter().any(|(k, _)| !MODULE_OWN_KEYS.contains(&k.as_str())) {
        return Err(step::Stop);
    }
    if doc.get("schema").and_then(Value::as_str) != Some(MODULE_OWN_SCHEMA) {
        return Err(step::Stop);
    }
    let release = doc.get("interpreter_release").and_then(Value::as_str).ok_or(step::Stop)?;
    let parts: Vec<&str> = release.split('.').collect();
    if parts.len() != 3 || parts.iter().any(|x| x.is_empty() || !x.bytes().all(|b| b.is_ascii_digit())) {
        return Err(step::Stop);
    }
    let Some(ways @ Value::Obj(each)) = doc.get("ways") else { return Err(step::Stop) };
    if each.len() != MODULE_OWN_WAYS.len() || each.iter().any(|(k, _)| !MODULE_OWN_WAYS.contains(&k.as_str())) {
        return Err(step::Stop);
    }
    let list = |key: &str| -> Result<BTreeSet<String>, step::Stop> {
        let Some(Value::Arr(items)) = ways.get(key) else { return Err(step::Stop) };
        let mut out: Vec<String> = Vec::new();
        for it in items {
            let Value::Str(t) = it else { return Err(step::Stop) };
            if out.last().is_some_and(|l| l.as_str() >= t.as_str()) {
                return Err(step::Stop);
            }
            out.push(t.clone());
        }
        Ok(out.into_iter().collect())
    };
    for way in MODULE_OWN_WAYS {
        list(way)?;
    }
    Ok(Some((list("module")?, list("package_initialiser")?)))
}

/// Whether a file's path is a package's initialiser: its last part `__init__.py`.
fn is_initialiser(path: &str) -> bool {
    path.rsplit('/').next() == Some("__init__.py")
}

/// Whether a name is spelled with two underscores before and after it.
fn is_dunder(name: &str) -> bool {
    name.len() > 4 && name.starts_with("__") && name.ends_with("__")
}

/// Whether a read at `start` stands in the own parts of a definition that has type parameters and stands directly
/// in a class body: from `start` outward through scopes of `OWN_PARTS` alone to a scope for type parameters whose
/// parent is a class's. Each step goes to a parent, and no walk passes more scopes than the facts hold.
fn in_class_body<'a>(ix: &Index<'a>, start: &'a Read<'a>) -> bool {
    let mut at = Some(start);
    for _ in 0..=ix.all.len() {
        let Some(sc) = at else { return false };
        let parent = sc.at_ref("parent").and_then(|p| ix.scope_at(p));
        match sc.text("scope_kind") {
            Some("type_parameters") => return parent.is_some_and(|p| p.text("scope_kind") == Some("class")),
            Some(k) if OWN_PARTS.contains(&k) => at = parent,
            _ => return false,
        }
    }
    false
}

/// Whether a scope of the chain declares `name` `global` or `nonlocal` and a scope for type parameters further
/// out on the chain binds it: a statement naming a type parameter as not local.
fn named_not_local(ix: &Index<'_>, chain: &[&Read<'_>], name: &str) -> Result<bool, Stop> {
    // the scan `all.iter().any` of a declaration of the scope and the name (base resolve.rs:237), on every
    // declaration of that scope and name text, the index's list in made order
    let Some(i) = chain.iter().position(|sc| {
        ix.first(&[ix.scoped(DECLARATION, sc.id(), Some(name))], |d| {
            d.kind == DECLARATION && d.at_ref("scope") == sc.id() && d.text("name") == Some(name)
        })
        .is_some()
    }) else {
        return Ok(false);
    };
    for sc in chain.iter().skip(i + 1).filter(|sc| sc.text("scope_kind") == Some("type_parameters")) {
        if ix.count_at(sc.id(), name).map_or(Ok(None), |c| c.int("count"))?.is_some_and(|k| k > 0) {
            return Ok(true);
        }
    }
    Ok(false)
}

/// A site not known for want of a table that is not handed: one gap of the construct and reason given, of extent
/// fact, naming the site, at the read's place; the site written with that place, its reference and its language.
fn not_handed_site(
    site: &KindDecl,
    r: &Read<'_>,
    me: Option<String>,
    (construct, reason): (&str, &str),
    out: &mut Vec<Made>,
    gaps: &mut Vec<Gap>,
) -> Result<(), step::Stop> {
    let g = Gap {
        construct: construct.to_string(),
        withheld: SITE,
        place: r.place(),
        fact: me,
        field: None,
        cap: None,
        met_by: None,
        reason: reason.to_string(),
    };
    let mut place = r.place();
    place.push(("reference", r.owned_id().map_or(Value::Null, Value::Str)));
    place.push(("language", text("python")));
    out.push(made(site, not_known(&g).map_err(stop)?, place).map_err(stop)?);
    gaps.push(g);
    Ok(())
}

/// The scope kinds a definition's type parameters open, with a parameter's bound's and default's: a CLASS's (owned by a
/// class definition) is one where the language rewrites a private name with that class's name.
const TYPE_PARAMETER_SCOPES: [&str; 3] = ["type_parameters", "type_parameter_bound", "type_parameter_default"];

/// THE ONE TEST of "in a class's code", for a read's own scope (this step) and an import statement's (imports.rs,
/// which reads its made facts through `links::read_handed` to call it): from the scope fact `scope` up the scope facts'
/// `parent` references, passing every kind, to the top (the scope of the kind `global`). It says yes at the first
/// scope of the kind `class`; at a scope of `TYPE_PARAMETER_SCOPES` whose `owner` is not a KNOWN definition of the
/// kind `function` (a class's, or one the facts cannot tell from a class's: no owner, as a type alias's, or an owner
/// not read); and at a way up that cannot be walked to the top through KNOWN scope facts (a scope named that is no
/// scope fact, or one not known, a `parent` absent below the top, or a way longer than the facts). It is meant as a
/// SUPERSET of the places the rewrite rewrites (binding_forms.rs, `mangling_class`: the nearest class whose body
/// holds the node), never one of those left out: a class's own parts (its type parameters, bases and keywords) and a
/// class named only with underscores are taken too, the wider side.
pub(super) fn in_class_code(all: &[Read<'_>], scope: Option<&str>) -> bool {
    let mut at = scope;
    for _ in 0..=all.len() {
        let Some(sc) = at.and_then(|s| all.iter().find(|f| f.kind == SCOPE && f.id() == Some(s))) else { return true };
        if !sc.known {
            return true;
        }
        match sc.text("scope_kind") {
            Some("global") => return false,
            Some("class") | None => return true,
            Some(k) if TYPE_PARAMETER_SCOPES.contains(&k) => {
                let function = sc.at_ref("owner").is_some_and(|o| {
                    all.iter().any(|d| {
                        d.kind == DEFINITION && d.known && d.id() == Some(o) && d.text("definition_kind") == Some("function")
                    })
                });
                if !function {
                    return true;
                }
            }
            Some(_) => {}
        }
        at = sc.at_ref("parent");
    }
    true
}

/// THE ONE TEST of this maker for a link it reads: whether that link is not known. Every read of a link goes
/// through it; a link it answers yes for is read for its gap alone.
fn unread_link(link: &Read<'_>) -> bool {
    !link.known
}

/// The step: one binding site for each known reference whose root form is a name, then their gaps; under a gap of
/// the input's extent of the outcome maker's rows, no site and one gap for the kind (links.rs, `input_derived`).
pub fn resolve(given: &Handed) -> Returned {
    let (kinds, caps) = (given.kinds, given.caps);
    let site = kind(kinds, SITE).map_err(stop)?;
    let gap = gap_kind(kinds).map_err(stop)?;
    let keys = gap_keys(gap).map_err(stop)?;
    if let Some(g) = input_derived(kinds, given.made, SITE).map_err(stop)? {
        return Ok(vec![g]);
    }
    let all = read_handed(given).map_err(stop)?;
    // the one index over the facts read, built once for the step (fact_index.rs)
    let ix = Index::new(&all, &gap.id, &keys);
    let table = builtin_names(given.input)?;
    let listed = |n: &str| table.as_ref().is_some_and(|t| t.contains(n));
    let own_names = module_own_names(given.input)?;
    let refs: Vec<&Read<'_>> =
        ix.every(&[ix.kind(REFERENCE)], |f| f.kind == REFERENCE && f.known && f.text("root_form") == Some("name"));
    let mut out: Vec<Made> = Vec::new();
    let mut gaps: Vec<Gap> = Vec::new();
    for r in refs {
        let mut given = r.place();
        // the binding site's id, by its identity operands: the reference's own place
        let me = own_id(kinds, site, &given).map_err(stop)?;
        given.push(("reference", r.owned_id().map_or(Value::Null, Value::Str)));
        given.push(("language", text("python")));
        // a known reference whose scope fact is not known: the walk meets that fact's gap at its first scope
        let (name, start) = match (r.text("root"), r.at_ref("scope").and_then(|s| ix.scope_at(s))) {
            (Some(n), Some(s)) => (n, s),
            (_, None) => {
                // neither the scope fact nor a gap that withholds it: the step stops
                let Some(g) = ix.gap_of(&keys, r.at_ref("scope")) else {
                    return Err(stop(Stop::NothingRead));
                };
                let d = derived(&gap.id, &keys, g, SITE, r.place(), me, None);
                out.push(made(site, not_known(&d).map_err(stop)?, given).map_err(stop)?);
                gaps.push(d);
                continue;
            }
            // a name the reference cannot carry (its `root` null with that field's gap): the binding site not
            // known, its gap grounded in that one
            (None, Some(_)) => {
                // neither the root nor that field's gap: the step stops
                let Some(g) = ix.field_gap(r.id(), "root") else {
                    return Err(stop(Stop::NothingRead));
                };
                let d = derived(&gap.id, &keys, g, SITE, r.place(), me, None);
                out.push(made(site, not_known(&d).map_err(stop)?, given).map_err(stop)?);
                gaps.push(d);
                continue;
            }
        };
        // the name past the bound on a text: the fact not known, with its over-bound gap at its own place
        if over(caps, name) {
            let g = Gap {
                construct: ROW_21.to_string(),
                withheld: SITE,
                place: r.place(),
                fact: me,
                field: None,
                cap: Some(TEXT_CAP.to_string()),
                met_by: None,
                reason: BOUND_EXHAUSTED.to_string(),
            };
            out.push(made(site, not_known(&g).map_err(stop)?, given).map_err(stop)?);
            gaps.push(g);
            continue;
        }
        let w = walk(&ix, start, name).map_err(stop)?;
        // a read in the own parts of a generic definition directly in a class body, or one whose chain names a type
        // parameter as not local, or a read of a private name in a class's code, in that order: the binding site not
        // known, with its own gap at the read's place
        let withheld = if in_class_body(&ix, start) {
            Some(IN_CLASS_BODY)
        } else if named_not_local(&ix, &w.chain, name).map_err(stop)? {
            Some(NOT_LOCAL)
        } else if private_form(name) && in_class_code(&all, r.at_ref("scope")) {
            // a read of a private name in a class's code: the language looks it up rewritten, this walk as written
            Some(PRIVATE_IN_CLASS)
        } else {
            None
        };
        if let Some(construct) = withheld {
            let g = Gap {
                construct: construct.to_string(),
                withheld: SITE,
                place: r.place(),
                fact: me,
                field: None,
                cap: None,
                met_by: None,
                reason: UNSUPPORTED.to_string(),
            };
            out.push(made(site, not_known(&g).map_err(stop)?, given).map_err(stop)?);
            gaps.push(g);
            continue;
        }
        // a gap met at any scope of the chain, both ends included, the skipped class blocks among them
        let mut met_gap: Option<&Read<'_>> = None;
        for sc in &w.chain {
            let mut read: Vec<&str> = sc.id().into_iter().collect();
            if let Some(c) = ix.count_at(sc.id(), name) {
                read.extend(c.id());
            }
            // the scan `all.iter().filter` of the declarations and bindings of the scope and the name (base
            // resolve.rs:426-432): both kinds' lists of that scope and name text, merged in made order
            let decl_or_binding = [ix.scoped(DECLARATION, sc.id(), Some(name)), ix.scoped(BINDING, sc.id(), Some(name))];
            for f in ix.every(&decl_or_binding, |f| {
                (f.kind == DECLARATION || f.kind == BINDING)
                    && f.at_ref("scope") == sc.id()
                    && f.text("name") == Some(name)
            }) {
                read.extend(f.id());
            }
            // the scan of the definitions that open the scope (base resolve.rs:433-435)
            for f in ix.every(&[ix.keyed(DEFINITION, "opens", sc.id())], |f| f.kind == DEFINITION && f.at_ref("opens") == sc.id()) {
                read.extend(f.id());
            }
            let reading = Reading { scope: sc.id(), path: sc.text("path"), name: Some(name), facts: read };
            // the scan of the first dynamic site not known (base resolve.rs:437-438, the find at 438): every such site is on
            // `unknown(DYNAMIC)`
            let null_site = ix.first(&[ix.unknown(DYNAMIC)], |x| {
                x.kind == DYNAMIC && !x.known && x.at_ref("scope").is_none_or(|s| Some(s) == sc.id())
            });
            met_gap = ix
                .met(&keys, &WALKED, &reading)
                .or_else(|| {
                    ix.unknown_entry(&[BINDING, COUNT, DECLARATION], sc.id(), sc.text("path"), name)
                        .and_then(|f| ix.gap_of(&keys, f.id()))
                })
                .or_else(|| null_site.and_then(|f| ix.gap_of(&keys, f.id())));
            if met_gap.is_some() {
                break;
            }
        }
        let found = w.found;
        // the scan of the link of the scope and the name (base resolve.rs:450-452)
        let read_link = found.and_then(|sc| {
            ix.first(&[ix.scoped(LINK, sc.id(), Some(name))], |l| {
                l.kind == LINK && l.at_ref("scope") == sc.id() && l.text("name") == Some(name)
            })
        });
        // the link through the one test: `unread` a link not known, `link` a link known; every read below of the
        // link's target, texts and id is of `link`, never of a link not known
        let unread = read_link.filter(|l| unread_link(l));
        let link = read_link.filter(|l| !unread_link(l));
        // a link that is not known: its gap met
        let met_gap = met_gap.or_else(|| unread.and_then(|l| ix.gap_of(&keys, l.id())));
        if let Some(g) = met_gap {
            let d = derived(&gap.id, &keys, g, SITE, r.place(), me, None);
            out.push(made(site, not_known(&d).map_err(stop)?, given).map_err(stop)?);
            gaps.push(d);
            continue;
        }
        // a link not known with no gap: the binding site not known in the same form, a fact whose ground is
        // missing, with no gap
        if unread.is_some() {
            out.push(made(site, Status::Uncertain(Reason::MissingInput), given).map_err(stop)?);
            continue;
        }
        given.push(("name", text(name)));
        // the scan of the first known global scope (base resolve.rs:472): on the scopes' list
        let global =
            ix.first(&[ix.kind(SCOPE)], |x| x.kind == SCOPE && x.known && x.text("scope_kind") == Some("global"));
        match found {
            Some(sc) if sc.text("scope_kind") != Some("global") => {
                let count = ix.count_at(sc.id(), name).map_or(Ok(None), |c| c.int("count")).map_err(stop)?;
                let one = if count == Some(1) {
                    // the scan of the first known binding of the scope and the name (base resolve.rs:477-479)
                    ix.first(&[ix.scoped(BINDING, sc.id(), Some(name))], |b| {
                        b.kind == BINDING && b.known && b.at_ref("scope") == sc.id() && b.text("name") == Some(name)
                    })
                } else {
                    None
                };
                let target = link.and_then(|l| l.text("target")).unwrap_or("binding_in_input");
                // a read at a class block or at a module's top of a name the block binds: what the read sees is
                // the block's or, at run time, the module's and the builtins' (a builtin: a name the scope outside
                // every file binds, or one the handed table's `names` lists)
                let outside = global
                    .and_then(|g| ix.count_at(g.id(), name))
                    .map_or(Ok(None), |c| c.int("count"))
                    .map_err(stop)?
                    .is_some_and(|k| k > 0);
                let builtin = outside || listed(name);
                // with no table of the interpreter's own builtin names handed, a read at the top of the module that
                // binds the name, which the scope outside every file does not bind: whether it falls through to the
                // builtins cannot be said, and the whole site is not known with a gap of its own
                if table.is_none() && !outside && sc.at == start.at && sc.text("scope_kind") == Some("module") {
                    not_handed_site(site, r, me, (BUILTIN_NAMES_NOT_HANDED, MISSING_INPUT), &mut out, &mut gaps)?;
                    continue;
                }
                let falls = sc.at == start.at
                    && (sc.text("scope_kind") == Some("class") || (sc.text("scope_kind") == Some("module") && builtin));
                given.push(("scope_found", sc.owned_id().map_or(Value::Null, Value::Str)));
                given.push(("site", one.and_then(|b| b.owned_id()).map_or(Value::Null, Value::Str)));
                given.push(("sites", count.map_or(Value::Null, |c| Value::Int(c.to_string()))));
                given.push(("target", text(target)));
                given.push(("falls_through", Value::Bool(falls)));
                given.push(("link", link.and_then(|l| l.owned_id()).map_or(Value::Null, Value::Str)));
                for field in ["module", "qualified"] {
                    match link.and_then(|l| l.text(field)) {
                        Some(x) if over(caps, x) => {
                            given.push((field, Value::Null));
                            gaps.push(Gap {
                                construct: ROW_21.to_string(),
                                withheld: SITE,
                                place: r.place(),
                                fact: me.clone(),
                                field: Some(field),
                                cap: Some(TEXT_CAP.to_string()),
                                met_by: None,
                                reason: BOUND_EXHAUSTED.to_string(),
                            });
                        }
                        Some(x) => given.push((field, text(x))),
                        None => {
                            given.push((field, Value::Null));
                            // the link's own over-bound gap on that field: the binding site's field null with a gap
                            // grounded in it
                            if let Some(g) = link.and_then(|l| ix.field_gap(l.id(), field)) {
                                gaps.push(derived(&gap.id, &keys, g, SITE, r.place(), me.clone(), Some(field)));
                            }
                        }
                    }
                }
            }
            other => {
                // no scope of the input binds the name: the one scope outside every file, and no link there; or a
                // name the language itself makes; else a builtin's where the scope outside every file binds it or
                // the handed table's `names` lists it, and unbound otherwise where that table is handed
                let class_cell = name == CLASS_CELL
                    && w.chain.iter().any(|c| c.text("scope_kind") == Some("class"))
                    && start.text("scope_kind") == Some("function");
                // a module's first names: the handed table's list for the file's way; with no table handed, a
                // name of that spelling is not known with a gap of its own
                let initialiser = r.text("path").is_some_and(is_initialiser);
                let module_name = own_names
                    .as_ref()
                    .is_some_and(|(m, i)| if initialiser { i.contains(name) } else { m.contains(name) });
                // with no table of the interpreter's own builtin names handed, a name the scope outside every
                // file does not bind, that is no class cell and no module's own name, is not known with a gap of
                // its own
                let not_handed = if !class_cell && own_names.is_none() && is_dunder(name) {
                    Some((OWN_NAMES_NOT_HANDED, UNSUPPORTED))
                } else if !class_cell && !module_name && other.is_none() && table.is_none() {
                    Some((BUILTIN_NAMES_NOT_HANDED, MISSING_INPUT))
                } else {
                    None
                };
                if let Some(construct_reason) = not_handed {
                    not_handed_site(site, r, me, construct_reason, &mut out, &mut gaps)?;
                    continue;
                }
                let (scope_found, target, implicit) = if class_cell {
                    let c = w.chain.iter().find(|c| c.text("scope_kind") == Some("class")).and_then(|c| c.owned_id());
                    (c, "implicit_name", Some("class_cell"))
                } else if module_name {
                    let m = w.chain.iter().find(|c| c.text("scope_kind") == Some("module")).and_then(|c| c.owned_id());
                    (m, "implicit_name", Some("module_name"))
                } else {
                    let g = other.or(global).and_then(|g| g.owned_id());
                    let bound = other.is_some() || listed(name);
                    (g, if bound { "builtin_name" } else { "unbound" }, None)
                };
                given.push(("scope_found", scope_found.map_or(Value::Null, Value::Str)));
                given.push(("sites", Value::Int("0".to_string())));
                given.push(("target", text(target)));
                given.push(("implicit_form", implicit.map_or(Value::Null, text)));
                given.push(("falls_through", Value::Bool(false)));
            }
        }
        out.push(made(site, Status::Known, given).map_err(stop)?);
    }
    let mut written: Vec<Made> = Vec::new();
    for g in &gaps {
        written.push(gap_fact(gap, &keys, g).map_err(stop)?);
    }
    out.extend(written);
    Ok(out)
}
