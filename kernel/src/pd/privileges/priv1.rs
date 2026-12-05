//! The maker of pd.priv1_case (PRIV-1): the document's case for the declared questions `privilege_queries`, each an
//! object of `role` (a role of the list), `object` (a table of the list) and `privilege` (one of the four), each
//! answered by the server's rule as the group reads it (mod.rs, `Doc::query`). `subjects` is `absent` where the key is
//! left out and `none` where the list is empty; `decl_not_whole` where it is no list or a row is not of that form;
//! `refused` where a row names a privilege outside the four (a form the model does not carry, never `not held`).
//! `premise_gap` where an answer rests on the implicit membership of pg_database_owner, `method_gap` where one rests
//! on the broad data roles' reach.

use super::{Answer, Case, Doc};
use crate::trunk::step::{Handed, Returned};

const KIND: &str = "pd.priv1_case";

pub fn make(given: &Handed) -> Returned {
    super::fact(given, KIND, case)
}

fn case(d: &Doc) -> Case {
    let rows = match d.list("privilege_queries") {
        Err(()) => return Case::not_whole("decl_not_whole"),
        Ok(None) => return Case::whole("absent"),
        Ok(Some(r)) => r,
    };
    let mut c = Case::whole(if rows.is_empty() { "none" } else { "some" });
    for r in rows {
        if r.get("privilege").and_then(|v| v.as_str()).is_some_and(|p| !Doc::is_privilege(p)) {
            return Case::not_whole("refused");
        }
        let role = r.get("role").and_then(|v| v.as_str()).filter(|n| d.role(n).is_some());
        let table = r.get("object").and_then(|v| v.as_str()).and_then(|n| d.table(n));
        let privilege = r.get("privilege").and_then(|v| v.as_str()).filter(|p| Doc::is_privilege(p));
        match (role, table, privilege) {
            (Some(role), Some(table), Some(p)) => match d.query(role, table, p) {
                Answer::PremiseGap => c.premise_gap = true,
                Answer::MethodGap => c.method_gap = true,
                _ => {}
            },
            _ => return Case::not_whole("decl_not_whole"),
        }
    }
    c
}
