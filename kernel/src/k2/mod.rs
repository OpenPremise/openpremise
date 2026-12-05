//! K2, scope and binding: the old core's FastAPI binding facts for the forms its readers already resolve, fixed by
//! P0-7's projection oracle/projections/k2.py (schema rebuild.k2-projection/v1) against the old producer that runs
//! ingest, parse and extract._View at the comparator's old sha.
//!
//! `assure-kernel k2 --snapshot S --declaration D --out A` takes exactly K1's inputs, runs K1's ingest and parse in
//! process and writes the K2 artifact. The contract:
//!
//! - Exit 0 after writing A, exit 2 with one stderr line and nothing written on a usage or setup error, any other exit
//!   a crash. It reads only S and D and prints no input byte. Two runs write byte-identical files.
//! - K1's refusals never stop K2. The old core builds its view from parse's trees whatever ingest refused (a
//!   declaration refusal is a record, and source files are still read), so K2 reads every tree parse produced. Only a
//!   K1 setup error (K1's own exit 2) stops K2.
//! - The declaration is refused (exit 2, nothing written) on the shapes the old side itself raises on: one that is not
//!   a JSON object, falsy ones included; a truthy non-iterable (a nonzero integer or true) at `guards`, `credentials`,
//!   `app_objects` or `public_routes` (a string or an object at one of these four is iterated and filtered, never
//!   refused) or at a credential's `issuers`; and a list or object at `module` / `name` of an `app_objects` list item
//!   or at `method` / `path` of a `public_routes` list item, which the old side hashes as a pair. It is also refused
//!   where `json::parse_unique` refuses what `json.loads` reads, a repeated key (the old side keeps the last value)
//!   and a number with a fraction or an exponent (the old side reads a float) among them; the refusal names each.
//!   Not established: what the old side writes on any of these. The refusal is contract hygiene, not a gate pass.
//! - An input whose identifiers include the reserved name `__k2_absent__` is refused (exit 2), as the projection does.
//! - `python` is the snapshot's own `python`, copied verbatim. K1's read of the snapshot refuses one whose `python` is
//!   not exactly 3.14.8 (`python_pinned`, kernel/src/k1/mod.rs); the projection checks the same release (`PYTHON`).
//!
//! The artifact's top-level keys are `python`, `basis`, `modules`, `gap_modules_files`, `view`, `gap_path`, `trees`,
//! `scopes` and `body_index`. Every inner object keeps the old producer's insertion order (the projection passes
//! them through verbatim), so every map a projected leaf iterates is a `PyDict`, never a hash map.
//!
//! Node identity is the tree's content digest plus the node's index in that tree. Two paths with identical bytes share
//! one tree, as the old core's tree cache does: the shared tree is the last parse of those bytes. That loses
//! per-path provenance in `body_index`; the loss is named old-core behaviour, ported as it is.

pub(crate) mod artifact;
mod domains;
pub(crate) mod identity;
pub(crate) mod py;
pub(crate) mod queries;
pub(crate) mod schema;
pub(crate) mod tree;
pub(crate) mod view;

use std::collections::{BTreeMap, HashMap};
use std::hash::Hash;

use crate::json::{self, Value};
use crate::k1::{self, Fail};

/// The reserved name the projection adds to every N(path), and which no input identifier may use.
pub const ABSENT: &str = "__k2_absent__";

/// The artifact's top-level keys, in the order the kernel writes them.
pub const ARTIFACT_KEYS: [&str; 9] =
    ["python", "basis", "modules", "gap_modules_files", "view", "gap_path", "trees", "scopes", "body_index"];

/// `trees.<path>`'s keys, in the old producer's order.
pub const TREE_KEYS: [&str; 8] = [
    "imports_with_path",
    "imports_package_read",
    "absolute_imports",
    "module_scope",
    "module_scope_nodes",
    "aliases",
    "bound_targets",
    "names",
];

/// The keys of each `names` entry, in the old producer's order: the four query modes, kept distinct.
pub const NAME_KEYS: [&str; 4] = ["bindings_of", "module_bindings", "module_scope_bindings", "bindings"];

/// The keys a `scopes.<path>` entry may hold, in the old producer's order. Each entry holds only the keys that apply
/// to its node class.
pub const SCOPE_KEYS: [&str; 7] =
    ["params", "body_statements", "names_bound_in", "scope_bindings", "walk_own", "own_nodes", "owned"];

