//! The maker `interpreter_files`: one fact of `pysyn.interpreter_file_release` for each file of a closed list that
//! states the interpreter releases the application is meant for, or in its place one gap of the construct
//! `pysyn.interpreter_file_not_read` naming the file. FACTS ONLY: no rule set reads the kind.
//!
//! THE KIND'S OWN SENTENCE (the kinds file's form gives a kind no member for one, so it stands here): the fact holds
//! the set of releases ONE file of the repository states, written as one canonical set text, not what runs; its
//! identity `file` is the entry's path as the snapshot lists it, its value `set` the text; no row of a rule set binds
//! or tests it in this unit. Files that state different sets give one fact each: nothing here intersects them.
//!
//! THE FILES, a closed list, each name matched exactly, case and all. CONTAINER FILES (`Dockerfile`, every
//! `Dockerfile.<anything>`, every `<anything>.Dockerfile`, `Containerfile`) are read at every depth. Every other file
//! is read at a PLACE: the top of the repository, and directly inside each folder the declaration's `app_roots`
//! names, each item with its slashes stripped (the shared reading, `modules::listed_and_roots`); a place named twice
//! is read once, and nothing deeper is read. `.python-version`: its first line not empty, trimmed. `runtime.txt`: its
//! first line not empty, `python-<V>`. `.tool-versions`: the one line whose first word is `python`, its second word
//! (more words on that line: a gap). Container files: each `FROM [--platform=<x>] [docker.io/][library/]python:<tag>
//! [AS <name>]` line, the tag; two or more such lines are one fact where their sets are equal and a gap where not; an
//! image or tag holding `$` is a gap, no tag a gap, another image states nothing. `Pipfile`: `python_version` and
//! `python_full_version` of its `[requires]` table. `pyproject.toml`: `requires-python` of `[project]` and `python`
//! of `[tool.poetry.dependencies]`. Two keys of one file: the intersection of their sets, empty a gap. A key's value
//! that is no one-line quoted text: a gap. `setup.cfg`: `python_requires` of `[options]`, to the line's end, trimmed.
//! `setup.py`: the keyword `python_requires` of each call whose callee is the name or the attribute `setup`, read
//! from the file's tree in the snapshot; a value that is no one text, or two such calls with different values, a gap.
//! A file of the list absent, or stating nothing of these: no fact and no gap. A table is read by its header line
//! alone; no TOML or INI beyond these keys is read.
//!
//! THE FORMS, a closed list, the comparison read as PEP 440 reads it with a version padded with zeros to three
//! numbers; every other text is a gap. The set text is a half-open interval `>=A.B.C,<D.E.F`, a side left out where
//! the set has no bound there. In a file that names what is deployed (`.python-version`, `runtime.txt`, a
//! `.tool-versions` line, a container tag, Pipfile's two keys) only bare numbers are read: `X.Y.Z` the one release,
//! `X.Y` the whole line `>=X.Y.0,<X.(Y+1).0`, `X` the whole major; a tag's text after a hyphen is not read. In the
//! other keys only comparisons are read, joined by commas, white space around an operator or a comma read: `>=`,
//! `>`, `<=`, `<` with X.Y or X.Y.Z, `==X.Y.Z`, `==X.Y` (the one release X.Y.0), `==X.Y.*`, `~=X.Y`, `~=X.Y.Z`,
//! `^X.Y` and `^X.Y.Z` with X at least 1; `!=` anywhere, and an empty interval, are gaps.
//!
//! THE GAP. Reason `unsupported` (a value outside the forms, or a file of the list that gives no one set): its field
//! operand the file's path and every other operand null but the construct's own. Reason `bound_exhausted` (a file of
//! the list whose bytes a bound kept from this maker): `path`, `withholds_path` and the field operand the file, `cap`
//! null. Two bounds keep a file's bytes: the load's bound on a file that is no `.py` file (K1's `file_bytes_bound`,
//! kernel/vocab/K1-REFUSALS.json: such a source row is `skipped`, its bytes not kept) and the snapshot tool's cap on
//! an entry (`over_size_cap` or `not_read_input_cap`: the entry holds a cap's word and no bytes). A `setup.py` over
//! the load's bound refuses the input before any maker runs. Written by the module-name maker's gap function
//! (`modules::gap`) and put in the shared form by `modules::finish`, as the declared release's maker writes its own.
//!
//! It reads the checked vocabulary list, the declaration as the load parsed it (`app_roots`), the load's source rows
//! (a path, its bytes or none, its tree) and the handed file list's cap words, and nothing else: no step's facts, no
//! table, no clock. It holds no state between calls and gives no fact an id; the driver numbers its gaps. Its stops,
//! each a fault of ours: its kind not declared with the operands this code writes, in this order; the gap kind not
//! declared with the operands the gap code writes (`modules::finish`); the driver handing it another stage's input.

