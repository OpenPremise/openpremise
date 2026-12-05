//! The maker of pd.sd_db_create: one fact an item of the current database's `datacl` (mod.rs, `current_database`)
//! whose privilege letters hold `C`, made only where that list is `given` (mod.rs, `database_acl`: every item a text
//! read by THE ACCESS ITEM's GRAMMAR); no holder fact from a null list, and none is invented. `index`, its identity,
//! is the item's place in the list (0 first), as pd.schema_acl_item's; an item with no `C` makes no fact and keeps its
//! place. `to_all`, never null, whether the item has no grantee: every account. `grantee_held`, as
//! pd.schema_acl_item's: `not_known` where the role list is not read whole; `held` where the item is for every
//! account, or a pd.sd_role fact is written under its unquoted grantee; `absent` otherwise, a quoted grantee among
//! them. `grantee_untr`: `not_known` where the declaration's `untrusted_roles` is not `declared`; `listed` where the
//! item is not for every account and its grantee (a quoted name its inside) is a name of that list; `unlisted`
//! otherwise. `grantee_granted`: `not_known` where the membership list is not read whole (`edges_read` not
//! `complete`); `granted` where the item is not for every account and a read membership row grants its grantee
//! (`roleid`); `not_known` where no read row grants it and a read row's `roleid` is the withheld-value text;
//! `not_granted` otherwise. A grantee that is the withheld-value text is no name: its three words are `not_known`.
//! Neither of those two withheld-value tests is reached from a snapshot today, and each is kept as a second test: THE
//! ACCESS ITEM's GRAMMAR reads no item whose grantee is that text (the list is then `unreadable` and no fact is made),
//! and a membership row whose `roleid` is that text leaves the list not read whole (`edges_read` `row_unreadable`).
//! The grantee's text is read and is not an operand.
//!
//! It reads no file the session's path is read from, so it writes no gap; a declaration that is not one JSON object
//! with no key twice is the plain stop (mod.rs, `read_both`).

use crate::json::Value;
use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.sd_db_create";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 5] = ["index", "to_all", "grantee_held", "grantee_untr", "grantee_granted"];

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &OPERANDS)?;
    let p = super::input(given.input)?;
    let (decl, snap) = super::read_both(p)?;
    let (_, row) = super::current_database(snap.as_deref());
    let (state, items) = super::database_acl(row);
    if state != "given" {
        return Ok(Vec::new());
    }
    let (roles_read, role_names) = super::role_list(snap.as_deref());
    let (untr_state, untr) = super::untrusted(&decl);
    let (edges_read, granted) = super::memberships(snap.as_deref());
    let w = super::word;
    let mut made = Vec::new();
    for (i, it) in items.iter().enumerate() {
        if !it.letters.contains('C') {
            continue;
        }
        // a grantee that is the withheld-value text is no name: each word that needs the name is not known
        let no_name = !it.to_all && super::withheld(&it.grantee);
        let held = if roles_read != "complete" || no_name {
            "not_known"
        } else if it.to_all || (!it.quoted && role_names.contains(&it.grantee.as_str())) {
            "held"
        } else {
            "absent"
        };
        let untr_word = if untr_state != "declared" || no_name {
            "not_known"
        } else if !it.to_all && untr.contains(&it.grantee.as_str()) {
            "listed"
        } else {
            "unlisted"
        };
        let granted_word = if edges_read != "complete" || no_name {
            "not_known"
        } else if !it.to_all && granted.iter().any(|(_, r)| *r == it.grantee) {
            "granted"
        } else if !it.to_all && granted.iter().any(|(_, r)| super::withheld(r)) {
            // a read membership row whose role is the withheld-value text may grant this grantee: not known
            "not_known"
        } else {
            "not_granted"
        };
        made.push(super::made(
            KIND,
            vec![Value::Int(i.to_string()), Value::Bool(it.to_all), w(held), w(untr_word), w(granted_word)],
        ));
    }
    Ok(made)
}
