//! The thirteen evaluator operators O01-O13, each a pure function transcribing the Lean def of the same name in
//! grammar/Ops.lean (selectMatch, identityJoin, project, stableOrder, groupSet, aggregate, choose, boundedReach,
//! orderedCompose, domainClose, closedAntiJoin, orderedDecide, dependencyProject) over types.rs, with its helpers
//! (Fact.get, Fact.value?, Fact.getV, Fact.capture, CmpOp.test, Predicate.bound?, Predicate.holds, allHold, keyAgrees, Fact.set, FieldMapEntry.apply, keyOf, optLt, keyLe,
//! insertByKey, sortByKey, firstKeys, collapseKeepFirst, stepFrom, walk, insertByPosition, PrecedenceRow.fires,
//! witness and decide, withheldFor, decideRows, withheldAt, chooseFirst, uncertainOf, absentOf). The inputs are
//! OPERATORS.json's, in its order; list order, ids, statuses and reasons are the Lean def's. String order is Rust's
//! `str` order, the code point order of Lean's String `<`. The closure operators here are the operators alone; the
//! row's gate is gate.rs.

use super::rows::int_cmp;
use super::types::*;
use super::values::FIXED_SIX;
use std::cmp::Ordering;
use std::collections::HashMap;

/// A three-valued answer: a missing operand is unknown, never a negative match.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(super) enum Tri {
    Yes,
    No,
    Unknown,
}

/// Fact.get: a fact's field by its TYPES.json name, as a string; None for a null field or a name the type lacks.
fn fact_get(f: &Fact, name: &str) -> Option<String> {
    match name {
        "id" => Some(f.id.clone()),
        "kind" => Some(f.kind.clone()),
        "status" => Some(f.status.id().to_string()),
        "reason" => f.reason.map(|r| r.id().to_string()),
        "certificate" => f.certificate.clone(),
        "producer" => Some(f.producer.clone()),
        _ => None,
    }
}

pub(super) fn fact_value(f: &Fact, name: &str) -> Option<FactValue> {
    f.values.iter().find(|(n, _)| n == name).map(|(_, v)| v.clone())
}

pub(super) fn fact_get_v(f: &Fact, name: &str) -> Option<String> {
    if FIXED_SIX.contains(&name) {
        fact_get(f, name)
    } else {
        fact_value(f, name).and_then(|v| v.render())
    }
}

/// Fact.capture.
pub(super) fn fact_capture(f: &Fact, fl: &Field) -> Capture {
    match fact_get_v(f, &fl.name) {
        Some(v) => Capture { field: fl.clone(), value: v, presence: Presence::Present },
        None => {
            let nullable = fl.name == "reason" || fl.name == "certificate" || fact_value(f, &fl.name).is_some();
            Capture {
                field: fl.clone(),
                value: String::new(),
                presence: if nullable { Presence::Null } else { Presence::Omitted },
            }
        }
    }
}

fn cmp_test(op: CmpOp, a: &str, b: &str) -> bool {
    let c: Ordering = int_cmp(a, b);
    match op {
        CmpOp::Lt => c == Ordering::Less,
        CmpOp::Le => c != Ordering::Greater,
        CmpOp::Eq => c == Ordering::Equal,
        CmpOp::Ge => c != Ordering::Less,
        CmpOp::Gt => c == Ordering::Greater,
    }
}

fn bound(p: &Predicate) -> Option<String> {
    if super::values::canonical_int(&p.value) {
        Some(p.value.clone())
    } else {
        None
    }
}

/// Predicate.holds.
pub(super) fn holds(p: &Predicate, f: &Fact) -> Tri {
    match p.kind {
        PredicateKind::Literal => match fact_get_v(f, &p.field.name) {
            Some(v) if v == p.value => Tri::Yes,
            Some(_) => Tri::No,
            None => Tri::Unknown,
        },
        PredicateKind::Member => match fact_get_v(f, &p.field.name) {
            Some(v) if p.set.contains(&v) => Tri::Yes,
            Some(_) => Tri::No,
            None => Tri::Unknown,
        },
        PredicateKind::Cmp => match (fact_value(f, &p.field.name), p.op, bound(p)) {
            (Some(FactValue::Int(n)), Some(op), Some(b)) if cmp_test(op, &n, &b) => Tri::Yes,
            (Some(FactValue::Int(_)), Some(_), Some(_)) => Tri::No,
            _ => Tri::Unknown,
        },
        PredicateKind::Type => Tri::Unknown,
    }
}

