//! The planted inputs of the function list's four makers (po.function_doc, po.function_item, po.function_acl_item,
//! po.function_path_item) and the facts each is expected to make of them, written before the makers.

use super::*;
use crate::json::Value;

/// The checked list of the four kinds, with their operands' names alone: `known` reads no more.
fn four_kinds() -> KindList {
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
    let kinds: [(&str, &[&str]); 4] = [
        ("po.function_doc", &["doc", "functions_read"]),
        (
            "po.function_item",
            &[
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
            ],
        ),
        ("po.function_acl_item", &["function", "index", "execute", "to_all"]),
        ("po.function_path_item", &["function", "index", "name"]),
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

/// Each fact the named step makes of a planted snapshot (none: not handed), its values as texts (`null` for null),
/// one line a fact.
fn made_by(step: &str, snapshot: Option<&str>) -> Vec<String> {
    let input = Input::Po(PoInput {
        roster: Vec::new(),
        snapshot: match snapshot {
            Some(t) => Optional::Handed(t.as_bytes().to_vec()),
            None => Optional::NotHanded,
        },
        // the collector's whole word for the list the snapshot holds: these tests read the snapshot, and the side
        // file's cases are planted in whole_list_tests.rs
        sidecar: super::listed::whole_side(snapshot, &["functions"])
            .map_or(Optional::NotHanded, |s| Optional::Handed(s.into_bytes())),
        timing: Optional::NotHanded,
        command_line: Optional::NotHanded,
        declaration: Optional::NotHanded,
        clients: Optional::NotHanded,
        pg_hba_conf: Optional::NotHanded,
        postgresql_conf: Optional::NotHanded,
        postgresql_auto_conf: Optional::NotHanded,
    });
    let kinds = four_kinds();
    let caps = std::collections::BTreeMap::new();
    let given = crate::trunk::step::Handed { input: &input, kinds: &kinds, caps: &caps, made: &[], prepared: &[] };
    let entry = STEPS.iter().find(|e| e.name == step).expect("a step of the list");
    let made = (entry.step)(&given).ok().expect("the maker does not stop");
    made.iter()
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
            format!("{} {}", m.kind, v.join(" "))
        })
        .collect()
}

/// A function row with every column, the planted values given and the rest a plain invoker's.
fn row(schema: &str, proname: &str, prosecdef: &str, proconfig: &str, proacl: &str, proowner: &str) -> String {
    format!(
        r#"{{"proname":{proname},"schema":{schema},"arguments":"","prokind":"f","prosecdef":{prosecdef},"proconfig":{proconfig},"proacl":{proacl},"proowner":{proowner}}}"#,
    )
}

/// A text as a JSON string: every sign outside printable ASCII, the quote and the backslash written as an escape.
fn json_text(t: &str) -> String {
    let mut out = String::from("\"");
    for c in t.encode_utf16() {
        match c {
            0x20..=0x7e if c != 0x22 && c != 0x5c => out.push(char::from(c as u8)),
            _ => out.push_str(&format!("\\u{c:04x}")),
        }
    }
    out.push('"');
    out
}

