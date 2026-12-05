//! The maker of po.collection_privilege, THE LEAST-PRIVILEGE TEST OF THE COLLECTION ROLE: one fact, always written,
//! its `doc` the word `snapshot`. The served reader drops the collection role from every domain on the premise that
//! it is least-privilege, and tests that premise before any domain is written; a role that is not, or a test that
//! cannot be made, leaves every domain but two not observed. This fact is that test, made from the same bytes.
//!
//! `word` is `least_privilege`, `elevated` or `not_read`:
//!
//! - `not_read` where a list the test reads is not read whole, the first in the served reader's order: the
//!   `collection` object (po.section_read's word), the collection role's name (`collection_role_unnamed`: no text
//!   `collection.role`, or the side file's `role` another text), then `roles`, the collection role's own row
//!   (`role_row_absent`), `memberships`, and the lists whose owners and access lists name roles: `databases`,
//!   `schemas`, `functions`, `objects`, `publications`, `policies`, `pg_db_role_setting` and `default_acl`. A list
//!   reads whole only where the snapshot's gate reads it whole (its view readable, a list, every row an object with
//!   every column collected at the major, no null where none is observed, its unique key texts held once) AND the
//!   collector's one entries item for it says so, its status read against the list (po.section_read's `gate`: COMMON
//!   rules 1 and 8, its words `not_listed`, `twice`, `observed_no_rows`, `empty_beside_rows`, `rows_differ` and the
//!   rest). Beside the gate, as the served gate reads them: `column_not_text` where a column the served reader holds
//!   as a text is not one (roles.rolname, memberships.member and roleid, objects.relname, schema and relkind,
//!   policies.polrelid and schema); `relkind_unclassified` and `base_tables_on_table` on objects; `pg_catalog_absent`
//!   where schemas lacks pg_catalog; `role_named_absent` where a role the snapshot names elsewhere is no roles row;
//!   `member_not_role` where a membership names a role that is no roles row; `acl_not_list` where an access list is
//!   neither null nor a list; `acl_item_not_text` where an item of an access list is no text and `acl_item_not_read`
//!   where the item pattern (`acl_item`) does not read it (an item not read is never skipped). `role_named_public`
//!   (section `roles`) where a roles row, or a role reference the snapshot names outside `roles`, is the word PUBLIC
//!   in any letter case: such a role is refused with its own word, as the served explorer refuses it, until a row
//!   shows the kind reads it right. All roles is never a name here: in an access item it is the empty grantee, and in
//!   a policy's role list the collector's own text for the role oid 0, `public` in lower case as collect_pg.py
//!   writes it (v0.1.11 line 242); no other text is set aside. `name_withheld` where a name the walk reads (the
//!   collection role, a membership's role reached from it, a list's owner or an access item's grantee) is the
//!   collector's withheld text (mod.rs, `name_withheld`) and no witness was found: a withheld name may be any role, so
//!   it is not read as outside the walk; `section` names where it stood. Last, `role_row_disagrees` where the side file's `collection_role_row` is an object one
//!   of whose members differs from the role's row (the served reader refuses the whole run there). `section` names
//!   the list where the read stopped (`collection` for the first two words, none for the last).
//! - `elevated` where the role is read and holds a power: the first witness in the served reader's order, `elevation`
//!   saying which: `admin_option` (a membership of the role with an admin option not JSON false; the witness the
//!   role it is held on, the least by its text), `owner` (a list's owner column that names the role or a role it is a
//!   member of, directly or through others; pg_db_role_setting.setrole is read and never a witness; a withheld name
//!   is never a witness, and the witness is then the first that is not withheld), `default_privileges`
//!   (default_acl.defaclrole so), `grant` (an access list item whose grantee is such a role, CONNECT alone on a database
//!   aside; the witness the item's text), `attribute` (rolsuper, rolcreaterole, rolcreatedb, rolbypassrls or
//!   rolreplication, in that order, not JSON false; the witness the attribute's name) and `membership` (a role it is
//!   a member of outside pg_read_all_settings, pg_read_all_stats, pg_stat_scan_tables and pg_monitor; the least by its
//!   text). `section` names where the witness stands.
//! - `least_privilege` where every list is read whole and no witness is found.
//!
//! `unread` is `none` where the word is not `not_read`. `witness` is null and `elevation` `none` where the word is
//! not `elevated`. A policy's role list is read (its list must be whole) and, as the served reader reads it, gives no
//! witness. Names are compared as written: no letter case is folded and nothing is trimmed.

use super::section_read::{Column, Section, C, N};
use super::Node;
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "po.collection_privilege";

/// The attributes the served reader holds as powers, in its order.
const ELEVATED: [&str; 5] = ["rolsuper", "rolcreaterole", "rolcreatedb", "rolbypassrls", "rolreplication"];
/// The collector's own text for all roles in a policy's role list (collect_pg.py v0.1.11 line 242: the role oid 0
/// written `public`); it is the one text read as all roles there, and no role can bear it, since the role list
/// refuses the name PUBLIC in any letter case.
const ALL_ROLES: &str = "public";
/// The roles a collection role may be a member of (the served reader's rulings 28 and 33).
const ACCEPTED: [&str; 4] = ["pg_read_all_settings", "pg_read_all_stats", "pg_stat_scan_tables", "pg_monitor"];

