//! django.path_component, and the gaps django.middleware_unread (extent input) and django.decorator_unresolved
//! (extent fact, at the decorator's place). For each view_ref fact (the URL group's), what the source places before
//! the view's body: the layer `middleware`, the items of the one settings module's MIDDLEWARE list in its order, and
//! the layer `decorator`, the view's definition's own decorators, the top one first. It says what each is called and
//! how it is written at its site, and nothing else: it reads no decorator's body, no middleware's class and no
//! library's source, and never orders the two layers against each other.
//!
//! THE SETTINGS MODULE is the one the settings group reads: the one module of THE NAMED SET (mod.rs `named_set`).
//! A set of none or of two or more, or its one module with no file: nothing (no settings module is read; the
//! settings group's gap stands). Exactly one with a file: ITS FILE'S OUTCOME FIRST
//! (`urls_read::file_state`): a file not read gives no middleware fact and ONE gap middleware_unread, its reason the
//! file's own gap's, and its silence is never read as the absence of MIDDLEWARE. A file read: the settings group's gap
//! settings_value_unread named MIDDLEWARE at that file gives the gap with that gap's reason; no settings_binding fact
//! named MIDDLEWARE and no such gap gives nothing (an absence a row reads); a binding whose form is not list or tuple,
//! or an item (settings_item, by the binding's id) whose form is not str, gives the gap, `unsupported`. Each item's
//! place is its syn.literal's, found BY FACT: the display is the literal the settings group's own reading gives as
//! the binding's statement's value (mod.rs `binding_statement` and `value_literal`: the one literal with no parent
//! display that an enclosure fact names under the statement in the role `value` at distance one), of the binding's
//! form, and each item the syn.literal whose `parent` is the display and whose `index` is the settings item's. Where
//! no such display stands, or an item's literal is not found with the item's own text, the gap, `unsupported`. The gap is
//! written once for the input, and only where there is a view to describe.
//!
//! THE DECORATORS of a view are the syn.decorator facts of its definition (the view_ref's `definition`), at the
//! definition's file, by their `index` (`position`). The definition's file's outcome is asked FIRST: a view_ref
//! stands only for a file read (a fault of ours otherwise: a stop). A decorator is a callee alone (`is_call` false,
//! form `name` or `attribute_chain`) or one call of a callee (`is_call` true, the one syn.call at the decorator's own
//! node, its callee form `name` or `attribute_chain`); the callee is the decorator fact's `dotted`, `root`, `last`
//! and `parts`. Its QUALIFIED NAME by the paper's forms: a plain name D bound once at module scope by a from-import
//! `from M import N` (M.N, M the module the import-target facts resolve, relative imports included, as the URL
//! group reads a from-import: `urls_read::from_import_at` and `urls_read::import_module`); by a `def D` or
//! `class D` that is an element of the module's body (the module's own dotted name, D); `A.D`, A bound once by such a from-import (M.N.D), or by `import A` of a top-level
//! module and no other way (A.D). Its ORIGIN `repository` where the text before the last full stop is a module that
//! has a file (`file_of`: no fact of that file is read), `library` otherwise. Its site: `bare` where it stands alone
//! or is called with no argument at all; `keywords` where every argument (syn.call_argument of the call) is a
//! keyword, at least one, with no `*` and no `**`; `other` otherwise. Any other decorator, or a callee of no
//! qualified name, or a gap of the Python half over what is read: no fact at that position and ONE gap
//! decorator_unresolved at the decorator's place (`unsupported`, or the Python gap's reason); the decorators above and
//! below keep their positions. A position the definition's `decorators` count holds that no one known syn.decorator
//! fact stands at: the gap, its place the definition's file alone.
//!
//! NO NODE ORDER IS READ, AND NO NEGATED TEST. `view` is the view_ref fact's id by the one id function. Stops: those
//! of the folder (mod.rs), and a view_ref whose definition this step does not find, or whose file was not read (a
//! fault of ours).