/// A Python dict as the old core builds one. A key's first insertion fixes its position and a later insertion
/// replaces its value. Iteration is insertion order. The index serves lookups only and is never iterated.
#[derive(Clone, Debug)]
pub struct PyDict<K: Eq + Hash + Clone, V> {
    entries: Vec<(K, V)>,
    index: HashMap<K, usize>,
}

impl<K: Eq + Hash + Clone, V> PyDict<K, V> {
    pub fn new() -> Self {
        PyDict { entries: Vec::new(), index: HashMap::new() }
    }

    /// `d[k] = v`.
    pub fn insert(&mut self, k: K, v: V) {
        match self.index.get(&k) {
            Some(&i) => self.entries[i].1 = v,
            None => {
                self.index.insert(k.clone(), self.entries.len());
                self.entries.push((k, v));
            }
        }
    }

    pub fn get(&self, k: &K) -> Option<&V> {
        self.index.get(k).map(|&i| &self.entries[i].1)
    }

    /// `d.setdefault(k, v)`, returning the stored value.
    pub fn setdefault(&mut self, k: K, v: V) -> &mut V {
        let i = match self.index.get(&k) {
            Some(&i) => i,
            None => {
                self.index.insert(k.clone(), self.entries.len());
                self.entries.push((k, v));
                self.entries.len() - 1
            }
        };
        &mut self.entries[i].1
    }

    pub fn contains(&self, k: &K) -> bool {
        self.index.contains_key(k)
    }

    pub fn len(&self) -> usize {
        self.entries.len()
    }

    /// Insertion order.
    pub fn iter(&self) -> impl Iterator<Item = &(K, V)> {
        self.entries.iter()
    }
}

/// A tree's identity: the sha256 of its file's bytes (parse's `trees` value). Identical bytes share one tree.
#[derive(Clone, Debug, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct TreeId(pub String);

/// A node: its index in its tree's arena, in ast.walk order from the Module (index 0).
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct NodeId(pub u32);

// NodeRef and Tree are defined in tree.rs, View in view.rs, beside their impls (the closure gate's closure-impl:
// an impl's self type is a type the same file defines in the same scope); their paths here are unchanged
pub use tree::Tree;
pub use view::View;

/// The projection's three domains, computed from the input exactly as k2.py's domains() does.
pub struct Domains {
    /// path -> N(path), sorted by code point, ABSENT included.
    pub n: BTreeMap<String, Vec<String>>,
    /// path -> S(path): the FunctionDef, AsyncFunctionDef, ClassDef and Lambda nodes in ast.walk order.
    pub s: BTreeMap<String, Vec<NodeId>>,
    /// D_gap, sorted, empty strings dropped.
    pub d_gap: Vec<String>,
}

/// For K2, K3 and CTL: every parsed tree by its identity (identical bytes share one).
pub(crate) type Arenas = BTreeMap<TreeId, Tree>;

/// The four binding query modes. They stay four functions with no shared count.
///
/// `_bindings_of(tree, head)`: one walk of the whole tree, every scope.
pub fn bindings_of(t: &Tree, head: &str) -> u32 {
    queries::bindings_of(t, head)
}

/// `_scope_bindings(scope, name)`: the scope's own statements plus, for the Module, the global writes of functions
/// that declare the name global.
pub fn scope_bindings(t: &Tree, scope: NodeId, name: &str) -> u32 {
    queries::scope_bindings(t, scope, name)
}

/// `_module_bindings(tree, name)`: module scope. None when a reachable star import or a `global name` inside a
/// reachable def or class makes the count uncertain.
pub fn module_bindings(t: &Tree, name: &str) -> Option<u32> {
    queries::module_bindings(t, name)
}

/// `_bindings(tree, name)`: the Store-context Name and definition nodes binding the name, in ast.walk order.
pub fn bindings(t: &Tree, name: &str) -> Vec<NodeId> {
    queries::bindings(t, name)
}

/// A leading UTF-8 byte order mark: json.loads of bytes decodes them as utf-8-sig.
fn without_bom(b: &[u8]) -> &[u8] {
    b.strip_prefix(b"\xef\xbb\xbf").unwrap_or(b)
}

fn refuse(doc: &str, reason: &str) -> Fail {
    Fail(format!("k2: {doc}: {reason}"))
}

/// A JSON value Python can iterate (a str, a list or a dict).
fn iterable(v: &Value) -> bool {
    matches!(v, Value::Str(_) | Value::Arr(_) | Value::Obj(_))
}