const ROLES: Section = Section {
    name: "roles",
    entry: "roles",
    view: "pg_roles",
    columns: &[
        Column("rolname", C, 14),
        Column("rolsuper", C, 14),
        Column("rolinherit", C, 14),
        Column("rolcreaterole", C, 14),
        Column("rolcreatedb", C, 14),
        Column("rolreplication", C, 14),
        Column("rolbypassrls", C, 14),
        Column("rolcanlogin", C, 14),
        Column("rolconnlimit", C, 14),
        Column("rolvaliduntil", N, 14),
    ],
    unique: &["rolname"],
};
const MEMBERSHIPS: Section = Section {
    name: "memberships",
    entry: "memberships",
    view: "pg_auth_members",
    columns: &[
        Column("roleid", C, 14),
        Column("member", C, 14),
        Column("grantor", C, 14),
        Column("admin_option", C, 14),
        Column("inherit_option", C, 16),
        Column("set_option", C, 16),
    ],
    unique: &[],
};
const DATABASES: Section = Section {
    name: "databases",
    entry: "databases",
    view: "pg_database",
    columns: &[
        Column("datname", C, 14),
        Column("owner", C, 14),
        Column("datallowconn", C, 14),
        Column("datistemplate", C, 14),
        Column("datacl", N, 14),
        Column("is_current", C, 14),
    ],
    unique: &["datname"],
};
const SCHEMAS: Section = Section {
    name: "schemas",
    entry: "schemas",
    view: "pg_namespace",
    columns: &[Column("nspname", C, 14), Column("nspowner", C, 14), Column("nspacl", N, 14)],
    unique: &["nspname"],
};
const FUNCTIONS: Section = Section {
    name: "functions",
    entry: "functions",
    view: "pg_proc",
    columns: &[
        Column("proname", C, 14),
        Column("schema", C, 14),
        Column("arguments", C, 14),
        Column("prokind", C, 14),
        Column("prosecdef", C, 14),
        Column("proconfig", N, 14),
        Column("proacl", N, 14),
        Column("proowner", C, 14),
    ],
    unique: &["schema", "proname", "arguments"],
};
const OBJECTS: Section = Section {
    name: "objects",
    entry: "objects",
    view: "pg_class",
    columns: &[
        Column("relname", C, 14),
        Column("schema", C, 14),
        Column("relkind", C, 14),
        Column("owner", C, 14),
        Column("relacl", N, 14),
        Column("relrowsecurity", C, 14),
        Column("relforcerowsecurity", C, 14),
        Column("reloptions", N, 14),
        Column("base_tables", N, 14),
    ],
    unique: &["schema", "relname"],
};
const PUBLICATIONS: Section = Section {
    name: "publications",
    entry: "publications",
    view: "pg_publication",
    columns: &[
        Column("pubname", C, 14),
        Column("pubowner", C, 14),
        Column("puballtables", C, 14),
        Column("pubinsert", C, 14),
        Column("pubupdate", C, 14),
        Column("pubdelete", C, 14),
        Column("pubtruncate", C, 14),
        Column("pubviaroot", C, 14),
    ],
    unique: &["pubname"],
};
const POLICIES: Section = Section {
    name: "policies",
    entry: "policies",
    view: "pg_policy",
    columns: &[
        Column("polname", C, 14),
        Column("polrelid", C, 14),
        Column("schema", C, 14),
        Column("polcmd", C, 14),
        Column("polpermissive", C, 14),
        Column("polroles", C, 14),
        Column("polqual", N, 14),
        Column("polwithcheck", N, 14),
    ],
    unique: &["schema", "polrelid", "polname"],
};
const DB_ROLE_SETTING: Section = Section {
    name: "pg_db_role_setting",
    entry: "pg_db_role_setting",
    view: "pg_db_role_setting",
    columns: &[Column("setdatabase", N, 14), Column("setrole", N, 14), Column("setconfig", C, 14)],
    unique: &[],
};
const DEFAULT_ACL: Section = Section {
    name: "default_acl",
    entry: "default_acl",
    view: "pg_default_acl",
    columns: &[
        Column("defaclrole", C, 14),
        Column("defaclnamespace", N, 14),
        Column("defaclobjtype", C, 14),
        Column("defaclacl", C, 14),
    ],
    unique: &[],
};

/// The lists the test reads after the role's row and its memberships, in the served reader's order.
const REFERENCED: [&Section; 8] =
    [&DATABASES, &SCHEMAS, &FUNCTIONS, &OBJECTS, &PUBLICATIONS, &POLICIES, &DB_ROLE_SETTING, &DEFAULT_ACL];

/// The columns that name a role, as the served reader's ROLE_REFERENCES and its default privileges: (section,
/// column, form), the form `name` (one role), `acl` (an access list) or `names` (a list of roles).
const REFERENCES: [(&str, &str, &str); 13] = [
    ("databases", "owner", "name"),
    ("databases", "datacl", "acl"),
    ("schemas", "nspowner", "name"),
    ("schemas", "nspacl", "acl"),
    ("functions", "proowner", "name"),
    ("functions", "proacl", "acl"),
    ("objects", "owner", "name"),
    ("objects", "relacl", "acl"),
    ("publications", "pubowner", "name"),
    ("policies", "polroles", "names"),
    ("pg_db_role_setting", "setrole", "name"),
    ("default_acl", "defaclrole", "name"),
    ("default_acl", "defaclacl", "acl"),
];

