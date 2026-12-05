//! F10, stdhttp.server_construction: one fact for each place the read set fixes the served handler class or builds a
//! server: a call whose callee's binding site resolves to a T-SERVERS class or to a module-level class of the read
//! set whose written bases reach one (`call`); a store of an attribute `RequestHandlerClass` on any receiver
//! (`handler_class_store`); a module-level class of the read set whose written bases reach T-SERVERS
//! (`server_subclass`). Its gaps: `handler_class_computed` (field handler_resolved) where the handler argument is of a
//! form other than a name or a dotted name, or where its (root) name's binding site is not known; the same construct
//! with field handler_arg_form, beside the one on handler_resolved, where the argument's or the stored value's form
//! was not read (a fact or field withheld, a value node no fact tells the form of, a call where no handler argument
//! is found by the parameter the server class's own signature names, or where that parameter is not told: see
//! handler_parameter), so that the form is null there and never a word not read;
//! `handler_class_disagrees` at each of two facts whose handlers resolve to
//! different bindings, each withholding the other; `handler_class_not_declared` at a fact whose handler resolves to a
//! binding other than the declared class's, where that class is known. A server_subclass fact that an earlier step's
//! `server_dispatch_overridden` gap withholds is written not known. A file under a gap at its extent (the half's gap of
//! extent file on it) is not read: no fact of this group is written at its nodes. Stops: those of the folder (mod.rs).

use std::collections::BTreeMap;

use super::{Draft, Facts, GapOn, Place, finish, gap, gaps_of, node_id, not_known, str_v};
use crate::json::Value;
use crate::trunk::step::{self, Handed, Made, Returned, Stop};

pub const KIND: &str = "stdhttp.server_construction";

/// The keyword of the handler argument where a store names it (`x.RequestHandlerClass = H`), and the parameter of
/// the classes BASE_SIGNATURE_MODULES names.
const HANDLER_KEYWORD: &str = "RequestHandlerClass";

/// THE HANDLER'S PARAMETER WHERE THE ROW CARRIES NONE: the modules whose server classes take the handler class as
/// socketserver.BaseServer's own __init__ does, `RequestHandlerClass` at position 1 after the server address (the
/// classes of socketserver, and those of http.server, which subclass socketserver.TCPServer). A T-SERVERS row of any
/// other module that carries no `handler_parameter` member gives no parameter: the handler is not read (a gap), never
/// read at position 1 or by this keyword.
const BASE_SIGNATURE_MODULES: [&str; 2] = ["socketserver", "http.server"];

/// The parameter a server class takes its handler class by: the row's own `handler_parameter` where it carries one;
/// else RequestHandlerClass at position 1 for a class of BASE_SIGNATURE_MODULES; else None (not read).
fn handler_parameter(rel: &super::Release, class: &str) -> Option<(String, i64)> {
    match rel.server_params.get(class) {
        Some(Some(p)) => Some(p.clone()),
        Some(None) if class.rsplit_once('.').is_some_and(|(m, _)| BASE_SIGNATURE_MODULES.contains(&m)) => {
            Some((HANDLER_KEYWORD.to_string(), 1))
        }
        _ => None,
    }
}

/// A fact with the binding its handler resolves to, where it does.
struct Built {
    fact: Draft,
    site: Option<String>,
}

