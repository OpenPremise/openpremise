//! The import roots a declaration states, read ONCE for the Python half: the member `import_roots` of the
//! declaration's top-level object, from the declaration's bytes as handed, by the tree's refusing parse
//! (`json::parse_unique`), as the declared interpreter release's maker reads its member. The kind's maker
//! (declared_import_root.rs), the module names' maker (modules.rs) and the import targets' maker (imports.rs) each call
//! `stated` and nothing else reads the member, so no two readings of it can differ.
//!
//! THREE STATES. Absent (no such member): the one root is the top, and nothing of any document moves. Present and of
//! the form (a list of 1 to 16 texts; each the one word `.`, the top, or a folder relative to the top: no leading
//! slash, no trailing slash, no empty part, no part `.` or `..`, at most 1024 bytes; no folder named twice): the roots
//! in the list's order. Present and not of the form, or bytes that are no JSON object with no key twice: NOT READ,
//! never the top by default: the kind's maker, the module names' maker and the import targets' maker each write one
//! gap of `pysyn.import_roots_not_read` of the input's extent withholding its own kind, and no module name and no
//! import target is written known.
//!
//! THE STATED LIST IS THE WHOLE OF WHAT THE HALF READS: no file of the repository says which file is run as a script,
//! and the list's order is read for a file's NAME alone (modules.rs); THE FIRST CUT READS NO SEARCH ORDER of the
//! interpreter's: where a name's first part is met under two or more stated roots, in any form, it is not known.
//!
//! It also holds the one test both makers ask of a stated root: what the root holds for a name's first part (`meet`).
//! It reads the declaration's bytes and the listed paths it is handed, and nothing else; it holds no state between
//! calls.

use std::collections::BTreeSet;

use super::modules::candidate_by_ending;
use crate::json::{self, Value};
use crate::trunk::step::{Input, Stop};

/// The declaration's member read, at its top level.
pub const MEMBER: &str = "import_roots";

/// The form's bounds: the count of roots, and the bytes of one root.
const MOST_ROOTS: usize = 16;
const MOST_BYTES: usize = 1024;

/// The one word for the top.
pub const TOP: &str = ".";

/// The member as the half reads it.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Stated {
    /// No such member: names are read from the top, as with no member at all.
    Absent,
    /// The roots, in the list's order, each as written.
    Roots(Vec<String>),
    /// The member present and not of the form (or the declaration's bytes no object with no key twice).
    NotRead,
}

/// A root's form: `.`, or a folder relative to the top in the one written form.
fn of_the_form(root: &str) -> bool {
    if root == TOP {
        return true;
    }
    !root.is_empty() && root.len() <= MOST_BYTES && root.split('/').all(|p| !p.is_empty() && p != "." && p != "..")
}

/// The member of the handed declaration's bytes, by the refusing parse.
pub fn stated(input: &Input) -> Result<Stated, Stop> {
    let Input::Py(p) = input else { return Err(Stop) };
    let Ok(Value::Obj(members)) = json::parse_unique(&p.declaration) else { return Ok(Stated::NotRead) };
    let Some(member) = json::get(&members, MEMBER) else { return Ok(Stated::Absent) };
    let Value::Arr(items) = member else { return Ok(Stated::NotRead) };
    if items.is_empty() || items.len() > MOST_ROOTS {
        return Ok(Stated::NotRead);
    }
    let mut roots: Vec<String> = Vec::with_capacity(items.len());
    let mut seen: BTreeSet<&str> = BTreeSet::new();
    for it in items {
        let Some(r) = it.as_str() else { return Ok(Stated::NotRead) };
        if !of_the_form(r) || !seen.insert(r) {
            return Ok(Stated::NotRead);
        }
        roots.push(r.to_string());
    }
    Ok(Stated::Roots(roots))
}

/// A stated root as a folder path from the top: the top's is empty.
pub fn folder(root: &str) -> &str {
    if root == TOP { "" } else { root }
}

