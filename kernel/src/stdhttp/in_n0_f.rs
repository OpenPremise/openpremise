//! stdhttp.in_n0_f, the construction block's derived kind: one fact for each stdhttp.server_construction fact; no
//! state fact. `path`, `line` and `col` the member's own operands; `nf` a COPY of construction_count.n by the owner
//! `app` (the paper's literal key). `isc` a MEMBERSHIP of declared_app by class_definition through `hdf`, the
//! definition at the construction's `handler_resolved` binding site (derived.rs `definition_at_site`); null where
//! `hdf` is null (the site not one known binding_in_input site, or the binding no definition's). Stops: those of
//! the folder (mod.rs).

use super::derived::{self, Doc, text};
use super::finish;
use crate::json::Value;
use crate::trunk::step::{Handed, Returned};

pub const KIND: &str = "stdhttp.in_n0_f";
const SC: &str = "stdhttp.server_construction";
const CC: &str = "stdhttp.construction_count";

pub fn make(given: &Handed) -> Returned {
    let doc = Doc::new(given)?;
    let mut drafts = Vec::new();
    for f in doc.of(SC) {
        let isc = match doc.definition_at_site(&doc.get(f, "handler_resolved")?)? {
            Some(hdf) => doc.member(derived::DA, &[("class_definition", Value::Str(hdf))], doc.decl_short("class_definition")?)?,
            None => Value::Null,
        };
        drafts.push(derived::row(&doc, KIND, doc.id(f)?, vec![
            ("path", doc.get(f, "path")?),
            ("line", doc.get(f, "line")?),
            ("col", doc.get(f, "col")?),
            ("isc", isc),
            ("nf", doc.copy(CC, "n", &[("owner", text("app"))])?),
        ])?);
    }
    finish(doc.facts.kinds, drafts)
}
