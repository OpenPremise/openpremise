//! fastapi.dependency: one fact for each dependency site. A parameter of a registered handler whose default is a
//! call of `fastapi.Depends` or `fastapi.Security` (site parameter_default), or whose annotation holds such a call
//! (parameter_annotation); and each item of a `dependencies=` list display of a registering call (route_list), an
//! APIRouter call (router_list), an include_router call (include_list) or a FastAPI call (application_list), read
//! whatever its marker. The place is the marker call's, or the item's where it is no call. A dependency is followed
//! to its own callee and no further. Its values are the operand table's; the callee's body is read by body.rs,
//! which also tells whether the errors and the header names of a body of list G are those tried (tried.rs);
//! `callee_uses` says whether the callee's name is used anywhere but as the argument of Depends; the absence
//! test's words (`carrier_form`, `carrier_default`, `first_test`, `test_body`, `test_raise`, `callee_generator`) are read by
//! absence.rs, and `absence_form` is a word made here from this fact's own words. Its
//! gaps: `callee_unread` (field callee), `python_fact_absent` (field body_form) where a form of the closed lists asks
//! a fact this tree's Python half does not write, `name_not_told` (field body_form) where a name of the callee's
//! definition is not told, and (field callee, in place of `callee_unread`) where the count of the callee's own name
//! is not told, and, each withholding this kind for one file: `registration_unread` for a file not
//! accepted, `python_fact_not_known` for a file not told, `callee_not_told` for a file that holds a call whose
//! callee is not told, and `dependencies_unseen` for a file that holds a registration whose handler's parameters
//! are not seen (the handler is not read, or is no function). Stops: those of the folder (mod.rs).

use std::collections::BTreeSet;

use super::{Draft, Facts, GapOn, Q_DEPENDS, Q_REQUEST, Q_SECURITY, Told, absence, body, finish, gap_on_field, int, str_v};
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

pub const KIND: &str = "fastapi.dependency";

/// The places of the one argument of every call of Depends with one positional name.
pub(super) type Places = BTreeSet<(String, i64)>;

pub(super) fn depends_arguments(facts: &Facts) -> Result<Places, Stop> {
    let mut out = BTreeSet::new();
    for call in facts.known("syn.call") {
        if marker(facts, Some(call))? == "depends_one_name" {
            // the marker read the arguments whole (mod.rs `arguments_whole`); the one argument is read through it
            if let Some(args) = super::arguments_whole(facts, call)?
                && let [a] = args.as_slice()
            {
                let (path, node) = facts.place(a)?;
                out.insert((path.to_string(), node));
            }
        }
    }
    Ok(out)
}

/// How the input uses the name a dependency's callee is bound by: `depends_only` where every syn.binding_site of
/// the input that names that binding is the one argument of a call of Depends with one positional name (or stands
/// at the binding's own place), and no from-import of the input takes the name from its module; `other` where one
/// use is anything else; `unread` where a binding site, an import or an import's target of the input is not known.
/// A guard's function is an object: a use of its name outside Depends may set an attribute of it, bind it to
/// another name or hand it on, and these makers follow none of those.
pub(super) fn callee_uses(facts: &Facts, binding: &Made, arguments: &Places) -> Result<&'static str, Stop> {
    let id = facts.id(binding)?;
    let own = facts.place(binding)?;
    let Some(name) = facts.s(binding, "name")? else { return Ok("unread") };
    // every use of the name is read over the binding sites of the whole input: asked whole first
    if facts.listed("syn.binding_site", None) != super::Listed::Whole {
        return Ok("unread");
    }
    let mut only = true;
    for bs in facts.of("syn.binding_site") {
        if !super::site_is_told(facts, bs)? {
            return Ok("unread");
        }
        if facts.s(bs, "site")? != Some(id.as_str()) {
            continue;
        }
        let place = facts.place(bs)?;
        if place != own && !arguments.contains(&(place.0.to_string(), place.1)) {
            only = false;
        }
    }
    let module = match super::module_of(facts, own.0)? {
        Some(m) => facts.s(m, "module")?,
        None => None,
    };
    Ok(match super::taken_by_from_import(facts, name, module, own.0)? {
        None => "unread",
        Some(false) if only => "depends_only",
        Some(_) => "other",
    })
}

