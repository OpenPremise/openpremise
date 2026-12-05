//! The maker of pd.lr_doc, the logical replication group's one fact a document: what the snapshot, the access file
//! and the declaration hold of the sources the group's requirements read, each written as the source holds it. No
//! operand judges; every deciding word is a rule's.
//!
//! THE SOURCES (`sources`), the first that is not shown, in this order, or `all_shown`: the snapshot's `roles`,
//! `publications`, `publication_rels`, `publication_namespaces`, `subscriptions`, `objects` and `memberships`, each
//! shown where the snapshot holds the key, whatever its value. `publication_namespaces` is also shown where the
//! declared major is 14 (the catalog stands from 15) and where the snapshot's `publications` is a list with no row.
//! `subscriptions` is also shown where the snapshot holds no such key and its `subscriptions_observed` is a list with
//! no row (the collector read the catalog and found none; a list with a row withholds the connection text, and the
//! source is then not shown).
//!
//! THE TWO LISTS the group's answers read row by row, `publications` and `subscriptions`, each by one word and a count:
//! `complete` where the key's value is a list every row of which is an object, and the count its rows; `unread` where
//! the key is not in the snapshot (for `subscriptions`: `complete` with no row where `subscriptions_observed` is a
//! list with no row, as above, and `withheld` where it is a list with a row); `not_of_type` where the value is no
//! list; `row_not_object` where a row is no object. The count is written only with `complete`, null otherwise: a list
//! that is not read whole is never written as a shorter list.
//!
//! `roles_read` is the role list's whole word by the one test pd.role's maker reads (mod.rs, `role_rows`); `lr_major`
//! the major by the one rule pd.server_release's `major` reads (mod.rs, `major_word`: the declaration's `major`, or
//! the server's reported major where the declaration holds none).
//! `access_handed` is whether the entry handed the access file (`raw/pg_hba.conf`); its text is not read here.
//! `lr_decl` is `as_typed` where each of the declaration's keys the group reads is absent or of its type
//! (`exclusive_reader` and `database_owner` a text or null; `intended_tables` and `trusted_owners` a list of texts or
//! null), and `not_of_type` otherwise.
//!
//! THE PUBLISHED TABLES AND THE ROLES. `rels_read` is the word of `publication_rels` (`complete` where every row is
//! an object whose `relname` is a text that is not empty; `unread`, `not_of_type`, `row_not_read`) and `rel_tables`
//! the count of its distinct names; `objects_read` the word of the snapshot's tables (the `objects` rows whose
//! `relkind` is `r`, `p`, `table` or not sent; `name_twice` where two carry one name); `ns_rows` the count of
//! `publication_namespaces` rows where it is a list; `all_tables` whether every publication's `puballtables` is false
//! (`all_false`), one is true (`some_true`), or one is absent or no truth value (`not_shown`); `intended_declared` the
//! state of the declared `intended_tables` (mod.rs, `declared_list`); `outside_intended` the count of published
//! names not in that list; `tables_absent` the count of published names that are no table of the snapshot;
//! `tables_named` the count of the names published or declared intended, each once; `roles_named` the count of the
//! declared reader, the owners of those tables, the declared database owner where none of those stands, and every
//! login with the replication or superuser attribute, each once, written with `owners_read = read` only where every
//! owner is a text or not sent and every role's three attributes are truth values or not sent. `reader` is the
//! declared `exclusive_reader`: `absent` (not sent or null), `listed` (a role of the list read whole), `unlisted`,
//! `not_read` (the list not read whole) or `not_of_type`; `reader_super` and `reader_bypass` the listed role's
//! `rolsuper` and `rolbypassrls` (mod.rs, `truth`); `allow_super` and `allow_bypass` the declared
//! `allow_publisher_superuser` and `allow_publisher_bypassrls`: `allowed` for true, `not_allowed` for false or not
//! sent, `not_of_type` otherwise. Each count is written only where the lists it is taken over are read whole.
//!
//! THE ACCESS FILE. `hba_read` is `not_handed`, `read` where the file is of the plain form `access_records` reads
//! whole, `not_read` otherwise; `others_connect` the count of the roles other than the publication's parties (the
//! declared reader, a published table's owner, a subscription's owner: `parties`; a publication's owner is no party
//! and is counted) that hold the login attribute with the replication or superuser attribute and that an unshadowed
//! record admits (`others_connect`), written whole or not at all: never a count that leaves a role out.
//!
//! A declaration that is not one JSON object with no key twice is the plain stop (mod.rs, `declaration`); where the
//! snapshot is not one JSON object with no key twice (mod.rs, `snapshot`), no fact is made.

