//! F11, stdhttp.declared_app: one fact per entry of the declaration's `app_objects`, placed by its JSON pointer. For
//! an `app`, the declared class (the module-level class `name`, bound once, in the file whose module name is
//! `module`) and its dispatcher (the def `func` bound once in that class's own body). Its gaps, each with no place:
//! `declared_class_absent` (field class_definition, and then `declared_dispatcher_absent` too),
//! `declared_dispatcher_absent` (field dispatcher_definition), `declared_table_module_absent` on a router whose module
//! names no file of the read set (no field), and on an app's fact `command_method_set_on_instance` at each F8's node
//! (met by the F8) and `handler_class_not_read` where the read set holds no construction of construct call or
//! handler_class_store (each no field; its reason `unread` where a binding site the F10 inventory reads is not
//! known or where the read set holds a module named like the library, `missing_input` otherwise). Where a trunk gap withholds the bindings of a scope this fact reads (the declared
//! module's, the declared class's) and `handler_class_not_read` is written, the two field gaps are not written.
//! Where an app's dispatcher is found and its `var` is bound nowhere in it (no parameter of that name, no binding of
//! it in the dispatcher's own scope), `var` is written null under the gap `declared_var_unread` on the field `var`;
//! where the parameter or binding facts are withheld the name is found bound nowhere, so `var` is null there too.
//! Where the member is not read whole (no list, an entry no object, an entry's `module` or `name` absent or no text,
//! its `kind` absent or neither app nor router, its `func` or `var` neither text nor null, for a router too), no fact
//! of the kind and one gap at the input's extent that withholds the kind (`declaration_member_not_read`), and so none
//! of the gaps above; where the member is absent, the same under `declaration_member_not_given`.
//! Where a file of the declared module is not read whole for the kinds this reading lists, an app's
//! `class_definition`, `dispatcher_definition` and `var` are null, each under one gap of the construct for a file not
//! read whole at extent fact naming that file, and no gap of a class, dispatcher or variable absent is written.
//! The profile reads one application and one router: where the member holds more than one entry of the word app,
//! or more than one of the word router, it is not read, the same as above.
//! Stops: those of the folder (mod.rs).

use super::{Draft, Facts, GapOn, Member, Place, Want, finish, gap, not_known, str_v, text, text_or_null};
use crate::json::Value;
use crate::trunk::step::{Handed, Returned, Stop};

pub const KIND: &str = "stdhttp.declared_app";

/// The step.
/// The kinds the reading of the declared class, its dispatcher and its variable lists in the declared module's file.
const READ_KINDS: &[&str] = &["pysyn.module_name", "syn.binding", "syn.binding_count", "syn.definition", "syn.parameter", "syn.scope"];

pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let facts = Facts::new(given);
    let decl = super::declaration(p)?;
    let wants = [
        ("kind", Want::Word(&["app", "router"])),
        ("module", Want::Text),
        ("name", Want::Text),
        ("func", Want::TextOrNull),
        ("var", Want::TextOrNull),
    ];
    let entries = match super::list_member(&decl, "app_objects", &wants) {
        Member::Read(e) => e,
        Member::NotRead => {
            let g = super::gap_of_input_kind(given.kinds, super::MEMBER_NOT_READ, KIND, "unread")?;
            return finish(given.kinds, vec![g]);
        }
        Member::NotGiven => {
            let g = super::gap_of_input_kind(given.kinds, super::MEMBER_NOT_GIVEN, KIND, "missing_input")?;
            return finish(given.kinds, vec![g]);
        }
    };
    // one application and one router: more than one entry of either word is the member not read
    let count = |word: &str| entries.iter().filter(|(_, e)| text(e, "kind") == Some(word)).count();
    if count("app") > 1 || count("router") > 1 {
        let g = super::gap_of_input_kind(given.kinds, super::MEMBER_NOT_READ, KIND, "unread")?;
        return finish(given.kinds, vec![g]);
    }
    let mut out = Vec::new();
    for (i, e) in entries {
        let (Some(kind_word), Some(module), Some(name)) = (text(e, "kind"), text(e, "module"), text(e, "name")) else {
            return Err(Stop);
        };
        let pointer = format!("/app_objects/{i}");
        let mut fact = Draft::known(
            KIND,
            vec![
                ("pointer", str_v(&pointer)),
                ("kind_word", str_v(kind_word)),
                ("module", str_v(module)),
                ("name", str_v(name)),
                ("func", text_or_null(e, "func")),
                ("var", text_or_null(e, "var")),
                ("class_definition", Value::Null),
                ("dispatcher_definition", Value::Null),
            ],
        );
        let id = super::draft_id(facts.kinds, &fact)?;
        let mut gaps = Vec::new();
        let on = |construct: &'static str, at: Place, field: Option<&'static str>, met_by: Option<(&'static str, String)>, reason: &'static str| {
            gap(
                facts.kinds,
                GapOn {
                    construct,
                    at,
                    withholds_kind: KIND,
                    withholds_path: Value::Null,
                    withholds_fact: id.clone(),
                    withholds_field: field,
                    met_by,
                    reason,
                },
            )
        };
        let mut withheld: Option<&str> = None;
        let mut var_gap: Option<Draft> = None;
        if kind_word == "router" {
            if super::paths_of_module(&facts, module)?.is_empty() {
                gaps.push(on("stdhttp.declared_table_module_absent", Place::none(), None, None, "missing_input")?);
                withheld = Some("missing_input");
            }
        } else {
            // the field gaps of a class or dispatcher not found, held until the whole-fact gap is known (F11's
            // sentence: where a trunk gap withholds the bindings of a scope this fact reads and the whole-fact gap
            // `handler_class_not_read` is written, the two field gaps are not written)
            let mut absent: Vec<Draft> = Vec::new();
            let mut scopes: Vec<String> = module_scopes(&facts, module)?;
            // a file of the declared module not read whole for the kinds this reading uses: the class, the dispatcher
            // and the variable are not read there; each operand null under one gap of the construct for a file not
            // read whole, at extent fact, naming that file; no gap of a thing absent
            let mut unread_file: Option<String> = None;
            for path in super::paths_of_module(&facts, module)? {
                if super::not_read_whole(&facts, path, READ_KINDS)? {
                    unread_file = Some(path.to_string());
                    break;
                }
            }
            let found_class = match &unread_file {
                Some(_) => None,
                None => super::declared_class(&facts, module, name)?,
            };
            if let Some(f) = &unread_file {
                fact.set("var", Value::Null);
                for field in ["class_definition", "dispatcher_definition", "var"] {
                    gaps.push(gap(
                        facts.kinds,
                        GapOn {
                            construct: super::LISTING_NOT_READ,
                            at: Place::none(),
                            withholds_kind: KIND,
                            withholds_path: Value::Str(f.clone()),
                            withholds_fact: id.clone(),
                            withholds_field: Some(field),
                            met_by: None,
                            reason: "unread",
                        },
                    )?);
                }
            }
            match found_class {
                None if unread_file.is_some() => {}
                None => {
                    absent.push(on("stdhttp.declared_class_absent", Place::none(), Some("class_definition"), None, "missing_input")?);
                    absent.push(on(
                        "stdhttp.declared_dispatcher_absent",
                        Place::none(),
                        Some("dispatcher_definition"),
                        None,
                        "missing_input",
                    )?);
                }
                Some(cls) => {
                    fact.set("class_definition", Value::Str(facts.id(cls)?));
                    let scope = facts.s(cls, "opens")?;
                    let mut found = None;
                    if let (Some(scope), Some(func)) = (scope, text(e, "func")) {
                        if let [one] = super::defs_in(&facts, scope, func, &["function"])?.as_slice() {
                            if super::binding_count(&facts, scope, func)? == Some(1) {
                                found = Some(facts.id(one)?);
                            }
                        }
                    }
                    if let Some(scope) = scope {
                        scopes.push(scope.to_string());
                    }
                    if let (Some(d_id), Some(v)) = (&found, text(e, "var")) {
                        if let Some(d) = facts.by_id("syn.definition", d_id)? && !bound_in(&facts, d_id, facts.s(d, "opens")?, v)? {
                            fact.set("var", Value::Null);
                            var_gap = Some(on(
                                super::dispatch_branch::VAR_UNREAD,
                                Place::none(),
                                Some("var"),
                                None,
                                "missing_input",
                            )?);
                        }
                    }
                    // a private-form dispatcher name in the class's scope: bound under a rewritten name, so not
                    // resolved under that construct, never as a dispatcher the customer's code does not hold
                    let private = text(e, "func").is_some_and(super::private_form) && scope.is_some();
                    match found {
                        Some(d) => fact.set("dispatcher_definition", Value::Str(d)),
                        None if private => absent.push(on(
                            super::PRIVATE_IN_CLASS,
                            Place::none(),
                            Some("dispatcher_definition"),
                            None,
                            "unsupported",
                        )?),
                        None => absent.push(on(
                            "stdhttp.declared_dispatcher_absent",
                            Place::none(),
                            Some("dispatcher_definition"),
                            None,
                            "missing_input",
                        )?),
                    }
                }
            }
            for s in facts.of(super::command_attribute_store::KIND) {
                let met = (super::command_attribute_store::KIND, facts.id(s)?);
                gaps.push(on("stdhttp.command_method_set_on_instance", Place::of(&facts, s)?, None, Some(met), "unsupported")?);
                withheld = withheld.or(Some("unsupported"));
            }
            let mut read = false;
            for c in facts.of(super::server_construction::KIND) {
                // a construction not known may be of either construct: it counts as read
                if !matches!(facts.s(c, "construct")?, Some("server_subclass")) {
                    read = true;
                }
            }
            if !read {
                // the ground word (F10's sentence): `unread` where a binding site the inventory reads is not known, so
                // that a construction may stand in the source and is not read; `missing_input` where none stands
                // `unread` too where the read set holds a module named like the library: a construction through
                // that name is not read as one of the release (server_construction.rs)
                let rel = super::release(p)?;
                let named_like = !super::server_construction::named_like_release(&facts, &rel)?.is_empty();
                let ground = if named_like || super::inventory_site_not_known(&facts)? { "unread" } else { "missing_input" };
                gaps.push(on("stdhttp.handler_class_not_read", Place::none(), None, None, ground)?);
                withheld = withheld.or(Some(ground));
            }
            if read || !bindings_withheld(&facts, &scopes)? {
                gaps.extend(absent);
            }
        }
        if let Some(reason) = withheld {
            not_known(facts.kinds, &mut fact, reason)?;
        } else {
            gaps.extend(var_gap);
        }
        out.push(fact);
        out.extend(gaps);
    }
    finish(given.kinds, out)
}