/// The step.
pub fn make(given: &Handed) -> Returned {
    super::input(given)?;
    let facts = Facts::new(given);
    let mut out = super::files_unread(&facts, KIND)?;
    out.extend(super::callee_gaps(&facts, KIND)?);
    let mut seen: BTreeSet<String> = BTreeSet::new();
    let uses = depends_arguments(&facts)?;
    // the registrations whose handler's parameters are not seen: the handler is not read, or is no function (a
    // class under a registering decorator). One a file, with the registration's call
    let mut unseen: Vec<(&str, &Made)> = Vec::new();
    for reg in super::registrations(&facts)? {
        match super::handler_of(&facts, &reg)? {
            Some(h) if facts.s(h, "definition_kind")? == Some("function") => {
                if seen.insert(facts.id(h)?) {
                    parameter_sites(&facts, h, &uses, &mut out)?;
                }
            }
            _ => {
                let (path, _) = facts.place(reg.call)?;
                if !unseen.iter().any(|(p, _)| *p == path) {
                    unseen.push((path, reg.call));
                }
            }
        }
        list_sites(&facts, reg.call, "route_list", &uses, &mut out)?;
    }
    // a dependency such a handler's parameters hold is made no fact: the kind is withheld for the file, never
    // read as holding none there
    for (path, call) in unseen {
        out.push(super::gap(
            facts.kinds,
            GapOn {
                construct: "fastapi.dependencies_unseen",
                place: super::no_place(),
                withholds_kind: KIND,
                extent: "file",
                withholds_path: str_v(path),
                withholds_fact: None,
                withholds_field: None,
                met_by: Some(("syn.call", facts.id(call)?)),
                reason: "unread",
            },
        )?);
    }
    for (kind, site) in [("fastapi.router", "router_list"), ("fastapi.application", "application_list")] {
        for f in facts.known(kind) {
            if let Some(call) = facts.by_id("syn.call", facts.s(f, "call")?.ok_or(Stop)?)? {
                list_sites(&facts, call, site, &uses, &mut out)?;
            }
        }
    }
    for call in super::method_calls(&facts, &["include_router"])? {
        list_sites(&facts, call, "include_list", &uses, &mut out)?;
    }
    finish(given.kinds, out)
}

/// The marker word of a node: a call of Depends with one positional argument that is a name and nothing else
/// (`depends_one_name`), any other call of Depends (`depends_other`), a call of Security (`security`), anything else
/// (`other`).
fn marker(facts: &Facts, call: Option<&Made>) -> Result<&'static str, Stop> {
    let Some(c) = call else { return Ok("other") };
    if super::calls(facts, c, &Q_SECURITY)? {
        return Ok("security");
    }
    if !super::calls(facts, c, &Q_DEPENDS)? {
        return Ok("other");
    }
    // the arguments read whole (mod.rs `arguments_whole`): a call of Depends whose list is short by a gap is not
    // read as one name, and reads as any other call of Depends, which no line credits
    let Some(args) = super::arguments_whole(facts, c)? else { return Ok("depends_other") };
    let one = matches!(args.as_slice(), [a] if facts.i(a, "position")? == Some(0)
        && facts.b(a, "is_star")? == Some(false)
        && facts.s(a, "form")? == Some("name"));
    Ok(if one { "depends_one_name" } else { "depends_other" })
}

/// The annotation word of a parameter: `none`; `one_name` where the one node under it at role annotation is a name;
/// `other`.
pub(super) fn annotation_form(facts: &Facts, p: &Made) -> Result<&'static str, Stop> {
    if facts.b(p, "has_annotation")? != Some(true) {
        return Ok("none");
    }
    let (path, node) = facts.place(p)?;
    Ok(match super::one_under(facts, path, node, "annotation")? {
        Some(n) => match facts.at("syn.reference", path, n)? {
            Some(r) if facts.s(r, "form")? == Some("name") => "one_name",
            _ => "other",
        },
        None => "other",
    })
}

