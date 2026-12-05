//! The planted cases of the declared privilege queries (po.priv_query), their answers (po.priv_answer) and the line's
//! one document (po.priv_doc): each maker driven through its step on small planted bundles, every fact it makes held
//! to a line written before the makers were. A step is found by its name as the driver's lines write it. The served
//! reader's word for each bundle is said beside the core's, read from its code: its M1 explorer's `query_result` and
//! its assembler's `queries_reading` and A1 branch.

use crate::eval::kinds::KindList;
use crate::json::Value;
use crate::trunk::step::{Handed, Input, Optional, PoInput};

/// The operands of the three kinds, in order, as the kinds file holds them.
const KINDS: [(&str, &[&str]); 3] = [
    ("po.priv_query", &["index", "role", "object", "privilege", "form", "bind"]),
    ("po.priv_answer", &["index", "answer", "how", "witness", "unread"]),
    ("po.priv_doc", &["doc", "declaration", "queries", "lists", "why", "answer", "witness", "unread"]),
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

/// The facts the step of this name makes of the planted snapshot, side file and declaration, one line a fact: the
/// kind, then its values, a text value as written (`<>` for the empty text), `null` for a null.
fn made(step: &str, snapshot: &str, sidecar: &str, declaration: Optional) -> Vec<String> {
    let input = Input::Po(PoInput {
        roster: roster_file(),
        snapshot: handed(snapshot),
        sidecar: handed(sidecar),
        timing: Optional::NotHanded,
        command_line: Optional::NotHanded,
        declaration,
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
                    Value::Bool(b) => b.to_string(),
                    _ => panic!("a value of another type"),
                })
                .collect();
            format!("{} {}", m.kind, v.join(" "))
        })
        .collect()
}

/// The three makers' facts, in step order.
fn all(snapshot: &str, sidecar: &str, declaration: &Optional) -> Vec<String> {
    ["priv_query", "priv_answer", "priv_doc"]
        .iter()
        .flat_map(|s| made(s, snapshot, sidecar, declaration.clone()))
        .collect()
}

/// The program sum the role list's premise names (mod.rs, `ROLES_UNFILTERED_COLLECTOR`).
const SUM: &str = "2831fd0c6163a954dc05bae2d4b29d54617c912c091774779d19bcb344c80b7a";

/// A side file at this release number whose `entries` hold these items.
fn side(num: &str, entries: &str) -> String {
    format!(
        r#"{{"server":{{"server_version_num":"{num}"}},"role":"assure","collector":{{"tool_sha256":"{SUM}"}},"entries":[{entries}]}}"#,
    )
}

/// The three lists read whole, of the planted counts.
fn whole(objects: usize, roles: usize, memberships: usize) -> String {
    format!(
        r#"{{"key":"objects","status":"observed","rows":{objects}}},{{"key":"roles","status":"observed","rows":{roles}}},{{"key":"memberships","status":"observed","rows":{memberships}}}"#,
    )
}

/// The planted roles: `assure` (the collection role, no member of its own), `app` and `reader` logins, `grp` a group,
/// `boss` a superuser.
const ROLES: &str = r#"[{"rolname":"assure","rolsuper":false,"rolinherit":true,"rolcanlogin":true},
    {"rolname":"app","rolsuper":false,"rolinherit":true,"rolcanlogin":true},
    {"rolname":"grp","rolsuper":false,"rolinherit":true,"rolcanlogin":false},
    {"rolname":"reader","rolsuper":false,"rolinherit":true,"rolcanlogin":true},
    {"rolname":"boss","rolsuper":true,"rolinherit":true,"rolcanlogin":true}]"#;

/// At 16: `app` a member of `grp` with inherit and set; `reader` of `grp` with set and no inherit.
const EDGES: &str = r#"[{"member":"app","roleid":"grp","admin_option":false,"inherit_option":true,"set_option":true},
    {"member":"reader","roleid":"grp","admin_option":false,"inherit_option":false,"set_option":true}]"#;

/// One row of `objects` in the section's nine columns.
fn object(schema: &str, relname: &str, owner: &str, relacl: &str) -> String {
    format!(
        r#"{{"relname":"{relname}","schema":"{schema}","relkind":"r","owner":"{owner}","relacl":{relacl},"relrowsecurity":false,"relforcerowsecurity":false,"reloptions":null,"base_tables":null}}"#,
    )
}

