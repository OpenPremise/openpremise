//! F-CNT, stdhttp.exempt_branch_count: for each D, the count of its pre-guard F5s whose `body_end_form` is
//! `simple_statements_last_a_return_or_raise` and whose branch answer path is `clear`. Null where a pre-guard F5's
//! walk is `through_unread` (a null `body_end_form` among them), where VAR is not known, or, under the join's own
//! gap, where the guard's index is not known. Zero where D has no pre-guard F5. No trunk kind of paths is read, and
//! no reach is computed. Stops: those of the folder (mod.rs).

use super::branch_answer_path::{self, Ctx};
use super::dispatch_branch;
use super::dispatch_counts::count;
use super::pre_guard_helper;
use super::response_write;
use super::{Facts, finish};
use crate::trunk::step::{Handed, Returned};

pub const KIND: &str = "stdhttp.exempt_branch_count";

pub fn make(given: &Handed) -> Returned {
    let facts = Facts::new(given);
    let mut drafts = Vec::new();
    for d in dispatch_branch::dispatchers(&facts, given)? {
        let bs = dispatch_branch::branches(&facts, &d)?;
        let ws = response_write::writes(&facts, given, &d)?;
        let hs = pre_guard_helper::helpers(&facts, &d)?;
        let over = super::pre_guard_statement::overriding(&facts, given, &d)?.is_some();
        let x = Ctx { d: &d, ws: &ws, hs: &hs, bs: &bs, over };
        let mut n = if d.var_unread || d.var.is_none() || d.index_not_known { None } else { Some(0) };
        for b in bs.iter().filter(|b| b.pre_guard) {
            match branch_answer_path::walk(&facts, &x, b)? {
                Some("through_unread") | None => n = None,
                Some("clear") if b.end_form == Some("simple_statements_last_a_return_or_raise") => n = n.map(|k| k + 1),
                _ => {}
            }
        }
        drafts.push(count(KIND, &d, n));
    }
    finish(facts.kinds, drafts)
}