/// The sites of a handler's parameters.
fn parameter_sites(facts: &Facts, h: &Made, uses: &Places, out: &mut Vec<Draft>) -> Result<(), Stop> {
    let holder = facts.id(h)?;
    for p in super::parameters(facts, h)? {
        let (path, node) = facts.place(p)?;
        let name = facts.v(p, "name")?.clone();
        let index = facts.i(p, "index")?.ok_or(Stop)?;
        let annotation = annotation_form(facts, p)?;
        if facts.s(p, "default_form")? == Some("call") {
            if let Some(id) = facts.s(p, "default")? {
                if let Some(call) = body::with_node_id(facts, "syn.call", path, id)? {
                    if marker(facts, Some(call))? != "other" {
                        site(facts, call, Some(call), "parameter_default", "syn.definition", &holder, name.clone(), index, annotation, uses, out)?;
                    }
                }
            }
        }
        // a marker call anywhere under the parameter's annotation
        let want = super::node_id(facts, path, node)?;
        for e in facts.of("syn.enclosure") {
            if facts.s(e, "path")? == Some(path)
                && facts.s(e, "role")? == Some("annotation")
                && facts.s(e, "ancestor")? == Some(want.as_str())
            {
                if let Some(call) = facts.at("syn.call", path, facts.i(e, "node")?.ok_or(Stop)?)? {
                    if marker(facts, Some(call))? != "other" {
                        site(facts, call, Some(call), "parameter_annotation", "syn.definition", &holder, name.clone(), index, annotation, uses, out)?;
                    }
                }
            }
        }
    }
    Ok(())
}

/// The sites of a call's `dependencies=` list display: one for each item, a call or not.
fn list_sites(facts: &Facts, call: &Made, word: &'static str, uses: &Places, out: &mut Vec<Draft>) -> Result<(), Stop> {
    // the arguments read whole (mod.rs `arguments_whole`): where they are not, the list is not read and its owner
    // reads its `dependencies_form` as `other` by the same helper
    let Some(args) = super::arguments_whole(facts, call)? else { return Ok(()) };
    let (_, _, Some(list)) = super::dependencies_form(facts, &args)? else { return Ok(()) };
    let (path, node) = facts.place(list)?;
    let holder = facts.id(call)?;
    for (n, index) in super::under(facts, path, node, "elts")? {
        let Some(at) = facts.at("syn.node", path, n)? else { continue };
        let item = facts.at("syn.call", path, n)?;
        site(facts, at, item, word, "syn.call", &holder, Value::Null, index.unwrap_or(0), "not_a_parameter", uses, out)?;
    }
    // an item that is a literal is told by its syn.literal, whose parent is the display
    let lid = facts.id(list)?;
    for l in facts.of("syn.literal") {
        if facts.s(l, "parent")? == Some(lid.as_str()) {
            let index = facts.i(l, "index")?.unwrap_or(0);
            site(facts, l, None, word, "syn.call", &holder, Value::Null, index, "not_a_parameter", uses, out)?;
        }
    }
    Ok(())
}

