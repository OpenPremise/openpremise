//! The maker of po.repl_doc, THE REPLICATION LISTS' DOMAINS: one fact, always written, its `doc` the word `snapshot`,
//! with one operand a list, each the list's domain word, the first that applies:
//!
//! - `collection_not_read` where po.section_read's word of `collection` is not `complete`;
//! - `list_not_whole` where the snapshot holds the list's own section whole but the collector's entries item does
//!   not say it read the list whole (po.section_read's word is one of `section_read::NOT_WHOLE`: no item, two, a
//!   status other than `observed` or `observed_empty`, a crossed pair or rows that are not the list's count), so an
//!   empty list the collector cut is never an empty domain;
//! - `section_not_read` where the word of the list's own section is any other word than `complete`
//!   (`physical_slots` reads `replication_slots`; `publications`, `subscription_rels` and `subscriptions` read their
//!   sections of those names; `server_channels` reads `subscriptions`);
//! - for `publications` and `subscription_rels`, lists of the current database: `database_not_read` where the word of
//!   `databases` is not `complete` (its entries item read as the gate reads it) or not exactly one of its rows holds JSON true at `is_current`;
//! - `physical_slots`: `some` where a row's `slot_type` is not the text `logical`, else `empty`;
//! - `publications`, `subscription_rels`, `subscriptions`: `some` where the list holds a row, else `empty`;
//! - `server_channels`: `some` where `subscriptions` holds a row; `setting_not_read` where the word of `pg_settings`
//!   is not `complete` (its entries item read as the gate reads it), or no row's `name` is the text `primary_conninfo`, or that row's `setting` is no text or a
//!   text the collector withheld (after white space, it begins `<withheld` or `[collect_pg:`); `empty` where the
//!   setting is the empty text; else `some`.
//!
//! `privilege_test` is the served reader's test of the collection role's least privilege, which gates the domains of
//! `physical_slots`, `publications` and `subscription_rels` (a domain is not observed where the role is not
//! least-privilege) and not the readings of `subscriptions` and `server_channels`. Its one word is `not_read`, and
//! no row reads it: the test is po.collection_privilege, which the kind copies by its lookup `privilege` (its `word`),
//! and a row reads an empty domain of the three as empty only where that copy is `least_privilege`.

use super::Node;
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "po.repl_doc";

/// The lists, in the order of the operands: the list's name, its section and whether it is of the current database.
const LISTS: &[(&str, &str, bool)] = &[
    ("physical_slots", "replication_slots", false),
    ("publications", "publications", true),
    ("subscription_rels", "subscription_rels", true),
    ("subscriptions", "subscriptions", false),
    ("server_channels", "subscriptions", false),
];

pub fn make(given: &Handed) -> Returned {
    super::known(
        given.kinds,
        KIND,
        &["doc", "physical_slots", "publications", "subscription_rels", "subscriptions", "server_channels", "privilege_test"],
    )?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let sidecar = super::object(&p.sidecar);
    let major = super::section_read::observed_major(p)?;
    let (s, side) = (snapshot.as_deref(), sidecar.as_deref());
    let mut words = vec!["snapshot"];
    words.extend(LISTS.iter().map(|(list, section, current)| domain(s, side, list, section, *current, major.as_deref())));
    words.push("not_read");
    Ok(vec![Made {
        kind: KIND.to_string(),
        status: Status::Known,
        values: words.iter().map(|w| Value::Str(w.to_string())).collect(),
    }])
}

type Side<'a> = Option<&'a [(String, Node)]>;

fn domain(s: Side, side: Side, list: &str, section: &str, current: bool, major: Option<&str>) -> &'static str {
    let word = |name: &str| super::section_read::word_of(s, side, name, major);
    if word("collection") != "complete" {
        return "collection_not_read";
    }
    match word(section) {
        "complete" => {}
        w if super::section_read::NOT_WHOLE.contains(&w) => return "list_not_whole",
        _ => return "section_not_read",
    }
    if current && !one_current(s, side, major) {
        return "database_not_read";
    }
    let rows = super::section_read::rows(s, section).unwrap_or(&[]);
    match list {
        "physical_slots" => {
            if rows.iter().any(|r| r.get("slot_type").and_then(Node::as_str) != Some("logical")) { "some" } else { "empty" }
        }
        "server_channels" => {
            if !rows.is_empty() {
                return "some";
            }
            conninfo(s, side, major)
        }
        _ => {
            if rows.is_empty() { "empty" } else { "some" }
        }
    }
}

/// Whether `databases` reads whole with exactly one row holding JSON true at `is_current`.
fn one_current(s: Side, side: Side, major: Option<&str>) -> bool {
    if super::section_read::word_of(s, side, "databases", major) != "complete" {
        return false;
    }
    let rows = super::section_read::rows(s, "databases").unwrap_or(&[]);
    rows.iter().filter(|r| matches!(r.get("is_current"), Some(Node::Bool(true)))).count() == 1
}

