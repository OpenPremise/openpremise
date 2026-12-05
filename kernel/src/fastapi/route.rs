//! fastapi.route: one fact for each method of each registration (mod.rs, `registrations`): a decorator's call of a
//! registering attribute, or a call that is a statement of its own of an adding attribute. The place is the
//! registering call's; `index` the method's place in `methods=`, else 0. Its values are the operand table's: the
//! owner the receiver names, the path's form and text, the handler and what is written of it, and the summary words
//! (`parameter_form`, `guards_form`, `guards_raise`, read from the handler's syn.parameter facts and from the
//! fastapi.dependency facts the step before made; `pair_form`, `others_form` and `route_form`, read once every
//! registration is drafted; and the words of the tried values, `path_values`, `method_values`, `count_values`,
//! `guard_values` and, over them and the application's `name_values`, `tried_values`: tried.rs; and
//! `handler_return`, whether the handler's own body is one return of a value held to constants; and the absence
//! test's `absence_guards`, read from the handler's default dependencies' `absence_form`). A decided
//! `route_form` is written only where every condition of the table is told by
//! a fact; anything else, an unknown thing among them, is `outside_form`. Its gaps: `owner_unread`, `path_not_literal`,
//! `method_not_written`, `dependencies_not_listed`, `handler_unread` (or, in its place, `name_not_told` where the
//! count of the endpoint's name is not told), `parameters_unread` (field parameters, beside a
//! handler that is found and is no function), `public_list_not_of_type` and
//! `declaration_not_one_object` (field public_list: the declared public list is not read), `python_fact_absent` (field
//! handler_returns_annotated, where this tree's Python half does not tell a return annotation; field guards_form,
//! where a default dependency of the handler stands under that gap), and one
//! `registration_unread` for each file not accepted. `handler_scope` copies the `opens` of the handler's
//! syn.definition, null where no handler is found; no gap of its own. Stops: those of the folder (mod.rs).

use std::collections::BTreeMap;

use super::{Draft, FIVE, Facts, Registration, declared_public_route, finish, gap_on_field, int, str_v, tried};
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

pub const KIND: &str = "fastapi.route";
const EIGHT: [&str; 8] = ["get", "post", "put", "patch", "delete", "head", "options", "trace"];
const RESERVED: [&str; 4] = ["/openapi.json", "/docs", "/docs/oauth2-redirect", "/redoc"];

/// The operands of a dependency its form word is made from whose `unread` says A THING WAS NOT TOLD. (`raise_form`
/// reads `unread` of a body that is outside the lists, whose raises are then not read: that body is told, and it
/// is not of this list; `callee_form` and `callee_reach` read `unread` only where the callee is null.)
const READ_FOR_THE_FORM: [&str; 4] = ["callee_uses", "names_form", "callee_parameter_form", "body_form"];

/// What the post-pass needs of one registration beside its drafts.
struct Held<'a> {
    drafts: Vec<Draft>,
    reg_form: &'static str,
    attribute: &'a str,
    application: Option<&'a Made>,
    handler_path: Option<&'a str>,
    /// A default dependency of the handler stands under a gap of a fact the Python half does not write.
    guards_absent: bool,
    /// The id of the count's fact, where no handler is found because the count of the endpoint's name is not told.
    handler_count: Option<Option<(String, String)>>,
}

