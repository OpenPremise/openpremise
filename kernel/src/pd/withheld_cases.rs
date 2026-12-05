//! The withheld-value text where the owner-rights group reads a name (the session's path, the path's `$user`, the
//! definer's owner, a schema's owner, a schema grant's grantee, the current database's owner), each case beside its
//! plain twin, the twin writing a plain name where the case writes the withheld text. The expected facts are pinned
//! as data, written before the maker is called. These makers read the session files: each case is held here at the
//! maker's facts, and the spec rows of kernel_pd_rls that hand those files, each case beside its twin, read the
//! obligations' answers. The last three tests hold the words a name that is the withheld text reaches in the role
//! list's lookup (`held_word`), the membership list (`memberships`, `role_held`) and the access item's grammar.
//!
//! The row security maker's matches follow (rls/mod.rs, `read_for_cases`): the withheld text on both sides of a match
//! (it never meets itself as one name) and on one side (nothing is dropped as off the table on it), each case beside
//! its plain twin, the read's word pinned. Then a policy's role member: of a withheld form (the withheld text, the
//! option text, a name whose last character is `=`), or, where the role list is read whole, neither `public` nor a role
//! of the list; each case beside its plain twin, the policies read's word pinned.
//!
//! Where a lookup of the profile's vocabulary compares two names the maker carries (the definer's owner with a schema's
//! owner or grantee, a schema's or the database's owner with a membership's granted role), the case writes the
//! withheld text on BOTH sides of the key, and the test pins what the makers carry: the same text on both sides, so the
//! comparison is the vocabulary's, not the maker's. Each case prints its facts, run with `--nocapture`.
//!
//! Last, the word `name_withheld` (rls/mod.rs): where the withheld text is the only cause that left a row security read
//! not whole, each of pd.rls_doc's three reads says so; where another cause stands beside it, the existing word stays.
//! The earlier cases above whose bundle the withheld text alone stops read the word too. The last two tests each hold
//! a bundle where the withheld text stands beside another fault that a check of the walk's sources finds whatever else
//! stands (a security definer view's owner on no role row; a role row named by the withheld text with a switch not
//! sent): the existing word stays.

use super::{
    access_item, access_list, current_database, database_acl, doc, function, function_owner, held_word, memberships,
    role_list, schema_rows, session_path,
};
use crate::json::{self, Value};
use crate::trunk::step::{Optional, PdInput};

const W: &str = "<withheld: structured value>";

/// The release both the sidecar and the snapshot give: the last of those the stored settings' order is shown for.
const RELEASE: &str = super::STORED_ORDER_RELEASES[2];

fn obj(text: &str) -> Vec<(String, Value)> {
    match json::parse_unique(text.as_bytes()) {
        Ok(Value::Obj(m)) => m,
        _ => panic!("a case's document is one JSON object"),
    }
}

fn input(snapshot: &str, declaration: &str) -> PdInput {
    PdInput {
        snapshot: snapshot.as_bytes().to_vec(),
        declaration: declaration.as_bytes().to_vec(),
        roster: Vec::new(),
        sidecar: Optional::Handed(format!("{{\"server\":{{\"server_version_num\":\"{RELEASE}\"}}}}").into_bytes()),
        pg_hba_conf: Optional::NotHanded,
        postgresql_conf: Optional::Handed(b"search_path = 'public'\n".to_vec()),
        postgresql_auto_conf: Optional::Handed(Vec::new()),
        command_line: Optional::Handed(b"{}".to_vec()),
        clients: Optional::NotHanded,
        pins: Optional::NotHanded,
    }
}

/// A snapshot whose current database is `datname` and whose one stored settings row is for `setdatabase` and
/// `setrole` (each a JSON value as written), carrying a path that names `pg_temp` first; the sidecar and the snapshot
/// give one release of those the stored settings' order is shown for.
fn stored(datname: &str, setdatabase: &str, setrole: &str) -> String {
    format!(
        "{{\"collection\":{{\"server_version_num\":{RELEASE},\"unreadable_views\":[]}},\
         \"databases\":[{{\"datname\":{datname},\"owner\":\"postgres\",\"datacl\":null,\"is_current\":true}}],\
         \"pg_db_role_setting\":[{{\"setdatabase\":{setdatabase},\"setrole\":{setrole},\
         \"setconfig\":[\"search_path=pg_temp, public\"]}}]}}"
    )
}

fn q(t: &str) -> String {
    format!("\"{t}\"")
}

/// The session path's word and items for one case.
fn sp(snapshot: &str) -> (&'static str, Option<Vec<String>>) {
    let p = input(snapshot, "{\"caller\":\"app_user\"}");
    let decl = obj("{\"caller\":\"app_user\"}");
    let snap = obj(snapshot);
    let (state, items, caller) = session_path(&p, &decl, Some(&snap)).expect("every file it reads is handed");
    assert_eq!(caller, Some("app_user"));
    (state, items)
}

/// Place 5 (the stored row's `setrole`) and place 6 (its `setdatabase`, and the current database's `datname`): each
/// case and its twin, with the session path's expected word. A row whose role or database is the withheld text is a
/// row not read, and as it carries a path the path is `not_known`; the plain twin names another role (or database), so
/// the row is passed over and the settings file decides.
const SESSION_CASES: [(&str, &str, &str, &str, &str); 7] = [
    ("5 withheld setrole", "app_db", "null", "W", "not_known"),
    ("5 plain twin, another role", "app_db", "null", "other_role", "conf_file"),
    ("5 plain twin, the caller's own row", "app_db", "null", "app_user", "caller_setting"),
    ("6 withheld setdatabase", "app_db", "W", "app_user", "not_known"),
    ("6 plain twin, another database", "app_db", "other_db", "app_user", "conf_file"),
    ("6 withheld current database and setdatabase", "W", "W", "app_user", "not_known"),
    ("6 plain twin, the same database", "app_db", "app_db", "app_user", "caller_setting"),
];

#[test]
fn withheld_stored_setting_keys_leave_the_session_path_not_known() {
    let mut wrong = Vec::new();
    for (case, datname, setdatabase, setrole, word) in SESSION_CASES {
        let v = |t: &str| match t {
            "W" => q(W),
            "null" => "null".to_string(),
            t => q(t),
        };
        let (state, items) = sp(&stored(&v(datname), &v(setdatabase), &v(setrole)));
        println!("place {case}: sp_state {state} items {items:?}");
        let want = match word {
            "conf_file" => Some(vec!["public".to_string()]),
            "caller_setting" => Some(vec!["pg_temp".to_string(), "public".to_string()]),
            _ => None,
        };
        if state != word || items != want {
            wrong.push(case);
        }
    }
    assert!(wrong.is_empty(), "cases not as pinned: {wrong:?}");
}

/// Place 4: `$user` written as the withheld text (the definer's owner or the declared caller), and a schema named by
/// it: the entry is `not_known`, never `held` and never `absent`; the twin's plain name is `held` or `absent`.
const ENTRY_CASES: [(&str, &str, &[&str], &str); 5] = [
    ("4 withheld $user, a schema named by the same text", W, &[W, "public"], "not_known"),
    ("4 withheld $user, no such schema", W, &["public"], "not_known"),
    ("4 plain twin, a schema of that name", "app_user", &["app_user", "public"], "held"),
    ("4 plain twin, no such schema", "app_user", &["public"], "absent"),
    ("4 pg_temp", "pg_temp", &["public"], "temp"),
];

