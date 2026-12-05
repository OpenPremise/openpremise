//! The planted inputs of the whole-list reading in the settings and TLS family (po.setting, po.tls_doc), the
//! extensions family (po.extension) and the functions family (po.function_doc and the rows of po.function_item),
//! and the words each is expected to give, written before the makers read the side file's `entries`.
//!
//! Per family and per list: the side file not handed, no entries item for the section, two, each status not whole,
//! each crossed pair (observed_empty beside rows, observed beside none), rows differing, and the whole pairs. A list
//! reads whole only on the collector's word.

use super::setting::tests::Bundle;
use crate::eval::kinds::KindList;
use crate::json::Value;
use crate::trunk::step::{Input, Optional, PoInput};

/// The checked list of the seven kinds, their operands' names alone: `known` reads no more.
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
    let item: &[&str] = &[
        "index",
        "schema",
        "schema_word",
        "proname",
        "arguments",
        "owner",
        "names_word",
        "definer_word",
        "path_word",
        "path_last",
        "acl_word",
    ];
    let kinds: [(&str, &[&str]); 5] = [
        ("po.setting", &super::setting::OPERANDS),
        ("po.tls_doc", &super::tls_doc::OPERANDS),
        ("po.extension", &["extname", "extensions_read", "members_read", "databases_read", "others"]),
        ("po.function_doc", &["doc", "functions_read"]),
        ("po.function_item", item),
    ];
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
            kinds: kinds.iter().map(decl).collect(),
            constructs: Vec::new(),
            sha256: String::new(),
            migration_only: false,
        }],
    }
}

/// Each fact the step makes of a planted bundle: its values as texts (`null` for null), space between.
fn made(step: crate::trunk::step::Step, b: &Bundle) -> Vec<String> {
    let o = |t: &Option<String>| match t {
        Some(t) => Optional::Handed(t.as_bytes().to_vec()),
        None => Optional::NotHanded,
    };
    let input = Input::Po(PoInput {
        roster: Vec::new(),
        snapshot: o(&b.snapshot),
        sidecar: o(&b.sidecar),
        timing: o(&b.timing),
        command_line: o(&b.command_line),
        declaration: Optional::NotHanded,
        clients: Optional::NotHanded,
        pg_hba_conf: Optional::NotHanded,
        postgresql_conf: o(&b.conf),
        postgresql_auto_conf: o(&b.auto),
    });
    let kinds = kinds();
    let caps = std::collections::BTreeMap::new();
    let given = crate::trunk::step::Handed { input: &input, kinds: &kinds, caps: &caps, made: &[], prepared: &[] };
    step(&given)
        .ok()
        .expect("the maker does not stop")
        .iter()
        .map(|m| {
            let v: Vec<String> = m
                .values
                .iter()
                .map(|v| match v {
                    Value::Str(t) | Value::Int(t) => t.clone(),
                    Value::Bool(b) => b.to_string(),
                    Value::Null => "null".to_string(),
                    _ => panic!("a value of another type"),
                })
                .collect();
            v.join(" ")
        })
        .collect()
}