/// The step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let facts = Facts::new(given);
    let mut out = super::files_unread(&facts, KIND)?;
    // the declared public list: its word, or none under the gap that says why it is not read
    let public = declared_public_route::read(p);
    // the interpreter release the declaration states, one word for every route
    let release = release_word(p);
    let declared_operands = super::operands(facts.kinds, KIND).ok_or(Stop)?;
    let dispatch_enabled = declared_operands.contains(&"dispatch_guard");
    let entry_path = dispatch_enabled.then(|| super::dispatch::entry_path(p)).flatten();
    let entry_path = entry_path.filter(|_| !facts.any_untold());
    let legacy = entry_path.and_then(|path| super::dispatch::legacy_startup(p, &facts, path));
    let legacy_startup = legacy.is_some();
    let dispatch = entry_path.and_then(|path| super::dispatch::read(p, &facts, path)).or_else(|| legacy.flatten());
    let mut held = Vec::new();
    for reg in super::registrations(&facts)? {
        held.push(registration(&facts, &reg, public.word())?);
    }
    // the pair's count, once every registration is drafted
    let mut pairs: BTreeMap<(String, String, String), usize> = BTreeMap::new();
    for h in &held {
        for d in &h.drafts {
            if let Some(k) = pair_key(d) {
                *pairs.entry(k).or_default() += 1;
            }
        }
    }
    // every draft's owner, method and path text form, for the word on a route's other registrations
    let mut every: Vec<(Option<String>, Option<String>, bool)> = Vec::new();
    for h in &held {
        for d in &h.drafts {
            every.push((
                d.text("owner").map(str::to_string),
                d.text("method").map(str::to_string),
                d.text("path_text_form") == Some("row_form"),
            ));
        }
    }
    let mut at = 0;
    // every registration's draft with its form words, before the width word, which is one word an application
    let mut formed: Vec<(Draft, Option<&Made>, bool, Option<Option<(String, String)>>)> = Vec::new();
    for mut h in held {
        for mut d in std::mem::take(&mut h.drafts) {
            let pair = match pair_key(&d) {
                None => "unread",
                Some(k) if pairs.get(&k) == Some(&1) => "once",
                Some(_) => "twice_or_more",
            };
            d.put("pair_form", str_v(pair));
            // the other registrations of this route's owner whose method is its own or is not told: where one is
            // outside the rows' path form, a request this route's path names may be that registration's
            let others = match (&every[at].0, &every[at].1) {
                (Some(owner), Some(method)) => {
                    let outside = every.iter().enumerate().any(|(j, (o, m, row))| {
                        j != at && o.as_ref() == Some(owner) && m.as_ref().is_none_or(|m| m == method) && !row
                    });
                    if outside { "some_outside" } else { "all_row_form" }
                }
                _ => "unread",
            };
            at += 1;
            d.put("others_form", str_v(others));
            let form = if dispatch_enabled && !legacy_startup {
                "outside_form"
            } else {
                route_form(&facts, &h, &d, false)?
            };
            d.put("route_form", str_v(form));
            // where the vocabulary declares it: whether the route is outside the form only for a middleware
            if declared_operands.contains(&"middleware_alone") {
                d.put("middleware_alone", str_v(middleware_alone(&facts, &h, &d)?));
            }
            // the two words are written where the handed vocabulary declares them: a vocabulary laid before
            // they were (a pinned fixture's) is handed the route fact it was laid with, and its rules read neither
            if declared_operands.contains(&"middleware") {
                d.put("middleware", str_v(middleware(&facts, h.application)?));
            }
            if declared_operands.contains(&"release") {
                d.put("release", str_v(release));
            }
            // inside the tried values only where the owner is an application and each of the five is told
            let inside = match h.application {
                None => "unread",
                Some(app) => tried::whole(&[
                    facts.s(app, "name_values")?.ok_or(Stop)?,
                    d.text("path_values").ok_or(Stop)?,
                    d.text("method_values").ok_or(Stop)?,
                    d.text("count_values").ok_or(Stop)?,
                    d.text("guard_values").ok_or(Stop)?,
                ]),
            };
            d.put("tried_values", str_v(inside));
            formed.push((d, h.application, h.guards_absent, h.handler_count.clone()));
        }
    }
    {
        for (mut d, application, guards_absent, handler_count) in formed {
            // the module's closed form (mod.rs, `closed_word`), with the names its imports take as they stand:
            // null where the route's owner is no application
            let closed = match application {
                Some(app) => super::closed_word(&facts, app)?,
                None => None,
            };
            d.put("module_closed", closed.map_or(Value::Null, Value::Str));
            let mut gaps = Vec::new();
            if dispatch_enabled {
                let read = dispatch.as_ref().filter(|r| {
                    d.text("path") == Some(r.path.as_str()) && d.int("node") == Some(r.node)
                });
                d.put("dispatch_guard", str_v(read.map_or("unread", |r| r.word)));
                if let Some(r) = read && let Some((shape, lines)) = &r.condition {
                    if super::operands(facts.kinds, "fastapi.assumed_shape").is_none() {
                        return Err(Stop);
                    }
                    let on = super::draft_id(facts.kinds, &d)?;
                    for &line in lines {
                        gaps.push(Draft::known("fastapi.assumed_shape", vec![
                            ("shape", str_v(shape)), ("path", str_v(&r.path)), ("line", int(line)),
                            ("on_kind", str_v(KIND)), ("on", Value::Str(on.clone())),
                        ]));
                    }
                }
            }
            if let Some(construct) = public.construct() {
                gaps.push(gap_on_field(facts.kinds, &d, construct, "public_list", "unread")?);
            }
            for (field, construct, reason) in [
                ("owner", "fastapi.owner_unread", "unread"),
                ("module_closed", "fastapi.width_unread", "unread"),
                ("path_template", "fastapi.path_not_literal", "unsupported"),
                ("method", "fastapi.method_not_written", "unsupported"),
                ("dependencies", "fastapi.dependencies_not_listed", "unsupported"),
                ("handler", "fastapi.handler_unread", "unread"),
            ] {
                if matches!(d.get(field), Value::Null) {
                    gaps.push(match (&handler_count, field) {
                        // no handler because the count of the endpoint's name is not told: the gap of a name
                        // not told, its ground the count
                        (Some(count), "handler") => {
                            let ground = count.as_ref().map(|(kind, id)| (kind.as_str(), id.clone()));
                            super::gap_on_field_met(facts.kinds, &d, "fastapi.name_not_told", field, reason, ground)?
                        }
                        _ => gap_on_field(facts.kinds, &d, construct, field, reason)?,
                    });
                }
            }
            // the count of parameters is null beside a handler that is found (a handler that is no function): a gap
            // of its own names it; where the handler itself is null its own gap, above, says why
            if matches!(d.get("parameters"), Value::Null) && !matches!(d.get("handler"), Value::Null) {
                gaps.push(gap_on_field(facts.kinds, &d, "fastapi.parameters_unread", "parameters", "unread")?);
            }
            if matches!(d.get("handler_returns_annotated"), Value::Null) && !matches!(d.get("handler"), Value::Null) {
                gaps.push(gap_on_field(
                    facts.kinds,
                    &d,
                    "fastapi.python_fact_absent",
                    "handler_returns_annotated",
                    "unsupported",
                )?);
            }
            if guards_absent {
                gaps.push(gap_on_field(facts.kinds, &d, "fastapi.python_fact_absent", "guards_form", "unsupported")?);
            }
            out.push(d);
            out.extend(gaps);
        }
    }
    finish(given.kinds, out)
}

