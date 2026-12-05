//! stdhttp.in_n2_g, the guard-call block's derived kind, read from the method-call join: one member a call that
//! has a known stdhttp.method_call_join fact (grouped by call: two qualifier classes of one call are one member,
//! and an operand they disagree on is null); a join fact not known is no member. `call` the call;
//! `isg` a MEMBERSHIP of declared_guard by the join's `target` (some where `resolved` is true and the target is a
//! declared guard's resolved_definition; null where `resolved` is not one value or the guards' list is short; none
//! otherwise); `isd` a MEMBERSHIP of declared_app by the join's `function`; `gc`, `ecr` and `drc` COPIES of the
//! dispatcher's three counts by that function (`ecr` and `drc` null where a gap withholds the count); `rch` and
//! `olef` COPIES of guard_call_reach by call; `he`, `fe` and `wm` COPIES of call_enclosure by call; `ddc` a COPY
//! of the trunk's syn.definition decorators by the function's id, and `das`, `dgn` its is_async, is_generator by the
//! same key under the one rule of every such copy (derived.rs `def_flag`); `isc` a MEMBERSHIP of declared_app by
//! class_definition through the qualifier's handler_class.definition. `dct` (a kind no unit makes) is null; `dbc`
//! the binding count (derived.rs `binding_count`, by the definition's `bound_in` and `name`, held also by D's
//! `bound_in` equal to C's `opens`, else withheld). `part`
//! is `member` on every member's fact. THE STATE FACT: one for each declared app's dispatcher D, written only
//! where no member of the block is a call of D (no known join fact's `function` is D; members that are calls
//! outside D do not count), its member `state:` and D's id, every other operand null; its `part` is `empty` where
//! D's guard_call_count.n is known (not withheld) and zero and no join fact not known has its call in D (its
//! `function` D, or null: counted as in D); null otherwise. Stops: those of the folder (mod.rs).

use std::collections::BTreeMap;

use super::derived::{self, Doc, MCJ, same, text};
use super::finish;
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

pub const KIND: &str = "stdhttp.in_n2_g";
const DG: &str = "stdhttp.declared_guard";
const GCC: &str = "stdhttp.guard_call_count";
const GCR: &str = "stdhttp.guard_call_reach";
const CE: &str = "stdhttp.call_enclosure";
const ECR: &str = "stdhttp.dispatcher_error_call_and_raise_count";
const DRC: &str = "stdhttp.dispatcher_repository_call_count";

pub fn make(given: &Handed) -> Returned {
    let doc = Doc::new(given)?;
    let mut drafts = Vec::new();
    let mut bycall: BTreeMap<String, Vec<&Made>> = BTreeMap::new();
    for j in doc.of(MCJ) {
        if j.status != Status::Known {
            continue;
        }
        let Some(c) = doc.get_s(j, "call")? else { continue };
        bycall.entry(c).or_default().push(*j);
    }
    let opens = doc.class_opens()?;
    let all = |_: &Made| -> Result<bool, Stop> { Ok(true) };
    let gdefs_short = doc.short_old(DG)? || doc.short_fields(DG, &["resolved_definition"], &all)?;
    let mut gdefs = Vec::new();
    for g in doc.of(DG) {
        if let Some(d) = doc.get_s(g, "resolved_definition")? {
            gdefs.push(d);
        }
    }
    for (c, js) in &bycall {
        let one = |o: &str| -> Result<Value, Stop> {
            let first = doc.get(js[0], o)?;
            for j in &js[1..] {
                if !same(&doc.get(j, o)?, &first) {
                    return Ok(Value::Null);
                }
            }
            Ok(first)
        };
        let (fnv, res, tgt, qc) = (one("function")?, one("resolved")?, one("target")?, one("qualifier_class")?);
        let isg = match res {
            Value::Bool(true) if tgt.as_str().is_some_and(|t| gdefs.iter().any(|g| g == t)) => derived::text("some"),
            Value::Bool(_) if gdefs_short => Value::Null,
            Value::Bool(_) => derived::text("none"),
            _ => Value::Null,
        };
        let cv = Value::Str(c.clone());
        let by_fn = |k: &str| -> Result<Value, Stop> { doc.copy(k, "n", &[("function", fnv.clone())]) };
        drafts.push(derived::row(&doc, KIND, c.clone(), vec![
            ("call", cv.clone()),
            ("isg", isg),
            ("isd", doc.isd(&fnv)?),
            ("gc", by_fn(GCC)?),
            ("rch", doc.copy(GCR, "reach", &[("call", cv.clone())])?),
            ("he", doc.copy(CE, "handler_end", &[("call", cv.clone())])?),
            ("fe", doc.copy(CE, "finally_exit", &[("call", cv.clone())])?),
            ("wm", doc.copy(CE, "with_manager", &[("call", cv.clone())])?),
            ("dbc", doc.binding_count(&fnv, Some(&opens))?),
            ("ddc", doc.copy("syn.definition", "decorators", &[("id", fnv.clone())])?),
            ("das", doc.def_flag("is_async", &[("id", fnv.clone())])?),
            ("dgn", doc.def_flag("is_generator", &[("id", fnv.clone())])?),
            ("isc", doc.isc(&qc)?),
            ("olef", doc.copy(GCR, "own_level_entry_form", &[("call", cv)])?),
            ("ecr", by_fn(ECR)?),
            ("drc", by_fn(DRC)?),
            ("part", text("member")),
        ])?);
    }
    // the state fact: one for each declared dispatcher D of which no member of the block is a call
    let mut member_fns: Vec<String> = Vec::new();
    for j in doc.of(MCJ) {
        if j.status == Status::Known
            && let Some(f) = doc.get_s(j, "function")?
        {
            member_fns.push(f);
        }
    }
    for d in doc.dispatchers()? {
        if member_fns.contains(&d) {
            continue;
        }
        let dv = Value::Str(d.clone());
        let n = doc.copy(GCC, "n", &[("function", dv.clone())])?;
        let zero = matches!(&n, Value::Int(t) if t.parse::<i64>().ok() == Some(0));
        // a join fact not known whose call may be in D: its `function` D, or null (counted as in D)
        let mut hidden = false;
        for j in doc.of(MCJ) {
            if j.status != Status::Known {
                let f = doc.get(j, "function")?;
                if matches!(f, Value::Null) || same(&f, &dv) || f.as_str() == Some("") {
                    hidden = true;
                }
            }
        }
        let hidden = hidden || doc.gap_on_kind(MCJ)?;
        drafts.push(derived::state(&doc, KIND, &d, (zero && !hidden).then_some("empty"))?);
    }
    // the applications this block has no key for: one state fact each, `part` null
    drafts.extend(derived::unkeyed_states(&doc, KIND, "dispatcher_definition")?);
    finish(doc.facts.kinds, drafts)
}
