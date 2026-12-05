//! The old core's FastAPI ingest(): assure/checkers/identity/adapters/python_fastapi/pipeline.py:90-165 at
//! 343cd51a700ea3a00f4b4943435cfcebc5bb1001, over the triple K1-CLI.md forms (every file listed with the regular
//! mode, the stored declaration digest the sha256 of the declaration's bytes, no commit and no tree).

use std::collections::BTreeMap;

use super::refusals::Table;
use super::{Fail, Source, pyrepr};
use crate::json::{self, Value, get};
use crate::sha256;

pub const STACK: &str = "python/fastapi";
const INGEST_SCHEMA: &str = "assure.codeauth.ingest/v1";
const DECLARATION_SCHEMA: &str = "assure.identity.declaration/v1";
/// The one mode fixture_triple gives every file (oracle/projections/k1.py:87).
const REGULAR: &str = "100644";
/// pipeline.py:76, in that order.
const LIST_KEYS: [&str; 7] =
    ["app_roots", "app_objects", "credentials", "guards", "libraries", "public_routes", "config_surfaces"];
/// pipeline.py:80, in that order.
const REQUIRED_KEYS: [&str; 2] = ["app_roots", "credentials"];
/// FLAGS, pipeline.py:21-22, in its order.
pub const FLAGS: [(&str, bool); 7] = [
    ("execution_authorized", false),
    ("hardware_authorized", false),
    ("industrial_release_authorized", false),
    ("release_allowed", false),
    ("physical_validation", false),
    ("simulation", true),
    ("self_approved", false),
];

/// One source_files row (pipeline.py:127-129, :143-144).
pub struct Row {
    pub path: String,
    pub bytes: usize,
    pub sha256: String,
    pub mode: String,
    pub in_root: bool,
    pub skipped: bool,
    /// A cap's word, for a file whose bytes were not read (the snapshot's next schema word): no bytes, no digest.
    pub capped: Option<String>,
}

impl Row {
    pub fn value(&self) -> Value {
        if let Some(word) = &self.capped {
            return Value::Obj(vec![
                ("path".to_string(), Value::Str(self.path.clone())),
                ("mode".to_string(), Value::Str(self.mode.clone())),
                ("in_root".to_string(), Value::Bool(self.in_root)),
                ("capped".to_string(), Value::Str(word.clone())),
            ]);
        }
        let mut m = vec![
            ("path".to_string(), Value::Str(self.path.clone())),
            ("bytes".to_string(), Value::Int(self.bytes.to_string())),
            ("sha256".to_string(), Value::Str(self.sha256.clone())),
            ("mode".to_string(), Value::Str(self.mode.clone())),
            ("in_root".to_string(), Value::Bool(self.in_root)),
        ];
        if self.skipped {
            m.push(("skipped".to_string(), Value::Str("size".to_string())));
        }
        Value::Obj(m)
    }
}

/// The ingest record: its entries in the old core's key order, with the rows and the declaration kept apart for parse.
pub struct Ingest {
    pub fields: Vec<(String, Value)>,
    pub rows: Vec<Row>,
    pub decl: Vec<(String, Value)>,
    /// The requirements file's name (pipeline.py:148), a file the record needs whole.
    pub requirements: String,
}

/// pipeline.py:60-62 _bad_path.
fn bad_path(path: &str) -> bool {
    path.is_empty() || path.starts_with('/') || path.contains('\0') || path.contains('\\') || path.split('/').any(|p| p == "..")
}

/// pipeline.py:46: a stored digest is 64 lowercase hex.
fn is_digest(s: &str) -> bool {
    s.len() == 64 && s.bytes().all(|c| matches!(c, b'0'..=b'9' | b'a'..=b'f'))
}

