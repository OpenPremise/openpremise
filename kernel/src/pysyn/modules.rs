//! The maker of each listed file's module name (`pysyn.module_name`) and of the parts of its path
//! (`pysyn.path_part`), from the file list of the Python half's input and the roots its declaration names
//! (`app_roots`), with the gaps of the module names it cannot give.
//!
//! One rule names every file: a module is named by its file's path from the repository's top, its folders' names
//! and then its stem joined by points, a package's initialiser file naming the package. A root, a folder or a `.py`
//! file, says which files are read (a file under a folder root, or a file root's own path); it does not say where
//! names start. A folder on the way with no initialiser is a part of the name like any other and withholds nothing.
//! The gaps, each read from the top: a part that is no identifier (`not_importable_name`); a file root whose stem
//! is `__init__` (`initialiser_root`); a second candidate for the name (`module_shadowed`): in the read set itself,
//! one name given twice or a file and a folder of one name, or among every listed entry of any suffix (its path as
//! the second stage's load lists it, `every_listed`), a sibling of the name by an ending (`second_candidate`); and a
//! value past its type's bound (`value_over_bound`), the path aside: a listed path past the bound is the step's
//! stop, a fault of ours, as no fact is written with its identity operand null.
//! A declared root under which no listed file stands, of any suffix (none of every listed entry's paths is the root
//! itself and none starts with it and a slash), is never silent: it reads one gap of extent input that names it
//! (`root_reads_no_file`).
//! Declared roots that are no list of texts are never dropped in silence either: a member that is no text, and
//! roots that are no list, each read one gap of extent input (`root_not_text`) that names the member's place.
//! It infers no root, reads no file and asks the import system nothing. It numbers no gap and gives no fact an id.
//!
//! A STATED ROOT IS READ AS THE FIRST STAGE READS IT: each text member of `app_roots` is trimmed of its leading and
//! trailing slashes before any maker reads it (`listed_and_roots`), as the first stage trims the same member
//! (k1/ingest.rs, `roots`) when it marks which rows a root reads; the fact's operand `root` holds the trimmed text.
//! Where `app_roots` is not a list the first stage reads it by the served pipeline's own rule (an object's keys, a
//! text's characters); the half does not copy that: it reads no root and writes the gaps of `root_not_text`.
//!
//! A SOURCE FILE NO ROOT READS IS SAID. For each handed path that ends in the source suffix and that `root_of` gives
//! no root (the complement of the read set, by the same suffix and the same function), one known fact of
//! `pysyn.source_file_under_no_app_root` naming the path, in the handed list's order: where the key is absent or the
//! list is empty, for every source file. It reads no byte of the file and no outcome of it. THE READ TEST IS HELD
//! AGAINST THE FIRST STAGE's OWN WORD for the path's row (`in_root`), which decides whose trees the half holds:
//! where `app_roots` is a list or absent and the two differ for a handed source path that has a row, the step stops,
//! a fault of ours. So no document holds this fact for a path that has a scope fact, and none holds a module name
//! for a row the first stage marked outside every root. A HANDED SOURCE PATH WITH NO ROW is one the first stage
//! refused (a path of no form, a link, a file over the size bound, bytes that are not UTF-8): it is held to
//! nothing here and read as before this rule: its outcome word and the outcome maker's gap say why no tree of it
//! stands. A root that reads no file is named in its gap by the text as the customer WROTE it, untrimmed.
//! Where the roots are not read whole (a member that is no
//! text, or roots that are no list), "under no root" is known of no file: the kind is not written and has ONE gap
//! of `root_not_text` of the input's extent, its field the first place not read, beside the module name's own.
//!
//! STATED IMPORT ROOTS. Where the declaration states import roots (its member `import_roots`, read once by
//! import_roots.rs, `stated`), a read file's name is its path from THE FIRST STATED ROOT, IN THE LIST's ORDER, THAT
//! REACHES IT THROUGH FOLDERS EACH OF WHICH HAS AN INITIALISER OF THE READ SET (or holds it directly); where none
//! reaches it so, from the first stated root that contains it, a folder with no initialiser being a part of the name
//! as above. The list's order is read for the name alone and says nothing of the interpreter's search order. Under the
//! root the name starts at, the rules above stand to the letter (the file and the folder of one name read below that
//! root). ONE NAME TWICE stands ACROSS ROOTS: two read files given one name from two stated roots are both not known
//! (`module_shadowed`); AND where a first part is met under two or more stated roots in any form (a module file by
//! the endings, a folder with an initialiser, a folder with no initialiser holding a listed Python file; read or
//! listed and unread: import_roots.rs, `meet`), the name of every read file beneath that first part, under every one
//! of those roots, is not known under `module_shadowed`: whether such a file is importable at all rests on an order
//! the first cut does not read. A read file that no stated root contains has no name an import can spell: its name is
//! not known under `file_under_no_import_root` (the customer's two lists disagree; its own imports are still read).
//! With roots stated, a name not known is written as a fact NOT KNOWN (its identity `path` standing, every other
//! operand null) with each gap naming it by `withholds_fact`; with none stated nothing of this paragraph applies and
//! no byte moves. Where the member is present and not of the form, no module name is written, and this maker writes
//! ONE gap of `import_roots_not_read` of the input's extent withholding the module name's kind, by the one shared
//! reading (declared_import_root.rs writes the root's kind's), so the kind never stands with no fact and no gap, which
//! a row would read as whole and empty. The fact's operand `root` stays the `app_roots` root that reads the file, NOT
//! an import root.

