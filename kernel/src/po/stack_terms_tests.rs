//! The planted cases of the stack-wide terms: each maker driven through its step on small planted bundles, every
//! fact held to a line written before the mend. A security_invoker of another spelling is `other_value`; the default
//! search path is split as the server splits it; a boolean written in a file or on the command line is read as the
//! server reads it; the extensions' view list, the subscriptions' two keys and the databases' list are read as their
//! fellows are; a withheld roles row that cannot be the login looked for decides nothing.

use crate::eval::kinds::KindList;
use crate::json::Value;
use crate::trunk::step::{Handed, Input, Optional, PoInput};

/// The operands of the kinds driven here, in order, as the kinds file holds them.
const KINDS: [(&str, &[&str]); 10] = [
    ("po.database_row", &["datname", "current_word", "allowconn_word", "owner_word", "owner", "datacl_state"]),
    ("po.database_doc", &["doc", "databases_read", "current_word", "owner_word", "owner", "datacl_state"]),
    (
        "po.relation",
        &[
            "index", "schema", "relname", "relkind_word", "owner", "owner_word", "rowsecurity", "forcerowsecurity",
            "security_invoker", "security_barrier", "bases_word", "acl_word", "kin_word", "inherits_word", "objects_word",
            "section_word",
        ],
    ),
    ("po.schema_doc", &["doc", "schemas_read", "search_path_read"]),
    ("po.schema_row", &["schema", "system_word", "owner_word", "owner", "acl_state", "search_path_word"]),
    (
        "po.setting",
        &["name", "value", "source", "not_read", "section", "truth", "row_source", "row_file", "row_line", "pending_restart"],
    ),
    ("po.extension", &["extname", "extensions_read", "members_read", "databases_read", "others"]),
    (
        "po.repl_doc",
        &["doc", "physical_slots", "publications", "subscription_rels", "subscriptions", "server_channels", "privilege_test"],
    ),
    (
        "po.member_doc",
        &[
            "doc", "memberships_read", "list_word", "collection_role", "collection_word", "signal_backend", "signal_not_read",
            "signal_witness",
        ],
    ),
    ("po.cve_precondition", &["cve", "advisory", "word", "witness", "unread"]),
];

