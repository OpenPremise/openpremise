//! The planted cases of the mark for all roles, the withheld names and the least-privilege test's unread items, read
//! from the case folders kernel/cases/check-pg-observed/pm-* (and the standing LP4 case): each case's PRIV-1 reading
//! (priv_read.rs, `read`) and least-privilege reading (collection_privilege.rs, `read`) held to a line written before
//! the mend. A PRIV-1 line is `lists why declaration answer unread` then each query's `bind` and each answer's
//! `answer how unread`; a least-privilege line is `word elevation unread section`.

use crate::trunk::step::{Optional, PoInput};

fn file(case: &str, name: &str) -> Optional {
    let path = std::path::Path::new("cases/check-pg-observed").join(case).join(name);
    match std::fs::read(&path) {
        Ok(b) => Optional::Handed(b),
        Err(_) => Optional::NotHanded,
    }
}

fn input(case: &str) -> PoInput {
    let roster = std::fs::read("profiles/pg-observed/ROSTER.json").expect("the roster");
    PoInput {
        roster,
        snapshot: file(case, "catalog_snapshot.json"),
        sidecar: file(case, "COLLECTION-SIDECAR.json"),
        timing: Optional::NotHanded,
        command_line: Optional::NotHanded,
        declaration: file(case, "declaration.json"),
        clients: Optional::NotHanded,
        pg_hba_conf: Optional::NotHanded,
        postgresql_conf: Optional::NotHanded,
        postgresql_auto_conf: Optional::NotHanded,
    }
}

fn priv_line(case: &str) -> String {
    let p = input(case);
    let r = super::priv_read::read(&p).ok().expect("the reading does not stop");
    let mut out = vec![r.lists.to_string(), r.why.to_string(), r.declaration.to_string(), r.answer.to_string(), r.unread.to_string()];
    out.extend(r.queries.iter().map(|q| q.bind.to_string()));
    out.extend(r.answers.iter().map(|a| format!("{}/{}/{}", a.answer, a.how, a.unread)));
    out.join(" ")
}

fn lp_line(case: &str) -> String {
    let p = input(case);
    let s = super::object(&p.snapshot);
    let side = super::object(&p.sidecar);
    let major = super::section_read::observed_major(&p).ok().expect("the major's reading does not stop");
    let r = super::collection_privilege::read(s.as_deref(), side.as_deref(), major.as_deref());
    format!("{} {} {} {} {}", r.word, r.elevation, r.unread, r.section, r.witness.as_deref().unwrap_or("null"))
}

#[test]
fn a_role_named_public_is_refused_by_the_role_list() {
    // (A) the server's form, (B) the owner's default of such an owner, (C) the quoted form: each refused by its word
    let refused = "roles_not_whole role_named_public lists_not_read not_read none not_read";
    assert_eq!(priv_line("pm-A-public-unquoted"), refused);
    assert_eq!(priv_line("pm-B-public-owner-null"), refused);
    assert_eq!(priv_line("pm-C-public-quoted"), refused);
}

#[test]
fn the_grantee_is_all_roles_or_one_named_role() {
    // the quoted name with no such role: a grant to one role, none of the list, so not held; never all roles
    assert_eq!(priv_line("pm-C2-public-quoted-no-role"), "none none usable not_held none bound not_held/none/none");
    // the control: the empty grantee is all roles, held directly
    assert_eq!(priv_line("pm-D-all-roles"), "none none usable held none bound held/direct/none");
}

#[test]
fn a_withheld_name_is_no_name_in_priv_1() {
    let refused = "roles_not_whole role_name_withheld lists_not_read not_read none not_read";
    assert_eq!(priv_line("pm-W1-query-role-withheld"), refused);
    assert_eq!(priv_line("pm-W2-owner-withheld"), refused);
    assert_eq!(priv_line("pm-W3-grantee-withheld"), "none none usable not_read acl_name_withheld bound not_read/none/acl_name_withheld");
    assert_eq!(priv_line("pm-W4-query-role-withheld-no-row"), "none none row_not_bound no_usable_declaration none role_withheld");
}

#[test]
fn the_least_privilege_test_reads_a_role_named_public_and_every_item() {
    assert_eq!(lp_line("pm-LP0-clean"), "least_privilege none none none null");
    assert_eq!(lp_line("pm-E-member-of-PUBLIC"), "not_read none role_named_public roles null");
    assert_eq!(lp_line("pm-E2-policy-role-PUBLIC"), "not_read none role_named_public roles null");
    assert_eq!(lp_line("pm-E3-policy-all-roles"), "least_privilege none none none null");
    assert_eq!(lp_line("pm-E4-schema-item-quoted-PUBLIC"), "not_read none role_named_public roles null");
    assert_eq!(lp_line("pm-T-unclosed-quote"), "not_read none acl_item_not_read schemas null");
    assert_eq!(lp_line("pm-T2-item-not-text"), "not_read none acl_item_not_text schemas null");
    assert_eq!(lp_line("LP4-one-item-each-list"), "not_read none acl_item_not_read schemas null");
}

#[test]
fn a_withheld_name_is_never_the_least_privilege_witness() {
    assert_eq!(lp_line("pm-WL1-owner-withheld"), "not_read none name_withheld schemas null");
    assert_eq!(lp_line("pm-WL2-member-of-withheld"), "not_read none name_withheld memberships null");
}
