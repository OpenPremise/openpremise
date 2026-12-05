//! THE RELEASE-STORE MARK, over the facts document the Python half writes: a function from the facts and the paths
//! of the modules the answer reads to every store or deletion on a module of the releases or of the interpreter's
//! library, or on a class or function reached from one by attribute loads, each with its file and line. It decides
//! no word; a line that asks it reads what it returns. FastAPI's asking line reads this mark. Django's and Flask's
//! lines do not read it until it is counted for them. No line asks it at this head.
//!
//! THE LIST (`RELEASE_IMPORT_NAMES`, and the interpreter's library): the packages the subjects of FastAPI's IDENT-1
//! premises name (the claims table's `under` items naming a premise, as an answer's `held_at` prints them) and the
//! line's own release slot, each by its IMPORT name, which is not its distribution name: an import name stands on
//! the list only where it is shown from the release archive's own top-level names (its `top_level.txt` or the
//! top-level paths of its list of installed files), the archive held by its sum and named. `fastapi` and
//! `starlette` are on it, each shown from its release's PUBLISHED WHEEL's RECORD, the wheel held by its registry
//! sum (the list's doc comment); a name is never guessed.
//! The interpreter's library is its handed table of library names
//! (kernel/tables/3.14.8/interpreter-library-names.json, its `names`), and `builtins`. The table is HANDED AT RUN
//! TIME by the caller, as its bytes, the bytes the facts word hands the half under the table's name with its sum;
//! the mark includes no file at build time, and the caller holds the bytes to their sum before it hands them. The
//! restated statements' first clause names "the code of pydantic, pydantic-core, typing-inspection and
//! opentelemetry-api that the releases' code runs on that path": those four join the list, by the same program, the
//! day the restated rows land. Nothing is added to the list by hand.
//!
//! TOLD MODULE: a name whose binding site is known, its target `outside_input`, and its `qualified` name's top part
//! an import name of the list (an `import X`, `import X.Y`, `import X.Y as m`, or `from X[.Y] import N`). A binding
//! site not told is not read further: its stores are not this mark's.
//!
//! `release_store` (THE MARK): every store or deletion, of an attribute or an item, in a module the answer reads,
//! whose target's root chain begins at a told module's name and goes through attribute loads only (a reference of the
//! form `attribute_chain`, or `subscript_on_chain` for an item), returned with its place, its kind, the package, the
//! list it is on, the root's qualified name, and ONE OF TWO WORDS:
//! - `namespace`: an attribute store or deletion on a told module, or on a class or function reached from one by
//!   attribute loads; and an item store or deletion whose target is such an object's `__dict__` (the last part of the
//!   root's qualified name and the chain's loads). The half does not tell whether the object an attribute chain
//!   reaches is a module, a class or a function, so every attribute store is this word: the safe side.
//! - `data`: an item store or deletion on any other object reached from a told module by attribute loads
//!   (`os.environ["X"] = "1"`); and an attribute store on an object the half tells is neither a module, a class nor a
//!   function, which no fact of this head tells, so no attribute store is this word today.
//!
//! NOT MARKED, and why: a store on a value a call returns (`X.f().a = v`, of the form `other_root`): the call's result
//! is an ordinary value, the reach reading's rule; a store on a name of the application's own files (a binding site
//! whose target is not `outside_input`); a load, or a call, alone. AND, so that nobody reads this mark as the whole
//! of the protection: a store on a told module through `setattr`, `__setattr__`, `vars()` or a `__dict__` method is
//! NOT this mark's; it is withheld today by the half's own gaps (`attribute_write_dynamic`,
//! `namespace_write_dynamic`), each a cell of the binding table with that gap named.
//!
//! WHAT IT READS. syn.reference (context, form, dotted, path, line) of the files the answer reads, and the
//! syn.binding_site at a store's reference (reference, target, qualified). A fact of those kinds whose status is not
//! `known`, and which the mark would read, stops it: it returns `Unread` with that fact's id and nothing found, never
//! a guessed answer, as the write readings do.

use std::collections::HashMap;

use super::reach::Kind;
use super::writes::Unread;
use crate::json::{self, Value};

/// The releases' import names on the list, each with its published wheel (file name and registry sum) and the
/// wheel's member it is shown from, its RECORD: the RECORD's top-level path segments other than the dist-info
/// folder are the import names the wheel installs, one each here. Read from the printed listing of the two wheels,
/// sha256 88abd773f74dafc736e40c6c5310cb77fc531ca0dbe79eb7650ad69ab1430a57, held outside the tree. The names are
/// shown from the PUBLISHED WHEELS (their RECORD files), while the premises' footings stand on the SOURCE archives;
/// that a wheel and the source archive are one release is the registry's naming, SAID AND NOT PROVED.
pub const RELEASE_IMPORT_NAMES: [(&str, &str, &str); 2] = [
    (
        "fastapi",
        "fastapi-0.162.0-py3-none-any.whl sha256 3785963de305dd09912426cb81f2d230fce98ab3521cdfe97265c8d14983128c",
        "fastapi-0.162.0.dist-info/RECORD",
    ),
    (
        "starlette",
        "starlette-1.10.0-py3-none-any.whl sha256 478c0ab3b4ced6e82719849c118fa406f0278a3499c1a898cd15cd31bdc38ce4",
        "starlette-1.10.0.dist-info/RECORD",
    ),
];

