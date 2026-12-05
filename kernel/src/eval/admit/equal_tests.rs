//! THE EQUALITY of the rule on a line reached past (admit.rs, `line_past`), shown over the tree's own tables: the
//! base's `not_met_where` and `line_past` are kept here, in the test alone, verbatim but for their names, as the
//! reference. Over every profile folder under kernel/profiles (a folder that holds HEAD.json), its groups joined as
//! tools/profile_folder.py's lay joins them (each group's three files in the order of the groups' names; one group's
//! files as its own bytes; of two or more, a kind kept at its first place by its id, the rules the groups' lists in
//! their order), every table of every row of O14 is read, and on EVERY ordered pair of its lines (earlier E, later
//! L) and every bound lookup b the reference's answer is held to the answer `not_met_where` gives from the two
//! lines' parts; and the reference's `line_past` to the head's, Ok or the same line and way. Each profile's counts
//! are printed with the sha256 of the canonical JSON of its joined rules and kinds, so a run can hold them to the
//! folders the tool lays.

use super::*;
use crate::eval::kinds::Entry;
use crate::eval::{rows, vocab};

const PROFILES: &str = "profiles";

fn read(path: &str) -> Vec<u8> {
    std::fs::read(path).unwrap_or_else(|e| panic!("{path}: {e}"))
}

fn obj<'a>(v: &'a Value, k: &str) -> &'a Value {
    v.get(k).unwrap_or_else(|| panic!("no member {k}"))
}

fn text(v: &Value) -> String {
    match v {
        Value::Str(s) => s.clone(),
        _ => panic!("not a text"),
    }
}

fn flag(v: &Value) -> bool {
    matches!(v, Value::Bool(true))
}

fn list(v: &Value) -> &[Value] {
    match v {
        Value::Arr(a) => a.as_slice(),
        _ => panic!("not a list"),
    }
}

/// Every profile folder's word, in the order of the words (bytes, ascending).
fn words_of(dir: &str, word: &str, out: &mut Vec<String>) {
    let here = if word.is_empty() { dir.to_string() } else { format!("{dir}/{word}") };
    if std::path::Path::new(&format!("{here}/HEAD.json")).is_file() {
        out.push(word.to_string());
        return;
    }
    let mut names: Vec<String> = std::fs::read_dir(&here).expect("a profiles folder").filter_map(|e| e.ok()).filter(|e| e.path().is_dir()).map(|e| e.file_name().to_string_lossy().to_string()).collect();
    names.sort();
    for n in names {
        words_of(dir, &if word.is_empty() { n.clone() } else { format!("{word}/{n}") }, out);
    }
}

/// The join of one kinds part over two groups or more, as the lay makes it.
fn join_kinds(word: &str, part: &str, docs: &[Value]) -> Vec<u8> {
    let made: String = word.chars().map(|c| if c.is_ascii_lowercase() || c.is_ascii_digit() { c } else { '_' }).collect::<String>() + if part == "KINDS.maker.json" { "_maker" } else { "_answers" };
    let join = |member: &str| -> Option<Value> {
        if !docs.iter().any(|d| d.get(member).is_some()) {
            return None;
        }
        let mut kept: Vec<Value> = Vec::new();
        for d in docs {
            for k in d.get(member).map(list).unwrap_or(&[]) {
                let id = text(obj(k, "id"));
                match kept.iter().find(|x| text(obj(x, "id")) == id) {
                    Some(x) => assert!(json::canonical(x) == json::canonical(k), "{word}: {id} differs across groups"),
                    None => kept.push(k.clone()),
                }
            }
        }
        Some(Value::Arr(kept))
    };
    let greatest: u64 = docs.iter().map(|d| match obj(d, "max_id_length") { Value::Int(n) => n.parse::<u64>().expect("an integer"), _ => panic!("max_id_length") }).max().expect("a group");
    let mut m: Vec<(String, Value)> = vec![
        ("schema".to_string(), obj(&docs[0], "schema").clone()),
        ("name".to_string(), Value::Str(made)),
        ("prefix".to_string(), obj(&docs[0], "prefix").clone()),
        ("lean".to_string(), Value::Str("Laid".to_string())),
        ("max_id_length".to_string(), Value::Int(greatest.to_string())),
        ("kinds".to_string(), join("kinds").expect("kinds")),
    ];
    if let Some(g) = join("gap_constructs") {
        m.push(("gap_constructs".to_string(), g));
    }
    json::ordered(&Value::Obj(m))
}

struct Laid {
    vocabulary: Vec<Entry>,
    words: Vec<Entry>,
    rules: Vec<u8>,
}

