//! stdhttp.in_n3_b, the exempt branch (n3.b) block's derived kind: one fact for each stdhttp.dispatch_branch fact, and, for each
//! declared app's dispatcher D with no branch fact, one state fact. `function`, `index` and `pre_guard` and `test_form` the
//! member's own operands; `isd` a MEMBERSHIP of declared_app by dispatcher_definition; `bef` and `bentf` COPIES of
//! the branch fact's own body_end_form and body_entry_form (by its id); `bp` a COPY of branch_answer_path.walk by
//! branch. The state fact's `part` is `empty` where D's exempt_branch_count.n is 0 and no gap withholds a dispatch_branch or a branch_answer_path fact; null otherwise. Stops: those of the folder (mod.rs).

use super::derived::{self, BAP, DB, Doc, text};
use super::finish;
use crate::json::Value;
use crate::trunk::step::{Handed, Returned};

pub const KIND: &str = "stdhttp.in_n3_b";

pub fn make(given: &Handed) -> Returned {
    let doc = Doc::new(given)?;
    let mut drafts = Vec::new();
    for f in doc.of(DB) {
        let id = Value::Str(doc.id(f)?);
        let function = doc.get(f, "function")?;
        drafts.push(derived::row(&doc, KIND, doc.id(f)?, vec![
            ("function", function.clone()),
            ("index", doc.get(f, "index")?),
            ("isd", doc.isd(&function)?),
            ("pre_guard", doc.get(f, "pre_guard")?),
            ("bef", doc.copy(DB, "body_end_form", &[("id", id.clone())])?),
            ("bentf", doc.copy(DB, "body_entry_form", &[("id", id.clone())])?),
            ("bp", doc.copy(BAP, "walk", &[("branch", id)])?),
            ("test_form", doc.get(f, "test_form")?),
            ("part", text("member")),
        ])?);
    }
    for d in doc.dispatchers()? {
        let mut has = false;
        for f in doc.of(DB) {
            if doc.get(f, "function")?.as_str() == Some(d.as_str()) {
                has = true;
            }
        }
        if has {
            continue;
        }
        let n = doc.copy("stdhttp.exempt_branch_count", "n", &[("function", Value::Str(d.clone()))])?;
        let ok = matches!(&n, Value::Int(t) if t == "0") && !doc.gap_on_kind(DB)? && !doc.gap_on_kind(BAP)?;
        drafts.push(derived::state(&doc, KIND, &d, ok.then_some("empty"))?);
    }
    // the applications this block has no key for: one state fact each, `part` null
    drafts.extend(derived::unkeyed_states(&doc, KIND, "dispatcher_definition")?);
    finish(doc.facts.kinds, drafts)
}