use super::modules::{self, Draft};
use crate::eval::kinds::KindList;
use crate::json::Value;
use crate::trunk::step::{Handed, Input, Made, Returned, Status, Stop};

/// The kind made, with its operands in the declared order.
const KIND: &str = "pysyn.interpreter_file_release";
const OPERANDS: [&str; 2] = ["file", "set"];

/// The construct of the gap, and its extent.
const NOT_READ: &str = "pysyn.interpreter_file_not_read";
const EXTENT: &str = "input";

/// The cap words of the snapshot tool that keep an entry's bytes from the load.
const CAP_WORDS: [&str; 2] = ["over_size_cap", "not_read_input_cap"];

/// The kind's declaration held to what this code writes.
fn held(kinds: &KindList) -> Result<(), Stop> {
    let decl = kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == KIND).ok_or(Stop)?;
    if decl.operands.iter().map(|o| o.name.as_str()).eq(OPERANDS.iter().copied()) { Ok(()) } else { Err(Stop) }
}

/// Which file of the list a name is.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub(crate) enum FileKind {
    PythonVersion,
    Runtime,
    ToolVersions,
    Container,
    Pipfile,
    Pyproject,
    SetupCfg,
    SetupPy,
}

/// A file's kind by its last part alone: the container files by name, every other by the exact name.
pub(crate) fn kind_of_name(name: &str) -> Option<FileKind> {
    match name {
        ".python-version" => Some(FileKind::PythonVersion),
        "runtime.txt" => Some(FileKind::Runtime),
        ".tool-versions" => Some(FileKind::ToolVersions),
        "Pipfile" => Some(FileKind::Pipfile),
        "pyproject.toml" => Some(FileKind::Pyproject),
        "setup.cfg" => Some(FileKind::SetupCfg),
        "setup.py" => Some(FileKind::SetupPy),
        "Dockerfile" | "Containerfile" => Some(FileKind::Container),
        _ if name.starts_with("Dockerfile.") && name.len() > "Dockerfile.".len() => Some(FileKind::Container),
        _ if name.ends_with(".Dockerfile") && name.len() > ".Dockerfile".len() => Some(FileKind::Container),
        _ => None,
    }
}

/// The file's kind where the path is read: a container file at any depth, any other only at a place.
pub(crate) fn kind_at(path: &str, roots: &[String]) -> Option<FileKind> {
    let (folder, name) = match path.rfind('/') {
        Some(i) => (&path[..i], &path[i + 1..]),
        None => ("", path),
    };
    let k = kind_of_name(name)?;
    if k == FileKind::Container || folder.is_empty() || roots.iter().any(|r| r == folder) {
        Some(k)
    } else {
        None
    }
}

/// A half-open interval of releases, each bound three numbers; none where the set has no bound there.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub(crate) struct Set {
    pub lo: Option<[u64; 3]>,
    pub hi: Option<[u64; 3]>,
}

impl Set {
    const ALL: Set = Set { lo: None, hi: None };

