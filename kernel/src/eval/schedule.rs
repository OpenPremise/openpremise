//! The stratum scheduler: valid rows (rows.rs) in run order. First each row's placement: Assure.Vocab.Row.valid's
//! stratum clauses (grammar/Vocab.lean:217-229) in its order, so an operator OPERATORS.json marks closure_stratum,
//! and a row with coverage_required true (STRATA.json's note: absence rows run only at the closure stratum or later),
//! placed in a stratum before the closure stratum is a load-time refusal. Then the order: STRATA.json rank (S-5, the
//! file's order), then `priority`, then `source_order`, both ascending; rows equal on all three keep the order they
//! were read in. Within a stratum a row that reads a fact kind (`input_kind`) another row of that stratum writes
//! (`emit`) runs after it: of the rows with nothing left to wait for, the first in that order runs next, and a cycle
//! among those edges is a load-time refusal naming the rows on it. Each row carries its own `cap` (rows.rs, as
//! written) into the schedule unchanged. A pure function of the rows: same rows in, same order out.

use std::cmp::Ordering;

use super::rows::{int_cmp, Row};
use super::vocab::Vocab;
use super::{Named, Refusal};

/// The rows in the order they run.
#[derive(Clone)] pub struct Schedule {
    pub rows: Vec<Row>,
}

fn named(r: &Row) -> Named {
    Named { position: r.position, rule_id: Some(r.rule_id.clone()) }
}

/// Stratum rank, then priority, then source_order; then the place the row was read in (a stable order).
fn key_cmp(a: &Row, b: &Row) -> Ordering {
    a.rank
        .cmp(&b.rank)
        .then_with(|| int_cmp(&a.priority, &b.priority))
        .then_with(|| int_cmp(&a.source_order, &b.source_order))
        .then_with(|| a.position.cmp(&b.position))
}

pub fn schedule(vocab: &Vocab, rows: Vec<Row>) -> Result<Schedule, Refusal> {
    for r in &rows {
        let op = match vocab.operator(&r.operation) {
            Some(o) => o,
            None => panic!("eval: a row was admitted without an operator"),
        };
        if op.closure_stratum && r.rank < vocab.closure_rank {
            return Err(Refusal::row(
                r.position,
                Some(r.rule_id.clone()),
                Some("phase"),
                format!("operation {} runs only at the closure stratum or later, and phase {} is before it", r.operation, r.phase),
            ));
        }
        if r.coverage_required && r.rank < vocab.closure_rank {
            return Err(Refusal::row(
                r.position,
                Some(r.rule_id.clone()),
                Some("phase"),
                format!("a row with coverage_required true runs only at the closure stratum or later, and phase {} is before it", r.phase),
            ));
        }
    }
    let mut rows = rows;
    rows.sort_by(key_cmp);
    let mut strata: Vec<Vec<Row>> = Vec::new();
    for r in rows {
        match strata.last_mut() {
            Some(s) if s[0].rank == r.rank => s.push(r),
            _ => strata.push(vec![r]),
        }
    }
    let mut out = Vec::new();
    for s in strata {
        out.extend(within(s)?);
    }
    Ok(Schedule { rows: out })
}

/// One stratum's rows, given in key order, in run order.
fn within(rows: Vec<Row>) -> Result<Vec<Row>, Refusal> {
    let n = rows.len();
    // feeds[a]: the other rows of the stratum that read the fact kind row a emits
    let feeds: Vec<Vec<usize>> = (0..n)
        .map(|a| (0..n).filter(|&b| b != a && rows[b].input_kind.iter().any(|k| *k == rows[a].emit)).collect())
        .collect();
    let mut waiting = vec![0usize; n];
    for f in &feeds {
        for &b in f {
            waiting[b] += 1;
        }
    }
    let mut done = vec![false; n];
    let mut order = Vec::with_capacity(n);
    while let Some(next) = (0..n).find(|&i| !done[i] && waiting[i] == 0) {
        done[next] = true;
        order.push(next);
        for &b in &feeds[next] {
            waiting[b] -= 1;
        }
    }
    if order.len() < n {
        // every row left waits on another row left, so they hold a cycle; the rows on one are those that reach
        // themselves through the edges among the rows left
        let mut cycle: Vec<usize> = (0..n).filter(|&v| !done[v] && reaches_itself(&feeds, &done, v)).collect();
        cycle.sort_by(|&a, &b| rows[a].rule_id.cmp(&rows[b].rule_id).then_with(|| rows[a].position.cmp(&rows[b].position)));
        return Err(Refusal {
            rows: cycle.iter().map(|&i| named(&rows[i])).collect(),
            column: Some("input_kind".to_string()),
            why: format!(
                "these rows of stratum {} read, in a cycle, the fact kinds each other emits, so no order runs each after the rows it reads",
                rows[0].phase
            ),
        });
    }
    let mut slots: Vec<Option<Row>> = rows.into_iter().map(Some).collect();
    Ok(order.into_iter().filter_map(|i| slots[i].take()).collect())
}

/// Whether row v reaches itself through one or more edges among the rows not yet run.
fn reaches_itself(feeds: &[Vec<usize>], done: &[bool], v: usize) -> bool {
    let mut seen = vec![false; feeds.len()];
    let mut todo: Vec<usize> = feeds[v].iter().copied().filter(|&b| !done[b]).collect();
    while let Some(x) = todo.pop() {
        if x == v {
            return true;
        }
        if seen[x] {
            continue;
        }
        seen[x] = true;
        todo.extend(feeds[x].iter().copied().filter(|&b| !done[b]));
    }
    false
}