#[test]
fn a_withheld_user_entry_is_not_known() {
    for (case, entry, names, word) in ENTRY_CASES {
        let got = super::path_entry::schema_held(entry, "complete", names);
        println!("place {case}: schema_held {got}");
        assert_eq!(got, word, "{case}");
    }
}

/// A snapshot for places 3, 7, 8 and 9: one security definer owned by `fn_owner`, one schema owned by `nsp_owner`
/// whose access list holds `acl`, the current database owned by `db_owner`, one membership granting `roleid`.
fn owner_rights(fn_owner: &str, nsp_owner: &str, acl: &str, db_owner: &str, roleid: &str) -> String {
    format!(
        "{{\"collection\":{{\"unreadable_views\":[]}},\
         \"roles\":[{{\"rolname\":\"postgres\"}},{{\"rolname\":\"app_user\"}}],\
         \"functions\":[{{\"prosecdef\":true,\"proowner\":{fn_owner},\"proconfig\":null,\"proacl\":null}}],\
         \"schemas\":[{{\"nspname\":\"app\",\"nspowner\":{nsp_owner},\"nspacl\":[{acl}]}}],\
         \"databases\":[{{\"datname\":\"app_db\",\"owner\":{db_owner},\"datacl\":null,\"is_current\":true}}],\
         \"memberships\":[{{\"member\":\"app_user\",\"roleid\":{roleid}}}]}}"
    )
}

/// What the makers carry on each side of the keys the vocabulary's lookups compare, for one snapshot: the definer's
/// owner, the schema's owner, the schema's grant item as written, the current database's owner, the membership's role.
fn sides(snapshot: &str) -> [Option<String>; 5] {
    let snap = obj(snapshot);
    let s = Some(snap.as_slice());
    let (_, definer) = function(s);
    let fn_owner = function_owner(definer).map(str::to_string);
    let (_, schemas) = schema_rows(s);
    let nsp = schemas.first().map(|(_, row)| *row);
    let nsp_owner = nsp.and_then(|r| json::get(r, "nspowner")).and_then(Value::as_str).map(str::to_string);
    let acl = nsp
        .and_then(|r| json::get(r, "nspacl"))
        .and_then(|a| if let Value::Arr(a) = a { a.first() } else { None })
        .and_then(Value::as_str)
        .map(str::to_string);
    let (_, row) = current_database(s);
    let db_owner = row.and_then(|r| json::get(r, "owner")).and_then(Value::as_str).map(str::to_string);
    assert_eq!(database_acl(row).0, "null");
    let (_, granted) = memberships(s);
    let roleid = granted.first().map(|(_, r)| r.to_string());
    [fn_owner, nsp_owner, acl, db_owner, roleid]
}

/// Places 3, 7, 8, 9: the withheld text on both sides of each key, and the plain twin with distinct plain names. Pinned:
/// what the makers carry. With the text on both sides the two sides carry ONE text, so a lookup that compares them
/// (own_usage and owner_is_fn for 3; owner_granted for 7; g_granted for 8; owner_granted for 9) is answered by the
/// vocabulary's comparison, which no fact of these makers can show.
#[test]
fn twins_where_two_withheld_texts_meet_in_a_lookup() {
    let w = q(W);
    let item = format!("\"{W}=U/postgres\"");
    let case = owner_rights(&w, &w, &item, &w, &w);
    let twin = owner_rights(&q("owner_a"), &q("owner_b"), "\"grantee_c=U/postgres\"", &q("owner_d"), &q("role_e"));
    let got = sides(&case);
    println!("places 3 7 8 9, withheld on both sides: {got:?}");
    let ws = Some(W.to_string());
    assert_eq!(got, [ws.clone(), ws.clone(), Some(format!("{W}=U/postgres")), ws.clone(), ws.clone()]);
    let got = sides(&twin);
    println!("places 3 7 8 9, plain twin: {got:?}");
    assert_eq!(
        got,
        [
            Some("owner_a".to_string()),
            Some("owner_b".to_string()),
            Some("grantee_c=U/postgres".to_string()),
            Some("owner_d".to_string()),
            Some("role_e".to_string()),
        ]
    );
    // the grant item's grammar on the withheld text: the item as the maker reads it
    let read = super::access_item(&format!("{W}=U/postgres")).map(|a| (a.grantee, a.quoted, a.to_all));
    println!("place 8, the grant item with the withheld grantee as the grammar reads it: {read:?}");
}

/// B1: `held_word`, which a schema's owner (pd.schema `owner_held`), an unquoted schema grantee (pd.schema_acl_item
/// `grantee_held`) and the current database's owner (pd.sd_database `db_owner_held`) read, with the role list read
/// whole: the withheld text is `not_known`, never `absent`; the plain twins read `absent` (a name no role row holds)
/// and `held` (a role's name).
const HELD_CASES: [(&str, &str, &str); 3] = [
    ("withheld name", W, "not_known"),
    ("plain twin, a name no role row holds", "other_role", "absent"),
    ("plain twin, a role's name", "app_user", "held"),
];

#[test]
fn a_withheld_name_is_not_known_to_the_role_lookup() {
    let (user, acl) = (q("app_user"), "\"app_user=U/postgres\"");
    let snapshot = owner_rights(&user, &user, acl, &user, &q("postgres"));
    let decl = obj("{\"caller\":\"app_user\"}");
    let snap = obj(&snapshot);
    let p = input(&snapshot, "{\"caller\":\"app_user\"}");
    let d = doc(&p, &decl, Some(snap.as_slice())).expect("every file it reads is handed");
    assert_eq!(d.roles_read, "complete");
    for (case, name, word) in HELD_CASES {
        let got = held_word(&d, Some(name));
        println!("held_word, {case}: {got}");
        assert_eq!(got, word, "{case}");
    }
}

/// B2: one membership row whose granted role, or whose member, is the withheld text, beside its plain twin: the row is
/// read and its fact written, the list reads `row_unreadable` (not read whole), and a granted role that is the text
/// reads `not_known`, never `absent`. Each entry: the case, the member, the granted role (`W` the withheld text), the
/// list's word, the row's `role_held`.
const MEMBERSHIP_CASES: [(&str, &str, &str, &str, &str); 4] = [
    ("withheld granted role", "app_user", "W", "row_unreadable", "not_known"),
    ("plain twin, a granted role no role row holds", "app_user", "other_role", "complete", "absent"),
    ("withheld member", "W", "postgres", "row_unreadable", "held"),
    ("plain twin, a plain member", "other_role", "postgres", "complete", "held"),
];

#[test]
fn a_withheld_membership_name_leaves_the_list_not_whole() {
    let v = |t: &str| if t == "W" { q(W) } else { q(t) };
    for (case, member, roleid, edges, held) in MEMBERSHIP_CASES {
        let snapshot = format!(
            "{{\"collection\":{{\"unreadable_views\":[]}},\
             \"roles\":[{{\"rolname\":\"postgres\"}},{{\"rolname\":\"app_user\"}}],\
             \"memberships\":[{{\"member\":{},\"roleid\":{}}}]}}",
            v(member),
            v(roleid)
        );
        let snap = obj(&snapshot);
        let (roles_read, names) = role_list(Some(snap.as_slice()));
        let (edges_read, rows) = memberships(Some(snap.as_slice()));
        let words: Vec<&str> = rows.iter().map(|(_, r)| super::membership::role_held(roles_read, &names, r)).collect();
        println!("membership, {case}: edges_read {edges_read} role_held {words:?}");
        assert_eq!(roles_read, "complete", "{case}");
        assert_eq!((edges_read, words), (edges, vec![held]), "{case}");
    }
}

