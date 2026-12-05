//! The maker of pd.priv2_case (PRIV-2): the document's case for every login that is not declared an administrator or
//! a table owner (mod.rs, `Doc::admins`, whose words `admins_not_whole` and `owners_not_whole` this kind carries).
//! `subjects` is `none` where there is no such login. `witness` where such a login reaches, by SET ROLE and
//! inheritance, a superuser or a role of `DANGER`; `premise_gap` where a table is owned by pg_database_owner;
//! `method_gap` where a role of the list holds CREATEROLE, a membership grants the admin option, or such a login
//! reaches the rights of a table's owner or of the declared database owner, another role.

use super::{Case, Doc, DANGER};
use crate::trunk::step::{Handed, Returned};

const KIND: &str = "pd.priv2_case";

pub fn make(given: &Handed) -> Returned {
    super::fact(given, KIND, case)
}

fn case(d: &Doc) -> Case {
    let admins = match d.admins() {
        Ok(a) => a,
        Err(w) => return Case::not_whole(w),
    };
    let logins: Vec<&str> =
        d.roles.iter().filter(|r| r.login && !admins.contains(&r.name)).map(|r| r.name.as_str()).collect();
    let mut c = Case::whole(if logins.is_empty() { "none" } else { "some" });
    let mut owners: Vec<&str> = d.tables.iter().map(|t| t.owner.as_str()).collect();
    owners.push(d.dbowner.as_str());
    for l in &logins {
        let found = d.reach(l);
        if found.superuser || DANGER.iter().any(|x| found.capabilities.iter().any(|c| c == x)) {
            c.witness = true;
        }
        if owners.iter().any(|o| *o != *l && found.capabilities.iter().any(|c| c == o)) {
            c.method_gap = true;
        }
    }
    if !logins.is_empty() {
        if d.roles.iter().any(|r| r.createrole) || d.edges.iter().any(|e| e.admin) {
            c.method_gap = true;
        }
        if d.tables.iter().any(|t| t.owner == "pg_database_owner") {
            c.premise_gap = true;
        }
    }
    c
}