/// The step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let rel = super::release(p)?;
    let facts = Facts::new(given);
    let mut built: Vec<Built> = Vec::new();
    let mut gaps: Vec<Draft> = Vec::new();
    let mut arguments: Option<Arguments> = None;
    // calls
    for c in facts.of("syn.call") {
        let path = facts.s(c, "path")?.ok_or(Stop)?;
        if file_not_read(&facts, path)? {
            continue;
        }
        let root = facts.s(c, "root")?.unwrap_or("");
        let dotted = facts.s(c, "dotted")?.unwrap_or("");
        let server_class = match facts.s(c, "callee_form")? {
            Some("name") | Some("attribute_chain") => {
                let parts = facts.i(c, "parts")?.unwrap_or(1);
                // the callee's site at its own reference, found by its enclosure fact (not the node after the call's)
                let callee = match super::callee_reference(&facts, c)? {
                    Some(r) => r,
                    None => continue,
                };
                let at = facts.i(callee, "node")?.ok_or(Stop)?;
                match super::site_of(&facts, path, at, root, parts)? {
                    None => None,
                    Some(bs) => match super::qualified(&facts, bs, dotted, root)? {
                        // named like the library: no import of a module name the read set holds gives a release name
                        Some(q) if taken_from_named_like(&facts, &rel, &q)? => None,
                        // the alias `import m as n`: read as m only where its sentence's three tests hold
                        Some(_) if alias_read(&facts, &rel, bs)? == Some(false) => None,
                        Some(q) if rel.servers.contains(&q) => Some(q),
                        Some(_) => None,
                        None => match super::class_of_site(&facts, bs)? {
                            Some(d) => super::walk(&facts, &rel, d, &rel.servers)?.reached.map(|(q, _)| q),
                            None => None,
                        },
                    },
                }
            }
            _ => None,
        };
        let Some(server_class) = server_class else { continue };
        let call_id = facts.id(c)?;
        // the parameter the class's own signature takes the handler by; none told: the handler is not read
        let param = handler_parameter(&rel, &server_class);
        let (pname, ppos) = match &param {
            Some((n, i)) => (n.as_str(), *i),
            None => ("", -1),
        };
        let mut arg: Option<&Made> = None;
        let mut starred_before = false;
        // the call's arguments in the order made, by an index of the call each names, made once; the first stop the
        // scan of every argument meets before or among them stops here as it would there
        let (mine, stop): (&[usize], Option<&(usize, Stop)>) = if param.is_none() {
            (&[], None)
        } else {
            let a = arguments.get_or_insert_with(|| Arguments::of(&facts));
            (a.of_call.get(call_id.as_str()).map_or(&[], Vec::as_slice), a.stop.as_ref())
        };
        for &n in mine {
            if stop.is_some_and(|(s, _)| *s < n) {
                break;
            }
            let a = facts.of("syn.call_argument")[n];
            let kw = facts.s(a, "keyword")?;
            let pos = facts.i(a, "position")?;
            if kw == Some(pname) {
                arg = Some(a);
            } else if kw.is_none() && facts.b(a, "is_double_star")? != Some(true) {
                if facts.b(a, "is_star")? == Some(true) && pos.is_some_and(|x| x <= ppos) {
                    starred_before = true;
                }
                if pos == Some(ppos) && arg.is_none() {
                    arg = Some(a);
                }
            }
        }
        if let Some((_, e)) = stop {
            return Err(e.clone());
        }
        // NO HANDLER ARGUMENT FOUND (none at the parameter's position, none by its keyword, no star before it) is a
        // handler not read, never none: the class may take it by a default, or by a parameter not read here
        let (form, written, site_fact, unknown, unread) = match arg {
            None if !starred_before => (None, None, None, false, true),
            None => (Some("starred".to_string()), None, None, false, false),
            Some(a) => argument(&facts, a, starred_before)?,
        };
        let mut values = Place::of(&facts, c)?.values();
        values.extend([
            ("construct", str_v("call")),
            ("server_class", str_v(&server_class)),
            ("handler_arg_form", form.as_deref().map_or(Value::Null, str_v)),
            ("handler_written", written.as_deref().map_or(Value::Null, str_v)),
            ("handler_resolved", Value::Null),
        ]);
        built.push(with_handler(&facts, Draft::known(KIND, values), form.as_deref(), site_fact, unknown, unread, &mut gaps)?);
    }
    // stores of RequestHandlerClass
    for r in facts.of("syn.reference") {
        if facts.s(r, "context")? != Some("store") || facts.s(r, "last")? != Some(HANDLER_KEYWORD) {
            continue;
        }
        if !matches!(facts.s(r, "form")?, Some("attribute_chain") | Some("other_root")) {
            continue;
        }
        if file_not_read(&facts, facts.s(r, "path")?.ok_or(Stop)?)? {
            continue;
        }
        let (form, written, site_fact, unknown, unread) = stored_value(&facts, r)?;
        let mut values = Place::of(&facts, r)?.values();
        values.extend([
            ("construct", str_v("handler_class_store")),
            ("server_class", Value::Null),
            ("handler_arg_form", form.as_deref().map_or(Value::Null, str_v)),
            ("handler_written", written.as_deref().map_or(Value::Null, str_v)),
            ("handler_resolved", Value::Null),
        ]);
        built.push(with_handler(&facts, Draft::known(KIND, values), form.as_deref(), site_fact, unknown, unread, &mut gaps)?);
    }
    // server classes of ours
    let overridden: Vec<String> = gaps_of(&facts, "stdhttp.server_dispatch_overridden")?
        .into_iter()
        .map(|g| facts.s(g, "withholds_fact").map(|s| s.unwrap_or("").to_string()))
        .collect::<Result<_, _>>()?;
    for d in super::module_classes(&facts)? {
        if file_not_read(&facts, facts.s(d, "path")?.ok_or(Stop)?)? {
            continue;
        }
        let Some((q, _)) = super::walk(&facts, &rel, d, &rel.servers)?.reached else { continue };
        let mut values = Place::of(&facts, d)?.values();
        values.extend([
            ("construct", str_v("server_subclass")),
            ("server_class", str_v(&q)),
            ("handler_arg_form", Value::Null),
            ("handler_written", Value::Null),
            ("handler_resolved", Value::Null),
        ]);
        let mut fact = Draft::known(KIND, values);
        if overridden.contains(&super::draft_id(facts.kinds, &fact)?) {
            not_known(facts.kinds, &mut fact, "unsupported")?;
        }
        built.push(Built { fact, site: None });
    }
    // two constructions that disagree, and a handler other than the declared class
    let declared: Vec<String> = super::declared_classes(&facts, p)?
        .into_iter()
        .filter_map(|(_, d)| d)
        .map(|d| step::fact_id(facts.kinds, "syn.binding", &[facts.v(d, "path")?.clone(), facts.v(d, "node")?.clone()]))
        .collect::<Result<_, _>>()?;
    let ids: Vec<String> = built.iter().map(|b| super::draft_id(facts.kinds, &b.fact)).collect::<Result<_, _>>()?;
    let mut withheld: Vec<Option<&'static str>> = vec![None; built.len()];
    for (i, b) in built.iter().enumerate() {
        let Some(site) = &b.site else { continue };
        for (j, o) in built.iter().enumerate() {
            if let Some(other) = &o.site
                && i != j
                && other != site
            {
                gaps.push(on(facts.kinds, &b.fact, "stdhttp.handler_class_disagrees", &ids[j], None, "ambiguous")?);
                withheld[j] = Some("ambiguous");
            }
        }
        if !declared.is_empty() && !declared.contains(site) {
            gaps.push(on(facts.kinds, &b.fact, "stdhttp.handler_class_not_declared", &ids[i], None, "ambiguous")?);
            withheld[i] = Some("ambiguous");
        }
    }
    let mut out = Vec::new();
    for (b, w) in built.into_iter().zip(withheld) {
        let mut fact = b.fact;
        if let Some(reason) = w {
            not_known(facts.kinds, &mut fact, reason)?;
        }
        out.push(fact);
    }
    out.extend(gaps);
    finish(given.kinds, out)
}