use std::collections::{BTreeMap, BTreeSet};

use super::declared_import_root::NOT_READ;
use super::import_roots::{self, rest_under, Stated};
use crate::eval::kinds::KindList;
use crate::eval::types::Reason;
use crate::json::{self, Value};
use crate::trunk::step::{self, Caps, Handed, Input, Made, Returned, Status, Stop};

/// A fact as this folder's makers write it before it is returned: its kind, its status and its operands' values by
/// name, in the kind's declared order (for a gap, every operand but `index`). `finish` turns it into the shared form.
pub(super) struct Draft {
    pub kind: &'static str,
    pub status: Status,
    pub values: Vec<(&'static str, Value)>,
}

/// The gap kind's operand the driver gives and a step does not return.
const INDEX_OPERAND: &str = "index";

/// The declared operands of a kind as a step returns them, by the checked list: for the gap kind every operand but
/// `index`. None where the list does not hold the kind.
pub(super) fn operands<'k>(kinds: &'k KindList, kind: &str) -> Option<Vec<&'k str>> {
    let decl = kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == kind)?;
    Some(
        decl.operands
            .iter()
            .map(|o| o.name.as_str())
            .filter(|n| !(kind == GAP && *n == INDEX_OPERAND))
            .collect(),
    )
}

/// The value of a handed fact's operand, by its name in the fact's kind's declaration.
pub(super) fn val<'a>(kinds: &KindList, f: &'a Made, name: &str) -> Option<&'a Value> {
    let names = operands(kinds, &f.kind)?;
    names.iter().position(|n| *n == name).and_then(|i| f.values.get(i))
}

/// The drafts in the shared form, their values in declared order; a stop where the checked list does not hold a
/// kind this code writes, or holds it with other operands than this code writes, in another order.
/// Where a draft holds not as many values as its kind declares operands, the stop carries the kind and the two
/// counts (`Stop::counted`).
pub(super) fn finish(kinds: &KindList, drafts: Vec<Draft>) -> Returned {
    let mut out = Vec::with_capacity(drafts.len());
    for d in drafts {
        let names = operands(kinds, d.kind).ok_or(Stop)?;
        if names.len() != d.values.len() {
            return Err(Stop::counted(d.kind, d.values.len(), names.len()));
        }
        if names.iter().zip(d.values.iter()).any(|(n, (k, _))| n != k) {
            return Err(Stop);
        }
        out.push(Made { kind: d.kind.to_string(), status: d.status, values: d.values.into_iter().map(|(_, v)| v).collect() });
    }
    Ok(out)
}

/// The listed paths of the Python half's input, in its order (an entry whose name is not UTF-8 has no path and is
/// left out), and the roots its declaration names: each text member of `app_roots`, trimmed of its leading and
/// trailing slashes as the first stage reads it (a member that is no text, and roots that are no list, are read by
/// `roots_not_read` as gaps). A stop where the driver hands another stage's input.
pub(super) fn listed_and_roots(given: &Handed) -> Result<(Vec<String>, Vec<String>), Stop> {
    let Input::Py(p) = given.input else { return Err(Stop) };
    let files: Vec<String> = p.files.iter().filter_map(|f| f.path.clone()).collect();
    let roots: Vec<String> = match p.loaded.decl.get("app_roots") {
        Some(Value::Arr(a)) => a.iter().filter_map(|r| r.as_str().map(|t| t.trim_matches('/').to_string())).collect(),
        _ => Vec::new(),
    };
    Ok((files, roots))
}