/// The callee a `Depends(NAME)` names: its syn.definition, how the name reaches it, and the binding the name
/// resolves to in the site's file.
fn callee_of<'a>(
    facts: &Facts<'a>,
    call: &'a Made,
    count_untold: &mut Option<Option<&'a Made>>,
) -> Result<Option<(&'a Made, &'static str, &'a Made)>, Stop> {
    // the arguments read whole (mod.rs `arguments_whole`); the marker asked the same before this is reached
    let Some(args) = super::arguments_whole(facts, call)? else { return Ok(None) };
    let [a] = args.as_slice() else { return Ok(None) };
    let (path, node) = facts.place(a)?;
    let Some(r) = facts.at("syn.reference", path, node)? else { return Ok(None) };
    let b = match super::site_binding(facts, r, &["binding_in_input", "attribute_or_submodule"])? {
        super::Taken::Told(b) => b,
        // the callee's name is not told: not followed, and the gap on `callee` says a name is not told
        super::Taken::NotTold(ground) => {
            *count_untold = Some(ground);
            return Ok(None);
        }
        super::Taken::None => return Ok(None),
    };
    let (bpath, bnode) = facts.place(b)?;
    let (Some(scope), Some(name)) = (facts.s(b, "scope")?, facts.s(b, "name")?) else { return Ok(None) };
    if super::module_scope(facts, bpath)?.as_deref() != Some(scope) {
        return Ok(None);
    }
    // whether the name is bound once is asked only of a count that is told: not told is no callee, and the gap
    // on `callee` says a name is not told, its ground this count
    if let Some(ground) = super::count_untold(facts, scope, name)? {
        *count_untold = Some(ground);
        return Ok(None);
    }
    if super::binding_count(facts, scope, name)? != Some(1) {
        return Ok(None);
    }
    match facts.s(b, "construct")? {
        Some("function_def") | Some("class_def") if bpath == path => Ok(match facts.at("syn.definition", bpath, bnode)? {
            // a def or class that is no statement of the module's own body is not followed
            Some(d) if super::module_statement(facts, d)? => Some((d, "same_module", b)),
            _ => None,
        }),
        Some("import_from") if bpath == path => {
            Ok(relative(facts, b, name, count_untold)?.map(|(d, reach)| (d, reach, b)))
        }
        _ => Ok(None),
    }
}

/// The definition a name bound by `from .M import NAME` (level 1, no alias) names: the def or class bound once at
/// the top of the module the Python half gives as the import's target, a file of the input, where the half's link
/// fact for the scope and name stands on that import. The target's word alone says nothing of where a name leads.
fn relative<'a>(
    facts: &Facts<'a>,
    b: &'a Made,
    name: &str,
    count_untold: &mut Option<Option<&'a Made>>,
) -> Result<Option<(&'a Made, &'static str)>, Stop> {
    let (path, node) = facts.place(b)?;
    let Some(imp) = facts.at("syn.import", path, node)? else { return Ok(None) };
    if facts.i(imp, "level")? != Some(1)
        || facts.s(imp, "form")? != Some("from_import")
        || facts.s(imp, "imported")? != Some(name)
        || facts.s(imp, "local")? != Some(name)
        || facts.i(imp, "parts")? != Some(1)
    {
        return Ok(None);
    }
    let id = facts.id(imp)?;
    let mut target = None;
    for t in facts.of("syn.import_target") {
        if matches!(t.status, Status::Known)
            && facts.s(t, "import")? == Some(id.as_str())
            && facts.b(t, "outside_input")? == Some(false)
        {
            target = facts.s(t, "path")?;
        }
    }
    let Some(tpath) = target else { return Ok(None) };
    // where the name leads within the input is the link maker's fact for this scope and name: none, no callee
    let (Some(scope), mut linked) = (facts.s(b, "scope")?, false) else { return Ok(None) };
    for link in facts.of("pysyn.import_link") {
        if matches!(link.status, Status::Known)
            && facts.s(link, "scope")? == Some(scope)
            && facts.s(link, "name")? == Some(name)
            && facts.s(link, "import")? == Some(id.as_str())
            && facts.i(link, "sites")? == Some(1)
        {
            linked = true;
        }
    }
    if !linked {
        return Ok(None);
    }
    let Some(scope) = super::module_scope(facts, tpath)? else { return Ok(None) };
    // the count of the name in the module the import leads to: asked whether it is told before it is read
    if let Some(ground) = super::count_untold(facts, &scope, name)? {
        *count_untold = Some(ground);
        return Ok(None);
    }
    if super::binding_count(facts, &scope, name)? != Some(1) {
        return Ok(None);
    }
    for d in facts.known("syn.definition") {
        if facts.s(d, "path")? == Some(tpath)
            && facts.s(d, "bound_in")? == Some(scope.as_str())
            && facts.s(d, "name")? == Some(name)
            && super::module_statement(facts, d)?
        {
            return Ok(Some((d, "relative_import")));
        }
    }
    Ok(None)
}

