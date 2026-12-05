//! The planted cases of the memberships by name (po.member_named, po.member_doc) and the policies (po.policy_item,
//! po.policy_role, po.policy_doc): each maker driven through its step on small planted bundles, every fact it makes
//! held to a line written before the makers were. A step is found by its name as the driver's lines write it.

use crate::eval::kinds::KindList;
use crate::json::Value;
use crate::trunk::step::{Handed, Input, Optional, PoInput};

/// The operands of the five kinds, in order, as the kinds file holds them.
const KINDS: [(&str, &[&str]); 5] = [
    (
        "po.member_named",
        &["index", "member", "role", "admin", "inherit", "set", "grantor", "grantor_word", "member_word"],
    ),
    (
        "po.member_doc",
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
    ),
    ("po.policy_item", &["index", "schema", "relation", "name", "command", "mode", "roles_word"]),
    ("po.policy_role", &["policy", "place", "role"]),
    ("po.policy_doc", &["doc", "policies_read", "list_word", "any_policy", "any_not_read", "any_witness"]),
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

fn handed(t: &str) -> Optional {
    Optional::Handed(t.as_bytes().to_vec())
}

fn roster_file() -> Vec<u8> {
    let path = std::path::Path::new("profiles/pg-observed/ROSTER.json");
    std::fs::read(path).unwrap_or_else(|e| panic!("{}: {e}", path.display()))
}

/// The facts the step of this name makes of the planted snapshot and side file, one line a fact: the kind, then its
/// values, a text value as written (`<>` for the empty text).
fn made(step: &str, snapshot: &str, sidecar: Optional) -> Vec<String> {
    let input = Input::Po(PoInput {
        roster: roster_file(),
        snapshot: handed(snapshot),
        // the planted side files were written before the rows rule: each bare whole item gains its count
        sidecar: match sidecar {
            Optional::Handed(b) => {
                handed(&super::listed::with_rows(snapshot, std::str::from_utf8(&b).expect("a planted text")))
            }
            other => other,
        },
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
                    _ => panic!("a value of another type"),
                })
                .collect();
            format!("{} {}", m.kind, v.join(" "))
        })
        .collect()
}

/// A side file of this release number whose `entries` hold these items, written as JSON.
fn side(num: &str, entries: &str) -> Optional {
    handed(&format!(r#"{{"server":{{"server_version_num":"{num}"}},"role":"assure","entries":[{entries}]}}"#))
}

/// The planted roles: `assure` (the collection role) and `app` and `grp` no superusers, `boss` a superuser, `odd` with
/// no `rolsuper`.
const ROLES: &str = r#"[{"rolname":"assure","rolsuper":false},{"rolname":"app","rolsuper":false},
    {"rolname":"grp","rolsuper":false},{"rolname":"boss","rolsuper":true},{"rolname":"odd"},
    {"rolname":"pg_signal_backend","rolsuper":false}]"#;

fn snapshot(views: &str, roles: &str, memberships: &str, policies: &str) -> String {
    format!(
        r#"{{"collection":{{"role":"assure","unreadable_views":{views}}},"roles":{roles},"memberships":{memberships},"policies":{policies}}}"#,
    )
}

/// Memberships at 16: `grp` a member of pg_signal_backend, `app` of `grp` (so of pg_signal_backend through it), `boss`
/// (a superuser) of pg_signal_backend, the collection role of pg_read_all_stats with no grantor.
const EDGES_16: &str = r#"[
    {"member":"grp","roleid":"pg_signal_backend","admin_option":false,"inherit_option":true,"set_option":false,"grantor":"boss"},
    {"member":"app","roleid":"grp","admin_option":true,"inherit_option":false,"set_option":true,"grantor":"boss"},
    {"member":"boss","roleid":"pg_signal_backend","admin_option":false,"inherit_option":true,"set_option":true,"grantor":"boss"},
    {"member":"assure","roleid":"pg_read_all_stats","admin_option":false,"inherit_option":"yes","set_option":null,"grantor":null}]"#;

const WHOLE_M: &str = r#"{"key":"memberships","status":"observed"}"#;
const EMPTY_M: &str = r#"{"key":"memberships","status":"observed_empty"}"#;

