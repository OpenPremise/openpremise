//! The maker of pd.priv4_case (PRIV-4): the document's case for the declared `sensitive_objects`, each a table of the
//! list. `subjects` is `absent` where the key is left out and `none` where the list is empty; `decl_not_whole` where it
//! is not a list of texts or names a text that is no table of the list (an object of another kind, a function say, is
//! not read by this group: it reads not observed, never holds). `witness` where a sensitive table's list (every letter
//! read, mod.rs) holds an entry of PUBLIC of ANY privilege.

use super::{Case, Doc};
use crate::trunk::step::{Handed, Returned};

const KIND: &str = "pd.priv4_case";

pub fn make(given: &Handed) -> Returned {
    super::fact(given, KIND, case)
}

/// The declared sensitive tables, or the case where they are not read.
pub fn sensitive(d: &Doc) -> Result<Vec<&super::Table>, Case> {
    match d.list("sensitive_objects") {
        Err(()) => Err(Case::not_whole("decl_not_whole")),
        Ok(None) => Err(Case::whole("absent")),
        Ok(Some(rows)) => {
            let mut out: Vec<&super::Table> = Vec::new();
            for r in rows {
                match r.as_str().and_then(|n| d.table(n)) {
                    Some(t) => {
                        if !out.iter().any(|o| o.name == t.name) {
                            out.push(t)
                        }
                    }
                    None => return Err(Case::not_whole("decl_not_whole")),
                }
            }
            Ok(out)
        }
    }
}

fn case(d: &Doc) -> Case {
    let tables = match sensitive(d) {
        Ok(t) => t,
        Err(c) => return c,
    };
    let mut c = Case::whole(if tables.is_empty() { "none" } else { "some" });
    c.witness = tables.iter().any(|t| t.acl.iter().any(|g| g.grantee == "PUBLIC"));
    c
}