/// The word of the primary_conninfo setting: `empty`, `some` or `setting_not_read`.
fn conninfo(s: Side, side: Side, major: Option<&str>) -> &'static str {
    if super::section_read::word_of(s, side, "pg_settings", major) != "complete" {
        return "setting_not_read";
    }
    let rows = super::section_read::rows(s, "pg_settings").unwrap_or(&[]);
    let named: Vec<&Node> = rows.iter().filter(|r| r.get("name").and_then(Node::as_str) == Some("primary_conninfo")).collect();
    let [one] = named.as_slice() else { return "setting_not_read" };
    match one.get("setting").and_then(Node::as_str) {
        Some("") => "empty",
        Some(t) if withheld(t) => "setting_not_read",
        Some(_) => "some",
        None => "setting_not_read",
    }
}

/// A value the collector withheld: after the white space the served reader strips, it begins `<withheld` or
/// `[collect_pg:`.
pub(super) fn withheld(t: &str) -> bool {
    let t = t.trim_matches(|c: char| c.is_whitespace() || ('\u{1c}'..='\u{1f}').contains(&c));
    t.starts_with("<withheld") || t.starts_with("[collect_pg:")
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::trunk::step::Optional;

    /// The domain word of a list, the side file the collector's whole word for every list the snapshot holds.
    fn dom(snapshot: &str, list: &str, major: Option<&str>) -> &'static str {
        dom_side(snapshot, &super::super::section_read::tests::whole(snapshot), list, major)
    }

    fn dom_side(snapshot: &str, side: &str, list: &str, major: Option<&str>) -> &'static str {
        let obj = super::super::object(&Optional::Handed(snapshot.as_bytes().to_vec()));
        let side = super::super::object(&Optional::Handed(side.as_bytes().to_vec()));
        let (_, section, current) = LISTS.iter().find(|l| l.0 == list).copied().unwrap();
        domain(obj.as_deref(), side.as_deref(), list, section, current, major)
    }

    const COLL: &str = r#""collection":{"role":"assure","privileges":[],"unreadable_views":[]}"#;
    const DB: &str = r#""databases":[{"datname":"app","owner":"o","datallowconn":true,"datistemplate":false,"datacl":null,"is_current":true}]"#;
    fn slot(t: &str) -> String {
        format!(r#"{{"slot_name":"{t}1","plugin":null,"slot_type":"{t}","database":null,"temporary":false,"active":true,"wal_status":null,"safe_wal_size":null,"restart_lsn":null}}"#)
    }
    fn setting(v: &str) -> String {
        format!(r#""pg_settings":[{{"name":"primary_conninfo","setting":{v},"unit":null,"source":"default","sourcefile":null,"sourceline":null,"boot_val":null,"reset_val":null,"pending_restart":false}}]"#)
    }

    /// EXPECTED, written before the maker: per list, the empty domain read whole, the domain not collected, one item.
    #[test]
    fn each_list_says_empty_not_read_or_some() {
        let m = Some("16");
        // physical slots: empty, not collected, one physical slot, one logical slot only
        assert_eq!(dom(&format!("{{{COLL},\"replication_slots\":[]}}"), "physical_slots", m), "empty");
        assert_eq!(dom(&format!("{{{COLL}}}"), "physical_slots", m), "section_not_read");
        assert_eq!(dom(&format!("{{{COLL},\"replication_slots\":[{}]}}", slot("physical")), "physical_slots", m), "some");
        assert_eq!(dom(&format!("{{{COLL},\"replication_slots\":[{}]}}", slot("logical")), "physical_slots", m), "empty");
        assert_eq!(dom(r#"{"replication_slots":[]}"#, "physical_slots", m), "collection_not_read");
        // publications of the current database
        assert_eq!(dom(&format!("{{{COLL},{DB},\"publications\":[]}}"), "publications", m), "empty");
        assert_eq!(dom(&format!("{{{COLL},\"publications\":[]}}"), "publications", m), "database_not_read");
        assert_eq!(dom(&format!("{{{COLL},{DB}}}"), "publications", m), "section_not_read");
        let p = r#"{"pubname":"p","pubowner":"o","puballtables":false,"pubinsert":true,"pubupdate":true,"pubdelete":true,"pubtruncate":true,"pubviaroot":false}"#;
        assert_eq!(dom(&format!("{{{COLL},{DB},\"publications\":[{p}]}}"), "publications", m), "some");
        let two = DB.replace("}]", r#"},{"datname":"b","owner":"o","datallowconn":true,"datistemplate":false,"datacl":null,"is_current":true}]"#);
        assert_eq!(dom(&format!("{{{COLL},{two},\"publications\":[]}}"), "publications", m), "database_not_read");
        // subscription relations of the current database
        assert_eq!(dom(&format!("{{{COLL},{DB},\"subscription_rels\":[]}}"), "subscription_rels", m), "empty");
        assert_eq!(dom(&format!("{{{COLL},{DB}}}"), "subscription_rels", m), "section_not_read");
        let r = r#"{"subname":"s","relname":"t","schema":"public","srsubstate":"r"}"#;
        assert_eq!(dom(&format!("{{{COLL},{DB},\"subscription_rels\":[{r}]}}"), "subscription_rels", m), "some");
        // subscriptions, the observed key folded
        assert_eq!(dom(&format!("{{{COLL},\"subscriptions_observed\":[]}}"), "subscriptions", m), "empty");
        assert_eq!(dom(&format!("{{{COLL}}}"), "subscriptions", m), "section_not_read");
        assert_eq!(dom(&format!("{{{COLL},\"subscriptions\":[]}}"), "subscriptions", None), "section_not_read");
    }

    /// EXPECTED, written before the maker reads the entries gate (rules 1, 6 and 8): an empty domain only on a list
    /// the collector says it read whole; its own list's item cut or crossed reads `list_not_whole`, never `empty`.
    #[test]
    fn an_empty_domain_is_read_only_on_a_whole_list() {
        let m = Some("16");
        let snap = format!(
            "{{{COLL},{DB},\"replication_slots\":[],\"publications\":[],\"subscription_rels\":[],\"subscriptions_observed\":[],{}}}",
            setting(r#""""#)
        );
        let full = super::super::section_read::tests::whole(&snap);
        for list in ["physical_slots", "publications", "subscription_rels", "subscriptions", "server_channels"] {
            assert_eq!(dom_side(&snap, &full, list, m), "empty", "{list} whole");
        }
        // the item of each list's own section removed, then crossed (observed beside the empty list)
        let cut = |key: &str| {
            full.replace(&format!(r#"{{"key":"{key}","status":"observed_empty","rows":0}},"#), "")
                .replace(&format!(r#",{{"key":"{key}","status":"observed_empty","rows":0}}"#), "")
        };
        let crossed = |key: &str| {
            full.replace(&format!(r#"{{"key":"{key}","status":"observed_empty","rows":0}}"#), &format!(r#"{{"key":"{key}","status":"observed"}}"#))
        };
        for (list, key) in [
            ("physical_slots", "replication_slots"),
            ("publications", "publications"),
            ("subscription_rels", "subscription_rels"),
            ("subscriptions", "subscriptions_observed"),
            ("server_channels", "subscriptions_observed"),
        ] {
            assert_ne!(cut(key), full, "{key} planted");
            assert_eq!(dom_side(&snap, &cut(key), list, m), "list_not_whole", "{list} cut");
            assert_eq!(dom_side(&snap, &crossed(key), list, m), "list_not_whole", "{list} crossed");
        }
        // one list's item cut leaves the others whole
        assert_eq!(dom_side(&snap, &cut("subscriptions_observed"), "physical_slots", m), "empty");
        // the lists a domain reads beside its own: the current database's list, the settings list
        let db_cut = full.replace(r#"{"key":"databases","status":"observed","rows":1},"#, "");
        assert_ne!(db_cut, full);
        assert_eq!(dom_side(&snap, &db_cut, "publications", m), "database_not_read");
        assert_eq!(dom_side(&snap, &db_cut, "subscription_rels", m), "database_not_read");
        let set_cut = full.replace(r#",{"key":"pg_settings","status":"observed","rows":1}"#, "");
        assert_ne!(set_cut, full);
        assert_eq!(dom_side(&snap, &set_cut, "server_channels", m), "setting_not_read");
        assert_eq!(dom_side(&snap, &set_cut, "subscriptions", m), "empty");
        // the side file not handed: no domain is empty
        let none = super::super::object(&Optional::NotHanded);
        let obj = super::super::object(&Optional::Handed(snap.as_bytes().to_vec()));
        assert_eq!(domain(obj.as_deref(), none.as_deref(), "subscriptions", "subscriptions", false, m), "list_not_whole");
    }

    #[test]
    fn server_channels_read_the_primary_conninfo_row() {
        let m = Some("16");
        let with = |v: &str| format!("{{{COLL},\"subscriptions\":[],{}}}", setting(v));
        assert_eq!(dom(&with(r#""""#), "server_channels", m), "empty");
        assert_eq!(dom(&with(r#""host=a""#), "server_channels", m), "some");
        assert_eq!(dom(&with(r#"" <withheld: x>""#), "server_channels", m), "setting_not_read");
        assert_eq!(dom(&with(r#""[collect_pg: no]""#), "server_channels", m), "setting_not_read");
        assert_eq!(dom(&with("1"), "server_channels", m), "setting_not_read");
        assert_eq!(dom(&format!("{{{COLL},\"subscriptions\":[]}}"), "server_channels", m), "setting_not_read");
        assert_eq!(dom(&format!("{{{COLL},\"subscriptions\":[],\"pg_settings\":[]}}"), "server_channels", m), "setting_not_read");
        assert_eq!(dom(&format!("{{{COLL}}}"), "server_channels", m), "section_not_read");
    }
}
