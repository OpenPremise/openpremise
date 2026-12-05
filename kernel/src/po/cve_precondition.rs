//! The maker of po.cve_precondition, step 11: one fact for each CVE line whose precondition this folder reads, keyed by
//! the line's CVE id (`cve`), always written; no fact for any other line. A line's table reads it beside the release
//! by a copy keyed on the literal id (KINDS.maker.json, po.release_num's lookups). The four login lines (`LOGIN`)
//! read one precondition, the served reader's `login_precondition`: a role other than a superuser can log in, the
//! collection role set aside (mod.rs, `login_precondition`). `advisory`: the sha256 of the bytes of the vendor's
//! advisory page of the line that the reading follows, as this folder holds it (`LOGIN`): the claims table's `under`
//! asks it of the line's premise, whose footing is a read of that page at that sum, so a page read again at other
//! bytes stands on no answer until this text and the footing move together. `word`: `present`, `absent` or `not_read`; `witness`: the
//! first role found that can log in without `rolsuper` where the word is `present`, null otherwise; `unread`: what was
//! not read where the word is `not_read` (`roles_not_collected`, `collection_role_unnamed`, `role_row_unreadable`,
//! the words of the role list's test, `roles_views_unknown`, `roles_view_unreadable`, `roles_entries_unread`,
//! `roles_not_listed`, `roles_listed_twice`, `roles_status_not_observed`, `roles_observed_beside_none`,
//! `roles_rows_absent`, `roles_rows_differ`,
//! `collector_sum_not_stated` and `collector_sum_not_named` (mod.rs, `roles_whole`), then
//! `collection_role_row_absent`, `least_privilege_not_read`), `none` otherwise. An absence is read only of a list
//! read whole by that test, at the collector the premise P-PG-COLLECTOR-ROLES-UNFILTERED names.

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "po.cve_precondition";

/// The CVE lines whose precondition is a non-superuser login, in the claims table's order, each with the sha256 of the
/// vendor's advisory page its premise is footed on.
pub const LOGIN: [(&str, &str); 4] = [
    ("CVE-2026-2006", "daeb2fc88a68e5fd02f4a27a1207978de4c707652105c469a8b123dd24394297"),
    ("CVE-2026-2003", "c3c39540203c814c5decb8b6ed9779fa43d1d2e6a7412cfab629fc70be2a6044"),
    ("CVE-2023-5869", "6d62a0a7bbb053437f58853566b4fff7350568d050090629cd3c3526491d1015"),
    ("CVE-2023-5868", "32e78c6a7724b7fed95676a18e1dbf73f2890eac7c3c28f0c2f4b55345019718"),
];

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["cve", "advisory", "word", "witness", "unread"])?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let sidecar = super::object(&p.sidecar);
    let (word, witness, unread) = super::login_precondition(snapshot.as_deref(), sidecar.as_deref());
    Ok(LOGIN
        .iter()
        .map(|(cve, advisory)| Made {
            kind: KIND.to_string(),
            status: Status::Known,
            values: vec![
                Value::Str(cve.to_string()),
                Value::Str(advisory.to_string()),
                Value::Str(word.to_string()),
                witness.map_or(Value::Null, |w| Value::Str(w.to_string())),
                Value::Str(unread.to_string()),
            ],
        })
        .collect())
}