/// pipeline.py:65-87 _declaration_problems, over the object `(declaration or {})` gives (pipeline.py:95: a falsy
/// declaration is {}, a truthy non-object stops at exit 2 before this), so the type branch (:68-69) is never reached.
fn declaration_problems(t: &Table, d: &[(String, Value)]) -> Result<Vec<Value>, Fail> {
    let mut out = Vec::new();
    let schema = get(d, "schema");
    if schema.and_then(Value::as_str) != Some(DECLARATION_SCHEMA) {
        let r = pyrepr::repr(schema)?;
        out.push(t.refusal("declaration_schema", &[("repr", r.as_str())]));
    }
    let stack = get(d, "stack");
    if stack.and_then(Value::as_str) != Some(STACK) {
        let r = pyrepr::repr(stack)?;
        out.push(t.refusal("declaration_stack", &[("repr", r.as_str())]));
    }
    for key in LIST_KEYS {
        if let Some(v) = get(d, key) {
            if !matches!(v, Value::Arr(_)) {
                out.push(t.refusal("declaration_list_type", &[("type", pyrepr::type_name(v)), ("key", key)]));
            }
        }
    }
    for key in REQUIRED_KEYS {
        if get(d, key).is_none() {
            out.push(t.refusal("declaration_required", &[("key", key)]));
        }
    }
    for (flag, want) in FLAGS {
        if let Some(v) = get(d, flag) {
            // `is not want`: only the JSON bool itself is the Python singleton (an int 0 is not False)
            if !matches!(v, Value::Bool(b) if *b == want) {
                let want_repr = if want { "True" } else { "False" };
                let r = pyrepr::repr(Some(v))?;
                out.push(t.refusal("declaration_flag", &[("want", want_repr), ("repr", r.as_str()), ("flag", flag)]));
            }
        }
    }
    Ok(out)
}

/// pipeline.py:101: `[str(r).strip("/") for r in (decl.get("app_roots") or []) if isinstance(r, str)]`. A dict
/// iterates its keys and a str its characters, as Python does; a truthy int or bool cannot be iterated (the old core
/// raises), so it is exit 2.
fn roots(d: &[(String, Value)]) -> Result<Vec<String>, Fail> {
    let items: Vec<String> = match get(d, "app_roots") {
        None => Vec::new(),
        Some(v) if !v.truthy() => Vec::new(),
        Some(Value::Arr(a)) => a.iter().filter_map(|x| x.as_str().map(str::to_string)).collect(),
        Some(Value::Obj(m)) => m.iter().map(|(k, _)| k.clone()).collect(),
        Some(Value::Str(s)) => s.chars().map(|c| c.to_string()).collect(),
        Some(_) => return Err(Fail::setup("declaration", "app_roots is a value the old core cannot iterate")),
    };
    Ok(items.into_iter().map(|r| r.trim_matches('/').to_string()).collect())
}

/// pipeline.py:102-105: `for entry in (repository or {}).get("files") or []: if isinstance(entry, dict) and
/// isinstance(entry.get("path"), str): modes[entry["path"]] = str(entry.get("mode") or "100644")`.
/// A falsy R (null, false, 0, "", [], {}) is `{}`, so no modes; a truthy non-object R has no `.get` (the old core
/// raises AttributeError), exit 2. A later entry for a path wins. A non-object entry, or a non-string path, is skipped
/// (a dict's keys and a str's characters are strings, never objects).
pub fn modes(r: Option<&Value>) -> Result<BTreeMap<String, String>, Fail> {
    let mut modes = BTreeMap::new();
    let files = match r {
        None => return Ok(modes),
        Some(v) if !v.truthy() => return Ok(modes),
        Some(Value::Obj(m)) => get(m, "files"),
        Some(_) => return Err(Fail::setup("repository", "not an object the old core can read with .get")),
    };
    // `(... ).get("files") or []`: a list of entries, or the keys of a dict or characters of a str (none an object),
    // or [] for a falsy value; a truthy int or bool cannot be iterated (the old core raises TypeError), exit 2.
    match files {
        None => {}
        Some(v) if !v.truthy() => {}
        Some(Value::Arr(a)) => {
            for entry in a {
                if let Value::Obj(em) = entry {
                    if let Some(Value::Str(path)) = get(em, "path") {
                        modes.insert(path.clone(), mode_string(get(em, "mode"))?);
                    }
                }
            }
        }
        Some(Value::Obj(_)) | Some(Value::Str(_)) => {}
        Some(_) => return Err(Fail::setup("repository", "files is a value the old core cannot iterate")),
    }
    Ok(modes)
}