/// B3: THE ACCESS ITEM's GRAMMAR on an item whose grantee is the withheld text, unquoted and in double quotes, beside
/// its plain twin: the item is not read, so a schema's list holding it reads `unreadable` and so does the current
/// database's (no grant to that text); the twins' lists read `listed` and `given`. Each entry: the case, whether the
/// grantee is the withheld text, whether it is quoted, the schema list's word, the database list's word.
const GRANT_CASES: [(&str, bool, bool, &str, &str); 4] = [
    ("withheld grantee, unquoted", true, false, "unreadable", "unreadable"),
    ("plain twin, unquoted", false, false, "listed", "given"),
    ("withheld grantee, quoted", true, true, "unreadable", "unreadable"),
    ("plain twin, quoted", false, true, "listed", "given"),
];

#[test]
fn a_withheld_grantee_is_no_item() {
    for (case, is_w, quoted, list_word, db_word) in GRANT_CASES {
        let name = if is_w { W } else { "other_role" };
        let item = if quoted { format!("\"{name}\"=UC/app_owner") } else { format!("{name}=UC/app_owner") };
        let list = Value::Arr(vec![Value::Str("app_owner=UC/app_owner".to_string()), Value::Str(item.clone())]);
        let read = access_item(&item).map(|a| (a.grantee, a.quoted));
        let (state, items) = access_list(Some(&list));
        let row = vec![("datacl".to_string(), list.clone())];
        let (db_state, _) = database_acl(Some(row.as_slice()));
        println!("grant, {case}: item {read:?} schema list {state} ({} items) database list {db_state}", items.len());
        assert_eq!(read.is_none(), is_w, "{case}");
        assert_eq!((state, db_state), (list_word, db_word), "{case}");
    }
}

/// One row security bundle: the protected table `orders`, owned by `app_user`, row security on and not forced; one
/// policy for every command; one view owned by `app_user` with no options over one base relation. Each name a JSON
/// value as written: the table's schema and name, the policy's schema, table and name, the view's name, its base's
/// schema and name.
struct Rls<'a> {
    t: (&'a str, &'a str),
    pol: (&'a str, &'a str, &'a str),
    view: &'a str,
    base: (&'a str, &'a str),
}

impl Rls<'_> {
    fn snapshot(&self) -> String {
        let (ts, tn) = self.t;
        let (ps, pr, pn) = self.pol;
        let (bs, bn) = self.base;
        let (v, q) = (self.view, "\"(tenant_name = 'North West'::text)\"");
        format!(
            "{{\"collection\":{{\"unreadable_views\":[]}},\
             \"roles\":[{{\"rolname\":\"postgres\",\"rolcanlogin\":true,\"rolsuper\":true,\"rolinherit\":true,\
             \"rolbypassrls\":true}},{{\"rolname\":\"app_user\",\"rolcanlogin\":true,\"rolsuper\":false,\
             \"rolinherit\":true,\"rolbypassrls\":false}}],\
             \"memberships\":[],\
             \"objects\":[{{\"schema\":{ts},\"relname\":{tn},\"relkind\":\"r\",\"owner\":\"app_user\",\
             \"relrowsecurity\":true,\"relforcerowsecurity\":false}},\
             {{\"schema\":\"public\",\"relname\":{v},\"relkind\":\"v\",\"owner\":\"app_user\",\"reloptions\":null,\
             \"base_relations\":[{{\"schema\":{bs},\"relname\":{bn}}}]}}],\
             \"policies\":[{{\"schema\":{ps},\"polrelid\":{pr},\"polname\":{pn},\"polcmd\":\"*\",\
             \"polroles\":[\"app_user\"],\"polpermissive\":true,\"polqual\":{q},\"polwithcheck\":{q}}}],\
             \"inherits\":[]}}"
        )
    }
}

/// The declaration: `orders` protected, the tenant predicate, the access paths declared complete, and the view
/// exemptions where given.
fn rls_declaration(exempt: Option<&str>) -> String {
    let ex = exempt.map_or(String::new(), |e| format!(",\"view_exemptions\":[\"{e}\"]"));
    format!(
        "{{\"protected_tables\":[\"orders\"],\"declared_predicate\":\"(tenant_name = 'North West'::text)\",\
         \"access_paths_complete\":true{ex}}}"
    )
}

/// The operand's text on the one fact of `kind` the row security group makes of a bundle.
fn rls_word(b: &Rls, exempt: Option<&str>, kind: &str, operand: &str) -> String {
    let p = input(&b.snapshot(), &rls_declaration(exempt));
    let facts = super::rls::read_for_cases(&p).expect("no stop").expect("the snapshot is read");
    let hits: Vec<&Value> = facts
        .iter()
        .filter(|(k, _)| *k == kind)
        .filter_map(|(_, vs)| vs.iter().find(|(n, _)| *n == operand).map(|(_, v)| v))
        .collect();
    assert_eq!(hits.len(), 1, "one fact of {kind}");
    hits[0].as_str().map_or_else(|| format!("{:?}", hits[0]), str::to_string)
}

/// Each case beside its plain twin: the bundle, the declared view exemption, the fact's kind and operand, the word.
type RlsCase = (&'static str, Rls<'static>, Option<&'static str>, &'static str, &'static str, &'static str);

fn rls_cases() -> Vec<RlsCase> {
    const W2: &str = "\"<withheld: structured value>\"";
    let (pb, o, ov) = ("\"public\"", "\"orders\"", "\"orders_view\"");
    let (doc, pol, paths) = ("pd.rls_doc", "doc_policies_read", "doc_paths_read");
    let plain = |t, pol_s, base_s, base_n, view| Rls {
        t: (t, o),
        pol: (pol_s, o, "\"orders_tenant\""),
        view,
        base: (base_s, base_n),
    };
    let mut relid = plain(pb, pb, pb, o, ov);
    relid.pol.1 = W2;
    let mut named = plain(pb, pb, pb, o, ov);
    named.pol.2 = W2;
    let mut t_named = plain(pb, pb, pb, o, ov);
    t_named.t.1 = W2;
    let ex = Some("orders_view");
    vec![
        // class 1: the withheld text on both sides of the match, beside the twin that sends those names plain
        ("class 1, the table's and the policy's schema", plain(W2, W2, pb, o, ov), None, doc, pol, "name_withheld"),
        ("class 1 twin, the two schemas sent plain", plain(pb, pb, pb, o, ov), None, doc, pol, "complete"),
        ("class 1, the table's, view base's, policy's schema", plain(W2, W2, W2, o, ov), None, doc, paths, "name_withheld"),
        ("class 1 twin, the three schemas sent plain", plain(pb, pb, pb, o, ov), None, doc, paths, "complete"),
        // class 2: the withheld text on one side, beside the plain twin
        ("class 2, the policy's schema", plain(pb, W2, pb, o, ov), None, doc, pol, "name_withheld"),
        ("class 2, the table's schema", plain(W2, pb, pb, o, ov), None, doc, pol, "name_withheld"),
        ("class 2 twin, every schema public", plain(pb, pb, pb, o, ov), None, doc, pol, "complete"),
        ("class 2, the policy's table name", relid, None, doc, pol, "name_withheld"),
        ("a policy named by the withheld text", named, None, doc, pol, "name_withheld"),
        ("class 2, the view base's name", plain(pb, pb, pb, W2, ov), None, doc, paths, "name_withheld"),
        ("class 2, the view base's schema", plain(pb, pb, W2, o, ov), None, doc, paths, "name_withheld"),
        ("class 2 twin, the view over public.orders", plain(pb, pb, pb, o, ov), None, doc, paths, "complete"),
        ("an exempted view's name", plain(pb, pb, pb, o, W2), ex, doc, paths, "name_withheld"),
        ("twin, the view orders_view exempted", plain(pb, pb, pb, o, ov), ex, doc, paths, "complete"),
        ("a table named by the withheld text", t_named, None, "pd.rlsp_doc", "rlsp_t_rows", "unread"),
        ("twin, the table orders", plain(pb, pb, pb, o, ov), None, "pd.rlsp_doc", "rlsp_t_rows", "once"),
    ]
}