/// Every listed entry's path, for the two rules that look at listed entries of any suffix (a second candidate by an
/// ending; a declared root under which no listed file stands): the handed file list's paths in its order, then each
/// path of the second stage's load's list of the snapshot's entries (`repo_paths`, every suffix, sorted) not among
/// them. PATHS ALONE: nothing of an entry's bytes is read, and no entry is given the word of a read file. A listed
/// folder is known only as a prefix of these paths.
fn every_listed(given: &Handed, files: &[String]) -> Result<Vec<String>, Stop> {
    let Input::Py(p) = given.input else { return Err(Stop) };
    let mut every: Vec<String> = files.to_vec();
    let have: BTreeSet<&str> = files.iter().map(String::as_str).collect();
    every.extend(p.loaded.repo_paths.iter().filter(|q| !have.contains(q.as_str())).cloned());
    Ok(every)
}

/// The declared roots this maker does not read, each by its place in the declaration as a JSON pointer: each member
/// of `app_roots` that is no text (`/app_roots/<its place from 0>`), or the whole member (`/app_roots`) where the
/// declared roots are no list. None where every member is a text or no roots are declared.
fn roots_not_read(given: &Handed) -> Result<Vec<String>, Stop> {
    let Input::Py(p) = given.input else { return Err(Stop) };
    Ok(match p.loaded.decl.get("app_roots") {
        None => Vec::new(),
        Some(Value::Arr(a)) => {
            a.iter().enumerate().filter(|(_, r)| r.as_str().is_none()).map(|(i, _)| format!("/app_roots/{i}")).collect()
        }
        Some(_) => vec!["/app_roots".to_string()],
    })
}

const MODULE_NAME: &str = "pysyn.module_name";
const PATH_PART: &str = "pysyn.path_part";
const GAP: &str = "syn.gap";

const MODULE_SHADOWED: &str = "pysyn.module_shadowed";
const NOT_IMPORTABLE_NAME: &str = "pysyn.not_importable_name";
const VALUE_OVER_BOUND: &str = "pysyn.value_over_bound";
const INITIALISER_ROOT: &str = "pysyn.initialiser_root";
const ROOT_READS_NO_FILE: &str = "pysyn.root_reads_no_file";
const ROOT_NOT_TEXT: &str = "pysyn.root_not_text";
const FILE_UNDER_NO_IMPORT_ROOT: &str = "pysyn.file_under_no_import_root";

/// The kind of a handed source path that no root reads.
const NO_APP_ROOT: &str = "pysyn.source_file_under_no_app_root";

/// The cap a string value is held to, by its id in the evaluator's caps file.
pub(super) const STRING_CAP: &str = "value.string_bytes";

const SOURCE_SUFFIX: &str = ".py";
const INITIALISER: &str = "__init__.py";

/// The initialiser's stem, before any ending.
const INITIALISER_STEM: &str = "__init__";

/// The Python input's table of the endings the pinned release's import machinery takes, by its file's name, its
/// schema word and its members, exactly these.
const ENDINGS_TABLE: &str = "module-file-endings.json";
const ENDINGS_SCHEMA: &str = "assure-core.vocab.module-file-endings/v1";
const ENDINGS_KEYS: [&str; 8] = [
    "all",
    "cache_tag",
    "compiled_ending_of_this_build",
    "implementation",
    "in_the_order_tried",
    "interpreter_release",
    "platform",
    "schema",
];
const ENDINGS_GROUPS: [&str; 3] = ["bytecode", "compiled", "source"];

/// TYPED, NOT PRINTED, AND USED ONLY TO WITHHOLD: the endings a compiled module carries on the systems the language is
/// built for (the shared object's, and the other system's dynamic module's). A listed path beside a read source file
/// whose name is the name, a dot, then anything, and one of these, makes the name not known; these never make a fact
/// known and never stand for the pinned release's own endings, which are the handed table's alone.
const WITHHOLDING_ENDINGS: [&str; 2] = [".so", ".pyd"];