/// allHold: `no` when one predicate is `no`, `yes` when all are `yes`, else `unknown`.
pub(super) fn all_hold(ps: &[Predicate], f: &Fact) -> Tri {
    if ps.iter().any(|p| holds(p, f) == Tri::No) {
        Tri::No
    } else if ps.iter().all(|p| holds(p, f) == Tri::Yes) {
        Tri::Yes
    } else {
        Tri::Unknown
    }
}

/// O01 SELECT_MATCH: every fact no predicate rejects, in order, with its captures.
pub fn select_match(relation: &Relation, predicates: &[Predicate], captures: &[Field]) -> OrderedBindings {
    let mut rows: Vec<Binding> = Vec::new();
    for f in &relation.facts {
        if all_hold(predicates, f) != Tri::No {
            rows.push(Binding { parent: f.id.clone(), captures: captures.iter().map(|c| fact_capture(f, c)).collect() });
        }
    }
    OrderedBindings { rows }
}

/// keyAgrees: a locator is never identity; a missing value is unknown.
fn key_agrees(l: &Fact, r: &Fact, k: &IdentityKey) -> Tri {
    if k.key_type == KeyType::Locator {
        return Tri::Unknown;
    }
    match (fact_get(l, &k.field.name), fact_get(r, &k.field.name)) {
        (Some(a), Some(b)) => {
            if a == b {
                Tri::Yes
            } else {
                Tri::No
            }
        }
        _ => Tri::Unknown,
    }
}

/// O02 IDENTITY_JOIN: each left-right pair no key separates; the joined fact's id is `left:right`, its kind the left's.
pub fn identity_join(left: &Relation, right: &Relation, keys: &[IdentityKey]) -> Relation {
    let mut out: Vec<Fact> = Vec::new();
    for l in &left.facts {
        for r in &right.facts {
            if keys.iter().any(|k| key_agrees(l, r, k) == Tri::No) {
                continue;
            }
            let decided = keys.iter().all(|k| key_agrees(l, r, k) == Tri::Yes);
            let known = decided && l.status == Status::Known && r.status == Status::Known;
            let reason: Option<Reason> = if known {
                None
            } else if !decided {
                Some(Reason::Ambiguous)
            } else {
                Some(l.reason.or(r.reason).unwrap_or(Reason::Unread))
            };
            out.push(Fact {
                id: format!("{}:{}", l.id, r.id),
                kind: l.kind.clone(),
                status: if known { Status::Known } else { Status::Uncertain },
                reason,
                certificate: None,
                evidence: vec![NodeRef { id: l.id.clone() }, NodeRef { id: r.id.clone() }],
                producer: l.producer.clone(),
                values: l.values.iter().chain(r.values.iter()).cloned().collect(),
            });
        }
    }
    Relation { facts: out, order: left.order }
}

/// Fact.set: sets one output field; status, reason and evidence are never set, and a null certificate stays null.
fn fact_set(f: &Fact, name: &str, v: Option<String>) -> Fact {
    let mut g = f.clone();
    match (name, v) {
        ("id", Some(x)) => g.id = x,
        ("kind", Some(x)) => g.kind = x,
        ("producer", Some(x)) => g.producer = x,
        ("certificate", x) => g.certificate = x,
        _ => {}
    }
    g
}

/// FieldMapEntry.apply: the entry's value over the source fact, its field or its literal, exactly one.
fn apply_entry(e: &FieldMapEntry, src: &Fact, out: &Fact) -> Fact {
    match (&e.from_field, &e.literal) {
        (Some(fl), None) => fact_set(out, &e.out.name, fact_get(src, &fl.name)),
        (None, Some(v)) => fact_set(out, &e.out.name, Some(v.clone())),
        _ => out.clone(),
    }
}

