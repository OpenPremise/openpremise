//! The maker of pd.su_case: one fact for each role of the snapshot's own list, or of the part of it the sentence
//! below that begins Where the snapshot's role list names, (as role) and each name of the pinned roster at the
//! declared major (as target), made only where the role list's word (mod.rs, `role_list`) is `complete`, the declared
//! major is one of the five (mod.rs, `declared_major`) and the roster file names that major; no fact otherwise. Each
//! value is read from the document as sent; no row is added, none is left out but as the sentence below that begins
//! Where the snapshot's role list says, and no default is taken for a member the document does not hold. Where the
//! snapshot's role list holds more roles than the closure's bound (role_reach.rs, `MAX_ROLES`), whatever the
//! membership list's word, or where that word (`edges_read`, below) is `over_bound`, the roles of those facts are
//! only the roles of the snapshot's list that the roster names, and, where the list holds none of them, the list's
//! least name by byte order alone.
//!
//! `target_class`: `server_files` for the three server-file and server-program roles, `all_data` for the two
//! read-all and write-all roles, `database_owner` for pg_database_owner, `other` for every other name of the roster.
//! `major`: the major's word by the one rule (mod.rs, `major_word`; the server's reported major where the
//! declaration holds none).
//! `edges_read`, the membership list's word, the same on every fact: the list is read where it is SHOWN (`memberships`,
//! the view `pg_auth_members`); the first that applies of `unread` (not shown), `row_unreadable` (a row that is no
//! object, or whose `member` or `roleid` is absent or no text), `end_no_role` (an end that names no role of the list),
//! `dbo_end` (an end that is pg_database_owner), `cycle` (a role that reaches itself), `over_bound` (more distinct
//! pairs or roles than the bound); `complete` otherwise: the word of role_reach.rs, the one computation of role
//! reaches role, which this maker calls for the word, the rows and the reach. The rows are read as a set of (member,
//! role) pairs: a row whose pair an earlier row gave is passed over, so one pair on two rows is no word of the list.
//! `reach`: `member` where the target is reached from the role by one or more rows of the list, whatever their
//! options, and is not the role; `not_member` where it is not; `not_known` where `edges_read` is not `complete`.
//! `permitted`: the declaration's `permitted` map for the target: `listed` where the target's key holds a list of
//! texts that names the role; `unlisted` where it holds such a list that does not; `no_key` where the declaration
//! holds no `permitted` or the map no key for the target; `not_of_type` where `permitted` is no object or the
//! target's value is no list of texts.
//! `stock`: whether the role and the target are a pair of the table of stock memberships among predefined roles
//! pinned for the major (`STOCK`), the role a name of the roster, and the list holds that pair as a row.
//! `collection_read`: the snapshot's `collection` block: `absent` where the snapshot holds no such object; `complete`
//! where its `role` is a text of the identifier form that is not `PUBLIC`, does not begin with pg_ and names a role of
//! the list, and its `privileges` a list of distinct texts each a name of the roster, whether or not the list holds a
//! row from that role to each; `not_complete` otherwise.
//! `collected`: where `collection_read` is `complete`, whether the role is the block's role, the target one of the
//! four read-only collection roles that `privileges` names, and the list holds the pair as a row (role_reach.rs: the
//! rows are read only where `edges_read` is `complete`); false otherwise.
//! `owner_state`: the declaration's `database_owner`: `role` where it is a text naming a role of the list,
//! `not_role` a text that names none, `absent` no such key, `not_text` any other value.
//! `owner_reach`: `is_owner` where the role is the declared owner; `reaches` where the owner is reached from the role
//! by the list's rows; `not_reaches` where it is not; `not_known` where `edges_read` is not `complete` or
//! `owner_state` is not `role`.
//! `target_listed`: whether the target is a role of the snapshot's list. Where it is not, the list is not the
//! server's whole list for that predefined role.
//! `stock_pinned`: whether the table of stock memberships (`STOCK`) holds any pair for the major.
//! `role_on_roster`: whether the role is a name of the roster at the major, as the target always is.
//! `owner_current`: the current database's owner as the snapshot shows it (mod.rs, `current_database`, the test
//! pd.sd_database reads), against the declared owner: `same` where one row is marked current, its `owner` is a text
//! and it is the declared `database_owner`; `differs` where it is a text and another; `not_shown` where the section
//! is not shown or not read, no row or more than one is marked current, or the current row's `owner` is no text;
//! `not_known` where the declaration's `database_owner` is no text.

