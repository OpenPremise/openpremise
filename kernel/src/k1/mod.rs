//! K1, the kernel's first entry (K1-CLI.md): the old core's FastAPI ingest and parse, the parsed trees and the source
//! span hashes, from a tools/py_ast_snapshot.py document and the input's declaration bytes. The input triple is
//! oracle/projections/k1.py:81-88 fixture_triple: files = every snapshot entry but declaration.json, the declaration
//! the parsed --declaration bytes, every file listed with the regular mode and the stored declaration digest the sha256
//! of those bytes. Nothing past parse.

pub mod ingest;
pub mod inventory;
pub mod outcomes;
pub mod parse;
pub mod pins;
pub mod pyrepr;
pub mod refusals;
pub mod spans;

use std::collections::BTreeMap;

use crate::json::{self, Value};
use crate::{base64, sha256};

const SNAPSHOT_SCHEMA: &str = "assure.py-ast-snapshot/v1";
/// The snapshot's next schema word, under which each file's entry carries its one outcome.
pub(crate) const NEXT_SCHEMA: &str = "assure.py-ast-snapshot/v2";

/// A setup error, an input outside K1's subset or a blocked branch: exit 2 with this one stderr line, which names the
/// document and the reason only (never an input byte, a path from the input or a value).
pub struct Fail(pub String);

impl Fail {
    pub fn setup(doc: &str, reason: &str) -> Fail {
        Fail(format!("k1: {doc}: {reason}"))
    }

    /// repr() of a value holding a character above U+007F (pipeline.py:72, :74, :85): outside K1's subset.
    pub fn non_ascii_repr() -> Fail {
        Fail::setup("declaration", "python repr of a non-ASCII value is outside the K1 subset")
    }

    /// str() of a truthy non-string looked up as a path (pipeline.py:148, :865).
    pub fn blocked_str() -> Fail {
        Fail::setup("declaration", "python str of a truthy non-string path is not implemented (blocked)")
    }

    /// str() of a truthy mode that is not a string or integer (pipeline.py:105): the old core would read its str()
    /// spelling (str(True), str([..])). A named EXPECTED-RED divergence (K1-DESIGN-r2 5.5, D2).
    pub fn blocked_mode() -> Fail {
        Fail::setup("repository", "a mode the old core reads by its str() (blocked)")
    }
}

/// One snapshot entry: the file's bytes and, for a .py file that decodes as UTF-8, its tree or its parse error.
/// Under the next schema word, `outcome` is the entry's outcome where it has one, and `capped` holds a cap's word
/// for an entry whose bytes were not read (its `data` then empty and never read).
pub struct Source {
    pub data: Vec<u8>,
    pub tree: Option<Value>,
    pub error: Option<Value>,
    pub outcome: Option<Outcome>,
    pub capped: Option<String>,
}

/// An entry's outcome under the next schema word: its word, and the line a failure sorts and gaps at (the outcome's
/// line, 1 where that is null or 0).
pub struct Outcome {
    pub word: String,
    pub line: i64,
}

/// A plain JSON integer of zero or more, as i64.
fn count_of(v: &Value) -> Option<i64> {
    match v {
        Value::Int(s) if !s.starts_with('-') => s.parse::<i64>().ok(),
        _ => None,
    }
}

/// The outcome object of exactly `word`, `line`, `col` and `warnings`, held to its form; None outside it.
fn outcome_of(v: &Value, lists: &outcomes::Lists) -> Option<Outcome> {
    let m = match v {
        Value::Obj(m) if m.len() == 4 => m,
        _ => return None,
    };
    let word = json::get(m, "word").and_then(Value::as_str).filter(|w| lists.admits(w))?;
    let line = match json::get(m, "line")? {
        Value::Null => 1,
        l => count_of(l).map(|n| if n == 0 { 1 } else { n })?,
    };
    match json::get(m, "col")? {
        Value::Null => {}
        c => {
            count_of(c)?;
        }
    }
    count_of(json::get(m, "warnings")?)?;
    Some(Outcome { word: word.to_string(), line })
}

