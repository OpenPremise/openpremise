//! The planted inputs of the three relation makers (po/relation.rs, po/relation_acl_item.rs, po/relation_base.rs)
//! and the facts each is expected to make of them, written before each maker was. Each test drives a step of the
//! list (`STEPS`), named by its word, on a planted bundle and holds every fact it makes, one line a fact, its values
//! in the kind's operand order.

use super::{Input, Optional, PoInput, STEPS};
use crate::eval::kinds::KindList;
use crate::json::Value;

/// The checked list with the three kinds and their operands' names alone: `known` reads no more.
fn two_kinds() -> KindList {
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
    let kinds: [(&str, &[&str]); 3] = [
        ("po.relation", &super::relation::OPERANDS),
        ("po.relation_acl_item", &super::relation_acl_item::OPERANDS),
        ("po.relation_base", &super::relation_base::OPERANDS),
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

const RELATION: &str = "relation";
const ACL_ITEM: &str = "relation_acl_item";
const BASE: &str = "relation_base";

fn handed(t: &str) -> Optional {
    Optional::Handed(t.as_bytes().to_vec())
}

/// Each fact the step of that word makes of a planted snapshot and side file, its values as texts (`null` for null),
/// one line a fact.
fn made_by(step: &str, snapshot: Optional, sidecar: Optional) -> Vec<String> {
    // the planted side files were written before the rows rule: each bare whole item gains its count
    let sidecar = match (&snapshot, sidecar) {
        (Optional::Handed(s), Optional::Handed(d)) => Optional::Handed(
            super::listed::with_rows(std::str::from_utf8(s).expect("a planted text"), std::str::from_utf8(&d).expect("a planted text"))
                .into_bytes(),
        ),
        (_, other) => other,
    };
    let input = Input::Po(PoInput {
        roster: Vec::new(),
        snapshot,
        sidecar,
        timing: Optional::NotHanded,
        command_line: Optional::NotHanded,
        declaration: Optional::NotHanded,
        clients: Optional::NotHanded,
        pg_hba_conf: Optional::NotHanded,
        postgresql_conf: Optional::NotHanded,
        postgresql_auto_conf: Optional::NotHanded,
    });
    let kinds = two_kinds();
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

/// The planted snapshot: five rows of `objects` (a table with row security on and an access list read whole; a view
/// with both options set, written in other letter cases and spaces, over the table; a partitioned table whose list
/// holds an item cut at its equals sign, whose row security is a text, whose force flag is null and whose options are
/// a text; a relation of a kind no reading classifies, with no force flag and no options, an owner that is a number,
/// an empty list and base tables though it is no view; a row that is no object), and one link of `inherits`, the
/// fourth row a child of the third.
const PLANTED: &str = r#"{"collection":{"role":"assure","unreadable_views":[]},
 "objects":[
  {"schema":"public","relname":"t","relkind":"r","owner":"app","relacl":["app=arwdDxt/app","=r/app"],
   "relrowsecurity":true,"relforcerowsecurity":false,"reloptions":null,"base_tables":null},
  {"schema":"public","relname":"v","relkind":"v","owner":"app","relacl":null,"relrowsecurity":false,
   "relforcerowsecurity":false,"reloptions":["security_barrier=true","Security_Invoker = ON"],"base_tables":["t"]},
  {"schema":"public","relname":"p","relkind":"p","owner":"app","relacl":["backup="],"relrowsecurity":"yes",
   "relforcerowsecurity":null,"reloptions":"x","base_tables":null},
  {"schema":"public","relname":"p1","relkind":"i","owner":5,"relacl":[],"relrowsecurity":false,"base_tables":["t"]},
  7],
 "inherits":[{"child":"p1","child_schema":"public","parent":"p","parent_schema":"public","seqno":1,
   "detach_pending":false}]}"#;

/// The side file of the planted snapshot: one item a list, each observed, each with the list's count.
const SIDE: &str = "{\"entries\":[{\"key\":\"objects\",\"status\":\"observed\",\"rows\":5},\
    {\"key\":\"inherits\",\"status\":\"observed\",\"rows\":1}]}";

#[test]
fn the_relation_maker_makes_one_fact_a_row_of_a_planted_snapshot() {
    assert_eq!(
        made_by(RELATION, handed(PLANTED), handed(SIDE)),
        [
            "po.relation 0 public t table app text true false options_null options_null null read_whole not_linked \
             observed observed column_null",
            "po.relation 1 public v view app text false false set set listed null not_linked observed observed \
             column_null",
            "po.relation 2 public p partitioned_table app text not_boolean null not_list not_list null item_not_read \
             parent observed observed column_null",
            "po.relation 3 public p1 unclassified null not_text false absent absent absent on_relation empty child \
             observed observed column_null",
            "po.relation 4 null null row_not_object null row_not_object row_not_object row_not_object row_not_object \
             row_not_object row_not_object row_not_object row_not_object observed observed column_null",
        ]
    );
}

#[test]
fn the_acl_item_maker_makes_the_items_of_a_list_read_whole_alone() {
    assert_eq!(
        made_by(ACL_ITEM, handed(PLANTED), handed(SIDE)),
        ["po.relation_acl_item 0 0 true false observed", "po.relation_acl_item 0 1 true true observed"]
    );
}

/// The one fact of a snapshot that gives no row: its index null, its row words `no_row`.
fn no_row(inherits_word: &str, objects_word: &str, section_word: &str) -> Vec<String> {
    vec![format!(
        "po.relation null null null no_row null no_row no_row no_row no_row no_row no_row no_row no_row \
         {inherits_word} {objects_word} {section_word}"
    )]
}

#[test]
fn a_section_that_gives_no_row_still_says_why() {
    let side = || handed(SIDE);
    let unknown = || no_row("views_unknown", "views_unknown", "snapshot_unread");
    assert_eq!(made_by(RELATION, Optional::NotHanded, side()), unknown());
    assert_eq!(made_by(RELATION, handed("[]"), side()), unknown());
    // the side file says observed of two lists the snapshot does not hold: neither list is read
    let views = r#""collection":{"unreadable_views":[]}"#;
    assert_eq!(made_by(RELATION, handed(&format!("{{{views}}}")), side()), no_row("list_unread", "list_unread", "absent"));
    assert_eq!(
        made_by(RELATION, handed(&format!(r#"{{{views},"objects":{{}}}}"#)), side()),
        no_row("list_unread", "list_unread", "not_list")
    );
    assert_eq!(
        made_by(RELATION, handed(&format!(r#"{{{views},"objects":[]}}"#)), Optional::NotHanded),
        no_row("entries_unread", "entries_unread", "empty")
    );
    // the view not read is told apart from the list's own state
    let unread = r#"{"collection":{"unreadable_views":["pg_class"]},"objects":[]}"#;
    assert_eq!(made_by(RELATION, handed(unread), side()), no_row("list_unread", "view_unreadable", "empty"));
    assert!(made_by(ACL_ITEM, handed(unread), side()).is_empty());
    assert!(made_by(BASE, handed(unread), side()).is_empty());
}

/// The section word of a snapshot whose `objects` list is `rows`: the last operand of each fact, one a bundle.
fn section(rows: &str) -> String {
    let made = made_by(RELATION, handed(&format!(r#"{{"objects":{rows}}}"#)), Optional::NotHanded);
    let last: Vec<&str> = made.iter().map(|m| m.rsplit(' ').next().unwrap_or_default()).collect();
    assert!(last.iter().all(|w| *w == last[0]), "one word a bundle");
    last[0].to_string()
}

/// A row of `objects` read whole by the section's gate, a table `public.t` with a null access list, and `extra`
/// members after its nine.
fn table_row(extra: &str) -> String {
    format!(
        "{{\"schema\":\"public\",\"relname\":\"t\",\"relkind\":\"r\",\"owner\":\"app\",\"relacl\":null,\
         \"relrowsecurity\":false,\"relforcerowsecurity\":false,\"reloptions\":null,\"base_tables\":null{extra}}}"
    )
}

#[test]
fn the_section_word_tells_the_served_gates_apart() {
    let whole = table_row("");
    assert_eq!(section(&format!("[{whole}]")), "complete");
    assert_eq!(section(&format!("[{whole},{whole}]")), "not_unique");
    assert_eq!(section(&format!("[{whole},1]")), "row_not_object");
    assert_eq!(section(r#"[{"schema":"public"}]"#), "column_absent");
    let t = |from: &str, to: &str| section(&format!("[{}]", whole.replace(from, to)));
    assert_eq!(t(r#""owner":"app""#, r#""owner":null"#), "column_null");
    assert_eq!(t(r#""relname":"t""#, r#""relname":1"#), "name_not_text");
    assert_eq!(t(r#""relkind":"r""#, r#""relkind":"i""#), "relkind_unclassified");
    assert_eq!(t(r#""base_tables":null"#, r#""base_tables":[]"#), "bases_on_relation");
    // an access list or options null are observed nulls; a view may carry its base tables
    assert_eq!(t(r#""relkind":"r""#, r#""relkind":"view""#).as_str(), "complete");
    // two schemas may hold one relation name
    let other = whole.replace(r#""schema":"public""#, r#""schema":"other""#);
    assert_eq!(section(&format!("[{whole},{other}]")), "complete");
    // the first row that fails decides, in the row's column order
    assert_eq!(section(&format!(r#"[{},{whole},{whole}]"#, whole.replace(r#""owner":"app""#, r#""owner":null"#))), "column_null");
}

/// The two list words, (`inherits_word`, `objects_word`), of the first fact of a snapshot whose collection's views
/// are `views`, whose `objects` is `objects` and whose `inherits` is `inherits` (none: no key), beside the side file
/// `side` (none: not handed).
fn lists(views: &str, objects: &str, inherits: Option<&str>, side: Option<&str>) -> (String, String) {
    let inh = inherits.map(|i| format!(r#","inherits":{i}"#)).unwrap_or_default();
    let snap = format!(r#"{{"collection":{{"unreadable_views":{views}}},"objects":{objects}{inh}}}"#);
    let side = side.map_or(Optional::NotHanded, handed);
    let made = made_by(RELATION, handed(&snap), side);
    let words: Vec<&str> = made[0].split(' ').collect();
    (words[14].to_string(), words[15].to_string())
}

/// A side file whose `entries` are `items`.
fn entries(items: &[&str]) -> String {
    format!(r#"{{"entries":[{}]}}"#, items.join(","))
}

/// An entries item keyed `key` with the status `status` and the members `extra` after them.
fn item(key: &str, status: &str, extra: &str) -> String {
    format!(r#"{{"key":"{key}","status":"{status}"{extra}}}"#)
}

#[test]
fn a_list_is_whole_only_on_the_collectors_word_and_its_pair() {
    let one = format!("[{}]", table_row(""));
    let link = r#"[{"child":"c","child_schema":"public","parent":"t","parent_schema":"public","seqno":1,"detach_pending":false}]"#;
    // each word of the objects list, the inherits list held whole and empty beside it
    let inh = item("inherits", "observed_empty", r#","rows":0"#);
    let objects = |objects: &str, items: &[&str]| {
        let mut all: Vec<&str> = items.to_vec();
        all.push(&inh);
        lists("[]", objects, Some("[]"), Some(&entries(&all))).1
    };
    // the one whole pair with rows: the collector's word and the list agree; without rows (written so that the
    // planted count is not added) it is not whole
    assert_eq!(objects(&one, &[&item("objects", "observed", r#","rows":1"#)]), "observed");
    assert_eq!(objects(&one, &[&item("objects", "observed", r#","target":"q""#)]), "rows_absent");
    assert_eq!(objects("[]", &[&item("objects", "observed_empty", r#","rows":0"#)]), "observed_empty");
    assert_eq!(objects("[]", &[&item("objects", "observed_empty", r#","target":"q""#)]), "rows_absent");
    assert_eq!(objects("[]", &[&item("objects", "observed_empty", r#","rows":null"#)]), "rows_differ");
    // rule 1's planted case: the list present, its entries item absent; and two items keyed by it
    assert_eq!(objects(&one, &[]), "not_listed");
    assert_eq!(objects(&one, &[&item("objects", "observed", ""), &item("objects", "observed", "")]), "twice");
    // each crossed pair, and a count that is not the list's
    assert_eq!(objects(&one, &[&item("objects", "observed_empty", "")]), "crossed_rows");
    assert_eq!(objects("[]", &[&item("objects", "observed", "")]), "crossed_empty");
    assert_eq!(objects("[]", &[&item("objects", "observed", r#","rows":3"#)]), "crossed_empty");
    assert_eq!(objects(&one, &[&item("objects", "observed", r#","rows":40"#)]), "rows_differ");
    assert_eq!(objects(&one, &[&item("objects", "observed", r#","rows":"1""#)]), "rows_differ");
    assert_eq!(objects(&one, &[&item("objects", "observed", r#","rows":null"#)]), "rows_differ");
    assert_eq!(objects("[]", &[&item("objects", "observed_empty", r#","rows":2"#)]), "rows_differ");
    // the collector's other words, as sent, and a status outside them
    for status in ["declared_absent", "unreadable", "missing", "unsupported"] {
        assert_eq!(objects(&one, &[&item("objects", status, "")]), status);
    }
    assert_eq!(objects(&one, &[&item("objects", "observedx", "")]), "other");
    assert_eq!(objects(&one, &[r#"{"key":"objects"}"#]), "other");
    // the side file's entries not read, the views not known or not read, the list not in the snapshot
    assert_eq!(lists("[]", &one, Some("[]"), None).1, "entries_unread");
    assert_eq!(lists("[]", &one, Some("[]"), Some(r#"{"entries":{}}"#)).1, "entries_unread");
    assert_eq!(lists("null", &one, Some("[]"), Some(&entries(&[]))).1, "views_unknown");
    assert_eq!(lists("[1]", &one, Some("[]"), Some(&entries(&[]))).1, "views_unknown");
    assert_eq!(lists(r#"["pg_class"]"#, &one, Some("[]"), Some(&entries(&[]))).1, "view_unreadable");
    assert_eq!(lists("[]", "{}", Some("[]"), Some(&entries(&[&item("objects", "observed", "")]))).1, "list_unread");
    // each word of the inherits list, the objects list held whole beside it
    let obj = item("objects", "observed", r#","rows":1"#);
    let inherits = |inherits: Option<&str>, items: &[&str]| {
        let mut all: Vec<&str> = vec![&obj];
        all.extend_from_slice(items);
        lists("[]", &one, inherits, Some(&entries(&all))).0
    };
    assert_eq!(inherits(Some(link), &[&item("inherits", "observed", r#","rows":1"#)]), "observed");
    assert_eq!(inherits(Some("[]"), &[&item("inherits", "observed_empty", r#","rows":0"#)]), "observed_empty");
    assert_eq!(inherits(Some("[]"), &[]), "not_listed");
    assert_eq!(inherits(Some("[]"), &[&item("inherits", "observed_empty", ""), &item("inherits", "observed_empty", "")]), "twice");
    assert_eq!(inherits(Some(link), &[&item("inherits", "observed_empty", "")]), "crossed_rows");
    assert_eq!(inherits(Some("[]"), &[&item("inherits", "observed", "")]), "crossed_empty");
    assert_eq!(inherits(Some(link), &[&item("inherits", "observed", r#","rows":2"#)]), "rows_differ");
    assert_eq!(inherits(Some("[]"), &[&item("inherits", "unreadable", "")]), "unreadable");
    assert_eq!(inherits(Some("[]"), &[&item("inherits", 7.to_string().as_str(), "")]), "other");
    assert_eq!(inherits(None, &[&item("inherits", "observed_empty", "")]), "list_unread");
    assert_eq!(lists(r#"["pg_inherits"]"#, &one, Some("[]"), Some(&entries(&[]))).0, "view_unreadable");
    assert_eq!(lists("[]", &one, Some("[]"), None).0, "entries_unread");
}

/// The kin word of the one planted row `public.p` under the `inherits` value `inherits` (none: no key), the
/// collection's views `views` and the side file `side` (none: not handed).
fn kin(inherits: Option<&str>, views: &str, side: Option<&str>) -> String {
    let row = "{\"schema\":\"public\",\"relname\":\"p\",\"relkind\":\"p\",\"owner\":\"app\",\"relacl\":null,\
        \"relrowsecurity\":false,\"relforcerowsecurity\":false,\"reloptions\":null,\"base_tables\":null}";
    let inh = inherits.map(|i| format!(r#","inherits":{i}"#)).unwrap_or_default();
    let snap = format!(r#"{{"collection":{{"unreadable_views":{views}}},"objects":[{row}]{inh}}}"#);
    let made = made_by(RELATION, handed(&snap), side.map_or(Optional::NotHanded, handed));
    made[0].split(' ').nth(13).unwrap_or_default().to_string()
}

/// A link of `inherits`, in the schema `public`.
fn link(child: &str, parent: &str, seqno: &str, pending: &str) -> String {
    format!(
        "{{\"child\":\"{child}\",\"child_schema\":\"public\",\"parent\":\"{parent}\",\"parent_schema\":\"public\",\
         \"seqno\":{seqno},\"detach_pending\":{pending}}}"
    )
}

#[test]
fn the_kin_word_reads_inherits_as_the_served_reader_does() {
    // with no side file the links are read, and the absence of a link is not: the list is not whole
    assert_eq!(kin(None, "[]", None), "inherits_absent");
    assert_eq!(kin(None, r#"["pg_inherits"]"#, None), "inherits_unread");
    assert_eq!(kin(Some("[]"), "[]", None), "not_linked_not_whole");
    assert_eq!(kin(Some(&format!("[{}]", link("c", "p", "1", "false"))), "[]", None), "parent");
    assert_eq!(kin(Some(&format!("[{}]", link("p", "q", "1", "true"))), "[]", None), "child");
    assert_eq!(
        kin(Some(&format!("[{},{}]", link("p", "q", "1", "false"), link("c", "p", "1", "false"))), "[]", None),
        "parent_and_child"
    );
    assert_eq!(kin(Some(&format!("[{}]", link("c", "p", "1", "false"))), r#"["pg_inherits"]"#, None), "inherits_unread");
    assert_eq!(kin(Some(&format!("[{}]", link("c", "p", "1", "false"))), "null", None), "inherits_unread");
    assert_eq!(kin(Some("{}"), "[]", None), "inherits_unread");
    for bad in [
        link("c", "p", "0", "false"),
        link("c", "p", "1.0", "false"),
        link("c", "p", r#""1""#, "false"),
        link("c", "p", "-1", "false"),
        link("c", "p", "1", "null"),
        link("p", "p", "1", "false"),
        link("", "p", "1", "false"),
        link("<withheld: structured value>", "p", "1", "false"),
        link("c", "p", "1", "false").replace('}', r#","more":1}"#),
        format!("{},{}", link("c", "p", "1", "false"), link("c", "p", "1", "false")),
        format!("{},{}", link("c", "p", "1", "false"), link("p", "c", "1", "false")),
        "7".to_string(),
    ] {
        assert_eq!(kin(Some(&format!("[{bad}]")), "[]", None), "inherits_unread", "{bad}");
    }
}

#[test]
fn the_kin_word_says_not_linked_only_where_the_list_is_whole() {
    let objects = item("objects", "observed", r#","rows":1"#);
    let side = |items: &[&str]| {
        let mut all: Vec<&str> = vec![&objects];
        all.extend_from_slice(items);
        entries(&all)
    };
    let linked = format!("[{}]", link("c", "q", "1", "false"));
    // the whole pairs: the absence of a link is read
    assert_eq!(kin(Some("[]"), "[]", Some(&side(&[&item("inherits", "observed_empty", r#","rows":0"#)]))), "not_linked");
    assert_eq!(kin(Some(&linked), "[]", Some(&side(&[&item("inherits", "observed", r#","rows":1"#)]))), "not_linked");
    // every other state: not whole, and no absence read
    for items in [
        vec![],
        vec![item("inherits", "observed_empty", ""), item("inherits", "observed_empty", "")],
        vec![item("inherits", "unreadable", "")],
        vec![item("inherits", "missing", "")],
        vec![item("inherits", "other", "")],
    ] {
        let items: Vec<&str> = items.iter().map(String::as_str).collect();
        assert_eq!(kin(Some("[]"), "[]", Some(&side(&items))), "not_linked_not_whole", "{items:?}");
    }
    assert_eq!(kin(Some("[]"), "[]", Some(&side(&[&item("inherits", "observed", "")]))), "not_linked_not_whole");
    assert_eq!(kin(Some(&linked), "[]", Some(&side(&[&item("inherits", "observed_empty", "")]))), "not_linked_not_whole");
    assert_eq!(kin(Some(&linked), "[]", Some(&side(&[&item("inherits", "observed", r#","rows":2"#)]))), "not_linked_not_whole");
    // a link read is a link, whatever the collector's word
    let parent = format!("[{}]", link("c", "p", "1", "false"));
    assert_eq!(kin(Some(&parent), "[]", Some(&side(&[]))), "parent");
}

#[test]
fn an_option_is_read_by_the_served_readers_three_forms() {
    let opt = |options: &str| {
        let row = format!(
            "{{\"schema\":\"public\",\"relname\":\"v\",\"relkind\":\"v\",\"owner\":\"app\",\"relacl\":null,\
             \"relrowsecurity\":false,\"relforcerowsecurity\":false,\"reloptions\":{options},\"base_tables\":[]}}"
        );
        let made = made_by(RELATION, handed(&format!(r#"{{"objects":[{row}]}}"#)), Optional::NotHanded);
        let words: Vec<&str> = made[0].split(' ').collect();
        (words[9].to_string(), words[10].to_string(), words[11].to_string())
    };
    let w = |a: &str, b: &str| (a.to_string(), b.to_string(), "empty".to_string());
    assert_eq!(opt(r#"["security_invoker=1"]"#), w("set", "not_set"));
    assert_eq!(opt(r#"["security_invoker=on","security_barrier=TRUE"]"#), w("set", "set"));
    // the invoker option in another form, as the barrier option: an item names it with a value outside the three forms
    assert_eq!(opt(r#"["security_invoker=yes","security_barrier=yes"]"#), w("other_value", "other_value"));
    assert_eq!(opt(r#"["security_invoker=yes","security_barrier=false"]"#), w("other_value", "other_value"));
    assert_eq!(opt(r#"["Security_Barrier = Off"]"#), w("not_set", "other_value"));
    assert_eq!(opt(r#"["security_barrier=yes","security_barrier=on"]"#), w("not_set", "set"));
    assert_eq!(opt(r#"["security_invoker"]"#), w("not_set", "not_set"));
    assert_eq!(opt(r#"["security_barrier"]"#), w("not_set", "not_set"));
    assert_eq!(opt(r#"["security_barrierx=on"]"#), w("not_set", "not_set"));
    assert_eq!(opt(r#"[1,"security_barrier=on"]"#), w("item_not_text", "set"));
    assert_eq!(opt(r#"[1,"security_barrier=no"]"#), w("item_not_text", "other_value"));
    assert_eq!(opt("[]"), w("not_set", "not_set"));
    assert_eq!(opt("{}"), w("not_list", "not_list"));
    // the Kelvin sign lower-cases to the letter k, as in the served reader's own lower-casing
    assert_eq!(opt("[\"security_invo\u{212a}er=true\"]"), w("set", "not_set"));
}

/// A row of `objects` in the schema `schema`, named `t`, with the access list `relacl`.
fn acl(relacl: &str, schema: &str) -> String {
    format!(
        "{{\"schema\":\"{schema}\",\"relname\":\"t\",\"relkind\":\"r\",\"owner\":\"app\",\"relacl\":{relacl},\
         \"relrowsecurity\":false,\"relforcerowsecurity\":false,\"reloptions\":null,\"base_tables\":null}}"
    )
}

#[test]
fn an_access_item_is_cut_as_a_schemas_item_is() {
    let items = |rows: &str| made_by(ACL_ITEM, handed(&format!(r#"{{"objects":[{rows}]}}"#)), Optional::NotHanded);
    let words = |rows: &str| -> Vec<String> {
        made_by(RELATION, handed(&format!(r#"{{"objects":[{rows}]}}"#)), Optional::NotHanded)
            .iter()
            .map(|m| m.split(' ').nth(12).unwrap_or_default().to_string())
            .collect()
    };
    // a list read whole: the select letter and the empty grantee; a grant option is the letter still
    assert_eq!(
        items(&acl(r#"["app=arwdDxt/app","=r*/app","backup=a/app","\"PUBLIC\"=r/app"]"#, "public")),
        [
            "po.relation_acl_item 0 0 true false views_unknown",
            "po.relation_acl_item 0 1 true true views_unknown",
            "po.relation_acl_item 0 2 false false views_unknown",
            "po.relation_acl_item 0 3 true false views_unknown",
        ]
    );
    // an item cut at its equals sign, fixed text in an item's place, the word PUBLIC unquoted, an item that is no
    // text: no fact of any item of the list
    for bad in [r#"["app=r/app","backup="]"#, r#"["<withheld: structured value>"]"#, r#"["PUBLIC=r/app"]"#, "[1]", r#""x""#]
    {
        assert!(items(&acl(bad, "public")).is_empty(), "{bad}");
        assert_eq!(words(&acl(bad, "public")), [if bad == r#""x""# { "not_list" } else { "item_not_read" }]);
    }
    assert!(items(&acl("[]", "public")).is_empty());
    assert!(items(&acl("null", "public")).is_empty());
}

#[test]
fn a_row_the_item_maker_skips_has_its_own_access_word() {
    let items = |rows: &str| made_by(ACL_ITEM, handed(&format!(r#"{{"objects":[{rows}]}}"#)), Optional::NotHanded);
    let words = |rows: &str| -> Vec<String> {
        made_by(RELATION, handed(&format!(r#"{{"objects":[{rows}]}}"#)), Optional::NotHanded)
            .iter()
            .map(|m| m.split(' ').nth(12).unwrap_or_default().to_string())
            .collect()
    };
    // a relation whose schema and name another row holds too gives no item fact and says so; the row of another
    // schema is read whole
    let two = format!("{},{},{}", acl(r#"["=r/app"]"#, "public"), acl(r#"["=r/app"]"#, "public"), acl(r#"["=r/app"]"#, "s"));
    assert_eq!(items(&two), ["po.relation_acl_item 2 0 true true views_unknown"]);
    assert_eq!(words(&two), ["key_twice", "key_twice", "read_whole"]);
    // a null list on a row held twice is that row's word too: no item fact is read as no grant
    let twice_null = format!("{},{}", acl("null", "public"), acl("[]", "public"));
    assert_eq!(words(&twice_null), ["key_twice", "key_twice"]);
    // a schema or a name that is no text
    let nameless = acl(r#"["=r/app"]"#, "public").replace(r#""relname":"t""#, r#""relname":1"#);
    let schemaless = acl(r#"["=r/app"]"#, "public").replace(r#""schema":"public""#, r#""schema":null"#);
    assert!(items(&format!("{nameless},{schemaless}")).is_empty());
    assert_eq!(words(&format!("{nameless},{schemaless}")), ["name_not_text", "name_not_text"]);
    let absent = acl(r#"["=r/app"]"#, "public").replace(r#""schema":"public","#, "");
    assert_eq!(words(&absent), ["name_not_text"]);
    // the kin word of a row with no name, the links read
    let kin = made_by(RELATION, handed(&format!(r#"{{"objects":[{nameless}],"inherits":[]}}"#)), Optional::NotHanded);
    assert_eq!(kin[0].split(' ').nth(13), Some("no_name"));
}

/// A view row named `name` in `public` with the members `bases` (its `base_tables`, and `base_relations` where
/// written) and the access list null.
fn view(name: &str, kind: &str, bases: &str) -> String {
    format!(
        "{{\"schema\":\"public\",\"relname\":\"{name}\",\"relkind\":\"{kind}\",\"owner\":\"app\",\"relacl\":null,\
         \"relrowsecurity\":false,\"relforcerowsecurity\":false,\"reloptions\":null,{bases}}}"
    )
}

#[test]
fn a_views_bases_are_made_from_base_relations_before_base_tables() {
    let side = || handed(&entries(&[&item("objects", "observed", "")]));
    let snap = |rows: &str| handed(&format!(r#"{{"collection":{{"unreadable_views":[]}},"objects":[{rows}]}}"#));
    let bases = |rows: &str| made_by(BASE, snap(rows), side());
    let words = |rows: &str| -> Vec<String> {
        made_by(RELATION, snap(rows), side()).iter().map(|m| m.split(' ').nth(11).unwrap_or_default().to_string()).collect()
    };
    let t = table_row("");
    // base_relations is read where the row has it, as the served reader prefers it; base_tables else
    let both = view("v", "v", r#""base_tables":["t"],"base_relations":[{"schema":"s","relname":"t"},{"schema":"public","relname":"u"}]"#);
    let bare = view("w", "m", r#""base_tables":["t","u"]"#);
    let rows = format!("{t},{both},{bare}");
    assert_eq!(
        bases(&rows),
        [
            "po.relation_base 1 0 s t base_relations observed",
            "po.relation_base 1 1 public u base_relations observed",
            "po.relation_base 2 0 null t base_tables observed",
            "po.relation_base 2 1 null u base_tables observed",
        ]
    );
    assert_eq!(words(&rows), ["null", "listed", "listed"]);
    // base_relations empty beside base_tables listed: the served reader takes the empty list
    let empty = view("v", "v", r#""base_tables":["t"],"base_relations":[]"#);
    assert!(bases(&empty).is_empty());
    assert_eq!(words(&empty), ["empty"]);
    // base_relations not a list of schema-qualified relations: its own word, and no base made
    for bad in [
        r#""base_relations":null"#,
        r#""base_relations":{}"#,
        r#""base_relations":["t"]"#,
        r#""base_relations":[{"schema":"s"}]"#,
        r#""base_relations":[{"schema":"s","relname":1}]"#,
        r#""base_relations":[{"schema":"s","relname":"t"},7]"#,
    ] {
        let row = view("v", "v", &format!(r#""base_tables":["t"],{bad}"#));
        assert!(bases(&row).is_empty(), "{bad}");
        assert_eq!(words(&row), ["relations_not_read"], "{bad}");
    }
    // base_tables alone: each state, a base made only from a list of texts
    for (b, word) in [
        (r#""base_tables":null"#, "null"),
        (r#""base_tables":[]"#, "empty"),
        (r#""base_tables":"t""#, "not_list"),
        (r#""base_tables":["t",1]"#, "item_not_text"),
    ] {
        let row = view("v", "v", b);
        assert!(bases(&row).is_empty(), "{b}");
        assert_eq!(words(&row), [word], "{b}");
    }
    let absent = view("v", "v", r#""x":1"#);
    assert!(bases(&absent).is_empty());
    assert_eq!(words(&absent), ["absent"]);
    // on a relation that is no view neither member is read as bases
    let on = table_row(r#","base_relations":[{"schema":"s","relname":"t"}]"#).replace(r#""base_tables":null"#, r#""base_tables":["t"]"#);
    assert!(bases(&on).is_empty());
    assert_eq!(words(&on), ["on_relation"]);
    // a row that is no object, and a snapshot that gives no row, make no base
    assert!(bases(&format!("{both},7")).len() == 2);
    assert!(made_by(BASE, Optional::NotHanded, side()).is_empty());
}