/// A listed path relative to a stated root, where the root contains it; none where it does not.
pub fn rest_under<'a>(root: &str, path: &'a str) -> Option<&'a str> {
    let dir = folder(root);
    if dir.is_empty() {
        return Some(path);
    }
    path.strip_prefix(dir).and_then(|r| r.strip_prefix('/')).filter(|r| !r.is_empty())
}

/// The form a stated root holds a name's first part in.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Form {
    /// A module file of the part by the endings.
    File,
    /// A folder of the part with an initialiser by the endings.
    Package,
    /// A folder of the part with no initialiser that holds a listed Python file.
    Bare,
}

/// What one stated root holds for a first part: its form; whether a listed file of the meet is no read file
/// (`unread`), and whether such a file has the source ending (`unread_source`).
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Meet {
    pub form: Form,
    pub unread: bool,
    pub unread_source: bool,
}

const SOURCE_SUFFIX: &str = ".py";
const INITIALISER_STEM: &str = "__init__";

/// Whether a listed entry's name has a source ending: `.py`, or one of the handed table's endings; with no table
/// handed, any name with a point (the widest reading), as the import maker's own test.
pub fn python_file(q: &str, endings: Option<&[String]>) -> bool {
    let name = q.rsplit('/').next().unwrap_or(q);
    name.ends_with(SOURCE_SUFFIX)
        || match endings {
            Some(es) => es.iter().any(|e| name.ends_with(e.as_str())),
            None => name.contains('.'),
        }
}

/// What the stated root `root` holds for the first part `first` among every listed entry (`every`, read or not; `read`
/// the read set): a module file of the part by the endings (the module names' maker's own test, called); else a folder
/// of the part with an initialiser by the same test; else a folder of the part with no initialiser holding a listed
/// Python file. None where it holds none of these.
pub fn meet(root: &str, first: &str, every: &[String], read: &BTreeSet<String>, endings: Option<&[String]>) -> Option<Meet> {
    if first.is_empty() {
        return None;
    }
    let (mut file, mut init, mut beneath) = (Vec::new(), Vec::new(), Vec::new());
    let lead = format!("{first}/");
    for q in every {
        let Some(rest) = rest_under(root, q) else { continue };
        if !rest.contains('/') {
            if candidate_by_ending(rest, first, endings) {
                file.push(q.as_str());
            }
        } else if let Some(inner) = rest.strip_prefix(&lead) {
            if !inner.contains('/') && candidate_by_ending(inner, INITIALISER_STEM, endings) {
                init.push(q.as_str());
            } else if python_file(q, endings) {
                beneath.push(q.as_str());
            }
        }
    }
    let of = |form: Form, files: &[&str]| {
        let unread: Vec<&&str> = files.iter().filter(|q| !read.contains(**q)).collect();
        Meet { form, unread: !unread.is_empty(), unread_source: unread.iter().any(|q| q.ends_with(SOURCE_SUFFIX)) }
    };
    if !file.is_empty() {
        return Some(of(Form::File, &file));
    }
    if !init.is_empty() {
        return Some(of(Form::Package, &init));
    }
    if !beneath.is_empty() {
        // a folder with no initialiser is unread where none of its listed Python files is read
        let none_read = !beneath.iter().any(|q| read.contains(*q));
        let source = beneath.iter().any(|q| q.ends_with(SOURCE_SUFFIX));
        return Some(Meet { form: Form::Bare, unread: none_read, unread_source: none_read && source });
    }
    None
}

/// The stated roots that hold the first part, each with its meet, in the list's order.
pub fn meets<'r>(
    roots: &'r [String],
    first: &str,
    every: &[String],
    read: &BTreeSet<String>,
    endings: Option<&[String]>,
) -> Vec<(&'r str, Meet)> {
    roots.iter().filter_map(|r| meet(r, first, every, read, endings).map(|m| (r.as_str(), m))).collect()
}
