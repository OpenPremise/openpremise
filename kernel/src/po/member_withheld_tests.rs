//! The planted cases of a name the collector withheld (mod.rs, `name_withheld`) in the snapshot's memberships
//! section, read from the case folders kernel/cases/check-pg-observed/mw-* (each a copy of the standing P1C case with
//! its memberships edited): po.membership_row and po.su4_doc driven through their steps, every fact held to a line
//! written before the mend. A withheld text is no name: it equals no role's, member's or collection role's name, itself
//! included, and where a rule needs the name to answer, the answer is not observed. Each withheld case has a twin
//! whose text is a name, and the twins and the base read as before.

use crate::eval::kinds::KindList;
use crate::json::Value;
use crate::trunk::step::{Handed, Input, Optional, PoInput};

/// The operands of the kinds driven here, in order, as the kinds file holds them.
const KINDS: [(&str, &[&str]); 2] = [
    ("po.membership_row", &["index", "role_word", "member_word", "collection_word"]),
    ("po.su4_doc", &["doc", "memberships_read", "domain"]),
];

fn kinds() -> KindList {
    use crate::eval::kinds::{KindDecl, KindFile, Operand, OperandType, Sort, Writer};
    let operand = |name: &str| Operand {
        name: name.to_string(),
        ty: OperandType::String,
        nullable: false,
        words: None,
        sort: Sort::Value,
        copy_of: None,
        names: None,
        kind_operand: None,
        construct_kind_operand: None,
        construct_extent_operand: None,
        construct_ground_operand: None,
        work: Vec::new(),
    };
    let decl = |(id, names): &(&str, &[&str])| KindDecl {
        id: id.to_string(),
        lean: String::new(),
        writer: Writer::FactMaker,
        operands: names.iter().map(|n| operand(n)).collect(),
        listing: crate::eval::lookup::Listing::Source,
        lookups: Vec::new(),
        empty: None,
    };
    KindList {
        files: vec![KindFile {
            name: "po".to_string(),
            prefixes: vec!["po".to_string()],
            lean: None,
            max_id_length: None,
            kinds: KINDS.iter().map(decl).collect(),
            constructs: Vec::new(),
            sha256: String::new(),
            migration_only: false,
        }],
    }
}

fn file(case: &str, name: &str) -> Optional {
    let path = std::path::Path::new("cases/check-pg-observed").join(case).join(name);
    match std::fs::read(&path) {
        Ok(b) => Optional::Handed(b),
        Err(_) => Optional::NotHanded,
    }
}

/// The facts the step of this name makes of the case's files, one line a fact: the kind, then its values, a text
/// value as written (`<>` for the empty text, `null` for null).
fn made(step: &str, case: &str) -> Vec<String> {
    let input = Input::Po(PoInput {
        roster: std::fs::read("profiles/pg-observed/ROSTER.json").expect("the roster"),
        snapshot: file(case, "catalog_snapshot.json"),
        sidecar: file(case, "COLLECTION-SIDECAR.json"),
        timing: Optional::NotHanded,
        command_line: Optional::NotHanded,
        declaration: Optional::NotHanded,
        clients: Optional::NotHanded,
        pg_hba_conf: Optional::NotHanded,
        postgresql_conf: Optional::NotHanded,
        postgresql_auto_conf: Optional::NotHanded,
    });
    let kinds = kinds();
    let caps = std::collections::BTreeMap::new();
    let given = Handed { input: &input, kinds: &kinds, caps: &caps, made: &[], prepared: &[] };
    let entry = super::STEPS.iter().find(|e| e.name == step).expect("a step of the list");
    let facts = (entry.step)(&given).ok().expect("the maker does not stop");
    facts
        .iter()
        .map(|m| {
            let v: Vec<String> = m
                .values
                .iter()
                .map(|v| match v {
                    Value::Str(t) if t.is_empty() => "<>".to_string(),
                    Value::Str(t) | Value::Int(t) => t.clone(),
                    Value::Bool(b) => b.to_string(),
                    Value::Null => "null".to_string(),
                    _ => panic!("a value of another type"),
                })
                .collect();
            format!("{} {}", m.kind, v.join(" "))
        })
        .collect()
}

