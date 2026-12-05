//! stdhttp.in_n0_s, the release-name block's derived kind: one fact for each stdhttp.release_name_override fact,
//! its `class`, `name` and `owner` the member's own; and, where no such fact stands, one state fact for the handler
//! class C of each declared app object. Its `part` is `empty` where, condition by condition as the paper's line
//! says: no release_name_override fact in the class group; the list whole for C by the class list's paper (no
//! stdhttp.base_unread gap; no handler_class fact withheld whole, nor a gap withholding one whole; no gap on
//! release_name_override; C's handler_class fact known); and every file's syn.file_outcome `accepted` (one or more,
//! none withheld). Null where any of those cannot be seen. Stops: those of the folder (mod.rs).

use super::derived::{self, Doc, HC, text};
use super::finish;
use crate::trunk::step::{Handed, Returned};

pub const KIND: &str = "stdhttp.in_n0_s";
const RN: &str = "stdhttp.release_name_override";
const FO: &str = "syn.file_outcome";
const BASE_UNREAD: &str = "stdhttp.base_unread";

pub fn make(given: &Handed) -> Returned {
    let doc = Doc::new(given)?;
    let mut drafts = Vec::new();
    for f in doc.of(RN) {
        drafts.push(derived::row(&doc, KIND, doc.id(f)?, vec![
            ("class", doc.get(f, "class")?),
            ("name", doc.get(f, "name")?),
            ("owner", doc.get(f, "owner")?),
            ("part", text("member")),
        ])?);
    }
    if doc.of(RN).is_empty() {
        let mut whole = !doc.of(FO).is_empty();
        for f in doc.of(FO) {
            if doc.withheld_whole(f)? || doc.facts.s(f, "outcome")? != Some("accepted") {
                whole = false;
            }
        }
        for h in doc.of(HC) {
            if doc.withheld_whole(h)? {
                whole = false;
            }
        }
        whole = whole && !doc.gap_of_construct(BASE_UNREAD)? && !doc.short_old(HC)? && !doc.gap_on_kind(RN)?;
        for c in doc.classes()? {
            let part = (whole && !doc.withheld_whole(c)?).then_some("empty");
            drafts.push(derived::state(&doc, KIND, &doc.id(c)?, part)?);
        }
    }
    // the applications this block has no key for: one state fact each, `part` null
    drafts.extend(derived::unkeyed_states(&doc, KIND, "class_definition")?);
    finish(doc.facts.kinds, drafts)
}