/// Whether a name is bound in a dispatcher: a parameter of the definition or a syn.binding of the name in its scope.
fn bound_in(facts: &Facts, d_id: &str, scope: Option<&str>, name: &str) -> Result<bool, Stop> {
    for p in facts.of("syn.parameter") {
        if facts.s(p, "definition")? == Some(d_id) && facts.s(p, "name")? == Some(name) {
            return Ok(true);
        }
    }
    for b in facts.of("syn.binding") {
        if scope.is_some() && facts.s(b, "scope")? == scope && facts.s(b, "name")? == Some(name) {
            return Ok(true);
        }
    }
    Ok(false)
}

/// The module scopes of the files whose module name is the declared `module`.
fn module_scopes(facts: &Facts, module: &str) -> Result<Vec<String>, Stop> {
    let mut out = Vec::new();
    for path in super::paths_of_module(facts, module)? {
        for s in facts.of("syn.scope") {
            if facts.s(s, "path")? == Some(path) && facts.s(s, "scope_kind")? == Some("module") {
                out.push(facts.id(s)?);
            }
        }
    }
    Ok(out)
}

/// Whether a trunk gap of extent scope withholds the bindings (syn.binding or syn.binding_count) of one of the scopes.
fn bindings_withheld(facts: &Facts, scopes: &[String]) -> Result<bool, Stop> {
    let gk = super::gap_kind(facts.kinds)?;
    for g in facts.of(gk) {
        if facts.s(g, "extent")? == Some("scope")
            && facts.s(g, "withholds_scope")?.is_some_and(|x| scopes.iter().any(|s| s == x))
            && matches!(facts.s(g, "withholds_kind")?, Some("syn.binding") | Some("syn.binding_count"))
        {
            return Ok(true);
        }
    }
    Ok(false)
}
