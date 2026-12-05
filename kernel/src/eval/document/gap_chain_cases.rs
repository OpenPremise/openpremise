//! Admission cases run through the same byte-level evaluator as the `eval` entry.

use super::{run, Entry};
use crate::eval::{kinds, values};
use crate::json::{self, Value};
use crate::sha256;

const SYN_KINDS: &[u8] = include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/vocab/SYN-KINDS.json"));
const TRUNK_KINDS: &[u8] = include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/cases/eval-gap/TRUNK-KINDS.json"));

const BASE_KIND: &str = "gc.base";
const ITEM_KIND: &str = "gc.item";
const ITEM_ID: &str = "gc.item:one";
const FIRST_GAP: &str = "syn.gap:first";
const SECOND_GAP: &str = "syn.gap:second";
const THIRD_GAP: &str = "syn.gap:third";

const CASE_KINDS: &[u8] = br#"{
 "schema":"assure-core.vocab.kind-file/v1","name":"gap_case_kinds",
 "prefix":"gc","lean":"GapCaseKinds","max_id_length":64,
 "kinds":[
  {"id":"gc.base","lean":"gcBase","writer":"fact_maker","operands":[]},
  {"id":"gc.item","lean":"gcItem","writer":"fact_maker","operands":[
   {"name":"name","type":"string","nullable":false,"sort":"identity"},
   {"name":"tag","type":"string","nullable":true,"sort":"identity"}]}],
 "gap_constructs":[
  {"id":"gc.c_file","work":["reader_construct"],"kinds":["gc.base"],"extents":["file"]},
  {"id":"gc.c_item_file","work":["reader_construct"],"kinds":["gc.item"],"extents":["file"]},
  {"id":"gc.c_base_fact","work":["reader_construct"],"kinds":["gc.base"],"extents":["fact"]},
  {"id":"gc.c_item_fact","work":["reader_construct"],"kinds":["gc.item"],"extents":["fact"]},
  {"id":"gc.c_both","work":["reader_construct"],"kinds":["gc.base","gc.item"],"extents":["file","fact"]}]
}"#;

const ANSWER_KINDS: &[u8] = br#"{
 "schema":"assure-core.vocab.kind-file/v1","name":"gap_case_answers",
 "prefix":"gca","lean":"GapCaseAnswers","max_id_length":107,
 "kinds":[
  {"id":"gca.by_name","lean":"gcaByName","writer":"evaluator","operands":[
   {"name":"name","type":"string","nullable":true,"sort":"identity"},
   {"name":"obligation","type":"string","nullable":false,"sort":"identity","words":["GC-1","GC-2"]},
   {"name":"word","type":"string","nullable":true,"sort":"value","words":["holds","fails","not_observed","no_case"]},
   {"name":"missing","type":"string","nullable":true,"sort":"note"}]},
  {"id":"gca.by_tag","lean":"gcaByTag","writer":"evaluator","operands":[
   {"name":"tag","type":"string","nullable":true,"sort":"identity"},
   {"name":"obligation","type":"string","nullable":false,"sort":"identity","words":["GC-1"]},
   {"name":"word","type":"string","nullable":true,"sort":"value","words":["holds","fails","not_observed","no_case"]},
   {"name":"missing","type":"string","nullable":true,"sort":"note"}]}]
}"#;

const CASE_WORDS: &[u8] = br#"{
 "schema":"assure-core.vocab.words-file/v1",
 "answer_kinds":[
  {"kind":"gca.by_name","stamp":[{"field":"obligation","literals":["GC-1","GC-2"]}]},
  {"kind":"gca.by_tag","stamp":[{"field":"obligation","literals":["GC-1"]}]}],
 "count_kinds":[],
 "words":["holds","fails","not_observed","no_case"],
 "readings":[{"word":"holds","reading":"holds"},{"word":"fails","reading":"disproven"},
             {"word":"not_observed","reading":"not_established"},{"word":"no_case","reading":"none"}],
 "order":["fails","not_observed","holds","no_case"]
}"#;

fn entry(bytes: &[u8]) -> Entry {
    Entry { bytes: bytes.to_vec(), sha256: sha256::hex(bytes), open_to_served: true }
}