/// O03 PROJECT: each fact through the mapping, read from the source fact, in order.
pub fn project(facts: &Relation, mapping: &FieldMap) -> Relation {
    let mut out: Vec<Fact> = Vec::new();
    for f in &facts.facts {
        let mut g = f.clone();
        for e in &mapping.entries {
            g = apply_entry(e, f, &g);
        }
        out.push(g);
    }
    Relation { facts: out, order: facts.order }
}

/// keyOf: a fact's key tuple, None where null or absent.
fn key_of(key: &KeyTuple, f: &Fact) -> Vec<Option<String>> {
    key.fields.iter().map(|fl| fact_get(f, &fl.name)).collect()
}

/// optLt: an absent value first, then String order.
fn opt_lt(a: &Option<String>, b: &Option<String>) -> bool {
    match (a, b) {
        (None, Some(_)) => true,
        (Some(x), Some(y)) => x < y,
        _ => false,
    }
}

/// keyLe: key tuples in lexicographic order, reflexive.
fn key_le(a: &[Option<String>], b: &[Option<String>]) -> bool {
    let mut i: usize = 0;
    loop {
        if i == a.len() {
            return true;
        }
        if i == b.len() {
            return false;
        }
        if a[i] == b[i] {
            i += 1;
        } else {
            return opt_lt(&a[i], &b[i]);
        }
    }
}

/// sortByKey: insertion sort; a fact is inserted, from the right, before the first fact whose key is not below its own.
///
/// That insertion keeps its list ascending by `key_le` and puts each fact before every fact of an equal key already in
/// it, all of which stand later in the input: the list it builds is the input sorted ascending by key, ties in their
/// input order. `key_le` is lexicographic order on the key tuples with an absent value first and texts in String order,
/// which is the order of `Vec<Option<String>>`'s `Ord`; so the stable sort by that order, each key read once, gives
/// the same list (`sort_by_key_insertion`, kept under test) in O(n log n) and not O(n^2).
fn sort_by_key(key: &KeyTuple, facts: &[Fact]) -> Vec<Fact> {
    let mut keyed: Vec<(Vec<Option<String>>, &Fact)> = facts.iter().map(|x| (key_of(key, x), x)).collect();
    keyed.sort_by(|a, b| a.0.cmp(&b.0));
    keyed.into_iter().map(|(_, x)| x.clone()).collect()
}

/// The insertion sort `sort_by_key` replaced, kept under test as its reference.
#[cfg(test)]
fn sort_by_key_insertion(key: &KeyTuple, facts: &[Fact]) -> Vec<Fact> {
    let mut out: Vec<Fact> = Vec::new();
    for x in facts.iter().rev() {
        let kx = key_of(key, x);
        let pos = out.iter().position(|y| key_le(&kx, &key_of(key, y))).unwrap_or(out.len());
        out.insert(pos, x.clone());
    }
    out
}

/// RelOrder.declared: an unordered relation's list order is its source order.
fn declared(o: RelOrder) -> DeclaredOrder {
    match o {
        RelOrder::Source => DeclaredOrder::Source,
        RelOrder::Registration => DeclaredOrder::Registration,
        RelOrder::Precedence => DeclaredOrder::Precedence,
        RelOrder::Witness => DeclaredOrder::Witness,
        RelOrder::Unordered => DeclaredOrder::Source,
    }
}

/// O04 STABLE_ORDER: the facts sorted by the key tuple, ties in their input order.
pub fn stable_order(relation: &Relation, key: &KeyTuple, tie: &TiePolicy) -> OrderedRelation {
    OrderedRelation { facts: sort_by_key(key, &relation.facts), order: declared(relation.order), key: key.clone(), tie: tie.clone() }
}

/// The identity keys' values of a fact.
fn ident_key(keys: &[IdentityKey], f: &Fact) -> Vec<Option<String>> {
    keys.iter().map(|ik| fact_get(f, &ik.field.name)).collect()
}