/// `str(mode or "100644")` (pipeline.py:105): an absent or falsy mode (null, false, 0, "", [], {}) reads "100644"; a
/// string is itself; an integer is its decimal (the text json.loads already holds); any other truthy value is read by
/// its str() spelling, which the kernel blocks (exit 2, D2).
fn mode_string(mode: Option<&Value>) -> Result<String, Fail> {
    match mode {
        None => Ok(REGULAR.to_string()),
        Some(v) if !v.truthy() => Ok(REGULAR.to_string()),
        Some(Value::Str(s)) => Ok(s.clone()),
        Some(Value::Int(s)) => Ok(s.clone()),
        Some(_) => Err(Fail::blocked_mode()),
    }
}

/// pipeline.py:128, :144: the path is a root or under one.
fn in_root(path: &str, roots: &[String]) -> bool {
    roots.iter().any(|r| path == r.as_str() || (path.starts_with(r.as_str()) && path[r.len()..].starts_with('/')))
}

/// str(e)[:120] of CPython's UnicodeDecodeError for bytes that are not UTF-8 (pipeline.py:137-139).
fn utf8_message(data: &[u8], e: std::str::Utf8Error) -> String {
    let p = e.valid_up_to();
    let (end, reason) = match e.error_len() {
        None => (data.len(), "unexpected end of data"),
        Some(k) => {
            let b = data[p];
            let bad_start = (0x80..=0xC1).contains(&b) || b >= 0xF5;
            (p + k, if k == 1 && bad_start { "invalid start byte" } else { "invalid continuation byte" })
        }
    };
    let text = if end - p == 1 {
        format!("'utf-8' codec can't decode byte 0x{:02x} in position {}: {}", data[p], p, reason)
    } else {
        format!("'utf-8' codec can't decode bytes in position {}-{}: {}", p, end - 1, reason)
    };
    text.chars().take(120).collect()
}