fn kinds() -> KindList {
    use crate::eval::kinds::{KindDecl, KindFile, Operand, OperandType, Sort, Writer};
    let operand = |name: &str| Operand {
        name: name.to_string(),
        ty: OperandType::String,
        nullable: true,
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

fn opt(t: Option<&str>) -> Optional {
    t.map_or(Optional::NotHanded, |t| Optional::Handed(t.as_bytes().to_vec()))
}

fn roster_file() -> Vec<u8> {
    let path = std::path::Path::new("profiles/pg-observed/ROSTER.json");
    std::fs::read(path).unwrap_or_else(|e| panic!("{}: {e}", path.display()))
}

/// The facts the step of this name makes of the planted snapshot, side file and settings file, one line a fact: the
/// kind, then its values, a text value as written (`<>` for the empty text).
fn made(step: &str, snapshot: &str, sidecar: Option<&str>, conf: Option<&str>) -> Vec<String> {
    let input = Input::Po(PoInput {
        roster: roster_file(),
        snapshot: opt(Some(snapshot)),
        sidecar: opt(sidecar),
        timing: Optional::NotHanded,
        command_line: Optional::NotHanded,
        declaration: Optional::NotHanded,
        clients: Optional::NotHanded,
        pg_hba_conf: Optional::NotHanded,
        postgresql_conf: opt(conf),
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

/// The collector's fixed text in a role's name's place.
const W: &str = "<withheld: structured value>";
/// The program sum of the collector the premise names.
const SUM: &str = "2831fd0c6163a954dc05bae2d4b29d54617c912c091774779d19bcb344c80b7a";

fn item(key: &str, status: &str, rows: usize) -> String {
    format!(r#"{{"key":"{key}","status":"{status}","rows":{rows}}}"#)
}

fn side(items: &[String]) -> String {
    format!(r#"{{"role":"assure","collector":{{"tool":"collect_pg.py","tool_sha256":"{SUM}"}},"entries":[{}]}}"#, items.join(","))
}

// ---- T-C3: security_invoker's other spellings ----

#[test]
fn a_security_invoker_of_another_spelling_reads_other_value() {
    let row = |opts: &str| {
        format!(
            r#"{{"collection":{{"unreadable_views":[]}},"inherits":[],"objects":[{{"nspname":"public","relname":"v","relkind":"v","relowner":"postgres","relacl":null,"relrowsecurity":false,"relforcerowsecurity":false,"reloptions":{opts}}}]}}"#,
        )
    };
    let words = |opts: &str| {
        let s = row(opts);
        let d = side(&[item("objects", "observed", 1), item("inherits", "observed_empty", 0)]);
        let f = made("relation", &s, Some(&d), None);
        let v: Vec<String> = f[0].split(' ').map(str::to_string).collect();
        (v[9].clone(), v[10].clone())
    };
    assert_eq!(words(r#"["security_invoker=yes"]"#), ("other_value".to_string(), "not_set".to_string()));
    assert_eq!(words(r#"["security_invoker=false"]"#), ("other_value".to_string(), "not_set".to_string()));
    assert_eq!(words(r#"["security_invoker=on"]"#), ("set".to_string(), "not_set".to_string()));
    assert_eq!(words(r#"["fillfactor=70"]"#), ("not_set".to_string(), "not_set".to_string()));
}

// ---- T-A1 and T-A2: the search path's split and its role list ----

fn schema_snap(path: &str, roles: &[&str]) -> String {
    let roles: Vec<String> = roles.iter().map(|r| format!(r#"{{"rolname":"{r}","rolcanlogin":false,"rolsuper":false}}"#)).collect();
    let path = path.replace('"', "\\\"");
    format!(
        r#"{{"collection":{{"role":"assure","unreadable_views":[]}},"roles":[{}],"pg_settings":[{{"name":"search_path","setting":"{path}"}}],"schemas":[{{"nspname":"pg_catalog","nspowner":"postgres","nspacl":null}},{{"nspname":"public","nspowner":"pg_database_owner","nspacl":null}},{{"nspname":"app","nspowner":"alice","nspacl":null}},{{"nspname":"a,b","nspowner":"alice","nspacl":null}},{{"nspname":"alice","nspowner":"alice","nspacl":null}}]}}"#,
        roles.join(",")
    )
}

fn schema_side(roles: usize) -> String {
    side(&[item("schemas", "observed", 5), item("pg_settings", "observed", 1), item("roles", "observed", roles)])
}

/// The schema doc's path word and each schema's path word, in the snapshot's order.
fn path(p: &str, roles: &[&str], d: &str) -> (String, Vec<String>) {
    let s = schema_snap(p, roles);
    let doc = made("schema_doc", &s, Some(d), None)[0].rsplit(' ').next().unwrap().to_string();
    let rows = made("schema_row", &s, Some(d), None).iter().skip(1).map(|l| l.rsplit(' ').next().unwrap().to_string()).collect();
    (doc, rows)
}

#[test]
fn the_search_path_is_split_as_the_server_splits_it() {
    let d = schema_side(2);
    let r = &["alice", "postgres"];
    // an unquoted name folds to lower case: `Public` is the schema public
    assert_eq!(path("Public, app", r, &d), ("read".into(), vec!["on_path".into(), "on_path".into(), "off_path".into(), "off_path".into()]));
    // a quoted name keeps its letters; a comma inside quotes is part of the name
    assert_eq!(path(r#""Public", "a,b""#, r, &d), ("read".into(), vec!["off_path".into(), "off_path".into(), "on_path".into(), "off_path".into()]));
    // a text the splitter does not read is not read, with its own word
    assert_eq!(path(r#""open, app"#, r, &d).0, "path_unsplit");
    assert_eq!(path(r#""open, app"#, r, &d).1, vec!["path_not_read"; 4]);
    assert_eq!(path("app,", r, &d).0, "path_unsplit");
}

#[test]
fn the_search_paths_role_list_is_read_by_the_one_test() {
    let r = &["alice", "postgres"];
    // the named collector, its roles entry observed with its count: read
    assert_eq!(path(r#""$user", public"#, r, &schema_side(2)), ("read".into(), vec!["on_path".into(), "off_path".into(), "off_path".into(), "user_path".into()]));
    // a collector of another sum: the role list is not whole, so the path is not read
    let other = schema_side(2).replace(SUM, &"0d".repeat(32));
    assert_eq!(path(r#""$user", public"#, r, &other).0, "collector_sum_not_named");
    // the sum in upper case is not the named sum
    let upper = schema_side(2).replace(SUM, &SUM.to_uppercase());
    assert_eq!(path(r#""$user", public"#, r, &upper).0, "collector_sum_not_stated");
    // the roles entry without `rows` is not whole
    let norows = schema_side(2).replace(r#""key":"roles","status":"observed","rows":2"#, r#""key":"roles","status":"observed""#);
    assert_eq!(path(r#""$user", public"#, r, &norows).0, "roles_rows_absent");
    // a role row whose name the collector withheld: `$user` may stand for a name not sent
    assert_eq!(path(r#""$user", public"#, &["alice", W], &schema_side(2)).0, "roles_name_withheld");
    // with no `$user` on the path the role list is not read at all
    assert_eq!(path("public", &["alice", W], &schema_side(2)).0, "read");
}

// ---- T-H1: a boolean's spellings in a file ----

#[test]
fn a_boolean_in_a_settings_file_is_read_as_the_server_reads_it() {
    // a value not from a pg_settings row: the text as written, read by the server's parse_bool
    for (text, word) in [
        ("tru", "on"),
        ("Y", "on"),
        ("1", "on"),
        ("ON", "on"),
        ("'yes'", "on"),
        ("of", "off"),
        ("fa", "off"),
        ("0", "off"),
        ("n", "off"),
        ("maybe", "not_boolean"),
        ("o", "not_boolean"),
        ("offf", "not_boolean"),
        ("10", "not_boolean"),
        ("", "not_boolean"),
    ] {
        assert_eq!(super::setting::truth(Some(text), false), word, "{text}");
    }
    // a pg_settings row's value is the server's own on or off, read as before
    assert_eq!(super::setting::truth(Some("on"), true), "on");
    assert_eq!(super::setting::truth(Some("off"), true), "off");
    assert_eq!(super::setting::truth(None, false), "not_read");
}

// ---- W-X1 and W-X2: the extensions' view list and their other databases ----

fn ext(snapshot: &str, d: &str) -> Vec<String> {
    made("extension", snapshot, Some(d), None)
}

#[test]
fn the_extensions_view_list_unknown_reads_views_unknown() {
    let d = side(&[item("extensions", "observed_empty", 0), item("extension_members", "observed_empty", 0), item("databases", "observed", 1)]);
    let db = r#""databases":[{"datname":"app","is_current":true,"datallowconn":true}]"#;
    // no `collection` member
    let f = ext(&format!(r#"{{"extensions":[],"extension_members":[],{db}}}"#), &d);
    assert!(f.iter().all(|l| l.split(' ').nth(2) == Some("views_unknown")), "{f:?}");
    // a `collection` without `unreadable_views`
    let f = ext(&format!(r#"{{"collection":{{}},"extensions":[],"extension_members":[],{db}}}"#), &d);
    assert!(f.iter().all(|l| l.split(' ').nth(2) == Some("views_unknown")), "{f:?}");
    // with the list: absent from it, as before
    let f = ext(&format!(r#"{{"collection":{{"unreadable_views":[]}},"extensions":[],"extension_members":[],{db}}}"#), &d);
    assert!(f.iter().all(|l| l.split(' ').nth(2) == Some("absent_from_list")), "{f:?}");
}

#[test]
fn the_other_databases_are_read_only_on_a_whole_databases_list() {
    let s = r#"{"collection":{"unreadable_views":[]},"extensions":[],"extension_members":[],"databases":[{"datname":"app","is_current":true,"datallowconn":true}]}"#;
    let others = |n: usize| {
        let d = side(&[item("extensions", "observed_empty", 0), item("extension_members", "observed_empty", 0), item("databases", "observed", n)]);
        let f = ext(s, &d);
        let v: Vec<String> = f[0].split(' ').map(str::to_string).collect();
        (v[4].clone(), v[5].clone())
    };
    assert_eq!(others(1), ("one_connected".to_string(), "none".to_string()));
    assert_eq!(others(3), ("one_connected".to_string(), "databases_not_read".to_string()));
    let d = side(&[item("extensions", "observed_empty", 0), item("extension_members", "observed_empty", 0)]);
    assert_eq!(ext(s, &d)[0].rsplit(' ').next(), Some("databases_not_read"));
}

// ---- W-S1: the subscriptions' two keys ----

#[test]
fn two_subscription_lists_that_differ_read_not_whole() {
    use crate::trunk::step::Optional as O;
    let sub = r#"{"subname":"a","subowner":"o","subenabled":true,"subconninfo":"x","subslotname":null,"subsynccommit":"off","subpublications":["p"],"database":null}"#;
    let coll = r#""collection":{"role":"assure","privileges":[],"unreadable_views":[]}"#;
    let word = |snap: &str| {
        let obj = super::object(&O::Handed(snap.as_bytes().to_vec()));
        let d = side(&[item("subscriptions_observed", "observed_empty", 0)]);
        let side = super::object(&O::Handed(d.into_bytes()));
        super::section_read::word_of(obj.as_deref(), side.as_deref(), "subscriptions", Some("15"))
    };
    // `subscriptions` empty beside a row under `subscriptions_observed`: not whole, a word of its own
    assert_eq!(word(&format!(r#"{{{coll},"subscriptions":[],"subscriptions_observed":[{sub}]}}"#)), "keys_differ");
    // the same list under both keys, or the observed key alone and empty: read as before
    assert_eq!(word(&format!(r#"{{{coll},"subscriptions":[],"subscriptions_observed":[]}}"#)), "complete");
    assert_eq!(word(&format!(r#"{{{coll},"subscriptions_observed":[]}}"#)), "complete");
}

// ---- W-L4: a withheld row that cannot be the login looked for decides nothing ----

fn role(name: &str, login: Option<bool>, sup: bool) -> String {
    match login {
        Some(l) => format!(r#"{{"rolname":"{name}","rolcanlogin":{l},"rolsuper":{sup}}}"#),
        None => format!(r#"{{"rolname":"{name}","rolsuper":{sup}}}"#),
    }
}

fn pre(roles: &[String]) -> String {
    let s = format!(r#"{{"collection":{{"role":"assure","unreadable_views":[]}},"roles":[{}]}}"#, roles.join(","));
    let d = side(&[item("roles", "observed", roles.len())]);
    let f = made("cve_precondition", &s, Some(&d), None);
    let parts: Vec<&str> = f[0].split(' ').collect();
    parts[3..].join(" ")
}

#[test]
fn a_withheld_row_that_cannot_be_the_login_decides_nothing() {
    let base = [role("postgres", Some(true), true), role("assure", Some(false), false), role("dba", Some(true), true)];
    let with = |r: String| {
        let mut v = base.to_vec();
        v.push(r);
        v
    };
    // (a) a withheld superuser, and a withheld row that cannot log in: passed over, the absence read
    assert_eq!(pre(&with(role(W, Some(true), true))), "absent null none");
    assert_eq!(pre(&with(role(W, Some(false), false))), "absent null none");
    // (b) a withheld row that can log in and is no superuser: no absence
    assert_eq!(pre(&with(role(W, Some(true), false))), "not_read null role_name_withheld");
    // (c) a withheld row whose rolcanlogin is unread: no absence
    assert_eq!(pre(&with(role(W, None, false))), "not_read null role_name_withheld");
    assert_eq!(pre(&with(role(W, None, true))), "not_read null role_name_withheld");
    // the list still whole by the one function: a withheld superuser beside a cut list reads the cut
    let mut cut = with(role(W, Some(true), true));
    let s = format!(r#"{{"collection":{{"role":"assure","unreadable_views":[]}},"roles":[{}]}}"#, cut.join(","));
    let d = side(&[item("roles", "observed", 9)]);
    assert_eq!(made("cve_precondition", &s, Some(&d), None)[0].rsplit(' ').next(), Some("roles_rows_differ"));
    cut.clear();
}

#[test]
fn the_signal_lookup_passes_over_a_withheld_superuser_beside_a_named_member() {
    let roles = [role("postgres", Some(true), true), role("assure", Some(false), false), role("app", Some(false), false), role(W, Some(true), true)];
    let s = format!(
        r#"{{"collection":{{"role":"assure","unreadable_views":[]}},"roles":[{}],"memberships":[{{"member":"app","roleid":"pg_signal_backend"}}]}}"#,
        roles.join(",")
    );
    let d = side(&[item("roles", "observed", 4), item("memberships", "observed", 1)]);
    assert_eq!(made("member_doc", &s, Some(&d), None), ["po.member_doc snapshot complete observed assure named present none app"]);
}


// ---- T-C1: a withheld owner's name is no name ----

#[test]
fn a_withheld_owner_reads_withheld_and_names_no_one() {
    let s = format!(
        r#"{{"collection":{{"role":"assure","unreadable_views":[]}},"roles":[],"pg_settings":[{{"name":"search_path","setting":"public"}}],"schemas":[{{"nspname":"pg_catalog","nspowner":"postgres","nspacl":null}},{{"nspname":"app","nspowner":"{W}","nspacl":null}}],"databases":[{{"datname":"app_db","owner":"{W}","datallowconn":true,"datistemplate":false,"datacl":null,"is_current":true}}]}}"#,
    );
    let d = side(&[item("schemas", "observed", 2), item("pg_settings", "observed", 1), item("roles", "observed_empty", 0), item("databases", "observed", 1)]);
    assert_eq!(made("schema_row", &s, Some(&d), None)[1], "po.schema_row app user withheld null null off_path");
    let rows = made("database_row", &s, Some(&d), None);
    assert_eq!(rows, ["po.database_row app_db yes yes withheld null null"]);
    let doc = made("database_doc", &s, Some(&d), None);
    assert_eq!(doc, ["po.database_doc snapshot complete one withheld null null"]);
}