/// The columns the served reader holds as texts (its STRING_COLUMNS).
const TEXTS: [(&str, &[&str]); 4] = [
    ("roles", &["rolname"]),
    ("memberships", &["member", "roleid"]),
    ("objects", &["relname", "schema", "relkind"]),
    ("policies", &["polrelid", "schema"]),
];

/// The relation kinds the served reader classifies, and those of them that are views.
const RELKINDS: [&str; 12] = [
    "v", "view", "m", "materialized view", "r", "p", "f", "table", "partitioned table", "foreign table", "S",
    "sequence",
];
const VIEWS: [&str; 4] = ["v", "view", "m", "materialized view"];

/// The test's reading: (word, elevation, witness, unread, section).
#[derive(Debug, PartialEq, Eq)]
pub(super) struct Read {
    pub(super) word: &'static str,
    pub(super) elevation: &'static str,
    pub(super) witness: Option<String>,
    pub(super) unread: &'static str,
    pub(super) section: &'static str,
}

fn not_read(unread: &'static str, section: &'static str) -> Read {
    Read { word: "not_read", elevation: "none", witness: None, unread, section }
}

fn elevated(elevation: &'static str, witness: &str, section: &'static str) -> Read {
    Read { word: "elevated", elevation, witness: Some(witness.to_string()), unread: "none", section }
}

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["doc", "word", "elevation", "witness", "unread", "section"])?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let sidecar = super::object(&p.sidecar);
    let major = super::section_read::observed_major(p)?;
    let r = read(snapshot.as_deref(), sidecar.as_deref(), major.as_deref());
    let w = |t: &str| Value::Str(t.to_string());
    Ok(vec![Made {
        kind: KIND.to_string(),
        status: Status::Known,
        values: vec![
            w("snapshot"),
            w(r.word),
            w(r.elevation),
            r.witness.as_deref().map_or(Value::Null, w),
            w(r.unread),
            w(r.section),
        ],
    }])
}

type Side<'a> = Option<&'a [(String, Node)]>;

/// The test over the snapshot and the side file at the observed major (none where the major is not observed).
pub(super) fn read(s: Side, side: Side, major: Option<&str>) -> Read {
    let collection = super::section_read::word_of(s, side, "collection", major);
    if collection != "complete" {
        return not_read(collection, "collection");
    }
    let Some(role) = super::collection_role(s, side) else { return not_read("collection_role_unnamed", "collection") };
    if super::name_withheld(role) {
        return not_read("name_withheld", "collection");
    }
    let at = |section: &Section| list_word(s, side, section, major);
    if let Some(w) = at(&ROLES) {
        return not_read(w, "roles");
    }
    let roles = super::section_read::rows(s, "roles").unwrap_or(&[]);
    let Some(row) = roles.iter().find(|r| r.get("rolname").and_then(Node::as_str) == Some(role)) else {
        return not_read("role_row_absent", "roles");
    };
    if let Some(w) = at(&MEMBERSHIPS) {
        return not_read(w, "memberships");
    }
    let memberships = super::section_read::rows(s, "memberships").unwrap_or(&[]);
    let edges: Vec<(&str, &str)> = memberships
        .iter()
        .filter_map(|m| Some((m.get("member")?.as_str()?, m.get("roleid")?.as_str()?)))
        .collect();
    if super::memberships_missing_observed_privilege(&edges, s, side) {
        return not_read("rows_differ", "memberships");
    }
    let mut admin: Vec<&str> = memberships
        .iter()
        .filter(|m| m.get("member").and_then(Node::as_str) == Some(role))
        .filter(|m| !matches!(m.get("admin_option"), Some(Node::Bool(false))))
        .filter_map(|m| m.get("roleid").and_then(Node::as_str))
        .collect();
    admin.sort_unstable();
    // the first section where a withheld name stood in the walk's way, where one did
    let mut withheld: Option<&'static str> = admin.iter().any(|a| super::name_withheld(a)).then_some("memberships");
    admin.retain(|a| !super::name_withheld(a));
    // the roles the collection role is a member of, directly or through others (itself aside)
    let mut held: Vec<&str> = Vec::new();
    let mut frontier: Vec<&str> = vec![role];
    while !frontier.is_empty() {
        let mut next: Vec<&str> = Vec::new();
        for (member, parent) in &edges {
            if frontier.contains(member) && *parent != role && !held.contains(parent) && !next.contains(parent) {
                next.push(parent);
            }
        }
        if withheld.is_none() && next.iter().any(|n| super::name_withheld(n)) {
            withheld = Some("memberships");
        }
        held.extend(next.iter().copied());
        frontier = next;
    }
    let holders: Vec<&str> = std::iter::once(role).chain(held.iter().copied()).collect();
    let mut grant: Option<(&'static str, String, &'static str)> = None;
    for section in REFERENCED {
        if let Some(w) = at(section) {
            return not_read(w, section.name);
        }
        for (name, column, form) in REFERENCES.iter().filter(|r| r.0 == section.name) {
            for r in super::section_read::rows(s, name).unwrap_or(&[]) {
                let value = r.get(column);
                match *form {
                    "name" => {
                        if let Some(t) = value.and_then(Node::as_str) {
                            if super::name_withheld(t) && *name != "pg_db_role_setting" && withheld.is_none() {
                                withheld = Some(section.name);
                            }
                            if holders.contains(&t) && *name != "pg_db_role_setting" && grant.is_none() {
                                let e = if *name == "default_acl" { "default_privileges" } else { "owner" };
                                grant = Some((e, t.to_string(), section.name));
                            }
                        }
                    }
                    "acl" => {
                        let items: &[Node] = match value {
                            Some(Node::Arr(a)) => a,
                            Some(Node::Null) | None => &[],
                            Some(_) => return not_read("acl_not_list", section.name),
                        };
                        for item in items {
                            // an item not read is not read, never skipped
                            let Some(text) = item.as_str() else { return not_read("acl_item_not_text", section.name) };
                            let Some((grantee, privileges, _)) = acl_item(text) else {
                                return not_read("acl_item_not_read", section.name);
                            };
                            if super::name_withheld(&grantee) && withheld.is_none() {
                                withheld = Some(section.name);
                            }
                            let connect_only = *name == "databases" && privileges.chars().all(|c| c == 'c');
                            if holders.contains(&grantee.as_str()) && !connect_only && grant.is_none() {
                                grant = Some(("grant", text.to_string(), section.name));
                            }
                        }
                    }
                    _ => {}
                }
            }
        }
    }
    if let Some(Node::Obj(side_row)) = side.and_then(|m| super::get(m, "collection_role_row")) {
        let Node::Obj(own) = row else { return not_read("role_row_absent", "roles") };
        let differs = side_row.iter().any(|(k, v)| super::get(own, k).is_some_and(|o| !same(o, v)));
        if differs {
            return not_read("role_row_disagrees", "none");
        }
    }
    if let Some(first) = admin.first() {
        return elevated("admin_option", first, "memberships");
    }
    if let Some((e, witness, section)) = grant {
        return elevated(e, &witness, section);
    }
    if let Some(a) = ELEVATED.iter().find(|a| !matches!(row.get(a), Some(Node::Bool(false)))) {
        return elevated("attribute", a, "roles");
    }
    let mut extra: Vec<&str> =
        held.iter().copied().filter(|h| !ACCEPTED.contains(h) && !super::name_withheld(h)).collect();
    extra.sort_unstable();
    if let Some(first) = extra.first() {
        return elevated("membership", first, "memberships");
    }
    if let Some(section) = withheld {
        return not_read("name_withheld", section);
    }
    Read { word: "least_privilege", elevation: "none", witness: None, unread: "none", section: "none" }
}

