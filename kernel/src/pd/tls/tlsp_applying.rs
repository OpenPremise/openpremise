//! The maker of pd.tlsp_applying: one fact a document, whether a role's or a database's own setting in the snapshot
//! (`pg_db_role_setting`, each row's `setconfig`) applies one of the five TLS settings. `applying` reads `some` where
//! an item of a row's list names one of the five (the text before its first `=`, spaces taken off its ends, letters
//! lowered); else `unread` where the list is not shown whole: no snapshot, the member absent or no list, a row that is
//! no object, a row's `setconfig` present and neither null nor a list, an item that is no text, or an item that is
//! the collector's fixed text for a value it withholds; else `none`. A row whose `setconfig` is null names nothing.

use super::{made, word};
use crate::json::{self, Value};
use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.tlsp_applying";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 3] = ["thing", "item", "applying"];

/// The text the collecting program writes in place of a value it withholds whole.
const WITHHELD_VALUE: &str = "<withheld: structured value>";

pub fn make(given: &Handed) -> Returned {
    let p = super::start(given, KIND, &OPERANDS)?;
    let snap = super::super::snapshot(p);
    Ok(vec![made(KIND, vec![word("server"), word("self"), word(applying(snap.as_deref()))])])
}

/// The word of the snapshot's role and database settings.
fn applying(snap: Option<&[(String, Value)]>) -> &'static str {
    let rows = match snap.and_then(|s| json::get(s, "pg_db_role_setting")) {
        Some(Value::Arr(a)) => a,
        _ => return "unread",
    };
    let mut whole = true;
    for r in rows {
        let m = match r {
            Value::Obj(m) => m,
            _ => {
                whole = false;
                continue;
            }
        };
        let items = match json::get(m, "setconfig") {
            None | Some(Value::Null) => continue,
            Some(Value::Arr(a)) => a,
            Some(_) => {
                whole = false;
                continue;
            }
        };
        for item in items {
            match item {
                Value::Str(t) if t == WITHHELD_VALUE => whole = false,
                Value::Str(t) => {
                    let name = t.split('=').next().unwrap_or("").trim().to_lowercase();
                    if super::FIVE.contains(&name.as_str()) {
                        return "some";
                    }
                }
                _ => whole = false,
            }
        }
    }
    if whole { "none" } else { "unread" }
}
