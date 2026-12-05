//! THE INDEXES OF THE FACTS' LOOKUPS, one a lookup, each built once for one `Facts` (one maker's run), at the
//! first ask of it, from the facts `Facts::new` kept (`Facts::of`), in the order made. Each answers EXACTLY what the
//! lookup's walk over those facts answered: the first match in the order made where the walk returned the first,
//! every match in the order made where it returned a list, the same status filter, the same id function
//! (`Facts::id`, each fact's id computed once). Where a fact of the kind would make the walk stop (an operand its
//! kind does not declare, or a value it does not hold), the index is not built and the walk itself answers
//! (mod.rs, each lookup's `_walked` body, the base's own): a stop at the same place, never another answer. No index
//! changes a fact, a gap, an id or an order. An index holds no borrow of the facts: each fact by its place in its
//! kind's list (`Facts::of`), each key as owned text, so that `Facts` stays as free in its lifetime as before.

use std::cell::OnceCell;
use std::collections::{BTreeMap, BTreeSet};

use crate::trunk::step::{Made, Status, Stop};

use super::Facts;

/// A kind's facts by their place (path, node): the first in the order made of each place, by its place in the
/// list. None: a fact of the kind that the walk reads would stop it, and the walk answers.
pub(super) type Places = Option<BTreeMap<String, BTreeMap<i64, usize>>>;
/// The facts of a list by one text key: the first, or every one in the order made.
pub(super) type First = Option<BTreeMap<String, usize>>;
pub(super) type All = Option<BTreeMap<String, Vec<usize>>>;
/// The facts of a list by two or three text keys.
pub(super) type First2 = Option<BTreeMap<String, BTreeMap<String, usize>>>;
pub(super) type All3 = Option<BTreeMap<String, BTreeMap<String, BTreeMap<String, Vec<usize>>>>>;

/// A kind's facts' ids, in the order made, each by `Facts::id` once; with the first index of each id and the first
/// place whose id stops.
pub(super) struct Ids {
    pub each: Vec<Result<String, Stop>>,
    pub first: BTreeMap<String, usize>,
    pub first_stop: Option<usize>,
}

/// The lazily built indexes of one `Facts`.
#[derive(Default)]
pub(super) struct Index<'a> {
    /// Each kind's declared operands as `v` reads them (mod.rs `operands`), once a kind.
    pub operands: BTreeMap<&'a str, Option<Vec<&'a str>>>,
    /// The known facts of a kind by place (`Facts::at`).
    pub known_at: BTreeMap<&'a str, OnceCell<Places>>,
    /// Every binding site, whatever its status, by place (`told`).
    pub sites_at: OnceCell<Places>,
    /// A kind's ids (`Facts::id`, `Facts::by_id`).
    pub ids: BTreeMap<&'a str, OnceCell<Ids>>,
    /// The known syn.enclosure facts of distance 1 by path, ancestor and role, in the order made (`under`).
    pub under: OnceCell<All3>,
    /// The ids the gaps of the gap kind name as the one fact they withhold (`named_by_a_gap`).
    pub withheld: OnceCell<Option<BTreeSet<String>>>,
    /// The first known pysyn.module_name of a path (`module_of`).
    pub modules: OnceCell<First>,
    /// The first syn.scope of a path whose scope_kind is `module` (`module_scope`).
    pub module_scopes: OnceCell<First>,
    /// The first syn.binding_count of each scope and name, whatever its status (`count_untold`, `binding_count`).
    pub counts: OnceCell<First2>,
    /// Every syn.call_argument naming a call, whatever its status, in the order made (`arguments_whole`).
    pub arguments: OnceCell<All>,
    /// Every known syn.parameter naming a definition, in the order made (`parameters`).
    pub parameters: OnceCell<All>,
}