fn snapshot(functions: &str) -> String {
    format!(r#"{{"collection":{{"role":"assure","unreadable_views":[]}},"functions":{functions}}}"#)
}

/// The planted complete list: seven rows, each a reading of its own.
fn planted() -> String {
    let rows = [
        row(r#""public""#, r#""f""#, "true", r#"["search_path=pg_catalog, \"My Schema\", pg_temp"]"#, r#"["=X/alice","bob=X*/alice","carol=U/alice"]"#, r#""alice""#),
        row(r#""app""#, r#""g""#, "false", "null", "null", r#""bob""#),
        row(r#""pg_catalog""#, r#""h""#, r#""yes""#, r#"["work_mem=1MB",3,"SEARCH_PATH= <withheld by the collector>"]"#, "[]", "7"),
        row(r#""app""#, r#""k""#, "true", r#"["search_path=a,,b"]"#, r#"["PUBLIC=X/alice"]"#, r#""alice""#),
        row(r#""app""#, r#""m""#, "true", r#""search_path=x""#, r#""{=X/alice}""#, r#""alice""#),
        row(r#""app""#, r#""n""#, "true", r#"["search_path=a","search_path=\"\""]"#, r#"["=X/alice"]"#, r#""alice""#),
        row("1", r#""r""#, "true", r#"["search_path="]"#, "null", r#""alice""#),
    ];
    snapshot(&format!("[{}]", rows.join(",")))
}

#[test]
fn the_function_list_makers_make_their_facts_of_a_planted_complete_list() {
    let s = planted();
    assert_eq!(made_by("function_doc", Some(&s)), ["po.function_doc snapshot complete"]);
    assert_eq!(
        made_by("function_item", Some(&s)),
        [
            "po.function_item 0 public user f  alice texts definer set pg_temp listed",
            "po.function_item 1 app user g  bob texts invoker not_set null null",
            "po.function_item 2 pg_catalog system h  null not_text not_boolean withheld null empty",
            "po.function_item 3 app user k  alice texts definer unsplit null item_unread",
            "po.function_item 4 app user m  alice texts definer config_not_list null not_list",
            "po.function_item 5 app user n  alice texts definer set pg_catalog listed",
            "po.function_item 6 null not_text r  alice texts definer set null null",
        ]
    );
    assert_eq!(
        made_by("function_acl_item", Some(&s)),
        [
            "po.function_acl_item 0 0 true true",
            "po.function_acl_item 0 1 true false",
            "po.function_acl_item 0 2 false false",
            "po.function_acl_item 5 0 true true",
        ]
    );
    assert_eq!(
        made_by("function_path_item", Some(&s)),
        [
            "po.function_path_item 0 0 pg_catalog",
            "po.function_path_item 0 1 My Schema",
            "po.function_path_item 0 2 pg_temp",
            "po.function_path_item 5 0 pg_catalog",
        ]
    );
}

#[test]
fn the_function_list_word_tells_apart_why_the_list_was_not_read() {
    let good = row(r#""app""#, r#""g""#, "false", "null", "null", r#""bob""#);
    let cases: Vec<(Option<String>, &str)> = vec![
        (None, "snapshot_not_read"),
        (Some("[]".to_string()), "snapshot_not_read"),
        (Some("{\"functions\":[]}".to_string()), "views_unknown"),
        (Some(r#"{"collection":{"unreadable_views":"pg_proc"},"functions":[]}"#.to_string()), "views_unknown"),
        (Some(r#"{"collection":{"unreadable_views":["pg_proc"]},"functions":[]}"#.to_string()), "view_unreadable"),
        (Some(r#"{"collection":{"unreadable_views":[1,"pg_class"]},"functions":[]}"#.to_string()), "complete"),
        (Some(r#"{"collection":{"unreadable_views":[]}}"#.to_string()), "absent"),
        (Some(snapshot("{}")), "not_list"),
        (Some(snapshot("[]")), "complete"),
        (Some(snapshot(&format!("[{good},1]"))), "row_not_object"),
        (Some(snapshot(r#"[{"proname":"g"}]"#)), "column_absent"),
        (Some(snapshot(r#"[{"proname":null}]"#)), "column_null"),
        (Some(snapshot(&format!("[{}]", row(r#""app""#, r#""g""#, "false", "null", "null", "null")))), "column_null"),
        (Some(snapshot(&format!("[{good},{good}]"))), "key_twice"),
        (
            Some(snapshot(&format!("[{good},{}]", row(r#""app""#, r#""g2""#, "false", "null", "null", r#""bob""#)))),
            "complete",
        ),
    ];
    for (s, word) in &cases {
        assert_eq!(made_by("function_doc", s.as_deref()), [format!("po.function_doc snapshot {word}")], "{s:?}");
        if *word != "complete" {
            // a list not read whole makes no row fact, of any of the three kinds
            assert!(made_by("function_item", s.as_deref()).is_empty(), "{s:?}");
            assert!(made_by("function_acl_item", s.as_deref()).is_empty(), "{s:?}");
            assert!(made_by("function_path_item", s.as_deref()).is_empty(), "{s:?}");
        }
    }
    // a column the served table marks nullable may be absent from no row: proconfig missing is column_absent
    let no_config = r#"[{"proname":"g","schema":"app","arguments":"","prokind":"f","prosecdef":false,"proacl":null,"proowner":"bob"}]"#;
    assert_eq!(made_by("function_doc", Some(&snapshot(no_config))), ["po.function_doc snapshot column_absent"]);
}

#[test]
fn the_own_path_is_split_as_the_served_reader_splits_it() {
    let path_of = |text: &str| {
        let s = snapshot(&format!(
            "[{}]",
            row(r#""app""#, r#""f""#, "true", &format!("[{}]", json_text(&format!("search_path={text}"))), "null", r#""alice""#)
        ));
        let item = made_by("function_item", Some(&s));
        let names: Vec<String> = made_by("function_path_item", Some(&s))
            .iter()
            .map(|l| l.splitn(4, ' ').nth(3).unwrap_or("").to_string())
            .collect();
        let word = item[0].split(' ').nth(9).unwrap_or("").to_string();
        (word, names)
    };
    let set = |names: &[&str]| ("set".to_string(), names.iter().map(|n| n.to_string()).collect::<Vec<String>>());
    let unsplit = ("unsplit".to_string(), Vec::<String>::new());
    assert_eq!(path_of(""), set(&[]));
    assert_eq!(path_of("   "), set(&[]));
    assert_eq!(path_of("Public, \"$user\""), set(&["public", "$user"]));
    assert_eq!(path_of("a\u{1c}b"), unsplit);
    assert_eq!(path_of("a ,\tb "), set(&["a", "b"]));
    assert_eq!(path_of("\"a\"\"b\",c"), set(&["a\"b", "c"]));
    assert_eq!(path_of("\"a,b\""), set(&["a,b"]));
    assert_eq!(path_of("a,"), unsplit);
    assert_eq!(path_of(",a"), unsplit);
    assert_eq!(path_of("a b"), unsplit);
    assert_eq!(path_of("\"open"), unsplit);
    assert_eq!(path_of("caf\u{e9}"), unsplit);
    assert_eq!(path_of("\"caf\u{e9}\""), set(&["caf\u{e9}"]));
    assert_eq!(path_of(&"x".repeat(63)), set(&[&"x".repeat(63)]));
    assert_eq!(path_of(&"x".repeat(64)), unsplit);
    assert_eq!(path_of("\"\", public"), set(&["pg_catalog", "public"]));
    assert_eq!(path_of("public, \"\", pg_catalog"), set(&["public", "pg_catalog"]));
    assert_eq!(path_of(" [collect_pg: withheld]"), ("withheld".to_string(), Vec::new()));
}