/// The syn.call_argument facts by the call each names, as places in the order made, and the first stop a scan of
/// them meets on the `call` operand, with its place.
struct Arguments<'a> {
    of_call: BTreeMap<&'a str, Vec<usize>>,
    stop: Option<(usize, Stop)>,
}

impl<'a> Arguments<'a> {
    fn of(facts: &Facts<'a>) -> Arguments<'a> {
        let mut out = Arguments { of_call: BTreeMap::new(), stop: None };
        for (n, a) in facts.of("syn.call_argument").iter().enumerate() {
            match facts.s(a, "call") {
                Err(e) => {
                    out.stop = Some((n, e));
                    break;
                }
                Ok(Some(c)) => out.of_call.entry(c).or_default().push(n),
                Ok(None) => {}
            }
        }
        out
    }
}

/// Whether a file of the read set is not read: a gap of extent file stands on its path (the half's gap at the file's
/// extent, as for a package's own file that is a declared root). No fact of this group is written at its nodes.
/// Asked once for each path of the step's facts.
pub(super) fn file_not_read(facts: &Facts, path: &str) -> Result<bool, Stop> {
    facts.not_read_memo(path, || file_not_read_scan(facts, path))
}

fn file_not_read_scan(facts: &Facts, path: &str) -> Result<bool, Stop> {
    let gk = super::gap_kind(facts.kinds)?;
    for g in facts.of(gk) {
        // a gap of the folder's own listing construct says one step's kind was not listed whole, not that the file
        // was not read: the steps ask the one test for their own kinds
        if facts.s(g, "construct")? == Some(super::LISTING_NOT_READ) {
            continue;
        }
        if facts.s(g, "extent")? == Some("file") && facts.s(g, "path")? == Some(path) {
            return Ok(true);
        }
    }
    Ok(false)
}

/// NAMED LIKE THE LIBRARY: the release modules (every module T-SERVERS's rows live in, read from the table) for which
/// the read set holds a module or package whose name IS, or BEGINS WITH, that module's name (a pysyn.module_name of
/// the read set). Where one stands, no import of that name gives a name of the release. Asked once for the step's
/// facts.
pub(super) fn named_like_release<'r>(facts: &Facts, rel: &'r super::Release) -> Result<Vec<&'r str>, Stop> {
    let named = facts.named_like_memo(&rel.server_modules, || {
        let mut out = Vec::new();
        for m in &rel.server_modules {
            for x in facts.of("pysyn.module_name") {
                if facts.s(x, "module")?.is_some_and(|n| n.starts_with(m.as_str())) {
                    out.push(m.clone());
                    break;
                }
            }
        }
        Ok(out)
    })?;
    Ok(rel.server_modules.iter().filter(|m| named.contains(m)).map(String::as_str).collect())
}