/// None where the list reads whole, else its word: the gate's (snapshot and collector), then the served gate's
/// checks beside it.
fn list_word(s: Side, side: Side, section: &Section, major: Option<&str>) -> Option<&'static str> {
    let w = super::section_read::gate(s, side, section, major);
    if w != "complete" {
        return Some(w);
    }
    let rows = super::section_read::rows(s, section.name).unwrap_or(&[]);
    for (name, columns) in TEXTS {
        if name == section.name && rows.iter().any(|r| columns.iter().any(|c| r.get(c).and_then(Node::as_str).is_none())) {
            return Some("column_not_text");
        }
    }
    if section.name == "objects" {
        for r in rows {
            let kind = r.get("relkind").and_then(Node::as_str).unwrap_or("");
            if kind.is_empty() || !RELKINDS.contains(&kind) {
                return Some("relkind_unclassified");
            }
            if !VIEWS.contains(&kind) && !matches!(r.get("base_tables"), Some(Node::Null)) {
                return Some("base_tables_on_table");
            }
        }
    }
    if section.name == "schemas" && !rows.iter().any(|r| r.get("nspname").and_then(Node::as_str) == Some("pg_catalog")) {
        return Some("pg_catalog_absent");
    }
    let names: Vec<&str> = super::section_read::rows(s, "roles").unwrap_or(&[]).iter().filter_map(|r| r.get("rolname")?.as_str()).collect();
    // a role named PUBLIC in any letter case, as a row or as a reference, is refused with its own word
    if section.name == "roles"
        && (names.iter().any(|n| n.eq_ignore_ascii_case("public")) || named(s, major).iter().any(|n| n.eq_ignore_ascii_case("public")))
    {
        return Some("role_named_public");
    }
    if section.name == "roles" && !named(s, major).iter().all(|n| names.contains(&n.as_str())) {
        return Some("role_named_absent");
    }
    if section.name == "memberships"
        && rows.iter().any(|r| ["member", "roleid"].iter().any(|c| r.get(c).and_then(Node::as_str).is_none_or(|t| t.is_empty() || !names.contains(&t))))
    {
        return Some("member_not_role");
    }
    None
}

