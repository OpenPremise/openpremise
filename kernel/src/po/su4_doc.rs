//! The maker of po.su4_doc, step 7, the snapshot's memberships section: one fact, always written, its `doc` the word
//! `snapshot`. `memberships_read`, the first that applies: `unread` where the snapshot does not read as a JSON object,
//! has no key `memberships` or holds no list there; `row_unreadable` where an item is no object or its `member` or its
//! `roleid` is no text; else `complete` (an empty list is complete) (mod.rs, `memberships`). `domain`, the first that
//! applies: `side_file_not_read` where the snapshot names the collection role and the side file was not read, so
//! that nothing was read that could unname it (the rule of the row facts' collection role, mod.rs, `role_read`),
//! decided first, whatever the section reads; `unread` where `memberships_read` is not `complete`; `some` where at
//! least one row's `role_word` is `monitor_three`, `builtin_other` or `database_owner`, its `member` not the text the
//! collector withheld (mod.rs, `name_withheld`), and that row not being the collection role's own row (its `member`
//! is the collection role, named by a text not withheld) while the bundle's `collection_word` is `named_no_members` or
//! `members_unknown`, and the collection role's own name not withheld (`collection_word` `withheld`, where any named
//! member may be that role): such a row counts whatever each withheld text stands for; else `name_withheld` where a
//! withheld text stands in a row that could count (a row whose `roleid` is withheld, or a counted row whose `member`
//! is withheld, or any counted row while the bundle's `collection_word` is `withheld`), the answer then needing the
//! name the collector withheld; else `none`. The collection role's name is the snapshot's `collection.role`, unnamed by the
//! side file's `role` where that is another text (mod.rs, `collection_role`), and withheld where either of the two
//! is the withheld text (mod.rs, `member_role_read`). Names are compared as written.

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

use super::Memberships;

/// The kind this maker makes.
const KIND: &str = "po.su4_doc";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["doc", "memberships_read", "domain"])?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let sidecar = super::object(&p.sidecar);
    let role = super::member_role_read(snapshot.as_deref(), sidecar.as_deref());
    let (read, domain) = match (super::memberships(snapshot.as_deref()), role) {
        (Memberships::Unread, super::Role::SideFileNotRead(_)) => ("unread", "side_file_not_read"),
        (Memberships::RowUnreadable, super::Role::SideFileNotRead(_)) => ("row_unreadable", "side_file_not_read"),
        (Memberships::Unread, _) => ("unread", "unread"),
        (Memberships::RowUnreadable, _) => ("row_unreadable", "unread"),
        (Memberships::Complete(rows), role) => {
            if super::memberships_missing_observed_privilege(&rows, snapshot.as_deref(), sidecar.as_deref()) {
                ("unread", "unread")
            } else {
                ("complete", domain(&rows, role))
            }
        }
    };
    Ok(vec![Made {
        kind: KIND.to_string(),
        status: Status::Known,
        values: ["snapshot", read, domain].iter().map(|w| Value::Str(w.to_string())).collect(),
    }])
}

/// The word of `domain` of a section read whole: `side_file_not_read` first, where the side file was not read and the
/// snapshot names the role; else whether a counted row stands whatever the withheld texts stand for (`some`), or
/// whether one could stand only by a name the collector withheld (`name_withheld`).
fn domain(rows: &[(&str, &str)], role: super::Role) -> &'static str {
    let name = match role {
        super::Role::SideFileNotRead(_) => return "side_file_not_read",
        super::Role::Named(r) => Some(r),
        super::Role::NotNamed => None,
    };
    let word = super::collection_word(rows, role);
    // the collection role's own name is withheld: any named member may be that role
    let withheld_role = word == "withheld";
    let aside = word == "named_no_members" || word == "members_unknown";
    let counted = |roleid: &str| matches!(super::role_word(roleid), "monitor_three" | "builtin_other" | "database_owner");
    // the collection role's own row: its member is the collection role's name, where that is a name
    let own = |member: &str| name.is_some_and(|r| !super::name_withheld(r) && member == r);
    let some = rows.iter().any(|(member, roleid)| {
        counted(roleid) && !super::name_withheld(member) && !withheld_role && !(own(member) && aside)
    });
    if some {
        return "some";
    }
    let could = rows.iter().any(|(member, roleid)| {
        super::name_withheld(roleid)
            || (counted(roleid) && (super::name_withheld(member) || withheld_role))
    });
    if could { "name_withheld" } else { "none" }
}

#[cfg(test)]
mod tests {
    use super::*;

    use crate::po::Role;

    #[test]
    fn the_collection_role_own_row_is_left_out_only_while_it_has_no_members() {
        let r = Role::Named("assure");
        assert_eq!(domain(&[("assure", "pg_monitor")], r), "none");
        assert_eq!(domain(&[("assure", "pg_read_all_stats")], r), "none");
        // a row whose roleid is the collection role is not its own row
        assert_eq!(domain(&[("assure", "pg_read_all_stats"), ("x", "assure")], r), "some");
        assert_eq!(domain(&[("other", "pg_read_all_stats")], r), "some");
        assert_eq!(domain(&[("assure", "pg_read_all_stats")], Role::NotNamed), "some");
        assert_eq!(domain(&[("assure", "pg_read_all_data")], Role::NotNamed), "none");
        assert_eq!(domain(&[], r), "none");
    }

    /// Where the side file was not read the domain says so, decided first: whatever the rows, a row of another
    /// member among them, and with no row.
    #[test]
    fn an_unread_side_file_says_side_file_not_read() {
        let r = Role::SideFileNotRead("assure");
        assert_eq!(domain(&[("assure", "pg_read_all_stats")], r), "side_file_not_read");
        assert_eq!(domain(&[("other", "pg_read_all_stats")], r), "side_file_not_read");
        assert_eq!(domain(&[("assure", "pg_read_all_data")], r), "side_file_not_read");
        assert_eq!(domain(&[], r), "side_file_not_read");
    }
}
