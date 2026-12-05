//! F-CNT, stdhttp.dispatcher_repository_call_count: for each D, the count of the calls of its own nodes whose
//! method-call join (qualifier class C) is resolved true with a target other than G. Read and not counted: a join
//! resolved false, a known F7, a TERM b chain. Null, with no gap of this maker, where any call's target cannot be
//! told from a repository definition (a join fact not known, no join fact and no other reading, an F7 a gap
//! withholds). Stops: those of the folder (mod.rs).

use super::dispatch_branch;
use super::dispatch_counts::{Read, count, reads};
use super::response_write;
use super::{Facts, finish};
use crate::trunk::step::{Handed, Returned};

pub const KIND: &str = "stdhttp.dispatcher_repository_call_count";

pub fn make(given: &Handed) -> Returned {
    let facts = Facts::new(given);
    let mut drafts = Vec::new();
    for d in dispatch_branch::dispatchers(&facts, given)? {
        let ws = response_write::writes(&facts, given, &d)?;
        let rs = reads(&facts, given, &d, &ws)?;
        let n = if rs.iter().any(|(_, r)| matches!(r, Read::Unread | Read::NotSingle)) {
            None
        } else {
            Some(rs.iter().filter(|(_, r)| *r == Read::Other).count() as i64)
        };
        drafts.push(count(KIND, &d, n));
    }
    finish(facts.kinds, drafts)
}