/// The bytes of an entry under the next schema word, by its outcome word's form; the content as today where the
/// form holds it.
fn held_entry(
    path: &str,
    outcome: Option<&Outcome>,
    has: (bool, bool, bool),
    lists: &outcomes::Lists,
) -> Result<Option<String>, Fail> {
    let (tree, error, content) = has;
    let disagree = || Fail::setup("snapshot", "an entry's members disagree with its outcome word (a corrupt snapshot)");
    let o = match outcome {
        Some(o) => o,
        None if path.ends_with(".py") => {
            return Err(Fail::setup("snapshot", "a .py entry without its outcome (a corrupt snapshot)"));
        }
        None => return Ok(None),
    };
    let form = lists.form(&o.word).ok_or_else(disagree)?;
    if !path.ends_with(".py") && form != outcomes::Form::Capped {
        return Err(disagree());
    }
    let fits = match form {
        outcomes::Form::Capped => !tree && !error && !content,
        outcomes::Form::Bytes => !tree && !error && content,
        outcomes::Form::Error => !tree && error && content,
        outcomes::Form::Tree => tree && !error && content,
    };
    if !fits {
        return Err(disagree());
    }
    Ok(if form == outcomes::Form::Capped { Some(o.word.clone()) } else { None })
}

/// The snapshot's `python` is exactly the CPython release tools/py_ast_snapshot.py pins (its PINNED): "3.14.8".
/// A snapshot from any other release is not the parser the premises and plants were checked against, so it is refused.
fn python_pinned(v: &str) -> bool {
    v == "3.14.8"
}