    fn and(self, o: Set) -> Set {
        let lo = match (self.lo, o.lo) {
            (Some(a), Some(b)) => Some(a.max(b)),
            (a, b) => a.or(b),
        };
        let hi = match (self.hi, o.hi) {
            (Some(a), Some(b)) => Some(a.min(b)),
            (a, b) => a.or(b),
        };
        Set { lo, hi }
    }

    fn empty(self) -> bool {
        matches!((self.lo, self.hi), (Some(l), Some(h)) if l >= h)
    }

    /// The canonical text.
    pub fn text(self) -> String {
        let v = |x: [u64; 3]| format!("{}.{}.{}", x[0], x[1], x[2]);
        match (self.lo, self.hi) {
            (Some(l), Some(h)) => format!(">={},<{}", v(l), v(h)),
            (Some(l), None) => format!(">={}", v(l)),
            (None, Some(h)) => format!("<{}", v(h)),
            (None, None) => String::new(),
        }
    }
}

/// One to three parts of ASCII digits, split at full stops; none where the text is not of that form or a part does
/// not fit.
fn numbers(text: &str) -> Option<Vec<u64>> {
    let parts: Vec<&str> = text.split('.').collect();
    if parts.is_empty() || parts.len() > 3 {
        return None;
    }
    parts
        .iter()
        .map(|p| if !p.is_empty() && p.bytes().all(|b| b.is_ascii_digit()) { p.parse::<u64>().ok() } else { None })
        .collect()
}

fn next(x: [u64; 3], at: usize) -> Option<[u64; 3]> {
    let mut y = [0u64; 3];
    y[..at].copy_from_slice(&x[..at]);
    y[at] = x[at].checked_add(1)?;
    Some(y)
}

fn pad(n: &[u64]) -> [u64; 3] {
    [n[0], n.get(1).copied().unwrap_or(0), n.get(2).copied().unwrap_or(0)]
}

/// A bare version in a file that names what is deployed: `X`, `X.Y` or `X.Y.Z`, read as the whole line it names.
pub(crate) fn bare(text: &str) -> Option<Set> {
    let n = numbers(text)?;
    let lo = pad(&n);
    Some(Set { lo: Some(lo), hi: Some(next(lo, n.len() - 1)?) })
}

/// A container tag: its leading bare version, whatever follows a hyphen not read.
pub(crate) fn tag(text: &str) -> Option<Set> {
    let head = text.split('-').next().unwrap_or("");
    bare(head)
}

/// One comparison of the list.
fn comparison(c: &str) -> Option<Set> {
    let c = c.trim();
    let (op, rest) = ["~=", "==", ">=", "<=", "!=", ">", "<", "^"].iter().find_map(|op| c.strip_prefix(op).map(|r| (*op, r.trim())))?;
    if op == "==" {
        if let Some(stem) = rest.strip_suffix(".*") {
            let n = numbers(stem)?;
            if n.len() != 2 {
                return None;
            }
            let lo = pad(&n);
            return Some(Set { lo: Some(lo), hi: Some(next(lo, 1)?) });
        }
    }
    let n = numbers(rest)?;
    if n.len() < 2 {
        return None;
    }
    let v = pad(&n);
    match op {
        ">=" => Some(Set { lo: Some(v), hi: None }),
        ">" => Some(Set { lo: Some(next(v, 2)?), hi: None }),
        "<" => Some(Set { lo: None, hi: Some(v) }),
        "<=" => Some(Set { lo: None, hi: Some(next(v, 2)?) }),
        "==" => Some(Set { lo: Some(v), hi: Some(next(v, 2)?) }),
        "~=" => Some(Set { lo: Some(v), hi: Some(next(v, n.len() - 2)?) }),
        "^" if v[0] >= 1 => Some(Set { lo: Some(v), hi: Some(next(v, 0)?) }),
        _ => None,
    }
}