#[test]
fn memberships_by_name_at_16_and_the_signal_role_through_another() {
    let s = snapshot("[]", ROLES, EDGES_16, "[]");
    assert_eq!(
        made("member_named", &s, side("160015", WHOLE_M)),
        [
            "po.member_named 0 grp pg_signal_backend false true false boss text other",
            "po.member_named 1 app grp true false true boss text other",
            "po.member_named 2 boss pg_signal_backend false true true boss text other",
            "po.member_named 3 assure pg_read_all_stats false not_boolean null <> null collection",
        ]
    );
    // the served reader: app, through grp, the first non-superuser member by name (cve_rules.py:419-439)
    assert_eq!(
        made("member_doc", &s, side("160015", WHOLE_M)),
        ["po.member_doc snapshot complete observed assure named present none app"]
    );
}

#[test]
fn before_16_the_inherit_and_set_options_are_not_in_the_major() {
    let edges = r#"[{"member":"app","roleid":"pg_signal_backend","admin_option":false,"grantor":"boss"}]"#;
    let s = snapshot("[]", ROLES, edges, "[]");
    assert_eq!(
        made("member_named", &s, side("150010", WHOLE_M)),
        ["po.member_named 0 app pg_signal_backend false not_in_major not_in_major boss text other"]
    );
    // a release not read: the options' words say the major was not read
    let none = Optional::NotHanded;
    assert_eq!(
        made("member_named", &s, none),
        ["po.member_named 0 app pg_signal_backend false major_not_read major_not_read boss text other"]
    );
    // the edge stands whatever the side file: a member that is read is present
    assert_eq!(
        made("member_doc", &s, Optional::NotHanded),
        ["po.member_doc snapshot complete entries_unread assure side_file_not_read present none app"]
    );
}

/// COMMON-2 rule 1: the list is there and empty, but the side file holds no item for it: never absent.
#[test]
fn an_empty_list_the_collector_did_not_list_is_not_read_whole() {
    let s = snapshot("[]", ROLES, "[]", "[]");
    assert_eq!(made("member_named", &s, side("160015", "")), Vec::<String>::new());
    assert_eq!(
        made("member_doc", &s, side("160015", "")),
        ["po.member_doc snapshot complete not_listed assure named not_read list_not_whole <>"]
    );
    let twice = format!("{WHOLE_M},{WHOLE_M}");
    assert_eq!(
        made("member_doc", &s, side("160015", &twice)),
        ["po.member_doc snapshot complete twice assure named not_read list_not_whole <>"]
    );
    assert_eq!(
        made("member_doc", &s, side("160015", EMPTY_M)),
        ["po.member_doc snapshot complete observed_empty assure named absent none <>"]
    );
    // the view not read: whatever the side file says
    let s = snapshot(r#"["pg_auth_members"]"#, ROLES, "[]", "[]");
    assert_eq!(
        made("member_doc", &s, side("160015", EMPTY_M)),
        ["po.member_doc snapshot complete view_unreadable assure named not_read list_not_whole <>"]
    );
}

/// The precondition on another role than the advisory names, and members all superusers: absent, on a list read
/// whole.
#[test]
fn members_of_other_roles_or_superusers_alone_are_absent() {
    let edges = r#"[{"member":"app","roleid":"pg_read_all_data","admin_option":false,"inherit_option":true,"set_option":true,"grantor":"boss"},
        {"member":"boss","roleid":"pg_signal_backend","admin_option":false,"inherit_option":true,"set_option":true,"grantor":"boss"}]"#;
    let s = snapshot("[]", ROLES, edges, "[]");
    assert_eq!(
        made("member_doc", &s, side("160015", WHOLE_M)),
        ["po.member_doc snapshot complete observed assure named absent none <>"]
    );
}

#[test]
fn a_member_whose_superuser_flag_is_not_read_is_not_read() {
    let edges = r#"[{"member":"odd","roleid":"pg_signal_backend","admin_option":false,"inherit_option":true,"set_option":true,"grantor":"boss"}]"#;
    let s = snapshot("[]", ROLES, edges, "[]");
    assert_eq!(
        made("member_doc", &s, side("160015", WHOLE_M)),
        ["po.member_doc snapshot complete observed assure named not_read rolsuper_not_read <>"]
    );
    let s = snapshot("[]", "{}", edges, "[]");
    assert_eq!(
        made("member_doc", &s, side("160015", WHOLE_M)),
        ["po.member_doc snapshot complete observed assure named not_read roles_not_read <>"]
    );
}