#[test]
fn a_withheld_text_meets_no_name_and_drops_no_row_in_row_security() {
    let mut wrong = Vec::new();
    for (case, b, exempt, kind, operand, want) in rls_cases() {
        let got = rls_word(&b, exempt, kind, operand);
        println!("row security, {case}: {kind} {operand} {got}");
        if got != want {
            wrong.push(case);
        }
    }
    assert!(wrong.is_empty(), "cases not as pinned: {wrong:?}");
}

/// The plain bundle of the row security cases with its one policy's role list written `polroles` (a JSON list as
/// written) and, after the bundle's two role rows (`postgres`, `app_user`), a login role row for each name of `more`.
fn rls_with_roles(polroles: &str, more: &[&str]) -> String {
    let (pb, o) = ("\"public\"", "\"orders\"");
    let b = Rls { t: (pb, o), pol: (pb, o, "\"orders_tenant\""), view: "\"orders_view\"", base: (pb, o) };
    let rows: String = more
        .iter()
        .map(|n| {
            format!(
                ",{{\"rolname\":\"{n}\",\"rolcanlogin\":true,\"rolsuper\":false,\"rolinherit\":true,\
                 \"rolbypassrls\":false}}"
            )
        })
        .collect();
    let s = b.snapshot();
    assert!(s.contains("\"polroles\":[\"app_user\"]") && s.contains("\"rolbypassrls\":false}],"));
    s.replace("\"polroles\":[\"app_user\"]", &format!("\"polroles\":{polroles}"))
        .replace("\"rolbypassrls\":false}],", &format!("\"rolbypassrls\":false}}{rows}],"))
}

/// The policies read's word for one bundle: the operand `doc_policies_read` of the one pd.rls_doc fact.
fn rls_policies_read(snapshot: &str) -> String {
    let p = input(snapshot, &rls_declaration(None));
    let facts = super::rls::read_for_cases(&p).expect("no stop").expect("the snapshot is read");
    let hits: Vec<&Value> = facts
        .iter()
        .filter(|(k, _)| *k == "pd.rls_doc")
        .filter_map(|(_, vs)| vs.iter().find(|(n, _)| *n == "doc_policies_read").map(|(_, v)| v))
        .collect();
    assert_eq!(hits.len(), 1, "one fact of pd.rls_doc");
    hits[0].as_str().map_or_else(|| format!("{:?}", hits[0]), str::to_string)
}

/// A policy's role member, each case beside its plain twin: the case, the policy's role list, the role rows added,
/// and the policies read's word.
type RlsRoleCase = (&'static str, &'static str, Vec<&'static str>, &'static str);

fn rls_role_cases() -> Vec<RlsRoleCase> {
    vec![
        // a member of a withheld form: refused where a role holds that name and where none does
        ("the withheld text", "[\"<withheld: structured value>\"]", vec![], "name_withheld"),
        ("the option text, a role so named", "[\"<withheld option>\"]", vec!["<withheld option>"], "row_not_of_type"),
        ("a name ending in the sign, a role so named", "[\"report=\"]", vec!["report="], "row_not_of_type"),
        ("twin, the role named plainly", "[\"report\"]", vec!["report"], "complete"),
        ("a blank after the sign, a role so named (nothing trimmed)", "[\"report= \"]", vec!["report= "], "complete"),
        // the role list read whole: a member is `public` or a role of the list
        ("public", "[\"public\"]", vec![], "complete"),
        ("a role no row of the whole list names", "[\"report\"]", vec![], "row_not_of_type"),
        ("the server's text for a role id with no row", "[\"unknown (OID=1638401)\"]", vec![], "row_not_of_type"),
        // the role list not whole (a name twice): the policy's members are read as at the twin
        ("a role no row names, the role list not whole", "[\"report\"]", vec!["app_user"], "complete"),
        ("twin, the role list not whole", "[\"app_user\"]", vec!["app_user"], "complete"),
    ]
}

#[test]
fn a_policy_role_of_a_withheld_form_or_of_no_role_is_not_typed_in_row_security() {
    let mut wrong = Vec::new();
    for (case, polroles, more, want) in rls_role_cases() {
        let got = rls_policies_read(&rls_with_roles(polroles, &more));
        println!("row security, the policy's role: {case}: pd.rls_doc doc_policies_read {got}");
        if got != want {
            wrong.push(case);
        }
    }
    assert!(wrong.is_empty(), "cases not as pinned: {wrong:?}");
}

/// A row security bundle of the last cases: the protected table public.orders owned by app_user, with its tenant
/// policy for app_user; the objects, policies, role rows and membership rows added (each a JSON text, a leading
/// comma before each added item), and the inherits rows.
fn rls_more(objects: &str, policies: &str, roles: &str, memberships: &str, inherits: &str) -> String {
    let q = "\"(tenant_name = 'North West'::text)\"";
    format!(
        "{{\"collection\":{{\"unreadable_views\":[]}},\
         \"roles\":[{{\"rolname\":\"postgres\",\"rolcanlogin\":true,\"rolsuper\":true,\"rolinherit\":true,\
         \"rolbypassrls\":true}},{{\"rolname\":\"app_user\",\"rolcanlogin\":true,\"rolsuper\":false,\
         \"rolinherit\":true,\"rolbypassrls\":false}}{roles}],\
         \"memberships\":[{memberships}],\
         \"objects\":[{{\"schema\":\"public\",\"relname\":\"orders\",\"relkind\":\"r\",\"owner\":\"app_user\",\
         \"relrowsecurity\":true,\"relforcerowsecurity\":false}}{objects}],\
         \"policies\":[{{\"schema\":\"public\",\"polrelid\":\"orders\",\"polname\":\"orders_tenant\",\"polcmd\":\"*\",\
         \"polroles\":[\"app_user\"],\"polpermissive\":true,\"polqual\":{q},\"polwithcheck\":{q}}}{policies}],\
         \"inherits\":[{inherits}]}}"
    )
}

/// The operand's text on the one pd.rls_doc fact of a bundle under a declaration.
fn rls_doc_operand(snapshot: &str, declaration: &str, operand: &str) -> String {
    let p = input(snapshot, declaration);
    let facts = super::rls::read_for_cases(&p).expect("no stop").expect("the snapshot is read");
    let hits: Vec<&Value> = facts
        .iter()
        .filter(|(k, _)| *k == "pd.rls_doc")
        .filter_map(|(_, vs)| vs.iter().find(|(n, _)| *n == operand).map(|(_, v)| v))
        .collect();
    assert_eq!(hits.len(), 1, "one fact of pd.rls_doc");
    hits[0].as_str().map_or_else(|| format!("{:?}", hits[0]), str::to_string)
}