/// The owner, method and path of a draft, where none is null.
fn pair_key(d: &Draft) -> Option<(String, String, String)> {
    Some((d.text("owner")?.to_string(), d.text("method")?.to_string(), d.text("path_template")?.to_string()))
}

/// The path's text form: the rows' own.
fn path_text_form(text: Option<&str>) -> &'static str {
    let Some(t) = text else { return "unread" };
    if RESERVED.contains(&t) {
        return "reserved";
    }
    if t == "/" {
        return "row_form";
    }
    let Some(rest) = t.strip_prefix('/') else { return "other_form" };
    let segments: Vec<&str> = rest.split('/').collect();
    let plain = |s: &&str| !s.is_empty() && s.bytes().all(|b| b.is_ascii_alphanumeric() || b == b'-' || b == b'_');
    if (1..=6).contains(&segments.len()) && segments.iter().all(plain) { "row_form" } else { "other_form" }
}

/// Whether a definition has a return annotation: by the definition's own operand where this tree's kind declares
/// it; else yes where a node stands under the definition at role `returns`, and not told otherwise (a literal there
/// leaves no fact).
pub(super) fn returns_annotated(facts: &Facts, d: &Made) -> Result<Option<bool>, Stop> {
    if facts.declares("syn.definition", "returns_annotated") {
        return facts.b(d, "returns_annotated");
    }
    let (path, node) = facts.place(d)?;
    Ok(if super::under(facts, path, node, "returns")?.is_empty() { None } else { Some(true) })
}

/// The methods a registration names: the attribute's own, or each str literal item of `methods=`; one null where
/// they are not written.
fn methods(facts: &Facts, attribute: &str, args: &[&Made]) -> Result<Vec<Value>, Stop> {
    if EIGHT.contains(&attribute) {
        return Ok(vec![str_v(&attribute.to_uppercase())]);
    }
    if attribute.contains("websocket") {
        return Ok(vec![str_v("WEBSOCKET")]);
    }
    let mut arg = None;
    for a in args {
        if facts.s(a, "keyword")? == Some("methods") {
            arg = Some(*a);
        }
    }
    let unread = Ok(vec![Value::Null]);
    let Some(a) = arg else { return unread };
    let Some(list) = super::literal_of(facts, a)? else { return unread };
    if facts.s(list, "literal_type")? != Some("list")
        || facts.b(list, "all_items_literal")? != Some(true)
        || facts.b(list, "has_spread")? != Some(false)
    {
        return unread;
    }
    let id = facts.id(list)?;
    let mut items: Vec<(i64, String)> = Vec::new();
    for l in facts.of("syn.literal") {
        if facts.s(l, "parent")? == Some(id.as_str()) {
            let (Some("str"), Some(i), Some(t)) = (facts.s(l, "literal_type")?, facts.i(l, "index")?, facts.s(l, "value_str")?) else {
                return unread;
            };
            items.push((i, t.to_uppercase()));
        }
    }
    items.sort();
    if items.is_empty() || facts.i(list, "items")? != Some(items.len() as i64) {
        return unread;
    }
    Ok(items.into_iter().map(|(_, t)| Value::Str(t)).collect())
}

