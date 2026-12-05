//! The planted cases of a role's name the collector withheld (its fixed text `<withheld: structured value>`, the
//! premise P-PG-COLLECTOR-ROLE-LIST's clause C6) and of a collector whose source the tree has not read: each maker of
//! the login and memberships family driven through its step on small planted bundles, every fact held to a line
//! written before the mend. A withheld text is no name: no witness, no collection role, never "no such role".

use crate::eval::kinds::KindList;
use crate::json::Value;
use crate::trunk::step::{Handed, Input, Optional, PoInput};

/// The operands of the kinds driven here, in order, as the kinds file holds them.
const KINDS: [(&str, &[&str]); 5] = [
    ("po.role_row", &["index", "can_login", "superuser", "member_word"]),
    ("po.cve_precondition", &["cve", "advisory", "word", "witness", "unread"]),
    (
        "po.collector",
        &["doc", "tool", "tool_word", "tool_sha256", "tool_sha256_word", "queries_sha256", "queries_sha256_word", "source_word"],
    ),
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
        sidecar,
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
                    Value::Null => "null".to_string(),
                    _ => panic!("a value of another type"),
                })
                .collect();
            format!("{} {}", m.kind, v.join(" "))
        })
        .collect()
}


/// The collector's fixed text in a role's name's place.
const W: &str = "<withheld: structured value>";
/// The program sum of the collector the premise names.
const SUM: &str = "2831fd0c6163a954dc05bae2d4b29d54617c912c091774779d19bcb344c80b7a";
/// The program sum of the next collector generation, whose source the tree has not read.
const NEXT: &str = "a61d0c8c219ea329f0db68b0754c340728433e20a06a7a45a501ff7672745974";