/// The endings of the handed table's `all`; none where no table is handed. The table is read by the tree's refusing
/// parse and held to its form: one object of exactly its eight members, `schema` the word, `interpreter_release`
/// three numbers joined by points, `all` a list of texts each beginning with a point with no text twice,
/// `in_the_order_tried` an object of exactly its three groups, each a list of texts, holding together exactly the
/// texts of `all`, and every other member a text. Any other bytes are a fault of ours (the entry holds the table to
/// its sha256): the step's stop, never a table that holds no ending. The release is not judged here.
pub(super) fn module_endings(input: &Input) -> Result<Option<Vec<String>>, Stop> {
    let Input::Py(p) = input else { return Err(Stop) };
    let Some(bytes) = p.tables.get(ENDINGS_TABLE) else { return Ok(None) };
    let doc = json::parse_unique(bytes).map_err(|_| Stop)?;
    let Value::Obj(members) = &doc else { return Err(Stop) };
    if members.len() != ENDINGS_KEYS.len() || members.iter().any(|(k, _)| !ENDINGS_KEYS.contains(&k.as_str())) {
        return Err(Stop);
    }
    if doc.get("schema").and_then(Value::as_str) != Some(ENDINGS_SCHEMA) {
        return Err(Stop);
    }
    let release = doc.get("interpreter_release").and_then(Value::as_str).ok_or(Stop)?;
    let parts: Vec<&str> = release.split('.').collect();
    if parts.len() != 3 || parts.iter().any(|x| x.is_empty() || !x.bytes().all(|b| b.is_ascii_digit())) {
        return Err(Stop);
    }
    for k in ["cache_tag", "compiled_ending_of_this_build", "implementation", "platform"] {
        doc.get(k).and_then(Value::as_str).ok_or(Stop)?;
    }
    let texts = |v: Option<&Value>| -> Result<Vec<String>, Stop> {
        let Some(Value::Arr(items)) = v else { return Err(Stop) };
        items.iter().map(|it| it.as_str().map(str::to_string).ok_or(Stop)).collect()
    };
    let all = texts(doc.get("all"))?;
    let unique: BTreeSet<&str> = all.iter().map(String::as_str).collect();
    if unique.len() != all.len() || all.iter().any(|e| !e.starts_with('.') || e.len() < 2) {
        return Err(Stop);
    }
    let Some(Value::Obj(groups)) = doc.get("in_the_order_tried") else { return Err(Stop) };
    if groups.len() != ENDINGS_GROUPS.len() || groups.iter().any(|(k, _)| !ENDINGS_GROUPS.contains(&k.as_str())) {
        return Err(Stop);
    }
    let mut tried: Vec<String> = Vec::new();
    for (_, g) in groups {
        tried.extend(texts(Some(g))?);
    }
    let tried_set: BTreeSet<&str> = tried.iter().map(String::as_str).collect();
    if tried.len() != all.len() || tried_set != unique {
        return Err(Stop);
    }
    Ok(Some(all))
}

/// Whether a listed file's name `f` is a second candidate for the stem `stem` at its place. By the handed table's
/// endings: the stem and one of them. With no table handed, no list of endings is known: the stem, a point and
/// anything more. Either way the typed withholding endings: the stem, a point, then anything and one of them.
pub(super) fn candidate_by_ending(f: &str, stem: &str, endings: Option<&[String]>) -> bool {
    let Some(rest) = f.strip_prefix(stem) else { return false };
    let dotted = rest.starts_with('.');
    let by_table = match endings {
        Some(es) => es.iter().any(|e| e == rest),
        None => dotted,
    };
    by_table || (dotted && WITHHOLDING_ENDINGS.iter().any(|e| f.ends_with(e)))
}

/// Whether a read source file has a second candidate for its name among every listed path of any suffix: in its own
/// folder, a listed file of its stem by an ending (the read file itself aside); for a file that is no initialiser, a
/// listed folder of its stem holding an initialiser by an ending; and for an initialiser, a listed file of its
/// package's name by an ending in the folder above. Only direct children of a folder are read.
fn second_candidate(path: &str, is_init: bool, listed: &[String], endings: Option<&[String]>) -> bool {
    let (dir, file) = path.rsplit_once('/').map_or(("", path), |(d, f)| (d, f));
    let stem = &file[..file.len() - SOURCE_SUFFIX.len()];
    let child = |folder: &str, q: &str| -> Option<String> {
        let rest = if folder.is_empty() { Some(q) } else { q.strip_prefix(folder).and_then(|r| r.strip_prefix('/')) };
        rest.filter(|r| !r.is_empty() && !r.contains('/')).map(str::to_string)
    };
    let beside = |folder: &str, name: &str, own: Option<&str>| {
        listed
            .iter()
            .any(|q| Some(q.as_str()) != own && child(folder, q).is_some_and(|f| candidate_by_ending(&f, name, endings)))
    };
    if beside(dir, stem, Some(path)) {
        return true;
    }
    if !is_init {
        let folder = if dir.is_empty() { stem.to_string() } else { format!("{dir}/{stem}") };
        return beside(&folder, INITIALISER_STEM, None);
    }
    match dir.rsplit_once('/') {
        Some((up, pkg)) => beside(up, pkg, None),
        None if !dir.is_empty() => beside("", dir, None),
        None => false,
    }
}

/// One read file's module name from the top (or, with import roots stated, from the stated root `start`), before any
/// gap is held against it; `root` the root that reads it. With roots stated and none containing the file, `start` is
/// none and the file has no name.
struct Named {
    path: String,
    root: String,
    module: String,
    is_package_init: bool,
    file_root: bool,
    start: Option<String>,
}