/// One registration's drafts, one a method, with everything but `pair_form` and `route_form`.
fn registration<'a>(
    facts: &Facts<'a>,
    reg: &Registration<'a>,
    public_list: Option<&'static str>,
) -> Result<Held<'a>, Stop> {
    let call = reg.call;
    // the arguments read whole (mod.rs `arguments_whole`): where they are not, no argument is read: the path reads
    // `other` (null), the list `other` (null), and a call's endpoint is no handler (mod.rs `handler_told`)
    let whole = super::arguments_whole(facts, call)?;
    let args = whole.clone().unwrap_or_default();
    let mut d = Draft::known(KIND, super::place_of(facts, call)?);
    d.put("registration_form", str_v(reg.form));
    d.put("attribute", str_v(reg.attribute));
    let owner = super::owner_of(facts, super::callee(facts, call)?)?;
    super::put_owner(facts, &mut d, owner)?;
    let (form, text) = if whole.is_some() {
        super::text_form(facts, super::argument(&args, facts, 0, "path")?)?
    } else {
        ("other", Value::Null)
    };
    let text = if form == "str_literal" { text } else { Value::Null };
    d.put("path_form", str_v(form));
    let text_form = path_text_form(text.as_str());
    d.put("path_text_form", str_v(text_form));
    d.put("path_values", str_v(match text.as_str() {
        Some(t) if text_form == "row_form" => tried::path(t),
        _ => "unread",
    }));
    d.put("path_template", text);
    let only = reg.form == "decorator"
        && facts.i(call, "positional")? == Some(1)
        && facts.i(call, "keywords")? == Some(0)
        && facts.b(call, "has_star")? == Some(false)
        && facts.b(call, "has_double_star")? == Some(false);
    d.put("arguments_form", str_v(if only { "path_only" } else { "other" }));
    let (form, count, _) = if whole.is_some() { super::dependencies_form(facts, &args)? } else { ("other", Value::Null, None) };
    d.put("dependencies_form", str_v(form));
    d.put("dependencies", count);
    let (handler, handler_count) = super::handler_told(facts, reg)?;
    let handler_count = match handler_count {
        // the ground is the fact that is not told: the count of the endpoint's name, or its site
        Some(Some(c)) => Some(Some((c.kind.clone(), facts.id(c)?))),
        Some(None) => Some(None),
        None => None,
    };
    let mut handler_path = None;
    let mut guards_absent = false;
    // a default of the handler's parameters is a call whose callee is not told (whether it is the marker is not
    // read), or the handler is no function and its parameters are not read at all
    let mut untold_default = false;
    match handler {
        None => {
            d.put("handler_form", str_v("unread"));
            for n in ["handler", "handler_decorators", "handler_returns_annotated", "handler_generator", "handler_scope", "parameters"] {
                d.put(n, Value::Null);
            }
            d.put("handler_return", str_v("unread"));
            for n in ["parameter_form", "guards_form", "guards_raise", "absence_guards", "declared"] {
                d.put(n, str_v("unread"));
            }
            d.put("guard_values", str_v(tried::guards(&[], false)));
        }
        Some(h) => {
            let (path, _) = facts.place(h)?;
            handler_path = Some(path);
            let function = facts.s(h, "definition_kind")? == Some("function");
            // top level: a statement of the module's own body, not a def under an if, a try or a with
            let top = function
                && super::module_scope(facts, path)?.as_deref() == facts.s(h, "written_in")?
                && super::module_statement(facts, h)?;
            d.put(
                "handler_form",
                str_v(match (top, facts.b(h, "is_async")?) {
                    (true, Some(true)) => "top_level_async_def",
                    (true, _) => "top_level_def",
                    _ => "other_def",
                }),
            );
            d.put("handler", Value::Str(facts.id(h)?));
            d.put("handler_decorators", facts.v(h, "decorators")?.clone());
            // the scope the handler's definition opens, as the Python half writes it (its `opens`), copied: the
            // five lookups of the kind read whether a call stands in that scope and whether a definition, a
            // comprehension, a generator expression or a type alias is opened in it
            d.put("handler_scope", facts.v(h, "opens")?.clone());
            if function {
                d.put("handler_returns_annotated", returns_annotated(facts, h)?.map_or(Value::Null, Value::Bool));
                d.put("handler_generator", facts.v(h, "is_generator")?.clone());
            } else {
                d.put("handler_returns_annotated", Value::Bool(false));
                d.put("handler_generator", Value::Bool(false));
            }
            d.put("handler_return", str_v(if function { handler_return(facts, h, path)? } else { "other" }));
            let params = if function { super::parameters(facts, h)? } else { Vec::new() };
            // a handler that is no function (a class under a registering decorator): its parameters are not read
            d.put("parameters", if function { int(params.len() as i64) } else { Value::Null });
            untold_default = untold_default || !function;
            for p in &params {
                if facts.s(p, "default_form")? == Some("call")
                    && let Some(id) = facts.s(p, "default")?
                    && let Some(call) = super::body::with_node_id(facts, "syn.call", path, id)?
                    && let Some(r) = super::callee(facts, call)?
                    && matches!(super::told(facts, r)?, super::Told::NotTold(_))
                {
                    untold_default = true;
                }
            }
            let id = facts.id(h)?;
            let mut defaults = Vec::new();
            for dep in facts.known("fastapi.dependency") {
                if facts.s(dep, "holder")? == Some(id.as_str()) && facts.s(dep, "site_form")? == Some("parameter_default") {
                    defaults.push(dep);
                }
            }
            let mut every = !params.is_empty() && defaults.len() == params.len();
            for p in &params {
                every = every
                    && facts.s(p, "parameter_kind")? == Some("positional_or_keyword")
                    && facts.b(p, "has_default")? == Some(true);
            }
            let mut notes: Vec<&str> = Vec::new();
            let mut guards: Vec<&str> = Vec::new();
            let mut raises: Vec<&str> = Vec::new();
            let mut values: Vec<&str> = Vec::new();
            let mut absences: Vec<&str> = Vec::new();
            let mut absence_unread = false;
            let mut declared: Vec<&'static str> = Vec::new();
            for dep in &defaults {
                // THE DECLARED CARRIER of a guard of the forms: a guard-form guard's header reads, an absence
                // test's carrier, the first rung's guard unread; a dependency of none of them names no carrier
                // this word reads
                let at = if facts.s(dep, "guard_form")? == Some("guard_row_form") {
                    facts.s(dep, "header_declared")?
                } else if facts.s(dep, "absence_form")? == Some("credited") {
                    facts.s(dep, "carrier_declared")?
                } else if facts.s(dep, "guard_form")? == Some("rung_row_form") {
                    // the first rung's guard reads a header whose name is an environment value: no declared
                    // credential is shown to name it, so its place reads unread
                    Some("unread")
                } else {
                    None
                };
                match at {
                    Some("declared") => declared.push("declared"),
                    Some("undeclared") => declared.push("undeclared"),
                    Some("unread") => declared.push("unread"),
                    _ => {}
                }
                absences.push(facts.s(dep, "absence_form")?.ok_or(Stop)?);
                // a word not read, the raise's among them, makes the route's absence word not read
                for n in ["carrier_form", "carrier_default", "first_test", "test_body", "test_raise"] {
                    absence_unread = absence_unread || facts.s(dep, n)? == Some("unread");
                }
                absence_unread = absence_unread || matches!(facts.v(dep, "callee_generator")?, Value::Null);
                values.push(facts.s(dep, "error_values")?.ok_or(Stop)?);
                values.push(facts.s(dep, "header_values")?.ok_or(Stop)?);
                guards_absent = guards_absent || super::fact_absent(facts, &facts.id(dep)?)?;
                every = every && facts.s(dep, "marker_form")? == Some("depends_one_name");
                notes.push(facts.s(dep, "annotation_form")?.ok_or(Stop)?);
                guards.push(facts.s(dep, "guard_form")?.ok_or(Stop)?);
                raises.push(facts.s(dep, "raise_form")?.ok_or(Stop)?);
            }
            d.put("guard_values", str_v(tried::guards(&values, true)));
            d.put("declared", str_v(super::declared_carrier::fold(&declared)));
            let all = |v: &[&str], w: &str| !v.is_empty() && v.iter().all(|x| *x == w);
            d.put(
                "parameter_form",
                str_v(if params.is_empty() {
                    "none"
                } else if every && all(&notes, "none") {
                    "plain_default_depends"
                } else if every && all(&notes, "one_name") {
                    "annotated_default_depends"
                } else {
                    "other"
                }),
            );
            // THE ABSENCE TEST's word of the route: every default dependency of the handler credited
            d.put(
                "absence_guards",
                str_v(if absences.is_empty() {
                    "none"
                } else if all(&absences, "credited") {
                    "every_credited"
                } else if absence_unread {
                    "unread"
                } else if absences.iter().all(|a| matches!(*a, "credited" | "test_misses_a_value")) {
                    // every guard credited by the absence test but one or more whose test alone misses a value
                    "misses_a_value"
                } else {
                    "other"
                }),
            );
            d.put(
                "guards_form",
                str_v(if guards.is_empty() {
                    "none"
                } else if all(&guards, "guard_row_form") {
                    "guard_row_form"
                } else if all(&guards, "rung_row_form") {
                    "rung_row_form"
                } else if all(&guards, "decode_row_form") {
                    "decode_row_form"
                } else {
                    "outside_form"
                }),
            );
            d.put(
                "guards_raise",
                str_v(if all(&raises, "returns_after_decode") {
                    "verified_return"
                } else if raises.iter().any(|r| {
                    matches!(*r, "raises_outside_form" | "raises_setting_only" | "returns_after_decode" | "unread")
                }) {
                    "unread"
                } else if raises.iter().any(|r| *r == "raises_test_misses_a_value") {
                    // a guard of list G whose form 2 test misses a value (body.rs `Form::GMiss`)
                    "misses_a_value"
                } else if raises.iter().any(|r| r.starts_with("raises_")) {
                    "one_or_more"
                } else {
                    "none"
                }),
            );
        }
    }
    if untold_default {
        for n in ["parameter_form", "guards_form", "guards_raise", "absence_guards", "declared"] {
            d.put(n, str_v("unread"));
        }
        d.put("guard_values", str_v(tried::guards(&[], false)));
    }
    d.put("method_values", str_v(tried::method(reg.attribute, d.text("parameter_form").ok_or(Stop)?)));
    d.put("count_values", str_v(tried::count(d.int("parameters"))));
    d.put("public_list", public_list.map_or(Value::Null, str_v));
    let mut drafts = Vec::new();
    for (i, m) in methods(facts, reg.attribute, &args)?.into_iter().enumerate() {
        let mut one = Draft::known(KIND, d.values.clone());
        one.put("index", int(i as i64));
        one.put("method", m);
        drafts.push(one);
    }
    Ok(Held {
        drafts,
        reg_form: reg.form,
        attribute: reg.attribute,
        application: match owner {
            super::Owner::Is("fastapi.application", f) => Some(f),
            _ => None,
        },
        handler_path,
        guards_absent,
        handler_count,
    })
}