/// collapseKeepFirst: the first fact of each id; a collapsed duplicate's evidence moves to the one kept.
///
/// The list kept holds each id once (a fact is pushed only where its id is not yet held), so a later fact of a held id
/// extends exactly one kept fact: the one an index of each id to its place gives, in time linear in the group
/// (`collapse_keep_first_scan`, kept under test, is the scan it replaced).
fn collapse_keep_first(fs: &[Fact]) -> Vec<Fact> {
    let mut place: HashMap<&str, usize> = HashMap::new();
    let mut acc: Vec<Fact> = Vec::new();
    for f in fs {
        match place.get(f.id.as_str()) {
            Some(&i) => acc[i].evidence.extend(f.evidence.iter().cloned()),
            None => {
                place.insert(f.id.as_str(), acc.len());
                acc.push(f.clone());
            }
        }
    }
    acc
}

#[cfg(test)]
fn collapse_keep_first_scan(fs: &[Fact]) -> Vec<Fact> {
    let mut acc: Vec<Fact> = Vec::new();
    for f in fs {
        if acc.iter().any(|g| g.id == f.id) {
            for g in acc.iter_mut() {
                if g.id == f.id {
                    g.evidence.extend(f.evidence.iter().cloned());
                }
            }
        } else {
            acc.push(f.clone());
        }
    }
    acc
}

/// O05 GROUP_SET: one group per distinct key value, in first-occurrence order, members in source order.
///
/// ONE PASS, INDEXED BY KEY, as O14's grouping (kernel/src/eval/each.rs, `group_set_v`): each distinct key value is
/// mapped to its group's place the first time it is met and each fact pushed onto its group as it is met, which is the
/// scan of each distinct value over the whole relation (`group_set_scan`, kept under test) in linear time.
pub fn group_set(relation: &Relation, keys: &[IdentityKey], duplicates: &DuplicatePolicy) -> Groups {
    let mut place: HashMap<Vec<Option<String>>, usize> = HashMap::new();
    let mut parts: Vec<Vec<Fact>> = Vec::new();
    for f in &relation.facts {
        let k = ident_key(keys, f);
        match place.get(&k) {
            Some(&i) => parts[i].push(f.clone()),
            None => {
                place.insert(k, parts.len());
                parts.push(vec![f.clone()]);
            }
        }
    }
    let groups: Vec<Group> = parts
        .into_iter()
        .map(|ms| {
            let key: Vec<Capture> = keys.iter().map(|ik| fact_capture(&ms[0], &ik.field)).collect();
            let members: Vec<Fact> = match duplicates.policy {
                DuplicateKind::KeepAll => ms,
                DuplicateKind::CollapseKeepFirst => collapse_keep_first(&ms),
            };
            Group { key, members: Relation { facts: members, order: relation.order } }
        })
        .collect();
    Groups { groups }
}

#[cfg(test)]
fn group_set_scan(relation: &Relation, keys: &[IdentityKey], duplicates: &DuplicatePolicy) -> Groups {
    let mut firsts: Vec<Vec<Option<String>>> = Vec::new();
    for f in &relation.facts {
        let k = ident_key(keys, f);
        if !firsts.contains(&k) {
            firsts.push(k);
        }
    }
    let mut groups: Vec<Group> = Vec::new();
    for v in &firsts {
        let ms: Vec<Fact> = relation.facts.iter().filter(|f| ident_key(keys, f) == *v).cloned().collect();
        let rep: Fact = match ms.first() {
            Some(r) => r.clone(),
            None => continue,
        };
        let members: Vec<Fact> = match duplicates.policy {
            DuplicateKind::KeepAll => ms,
            DuplicateKind::CollapseKeepFirst => collapse_keep_first_scan(&ms),
        };
        groups.push(Group {
            key: keys.iter().map(|ik| fact_capture(&rep, &ik.field)).collect(),
            members: Relation { facts: members, order: relation.order },
        });
    }
    Groups { groups }
}

/// stepFrom: the nodes one step from a frontier along admitted edge kinds, not yet seen, in edge order, each once.
fn step_from(graph: &Graph, kinds: &[EdgeKind], frontier: &[NodeRef], seen: &[NodeRef]) -> Vec<NodeRef> {
    let mut acc: Vec<NodeRef> = Vec::new();
    for e in &graph.edges {
        if frontier.contains(&e.source) && kinds.contains(&e.kind) {
            if seen.contains(&e.target) || acc.contains(&e.target) {
                continue;
            }
            acc.push(e.target.clone());
        }
    }
    acc
}