/// pipeline.py:90-165 ingest(). `repository` is the optional `--repository R` document; its file modes are read here
/// (`modes()`, :102-105) and applied per path (:110).
pub fn ingest(t: &Table, files: &BTreeMap<String, Source>, declaration: Vec<(String, Value)>, stored: String, repository: Option<&Value>) -> Result<Ingest, Fail> {
    // :95, keys beginning _accept_ are the harness's hooks
    let decl: Vec<(String, Value)> = declaration.into_iter().filter(|(k, _)| !k.starts_with("_accept_")).collect();
    let mut refusals = declaration_problems(t, &decl)?;
    // :97-100, the stored digest (here always the sha256 of the declaration's bytes)
    let stored_ok = is_digest(&stored);
    if !stored_ok {
        let r = pyrepr::str_repr(&stored)?;
        refusals.push(t.refusal("declaration_sha256", &[("repr", r.as_str())]));
    }
    let roots = roots(&decl)?;
    // :102-105, the repository's file modes (an empty map without R, so every path reads "100644")
    let modes = modes(repository)?;
    let bound = t.bound.to_string();
    let mut rows = Vec::new();
    // :107, sorted(files): a BTreeMap of String iterates in byte order, Python's code-point order
    for (path, src) in files {
        // :110, modes.get(path, "100644"): a snapshot path R does not list reads the regular mode
        let mode = modes.get(path).cloned().unwrap_or_else(|| REGULAR.to_string());
        if bad_path(path) {
            refusals.push(t.refusal("path", &[("path", path.as_str())]));
            continue;
        }
        // :115-121, the mode step after the bad-path check: the symlink mode, then any other mode that is not a
        // regular-file mode; worded exactly as the old core and K1-REFUSALS.json rows symlink_entry/unsupported_mode
        if mode == "120000" {
            refusals.push(t.refusal("symlink_entry", &[("path", path.as_str())]));
            continue;
        }
        if mode != "100644" && mode != "100755" {
            refusals.push(t.refusal("unsupported_mode", &[("mode", mode.as_str()), ("path", path.as_str())]));
            continue;
        }
        if let Some(word) = &src.capped {
            rows.push(Row { path: path.clone(), bytes: 0, sha256: String::new(), mode, in_root: in_root(path, &roots), skipped: false, capped: Some(word.clone()) });
            continue;
        }
        let is_source = path.ends_with(".py");
        let n = src.data.len();
        if n > t.bound && !is_source {
            rows.push(Row { path: path.clone(), bytes: n, sha256: sha256::hex(&src.data), mode, in_root: in_root(path, &roots), skipped: true, capped: None });
            continue;
        }
        if n > t.bound {
            let count = n.to_string();
            refusals.push(t.refusal("size", &[("bound", bound.as_str()), ("n", count.as_str()), ("path", path.as_str())]));
            continue;
        }
        if is_source {
            if let Err(e) = std::str::from_utf8(&src.data) {
                let msg = utf8_message(&src.data, e);
                refusals.push(t.refusal("utf8", &[("msg", msg.as_str()), ("path", path.as_str())]));
                continue;
            }
        }
        rows.push(Row { path: path.clone(), bytes: n, sha256: sha256::hex(&src.data), mode, in_root: in_root(path, &roots), skipped: false, capped: None });
    }
    // :148-150, `str(decl.get("requirements_file") or "requirements.md")`; a truthy non-string would be looked up by
    // its str() spelling (blocked)
    let req_name = match get(&decl, "requirements_file") {
        Some(v) if v.truthy() => match v {
            Value::Str(s) => s.clone(),
            _ => return Err(Fail::blocked_str()),
        },
        _ => "requirements.md".to_string(),
    };
    // :149, `req_name in files and modes.get(req_name, "100644") in ("100644", "100755")`: the requirements digest is
    // taken only when the snapshot has the file and its mode is a regular-file mode
    let req_mode = modes.get(&req_name).map(String::as_str).unwrap_or(REGULAR);
    // a capped requirements file's bytes were not read: no digest
    let req_capped = files.get(&req_name).is_some_and(|f| f.capped.is_some());
    let requirements_sha256 = if files.contains_key(&req_name) && (req_mode == "100644" || req_mode == "100755") && !req_capped {
        Value::Str(sha256::hex(&files[&req_name].data))
    } else {
        Value::Null
    };
    // :151, the tree name when the repository gives none: the sha256 of the canonical list of row paths, 40 hex
    let paths = Value::Arr(rows.iter().map(|r| Value::Str(r.path.clone())).collect());
    let tree = sha256::hex(&json::canonical(&paths))[..40].to_string();
    // :152-165, the record in its key order
    let mut fields = vec![
        ("schema".to_string(), Value::Str(INGEST_SCHEMA.to_string())),
        ("run_id".to_string(), Value::Str(format!("fastapi-{}", &tree[..12]))),
        ("stack".to_string(), Value::Str(STACK.to_string())),
        (
            "repository".to_string(),
            Value::Obj(vec![("commit".to_string(), Value::Str(tree.clone())), ("tree".to_string(), Value::Str(tree.clone()))]),
        ),
        ("roots".to_string(), Value::Arr(roots.iter().map(|r| Value::Str(r.clone())).collect())),
        ("source_files".to_string(), Value::Arr(rows.iter().map(Row::value).collect())),
        ("declaration_sha256".to_string(), if stored_ok { Value::Str(stored) } else { Value::Null }),
        ("declaration".to_string(), Value::Obj(decl.clone())),
        ("requirements_sha256".to_string(), requirements_sha256),
        ("refusals".to_string(), Value::Arr(refusals)),
        ("charged".to_string(), Value::Bool(false)),
    ];
    for (flag, want) in FLAGS {
        fields.push((flag.to_string(), Value::Bool(want)));
    }
    Ok(Ingest { fields, rows, decl, requirements: req_name })
}
