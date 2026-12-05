//! stdhttp.in_n2_s, the statements-before-the-guard block's derived kind: one fact for each
//! stdhttp.pre_guard_statement fact, and, for each declared app's dispatcher D with no such fact, one state fact.
//! `function`, `index`, `at_d_level` and `refusing_end` the member's own operands; `isd` a MEMBERSHIP of declared_app
//! by dispatcher_definition; `bbef`, `bbentf` COPIES of the statement's branch's dispatch_branch operands, `bbp` of
//! branch_answer_path.walk by branch; `w` a MEMBERSHIP of response_write by (function, index), short where a
//! pre_guard_helper fact is withheld whole or a method_call_join fact not known has its call, on the first
//! parameter, in the statement (derived.rs); `xr` a MEMBERSHIP of the trunk's syn.exit by statement and `xk` a COPY of its
//! exit_kind; `wst` the takes_status of T-WRITERS (the release's tables) every write at (function, index) agrees on,
//! each known; `hna`, `hng` over the pre_guard_helper facts at (dispatcher, index), each helper's definition's
//! syn.definition is_async, is_generator; `cnt` a COPY of pre_guard_statement_count.n by function; `pef` the
//! statement's own passed_entry_form; `das`, `dgn` the dispatcher's def's syn.definition is_async, is_generator by
//! the member's `function` -> id, as the guard call's kind makes its two (derived.rs `def_flag`: null where the
//! function is null, not one definition fact agrees, the fact is not known or a gap withholds the field). The state fact's `part` is `empty` where D's pre_guard_statement_count.n is 0;
//! null otherwise. Stops: those of the folder (mod.rs).

use super::derived::{self, BAP, DB, Doc, same, text};
use super::{dispatch_branch, finish, input};
use crate::json::Value;
use crate::trunk::step::{Handed, Returned, Stop};

pub const KIND: &str = "stdhttp.in_n2_s";
const PGS: &str = "stdhttp.pre_guard_statement";
const RW: &str = "stdhttp.response_write";
const PGH: &str = "stdhttp.pre_guard_helper";
const CNT: &str = "stdhttp.pre_guard_statement_count";

pub fn make(given: &Handed) -> Returned {
    let doc = Doc::new(given)?;
    let writers = dispatch_branch::writers(input(given)?)?;
    let helper_unread = doc.helper_unread()?;
    let mut drafts = Vec::new();
    for f in doc.of(PGS) {
        let (fnv, ix, br, stmt) = (doc.get(f, "function")?, doc.get(f, "index")?, doc.get(f, "branch")?, doc.get(f, "statement")?);
        let keyed = !matches!(fnv, Value::Null) && !matches!(ix, Value::Null);
        // wst: the writes at (function, index), each writer's takes_status by T-WRITERS
        let mut wst = Value::Null;
        if keyed {
            let mut ts: Vec<Option<bool>> = Vec::new();
            for h in doc.of(RW) {
                if same(&doc.get(h, "function")?, &fnv) && same(&doc.get(h, "index")?, &ix) {
                    let t = match doc.get_s(h, "writer")? {
                        Some(w) if !doc.withheld_whole(h)? => writers.get(&w).map(|x| x.0),
                        _ => None,
                    };
                    ts.push(t);
                }
            }
            if let Some(Some(first)) = ts.first()
                && ts.iter().all(|t| *t == Some(*first))
            {
                wst = Value::Bool(*first);
            }
        }
        let join_unread = doc.join_unread_at(&stmt, &fnv)?;
        let st_short = helper_unread || join_unread;
        let mut helpers = Vec::new();
        if keyed {
            for h in doc.of(PGH) {
                if same(&doc.get(h, "dispatcher")?, &fnv) && same(&doc.get(h, "index")?, &ix) {
                    helpers.push(*h);
                }
            }
        }
        let hflag = |flag: &str| -> Result<Value, Stop> {
            if !keyed {
                return Ok(Value::Null);
            }
            if helpers.is_empty() {
                return Ok(if helper_unread || join_unread { Value::Null } else { text("none") });
            }
            let mut vals = Vec::new();
            for h in &helpers {
                vals.push(doc.copy("syn.definition", flag, &[("id", doc.get(h, "definition")?)])?);
            }
            if vals.iter().any(|v| matches!(v, Value::Bool(true))) {
                return Ok(text("some"));
            }
            if join_unread || helper_unread {
                return Ok(Value::Null);
            }
            Ok(if vals.iter().all(|v| matches!(v, Value::Bool(false))) { text("none") } else { Value::Null })
        };
        let brk = |o: &str| -> Result<Value, Stop> {
            if matches!(br, Value::Null) { Ok(Value::Null) } else { doc.copy(DB, o, &[("id", br.clone())]) }
        };
        drafts.push(derived::row(&doc, KIND, doc.id(f)?, vec![
            ("function", fnv.clone()),
            ("index", ix.clone()),
            ("isd", doc.isd(&fnv)?),
            ("at_d_level", doc.get(f, "at_d_level")?),
            ("bbef", brk("body_end_form")?),
            ("bbentf", brk("body_entry_form")?),
            ("bbp", doc.copy(BAP, "walk", &[("branch", br.clone())])?),
            ("w", doc.member(RW, &[("function", fnv.clone()), ("index", ix.clone())], st_short)?),
            ("xr", doc.member("syn.exit", &[("statement", stmt.clone())], false)?),
            ("xk", doc.copy("syn.exit", "exit_kind", &[("statement", stmt)])?),
            ("refusing_end", doc.get(f, "refusing_end")?),
            ("wst", wst),
            ("hna", hflag("is_async")?),
            ("hng", hflag("is_generator")?),
            ("cnt", doc.copy(CNT, "n", &[("function", fnv.clone())])?),
            ("pef", doc.copy(PGS, "passed_entry_form", &[("id", Value::Str(doc.id(f)?))])?),
            ("das", doc.def_flag("is_async", &[("id", fnv.clone())])?),
            ("dgn", doc.def_flag("is_generator", &[("id", fnv)])?),
            ("part", text("member")),
        ])?);
    }
    for d in doc.dispatchers()? {
        let mut has = false;
        for f in doc.of(PGS) {
            if doc.get(f, "function")?.as_str() == Some(d.as_str()) {
                has = true;
            }
        }
        if has {
            continue;
        }
        let n = doc.copy(CNT, "n", &[("function", Value::Str(d.clone()))])?;
        let ok = matches!(&n, Value::Int(t) if t == "0") && !doc.member_unread(PGS, "function", &d)?;
        drafts.push(derived::state(&doc, KIND, &d, ok.then_some("empty"))?);
    }
    // the applications this block has no key for: one state fact each, `part` null
    drafts.extend(derived::unkeyed_states(&doc, KIND, "dispatcher_definition")?);
    finish(doc.facts.kinds, drafts)
}