use super::urls_read::{self, FileState};
use super::{Draft, Facts, Gap, bare_gap, finish, gap, int, str_v};
use crate::json::Value;
use crate::trunk::step::{Handed, Made, PyInput, Returned, Status, Stop};

pub const KIND: &str = "django.path_component";

const MIDDLEWARE_UNREAD: &str = "django.middleware_unread";
const DECORATOR_UNRESOLVED: &str = "django.decorator_unresolved";
const MIDDLEWARE: &str = "MIDDLEWARE";
const SETTINGS_VALUE_UNREAD: &str = "django.settings_value_unread";
const UNSUPPORTED: &str = "unsupported";

/// The syntax kinds whose gaps withhold a decorator's reading.
const DECORATOR_KINDS: &[&str] = &[
    "syn.decorator",
    "syn.call",
    "syn.call_argument",
    "syn.binding",
    "syn.binding_count",
    "syn.statement",
    "syn.import",
    "syn.definition",
];
/// The syntax kinds whose gaps withhold the middleware list's places.
const LIST_KINDS: &[&str] = &["syn.literal"];

/// One middleware item as read: its text and its literal's place.
struct Item<'a> {
    text: &'a str,
    lit: &'a Made,
}

/// The middleware as read for the input: the one settings module, its file and its items; or nothing to write; or
/// the gap's reason.
enum Layer<'a> {
    Items { module: &'a str, path: &'a str, items: Vec<Item<'a>> },
    Nothing,
    Unread(&'a str),
}

/// The step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let facts = Facts::runtime(given);
    let roots = super::roots(p);
    let views = facts.of(super::view_ref::KIND);
    let mut out = Vec::new();
    if views.is_empty() {
        return finish(given.kinds, out);
    }
    let layer = middleware(&facts, &roots)?;
    if let Layer::Unread(reason) = layer {
        out.push(gap(facts.kinds, bare_gap(MIDDLEWARE_UNREAD, KIND, "input", reason))?);
    }
    for v in views {
        let m = facts.s(v, "module")?.ok_or(Stop)?;
        let index = facts.i(v, "index")?.ok_or(Stop)?;
        let view = facts.id(v)?;
        if let Layer::Items { module, path, items } = &layer {
            for (pos, it) in items.iter().enumerate() {
                let [_, _, line, col, end_line, end_col] = urls_read::place_of(&facts, it.lit)?;
                out.push(Draft::known(
                    KIND,
                    vec![
                        ("module", str_v(m)),
                        ("index", int(index)),
                        ("layer", str_v("middleware")),
                        ("position", int(pos as i64)),
                        ("view", Value::Str(view.clone())),
                        ("settings_module", str_v(module)),
                        ("qualified", str_v(it.text)),
                        ("origin", str_v(origin(&facts, p, it.text)?)),
                        ("site_args", str_v("bare")),
                        ("path", str_v(path)),
                        ("line", line),
                        ("col", col),
                        ("end_line", end_line),
                        ("end_col", end_col),
                    ],
                ));
            }
        }
        decorators(&facts, p, &roots, v, m, index, &view, &mut out)?;
    }
    finish(given.kinds, out)
}

