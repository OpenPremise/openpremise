//! THE DECLARED PRIVILEGE QUERIES and their answers, the reading po.priv_query, po.priv_answer and po.priv_doc share
//! (`read`), as the served reader reads PRIV-1: the operator's `{role, object, privilege}` rows at the declaration's
//! `privilege_queries`, checked in form as its deriver checks them (derive_observed.py ~2671-2675: a list of 1 to 32
//! objects, each with a text `role`, `object` and `privilege`), bound as its M1 configuration binds them
//! (`usable_queries`, ~2740-2761: the role a role of the snapshot, the object one table-like relation by its name, the
//! privilege one of the four table privileges, no name two relations share), and answered as its M1 explorer answers
//! each (models/M1/explorer.py `query_result`: a grant to the role or to all, then through the roles it inherits,
//! then a superuser it can become, then a grant to a role it can become and inherit from; the two gaps; else not
//! held).
//!
//! THE LISTS, each read whole or nothing is answered: the major (mod.rs, `major_read`, `observed`); the snapshot's
//! `objects` by the collector's word and the pair (relation.rs, `objects_word`, `observed` or `observed_empty`) and
//! by the served section gate (relation.rs, `section_word`, `complete` or `empty`); the `roles` by the scope reader's
//! test at the named collector (mod.rs, `roles_whole`), every row an object with a `rolname` that is a text not empty
//! and held by no other row, and a boolean `rolsuper` (and, before 16, a boolean `rolinherit`); the `memberships`
//! by the collector's word and the pair (relation.rs, `list_word`, the view `pg_auth_members`), every row an object
//! whose `member` and `roleid` are texts that name roles of the list, and, from 16, whose `inherit_option` and
//! `set_option` are booleans (a value absent or null is not read as either, where the served reader reads it as
//! true); and at most 128 roles and 256 memberships, the served explorer's caps. The first list that is not read so
//! names the document's `lists` (`major_not_read`, `objects_not_whole`, `roles_not_whole`, `memberships_not_whole`,
//! `explorer_cap`), and `why` says which test failed, in the list's own word; `none` and `none` where every list is
//! read whole. Silence is never whole: where a list is not read, no query is bound and none is answered.
//!
//! THE COLLECTION ROLE is set aside as the served reader sets it aside (derive_observed.py `build_m1`, its ruling 1):
//! where the snapshot names it (mod.rs, `role_read`) and no membership names it as the role, it is no role of the
//! configuration: a query on it is not bound, an object it owns is not bound, and an access item that names it is
//! read as naming no role.
//!
//! AN ACCESS ITEM is read by the folder's grammar (mod.rs, `access_item`), and each of its two names, beyond it, as
//! the served reader's own item pattern reads a name (derive_lifted.py `parse_aclitem`): the grantee is a kind of
//! its own, ALL roles or ONE named role (`Grantee`), never a text compared with a mark: the empty grantee is all roles
//! (the vendor's acl.c `putid` writes all roles as the empty text, and a role's name, PUBLIC too, as its name); a name
//! in double quotes is read with each doubled quote one quote, and is not read where a quote
//! inside it stands alone; a name not in quotes is read where each of its signs is a letter, a digit or `_`. The
//! letters `r`, `a`, `w` and `d` are SELECT, INSERT, UPDATE and DELETE; each may be followed by `*`, its grant
//! option; any other letter grants none of the four. An object whose `relacl` is null has the owner's default list:
//! the owner holds the four (the served deriver's default at every major, the M1 explorer's at 18). An item whose
//! grantor is no role of the configuration, and an item granting to all with its grant option, the served reader
//! drops; here they are read, and where no other item answers held and such an item grants the privilege, the
//! answer is `not_read` (`acl_grantor_not_a_role`, `acl_public_grant_option`), never not held. An item whose grantee
//! is no role, and not all, is reached by no role of a list read whole and answers nothing.
//!
//! A ROLE NAMED PUBLIC, in any letter case, is refused by the role list with its own word (`role_named_public`, the
//! roles not read), as the served explorer refuses it (its role_name reason), until a row shows the kind reads it
//! right. A NAME THE COLLECTOR WITHHELD (mod.rs, `name_withheld`) is no name: a role row so named leaves the roles not
//! read (`role_name_withheld`); a query whose role is so named is not bound (`role_withheld`), nor one on an object
//! whose owner is so named (`object_owner_withheld`); and where no item answers held and an item granting the
//! privilege names such a grantee or grantor, the answer is `not_read` (`acl_name_withheld`), never not held.