/// A key of the declaration (or of a credential) that the old side iterates as `x.get(key) or []`.
fn iterated_or_refused(m: &[(String, Value)], key: &str, doc: &str) -> Result<(), Fail> {
    match json::get(m, key) {
        Some(v) if v.truthy() && !iterable(v) => {
            Err(refuse(doc, "a truthy value that is not iterable where the old side iterates (it raises there)"))
        }
        _ => Ok(()),
    }
}

/// Shapes the old side raises on, and what `json::parse_unique` refuses: a non-object declaration (`.get` raises in
/// _View.__init__), a truthy non-iterable at the four keys _View iterates, the same at a credential's `issuers`
/// (domains() iterates it), and a list or object at `module` or `name` of an `app_objects` list item, or at `method`
/// or `path` of a `public_routes` list item (_View.__init__ hashes those pairs; extract.py:224-225 at 343cd51a).
fn check_declaration(declaration: &[u8]) -> Result<(), Fail> {
    let decl = match json::parse_unique(without_bom(declaration)) {
        Ok(Value::Obj(m)) => m,
        Ok(_) => return Err(refuse("declaration", "not a JSON object (the old side raises on it)")),
        Err(e) => return Err(refuse("declaration", e.reason())),
    };
    for key in ["guards", "credentials", "app_objects", "public_routes"] {
        iterated_or_refused(&decl, key, "declaration")?;
    }
    if let Some(Value::Arr(creds)) = json::get(&decl, "credentials") {
        for c in creds {
            if let Value::Obj(cm) = c {
                iterated_or_refused(cm, "issuers", "declaration")?;
            }
        }
    }
    // _View.__init__ keys app_objects by (module, name) and public_routes by (method, path); only a list's items can
    // be objects (a string or an object there iterates to strings, which are filtered)
    for (key, fields) in [("app_objects", ["module", "name"]), ("public_routes", ["method", "path"])] {
        if let Some(Value::Arr(items)) = json::get(&decl, key) {
            for item in items {
                if let Value::Obj(m) = item
                    && fields.iter().any(|f| matches!(json::get(m, f), Some(Value::Arr(_) | Value::Obj(_))))
                {
                    return Err(refuse("declaration", "a list or object in a key the old side hashes (it raises there)"));
                }
            }
        }
    }
    Ok(())
}

/// The snapshot's `python`, verbatim. K1 has already read the document and refused any `python` but 3.14.8.
fn snapshot_python(snapshot: &[u8]) -> Result<String, Fail> {
    match json::parse(snapshot).ok().as_ref().and_then(|d| d.get("python")).and_then(Value::as_str) {
        Some(p) => Ok(p.to_string()),
        None => Err(refuse("snapshot", "no python string")),
    }
}

/// The snapshot's `schema`, verbatim. K1 has already read the document and refused any word but its two.
fn snapshot_word(snapshot: &[u8]) -> Result<String, Fail> {
    match json::parse(snapshot).ok().as_ref().and_then(|d| d.get("schema")).and_then(Value::as_str) {
        Some(w) => Ok(w.to_string()),
        None => Err(refuse("snapshot", "no schema string")),
    }
}

/// The K2 artifact as bytes, built fully in memory.
pub fn run(snapshot: &[u8], declaration: &[u8]) -> Result<Vec<u8>, Fail> {
    check_declaration(declaration)?;
    // K1 in process: its refusals are records inside its artifact, never a stop; only its setup errors stop K2
    let k1_artifact = k1::run(snapshot, declaration, None, None)?;
    let python = snapshot_python(snapshot)?;
    let k1 = json::parse(&k1_artifact).map_err(|e| refuse("k1 artifact", e.reason()))?;
    let decl = json::parse_unique(without_bom(declaration)).map_err(|e| refuse("declaration", e.reason()))?;
    artifact::build(python, k1, &decl)
}