/// Whether every name of a callee that resolves to the framework's Request (a parameter's annotation) or
/// HTTPException (a call its own body raises) is written as that bare name, as the cited rows' statements give it.
fn callee_names_bare(facts: &Facts, c: &Made) -> Result<Option<bool>, Stop> {
    for p in super::parameters(facts, c)? {
        let (path, node) = facts.place(p)?;
        if let Some(n) = super::one_under(facts, path, node, "annotation")? {
            if let Some(r) = facts.at("syn.reference", path, n)? {
                if super::names(facts, r, &Q_REQUEST)? {
                    match super::bare(facts, r, "Request")? {
                        Some(true) => {}
                        Some(false) => return Ok(Some(false)),
                        None => return Ok(None),
                    }
                }
            }
        }
    }
    body::errors_bare(facts, c)
}

/// The binding site that is not told of the first reference within a definition's own lines (its parameter list
/// and its body), where there is one. A binding site that is not known keeps only its path and node, so the lines
/// are the known references': each reference of the path whose line lies within the definition's is asked the
/// three-way answer. A reference of a definition nested within those lines counts too: the careful side.
fn name_not_told<'a>(facts: &Facts<'a>, c: &'a Made) -> Result<Option<String>, Stop> {
    let (path, _) = facts.place(c)?;
    let (Some(first), Some(last)) = (facts.i(c, "line")?, facts.i(c, "end_line")?) else { return Ok(None) };
    for r in facts.known("syn.reference") {
        if facts.s(r, "path")? != Some(path) {
            continue;
        }
        match facts.i(r, "line")? {
            Some(l) if l >= first && l <= last => {}
            _ => continue,
        }
        if let Told::NotTold(bs) = super::told(facts, r)? {
            return Ok(Some(facts.id(bs)?));
        }
    }
    Ok(None)
}

/// The parameter word of a callee and the name of its `request` parameter.
fn callee_parameters<'a>(facts: &Facts<'a>, c: &'a Made) -> Result<(&'static str, Option<&'a str>), Stop> {
    let ps = super::parameters(facts, c)?;
    match ps.as_slice() {
        [] => Ok(("none", None)),
        // one parameter handed the bearer value by a scheme of the framework's (list D's guard): its name
        [p] if facts.s(p, "name")? != Some("request") && facts.b(p, "has_default")? == Some(true) => {
            Ok(match body::bearer_parameter(facts, p)? {
                "proof_from_bearer_scheme" => ("proof_from_bearer_scheme", facts.s(p, "name")?),
                "bearer_auto_error_not_true" => ("bearer_auto_error_not_true", None),
                "unread" => ("unread", None),
                _ => ("other", None),
            })
        }
        [p] => {
            let ok = facts.s(p, "name")? == Some("request")
                && facts.s(p, "parameter_kind")? == Some("positional_or_keyword")
                && facts.b(p, "has_default")? == Some(false)
                && annotation_form(facts, p)? == "one_name";
            if !ok {
                return Ok(("other", None));
            }
            let (path, node) = facts.place(p)?;
            let named = match super::one_under(facts, path, node, "annotation")? {
                Some(n) => match facts.at("syn.reference", path, n)? {
                    Some(r) => {
                        // what the annotation's name is bound to is not told: whether this is the request is not read
                        if matches!(super::told(facts, r)?, Told::NotTold(_)) {
                            return Ok(("unread", None));
                        }
                        super::names(facts, r, &Q_REQUEST)?
                    }
                    None => false,
                },
                None => false,
            };
            Ok(if named { ("request_annotated", facts.s(p, "name")?) } else { ("other", None) })
        }
        _ => Ok(("other", None)),
    }
}

