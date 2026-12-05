//! F5b, stdhttp.dispatch_branch_literal: one fact for each string constant an F5 of a closed test form compares VAR
//! with, at the Constant node, in source order within the test; none for a test of form `other`. Read from the F5
//! reading of dispatch_branch.rs and the trunk's syn.literal. Stops: those of the folder (mod.rs).

use super::dispatch_branch::{self, Form, LITERAL_KIND};
use super::{Draft, Facts, Place, finish, int, str_v};
use crate::trunk::step::{Handed, Returned, Stop};

pub fn make(given: &Handed) -> Returned {
    let _ = dispatch_branch::py(given)?;
    let facts = Facts::new(given);
    let mut drafts = Vec::new();
    for d in dispatch_branch::dispatchers(&facts, given)? {
        for b in dispatch_branch::branches(&facts, &d)? {
            if b.form == Form::Other {
                continue;
            }
            for (k, n) in b.lits.iter().enumerate() {
                let lit = d.ix.of(*n, "syn.literal").ok_or(Stop)?;
                let value = facts.s(lit, "value_str")?.ok_or(Stop)?;
                let mut values = Place::of(&facts, lit)?.values();
                values.extend([("branch", str_v(&b.id)), ("index", int(k as i64)), ("value", str_v(value))]);
                drafts.push(Draft::known(LITERAL_KIND, values));
            }
        }
    }
    finish(facts.kinds, drafts)
}
