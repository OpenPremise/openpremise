//! stdhttp.in_n1_m, the command-method block's derived kind: one fact for each stdhttp.command_method fact (its
//! member that fact's id), and, for the handler class C of each declared app object with no command method, one
//! state fact. By the derived kinds list's joins (derived.rs): `class`, `command`, `form`, `decorators` and
//! `body_form` the member's own operands; `isc` a MEMBERSHIP of declared_app by class_definition through
//! handler_class.definition; `isd` a MEMBERSHIP of declared_app by func (the member's `called`); `nb` a COPY of
//! command_binding_count.n by class. `ra`, `ct` (kinds no unit makes) and `fsm`, `fsc` (T-FRAMEWORK-SCOPE, handed
//! empty "until the scope is answered") are null; `mas`, `mgn` the method's own def's syn.definition is_async,
//! is_generator (derived.rs `method_def_key`, then `def_flag`): the definition at the member's own path and node; for
//! an alias, the one def whose name is its alias_of and whose bound_in is the opens of the handler class's
//! definition, read only where the count of bindings of that name in that scope is known and is one (else null);
//! for a method the release gives, null; null also where the definition fact is not one, not known or its field
//! withheld. The state fact's `part` is `empty` where C's count of `do_*`
//! bindings is 0 and C's handler_class fact is known; null otherwise. Stops: those of the folder (mod.rs).

use super::derived::{self, Doc, text};
use super::finish;
use crate::json::Value;
use crate::trunk::step::{Handed, Returned};

pub const KIND: &str = "stdhttp.in_n1_m";
const CM: &str = "stdhttp.command_method";
const CBC: &str = "stdhttp.command_binding_count";

pub fn make(given: &Handed) -> Returned {
    let doc = Doc::new(given)?;
    let mut drafts = Vec::new();
    let func_short = doc.decl_short("func")?;
    for f in doc.of(CM) {
        let class = doc.get(f, "class")?;
        let key = doc.method_def_key(f)?;
        drafts.push(derived::row(&doc, KIND, doc.id(f)?, vec![
            ("class", class.clone()),
            ("command", doc.get(f, "command")?),
            ("isc", doc.isc(&class)?),
            ("form", doc.get(f, "form")?),
            ("decorators", doc.get(f, "decorators")?),
            ("body_form", doc.get(f, "body_form")?),
            ("isd", doc.member(derived::DA, &[("func", doc.get(f, "called")?)], func_short)?),
            ("nb", doc.copy(CBC, "n", &[("class", class)])?),
            ("mas", doc.def_flag("is_async", &key)?),
            ("mgn", doc.def_flag("is_generator", &key)?),
            ("part", text("member")),
        ])?);
    }
    for c in doc.classes()? {
        let cid = doc.id(c)?;
        let mut has = false;
        for f in doc.of(CM) {
            if doc.get(f, "class")?.as_str() == Some(cid.as_str()) {
                has = true;
            }
        }
        if has {
            continue;
        }
        let n = doc.copy(CBC, "n", &[("class", Value::Str(cid.clone()))])?;
        let empty = matches!(&n, Value::Int(t) if t == "0") && !doc.withheld_whole(c)? && !doc.member_unread(CM, "class", &cid)?;
        drafts.push(derived::state(&doc, KIND, &cid, empty.then_some("empty"))?);
    }
    // the applications this block has no key for: one state fact each, `part` null
    drafts.extend(derived::unkeyed_states(&doc, KIND, "class_definition")?);
    finish(doc.facts.kinds, drafts)
}