/// The middleware layer for the input.
fn middleware<'a>(facts: &Facts<'a>, roots: &[String]) -> Result<Layer<'a>, Stop> {
    // the named set (mod.rs `named_set`): the one settings module the settings group reads, or none
    let (named, _) = super::named_set(facts)?;
    let m = match named.as_slice() {
        [one] => one.module,
        _ => return Ok(Layer::Nothing),
    };
    // the file's outcome FIRST
    let (path, scope) = match urls_read::file_state(facts, roots, m)? {
        FileState::NoFile => return Ok(Layer::Nothing),
        FileState::Unread { reason } => return Ok(Layer::Unread(reason)),
        FileState::Read { path, scope } => (path, scope),
    };
    // the settings group's gap on the name
    let gk = super::gap_kind(facts.kinds)?;
    for g in facts.of(gk) {
        if facts.s(g, "construct")? == Some(SETTINGS_VALUE_UNREAD)
            && facts.s(g, "withholds_path")? == Some(path)
            && facts.s(g, "withholds_name")? == Some(MIDDLEWARE)
        {
            return Ok(Layer::Unread(facts.s(g, "gap_reason")?.unwrap_or(UNSUPPORTED)));
        }
    }
    let mut found = Vec::new();
    for b in facts.of(super::settings_binding::KIND) {
        if facts.s(b, "settings_module")? == Some(m) && facts.s(b, "name")? == Some(MIDDLEWARE) {
            found.push(*b);
        }
    }
    let b = match found.as_slice() {
        // bound nowhere: an absence a row reads, but not where the module's own top-level __getattr__ or __dir__ may
        // answer it (mod.rs `module_dunder_bound`)
        [] if super::module_dunder_bound(facts, path, &scope)? => return Ok(Layer::Unread(UNSUPPORTED)),
        [] => return Ok(Layer::Nothing),
        [one] => *one,
        _ => return Err(Stop),
    };
    let form = facts.s(b, "form")?.ok_or(Stop)?;
    if !matches!(form, "list" | "tuple") {
        return Ok(Layer::Unread(UNSUPPORTED));
    }
    let bid = facts.id(b)?;
    let mut items: Vec<(i64, &Made)> = Vec::new();
    for it in facts.of(super::settings_item::KIND) {
        if facts.s(it, "binding")? == Some(bid.as_str()) {
            items.push((facts.i(it, "index")?.ok_or(Stop)?, *it));
        }
    }
    items.sort_by_key(|(i, _)| *i);
    for (n, (i, _)) in items.iter().enumerate() {
        if *i != n as i64 {
            return Err(Stop);
        }
    }
    for (_, it) in &items {
        if facts.s(it, "value_form")? != Some("str") || facts.s(it, "value_str")?.is_none() {
            return Ok(Layer::Unread(UNSUPPORTED));
        }
    }
    // the display, the binding's statement's value by fact; its items by fact (parent, index)
    let Some(display) = display_of(facts, b, form)? else { return Ok(Layer::Unread(UNSUPPORTED)) };
    let did = facts.id(display)?;
    if facts.i(display, "items")? != Some(items.len() as i64) {
        return Ok(Layer::Unread(UNSUPPORTED));
    }
    let mut read = vec![did.clone()];
    let mut out = Vec::new();
    for (i, it) in &items {
        let text = facts.s(it, "value_str")?.ok_or(Stop)?;
        let mut lits = Vec::new();
        for l in facts.of("syn.literal") {
            if facts.s(l, "path")? == Some(path) && facts.s(l, "parent")? == Some(did.as_str()) && facts.i(l, "index")? == Some(*i) {
                lits.push(*l);
            }
        }
        let [lit] = lits.as_slice() else { return Ok(Layer::Unread(UNSUPPORTED)) };
        if !matches!(lit.status, Status::Known)
            || facts.s(lit, "literal_type")? != Some("str")
            || facts.s(lit, "value_str")? != Some(text)
        {
            return Ok(Layer::Unread(UNSUPPORTED));
        }
        read.push(facts.id(lit)?);
        out.push(Item { text, lit });
    }
    if let Some(r) = super::python_withheld(facts, LIST_KINDS, path, &scope, Some(MIDDLEWARE), &read)? {
        return Ok(Layer::Unread(r));
    }
    Ok(Layer::Items { module: m, path, items: out })
}

