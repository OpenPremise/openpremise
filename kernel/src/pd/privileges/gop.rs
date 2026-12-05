//! The maker of pd.gop_case (GRANT-OPTION-POLICY): the document's case for the declared `sensitive_objects` (as
//! pd.priv4_case reads them, priv4.rs `sensitive`) and the declared administrators and table owners (mod.rs,
//! `Doc::admins`). `witness` where a sensitive table grants a privilege (any letter of its list, mod.rs) with the
//! grant option to a role that is neither, or is owned by such a role.

use super::{Case, Doc};
use crate::trunk::step::{Handed, Returned};

const KIND: &str = "pd.gop_case";

pub fn make(given: &Handed) -> Returned {
    super::fact(given, KIND, case)
}

fn case(d: &Doc) -> Case {
    let tables = match super::priv4::sensitive(d) {
        Ok(t) => t,
        Err(c) => return c,
    };
    let admins = match d.admins() {
        Ok(a) => a,
        Err(w) => return Case::not_whole(w),
    };
    let mut c = Case::whole(if tables.is_empty() { "none" } else { "some" });
    c.witness = tables.iter().any(|t| {
        !admins.contains(&t.owner) || t.acl.iter().any(|g| g.option && !admins.contains(&g.grantee))
    });
    c
}