/// walk: `n` expansions from (frontier, seen); the seen nodes and the unexpanded frontier.
fn walk(graph: &Graph, kinds: &[EdgeKind], n: u64, start_frontier: &[NodeRef], start_seen: &[NodeRef]) -> (Vec<NodeRef>, Vec<NodeRef>) {
    let mut frontier: Vec<NodeRef> = start_frontier.to_vec();
    let mut seen: Vec<NodeRef> = start_seen.to_vec();
    let mut left: u64 = n;
    while left > 0 {
        let next = step_from(graph, kinds, &frontier, &seen);
        if next.is_empty() {
            return (seen, Vec::new());
        }
        seen.extend(next.iter().cloned());
        frontier = next;
        left -= 1;
    }
    (seen, frontier)
}

/// O08 BOUNDED_REACH: a cycle-safe walk from the seeds, as many levels as the depth cap (with no cap, as many as the
/// graph has edges, plus one); truncated when the last frontier still has an unseen successor.
pub fn bounded_reach(
    graph: &Graph,
    seeds: &[NodeRef],
    edge_kinds: &[EdgeKind],
    purpose: &PurposeKey,
    termination: &TerminationPolicy,
) -> Reach {
    let mut start: Vec<NodeRef> = Vec::new();
    for s in seeds {
        if !start.contains(s) {
            start.push(s.clone());
        }
    }
    let levels: u64 = match termination.depth_cap {
        Some(n) => n,
        None => graph.edges.len() as u64 + 1,
    };
    let (visited, frontier) = walk(graph, edge_kinds, levels, &start, &start);
    let cut = !step_from(graph, edge_kinds, &frontier, &visited).is_empty();
    Reach {
        visited,
        frontier: if cut { frontier } else { Vec::new() },
        truncated: cut,
        coverage: if cut { None } else { Some("complete".to_string()) },
    }
}

/// insertByPosition: before the first edge at a later position.
fn insert_by_position(x: &CompositionEdge, ys: &[CompositionEdge]) -> Vec<CompositionEdge> {
    let pos = ys.iter().position(|y| x.position <= y.position).unwrap_or(ys.len());
    let mut v: Vec<CompositionEdge> = ys.to_vec();
    v.insert(pos, x.clone());
    v
}

/// O09 ORDERED_COMPOSE: one composition fact per edge, in original-position order (ties in event order); the fact's
/// kind is left empty for the evaluator to stamp.
pub fn ordered_compose(edges: &[CompositionEdge], policy: &CompositionPolicy) -> Relation {
    let mut sorted: Vec<CompositionEdge> = Vec::new();
    for e in edges.iter().rev() {
        sorted = insert_by_position(e, &sorted);
    }
    let facts: Vec<Fact> = sorted
        .iter()
        .map(|e| Fact {
            id: e.child.id.clone(),
            kind: String::new(),
            status: if e.prefix.is_some() { Status::Known } else { Status::Uncertain },
            reason: if e.prefix.is_some() { None } else { Some(Reason::Unread) },
            certificate: None,
            evidence: vec![e.parent.clone(), e.child.clone()],
            producer: policy.policy_ref.clone(),
            values: Vec::new(),
        })
        .collect();
    Relation { facts, order: RelOrder::Registration }
}

/// PrecedenceRow.fires: `yes` when some fact meets every condition, `unknown` when none does but some fact is not
/// ruled out, else `no`.
pub(super) fn fires(row: &PrecedenceRow, facts: &[Fact]) -> Tri {
    if facts.iter().any(|f| all_hold(&row.when, f) == Tri::Yes) {
        Tri::Yes
    } else if facts.iter().any(|f| all_hold(&row.when, f) != Tri::No) {
        Tri::Unknown
    } else {
        Tri::No
    }
}

/// PrecedenceRow.witness: the first fact meeting every condition of a row.
fn witness(row: &PrecedenceRow, facts: &[Fact]) -> Option<Fact> {
    facts.iter().find(|f| all_hold(&row.when, f) == Tri::Yes).cloned()
}

