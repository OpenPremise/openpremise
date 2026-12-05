//! The maker of the import target (`syn.import_target`): for each import statement's fact, exactly one fact, by
//! place, naming the absolute dotted module the statement names with its relative level applied, and the listed file
//! of that module among the files the handed roots read, each named from the top. It reads the import statements' facts and the module names' facts that the
//! steps before it made, and the gaps among them, and the input's file list and declared roots for the read set; it
//! changes none of them. A level past the top is its own gap
//! (`relative_import_beyond_top`). Where its walk meets a gap that withholds a fact it read, it writes the target not
//! known with one gap of extent fact under the construct of the gap it met. An absolute name that meets no read file
//! from the top, where some folder below the top, taken as if names started there, makes it meet a read file as a
//! module or as a package's initialiser, or a folder on the way that holds a read file and has no initialiser of the
//! read set, or makes its leading parts meet a read file as a module, is written not known with its own gap
//! (`module_below_top`); those names are found once for the read set. A name, absolute or with its level applied,
//! that meets no read file from the top and that from the top is a folder holding a read file and having no
//! initialiser of the read set, the top folder included, at any depth, is never written known and outside the
//! input: it is written not known with its own gap (`import_of_bare_folder`). It does not choose between an
//! attribute and a submodule, and it numbers no gap. Under a gap of the input's extent of the outcome maker's rows no
//! import statement's fact is written, and it writes no target and one gap of that extent for the kind (links.rs,
//! `input_derived`), never silence.
//!
//! THE APPLICATION's OWN FILES THAT NOBODY READ. The listing is every entry the snapshot tool listed, read or not (the
//! handed file list's paths, the second stage's load's paths, and the snapshot's entries' paths). An import names a
//! module M, absolute or with its level applied. M GOES THROUGH AN UNREAD FILE OF THE INPUT where a listed file that
//! is no read file is: the file of M by any ending the module-names maker's own test takes (modules.rs,
//! `candidate_by_ending`, called and not written again: the handed endings table's endings, the two typed withholding
//! endings, and with no table handed the stem, a point and anything, so that the narrow reading needs the table), or
//! M's own initialiser by the same test; the initialiser of any package M's name passes through; or, for a from-import,
//! the same asked of M joined with the name taken. Importing a submodule runs each package's own file first, so to
//! read through an unread initialiser is to read through code nobody read. Its target is then not known under ONE gap
//! of `import_of_unread_file_of_input` at the import, extent fact, `withholds_fact` the target's id: reason `unread`
//! where a source file no root covers stands on the way, `unsupported` where only a listed file with no source ending
//! does (a compiled or bytecode file standing alone: no root makes us read it). A folder that M's path names, with no
//! initialiser, that holds listed Python files of which none is read, is taken the same way, reason `unread`. Where
//! no read file is M, the listing holds nothing for M (no file of M by the test, no initialiser of M, no listed Python
//! file beneath M's folder) and some proper prefix of M is a package of the input by the module-name facts (a read
//! initialiser's module, or a folder on the way to a read file; with roots stated, also a package as seen from the
//! stated root that meets the first part, `seen_from`), the target is not known under ONE gap of
//! `import_of_module_of_input_not_in_folder` (a file of the application that is not in the folder: a settings file
//! kept out of the repository is the ordinary case), reason `unread`; that rule asks only the prefixes with no read
//! module file at them. An absolute name that meets no read file and whose FIRST PART, OR ANY PROPER PREFIX, is a
//! read module file (no initialiser) and no package of the input is not known under ONE gap of that second
//! construct, reason `unread` (the first construct's reason): an unsent folder of that name beside the file is what
//! the interpreter takes, and sending it is the mend. The file counts for the prefix by its name AS SEEN FROM A STATED
//! ROOT THAT REACHES IT, never the first root alone: with roots stated, its path made relative to the one stated root
//! that meets the first part (to each stated root, where none meets it), by the rule modules.rs names a file from its
//! first root (`seen_from`); with none stated, the module-name facts' own name, from the top. The module-name facts
//! are read, not changed. Where the listing is not whole (an entry with no
//! path's text, or the entries not handed), it cannot say that it holds nothing for M: every target that would otherwise be known
//! is then not known under the first construct, reason `unread`. `outside_input` is written for
//! none of these. A TOP-LEVEL name the listing holds nothing for stays outside the input, known, only where it is
//! known as a library or where the code is shown to use it (next paragraph); a target reached through a folder without a read
//! initialiser cannot establish a local import binding; a listed file that no read file imports costs
//! nothing. What these gaps cost is said plainly: a declaration that names files of a package and not the package's
//! own file reads not known through every import between them, until it names the folder; an application that
//! imports a file of its own that is not in the folder reads not known through that import, until the file is sent.
//!
//! A TOP-LEVEL NAME NOBODY CAN NAME AS A LIBRARY, IMPORTED ONLY FOR ITS EFFECT (AND DOTTED STDLIB MEMBERSHIP).
//! An absolute dotted import whose first part is in the interpreter's own library (`interpreter-library-names.json`
//! or `interpreter-library-modules.json`) and whose full dotted name is NOT in the handed pinned module+submodule
//! list (`interpreter-library-modules.json`, its `names`; where that table is absent, every dotted name under a
//! stdlib top-level name fails closed) is written NOT KNOWN under ONE gap of
//! `import_of_module_of_input_not_in_folder`, reason `unread`, whether used or unused. Otherwise, an absolute import
//! whose target would be written known and outside the input (no read file is it, the listing whole and holding
//! nothing for it), whose target is NOT a known interpreter library module (single-part in
//! `interpreter-library-names.json`, or dotted in `interpreter-library-modules.json` when both tables are handed)
//! and whose first part is NOT a package the declaration names as a library (an item of its `libraries` list that is
//! an object whose `name` is a text, held by the package index's normal form, pinned_package.rs `normal`, called and
//! not written again), is written NOT KNOWN under ONE gap of `import_of_module_of_input_not_in_folder`, reason
//! `unread`, where it is EFFECT-ONLY: a star import (it binds names nobody can list); or no known reference of the
//! importing file whose root is a name reads, by the language's lookup, the one binding made by that import (for
//! `from m import a, b`, any binding of that from-import statement; for `import a, b`, the binding at this import's
//! own node alone; `used`, below);
//! or a dynamic site stands in the importing file (the dynamic maker's own finders, dynamic.rs `spelled_in`, or a
//! site fact of the file). The binding site's maker stands after this one and reads its targets, so the lookup is
//! made here from the facts made before it, the scopes, the declarations, the source bindings and the references:
//! from the reference's own scope up the parent chain, a class's block passed over but for a read in it, a scope
//! that states the name `global` sending the read to the module's scope and one that states it `nonlocal` passed
//! over; the first scope that binds the name is where it is found; the read uses the statement's binding where that
//! scope is the binding's own and binds the name exactly once. A reference or a scope not known shows no use. An
//! import whose bound names are so read keeps its reading, outside the input and known. What it costs: an
//! application's own module that is not sent and is named like a module of the interpreter's library or of a
//! declared library is read as that library, and a package imported by another name than its index name (`jwt` for
//! `PyJWT`) and imported only for its effect reads not known until it is named by that name.
//!
//! AN EXACT MODULE ON THE REPOSITORY ROOT. With no stated import roots, the root is the repository top. Where
//! the listing is whole, the module has a canonical name from the top and every proper prefix names a regular
//! package with a known initialiser, and no other listed directory offers that first part,
//! ask the unread-file test from the top alone. A competing script directory keeps the uncertainty. The module's own file and
//! initialiser, initialisers along the way, and any from-import child are still checked at that root. A file
//! below an unrelated folder cannot stand in for any of them. This rule does not establish an import order,
//! clear import-system changes, or treat a namespace as a regular package. All listed directories are possible
//! launch directories. A stated import root supplies a name and cannot overrule an observed launch-directory competitor.
//! An unlocated skipped file, link or nonregular entry (or missing walk counters) leaves the target unread.
//!
//! THE LISTING IS ASKED FROM EACH FOLDER BELOW THE TOP TOO WHEN THE EXACT PATH IS UNAVAILABLE. A source folder
//! kept below the top is where names start when that folder is on the import path, which the kernel does not know.
//! The unread-file test is asked from the top and each folder below the top that leads a listed entry, by the same
//! endings (`candidate_by_ending`). The first applicable gap still stands where the file is met. In particular,
//! a library module whose name is the tail of an unread file's path somewhere below the top reads not known.
//!
//! A FIRST PART THAT IS A FOLDER WITH NO PYTHON FILE. An absolute name whose first part, from the top or from a
//! start the listing is asked from (the top and each folder below it that leads a listed entry), is a listed folder
//! holding no read file and no listed Python file (a source name, or one of the handed table's endings; with no table
//! any name with a point) is never written known and outside the input: the folder is the application's own, and
//! what the interpreter takes under that name the half cannot read. It is written not known under
//! `import_of_bare_folder`, `unsupported`, in the bare folder's place among the rules (the unread-file rules first,
//! then the bare folder, then below the top). With roots stated and the first part met under exactly one stated
//! root, the test is asked from that root's folder alone, as the unread-file test is. What it costs: a folder of
//! data named like a library's module (a folder `html` beside an import of the interpreter's own `html`) turns that
//! import not known, where the interpreter takes the library's module; no table of library names is read.
//!
//! A NAME TAKEN FROM A READ PACKAGE THAT NO FILE OF THE FOLDER HOLDS. For `from P import name` where P is a read
//! package (its module is a read initialiser's), the module joined with the name taken is asked too: where no read
//! file is that module, the listing holds nothing for it, the listing is whole, and no known binding of `name`
//! stands in the module scope of P's own file (the source bindings' facts, made before this step), the target is
//! not known under `import_of_module_of_input_not_in_folder`, `unread`. A name that the pinned loader provides and
//! that a literal-only regular initialiser chain preserves is already an attribute of P, so the missing-child
//! gap does not stand. For any other name the rule is asked ONLY
//! WHERE THE MODULE SCOPE's BINDINGS OF P's OWN FILE ARE WHOLE FOR THAT NAME: its module scope fact stands, the
//! census's own test (census.rs, `binding_gaps` and `withheld`, called and not written again) withholds neither that
//! scope's bindings nor that name, no binding fact of the file stands not known, the file's top binds no hook for
//! missing names (`__getattr__`), and no dynamic spelling stands in the file (a site of the dynamic maker's, by its
//! own two finders called over the file's tree, dynamic.rs `spelled_in`: a namespace write by a computed key among
//! them). Where they are not whole (a star import, the hook, a dynamic spelling), the name may well be there and the
//! cause is a form this half does not follow, never a file the customer kept back: the target is written as before
//! the rule, and the later makers carry the gap that is true.
//!
//! STATED IMPORT ROOTS. Where the declaration states import roots (its member `import_roots`, read once by
//! import_roots.rs, `stated`), the module names start at them (modules.rs) and an absolute name's FIRST PART is asked
//! of EVERY stated root: what that root holds for the part (a module file by the endings; a folder with an
//! initialiser; a folder with no initialiser that holds a listed Python file; read, or listed and unread:
//! import_roots.rs, `meet`). NO SEARCH ORDER of the interpreter's is read. MET UNDER TWO OR MORE stated roots, in any
//! form: NOT KNOWN, under the first construct that applies: `import_of_unread_file_of_input` where any meet is a listed
//! file no root reads; else `import_of_bare_folder` where any is a folder with no initialiser; else `module_shadowed`
//! (this rule stands before the gaps of module names, which it would otherwise meet first). MET UNDER EXACTLY ONE: the
//! rest of the name is read inside the folder that root gives and never asked of another root, by the rules above
//! with that root's folder as the start: the unread-file test asked from that root alone; the read file it meets, whose
//! module-name fact is the name (known, inside the input), or ANOTHER name (`import_by_other_spelling`: one file is not
//! modelled as two module objects; the customer states the roots as the application uses them), or not known (the
//! target not known under the gap that names that fact). MET UNDER NONE: the rules above, with the below-the-top test
//! restated: a name that meets no read file from any stated root and meets one when a folder that is no stated root
//! (the top among them, where it is not stated) on the way to a read file is taken as the start; it never becomes
//! known and outside. A relative import's level is applied to the file's own name fact, so beyond the top is beyond
//! the root the file's name starts at. Where the member is present and not of the form, this maker writes its own
//! gap of `import_roots_not_read` at the input's extent withholding the import target's kind, whether or not the
//! input holds an import statement, and every target is not known under it with no gap more; the makers after it
//! then write what they derive from a target not known under that gap's construct, as for any gap of the input's
//! extent over a kind they read. With none stated nothing of this paragraph applies and no byte moves.
//!
//! A PRIVATE NAME IN A CLASS's CODE. Inside a class the language rewrites a name of the private form (two leading
//! underscores, not two trailing, no point: binding_forms.rs, `private_form`) with the class's name, and an import
//! statement takes the rewritten name: a from-import of such a name takes the module's rewritten attribute, and a
//! module named by ONE identifier of that form (`import __m`, `from __m import x`, `from .__m import x`) is imported
//! under the rewritten name; a dotted module name is left as written. This maker reads both as written. So where the
//! statement's own scope is in a class's code (resolve.rs, `in_class_code`, the one test the binding site's step
//! asks too, over this step's made facts read by `links::read_handed`) and the import fact's `imported`, or its
//! `module` (the text after the dots), is of the form, a target that would be written known is written NOT KNOWN
//! under ONE gap of `private_name_read_in_class` at the import, extent fact, reason `unsupported`, whether the module
//! is inside the input or outside it. A target already not known for another cause keeps that cause and its gap: the
//! rule stands last, where the target would be written known, one gap a target. The makers that read the whole list
//! of targets then follow by their own rules (package_imported_unread.rs, `not_whole`; bindings.rs,
//! `submodule_gaps`), under their own constructs.