use crate::json::{self, Value};
use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.lr_doc";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 28] = [
    "doc",
    "lr_major",
    "roles_read",
    "sources",
    "access_handed",
    "pubs_read",
    "pub_rows",
    "subs_read",
    "sub_rows",
    "lr_decl",
    "rels_read",
    "objects_read",
    "ns_rows",
    "all_tables",
    "intended_declared",
    "rel_tables",
    "outside_intended",
    "tables_absent",
    "tables_named",
    "roles_named",
    "reader",
    "reader_super",
    "reader_bypass",
    "allow_super",
    "allow_bypass",
    "owners_read",
    "hba_read",
    "others_connect",
];

/// The one word of `doc`.
const DOC_WORD: &str = "replication";

/// The snapshot's members the group reads, in the order `sources` names the first not shown, each with its word.
const SOURCES: [(&str, &str); 7] = [
    ("roles", "roles_not_shown"),
    ("publications", "publications_not_shown"),
    ("publication_rels", "publication_rels_not_shown"),
    ("publication_namespaces", "publication_namespaces_not_shown"),
    ("subscriptions", "subscriptions_not_shown"),
    ("objects", "objects_not_shown"),
    ("memberships", "memberships_not_shown"),
];

/// The member the collector writes where it read the subscription catalog under its own key.
const OBSERVED: &str = "subscriptions_observed";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &OPERANDS)?;
    let p = super::input(given.input)?;
    let decl = super::declaration(p)?;
    let snap = match super::snapshot(p) {
        Some(s) => s,
        None => return Ok(Vec::new()),
    };
    let major = super::major_word(Some(&decl), super::server_major(p));
    let (roles_read, _) = super::role_rows(Some(&snap));
    let observed_empty = matches!(json::get(&snap, OBSERVED), Some(Value::Arr(a)) if a.is_empty());
    let pubs_empty = matches!(json::get(&snap, "publications"), Some(Value::Arr(a)) if a.is_empty());
    let shown = |member: &str| {
        json::get(&snap, member).is_some()
            || (member == "publication_namespaces" && (major == "14" || pubs_empty))
            || (member == "subscriptions" && observed_empty)
    };
    let sources = SOURCES.iter().find(|(m, _)| !shown(m)).map_or("all_shown", |(_, w)| *w);
    let (pubs_read, pub_rows) = list_word(json::get(&snap, "publications"));
    let (subs_read, sub_rows) = match (json::get(&snap, "subscriptions"), json::get(&snap, OBSERVED)) {
        (Some(v), _) => list_word(Some(v)),
        (None, Some(Value::Arr(a))) if a.is_empty() => ("complete", Some(0)),
        (None, Some(Value::Arr(_))) => ("withheld", None),
        (None, _) => ("unread", None),
    };
    let count = |n: Option<usize>| n.map_or(Value::Null, |n| Value::Int(n.to_string()));
    let rels = rel_names(json::get(&snap, "publication_rels"));
    let objs = object_owners(json::get(&snap, "objects"));
    let ns_rows = match json::get(&snap, "publication_namespaces") {
        Some(Value::Arr(a)) => Some(a.len()),
        _ => None,
    };
    let all_tables = match json::get(&snap, "publications") {
        Some(Value::Arr(rows)) => {
            let flags: Vec<Value> = rows.iter().map(|r| super::truth(r, "puballtables")).collect();
            if flags.iter().any(|f| matches!(f, Value::Null)) {
                "not_shown"
            } else if flags.iter().any(|f| matches!(f, Value::Bool(true))) {
                "some_true"
            } else {
                "all_false"
            }
        }
        _ => "not_shown",
    };
    let (intended_declared, intended) = super::declared_list(&decl, "intended_tables");
    let intended: Vec<&str> = if intended_declared == "declared" { intended } else { Vec::new() };
    let rel_list: Option<Vec<&str>> = (rels.0 == "complete").then(|| distinct(rels.1.iter().copied()));
    let rel_tables = rel_list.as_ref().map(Vec::len);
    let outside = rel_list
        .as_ref()
        .filter(|_| intended_declared == "declared")
        .map(|l| l.iter().filter(|t| !intended.contains(t)).count());
    let absent_tables = rel_list
        .as_ref()
        .filter(|_| objs.0 == "complete")
        .map(|l| l.iter().filter(|t| !objs.1.iter().any(|(n, _)| n == *t)).count());
    // the tables the group names: the published ones, then the declared intended ones, each once, none empty
    let named: Option<Vec<&str>> = rel_list
        .as_ref()
        .filter(|_| matches!(intended_declared, "declared" | "absent"))
        .map(|l| distinct(l.iter().copied().chain(intended.iter().copied()).filter(|t| !t.is_empty())));
    let tables_named = named.as_ref().map(Vec::len);
    let roles_rows = super::role_rows(Some(&snap)).1;
    let reader_value = json::get(&decl, "exclusive_reader");
    let (reader, reader_row) = match reader_value {
        None | Some(Value::Null) => ("absent", None),
        Some(Value::Str(r)) => match roles_rows.iter().find(|(_, n)| *n == r.as_str()) {
            Some((row, _)) if roles_read == "complete" => ("listed", Some(*row)),
            _ if roles_read == "complete" => ("unlisted", None),
            _ => ("not_read", None),
        },
        Some(_) => ("not_of_type", None),
    };
    let reader_super = reader_row.map_or(Value::Null, |r| super::truth(r, "rolsuper"));
    let reader_bypass = reader_row.map_or(Value::Null, |r| super::truth(r, "rolbypassrls"));
    let records = super::handed(&p.pg_hba_conf).map(|b| {
        if super::earlier_hba_markers_ok(b, super::handed(&p.sidecar)) { access_records(b) } else { None }
    });
    let hba_word = match &records {
        None => "not_handed",
        Some(None) => "not_read",
        Some(Some(_)) => "read",
    };
    let others = match (&records, reader_value.and_then(Value::as_str), &rel_list) {
        (Some(Some(recs)), Some(r), Some(published)) if roles_read == "complete" && objs.0 == "complete" => {
            parties(r, published, &objs.1, json::get(&snap, "subscriptions"))
                .and_then(|parts| others_connect(recs, &parts, &roles_rows, json::get(&snap, "databases")))
        }
        _ => None,
    };
    let (owners_read, roles_named) = roles_named(
        &named,
        &objs,
        reader_value.and_then(Value::as_str),
        json::get(&decl, "database_owner"),
        roles_read,
        &roles_rows,
    );
    Ok(vec![super::made(
        KIND,
        vec![
            super::word(DOC_WORD),
            super::word(major),
            super::word(roles_read),
            super::word(sources),
            Value::Bool(super::handed(&p.pg_hba_conf).is_some()),
            super::word(pubs_read),
            count(pub_rows),
            super::word(subs_read),
            count(sub_rows),
            super::word(decl_word(&decl)),
            super::word(rels.0),
            super::word(objs.0),
            count(ns_rows),
            super::word(all_tables),
            super::word(intended_declared),
            count(rel_tables),
            count(outside),
            count(absent_tables),
            count(tables_named),
            count(roles_named),
            super::word(reader),
            reader_super,
            reader_bypass,
            super::word(allow_word(&decl, "allow_publisher_superuser")),
            super::word(allow_word(&decl, "allow_publisher_bypassrls")),
            super::word(owners_read),
            super::word(hba_word),
            count(others),
        ],
    )])
}