/// The count of pd.rls_policy_role facts of a bundle for one policy and one role.
fn rls_policy_role_count(snapshot: &str, policy: &str, role: &str) -> usize {
    let p = input(snapshot, &rls_declaration(None));
    let facts = super::rls::read_for_cases(&p).expect("no stop").expect("the snapshot is read");
    facts
        .iter()
        .filter(|(k, vs)| {
            *k == "pd.rls_policy_role"
                && vs.iter().any(|(n, v)| *n == "policy" && v.as_str() == Some(policy))
                && vs.iter().any(|(n, v)| *n == "role" && v.as_str() == Some(role))
        })
        .count()
}

/// The withheld text in an object's, a policy's, an inherits row's or a member's name, each case beside its plain twin
/// and beside a control (the bundle with the case's other part taken out, read whole), the word pinned: a view over a
/// view whose inner view's schema is withheld in the objects; a declared exemption's name borne by a second object
/// whose name is withheld; a policy with no schema whose table's name is withheld; an inherits row with no schema whose
/// name is withheld; and two membership rows that would meet through two withheld texts as one name.
#[test]
fn a_withheld_object_policy_or_member_name_leaves_the_row_security_read_not_whole() {
    let view = |schema: &str, name: &str, owner: &str, bs: &str, bn: &str| {
        format!(
            ",{{\"schema\":\"{schema}\",\"relname\":\"{name}\",\"relkind\":\"v\",\"owner\":\"{owner}\",\
             \"reloptions\":null,\"base_relations\":[{{\"schema\":\"{bs}\",\"relname\":\"{bn}\"}}]}}"
        )
    };
    let inner = |schema: &str| view(schema, "v_inner", "app_user", "public", "orders");
    let outer = view("public", "v_outer", "postgres", "app_views", "v_inner");
    let exempt_view = view("public", "v_exempt", "postgres", "public", "orders");
    let second = |name: &str| {
        format!(",{{\"schema\":\"other_schema\",\"relname\":\"{name}\",\"relkind\":\"S\",\"owner\":\"app_user\"}}")
    };
    let open = |rel: &str| {
        format!(
            ",{{\"schema\":null,\"polrelid\":\"{rel}\",\"polname\":\"p_open\",\"polcmd\":\"*\",\
             \"polroles\":[\"app_user\"],\"polpermissive\":true,\"polqual\":\"true\",\"polwithcheck\":\"true\"}}"
        )
    };
    let inh = |parent: &str| {
        format!("{{\"parent_schema\":null,\"parent\":\"{parent}\",\"child_schema\":\"public\",\"child\":\"ledger\"}}")
    };
    let (decl, exempt) = (rls_declaration(None), rls_declaration(Some("v_exempt")));
    let (paths, pols) = ("doc_paths_read", "doc_policies_read");
    let r1 = |schema: &str, with_outer: bool| {
        let o = if with_outer { outer.as_str() } else { "" };
        rls_more(&format!("{}{}", inner(schema), o), "", "", "", "")
    };
    let r2 = |name: Option<&str>| {
        let more = name.map_or(String::new(), |n| second(n));
        rls_more(&format!("{}{}", exempt_view, more), "", "", "", "")
    };
    let r3 = |rel: Option<&str>| rls_more("", &rel.map_or(String::new(), |r| open(r)), "", "", "");
    let r_inh = |parent: &str| rls_more("", "", "", "", &inh(parent));
    let docs: Vec<(&str, String, &String, &str, &str)> = vec![
        ("view over a view, plain twin", r1("app_views", true), &decl, paths, "unread"),
        ("view over a view, the inner view's schema withheld", r1(W, true), &decl, paths, "name_withheld"),
        ("control, the inner view's schema withheld, no outer view", r1(W, false), &decl, paths, "complete"),
        ("exemption, a second object of the name, plain twin", r2(Some("v_exempt")), &exempt, paths, "unread"),
        ("exemption, the second object's name withheld", r2(Some(W)), &exempt, paths, "name_withheld"),
        ("control, the exempted view alone", r2(None), &exempt, paths, "complete"),
        ("policy with no schema, plain twin", r3(Some("orders")), &decl, pols, "row_not_of_type"),
        ("policy with no schema, its table's name withheld", r3(Some(W)), &decl, pols, "name_withheld"),
        ("control, the tenant policy alone", r3(None), &decl, pols, "complete"),
        ("inherits row with no schema, its name withheld", r_inh(W), &decl, paths, "name_withheld"),
        ("control, the inherits row naming another table", r_inh("base_t"), &decl, paths, "complete"),
    ];
    let mut wrong = Vec::new();
    for (case, snap, d, operand, want) in &docs {
        let got = rls_doc_operand(snap, d, operand);
        println!("row security, {case}: pd.rls_doc {operand} {got}");
        if got != *want {
            wrong.push(case.to_string());
        }
    }
    let role = |n: &str| {
        format!(
            ",{{\"rolname\":\"{n}\",\"rolcanlogin\":false,\"rolsuper\":false,\"rolinherit\":true,\
             \"rolbypassrls\":false}}"
        )
    };
    let mem = |member: &str, granted: &str| {
        format!("{{\"member\":\"{member}\",\"roleid\":\"{granted}\",\"inherit_option\":true,\"set_option\":true}}")
    };
    let p_priv = ",{\"schema\":\"public\",\"polrelid\":\"orders\",\"polname\":\"p_priv\",\"polcmd\":\"*\",\
                  \"polroles\":[\"priv_role\"],\"polpermissive\":true,\"polqual\":\"true\",\"polwithcheck\":\"true\"}";
    // the middle role rows as the collector writes them (two roles, each row its name), and the two membership rows
    let chain = |rows: &[&str], a: &str, b: &str| {
        let roles: String = std::iter::once("priv_role").chain(rows.iter().copied()).map(|n| role(n)).collect();
        rls_more("", p_priv, &roles, &format!("{},{}", mem("app_user", a), mem(b, "priv_role")), "")
    };
    let members: Vec<(&str, String, usize)> = vec![
        ("membership chain, two plain middle roles, plain twin", chain(&["grp_a", "grp_b"], "grp_a", "grp_b"), 0),
        ("membership chain, both middle names withheld", chain(&[W, W], W, W), 0),
        ("control, one plain middle role in both rows", chain(&["grp_a"], "grp_a", "grp_a"), 1),
    ];
    for (case, snap, want) in &members {
        let got = rls_policy_role_count(snap, "p_priv", "app_user");
        println!("row security, {case}: pd.rls_policy_role (p_priv, app_user) facts {got}");
        if got != *want {
            wrong.push(case.to_string());
        }
    }
    assert!(wrong.is_empty(), "cases not as pinned: {wrong:?}");
}

/// The declaration of OWNER-NOT-FORCED, as the spec rows of the word's cases hand it, and the same with the view
/// orders_view exempted.
const NW_DECLARATION: &str = r#"{"schema":"assure.postgresql.declaration/v1","id":"rls-owner-not-forced","major":18,"administrators":["postgres"],"applications":["app_user"],"protected_tables":["orders"],"declared_predicate":"(tenant_name = 'North West'::text)","rls_exempt_logins":["postgres"],"access_paths_complete":true}"#;
const NW_EXEMPT_DECLARATION: &str = r#"{"schema":"assure.postgresql.declaration/v1","id":"rls-owner-not-forced-view-exempt","major":18,"administrators":["postgres"],"applications":["app_user"],"protected_tables":["orders"],"declared_predicate":"(tenant_name = 'North West'::text)","rls_exempt_logins":["postgres"],"access_paths_complete":true,"view_exemptions":["orders_view"]}"#;