use std::collections::{BTreeMap, BTreeSet};

use super::binding_forms::private_form;
use super::census;
use super::declared_import_root::NOT_READ;
use super::dynamic;
use super::import_roots::{self, Form, Stated};
use super::links;
use super::resolve;
use super::modules::{
    candidate_by_ending, cap_figure, finish, gap, listed_and_roots, module_endings, root_of, val, Draft, STRING_CAP,
};
use crate::eval::kinds::{KindList, Sort};
use crate::eval::types::Reason;
use crate::json::{self, Value};
use crate::trunk::step::{self, Entries, Handed, Input, Made, Returned, Status, Stop};

pub(super) const IMPORT_TARGET: &str = "syn.import_target";
pub(super) const IMPORT: &str = "syn.import";
const MODULE_NAME: &str = "pysyn.module_name";
pub(super) const GAP: &str = "syn.gap";
const OUTCOME: &str = "syn.file_outcome";
const SCOPE: &str = "syn.scope";
const BINDING: &str = "syn.binding";
const DYNAMIC_SITE: &str = "syn.dynamic_site";

/// The module's hook for missing names: a module whose top binds it answers any name taken from it.
const HOOK_FOR_MISSING_NAMES: &str = "__getattr__";

const RELATIVE_IMPORT_BEYOND_TOP: &str = "pysyn.relative_import_beyond_top";
const VALUE_OVER_BOUND: &str = "pysyn.value_over_bound";
pub(super) const MODULE_BELOW_TOP: &str = "pysyn.module_below_top";
pub(super) const IMPORT_OF_BARE_FOLDER: &str = "pysyn.import_of_bare_folder";
pub(super) const IMPORT_OF_UNREAD_FILE_OF_INPUT: &str = "pysyn.import_of_unread_file_of_input";
pub(super) const IMPORT_OF_MODULE_OF_INPUT_NOT_IN_FOLDER: &str = "pysyn.import_of_module_of_input_not_in_folder";
pub(super) const MODULE_SHADOWED: &str = "pysyn.module_shadowed";
const IMPORT_BY_OTHER_SPELLING: &str = "pysyn.import_by_other_spelling";

/// An initialiser's stem, before any ending.
const INITIALISER_STEM: &str = "__init__";

/// The pinned lists of the interpreter's own library: top-level modules (`interpreter-library-names.json`) and
/// top-level modules plus dotted submodules (`interpreter-library-modules.json`), each with its schema word and
/// exact three members.
const LIBRARY_NAMES: &str = "interpreter-library-names.json";
const LIBRARY_SCHEMA: &str = "assure-core.vocab.interpreter-library-names/v1";
const LIBRARY_MODULES: &str = "interpreter-library-modules.json";
const LIBRARY_MODULES_SCHEMA: &str = "assure-core.vocab.interpreter-library-modules/v1";
const LIBRARY_KEYS: [&str; 3] = ["interpreter_release", "names", "schema"];

const REFERENCE: &str = "syn.reference";
const DECLARATION: &str = "pysyn.scope_declaration";

/// The binding constructs that bind a name by an import (links.rs holds the same three).
const IMPORT_BINDINGS: [&str; 3] = ["import", "import_from", "import_dotted_head"];

const SOURCE_SUFFIX: &str = ".py";
const INITIALISER: &str = "__init__.py";

/// The place operands an import target copies from its import, in the kind's order.
const PLACE: [&str; 4] = ["line", "col", "end_line", "end_col"];

pub(super) fn text<'a>(kinds: &KindList, f: &'a Made, name: &str) -> Option<&'a str> {
    val(kinds, f, name).and_then(Value::as_str)
}

/// A reference to a fact of a kind whose identity operands are a path and a node (the import statement's and the
/// import target's): the id the driver gives that fact, read from its identity, by the one id function, whose stop
/// is this step's.
fn reference(kinds: &KindList, kind: &str, path: &str, node: &Value) -> Result<Value, Stop> {
    Ok(Value::Str(step::fact_id(kinds, kind, &[Value::Str(path.to_string()), node.clone()])?))
}