/// Whether a qualified name is taken through a release module's name that the read set holds a module named like:
/// it then names no class of the release.
pub(super) fn taken_from_named_like(facts: &Facts, rel: &super::Release, q: &str) -> Result<bool, Stop> {
    Ok(named_like_release(facts, rel)?.iter().any(|m| q == *m || q.strip_prefix(m).is_some_and(|r| r.starts_with('.'))))
}

/// THE ALIAS: for a binding site whose one binding is `import m as n`, m a module T-SERVERS's rows live in:
/// `Some(true)` where the chain is read as m and the rest, ONLY WHERE no module or package of the read set is named
/// like m, the trunk's syn.binding_count of n at the file's MODULE scope is known and is 1, that one binding is the
/// import (the site's binding, in that scope), and no scope of the file declares n global (no pysyn.scope_declaration
/// of form global for n in the file; none not known; no gap withholding that kind on the file or the input);
/// `Some(false)` otherwise. `None` where the site's binding is no such alias.
/// Asked once for each binding site of the step's facts.
pub(super) fn alias_read<'a>(facts: &Facts<'a>, rel: &super::Release, bs: &'a Made) -> Result<Option<bool>, Stop> {
    facts.alias_memo(&rel.server_modules, bs, || alias_read_once(facts, rel, bs))
}