/// For K3 and CTL: what K2 reads an input into, before any domain is drawn.
#[allow(dead_code)]
pub(crate) struct Loaded {
    /// The snapshot's `python`, verbatim (K3).
    pub python: String,
    /// extract._View's index (K3, CTL).
    pub view: View,
    /// The parsed trees (K3, CTL).
    pub arenas: Arenas,
    /// The parse gaps' paths, in parse order (K3, CTL).
    pub gap_paths: Vec<String>,
    /// The declaration as parsed (K3, CTL).
    pub decl: Value,
    /// The sorted paths of K1's ingest source_files, skipped rows included: _View.repo_paths, extract.py:221 (CTL).
    pub repo_paths: Vec<String>,
    /// K1's parse record's refusals, in K1's order (k4a).
    pub parse_refusals: Vec<Value>,
    /// K1's parse record's gaps, each an object with `path`, `line` and `class`, in K1's order (k4a).
    pub parse_gaps: Vec<Value>,
    /// K1's ingest source rows joined to the snapshot's entries (k4a, rfa_cred).
    pub sources: SourceRows,
}

/// For K3 and CTL: `run`'s steps up to the View and the arenas, through the same helper `build` uses. It never draws
/// the domains, so the absent-name refusal is K2's artifact's alone. It also joins K1's source rows to the snapshot's
/// entries (`SourceRows`), refusing a source row without its entry and passing over an entry that is not a source row.
#[allow(dead_code)]
pub(crate) fn load(snapshot: &[u8], declaration: &[u8]) -> Result<Loaded, Fail> {
    load_held(snapshot, declaration, None)
}

/// `load`, with the snapshot schema table's bytes where one is handed (the facts word's Python line, by the pinned
/// table of its name, schema.rs): after the first stage has read the snapshot, the table's form is held against the
/// snapshot's own schema word, else the table's stop; then every tree is walked against it (tree.rs `build`), before
/// any maker runs. With none handed it is `load`, and nothing is tested.
pub(crate) fn load_held(snapshot: &[u8], declaration: &[u8], table: Option<&[u8]>) -> Result<Loaded, Fail> {
    check_declaration(declaration)?;
    let k1_artifact = k1::run(snapshot, declaration, None, None)?;
    let python = snapshot_python(snapshot)?;
    let k1 = json::parse(&k1_artifact).map_err(|e| refuse("k1 artifact", e.reason()))?;
    let decl = json::parse_unique(without_bom(declaration)).map_err(|e| refuse("declaration", e.reason()))?;
    // K1 writes `parse.refusals` always and `parse.gaps` only when it is non-empty (k1/parse.rs)
    let parse_refusals: Vec<Value> = match k1.get("parse").and_then(|r| r.get("refusals")) {
        Some(Value::Arr(items)) => items.clone(),
        _ => Vec::new(),
    };
    let parse_gaps: Vec<Value> = match k1.get("parse").and_then(|r| r.get("gaps")) {
        Some(Value::Arr(items)) => items.iter().filter(|g| matches!(g, Value::Obj(_))).cloned().collect(),
        _ => Vec::new(),
    };
    let schema = match table {
        Some(bytes) => Some(schema::read(bytes, &snapshot_word(snapshot)?)?),
        None => None,
    };
    let (view, arenas, gap_paths, ingest) = artifact::view_of(k1, schema.as_ref())?;
    let mut repo_paths: Vec<String> = match ingest.get("source_files") {
        Some(Value::Arr(rows)) => {
            rows.iter().filter_map(|r| r.get("path").and_then(Value::as_str)).map(str::to_string).collect()
        }
        _ => Vec::new(),
    };
    repo_paths.sort();
    let sources = join_sources(snapshot, &ingest)?;
    Ok(Loaded { python, view, arenas, gap_paths, decl, repo_paths, parse_refusals, parse_gaps, sources })
}

/// One source row of K1's ingest (`ingest.source_files`, in K1's order) with what the snapshot holds for its path.
/// `path`, `sha256` and `in_root` are K1's, never computed here. A capped row has no digest or readings.
/// `skipped` is true when the bytes are unavailable because either K1 skipped the row or a cap left it unread.
/// `bytes` is the entry's decoded `content_b64`, None for a skipped row. `tree` and `error` are the entry's readings,
/// read as K1 reads them (a `tree` in node form, an `error` that is not null), for a row whose path ends `.py`; both
/// are None for any other row. `line_starts` is the entry's optional `logical_line_starts`, where each logical line
/// of the file begins, held to its form by K1 (`k1::line_starts`): read for a `.py` row of a snapshot under the next
/// schema word only; None for any other row, and where the member is absent or null (the file does not say).
/// Consumer: the k4a and rfa_cred modules, and the Python half's statement maker.
#[allow(dead_code)]
pub(crate) struct SourceRow {
    pub path: String,
    pub sha256: Option<String>,
    pub in_root: bool,
    pub skipped: bool,
    pub bytes: Option<Vec<u8>>,
    pub tree: Option<Value>,
    pub error: Option<Value>,
    pub line_starts: Option<Vec<(i64, i64)>>,
}

