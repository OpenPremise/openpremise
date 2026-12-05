//! F-SEL, stdhttp.selected_pair: one fact per pair a pre-guard F5 selects: for `eq`, `in_literal` and `or_of` each
//! F5b literal with every command of C's F2 set (the distinct `command` of the class list's stdhttp.command_method
//! facts whose `class` is C's handler_class fact); for `and_command` each literal with the `and`'s command; none for
//! `prefix`, `suffix` or `other`. Two literals of one text give one fact. `public_sent`: whether the declaration as
//! the check accepted it holds the member `public_routes`. Where the F2 set is not whole (a gap on C's handler_class
//! fact, or the construct `command-method-set-on-instance`), no pair of a branch of form eq, in_literal or or_of is
//! written. Stops: those of the folder (mod.rs).

use std::collections::BTreeSet;

use super::dispatch_branch::{self, Branch, Disp, Form};
use super::{Draft, Facts, finish, str_v};
use crate::json::{self, Value};
use crate::trunk::step::{Handed, Returned, Status, Stop};

pub const KIND: &str = "stdhttp.selected_pair";

/// `public_sent`'s word: whether the declaration as the check accepted it holds the member `public_routes`.
pub(super) fn sent(given: &Handed) -> Result<&'static str, Stop> {
    let p = dispatch_branch::py(given)?;
    let decl = super::declaration(p)?;
    Ok(if json::get(&decl, "public_routes").is_some() { "sent" } else { "not_sent" })
}

/// The pairs (command, template) F-SEL writes for one pre-guard F5 of D, in order; None where it writes none for
/// the branch's form (prefix, suffix, other; or eq, in_literal, or_of where C's F2 set is not whole). The one reading
/// of the pairs, which this kind's maker writes and the reach's walk reads (F-GREACH's e2), so that the walk need not
/// wait on the facts of a later step.
pub(super) fn pairs(facts: &Facts, d: &Disp, b: &Branch) -> Result<Option<BTreeSet<(String, String)>>, Stop> {
    let gk = super::gap_kind(facts.kinds)?;
    {
        let mut f2 = BTreeSet::new();
        let mut whole = d.hc_id.is_some();
        if let Some(hc) = &d.hc_id {
            for m in facts.of("stdhttp.command_method") {
                if facts.s(m, "class")? == Some(hc.as_str()) && m.status == Status::Known {
                    if let Some(c) = facts.s(m, "command")? {
                        f2.insert(c.to_string());
                    }
                }
            }
            for g in facts.of(gk) {
                let on_class = facts.s(g, "withholds_fact")? == Some(hc.as_str());
                let on_app = facts.s(g, "construct")?.is_some_and(|c| c.ends_with("command_method_set_on_instance"))
                    && facts.s(g, "withholds_fact")? == Some(d.app_id.as_str());
                if on_class || on_app {
                    whole = false;
                }
            }
        }
        let commands: Vec<String> = match &b.form {
            Form::Eq | Form::InLiteral | Form::OrOf => {
                if !whole {
                    return Ok(None);
                }
                f2.iter().cloned().collect()
            }
            Form::AndCommand(m) => vec![m.clone()],
            _ => return Ok(None),
        };
        let mut pairs = BTreeSet::new();
        for n in &b.lits {
            let lit = d.ix.of(*n, "syn.literal").ok_or(Stop)?;
            let t = facts.s(lit, "value_str")?.ok_or(Stop)?.to_string();
            for c in &commands {
                pairs.insert((c.clone(), t.clone()));
            }
        }
        Ok(Some(pairs))
    }
}

pub fn make(given: &Handed) -> Returned {
    let facts = Facts::new(given);
    let sent = sent(given)?;
    let mut drafts = Vec::new();
    for d in dispatch_branch::dispatchers(&facts, given)? {
        for b in dispatch_branch::branches(&facts, &d)? {
            if !b.pre_guard {
                continue;
            }
            let Some(pairs) = pairs(&facts, &d, &b)? else { continue };
            for (c, t) in pairs {
                drafts.push(Draft::known(
                    KIND,
                    vec![("branch", str_v(&b.id)), ("command", str_v(&c)), ("template", Value::Str(t)), ("public_sent", str_v(sent))],
                ));
            }
        }
    }
    finish(facts.kinds, drafts)
}