fn read_snapshot(doc: Value) -> Result<(BTreeMap<String, Source>, String), Fail> {
    let top = match doc {
        Value::Obj(m) => m,
        _ => return Err(Fail::setup("snapshot", "not a JSON object")),
    };
    let mut schema_ok = false;
    let mut next = false;
    let mut path_form = None;
    let mut python_ok = false;
    // the snapshot's Python major.minor, for the pin `want` (:880); python_pinned keeps it at "3.14"
    let mut version = String::new();
    let mut entries = None;
    for (k, v) in top {
        match k.as_str() {
            "schema" => {
                next = v.as_str() == Some(NEXT_SCHEMA);
                schema_ok = v.as_str() == Some(SNAPSHOT_SCHEMA) || next;
            }
            "files_path_form" => path_form = Some(v),
            "python" => {
                if let Some(s) = v.as_str() {
                    python_ok = python_pinned(s);
                    let mut parts = s.split('.');
                    version = format!("{}.{}", parts.next().unwrap_or(""), parts.next().unwrap_or(""));
                }
            }
            "files" => entries = Some(v),
            _ => {}
        }
    }
    if !schema_ok {
        return Err(Fail::setup("snapshot", "schema is not assure.py-ast-snapshot/v1"));
    }
    if !python_ok {
        return Err(Fail::setup("snapshot", "python is not 3.14"));
    }
    let entries = match entries {
        Some(Value::Obj(m)) => m,
        _ => return Err(Fail::setup("snapshot", "no files object")),
    };
    if next {
        match path_form {
            Some(Value::Arr(a)) if a.is_empty() => {}
            Some(Value::Arr(_)) => return Err(Fail::setup("snapshot", "a file whose name is not UTF-8 is outside the K1 subset")),
            _ => return Err(Fail::setup("snapshot", "no files_path_form list (a malformed snapshot)")),
        }
    }
    let lists = outcomes::Lists::load();
    let mut files = BTreeMap::new();
    for (path, entry) in entries {
        if path == "declaration.json" {
            continue;
        }
        let fields = match entry {
            Value::Obj(m) => m,
            _ => return Err(Fail::setup("snapshot", "a files entry that is not an object")),
        };
        let (mut bytes, mut digest, mut content, mut tree, mut error) = (None, None, None, None, None);
        let (mut outcome, mut starts) = (None, false);
        for (k, v) in fields {
            match k.as_str() {
                "bytes" => bytes = Some(v),
                "sha256" => digest = Some(v),
                "content_b64" => content = Some(v),
                // a null tree or error is absent (the snapshot tool writes one of them, never null)
                "tree" if v.is_node() => tree = Some(v),
                "error" if !matches!(v, Value::Null) => error = Some(v),
                "outcome" if next => match outcome_of(&v, &lists) {
                    Some(o) => outcome = Some(o),
                    None => return Err(Fail::setup("snapshot", "an entry's outcome is not of its form (a corrupt snapshot)")),
                },
                // optional, null where the file does not say; a list of its form on an entry with a tree
                "logical_line_starts" if next => starts = line_starts(&v).ok_or_else(|| Fail::setup("snapshot", "an entry with a member its schema word does not list (a corrupt snapshot)"))?.is_some(),
                // under the next word a member the schema word does not list stops the stage
                "tree" | "error" => {}
                _ if next => return Err(Fail::setup("snapshot", "an entry with a member its schema word does not list (a corrupt snapshot)")),
                _ => {}
            }
        }
        let capped = if next {
            let has = (tree.is_some(), error.is_some(), content.is_some() && bytes.is_some() && digest.is_some());
            let none = content.is_none() && bytes.is_none() && digest.is_none();
            let held = held_entry(&path, outcome.as_ref(), has, &lists)?;
            if starts && tree.is_none() {
                return Err(Fail::setup("snapshot", "an entry's members disagree with its outcome word (a corrupt snapshot)"));
            }
            if held.is_some() && !none {
                return Err(Fail::setup("snapshot", "an entry's members disagree with its outcome word (a corrupt snapshot)"));
            }
            held
        } else {
            None
        };
        if let Some(word) = capped {
            files.insert(path, Source { data: Vec::new(), tree: None, error: None, outcome, capped: Some(word) });
            continue;
        }
        let data = match content {
            Some(Value::Str(s)) => match base64::decode(&s) {
                Some(d) => d,
                None => return Err(Fail::setup("snapshot", "an entry's content_b64 is not base64")),
            },
            _ => return Err(Fail::setup("snapshot", "an entry without content_b64")),
        };
        let size_ok = matches!(&bytes, Some(Value::Int(n)) if *n == data.len().to_string());
        let digest_ok = matches!(&digest, Some(Value::Str(d)) if *d == sha256::hex(&data));
        if !size_ok || !digest_ok {
            return Err(Fail::setup("snapshot", "an entry's sha256 or bytes disagree with its content (a corrupt snapshot)"));
        }
        if let Some(o) = &outcome {
            // the not-UTF-8 word stands exactly where the entry's bytes fail the strict UTF-8 decode
            if lists.is_not_utf8(&o.word) == std::str::from_utf8(&data).is_ok() {
                return Err(Fail::setup("snapshot", "an entry's outcome word disagrees with its own decode (a corrupt snapshot)"));
            }
        }
        files.insert(path, Source { data, tree, error, outcome, capped: None });
    }
    Ok((files, version))
}

/// A leading UTF-8 byte order mark: json.loads of bytes decodes them as utf-8-sig.
fn without_bom(b: &[u8]) -> &[u8] {
    b.strip_prefix(b"\xef\xbb\xbf").unwrap_or(b)
}