/// withheldFor: a withheld decision with the given reason, scoped (the stage stays empty).
fn withheld_for(reason: &str, at: Option<NodeRef>) -> Decision {
    Decision {
        kind: DecisionKind::Withheld,
        selection: None,
        disposition: Some(Disposition {
            kind: DispositionKind::Withheld,
            reason: reason.to_string(),
            refusal_class: None,
            stage: String::new(),
            locator: at,
            scope: Scope::Scoped,
        }),
        emit: None,
    }
}

/// PrecedenceRow.decide: a firing row's decision; an explicit unknown branch withholds with the row's reason.
fn decide(row: &PrecedenceRow, w: Option<Fact>) -> Decision {
    let at: Option<NodeRef> = w.as_ref().map(|f| NodeRef { id: f.id.clone() });
    let why: String = row.reason_ref.clone().unwrap_or_else(|| "unread".to_string());
    match row.outcome {
        Outcome::Selection => Decision {
            kind: DecisionKind::Selection,
            selection: Some(Selection {
                kind: SelectionKind::Row,
                row: w.as_ref().map(|f| f.id.clone()),
                disposition: None,
            }),
            disposition: None,
            emit: None,
        },
        Outcome::Withheld => withheld_for(&why, at),
        Outcome::Refused => Decision {
            kind: DecisionKind::Refused,
            selection: None,
            disposition: Some(Disposition {
                kind: DispositionKind::Refused,
                reason: why,
                refusal_class: row.reason_ref.clone(),
                stage: String::new(),
                locator: at,
                scope: Scope::Scoped,
            }),
            emit: None,
        },
        Outcome::Emit => Decision {
            kind: DecisionKind::Emit,
            selection: None,
            disposition: None,
            emit: w.as_ref().map(|f| f.kind.clone()),
        },
        Outcome::Unknown => withheld_for(&why, at),
    }
}

/// decideRows: the first row that fires decides; a row that may fire withholds with its reason; none withholds `unread`.
fn decide_rows(facts: &[Fact], rows: &[PrecedenceRow]) -> Decision {
    for row in rows {
        match fires(row, facts) {
            Tri::Yes => return decide(row, witness(row, facts)),
            Tri::Unknown => {
                let why: String = row.reason_ref.clone().unwrap_or_else(|| "unread".to_string());
                return withheld_for(&why, None);
            }
            Tri::No => {}
        }
    }
    withheld_for("unread", None)
}

/// O12 ORDERED_DECIDE: the precedence table in its current rule order over the facts.
pub fn ordered_decide(facts: &Relation, table: &PrecedenceTable) -> Decision {
    decide_rows(&facts.facts, &table.rows)
}

/// An absent fact naming one of the supplied certificates.
fn is_closed(f: &Fact, ids: &[String]) -> bool {
    f.status == Status::Absent && f.certificate.as_ref().map(|c| ids.contains(c)).unwrap_or(false)
}

/// O13 DEPENDENCY_PROJECT: known parents are positive; an absent probe naming a supplied certificate is negative;
/// every uncertain parent and every other non-known probe is unresolved. The frame map translates nothing.
pub fn dependency_project(
    parents: &Relation,
    reads: &Relation,
    probes: &Relation,
    certificates: &[Certificate],
    frame: &FrameMap,
) -> Dependencies {
    let ids: Vec<String> = certificates.iter().map(|c| c.id.clone()).collect();
    let node = |f: &Fact| NodeRef { id: f.id.clone() };
    let mut unresolved: Vec<NodeRef> = Vec::new();
    for f in &parents.facts {
        if f.status == Status::Uncertain {
            unresolved.push(node(f));
        }
    }
    for f in &probes.facts {
        if !is_closed(f, &ids) && f.status != Status::Known {
            unresolved.push(node(f));
        }
    }
    Dependencies {
        positive: parents.facts.iter().filter(|f| f.status == Status::Known).map(|f| node(f)).collect(),
        negative: probes.facts.iter().filter(|f| is_closed(f, &ids)).map(|f| node(f)).collect(),
        reads: reads.facts.iter().map(|f| node(f)).collect(),
        certificates: ids.iter().map(|i| NodeRef { id: i.clone() }).collect(),
        unresolved,
    }
}