/// The builtins module's import name, on the interpreter's list beside the table's names.
pub const BUILTINS: &str = "builtins";

/// The list a told module's package is on.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum List {
    Release,
    Interpreter,
}

impl List {
    pub fn word(self) -> &'static str {
        match self {
            List::Release => "release",
            List::Interpreter => "interpreter",
        }
    }
}

/// The mark's two words.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Word {
    Namespace,
    Data,
}

impl Word {
    pub fn word(self) -> &'static str {
        match self {
            Word::Namespace => "namespace",
            Word::Data => "data",
        }
    }
}

/// One store or deletion the mark returns.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ReleaseStore {
    pub path: String,
    pub line: i64,
    pub delete: bool,
    pub kind: Kind,
    pub package: String,
    pub list: List,
    pub root: String,
    pub word: Word,
}

/// The interpreter's library names, from the table's bytes its caller hands at run time; a table that does not read
/// stops the mark.
pub fn library_names(table: &[u8]) -> Result<Vec<String>, Unread> {
    let bad = || Unread("kernel/tables/3.14.8/interpreter-library-names.json".to_string());
    let doc = json::parse(table).map_err(|_| bad())?;
    let Some(Value::Arr(names)) = doc.get("names") else { return Err(bad()) };
    names.iter().map(|n| n.as_str().map(str::to_string).ok_or_else(bad)).collect()
}

/// The list an import name's package is on, where it is on one.
fn listed(top: &str, library: &[String]) -> Option<List> {
    if RELEASE_IMPORT_NAMES.iter().any(|(n, _, _)| *n == top) {
        return Some(List::Release);
    }
    if top == BUILTINS || library.iter().any(|n| n == top) {
        return Some(List::Interpreter);
    }
    None
}

struct Fact<'a> {
    id: &'a str,
    kind: &'a str,
    known: bool,
    values: &'a Value,
}

impl<'a> Fact<'a> {
    fn s(&self, k: &str) -> Option<&'a str> {
        self.values.get(k).and_then(Value::as_str)
    }
}

/// The hash part of an id (`kind:hash`).
fn hash(id: &str) -> &str {
    id.split_once(':').map_or(id, |(_, h)| h)
}

/// THE MARK: every store or deletion on a told module's name through attribute loads only, in a module the answer
/// reads, in the document's order; `library_table` is the bytes of the interpreter's table of library names, handed
/// by the caller.
pub fn release_store(list: &[Value], paths: &[&str], library_table: &[u8]) -> Result<Vec<ReleaseStore>, Unread> {
    let library = library_names(library_table)?;
    let mut facts = Vec::with_capacity(list.len());
    let mut by_id: HashMap<&str, usize> = HashMap::new();
    for f in list {
        let (Some(id), Some(kind), Some(status), Some(values)) =
            (f.get("id").and_then(Value::as_str), f.get("kind").and_then(Value::as_str),
             f.get("status").and_then(Value::as_str), f.get("values"))
        else {
            return Err(Unread("an entry of the facts list that is no fact".to_string()));
        };
        by_id.entry(id).or_insert(facts.len());
        facts.push(Fact { id, kind, known: status == "known", values });
    }
    let mut out = Vec::new();
    for r in facts.iter().filter(|f| f.kind == "syn.reference") {
        let Some(path) = r.s("path") else { continue };
        if !paths.contains(&path) {
            continue;
        }
        if !r.known {
            return Err(Unread(r.id.to_string()));
        }
        let delete = match r.s("context") {
            Some("store" | "update") => false,
            Some("delete") => true,
            _ => continue,
        };
        let kind = match r.s("form") {
            Some("attribute_chain") => Kind::Attribute,
            Some("subscript_on_chain") => Kind::Item,
            _ => continue,
        };
        let site = format!("syn.binding_site:{}", hash(r.id));
        let Some(bs) = by_id.get(site.as_str()).map(|&n| &facts[n]) else { continue };
        if !bs.known || bs.s("reference") != Some(r.id) {
            return Err(Unread(bs.id.to_string()));
        }
        if bs.s("target") != Some("outside_input") {
            continue;
        }
        let Some(qualified) = bs.s("qualified") else { return Err(Unread(bs.id.to_string())) };
        let top = qualified.split('.').next().unwrap_or(qualified);
        let Some(on) = listed(top, &library) else { continue };
        let dotted = r.s("dotted").ok_or_else(|| Unread(r.id.to_string()))?;
        let word = match kind {
            Kind::Attribute => Word::Namespace,
            Kind::Item => {
                // the object the item is stored on: the root's qualified name and every part the chain loads
                let last = dotted.split('.').skip(1).last();
                let last = last.unwrap_or_else(|| qualified.rsplit('.').next().unwrap_or(""));
                if last == "__dict__" { Word::Namespace } else { Word::Data }
            }
        };
        out.push(ReleaseStore {
            path: path.to_string(),
            line: match r.values.get("line") {
                Some(Value::Int(x)) => x.parse().unwrap_or(0),
                _ => 0,
            },
            delete,
            kind,
            package: top.to_string(),
            list: on,
            root: qualified.to_string(),
            word,
        });
    }
    Ok(out)
}
