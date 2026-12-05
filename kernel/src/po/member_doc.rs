//! The maker of po.member_doc, step 11, the snapshot's memberships section by name: one fact, always written, its
//! `doc` the word `snapshot`. `memberships_read`: `unread` where the snapshot does not read as a JSON object or holds
//! no list at `memberships`; `row_unreadable` where an item is no object or its `member` or `roleid` is no text; else
//! `complete` (mod.rs, `rows`). `list_word`, the collector's word that the list was read whole, read against the
//! list the snapshot holds (mod.rs, `pair_list_word`, the key `memberships` and the view `pg_auth_members`).
//! `collection_role`, the collection role's name (mod.rs, `login_role_read`: a role named by the collector's withheld
//! text is not named), the empty text where none is named, and
//! `collection_word`: `named`, `not_named`, or `side_file_not_read` where the snapshot names it and the side file was
//! not read.
//!
//! `signal_backend`, the precondition of CVE-2023-5870, a role that is no superuser a member of `pg_signal_backend`,
//! directly or through other roles, as the served reader reads it (cve_rules.py `pre_2023_5870`): the members are
//! found breadth first from `pg_signal_backend` over the edges of every row that is an object with a text `member`
//! and a text `roleid` (no option is read, as the served reader reads none); a member is KNOWN where a row of the
//! snapshot's `roles` list that is an object names it at `rolname` with a boolean `rolsuper`, and a SUPERUSER where
//! one such row's `rolsuper` is true. A WITHHELD NAME (mod.rs, `name_withheld`, the collector's fixed text in a
//! name's place) matches no role by name: a roles row so named makes no member known, a member so written is not
//! followed further, and it decides nothing. `present` where a member is known and no superuser, `signal_witness` the first
//! such by name; else `not_read`, `signal_not_read` the first that applies: `memberships_not_read` (no list),
//! `row_unreadable` (a row not read), `side_file_not_read` (the side file does not read as a JSON object),
//! `list_not_whole` (the list word is not `observed` or `observed_empty`: a crossed pair or a `rows` other than the
//! count among them), `name_withheld` (a member found is the withheld text, or a row's role is, which may be
//! `pg_signal_backend` or a role found: no absence is read beside it), `roles_not_read` (a member and no `roles`
//! list) or `rolsuper_not_read` (a member not known); else `absent`, `signal_not_read` the word `none`: no member, or
//! every member a superuser, on a list read whole. The witness is the empty text but where the word is `present`.

use std::collections::{BTreeMap, BTreeSet};

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

use super::{Node, Role, Rows};

/// The kind this maker makes.
const KIND: &str = "po.member_doc";

/// The role the advisory of CVE-2023-5870 names.
const SIGNAL_ROLE: &str = "pg_signal_backend";

pub fn make(given: &Handed) -> Returned {
    super::known(
        given.kinds,
        KIND,
        &[
            "doc",
            "memberships_read",
            "list_word",
            "collection_role",
            "collection_word",
            "signal_backend",
            "signal_not_read",
            "signal_witness",
        ],
    )?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let sidecar = super::object(&p.sidecar);
    let read = match super::rows(snapshot.as_deref(), "memberships", &["member", "roleid"]) {
        Rows::Unread => "unread",
        Rows::RowUnreadable => "row_unreadable",
        Rows::Complete(_) => "complete",
    };
    let list = super::pair_list_word(snapshot.as_deref(), sidecar.as_deref(), "memberships", "pg_auth_members");
    let (role, role_word) = match super::login_role_read(snapshot.as_deref(), sidecar.as_deref()) {
        Role::Named(r) => (r, "named"),
        Role::SideFileNotRead(r) => (r, "side_file_not_read"),
        Role::NotNamed => ("", "not_named"),
    };
    let missing_priv = match super::memberships(snapshot.as_deref()) {
        super::Memberships::Complete(rows) => {
            super::memberships_missing_observed_privilege(&rows, snapshot.as_deref(), sidecar.as_deref())
        }
        _ => false,
    };
    let (signal, why, witness) = signal(snapshot.as_deref(), sidecar.is_some(), read, list, missing_priv);
    Ok(vec![Made {
        kind: KIND.to_string(),
        status: Status::Known,
        values: ["snapshot", read, list, role, role_word, signal, why, witness]
            .iter()
            .map(|w| Value::Str(w.to_string()))
            .collect(),
    }])
}

/// The words of `signal_backend` and `signal_not_read`, and the witness.
fn signal<'a>(
    snapshot: Option<&'a [(String, Node)]>,
    side_read: bool,
    read: &str,
    list: &str,
    missing_priv: bool,
) -> (&'static str, &'static str, &'a str) {
    let Some(items) = super::section(snapshot, "memberships") else {
        return ("not_read", "memberships_not_read", "");
    };
    let mut members_of: BTreeMap<&str, Vec<&str>> = BTreeMap::new();
    let mut withheld = false;
    for row in items {
        let m = row.get("member").and_then(Node::as_str);
        let r = row.get("roleid").and_then(Node::as_str);
        if let (Some(m), Some(r)) = (m, r) {
            if super::name_withheld(r) {
                withheld = true;
                continue;
            }
            members_of.entry(r).or_default().push(m);
        }
    }
    // breadth first from the role, each member's group read in the order of its names, as the served reader
    let mut found: BTreeSet<&str> = BTreeSet::new();
    let mut queue = std::collections::VecDeque::from([SIGNAL_ROLE]);
    while let Some(role) = queue.pop_front() {
        let mut group = members_of.get(role).cloned().unwrap_or_default();
        group.sort_unstable();
        for member in group {
            if super::name_withheld(member) {
                withheld = true;
                continue;
            }
            if member != SIGNAL_ROLE && found.insert(member) {
                queue.push_back(member);
            }
        }
    }
    let roles = super::section(snapshot, "roles");
    let flag = |want: Option<bool>| -> BTreeSet<&str> {
        roles
            .unwrap_or(&[])
            .iter()
            .filter_map(|r| match (r.get("rolname").and_then(Node::as_str), r.get("rolsuper")) {
                (Some(n), Some(Node::Bool(b))) if !super::name_withheld(n) && want.is_none_or(|w| w == *b) => Some(n),
                _ => None,
            })
            .collect()
    };
    let (known, supers) = (flag(None), flag(Some(true)));
    if let Some(m) = found.iter().find(|m| known.contains(*m) && !supers.contains(*m)) {
        return ("present", "none", m);
    }
    let why = if read == "row_unreadable" {
        "row_unreadable"
    } else if !side_read {
        "side_file_not_read"
    } else if !super::whole(list) || missing_priv {
        "list_not_whole"
    } else if withheld {
        "name_withheld"
    } else if found.is_empty() {
        return ("absent", "none", "");
    } else if roles.is_none() {
        "roles_not_read"
    } else if found.iter().any(|m| !known.contains(m)) {
        "rolsuper_not_read"
    } else {
        return ("absent", "none", "");
    };
    ("not_read", why, "")
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn missing_observed_privilege_withholds_signal_backend_absence() {
        let snap = r#"{"collection":{"role":"assure"},"roles":[{"rolname":"app","rolsuper":false}],"memberships":[{"member":"assure","roleid":"pg_read_all_stats"}]}"#;
        let parsed = super::super::object(&crate::trunk::step::Optional::Handed(snap.as_bytes().to_vec()));
        assert_eq!(signal(parsed.as_deref(), true, "complete", "observed", false), ("absent", "none", ""));
        assert_eq!(signal(parsed.as_deref(), true, "complete", "observed", true), ("not_read", "list_not_whole", ""));
    }
}
