//! THE COLLECTED LINE of the check word (kernel/src/check.rs, `collected_line`): a laid profile whose every maker is
//! COLLECTED, its facts made outside the kernel by a named program and handed to `check` as one facts document with
//! `--facts-file`. The line makes no fact. It holds the handed document to the pinned folder and gives it to the same
//! eval and claims every other line ends with (check.rs `finish`), so a stack reaches the kernel as data: its kinds,
//! rules, claims table and words laid by tools/profile_folder.py, and its facts a collector's.
//!
//! THE CUT OF A COLLECTED PROFILE is the pinned table (the manifest's `table`, BUILT-MAKERS.json) in the trunk table's
//! form (kernel/src/trunk/table.rs: one object of exactly schema, note and lines, the schema that table's) whose every
//! line is `{"kind", "state": "collected", "maker": {"collector": {"name", "sha256"}}}`, exactly those keys: the name
//! a plain word (a lower-case letter, then lower-case letters and digits, hyphen-joined parts, 64 characters at most)
//! and sha256 the 64 lower-case hex digits of the collector program's bytes. The lines are one or more, each kind once,
//! in strictly ascending byte order of the kinds, and each kind is declared by the pinned vocabulary list as a kind a
//! fact-maker writes that carries no construct operand. A cut with any other line, a built or not-built line among
//! them, is refused whole: a kind the kernel itself makes is never taken from outside.
//!
//! THE FACTS DOCUMENT is held here to one thing before eval reads it: it is a JSON list (no key twice at any depth, the
//! JSON reader's own bounds) whose every item is an object whose `kind` is a kind of a collected line. A fact of any
//! other kind, an answer kind the evaluator writes among them, is refused with its place. Everything else of a fact
//! (its id, status, values against its kind's operands) is eval's to hold, as on every line.
//!
//! THE RECORD OF WHO COLLECTED is written beside the claims document as names.json: one JSON object, keys sorted, no
//! white space, one line feed: schema `assure-core.check.collected/v1`, profile (the word), facts_sha256 (the sha256 of
//! the handed document's bytes, the value eval stamps into answer.json) and collectors (each collected line's kind,
//! name and sha256, in the cut's order). A claim over collected facts rests on its collector as on a premise: that the
//! program read its inputs rightly is not established here, and the claims table says so in the line's own items.
//!
//! Each refusal of this module is one reason; the check word writes it as `facts: refused: collected: REASON`.

use crate::eval::kinds::{KindList, Writer};
use crate::json::{self, Value};

/// The one flag of a caller's file the collected line takes.
pub const FACTS_FILE: &str = "--facts-file";

/// The schema word of the record written at names.json.
pub const NAMES_SCHEMA: &str = "assure-core.check.collected/v1";

/// The longest profile word the line takes.
const WORD_BOUND: usize = 128;

/// One collected line of the pinned cut.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Collector {
    pub kind: String,
    pub name: String,
    pub sha256: String,
}

/// A profile word of the laid form: parts of a-z, 0-9 and the hyphen, each beginning with a letter or a digit,
/// joined by `/`, 128 characters at most.
pub fn profile_word(w: &str) -> bool {
    !w.is_empty()
        && w.len() <= WORD_BOUND
        && w.split('/').all(|p| {
            p.bytes().next().is_some_and(|c| c.is_ascii_lowercase() || c.is_ascii_digit())
                && p.bytes().all(|c| c.is_ascii_lowercase() || c.is_ascii_digit() || c == b'-')
        })
}

/// A collector's name: a lower-case letter, then lower-case letters and digits, parts joined by single hyphens.
fn plain_name(s: &str) -> bool {
    s.len() <= 64
        && s.split('-').enumerate().all(|(i, p)| {
            p.bytes().next().is_some_and(|c| c.is_ascii_lowercase() || (i > 0 && c.is_ascii_digit()))
                && p.bytes().all(|c| c.is_ascii_lowercase() || c.is_ascii_digit())
        })
}

fn hex64(s: &str) -> bool {
    s.len() == 64 && s.bytes().all(|c| c.is_ascii_digit() || (b'a'..=b'f').contains(&c))
}

/// The object's keys are exactly these, each once.
fn keys<'a>(v: &'a Value, want: &[&str]) -> Option<&'a [(String, Value)]> {
    match v {
        Value::Obj(m) if m.len() == want.len() && want.iter().all(|k| json::get(m, k).is_some()) => Some(m),
        _ => None,
    }
}

fn text<'a>(m: &'a [(String, Value)], k: &str) -> Option<&'a str> {
    json::get(m, k).and_then(Value::as_str)
}