/// With import roots stated, the stated root a read file's name starts at: the first, in the list's order, that
/// reaches it through folders each of which has an initialiser of the read set (`inits`, by folder), or holds it
/// directly; else the first that contains it; none where no stated root contains it.
fn start_of<'r>(path: &str, roots: &'r [String], inits: &BTreeSet<String>) -> Option<&'r str> {
    let containing: Vec<&str> = roots.iter().map(String::as_str).filter(|r| rest_under(r, path).is_some()).collect();
    let reaches = |r: &str| {
        let rest = rest_under(r, path).unwrap_or(path);
        let dirs: Vec<&str> = rest.split('/').collect();
        let dirs = &dirs[..dirs.len() - 1];
        (1..=dirs.len()).all(|j| inits.contains(&under_root(r, &dirs[..j].join("/"))))
    };
    containing.iter().copied().find(|r| reaches(r)).or_else(|| containing.first().copied())
}

/// A path below a stated root: `rest` under the root's folder (the top's is empty).
fn under_root(root: &str, rest: &str) -> String {
    let dir = import_roots::folder(root);
    if dir.is_empty() { rest.to_string() } else { format!("{dir}/{rest}") }
}

/// Whether a part is an identifier: a letter or `_`, then letters, digits or `_`.
fn identifier(s: &str) -> bool {
    let mut cs = s.chars();
    match cs.next() {
        Some(c) if c == '_' || c.is_alphabetic() => cs.all(|c| c == '_' || c.is_alphanumeric()),
        _ => false,
    }
}

/// A count as the integer of a fact's value, or the stop for a count that does not fit its type.
pub(super) fn count(n: usize) -> Result<Value, Stop> {
    i64::try_from(n).map(|i| Value::Int(i.to_string())).map_err(|_| Stop)
}

/// The figure of a handed cap, or the stop: the caps are handed with the list, so a cap the maker names and was not
/// handed, or a figure that does not fit a count, is a fault of ours.
pub(super) fn cap_figure(caps: &Caps, id: &str) -> Result<usize, Stop> {
    caps.get(id).and_then(|n| usize::try_from(*n).ok()).ok_or(Stop)
}

/// One gap of this unit's rows, unnumbered: its values in the gap kind's declared order, `index` left to the driver.
#[allow(clippy::too_many_arguments)]
pub(super) fn gap(
    construct: &str,
    withholds_kind: &str,
    extent: &str,
    path: Option<&str>,
    withholds_name: Option<&str>,
    withholds_field: Option<&str>,
    cap: Option<&str>,
    reason: &str,
    met_by_kind: Option<&str>,
) -> Draft {
    let s = |o: Option<&str>| o.map(|x| Value::Str(x.to_string())).unwrap_or(Value::Null);
    Draft {
        kind: GAP,
        status: Status::Known,
        values: vec![
            ("path", s(path)),
            ("node", Value::Null),
            ("line", Value::Null),
            ("col", Value::Null),
            ("end_line", Value::Null),
            ("end_col", Value::Null),
            ("construct", Value::Str(construct.to_string())),
            ("withholds_kind", Value::Str(withholds_kind.to_string())),
            ("extent", Value::Str(extent.to_string())),
            ("withholds_path", s(path)),
            ("withholds_scope", Value::Null),
            ("origin_scope", Value::Null),
            ("withholds_name", s(withholds_name)),
            ("withholds_fact", Value::Null),
            ("withholds_field", s(withholds_field)),
            ("cap", s(cap)),
            ("met_by_kind", s(met_by_kind)),
            ("met_by", Value::Null),
            ("gap_reason", Value::Str(reason.to_string())),
            ("language", Value::Str("python".to_string())),
        ],
    }
}

/// The root that reads a listed path: the first handed root that is a leading directory of it, or else a handed
/// root that is the path itself (a file root). It says which files are read, not where a name starts.
pub(super) fn root_of<'a>(path: &str, roots: &'a [String]) -> Option<(&'a str, bool)> {
    roots
        .iter()
        .map(String::as_str)
        .find(|r| path.len() > r.len() + 1 && path.starts_with(r) && path.as_bytes()[r.len()] == b'/')
        .map(|r| (r, false))
        .or_else(|| roots.iter().map(String::as_str).find(|r| *r == path).map(|r| (r, true)))
}