fn entry(bytes: Vec<u8>, open: bool) -> Entry {
    Entry { sha256: crate::sha256::hex(&bytes), bytes, open_to_served: open }
}

fn lay(word: &str) -> Laid {
    let folder = format!("{PROFILES}/{word}");
    let head: Value = json::parse(&read(&format!("{folder}/HEAD.json"))).expect("HEAD.json");
    let mut groups: Vec<String> = std::fs::read_dir(&folder).expect("the folder").filter_map(|e| e.ok()).filter(|e| e.path().is_dir()).map(|e| e.file_name().to_string_lossy().to_string()).collect();
    groups.sort();
    // a tree path of the head's vocabulary is read from the crate's own folder (every one is under kernel/)
    let in_crate = |p: String| -> String { p.strip_prefix("kernel/").unwrap_or_else(|| panic!("{word}: {p} is not under kernel/")).to_string() };
    let mut vocabulary: Vec<Entry> = list(obj(&head, "tree_vocabulary")).iter().map(|e| entry(read(&in_crate(text(obj(e, "path")))), flag(obj(e, "open")))).collect();
    let gv = obj(&head, "group_vocabulary");
    for part in ["KINDS.maker.json", "KINDS.answers.json"] {
        let own: Vec<Vec<u8>> = groups.iter().map(|g| read(&format!("{folder}/{g}/{part}"))).collect();
        let bytes = if own.len() == 1 { own[0].clone() } else { join_kinds(word, part, &own.iter().map(|b| json::parse(b).expect("a kinds file")).collect::<Vec<_>>()) };
        vocabulary.push(entry(bytes, flag(obj(obj(gv, part), "open"))));
    }
    let own: Vec<Vec<u8>> = groups.iter().map(|g| read(&format!("{folder}/{g}/RULES.json"))).collect();
    let rules = if own.len() == 1 {
        own[0].clone()
    } else {
        json::ordered(&Value::Arr(own.iter().flat_map(|b| list(&json::parse(b).expect("a rules file")).to_vec()).collect()))
    };
    let wpath = format!("{folder}/WORDS.json");
    let words = if std::path::Path::new(&wpath).is_file() { vec![entry(read(&wpath), true)] } else { Vec::new() };
    Laid { vocabulary, words, rules }
}

fn canon_sha(bytes: &[u8]) -> String {
    crate::sha256::hex(&json::canonical(&json::parse(bytes).expect("JSON")))
}

#[test]
fn line_past_equal_over_every_profile() {
    let mut profiles: Vec<String> = Vec::new();
    words_of(PROFILES, "", &mut profiles);
    assert!(!profiles.is_empty(), "no profile folder");
    let (mut all_tables, mut all_lines, mut all_pairs) = (0u64, 0u64, 0u64);
    for word in &profiles {
        let laid = lay(word);
        let kinds: KindList = match crate::eval::kinds::check(&laid.vocabulary) {
            Ok(k) => k,
            Err(r) => panic!("{word}: kinds refused: {}", r.line()),
        };
        let mut files: Vec<Words> = Vec::new();
        for e in &laid.words {
            match super::super::words::read(e, &kinds) {
                Ok(w) => files.push(w),
                Err(r) => panic!("{word}: words refused: {}", r.line()),
            }
        }
        let v = vocab::Vocab::load(&kinds);
        let rows: Vec<Row> = match rows::read(&v, &laid.rules) {
            Ok(r) => r,
            Err(r) => panic!("{word}: rows refused: {}", r.line()),
        };
        let (mut tables, mut lines, mut pairs, mut bound_tables, mut refused) = (0u64, 0u64, 0u64, 0u64, 0u64);
        for r in rows.iter().filter(|r| r.operation == "O14") {
            let words: &Words = listing(&files, &r.emit).unwrap_or_else(|| panic!("{word}: {} listed by no words file", r.rule_id));
            let f: Form = match read_form(r) {
                Ok(f) => f,
                Err(e) => panic!("{word}: {}: {}", r.rule_id, e.line()),
            };
            let rel: &KindDecl = decl_of(&kinds, &f.kind).unwrap_or_else(|| panic!("{word}: {} reads no declared kind", r.rule_id)).0;
            let t = &f.table.rows;
            tables += 1;
            lines += t.len() as u64;
            let bs: Vec<Bound> = bound(&kinds, rel);
            if !bs.is_empty() {
                bound_tables += 1;
            }
            let one: Vec<Vec<bool>> = one_fact_pairs(&kinds, rel);
            let parts: Vec<Parts> = t.iter().map(|l| parts_of(rel, l)).collect();
            for b in &bs {
                for i in 0..t.len() {
                    for e in 0..i {
                        let want = base_not_met_where(&kinds, rel, b, &t[e], &t[i]);
                        let got = not_met_where(rel, &one, b, &parts[e], &parts[i]);
                        assert_eq!(want, got, "{word}: {}: lookup {}: pair ({e}, {i})", r.rule_id, b.m.name);
                        pairs += 1;
                    }
                }
            }
            let want = base_line_past(&kinds, words, rel, &f.table);
            let got = line_past(&kinds, words, rel, &f.table);
            assert_eq!(want, got, "{word}: {}: line_past", r.rule_id);
            if got.is_err() {
                refused += 1;
            }
        }
        let rules_sha = canon_sha(&laid.rules);
        let maker_sha = canon_sha(&laid.vocabulary[laid.vocabulary.len() - 2].bytes);
        let answers_sha = canon_sha(&laid.vocabulary[laid.vocabulary.len() - 1].bytes);
        println!("EQUAL profile={word} tables={tables} bound_tables={bound_tables} lines={lines} pairs={pairs} refused={refused} rules_canon={rules_sha} maker_canon={maker_sha} answers_canon={answers_sha}");
        all_tables += tables;
        all_lines += lines;
        all_pairs += pairs;
    }
    println!("EQUAL all profiles={} tables={all_tables} lines={all_lines} pairs={all_pairs}", profiles.len());
}