/// A snapshot list's word and, with `complete`, its count of rows.
fn list_word(v: Option<&Value>) -> (&'static str, Option<usize>) {
    match v {
        None => ("unread", None),
        Some(Value::Arr(rows)) if rows.iter().all(|r| matches!(r, Value::Obj(_))) => ("complete", Some(rows.len())),
        Some(Value::Arr(_)) => ("row_not_object", None),
        Some(_) => ("not_of_type", None),
    }
}

/// The declaration's word over the keys the group reads (the module's head).
fn decl_word(decl: &[(String, Value)]) -> &'static str {
    let text_or_null = |k: &str| matches!(json::get(decl, k), None | Some(Value::Null) | Some(Value::Str(_)));
    let texts_or_null = |k: &str| match json::get(decl, k) {
        None | Some(Value::Null) => true,
        Some(v) => super::texts(v).is_some(),
    };
    if text_or_null("exclusive_reader")
        && text_or_null("database_owner")
        && texts_or_null("intended_tables")
        && texts_or_null("trusted_owners")
    {
        "as_typed"
    } else {
        "not_of_type"
    }
}

/// The names in their order, each once.
fn distinct<'a>(names: impl Iterator<Item = &'a str>) -> Vec<&'a str> {
    let mut out: Vec<&str> = Vec::new();
    for n in names {
        if !out.contains(&n) {
            out.push(n);
        }
    }
    out
}