/// The display a settings binding's value is, BY FACT and by the folder's one reading of a statement's value: the
/// literal mod.rs `value_literal` gives for the binding's statement (mod.rs `binding_statement`), known and of the
/// binding's form. None otherwise.
fn display_of<'a>(facts: &Facts<'a>, b: &'a Made, form: &str) -> Result<Option<&'a Made>, Stop> {
    let Some(st) = super::binding_statement(facts, b)? else { return Ok(None) };
    let Some(l) = super::value_literal(facts, st)? else { return Ok(None) };
    if !matches!(l.status, Status::Known) || facts.s(l, "literal_type")? != Some(form) {
        return Ok(None);
    }
    Ok(Some(l))
}

/// `repository` where the text before the qualified name's last full stop (or any enclosing package prefix) resolves
/// to a file anywhere in the input; `library` otherwise (a name with no full stop among them).
fn origin(facts: &Facts, p: &PyInput, qualified: &str) -> Result<&'static str, Stop> {
    let Some((m, _)) = qualified.rsplit_once('.') else { return Ok("library") };
    Ok(if super::library_shadowed_hard(facts, p, m)? { "repository" } else { "library" })
}

/// The decorator layer of one view.
fn decorators(
    facts: &Facts,
    p: &PyInput,
    roots: &[String],
    v: &Made,
    m: &str,
    index: i64,
    view: &str,
    out: &mut Vec<Draft>,
) -> Result<(), Stop> {
    let def_id = facts.s(v, "definition")?.ok_or(Stop)?;
    let def_path = facts.s(v, "def_path")?.ok_or(Stop)?;
    let def = facts.by_id("syn.definition", def_id)?.ok_or(Stop)?;
    // the definition's file's outcome FIRST: a view_ref stands only for a file read
    let module = module_of(facts, roots, def_path)?.ok_or(Stop)?;
    let scope = match urls_read::file_state(facts, roots, module)? {
        FileState::Read { path, scope } if path == def_path => scope,
        _ => return Err(Stop),
    };
    let count = facts.i(def, "decorators")?.ok_or(Stop)?;
    let mut by_index: Vec<Vec<&Made>> = vec![Vec::new(); count.max(0) as usize];
    for d in facts.of("syn.decorator") {
        if facts.s(d, "path")? == Some(def_path) && facts.s(d, "definition")? == Some(def_id) {
            match facts.i(d, "index")? {
                Some(i) if i >= 0 && i < count => by_index[i as usize].push(*d),
                _ => {}
            }
        }
    }
    for (pos, ds) in by_index.iter().enumerate() {
        let read = match ds.as_slice() {
            [d] => decorator(facts, p, def_path, &scope, module, d)?,
            _ => Err((UNSUPPORTED, [str_v(def_path), Value::Null, Value::Null, Value::Null, Value::Null, Value::Null])),
        };
        match read {
            Ok((qualified, site)) => {
                let d = ds[0];
                out.push(Draft::known(
                    KIND,
                    vec![
                        ("module", str_v(m)),
                        ("index", int(index)),
                        ("layer", str_v("decorator")),
                        ("position", int(pos as i64)),
                        ("view", Value::Str(view.to_string())),
                        ("settings_module", Value::Null),
                        ("origin", str_v(origin(facts, p, &qualified)?)),
                        ("qualified", Value::Str(qualified)),
                        ("site_args", str_v(site)),
                        ("path", str_v(def_path)),
                        ("line", facts.v(d, "line")?.clone()),
                        ("col", facts.v(d, "col")?.clone()),
                        ("end_line", facts.v(d, "end_line")?.clone()),
                        ("end_col", facts.v(d, "end_col")?.clone()),
                    ],
                ));
            }
            Err((reason, place)) => {
                let mut g: Gap = bare_gap(DECORATOR_UNRESOLVED, KIND, "fact", reason);
                g.place = place;
                out.push(gap(facts.kinds, g)?);
            }
        }
    }
    Ok(())
}