fn alias_read_once<'a>(facts: &Facts<'a>, rel: &super::Release, bs: &'a Made) -> Result<Option<bool>, Stop> {
    let Some(site) = facts.s(bs, "site")? else { return Ok(None) };
    let Some(b) = facts.by_id_indexed("syn.binding", site)? else { return Ok(None) };
    if facts.s(b, "construct")? != Some("import") {
        return Ok(None);
    }
    let (Some(path), Some(node)) = (facts.s(b, "path")?, facts.i(b, "node")?) else { return Ok(None) };
    let Some(imp) = facts.at_indexed("syn.import", path, node)? else { return Ok(None) };
    if facts.s(imp, "form")? != Some("import_as") {
        return Ok(None);
    }
    let Some(m) = facts.s(imp, "module")? else { return Ok(None) };
    if !rel.server_modules.contains(m) {
        return Ok(None);
    }
    if !matches!(imp.status, step::Status::Known) || !matches!(b.status, step::Status::Known) {
        return Ok(Some(false));
    }
    if named_like_release(facts, rel)?.contains(&m) {
        return Ok(Some(false));
    }
    let Some(name) = facts.s(b, "name")? else { return Ok(Some(false)) };
    let mut module_scope: Option<String> = None;
    for sc in facts.of("syn.scope") {
        if facts.s(sc, "path")? == Some(path) && facts.s(sc, "scope_kind")? == Some("module") {
            module_scope = Some(facts.id(sc)?);
        }
    }
    let Some(scope) = module_scope else { return Ok(Some(false)) };
    if facts.s(b, "scope")? != Some(scope.as_str()) {
        return Ok(Some(false));
    }
    let mut one = false;
    for c in facts.of("syn.binding_count") {
        if facts.s(c, "scope")? == Some(scope.as_str()) && facts.s(c, "name")? == Some(name) {
            one = matches!(c.status, step::Status::Known) && facts.i(c, "count")? == Some(1);
        }
    }
    if !one {
        return Ok(Some(false));
    }
    for d in facts.of("pysyn.scope_declaration") {
        if facts.s(d, "path")? != Some(path) {
            continue;
        }
        if !matches!(d.status, step::Status::Known) || (facts.s(d, "name")? == Some(name) && facts.s(d, "form")? == Some("global")) {
            return Ok(Some(false));
        }
    }
    let gk = super::gap_kind(facts.kinds)?;
    for g in facts.of(gk) {
        if matches!(facts.s(g, "withholds_kind")?, None | Some("pysyn.scope_declaration"))
            && (facts.s(g, "extent")? == Some("input") || facts.s(g, "path")? == Some(path))
        {
            return Ok(Some(false));
        }
    }
    Ok(Some(true))
}

/// A gap at an F10's place.
fn on(kinds: &crate::eval::kinds::KindList, at: &Draft, construct: &'static str, withholds: &str, field: Option<&'static str>, reason: &'static str) -> Result<Draft, Stop> {
    gap(
        kinds,
        GapOn {
            construct,
            at: Place::of_draft(at),
            withholds_kind: KIND,
            withholds_path: at.get("path").clone(),
            withholds_fact: withholds.to_string(),
            withholds_field: field,
            met_by: None,
            reason,
        },
    )
}

/// A fact with its handler's binding site written, or its gap where the handler is computed or where the binding
/// site of its (root) name is not known (F10's sentence: handler_resolved null under the gap, field handler_resolved,
/// and the fact takes part in no `handler_class_disagrees` or `handler_class_not_declared` gap). Where the form was
/// not read (`unread`, the form then null), the same construct is written twice: on field handler_arg_form and on
/// field handler_resolved.
fn with_handler(facts: &Facts, mut fact: Draft, form: Option<&str>, site: Option<&Made>, unknown: bool, unread: bool, gaps: &mut Vec<Draft>) -> Result<Built, Stop> {
    let mut bound = None;
    match form {
        None if unread => {
            let id = super::draft_id(facts.kinds, &fact)?;
            gaps.push(on(facts.kinds, &fact, "stdhttp.handler_class_computed", &id, Some("handler_arg_form"), "unread")?);
            gaps.push(on(facts.kinds, &fact, "stdhttp.handler_class_computed", &id, Some("handler_resolved"), "unread")?);
        }
        None => {}
        Some("name") | Some("attribute_chain") if unknown => {
            let id = super::draft_id(facts.kinds, &fact)?;
            gaps.push(on(facts.kinds, &fact, "stdhttp.handler_class_computed", &id, Some("handler_resolved"), "unread")?);
        }
        Some("name") | Some("attribute_chain") => {
            if let Some(bs) = site {
                fact.set("handler_resolved", Value::Str(facts.id(bs)?));
                bound = facts.s(bs, "site")?.map(str::to_string);
            }
        }
        Some(_) => {
            let id = super::draft_id(facts.kinds, &fact)?;
            gaps.push(on(facts.kinds, &fact, "stdhttp.handler_class_computed", &id, Some("handler_resolved"), "unread")?);
        }
    }
    Ok(Built { fact, site: bound })
}