/// A list of comparisons joined by commas: the intersection of each, none where one is outside the list or the
/// intersection is empty.
pub(crate) fn comparisons(text: &str) -> Option<Set> {
    let mut s = Set::ALL;
    for c in text.split(',') {
        s = s.and(comparison(c)?);
    }
    if s.empty() || s == Set::ALL { None } else { Some(s) }
}

/// What one file says: nothing, one set, or a gap of the reason `unsupported`.
#[derive(Debug, PartialEq, Eq)]
pub(crate) enum Said {
    Nothing,
    One(Set),
    Unread,
}

fn of(s: Option<Set>) -> Said {
    s.map_or(Said::Unread, Said::One)
}

fn first_line(text: &str) -> Option<&str> {
    text.lines().map(str::trim).find(|l| !l.is_empty())
}

/// The value of a key in one table, by the table's header line alone: each line `key = value` (or `key: value`
/// where `colon`), the value as the rest of the line, trimmed. Two lines of the key: none of the two is read.
fn table_values<'t>(text: &'t str, header: &str, key: &str, colon: bool) -> Vec<&'t str> {
    let mut inside = false;
    let mut out = Vec::new();
    for line in text.lines() {
        let t = line.trim();
        if t.starts_with('[') {
            inside = t == header;
            continue;
        }
        if !inside {
            continue;
        }
        let Some(rest) = t.strip_prefix(key) else { continue };
        let rest = rest.trim_start();
        if let Some(v) = rest.strip_prefix('=').or_else(|| if colon { rest.strip_prefix(':') } else { None }) {
            out.push(v.trim());
        }
    }
    out
}

/// A one-line quoted text: `"..."` or `'...'`, the same quote not inside; none for any other value.
fn quoted(v: &str) -> Option<&str> {
    for q in ['"', '\''] {
        if let Some(inner) = v.strip_prefix(q).and_then(|r| r.strip_suffix(q)) {
            if !inner.contains(q) && !v.starts_with("\"\"\"") && !v.starts_with("'''") {
                return Some(inner);
            }
        }
    }
    None
}

/// Two keys of one file: each read by `read`, both present their intersection, empty a gap.
fn keys(values: [Vec<&str>; 2], read: fn(&str) -> Option<Set>) -> Said {
    let mut s = Set::ALL;
    let mut any = false;
    for v in values {
        match v.as_slice() {
            [] => {}
            [one] => match quoted(one).and_then(read) {
                Some(x) => {
                    s = s.and(x);
                    any = true;
                }
                None => return Said::Unread,
            },
            _ => return Said::Unread,
        }
    }
    if !any {
        Said::Nothing
    } else if s.empty() {
        Said::Unread
    } else {
        Said::One(s)
    }
}

/// One container FROM line: none where the line is no FROM of python, else its set or a gap.
fn from_line(line: &str) -> Option<Said> {
    let words: Vec<&str> = line.split_whitespace().collect();
    let (first, rest) = words.split_first()?;
    if !first.eq_ignore_ascii_case("FROM") {
        return None;
    }
    let rest = match rest.split_first() {
        Some((p, r)) if p.starts_with("--platform=") => r,
        _ => rest,
    };
    let (image, after) = rest.split_first()?;
    if image.contains('$') {
        return Some(Said::Unread);
    }
    let name = image.strip_prefix("docker.io/").unwrap_or(image);
    let name = name.strip_prefix("library/").unwrap_or(name);
    let tag_text = if name == "python" {
        None
    } else if let Some(t) = name.strip_prefix("python:") {
        Some(t)
    } else if name.strip_prefix("python").is_some_and(|r| r.starts_with('\u{40}')) {
        None
    } else {
        return None;
    };
    let tail_ok = match after {
        [] => true,
        [a, _] => a.eq_ignore_ascii_case("AS"),
        _ => false,
    };
    Some(match tag_text {
        Some(t) if tail_ok => of(tag(t)),
        _ => Said::Unread,
    })
}