/// Every role name the snapshot names outside `roles`, as the served reader's roles gate gathers them: the
/// collection role, each reference column of a list section's object rows (texts; a role list's texts but the
/// collector's own text for all roles, `public` in lower case; an access list's grantee and grantor, the empty
/// grantee, all roles, aside) and, from major 16, memberships.grantor.
fn named(s: Side, major: Option<&str>) -> Vec<String> {
    let mut out = Vec::new();
    if let Some(r) = s.and_then(|m| super::get(m, "collection")).and_then(|c| c.get("role")).and_then(Node::as_str) {
        if !r.is_empty() {
            out.push(r.to_string());
        }
    }
    let sixteen = major.and_then(|m| m.parse::<u8>().ok()).is_some_and(|m| m >= 16);
    let grantor = [("memberships", "grantor", "name")];
    let all = REFERENCES.iter().filter(|r| r.0 != "default_acl").chain(if sixteen { grantor.iter() } else { [].iter() });
    for (section, column, form) in all {
        let Some(Node::Arr(rows)) = s.and_then(|m| super::get(m, section)) else { continue };
        for r in rows {
            let Node::Obj(m) = r else { continue };
            match (*form, super::get(m, column)) {
                ("name", Some(Node::Str(t))) => out.push(t.clone()),
                ("names", Some(Node::Arr(a))) => {
                    out.extend(a.iter().filter_map(Node::as_str).filter(|t| *t != ALL_ROLES).map(String::from))
                }
                ("acl", Some(Node::Arr(a))) => {
                    for item in a.iter().filter_map(Node::as_str) {
                        if let Some((grantee, _, grantor)) = acl_item(item) {
                            out.extend([grantee, grantor].into_iter().filter(|n| !n.is_empty()));
                        }
                    }
                }
                _ => {}
            }
        }
    }
    out
}

/// One access list item as the served reader's pattern reads it, `grantee=privileges/grantor`: (grantee, privileges,
/// grantor), a grantee or grantor in double quotes read with its doubled quotes as one; none where it does not read.
/// The grantee is a quoted name or any run of characters without `"`, `=` and `/` (the empty run is all roles); the
/// privileges letters or `*`; the grantor one or more characters, no line feed among them but one at the very end.
fn acl_item(text: &str) -> Option<(String, String, String)> {
    let chars: Vec<char> = text.chars().collect();
    let mut i = 0;
    let grantee_raw: String;
    if chars.first() == Some(&'"') {
        i = 1;
        loop {
            match chars.get(i) {
                None => return None,
                Some('"') if chars.get(i + 1) == Some(&'"') => i += 2,
                Some('"') => {
                    i += 1;
                    break;
                }
                Some(_) => i += 1,
            }
        }
        grantee_raw = chars[..i].iter().collect();
    } else {
        while i < chars.len() && !matches!(chars[i], '"' | '=' | '/') {
            i += 1;
        }
        grantee_raw = chars[..i].iter().collect();
    }
    if chars.get(i) != Some(&'=') {
        return None;
    }
    i += 1;
    let start = i;
    while i < chars.len() && (chars[i].is_ascii_alphabetic() || chars[i] == '*') {
        i += 1;
    }
    let privileges: String = chars[start..i].iter().collect();
    if chars.get(i) != Some(&'/') {
        return None;
    }
    let mut rest: &[char] = &chars[i + 1..];
    if rest.last() == Some(&'\n') {
        rest = &rest[..rest.len() - 1];
    }
    if rest.is_empty() || rest.contains(&'\n') {
        return None;
    }
    let grantor_raw: String = rest.iter().collect();
    Some((unquote(&grantee_raw), privileges, unquote(&grantor_raw)))
}

fn unquote(name: &str) -> String {
    if name.len() >= 2 && name.starts_with('"') && name.ends_with('"') {
        name[1..name.len() - 1].replace("\"\"", "\"")
    } else {
        name.to_string()
    }
}