/// O06 AGGREGATE, the operator alone: `count` is the number of known members (a lower bound), `exists` is true when a
/// known member witnesses it, `all` is false when an absent member is a counterexample. The certificate stays null.
pub fn aggregate(group: &Group, kind: AggregateKind, domain: &DomainRef) -> ScalarFact {
    let ms = &group.members.facts;
    let (value, exact): (String, bool) = match kind {
        AggregateKind::Count => (ms.iter().filter(|f| f.status == Status::Known).count().to_string(), false),
        AggregateKind::Exists => {
            let w = ms.iter().any(|f| f.status == Status::Known);
            (String::from(if w { "true" } else { "false" }), w)
        }
        AggregateKind::All => {
            let c = ms.iter().any(|f| f.status == Status::Absent);
            (String::from(if c { "false" } else { "true" }), c)
        }
    };
    ScalarFact { kind, value, exact, domain: domain.clone(), certificate: None }
}

/// withheldAt: the disposition an unresolved member reads, withheld with its reason, scoped, at the member.
fn withheld_at(f: &Fact) -> Selection {
    Selection {
        kind: SelectionKind::Disposition,
        row: None,
        disposition: Some(Disposition {
            kind: DispositionKind::Withheld,
            reason: f.reason.unwrap_or(Reason::Unread).id().to_string(),
            refusal_class: None,
            stage: String::new(),
            locator: Some(NodeRef { id: f.id.clone() }),
            scope: Scope::Scoped,
        }),
    }
}

/// An empty selection or an ambiguity.
fn bare(kind: SelectionKind) -> Selection {
    Selection { kind, row: None, disposition: None }
}

/// chooseFirst: an absent member is skipped, the first known member is chosen, an uncertain member before it withholds.
fn choose_first(fs: &[Fact]) -> Selection {
    for f in fs {
        match f.status {
            Status::Known => return Selection { kind: SelectionKind::Row, row: Some(f.id.clone()), disposition: None },
            Status::Absent => {}
            Status::Uncertain => return withheld_at(f),
        }
    }
    bare(SelectionKind::Empty)
}

/// O07 CHOOSE, the operator alone: `first` as chooseFirst; `unique` is ambiguous with two or more known members,
/// withheld at an uncertain member, the one known member, or empty.
pub fn choose(group: &OrderedGroup, policy: ChoosePolicy) -> Selection {
    let ms = &group.members.facts;
    match policy {
        ChoosePolicy::First => choose_first(ms),
        ChoosePolicy::Unique => {
            let known: Vec<&Fact> = ms.iter().filter(|f| f.status == Status::Known).collect();
            if known.len() >= 2 {
                return bare(SelectionKind::Ambiguous);
            }
            if let Some(f) = ms.iter().find(|f| f.status == Status::Uncertain) {
                return withheld_at(f);
            }
            match known.first() {
                Some(k) => Selection { kind: SelectionKind::Row, row: Some(k.id.clone()), disposition: None },
                None => bare(SelectionKind::Empty),
            }
        }
    }
}

/// O10 DOMAIN_CLOSE, the operator alone: the certificate binding the inventory's producer and snapshot; its id,
/// options, domain and caps are stamped at the row's gate.
pub fn domain_close(inventory: &InventoryRef, observations: &Relation, probes: &Relation, worklist: &Worklist) -> Certificate {
    Certificate {
        id: String::new(),
        producer: inventory.producer.clone(),
        options_ref: String::new(),
        snapshot: inventory.snapshot.clone(),
        domain: DomainRef { id: String::new() },
        caps: Vec::new(),
    }
}

/// uncertainOf: a candidate read uncertain with a reason: no certificate, the candidate itself as evidence.
pub fn uncertain_of(r: Reason, c: &Fact) -> Fact {
    let mut g = c.clone();
    g.status = Status::Uncertain;
    g.reason = Some(r);
    g.certificate = None;
    g.evidence = vec![NodeRef { id: c.id.clone() }];
    g
}

