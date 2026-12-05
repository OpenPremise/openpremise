//! A read-only projection for the framework route census. The original inventory,
//! front-end facts, import search and their gap records always use the complete input.
//! A directory name proposes a partition; the declaration, canonical import edges
//! and bounded module-loading proof decide whether that partition is independent.

use std::collections::{BTreeMap, BTreeSet};

use super::import_roots::{self, Stated};
use crate::eval::kinds::Sort;
use crate::json::{self, Value};
use crate::trunk::step::{self, Entries, Handed, Input, Made, Status};

mod forms;

const GROUPS: [&str; 3] = ["tests", "examples", "docs"];

fn group(path: &str) -> Option<&'static str> {
    path.rsplit_once('/')?
        .0
        .split('/')
        .find_map(|part| GROUPS.iter().copied().find(|g| *g == part))
}

fn mentions(text: &str, used: &mut BTreeSet<&'static str>) {
    for part in text.split(|c: char| !c.is_alphanumeric() && c != '_') {
        if let Some(g) = GROUPS.iter().copied().find(|g| *g == part) {
            used.insert(g);
        }
    }
}

fn declared_names(value: &Value, used: &mut BTreeSet<&'static str>) {
    match value {
        Value::Str(s) => mentions(s, used),
        Value::Arr(items) => items.iter().for_each(|v| declared_names(v, used)),
        Value::Obj(items) => items.iter().for_each(|(_, v)| declared_names(v, used)),
        _ => {}
    }
}

#[derive(Default)]
pub(crate) struct RuntimeScope {
    detached: BTreeSet<&'static str>,
    detached_sources: BTreeSet<String>,
    detached_targets: BTreeSet<String>,
    package_gaps_detached: bool,
    fields: BTreeMap<String, BTreeMap<String, usize>>,
}

impl RuntimeScope {
    pub(crate) fn from_handed(given: &Handed) -> Self {
        Self::project(given).unwrap_or_default()
    }