fn fact(id: &str, kind: &str, values: &str) -> String {
    format!(
        r#"{{"id":"{id}","kind":"{kind}","status":"known","reason":null,"certificate":null,
             "evidence":[],"producer":"plant","values":{values}}}"#,
    )
}

fn quoted(text: Option<&str>) -> String {
    text.map_or_else(|| "null".to_string(), |s| format!("\"{s}\""))
}

fn gap(id: &str, construct: &str, kind: &str, extent: &str, withheld: Option<&str>, ground: Option<&str>) -> String {
    let ground_kind = quoted(ground.map(|_| "syn.gap"));
    let ground = quoted(ground);
    let withheld = quoted(withheld);
    let values = format!(
        r#"{{"path":null,"node":null,"line":null,"col":null,"end_line":null,"end_col":null,
             "construct":"{construct}","withholds_kind":"{kind}","extent":"{extent}",
             "withholds_path":null,"withholds_scope":null,"origin_scope":null,"withholds_name":null,
             "withholds_fact":{withheld},"withholds_field":null,"cap":null,
             "met_by_kind":{ground_kind},"met_by":{ground},"gap_reason":"unread","index":0,"language":"no_language"}}"#,
    );
    fact(id, "syn.gap", &values)
}

fn row(rule: &str, key: &str, emit: &str, source_order: usize, obligation: &str) -> String {
    format!(
        r#"{{"rule_id":"{rule}","profile":"gap-cases","schema_version":1,"phase":"parse_binding",
          "priority":0,"source_order":{source_order},"input_kind":["gc.item"],
          "bindings":[{{"name":"over","fact_kind":"gc.item","key":"id"}}],"selector":[],"operation":"O14",
          "parameters":{{"relation":{{"facts":"over","order":"source"}},
            "keys":[{{"field":{{"name":"{key}"}},"key_type":"string"}}],
            "table":{{"rows":[
              {{"rank":1,"when":[{{"kind":"literal","field":{{"name":"tag"}},"value":"marked"}}],
               "outcome":"selection","reason_ref":"holds"}},
              {{"rank":2,"when":[],"outcome":"selection","reason_ref":"not_observed"}}]}},
            "stamp":{{"entries":[{{"out":{{"name":"obligation"}},"from_field":null,"literal":"{obligation}"}}]}},
            "expects":[]}},
          "domain":null,"cap":64,"coverage_required":false,"question":"other","unknown":"unread",
          "refusal":null,"scope":"scoped","emit":"{emit}","evidence":[],"order":[],"literal_refs":[],"policy_refs":[]}}"#,
    )
}

fn run_case(facts: &[String], rules: &[String]) -> Result<Vec<u8>, String> {
    let vocabulary = [entry(SYN_KINDS), entry(CASE_KINDS), entry(ANSWER_KINDS), entry(TRUNK_KINDS)];
    let rules = format!("[{}]", rules.join(","));
    let facts = format!("[{}]", facts.join(","));
    run(&vocabulary, &[entry(CASE_WORDS)], true, rules.as_bytes(), facts.as_bytes())
}

fn array<'a>(document: &'a Value, name: &str) -> &'a [Value] {
    match document.get(name) {
        Some(Value::Arr(items)) => items,
        other => panic!("expected {name} array, found {other:?}"),
    }
}

fn readings(bytes: &[u8]) -> Vec<(String, String, Option<String>)> {
    let document = json::parse_unique(bytes).unwrap();
    array(&document, "readings")
        .iter()
        .map(|reading| {
            let text = |field| reading.get(field).and_then(Value::as_str).map(str::to_string);
            (text("rule_id").unwrap(), text("status").unwrap(), text("reason"))
        })
        .collect()
}

fn refusal(place: usize, reason: &str) -> String {
    format!("eval: refused: fact {place}: {reason}")
}