use std::collections::BTreeSet;

use super::{Node, Role};
use crate::trunk::step::{PoInput, Stop};

/// The most declared rows the served reader reads (derive_observed.py `PRIVILEGE_QUERY_CAP`).
pub(super) const CAP: usize = 32;

/// The served explorer's caps of roles and of memberships (derive_lifted.py `build_m1`).
const ROLE_CAP: usize = 128;
const EDGE_CAP: usize = 256;

/// The four table privileges by their letters in an access item (derive_lifted.py `TABLE_PRIVS`).
const PRIVILEGES: [(char, &str); 4] = [('r', "SELECT"), ('a', "INSERT"), ('w', "UPDATE"), ('d', "DELETE")];

/// The table-like relation kinds the served configuration builds an object of (derive_lifted.py `RELKIND_TABLE`).
const TABLE_KINDS: [&str; 10] =
    ["r", "p", "v", "m", "f", "table", "view", "partitioned table", "materialized view", "foreign table"];

/// One declared row as read.
pub(super) struct Query {
    pub role: Option<String>,
    pub object: Option<String>,
    pub privilege: Option<String>,
    pub form: &'static str,
    pub bind: &'static str,
}

/// One bound query's answer.
pub(super) struct Answer {
    pub answer: &'static str,
    pub how: &'static str,
    pub witness: Option<String>,
    pub unread: &'static str,
}

/// The whole reading of one bundle.
pub(super) struct Read {
    pub declaration: &'static str,
    pub count: usize,
    pub lists: &'static str,
    pub why: &'static str,
    pub queries: Vec<Query>,
    pub answers: Vec<Answer>,
    pub answer: &'static str,
    pub witness: Option<String>,
    pub unread: &'static str,
}

/// One membership edge of the configuration: (member, role, inherit, set); pairs written twice are one edge, each
/// option the OR of its rows (derive_lifted.py `merge_grantor_rows`).
type Edge = (String, String, bool, bool);

/// The lists read whole: the major, the roles (name, superuser, inherit), the edges and the objects.
struct Lists<'a> {
    major16: bool,
    roles: Vec<(String, bool, bool)>,
    edges: Vec<Edge>,
    objects: &'a [Node],
}

/// THE READING (the module's text).
pub(super) fn read(p: &PoInput) -> Result<Read, Stop> {
    let decl = super::read_json(&p.declaration);
    let (mut declaration, rows): (&'static str, Option<&[Node]>) = match &decl {
        None => ("not_handed", None),
        Some(None) => ("unreadable", None),
        Some(Some(Node::Obj(m))) => match super::get(m, "privilege_queries") {
            None => ("key_absent", None),
            Some(Node::Arr(a)) if a.is_empty() => ("empty", None),
            Some(Node::Arr(a)) if a.len() > CAP => ("over_cap", Some(a.as_slice())),
            Some(Node::Arr(a)) => ("list", Some(a.as_slice())),
            Some(_) => ("not_list", None),
        },
        Some(Some(_)) => ("not_object", None),
    };
    let count = rows.map_or(0, <[Node]>::len);
    let mut queries: Vec<Query> = if declaration == "list" { rows.unwrap_or(&[]).iter().map(form).collect() } else { Vec::new() };
    if queries.iter().any(|q| q.form != "read") {
        declaration = "row_not_read";
        queries.iter_mut().for_each(|q| q.bind = "form_not_read");
    }

    let snapshot = super::object(&p.snapshot);
    let sidecar = super::object(&p.sidecar);
    let lists = lists(p, snapshot.as_deref(), sidecar.as_deref())?;
    let (lists_word, why) = match &lists {
        Ok(_) => ("none", "none"),
        Err((l, w)) => (*l, *w),
    };
    let mut answers = Vec::new();
    if declaration == "list" {
        match &lists {
            Err(_) => {
                declaration = "lists_not_read";
                queries.iter_mut().for_each(|q| q.bind = "not_read");
            }
            Ok(l) => {
                let removed = set_aside(snapshot.as_deref(), sidecar.as_deref(), l);
                for q in queries.iter_mut() {
                    q.bind = bind(q, l, removed.as_deref());
                }
                if queries.iter().all(|q| q.bind == "bound") {
                    declaration = "usable";
                    answers = queries.iter().map(|q| answer(q, l, removed.as_deref())).collect();
                } else {
                    declaration = "row_not_bound";
                }
            }
        }
    }
    let (answer, witness) = match declaration {
        "usable" => {
            // every query not held, in the list's order, as the served reader's fails reason names them
            let missed: Vec<String> = queries
                .iter()
                .zip(&answers)
                .filter(|(_, a)| a.answer == "not_held")
                .map(|(q, _)| {
                    format!(
                        "{} {} on {}",
                        q.role.as_deref().unwrap_or(""),
                        q.privilege.as_deref().unwrap_or(""),
                        q.object.as_deref().unwrap_or("")
                    )
                })
                .collect();
            if !missed.is_empty() {
                ("not_held", Some(missed.join("; ")))
            } else if answers.iter().any(|a| a.answer == "not_read") {
                ("not_read", None)
            } else {
                ("held", None)
            }
        }
        "lists_not_read" => ("not_read", None),
        _ => ("no_usable_declaration", None),
    };
    let unread = answers.iter().find(|a| a.answer == "not_read").map_or("none", |a| a.unread);
    Ok(Read { declaration, count, lists: lists_word, why, queries, answers, answer, witness, unread })
}