/// The gaps of the handed facts that withhold what one target reads: the import's own fact, the site file's module
/// name, or the module name of any file that may give the target's module or a package above it. By rule, from the
/// gap's own operands, not by a list of rows. The site file's own module name is read only for a relative import.
fn withholding<'a>(
    kinds: &KindList,
    made: &'a [Made],
    site: &str,
    node: &Value,
    modules: &[&str],
    relative: bool,
) -> Option<&'a Made> {
    made.iter().filter(|g| g.kind == GAP).find(|g| {
        let kind = text(kinds, g, "withholds_kind");
        let extent = text(kinds, g, "extent");
        let wpath = text(kinds, g, "withholds_path");
        let wname = text(kinds, g, "withholds_name");
        match (kind, extent) {
            (Some(k), Some("input")) => k == IMPORT || k == MODULE_NAME,
            (Some(k), Some(_)) if k == IMPORT => {
                wpath == Some(site) && (extent == Some("file") || same_int(val(kinds, g, "node"), node))
            }
            (Some(k), Some(_)) if k == MODULE_NAME => {
                (relative && wpath == Some(site)) || wname.is_some_and(|w| modules.iter().any(|m| *m == w))
            }
            _ => false,
        }
    })
}

/// Whether an operand of a kind of the checked list is of sort identity; one the list does not hold is not.
fn is_identity(kinds: &KindList, kind: &str, name: &str) -> bool {
    kinds
        .files
        .iter()
        .flat_map(|f| f.kinds.iter())
        .find(|k| k.id == kind)
        .and_then(|k| k.operands.iter().find(|o| o.name == name))
        .is_some_and(|o| o.sort == Sort::Identity)
}

/// Whether a value is the integer another is.
fn same_int(a: Option<&Value>, b: &Value) -> bool {
    matches!((a, b), (Some(Value::Int(x)), Value::Int(y)) if x == y)
}

/// The module and every package above it: `a.b.c` gives `a`, `a.b`, `a.b.c`.
fn chain(module: &str) -> Vec<String> {
    let parts: Vec<&str> = module.split('.').collect();
    (1..=parts.len()).map(|k| parts[..k].join(".")).collect()
}

/// The dotted names that some folder below the top, taken as if names started there, makes meet: `whole`, a read
/// file as a module, a read file as a package's initialiser, and a folder on the way that holds a read file and
/// has no initialiser of the read set. A folder below the top is one on the way from the top to a read file (a
/// listed source file a handed root reads). `bare`, the names from the top of the folders on the way to a read file,
/// the top folder included, that have no initialiser of the read set. Found once for the read set.
struct BelowTop {
    whole: BTreeSet<String>,
    bare: BTreeSet<String>,
}

/// With import roots stated (`stated`), the starts are every folder on the way to a read file that is NO stated
/// root, the top among them where it is not stated; and `bare` is empty (a folder with no initialiser below a stated
/// root is a meet of the first part there, asked by the import's own rule).
fn below_top(given: &Handed, stated: Option<&[String]>) -> Result<BelowTop, Stop> {
    let (files, roots) = listed_and_roots(given)?;
    let is_stated = |start: &[&str]| {
        stated.is_some_and(|rs| rs.iter().any(|r| import_roots::folder(r) == start.join("/").as_str()))
    };
    // the first start: the top itself only where roots are stated (with none, names from the top are the facts')
    let kmin = if stated.is_some() { 0 } else { 1 };
    let read: Vec<&str> = files
        .iter()
        .map(String::as_str)
        .filter(|p| p.ends_with(SOURCE_SUFFIX) && root_of(p, &roots).is_some())
        .collect();
    let inits: BTreeSet<&str> = read.iter().filter_map(|p| p.strip_suffix(INITIALISER)?.strip_suffix('/')).collect();
    let (mut whole, mut bare_top) = (BTreeSet::new(), BTreeSet::new());
    // each folder on the way that has no initialiser of the read set, by its parts, once
    let mut bare: BTreeSet<Vec<&str>> = BTreeSet::new();
    for p in &read {
        let parts: Vec<&str> = p.split('/').collect();
        let (dirs, last) = (&parts[..parts.len() - 1], parts[parts.len() - 1]);
        // names starting below the k-th part: the folder `dirs[..k]` below the top
        for k in kmin..=dirs.len() {
            if is_stated(&dirs[..k]) {
                continue;
            }
            let mut name: Vec<&str> = dirs[k..].to_vec();
            if last == INITIALISER {
                if !name.is_empty() {
                    whole.insert(name.join("."));
                }
            } else {
                name.push(&last[..last.len() - SOURCE_SUFFIX.len()]);
                whole.insert(name.join("."));
            }
        }
        for j in 1..=dirs.len() {
            if !inits.contains(dirs[..j].join("/").as_str()) {
                bare.insert(dirs[..j].to_vec());
            }
        }
        // each folder on the way, the top folder included, that has no initialiser of the read set, by its name
        // from the top
        for j in 1..=dirs.len() {
            if stated.is_none() && !inits.contains(dirs[..j].join("/").as_str()) {
                bare_top.insert(dirs[..j].join("."));
            }
        }
    }
    for f in &bare {
        for k in kmin..f.len() {
            if !is_stated(&f[..k]) {
                whole.insert(f[k..].join("."));
            }
        }
    }
    Ok(BelowTop { whole, bare: bare_top })
}

/// Whether an absolute name that meets no read file from the top is one a folder below the top would make meet:
/// the name itself, or any leading part of it that is a read module, a read package initialiser, or a bare read
/// folder below the top.
fn met_below_top(below: &BelowTop, module: &str) -> bool {
    chain(module).iter().any(|m| below.whole.contains(m))
}

/// The snapshot's listing as the half's input holds it: every listed entry's path, read or not, once each (the handed
/// file list's paths, then the second stage's load's paths, then the snapshot's entries' paths), the read set (a
/// listed source file a declared root covers), whether the listing is whole (no entry or listed file without a path's
/// text, and the entries handed), and the handed endings table's endings (none where no table is handed).
pub(crate) struct Listing {
    every: Vec<String>,
    read: BTreeSet<String>,
    pub(crate) whole: bool,
    lookup_starts: BTreeMap<String, BTreeSet<String>>,
    endings: Option<Vec<String>>,
    /// The starts the listing is asked from: the top (empty), then each folder below the top that leads a listed
    /// entry, each once, in sorted order.
    starts: Vec<String>,
    /// Each folder's direct children among the listed entries, by the folder's path (the top's empty), in the
    /// listing's order.
    children: BTreeMap<String, Vec<String>>,
}

pub(crate) fn listing(given: &Handed) -> Result<Listing, Stop> {
    let Input::Py(p) = given.input else { return Err(Stop) };
    let (files, roots) = listed_and_roots(given)?;
    let mut whole = crate::trunk::walk_left_out::all_files_named(&p.walk_left_out)
        && p.files.iter().all(|f| f.path.is_some());
    let mut seen: BTreeSet<String> = BTreeSet::new();
    let mut every: Vec<String> = Vec::new();
    let mut add = |q: &str, every: &mut Vec<String>| {
        if seen.insert(q.to_string()) {
            every.push(q.to_string());
        }
    };
    for q in files.iter().chain(p.loaded.repo_paths.iter()) {
        add(q, &mut every);
    }
    match &p.entries {
        Entries::Handed(entries) => {
            for e in entries {
                match &e.path {
                    Some(q) => add(q, &mut every),
                    None => whole = false,
                }
            }
        }
        Entries::NotHanded => whole = false,
    }
    let read = every.iter().filter(|q| q.ends_with(SOURCE_SUFFIX) && root_of(q, &roots).is_some()).cloned().collect();
    let mut folders: BTreeSet<String> = BTreeSet::new();
    let mut children: BTreeMap<String, Vec<String>> = BTreeMap::new();
    for q in &every {
        let (dir, name) = q.rsplit_once('/').unwrap_or(("", q.as_str()));
        children.entry(dir.to_string()).or_default().push(name.to_string());
        let parts: Vec<&str> = dir.split('/').collect();
        for k in 1..=parts.len() {
            if !dir.is_empty() {
                folders.insert(parts[..k].join("/"));
            }
        }
    }
    // The working or launcher directory can be outside app_roots. Index every
    // possible first component at its actual parent, including namespace folders.
    let endings = module_endings(given.input)?;
    let mut lookup_starts: BTreeMap<String, BTreeSet<String>> = BTreeMap::new();
    for folder in &folders {
        let (parent, name) = folder.rsplit_once('/').unwrap_or(("", folder));
        lookup_starts.entry(name.to_string()).or_default().insert(parent.to_string());
    }
    for (dir, names) in &children {
        for name in names {
            if let Some((stem, _)) = name.split_once('.')
                && candidate_by_ending(name, stem, endings.as_deref())
            {
                lookup_starts.entry(stem.to_string()).or_default().insert(dir.clone());
            }
        }
    }
    let starts = std::iter::once(String::new()).chain(folders).collect();
    Ok(Listing { every, read, whole, endings, starts, children, lookup_starts })
}

