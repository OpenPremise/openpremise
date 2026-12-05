//! F13, stdhttp.declared_guard: one fact per entry of the declaration's `guards`, placed by its JSON pointer: its
//! `form`, `definition`, `requires` and `key` as sent, whether a key is a text sent, and the syn.definition the dotted
//! `definition` names: its longest prefix that is a module name of the read set, then each further part a class or
//! def bound once in the scope before it. Its gaps, each with no place: `declared_definition_unresolved` (field
//! resolved_definition) and `declared_guard_key_absent` (field key). Where a trunk gap covers the way (a scope on
//! it whose bindings the trunk withholds), resolved_definition is null and no gap of this file is written. Stops:
//! those of the folder (mod.rs). Where the member is not read whole (no list, an entry no object, an entry's `form` or
//! `definition` absent or no text, its `requires` or `key` neither text nor null), no fact of the kind and one gap at
//! the input's extent that withholds the kind (`declaration_member_not_read`), and so none of the two gaps above;
//! where the member is absent, the same under `declaration_member_not_given`.

use super::{Draft, Facts, GapOn, Member, Place, Want, finish, gap, str_v, text, text_or_null};
use crate::json::Value;
use crate::trunk::step::{Handed, Returned, Stop};

pub const KIND: &str = "stdhttp.declared_guard";

/// The step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let facts = Facts::new(given);
    let decl = super::declaration(p)?;
    let wants = [("form", Want::Text), ("definition", Want::Text), ("requires", Want::TextOrNull), ("key", Want::TextOrNull)];
    let entries = match super::list_member(&decl, "guards", &wants) {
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
    let mut out = Vec::new();
    for (i, e) in entries {
        let (Some(form), Some(definition)) = (text(e, "form"), text(e, "definition")) else { return Err(Stop) };
        let key = text_or_null(e, "key");
        let key_given = matches!(key, Value::Str(_));
        let resolved = resolve(&facts, definition)?;
        let fact = Draft::known(
            KIND,
            vec![
                ("pointer", str_v(&format!("/guards/{i}"))),
                ("form", str_v(form)),
                ("definition", str_v(definition)),
                ("requires", text_or_null(e, "requires")),
                ("key", key),
                ("resolved_definition", resolved.clone().map_or(Value::Null, Value::Str)),
                ("key_given", Value::Bool(key_given)),
            ],
        );
        let id = super::draft_id(facts.kinds, &fact)?;
        let on = |construct: &'static str, field: &'static str, reason: &'static str| {
            gap(
                facts.kinds,
                GapOn {
                    construct,
                    at: Place::none(),
                    withholds_kind: KIND,
                    withholds_path: Value::Null,
                    withholds_fact: id.clone(),
                    withholds_field: Some(field),
                    met_by: None,
                    reason,
                },
            )
        };
        let mut gaps = Vec::new();
        // where a trunk gap covers the way, resolved_definition is null and the trunk's gap stands, with no gap of
        // this file (F13's sentence)
        // a private-form part looked up in a class scope: what the source names is bound under a rewritten name, so
        // the definition is not resolved under that construct, never as one the customer's code does not hold
        if resolved.is_none() && private_part(&facts, definition)? {
            gaps.push(on(super::PRIVATE_IN_CLASS, "resolved_definition", "unsupported")?);
        } else if resolved.is_none() && !covered(&facts, definition)? {
            gaps.push(on("stdhttp.declared_definition_unresolved", "resolved_definition", "missing_input")?);
        }
        if !key_given {
            gaps.push(on("stdhttp.declared_guard_key_absent", "key", "missing_input")?);
        }
        out.push(fact);
        out.extend(gaps);
    }
    finish(given.kinds, out)
}

