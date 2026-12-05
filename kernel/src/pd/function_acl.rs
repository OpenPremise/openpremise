//! The maker of pd.function_acl: one fact an item of the one definer's `proacl`, only where its list is `listed`
//! (mod.rs, `access_list`, by THE ACCESS ITEM's GRAMMAR). `index` the item's place (0 first); `grantee` the item's
//! grantee, a quoted name its inside, THE EMPTY TEXT for the item with no grantee; `execute` whether its privilege
//! letters hold `X`; `to_all`, never null, whether the item has no grantee: every account (false on every named
//! grantee, a quoted `"PUBLIC"` among them). Made from the snapshot alone, as pd.sd_membership is.

use crate::json::Value;
use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.function_acl";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 4] = ["index", "grantee", "execute", "to_all"];

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &OPERANDS)?;
    let p = super::input(given.input)?;
    let snap = super::snapshot(p);
    let (_, definer) = super::function(snap.as_deref());
    let items = match definer {
        Some(d) => match super::access_list(crate::json::get(d, "proacl")) {
            ("listed", items) => items,
            _ => Vec::new(),
        },
        None => Vec::new(),
    };
    Ok(items
        .into_iter()
        .enumerate()
        .map(|(i, it)| {
            super::made(
                KIND,
                vec![Value::Int(i.to_string()), super::word(&it.grantee), Value::Bool(it.letters.contains('X')), Value::Bool(it.to_all)],
            )
        })
        .collect())
}
