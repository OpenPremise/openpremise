//! The planted cases of a name the collector withheld (mod.rs, `name_withheld`) in the relation bases, a function's
//! own search_path, the policies and the replication lists, read from the case folders
//! kernel/cases/check-pg-observed/tw-* (each a copy of the standing P1C case with one edit): each maker driven through
//! its step, every fact held to a line written before the mend. A withheld text is no name: no fact carries it as a
//! name, and the fact's word says `withheld`.

use crate::eval::kinds::KindList;
use crate::json::Value;
use crate::trunk::step::{Handed, Input, Optional, PoInput};

/// The operands of the kinds driven here, in order, as the kinds file holds them.
const KINDS: [(&str, &[&str]); 11] = [
    (
        "po.relation",
        &[
            "index",
            "schema",
            "relname",
            "relkind_word",
            "owner",
            "owner_word",
            "rowsecurity",
            "forcerowsecurity",
            "security_invoker",
            "security_barrier",
            "bases_word",
            "acl_word",
            "kin_word",
            "inherits_word",
            "objects_word",
            "section_word",
        ],
    ),
    ("po.schema_grant", &["schema", "index", "create", "grantee_word", "grantee"]),
    ("po.database_grant", &["datname", "index", "create", "grantee_word", "grantee"]),
    (
        "po.member_named",
        &["index", "member", "role", "admin", "inherit", "set", "grantor", "grantor_word", "member_word"],
    ),
    ("po.relation_base", &["relation", "index", "schema", "relname", "from_word", "objects_word"]),
    ("po.function_path_item", &["function", "index", "name"]),
    (
        "po.function_item",
        &["index", "schema", "schema_word", "proname", "arguments", "owner", "names_word", "definer_word", "path_word", "path_last", "acl_word"],
    ),
    ("po.policy_item", &["index", "schema", "relation", "name", "command", "mode", "roles_word"]),
    ("po.policy_role", &["policy", "place", "role"]),
    ("po.policy_doc", &["doc", "policies_read", "list_word", "any_policy", "any_not_read", "any_witness"]),
    ("po.repl_item", &["list", "index", "name", "schema", "relname", "word"]),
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

const NONE: [&str; 0] = [];

#[test]
fn the_named_control_reads_every_name() {
    let c = "tw-0-rich-named";
    assert_eq!(made("relation_base", c), ["po.relation_base 1 0 public t base_relations observed"]);
    assert_eq!(made("function_path_item", c), ["po.function_path_item 0 0 app", "po.function_path_item 0 1 public"]);
    assert_eq!(made("policy_item", c), ["po.policy_item 0 public t p1 select permissive listed"]);
    assert_eq!(made("policy_role", c), ["po.policy_role 0 0 app_login"]);
    assert_eq!(made("policy_doc", c), ["po.policy_doc snapshot complete observed present none p1"]);
    assert_eq!(
        made("repl_item", c),
        [
            "po.repl_item replication_slots 0 s1 null null logical",
            "po.repl_item publications 0 pub1 null null listed",
            "po.repl_item subscription_rels 0 sub1 public t listed",
        ]
    );
}

#[test]
fn a_withheld_base_is_no_base_name() {
    assert_eq!(made("relation_base", "tw-1-relation-base-withheld"), ["po.relation_base 1 0 null <> withheld observed"]);
}

#[test]
fn a_withheld_name_in_a_function_path_is_no_path() {
    let c = "tw-2-function-path-withheld";
    assert_eq!(made("function_path_item", c), NONE);
    let first = made("function_item", c).into_iter().next().expect("the first function");
    // the last three operands, path_word, path_last and acl_word (an argument list may hold a space)
    let v: Vec<&str> = first.rsplitn(4, ' ').collect();
    assert_eq!((v[2], v[1]), ("withheld", "null"), "{first}");
}

#[test]
fn a_withheld_policy_name_leaves_the_policies_unread_by_name() {
    let c = "tw-3-policy-name-withheld";
    assert_eq!(made("policy_item", c), NONE);
    assert_eq!(made("policy_role", c), NONE);
    assert_eq!(made("policy_doc", c), ["po.policy_doc snapshot name_withheld observed not_read name_withheld <>"]);
}

#[test]
fn a_withheld_policy_role_is_no_role() {
    let c = "tw-4-policy-role-withheld";
    assert_eq!(made("policy_item", c), ["po.policy_item 0 public t p1 select permissive withheld"]);
    assert_eq!(made("policy_role", c), NONE);
    assert_eq!(made("policy_doc", c), ["po.policy_doc snapshot complete observed present none p1"]);
}

#[test]
fn a_withheld_policy_name_is_never_the_witness() {
    let c = "tw-5-policy-witness-withheld";
    assert_eq!(made("policy_item", c), NONE);
    assert_eq!(made("policy_doc", c), ["po.policy_doc snapshot name_withheld observed present none p2"]);
}

#[test]
fn a_withheld_replication_name_is_no_name() {
    assert_eq!(
        made("repl_item", "tw-6-repl-names-withheld"),
        [
            "po.repl_item replication_slots 0 null null null withheld",
            "po.repl_item publications 0 null null null withheld",
            "po.repl_item subscription_rels 0 null null null withheld",
        ]
    );
}

/// The facts of the step whose line begins with this text.
fn line(step: &str, case: &str, start: &str) -> Vec<String> {
    made(step, case).into_iter().filter(|l| l.starts_with(start)).collect()
}

#[test]
fn a_withheld_relation_name_or_owner_is_no_name() {
    let c = "tw-11-relation-names-withheld";
    assert_eq!(
        made("relation", c),
        [
            "po.relation 0 null null table app_login text false false options_null options_null null null not_linked observed_empty observed name_withheld",
            "po.relation 1 public v view null withheld false false options_null options_null listed null not_linked observed_empty observed name_withheld",
        ]
    );
}

#[test]
fn a_withheld_function_schema_or_owner_is_no_name() {
    assert_eq!(
        line("function_item", "tw-12-function-names-withheld", "po.function_item 0 "),
        ["po.function_item 0 null withheld app_f x integer null withheld invoker set public null"]
    );
}

#[test]
fn a_withheld_grantee_or_grantor_is_no_name() {
    let c = "tw-13-grantees-withheld";
    assert_eq!(line("schema_grant", c, "po.schema_grant public 2 "), ["po.schema_grant public 2 false withheld null"]);
    assert_eq!(line("database_grant", c, "po.database_grant app_db "), ["po.database_grant app_db 0 false withheld null"]);
    assert_eq!(
        line("member_named", c, "po.member_named 0 "),
        ["po.member_named 0 backup pg_read_all_data false not_in_major not_in_major <> withheld other"]
    );
}

#[test]
fn a_withheld_relation_name_leaves_the_privilege_reading_unread() {
    // PRIV-1's reading takes the objects section's word: a withheld name is one the document says why for, not a stop
    let input = PoInput {
        roster: std::fs::read("profiles/pg-observed/ROSTER.json").expect("the roster"),
        snapshot: file("tw-11-relation-names-withheld", "catalog_snapshot.json"),
        sidecar: file("tw-11-relation-names-withheld", "COLLECTION-SIDECAR.json"),
        timing: Optional::NotHanded,
        command_line: Optional::NotHanded,
        declaration: Optional::NotHanded,
        clients: Optional::NotHanded,
        pg_hba_conf: Optional::NotHanded,
        postgresql_conf: Optional::NotHanded,
        postgresql_auto_conf: Optional::NotHanded,
    };
    let r = super::priv_read::read(&input).ok().expect("the reading does not stop");
    assert_eq!((r.lists, r.why), ("objects_not_whole", "name_withheld"));
}
