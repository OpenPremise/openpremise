//! The maker of pd.priv3_case (PRIV-3): the document's case for the declared duties `disjoint_duties`, each an object
//! of `left` and `right` (roles of the list), `object` (a table of the list) and `privileges` (a list of the four).
//! For each duty and each of its privileges both sides are answered (mod.rs, `Doc::query`): `witness` where both hold
//! it; `premise_gap` where neither holds it alone and an answer rests on the implicit membership of
//! pg_database_owner; `method_gap` where one rests on the broad data roles' reach. `subjects` is `absent` where the
//! key is left out and `none` where no duty names a privilege; `decl_not_whole` where it is no list or a row is not of
//! that form; `refused` where a duty names a privilege outside the four (a form the model does not carry).

use super::{Answer, Case, Doc};
use crate::trunk::step::{Handed, Returned};

const KIND: &str = "pd.priv3_case";

pub fn make(given: &Handed) -> Returned {
    super::fact(given, KIND, case)
}

fn case(d: &Doc) -> Case {
    let rows = match d.list("disjoint_duties") {
        Err(()) => return Case::not_whole("decl_not_whole"),
        Ok(None) => return Case::whole("absent"),
        Ok(Some(r)) => r,
    };
    let mut c = Case::whole("none");
    for r in rows {
        let left = r.get("left").and_then(|v| v.as_str()).filter(|n| d.role(n).is_some());
        let right = r.get("right").and_then(|v| v.as_str()).filter(|n| d.role(n).is_some());
        let table = r.get("object").and_then(|v| v.as_str()).and_then(|n| d.table(n));
        let privs = r.get("privileges").and_then(crate::pd::texts);
        if privs.as_ref().is_some_and(|p| p.iter().any(|x| !Doc::is_privilege(x))) {
            return Case::not_whole("refused");
        }
        let (left, right, table, privs) = match (left, right, table, privs) {
            (Some(l), Some(r), Some(t), Some(p)) if p.iter().all(|x| Doc::is_privilege(x)) => (l, r, t, p),
            _ => return Case::not_whole("decl_not_whole"),
        };
        for p in privs {
            c.subjects = "some";
            let a = d.query(left, table, p);
            let b = d.query(right, table, p);
            if a == Answer::PremiseGap || b == Answer::PremiseGap {
                c.premise_gap = true;
            } else if a == Answer::MethodGap || b == Answer::MethodGap {
                c.method_gap = true;
            } else if a != Answer::NotHeld && b != Answer::NotHeld {
                c.witness = true;
            }
        }
    }
    c
}