impl<'a> Index<'a> {
    /// The empty cells for each kind `Facts::new` kept, and each kind's operands, read once.
    pub fn new(kinds: &'a crate::eval::kinds::KindList, by_kind: &BTreeMap<&'a str, Vec<&'a Made>>) -> Index<'a> {
        let mut ix = Index::default();
        for kind in by_kind.keys() {
            ix.operands.insert(kind, super::operands(kinds, kind));
            ix.known_at.insert(kind, OnceCell::new());
            ix.ids.insert(kind, OnceCell::new());
        }
        ix
    }
}

/// The facts of a list by place: the first of each place; none where a fact's path or node read stops.
pub(super) fn places(facts: &Facts, list: &[&Made], known_only: bool) -> Places {
    let mut out: BTreeMap<String, BTreeMap<i64, usize>> = BTreeMap::new();
    for (at, f) in list.iter().enumerate() {
        if known_only && !matches!(f.status, Status::Known) {
            continue;
        }
        let (Ok(path), Ok(node)) = (facts.s(f, "path"), facts.i(f, "node")) else { return None };
        if let (Some(p), Some(n)) = (path, node) {
            out.entry(p.to_string()).or_default().entry(n).or_insert(at);
        }
    }
    Some(out)
}

/// The ids of a list, in its order.
pub(super) fn ids(facts: &Facts, list: &[&Made]) -> Ids {
    let each: Vec<Result<String, Stop>> = list.iter().map(|f| facts.id_computed(f)).collect();
    let mut first = BTreeMap::new();
    let mut first_stop = None;
    for (i, r) in each.iter().enumerate() {
        match r {
            Ok(id) => {
                first.entry(id.clone()).or_insert(i);
            }
            Err(_) if first_stop.is_none() => first_stop = Some(i),
            Err(_) => {}
        }
    }
    Ids { each, first, first_stop }
}

/// The known syn.enclosure facts of distance 1 by path, ancestor and role; none where a read stops.
pub(super) fn under(facts: &Facts) -> All3 {
    let mut out: BTreeMap<String, BTreeMap<String, BTreeMap<String, Vec<usize>>>> = BTreeMap::new();
    for (at, e) in facts.of("syn.enclosure").iter().enumerate() {
        if !matches!(e.status, Status::Known) {
            continue;
        }
        let (Ok(path), Ok(distance), Ok(role), Ok(ancestor)) =
            (facts.s(e, "path"), facts.i(e, "distance"), facts.s(e, "role"), facts.s(e, "ancestor"))
        else {
            return None;
        };
        if let (Some(p), Some(1), Some(r), Some(a)) = (path, distance, role, ancestor) {
            out.entry(p.to_string())
                .or_default()
                .entry(a.to_string())
                .or_default()
                .entry(r.to_string())
                .or_default()
                .push(at);
        }
    }
    Some(out)
}

/// The ids the gaps name as withheld; none where a gap's read stops.
pub(super) fn withheld(facts: &Facts, gap_kind: &str) -> Option<BTreeSet<String>> {
    let mut out = BTreeSet::new();
    for g in facts.of(gap_kind) {
        if let Some(id) = facts.s(g, "withholds_fact").ok()? {
            out.insert(id.to_string());
        }
    }
    Some(out)
}

/// The first fact of a kind of each key a text operand gives, among the known ones or all; none where a read stops.
pub(super) fn first_by(facts: &Facts, kind: &str, operand: &str, known_only: bool) -> First {
    let mut out = BTreeMap::new();
    for (at, f) in facts.of(kind).iter().enumerate() {
        if known_only && !matches!(f.status, Status::Known) {
            continue;
        }
        if let Some(k) = facts.s(f, operand).ok()? {
            out.entry(k.to_string()).or_insert(at);
        }
    }
    Some(out)
}

/// Every fact of a kind of each key a text operand gives, in the order made; none where a read stops.
pub(super) fn all_by(facts: &Facts, kind: &str, operand: &str, known_only: bool) -> All {
    let mut out: BTreeMap<String, Vec<usize>> = BTreeMap::new();
    for (at, f) in facts.of(kind).iter().enumerate() {
        if known_only && !matches!(f.status, Status::Known) {
            continue;
        }
        if let Some(k) = facts.s(f, operand).ok()? {
            out.entry(k.to_string()).or_default().push(at);
        }
    }
    Some(out)
}

/// The first syn.scope of each path whose scope_kind is `module`; none where a read stops.
pub(super) fn module_scopes(facts: &Facts) -> First {
    let mut out = BTreeMap::new();
    for (at, s) in facts.of("syn.scope").iter().enumerate() {
        let (path, scope_kind) = (facts.s(s, "path").ok()?, facts.s(s, "scope_kind").ok()?);
        if let (Some(p), Some("module")) = (path, scope_kind) {
            out.entry(p.to_string()).or_insert(at);
        }
    }
    Some(out)
}

/// The first syn.binding_count of each scope and name; none where a read stops.
pub(super) fn counts(facts: &Facts) -> First2 {
    let mut out: BTreeMap<String, BTreeMap<String, usize>> = BTreeMap::new();
    for (at, c) in facts.of("syn.binding_count").iter().enumerate() {
        let (scope, name) = (facts.s(c, "scope").ok()?, facts.s(c, "name").ok()?);
        if let (Some(s), Some(n)) = (scope, name) {
            out.entry(s.to_string()).or_default().entry(n.to_string()).or_insert(at);
        }
    }
    Some(out)
}
