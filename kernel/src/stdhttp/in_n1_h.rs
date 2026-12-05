//! stdhttp.in_n1_h, the request-path hook block's derived kind: one fact for each stdhttp.request_path_override
//! fact, and, for the handler class C of each declared app object with no override, one state fact. `class` and
//! `hook` the member's own operands; `sr` a COPY of the trunk's syn.control_reach.passed_on_every_normal_path by the
//! member's `super_call_reach` (the control-reach fact's id); `has`, `hgn` the hook's own def's syn.definition
//! is_async, is_generator by the member's own path and node (derived.rs `def_flag`: null where not one definition
//! fact agrees, it is not known or its field is withheld). The state fact's `part` is `empty` where C's
//! handler_class fact is known, no gap of construct stdhttp.base_unread withholds C and no gap withholds a
//! request_path_override fact; null otherwise. Stops: those of the folder (mod.rs).

use super::derived::{self, Doc, text};
use super::finish;
use crate::trunk::step::{Handed, Returned};

pub const KIND: &str = "stdhttp.in_n1_h";
const RP: &str = "stdhttp.request_path_override";

pub fn make(given: &Handed) -> Returned {
    let doc = Doc::new(given)?;
    let mut drafts = Vec::new();
    for f in doc.of(RP) {
        drafts.push(derived::row(&doc, KIND, doc.id(f)?, vec![
            ("class", doc.get(f, "class")?),
            ("hook", doc.get(f, "hook")?),
            ("sr", doc.copy("syn.control_reach", "passed_on_every_normal_path", &[("id", doc.get(f, "super_call_reach")?)])?),
            ("has", doc.def_flag("is_async", &[("path", doc.get(f, "path")?), ("node", doc.get(f, "node")?)])?),
            ("hgn", doc.def_flag("is_generator", &[("path", doc.get(f, "path")?), ("node", doc.get(f, "node")?)])?),
            ("part", text("member")),
        ])?);
    }
    for c in doc.classes()? {
        let cid = doc.id(c)?;
        let mut has = false;
        for f in doc.of(RP) {
            if doc.get(f, "class")?.as_str() == Some(cid.as_str()) {
                has = true;
            }
        }
        if has {
            continue;
        }
        let ok = !doc.gap_of_construct_on("stdhttp.base_unread", &cid)? && !doc.withheld_whole(c)? && !doc.gap_on_kind(RP)?;
        drafts.push(derived::state(&doc, KIND, &cid, ok.then_some("empty"))?);
    }
    // the applications this block has no key for: one state fact each, `part` null
    drafts.extend(derived::unkeyed_states(&doc, KIND, "class_definition")?);
    finish(doc.facts.kinds, drafts)
}