/// `middleware`: `none` where the route's application's surface is registrations_only and its arguments none (no
/// use of its name adds a middleware, and no `middleware` argument is written); `added` where a known call written
/// `NAME.add_middleware`, or a decorator written `NAME.middleware`, has that application as its receiver's owner;
/// `unread` else, and where the route's owner is no application. A middleware is not read: what it does to a
/// request is not this word's.
fn middleware(facts: &Facts, app: Option<&Made>) -> Result<&'static str, Stop> {
    let Some(app) = app else { return Ok("unread") };
    if facts.s(app, "surface_form")? == Some("registrations_only") && facts.s(app, "arguments_form")? == Some("none") {
        return Ok("none");
    }
    let id = facts.id(app)?;
    let ours = |o: super::Owner| -> Result<bool, Stop> {
        Ok(match o {
            super::Owner::Is("fastapi.application", f) => facts.id(f)? == id,
            _ => false,
        })
    };
    for c in super::method_calls(facts, &["add_middleware"])? {
        if ours(super::owner_of(facts, super::callee(facts, c)?)?)? {
            return Ok("added");
        }
    }
    for dec in facts.known("syn.decorator") {
        if facts.b(dec, "is_call")? != Some(true) || facts.i(dec, "parts")? != Some(2) || facts.s(dec, "last")? != Some("middleware") {
            continue;
        }
        let (path, node) = facts.place(dec)?;
        let Some(c) = facts.at("syn.call", path, node)? else { continue };
        if ours(super::owner_of(facts, super::callee(facts, c)?)?)? {
            return Ok("added");
        }
    }
    Ok("unread")
}