/// THE WORD `name_withheld`'s cases, each bundle as the spec row of the same name hands it (kernel_pd_rls), with
/// pd.rls_doc's three words at this head pinned as data, written before the maker is called: doc_paths_read,
/// doc_policies_read, doc_pairs_read. For each place where the row security read meets a name that may be the
/// withheld text (the table's owner, a policy's role, a view's owner, the membership list, a role row's name, a
/// membership's end, an access item, a policy's schema, an inherits row or a policy with one part not sent, a policy's
/// name, a view's base, a declared view exemption): the withheld name beside the bundle with the name not sent, a
/// bundle where another fault stands beside the withheld text (the existing word stays), a bundle of two withheld texts
/// alone (the word), and the bundles across the operands (each operand its own word).
const NW_CASES: [(&str, &str, &str, [&str; 3]); 59] = [
    (
        "NW-OWNER-THIRD",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"<withheld: structured value>","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false},{"schema":"public","relname":"orders_view","relkind":"v","owner":"app_user","relacl":null,"base_relations":[{"schema":"public","relname":"orders"}]}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["unread", "complete", "paths_not_whole"],
    ),
    (
        "NW-OWNER-FOURTH",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"<withheld: structured value>","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false},{"schema":"public","relname":"orders_view","relkind":"v","owner":"<withheld: structured value>","relacl":null,"reloptions":null,"base_relations":[{"schema":"public","relname":"orders"}]}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["name_withheld", "complete", "name_withheld"],
    ),
    (
        "NW-OWNER-POLICY-CMD",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"<withheld: structured value>","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"},{"schema":"public","polrelid":"orders","polname":"orders_z","polcmd":"z","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["name_withheld", "row_not_of_type", "paths_not_whole"],
    ),
    (
        "NW-POLROLE-THIRD",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"z","polroles":["<withheld: structured value>"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["complete", "row_not_of_type", "policies_not_whole"],
    ),
    (
        "NW-POLROLE-FOURTH",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["<withheld: structured value>"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"},{"schema":"public","polrelid":"orders","polname":"orders_second","polcmd":"*","polroles":["<withheld: structured value>"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["complete", "name_withheld", "name_withheld"],
    ),
    (
        "NW-POLROLE-TWO-POLICY",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"},{"schema":"public","polrelid":"orders","polname":"orders_second","polcmd":"*","polroles":["<withheld: structured value>"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["complete", "name_withheld", "name_withheld"],
    ),
    (
        "NW-POLROLE-MIXED",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["<withheld: structured value>"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"},{"schema":"public","polrelid":"orders","polname":"orders_z","polcmd":"z","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["complete", "row_not_of_type", "policies_not_whole"],
    ),
    (
        "NW-POLROLE-OWNER-UNSENT",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["<withheld: structured value>"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["unread", "name_withheld", "paths_not_whole"],
    ),
    (
        "NW-VIEW-OWNER-THIRD",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false},{"schema":"public","relname":"orders_view","relkind":"v","owner":"<withheld: structured value>","relacl":null,"base_relations":[{"schema":"public","relname":"orders"}]}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["unread", "complete", "paths_not_whole"],
    ),
    (
        "NW-VIEW-OWNER-FOURTH",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false},{"schema":"public","relname":"orders_view","relkind":"v","owner":"<withheld: structured value>","relacl":null,"reloptions":null,"base_relations":[{"schema":"public","relname":"orders"}]},{"schema":"public","relname":"orders_view2","relkind":"v","owner":"<withheld: structured value>","relacl":null,"reloptions":null,"base_relations":[{"schema":"public","relname":"orders"}]}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["name_withheld", "complete", "name_withheld"],
    ),
    (
        "NW-MEMBER-ROLEID",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[{"member":"app_user","roleid":"<withheld: structured value>","inherit_option":true,"set_option":true}],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["name_withheld", "complete", "name_withheld"],
    ),
    (
        "NW-MEMBER-ROLEID-NO-NAME",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[{"member":"app_user","inherit_option":true,"set_option":true}],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["unread", "complete", "paths_not_whole"],
    ),
    (
        "NW-MEMBER-THIRD",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[{"member":"app_user","roleid":"<withheld: structured value>","inherit_option":true,"set_option":true},{"member":"app_user","roleid":"postgres","inherit_option":null,"set_option":true}],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["unread", "complete", "paths_not_whole"],
    ),
    (
        "NW-MEMBER-FOURTH",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[{"member":"<withheld: structured value>","roleid":"postgres","inherit_option":true,"set_option":true},{"member":"app_user","roleid":"<withheld: structured value>","inherit_option":true,"set_option":true}],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["name_withheld", "complete", "name_withheld"],
    ),
    (
        "NW-ROLE-NAME",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false},{"rolname":"<withheld: structured value>","rolsuper":false,"bootstrap":false,"rolcanlogin":false,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["name_withheld", "complete", "name_withheld"],
    ),
    (
        "NW-ROLE-NAME-NO-NAME",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false},{"rolsuper":false,"bootstrap":false,"rolcanlogin":false,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["unread", "complete", "paths_not_whole"],
    ),
    (
        "NW-ROLE-NAME-THIRD",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false},{"rolname":"<withheld: structured value>","rolsuper":false,"bootstrap":false,"rolcanlogin":false,"rolinherit":true,"rolbypassrls":false},{"rolname":"dup","rolsuper":false,"bootstrap":false,"rolcanlogin":false,"rolinherit":true,"rolbypassrls":false},{"rolname":"dup","rolsuper":false,"bootstrap":false,"rolcanlogin":false,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["unread", "complete", "paths_not_whole"],
    ),
    (
        "NW-ROLE-NAME-FOURTH",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false},{"rolname":"<withheld: structured value>","rolsuper":false,"bootstrap":false,"rolcanlogin":false,"rolinherit":true,"rolbypassrls":false},{"rolname":"<withheld: structured value>","rolsuper":false,"bootstrap":false,"rolcanlogin":false,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["name_withheld", "complete", "name_withheld"],
    ),
    (
        "NW-MEMBER-END",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false},{"rolname":"<withheld: structured value>","rolsuper":false,"bootstrap":false,"rolcanlogin":false,"rolinherit":true,"rolbypassrls":false}],"memberships":[{"member":"<withheld: structured value>","roleid":"app_user","inherit_option":true,"set_option":true}],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["name_withheld", "complete", "name_withheld"],
    ),
    (
        "NW-MEMBER-END-NO-NAME",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false},{"rolsuper":false,"bootstrap":false,"rolcanlogin":false,"rolinherit":true,"rolbypassrls":false}],"memberships":[{"roleid":"app_user","inherit_option":true,"set_option":true}],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["unread", "complete", "paths_not_whole"],
    ),
    (
        "NW-MEMBER-END-THIRD",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false},{"rolname":"<withheld: structured value>","rolsuper":false,"bootstrap":false,"rolcanlogin":false,"rolinherit":true,"rolbypassrls":false}],"memberships":[{"member":"<withheld: structured value>","roleid":"app_user","inherit_option":true,"set_option":true},{"member":"ghost","roleid":"app_user","inherit_option":true,"set_option":true}],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["unread", "complete", "paths_not_whole"],
    ),
    (
        "NW-MEMBER-END-FOURTH",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false},{"rolname":"<withheld: structured value>","rolsuper":false,"bootstrap":false,"rolcanlogin":false,"rolinherit":true,"rolbypassrls":false}],"memberships":[{"member":"<withheld: structured value>","roleid":"app_user","inherit_option":true,"set_option":true},{"member":"app_user","roleid":"<withheld: structured value>","inherit_option":true,"set_option":true}],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["name_withheld", "complete", "name_withheld"],
    ),
    (
        "NW-MEMBER-END-PLAIN",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[{"member":"ghost","roleid":"app_user","inherit_option":true,"set_option":true}],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["unread", "complete", "paths_not_whole"],
    ),
    (
        "NW-ACL-ITEM",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user","<withheld: structured value>"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["name_withheld", "complete", "name_withheld"],
    ),
    (
        "NW-ACL-ITEM-OPTION",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user","<withheld option>"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["unread", "complete", "paths_not_whole"],
    ),
    (
        "NW-ACL-ITEM-THIRD",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user","<withheld: structured value>","not an item"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["unread", "complete", "paths_not_whole"],
    ),
    (
        "NW-ACL-ITEM-FOURTH",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user","<withheld: structured value>"],"relrowsecurity":true,"relforcerowsecurity":false},{"schema":"public","relname":"orders_view","relkind":"v","owner":"app_user","relacl":["app_user=arwdDxtm/app_user","<withheld: structured value>"],"reloptions":null,"base_relations":[{"schema":"public","relname":"orders"}]}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["name_withheld", "complete", "name_withheld"],
    ),
    (
        "NW-POL-SCHEMA",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"<withheld: structured value>","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["complete", "name_withheld", "name_withheld"],
    ),
    (
        "NW-POL-SCHEMA-NO-NAME",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["complete", "row_not_of_type", "policies_not_whole"],
    ),
    (
        "NW-POL-SCHEMA-THIRD",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"<withheld: structured value>","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"},{"schema":"public","polrelid":"orders","polname":"orders_z","polcmd":"z","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["complete", "row_not_of_type", "policies_not_whole"],
    ),
    (
        "NW-POL-SCHEMA-FOURTH",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"<withheld: structured value>","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"},{"schema":"<withheld: structured value>","polrelid":"orders","polname":"orders_second","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["complete", "name_withheld", "name_withheld"],
    ),
    (
        "NW-INHERITS",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[{"parent_schema":null,"parent":"<withheld: structured value>","child_schema":"public","child":"ledger"}]}"#,
        NW_DECLARATION,
        ["name_withheld", "complete", "name_withheld"],
    ),
    (
        "NW-INHERITS-NO-NAME",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[{"parent_schema":null,"child_schema":"public","child":"ledger"}]}"#,
        NW_DECLARATION,
        ["complete", "complete", "complete"],
    ),
    (
        "NW-INHERITS-THIRD",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[{"parent_schema":null,"parent":"<withheld: structured value>","child_schema":"public","child":"ledger"},{"parent_schema":"public","parent":"orders","child_schema":"public","child":"orders_2024"}]}"#,
        NW_DECLARATION,
        ["unread", "complete", "paths_not_whole"],
    ),
    (
        "NW-INHERITS-FOURTH",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[{"parent_schema":null,"parent":"<withheld: structured value>","child_schema":"public","child":"ledger"},{"parent_schema":"public","parent":"ledger2","child_schema":null,"child":"<withheld: structured value>"}]}"#,
        NW_DECLARATION,
        ["name_withheld", "complete", "name_withheld"],
    ),
    (
        "NW-POL-OPEN",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"},{"schema":null,"polrelid":"<withheld: structured value>","polname":"p_open","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"true","polwithcheck":"true"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["complete", "name_withheld", "name_withheld"],
    ),
    (
        "NW-POL-OPEN-NO-NAME",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"},{"schema":null,"polname":"p_open","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"true","polwithcheck":"true"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["complete", "row_not_of_type", "policies_not_whole"],
    ),
    (
        "NW-POL-NAME",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"<withheld: structured value>","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["complete", "name_withheld", "name_withheld"],
    ),
    (
        "NW-POL-NAME-NO-NAME",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["complete", "row_no_name", "policies_not_whole"],
    ),
    (
        "NW-POL-NAME-THIRD",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"<withheld: structured value>","polcmd":"z","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["complete", "row_no_name", "policies_not_whole"],
    ),
    (
        "NW-POL-NAME-FOURTH",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"<withheld: structured value>","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"},{"schema":"public","polrelid":"orders","polname":"<withheld: structured value>","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["complete", "name_withheld", "name_withheld"],
    ),
    (
        "NW-VIEW-BASE",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false},{"schema":"public","relname":"orders_view","relkind":"v","owner":"app_user","relacl":null,"reloptions":null,"base_relations":[{"schema":"other_schema","relname":"<withheld: structured value>"}]}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["name_withheld", "complete", "name_withheld"],
    ),
    (
        "NW-VIEW-BASE-NO-NAME",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false},{"schema":"public","relname":"orders_view","relkind":"v","owner":"app_user","relacl":null,"reloptions":null,"base_relations":[{"schema":"other_schema"}]}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["unread", "complete", "paths_not_whole"],
    ),
    (
        "NW-VIEW-BASE-THIRD",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false},{"schema":"public","relname":"orders_view","relkind":"v","owner":"app_user","relacl":null,"reloptions":null,"base_relations":[{"schema":"other_schema","relname":"<withheld: structured value>"}]},{"schema":"public","relname":"orders_view2","relkind":"v","owner":"app_user","relacl":null,"reloptions":null,"base_relations":null}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["unread", "complete", "paths_not_whole"],
    ),
    (
        "NW-VIEW-BASE-FOURTH",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false},{"schema":"public","relname":"orders_view","relkind":"v","owner":"app_user","relacl":null,"reloptions":null,"base_relations":[{"schema":"other_schema","relname":"<withheld: structured value>"}]},{"schema":"public","relname":"orders_view2","relkind":"v","owner":"app_user","relacl":null,"reloptions":null,"base_relations":[{"schema":"other_schema","relname":"<withheld: structured value>"}]}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["name_withheld", "complete", "name_withheld"],
    ),
    (
        "NW-VIEW-OVER-T",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false},{"schema":"public","relname":"orders_view","relkind":"v","owner":"app_user","relacl":null,"reloptions":null,"base_relations":[{"schema":"<withheld: structured value>","relname":"orders"}]}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["name_withheld", "complete", "name_withheld"],
    ),
    (
        "NW-VIEW-OVER-T-NO-NAME",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false},{"schema":"public","relname":"orders_view","relkind":"v","owner":"app_user","relacl":null,"reloptions":null,"base_relations":[{"relname":"orders"}]}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["unread", "complete", "paths_not_whole"],
    ),
    (
        "NW-VIEW-OVER-T-THIRD",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false},{"schema":"public","relname":"orders_view","relkind":"v","owner":"app_user","relacl":null,"reloptions":null,"base_relations":[{"schema":"<withheld: structured value>","relname":"orders"}]}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["unread", "complete", "paths_not_whole"],
    ),
    (
        "NW-VIEW-OVER-T-FOURTH",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false},{"schema":"public","relname":"orders_view","relkind":"v","owner":"app_user","relacl":null,"reloptions":null,"base_relations":[{"schema":"<withheld: structured value>","relname":"orders"}]},{"schema":"public","relname":"orders_view2","relkind":"v","owner":"app_user","relacl":null,"reloptions":null,"base_relations":[{"schema":"<withheld: structured value>","relname":"orders"}]}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["name_withheld", "complete", "name_withheld"],
    ),
    (
        "NW-VIEW-EXEMPT",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false},{"schema":"public","relname":"orders_view","relkind":"v","owner":"app_user","relacl":null,"reloptions":null,"base_relations":[{"schema":"public","relname":"orders"}]},{"schema":"other_schema","relname":"<withheld: structured value>","relkind":"S","owner":"app_user"}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_EXEMPT_DECLARATION,
        ["name_withheld", "complete", "name_withheld"],
    ),
    (
        "NW-VIEW-EXEMPT-NO-NAME",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false},{"schema":"public","relname":"orders_view","relkind":"v","owner":"app_user","relacl":null,"reloptions":null,"base_relations":[{"schema":"public","relname":"orders"}]},{"schema":"other_schema","relkind":"S","owner":"app_user"}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_EXEMPT_DECLARATION,
        ["unread", "complete", "paths_not_whole"],
    ),
    (
        "NW-VIEW-EXEMPT-THIRD",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false},{"schema":"public","relname":"orders_view","relkind":"v","owner":"app_user","relacl":null,"base_relations":[{"schema":"public","relname":"orders"}]},{"schema":"other_schema","relname":"<withheld: structured value>","relkind":"S","owner":"app_user"}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_EXEMPT_DECLARATION,
        ["unread", "complete", "paths_not_whole"],
    ),
    (
        "NW-VIEW-EXEMPT-FOURTH",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false},{"schema":"public","relname":"orders_view","relkind":"v","owner":"app_user","relacl":null,"reloptions":null,"base_relations":[{"schema":"public","relname":"orders"}]},{"schema":"public","relname":"<withheld: structured value>","relkind":"v","owner":"app_user","relacl":null,"reloptions":null,"base_relations":[{"schema":"public","relname":"orders"}]},{"schema":"other_schema","relname":"<withheld: structured value>","relkind":"S","owner":"app_user"}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_EXEMPT_DECLARATION,
        ["name_withheld", "complete", "name_withheld"],
    ),
    (
        "WITHHELD-OWNER",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"<withheld: structured value>","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["name_withheld", "complete", "name_withheld"],
    ),
    (
        "WITHHELD-OWNER-NO-NAME",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["unread", "complete", "paths_not_whole"],
    ),
    (
        "WITHHELD-POLROLE",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["<withheld: structured value>"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["complete", "name_withheld", "name_withheld"],
    ),
    (
        "WITHHELD-POLROLE-NO-NAME",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":[null],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["complete", "row_not_of_type", "policies_not_whole"],
    ),
    (
        "WITHHELD-VIEW-OWNER",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false},{"schema":"public","relname":"orders_view","relkind":"v","owner":"<withheld: structured value>","relacl":null,"reloptions":null,"base_relations":[{"schema":"public","relname":"orders"}]}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["name_withheld", "complete", "name_withheld"],
    ),
    (
        "WITHHELD-VIEW-OWNER-NO-NAME",
        r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false},{"schema":"public","relname":"orders_view","relkind":"v","relacl":null,"reloptions":null,"base_relations":[{"schema":"public","relname":"orders"}]}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#,
        NW_DECLARATION,
        ["unread", "complete", "paths_not_whole"],
    ),
];

