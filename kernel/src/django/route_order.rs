//! Effective literal URL dispatch, in Django's depth-first, first-match order.
//! An unread matcher can intercept later paths under the same prefix. An
//! already matched literal is unreachable at every subsequent occurrence.

use std::collections::{BTreeMap, BTreeSet};

use super::{Facts, include_edge, settings_binding, url_entry, urlconf_list, urls_read};
use crate::trunk::step::{Made, Status, Stop};

#[derive(Clone, Copy, PartialEq, Eq, PartialOrd, Ord)]
pub(super) enum Dispatch {
    Shadowed,
    Unread,
    Reached,
}

pub(super) fn literal(path: &str) -> bool {
    path.bytes().all(|c| c.is_ascii_alphanumeric() || b"/_-.".contains(&c))
        && !path.starts_with('/')
        && !path.split('/').any(|part| matches!(part, "." | ".."))
}

type Mounts<'a> = BTreeMap<(&'a str, usize), BTreeMap<String, Dispatch>>;

struct Walk<'a> {
    counts: BTreeMap<&'a str, usize>,
    entries: BTreeMap<(&'a str, usize), &'a Made>,
    includes: BTreeMap<(&'a str, usize), &'a str>,
    seen: BTreeSet<String>,
    unresolved: BTreeSet<String>,
    active: BTreeSet<&'a str>,
    budget: usize,
    result: Mounts<'a>,
}

impl<'a> Walk<'a> {
    fn record(&mut self, key: (&'a str, usize), prefix: &str, state: Dispatch) {
        self.result.entry(key).or_default().entry(prefix.to_owned())
            .and_modify(|old| *old = (*old).max(state)).or_insert(state);
    }

    fn visit(&mut self, f: &Facts<'a>, module: &'a str, prefix: &str) -> Result<bool, Stop> {
        let Some(&count) = self.counts.get(module) else {
            return Ok(false);
        };
        if self.active.len() >= 64 || !self.active.insert(module) {
            return Ok(false);
        }
        for index in 0..count {
            if self.budget == 0 {
                return Ok(false);
            }
            self.budget -= 1;
            let key = (module, index);
            let Some(&entry) = self.entries.get(&key) else {
                self.unresolved.insert(prefix.to_string());
                continue;
            };
            let route = f.s(entry, "route_value")?;
            if entry.status != Status::Known
                || f.s(entry, "constructor")? != Some("path")
                || !route.is_some_and(literal)
            {
                if f.s(entry, "target")? == Some("include") {
                    return Ok(false);
                }
                self.unresolved.insert(prefix.to_string());
                self.record(key, prefix, Dispatch::Unread);
                continue;
            }
            let full = format!("{prefix}{}", route.ok_or(Stop)?);
            match f.s(entry, "target")? {
                Some("view") => {
                    let state = if !self.seen.insert(full.clone()) {
                        Dispatch::Shadowed
                    } else if self.unresolved.iter().any(|p| full.starts_with(p.as_str())) {
                        Dispatch::Unread
                    } else {
                        Dispatch::Reached
                    };
                    self.record(key, prefix, state);
                }
                Some("include") => {
                    let Some(&child) = self.includes.get(&key) else { return Ok(false) };
                    if !self.visit(f, child, &full)? {
                        return Ok(false);
                    }
                }
                _ => return Ok(false),
            }
        }
        self.active.remove(module);
        Ok(true)
    }
}

/// Each entry can occur through several includes. A reached alias witnesses
/// reach. Every alias must be shadowed before the view can be skipped.
pub(super) fn effective<'a>(f: &Facts<'a>) -> Result<BTreeMap<(&'a str, usize), Dispatch>, Stop> {
    Ok(mounts(f)?.into_iter().filter_map(|(key, prefixes)| {
        prefixes.into_values().max().map(|state| (key, state))
    }).collect())
}

/// Keep the outcome of each include prefix when the claim is about an individual URL.
pub(super) fn mounts<'a>(f: &Facts<'a>) -> Result<Mounts<'a>, Stop> {
    let mut roots = Vec::new();
    for &binding in f.of(settings_binding::KIND) {
        if f.s(binding, "name")? == Some(urls_read::ROOT_URLCONF) {
            if binding.status != Status::Known || f.s(binding, "form")? != Some("str") {
                return Ok(BTreeMap::new());
            }
            roots.push(f.s(binding, "value_str")?);
        }
    }
    let [Some(root)] = roots.as_slice() else { return Ok(BTreeMap::new()) };
    let mut walk = Walk {
        counts: BTreeMap::new(), entries: BTreeMap::new(), includes: BTreeMap::new(),
        seen: BTreeSet::new(), unresolved: BTreeSet::new(), active: BTreeSet::new(),
        budget: 65_536, result: BTreeMap::new(),
    };
    for &list in f.of(urlconf_list::KIND) {
        let module = f.s(list, "module")?.ok_or(Stop)?;
        let count = usize::try_from(f.i(list, "entries")?.ok_or(Stop)?).map_err(|_| Stop)?;
        if list.status != Status::Known || walk.counts.insert(module, count).is_some() {
            return Ok(BTreeMap::new());
        }
    }
    for &entry in f.of(url_entry::KIND) {
        let module = f.s(entry, "module")?.ok_or(Stop)?;
        let index = usize::try_from(f.i(entry, "index")?.ok_or(Stop)?).map_err(|_| Stop)?;
        if walk.entries.insert((module, index), entry).is_some() {
            return Ok(BTreeMap::new());
        }
    }
    for &edge in f.of(include_edge::KIND) {
        let module = f.s(edge, "module")?.ok_or(Stop)?;
        let index = usize::try_from(f.i(edge, "index")?.ok_or(Stop)?).map_err(|_| Stop)?;
        let Some(child) = f.s(edge, "child_module")? else { continue };
        if edge.status != Status::Known || walk.includes.insert((module, index), child).is_some() {
            return Ok(BTreeMap::new());
        }
    }
    if !walk.visit(f, root, "")? {
        return Ok(BTreeMap::new());
    }
    Ok(walk.result)
}

