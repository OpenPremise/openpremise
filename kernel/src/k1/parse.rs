//! The old core's FastAPI parse(): assure/checkers/identity/adapters/python_fastapi/pipeline.py:872-937 at
//! 343cd51a700ea3a00f4b4943435cfcebc5bb1001, with ast.parse's outcome read from the snapshot (its `tree` or its
//! `error`, tools/py_ast_snapshot.py:89-94), _hashed (:861-869) for ingest_sha256, and declared_paths (:980-991) for
//! the gap-versus-refusal split with the two pure functions it calls from
//! assure/checkers/identity/adapters/python_fastapi/extract.py at the same commit, _import_roots (:150-162) and
//! _module_of (:164-171).

use std::collections::{BTreeMap, BTreeSet};

use super::ingest::Ingest;
use super::outcomes::Lists;
use super::refusals::Table;
use super::{Fail, Source, pins};
use crate::json::{self, Value, get};
use crate::sha256;

/// The parse record's entries in the old core's key order, and, per candidate whose tree the artifact emits, the
/// node to use: `None` reads the snapshot's tree for the path, `Some(node)` is the constant empty Module the b""
/// fallback builds (pipeline.py:905) for a candidate row whose bytes ingest skipped, whose spans are [].
pub struct Parse {
    pub fields: Vec<(String, Value)>,
    pub trees: Vec<(String, Option<Value>)>,
}

/// The empty Module `ast.parse("")` gives, in the snapshot's node form (tools/py_ast_snapshot.py:62-71: Module has no
/// positions, so only `_type` and its two `_fields`). The b"" fallback's tree (K1-DESIGN-r2 section 3).
fn empty_module() -> Value {
    Value::Obj(vec![
        ("_type".to_string(), Value::Str("Module".to_string())),
        ("body".to_string(), Value::Arr(Vec::new())),
        ("type_ignores".to_string(), Value::Arr(Vec::new())),
    ])
}

/// pipeline.py:861-869 _hashed: the ingest record without run_id and repository, its source_files limited to in-root
/// rows, named lock files and every .py file (attachment_sources, :174-177).
pub fn hashed(ing: &Ingest) -> Result<Value, Fail> {
    let locks = lock_paths(ing)?;
    let rows: Vec<Value> = ing
        .rows
        .iter()
        .filter(|r| r.in_root || locks.iter().any(|l| *l == r.path) || r.path.ends_with(".py"))
        .map(|r| r.value())
        .collect();
    let mut out = Vec::with_capacity(ing.fields.len());
    for (k, v) in &ing.fields {
        if k == "repository" || k == "run_id" {
            continue;
        }
        out.push((k.clone(), if k == "source_files" { Value::Arr(rows.clone()) } else { v.clone() }));
    }
    Ok(Value::Obj(out))
}

/// The named lock files of the declaration's `libraries` (pipeline.py:174-177), files the record needs whole.
fn lock_paths(ing: &Ingest) -> Result<Vec<String>, Fail> {
    let mut locks: Vec<String> = Vec::new();
    match get(&ing.decl, "libraries") {
        None => {}
        Some(v) if !v.truthy() => {}
        Some(Value::Arr(items)) => {
            for l in items {
                if let Value::Obj(m) = l {
                    match get(m, "lock_locator") {
                        Some(loc) if loc.truthy() => match loc {
                            // str(lock_locator).rpartition(":")[0]
                            Value::Str(s) => locks.push(s.rfind(':').map(|i| s[..i].to_string()).unwrap_or_default()),
                            // a truthy non-string would be matched by its str() spelling (blocked)
                            _ => return Err(Fail::blocked_str()),
                        },
                        _ => {}
                    }
                }
            }
        }
        // a dict iterates its keys and a str its characters: no element is a dict
        Some(Value::Obj(_)) | Some(Value::Str(_)) => {}
        Some(_) => return Err(Fail::setup("declaration", "libraries is a value the old core cannot iterate")),
    }
    Ok(locks)
}