#[test]
fn name_withheld_where_the_withheld_text_alone_stops_a_row_security_read() {
    let mut wrong = Vec::new();
    for (case, snapshot, declaration, want) in NW_CASES {
        let got: Vec<String> = ["doc_paths_read", "doc_policies_read", "doc_pairs_read"]
            .iter()
            .map(|o| rls_doc_operand(snapshot, declaration, o))
            .collect();
        println!(
            "row security, {case}: pd.rls_doc doc_paths_read {} doc_policies_read {} doc_pairs_read {}",
            got[0], got[1], got[2]
        );
        if got != want {
            wrong.push(case);
        }
    }
    assert!(wrong.is_empty(), "cases not as pinned: {wrong:?}");
}

/// A security definer view over the protected table whose owner is a plain name on no role row, beside an access item
/// of the view that is the withheld text (the spec row NW-VIEW-OWNER-NO-ROLE): where a login stands, every such view
/// leads a path to that owner, so the walk is not whole by another fault and the existing word stays.
const NW_VIEW_OWNER_NO_ROLE: &str = r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false},{"schema":"public","relname":"orders_view","relkind":"v","owner":"ghost_view_owner","relacl":["<withheld: structured value>"],"reloptions":null,"base_relations":[{"schema":"public","relname":"orders"}]}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#;