use crate::json::{self, Value};
use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.su_case";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 17] = [
    "role",
    "target",
    "target_class",
    "major",
    "edges_read",
    "reach",
    "permitted",
    "stock",
    "collection_read",
    "collected",
    "owner_state",
    "owner_reach",
    "roles_read",
    "target_listed",
    "stock_pinned",
    "role_on_roster",
    "owner_current",
];

/// The three server-file and server-program roles.
const SERVER_FILES: [&str; 3] = ["pg_read_server_files", "pg_write_server_files", "pg_execute_server_program"];

/// The two read-all and write-all roles.
const ALL_DATA: [&str; 2] = ["pg_read_all_data", "pg_write_all_data"];

/// The four read-only collection roles.
const COLLECTION_ROLES: [&str; 4] = ["pg_read_all_settings", "pg_read_all_stats", "pg_stat_scan_tables", "pg_monitor"];

/// The stock memberships among predefined roles that a new cluster holds, pinned for a major: (major, member, role).
const STOCK: [(&str, &str, &str); 15] = [
    ("14", "pg_monitor", "pg_read_all_settings"),
    ("14", "pg_monitor", "pg_read_all_stats"),
    ("14", "pg_monitor", "pg_stat_scan_tables"),
    ("15", "pg_monitor", "pg_read_all_settings"),
    ("15", "pg_monitor", "pg_read_all_stats"),
    ("15", "pg_monitor", "pg_stat_scan_tables"),
    ("16", "pg_monitor", "pg_read_all_settings"),
    ("16", "pg_monitor", "pg_read_all_stats"),
    ("16", "pg_monitor", "pg_stat_scan_tables"),
    ("17", "pg_monitor", "pg_read_all_settings"),
    ("17", "pg_monitor", "pg_read_all_stats"),
    ("17", "pg_monitor", "pg_stat_scan_tables"),
    ("18", "pg_monitor", "pg_read_all_settings"),
    ("18", "pg_monitor", "pg_read_all_stats"),
    ("18", "pg_monitor", "pg_stat_scan_tables"),
];

/// The role a name can be the owner of every database by: it has no explicit membership.
const DBO: &str = "pg_database_owner";

/// The identifier form of a collection account's name: a letter or `_`, then up to 63 of letters, digits, `_`, `.`
/// and `-`.
fn ident(s: &str) -> bool {
    let mut cs = s.chars();
    match cs.next() {
        Some(c) if c.is_ascii_alphabetic() || c == '_' => {}
        _ => return false,
    }
    let rest: Vec<char> = cs.collect();
    rest.len() <= 63 && rest.iter().all(|c| c.is_ascii_alphanumeric() || matches!(c, '_' | '.' | '-'))
}