/// The K1 artifact `{"ingest": I, "parse": P, "trees": T, "spans": S}` as bytes, built fully in memory. `repository`
/// and `parser_pins` are the optional `--repository R` and `--parser-pins P` documents (K1-DESIGN-r2 section 3). R is
/// read for its file modes (the mode step); P is read as `list(P or [])` for the call-time pins (the pin step). With
/// neither given the artifact is byte-identical to main's over every input.
pub fn run(snapshot: &[u8], declaration: &[u8], repository: Option<&[u8]>, parser_pins: Option<&[u8]>) -> Result<Vec<u8>, Fail> {
    let snap = json::parse(snapshot).map_err(|e| Fail::setup("snapshot", e.reason()))?;
    let (files, version) = read_snapshot(snap)?;
    // a duplicate key in any declaration object is outside the subset (json.loads keeps its first position and its
    // last value); ingest reads `(declaration or {})` (pipeline.py:95): a falsy value (null, false, 0, "", []) is {},
    // a truthy non-object is one the old core raises on
    let decl = match json::parse_unique(without_bom(declaration)) {
        Ok(Value::Obj(m)) => m,
        Ok(v) if !v.truthy() => Vec::new(),
        Ok(_) => return Err(Fail::setup("declaration", "a truthy JSON value that is not an object")),
        Err(e) => return Err(Fail::setup("declaration", e.reason())),
    };
    // --repository R, read with json::parse (json.loads dict behaviour: a duplicate key keeps its first position and
    // its last value). Only its file modes are read, and only inside ingest (pipeline.py:102-105, :110).
    let repo = match repository {
        Some(bytes) => Some(json::parse(bytes).map_err(|e| Fail::setup("repository", e.reason()))?),
        None => None,
    };
    // --parser-pins P, read with json::parse (a float is refused by the reader, exit 2); iterated as `list(P or [])`
    // (pins::read_pins). Without P the pins are the constant PARSER_PINS and the artifact is byte-identical to main's.
    let pins_doc = match parser_pins {
        Some(bytes) => Some(json::parse(bytes).map_err(|e| Fail::setup("parser-pins", e.reason()))?),
        None => None,
    };
    let pins = pins::read_pins(pins_doc.as_ref())?;
    let table = refusals::Table::load();
    let ing = ingest::ingest(&table, &files, decl, sha256::hex(declaration), repo.as_ref())?;
    let prs = parse::parse(&table, &files, &ing, &pins, &version)?;
    let mut trees = Vec::with_capacity(prs.trees.len());
    let mut span_rows = Vec::with_capacity(prs.trees.len());
    for (path, synth) in &prs.trees {
        // a skipped candidate's b"" fallback carries its own empty-Module node and empty spans (K1-DESIGN-r2 section
        // 3); every other path reads the snapshot's tree and hashes its spans
        let (tree_node, span_val) = match synth {
            Some(node) => (node.clone(), Value::Arr(Vec::new())),
            None => {
                let src = &files[path];
                let tree = match &src.tree {
                    Some(t) => t,
                    None => return Err(Fail::setup("snapshot", "a parsed path without its tree")),
                };
                (tree.clone(), spans::spans(tree, &src.data)?)
            }
        };
        span_rows.push((path.clone(), span_val));
        trees.push((path.clone(), tree_node));
    }
    let artifact = Value::Obj(vec![
        ("ingest".to_string(), Value::Obj(ing.fields)),
        ("parse".to_string(), Value::Obj(prs.fields)),
        ("trees".to_string(), Value::Obj(trees)),
        ("spans".to_string(), Value::Obj(span_rows)),
    ]);
    let mut out = json::ordered(&artifact);
    out.push(b'\n');
    Ok(out)
}

/// The optional member `logical_line_starts` of a file's entry under the next schema word, held to its form: where
/// each logical line of the file begins, as the snapshot tool writes it. Null is a file that does not say
/// (`Some(None)`, as an absent member); else a list, maybe empty, of pairs `[line, column]` of two plain integers
/// each, the line from 1 and the column from 0, the pairs in increasing order (`Some(Some(list))`). None for any
/// other value: the stage then stops on the entry as on a member its schema word does not list.
pub(crate) fn line_starts(v: &Value) -> Option<Option<Vec<(i64, i64)>>> {
    let items = match v {
        Value::Null => return Some(None),
        Value::Arr(items) => items,
        _ => return None,
    };
    let mut out: Vec<(i64, i64)> = Vec::with_capacity(items.len());
    for item in items {
        let (line, col) = match item {
            Value::Arr(pair) if pair.len() == 2 => (count_of(&pair[0])?, count_of(&pair[1])?),
            _ => return None,
        };
        if line < 1 || out.last().is_some_and(|last| *last >= (line, col)) {
            return None;
        }
        out.push((line, col));
    }
    Some(Some(out))
}