/// A container file: every FROM line of python, their sets equal one set, else a gap.
pub(crate) fn container(text: &str) -> Said {
    let mut seen: Option<Set> = None;
    for line in text.lines() {
        match from_line(line) {
            None => {}
            Some(Said::One(s)) => match seen {
                Some(o) if o != s => return Said::Unread,
                _ => seen = Some(s),
            },
            Some(_) => return Said::Unread,
        }
    }
    seen.map_or(Said::Nothing, Said::One)
}

/// A file read from its text.
pub(crate) fn read_text(kind: FileKind, text: &str) -> Said {
    match kind {
        FileKind::PythonVersion => first_line(text).map_or(Said::Nothing, |l| of(bare(l))),
        FileKind::Runtime => match first_line(text) {
            None => Said::Nothing,
            Some(l) => of(l.strip_prefix("python-").and_then(bare)),
        },
        FileKind::ToolVersions => {
            let lines: Vec<Vec<&str>> =
                text.lines().map(|l| l.split_whitespace().collect::<Vec<_>>()).filter(|w| w.first() == Some(&"python")).collect();
            match lines.as_slice() {
                [] => Said::Nothing,
                [w] if w.len() == 2 => of(bare(w[1])),
                _ => Said::Unread,
            }
        }
        FileKind::Container => container(text),
        FileKind::Pipfile => keys(
            [table_values(text, "[requires]", "python_version", false), table_values(text, "[requires]", "python_full_version", false)],
            bare,
        ),
        FileKind::Pyproject => keys(
            [table_values(text, "[project]", "requires-python", false), table_values(text, "[tool.poetry.dependencies]", "python", false)],
            comparisons,
        ),
        FileKind::SetupCfg => match table_values(text, "[options]", "python_requires", true).as_slice() {
            [] => Said::Nothing,
            [v] => of(comparisons(v)),
            _ => Said::Unread,
        },
        FileKind::SetupPy => Said::Unread,
    }
}

/// The `python_requires` values of every call of `setup` in a tree: a text, or none for a value that is no one text.
fn setup_values(node: &Value, out: &mut Vec<Option<String>>) {
    match node {
        Value::Arr(items) => items.iter().for_each(|n| setup_values(n, out)),
        Value::Obj(members) => {
            if node.get("_type").and_then(Value::as_str) == Some("Call") {
                let callee = node.get("func");
                let named = match callee.and_then(|f| f.get("_type")).and_then(Value::as_str) {
                    Some("Name") => callee.and_then(|f| f.get("id")).and_then(Value::as_str) == Some("setup"),
                    Some("Attribute") => callee.and_then(|f| f.get("attr")).and_then(Value::as_str) == Some("setup"),
                    _ => false,
                };
                if named {
                    if let Some(Value::Arr(kws)) = node.get("keywords") {
                        for k in kws {
                            if k.get("arg").and_then(Value::as_str) == Some("python_requires") {
                                let v = k.get("value");
                                let text = match v {
                                    Some(c) if c.get("_type").and_then(Value::as_str) == Some("Constant") => {
                                        c.get("value").and_then(Value::as_str).map(str::to_string)
                                    }
                                    _ => None,
                                };
                                out.push(text);
                            }
                        }
                    }
                }
            }
            members.iter().for_each(|(_, v)| setup_values(v, out));
        }
        _ => {}
    }
}

/// `setup.py` read from its tree: none (no tree) is a gap.
pub(crate) fn read_setup_tree(tree: Option<&Value>) -> Said {
    let Some(t) = tree else { return Said::Unread };
    let mut values = Vec::new();
    setup_values(t, &mut values);
    let mut seen: Option<String> = None;
    for v in values {
        match v {
            None => return Said::Unread,
            Some(text) => match &seen {
                Some(o) if *o != text => return Said::Unread,
                _ => seen = Some(text),
            },
        }
    }
    match seen {
        None => Said::Nothing,
        Some(text) => of(comparisons(&text)),
    }
}

