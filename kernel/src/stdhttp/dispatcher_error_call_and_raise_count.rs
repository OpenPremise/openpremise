//! F-CNT, stdhttp.dispatcher_error_call_and_raise_count: for each D, the count of the calls of its own nodes on
//! `self.send_error` (whatever their arguments) and of its `raise` statements (taken or not). Null where VAR is not
//! known (the gap `declared-var-unread`); null with the gap `release-method-overridden` (field n, met_by the F9)
//! where C or a read base binds `send_error` and a call of it would be counted. Stops: those of the folder (mod.rs).

use super::dispatch_branch::{self, OVERRIDDEN};
use super::dispatch_counts::count;
use super::response_write;
use super::{Facts, GapOn, Place, finish, gap};
use crate::trunk::step::{Handed, Returned};

pub const KIND: &str = "stdhttp.dispatcher_error_call_and_raise_count";

pub fn make(given: &Handed) -> Returned {
    let facts = Facts::new(given);
    let mut drafts = Vec::new();
    for d in dispatch_branch::dispatchers(&facts, given)? {
        let mut calls = 0;
        for c in d.calls(&facts)? {
            if facts.s(c, "receiver")? == Some("self") && facts.i(c, "parts")? == Some(2) && facts.s(c, "last")? == Some("send_error") {
                calls += 1;
            }
        }
        let raises = d.stmts.iter().filter(|s| s.class == "Raise").count() as i64;
        let f9 = response_write::f9_of(&facts, &d, "send_error")?;
        // the owner search for send_error not told, where the dispatcher calls it: the count is not told
        let not_told = f9.is_none() && calls > 0 && response_write::owner_not_told(&facts, &d, "send_error")?;
        let n = if d.var_unread || not_told || (f9.is_some() && calls > 0) { None } else { Some(calls + raises) };
        let draft = count(KIND, &d, n);
        if not_told && !d.var_unread {
            drafts.push(gap(
                facts.kinds,
                GapOn {
                    construct: super::LISTING_NOT_READ,
                    at: Place::of(&facts, d.d)?,
                    withholds_kind: KIND,
                    withholds_path: crate::json::Value::Str(d.path.clone()),
                    withholds_fact: super::draft_id(facts.kinds, &draft)?,
                    withholds_field: Some("n"),
                    met_by: None,
                    reason: "unread",
                },
            )?);
        }
        if let (Some(f9), true) = (f9, calls > 0 && !d.var_unread) {
            drafts.push(gap(
                facts.kinds,
                GapOn {
                    construct: OVERRIDDEN,
                    at: Place::of(&facts, f9)?,
                    withholds_kind: KIND,
                    withholds_path: crate::json::Value::Null,
                    withholds_fact: super::draft_id(facts.kinds, &draft)?,
                    withholds_field: Some("n"),
                    met_by: Some(("stdhttp.release_name_override", facts.id(f9)?)),
                    reason: "unsupported",
                },
            )?);
        }
        drafts.push(draft);
    }
    finish(facts.kinds, drafts)
}