/// `orders` grants SELECT to `grp`; `ledger` SELECT to all (PUBLIC); `notes`, owned by `app`, has the default list.
fn objects() -> String {
    format!(
        "[{},{},{}]",
        object("public", "orders", "boss", r#"["boss=arwd/boss","grp=r/boss"]"#),
        object("public", "ledger", "boss", r#"["boss=arwd/boss","=r/boss"]"#),
        object("public", "notes", "app", "null"),
    )
}

fn snapshot(views: &str, roles: &str, memberships: &str, objects: &str) -> String {
    format!(
        r#"{{"collection":{{"role":"assure","unreadable_views":{views}}},"roles":{roles},"memberships":{memberships},"objects":{objects}}}"#,
    )
}

fn queries(rows: &[(&str, &str, &str)]) -> Optional {
    let rows: Vec<String> = rows
        .iter()
        .map(|(role, object, privilege)| {
            format!(r#"{{"role":"{role}","object":"{object}","privilege":"{privilege}"}}"#)
        })
        .collect();
    handed(&format!(r#"{{"privilege_queries":[{}]}}"#, rows.join(",")))
}

/// Every declared query held: the served reader's M1 answers direct, inherited and after_set, and the row holds
/// (assemble.py `queries_reading`); the core's document answers held, which the line's row reads as holds.
#[test]
fn every_declared_query_held_holds() {
    let s = snapshot("[]", ROLES, EDGES, &objects());
    let decl = queries(&[
        ("app", "orders", "SELECT"),
        ("app", "ledger", "SELECT"),
        ("reader", "orders", "SELECT"),
        ("boss", "notes", "DELETE"),
        ("app", "notes", "UPDATE"),
    ]);
    assert_eq!(
        all(&s, &side("160015", &whole(3, 5, 2)), &decl),
        [
            "po.priv_query 0 app orders SELECT read bound",
            "po.priv_query 1 app ledger SELECT read bound",
            "po.priv_query 2 reader orders SELECT read bound",
            "po.priv_query 3 boss notes DELETE read bound",
            "po.priv_query 4 app notes UPDATE read bound",
            "po.priv_answer 0 held inherited grp=r/boss none",
            "po.priv_answer 1 held direct =r/boss none",
            "po.priv_answer 2 held after_set grp=r/boss none",
            "po.priv_answer 3 held superuser boss none",
            "po.priv_answer 4 held direct app none",
            "po.priv_doc declaration usable 5 none none held null none",
        ]
    );
}

/// A declared query not held: the served reader writes fails, naming every query not held, joined by `; ` (assemble.py
/// `queries_reading`, the not_held answers checked first); the core's document answers not_held with the same text.
#[test]
fn a_declared_query_not_held_fails_with_its_witness() {
    let s = snapshot("[]", ROLES, EDGES, &objects());
    let decl = queries(&[("app", "orders", "SELECT"), ("app", "orders", "INSERT"), ("reader", "ledger", "UPDATE")]);
    assert_eq!(
        all(&s, &side("160015", &whole(3, 5, 2)), &decl),
        [
            "po.priv_query 0 app orders SELECT read bound",
            "po.priv_query 1 app orders INSERT read bound",
            "po.priv_query 2 reader ledger UPDATE read bound",
            "po.priv_answer 0 held inherited grp=r/boss none",
            "po.priv_answer 1 not_held none null none",
            "po.priv_answer 2 not_held none null none",
            "po.priv_doc declaration usable 3 none none not_held app INSERT on orders; reader UPDATE on ledger none",
        ]
    );
}

/// No declaration: the served reader writes needs_intent (the A1 branch, assemble.py ~3092-3104); the core's
/// document says the declaration was not handed, writes no query and answers no_usable_declaration.
#[test]
fn no_declaration_needs_intent() {
    let s = snapshot("[]", ROLES, EDGES, &objects());
    let sc = side("160015", &whole(3, 5, 2));
    assert_eq!(
        all(&s, &sc, &Optional::NotHanded),
        ["po.priv_doc declaration not_handed 0 none none no_usable_declaration null none"]
    );
    // a declaration without the key, with an empty list, and with a list over the served cap of 32
    assert_eq!(
        all(&s, &sc, &handed(r#"{"tls_floor":"TLSv1.2"}"#)),
        ["po.priv_doc declaration key_absent 0 none none no_usable_declaration null none"]
    );
    assert_eq!(
        all(&s, &sc, &handed(r#"{"privilege_queries":[]}"#)),
        ["po.priv_doc declaration empty 0 none none no_usable_declaration null none"]
    );
    let many: Vec<(&str, &str, &str)> = (0..33).map(|_| ("app", "orders", "SELECT")).collect();
    assert_eq!(
        all(&s, &sc, &queries(&many)),
        ["po.priv_doc declaration over_cap 33 none none no_usable_declaration null none"]
    );
    assert_eq!(
        all(&s, &sc, &handed("{")),
        ["po.priv_doc declaration unreadable 0 none none no_usable_declaration null none"]
    );
}

/// A declaration of no usable form or binding: the served reader drops the key whole (derive_observed.py
/// `usable_queries`, and the form test at ~2671) and PRIV-1 keeps needs_intent; so does the core.
#[test]
fn a_row_not_usable_needs_intent() {
    let s = snapshot("[]", ROLES, EDGES, &objects());
    let sc = side("160015", &whole(3, 5, 2));
    let decl = queries(&[
        ("ghost", "orders", "SELECT"),
        ("app", "nowhere", "SELECT"),
        ("app", "orders", "TRUNCATE"),
        ("assure", "orders", "SELECT"),
        ("app", "orders", "SELECT"),
    ]);
    assert_eq!(
        all(&s, &sc, &decl),
        [
            "po.priv_query 0 ghost orders SELECT read role_not_a_role",
            "po.priv_query 1 app nowhere SELECT read object_not_a_relation",
            "po.priv_query 2 app orders TRUNCATE read privilege_not_a_table_privilege",
            "po.priv_query 3 assure orders SELECT read collection_role_set_aside",
            "po.priv_query 4 app orders SELECT read bound",
            "po.priv_doc declaration row_not_bound 5 none none no_usable_declaration null none",
        ]
    );
    let form = handed(r#"{"privilege_queries":[{"role":"app","object":"orders"},7]}"#);
    assert_eq!(
        all(&s, &sc, &form),
        [
            "po.priv_query 0 app orders null privilege_not_text form_not_read",
            "po.priv_query 1 null null null row_not_object form_not_read",
            "po.priv_doc declaration row_not_read 2 none none no_usable_declaration null none",
        ]
    );
    // a relname two schemas share cannot be bound to one of them (the served reader's #7998 drop)
    let shared = format!(
        "[{},{}]",
        object("public", "orders", "boss", r#"["grp=r/boss"]"#),
        object("other", "orders", "boss", "null")
    );
    let s2 = snapshot("[]", ROLES, EDGES, &shared);
    assert_eq!(
        all(&s2, &side("160015", &whole(2, 5, 2)), &queries(&[("app", "orders", "SELECT")])),
        [
            "po.priv_query 0 app orders SELECT read object_name_shared",
            "po.priv_doc declaration row_not_bound 1 none none no_usable_declaration null none",
        ]
    );
}

/// The role list not read whole: the collector listed no entry for it (COMMON-2 rule 1), so no absence of a grant is
/// read and nothing is answered: not established, never holds, never fails. The served reader gates the section and
/// refuses M1 there (needs_intent); both read not established.
#[test]
fn a_role_list_not_whole_is_not_established() {
    let s = snapshot("[]", ROLES, EDGES, &objects());
    let entries = r#"{"key":"objects","status":"observed","rows":3},{"key":"memberships","status":"observed","rows":2}"#;
    let decl = queries(&[("app", "orders", "SELECT"), ("app", "orders", "INSERT")]);
    assert_eq!(
        all(&s, &side("160015", entries), &decl),
        [
            "po.priv_query 0 app orders SELECT read not_read",
            "po.priv_query 1 app orders INSERT read not_read",
            "po.priv_doc declaration lists_not_read 2 roles_not_whole roles_not_listed not_read null none",
        ]
    );
    // the collector's sum not the one the role list's premise names
    let other = side("160015", &whole(3, 5, 2)).replace(SUM, &"0".repeat(64));
    assert_eq!(
        made("priv_doc", &s, &other, decl.clone()),
        ["po.priv_doc declaration lists_not_read 2 roles_not_whole collector_sum_not_named not_read null none"]
    );
    // the memberships list crossed (observed beside an empty list), and the objects list cut by its view
    let crossed = snapshot("[]", ROLES, "[]", &objects());
    assert_eq!(
        made("priv_doc", &crossed, &side("160015", &whole(3, 5, 0)), decl.clone()),
        ["po.priv_doc declaration lists_not_read 2 memberships_not_whole crossed_empty not_read null none"]
    );
    let cut = snapshot(r#"["pg_class"]"#, ROLES, EDGES, &objects());
    assert_eq!(
        made("priv_doc", &cut, &side("160015", &whole(3, 5, 2)), decl.clone()),
        ["po.priv_doc declaration lists_not_read 2 objects_not_whole view_unreadable not_read null none"]
    );
    // a role row without its rolsuper: a row skipped is never a whole list (COMMON-3 rule 9)
    let odd = ROLES.replace(r#""rolname":"grp","rolsuper":false"#, r#""rolname":"grp""#);
    let s3 = snapshot("[]", &odd, EDGES, &objects());
    assert_eq!(
        made("priv_doc", &s3, &side("160015", &whole(3, 5, 2)), decl),
        ["po.priv_doc declaration lists_not_read 2 roles_not_whole role_row_unreadable not_read null none"]
    );
}

/// The served explorer's two gaps read not_read here, each with its word: a grant to pg_database_owner (its
/// missing_premise) and a role that reaches pg_read_all_data with no grant (its missing_method). A not_held query
/// beside them still decides the document, as the served reader checks not_held first.
#[test]
fn the_served_gaps_are_not_read_and_a_not_held_beside_them_decides() {
    let roles = ROLES.replace(
        "]",
        r#",{"rolname":"pg_database_owner","rolsuper":false,"rolinherit":true,"rolcanlogin":false},
        {"rolname":"pg_read_all_data","rolsuper":false,"rolinherit":true,"rolcanlogin":false}]"#,
    );
    let edges = EDGES.replace(
        "]",
        r#",{"member":"reader","roleid":"pg_read_all_data","admin_option":false,"inherit_option":true,"set_option":true}]"#,
    );
    let objs = format!(
        "[{},{}]",
        object("public", "orders", "boss", r#"["boss=arwd/boss","pg_database_owner=r/boss"]"#),
        object("public", "ledger", "boss", r#"["boss=arwd/boss"]"#),
    );
    let s = snapshot("[]", &roles, &edges, &objs);
    let sc = side("160015", &whole(2, 7, 3));
    let decl = queries(&[("app", "orders", "SELECT"), ("reader", "ledger", "SELECT")]);
    assert_eq!(
        all(&s, &sc, &decl),
        [
            "po.priv_query 0 app orders SELECT read bound",
            "po.priv_query 1 reader ledger SELECT read bound",
            "po.priv_answer 0 not_read none null database_owner_grant",
            "po.priv_answer 1 not_read none null broad_data_role",
            "po.priv_doc declaration usable 2 none none not_read null database_owner_grant",
        ]
    );
    let decl = queries(&[("app", "orders", "SELECT"), ("app", "ledger", "SELECT")]);
    assert_eq!(
        made("priv_doc", &s, &sc, decl),
        ["po.priv_doc declaration usable 2 none none not_held app SELECT on ledger database_owner_grant"]
    );
}

/// Before 16 the memberships carry no options: inheritance follows the member's own rolinherit, and SET is always
/// open (the served explorer's `closure` below 16).
#[test]
fn before_16_inheritance_follows_the_role() {
    let roles = ROLES.replace(r#""rolname":"app","rolsuper":false,"rolinherit":true"#, r#""rolname":"app","rolsuper":false,"rolinherit":false"#);
    let edges = r#"[{"member":"app","roleid":"grp","admin_option":false}]"#;
    let s = snapshot("[]", &roles, edges, &objects());
    let decl = queries(&[("app", "orders", "SELECT")]);
    assert_eq!(
        made("priv_answer", &s, &side("150010", &whole(3, 5, 1)), decl),
        ["po.priv_answer 0 held after_set grp=r/boss none"]
    );
}