/// The step.
pub fn make(given: &Handed) -> Returned {
    let Input::Py(p) = given.input else { return Err(Stop) };
    held(given.kinds)?;
    let (_, roots) = modules::listed_and_roots(given)?;
    let mut paths: Vec<(String, Option<&[u8]>, Option<&Value>)> = Vec::new();
    for r in &p.loaded.sources.rows {
        paths.push((r.path.clone(), r.bytes.as_deref(), r.tree.as_ref()));
    }
    for f in &p.files {
        if let Some(path) = &f.path {
            if CAP_WORDS.contains(&f.word.as_str()) && !paths.iter().any(|(q, _, _)| q == path) {
                paths.push((path.clone(), None, None));
            }
        }
    }
    paths.sort_by(|a, b| a.0.cmp(&b.0));
    paths.dedup_by(|a, b| a.0 == b.0);
    let mut facts = Vec::new();
    let mut gaps: Vec<Draft> = Vec::new();
    for (path, bytes, tree) in paths {
        let Some(kind) = kind_at(&path, &roots) else { continue };
        let Some(b) = bytes else {
            gaps.push(modules::gap(NOT_READ, KIND, EXTENT, Some(&path), None, Some(&path), None, "bound_exhausted", None));
            continue;
        };
        let said = if kind == FileKind::SetupPy {
            read_setup_tree(tree)
        } else {
            match std::str::from_utf8(b) {
                Ok(text) => read_text(kind, text),
                Err(_) => Said::Unread,
            }
        };
        match said {
            Said::Nothing => {}
            Said::One(s) => facts.push(Made { kind: KIND.to_string(), status: Status::Known, values: vec![Value::Str(path), Value::Str(s.text())] }),
            Said::Unread => gaps.push(modules::gap(NOT_READ, KIND, EXTENT, None, None, Some(&path), None, "unsupported", None)),
        }
    }
    let mut out = facts;
    out.extend(modules::finish(given.kinds, gaps)?);
    Ok(out)
}

#[cfg(test)]
mod tests {
    use super::*;

    fn spec(t: &str) -> String {
        comparisons(t).map_or("GAP".to_string(), Set::text)
    }
    fn dep(t: &str) -> String {
        bare(t).map_or("GAP".to_string(), Set::text)
    }
    fn tg(t: &str) -> String {
        tag(t).map_or("GAP".to_string(), Set::text)
    }

    /// Every row of the forms table (cases/FORMS.tsv), as written before this code.
    #[test]
    fn forms_table() {
        let table = include_str!("interpreter_files_forms.tsv");
        let mut n = 0;
        for line in table.lines().filter(|l| !l.starts_with('#') && !l.is_empty()) {
            let cols: Vec<&str> = line.split('\t').collect();
            let got = match cols[0] {
                "DEPLOYED" => dep(cols[1]),
                "TAG" => tg(cols[1]),
                "SPEC" => spec(cols[1]),
                _ => panic!("a column word off the table's form"),
            };
            assert_eq!(got, cols[2], "form {:?} in {}", cols[1], cols[0]);
            n += 1;
        }
        assert_eq!(n, 37);
    }

    fn one(kind: FileKind, text: &str) -> String {
        match read_text(kind, text) {
            Said::Nothing => "NOTHING".to_string(),
            Said::One(s) => s.text(),
            Said::Unread => "GAP".to_string(),
        }
    }

