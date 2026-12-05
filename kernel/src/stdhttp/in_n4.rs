//! stdhttp.in_n4, the guard block's derived kind: one fact for each stdhttp.declared_guard fact; no state fact.
//! `pointer` and `key_given` the member's own operands; `fb` to `esf` (the paper's SHAPE copies) each a COPY of the
//! guard_shape operand by the member's `resolved_definition` -> guard_shape.definition; `gn` a COPY of
//! guard_statement_count.n by the same key; `gdc` a COPY of the trunk's syn.definition decorators, and `gas`, `ggn`
//! its is_async and is_generator under the one rule of every such copy (derived.rs `def_flag`), by
//! `resolved_definition` -> syn.definition.id. `gct` (a kind no unit makes) is null;
//! `gbc` the binding count by `resolved_definition` (derived.rs `binding_count`: syn.binding_count's `count` by
//! the definition's `bound_in` and `name`; for G "in its scope" the key alone); `das`, `dgn` the dispatcher's def's
//! syn.definition is_async, is_generator, the same on every member: by the ONE declared app of the word `app`, its
//! `dispatcher_definition` -> id (derived.rs `one_dispatcher`, then `def_flag`: null where that app is not one or its
//! field is null or withheld, and where the definition fact is not one, not known or its field withheld). Stops: those of the folder (mod.rs).

use super::derived::{self, Doc};
use super::finish;
use crate::trunk::step::{Handed, Returned};

pub const KIND: &str = "stdhttp.in_n4";
const DG: &str = "stdhttp.declared_guard";
const GS: &str = "stdhttp.guard_shape";
const GSC: &str = "stdhttp.guard_statement_count";
const SHAPE: &[(&str, &str)] = &[
    ("fb", "form_b"),
    ("cr", "carrier_read"),
    ("dflt", "read_default"),
    ("rcv", "read_receiver"),
    ("bfr", "before_read"),
    ("vu", "value_used_before_test"),
    ("ft", "first_test"),
    ("tpf", "test_place_form"),
    ("rl", "raise_leaves"),
    ("tbf", "test_body_form"),
    ("btw", "between"),
    ("fte", "first_test_on_empty"),
    ("esf", "entry_shape_form"),
];

pub fn make(given: &Handed) -> Returned {
    let doc = Doc::new(given)?;
    let mut drafts = Vec::new();
    let disp = doc.one_dispatcher()?;
    for f in doc.of(DG) {
        let rd = doc.get(f, "resolved_definition")?;
        let mut vals = vec![("pointer", doc.get(f, "pointer")?), ("key_given", doc.get(f, "key_given")?)];
        for (o, bo) in SHAPE {
            vals.push((o, doc.copy(GS, bo, &[("definition", rd.clone())])?));
        }
        vals.push(("gbc", doc.binding_count(&rd, None)?));
        vals.push(("gdc", doc.copy("syn.definition", "decorators", &[("id", rd.clone())])?));
        vals.push(("gas", doc.def_flag("is_async", &[("id", rd.clone())])?));
        vals.push(("ggn", doc.def_flag("is_generator", &[("id", rd.clone())])?));
        vals.push(("gn", doc.copy(GSC, "n", &[("definition", rd)])?));
        vals.push(("das", doc.def_flag("is_async", &[("id", disp.clone())])?));
        vals.push(("dgn", doc.def_flag("is_generator", &[("id", disp.clone())])?));
        drafts.push(derived::row(&doc, KIND, doc.id(f)?, vals)?);
    }
    finish(doc.facts.kinds, drafts)
}