impl Listing {
    fn competing_start(&self, first: &str, selected: &str) -> bool {
        self.lookup_starts.get(first).is_some_and(|dirs| dirs.iter().any(|d| d != selected))
    }

    /// A listed namesake can survive even when the name maker withheld its fact.
    pub(crate) fn has_local_candidate(&self, module: &str) -> bool {
        let parts: Vec<_> = module.split('.').collect();
        self.lookup_starts.get(parts[0]).is_some_and(|starts| starts.iter().any(|dir| {
            let folder = under(dir, &parts.join("/"));
            !self.files_at(dir, &parts).is_empty() || self.children.contains_key(&folder)
        }))
    }

    /// A module name describes a path. Selecting that path also requires a
    /// complete walk, one possible lookup directory, and a read initializer
    /// at every package prefix. Relative imports already have a package, so
    /// only absolute imports and Django string entries compare search starts.
    pub(crate) fn local_issue(&self, module: &str, path: &str) -> Option<(&'static str, &'static str)> {
        self.import_issue(module, path, true)
    }

    fn import_issue(&self, module: &str, path: &str, absolute: bool) -> Option<(&'static str, &'static str)> {
        if !self.whole {
            return Some((IMPORT_OF_UNREAD_FILE_OF_INPUT, "unread"));
        }
        let parts: Vec<_> = module.split('.').collect();
        let tail = parts.join("/");
        let start = [format!("{tail}.py"), format!("{tail}/{INITIALISER}")].iter().find_map(|suffix| {
            let prefix = path.strip_suffix(suffix.as_str())?;
            if prefix.is_empty() { Some("") } else { prefix.strip_suffix('/') }
        });
        let Some(start) = start else { return Some((MODULE_SHADOWED, "unsupported")) };
        if absolute && self.competing_start(parts[0], start) {
            return Some((MODULE_SHADOWED, "unsupported"));
        }
        for n in 1..=parts.len() {
            let candidates = self.files_at(start, &parts[..n]);
            let expected = if n == parts.len() { path.to_owned() } else {
                under(start, &format!("{}/{INITIALISER}", parts[..n].join("/")))
            };
            if !self.read.contains(&expected) {
                return Some((IMPORT_OF_BARE_FOLDER, "unsupported"));
            }
            if !matches!(candidates.as_slice(), [one] if one == &expected) {
                return Some((MODULE_SHADOWED, "unsupported"));
            }
        }
        None
    }

    /// The listed entries that are direct children of the folder `dir` (the top where it is empty) and whose name
    /// the module-names maker's own test takes as a file of `stem`.
    /// Each is returned as its whole listed path.
    fn of_stem(&self, dir: &str, stem: &str) -> Vec<String> {
        self.children
            .get(dir)
            .into_iter()
            .flatten()
            .filter(|f| !f.is_empty() && candidate_by_ending(f, stem, self.endings.as_deref()))
            .map(|f| under(dir, f))
            .collect()
    }

    /// The listed files of a module by its parts, with names starting at the folder `start` (the top where it is
    /// empty): its own file in its folder, and its own initialiser.
    fn files_at(&self, start: &str, parts: &[&str]) -> Vec<String> {
        let (dir, stem) = (under(start, &parts[..parts.len() - 1].join("/")), parts[parts.len() - 1]);
        let mut out = self.of_stem(&dir, stem);
        out.extend(self.of_stem(&under(start, &parts.join("/")), INITIALISER_STEM));
        out
    }

    /// The listed entries beneath the folder a module's parts name, at any depth, with names starting at the folder
    /// `start` (the top where it is empty).
    fn beneath_at(&self, start: &str, parts: &[&str]) -> Vec<&str> {
        let dir = format!("{}/", under(start, &parts.join("/")));
        self.every.iter().filter(|q| q.starts_with(&dir)).map(String::as_str).collect()
    }

    /// Whether the first part of an absolute name, from the top or from any start, is a listed folder that holds no
    /// read file and no listed Python file: a folder of the application's own, never a package outside it.
    fn bare_first_part(&self, first: &str) -> bool {
        self.bare_first_part_from(&self.starts, first)
    }

    /// The same asked from the given starts alone (with import roots stated, the one root that meets the first part).
    fn bare_first_part_from(&self, starts: &[String], first: &str) -> bool {
        starts.iter().any(|start| {
            let dir = format!("{}/", under(start, first));
            let mut beneath = self.every.iter().filter(|q| q.starts_with(&dir)).peekable();
            beneath.peek().is_some() && beneath.all(|q| !self.read.contains(q) && !self.python_file(q))
        })
    }

    /// Whether a listed entry's name has a source ending: `.py`, or one of the handed table's endings; with no table
    /// handed, any name with a point (the widest reading).
    fn python_file(&self, q: &str) -> bool {
        let name = q.rsplit('/').next().unwrap_or(q);
        name.ends_with(SOURCE_SUFFIX)
            || match &self.endings {
                Some(es) => es.iter().any(|e| name.ends_with(e.as_str())),
                None => name.contains('.'),
            }
    }

    /// The reason word where the import of `module` (and, for a from-import, the name taken) goes through an unread
    /// file of the input: `unread` where a listed source file that no root covers stands on the way, `unsupported`
    /// where only listed files with no source ending do; none where every listed file on the way is read.
    /// The listing is asked from the top and from each folder below the top that leads a listed entry, the same way:
    /// met from any start, the import goes through the unread file.
    fn through_unread(&self, module: &str, taken: Option<&str>) -> Option<&'static str> {
        self.through_unread_from(&self.starts, module, taken)
    }

    /// The same asked from the given starts alone (with import roots stated, the one root that meets the first part).
    fn through_unread_from(&self, starts: &[String], module: &str, taken: Option<&str>) -> Option<&'static str> {
        let parts: Vec<&str> = module.split('.').filter(|x| !x.is_empty()).collect();
        if parts.is_empty() {
            return None;
        }
        let mut on_the_way: Vec<String> = Vec::new();
        for start in starts {
            // the module file and the initialiser of each prefix the name passes through, first part to last but one
            for k in 1..parts.len() {
                on_the_way.extend(self.files_at(start, &parts[..k]));
            }
            on_the_way.extend(self.files_at(start, &parts));
            if let Some(name) = taken {
                let mut joined = parts.clone();
                joined.push(name);
                on_the_way.extend(self.files_at(start, &joined));
            }
        }
        let unread: Vec<String> = on_the_way.into_iter().filter(|q| !self.read.contains(q)).collect();
        if unread.is_empty() {
            None
        } else if unread.iter().any(|q| q.ends_with(SOURCE_SUFFIX)) {
            Some("unread")
        } else {
            Some("unsupported")
        }
    }
}

/// A path below a folder: `rest` itself under the top (an empty folder), the folder itself for an empty `rest`.
fn under(dir: &str, rest: &str) -> String {
    match (dir.is_empty(), rest.is_empty()) {
        (true, _) => rest.to_string(),
        (false, true) => dir.to_string(),
        (false, false) => format!("{dir}/{rest}"),
    }
}

/// A read file's module name as seen from the stated root `root` (the top's folder is empty): its path made relative
/// to that root, its folders' names and then its stem joined by points, an initialiser (`init`) naming its package, by
/// the rule modules.rs names a file from the first root that reaches it. None where the root does not contain it.
fn seen_from(root: &str, path: &str, init: bool) -> Option<String> {
    let rest = import_roots::rest_under(root, path)?;
    let stem = rest.strip_suffix(SOURCE_SUFFIX)?;
    let parts: Vec<&str> = stem.split('/').collect();
    let parts = if init { &parts[..parts.len() - 1] } else { &parts[..] };
    Some(parts.join("."))
}

/// The packages of the input by the half's own module-name facts: each read initialiser's module, and each folder on
/// the way to a read file (every proper prefix of a module name).
fn packages_of_input(kinds: &KindList, names: &[&Made]) -> BTreeSet<String> {
    let mut out = BTreeSet::new();
    for n in names {
        let Some(m) = text(kinds, n, "module") else { continue };
        let parts: Vec<&str> = m.split('.').filter(|x| !x.is_empty()).collect();
        if matches!(val(kinds, n, "is_package_init"), Some(Value::Bool(true))) {
            out.insert(parts.join("."));
        }
        for k in 1..parts.len() {
            out.insert(parts[..k].join("."));
        }
    }
    out
}

/// Whether a known binding of `name` stands in the module scope of the file `path`, among the facts the steps
/// before this one made (the source bindings' maker stands before it in the step list). Where none stands (the file
/// binds the name nowhere, or no binding fact of the file was made), it does not.
fn bound_at_top(kinds: &KindList, made: &[Made], path: &str, name: &str) -> Result<bool, Stop> {
    let Some(scope) = made.iter().find(|f| {
        f.kind == SCOPE && text(kinds, f, "path") == Some(path) && text(kinds, f, "scope_kind") == Some("module")
    }) else {
        return Ok(false);
    };
    let identity: Vec<Value> = ["path", "node", "scope_kind"].iter().map(|o| val(kinds, scope, o).cloned().unwrap_or(Value::Null)).collect();
    let id = step::fact_id(kinds, SCOPE, &identity)?;
    Ok(made.iter().any(|b| {
        b.kind == BINDING
            && b.status == Status::Known
            && text(kinds, b, "path") == Some(path)
            && text(kinds, b, "name") == Some(name)
            && text(kinds, b, "scope") == Some(id.as_str())
    }))
}