/// The publication rows' list: its word and, with `complete`, each row's table name in the list's order. `complete`
/// where the value is a list every row of which is an object whose `relname` is a text that is not empty; `unread`
/// where the key is not in the snapshot; `not_of_type` where the value is no list; `row_not_read` otherwise.
fn rel_names(v: Option<&Value>) -> (&'static str, Vec<&str>) {
    let rows = match v {
        None => return ("unread", Vec::new()),
        Some(Value::Arr(rows)) => rows,
        Some(_) => return ("not_of_type", Vec::new()),
    };
    let names: Option<Vec<&str>> =
        rows.iter().map(|r| r.get("relname").and_then(Value::as_str).filter(|n| !n.is_empty())).collect();
    match names {
        Some(n) => ("complete", n),
        None => ("row_not_read", Vec::new()),
    }
}

/// The snapshot's tables (its `objects` rows whose `relkind` is `r`, `p` or `table`, or not sent), each name with
/// its owner as sent: `complete` where the value is a list every row of which is an object whose `relname` is a text
/// and no two such tables carry one name; `unread`, `not_of_type`, `row_not_read`, `name_twice` otherwise.
fn object_owners(v: Option<&Value>) -> (&'static str, Vec<(&str, Option<&Value>)>) {
    let rows = match v {
        None => return ("unread", Vec::new()),
        Some(Value::Arr(rows)) => rows,
        Some(_) => return ("not_of_type", Vec::new()),
    };
    let mut out: Vec<(&str, Option<&Value>)> = Vec::new();
    for r in rows {
        let name = match (r, r.get("relname").and_then(Value::as_str)) {
            (Value::Obj(_), Some(n)) => n,
            _ => return ("row_not_read", Vec::new()),
        };
        let table = match r.get("relkind") {
            None => true,
            Some(k) => matches!(k.as_str(), Some("r" | "p" | "table")),
        };
        if table {
            if out.iter().any(|(n, _)| *n == name) {
                return ("name_twice", Vec::new());
            }
            out.push((name, r.get("owner")));
        }
    }
    ("complete", out)
}