/// A declared row's form: `row_not_object`; else the first of its three keys that is no text (`role_not_text`,
/// `object_not_text`, `privilege_not_text`); else `read`. Each text is kept as written.
fn form(row: &Node) -> Query {
    let Node::Obj(m) = row else {
        return Query { role: None, object: None, privilege: None, form: "row_not_object", bind: "form_not_read" };
    };
    let text = |k: &str| super::get(m, k).and_then(Node::as_str).map(str::to_string);
    let (role, object, privilege) = (text("role"), text("object"), text("privilege"));
    let form = if role.is_none() {
        "role_not_text"
    } else if object.is_none() {
        "object_not_text"
    } else if privilege.is_none() {
        "privilege_not_text"
    } else {
        "read"
    };
    Query { role, object, privilege, form, bind: "bound" }
}

/// THE LISTS (the module's text): the lists read whole, or the first list not so read and the word of its test.
#[allow(clippy::type_complexity)]
fn lists<'a>(
    p: &PoInput,
    snapshot: Option<&'a [(String, Node)]>,
    sidecar: Option<&[(String, Node)]>,
) -> Result<Result<Lists<'a>, (&'static str, &'static str)>, Stop> {
    let (word, major) = super::major_read(p)?;
    let major16 = match (word, major.as_deref()) {
        ("observed", Some("14" | "15")) => false,
        ("observed", Some(_)) => true,
        (w, _) => return Ok(Err(("major_not_read", w))),
    };
    let ow = super::relation::objects_word(snapshot, sidecar);
    if !super::whole(ow) {
        return Ok(Err(("objects_not_whole", ow)));
    }
    let sw = super::relation::section_word(snapshot);
    if !matches!(sw, "complete" | "empty") {
        return Ok(Err(("objects_not_whole", sw)));
    }
    let objects = super::relation::objects(snapshot).unwrap_or(&[]);
    let Some(role_rows) = super::section(snapshot, "roles") else { return Ok(Err(("roles_not_whole", "list_unread"))) };
    if let Some(w) = super::roles_whole(snapshot, sidecar, role_rows.len()) {
        return Ok(Err(("roles_not_whole", w)));
    }
    let mut roles: Vec<(String, bool, bool)> = Vec::new();
    for r in role_rows {
        let name = r.get("rolname").and_then(Node::as_str).filter(|n| !n.is_empty());
        let superuser = match r.get("rolsuper") {
            Some(Node::Bool(b)) => Some(*b),
            _ => None,
        };
        let inherit = match r.get("rolinherit") {
            Some(Node::Bool(b)) => Some(*b),
            _ if major16 => Some(true),
            _ => None,
        };
        let (Some(name), Some(superuser), Some(inherit)) = (name, superuser, inherit) else {
            return Ok(Err(("roles_not_whole", "role_row_unreadable")));
        };
        // a role whose name is the word PUBLIC, in any letter case, is refused, as the served explorer refuses it
        if name.eq_ignore_ascii_case("public") {
            return Ok(Err(("roles_not_whole", "role_named_public")));
        }
        if super::name_withheld(name) {
            return Ok(Err(("roles_not_whole", "role_name_withheld")));
        }
        if roles.iter().any(|(n, _, _)| n == name) {
            return Ok(Err(("roles_not_whole", "role_row_unreadable")));
        }
        roles.push((name.to_string(), superuser, inherit));
    }
    let mw = super::relation::list_word(snapshot, sidecar, "memberships", "pg_auth_members");
    if !super::whole(mw) {
        return Ok(Err(("memberships_not_whole", mw)));
    }
    let mut edges: Vec<Edge> = Vec::new();
    for r in super::section(snapshot, "memberships").unwrap_or(&[]) {
        let text = |k: &str| r.get(k).and_then(Node::as_str);
        let (Some(member), Some(role)) = (text("member"), text("roleid")) else {
            return Ok(Err(("memberships_not_whole", "row_unreadable")));
        };
        if member.is_empty() || role.is_empty() {
            return Ok(Err(("memberships_not_whole", "row_unreadable")));
        }
        if !roles.iter().any(|(n, _, _)| n == member) || !roles.iter().any(|(n, _, _)| n == role) {
            return Ok(Err(("memberships_not_whole", "membership_role_unknown")));
        }
        let option = |k: &str| match r.get(k) {
            Some(Node::Bool(b)) => Some(*b),
            _ => None,
        };
        let (inherit, set) = if major16 {
            match (option("inherit_option"), option("set_option")) {
                (Some(i), Some(s)) => (i, s),
                _ => return Ok(Err(("memberships_not_whole", "option_not_read"))),
            }
        } else {
            (false, true)
        };
        match edges.iter_mut().find(|e| e.0 == member && e.1 == role) {
            Some(e) => {
                e.2 |= inherit;
                e.3 |= set;
            }
            None => edges.push((member.to_string(), role.to_string(), inherit, set)),
        }
    }
    let pairs: Vec<(&str, &str)> = edges.iter().map(|e| (e.0.as_str(), e.1.as_str())).collect();
    if super::memberships_missing_observed_privilege(&pairs, snapshot, sidecar) {
        return Ok(Err(("memberships_not_whole", "rows_differ")));
    }
    if roles.len() > ROLE_CAP {
        return Ok(Err(("explorer_cap", "roles_over_cap")));
    }
    if edges.len() > EDGE_CAP {
        return Ok(Err(("explorer_cap", "memberships_over_cap")));
    }
    Ok(Ok(Lists { major16, roles, edges, objects }))
}