/// `release`: `stated` where the declaration's top-level member `interpreter_release` is a text of exactly three
/// parts, each one or more ASCII digits, joined by full stops (pysyn/declared_release.rs reads the same form);
/// `not_stated` where the declaration is one object and holds no such member; `unread` else.
fn release_word(p: &crate::trunk::step::PyInput) -> &'static str {
    let Some(decl) = super::declaration(p) else { return "unread" };
    match crate::json::get(&decl, "interpreter_release") {
        None => "not_stated",
        Some(Value::Str(t)) => {
            let parts: Vec<&str> = t.split('.').collect();
            if parts.len() == 3 && parts.iter().all(|x| !x.is_empty() && x.bytes().all(|b| b.is_ascii_digit())) {
                "stated"
            } else {
                "unread"
            }
        }
        Some(_) => "unread",
    }
}

/// `middleware_alone`: `guard_row_form` where the route's form is outside the rows' ONLY because its application
/// adds a middleware, and with the middleware set aside the form is the guard-form row's: the application adds one
/// (an add_middleware call or a middleware decorator of `middleware`, above, or a `middleware=` argument of its
/// construction), its surface read with every receiver of those calls and decorators taken as a registration's
/// reads registrations_only (application.rs, `surface_beside_middleware`), its construction's arguments are none
/// but `middleware=` keywords, and every other test of the route's form holds. `unread` where the route's owner is
/// no application, or where the surface so read or the construction's arguments are not told; `no` else (the
/// route's form decided, no middleware added, or the route outside the form for another cause too). What the
/// middleware does is not read: the word says only why the form is outside.
fn middleware_alone(facts: &Facts, h: &Held, d: &Draft) -> Result<&'static str, Stop> {
    let Some(app) = h.application else { return Ok("unread") };
    if d.text("route_form") != Some("outside_form") {
        return Ok("no");
    }
    let Some((none_beside, keyword)) = super::application::arguments_beside_middleware(facts, app)? else {
        return Ok("unread");
    };
    if !keyword && middleware(facts, Some(app))? != "added" {
        return Ok("no");
    }
    match super::application::surface_beside_middleware(facts, app)? {
        "registrations_only" => {}
        "other" => return Ok("no"),
        _ => return Ok("unread"),
    }
    if !none_beside {
        return Ok("no");
    }
    Ok(if route_form(facts, h, d, true)? == "guard_row_form" { "guard_row_form" } else { "no" })
}