/// absentOf: a candidate's established absence over a certificate's domain.
fn absent_of(cert: &Certificate, c: &Fact) -> Fact {
    let mut g = c.clone();
    g.status = Status::Absent;
    g.reason = None;
    g.certificate = Some(cert.id.clone());
    g.evidence = vec![NodeRef { id: c.id.clone() }];
    g.producer = cert.producer.clone();
    g
}

/// O11 CLOSED_ANTI_JOIN, the operator alone, over the certificate the row's gate supplies.
///
/// A candidate's hits are the other candidates (another id) whose right field is its left value, and the operator asks
/// only whether a known one and whether an uncertain one stands among them. INDEXED BY THE RIGHT VALUE: for each right
/// value and each status, how many candidates hold it, and how many of those hold each id; a hit of a status stands
/// exactly where the candidates of that value and status are more than those of the candidate's own id. That is the
/// filter of every candidate (`closed_anti_join_scan`, kept under test), in time linear in the candidates.
pub fn closed_anti_join(candidates: &Relation, domain: &Certificate, predicate: &JoinPredicate) -> Relation {
    // for the known candidates and for the uncertain ones apart: right value to (how many, how many of each id)
    type ByRight<'a> = HashMap<String, (usize, HashMap<&'a str, usize>)>;
    let (mut known, mut uncertain): (ByRight<'_>, ByRight<'_>) = (HashMap::new(), HashMap::new());
    for d in &candidates.facts {
        let held = match d.status {
            Status::Known => &mut known,
            Status::Uncertain => &mut uncertain,
            _ => continue,
        };
        if let Some(r) = fact_get(d, &predicate.right.field.name) {
            let e = held.entry(r).or_default();
            e.0 += 1;
            *e.1.entry(d.id.as_str()).or_default() += 1;
        }
    }
    let hit = |held: &ByRight<'_>, v: &str, c: &Fact| -> bool {
        match held.get(v) {
            Some((n, of_id)) => *n > of_id.get(c.id.as_str()).copied().unwrap_or(0),
            None => false,
        }
    };
    let mut out: Vec<Fact> = Vec::new();
    for c in &candidates.facts {
        let v: String = match fact_get(c, &predicate.left.field.name) {
            Some(v) => v,
            None => continue,
        };
        if c.status == Status::Uncertain {
            out.push(uncertain_of(c.reason.unwrap_or(Reason::Unread), c));
        } else if predicate.left.key_type == KeyType::Locator || predicate.right.key_type == KeyType::Locator {
            out.push(uncertain_of(Reason::Ambiguous, c));
        } else if hit(&known, &v, c) {
            // a known match drops the candidate
        } else if hit(&uncertain, &v, c) {
            out.push(uncertain_of(Reason::Ambiguous, c));
        } else {
            out.push(absent_of(domain, c));
        }
    }
    Relation { facts: out, order: candidates.order }
}

#[cfg(test)]
fn closed_anti_join_scan(candidates: &Relation, domain: &Certificate, predicate: &JoinPredicate) -> Relation {
    let mut out: Vec<Fact> = Vec::new();
    for c in &candidates.facts {
        let v: String = match fact_get(c, &predicate.left.field.name) {
            Some(v) => v,
            None => continue,
        };
        let hits: Vec<&Fact> = candidates
            .facts
            .iter()
            .filter(|d| d.id != c.id && fact_get(d, &predicate.right.field.name) == Some(v.clone()))
            .collect();
        if c.status == Status::Uncertain {
            out.push(uncertain_of(c.reason.unwrap_or(Reason::Unread), c));
        } else if predicate.left.key_type == KeyType::Locator || predicate.right.key_type == KeyType::Locator {
            out.push(uncertain_of(Reason::Ambiguous, c));
        } else if hits.iter().any(|d| d.status == Status::Known) {
            // a known match drops the candidate
        } else if hits.iter().any(|d| d.status == Status::Uncertain) {
            out.push(uncertain_of(Reason::Ambiguous, c));
        } else {
            out.push(absent_of(domain, c));
        }
    }
    Relation { facts: out, order: candidates.order }
}

#[cfg(test)]
mod index_tests;