/// Both makers' facts of the case: the membership rows, then the section's document.
fn read(case: &str) -> Vec<String> {
    let mut v = made("membership_row", case);
    v.extend(made("su4_doc", case));
    v
}

#[test]
fn the_base_reads_its_collection_role_own_rows_as_its_own() {
    assert_eq!(
        read("mw-0-base"),
        [
            "po.membership_row 0 monitor_three collection named_no_members",
            "po.membership_row 1 monitor_three collection named_no_members",
            "po.su4_doc snapshot complete none",
        ]
    );
}

#[test]
fn a_withheld_roleid_is_no_role_and_its_row_could_count() {
    assert_eq!(
        read("mw-1-roleid-withheld"),
        ["po.membership_row 0 withheld other members_unknown", "po.su4_doc snapshot complete name_withheld"]
    );
}

#[test]
fn a_named_roleid_twin_reads_as_before() {
    assert_eq!(
        read("mw-1t-roleid-named"),
        ["po.membership_row 0 other other named_no_members", "po.su4_doc snapshot complete none"]
    );
}

#[test]
fn a_withheld_roleid_may_be_a_member_of_the_collection_role() {
    assert_eq!(
        read("mw-2-member-of-collection-withheld"),
        [
            "po.membership_row 0 monitor_three collection members_unknown",
            "po.membership_row 1 monitor_three collection members_unknown",
            "po.membership_row 2 withheld other members_unknown",
            "po.su4_doc snapshot complete name_withheld",
        ]
    );
}

#[test]
fn a_named_roleid_beside_the_collection_role_twin_reads_as_before() {
    assert_eq!(
        read("mw-2t-member-of-collection-named"),
        [
            "po.membership_row 0 monitor_three collection named_no_members",
            "po.membership_row 1 monitor_three collection named_no_members",
            "po.membership_row 2 other other named_no_members",
            "po.su4_doc snapshot complete none",
        ]
    );
}

#[test]
fn a_withheld_collection_role_is_not_its_withheld_member() {
    assert_eq!(
        read("mw-3-collection-role-withheld"),
        ["po.membership_row 0 monitor_three withheld withheld", "po.su4_doc snapshot complete name_withheld"]
    );
}

#[test]
fn a_named_collection_role_twin_reads_as_before() {
    assert_eq!(
        read("mw-3t-collection-role-named"),
        ["po.membership_row 0 monitor_three collection named_no_members", "po.su4_doc snapshot complete none"]
    );
}

#[test]
fn a_withheld_member_of_a_counted_role_is_not_observed() {
    assert_eq!(
        read("mw-4-member-withheld"),
        [
            "po.membership_row 0 monitor_three collection named_no_members",
            "po.membership_row 1 monitor_three collection named_no_members",
            "po.membership_row 2 monitor_three withheld named_no_members",
            "po.su4_doc snapshot complete name_withheld",
        ]
    );
}

#[test]
fn a_named_member_of_a_counted_role_twin_reads_as_before() {
    assert_eq!(
        read("mw-4t-member-named"),
        [
            "po.membership_row 0 monitor_three collection named_no_members",
            "po.membership_row 1 monitor_three collection named_no_members",
            "po.membership_row 2 monitor_three other named_no_members",
            "po.su4_doc snapshot complete some",
        ]
    );
}

#[test]
fn a_withheld_member_of_an_other_role_is_withheld_and_decides_nothing() {
    assert_eq!(
        read("mw-5-member-withheld-other-role"),
        [
            "po.membership_row 0 monitor_three collection named_no_members",
            "po.membership_row 1 monitor_three collection named_no_members",
            "po.membership_row 2 other withheld named_no_members",
            "po.su4_doc snapshot complete none",
        ]
    );
}

#[test]
fn a_named_member_of_an_other_role_twin_reads_as_before() {
    assert_eq!(
        read("mw-5t-member-named-other-role"),
        [
            "po.membership_row 0 monitor_three collection named_no_members",
            "po.membership_row 1 monitor_three collection named_no_members",
            "po.membership_row 2 other other named_no_members",
            "po.su4_doc snapshot complete none",
        ]
    );
}

