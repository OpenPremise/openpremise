//! The maker of pd.path_entry: one fact an entry of the function's path (only where `fn_path_state = set`) and of
//! the session's (only where `sp_state` is a source found and its path is read), each by THE PATH's GRAMMAR (mod.rs,
//! `doc`). `path` `function` or `session`; `pos` the maker's own number, listed items from 0, then one entry for
//! `pg_catalog` where the path does not list it; `schema` the item as read, `$user` written as the function's owner in
//! the function's path and as the declared caller in the session's; `schema_held`, never null, read after `$user` is
//! replaced, the first that applies of `temp` (the entry is `pg_temp`), `not_known` (the schema list's word is not
//! `complete`, or the entry is the withheld-value text, which is no name), `held` (a pd.schema fact is written for that name: the one test, mod.rs `schema_rows`), `absent`.
//! The entry is written either way. No fact where the document's words are not made (pd.function's rule). The
//! number `pos` gives an entry is the maker's own, and the server searches `pg_catalog` first where the path does
//! not name it.

use crate::json::Value;
use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.path_entry";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 4] = ["path", "pos", "schema", "schema_held"];

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &OPERANDS)?;
    let p = super::input(given.input)?;
    if !super::session_files_handed(p) {
        return super::not_handed_gap(given.kinds, KIND);
    }
    let (decl, snap) = super::read_both(p)?;
    let d = match super::doc(p, &decl, snap.as_deref()) {
        Some(d) => d,
        None => return Ok(Vec::new()),
    };
    let names: Vec<&str> = d.schemas.iter().map(|(n, _)| *n).collect();
    let held = |n: &str| schema_held(n, d.schemas_read, &names);
    let fpath = if d.fn_path_state == "set" { d.fn_path.as_ref() } else { None };
    let mut made = Vec::new();
    for (path, items, user) in [("function", fpath, d.fn_owner), ("session", d.spath.as_ref(), d.caller)] {
        let items = match items {
            Some(i) => i,
            None => continue,
        };
        let mut entries: Vec<String> = items
            .iter()
            .map(|x| if x == "$user" { user.map_or_else(|| x.clone(), str::to_string) } else { x.clone() })
            .collect();
        if !entries.iter().any(|e| e == "pg_catalog") {
            entries.push("pg_catalog".to_string());
        }
        for (i, e) in entries.iter().enumerate() {
            made.push(super::made(KIND, vec![super::word(path), Value::Int(i.to_string()), super::word(e), super::word(held(e))]));
        }
    }
    Ok(made)
}

/// An entry's `schema_held`, read after `$user` is replaced: `temp`, `not_known` (the schema list not `complete`, or
/// the entry is the withheld-value text, written for `$user` or sent as a schema's name: no name), `held`, `absent`.
pub(super) fn schema_held(n: &str, schemas_read: &str, names: &[&str]) -> &'static str {
    if n == "pg_temp" {
        "temp"
    } else if schemas_read != "complete" || super::withheld(n) {
        "not_known"
    } else if names.contains(&n) {
        "held"
    } else {
        "absent"
    }
}