/// The count of the roles the group names (the declared reader, the owners of the tables it names, the database's
/// declared owner where it names none of those, and every login with the replication or the superuser attribute),
/// with the word of the owners' and the attributes' read: `read` where each owner is a text or not sent and each
/// role's three attributes are truth values or not sent; the count is written only then.
fn roles_named(
    named: &Option<Vec<&str>>,
    objs: &(&'static str, Vec<(&str, Option<&Value>)>),
    reader: Option<&str>,
    db_owner: Option<&Value>,
    roles_read: &str,
    roles: &[(&Value, &str)],
) -> (&'static str, Option<usize>) {
    let named = match named {
        Some(n) if objs.0 == "complete" && roles_read == "complete" => n,
        _ => return ("not_read", None),
    };
    let mut base: Vec<&str> = Vec::new();
    base.extend(reader);
    for t in named {
        match objs.1.iter().find(|(n, _)| n == t).map(|(_, o)| *o) {
            None | Some(None) | Some(Some(Value::Null)) => {}
            // an owner sent as the withheld-value text is no name: the count is not read
            Some(Some(Value::Str(o))) if super::withheld(o) => return ("not_read", None),
            Some(Some(Value::Str(o))) => base.push(o.as_str()),
            Some(Some(_)) => return ("not_read", None),
        }
    }
    let mut base = distinct(base.into_iter());
    if base.is_empty() {
        match db_owner {
            Some(Value::Str(o)) if !o.is_empty() => base.push(o.as_str()),
            None | Some(Value::Null) => base.push("none"),
            Some(Value::Str(_)) => base.push("none"),
            Some(_) => return ("not_read", None),
        }
    }
    let attr = |row: &Value, k: &str| match row.get(k) {
        None => Some(false),
        Some(Value::Bool(b)) => Some(*b),
        Some(_) => None,
    };
    let mut privileged = 0;
    for (row, name) in roles {
        let (login, repl, sup) = match (attr(row, "rolcanlogin"), attr(row, "rolreplication"), attr(row, "rolsuper")) {
            (Some(l), Some(r), Some(s)) => (l, r, s),
            _ => return ("not_read", None),
        };
        if login && (repl || sup) && !base.contains(name) {
            privileged += 1;
        }
    }
    ("read", Some(base.len() + privileged))
}

/// A declared allowance: `allowed` where the key is true, `not_allowed` where it is false or not sent, `not_of_type`
/// for any other value.
fn allow_word(decl: &[(String, Value)], key: &str) -> &'static str {
    match json::get(decl, key) {
        None | Some(Value::Bool(false)) => "not_allowed",
        Some(Value::Bool(true)) => "allowed",
        Some(_) => "not_of_type",
    }
}

/// One record of the access file as the group reads it: its kind's connections, its database list, its user list,
/// its address and its method.
struct Record<'a> {
    kinds: u8,
    databases: Vec<&'a str>,
    users: Vec<&'a str>,
    address: Address,
    method: &'a str,
}

/// The connections a record's kind matches, one bit each: a plain TCP/IP connection, one over SSL, one under GSSAPI
/// encryption. `host` matches all three; `hostssl` the second; `hostnossl` the first and third; `hostgssenc` the
/// third; `hostnogssenc` the first and second.
const PLAIN: u8 = 1;
const SSL: u8 = 2;
const GSS: u8 = 4;

fn kind_bits(kind: &str) -> Option<u8> {
    match kind {
        "host" => Some(PLAIN | SSL | GSS),
        "hostssl" => Some(SSL),
        "hostnossl" => Some(PLAIN | GSS),
        "hostgssenc" => Some(GSS),
        "hostnogssenc" => Some(PLAIN | SSL),
        _ => None,
    }
}