/// The id of the syn.definition a dotted name names, where every part on the way is bound once.
fn resolve(facts: &Facts, dotted: &str) -> Result<Option<String>, Stop> {
    let parts: Vec<&str> = dotted.split('.').collect();
    for k in (1..parts.len()).rev() {
        let module = parts[..k].join(".");
        let paths = super::paths_of_module(facts, &module)?;
        let [path] = paths.as_slice() else { continue };
        let mut scope: Option<String> = None;
        for s in facts.of("syn.scope") {
            if facts.s(s, "path")? == Some(*path) && facts.s(s, "scope_kind")? == Some("module") {
                scope = Some(facts.id(s)?);
            }
        }
        let Some(mut scope) = scope else { return Ok(None) };
        let mut last = None;
        for part in &parts[k..] {
            let found = super::defs_in(facts, &scope, part, &["class", "function"])?;
            let [one] = found.as_slice() else { return Ok(None) };
            if super::binding_count(facts, &scope, part)? != Some(1) {
                return Ok(None);
            }
            last = Some(facts.id(one)?);
            match facts.s(one, "opens")? {
                Some(o) => scope = o.to_string(),
                None => return Ok(None),
            }
        }
        return Ok(last);
    }
    Ok(None)
}

/// Whether the way of a dotted name reaches a part of the private form looked up in a class scope: its longest prefix
/// that is a module name of the read set, then each further part a class or def bound once in the scope before it,
/// as `resolve` walks it, until a private-form part is asked in a class's scope.
fn private_part(facts: &Facts, dotted: &str) -> Result<bool, Stop> {
    let parts: Vec<&str> = dotted.split('.').collect();
    for k in (1..parts.len()).rev() {
        let module = parts[..k].join(".");
        let paths = super::paths_of_module(facts, &module)?;
        let [path] = paths.as_slice() else { continue };
        let mut scope: Option<String> = None;
        for s in facts.of("syn.scope") {
            if facts.s(s, "path")? == Some(*path) && facts.s(s, "scope_kind")? == Some("module") {
                scope = Some(facts.id(s)?);
            }
        }
        let Some(mut scope) = scope else { return Ok(false) };
        for part in &parts[k..] {
            if super::private_form(part) && super::scope_is_class(facts, &scope)? {
                return Ok(true);
            }
            let found = super::defs_in(facts, &scope, part, &["class", "function"])?;
            let [one] = found.as_slice() else { return Ok(false) };
            match facts.s(one, "opens")? {
                Some(o) => scope = o.to_string(),
                None => return Ok(false),
            }
        }
        return Ok(false);
    }
    Ok(false)
}

/// Whether a trunk gap covers the way of a dotted name that names no definition (F13's sentence): at the first part
/// that is not resolved, the scope it would be bound in has its bindings withheld by a gap of the trunk (extent scope,
/// withholding syn.binding or syn.binding_count of that scope), so that the part's bindings are not known.
fn covered(facts: &Facts, dotted: &str) -> Result<bool, Stop> {
    let parts: Vec<&str> = dotted.split('.').collect();
    let gk = super::gap_kind(facts.kinds)?;
    let withheld = |scope: &str| -> Result<bool, Stop> {
        for g in facts.of(gk) {
            if facts.s(g, "extent")? == Some("scope")
                && facts.s(g, "withholds_scope")? == Some(scope)
                && matches!(facts.s(g, "withholds_kind")?, Some("syn.binding") | Some("syn.binding_count"))
            {
                return Ok(true);
            }
        }
        Ok(false)
    };
    for k in (1..parts.len()).rev() {
        let module = parts[..k].join(".");
        let paths = super::paths_of_module(facts, &module)?;
        let [path] = paths.as_slice() else { continue };
        let mut scope: Option<String> = None;
        for s in facts.of("syn.scope") {
            if facts.s(s, "path")? == Some(*path) && facts.s(s, "scope_kind")? == Some("module") {
                scope = Some(facts.id(s)?);
            }
        }
        let Some(mut scope) = scope else { return Ok(false) };
        for part in &parts[k..] {
            let found = super::defs_in(facts, &scope, part, &["class", "function"])?;
            let count = super::binding_count_read(facts, &scope, part)?;
            // a count not known: the part's bindings are not known, so the way is covered
            if count == super::BindingCount::NotKnown {
                return Ok(true);
            }
            let [one] = found.as_slice() else { return withheld(&scope) };
            if count != super::BindingCount::Number(1) {
                return Ok(count == super::BindingCount::NoneMade && withheld(&scope)?);
            }
            match facts.s(one, "opens")? {
                Some(o) => scope = o.to_string(),
                None => return Ok(false),
            }
        }
        return Ok(false);
    }
    Ok(false)
}
