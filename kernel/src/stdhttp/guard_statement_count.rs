//! F-CNT, stdhttp.guard_statement_count: one fact for each G (as guard_shape.rs finds it): `n`, the number of G's
//! statements (syn.statement facts of G's own nodes, bodies entered, an inner def or class one statement) that come
//! before the first test T in pre-order, the statements that hold T counted; null where there is no T. Each gap that
//! withholds G's guard_shape carrier_read withholds n as well: one gap fact more, the same construct and place. Where G's guard_shape fact is not known
//! whole (the guard call not read), n is null.
//! Stops: those of the folder (mod.rs).

use super::guard_shape;
use super::{Draft, Facts, finish, str_v};
use crate::json::Value;
use crate::trunk::step::{Handed, Returned};

pub const KIND: &str = "stdhttp.guard_statement_count";

/// The step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let facts = Facts::new(given);
    let mut out = Vec::new();
    let mut gaps = Vec::new();
    for s in guard_shape::shapes(&facts, given, p)? {
        let def = facts.id(s.def)?;
        let n = if s.carrier_gap.is_some() || s.call_gap.is_some() { Value::Null } else { s.n.clone() };
        let d = Draft::known(KIND, vec![("definition", str_v(&def)), ("n", n)]);
        if let Some(w) = &s.carrier_gap {
            gaps.push(guard_shape::field_gap(&facts, w, KIND, super::draft_id(facts.kinds, &d)?, "n")?);
        }
        out.push(d);
    }
    out.extend(gaps);
    finish(facts.kinds, out)
}