/// A record's address as the group reads it: `all` (every address of both families), a range of one family (IPv4
/// and IPv6 apart, the bounds as integers), or not read as a range (a host name, `samehost`, `samenet`, or any
/// other form).
#[derive(Clone, Copy)]
enum Address {
    All,
    Range { v6: bool, lo: u128, hi: u128 },
    NotRead,
}

/// An address word as a range: `all`, or an IPv4 or IPv6 address, `/`, and a prefix length of decimal digits no
/// greater than the family's width; the range is the address with its bits past the prefix cleared, to the address
/// with them set. Anything else is not read.
fn address(word: &str) -> Address {
    if word == "all" {
        return Address::All;
    }
    let Some((ip, bits)) = word.split_once('/') else { return Address::NotRead };
    if bits.is_empty() || bits.len() > 3 || !bits.chars().all(|c| c.is_ascii_digit()) {
        return Address::NotRead;
    }
    let Ok(bits) = bits.parse::<u32>() else { return Address::NotRead };
    let (v6, value, width) = if let Ok(a) = ip.parse::<std::net::Ipv4Addr>() {
        (false, u128::from(u32::from(a)), 32)
    } else if let Ok(a) = ip.parse::<std::net::Ipv6Addr>() {
        (true, u128::from(a), 128)
    } else {
        return Address::NotRead;
    };
    if bits > width {
        return Address::NotRead;
    }
    let host_bits = width - bits;
    let low_mask: u128 = if host_bits == 128 { u128::MAX } else { (1u128 << host_bits) - 1 };
    Address::Range { v6, lo: value & !low_mask, hi: value | low_mask }
}

/// Whether the range `outer` holds every address of `inner`. `all` holds every address; only `all` holds `all`; a
/// range holds no address of the other family and no address not read as a range.
fn contains(outer: Address, inner: Address) -> bool {
    match (outer, inner) {
        (Address::All, _) => true,
        (Address::Range { v6: a, lo: al, hi: ah }, Address::Range { v6: b, lo: bl, hi: bh }) => {
            a == b && al <= bl && bh <= ah
        }
        _ => false,
    }
}

/// Whether two ranges, both read, share an address.
fn meets(a: Address, b: Address) -> bool {
    match (a, b) {
        (Address::All, _) | (_, Address::All) => true,
        (Address::Range { v6: a, lo: al, hi: ah }, Address::Range { v6: b, lo: bl, hi: bh }) => {
            a == b && al <= bh && bl <= ah
        }
        _ => false,
    }
}

/// The access file's records other than `local` ones, in the file's order, where the file is of the plain form the
/// group reads whole: UTF-8, its lines ended by line feeds; no double quote before a line's first `#`; no line that
/// ends with a backslash; no include directive; every line,
/// cut at `#` and split at white space, either empty or a record of one of the six kinds with its database list,
/// its user list, for a kind other than `local` an address that holds `/` or is followed by a word that is no mask
/// (no word of digits and full stops, nor one of hex digits holding a colon), and a method; no database item that
/// begins with `@` or `/` or is `sameuser`, `samerole` or `samegroup`, and no user item that begins with `@`, `+` or
/// `/` (a `/` item is a regular expression at major 16 and up, a form this group does not read). None where the file
/// is of any other form: nothing of it is then read.
#[cfg(test)]
pub(super) fn probe_access(bytes: &[u8], sidecar: Option<&[u8]>) -> Option<usize> {
    if super::earlier_hba_markers_ok(bytes, sidecar) { access_records(bytes).map(|v| v.len()) } else { None }
}