/// Whether the module scope's bindings of the file `path` are whole for `name`, among the facts the steps before this
/// one made and the file's tree: its module scope fact stands; the census's own test over the known gaps that
/// withhold the binding kind (`census::binding_gaps`, `census::withheld`) withholds neither that scope nor that name;
/// no binding fact of the file stands not known; its top binds no hook for missing names; and no dynamic spelling
/// stands in the file (`spelled`, the paths of the files the dynamic maker's own finders meet a site in). Where any
/// of them fails it is not whole.
fn bindings_whole(kinds: &KindList, made: &[Made], spelled: &BTreeSet<String>, path: &str, name: &str) -> Result<bool, Stop> {
    let Some(scope) = made.iter().find(|f| {
        f.kind == SCOPE && text(kinds, f, "path") == Some(path) && text(kinds, f, "scope_kind") == Some("module")
    }) else {
        return Ok(false);
    };
    let identity: Vec<Value> = ["path", "node", "scope_kind"].iter().map(|o| val(kinds, scope, o).cloned().unwrap_or(Value::Null)).collect();
    let key = json::ordered(&Value::Str(step::fact_id(kinds, SCOPE, &identity)?));
    let gaps = census::binding_gaps(kinds, made)?;
    if census::withheld(kinds, &gaps, &key, Some(path), name) {
        return Ok(false);
    }
    if made.iter().any(|b| b.kind == BINDING && b.status != Status::Known && text(kinds, b, "path") == Some(path)) {
        return Ok(false);
    }
    if bound_at_top(kinds, made, path, HOOK_FOR_MISSING_NAMES)? {
        return Ok(false);
    }
    if spelled.contains(path) || made.iter().any(|d| d.kind == DYNAMIC_SITE && text(kinds, d, "path") == Some(path)) {
        return Ok(false);
    }
    Ok(true)
}

/// The supported initialiser can set ordinary module names to scalar values.
/// It cannot remove a loader-provided name or run another loader before access.
fn literal_initialiser(input: &Input, path: &str) -> bool {
    let Input::Py(p) = input else { return false };
    let Some(tree) = p.loaded.view.trees.get(&path.to_string()).and_then(|id| p.loaded.arenas.get(id)) else {
        return false;
    };
    let root = crate::k2::NodeId(0);
    let literal = |n| tree.ty(n) == "Constant"
        && matches!(tree.scalar(n, "value"), Some(Value::Null | Value::Bool(_) | Value::Int(_) | Value::Str(_)));
    tree.ty(root) == "Module" && tree.list(root, "body").iter().all(|&stmt| {
        match tree.ty(stmt) {
            "Pass" => true,
            "Expr" => tree.node(stmt, "value").is_some_and(literal),
            "Assign" => {
                tree.node(stmt, "value").is_some_and(literal)
                    && tree.list(stmt, "targets").iter().all(|&target| tree.ty(target) == "Name")
            }
            _ => false,
        }
    })
}

/// The names a handed pinned interpreter-library table holds; none where it is not handed. Read by the tree's
/// refusing parse and held to its form: one object of exactly its three members, `schema` the word,
/// `interpreter_release` three numbers joined by points, `names` a list of texts in sorted order with no text twice.
/// Any other bytes are a fault of ours (the entry holds the table to its sha256): the step's stop. The release is
/// not judged here.
fn library_table(input: &Input, table_name: &str, expected_schema: &str) -> Result<Option<BTreeSet<String>>, Stop> {
    let Input::Py(p) = input else { return Err(Stop) };
    let Some(bytes) = p.tables.get(table_name) else { return Ok(None) };
    let doc = json::parse_unique(bytes).map_err(|_| Stop)?;
    let Value::Obj(members) = &doc else { return Err(Stop) };
    if members.len() != LIBRARY_KEYS.len() || members.iter().any(|(k, _)| !LIBRARY_KEYS.contains(&k.as_str())) {
        return Err(Stop);
    }
    if doc.get("schema").and_then(Value::as_str) != Some(expected_schema) {
        return Err(Stop);
    }
    let release = doc.get("interpreter_release").and_then(Value::as_str).ok_or(Stop)?;
    let parts: Vec<&str> = release.split('.').collect();
    if parts.len() != 3 || parts.iter().any(|x| x.is_empty() || !x.bytes().all(|b| b.is_ascii_digit())) {
        return Err(Stop);
    }
    let Some(Value::Arr(items)) = doc.get("names") else { return Err(Stop) };
    let mut out: Vec<String> = Vec::new();
    for it in items {
        let Value::Str(t) = it else { return Err(Stop) };
        if out.last().is_some_and(|l| l.as_str() >= t.as_str()) {
            return Err(Stop);
        }
        out.push(t.clone());
    }
    Ok(Some(out.into_iter().collect()))
}

fn library_names(input: &Input) -> Result<Option<BTreeSet<String>>, Stop> {
    library_table(input, LIBRARY_NAMES, LIBRARY_SCHEMA)
}

fn library_modules(input: &Input) -> Result<Option<BTreeSet<String>>, Stop> {
    library_table(input, LIBRARY_MODULES, LIBRARY_MODULES_SCHEMA)
}

/// The normal names of the packages the declaration names as libraries: each item of its top-level `libraries` list
/// that is an object whose `name` is a text of the index's form. A made form that is no object, or no such list,
/// names none.
fn declared_libraries(input: &Input) -> Result<BTreeSet<String>, Stop> {
    let Input::Py(p) = input else { return Err(Stop) };
    let mut out = BTreeSet::new();
    let Ok(Value::Obj(members)) = json::parse_unique(&p.declaration_made) else { return Ok(out) };
    let Some(Value::Arr(libs)) = json::get(&members, "libraries") else { return Ok(out) };
    for it in libs {
        let Value::Obj(m) = it else { continue };
        if let Some(Value::Str(name)) = json::get(m, "name") {
            if let Some(n) = super::pinned_package::normal(name) {
                out.insert(n);
            }
        }
    }
    Ok(out)
}

/// The id of a scope fact, by the one id function.
fn scope_id(kinds: &KindList, f: &Made) -> Result<String, Stop> {
    let identity: Vec<Value> = ["path", "node", "scope_kind"].iter().map(|o| val(kinds, f, o).cloned().unwrap_or(Value::Null)).collect();
    step::fact_id(kinds, SCOPE, &identity)
}