    #[test]
    fn files() {
        use FileKind::*;
        assert_eq!(one(PythonVersion, "\n  3.12  \n3.11\n"), ">=3.12.0,<3.13.0");
        assert_eq!(one(PythonVersion, "\n\n"), "NOTHING");
        assert_eq!(one(PythonVersion, "3.12.4.999\n"), "GAP");
        assert_eq!(one(Runtime, "python-3.11.9\n"), ">=3.11.9,<3.11.10");
        assert_eq!(one(Runtime, "python-3.x\n"), "GAP");
        assert_eq!(one(ToolVersions, "nodejs 20.1.0\npython 3.12.1\n"), ">=3.12.1,<3.12.2");
        assert_eq!(one(ToolVersions, "python 3.12.1 3.11.4\n"), "GAP");
        assert_eq!(one(ToolVersions, "nodejs 20\n"), "NOTHING");
        assert_eq!(one(Container, "FROM python:3.12-slim AS app\n"), ">=3.12.0,<3.13.0");
        assert_eq!(one(Container, "FROM --platform=linux/amd64 docker.io/library/python:3.11\n"), ">=3.11.0,<3.12.0");
        assert_eq!(one(Container, "FROM python:latest\n"), "GAP");
        assert_eq!(one(Container, "FROM python:$PYV\n"), "GAP");
        assert_eq!(one(Container, "FROM python:3.12\nFROM python:3.11\n"), "GAP");
        assert_eq!(one(Container, "FROM python:3.12 AS a\nFROM python:3.12-slim\n"), ">=3.12.0,<3.13.0");
        assert_eq!(one(Container, "FROM node:20\n"), "NOTHING");
        assert_eq!(one(Container, "FROM python\n"), "GAP");
        assert_eq!(one(Pipfile, "[requires]\npython_version = \"3.12\"\n"), ">=3.12.0,<3.13.0");
        assert_eq!(one(Pipfile, "[requires]\npython_version = \"3.12\"\npython_full_version = \"3.12.4\"\n"), ">=3.12.4,<3.12.5");
        assert_eq!(one(Pipfile, "[requires]\npython_version = \"3.12\"\npython_full_version = \"3.11.2\"\n"), "GAP");
        assert_eq!(one(Pyproject, "[project]\nrequires-python = \">=3.10\"\n"), ">=3.10.0");
        assert_eq!(one(Pyproject, "[project]\nrequires-python = \">= 3.10, < 3.13\"\n"), ">=3.10.0,<3.13.0");
        assert_eq!(one(Pyproject, "[project]\nrequires-python = \"==3.12\"\n"), ">=3.12.0,<3.12.1");
        assert_eq!(one(Pyproject, "[project]\nrequires-python = \"\"\"\n>=3.10\n\"\"\"\n"), "GAP");
        assert_eq!(one(Pyproject, "[project]\nrequires-python = \">=3.10\"\n[tool.poetry.dependencies]\npython = \"^3.11\"\n"), ">=3.11.0,<4.0.0");
        assert_eq!(one(Pyproject, "[project]\nrequires-python = \">=3.12\"\n[tool.poetry.dependencies]\npython = \"<3.11\"\n"), "GAP");
        assert_eq!(one(Pyproject, "[project]\nrequires-python = \"^0.9\"\n"), "GAP");
        assert_eq!(one(Pyproject, "[project]\nrequires-python = \">=3.10,!=3.11.*\"\n"), "GAP");
        assert_eq!(one(Pyproject, "[project]\nname = \"x\"\n"), "NOTHING");
        assert_eq!(one(SetupCfg, "[options]\npython_requires = >=3.9, <4\n"), "GAP");
        assert_eq!(one(SetupCfg, "[options]\npython_requires = >=3.9,<4.0\n"), ">=3.9.0,<4.0.0");
    }

    #[test]
    fn places() {
        let roots = vec!["app".to_string()];
        assert_eq!(kind_at(".python-version", &roots), Some(FileKind::PythonVersion));
        assert_eq!(kind_at("app/.python-version", &roots), Some(FileKind::PythonVersion));
        assert_eq!(kind_at("app/sub/.python-version", &roots), None);
        assert_eq!(kind_at("docker/Dockerfile", &roots), Some(FileKind::Container));
        assert_eq!(kind_at("docker/base.Dockerfile", &roots), Some(FileKind::Container));
        assert_eq!(kind_at("a/b/c/Dockerfile.dev", &roots), Some(FileKind::Container));
        assert_eq!(kind_at("dockerfile", &roots), None);
        assert_eq!(kind_at("Dockerfile.", &roots), None);
        assert_eq!(kind_at("other/setup.py", &roots), None);
    }
}