/// A side file of the given `entries` items' text.
fn side(items: &str) -> Option<String> {
    Some(format!(r#"{{"entries":[{items}]}}"#))
}

/// One entries item.
fn item(key: &str, status: &str, rows: &str) -> String {
    format!(r#"{{"key":"{key}","status":"{status}","rows":{rows}}}"#)
}

/// The side files of the cases not whole for one section of one row, each with the word it must give: not handed,
/// no item, two items, each status not whole, the two crossed pairs (the second with the list of no row: `None`
/// marks the case that plants the list empty), and rows differing.
fn not_whole(key: &str) -> Vec<(Option<String>, bool, &'static str)> {
    let mut out = vec![
        (None, true, "entries_unread"),
        (Some(r#"{"entries":{}}"#.to_string()), true, "entries_unread"),
        (side(""), true, "not_listed"),
        (side(&item("other_key", "observed", "1")), true, "not_listed"),
        (side(&format!("{},{}", item(key, "observed", "1"), item(key, "observed", "1"))), true, "twice"),
    ];
    for s in ["declared_absent", "unreadable", "missing", "unsupported"] {
        out.push((side(&item(key, s, "null")), true, s));
    }
    out.push((side(&item(key, "collected", "1")), true, "other"));
    out.push((side(&item(key, "observed_empty", "0")), true, "empty_beside_rows"));
    out.push((side(&item(key, "observed", "0")), false, "observed_beside_none"));
    out.push((side(&item(key, "observed", "2")), true, "rows_differ"));
    out
}

const VIEWS: &str = r#""collection":{"role":"assure","unreadable_views":[]}"#;

// ---- the settings and TLS family ----

fn ssl_row() -> String {
    super::setting::tests::row("ssl", r#""on""#, r#""default""#, "null", "null", "false")
}

/// The command line that sets nothing, every place read.
const QUIET: &str = r#"{"settings_from_command_line":[],"postmaster_opts":{"argv":["/usr/bin/postgres"]}}"#;

fn ssl_fact(rows: &str, sidecar: Option<String>) -> String {
    let b = Bundle {
        snapshot: Some(format!(r#"{{{VIEWS},"pg_settings":{rows}}}"#)),
        sidecar,
        command_line: Some(QUIET.to_string()),
        ..Default::default()
    };
    made(super::setting::make, &b).into_iter().find(|l| l.starts_with("ssl ")).expect("the fact of ssl")
}

#[test]
fn the_settings_list_reads_whole_only_on_the_collectors_word() {
    let one = format!("[{}]", ssl_row());
    for (s, rows, w) in not_whole("pg_settings") {
        let list = if rows { one.clone() } else { "[]".to_string() };
        let fact = ssl_fact(&list, s);
        assert_eq!(fact.split(' ').nth(4), Some(w), "{fact}");
        // a list not read whole gives no row: the value is read elsewhere or not at all
        assert_eq!(fact, format!("ssl null not_read conf_not_handed {w} not_read no_row no_row null no_row"));
    }
    // the whole pairs
    let whole = ssl_fact(&one, side(&item("pg_settings", "observed", "1")));
    assert_eq!(whole, "ssl on pg_settings_row read complete on default not_applicable null false");
    // rows null beside an ok status: not whole
    let null_rows = ssl_fact(&one, side(&item("pg_settings", "observed", "null")));
    assert_eq!(null_rows, "ssl null not_read conf_not_handed rows_differ not_read no_row no_row null no_row");
    let empty = ssl_fact("[]", side(&item("pg_settings", "observed_empty", "0")));
    assert_eq!(empty, "ssl null not_read conf_not_handed complete not_read no_row no_row null no_row");
    // the snapshot's gate is read first: a row twice is never whole, whatever the collector says
    let twice = ssl_fact(&format!("[{},{}]", ssl_row(), ssl_row()), side(&item("pg_settings", "observed", "2")));
    assert_eq!(twice.split(' ').nth(4), Some("name_twice"));
}

const ROLE_ROW: &str = r#"{"setdatabase":null,"setrole":"app","setconfig":["ssl_min_protocol_version=TLSv1.3"]}"#;
const FILE_ROW: &str =
    r#"{"sourcefile":"postgresql.conf","sourceline":1,"seqno":1,"name":"ssl","setting":"on","applied":true,"error":null}"#;

/// The words `role_setting` and `file_settings` of the one fact of po.tls_doc.
fn tls_words(role: &str, file: &str, sidecar: Option<String>) -> (String, String) {
    let b = Bundle {
        snapshot: Some(format!(r#"{{{VIEWS},"pg_db_role_setting":{role},"pg_file_settings":{file}}}"#)),
        sidecar,
        ..Default::default()
    };
    let lines = made(super::tls_doc::make, &b);
    assert_eq!(lines.len(), 1);
    let w: Vec<&str> = lines[0].split(' ').collect();
    (w[2].to_string(), w[3].to_string())
}

#[test]
fn the_role_settings_list_reads_whole_only_on_the_collectors_word() {
    let file_whole = item("pg_file_settings", "observed", "1");
    for (s, rows, w) in not_whole("pg_db_role_setting") {
        let list = if rows { format!("[{ROLE_ROW}]") } else { "[]".to_string() };
        // the second section's item beside the planted one, where the planted side file is a list of items
        let s = match s {
            Some(t) if t.ends_with("]}") => Some(format!("{},{file_whole}]}}", &t[..t.len() - 2]).replace("[,", "[")),
            other => other,
        };
        let (role, _) = tls_words(&list, &format!("[{FILE_ROW}]"), s);
        assert_eq!(role, w);
    }
    let both = |r: &str, f: &str| side(&format!("{},{}", item("pg_db_role_setting", r, "1"), item("pg_file_settings", f, "1")));
    assert_eq!(tls_words(&format!("[{ROLE_ROW}]"), &format!("[{FILE_ROW}]"), both("observed", "observed")), ("applying".into(), "no_error_row".into()));
    let empties = side(&format!("{},{}", item("pg_db_role_setting", "observed_empty", "0"), item("pg_file_settings", "observed_empty", "0")));
    assert_eq!(tls_words("[]", "[]", empties), ("empty".into(), "empty".into()));
    // a setconfig item that is no text is skipped by no reading: the list says so, unless an item applies
    let odd = r#"[{"setdatabase":null,"setrole":"app","setconfig":["work_mem=1MB",3]}]"#;
    assert_eq!(tls_words(odd, &format!("[{FILE_ROW}]"), both("observed", "observed")).0, "item_not_text");
    let odd = r#"[{"setdatabase":null,"setrole":"app","setconfig":[3,"SSL = on"]}]"#;
    assert_eq!(tls_words(odd, &format!("[{FILE_ROW}]"), both("observed", "observed")).0, "applying");
}

#[test]
fn the_file_settings_list_reads_whole_only_on_the_collectors_word() {
    let role_whole = item("pg_db_role_setting", "observed", "1");
    for (s, rows, w) in not_whole("pg_file_settings") {
        let list = if rows { format!("[{FILE_ROW}]") } else { "[]".to_string() };
        let s = match s {
            Some(t) if t.ends_with("]}") => Some(format!("{},{role_whole}]}}", &t[..t.len() - 2]).replace("[,", "[")),
            other => other,
        };
        let (role, file) = tls_words(&format!("[{ROLE_ROW}]"), &list, s);
        assert_eq!(file, w);
        if w != "entries_unread" {
            assert_eq!(role, "applying");
        }
    }
}

// ---- the extensions family ----

const ONE_DB: &str = r#""databases":[{"datname":"app","is_current":true,"datallowconn":true}]"#;

/// The words `extensions_read` and `members_read` of the name `amcheck` (in neither list) and `pg_trgm` (in both).
fn ext_words(ext: &str, members: &str, sidecar: Option<String>) -> [(String, String); 2] {
    let b = Bundle {
        snapshot: Some(format!(r#"{{{VIEWS},"extensions":{ext},"extension_members":{members},{ONE_DB}}}"#)),
        sidecar,
        ..Default::default()
    };
    let lines = made(super::extension::make, &b);
    let of = |name: &str| {
        let l = lines.iter().find(|l| l.split(' ').next() == Some(name)).expect("a fact of the name");
        let w: Vec<&str> = l.split(' ').collect();
        (w[1].to_string(), w[2].to_string())
    };
    [of("amcheck"), of("pg_trgm")]
}

#[test]
fn the_extensions_lists_read_absent_from_list_only_on_the_collectors_word() {
    let ext = r#"[{"extname":"pg_trgm","schema":"public"}]"#;
    let mem = r#"[{"extname":"pg_trgm","objid":1}]"#;
    let both = |e: &str, m: &str, n: &str| {
        side(&format!("{},{}", item("extensions", e, n), item("extension_members", m, n)))
    };
    // whole: a name in no list is absent from it; one in a list is listed
    let w = ext_words(ext, mem, both("observed", "observed", "1"));
    assert_eq!(w[0], ("absent_from_list".into(), "absent_from_list".into()));
    assert_eq!(w[1], ("listed".into(), "listed".into()));
    let w = ext_words("[]", "[]", both("observed_empty", "observed_empty", "0"));
    assert_eq!(w[0], ("absent_from_list".into(), "absent_from_list".into()));
    for key in ["extensions", "extension_members"] {
        let other = if key == "extensions" { "extension_members" } else { "extensions" };
        for (s, rows, word) in not_whole(key) {
            let (e, m) = match (rows, key) {
                (true, _) => (ext, mem),
                (false, "extensions") => ("[]", mem),
                (false, _) => (ext, "[]"),
            };
            let s = match s {
                Some(t) if t.ends_with("]}") => {
                    Some(format!("{},{}]}}", &t[..t.len() - 2], item(other, "observed", "1")).replace("[,", "["))
                }
                other => other,
            };
            let w = ext_words(e, m, s);
            let (absent, present) = if key == "extensions" { (&w[0].0, &w[1].0) } else { (&w[0].1, &w[1].1) };
            assert_eq!(absent, word, "{key}");
            // a name the list holds is listed whatever the collector says: it was read
            if rows {
                assert_eq!(present, "listed", "{key}");
            }
        }
    }
    // a row that is no object is never read past as whole
    let w = ext_words(r#"[7]"#, mem, both("observed", "observed", "1"));
    assert_eq!(w[0].0, "row_not_object");
}

// ---- the functions family ----

const FUNCTION_ROW: &str = r#"{"proname":"f","schema":"app","arguments":"","prokind":"f","prosecdef":true,"proconfig":null,"proacl":null,"proowner":"alice"}"#;

/// The word of po.function_doc and the count of po.function_item facts.
fn functions(list: &str, sidecar: Option<String>) -> (String, usize) {
    let b = Bundle { snapshot: Some(format!(r#"{{{VIEWS},"functions":{list}}}"#)), sidecar, ..Default::default() };
    let doc = made(super::function_doc::make, &b);
    assert_eq!(doc.len(), 1);
    let word = doc[0].strip_prefix("snapshot ").expect("the doc word").to_string();
    (word, made(super::function_item::make, &b).len())
}

#[test]
fn the_functions_list_reads_whole_only_on_the_collectors_word() {
    for (s, rows, w) in not_whole("functions") {
        let list = if rows { format!("[{FUNCTION_ROW}]") } else { "[]".to_string() };
        // a list not whole gives no row to the makers of rows
        assert_eq!(functions(&list, s), (w.to_string(), 0));
    }
    assert_eq!(functions(&format!("[{FUNCTION_ROW}]"), side(&item("functions", "observed", "1"))), ("complete".into(), 1));
    assert_eq!(functions("[]", side(&item("functions", "observed_empty", "0"))), ("complete".into(), 0));
}