/// Whether a known reference of the file `path` whose root is a name reads, by the language's lookup, the one binding
/// of that name that the import statement of the import at `node` made (the known source bindings of an import's
/// construct whose statement is the statement of the binding at the import's own place: every name the statement
/// binds, one import or more). The lookup goes from the reference's own scope up the parent chain among the file's known
/// scopes: a class's block is passed over but where the read stands in it; a scope that states the name `global` sends
/// the read to the file's module scope, one that states it `nonlocal` is passed over; the first scope that binds the
/// name (any known binding of the file) is where it is found. The read uses the statement's binding where that scope
/// is the binding's own and binds the name exactly once. A reference, scope or binding not known shows no use.
fn used(kinds: &KindList, made: &[Made], path: &str, node: &Value, form: &str) -> Result<bool, Stop> {
    let import_binding = |b: &Made| {
        b.kind == BINDING
            && b.status == Status::Known
            && text(kinds, b, "path") == Some(path)
            && text(kinds, b, "construct").is_some_and(|c| IMPORT_BINDINGS.contains(&c))
    };
    // for a from-import (`from m import a, b`), every binding of that statement shares module `m`; for a plain
    // `import a, b` (or `import a as x, b as y`), each comma-separated alias imports its own module, so only the
    // binding at this import's own node shows use of this module
    let own: Vec<(&str, &str)> = if matches!(form, "from_import" | "from_import_as") {
        let statements: BTreeSet<&str> = made
            .iter()
            .filter(|b| import_binding(b) && same_int(val(kinds, b, "node"), node))
            .filter_map(|b| text(kinds, b, "statement"))
            .collect();
        made.iter()
            .filter(|b| import_binding(b) && text(kinds, b, "statement").is_some_and(|t| statements.contains(t)))
            .filter_map(|b| Some((text(kinds, b, "name")?, text(kinds, b, "scope")?)))
            .collect()
    } else {
        made.iter()
            .filter(|b| import_binding(b) && same_int(val(kinds, b, "node"), node))
            .filter_map(|b| Some((text(kinds, b, "name")?, text(kinds, b, "scope")?)))
            .collect()
    };
    if own.is_empty() {
        return Ok(false);
    }
    // the file's known scopes: id, kind and parent
    let mut scopes: BTreeMap<String, (&str, Option<&str>)> = BTreeMap::new();
    let mut module_scope: Option<String> = None;
    for f in made.iter().filter(|f| f.kind == SCOPE && f.status == Status::Known && text(kinds, f, "path") == Some(path)) {
        let id = scope_id(kinds, f)?;
        let k = text(kinds, f, "scope_kind").unwrap_or("");
        if k == "module" {
            module_scope = Some(id.clone());
        }
        scopes.insert(id, (k, text(kinds, f, "parent")));
    }
    let binds = |scope: &str, name: &str| {
        made.iter()
            .filter(|b| {
                b.kind == BINDING
                    && b.status == Status::Known
                    && text(kinds, b, "path") == Some(path)
                    && text(kinds, b, "scope") == Some(scope)
                    && text(kinds, b, "name") == Some(name)
            })
            .count()
    };
    let stated = |scope: &str, name: &str| {
        made.iter()
            .filter(|d| {
                d.kind == DECLARATION
                    && d.status == Status::Known
                    && text(kinds, d, "path") == Some(path)
                    && text(kinds, d, "scope") == Some(scope)
                    && text(kinds, d, "name") == Some(name)
            })
            .find_map(|d| text(kinds, d, "form"))
    };
    for r in made.iter().filter(|r| r.kind == REFERENCE && r.status == Status::Known && text(kinds, r, "path") == Some(path)) {
        if text(kinds, r, "root_form") != Some("name") {
            continue;
        }
        let Some(name) = text(kinds, r, "root") else { continue };
        let Some(&(_, bound_in)) = own.iter().find(|(n, _)| *n == name) else { continue };
        let Some(start) = text(kinds, r, "scope") else { continue };
        let mut at: Option<String> = Some(start.to_string());
        let mut found: Option<String> = None;
        while let Some(s) = at.take() {
            let Some(&(k, parent)) = scopes.get(&s) else { break };
            match stated(&s, name) {
                Some("global") => {
                    if let Some(m) = &module_scope {
                        if binds(m, name) > 0 {
                            found = Some(m.clone());
                        }
                    }
                    break;
                }
                Some(_) => {}
                None if k == "class" && s != start => {}
                None if binds(&s, name) > 0 => {
                    found = Some(s);
                    break;
                }
                None => {}
            }
            at = parent.map(str::to_string);
        }
        if let Some(f) = found {
            if f == bound_in && binds(&f, name) == 1 {
                return Ok(true);
            }
        }
    }
    Ok(false)
}