/// K1's source rows joined to the snapshot, in K1's order. The join refuses one way: a source row without a snapshot
/// entry refuses, and a snapshot entry that is not a source row is passed over, its bytes and its tree unread. K1 has
/// already judged such an entry: `read_snapshot` (kernel/src/k1/mod.rs) drops `declaration.json`, and
/// `ingest::ingest` (kernel/src/k1/ingest.rs) refuses the file. A skipped row is a source row whose bytes are not kept.
/// Memory: after the join `load` has parsed the snapshot three times (K1's run, the `python` read and the join), and
/// while `Loaded` lives it keeps the bytes of each row that is not skipped and the tree value of each `.py` row.
/// Consumer: the k4a and rfa_cred modules.
#[allow(dead_code)]
pub(crate) struct SourceRows {
    pub rows: Vec<SourceRow>,
}

/// The lookup's answer for a `.py` source row the snapshot tool could not parse (an `error` of kind `SyntaxError`,
/// `ValueError` or `RecursionError`): the row has no tree, and that is a value, not a refusal.
/// Consumer: the k4a module.
#[allow(dead_code)]
pub(crate) struct Unread;

/// The join behind `Loaded.sources`: each row of `ingest.source_files` with its snapshot entry, `files[path]`.
fn join_sources(snapshot: &[u8], ingest: &Value) -> Result<SourceRows, Fail> {
    let doc = json::parse(snapshot).map_err(|e| refuse("snapshot", e.reason()))?;
    let files = match doc.get("files") {
        Some(Value::Obj(m)) => m,
        _ => return Err(refuse("snapshot", "no files object")),
    };
    let next = doc.get("schema").and_then(Value::as_str) == Some(k1::NEXT_SCHEMA);
    let mut rows = Vec::new();
    if let Some(Value::Arr(listed)) = ingest.get("source_files") {
        for r in listed {
            let (path, in_root) = match (r.get("path"), r.get("in_root")) {
                (Some(Value::Str(p)), Some(Value::Bool(b))) => (p.clone(), *b),
                _ => return Err(refuse("k1 artifact", "a source row without its path, sha256 or in_root")),
            };
            let entry = match json::get(files, &path) {
                Some(e) => e,
                None => return Err(refuse("snapshot", "a source row without its entry")),
            };
            // K1 validates the cap outcome and absence of payload before emitting a capped row.
            let sha256 = match (r.get("sha256"), r.get("capped").and_then(Value::as_str)) {
                (Some(Value::Str(d)), None) => d.clone(),
                (None, Some(cap)) if next && entry.get("outcome").and_then(|o| o.get("word")).and_then(Value::as_str) == Some(cap) => {
                    rows.push(SourceRow {
                        path, sha256: None, in_root, skipped: true, bytes: None,
                        tree: None, error: None, line_starts: None,
                    });
                    continue;
                }
                _ => return Err(refuse("k1 artifact", "a source row without its path, sha256 or in_root")),
            };
            let skipped = r.get("skipped").is_some_and(Value::truthy);
            let bytes = if skipped {
                None
            } else {
                match entry.get("content_b64") {
                    Some(Value::Str(text)) => match crate::base64::decode(text) {
                        Some(d) => Some(d),
                        None => return Err(refuse("snapshot", "an entry's content_b64 is not base64")),
                    },
                    _ => return Err(refuse("snapshot", "an entry without content_b64")),
                }
            };
            let (tree, error) = if path.ends_with(".py") {
                (
                    entry.get("tree").filter(|t| t.is_node()).cloned(),
                    entry.get("error").filter(|e| !matches!(e, Value::Null)).cloned(),
                )
            } else {
                (None, None)
            };
            let line_starts = match entry.get("logical_line_starts") {
                Some(v) if next && path.ends_with(".py") => match k1::line_starts(v) {
                    Some(list) => list,
                    None => return Err(refuse("snapshot", "an entry with a member its schema word does not list (a corrupt snapshot)")),
                },
                _ => None,
            };
            rows.push(SourceRow { path, sha256: Some(sha256), in_root, skipped, bytes, tree, error, line_starts });
        }
    }
    Ok(SourceRows { rows })
}