/// The collection role where it is set aside: named by the snapshot, a role of the list, and the role of no
/// membership.
fn set_aside(snapshot: Option<&[(String, Node)]>, sidecar: Option<&[(String, Node)]>, l: &Lists) -> Option<String> {
    let c = match super::role_read(snapshot, sidecar) {
        Role::Named(r) | Role::SideFileNotRead(r) => r,
        Role::NotNamed => return None,
    };
    let listed = l.roles.iter().any(|(n, _, _)| n == c);
    let has_members = l.edges.iter().any(|e| e.1 == c);
    (listed && !has_members).then(|| c.to_string())
}

/// Whether a name is a role of the configuration.
fn is_role(l: &Lists, removed: Option<&str>, name: &str) -> bool {
    Some(name) != removed && l.roles.iter().any(|(n, _, _)| n == name)
}

/// The table-like rows of `objects` of this name.
fn named<'a>(l: &Lists<'a>, name: &str) -> Vec<&'a [(String, Node)]> {
    l.objects
        .iter()
        .filter_map(|r| match r {
            Node::Obj(m)
                if super::get(m, "relname").and_then(Node::as_str) == Some(name)
                    && super::get(m, "relkind").and_then(Node::as_str).is_some_and(|k| TABLE_KINDS.contains(&k)) =>
            {
                Some(m.as_slice())
            }
            _ => None,
        })
        .collect()
}

