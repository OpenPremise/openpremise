//! The maker of pd.tlsp_channel: one fact for each channel pd.tls_channel is made for (mod.rs, `channels`), saying
//! the form of two members of the channel's object that no other kind of the group reads. `chan_kind`, of its
//! `kind`: `application`, `primary_conninfo` or `subscription` as written, `other` for any other value, `unset`
//! where the member is absent or null. `chan_role`, of its `role`: `identifier` where it is a text of a letter or `_`
//! then at most 63 of the letters, digits, `_`, `.` and `-` (ASCII), `other` for any other value, `unset` where the
//! member is absent or null. A declaration that is not one JSON object with no key twice is the plain stop (mod.rs,
//! `Doc::read`).

use super::{made, word, Doc};
use crate::json::{self, Value};
use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.tlsp_channel";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 5] = ["thing", "item", "chan_kind", "chan_role", "channels_declared"];

pub fn make(given: &Handed) -> Returned {
    let p = super::start(given, KIND, &OPERANDS)?;
    let d = Doc::read(p)?;
    let parsed = super::super::handed(&p.clients).map(json::parse_unique);
    let objs: Vec<&[(String, Value)]> = match &parsed {
        Some(Ok(Value::Obj(m))) => match super::given(m, "declared_channels").or_else(|| super::given(m, "channels")) {
            Some(Value::Arr(a)) => a
                .iter()
                .filter_map(|x| match x {
                    Value::Obj(o) => Some(o.as_slice()),
                    _ => None,
                })
                .collect(),
            _ => Vec::new(),
        },
        _ => Vec::new(),
    };
    let mut out = Vec::new();
    for c in &d.channels {
        let o = objs.iter().find(|o| matches!(json::get(o, "name"), Some(Value::Str(n)) if *n == c.name));
        let o = match o {
            Some(o) => *o,
            None => continue,
        };
        let kind = match super::given(o, "kind") {
            None => "unset",
            Some(Value::Str(t)) => match t.as_str() {
                "application" => "application",
                "primary_conninfo" => "primary_conninfo",
                "subscription" => "subscription",
                _ => "other",
            },
            Some(_) => "other",
        };
        let role = match super::given(o, "role") {
            None => "unset",
            Some(Value::Str(t)) if identifier(t) => "identifier",
            Some(_) => "other",
        };
        out.push(made(KIND, vec![word(&c.name), word("self"), word(kind), word(role), word(d.chan_word)]));
    }
    Ok(out)
}

/// A letter or `_`, then at most 63 of the letters, digits, `_`, `.` and `-`, all ASCII.
fn identifier(t: &str) -> bool {
    let b = t.as_bytes();
    !b.is_empty()
        && b.len() <= 64
        && (b[0].is_ascii_alphabetic() || b[0] == b'_')
        && b[1..].iter().all(|c| c.is_ascii_alphanumeric() || matches!(c, b'_' | b'.' | b'-'))
}