/// A file whose outcome word is not the passing word, under the snapshot's next schema word: the failure of the new
/// row (no msg), at the outcome's sort line, with the gap's word. None for a file with no such word.
fn outcome_failure(t: &Table, lists: &Lists, path: &str, src: &Source) -> Option<(String, i64, Value)> {
    let o = src.outcome.as_ref().filter(|o| o.word != lists.passing)?;
    let refusal = t.refusal("outcome_word", &[("passing", lists.passing.as_str()), ("word", o.word.as_str()), ("path", path)]);
    Some((path.to_string(), o.line, refusal))
}

/// The gap a failure of the new row is written as: the parse gap's members and the word.
fn outcome_gap(path: String, line: i64, refusal: &Value) -> Value {
    let word = refusal.get("actual").cloned().unwrap_or(Value::Null);
    Value::Obj(vec![
        ("path".to_string(), Value::Str(path)),
        ("line".to_string(), Value::Int(line.to_string())),
        ("class".to_string(), Value::Str("snapshot_outcome".to_string())),
        ("word".to_string(), word),
    ])
}

/// `for v in (x or [])` over a value json.loads makes: a falsy value is empty, a list its elements, a dict its keys, a
/// str its characters; a truthy int or bool cannot be iterated (the old core raises), so it is exit 2.
fn py_iter(v: Option<&Value>) -> Result<Vec<Value>, Fail> {
    Ok(match v {
        None => Vec::new(),
        Some(v) if !v.truthy() => Vec::new(),
        Some(Value::Arr(a)) => a.clone(),
        Some(Value::Obj(m)) => m.iter().map(|(k, _)| Value::Str(k.clone())).collect(),
        Some(Value::Str(s)) => s.chars().map(|c| Value::Str(c.to_string())).collect(),
        Some(_) => return Err(Fail::setup("declaration", "a name list is a value the old core cannot iterate")),
    })
}

/// pipeline.py:940-941 _DECLARED_NAME_LISTS.
const DECLARED_NAME_LISTS: [&str; 7] = [
    "registration_helpers",
    "issuers",
    "credential_checks",
    "registration_routes",
    "revokers",
    "signout_views",
    "elevation_writers",
];

/// pipeline.py:944-962 declared_names: the qualified names the declaration binds to repository source.
fn declared_names(d: &[(String, Value)]) -> Result<BTreeSet<String>, Fail> {
    let mut names = BTreeSet::new();
    let mut add = |v: &Value| {
        if let Value::Str(s) = v {
            names.insert(s.clone());
        }
    };
    // :948-949
    for key in DECLARED_NAME_LISTS {
        for v in py_iter(get(d, key))? {
            add(&v);
        }
    }
    // :950-955: a credential's verifier, and its issuer or each element of an issuer list
    for c in py_iter(get(d, "credentials"))? {
        if let Value::Obj(m) = &c {
            if let Some(v) = get(m, "verifier") {
                add(v);
            }
            match get(m, "issuer") {
                Some(Value::Arr(items)) => items.iter().for_each(&mut add),
                Some(v) => add(v),
                None => {}
            }
        }
    }
    // :956-958
    for g in py_iter(get(d, "guards"))? {
        if let Value::Obj(m) = &g {
            if let Some(v) = get(m, "definition") {
                add(v);
            }
        }
    }
    // :959-961
    for o in py_iter(get(d, "app_objects"))? {
        if let Value::Obj(m) = &o {
            if let Some(v) = get(m, "module") {
                add(v);
            }
        }
    }
    Ok(names)
}

/// pipeline.py:965-977 declared_locator_paths: the file of every non-empty string under a `locator` or
/// `mount_path_source` key anywhere in the value (`path:line` cut at its last colon).
fn declared_locator_paths(v: &Value, out: &mut BTreeSet<String>) {
    match v {
        Value::Obj(m) => {
            for (k, x) in m {
                match x {
                    Value::Str(s) if (k == "locator" || k == "mount_path_source") && !s.is_empty() => {
                        out.insert(s.rfind(':').map(|i| &s[..i]).unwrap_or(s).to_string());
                    }
                    _ => declared_locator_paths(x, out),
                }
            }
        }
        Value::Arr(a) => a.iter().for_each(|x| declared_locator_paths(x, out)),
        _ => {}
    }
}

