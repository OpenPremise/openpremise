//! F-CNT, stdhttp.pre_guard_statement_count: for each D, the count of its F5c facts (its statements before the
//! guard's index); null where D holds no guard call. Stops: those of the folder (mod.rs).

use super::dispatch_branch;
use super::dispatch_counts::count;
use super::{Facts, finish};
use crate::trunk::step::{Handed, Returned};

pub const KIND: &str = "stdhttp.pre_guard_statement_count";

pub fn make(given: &Handed) -> Returned {
    let facts = Facts::new(given);
    let mut drafts = Vec::new();
    for d in dispatch_branch::dispatchers(&facts, given)? {
        let n = d.guard_index.map(|g| d.stmts.iter().filter(|s| s.index < g).count() as i64);
        drafts.push(count(KIND, &d, n));
    }
    finish(facts.kinds, drafts)
}
