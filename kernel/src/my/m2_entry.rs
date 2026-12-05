//! The maker of my.m2_entry: one fact for each item of `mysql_user`, `index` its place counted from 0, where the
//! submission is admitted and `mysql_user` is a list; none otherwise (my.m2_doc's `mysql_user_read` says which). An
//! item that is no object is still one fact at its place, its `m2e_entry_sent` saying what it is, every text and
//! number of it null and every `_sent` of its keys `not_sent`. `host` and `host_wild` are of the item's `Host`,
//! `m2e_hs` of its `has_secondary_password`; `m2e_wild`, `m2e_wild_sent`, `m2e_wildlist` and `m2e_duallist` are of
//! `declared_policy` and the same on every fact of the document.

use super::{admitted, item_values, known};
use crate::trunk::step::{Handed, Made, Returned, Status};

const KIND: &str = "my.m2_entry";

const OPERANDS: [&str; 22] = [
    "index",
    "user",
    "user_sent",
    "host_sent",
    "fla_sent",
    "plt_sent",
    "pl_sent",
    "m2e_entry_sent",
    "m2e_other_keys",
    "m2e_locked_sent",
    "m2e_plugin_sent",
    "m2e_hs_sent",
    "m2e_anon",
    "m2e_anon_sent",
    "user_len",
    "host",
    "host_wild",
    "m2e_wild",
    "m2e_wild_sent",
    "m2e_wildlist",
    "m2e_hs",
    "m2e_duallist",
];

pub fn make(given: &Handed) -> Returned {
    known(given.kinds, KIND, &OPERANDS)?;
    let doc = match admitted(given.input)? {
        Some(d) => d,
        None => return Ok(Vec::new()),
    };
    let items = match doc.get(0, "mysql_user").and_then(|v| doc.items(v)) {
        Some(a) => a,
        None => return Ok(Vec::new()),
    };
    items
        .iter()
        .enumerate()
        .map(|(i, at)| {
            Ok(Made { kind: KIND.to_string(), status: Status::Known, values: item_values(&doc, i, *at, true)? })
        })
        .collect()
}