fn access_records(bytes: &[u8]) -> Option<Vec<Record<'_>>> {
    let text = std::str::from_utf8(bytes).ok()?;
    // a line break of another form than the line feed (with or without a carriage return before it) is a break some
    // readers of the file take and others do not: such a file is not read
    if text.replace("\r\n", "\n").chars().any(|c| {
        matches!(c, '\r' | '\u{0b}' | '\u{0c}' | '\u{1c}'..='\u{1f}' | '\u{85}' | '\u{2028}' | '\u{2029}')
    }) {
        return None;
    }
    let mut out = Vec::new();
    for line in text.lines() {
        if line.trim_end().ends_with('\\') {
            return None;
        }
        // the record is the text before the first `#`; a double quote before it opens a quoted text, not read here
        let line = line.split('#').next().unwrap_or("");
        if line.contains('"') {
            return None;
        }
        let tokens: Vec<&str> = line.split_whitespace().collect();
        let Some(kind) = tokens.first() else { continue };
        let local = *kind == "local";
        let kinds = kind_bits(kind);
        if !local && kinds.is_none() {
            return None;
        }
        let need = if local { 4 } else { 5 };
        if tokens.len() < need {
            return None;
        }
        let databases: Vec<&str> = tokens[1].split(',').collect();
        let users: Vec<&str> = tokens[2].split(',').collect();
        if databases
            .iter()
            .any(|d| d.starts_with('@') || d.starts_with('/') || matches!(*d, "sameuser" | "samerole" | "samegroup"))
            || users.iter().any(|u| u.starts_with('@') || u.starts_with('+') || u.starts_with('/'))
        {
            return None;
        }
        if local {
            continue;
        }
        let (addr, next) = (tokens[3], tokens[4]);
        if !addr.contains('/') && looks_like_mask(next) {
            return None;
        }
        out.push(Record { kinds: kinds.unwrap_or(0), databases, users, address: address(addr), method: next });
    }
    Some(out)
}

/// Whether a word could be read as a mask after an address: digits and full stops, or hex digits holding a colon.
fn looks_like_mask(w: &str) -> bool {
    (!w.is_empty() && w.chars().all(|c| c.is_ascii_digit() || c == '.'))
        || (w.contains(':') && w.chars().all(|c| c.is_ascii_hexdigit() || c == ':'))
}

/// Whether a record names the database (or every database but `replication`) and the user (or every user).
fn names(r: &Record, database: &str, user: &str) -> bool {
    (r.databases.contains(&database) || (r.databases.contains(&"all") && database != "replication"))
        && r.users.iter().any(|u| *u == "all" || *u == user)
}

/// What the access file tells of one user's connections to one database.
#[derive(PartialEq)]
enum Admit {
    /// an unshadowed record admits it over a connection the server always matches (a kind with plain TCP/IP)
    Yes,
    /// no record admits it: each record naming it with a method other than `reject` is shadowed
    No,
    /// not told: a record is shadowed in part, an address is not read as a range, or the only unshadowed records
    /// admitting it are of a kind the server matches only where it takes SSL or GSSAPI connections
    NotTold,
}

/// Whether the user can connect to the database by the access file. The server takes the FIRST record that matches
/// the connection's kind, its client address, the database and the user. A record naming them with a method other
/// than `reject` admits them unless it is SHADOWED: ONE earlier record naming them, with method `reject`, whose kind
/// matches at least every connection the later record's kind matches and whose range contains the later record's
/// whole range. An earlier rejecting record whose kind and range meet the later record's but do not cover them, or
/// an address not read as a range where the two kinds meet, leaves the later record not told; one whose kind or
/// range does not meet the later record's shadows nothing.
fn admits(records: &[Record], database: &str, user: &str) -> Admit {
    let mut not_told = false;
    for (i, later) in records.iter().enumerate() {
        if later.method == "reject" || !names(later, database, user) {
            continue;
        }
        let earlier = records[..i].iter().filter(|r| r.method == "reject" && names(r, database, user));
        let mut shadowed = false;
        let mut in_part = matches!(later.address, Address::NotRead);
        for e in earlier {
            if e.kinds & later.kinds == 0 {
                continue;
            }
            if e.kinds & later.kinds == later.kinds && contains(e.address, later.address) {
                shadowed = true;
                break;
            }
            if matches!(e.address, Address::NotRead) || meets(e.address, later.address) {
                in_part = true;
            }
        }
        if shadowed {
            continue;
        }
        if in_part || later.kinds & PLAIN == 0 {
            not_told = true;
        } else {
            return Admit::Yes;
        }
    }
    if not_told {
        Admit::NotTold
    } else {
        Admit::No
    }
}

