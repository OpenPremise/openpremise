//! The maker of pd.priv6_case (PRIV-6): the document's case for the declared revokes `declared_revokes`, each an object
//! of `object` (a table of the list whose `relacl` is not null at major 18), `grant_id` (the id of a grant of the
//! table's list, mod.rs `Doc::grant_id`), and `cascade` and `grant_option_only` (truth values). `subjects` is
//! `absent` where the key is left out; `decl_not_whole` where it is no list or a row is not of that form; `refused`
//! where the named grant is of a privilege outside the four (a form the model does not carry).
//!
//! Each revoke is modelled on the table's list as the snapshot shows it, for the privilege of the named grant: the
//! grant options rooted in the owner are the owner and every grantee of a grant with the option from a role so
//! rooted. Where a grantor other than the owner is a superuser or a member of a role, or a grant of the privilege
//! is not so rooted, the revoke is beyond this reading (`method_gap`). Otherwise the named grant loses its option
//! (`grant_option_only`) or is removed, the rooting is taken again, and the grants of the privilege no longer rooted
//! depend on it: with dependants and no `cascade` the revoke is refused (RESTRICT), else it succeeds. The list as
//! the snapshot shows it still holds every dependant, so `witness` where a revoke that succeeds has a dependant, or
//! a revoke refused has one and its named grant held no option. `subjects` is `none` where no revoke succeeds and
//! none is a witness. More than one revoke is beyond this reading (`method_gap`).

use super::{Case, Doc, Grant, Mode, Table};
use crate::json::Value;
use crate::trunk::step::{Handed, Returned};

const KIND: &str = "pd.priv6_case";

pub fn make(given: &Handed) -> Returned {
    super::fact(given, KIND, case)
}

/// The grantees whose grant options are rooted in `owner` over `rows` (one privilege's grants).
fn rooted(owner: &str, rows: &[Grant]) -> Vec<String> {
    let mut authority = vec![owner.to_string()];
    loop {
        let more: Vec<String> = rows
            .iter()
            .filter(|g| g.option && authority.contains(&g.grantor) && !authority.contains(&g.grantee))
            .map(|g| g.grantee.clone())
            .collect();
        if more.is_empty() {
            return authority;
        }
        for m in more {
            if !authority.contains(&m) {
                authority.push(m);
            }
        }
    }
}

enum Outcome {
    Beyond,
    Refused { dependants: bool, target_option: bool },
    Done { dependants: bool },
}

fn revoke(d: &Doc, t: &Table, target: &Grant, cascade: bool, option_only: bool) -> Outcome {
    let relevant: Vec<Grant> = t.acl.iter().filter(|g| g.privilege == target.privilege).cloned().collect();
    let unsupported = relevant.iter().any(|g| {
        g.grantor != t.owner
            && d.role(&g.grantor).map(|r| r.superuser || d.closure(&r.name, Mode::Member).len() > 1).unwrap_or(false)
    });
    let authority = rooted(&t.owner, &relevant);
    if unsupported || relevant.iter().any(|g| !authority.contains(&g.grantor)) {
        return Outcome::Beyond;
    }
    let mut changed = relevant.clone();
    let at = changed.iter().position(|g| g == target).unwrap_or(0);
    if option_only {
        changed[at].option = false;
    } else {
        changed.remove(at);
    }
    let authority = rooted(&t.owner, &changed);
    let dependants = changed.iter().any(|g| !authority.contains(&g.grantor));
    if dependants && !cascade {
        Outcome::Refused { dependants, target_option: target.option }
    } else {
        Outcome::Done { dependants }
    }
}

fn case(d: &Doc) -> Case {
    let rows = match d.list("declared_revokes") {
        Err(()) => return Case::not_whole("decl_not_whole"),
        Ok(None) => return Case::whole("absent"),
        Ok(Some(r)) => r,
    };
    let mut c = Case::whole("none");
    let (mut successful, mut beyond) = (false, false);
    for r in rows {
        let table = r.get("object").and_then(Value::as_str).and_then(|n| d.table(n)).filter(|t| !(t.null_acl && d.major == 18));
        let id = r.get("grant_id").and_then(Value::as_str);
        let flags = (r.get("cascade"), r.get("grant_option_only"));
        let (table, id, cascade, option_only) = match (table, id, flags) {
            (Some(t), Some(i), (Some(Value::Bool(a)), Some(Value::Bool(b)))) => (t, i, *a, *b),
            _ => return Case::not_whole("decl_not_whole"),
        };
        let target = match table.acl.iter().find(|g| d.grant_id(g) == id) {
            Some(g) if !Doc::is_privilege(g.privilege) => return Case::not_whole("refused"),
            Some(g) => g,
            None => return Case::not_whole("decl_not_whole"),
        };
        match revoke(d, table, target, cascade, option_only) {
            Outcome::Beyond => beyond = true,
            Outcome::Done { dependants } => {
                successful = true;
                c.witness |= dependants;
            }
            Outcome::Refused { dependants, target_option } => c.witness |= dependants && !target_option,
        }
    }
    if successful || c.witness {
        c.subjects = "some";
    }
    if (beyond && !c.witness) || rows.len() > 1 {
        c.method_gap = true;
    }
    c
}