#[test]
fn a_withheld_roleid_beside_rows_that_hold_leaves_the_members_unknown() {
    assert_eq!(
        read("mw-6-roleid-withheld-on-holds"),
        [
            "po.membership_row 0 data other members_unknown",
            "po.membership_row 1 monitor_three collection members_unknown",
            "po.membership_row 2 monitor_three monitor members_unknown",
            "po.membership_row 3 monitor_three collection members_unknown",
            "po.membership_row 4 monitor_three monitor members_unknown",
            "po.membership_row 5 monitor_three monitor members_unknown",
            "po.membership_row 6 withheld other members_unknown",
            "po.su4_doc snapshot complete some",
        ]
    );
}

#[test]
fn a_named_roleid_beside_rows_that_hold_twin_reads_as_before() {
    assert_eq!(
        read("mw-6t-roleid-named-on-holds"),
        [
            "po.membership_row 0 data other named_no_members",
            "po.membership_row 1 monitor_three collection named_no_members",
            "po.membership_row 2 monitor_three monitor named_no_members",
            "po.membership_row 3 monitor_three collection named_no_members",
            "po.membership_row 4 monitor_three monitor named_no_members",
            "po.membership_row 5 monitor_three monitor named_no_members",
            "po.membership_row 6 other other named_no_members",
            "po.su4_doc snapshot complete some",
        ]
    );
}

#[test]
fn a_named_member_of_a_withheld_collection_role_may_be_that_role() {
    assert_eq!(
        read("mw-7-collection-role-withheld-named-member"),
        ["po.membership_row 0 monitor_three other withheld", "po.su4_doc snapshot complete name_withheld"]
    );
}

#[test]
fn a_named_member_of_a_named_collection_role_twin_reads_as_before() {
    assert_eq!(
        read("mw-7t-collection-role-named-named-member"),
        ["po.membership_row 0 monitor_three other named_no_members", "po.su4_doc snapshot complete some"]
    );
}

#[test]
fn a_collection_role_the_side_file_withholds_is_withheld_beside_a_named_member() {
    assert_eq!(
        read("mw-8-side-role-withheld-named-member"),
        ["po.membership_row 0 monitor_three other withheld", "po.su4_doc snapshot complete name_withheld"]
    );
}

#[test]
fn a_collection_role_the_snapshot_withholds_is_withheld_beside_a_named_member() {
    assert_eq!(
        read("mw-9-snapshot-role-withheld-named-member"),
        ["po.membership_row 0 monitor_three other withheld", "po.su4_doc snapshot complete name_withheld"]
    );
}

#[test]
fn a_collection_role_the_side_file_withholds_is_not_the_name_the_snapshot_gives() {
    assert_eq!(
        read("mw-10-side-role-withheld-collection-member"),
        ["po.membership_row 0 monitor_three other withheld", "po.su4_doc snapshot complete name_withheld"]
    );
}

#[test]
fn a_collection_role_the_snapshot_withholds_is_not_the_name_the_side_file_gives() {
    assert_eq!(
        read("mw-11-snapshot-role-withheld-collection-member"),
        ["po.membership_row 0 monitor_three other withheld", "po.su4_doc snapshot complete name_withheld"]
    );
}

#[test]
fn a_monitoring_member_of_a_collection_role_the_side_file_withholds_is_not_observed() {
    assert_eq!(
        read("mw-12-side-role-withheld-monitor-member"),
        ["po.membership_row 0 monitor_three monitor withheld", "po.su4_doc snapshot complete name_withheld"]
    );
}

#[test]
fn a_monitoring_member_of_a_collection_role_the_snapshot_withholds_is_not_observed() {
    assert_eq!(
        read("mw-13-snapshot-role-withheld-monitor-member"),
        ["po.membership_row 0 monitor_three monitor withheld", "po.su4_doc snapshot complete name_withheld"]
    );
}

#[test]
fn a_monitoring_collection_role_named_in_both_files_twin_is_its_own_row() {
    assert_eq!(
        read("mw-12t-collection-role-monitor-named"),
        ["po.membership_row 0 monitor_three collection named_no_members", "po.su4_doc snapshot complete none"]
    );
}