/// A role row named by the withheld text whose superuser switch is not sent (the spec row NW-ROLE-NAME-SWITCH): the
/// row's switches are a source of the walk read on every row of the role list, the row's name read or not, so the walk
/// is not whole by another fault and the existing word stays.
const NW_ROLE_NAME_SWITCH: &str = r#"{"collection":{"server_version_num":180007,"unreadable_views":[]},"roles":[{"rolname":"postgres","rolsuper":true,"bootstrap":true,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":true},{"rolname":"app_user","rolsuper":false,"bootstrap":false,"rolcanlogin":true,"rolinherit":true,"rolbypassrls":false},{"rolname":"<withheld: structured value>","rolsuper":null,"bootstrap":false,"rolcanlogin":false,"rolinherit":true,"rolbypassrls":false}],"memberships":[],"objects":[{"schema":"public","relname":"orders","relkind":"r","owner":"app_user","relacl":["app_user=arwdDxtm/app_user"],"relrowsecurity":true,"relforcerowsecurity":false}],"policies":[{"schema":"public","polrelid":"orders","polname":"orders_tenant","polcmd":"*","polroles":["app_user"],"polpermissive":true,"polqual":"(tenant_name = 'North West'::text)","polwithcheck":"(tenant_name = 'North West'::text)"}],"inherits":[]}"#;

/// One bundle's pd.rls_doc three words beside its pinned words, printed as the word's cases print them.
fn nw_case(case: &str, snapshot: &str, declaration: &str, want: [&str; 3]) {
    let got: Vec<String> = ["doc_paths_read", "doc_policies_read", "doc_pairs_read"]
        .iter()
        .map(|o| rls_doc_operand(snapshot, declaration, o))
        .collect();
    println!(
        "row security, {case}: pd.rls_doc doc_paths_read {} doc_policies_read {} doc_pairs_read {}",
        got[0], got[1], got[2]
    );
    assert_eq!(got, want, "case {case} not as pinned");
}

#[test]
fn a_definer_view_owner_on_no_role_row_stops_the_walk_beside_a_withheld_text() {
    nw_case("NW-VIEW-OWNER-NO-ROLE", NW_VIEW_OWNER_NO_ROLE, NW_DECLARATION, ["unread", "complete", "paths_not_whole"]);
}

#[test]
fn a_switch_not_sent_on_a_role_row_named_by_the_withheld_text_stops_the_walk() {
    nw_case("NW-ROLE-NAME-SWITCH", NW_ROLE_NAME_SWITCH, NW_DECLARATION, ["unread", "complete", "paths_not_whole"]);
}