/// A query's binding, the first that fails: `role_withheld`, `role_not_a_role`, `collection_role_set_aside`, `object_not_a_relation`,
/// `object_name_shared`, `object_owner_withheld`, `object_owner_not_a_role`, `privilege_not_a_table_privilege`;
/// else `bound`.
fn bind(q: &Query, l: &Lists, removed: Option<&str>) -> &'static str {
    let (Some(role), Some(object), Some(privilege)) = (&q.role, &q.object, &q.privilege) else { return "form_not_read" };
    if super::name_withheld(role) {
        return "role_withheld";
    }
    if !l.roles.iter().any(|(n, _, _)| n == role) {
        return "role_not_a_role";
    }
    if Some(role.as_str()) == removed {
        return "collection_role_set_aside";
    }
    let rows = named(l, object);
    match rows.as_slice() {
        [] => return "object_not_a_relation",
        [one] => {
            let owner = super::get(one, "owner").and_then(Node::as_str);
            if owner.is_some_and(super::name_withheld) {
                return "object_owner_withheld";
            }
            if !owner.is_some_and(|o| is_role(l, removed, o)) {
                return "object_owner_not_a_role";
            }
        }
        _ => return "object_name_shared",
    }
    if !PRIVILEGES.iter().any(|(_, p)| p == privilege) {
        return "privilege_not_a_table_privilege";
    }
    "bound"
}

/// An access item's grantee: all roles (the empty grantee), or one role by its name. No text stands for all.
#[derive(PartialEq, Eq)]
enum Grantee {
    All,
    Role(String),
}

impl Grantee {
    /// The one role named, none for all roles.
    fn role(&self) -> Option<&str> {
        match self {
            Grantee::All => None,
            Grantee::Role(r) => Some(r),
        }
    }
}

/// One access item as read: its grantee, its grantor, its letters each with its grant option, and the item as
/// written.
struct Item {
    grantee: Grantee,
    grantor: String,
    letters: Vec<(char, bool)>,
    text: String,
}

/// A name of an access item as the served pattern reads it (the module's text); none where it is not read.
fn name(t: &str) -> Option<String> {
    if t.len() >= 2 && t.starts_with('"') && t.ends_with('"') {
        let inner = &t[1..t.len() - 1];
        if inner.replace("\"\"", "").contains('"') {
            return None;
        }
        return Some(inner.replace("\"\"", "\""));
    }
    t.chars().all(|c| c.is_alphanumeric() || c == '_').then(|| t.to_string())
}

/// An access item read by the folder's grammar and the served name pattern; none where it is not read.
fn item(t: &str) -> Option<Item> {
    super::access_item(t)?;
    let (grantee, rest) = t.split_once('=')?;
    let (privileges, grantor) = rest.split_once('/')?;
    let grantee = if grantee.is_empty() { Grantee::All } else { Grantee::Role(name(grantee)?) };
    let grantor = name(grantor)?;
    let p: Vec<char> = privileges.chars().collect();
    let letters = p
        .iter()
        .enumerate()
        .filter(|(_, c)| **c != '*')
        .map(|(i, c)| (*c, p.get(i + 1) == Some(&'*')))
        .collect();
    Some(Item { grantee, grantor, letters, text: t.to_string() })
}

/// The roles reached from `origin` over the edges, in the order found, `origin` first; `set` reads the SET mode, else
/// the INHERIT mode (models/M1/explorer.py `closure`).
fn closure(l: &Lists, origin: &str, set: bool) -> Vec<String> {
    let mut reached = vec![origin.to_string()];
    let mut at = 0;
    while at < reached.len() {
        let current = reached[at].clone();
        at += 1;
        let inherit_role = l.roles.iter().find(|(n, _, _)| *n == current).is_some_and(|r| r.2);
        for (member, role, inherit, can_set) in &l.edges {
            let open = match (set, l.major16) {
                (true, true) => *can_set,
                (true, false) => true,
                (false, true) => *inherit,
                (false, false) => inherit_role,
            };
            if *member == current && open && !reached.contains(role) {
                reached.push(role.clone());
            }
        }
    }
    reached
}

