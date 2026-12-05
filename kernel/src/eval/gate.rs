//! The row's closure gate, transcribing grammar/Ops.lean's section "The row's closure gate" over round 1's `rows::Row`:
//! the four closure operators (O06 AGGREGATE, O07 CHOOSE, O10 DOMAIN_CLOSE, O11 CLOSED_ANTI_JOIN) are evaluated against
//! the closure stratum's certificate for the row's domain (certFor, a total lookup). An answer that needs the domain's
//! closure is produced only with that certificate; otherwise it reads uncertain with the row's own `unknown` reason.
//! The row's `unknown`, `policy_refs` and `cap` are read from its columns; its `question` is its typed field.

use super::ops;
use super::rows::Row;
use super::types::*;
use crate::json::{self, Value};

/// The row's `unknown` column as a reason (the column's enum is REASONS.json's ids).
pub(super) fn row_unknown(row: &Row) -> Reason {
    match json::get(&row.columns, "unknown") {
        Some(Value::Str(s)) => Reason::parse(s).unwrap_or(Reason::Unread),
        _ => Reason::Unread,
    }
}

/// certFor: none for a row that does not require coverage, a row placed before the closure stratum or a row with no
/// domain; else the first certificate whose domain is the row's, if one exists.
pub fn cert_for(row: &Row, closure_rank: usize, certs: &[Certificate]) -> Option<Certificate> {
    if row.coverage_required && closure_rank <= row.rank {
        match &row.domain {
            Some(d) => certs.iter().find(|c| c.domain.id == *d).cloned(),
            None => None,
        }
    } else {
        None
    }
}

/// ScalarFact.needsClosure: an answer not established without the closure, other than a count the row does not ask
/// exact (a lower bound).
fn scalar_needs_closure(row: &Row, s: &ScalarFact) -> bool {
    !s.exact && (s.kind != AggregateKind::Count || row.question == "exact_count")
}

/// O06 at the row's gate: an answer needing closure is produced exact, with the certificate's id, only under the
/// certificate for the row's domain, when that certificate's domain is the aggregate's and no member is uncertain (an
/// uncertain member reads its reason); without it the row reads uncertain with its `unknown` reason.
pub fn aggregate_at(
    row: &Row,
    closure_rank: usize,
    certs: &[Certificate],
    group: &Group,
    kind: AggregateKind,
    domain: &DomainRef,
) -> Gated<ScalarFact> {
    let s = ops::aggregate(group, kind, domain);
    if !scalar_needs_closure(row, &s) {
        return Gated::Produced(s);
    }
    match cert_for(row, closure_rank, certs) {
        Some(c) => {
            if c.domain != *domain {
                return Gated::Uncertain(row_unknown(row));
            }
            match group.members.facts.iter().find(|f| f.status == Status::Uncertain) {
                Some(f) => Gated::Uncertain(f.reason.unwrap_or(row_unknown(row))),
                None => {
                    let mut t = s.clone();
                    t.exact = true;
                    t.certificate = Some(c.id.clone());
                    Gated::Produced(t)
                }
            }
        }
        None => Gated::Uncertain(row_unknown(row)),
    }
}

/// Selection.needsClosure: an empty selection, or a unique row.
fn selection_needs_closure(policy: ChoosePolicy, s: &Selection) -> bool {
    s.kind == SelectionKind::Empty || (policy == ChoosePolicy::Unique && s.kind == SelectionKind::Row)
}

/// O07 at the row's gate: a unique row or an empty selection is produced only under the certificate for the row's
/// domain; without it the row reads uncertain with its `unknown` reason.
pub fn choose_at(
    row: &Row,
    closure_rank: usize,
    certs: &[Certificate],
    group: &OrderedGroup,
    policy: ChoosePolicy,
) -> Gated<Selection> {
    let s = ops::choose(group, policy);
    if selection_needs_closure(policy, &s) {
        match cert_for(row, closure_rank, certs) {
            Some(_) => Gated::Produced(s),
            None => Gated::Uncertain(row_unknown(row)),
        }
    } else {
        Gated::Produced(s)
    }
}

/// domainCloses: the worklist completed without a pending or cap-truncated frontier, at least one observation, and no
/// observation or probe unresolved.
pub fn domain_closes(observations: &Relation, probes: &Relation, worklist: &Worklist) -> bool {
    worklist.pending.is_empty()
        && !worklist.truncated
        && !observations.facts.is_empty()
        && observations.facts.iter().all(|f| f.status != Status::Uncertain)
        && probes.facts.iter().all(|f| f.status != Status::Uncertain)
}

/// O10 at the row's gate: a certificate exists only when the domain closes and the row names its domain; it is the
/// operator's, with the row's domain as its id and domain, the row's first policy ref (or "") as its options and the
/// row's cap as its caps. Otherwise none exists: a truncated worklist reads `bound_exhausted`, any other failure the
/// row's `unknown` reason.
pub fn domain_close_at(
    row: &Row,
    inventory: &InventoryRef,
    observations: &Relation,
    probes: &Relation,
    worklist: &Worklist,
) -> Gated<Certificate> {
    let d: &String = match &row.domain {
        Some(d) => d,
        None => return Gated::Uncertain(row_unknown(row)),
    };
    if !domain_closes(observations, probes, worklist) {
        let why = if worklist.truncated { Reason::BoundExhausted } else { row_unknown(row) };
        return Gated::Uncertain(why);
    }
    let mut c = ops::domain_close(inventory, observations, probes, worklist);
    c.id = d.clone();
    c.options_ref = match json::get(&row.columns, "policy_refs") {
        Some(Value::Arr(a)) => match a.first() {
            Some(Value::Str(s)) => s.clone(),
            _ => String::new(),
        },
        _ => String::new(),
    };
    c.domain = DomainRef { id: d.clone() };
    c.caps = match &row.cap {
        Some(n) => vec![n.clone()],
        None => Vec::new(),
    };
    Gated::Produced(c)
}

/// O11 at the row's gate: under the certificate for the row's domain, the operator; without it, every candidate reads
/// uncertain with the row's `unknown` reason, never absent.
pub fn closed_anti_join_at(
    row: &Row,
    closure_rank: usize,
    certs: &[Certificate],
    candidates: &Relation,
    predicate: &JoinPredicate,
) -> Relation {
    match cert_for(row, closure_rank, certs) {
        Some(c) => ops::closed_anti_join(candidates, &c, predicate),
        None => Relation {
            facts: candidates.facts.iter().map(|f| ops::uncertain_of(row_unknown(row), f)).collect(),
            order: candidates.order,
        },
    }
}