/// The tree of a source row, by its path. It is a lookup: the kernel does not parse Python. It returns the snapshot
/// tool's reading of the decoded TEXT: tools/py_ast_snapshot.py's function `snapshot` decodes a file's bytes as UTF-8
/// (:96) and gives the text to `ast.parse` (:101), the numbers being that file's at sha256 627504b4, where the old
/// core's two census functions hand the parser the file's bytes. Outside this reading, by three properties that can be
/// tested on an input: a `.py` file whose first two lines hold a coding declaration (the two readings can agree
/// there), one that starts with a byte order mark, and one whose bytes are not UTF-8 (K1's ingest refuses that file,
/// so it is never a source row). The two readings may differ on other inputs. Not established: that these are all
/// the inputs where the two readings differ. Work that would establish it: the host census the design names.
/// `Unread` is a capped `.py` row or a `.py` row the tool could not parse
/// (`SyntaxError`, `ValueError`, `RecursionError`). It refuses a path
/// that is not a source row, a row with neither reading (one not ending `.py`), a `MemoryError` (as K1 words it), an
/// error of an unknown kind, and a tree `tree::build` refuses. It keeps nothing between calls.
/// Consumer: the k4a module.
#[allow(dead_code)]
pub(crate) fn source_tree(rows: &SourceRows, path: &str) -> Result<Result<Tree, Unread>, Fail> {
    let row = match rows.rows.iter().find(|r| r.path == path) {
        Some(r) => r,
        None => return Err(refuse("sources", "a path that is not a source row")),
    };
    if row.sha256.is_none() && path.ends_with(".py") {
        return Ok(Err(Unread));
    }
    if let (Some(form), Some(digest)) = (&row.tree, &row.sha256) {
        return Ok(Ok(tree::build(TreeId(digest.clone()), form.clone(), None)?));
    }
    let error = match &row.error {
        Some(e) => e,
        None => return Err(refuse("snapshot", "a source row without a reading")),
    };
    match error.get("kind").and_then(Value::as_str) {
        Some("SyntaxError" | "ValueError" | "RecursionError") => Ok(Err(Unread)),
        Some("MemoryError") => Err(refuse("snapshot", "parser_stack_limit (the old core raises, no refusal to word)")),
        _ => Err(refuse("snapshot", "an error of an unknown kind")),
    }
}

#[cfg(test)]
mod join_tests {
    use super::*;

    const SNAPSHOT: &[u8] = br#"{
        "schema": "assure.py-ast-snapshot/v2",
        "files": {
            "portal/views.py": {"outcome":{"word":"not_read_input_cap"}},
            "static/chart.png": {"outcome":{"word":"over_size_cap"}},
            "requirements.txt": {"content_b64":"aGk="}
        }
    }"#;

    #[test]
    fn joins_capped_inventory_without_payload_or_digest() {
        let ingest = json::parse(br#"{"source_files":[
            {"path":"portal/views.py","in_root":true,"capped":"not_read_input_cap"},
            {"path":"static/chart.png","in_root":false,"capped":"over_size_cap"},
            {"path":"requirements.txt","in_root":false,"sha256":"hash-from-k1"}
        ]}"#).unwrap();
        let rows = join_sources(SNAPSHOT, &ingest).unwrap_or_else(|err| panic!("{}", err.0));
        assert_eq!(rows.rows.len(), 3);
        for row in &rows.rows[..2] {
            assert!(row.skipped && row.sha256.is_none() && row.bytes.is_none() && row.tree.is_none());
        }
        assert!(rows.rows[0].in_root);
        assert!(!rows.rows[1].in_root);
        assert!(matches!(source_tree(&rows, "portal/views.py"), Ok(Err(Unread))));
        assert!(source_tree(&rows, "static/chart.png").is_err());
        assert_eq!(rows.rows[2].sha256.as_deref(), Some("hash-from-k1"));
        assert_eq!(rows.rows[2].bytes.as_deref(), Some(b"hi".as_slice()));
    }

    #[test]
    fn rejects_missing_digest_without_matching_cap() {
        for row in [
            br#"{"source_files":[{"path":"static/chart.png","in_root":false}]}"#.as_slice(),
            br#"{"source_files":[{"path":"static/chart.png","in_root":false,"capped":"not_read_input_cap"}]}"#.as_slice(),
        ] {
            let ingest = json::parse(row).unwrap();
            assert!(join_sources(SNAPSHOT, &ingest).is_err());
        }
    }
}