/// The publication's parties, the roles the served step gives a part and that are not counted: the declared reader,
/// the owner of each published table and each subscription's `subowner`. A publication's `pubowner` is no party: it is
/// counted like any other role, and the publication rows are not read here. None where an owner is sent as a value
/// that is neither a text nor null (not read); an owner not sent names no party.
fn parties<'a>(
    reader: &'a str,
    published: &[&str],
    objs: &[(&str, Option<&'a Value>)],
    subscriptions: Option<&'a Value>,
) -> Option<Vec<&'a str>> {
    let mut out: Vec<&str> = vec![reader];
    let mut owner = |v: Option<&'a Value>| -> Option<()> {
        match v {
            None | Some(Value::Null) => {}
            // the withheld-value text is no name: the parties are not read
            Some(Value::Str(o)) if super::withheld(o) => return None,
            Some(Value::Str(o)) => out.push(o.as_str()),
            Some(_) => return None,
        }
        Some(())
    };
    for t in published {
        if let Some((_, o)) = objs.iter().find(|(n, _)| n == t) {
            owner(*o)?;
        }
    }
    if let Some(Value::Arr(rows)) = subscriptions {
        for r in rows {
            owner(r.get("subowner"))?;
        }
    }
    Some(out)
}

/// The count of the roles other than the publication's parties that hold the login attribute with the replication
/// or the superuser attribute and that an unshadowed record of the access file admits to `all` or one of the
/// snapshot's databases (`admits`). Written WHOLE or not at all: None where a role's row does not carry
/// `rolcanlogin`, `rolreplication` or `rolsuper` as a truth value, where the snapshot's database list is not sent, is
/// null or is not read whole (each database row an object whose `datname` is a text of the identifier form), or where
/// the file does not tell whether a role so counted can connect. `local` records are not among the records.
fn others_connect(
    records: &[Record],
    parties: &[&str],
    roles: &[(&Value, &str)],
    databases: Option<&Value>,
) -> Option<usize> {
    let mut dbs: Vec<&str> = vec!["all"];
    match databases {
        Some(Value::Arr(rows)) => {
            for r in rows {
                let n = r.get("datname").and_then(Value::as_str).filter(|n| identifier(n))?;
                if !dbs.contains(&n) {
                    dbs.push(n);
                }
            }
        }
        _ => return None,
    }
    let attr = |row: &Value, k: &str| match row.get(k) {
        Some(Value::Bool(b)) => Some(*b),
        _ => None,
    };
    let mut n = 0;
    for (row, name) in roles {
        let (login, repl, sup) = (attr(row, "rolcanlogin")?, attr(row, "rolreplication")?, attr(row, "rolsuper")?);
        if !(login && (repl || sup)) || parties.contains(name) {
            continue;
        }
        let words: Vec<Admit> = dbs.iter().map(|d| admits(records, d, name)).collect();
        if words.contains(&Admit::Yes) {
            n += 1;
        } else if words.contains(&Admit::NotTold) {
            return None;
        }
    }
    Some(n)
}

/// The identifier form of a database's name the group reads: a letter or `_`, then up to 63 of letters, digits,
/// `_`, `.` and `-`.
fn identifier(n: &str) -> bool {
    let mut c = n.chars();
    matches!(c.next(), Some(f) if f.is_ascii_alphabetic() || f == '_')
        && n.chars().count() <= 64
        && c.all(|x| x.is_ascii_alphanumeric() || matches!(x, '_' | '.' | '-'))
}