/// A literal path contributes no captured arguments. Django passes the request positionally.
pub(super) fn takes_request_alone(facts: &Facts, definition: &str) -> Result<bool, Stop> {
    let mut takes_request = false;
    for &param in facts.of("syn.parameter") {
        if facts.s(param, "definition")? != Some(definition) {
            continue;
        }
        let kind = facts.s(param, "parameter_kind")?;
        if facts.i(param, "index")? == Some(0)
            && matches!(kind, Some("positional_only" | "positional_or_keyword" | "var_positional"))
        {
            takes_request = true;
        } else if !matches!(kind, Some("var_positional" | "var_keyword"))
            && facts.b(param, "has_default")? != Some(true)
        {
            return Ok(false);
        }
    }
    Ok(takes_request)
}

/// An exact stock endpoint shape and all the keyword values supplied by its
/// matcher. These shapes are used for universal guarded-entry coverage, which
/// checks every candidate in the closed listing, including shadowed entries.
pub(super) fn endpoint_keywords<'a>(constructor: &str, route: &'a str) -> Option<BTreeSet<&'a str>> {
    if route.len() > 4096 { return None; }
    let regex = match constructor {
        "path" => false,
        "re_path" => true,
        _ => return None,
    };
    let route = if regex { route.strip_prefix('^')?.strip_suffix('$')? } else { route };
    if route.starts_with('/') { return None; }
    let mut names = BTreeSet::new();
    for segment in route.split('/') {
        if literal(segment) && (!regex || !segment.contains('.')) { continue; }
        let name = if regex {
            let (name, expression) = segment.strip_prefix("(?P<")?.strip_suffix(')')?.split_once('>')?;
            if expression != "[0-9]+" {
                let mut remaining = expression;
                loop {
                    let (width, rest) = remaining.strip_prefix("[0-9]{")?.split_once('}')?;
                    if width.len() > 2 || !width.bytes().all(|b| b.is_ascii_digit())
                        || !width.parse::<u8>().ok().is_some_and(|n| n > 0)
                    {
                        return None;
                    }
                    if rest.is_empty() { break; }
                    remaining = rest.strip_prefix('-')?;
                }
            }
            name
        } else {
            segment.strip_prefix("<int:")?.strip_suffix('>')?
        };
        let mut chars = name.bytes();
        if !chars.next().is_some_and(|c| c == b'_' || c.is_ascii_alphabetic())
            || !chars.all(|c| c == b'_' || c.is_ascii_alphanumeric())
            || !names.insert(name)
        {
            return None;
        }
    }
    Some(names)
}

pub(super) fn accepts_endpoint_keywords(
    facts: &Facts, definition: &str, kwargs: &BTreeSet<&str>,
) -> Result<bool, Stop> {
    let mut takes_request = false;
    let mut named = BTreeSet::new();
    let mut takes_kwargs = false;
    for &param in facts.of("syn.parameter") {
        if facts.s(param, "definition")? != Some(definition) { continue; }
        if param.status != Status::Known { return Ok(false); }
        let kind = facts.s(param, "parameter_kind")?;
        let name = facts.s(param, "name")?.ok_or(Stop)?;
        match kind {
            Some("var_keyword") => takes_kwargs = true,
            Some("positional_only" | "positional_or_keyword" | "var_positional")
                if facts.i(param, "index")? == Some(0) => {
                    takes_request = true;
                    if kind == Some("positional_or_keyword") && kwargs.contains(name) {
                        return Ok(false);
                    }
                }
            Some("keyword_only" | "positional_or_keyword") if kwargs.contains(name) => { named.insert(name); }
            Some("var_positional") => {}
            _ if facts.b(param, "has_default")? == Some(true) => {}
            _ => return Ok(false),
        }
    }
    Ok(takes_request && (takes_kwargs || named == *kwargs))
}

#[cfg(test)]
mod endpoint_tests {
    use super::*;

    #[test]
    fn reads_only_anchored_bounded_named_arguments() {
        assert_eq!(endpoint_keywords("path", "items/<int:item>/"), Some(BTreeSet::from(["item"])));
        assert_eq!(
            endpoint_keywords("re_path", r"^period/(?P<number>[0-9]{6}-[0-9]{2})/$"),
            Some(BTreeSet::from(["number"]))
        );
        assert_eq!(endpoint_keywords("re_path", r"period/(?P<number>[0-9]+)/$"), None);
        assert_eq!(endpoint_keywords("re_path", r"^period/(?P<number>.*)/$"), None);
        assert_eq!(endpoint_keywords("path", "items/<int:item>/<int:item>/"), None);
    }
}