/// The module of a file: its one pysyn.module_name.
fn module_of<'a>(facts: &Facts<'a>, roots: &[String], path: &str) -> Result<Option<&'a str>, Stop> {
    let mut found = Vec::new();
    for f in facts.of("pysyn.module_name") {
        if facts.s(f, "path")? == Some(path) {
            if let Some(m) = facts.s(f, "module")? {
                found.push(m);
            }
        }
    }
    let [m] = found.as_slice() else { return Ok(None) };
    Ok(if super::settings_binding::file_of(facts, roots, m)? == Some(path) { Some(*m) } else { None })
}

type Read<'a> = Result<(String, &'static str), (&'a str, [Value; 6])>;

/// One decorator read: its qualified name and its site word; or the gap's reason and the decorator's place.
fn decorator<'a>(facts: &Facts<'a>, p: &PyInput, path: &str, scope: &str, own: &str, d: &'a Made) -> Result<Read<'a>, Stop> {
    let place = urls_read::place_of(facts, d)?;
    let fail = |r: &'static str| -> Result<Read<'a>, Stop> { Ok(Err((r, place.clone()))) };
    if !matches!(d.status, Status::Known) {
        return fail(UNSUPPORTED);
    }
    let mut read = vec![facts.id(d)?];
    // the callee alone, or one call of a callee: the call at the decorator's own node
    let call = match (facts.b(d, "is_call")?, facts.s(d, "form")?) {
        (Some(false), Some("name") | Some("attribute_chain")) => None,
        (Some(true), Some("call")) => {
            let node = facts.i(d, "node")?.ok_or(Stop)?;
            let Some(c) = facts.one_at("syn.call", path, node)? else { return fail(UNSUPPORTED) };
            if !matches!(c.status, Status::Known)
                || !matches!(facts.s(c, "callee_form")?, Some("name") | Some("attribute_chain"))
                || facts.s(c, "dotted")? != facts.s(d, "dotted")?
            {
                return fail(UNSUPPORTED);
            }
            read.push(facts.id(c)?);
            Some(c)
        }
        _ => return fail(UNSUPPORTED),
    };
    let (Some(root), Some(last), Some(parts)) = (facts.s(d, "root")?, facts.s(d, "last")?, facts.i(d, "parts")?) else {
        return fail(UNSUPPORTED);
    };
    let Some(b) = bound_once(facts, path, scope, root)? else { return fail(UNSUPPORTED) };
    read.push(facts.id(b)?);
    let qualified = match (parts, facts.s(b, "construct")?) {
        (1, Some("import_from")) | (2, Some("import_from")) => {
            // the from-import as the import-target facts resolve it, relative imports included (urls_read.rs)
            let Some(i) = urls_read::from_import_at(facts, path, b, root)? else { return fail(UNSUPPORTED) };
            read.push(facts.id(i)?);
            let mm = match urls_read::import_module(facts, path, i)? {
                Some(mm) => mm,
                None if super::kind_decl(facts.kinds, super::ASSUMED_SHAPE_KIND).is_some()
                    && facts.i(i, "level")? == Some(0)
                    && facts.s(i, "module")?.is_some_and(|m| m == "django" || m.starts_with("django."))
                    && super::module_in_repo(facts, p, "django")? == super::RepoShadow::OutsideRoots =>
                {
                    facts.s(i, "module")?.ok_or(Stop)?
                }
                None => return fail(UNSUPPORTED),
            };
            let Some(n) = facts.s(i, "imported")? else { return fail(UNSUPPORTED) };
            if parts == 1 { format!("{mm}.{n}") } else { format!("{mm}.{n}.{last}") }
        }
        (1, Some("function_def")) | (1, Some("class_def")) => {
            let node = facts.i(b, "node")?.ok_or(Stop)?;
            let Some(def) = facts.one_at("syn.definition", path, node)? else { return fail(UNSUPPORTED) };
            let kind_ok = matches!(facts.s(def, "definition_kind")?, Some("function") | Some("class"));
            if !matches!(def.status, Status::Known) || !kind_ok || facts.s(def, "name")? != Some(root) {
                return fail(UNSUPPORTED);
            }
            read.push(facts.id(def)?);
            format!("{own}.{root}")
        }
        (2, Some("import")) => {
            let node = facts.i(b, "node")?.ok_or(Stop)?;
            let Some(i) = facts.one_at("syn.import", path, node)? else { return fail(UNSUPPORTED) };
            if !matches!(i.status, Status::Known)
                || facts.s(i, "form")? != Some("import")
                || facts.s(i, "module")? != Some(root)
                || facts.s(i, "local")? != Some(root)
                || root.contains('.')
            {
                return fail(UNSUPPORTED);
            }
            read.push(facts.id(i)?);
            format!("{root}.{last}")
        }
        _ => return fail(UNSUPPORTED),
    };
    // how it is called: the call's arguments by fact
    let site = match call {
        None => "bare",
        Some(c) => {
            let cid = facts.id(c)?;
            let mut args = Vec::new();
            for a in facts.of("syn.call_argument") {
                if facts.s(a, "path")? == Some(path) && facts.s(a, "call")? == Some(cid.as_str()) {
                    args.push(*a);
                    read.push(facts.id(a)?);
                }
            }
            let stars = facts.b(c, "has_star")? != Some(false) || facts.b(c, "has_double_star")? != Some(false);
            let (pos, kw) = (facts.i(c, "positional")?, facts.i(c, "keywords")?);
            if args.is_empty() && !stars && pos == Some(0) && kw == Some(0) {
                "bare"
            } else {
                let mut all_kw = !args.is_empty() && !stars && pos == Some(0) && kw == Some(args.len() as i64);
                for a in &args {
                    all_kw = all_kw
                        && matches!(a.status, Status::Known)
                        && facts.s(a, "keyword")?.is_some()
                        && facts.b(a, "is_star")? == Some(false)
                        && facts.b(a, "is_double_star")? == Some(false);
                }
                if all_kw { "keywords" } else { "other" }
            }
        }
    };
    if let Some(r) = super::python_withheld(facts, DECORATOR_KINDS, path, scope, Some(root), &read)? {
        return Ok(Err((r, place)));
    }
    Ok(Ok((qualified, site)))
}

/// The count of a name's bindings in a scope (syn.binding_count); none where no count stands or it is not known.
/// (The URL group's reading in urls_read.rs, written again here so that no line of that file changes.)
fn count(facts: &Facts, scope: &str, name: &str) -> Result<Option<i64>, Stop> {
    for c in facts.of("syn.binding_count") {
        if facts.s(c, "scope")? == Some(scope) && facts.s(c, "name")? == Some(name) {
            return facts.i(c, "count");
        }
    }
    Ok(None)
}

/// The one binding of a name at a file's module scope: its count is one, one syn.binding of the name stands in the
/// scope, known, written there, by a statement that is an element of the module's own body. None otherwise. (The
/// URL group's reading, written again here.)
fn bound_once<'a>(facts: &Facts<'a>, path: &str, scope: &str, name: &str) -> Result<Option<&'a Made>, Stop> {
    if count(facts, scope, name)? != Some(1) {
        return Ok(None);
    }
    let mut found = Vec::new();
    for b in facts.of("syn.binding") {
        if facts.s(b, "path")? == Some(path) && facts.s(b, "scope")? == Some(scope) && facts.s(b, "name")? == Some(name) {
            found.push(*b);
        }
    }
    let [b] = found.as_slice() else { return Ok(None) };
    if !matches!(b.status, Status::Known) || facts.s(b, "written_in")? != Some(scope) {
        return Ok(None);
    }
    let Some(sid) = facts.s(b, "statement")? else { return Ok(None) };
    let Some(st) = facts.by_id("syn.statement", sid)? else { return Ok(None) };
    if !super::in_module_body(facts, st)? {
        return Ok(None);
    }
    Ok(Some(*b))
}