/// The route's form word, once its pair is counted. With `beside` the two tests a middleware turns, the
/// application's arguments none and its surface registrations_only, are not asked (`middleware_alone` asks them
/// with the middleware set aside).
fn route_form(facts: &Facts, h: &Held, d: &Draft, beside: bool) -> Result<&'static str, Stop> {
    let Some(app) = h.application else { return Ok("outside_form") };
    let common = h.reg_form == "decorator"
        && FIVE.contains(&h.attribute)
        && (beside || facts.s(app, "arguments_form")? == Some("none"))
        && facts.s(app, "bound_form")? == Some("module_name")
        && facts.i(app, "binding_count")? == Some(1)
        && (beside || facts.s(app, "surface_form")? == Some("registrations_only"))
        && d.text("path_form") == Some("str_literal")
        && d.text("path_text_form") == Some("row_form")
        && d.text("pair_form") == Some("once")
        && d.text("arguments_form") == Some("path_only")
        && h.handler_path.is_some()
        && h.handler_path == facts.s(app, "path")?
        && d.int("handler_decorators") == Some(1)
        && d.bool("handler_returns_annotated") == Some(false)
        && d.bool("handler_generator") == Some(false);
    if !common {
        return Ok("outside_form");
    }
    Ok(match (d.text("handler_form"), facts.s(app, "module_form")?) {
        // the guard form also asks the construction written as the rows' statements give it, and that no
        // function of the application's module shares a name
        (Some("top_level_async_def"), Some("module"))
            if facts.s(app, "names_form")? == Some("row_form") && facts.s(app, "function_names")? == Some("once") =>
        {
            "guard_row_form"
        }
        (Some("top_level_def"), Some("package_init")) => "rung_row_form",
        _ => "outside_form",
    })
}

/// `handler_return`: whether the handler's own body is one `return` whose value is held to constants at every
/// depth. `constants` only where every fact the test asks is told: the definition is a function whose own body is
/// one statement, a `return` whose value is a literal or a container literal, and that value is held to constants
/// (`returned_constants`). Read as a WHOLE LIST, by the module's own test (mod.rs, `kind_whole`): `unread` where
/// the lists of syn.statement or syn.exit of the handler's file are not whole or not told, where a gap of any
/// extent withholds either kind at that file, or where a fact of those kinds is not known. `other`: anything else
/// (a second statement, a raise, a return of a name, of a call or of no value). Whether the handler's own scope
/// holds a call or opens a scope is not this word's: the five lookups on `handler_scope` read it. The word copies
/// what the input holds; it says nothing of what a guard is.
fn handler_return(facts: &Facts, h: &Made, path: &str) -> Result<&'static str, Stop> {
    for kind in ["syn.statement", "syn.exit"] {
        // the module's own whole-list test (mod.rs, `kind_whole`): a gap of any extent that withholds the kind at
        // the file refuses the list, one of extent `fact` among them, which `listed` alone passes over
        if !super::kind_whole(facts, kind, path)? {
            return Ok("unread");
        }
        if facts.of(kind).iter().any(|f| !matches!(f.status, Status::Known)) {
            return Ok("unread");
        }
    }
    let id = facts.id(h)?;
    let mut own = Vec::new();
    for st in facts.known("syn.statement") {
        if facts.s(st, "owner_definition")? == Some(id.as_str())
            && matches!(facts.v(st, "owner_statement")?, Value::Null)
            && facts.s(st, "body_field")? == Some("body")
        {
            own.push(st);
        }
    }
    if own.len() != 1 || facts.s(own[0], "statement_class")? != Some("Return") {
        return Ok("other");
    }
    let sid = facts.id(own[0])?;
    let mut exits = Vec::new();
    for e in facts.known("syn.exit") {
        if facts.s(e, "statement")? == Some(sid.as_str()) {
            exits.push(e);
        }
    }
    if exits.len() != 1
        || facts.s(exits[0], "exit_kind")? != Some("return")
        || !matches!(facts.s(exits[0], "value_form")?, Some("literal" | "container_literal"))
    {
        return Ok("other");
    }
    let span = |f: &Made| -> Result<Option<(i64, i64, i64, i64)>, Stop> {
        Ok(match (facts.i(f, "line")?, facts.i(f, "col")?, facts.i(f, "end_line")?, facts.i(f, "end_col")?) {
            (Some(a), Some(b), Some(c), Some(d)) => Some((a, b, c, d)),
            _ => None,
        })
    };
    // THE RETURNED VALUE, AT EVERY DEPTH: a constant, or a display whose every element, key and value is one
    let Some(statement_span) = span(own[0])? else { return Ok("unread") };
    Ok(match returned_constants(facts, path, statement_span)? {
        "return_literal" => "constants",
        w => w,
    })
}