/// THE ANSWER of a bound query (the module's text).
fn answer(q: &Query, l: &Lists, removed: Option<&str>) -> Answer {
    let not_read = |w: &'static str| Answer { answer: "not_read", how: "none", witness: None, unread: w };
    let (Some(origin), Some(object), Some(privilege)) = (&q.role, &q.object, &q.privilege) else {
        return not_read("form_not_read");
    };
    let Some(letter) = PRIVILEGES.iter().find(|(_, p)| p == privilege).map(|(c, _)| *c) else {
        return not_read("form_not_read");
    };
    let rows = named(l, object);
    let Some(row) = rows.first() else { return not_read("form_not_read") };
    let owner = super::get(row, "owner").and_then(Node::as_str).unwrap_or("");
    let items: Vec<Item> = match super::get(row, "relacl") {
        Some(Node::Null) => vec![Item {
            grantee: Grantee::Role(owner.to_string()),
            grantor: owner.to_string(),
            letters: PRIVILEGES.iter().map(|(c, _)| (*c, true)).collect(),
            text: owner.to_string(),
        }],
        Some(Node::Arr(a)) => match a.iter().map(|v| v.as_str().and_then(item)).collect::<Option<Vec<Item>>>() {
            Some(i) => i,
            None => return not_read("acl_item_not_read"),
        },
        _ => return not_read("acl_not_list"),
    };
    let grants = |i: &&Item| i.letters.iter().any(|(c, _)| *c == letter);
    // a grantee that is all roles, or a role of the configuration
    let reached = |i: &Item| i.grantee.role().is_none_or(|r| is_role(l, removed, r));
    let kept = |i: &&Item| {
        is_role(l, removed, &i.grantor)
            && reached(i)
            && !(i.grantee == Grantee::All && i.letters.iter().any(|(c, o)| *c == letter && *o))
    };
    let to = |i: &Item, roles: &[String]| i.grantee.role().is_some_and(|r| roles.iter().any(|n| n == r));
    let valid: Vec<&Item> = items.iter().filter(grants).filter(kept).collect();
    let held = |how: &'static str, w: &str| Answer { answer: "held", how, witness: Some(w.to_string()), unread: "none" };
    if let Some(i) = valid.iter().find(|i| i.grantee == Grantee::All || i.grantee.role() == Some(origin.as_str())) {
        return held("direct", &i.text);
    }
    let inherited = closure(l, origin, false);
    if let Some(i) = valid.iter().find(|i| to(i, &inherited)) {
        return held("inherited", &i.text);
    }
    let origin_super = l.roles.iter().any(|(n, s, _)| n == origin && *s);
    let switches: Vec<String> =
        if origin_super { vec![origin.clone()] } else { closure(l, origin, true) };
    if let Some(s) = switches.iter().find(|s| l.roles.iter().any(|(n, su, _)| n == *s && *su)) {
        return held("superuser", s);
    }
    let capabilities: BTreeSet<String> = switches.iter().flat_map(|s| closure(l, s, false)).collect();
    let capable: Vec<String> = capabilities.iter().cloned().collect();
    if let Some(i) = valid.iter().find(|i| to(i, &capable)) {
        return held("after_set", &i.text);
    }
    // a withheld name may be any role: an answer that would rest on it is not read
    if items.iter().filter(grants).any(|i| super::name_withheld(&i.grantor) || i.grantee.role().is_some_and(super::name_withheld)) {
        return not_read("acl_name_withheld");
    }
    for i in items.iter().filter(grants).filter(|i| !kept(i)) {
        if !is_role(l, removed, &i.grantor) && reached(i) {
            return not_read("acl_grantor_not_a_role");
        }
        if i.grantee == Grantee::All {
            return not_read("acl_public_grant_option");
        }
    }
    if valid.iter().any(|i| i.grantee.role() == Some("pg_database_owner")) {
        return not_read("database_owner_grant");
    }
    let broad = if letter == 'r' { "pg_read_all_data" } else { "pg_write_all_data" };
    if capabilities.contains(broad) {
        return not_read("broad_data_role");
    }
    Answer { answer: "not_held", how: "none", witness: None, unread: "none" }
}