/// `p.rpartition("/")[0]`.
fn parent(p: &str) -> &str {
    p.rfind('/').map(|i| &p[..i]).unwrap_or("")
}

/// extract.py:150-162 _import_roots, for one path: the nearest ancestor directory with no `__init__.py`, the walk
/// continuing through a directory without one that sits directly inside a regular package ("" is the clone root).
fn import_root<'a>(have: &BTreeSet<&str>, p: &'a str) -> &'a str {
    let mut d = parent(p);
    while !d.is_empty()
        && (have.contains(format!("{d}/__init__.py").as_str())
            || have.contains(format!("{}/__init__.py", parent(d)).as_str()))
    {
        d = parent(d);
    }
    d
}

/// extract.py:164-171 _module_of: the dotted path from the import root, `.py` and a final `__init__` dropped.
fn module_of(path: &str, root: &str) -> String {
    let mut p = path.strip_suffix(".py").unwrap_or(path);
    if !root.is_empty() {
        if let Some(rest) = p.strip_prefix(root).and_then(|r| r.strip_prefix('/')) {
            p = rest;
        }
    }
    let mut parts: Vec<&str> = p.split('/').collect();
    if parts.last() == Some(&"__init__") {
        parts.pop();
    }
    parts.join(".")
}

/// pipeline.py:980-991 declared_paths: the candidates the declaration names, by a locator's file or by a declared
/// name at or under the candidate's module.
fn declared_paths(d: &[(String, Value)], candidates: &[String]) -> Result<BTreeSet<String>, Fail> {
    let have: BTreeSet<&str> = candidates.iter().map(String::as_str).collect();
    let names = declared_names(d)?;
    let mut located = BTreeSet::new();
    declared_locator_paths(&Value::Obj(d.to_vec()), &mut located);
    let mut out = BTreeSet::new();
    for p in candidates {
        let m = module_of(p, import_root(&have, p));
        let prefix = format!("{m}.");
        if located.contains(p) || (!m.is_empty() && names.iter().any(|n| *n == m || n.starts_with(prefix.as_str()))) {
            out.insert(p.clone());
        }
    }
    Ok(out)
}

fn int_of(v: Option<&Value>) -> Result<Option<i64>, Fail> {
    match v {
        None | Some(Value::Null) => Ok(None),
        Some(Value::Int(s)) => s.parse::<i64>().map(Some).map_err(|_| Fail::setup("snapshot", "an error lineno out of range")),
        Some(_) => Err(Fail::setup("snapshot", "an error lineno that is not an integer")),
    }
}

/// One parse failure (path, sort line, refusal) from the snapshot's `error` (pipeline.py:909-915).
fn failure(t: &Table, path: &str, err: &Value) -> Result<(String, i64, Value), Fail> {
    let kind = err.get("kind").and_then(Value::as_str);
    let msg = match err.get("msg").and_then(Value::as_str) {
        Some(m) => m,
        None => return Err(Fail::setup("snapshot", "an error without its msg")),
    };
    match kind {
        Some("SyntaxError") => {
            // :910-911: the refusal names `e.lineno or 0`, the failure sorts and gaps at `e.lineno or 1`
            let lineno = int_of(err.get("lineno"))?.unwrap_or(0);
            let line = if lineno == 0 { 1 } else { lineno };
            let shown = lineno.to_string();
            Ok((path.to_string(), line, t.refusal("syntax_error", &[("msg", msg), ("path", path), ("line", shown.as_str())])))
        }
        // :913-914: str(e)[:120], which the snapshot's msg already is; line 1
        Some("ValueError") => Ok((path.to_string(), 1, t.refusal("value_error", &[("msg", msg), ("path", path)]))),
        Some("RecursionError") => Ok((path.to_string(), 1, t.refusal("recursion_error", &[("msg", msg), ("path", path)]))),
        // f3 (K1-DESIGN-r2 9.5, MEDIUM-4): the old core's parse does not catch MemoryError (pipeline.py:908 names only
        // SyntaxError/ValueError/RecursionError), so a parser-stack overflow raises. The snapshot records it per file;
        // the kernel stops with exit 2 and no refusal to word. This fires only for a candidate with no pin refusal
        // (:898, the gate above). The unknown-kind arm already exited 2, so this is a reason rename.
        Some("MemoryError") => Err(Fail::setup("snapshot", "parser_stack_limit (the old core raises, no refusal to word)")),
        _ => Err(Fail::setup("snapshot", "an error of an unknown kind")),
    }
}