/// The literal types of a constant (`syn.literal`'s words that are no display).
const CONSTANTS: [&str; 8] = ["str", "bytes", "int", "float", "complex", "bool", "none", "ellipsis"];
/// The literal types of a display.
const DISPLAYS: [&str; 4] = ["list", "tuple", "set", "dict"];

/// Whether the value a `return` statement returns is held to constants, read from the Python half's syn.literal
/// facts of the file, the list whole and every fact known (`unread` else). The value is the one syn.literal within
/// the statement's lines that is no item of a display (none: `unread`; two or more: `other`, the value is no one
/// literal). A constant (`CONSTANTS`: the half writes one for a Constant node, and for a number under a sign or a
/// number added to an imaginary one) is `return_literal`. A display (`DISPLAYS`) is `return_literal` only where it
/// holds no starred item and no `**` (`has_spread` false), every element (of a dict, every value) is a constant or
/// a display (`all_items_literal` true), its items are told one by one (as many syn.literal facts name it as their
/// `parent` with an index as its `items` says; of a dict, besides, one with no index for each key), every key of a
/// dict is a constant or a display (`key_form` literal or container_literal), and each display among its items and
/// keys is so in turn. `other` where a fact tells something else (a starred item, an item that is a name, a call,
/// a formatted text, a comprehension, a key that is no constant); `unread` where a fact the test needs is null or
/// not written.
fn returned_constants(facts: &Facts, path: &str, within: (i64, i64, i64, i64)) -> Result<&'static str, Stop> {
    // the list whole by the module's own test (mod.rs, `kind_whole`), as the handler's statements and exits are
    if !super::kind_whole(facts, "syn.literal", path)?
        || facts.of("syn.literal").iter().any(|f| !matches!(f.status, Status::Known))
    {
        return Ok("unread");
    }
    let mut file = Vec::new();
    for l in facts.of("syn.literal") {
        if facts.s(l, "path")? == Some(path) {
            file.push(l);
        }
    }
    let (l0, c0, l1, c1) = within;
    let mut roots = Vec::new();
    for l in &file {
        let (Some(a), Some(b), Some(e), Some(f)) = (facts.i(l, "line")?, facts.i(l, "col")?, facts.i(l, "end_line")?, facts.i(l, "end_col")?)
        else {
            return Ok("unread");
        };
        if (a, b) >= (l0, c0) && (e, f) <= (l1, c1) && matches!(facts.v(l, "parent")?, Value::Null) {
            roots.push(*l);
        }
    }
    let root = match roots.as_slice() {
        [] => return Ok("unread"),
        [one] => *one,
        _ => return Ok("other"),
    };
    let mut todo = vec![root];
    let mut seen = 0usize;
    while let Some(l) = todo.pop() {
        seen += 1;
        if seen > file.len() {
            return Ok("unread");
        }
        let Some(ty) = facts.s(l, "literal_type")? else { return Ok("unread") };
        if CONSTANTS.contains(&ty) {
            continue;
        }
        if !DISPLAYS.contains(&ty) {
            return Ok("unread");
        }
        match facts.b(l, "has_spread")? {
            Some(false) => {}
            Some(true) => return Ok("other"),
            None => return Ok("unread"),
        }
        match facts.b(l, "all_items_literal")? {
            Some(true) => {}
            Some(false) => return Ok("other"),
            None => return Ok("unread"),
        }
        let Some(items) = facts.i(l, "items")? else { return Ok("unread") };
        let id = facts.id(l)?;
        let (mut elements, mut keys) = (0i64, 0i64);
        for c in &file {
            if facts.s(c, "parent")? != Some(id.as_str()) {
                continue;
            }
            if facts.i(c, "index")?.is_some() {
                elements += 1;
                if ty == "dict" {
                    match facts.s(c, "key_form")? {
                        Some("literal" | "container_literal") => {}
                        Some(_) => return Ok("other"),
                        None => return Ok("unread"),
                    }
                }
            } else {
                keys += 1;
            }
            todo.push(*c);
        }
        let want_keys = if ty == "dict" { items } else { 0 };
        if elements != items || keys != want_keys {
            return Ok("unread");
        }
    }
    Ok("return_literal")
}