    fn value<'a>(&self, row: &'a Made, field: &str) -> Option<&'a Value> {
        row.values.get(*self.fields.get(&row.kind)?.get(field)?)
    }

    fn project(given: &Handed) -> Option<Self> {
        let Input::Py(p) = given.input else {
            return None;
        };
        let mut groups = BTreeSet::new();
        let mut sources = BTreeSet::new();
        for file in &p.files {
            let path = file.path.as_deref()?;
            if path.ends_with(".py") && !sources.insert(path) {
                return None;
            }
            if let Some(g) = group(path) {
                groups.insert(g);
            }
        }
        if groups.is_empty() || matches!(import_roots::stated(given.input).ok()?, Stated::NotRead) {
            return None;
        }

        // A missing or partial inventory cannot demonstrate a disconnection.
        let Entries::Handed(entries) = &p.entries else {
            return None;
        };
        let mut listed_sources = BTreeSet::new();
        for file in entries {
            let path = file.path.as_deref()?;
            if path.ends_with(".py") && !listed_sources.insert(path) {
                return None;
            }
        }
        if listed_sources != sources {
            return None;
        }
        if !crate::trunk::walk_left_out::all_files_named(&p.walk_left_out) {
            return None;
        }
        let decl = json::parse_unique(&p.declaration).ok()?;
        let made = &p.loaded.decl;
        let Value::Arr(roots) = made.get("app_roots")? else {
            return None;
        };
        if roots.is_empty()
            || !roots.iter().all(|r| {
                r.as_str().is_some_and(|s| {
                    s == "."
                        || (!s.is_empty() && s.split('/').all(|c| !matches!(c, "" | "." | "..")))
                })
            })
        {
            return None;
        }
        let mut used = BTreeSet::new();
        declared_names(&decl, &mut used);
        declared_names(made, &mut used);

        let mut scope = Self::default();
        for kind in given.kinds.files.iter().flat_map(|f| &f.kinds) {
            if kind.id.starts_with("syn.") || kind.id.starts_with("pysyn.") {
                let fields = kind
                    .operands
                    .iter()
                    .filter(|op| !(kind.id == "syn.gap" && op.name == "index"))
                    .enumerate()
                    .map(|(i, op)| (op.name.clone(), i))
                    .collect();
                scope.fields.insert(kind.id.clone(), fields);
            }
        }

        let mut imports: BTreeMap<&str, Vec<&Made>> = BTreeMap::new();
        let mut open = BTreeSet::new();
        for row in given.made {
            let text = |f| scope.value(row, f).and_then(Value::as_str);
            match row.kind.as_str() {
                "syn.import_target" => imports.entry(text("site_path")?).or_default().push(row),
                "syn.dynamic_site" => {
                    open.insert(text("path")?);
                }
                "syn.gap"
                    if matches!(
                        text("withholds_kind"),
                        None | Some("syn.import" | "syn.import_target" | "pysyn.module_name")
                    ) =>
                {
                    open.insert(text("path")?);
                }
                _ => {}
            }
        }
        let forms = forms::Forms::new(given)?;
        let mut visited = BTreeSet::new();
        loop {
            let mut next = used.clone();
            for file in &p.files {
                let path = file.path.as_deref()?;
                if !path.ends_with(".py")
                    || group(path).is_some_and(|g| !used.contains(g))
                    || !visited.insert(path)
                {
                    continue;
                }
                if file.word != "accepted" || open.contains(path) {
                    return None;
                }
                let tree = p
                    .loaded
                    .arenas
                    .get(p.loaded.view.trees.get(&path.to_owned())?)?;
                let edges = imports.get(path).map_or(&[][..], Vec::as_slice);
                if !forms.closed_module(tree, path, &mut next, edges.len()) {
                    return None;
                }
                for edge in edges {
                    if edge.status != Status::Known {
                        return None;
                    }
                    match scope.value(edge, "outside_input")? {
                        Value::Bool(false) => {
                            let target = scope.value(edge, "path")?.as_str()?;
                            if !sources.contains(target) {
                                return None;
                            }
                            if let Some(g) = group(target) {
                                next.insert(g);
                            }
                        }
                        Value::Bool(true) => {
                            // Stock framework imports are covered by the framework's
                            // existing premise. Arbitrary external startup code is opaque.
                            let module = scope.value(edge, "module")?.as_str()?;
                            if !matches!(module, "flask" | "django.urls" | "django.http") {
                                return None;
                            }
                        }
                        _ => return None,
                    }
                }
            }
            if used == next {
                break;
            }
            used = next;
        }
        groups.retain(|g| !used.contains(g));
        if groups.is_empty() {
            return None;
        }
        scope.detached = groups;
        scope.detached_sources = sources.into_iter()
            .filter(|path| group(path).is_some_and(|g| scope.detached.contains(g)))
            .map(str::to_owned)
            .collect();
        // A gap can originate in one file and withhold a binding in another.
        // Resolve its actual endpoint before removing it from the census.
        let mut target_kinds = BTreeSet::new();
        let mut wanted = BTreeSet::new();
        for row in given.made.iter().filter(|row| row.kind == "syn.gap") {
            let text = |field| scope.value(row, field).and_then(Value::as_str);
            if !text("path")
                .and_then(group)
                .is_some_and(|g| scope.detached.contains(g))
            {
                continue;
            }
            match text("extent") {
                Some("scope" | "name_in_scope") => {
                    if let Some(id) = text("withholds_scope") {
                        wanted.insert(id);
                        target_kinds.insert("syn.scope");
                    }
                }
                Some("fact") => {
                    if let (Some(kind), Some(id)) = (text("withholds_kind"), text("withholds_fact"))
                    {
                        target_kinds.insert(kind);
                        wanted.insert(id);
                    }
                }
                _ => {}
            }
        }
        if !wanted.is_empty() {
            let declarations: BTreeMap<_, _> = given
                .kinds
                .files
                .iter()
                .flat_map(|f| &f.kinds)
                .filter(|kind| target_kinds.contains(kind.id.as_str()))
                .map(|kind| (kind.id.as_str(), kind))
                .collect();
            for row in given.made {
                let Some(decl) = declarations.get(row.kind.as_str()) else {
                    continue;
                };
                let source = scope
                    .value(row, "site_path")
                    .and_then(Value::as_str)
                    .or_else(|| scope.value(row, "path").and_then(Value::as_str));
                if !source
                    .and_then(group)
                    .is_some_and(|g| scope.detached.contains(g))
                {
                    continue;
                }
                if row.kind == "syn.gap" || decl.operands.len() != row.values.len() {
                    continue;
                }
                let identity: Vec<Value> = decl
                    .operands
                    .iter()
                    .zip(&row.values)
                    .filter(|(op, _)| op.sort == Sort::Identity)
                    .map(|(_, v)| v.clone())
                    .collect();
                if let Ok(id) = step::fact_id(given.kinds, &row.kind, &identity) {
                    if wanted.contains(id.as_str()) {
                        scope.detached_targets.insert(id);
                    }
                }
            }
        }
        // The package inventory reports the whole input. Its one summary gap
        // can only be derived from these two sets by package_imported_unread.
        // Check *all* grounds, including those beyond the first reported one.
        let mut any = false;
        let mut all_detached = true;
        for row in given.made {
            let bearing = (row.kind == "syn.import_target" && row.status != Status::Known)
                || (row.kind == "syn.gap"
                    && scope.value(row, "withholds_kind").and_then(Value::as_str)
                        == Some("syn.import_target")
                    && scope
                        .value(row, "extent")
                        .and_then(Value::as_str)
                        .is_some_and(|e| e != "fact"));
            if bearing {
                any = true;
                if scope.keeps_fact(row) {
                    all_detached = false;
                    break;
                }
            }
        }
        scope.package_gaps_detached = any && all_detached;
        Some(scope)
    }

    /// Raw inventory rows can be wider than the census. Only an inventoried Python source
    /// in a proven disconnected group can be removed from the route reader.
    pub(crate) fn keeps_source_path(&self, path: &str) -> bool {
        !self.detached_sources.contains(path)
    }

    /// The census retained this candidate partition, including its unread files.
    pub(crate) fn retained_partition_source(&self, path: &str) -> bool {
        group(path).is_some() && self.keeps_source_path(path)
    }

    pub(crate) fn keeps_fact(&self, row: &Made) -> bool {
        if self.detached.is_empty() || !self.fields.contains_key(&row.kind) {
            return true;
        }
        let text = |f| self.value(row, f).and_then(Value::as_str);
        let detached = |path: &str| group(path).is_some_and(|g| self.detached.contains(g));
        if self.package_gaps_detached
            && row.kind == "syn.gap"
            && text("construct") == Some("pysyn.packages_imported_not_whole")
            && text("withholds_kind") == Some("pysyn.package_imported_unread")
            && text("extent") == Some("input")
        {
            return false;
        }
        let source = text("site_path").or_else(|| text("path"));
        if !source.is_some_and(detached) {
            return true;
        }
        // An input-wide or cross-boundary gap has wider bearing than its source location.
        if row.kind == "syn.gap" {
            if text("withholds_path").is_some_and(|p| !detached(p)) {
                return true;
            }
            return match text("extent") {
                Some("file" | "module") => !text("withholds_path").is_some_and(detached),
                Some("scope" | "name_in_scope") => {
                    !text("withholds_scope").is_some_and(|id| self.detached_targets.contains(id))
                }
                Some("fact") => {
                    !text("withholds_fact").is_some_and(|id| self.detached_targets.contains(id))
                }
                _ => true,
            };
        }
        false
    }
}