/// A candidate's failure under the snapshot's next schema word: an entry whose outcome word is not the passing one
/// and whose error is of the three kinds the old core catches goes through `failure` by its own row; any other such
/// entry is the new row's. Its tree is never read. None for a candidate whose word is the passing one, or with no word.
fn outcome_failure_or_error(t: &Table, lists: &Lists, path: &str, src: &Source) -> Result<Option<(String, i64, Value)>, Fail> {
    if src.outcome.as_ref().is_none_or(|o| o.word == lists.passing) {
        return Ok(None);
    }
    if let Some(err) = &src.error {
        if matches!(err.get("kind").and_then(Value::as_str), Some("SyntaxError" | "ValueError" | "RecursionError")) {
            return failure(t, path, err).map(Some);
        }
    }
    Ok(outcome_failure(t, lists, path, src))
}

/// pipeline.py:872-937 parse(). `pins` is `_pins()` (the `--parser-pins P` document read as `list(P or [])`, or the
/// constant PARSER_PINS; k1/pins.rs::read_pins). `version` is the snapshot's Python major.minor for `want` (:880).
pub fn parse(t: &Table, files: &BTreeMap<String, Source>, ing: &Ingest, pins: &[Value], version: &str) -> Result<Parse, Fail> {
    // :878-894: the pin refusals and the collected suffixes, and the record's own `parser_pins` value (:931)
    let want = pins::want(version);
    let (mut refusals, suffixes) = pins::pin_refusals(t, pins, &want)?;
    let record_pins = pins::record_value(pins)?;
    // `tree_shas` is the record's `trees` ({path: file sha256}); `trees` carries each candidate's artifact node
    // (None = the snapshot's tree, Some = the b"" empty Module), both in candidate order
    let mut tree_shas: Vec<(String, Value)> = Vec::new();
    let mut trees: Vec<(String, Option<Value>)> = Vec::new();
    let mut failures: Vec<(String, i64, Value)> = Vec::new();
    let mut gaps: Vec<Value> = Vec::new();
    // under the snapshot's next schema word: the files whose outcome word is not the passing word, and of the capped
    // files those the record needs whole (the requirements file, a lock), whose failure is a refusal wherever it falls
    let lists = Lists::load();
    let locks = lock_paths(ing)?;
    let whole: BTreeSet<String> = ing
        .rows
        .iter()
        .filter(|r| r.capped.is_some() && (r.path == ing.requirements || locks.iter().any(|l| *l == r.path)))
        .map(|r| r.path.clone())
        .collect();
    let mut outcome_failures: BTreeSet<String> = BTreeSet::new();
    // :898 gate: with any pin refusal there is no candidate loop and no gap (only `hashed`/ingest_sha256 below runs)
    if refusals.is_empty() {
        let mut candidates: Vec<String> = Vec::new();
        // :899-917: every in-root row an active suffix selects, in source_files order
        for row in &ing.rows {
            if !row.in_root || !suffixes.iter().any(|s| row.path.ends_with(s.as_str())) {
                continue;
            }
            candidates.push(row.path.clone());
            // :905, `SOURCE_CACHE.get(f["sha256"], b"")`: ingest cached only admitted bytes (:141-142), so a skipped
            // row (a non-.py file over the size bound) reads b"" and parses to the empty Module (its tree is the
            // row's own sha, k1.py:163-166)
            if let Some(f) = files.get(&row.path).and_then(|s| outcome_failure_or_error(t, &lists, &row.path, s).transpose()) {
                let f = f?;
                if f.2.get("class").and_then(Value::as_str) == Some("snapshot_outcome") {
                    outcome_failures.insert(f.0.clone());
                }
                failures.push(f);
                continue;
            }
            if row.skipped {
                tree_shas.push((row.path.clone(), Value::Str(row.sha256.clone())));
                trees.push((row.path.clone(), Some(empty_module())));
                continue;
            }
            let src = match files.get(&row.path) {
                Some(s) => s,
                None => return Err(Fail::setup("snapshot", "a source row without its entry")),
            };
            if src.tree.is_some() {
                tree_shas.push((row.path.clone(), Value::Str(row.sha256.clone())));
                trees.push((row.path.clone(), None));
            } else if let Some(err) = &src.error {
                failures.push(failure(t, &row.path, err)?);
            } else {
                // D1: an admitted non-.py candidate a suffix selected. The old core parses its cached bytes
                // (pipeline.py:905, :908); the snapshot has no reading, so the kernel stops (K1-DESIGN-r2 5.5)
                return Err(Fail::setup("snapshot", "a parse candidate the snapshot did not parse"));
            }
        }
        // a capped file that is no parse candidate is a failure of its own at its own path, with the cap's word
        for row in &ing.rows {
            if row.capped.is_none() || candidates.contains(&row.path) {
                continue;
            }
            if let Some(f) = files.get(&row.path).and_then(|s| outcome_failure(t, &lists, &row.path, s)) {
                outcome_failures.insert(f.0.clone());
                failures.push(f);
            }
        }
        if !failures.is_empty() {
            // :920, `ingest_record.get("declaration") or {}`: the decl ingest kept (an object, {} when empty)
            let declared = declared_paths(&ing.decl, &candidates)?;
            // :921, sorted by (path, line)
            failures.sort_by(|a, b| (a.0.as_str(), a.1).cmp(&(b.0.as_str(), b.1)));
            for (path, line, refusal) in failures {
                // :922-925: with no tree built (the empty Module counts, :917), or at a declared path, the failure
                // keeps its refusal; else it is a gap
                if trees.is_empty() || declared.contains(&path) || whole.contains(&path) {
                    refusals.push(refusal);
                } else if outcome_failures.contains(&path) {
                    gaps.push(outcome_gap(path, line, &refusal));
                } else {
                    gaps.push(Value::Obj(vec![
                        ("path".to_string(), Value::Str(path)),
                        ("line".to_string(), Value::Int(line.to_string())),
                        ("class".to_string(), Value::Str("parse_error".to_string())),
                    ]));
                }
            }
        }
    } else {
        // behind the gate a capped file the record needs whole is still refused, after the pin refusal; no gap
        for row in &ing.rows {
            if !whole.contains(&row.path) {
                continue;
            }
            if let Some(f) = files.get(&row.path).and_then(|s| outcome_failure(t, &lists, &row.path, s)) {
                refusals.push(f.2);
            }
        }
    }
    // :926, always (even behind the gate)
    let ingest_sha256 = sha256::hex(&json::canonical(&hashed(ing)?));
    // :929-937, gaps only when non-empty
    let mut fields = vec![
        ("ingest_sha256".to_string(), Value::Str(ingest_sha256)),
        ("parser_pins".to_string(), record_pins),
        ("trees".to_string(), Value::Obj(tree_shas)),
        ("refusals".to_string(), Value::Arr(refusals)),
    ];
    if !gaps.is_empty() {
        fields.push(("gaps".to_string(), Value::Arr(gaps)));
    }
    Ok(Parse { fields, trees })
}