/// Two values equal as JSON values: a number by its written text, an object's members in any order.
fn same(a: &Node, b: &Node) -> bool {
    match (a, b) {
        (Node::Null, Node::Null) => true,
        (Node::Bool(x), Node::Bool(y)) => x == y,
        (Node::Num(x), Node::Num(y)) | (Node::Str(x), Node::Str(y)) => x == y,
        (Node::Arr(x), Node::Arr(y)) => x.len() == y.len() && x.iter().zip(y).all(|(p, q)| same(p, q)),
        (Node::Obj(x), Node::Obj(y)) => {
            x.len() == y.len() && x.iter().all(|(k, v)| super::get(y, k).is_some_and(|w| same(v, w)))
        }
        _ => false,
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::trunk::step::Optional;

    const ME: &str = "assure";

    fn role(name: &str, flags: &str) -> String {
        let f = |a: &str| if flags.split(',').any(|x| x == a) { "true" } else { "false" };
        format!(
            r#"{{"rolname":"{name}","rolsuper":{},"rolinherit":true,"rolcreaterole":{},"rolcreatedb":{},"rolreplication":{},"rolbypassrls":{},"rolcanlogin":true,"rolconnlimit":-1,"rolvaliduntil":null}}"#,
            f("rolsuper"),
            f("rolcreaterole"),
            f("rolcreatedb"),
            f("rolreplication"),
            f("rolbypassrls")
        )
    }
    fn member(m: &str, r: &str, admin: bool) -> String {
        format!(r#"{{"roleid":"{r}","member":"{m}","grantor":"postgres","admin_option":{admin},"inherit_option":true,"set_option":true}}"#)
    }

    /// A snapshot of every list the test reads, `assure` the collection role: postgres a superuser, pg_monitor and
    /// pg_read_all_stats beside them; `extra` replaces sections by name.
    fn snap(extra: &[(&str, String)]) -> String {
        let mut sections: Vec<(&str, String)> = vec![
            (
                "collection",
                format!(r#"{{"role":"{ME}","privileges":[],"unreadable_views":["pg_hba_file_rules"]}}"#),
            ),
            (
                "roles",
                format!("[{},{},{},{}]", role(ME, ""), role("postgres", "rolsuper"), role("pg_monitor", ""), role("pg_read_all_stats", "")),
            ),
            ("memberships", format!("[{},{}]", member(ME, "pg_monitor", false), member("pg_monitor", "pg_read_all_stats", false))),
            (
                "databases",
                r#"[{"datname":"app","owner":"postgres","datallowconn":true,"datistemplate":false,"datacl":["=Tc/postgres","assure=c/postgres"],"is_current":true}]"#.to_string(),
            ),
            (
                "schemas",
                r#"[{"nspname":"pg_catalog","nspowner":"postgres","nspacl":null},{"nspname":"public","nspowner":"postgres","nspacl":["postgres=UC/postgres","=U/postgres"]}]"#.to_string(),
            ),
            ("functions", "[]".to_string()),
            ("objects", "[]".to_string()),
            ("publications", "[]".to_string()),
            ("policies", "[]".to_string()),
            ("pg_db_role_setting", "[]".to_string()),
            ("default_acl", "[]".to_string()),
        ];
        for (k, v) in extra {
            match sections.iter_mut().find(|(n, _)| n == k) {
                Some(slot) => slot.1 = v.clone(),
                None => sections.push((k, v.clone())),
            }
        }
        let body: Vec<String> = sections.iter().filter(|(_, v)| !v.is_empty()).map(|(k, v)| format!("\"{k}\":{v}")).collect();
        format!("{{{}}}", body.join(","))
    }

    /// The side file whose entries say the collector read whole every list the snapshot holds.
    fn whole(snapshot: &str) -> String {
        let obj = super::super::object(&Optional::Handed(snapshot.as_bytes().to_vec())).unwrap();
        let items: Vec<String> = obj
            .iter()
            .filter_map(|(k, v)| match v {
                Node::Arr(a) => {
                    let status = if a.is_empty() { "observed_empty" } else { "observed" };
                    Some(format!(r#"{{"key":"{k}","status":"{status}","rows":{}}}"#, a.len()))
                }
                _ => None,
            })
            .collect();
        format!(r#"{{"entries":[{}]}}"#, items.join(","))
    }

    fn test(snapshot: &str, side: Option<&str>) -> Read {
        let side = side.map_or_else(|| whole(snapshot), str::to_string);
        let s = super::super::object(&Optional::Handed(snapshot.as_bytes().to_vec()));
        let d = super::super::object(&Optional::Handed(side.as_bytes().to_vec()));
        read(s.as_deref(), d.as_deref(), Some("16"))
    }
    fn word(snapshot: &str) -> (&'static str, &'static str, Option<String>, &'static str, &'static str) {
        let r = test(snapshot, None);
        (r.word, r.elevation, r.witness, r.unread, r.section)
    }
    fn lp() -> (&'static str, &'static str, Option<String>, &'static str, &'static str) {
        ("least_privilege", "none", None, "none", "none")
    }
    fn up(elevation: &'static str, witness: &str, section: &'static str) -> (&'static str, &'static str, Option<String>, &'static str, &'static str) {
        ("elevated", elevation, Some(witness.to_string()), "none", section)
    }
    fn nr(unread: &'static str, section: &'static str) -> (&'static str, &'static str, Option<String>, &'static str, &'static str) {
        ("not_read", "none", None, unread, section)
    }

    /// EXPECTED, written before the maker: a role of no power, members of the accepted roles alone, CONNECT alone on
    /// its database, every list read whole: least-privilege.
    #[test]
    fn a_role_of_no_power_read_whole_is_least_privilege() {
        assert_eq!(word(&snap(&[])), lp());
    }

    /// EXPECTED, written before the maker: each witness of elevation, in the served reader's order of its text.
    #[test]
    fn each_witness_is_elevation() {
        for a in ELEVATED {
            let roles = format!("[{},{},{},{}]", role(ME, a), role("postgres", "rolsuper"), role("pg_monitor", ""), role("pg_read_all_stats", ""));
            assert_eq!(word(&snap(&[("roles", roles)])), up("attribute", a, "roles"), "{a}");
        }
        // a member of a role outside the accepted four, through another
        let roles = format!("[{},{},{},{},{}]", role(ME, ""), role("postgres", "rolsuper"), role("pg_monitor", ""), role("pg_read_all_stats", ""), role("app_admin", ""));
        let ms = format!("[{},{},{}]", member(ME, "pg_monitor", false), member("pg_monitor", "pg_read_all_stats", false), member("pg_read_all_stats", "app_admin", false));
        assert_eq!(word(&snap(&[("roles", roles.clone()), ("memberships", ms)])), up("membership", "app_admin", "memberships"));
        // an admin option on an accepted role
        let ms = format!("[{},{}]", member(ME, "pg_monitor", true), member("pg_monitor", "pg_read_all_stats", false));
        assert_eq!(word(&snap(&[("memberships", ms)])), up("admin_option", "pg_monitor", "memberships"));
        // an owner, a grant to a role it holds, a schema grant, default privileges
        let db = r#"[{"datname":"app","owner":"assure","datallowconn":true,"datistemplate":false,"datacl":null,"is_current":true}]"#;
        assert_eq!(word(&snap(&[("databases", db.to_string())])), up("owner", ME, "databases"));
        let db = r#"[{"datname":"app","owner":"postgres","datallowconn":true,"datistemplate":false,"datacl":["pg_monitor=CTc/postgres"],"is_current":true}]"#;
        assert_eq!(word(&snap(&[("databases", db.to_string())])), up("grant", "pg_monitor=CTc/postgres", "databases"));
        let sc = r#"[{"nspname":"pg_catalog","nspowner":"postgres","nspacl":null},{"nspname":"public","nspowner":"postgres","nspacl":["\"assure\"=U/postgres"]}]"#;
        assert_eq!(word(&snap(&[("schemas", sc.to_string())])), up("grant", "\"assure\"=U/postgres", "schemas"));
        let da = r#"[{"defaclrole":"assure","defaclnamespace":null,"defaclobjtype":"r","defaclacl":["postgres=r/assure"]}]"#;
        assert_eq!(word(&snap(&[("default_acl", da.to_string())])), up("default_privileges", ME, "default_acl"));
        // the served order of the text: an admin option before a grant before an attribute
        let roles = format!("[{},{},{},{}]", role(ME, "rolcreatedb"), role("postgres", "rolsuper"), role("pg_monitor", ""), role("pg_read_all_stats", ""));
        let ms = format!("[{},{}]", member(ME, "pg_monitor", true), member("pg_monitor", "pg_read_all_stats", false));
        assert_eq!(word(&snap(&[("roles", roles.clone()), ("databases", db.to_string()), ("memberships", ms)])), up("admin_option", "pg_monitor", "memberships"));
        assert_eq!(word(&snap(&[("roles", roles), ("databases", db.to_string())])), up("grant", "pg_monitor=CTc/postgres", "databases"));
    }

    /// EXPECTED, written before the maker: what the served reader reads and never counts: a role setting of the
    /// role, a policy naming it, a grant to another role, CONNECT alone.
    #[test]
    fn what_is_read_and_never_a_witness() {
        let set = r#"[{"setdatabase":null,"setrole":"assure","setconfig":["work_mem=1MB"]}]"#;
        assert_eq!(word(&snap(&[("pg_db_role_setting", set.to_string())])), lp());
        let objects = r#"[{"relname":"t","schema":"public","relkind":"r","owner":"postgres","relacl":["app=r/postgres"],"relrowsecurity":true,"relforcerowsecurity":false,"reloptions":null,"base_tables":null}]"#;
        let roles = format!("[{},{},{},{},{}]", role(ME, ""), role("postgres", "rolsuper"), role("pg_monitor", ""), role("pg_read_all_stats", ""), role("app", ""));
        let pol = r#"[{"polname":"p","polrelid":"t","schema":"public","polcmd":"r","polpermissive":true,"polroles":["assure"],"polqual":null,"polwithcheck":null}]"#;
        assert_eq!(word(&snap(&[("roles", roles), ("objects", objects.to_string()), ("policies", pol.to_string())])), lp());
    }

    /// EXPECTED, written before the maker (COMMON rules 1, 8 and 9): a list cut, crossed or with rows that differ
    /// is not read whole, and the test is not read; never least-privilege.
    #[test]
    fn a_list_not_whole_is_not_read() {
        let s = snap(&[]);
        let full = whole(&s);
        for (key, status, rows) in [
            ("roles", "observed", 4),
            ("memberships", "observed", 2),
            ("databases", "observed", 1),
            ("schemas", "observed", 2),
            ("functions", "observed_empty", 0),
            ("objects", "observed_empty", 0),
            ("publications", "observed_empty", 0),
            ("policies", "observed_empty", 0),
            ("pg_db_role_setting", "observed_empty", 0),
            ("default_acl", "observed_empty", 0),
        ] {
            let item = format!(r#"{{"key":"{key}","status":"{status}","rows":{rows}}}"#);
            assert!(full.contains(&item), "{key} planted");
            let cut = full.replace(&format!("{item},"), "").replace(&format!(",{item}"), "");
            assert_eq!(test(&s, Some(&cut)).unread, "not_listed", "{key} cut");
            assert_eq!(test(&s, Some(&cut)).word, "not_read", "{key} cut");
            let twice = full.replace(&item, &format!("{item},{item}"));
            assert_eq!(test(&s, Some(&twice)).unread, "twice", "{key} twice");
            let crossed = if status == "observed" { "observed_empty" } else { "observed" };
            let x = full.replace(&item, &format!(r#"{{"key":"{key}","status":"{crossed}"}}"#));
            assert_eq!(test(&s, Some(&x)).word, "not_read", "{key} crossed");
            let differ = full.replace(&item, &format!(r#"{{"key":"{key}","status":"{status}","rows":{}}}"#, rows + 1));
            assert_eq!((test(&s, Some(&differ)).unread, test(&s, Some(&differ)).section), ("rows_differ", key), "{key} rows");
        }
        // the side file not handed
        let d = super::super::object(&Optional::NotHanded);
        let sn = super::super::object(&Optional::Handed(s.as_bytes().to_vec()));
        assert_eq!(read(sn.as_deref(), d.as_deref(), Some("16")).word, "not_read");
    }

    /// EXPECTED, written before the maker: the snapshot's own gaps, as the served reader's gate reads them.
    #[test]
    fn the_snapshots_gaps_are_not_read() {
        assert_eq!(word(&snap(&[("default_acl", String::new())])), nr("absent", "default_acl"));
        assert_eq!(word(&snap(&[("policies", "{}".to_string())])), nr("not_list", "policies"));
        let c = format!(r#"{{"role":"{ME}","privileges":[],"unreadable_views":["pg_auth_members"]}}"#);
        assert_eq!(word(&snap(&[("collection", c)])), nr("view_unreadable", "memberships"));
        let c = r#"{"role":"","privileges":[],"unreadable_views":[]}"#;
        assert_eq!(word(&snap(&[("collection", c.to_string())])), nr("role_not_name", "collection"));
        let c = r#"{"role":"other","privileges":[],"unreadable_views":[]}"#;
        assert_eq!(word(&snap(&[("collection", c.to_string())])), nr("role_named_absent", "roles"));
        let roles = format!("[{},{},{}]", role("postgres", "rolsuper"), role("pg_monitor", ""), role("pg_read_all_stats", ""));
        let ms = member("pg_monitor", "pg_read_all_stats", false);
        let c = r#"{"role":"assure","privileges":[],"unreadable_views":[]}"#;
        assert_eq!(word(&snap(&[("collection", c.to_string()), ("roles", roles), ("memberships", format!("[{ms}]"))])), nr("role_named_absent", "roles"));
        let ms = format!("[{},{}]", member(ME, "pg_monitor", false), member("ghost", "pg_monitor", false));
        assert_eq!(word(&snap(&[("memberships", ms)])), nr("member_not_role", "memberships"));
        let sc = r#"[{"nspname":"public","nspowner":"postgres","nspacl":null}]"#;
        assert_eq!(word(&snap(&[("schemas", sc.to_string())])), nr("pg_catalog_absent", "schemas"));
        let db = r#"[{"datname":"app","owner":"postgres","datallowconn":true,"datistemplate":false,"datacl":"assure=C/postgres","is_current":true}]"#;
        assert_eq!(word(&snap(&[("databases", db.to_string())])), nr("acl_not_list", "databases"));
        let objects = r#"[{"relname":"t","schema":"public","relkind":"i","owner":"postgres","relacl":null,"relrowsecurity":false,"relforcerowsecurity":false,"reloptions":null,"base_tables":null}]"#;
        assert_eq!(word(&snap(&[("objects", objects.to_string())])), nr("relkind_unclassified", "objects"));
        let row = r#"[{"defaclrole":"postgres","defaclnamespace":null,"defaclobjtype":"r","defaclacl":null}]"#;
        assert_eq!(word(&snap(&[("default_acl", row.to_string())])), nr("column_null", "default_acl"));
        // the first list not read wins, in the served order, over any witness after it
        let db = r#"[{"datname":"app","owner":"assure","datallowconn":true,"datistemplate":false,"datacl":null,"is_current":true}]"#;
        assert_eq!(word(&snap(&[("databases", db.to_string()), ("default_acl", String::new())])), nr("absent", "default_acl"));
    }

    /// EXPECTED, written before the maker: the side file's row of the role read against the snapshot's.
    #[test]
    fn the_side_files_row_is_read_against_the_snapshots() {
        let s = snap(&[]);
        let full = whole(&s);
        let with = |row: &str| full.replacen('{', &format!(r#"{{"collection_role_row":{row},"#), 1);
        assert_eq!(test(&s, Some(&with(r#"{"rolsuper":false,"rolcanlogin":true}"#))).word, "least_privilege");
        let r = test(&s, Some(&with(r#"{"rolsuper":true}"#)));
        assert_eq!((r.word, r.unread), ("not_read", "role_row_disagrees"));
    }

    #[test]
    fn an_access_item_reads_as_the_served_pattern() {
        let t = |x: &str| acl_item(x).map(|(a, b, c)| format!("{a}|{b}|{c}"));
        assert_eq!(t("assure=r/postgres").as_deref(), Some("assure|r|postgres"));
        assert_eq!(t("=Tc/postgres").as_deref(), Some("|Tc|postgres"));
        assert_eq!(t(r#""a""b"=U*/"c d""#).as_deref(), Some("a\"b|U*|c d"));
        assert_eq!(t("assure=r/"), None);
        assert_eq!(t("assure"), None);
        assert_eq!(t("a=r1/b"), None);
        assert_eq!(t("a=r/b\n").as_deref(), Some("a|r|b"));
    }
}