#[test]
fn a_section_not_a_list_or_a_row_not_read_writes_no_edge() {
    let s = snapshot("[]", ROLES, "{}", "[]");
    assert_eq!(made("member_named", &s, side("160015", WHOLE_M)), Vec::<String>::new());
    assert_eq!(
        made("member_doc", &s, side("160015", WHOLE_M)),
        ["po.member_doc snapshot unread observed_beside_none assure named not_read memberships_not_read <>"]
    );
    let s = snapshot("[]", ROLES, r#"["x"]"#, "[]");
    assert_eq!(made("member_named", &s, side("160015", WHOLE_M)), Vec::<String>::new());
    assert_eq!(
        made("member_doc", &s, side("160015", WHOLE_M)),
        ["po.member_doc snapshot row_unreadable observed assure named not_read row_unreadable <>"]
    );
    // a row read beside one not read: the edge it shows is present, as the served reader reads it
    let s = snapshot("[]", ROLES, r#"["x",{"member":"app","roleid":"pg_signal_backend"}]"#, "[]");
    assert_eq!(made("member_named", &s, side("160015", WHOLE_M)), Vec::<String>::new());
    assert_eq!(
        made("member_doc", &s, side("160015", WHOLE_M)),
        ["po.member_doc snapshot row_unreadable observed assure named present none app"]
    );
    // no collection role named
    let s = r#"{"collection":{"unreadable_views":[]},"memberships":[]}"#;
    assert_eq!(
        made("member_doc", s, side("160015", EMPTY_M)),
        ["po.member_doc snapshot complete observed_empty <> not_named absent none <>"]
    );
}

const POLICIES: &str = r#"[
    {"polname":"p1","polrelid":"t","schema":"public","polcmd":"r","polpermissive":true,"polroles":["public"]},
    {"polname":"p2","polrelid":"t","schema":"app","polcmd":"*","polpermissive":false,"polroles":["app","boss"]},
    {"polname":"p3","polrelid":"u","schema":"app","polcmd":"x","polpermissive":"yes","polroles":"app"},
    {"polname":"p4","polrelid":"u","schema":"app","polcmd":"a","polpermissive":true,"polroles":[]},
    {"polname":"p5","polrelid":"u","schema":"app","polcmd":"w","polpermissive":true,"polroles":["app",1]},
    {"polname":"p6","polrelid":"u","schema":"app","polcmd":"d","polpermissive":null,"polroles":["app"]}]"#;
const WHOLE_P: &str = r#"{"key":"policies","status":"observed"}"#;
const EMPTY_P: &str = r#"{"key":"policies","status":"observed_empty"}"#;

#[test]
fn each_policy_its_relation_command_mode_and_roles() {
    let s = snapshot("[]", ROLES, "[]", POLICIES);
    assert_eq!(
        made("policy_item", &s, side("160015", WHOLE_P)),
        [
            "po.policy_item 0 public t p1 select permissive listed",
            "po.policy_item 1 app t p2 all restrictive listed",
            "po.policy_item 2 app u p3 other not_boolean unreadable",
            "po.policy_item 3 app u p4 insert permissive empty",
            "po.policy_item 4 app u p5 update permissive unreadable",
            "po.policy_item 5 app u p6 delete not_boolean listed",
        ]
    );
    assert_eq!(
        made("policy_role", &s, side("160015", WHOLE_P)),
        [
            "po.policy_role 0 0 public",
            "po.policy_role 1 0 app",
            "po.policy_role 1 1 boss",
            "po.policy_role 5 0 app",
        ]
    );
    // the served reader: the first policy row with a name (cve_rules.py:479-489)
    assert_eq!(
        made("policy_doc", &s, side("160015", WHOLE_P)),
        ["po.policy_doc snapshot complete observed present none p1"]
    );
}

/// COMMON-2 rule 1 on the policies: empty and listed as `observed_empty` is absent; empty and not listed, listed
/// twice or its view not read, never.
#[test]
fn no_policy_is_absent_only_on_the_collectors_word() {
    let s = snapshot("[]", ROLES, "[]", "[]");
    assert_eq!(made("policy_item", &s, side("160015", EMPTY_P)), Vec::<String>::new());
    assert_eq!(
        made("policy_doc", &s, side("160015", EMPTY_P)),
        ["po.policy_doc snapshot complete observed_empty absent none <>"]
    );
    assert_eq!(
        made("policy_doc", &s, side("160015", "")),
        ["po.policy_doc snapshot complete not_listed not_read list_not_whole <>"]
    );
    let twice = format!("{EMPTY_P},{EMPTY_P}");
    assert_eq!(
        made("policy_doc", &s, side("160015", &twice)),
        ["po.policy_doc snapshot complete twice not_read list_not_whole <>"]
    );
    assert_eq!(
        made("policy_doc", &s, Optional::NotHanded),
        ["po.policy_doc snapshot complete entries_unread not_read side_file_not_read <>"]
    );
    let s = snapshot(r#"["pg_policy"]"#, ROLES, "[]", "[]");
    assert_eq!(
        made("policy_doc", &s, side("160015", EMPTY_P)),
        ["po.policy_doc snapshot complete view_unreadable not_read list_not_whole <>"]
    );
    let s = snapshot("7", ROLES, "[]", "[]");
    assert_eq!(
        made("policy_doc", &s, side("160015", EMPTY_P)),
        ["po.policy_doc snapshot complete views_unknown not_read list_not_whole <>"]
    );
}

#[test]
fn a_policies_section_not_read_writes_no_item() {
    let s = r#"{"collection":{"role":"assure","unreadable_views":[]}}"#;
    assert_eq!(made("policy_item", s, side("160015", WHOLE_P)), Vec::<String>::new());
    assert_eq!(
        made("policy_doc", s, side("160015", WHOLE_P)),
        ["po.policy_doc snapshot unread observed_beside_none not_read policies_not_read <>"]
    );
    let s = snapshot("[]", ROLES, "[]", r#"[{"polname":"p1","polrelid":"t"}]"#);
    assert_eq!(made("policy_item", &s, side("160015", WHOLE_P)), Vec::<String>::new());
    assert_eq!(made("policy_role", &s, side("160015", WHOLE_P)), Vec::<String>::new());
    // a policy whose row is not read whole still stands, as the served reader reads it
    assert_eq!(
        made("policy_doc", &s, side("160015", WHOLE_P)),
        ["po.policy_doc snapshot row_unreadable observed present none p1"]
    );
    let s = snapshot("[]", ROLES, "[]", r#"[3,{"polrelid":"t","schema":"app"}]"#);
    assert_eq!(
        made("policy_doc", &s, side("160015", WHOLE_P)),
        ["po.policy_doc snapshot row_unreadable observed not_read row_unreadable <>"]
    );
    // the snapshot not handed at all
    let input_none = r#"[1]"#;
    assert_eq!(
        made("policy_doc", input_none, side("160015", WHOLE_P)),
        ["po.policy_doc snapshot unread views_unknown not_read policies_not_read <>"]
    );
}

/// COMMON-3 rule 8 on the memberships: the collector's status read AGAINST the list the snapshot holds (listed.rs,
/// `word`). A crossed pair and an entries `rows` other than the list's count read not whole, each with its own word,
/// so no absence is read; one whole pair, its `rows` the count, still reads absent. A member observed is present
/// whatever the list's word, as the served reader reads it (cve_rules.py `pre_2023_5870` reads no side file).
#[test]
fn rule_8_the_memberships_pair_and_its_rows() {
    // one edge, a superuser's: absent on a list read whole
    let edges = r#"[{"member":"boss","roleid":"pg_signal_backend","admin_option":false,"inherit_option":true,"set_option":true,"grantor":"boss"}]"#;
    let s = snapshot("[]", ROLES, edges, "[]");
    let one = |status: &str, rows: &str| format!(r#"{{"key":"memberships","status":"{status}"{rows}}}"#);
    // observed_empty beside a row
    assert_eq!(
        made("member_doc", &s, side("160015", &one("observed_empty", ""))),
        ["po.member_doc snapshot complete empty_beside_rows assure named not_read list_not_whole <>"]
    );
    // rows differing from the count, and rows not a count
    assert_eq!(
        made("member_doc", &s, side("160015", &one("observed", r#","rows":2"#))),
        ["po.member_doc snapshot complete rows_differ assure named not_read list_not_whole <>"]
    );
    assert_eq!(
        made("member_doc", &s, side("160015", &one("observed", r#","rows":"1""#))),
        ["po.member_doc snapshot complete rows_differ assure named not_read list_not_whole <>"]
    );
    // the whole pair, its rows the count
    assert_eq!(
        made("member_doc", &s, side("160015", &one("observed", r#","rows":1"#))),
        ["po.member_doc snapshot complete observed assure named absent none <>"]
    );
    // observed beside an empty list
    let e = snapshot("[]", ROLES, "[]", "[]");
    assert_eq!(
        made("member_doc", &e, side("160015", &one("observed", ""))),
        ["po.member_doc snapshot complete observed_beside_none assure named not_read list_not_whole <>"]
    );
    assert_eq!(
        made("member_doc", &e, side("160015", &one("observed", r#","rows":0"#))),
        ["po.member_doc snapshot complete observed_beside_none assure named not_read list_not_whole <>"]
    );
    // observed_empty beside none, rows 0 or 1
    assert_eq!(
        made("member_doc", &e, side("160015", &one("observed_empty", r#","rows":0"#))),
        ["po.member_doc snapshot complete observed_empty assure named absent none <>"]
    );
    assert_eq!(
        made("member_doc", &e, side("160015", &one("observed_empty", r#","rows":1"#))),
        ["po.member_doc snapshot complete rows_differ assure named not_read list_not_whole <>"]
    );
    // a member observed is present whatever the pair
    let s = snapshot("[]", ROLES, EDGES_16, "[]");
    assert_eq!(
        made("member_doc", &s, side("160015", &one("observed_empty", ""))),
        ["po.member_doc snapshot complete empty_beside_rows assure named present none app"]
    );
    // the edges themselves are made as before: the list word gates no edge
    assert_eq!(made("member_named", &s, side("160015", &one("observed_empty", ""))).len(), 4);
}

/// COMMON-3 rule 8 on the policies: as on the memberships. A policy observed is present whatever the pair.
#[test]
fn rule_8_the_policies_pair_and_its_rows() {
    let one = |status: &str, rows: &str| format!(r#"{{"key":"policies","status":"{status}"{rows}}}"#);
    let e = snapshot("[]", ROLES, "[]", "[]");
    // observed beside an empty list
    assert_eq!(
        made("policy_doc", &e, side("160015", &one("observed", ""))),
        ["po.policy_doc snapshot complete observed_beside_none not_read list_not_whole <>"]
    );
    assert_eq!(
        made("policy_doc", &e, side("160015", &one("observed", r#","rows":0"#))),
        ["po.policy_doc snapshot complete observed_beside_none not_read list_not_whole <>"]
    );
    // observed_empty, rows other than the count
    assert_eq!(
        made("policy_doc", &e, side("160015", &one("observed_empty", r#","rows":2"#))),
        ["po.policy_doc snapshot complete rows_differ not_read list_not_whole <>"]
    );
    // the whole pair
    assert_eq!(
        made("policy_doc", &e, side("160015", &one("observed_empty", r#","rows":0"#))),
        ["po.policy_doc snapshot complete observed_empty absent none <>"]
    );
    // beside rows: observed_empty is crossed, rows differing is not whole; the policy observed is present
    let s = snapshot("[]", ROLES, "[]", POLICIES);
    assert_eq!(
        made("policy_doc", &s, side("160015", &one("observed_empty", ""))),
        ["po.policy_doc snapshot complete empty_beside_rows present none p1"]
    );
    assert_eq!(
        made("policy_doc", &s, side("160015", &one("observed", r#","rows":5"#))),
        ["po.policy_doc snapshot complete rows_differ present none p1"]
    );
    assert_eq!(
        made("policy_doc", &s, side("160015", &one("observed", r#","rows":6"#))),
        ["po.policy_doc snapshot complete observed present none p1"]
    );
    // the items are made as before: the list word gates no item
    assert_eq!(made("policy_item", &s, side("160015", &one("observed_empty", ""))).len(), 6);
}