/// The collection block's word and, where `complete`, its account and the roles it names.
fn collection<'a>(
    snap: &'a [(String, Value)],
    names: &[&str],
    roster: &[&str],
) -> (&'static str, Option<(&'a str, Vec<&'a str>)>) {
    let block = match json::get(snap, "collection") {
        Some(Value::Obj(m)) => m,
        _ => return ("absent", None),
    };
    let role = match json::get(block, "role").and_then(Value::as_str) {
        Some(r) if ident(r) && r != "PUBLIC" && !r.starts_with("pg_") && names.contains(&r) => r,
        _ => return ("not_complete", None),
    };
    let privs = match json::get(block, "privileges").and_then(super::texts) {
        Some(p) => p,
        None => return ("not_complete", None),
    };
    let formed = privs.iter().enumerate().all(|(i, p)| !privs[..i].contains(p) && roster.contains(p));
    if formed { ("complete", Some((role, privs))) } else { ("not_complete", None) }
}

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &OPERANDS)?;
    let p = super::input(given.input)?;
    let decl = super::declaration(p)?;
    let snap = match super::snapshot(p) {
        Some(s) => s,
        None => return Ok(Vec::new()),
    };
    let (roles_read, names) = super::role_list(Some(&snap));
    let major = match super::declared_major(&decl, super::server_major(p)) {
        Some(m) => m,
        None => return Ok(Vec::new()),
    };
    if roles_read != "complete" {
        return Ok(Vec::new());
    }
    let roster_doc = match json::parse_unique(&p.roster) {
        Ok(Value::Obj(m)) => m,
        _ => return Ok(Vec::new()),
    };
    let roster: Vec<&str> = match json::get(&roster_doc, "majors")
        .and_then(|m| m.get(major))
        .and_then(super::texts)
    {
        Some(r) => r,
        None => return Ok(Vec::new()),
    };
    let reach_of = super::role_reach::read(&snap, &names);
    let (edges_read, pairs) = (reach_of.word, &reach_of.rows);
    let (collection_read, coll) = collection(&snap, &names, &roster);
    let owner: (&str, Option<&str>) = match json::get(&decl, "database_owner") {
        None => ("absent", None),
        Some(Value::Str(s)) if names.contains(&s.as_str()) => ("role", Some(s.as_str())),
        Some(Value::Str(_)) => ("not_role", None),
        Some(_) => ("not_text", None),
    };
    let owner_current = match (json::get(&decl, "database_owner"), super::current_database(Some(&snap))) {
        (Some(Value::Str(d)), ("one", Some(row))) => match super::named(json::get(row, "owner")) {
            Some(Value::Str(o)) if o == d => "same",
            Some(Value::Str(_)) => "differs",
            _ => "not_shown",
        },
        (Some(Value::Str(_)), _) => "not_shown",
        _ => "not_known",
    };
    let stock_pinned = STOCK.iter().any(|(mj, _, _)| *mj == major);
    let permitted = json::get(&decl, "permitted");
    let least: Vec<&str> = names.iter().copied().min().into_iter().collect();
    let on_roster: Vec<&str> = names.iter().copied().filter(|n| roster.contains(n)).collect();
    let thin = names.len() > super::role_reach::MAX_ROLES || edges_read == "over_bound";
    let roles: &[&str] = if !thin {
        &names
    } else if on_roster.is_empty() {
        &least
    } else {
        &on_roster
    };
    let mut out = Vec::new();
    for role in roles.iter() {
        for target in roster.iter() {
            let class = if SERVER_FILES.contains(target) {
                "server_files"
            } else if ALL_DATA.contains(target) {
                "all_data"
            } else if *target == DBO {
                "database_owner"
            } else {
                "other"
            };
            let reach = if edges_read != "complete" {
                "not_known"
            } else if reach_of.steps(role, target).is_some_and(|n| n >= 1) {
                "member"
            } else {
                "not_member"
            };
            let perm = match permitted {
                None => "no_key",
                Some(Value::Obj(m)) => match json::get(m, target) {
                    None => "no_key",
                    Some(v) => match super::texts(v) {
                        Some(list) if list.contains(role) => "listed",
                        Some(_) => "unlisted",
                        None => "not_of_type",
                    },
                },
                Some(_) => "not_of_type",
            };
            let stock = roster.contains(role)
                && STOCK.iter().any(|(mj, m, r)| *mj == major && m == role && r == target)
                && pairs.contains(&(*role, *target));
            let collected = match &coll {
                Some((acct, privs)) => {
                    acct == role
                        && privs.contains(target)
                        && COLLECTION_ROLES.contains(target)
                        && pairs.contains(&(*role, *target))
                }
                None => false,
            };
            let owner_reach = match owner {
                _ if edges_read != "complete" => "not_known",
                (_, Some(o)) if o == *role => "is_owner",
                (_, Some(o)) if reach_of.steps(role, o).is_some_and(|n| n >= 1) => "reaches",
                (_, Some(_)) => "not_reaches",
                _ => "not_known",
            };
            out.push(super::made(
                KIND,
                vec![
                    super::word(role),
                    super::word(target),
                    super::word(class),
                    super::word(major),
                    super::word(edges_read),
                    super::word(reach),
                    super::word(perm),
                    Value::Bool(stock),
                    super::word(collection_read),
                    Value::Bool(collected),
                    super::word(owner.0),
                    super::word(owner_reach),
                    super::word(roles_read),
                    Value::Bool(names.contains(target)),
                    Value::Bool(stock_pinned),
                    Value::Bool(roster.contains(role)),
                    super::word(owner_current),
                ],
            ));
        }
    }
    Ok(out)
}