// the base's not_met_where, verbatim but for its name
fn base_not_met_where(kinds: &KindList, rel: &KindDecl, b: &Bound, e: &PrecedenceRow, l: &PrecedenceRow) -> bool {
    let filled = |n: &str| {
        (rel.writer == Writer::FactMaker && rel.operands.iter().any(|o| o.name == n && o.copy_of.is_none()))
            || rel.lookups.iter().any(|k| k.name == n && matches!(k.way, Way::Copy { .. }))
    };
    let two_literals = e.when.iter().any(|p| {
        p.kind == PredicateKind::Literal
            && filled(&p.field.name)
            && l.when.iter().any(|q| q.kind == PredicateKind::Literal && q.field.name == p.field.name && q.value != p.value)
    });
    let other_member = rel.lookups.iter().filter(|k| k.way == Way::Member && k.name != b.m.name).any(|k| {
        l.when.iter().any(|q| at_word(q, k, &k.some)) && e.when.iter().any(|p| at_word(p, k, &k.none))
    });
    let at_some = |t: &PrecedenceRow, k: &Member| k.way == Way::Member && t.when.iter().any(|p| at_word(p, k, &k.some));
    let same_fact = rel.lookups.iter().filter(|m| at_some(e, m)).any(|m| {
        rel.lookups.iter().filter(|m2| at_some(l, m2) && m2.in_kind == m.in_kind).any(|m2| one_fact(kinds, m, m2))
    });
    two_literals || other_member || same_fact
}

// the base's line_past, verbatim but for its name, its call of the base's not_met_where and the path of NO_CASE (one module down)
fn base_line_past(kinds: &KindList, words: &Words, rel: &KindDecl, table: &PrecedenceTable) -> Result<(), (usize, AdmitWay)> {
    let bs: Vec<Bound> = bound(kinds, rel);
    for (i, l) in table.rows.iter().enumerate() {
        let w: &str = l.reason_ref.as_deref().unwrap_or("");
        let binds: bool = match &words.readings {
            Some(_) => matches!(words.reading(w), Some(Reading::Holds | Reading::Disproven | Reading::None)),
            None => w == "holds" || w == crate::eval::words::NO_CASE,
        };
        if !binds {
            continue;
        }
        for b in &bs {
            let earlier: Vec<&PrecedenceRow> = table.rows[..i].iter().filter(|e| e.when.iter().any(|p| tests_bound(rel, b, p))).collect();
            if earlier.is_empty() {
                continue;
            }
            let a = l.when.iter().any(|q| q.kind == PredicateKind::Literal && q.field.name == b.operand && q.value == b.word);
            let tb = if b.copy { l.when.iter().any(|q| tests_bound(rel, b, q)) } else { l.when.iter().any(|q| at_word(q, b.m, &b.m.some)) };
            let d = words.readings.is_some() && table.rows[..i].iter().any(|g| guard(rel, words, g, &b.operand, &b.word));
            if a || tb || d {
                continue;
            }
            if earlier.iter().all(|e| base_not_met_where(kinds, rel, b, e, l) || e.reason_ref == l.reason_ref) {
                continue;
            }
            let way = if b.copy { AdmitWay::LinePastCopy } else { AdmitWay::LinePastMember };
            return Err((i, way));
        }
    }
    Ok(())
}
