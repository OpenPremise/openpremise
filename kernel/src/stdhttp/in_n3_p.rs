//! stdhttp.in_n3_p, the selected-pair block's derived kind: one fact for each stdhttp.selected_pair fact, and, for
//! each declared app's dispatcher D none of whose branches holds a pair, one state fact. `branch`, `command`,
//! `template` and `public_sent` the member's own operands; `bef`, `bentf` and `pre_guard` COPIES of the pair's
//! dispatch_branch (by the branch's id); `bp` a COPY of branch_answer_path.walk by branch; `pub` a MEMBERSHIP of
//! declared_public_route by (method, path_template) = (command, template), short where a public route not withheld
//! whole has either field null or withheld; `ne` a COPY of exempt_branch_count.n by the branch's function. The
//! state fact's `part` is `empty` where D's exempt_branch_count.n is 0; null otherwise. Stops: those of the folder
//! (mod.rs).

use super::derived::{self, BAP, DB, Doc, text};
use super::finish;
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Stop};

pub const KIND: &str = "stdhttp.in_n3_p";
const SP: &str = "stdhttp.selected_pair";
const DPR: &str = "stdhttp.declared_public_route";
const EBC: &str = "stdhttp.exempt_branch_count";

pub fn make(given: &Handed) -> Returned {
    let doc = Doc::new(given)?;
    let mut drafts = Vec::new();
    let all = |_: &Made| -> Result<bool, Stop> { Ok(true) };
    let pub_short = doc.short_fields(DPR, &["method", "path_template"], &all)?;
    for f in doc.of(SP) {
        let br = doc.get(f, "branch")?;
        let bfn = doc.copy(DB, "function", &[("id", br.clone())])?;
        drafts.push(derived::row(&doc, KIND, doc.id(f)?, vec![
            ("branch", br.clone()),
            ("command", doc.get(f, "command")?),
            ("template", doc.get(f, "template")?),
            ("bef", doc.copy(DB, "body_end_form", &[("id", br.clone())])?),
            ("bentf", doc.copy(DB, "body_entry_form", &[("id", br.clone())])?),
            ("bp", doc.copy(BAP, "walk", &[("branch", br.clone())])?),
            ("pub", doc.member(DPR, &[("method", doc.get(f, "command")?), ("path_template", doc.get(f, "template")?)], pub_short)?),
            ("public_sent", doc.get(f, "public_sent")?),
            ("ne", doc.copy(EBC, "n", &[("function", bfn)])?),
            ("pre_guard", doc.copy(DB, "pre_guard", &[("id", br)])?),
            ("part", text("member")),
        ])?);
    }
    for d in doc.dispatchers()? {
        let mut has = false;
        for f in doc.of(SP) {
            if doc.copy(DB, "function", &[("id", doc.get(f, "branch")?)])?.as_str() == Some(d.as_str()) {
                has = true;
            }
        }
        if has {
            continue;
        }
        let n = doc.copy(EBC, "n", &[("function", Value::Str(d.clone()))])?;
        // a selected pair not known is placed by its branch's dispatcher, or, that not told, by none: read as D's
        let mut short = doc.gap_on_kind(SP)?;
        for f in doc.of(SP) {
            if f.status != crate::trunk::step::Status::Known {
                let fun = doc.copy(DB, "function", &[("id", doc.get(f, "branch")?)])?;
                if matches!(fun, Value::Null) || fun.as_str() == Some(d.as_str()) {
                    short = true;
                }
            }
        }
        let ok = matches!(&n, Value::Int(t) if t == "0") && !short;
        drafts.push(derived::state(&doc, KIND, &d, ok.then_some("empty"))?);
    }
    // the applications this block has no key for: one state fact each, `part` null
    drafts.extend(derived::unkeyed_states(&doc, KIND, "dispatcher_definition")?);
    finish(doc.facts.kinds, drafts)
}