/// The handler as read: its form, its dotted text, the binding site of its (root) name, whether that binding site is
/// not known, and whether the form was not read (the form then null).
type Handler<'a> = (Option<String>, Option<String>, Option<&'a Made>, bool, bool);

/// The handler argument's form, its dotted text where it is a name or a dotted name, the binding site of its
/// (root) name, and whether that binding site is not known; the form null and not read where the argument's form is
/// null (its fact not known or the field withheld).
fn argument<'a>(facts: &Facts<'a>, a: &'a Made, starred_before: bool) -> Result<Handler<'a>, Stop> {
    let form = if starred_before {
        "starred"
    } else {
        match facts.s(a, "form")? {
            Some(f) => f,
            None => return Ok((None, None, None, false, true)),
        }
    };
    if !matches!(form, "name" | "attribute_chain") {
        return Ok((Some(form.to_string()), None, None, false, false));
    }
    let path = facts.s(a, "path")?.ok_or(Stop)?;
    let n = facts.i(a, "node")?.ok_or(Stop)?;
    let root = facts.s(a, "root")?.unwrap_or("");
    let parts = facts.i(a, "parts")?.unwrap_or(1);
    let site = super::site_of(facts, path, n, root, parts)?;
    let unknown = site.is_none() && super::site_not_known(facts, path, n, parts)?;
    Ok((Some(form.to_string()), facts.s(a, "dotted")?.map(str::to_string), site, unknown, false))
}

/// The value a store of RequestHandlerClass stores: the assignment's value node, its form, its dotted text and the
/// binding site of its (root) name, and whether that binding site is not known. The form is null and not read where
/// the value node is not found, where its reference's form is null, and where no reference, call or literal fact
/// stands at it; `other` only for a reference whose form is read and is neither a name nor a dotted name.
fn stored_value<'a>(facts: &Facts<'a>, r: &'a Made) -> Result<Handler<'a>, Stop> {
    let none = Ok((None, None, None, false, true));
    let Some(role) = facts.s(r, "parent_role")? else { return none };
    let Some(e) = facts.by_id_indexed("syn.enclosure", role)? else { return none };
    let Some(assign) = facts.s(e, "ancestor")? else { return none };
    let mut inner: Option<&str> = None;
    for o in facts.of("syn.enclosure") {
        if facts.s(o, "ancestor")? == Some(assign) && facts.s(o, "role")? == Some("value") && facts.i(o, "distance")? == Some(1) {
            inner = facts.s(o, "inner")?;
        }
    }
    let Some(inner) = inner else { return none };
    let path = facts.v(r, "path")?;
    for v in facts.of("syn.reference") {
        if facts.v(v, "path")?.as_str() == path.as_str() && node_id(facts, path, facts.i(v, "node")?.ok_or(Stop)?)? == inner {
            let form = match facts.s(v, "form")? {
                Some("name") => "name",
                Some("attribute_chain") => "attribute_chain",
                Some(_) => "other",
                None => return none,
            };
            if form == "other" {
                return Ok((Some(form.to_string()), None, None, false, false));
            }
            let n = facts.i(v, "node")?.ok_or(Stop)?;
            let root = facts.s(v, "root")?.unwrap_or("");
            let parts = facts.i(v, "parts")?.unwrap_or(1);
            let p = path.as_str().ok_or(Stop)?;
            let site = super::site_of(facts, p, n, root, parts)?;
            let unknown = site.is_none() && super::site_not_known(facts, p, n, parts)?;
            return Ok((Some(form.to_string()), facts.s(v, "dotted")?.map(str::to_string), site, unknown, false));
        }
    }
    for (kind, form) in [("syn.call", "call"), ("syn.literal", "literal")] {
        for f in facts.of(kind) {
            if facts.v(f, "path")?.as_str() == path.as_str() && node_id(facts, path, facts.i(f, "node")?.ok_or(Stop)?)? == inner {
                return Ok((Some(form.to_string()), None, None, false, false));
            }
        }
    }
    none
}