/// One site's fact, with its gaps.
#[allow(clippy::too_many_arguments)]
fn site(
    facts: &Facts,
    at: &Made,
    call: Option<&Made>,
    word: &'static str,
    holder_kind: &'static str,
    holder: &str,
    parameter: Value,
    index: i64,
    annotation: &'static str,
    uses: &Places,
    out: &mut Vec<Draft>,
) -> Result<(), Stop> {
    let mark = marker(facts, call)?;
    // the count of the callee's name that is not told, where that is why no callee is followed
    let mut count_untold = None;
    let callee = match (mark, call) {
        ("depends_one_name", Some(c)) => callee_of(facts, c, &mut count_untold)?,
        _ => None,
    };
    let mut d = Draft::known(KIND, super::place_of(facts, at)?);
    d.put("site_form", str_v(word));
    d.put("holder_kind", str_v(holder_kind));
    d.put("holder", str_v(holder));
    d.put("parameter", parameter);
    d.put("index", int(index));
    d.put("annotation_form", str_v(annotation));
    d.put("marker_form", str_v(mark));
    let mut absent = false;
    // the body is not read because a name its definition holds, or one its reading follows, is not told: the
    // ground, the site, where there is one
    let mut untold: Option<Option<String>> = None;
    match callee {
        None => {
            for (name, v) in [
                ("callee_form", str_v("unread")),
                ("callee", Value::Null),
                ("callee_reach", str_v("unread")),
                ("callee_uses", str_v("unread")),
                ("callee_returns_annotated", Value::Null),
                ("names_form", str_v("unread")),
                ("callee_decorators", Value::Null),
                ("callee_parameter_form", str_v("unread")),
                ("body_form", str_v("unread")),
                ("header_name_form", str_v("none")),
                ("raise_form", str_v("unread")),
                ("error_values", str_v("unread")),
                ("header_values", str_v("unread")),
                ("raises", Value::Null),
                ("carrier_form", str_v("unread")),
                ("carrier_default", str_v("unread")),
                ("first_test", str_v("unread")),
                ("test_body", str_v("unread")),
                ("test_raise", str_v("unread")),
                ("callee_generator", Value::Null),
                ("header_declared", str_v("unread")),
                ("carrier_declared", str_v("unread")),
            ] {
                d.put(name, v);
            }
        }
        Some((c, reach, binding)) => {
            let class = facts.s(c, "definition_kind")? == Some("class");
            d.put(
                "callee_form",
                str_v(if class {
                    "class"
                } else if facts.b(c, "is_async")? == Some(true) {
                    "top_level_async_def"
                } else {
                    "top_level_def"
                }),
            );
            d.put("callee", Value::Str(facts.id(c)?));
            d.put("callee_reach", str_v(reach));
            d.put("callee_uses", str_v(callee_uses(facts, binding, uses)?));
            d.put("callee_decorators", facts.v(c, "decorators")?.clone());
            if class {
                d.put("callee_returns_annotated", Value::Bool(false));
                d.put("names_form", str_v("unread"));
                d.put("callee_parameter_form", str_v("other"));
                d.put("body_form", str_v("unread"));
                d.put("header_name_form", str_v("none"));
                d.put("raise_form", str_v("unread"));
                d.put("error_values", str_v("unread"));
                d.put("header_values", str_v("unread"));
                d.put("raises", int(0));
                // a class's instance is made per request: its body is no guard's, and the absence test reads none
                d.put("carrier_form", str_v("other"));
                d.put("carrier_default", str_v("no_carrier"));
                d.put("first_test", str_v("unread"));
                d.put("test_body", str_v("unread"));
                d.put("test_raise", str_v("unread"));
                d.put("callee_generator", facts.v(c, "is_generator")?.clone());
                d.put("header_declared", str_v("none"));
                d.put("carrier_declared", str_v("none"));
            } else {
                d.put(
                    "callee_returns_annotated",
                    super::route::returns_annotated(facts, c)?.map_or(Value::Null, Value::Bool),
                );
                let marked = match call {
                    Some(m) => match super::callee(facts, m)? {
                        Some(r) => super::bare(facts, r, "Depends")?,
                        None => Some(false),
                    },
                    None => Some(false),
                };
                // a name whose binding is not told: not read, never the word of another spelling
                d.put("names_form", str_v(match (marked, callee_names_bare(facts, c)?) {
                    (Some(true), Some(true)) => "row_form",
                    (None, _) | (_, None) => "unread",
                    _ => "other",
                }));
                let (pform, request) = callee_parameters(facts, c)?;
                d.put("callee_parameter_form", str_v(pform));
                let b = match (pform, request) {
                    ("proof_from_bearer_scheme", Some(proof)) => body::read_decode(facts, c, proof)?,
                    _ => body::read(facts, c, if pform == "request_annotated" { request } else { None })?,
                };
                d.put("body_form", str_v(b.form));
                d.put("header_name_form", str_v(b.header));
                d.put("raise_form", str_v(b.raise));
                d.put("error_values", str_v(b.error_values));
                d.put("header_values", str_v(b.header_values));
                d.put("raises", int(b.raises));
                absent = b.absent;
                let a = absence::read(facts, c)?;
                d.put("carrier_form", str_v(a.carrier_form));
                d.put("carrier_default", str_v(a.carrier_default));
                d.put("first_test", str_v(a.first_test));
                d.put("test_body", str_v(a.test_body));
                d.put("test_raise", str_v(a.test_raise));
                d.put("callee_generator", a.generator);
                // THE DECLARED CARRIER at the two places that read a carrier's name (declared_carrier.rs): each
                // header name a body of list G reads (form 2), and the absence test's carrier and its name
                let declared = super::declared_carrier::from_facts(facts)?;
                let header_declared = if b.form == "unread" {
                    "unread"
                } else {
                    let words: Vec<&'static str> =
                        b.keys.iter().map(|k| super::declared_carrier::word(&declared, "header", k)).collect();
                    super::declared_carrier::fold(&words)
                };
                d.put("header_declared", str_v(header_declared));
                let carrier_declared = match a.carrier_form {
                    "header" | "cookie" | "query" => match absence::carrier(facts, c)?.2 {
                        // the framework reads a Header parameter at its name with each `_` written `-`
                        Some(v) if a.carrier_form == "header" => {
                            super::declared_carrier::word(&declared, "header", &v.replace('_', "-"))
                        }
                        Some(v) => super::declared_carrier::word(&declared, a.carrier_form, v),
                        None => "unread",
                    },
                    "unread" => "unread",
                    _ => "none",
                };
                d.put("carrier_declared", str_v(carrier_declared));
                let ground = name_not_told(facts, c)?;
                if b.untold || ground.is_some() {
                    for n in ["names_form", "body_form", "raise_form", "error_values", "header_values"] {
                        d.put(n, str_v("unread"));
                    }
                    for n in ["carrier_form", "carrier_default", "first_test", "test_body", "test_raise"] {
                        d.put(n, str_v("unread"));
                    }
                    d.put("header_name_form", str_v("none"));
                    d.put("header_declared", str_v("unread"));
                    d.put("carrier_declared", str_v("unread"));
                    absent = false;
                    untold = Some(ground);
                }
            }
        }
    }
    let common = word == "parameter_default" && mark == "depends_one_name" && d.int("callee_decorators") == Some(0);
    let guard = if common
        && annotation == "none"
        && d.text("callee_form") == Some("top_level_async_def")
        && d.text("callee_reach") == Some("same_module")
        && d.text("callee_uses") == Some("depends_only")
        && d.bool("callee_returns_annotated") == Some(false)
        && d.text("names_form") == Some("row_form")
        && matches!(d.text("callee_parameter_form"), Some("none") | Some("request_annotated"))
        && d.text("body_form") == Some("guard_row_list")
        // a guard whose form 2 test misses a value is of the form and credited for nothing (route.rs `guards_raise`)
        && matches!(
            d.text("raise_form"),
            Some("raises_guard_row_form") | Some("raises_test_misses_a_value") | Some("no_raise")
        )
    {
        "guard_row_form"
    } else if common
        && annotation == "one_name"
        && d.text("callee_form") == Some("top_level_def")
        && d.text("callee_reach") == Some("relative_import")
        && d.text("callee_parameter_form") == Some("request_annotated")
        && d.text("body_form") == Some("rung_row_list")
        && d.text("raise_form") == Some("raises_rung_row_form")
    {
        "rung_row_form"
    } else if common
        && annotation == "none"
        && matches!(d.text("callee_form"), Some("top_level_async_def") | Some("top_level_def"))
        && d.text("callee_reach") == Some("same_module")
        && d.text("callee_uses") == Some("depends_only")
        && d.bool("callee_returns_annotated") == Some(false)
        && d.text("names_form") == Some("row_form")
        && d.text("callee_parameter_form") == Some("proof_from_bearer_scheme")
        && d.text("body_form") == Some("decode_row_list")
        && d.text("raise_form") == Some("returns_after_decode")
    {
        "decode_row_form"
    } else {
        "outside_form"
    };
    d.put("guard_form", str_v(guard));
    // THE ABSENCE TEST's word: a decision made in this maker from this fact's own words (absence.rs)
    let shaped = word == "parameter_default"
        && mark == "depends_one_name"
        && annotation == "none"
        && d.int("callee_decorators") == Some(0)
        && matches!(d.text("callee_form"), Some("top_level_async_def") | Some("top_level_def"))
        && d.text("callee_reach") == Some("same_module")
        && d.text("callee_uses") == Some("depends_only")
        && d.bool("callee_generator") == Some(false)
        && matches!(d.text("carrier_form"), Some("header") | Some("cookie") | Some("query"))
        && matches!(d.text("carrier_default"), Some("required") | Some("none_literal") | Some("empty_text"))
        // both words of the first test are credited today, each apart: the guard that refuses the absent values
        // alone, and the guard that refuses every text but one written literal (absence.rs `first_test`)
        && d.text("test_body") == Some("one_raise")
        && d.text("test_raise") == Some("refusing");
    // a guard that would be credited but that its first test misses a value (true for None and not for the empty
    // text, or false for None: absence.rs `first_test`, `none_only` and `absent_false`) reads a word of its own
    let first = d.text("first_test");
    d.put(
        "absence_form",
        str_v(if shaped && matches!(first, Some("absent_true") | Some("all_but_one_literal")) {
            "credited"
        } else if shaped && matches!(first, Some("none_only") | Some("absent_false")) {
            "test_misses_a_value"
        } else {
            "outside_form"
        }),
    );
    let mut gaps = Vec::new();
    if matches!(d.get("callee"), Value::Null) {
        gaps.push(match count_untold {
            // not followed because a count is not told: the gap of a name not told, its ground the count
            Some(count) => {
                // the ground is the fact that is not told: the count of the name, or the site of the name
                let ground = match count {
                    Some(c) => Some((c.kind.as_str(), facts.id(c)?)),
                    None => None,
                };
                super::gap_on_field_met(facts.kinds, &d, "fastapi.name_not_told", "callee", "unread", ground)?
            }
            None => gap_on_field(facts.kinds, &d, "fastapi.callee_unread", "callee", "unread")?,
        });
    }
    if absent {
        gaps.push(gap_on_field(facts.kinds, &d, "fastapi.python_fact_absent", "body_form", "unsupported")?);
    }
    if let Some(ground) = untold {
        let place = ["path", "node", "line", "col", "end_line", "end_col"].into_iter().map(|n| (n, d.get(n).clone())).collect();
        gaps.push(super::gap(
            facts.kinds,
            GapOn {
                construct: "fastapi.name_not_told",
                place,
                withholds_kind: &d.kind,
                extent: "fact",
                withholds_path: d.get("path").clone(),
                withholds_fact: Some(super::draft_id(facts.kinds, &d)?),
                withholds_field: Some("body_form"),
                met_by: ground.map(|id| ("syn.binding_site", id)),
                reason: "unread",
            },
        )?);
    }
    if matches!(d.get("callee_generator"), Value::Null) && !matches!(d.get("callee"), Value::Null) {
        gaps.push(gap_on_field(facts.kinds, &d, "fastapi.python_fact_absent", "callee_generator", "unsupported")?);
    }
    if matches!(d.get("callee_returns_annotated"), Value::Null) && !matches!(d.get("callee"), Value::Null) {
        gaps.push(gap_on_field(
            facts.kinds,
            &d,
            "fastapi.python_fact_absent",
            "callee_returns_annotated",
            "unsupported",
        )?);
    }
    out.push(d);
    out.extend(gaps);
    Ok(())
}