#[test]
fn eval_gap_chain_admission() {
    let item = fact(ITEM_ID, ITEM_KIND, r#"{"name":"one","tag":null}"#);
    let by_name = row("by_name", "name", "gca.by_name", 0, "GC-1");
    let by_tag = row("by_tag", "tag", "gca.by_tag", 1, "GC-1");
    let mixed = [by_name.clone(), by_tag];
    let unmixed = [by_name];
    let self_gap = |c, extent| gap(FIRST_GAP, c, ITEM_KIND, extent, Some(ITEM_ID), Some(FIRST_GAP));
    let root = |c, kind, extent| gap(FIRST_GAP, c, kind, extent, None, None);
    let child = |c, extent| gap(SECOND_GAP, c, ITEM_KIND, extent, Some(ITEM_ID), Some(FIRST_GAP));
    let undeclared = "the gap's construct gc.c_undeclared is declared by no handed file";
    let item_file_extent = "the gap's extent fact is not an extent of construct gc.c_item_file";
    let file_kind = "the gap's withheld kind gc.item is not in the kinds of construct gc.c_file";
    let fact_kind = "the gap's withheld kind gc.item is not in the kinds of construct gc.c_base_fact";
    let cycle = "the gap's ground chain does not end in a gap with no same-kind ground";
    let cases = [
        ("D1", vec![self_gap("gc.c_undeclared", "fact")], &mixed[..], refusal(0, undeclared)),
        ("D2", vec![self_gap("gc.c_item_file", "fact")], &mixed[..], refusal(0, item_file_extent)),
        ("D3", vec![
            gap(FIRST_GAP, "gc.c_item_fact", ITEM_KIND, "fact", Some(ITEM_ID), Some(SECOND_GAP)),
            gap(SECOND_GAP, "gc.c_item_fact", ITEM_KIND, "fact", Some(ITEM_ID), Some(FIRST_GAP)),
        ], &mixed[..], refusal(0, cycle)),
        ("D4 mixed", vec![root("gc.c_file", BASE_KIND, "file"), child("gc.c_file", "fact")],
            &mixed[..], refusal(1, file_kind)),
        ("D5 mixed", vec![root("gc.c_base_fact", BASE_KIND, "fact"), child("gc.c_base_fact", "fact")],
            &mixed[..], refusal(1, fact_kind)),
        ("D5 unmixed", vec![root("gc.c_base_fact", BASE_KIND, "fact"), child("gc.c_base_fact", "fact")],
            &unmixed[..], refusal(1, fact_kind)),
        ("D0b", vec![root("gc.c_undeclared", ITEM_KIND, "fact")], &mixed[..], refusal(0, undeclared)),
        ("D2u", vec![root("gc.c_item_file", ITEM_KIND, "fact")], &mixed[..], refusal(0, item_file_extent)),
        ("D4u", vec![root("gc.c_file", BASE_KIND, "file"),
            gap(SECOND_GAP, "gc.c_file", ITEM_KIND, "fact", Some(ITEM_ID), None)], &mixed[..], refusal(1, file_kind)),
        ("direct undeclared construct", vec![root("gc.c_undeclared", BASE_KIND, "file")], &mixed[..], refusal(0, undeclared)),
        ("direct undeclared kind", vec![root("gc.c_base_fact", ITEM_KIND, "fact")], &mixed[..], refusal(0, fact_kind)),
        ("direct undeclared extent", vec![root("gc.c_item_file", ITEM_KIND, "fact")], &unmixed[..], refusal(0, item_file_extent)),
        ("chained undeclared extent", vec![root("gc.c_item_file", ITEM_KIND, "file"), child("gc.c_item_file", "fact")],
            &mixed[..], refusal(1, item_file_extent)),
    ];

    let mut mismatches = Vec::new();
    for (name, mut facts, rules, expected) in cases {
        facts.push(item.clone());
        let observed = match run_case(&facts, rules) {
            Ok(bytes) => format!("admitted {:?}", readings(&bytes)),
            Err(line) => line,
        };
        println!("{name} {observed}");
        if observed != expected {
            mismatches.push(format!("{name}: expected {expected}, observed {observed}"));
        }
    }
    assert!(mismatches.is_empty(), "{}", mismatches.join("\n"));
}

#[test]
fn eval_gap_chain_green_controls() {
    let item = fact(ITEM_ID, ITEM_KIND, r#"{"name":"one","tag":null}"#);
    let by_name = row("by_name", "name", "gca.by_name", 0, "GC-1");
    let by_tag = row("by_tag", "tag", "gca.by_tag", 1, "GC-1");
    let rules = [by_name, by_tag];
    let null_key = [
        gap(FIRST_GAP, "gc.c_item_fact", ITEM_KIND, "fact", Some(ITEM_ID), None),
        item.clone(),
    ];
    let derived = [
        gap(THIRD_GAP, "gc.c_both", ITEM_KIND, "fact", Some(ITEM_ID), Some(SECOND_GAP)),
        gap(SECOND_GAP, "gc.c_both", BASE_KIND, "file", Some("gc.base:one"), Some(FIRST_GAP)),
        item.clone(),
        gap(FIRST_GAP, "gc.c_both", BASE_KIND, "file", None, None),
        fact("gc.base:one", BASE_KIND, "{}"),
    ];
    let expected = vec![
        ("by_name".into(), "produced".into(), None),
        ("by_tag".into(), "uncertain".into(), Some("gc.c_item_fact".into())),
    ];
    let actual = readings(&run_case(&null_key, &rules).unwrap());
    println!("null-key plain gap admitted {actual:?}");
    assert_eq!(actual, expected);

    let actual = readings(&run_case(&derived, &rules).unwrap());
    println!("derived-kind forward chain admitted {actual:?}");
    assert_eq!(actual, vec![
        ("by_name".into(), "produced".into(), None),
        ("by_tag".into(), "uncertain".into(), Some("gc.c_both".into())),
    ]);

    let every = [
        gap(SECOND_GAP, "trunk.unit_not_built", ITEM_KIND, "input", Some(ITEM_ID), Some(FIRST_GAP)),
        gap(FIRST_GAP, "trunk.unit_not_built", BASE_KIND, "input", None, None),
        item,
    ];
    let actual = readings(&run_case(&every, &rules).unwrap());
    println!("every-kind forward chain admitted {actual:?}");
    assert_eq!(actual, vec![
        ("by_name".into(), "uncertain".into(), Some("trunk.unit_not_built".into())),
        ("by_tag".into(), "uncertain".into(), Some("trunk.unit_not_built".into())),
    ]);
}

#[test]
fn eval_gap_chain_failure_ordering() {
    let child = gap(SECOND_GAP, "gc.c_item_fact", ITEM_KIND, "fact", Some(ITEM_ID), Some(FIRST_GAP));
    let root = gap(FIRST_GAP, "gc.c_item_fact", ITEM_KIND, "fact", None, None);
    let other = gap(FIRST_GAP, "gc.c_item_file", ITEM_KIND, "file", None, None);
    let no_target = gap(SECOND_GAP, "gc.c_item_fact", ITEM_KIND, "fact", None, Some(FIRST_GAP));
    let null_error = "the gap's ground is a gap and its reference to the withheld fact is null";
    let absent_error = "the gap's ground names a gap that is not in the document";
    let mismatch_error = "the gap's construct gc.c_item_fact is not the construct of the gap it names (fact 1)";
    let cases = [
        ("first same-kind parent retained", vec![child.clone(), root.clone(), other.clone()],
            refusal(2, "its id is the id of fact 1")),
        ("first same-kind parent disagrees", vec![child.clone(), other.clone(), root.clone()],
            refusal(0, mismatch_error)),
        ("missing parent wins over null", vec![no_target.clone()], refusal(0, absent_error)),
        ("parent construct wins over null", vec![no_target.clone(), other], refusal(0, mismatch_error)),
        ("explicit null target", vec![no_target, root.clone()], refusal(0, null_error)),
        ("missing target operand",
            vec![child.replace(&format!(r#""withholds_fact":"{ITEM_ID}","#), ""), root.clone()],
            refusal(0, "its values lack an operand its kind declares")),
        ("nontext target operand",
            vec![child.replace(&format!(r#""withholds_fact":"{ITEM_ID}""#), r#""withholds_fact":true"#), root],
            refusal(0, "operand 13: not of its declared type")),
    ];
    for (name, facts, expected) in cases {
        let actual = run_case(&facts, &[]).unwrap_err();
        println!("{name} {actual}");
        assert_eq!(actual, expected, "{name}");
    }
}

fn answer_words(bytes: &[u8], answer_kind: &str) -> Vec<(String, String)> {
    let document = json::parse_unique(bytes).unwrap();
    array(&document, "facts")
        .iter()
        .filter(|f| f.get("kind").and_then(Value::as_str) == Some(answer_kind))
        .filter_map(|f| {
            let values = f.get("values")?;
            let obligation = values.get("obligation")?.as_str()?;
            let word = values.get("word")?.as_str()?;
            Some((obligation.to_string(), word.to_string()))
        })
        .collect()
}

#[test]
fn eval_gap_chain_equal_row_shapes_and_post_fill() {
    let rules = [
        row("by_name_first", "name", "gca.by_name", 0, "GC-1"),
        row("by_name_second", "name", "gca.by_name", 1, "GC-2"),
    ];
    let item = fact(ITEM_ID, ITEM_KIND, r#"{"name":"one","tag":"marked"}"#);
    let bytes = run_case(&[item], &rules).unwrap();
    let actual = answer_words(&bytes, "gca.by_name");
    println!("equal row shapes admitted {actual:?}");
    assert_eq!(actual, vec![("GC-1".into(), "holds".into()), ("GC-2".into(), "holds".into())]);

    let kinds = [
        entry(include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/cases/copy-rows/KINDS-FACTS-COPY-TESTED.json"))),
        entry(include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/cases/copy-rows/KINDS-ANSWERS.json"))),
    ];
    let words = [entry(include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/cases/copy-rows/WORDS.json")))];
    let rules = include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/cases/copy-rows/RULES-COPY-TESTED.json"));
    let facts = include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/cases/copy-rows/FACTS-COPY-TESTED.json"));
    let bytes = run(&kinds, &words, true, rules, facts).unwrap();
    let actual = answer_words(&bytes, "pxa.obligation");
    println!("post-fill fold admitted {actual:?}");
    assert_eq!(actual, vec![("CP".into(), "fails".into())]);
}

#[test]
fn eval_gap_chain_landed_maker_gaps() {
    let vocabulary = [entry(SYN_KINDS), entry(include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/vocab/PYSYN-KINDS.json")))];
    let kinds = kinds::check(&vocabulary).unwrap_or_else(|refusal| panic!("{}", refusal.line()));
    let (gap_kind, _) = values::decl_of(&kinds, "syn.gap").unwrap();
    // The landed maker print sorts operands by name. Restore the declared operand order for eval.
    let document = json::parse_unique(include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/cases/release-stores/u-sys-path/FACTS.json"))).unwrap();
    let Value::Arr(facts) = document else { panic!("expected a maker facts list"); };
    let maker_gap = |id: &str| {
        let written = facts.iter().find(|fact| fact.get("id").and_then(Value::as_str) == Some(id)).unwrap();
        let Value::Obj(mut fields) = written.clone() else { panic!("expected a maker gap"); };
        let (_, operands) = fields.iter_mut().find(|(key, _)| key == "values").unwrap();
        let order = gap_kind.operands.iter().map(|o| (o.name.clone(), operands.get(&o.name).unwrap().clone())).collect();
        *operands = Value::Obj(order);
        Value::Obj(fields)
    };

    let root = maker_gap("syn.gap:input:0");
    let mut child = maker_gap("syn.gap:fact:1");
    let plain = maker_gap("syn.gap:fact:6");
    assert!(matches!(plain.get("values").unwrap().get("met_by"), Some(Value::Null)));
    let check = |label, facts| {
        let bytes = json::ordered(&Value::Arr(facts));
        let result = run(&vocabulary, &[], false, b"[]", &bytes);
        println!("{label} {}", result.as_ref().map_or_else(String::as_str, |_| "admitted"));
        assert!(result.is_ok(), "{result:?}");
    };
    check("landed maker gaps", vec![root.clone(), child.clone(), plain.clone()]);

    // The landed child has its ground kind, but no ground ID. Link it to the written root as a derived-kind control.
    let Value::Obj(fields) = &mut child else { panic!("expected derived gap"); };
    let (_, Value::Obj(operands)) = fields.iter_mut().find(|(key, _)| key == "values").unwrap()
    else { panic!("expected derived gap operands"); };
    let (_, ground) = operands.iter_mut().find(|(key, _)| key == "met_by").unwrap();
    *ground = Value::Str("syn.gap:input:0".into());
    check("derived chain under landed construct", vec![child, root, plain]);
}
