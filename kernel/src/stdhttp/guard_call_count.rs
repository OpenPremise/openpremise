//! F-CNT, stdhttp.guard_call_count: for each D, the count of the calls of its own nodes the method-call join
//! resolves to G. Null where a call on `self.<m>` has no single target by the join (its fact not known); with no
//! guard call, zero where every call of D's own nodes is read (a known F7, a join fact resolved true or false, a
//! TERM b chain) and null where one is not. Stops: those of the folder (mod.rs).

use super::dispatch_branch;
use super::dispatch_counts::{count, guard_count};
use super::{Facts, finish};
use crate::trunk::step::{Handed, Returned};

pub const KIND: &str = "stdhttp.guard_call_count";

pub fn make(given: &Handed) -> Returned {
    let facts = Facts::new(given);
    let mut drafts = Vec::new();
    for d in dispatch_branch::dispatchers(&facts, given)? {
        let n = guard_count(&facts, given, &d)?;
        drafts.push(count(KIND, &d, n));
    }
    finish(facts.kinds, drafts)
}