/// The step: one import target per import statement's fact, in the order those facts were made; under a gap of the
/// input's extent of the outcome maker's rows, no target and one gap for the kind (links.rs, `input_derived`).
pub fn make(given: &Handed) -> Returned {
    let (kinds, made) = (given.kinds, given.made);
    if let Some(g) = links::input_derived(kinds, made, IMPORT_TARGET).map_err(links::stop)? {
        return Ok(vec![g]);
    }
    let bound = cap_figure(given.caps, STRING_CAP)?;
    // the import roots the declaration states, by the one shared reading of the member
    let stated = import_roots::stated(given.input)?;
    let stated_roots: Option<&[String]> = match &stated {
        Stated::Roots(r) => Some(r.as_slice()),
        _ => None,
    };
    let names: Vec<&Made> = made.iter().filter(|f| f.kind == MODULE_NAME && f.status == Status::Known).collect();
    let regular_packages: BTreeMap<_, _> = names
        .iter()
        .filter(|n| matches!(val(kinds, n, "is_package_init"), Some(Value::Bool(true))))
        .filter_map(|n| Some((text(kinds, n, "module")?, text(kinds, n, "path")?)))
        .collect();
    let below = below_top(given, stated_roots)?;
    let listed = listing(given)?;
    let packages = packages_of_input(kinds, &names);
    // the files a dynamic spelling stands in, by the dynamic maker's own finders, found once where first asked
    let mut spelled: Option<BTreeSet<String>> = None;
    // the interpreter library's names and module+submodule list by the pinned tables, and the declaration's libraries
    let library = library_names(given.input)?;
    let library_mods = library_modules(given.input)?;
    let declared = declared_libraries(given.input)?;
    // the made facts read in the links' form, for the one test of a class's code, read once where first asked
    let mut reads: Option<Vec<links::Read<'_>>> = None;
    let mut out: Vec<Draft> = Vec::new();
    // the member present and not of the form: one gap of the input's extent for the import target's kind, whether
    // or not the input holds an import statement
    if stated == Stated::NotRead {
        out.push(gap(NOT_READ, IMPORT_TARGET, "input", None, None, None, None, "unsupported", None));
    }
    for s in made.iter().filter(|f| f.kind == IMPORT) {
        let site = text(kinds, s, "path").unwrap_or("").to_string();
        let node = val(kinds, s, "node").cloned().unwrap_or(Value::Null);
        let mut values: Vec<(&'static str, Value)> =
            vec![("site_path", Value::Str(site.clone())), ("node", node.clone())];
        for p in PLACE {
            values.push((p, val(kinds, s, p).cloned().unwrap_or(Value::Null)));
        }
        values.push(("import", reference(kinds, IMPORT, &site, &node)?));
        let target_ref = reference(kinds, IMPORT_TARGET, &site, &node)?;
        let form = text(kinds, s, "form").unwrap_or("");
        let word = match form {
            "import" | "import_as" => "not_from",
            "star" => "module",
            _ => "attribute_or_submodule",
        };
        // a target not known: its identity operands kept, every operand of sort value null (the place it would
        // copy from its import, and the import's own reference, among them)
        let not_known = |mut values: Vec<(&'static str, Value)>, reason: Reason| {
            values.extend([
                ("module", Value::Null),
                ("path", Value::Null),
                ("outside_input", Value::Null),
                ("attribute_or_submodule", Value::Null),
                ("language", Value::Null),
            ]);
            for (k, v) in values.iter_mut() {
                if !is_identity(kinds, IMPORT_TARGET, k) {
                    *v = Value::Null;
                }
            }
            Draft { kind: IMPORT_TARGET, status: Status::Uncertain(reason), values }
        };
        let here = |construct: &str, field: Option<&str>, cap: Option<&str>, reason: &str, met: Option<&str>| {
            let mut g = gap(construct, IMPORT_TARGET, "fact", Some(&site), None, field, cap, reason, met);
            for (k, v) in g.values.iter_mut() {
                if *k == "node" {
                    *v = node.clone();
                } else if *k == "withholds_fact" {
                    *v = target_ref.clone();
                }
            }
            g
        };
        // the member present and not of the form: no target known, under the gap of the input's extent above
        if stated == Stated::NotRead {
            out.push(not_known(values, Reason::Unsupported));
            continue;
        }
        // the site's own module name, where its file has one
        let site_name = names.iter().find(|n| text(kinds, n, "path") == Some(site.as_str()));
        // the absolute module the statement names, its relative level applied
        // a level that cannot be parsed is the step's stop, never an absolute import
        let level = match val(kinds, s, "level") {
            Some(Value::Int(l)) => l.parse::<usize>().map_err(|_| Stop)?,
            _ => return Err(Stop),
        };
        let written = text(kinds, s, "module").or_else(|| text(kinds, s, "dotted")).unwrap_or("");
        let module: Option<String> = if level == 0 {
            Some(written.to_string())
        } else {
            match site_name {
                None => None,
                Some(n) => {
                    let m = text(kinds, n, "module").unwrap_or("");
                    let init = matches!(val(kinds, n, "is_package_init"), Some(Value::Bool(true)));
                    let mut pkg: Vec<&str> = m.split('.').filter(|x| !x.is_empty()).collect();
                    if !init {
                        pkg.pop();
                    }
                    if level > pkg.len() {
                        None
                    } else {
                        pkg.truncate(pkg.len() + 1 - level);
                        if !written.is_empty() {
                            pkg.push(written);
                        }
                        Some(pkg.join("."))
                    }
                }
            }
        };
        let above: Vec<String> = module.as_deref().map(chain).unwrap_or_default();
        let above_refs: Vec<&str> = above.iter().map(String::as_str).collect();
        // with roots stated: what each stated root holds for the name's first part
        let first: Option<String> =
            module.as_deref().and_then(|m| m.split('.').find(|x| !x.is_empty())).map(str::to_string);
        let meets: Vec<(&str, import_roots::Meet)> = match (stated_roots, &first) {
            (Some(rs), Some(f)) => import_roots::meets(rs, f, &listed.every, &listed.read, listed.endings.as_deref()),
            _ => Vec::new(),
        };
        // met under two or more: not known under the first construct that applies (no search order is read)
        let twice: Option<(&str, &str)> = if meets.len() >= 2 {
            Some(if meets.iter().any(|(_, m)| m.unread) {
                (IMPORT_OF_UNREAD_FILE_OF_INPUT, if meets.iter().any(|(_, m)| m.unread_source) { "unread" } else { "unsupported" })
            } else if meets.iter().any(|(_, m)| m.form == Form::Bare) {
                (IMPORT_OF_BARE_FOLDER, "unsupported")
            } else {
                (MODULE_SHADOWED, "unsupported")
            })
        } else {
            None
        };
        // a gap of a module name at the extent of a fact or module: the rule of two meets stands before it
        let name_gap = |g: &Made| {
            text(kinds, g, "withholds_kind") == Some(MODULE_NAME) && text(kinds, g, "extent") != Some("input")
        };
        // a fact it read not known, or a gap that withholds one: the target not known, the met gap's construct; its
        // ground the met gap, or, where the met gap names a file's outcome fact as its ground, that same fact
        if let Some(g) = withholding(kinds, made, &site, &node, &above_refs, level > 0).filter(|g| twice.is_none() || !name_gap(g)) {
            let construct = text(kinds, g, "construct").unwrap_or("").to_string();
            let reason = text(kinds, g, "gap_reason").unwrap_or("unsupported").to_string();
            // the met gap's cap goes with its construct and its reason: a bound passed is named on every gap of it
            let cap = text(kinds, g, "cap").map(str::to_string);
            out.push(not_known(values, Reason::parse(&reason).ok_or(Stop)?));
            out.push(here(&construct, None, cap.as_deref(), &reason, Some(GAP)));
            let outcome = match (text(kinds, g, "met_by_kind"), text(kinds, g, "met_by")) {
                (Some(OUTCOME), Some(at)) => Some(at.to_string()),
                _ => None,
            };
            if let (Some(at), Some(d)) = (outcome, out.last_mut()) {
                for (k, v) in d.values.iter_mut() {
                    if *k == "met_by_kind" {
                        *v = Value::Str(OUTCOME.to_string());
                    } else if *k == "met_by" {
                        *v = Value::Str(at.clone());
                    }
                }
            }
            continue;
        }
        if let Status::Uncertain(r) = &s.status {
            out.push(not_known(values, *r));
            continue;
        }
        let Some(module) = module else {
            // row 14: a level past the top of the site's package, or a relative import from a file under no root
            out.push(not_known(values, Reason::Unsupported));
            out.push(here(RELATIVE_IMPORT_BEYOND_TOP, None, None, "unsupported", None));
            continue;
        };
        // row 21: the module's text past the value form's bound
        if module.len() > bound {
            out.push(not_known(values, Reason::BoundExhausted));
            // the target is written not known whole, so the gap names no field of it
            out.push(here(VALUE_OVER_BOUND, None, Some(STRING_CAP), "bound_exhausted", None));
            continue;
        }
        // with roots stated, a first part met under two or more stated roots: not known
        if let Some((construct, reason)) = twice {
            out.push(not_known(values, Reason::parse(reason).ok_or(Stop)?));
            out.push(here(construct, None, None, reason, None));
            continue;
        }
        // with roots stated and the first part met under exactly one: the rest read inside that root's folder alone
        let start: Option<String> = match meets.as_slice() {
            [(r, _)] => Some(import_roots::folder(r).to_string()),
            _ => None,
        };
        let dir = start.as_deref().unwrap_or("");
        // through a listed file of the input that is no read file: the module's own file, its own initialiser, the
        // initialiser of any package on the way, or for a from-import the module joined with the name taken
        let taken = match form {
            "from_import" | "from_import_as" => text(kinds, s, "imported"),
            _ => None,
        };
        let top_target = if start.is_none() {
            names.iter().find(|n| text(kinds, n, "module") == Some(module.as_str()))
        } else {
            None
        };
        let exact_top = stated_roots.is_none()
            && listed.whole
            && top_target.is_some()
            && above
                .split_last()
                .is_some_and(|(_, prefixes)| prefixes.iter().all(|prefix| regular_packages.contains_key(prefix.as_str())));
        // A launcher outside the read roots can select a different first component.
        let alternative = level == 0 && first.as_ref().is_some_and(|f| listed.competing_start(f, dir));
        let unread = match &start {
            Some(d) => listed.through_unread_from(std::slice::from_ref(d), &module, taken),
            None if exact_top && !alternative => listed.through_unread_from(&[String::new()], &module, taken),
            None => listed.through_unread(&module, taken),
        };
        if let Some(reason) = unread {
            out.push(not_known(values, Reason::parse(reason).ok_or(Stop)?));
            out.push(here(IMPORT_OF_UNREAD_FILE_OF_INPUT, None, None, reason, None));
            continue;
        }
        if alternative && (start.is_some() || top_target.is_some()) {
            out.push(not_known(values, Reason::Unsupported));
            out.push(here(MODULE_SHADOWED, None, None, "unsupported", None));
            continue;
        }
        let parts: Vec<&str> = module.split('.').filter(|x| !x.is_empty()).collect();
        let target = match &start {
            None => top_target,
            Some(d) => {
                // the read file the name meets inside the one root: its own file, or its own initialiser
                let at = under(d, &parts.join("/"));
                let file = [format!("{at}{SOURCE_SUFFIX}"), format!("{at}/{INITIALISER}")]
                    .into_iter()
                    .find(|q| listed.read.contains(q));
                match file {
                    None => None,
                    Some(f) => match names.iter().find(|n| text(kinds, n, "path") == Some(f.as_str())) {
                        Some(n) if text(kinds, n, "module") == Some(module.as_str()) => Some(n),
                        Some(_) => {
                            // the file's one name is another: the other spelling
                            out.push(not_known(values, Reason::Unsupported));
                            out.push(here(IMPORT_BY_OTHER_SPELLING, None, None, "unsupported", None));
                            continue;
                        }
                        None => {
                            // the file's name not known: the target not known under the gap that names it
                            let g = made.iter().find(|g| {
                                g.kind == GAP
                                    && text(kinds, g, "withholds_kind") == Some(MODULE_NAME)
                                    && text(kinds, g, "withholds_path") == Some(f.as_str())
                            });
                            let construct = g.and_then(|g| text(kinds, g, "construct")).unwrap_or(MODULE_SHADOWED).to_string();
                            let reason = g.and_then(|g| text(kinds, g, "gap_reason")).unwrap_or("unsupported").to_string();
                            let cap = g.and_then(|g| text(kinds, g, "cap")).map(str::to_string);
                            out.push(not_known(values, Reason::parse(&reason).ok_or(Stop)?));
                            out.push(here(&construct, None, cap.as_deref(), &reason, g.map(|_| GAP)));
                            continue;
                        }
                    },
                }
            }
        };
        // a folder that the module's path (or any prefix of it) names, from the top or from any folder below the top
        // for an absolute import (or from the one stated root), holding listed Python files none of which is read:
        // files of the input that nobody read
        if target.is_none() && !parts.is_empty() {
            let top_only = [String::new()];
            let starts_for_beneath: &[String] = match &start {
                Some(d) => std::slice::from_ref(d),
                None if level == 0 => &listed.starts,
                None => &top_only,
            };
            let has_unread_dir = starts_for_beneath.iter().any(|st| {
                (1..=parts.len()).any(|k| {
                    let beneath: Vec<&str> =
                        listed.beneath_at(st, &parts[..k]).into_iter().filter(|q| listed.python_file(q)).collect();
                    !beneath.is_empty() && !beneath.iter().any(|q| listed.read.contains(*q))
                })
            });
            if has_unread_dir {
                out.push(not_known(values, Reason::Unread));
                out.push(here(IMPORT_OF_UNREAD_FILE_OF_INPUT, None, None, "unread", None));
                continue;
            }
        }
        // a name that meets no read file from the top and that from the top is a folder holding a read file and
        // having no initialiser of the read set: never known and outside; with roots stated, the same inside the one
        // root that meets the first part
        let bare_inside = start.is_some() && target.is_none() && !parts.is_empty() && {
            let at = under(dir, &parts.join("/"));
            let lead = format!("{at}/");
            !listed.read.contains(&format!("{at}/{INITIALISER}")) && listed.read.iter().any(|q| q.starts_with(&lead))
        };
        // and an absolute name whose first part, from the top or from a start the listing is asked from, is a listed
        // folder that holds no read file and no listed Python file: never known and outside; with roots stated and the
        // first part met under exactly one, asked from that root alone, as the unread-file test is
        let bare_first = level == 0
            && parts.first().is_some_and(|f| match &start {
                Some(d) => listed.bare_first_part_from(std::slice::from_ref(d), f),
                None => listed.bare_first_part(f),
            });
        if target.is_none() && (below.bare.contains(&module) || bare_inside || bare_first) {
            out.push(not_known(values, Reason::Unsupported));
            out.push(here(IMPORT_OF_BARE_FOLDER, None, None, "unsupported", None));
            continue;
        }
        // a name that meets no read file from the top and that a folder below the top would make meet
        if target.is_none() && level == 0 && met_below_top(&below, &module) {
            out.push(not_known(values, Reason::Unsupported));
            out.push(here(MODULE_BELOW_TOP, None, None, "unsupported", None));
            continue;
        }
        // the names the read files are seen by where this import is read: with roots stated, each file's path made
        // relative to the one stated root that meets the first part (met under none, to each stated root that
        // contains it), as modules.rs names a file from its first root; with none stated, the module-name facts' own
        let seen: Vec<(String, bool)> = if target.is_none() {
            let asked: Vec<&str> = match (&start, stated_roots) {
                (Some(_), _) => vec![meets[0].0],
                (None, Some(rs)) => rs.iter().map(String::as_str).collect(),
                (None, None) => Vec::new(),
            };
            names
                .iter()
                .flat_map(|n| {
                    let init = matches!(val(kinds, n, "is_package_init"), Some(Value::Bool(true)));
                    let path = text(kinds, n, "path").unwrap_or("");
                    let mut by: Vec<(String, bool)> = Vec::new();
                    if stated_roots.is_none() {
                        by.extend(text(kinds, n, "module").map(|m| (m.to_string(), init)));
                    }
                    by.extend(asked.iter().filter_map(|r| seen_from(r, path, init)).map(|m| (m, init)));
                    by
                })
                .collect()
        } else {
            Vec::new()
        };
        // a read module file (no initialiser) at a name, as seen there; and a package there (an initialiser of the
        // name, or a folder of the name on the way to a read file)
        let file_at = |m: &str| seen.iter().any(|(s, i)| !*i && s == m);
        let package_at = |m: &str| seen.iter().any(|(s, i)| (*i && s == m) || s.strip_prefix(m).is_some_and(|r| r.starts_with('.')));
        // a module beneath a package of the input that the listing holds nothing for: the application's own module,
        // not in the folder; where the listing is not whole it cannot say so, and the first construct stands; asked
        // of the prefixes with no read module file at them (the module-file rule below takes those)
        // a package is the facts' own, or one as seen from the stated root that meets the first part (`seen_from`)
        if target.is_none() && (1..parts.len()).any(|k| {
            let p = parts[..k].join(".");
            (packages.contains(&p) || package_at(&p)) && !file_at(&p)
        }) {
            let nothing = listed.files_at(dir, &parts).is_empty() && !listed.beneath_at(dir, &parts).iter().any(|q| listed.python_file(q));
            if nothing && listed.whole {
                out.push(not_known(values, Reason::Unread));
                out.push(here(IMPORT_OF_MODULE_OF_INPUT_NOT_IN_FOLDER, None, None, "unread", None));
                continue;
            }
        }
        // a name taken from a read package that the package's own file binds nowhere and that the listing holds
        // nothing for: the application's own module, not in the folder, asked of the module joined with the name
        // taken as the first construct asks it; where the listing is not whole the rule below stands; asked only where
        // the module scope's bindings of the package's own file are whole for that name
        if let (Some(name), Some(n)) = (taken, target) {
            let init = matches!(val(kinds, n, "is_package_init"), Some(Value::Bool(true)));
            let mut joined = parts.clone();
            joined.push(name);
            let dotted = joined.join(".");
            let nothing = !names.iter().any(|m| text(kinds, m, "module") == Some(dotted.as_str()))
                && listed.files_at(dir, &joined).is_empty()
                && !listed.beneath_at(dir, &joined).iter().any(|q| listed.python_file(q));
            let file = text(kinds, n, "path").unwrap_or("");
            if init && nothing && listed.whole && !bound_at_top(kinds, made, file, name)? {
                let spelled = match &mut spelled {
                    Some(s) => &*s,
                    None => &*spelled.insert(dynamic::spelled_in(given)?),
                };
                if bindings_whole(kinds, made, spelled, file, name)? {
                    let loader_name = name.starts_with("__")
                        && above.iter().all(|prefix| {
                            regular_packages.get(prefix.as_str()).is_some_and(|path| {
                                let expected = format!("{}/{INITIALISER}", under(dir, &prefix.replace('.', "/")));
                                *path == expected && literal_initialiser(given.input, path)
                            })
                        })
                        && resolve::module_own_names(given.input)?
                            .is_some_and(|(_, initialiser)| initialiser.contains(name));
                    if !loader_name {
                        out.push(not_known(values, Reason::Unread));
                        out.push(here(IMPORT_OF_MODULE_OF_INPUT_NOT_IN_FOLDER, None, None, "unread", None));
                        continue;
                    }
                }
            }
        }
        let path = target.and_then(|n| text(kinds, n, "path")).map(|p| Value::Str(p.to_string())).unwrap_or(Value::Null);
        let outside = matches!(path, Value::Null);
        // An unnamed entry may be a same-directory package or its initializer, even when a source file is listed.
        if !listed.whole {
            out.push(not_known(values, Reason::Unread));
            out.push(here(IMPORT_OF_UNREAD_FILE_OF_INPUT, None, None, "unread", None));
            continue;
        }
        // an absolute name whose first part, or any proper prefix, is a read module file, no initialiser, and no
        // package of the input, as seen from a stated root that reaches it (the one that meets the first part; with
        // none stated, the name from the top): never outside and known. An unsent folder of that name beside the file
        // is what the interpreter takes, and sending it is the mend: not known, `unread`
        if outside
            && level == 0
            && (1..parts.len()).any(|k| {
                let p = parts[..k].join(".");
                file_at(&p) && !package_at(&p)
            })
        {
            out.push(not_known(values, Reason::Unread));
            out.push(here(IMPORT_OF_MODULE_OF_INPUT_NOT_IN_FOLDER, None, None, "unread", None));
            continue;
        }
        if outside && alternative {
            out.push(not_known(values, Reason::Unsupported));
            out.push(here(MODULE_BELOW_TOP, None, None, "unsupported", None));
            continue;
        }
        // a dotted import whose first part is in the interpreter's own library (by library_names or library_mods) and
        // whose full dotted name is NOT in the handed pinned module+submodule list (or when no module+submodule list
        // is handed, failing closed) is not known, whether used or unused; and a top-level name the listing holds
        // nothing for, that is neither a known interpreter library module (single-part in library_names, or dotted in
        // library_mods when both are handed) nor a package whose index normal form matches a library named in the
        // declaration, imported only for its effect (a star import, no reference reading its binding, or a dynamic
        // site in the file): not known
        if outside && level == 0 && !parts.is_empty() {
            let top = parts[0];
            if parts.len() > 1 {
                let top_is_stdlib = library_mods.as_ref().is_some_and(|m| m.contains(top))
                    || library.as_ref().is_some_and(|n| n.contains(top));
                if top_is_stdlib && !library_mods.as_ref().is_some_and(|m| m.contains(module.as_str())) {
                    out.push(not_known(values, Reason::Unread));
                    out.push(here(IMPORT_OF_MODULE_OF_INPUT_NOT_IN_FOLDER, None, None, "unread", None));
                    continue;
                }
            }
            let interpreter = library.as_ref().is_some_and(|n| {
                if parts.len() == 1 {
                    n.contains(top)
                } else {
                    library_mods.as_ref().is_some_and(|m| m.contains(module.as_str()))
                }
            });
            let library_named = super::pinned_package::normal(top).is_some_and(|n| declared.contains(&n));
            if !interpreter && !library_named {
                let spelled = match &mut spelled {
                    Some(s) => &*s,
                    None => &*spelled.insert(dynamic::spelled_in(given)?),
                };
                let dynamic_here = spelled.contains(site.as_str())
                    || made.iter().any(|d| d.kind == DYNAMIC_SITE && text(kinds, d, "path") == Some(site.as_str()));
                if form == "star" || dynamic_here || !used(kinds, made, &site, &node, form)? {
                    out.push(not_known(values, Reason::Unread));
                    out.push(here(IMPORT_OF_MODULE_OF_INPUT_NOT_IN_FOLDER, None, None, "unread", None));
                    continue;
                }
            }
        }
        // a private name taken, or a module named by one private-form identifier, in a class's code: the language
        // takes the rewritten name, this maker the written one; where the target would be written known, not known
        let mut in_class = || {
            let reads = match &reads {
                Some(r) => r,
                None => &*reads.insert(links::read_handed(given).map_err(links::stop)?),
            };
            Ok::<bool, Stop>(resolve::in_class_code(reads, text(kinds, s, "scope")))
        };
        if (text(kinds, s, "imported").is_some_and(private_form) || text(kinds, s, "module").is_some_and(private_form))
            && in_class()?
        {
            out.push(not_known(values, Reason::Unsupported));
            out.push(here(resolve::PRIVATE_IN_CLASS, None, None, "unsupported", None));
            continue;
        }
        if let Value::Str(local_path) = &path
            && let Some((construct, reason)) = listed.import_issue(&module, local_path, level == 0)
        {
            out.push(not_known(values, Reason::parse(reason).ok_or(Stop)?));
            out.push(here(construct, None, None, reason, None));
            continue;
        }
        values.extend([
            ("module", Value::Str(module)),
            ("path", path),
            ("outside_input", Value::Bool(outside)),
            ("attribute_or_submodule", Value::Str(word.to_string())),
            ("language", Value::Str("python".to_string())),
        ]);
        out.push(Draft { kind: IMPORT_TARGET, status: Status::Known, values });
    }
    finish(kinds, out)
}