/// The pinned cut read as the collected line's table, held to the vocabulary list where it was read (eval refuses a
/// list that does not pass, so a list that does not is not asked here).
pub fn table(bytes: &[u8], kinds: Option<&KindList>) -> Result<Vec<Collector>, String> {
    let doc = json::parse_unique(bytes).map_err(|e| format!("the pinned cut is not one JSON document: {}", e.reason()))?;
    let top = keys(&doc, &["schema", "note", "lines"])
        .ok_or("the pinned cut is not one object of exactly the keys schema, note, lines")?;
    if text(top, "schema") != Some(crate::trunk::table::SCHEMA) || text(top, "note").is_none() {
        return Err(format!("the pinned cut's schema is not {}, or its note no text", crate::trunk::table::SCHEMA));
    }
    let lines = match json::get(top, "lines") {
        Some(Value::Arr(a)) if !a.is_empty() => a,
        _ => return Err("the pinned cut's lines are not a list of one or more".to_string()),
    };
    let mut out: Vec<Collector> = Vec::new();
    for (n, line) in lines.iter().enumerate() {
        let bad = || format!("line {n} of the pinned cut is not a collected line of exactly kind, state and maker {{collector {{name, sha256}}}}");
        let m = keys(line, &["kind", "state", "maker"]).ok_or_else(bad)?;
        if text(m, "state") != Some("collected") {
            return Err(format!("line {n} of the pinned cut is not collected: a kind the kernel makes is not taken from outside"));
        }
        let maker = json::get(m, "maker").and_then(|v| keys(v, &["collector"])).ok_or_else(bad)?;
        let who = json::get(maker, "collector").and_then(|v| keys(v, &["name", "sha256"])).ok_or_else(bad)?;
        let (Some(kind), Some(name), Some(sha256)) = (text(m, "kind"), text(who, "name"), text(who, "sha256")) else {
            return Err(bad());
        };
        if !plain_name(name) || !hex64(sha256) {
            return Err(format!("line {n} of the pinned cut ({kind}): the collector is not a plain name and a sha256"));
        }
        if out.last().is_some_and(|c| c.kind.as_bytes() >= kind.as_bytes()) {
            return Err(format!("line {n} of the pinned cut ({kind}): the lines are not in the order of their kinds' ids"));
        }
        if let Some(list) = kinds {
            let decl = list.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == kind);
            match decl {
                None => return Err(format!("line {n} of the pinned cut ({kind}): the kind is declared by no pinned file")),
                Some(d) if d.writer != Writer::FactMaker || crate::trunk::table::carries_construct(d) => {
                    return Err(format!("line {n} of the pinned cut ({kind}): the kind is no kind a fact-maker writes"));
                }
                Some(_) => {}
            }
        }
        out.push(Collector { kind: kind.to_string(), name: name.to_string(), sha256: sha256.to_string() });
    }
    Ok(out)
}

/// Every fact of the handed document is an object of a collected kind; the rest of a fact is eval's.
pub fn facts_of_collected_kinds(facts: &[u8], collectors: &[Collector]) -> Result<(), String> {
    let doc = json::parse_unique(facts).map_err(|e| format!("the facts document is not one JSON document: {}", e.reason()))?;
    let items = match &doc {
        Value::Arr(a) => a,
        _ => return Err("the facts document is not a JSON list of facts".to_string()),
    };
    for (n, item) in items.iter().enumerate() {
        let kind = match item {
            Value::Obj(m) => text(m, "kind"),
            _ => None,
        };
        match kind {
            Some(k) if collectors.iter().any(|c| c.kind == k) => {}
            Some(k) => return Err(format!("fact {n} is of kind {k}, which no collected line of the pinned cut makes")),
            None => return Err(format!("fact {n} is not an object with a kind")),
        }
    }
    Ok(())
}

/// The record written at names.json, its bytes.
pub fn names(profile: &str, facts_sha256: &str, collectors: &[Collector]) -> Vec<u8> {
    let s = |v: &str| Value::Str(v.to_string());
    let list = collectors
        .iter()
        .map(|c| Value::Obj(vec![("kind".into(), s(&c.kind)), ("name".into(), s(&c.name)), ("sha256".into(), s(&c.sha256))]))
        .collect();
    let doc = Value::Obj(vec![
        ("collectors".into(), Value::Arr(list)),
        ("facts_sha256".into(), s(facts_sha256)),
        ("profile".into(), s(profile)),
        ("schema".into(), s(NAMES_SCHEMA)),
    ]);
    let mut bytes = json::canonical(&doc);
    bytes.push(b'\n');
    bytes
}