/// The step (a listed path over the string bound is its stop): S02 for each listed source file a root reads that no gap
/// withholds, named from the top, S25 for each segment of each listed path, and the gaps of rows 19 to 21 and of a file
/// root's initialiser for S02. Its output follows the handed file list's order; then, in the declaration's order, one
/// gap of extent input for each declared root under which no listed file stands, its text the withheld name, or null
/// with a value-over-bound gap of the root's field where the text passes the bound; then one gap of extent input for
/// each declared root that is no text (or for roots that are no list), its place in the declaration the withheld field.
/// Before the names: one fact of the no-root kind for each handed source path no root reads, the read test held
/// against the first stage's word for the path's row. Where the roots are not read whole that kind is not written
/// and has its one gap, last.
pub fn make(given: &Handed) -> Returned {
    let (files, roots) = listed_and_roots(given)?;
    let (files, roots) = (files.as_slice(), roots.as_slice());
    let bound = cap_figure(given.caps, STRING_CAP)?;
    let endings = module_endings(given.input)?;
    let every = every_listed(given, files)?;
    // a listed path over the bound is the step's stop, a fault of ours if ever reached: the entry holds every listed
    // path to the bound before any maker, and this maker names every listed path (and reads every listed entry's
    // path for two rules); no fact is written with its one identity operand null
    if every.iter().any(|p| p.len() > bound) {
        return Err(Stop);
    }
    let mut out: Vec<Draft> = Vec::new();

    // S25: every listed path, every segment
    for p in files {
        let seg: Vec<&str> = p.split('/').collect();
        for (i, part) in seg.iter().enumerate() {
            out.push(Draft {
                kind: PATH_PART,
                status: Status::Known,
                values: vec![
                    ("path", Value::Str(p.clone())),
                    ("index", count(i)?),
                    ("part", Value::Str(part.to_string())),
                    ("is_last", Value::Bool(i + 1 == seg.len())),
                    ("prefix", Value::Str(seg[..=i].join("/"))),
                ],
            });
        }
    }

    // each handed source path that no root reads: one known fact naming it, in the handed list's order, written only
    // where the roots are read whole. Where `app_roots` is a list or absent the first stage read the same texts, and
    // its word for the path's row decides whose trees the half holds: the read test is held against it, a stop where
    // the two differ; a path with no row is one the first stage refused, and is held to nothing here
    let unread_roots = roots_not_read(given)?;
    {
        let Input::Py(p) = given.input else { return Err(Stop) };
        let a_list = !matches!(p.loaded.decl.get("app_roots"), Some(v) if !matches!(v, Value::Arr(_)));
        let marked: BTreeMap<&str, bool> = p.loaded.sources.rows.iter().map(|r| (r.path.as_str(), r.in_root)).collect();
        for path in files.iter().filter(|f| f.ends_with(SOURCE_SUFFIX)) {
            let read = root_of(path, roots).is_some();
            if a_list && marked.get(path.as_str()).is_some_and(|in_root| *in_root != read) {
                return Err(Stop);
            }
            if !read && unread_roots.is_empty() {
                out.push(Draft { kind: NO_APP_ROOT, status: Status::Known, values: vec![("path", Value::Str(path.clone()))] });
            }
        }
    }

    // the import roots the declaration states, by the one shared reading of the member
    let stated = import_roots::stated(given.input)?;
    let import_roots: Option<&[String]> = match &stated {
        Stated::Roots(r) => Some(r.as_slice()),
        _ => None,
    };
    // the member present and not of the form: no name, and one gap of the input's extent for the module name's kind
    if stated == Stated::NotRead {
        out.push(gap(NOT_READ, MODULE_NAME, "input", None, None, None, None, "unsupported", None));
    }
    // the read files and, with roots stated, the folders that have an initialiser of the read set
    let read_files: Vec<(&String, &str, bool)> = files
        .iter()
        .filter(|p| p.ends_with(SOURCE_SUFFIX))
        .filter_map(|p| root_of(p, roots).map(|(r, f)| (p, r, f)))
        .collect();
    let inits: BTreeSet<String> = read_files
        .iter()
        .filter_map(|(p, _, f)| if *f { None } else { p.strip_suffix(INITIALISER)?.strip_suffix('/').map(str::to_string) })
        .collect();
    // each listed source file a root reads, with its name from the top (or from its stated root): its folders, then
    // its stem; where the member is present and not of the form, no file is named
    let mut named: Vec<Named> = Vec::new();
    for (p, root, file_root) in read_files.iter().copied() {
        if stated == Stated::NotRead {
            continue;
        }
        let start = match import_roots {
            None => None,
            Some(stated_roots) => match start_of(p, stated_roots, &inits) {
                Some(s) => Some(s.to_string()),
                None => {
                    // under no stated root: no name an import can spell
                    named.push(Named { path: p.clone(), root: root.to_string(), module: String::new(), is_package_init: false, file_root, start: None });
                    continue;
                }
            },
        };
        let rest = match &start {
            Some(s) => rest_under(s, p).unwrap_or(p),
            None => p.as_str(),
        };
        let parts: Vec<&str> = rest.split('/').collect();
        let last = parts[parts.len() - 1];
        // a file root's initialiser names no package: it is the gap below, its name its folders and its stem
        let is_package_init = last == INITIALISER && !file_root;
        let mut dotted: Vec<&str> = parts[..parts.len() - 1].to_vec();
        if !is_package_init {
            dotted.push(&last[..last.len() - SOURCE_SUFFIX.len()]);
        }
        named.push(Named { path: p.clone(), root: root.to_string(), module: dotted.join("."), is_package_init, file_root, start });
    }
    // the read set: the paths of the files a root reads
    let read: BTreeSet<&str> = read_files.iter().map(|(p, _, _)| p.as_str()).collect();
    // with roots stated: the first parts met under two or more stated roots, asked once each
    let read_owned: BTreeSet<String> = read.iter().map(|p| p.to_string()).collect();
    let mut met_twice: BTreeMap<(String, String), bool> = BTreeMap::new();
    let mut first_part_met_twice = |path: &str| -> bool {
        let Some(stated_roots) = import_roots else { return false };
        stated_roots.iter().any(|r| {
            let Some(rest) = rest_under(r, path) else { return false };
            if rest == INITIALISER {
                return false;
            }
            let first = match rest.split_once('/') {
                Some((f, _)) => f.to_string(),
                None => rest.strip_suffix(SOURCE_SUFFIX).unwrap_or(rest).to_string(),
            };
            *met_twice.entry((r.clone(), first.clone())).or_insert_with(|| {
                import_roots::meets(stated_roots, &first, &every, &read_owned, endings.as_deref()).len() >= 2
            })
        })
    };

    // the gaps each file's name meets: (construct, extent) by path, in the rows' order
    let mut met: BTreeMap<&str, Vec<(&str, &str)>> = BTreeMap::new();
    // module name -> the read files that give it
    let mut givers: BTreeMap<&str, Vec<&str>> = BTreeMap::new();
    for n in named.iter().filter(|n| import_roots.is_none() || n.start.is_some()) {
        givers.entry(n.module.as_str()).or_default().push(n.path.as_str());
    }
    for n in &named {
        let mut rows: Vec<(&str, &str)> = Vec::new();
        if import_roots.is_some() && n.start.is_none() {
            rows.push((FILE_UNDER_NO_IMPORT_ROOT, "fact"));
            met.insert(n.path.as_str(), rows);
            continue;
        }
        let parts: Vec<&str> = n.path.split('/').collect();
        // the parts below the root the name starts at (the top's: every part)
        let depth = n.start.as_deref().map_or(0, |s| {
            let dir = import_roots::folder(s);
            if dir.is_empty() { 0 } else { dir.split('/').count() }
        });
        let dirs = &parts[depth..parts.len() - 1];
        // row 19, read from the top: a second candidate for the name in the read set itself, one name given
        // twice, or a file and a folder of one name, or among every listed path (below)
        let twice = givers.get(n.module.as_str()).is_some_and(|g| g.len() > 1);
        let file_and_dir = (depth + 1..=parts.len()).any(|k| {
            // the prefix of k parts as a file `<prefix>.py` beside a folder `<prefix>/`, both of the read set
            let pre = parts[..k].join("/");
            let pre = pre.strip_suffix(SOURCE_SUFFIX).unwrap_or(&pre);
            let as_file = format!("{pre}{SOURCE_SUFFIX}");
            let as_dir = format!("{pre}/");
            read.contains(as_file.as_str()) && read.iter().any(|q| q.starts_with(&as_dir))
        });
        // and among every listed path of any suffix: a sibling of the name by an ending
        let by_ending = second_candidate(&n.path, parts[parts.len() - 1] == INITIALISER, &every, endings.as_deref());
        // with roots stated: a first part met under two or more stated roots, the file beneath it under one of them
        let across = first_part_met_twice(&n.path);
        if twice || file_and_dir || by_ending || across {
            rows.push((MODULE_SHADOWED, "module"));
        }
        // row 20: a part that is no identifier
        let mut stems: Vec<&str> = dirs.to_vec();
        if !n.is_package_init {
            let last = parts[parts.len() - 1];
            stems.push(&last[..last.len() - SOURCE_SUFFIX.len()]);
        }
        if stems.iter().any(|s| !identifier(s)) {
            rows.push((NOT_IMPORTABLE_NAME, "file"));
        }
        // a file root whose stem is the initialiser's: no module in this cut
        if n.file_root && parts[parts.len() - 1] == INITIALISER {
            rows.push((INITIALISER_ROOT, "file"));
        }
        met.insert(n.path.as_str(), rows);
    }

    for n in &named {
        let rows = &met[n.path.as_str()];
        if !rows.is_empty() && import_roots.is_some() {
            // with roots stated: the fact NOT KNOWN, its identity standing, and each gap naming it
            let id = Value::Str(step::fact_id(given.kinds, MODULE_NAME, &[Value::Str(n.path.clone())])?);
            out.push(Draft {
                kind: MODULE_NAME,
                status: Status::Uncertain(Reason::Unsupported),
                values: vec![
                    ("path", Value::Str(n.path.clone())),
                    ("module", Value::Null),
                    ("root", Value::Null),
                    ("is_package_init", Value::Null),
                    ("parts", Value::Null),
                ],
            });
            for (construct, extent) in rows {
                let name = if n.start.is_some() && n.module.len() <= bound { Some(n.module.as_str()) } else { None };
                let mut g = gap(construct, MODULE_NAME, extent, Some(&n.path), name, None, None, "unsupported", None);
                for (k, v) in g.values.iter_mut() {
                    if *k == "withholds_fact" {
                        *v = id.clone();
                    }
                }
                out.push(g);
            }
            continue;
        }
        if !rows.is_empty() {
            for (construct, extent) in rows {
                out.push(gap(construct, MODULE_NAME, extent, Some(&n.path), Some(&n.module), None, None, "unsupported", None));
            }
            continue;
        }
        let values = vec![
            ("path", Value::Str(n.path.clone())),
            ("module", Value::Str(n.module.clone())),
            ("root", Value::Str(n.root.clone())),
            ("is_package_init", Value::Bool(n.is_package_init)),
            ("parts", count(n.module.split('.').filter(|s| !s.is_empty()).count())?),
        ];
        // row 21: a string value past the value form's bound, named by its cap and held to no figure of ours; the
        // path itself is within the bound (a path over it stopped the step above)
        let over: Vec<&str> =
            values.iter().filter(|(_, v)| matches!(v, Value::Str(s) if s.len() > bound)).map(|(k, _)| *k).collect();
        if over.is_empty() {
            out.push(Draft { kind: MODULE_NAME, status: Status::Known, values });
        } else {
            out.push(Draft {
                kind: MODULE_NAME,
                status: Status::Uncertain(Reason::BoundExhausted),
                values: values.into_iter().map(|(k, v)| if k == "path" { (k, v) } else { (k, Value::Null) }).collect(),
            });
            for field in over {
                let path = n.path.as_str();
                let mut g = gap(VALUE_OVER_BOUND, MODULE_NAME, "fact", Some(path), None, Some(field), Some(STRING_CAP), "bound_exhausted", None);
                // the withheld fact's reference, the id the driver gives it over its identity as written,
                // never null (record kernel-63783 (A))
                for (k, v) in g.values.iter_mut() {
                    if *k == "withholds_fact" {
                        *v = Value::Str(step::fact_id(given.kinds, MODULE_NAME, &[Value::Str(path.to_string())])?);
                    }
                }
                out.push(g);
            }
        }
    }

    // no declared root is silent: a root under which no listed file of any suffix stands reads a gap that names it
    // each stated root is read trimmed and NAMED AS WRITTEN: the texts as the declaration holds them, in the same order
    let written: Vec<String> = match given.input {
        Input::Py(p) => match p.loaded.decl.get("app_roots") {
            Some(Value::Arr(a)) => a.iter().filter_map(|r| r.as_str().map(str::to_string)).collect(),
            _ => Vec::new(),
        },
        _ => return Err(Stop),
    };
    for (r, as_written) in roots.iter().zip(written.iter()) {
        let reads = every.iter().any(|p| p == r || (p.len() > r.len() + 1 && p.starts_with(r.as_str()) && p.as_bytes()[r.len()] == b'/'));
        if reads {
            continue;
        }
        let over = as_written.len() > bound;
        let name = if over { None } else { Some(as_written.as_str()) };
        out.push(gap(ROOT_READS_NO_FILE, MODULE_NAME, "input", None, name, None, None, "unsupported", None));
        if over {
            out.push(gap(VALUE_OVER_BOUND, MODULE_NAME, "input", None, None, Some("root"), Some(STRING_CAP), "bound_exhausted", None));
        }
    }

    // no declared root is dropped in silence: a member that is no text, or roots that are no list, read a gap that
    // names the place (the declared roots are then not all read)
    for place in &unread_roots {
        out.push(gap(ROOT_NOT_TEXT, MODULE_NAME, "input", None, None, Some(place), None, "unsupported", None));
    }
    // and the no-root kind, of which nothing is known then: its one gap, its field the first place not read
    if let Some(place) = unread_roots.first() {
        out.push(gap(ROOT_NOT_TEXT, NO_APP_ROOT, "input", None, None, Some(place), None, "unsupported", None));
    }
    finish(given.kinds, out)
}