fn role(name: &str, login: bool, sup: bool) -> String {
    format!(r#"{{"rolname":"{name}","rolcanlogin":{login},"rolsuper":{sup}}}"#)
}

/// A snapshot with these roles (and memberships, where given), the collection role `coll` where given.
fn snap(coll: Option<&str>, roles: &[String], members: Option<&str>) -> String {
    let c = coll.map_or(String::new(), |r| format!(r#""role":"{r}","#));
    let m = members.map_or(String::new(), |m| format!(r#","memberships":{m}"#));
    format!(r#"{{"collection":{{{c}"unreadable_views":[]}},"roles":[{}]{m}}}"#, roles.join(","))
}

/// A side file: the collection role `coll` where given, the roles entry observed with its count, the memberships
/// entry observed with its count where given, and the collector's program sum where given.
fn side(coll: Option<&str>, roles: usize, members: Option<usize>, sum: Option<&str>) -> Optional {
    let c = coll.map_or(String::new(), |r| format!(r#""role":"{r}","#));
    let m = members.map_or(String::new(), |n| format!(r#",{{"key":"memberships","status":"observed","rows":{n}}}"#));
    let s = sum.map_or(String::new(), |s| format!(r#","tool_sha256":"{s}""#));
    let entries = format!(r#""entries":[{{"key":"roles","status":"observed","rows":{roles}}}{m}]"#);
    let collector = format!(r#""collector":{{"tool":"collect_pg.py"{s}}}"#);
    handed(&format!("{{{c}{entries},{collector}}}"))
}

/// The login precondition's line of the first CVE line: word, witness and what was not read.
fn pre(s: &str, d: Optional) -> String {
    let f = made("cve_precondition", s, d);
    let line = f.first().expect("four facts").clone();
    let parts: Vec<&str> = line.split(' ').collect();
    parts[3..].join(" ")
}

#[test]
fn the_withheld_collection_roles_own_row_is_no_witness() {
    // ADD-3 7 (a): the collection role named in both files; its own row's name the withheld text; no other login
    let roles = [role("postgres", true, true), role(W, true, false), role("app", false, false)];
    let s = snap(Some("assure"), &roles, None);
    assert_eq!(pre(&s, side(Some("assure"), 3, None, Some(SUM))), "not_read null role_name_withheld");
    assert_eq!(
        made("role_row", &s, side(Some("assure"), 3, None, Some(SUM))),
        ["po.role_row 0 true true other", "po.role_row 1 true false withheld", "po.role_row 2 false false other"]
    );
}

#[test]
fn a_collection_role_named_by_the_withheld_text_is_not_named() {
    // ADD-3 7 (b): the collection role's name the withheld text where the core reads it; another login withheld too
    let roles = [role("postgres", true, true), role(W, true, false), role(W, true, false)];
    let s = snap(Some(W), &roles, None);
    assert_eq!(pre(&s, side(Some(W), 3, None, Some(SUM))), "not_read null role_name_withheld");
    assert_eq!(
        made("role_row", &s, side(Some(W), 3, None, Some(SUM))),
        ["po.role_row 0 true true other", "po.role_row 1 true false withheld", "po.role_row 2 true false withheld"]
    );
    // the memberships maker names no collection role either
    let m = made("member_doc", &snap(Some(W), &roles, Some("[]")), side(Some(W), 3, Some(0), Some(SUM)));
    assert_eq!(m, ["po.member_doc snapshot complete observed_beside_none <> not_named not_read list_not_whole <>"]);
}

#[test]
fn one_withheld_login_beside_none_named_reads_no_absence_and_beside_a_named_one_names_it() {
    // the brief's item 2: the collection role named, with its own row (a superuser); one withheld non-superuser login
    let base = [role("postgres", true, true), role("assure", true, true), role(W, true, false)];
    let s = snap(Some("assure"), &base, None);
    assert_eq!(pre(&s, side(Some("assure"), 3, None, Some(SUM))), "not_read null role_name_withheld");
    // beside a named non-superuser login: present, the witness that role's own name, never the withheld text
    let mut more = base.to_vec();
    more.push(role("app", true, false));
    let s = snap(Some("assure"), &more, None);
    assert_eq!(pre(&s, side(Some("assure"), 4, None, Some(SUM))), "present app none");
    // a withheld row that is a superuser cannot be a login without superuser, whatever its name: it is passed over
    // and the absence is read as it would be without it
    let su = [role("postgres", true, true), role("assure", false, false), role(W, true, true)];
    let s = snap(Some("assure"), &su, None);
    assert_eq!(pre(&s, side(Some("assure"), 3, None, Some(SUM))), "absent null none");
    // the same list with the name read: absent, as before
    let named = [role("postgres", true, true), role("assure", false, false), role("dba", true, true)];
    let s = snap(Some("assure"), &named, None);
    assert_eq!(pre(&s, side(Some("assure"), 3, None, Some(SUM))), "absent null none");
}

#[test]
fn the_signal_lookup_matches_no_withheld_name() {
    // ADD-4 11: a non-superuser member of pg_signal_backend, withheld in both lists; a superuser withheld too
    let roles = [role("postgres", true, true), role("assure", false, false), role(W, true, true), role(W, false, false)];
    let edges = format!(r#"[{{"member":"{W}","roleid":"pg_signal_backend"}}]"#);
    let s = snap(Some("assure"), &roles, Some(&edges));
    let d = || side(Some("assure"), 4, Some(1), Some(SUM));
    assert_eq!(made("member_doc", &s, d()), ["po.member_doc snapshot complete observed assure named not_read name_withheld <>"]);
    assert_eq!(made("member_named", &s, d())[0].rsplit(' ').next(), Some("withheld"));
    // a row whose role is withheld: it may be pg_signal_backend, so no absence is read
    let edges = format!(r#"[{{"member":"assure","roleid":"{W}"}}]"#);
    let s = snap(Some("assure"), &roles, Some(&edges));
    assert_eq!(made("member_doc", &s, d()), ["po.member_doc snapshot complete observed assure named not_read name_withheld <>"]);
    assert_eq!(made("member_named", &s, d())[0].rsplit(' ').next(), Some("role_withheld"));
    // a named non-superuser member beside a withheld one: present, its own name the witness
    let edges = format!(r#"[{{"member":"{W}","roleid":"pg_signal_backend"}},{{"member":"assure","roleid":"pg_signal_backend"}}]"#);
    let s = snap(Some("assure"), &roles, Some(&edges));
    assert_eq!(
        made("member_doc", &s, side(Some("assure"), 4, Some(2), Some(SUM))),
        ["po.member_doc snapshot complete observed assure named present none assure"]
    );
    // the same edge with every name read: absent where the member is a superuser, as before
    let named = [role("postgres", true, true), role("assure", false, false), role("dba", true, true)];
    let edges = r#"[{"member":"dba","roleid":"pg_signal_backend"}]"#;
    let s = snap(Some("assure"), &named, Some(edges));
    assert_eq!(
        made("member_doc", &s, side(Some("assure"), 3, Some(1), Some(SUM))),
        ["po.member_doc snapshot complete observed assure named absent none <>"]
    );
}

#[test]
fn a_collector_the_tree_has_not_read_withholds_the_role_lists_wholeness() {
    let roles = [role("postgres", true, true), role("app", false, false)];
    let s = snap(None, &roles, None);
    // the named collector: its source is the premise's read
    assert_eq!(
        made("collector", &s, side(None, 2, None, Some(SUM))),
        [format!("po.collector sidecar collect_pg.py read {SUM} read null member_absent source_read")]
    );
    assert_eq!(pre(&s, side(None, 2, None, Some(SUM))), "absent null none");
    // the next collector's sum: not read by the tree
    assert!(made("collector", &s, side(None, 2, None, Some(NEXT)))[0].ends_with(" collector_unread"));
    assert_eq!(pre(&s, side(None, 2, None, Some(NEXT))), "not_read null collector_sum_not_named");
    // no sum stated
    assert!(made("collector", &s, side(None, 2, None, None))[0].ends_with(" sum_not_stated"));
    assert_eq!(pre(&s, side(None, 2, None, None)), "not_read null collector_sum_not_stated");
}
