//! The goal function (TsIngest's `GoalFn` parameter): which parse a source path is read by, script or module, or the
//! case where no one parse can be named. The table (`goal_of`) gives `decided script | decided module | case c`, its
//! arms in grammar/TsGoal.lean's order, arm for arm (`goalOf`: a hook first; then `core`; then a start flag over a
//! decision it reaches; then G4 over a script decision), and `c` is STRUCTURED: one arm word, TsGoal.lean's `G`
//! constructor's name, with that arm's arguments as members (no sentence). Its
//! facts come from the FINDERS: the nearest package.json by the tree's path bytes and its TsIngest reading; the pinned
//! release from the tree's pin files and the two release tables' value for it; the module form and its class from
//! the script record's nodes at the top level; the Annex B lexeme; the start forms a start file shows. Every kind
//! and flag is read by its NAME through the pinned copy's own tables; nothing here holds a compiler's number.
//!
//! The computed road's data files are HELD, not found: the folder's MANIFEST.json names each with its sha256, and a
//! file named there and absent, or present at another sum, is a setup refusal of its own line. A decided goal shows
//! in no reading (TsIngest's goal part gives a decided path none); `decided_goals` hands each source path's outcome
//! to the makers, and `maker_record` the record a maker reads for a decided one.

use super::listing::{Answer, ArgValue, CaseArg, GoalCase, GoalsMember, HookMet, Place, Reason, StartSeen};
use super::start::StartData;
use super::load::{Entry, Input, Names, Node, Pinned};
#[cfg(test)]
use super::load::Trees;
use super::pkg::{read_package_json, PkgOutcome};
use crate::json::{self, Value};
use crate::sha256;
use std::path::Path;

/// The manifest of the pinned folder and the four data files it holds.
pub const MANIFEST_FILE: &str = "MANIFEST.json";
pub const DETECT_FILE: &str = "DETECT-RELEASES.json";
pub const TYPES_FILE: &str = "TYPES-RELEASES.json";
pub const FORMS_FILE: &str = "MODULE-FORMS.json";
pub const START_FILE: &str = "START-FORMS.json";
pub const STARTS_FILE: &str = "STARTS.json";
pub const NODE_FILE: &str = "NODE-ITSELF.json";
pub const SHELL_FILE: &str = "SHELL.json";
pub const BASE_FILE: &str = "BASE-IMAGES.json";
pub const HOOK_FILE: &str = "HOOK-FORMS.json";
pub const ENV_FILE: &str = "ENV-NAMES.json";
pub const TEST_FILE: &str = "TEST-FILES.json";
pub const SETTINGS_FILE: &str = "MANAGER-SETTINGS.json";

/// The manifest's one table names exactly these twelve data files, in its (path byte) order.
const DATA_FILES: [&str; 12] = [
    BASE_FILE, DETECT_FILE, ENV_FILE, HOOK_FILE, SETTINGS_FILE, FORMS_FILE, NODE_FILE, SHELL_FILE, START_FILE, STARTS_FILE, TEST_FILE, TYPES_FILE,
];

/// A table's value for the pinned release.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Tri {
    Yes,
    No,
    Unknown,
}

impl Tri {
    pub fn word(self) -> &'static str {
        match self {
            Tri::Yes => "yes",
            Tri::No => "no",
            Tri::Unknown => "unknown",
        }
    }
}

/// The two goals.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Goal {
    Script,
    Module,
}

/// The table's outcome for one source path.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum GoalOutcome {
    Decided(Goal),
    Case(GoalCase),
}

/// The nearest package.json's reading, as G2 asks it.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum PkgRead {
    /// `present s`: its `type` member's text.
    Present(String),
    /// `absent`: read, no `type` member.
    Absent,
    /// its reading `failed step` (TsIngest reason 6).
    Failed,
    /// the path is not a regular file the reading read (a link, an `other` entry, over the bound, a folder).
    NotRead,
}

/// What the walk from a source path's folder up to the tree's root finds.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum PkgFind {
    /// the path has a node_modules segment (G2 f): no walk.
    NodeModules,
    /// the nearest package.json path and its reading.
    Nearest { path: Vec<u8>, read: PkgRead },
    /// none up to the tree's root (G2 g 1).
    NoneToRoot,
}

/// The file's module form on its script record: none, or the first SURE form, or else the first RETRY form, each by
/// its MODULE-FORMS name and its start.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum ModuleForm {
    None,
    Sure { kind: String, at: usize },
    Retry { kind: String, at: usize },
}

/// What the start shows (TsGoal.lean's `StartShows`), each with the path of the file that shows it: nothing; a flag
/// (it reaches every TypeScript decision and the ambiguous ones); or a hook, a preload, or a NODE_OPTIONS value (read
/// whole: it withholds every decision). A hook carries the offset of the first hook form in its file where the
/// file is code that holds one (`hook_in`), and none where a start file shows it.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Start {
    None,
    Flag(Vec<u8>),
    Hook(Vec<u8>, Option<usize>),
}

/// The facts of the whole tree: the pinned release's two table values and what the start shows.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Facts {
    pub detects: Tri,
    pub strips: Tri,
    pub start: Start,
}

// ---- the case arguments: TsGoal.lean's `G`, one arm word per constructor ----

/// The closed list of arm words, in TsGoal.lean's order of `G`'s constructors.
pub const ARMS: [&str; 14] = [
    "suffixStrips",
    "otherType",
    "readingFailed",
    "notRegular",
    "nodeModules",
    "noneToRoot",
    "unregisteredSuffix",
    "retryForm",
    "sureForm",
    "annexB",
    "tsStrips",
    "tsUntyped",
    "startFlag",
    "startHook",
];

fn arm(word: &'static str, ms: Vec<(&'static str, ArgValue)>) -> CaseArg {
    debug_assert!(ARMS.contains(&word));
    CaseArg::Arm(word, ms)
}

fn tri(v: Tri) -> ArgValue {
    ArgValue::Word(v.word().to_string())
}

fn two(c: CaseArg) -> GoalOutcome {
    GoalOutcome::Case(GoalCase::TwoTrees(c))
}

fn outside(c: CaseArg) -> GoalOutcome {
    GoalOutcome::Case(GoalCase::OutsideText(c))
}

// ---- the table ----

/// TsIngest's `suffix`: from the last `.` of the last segment, where that `.` is not the segment's first byte.
fn suffix(p: &[u8]) -> Option<&[u8]> {
    let seg = &p[p.iter().rposition(|&c| c == b'/').map_or(0, |i| i + 1)..];
    let dot = seg.iter().rposition(|&c| c == b'.')?;
    (dot > 0).then(|| &seg[dot..])
}

/// The eight source suffixes.
const SOURCE: [&[u8]; 8] = [b".ts", b".tsx", b".mts", b".cts", b".js", b".jsx", b".mjs", b".cjs"];

fn is_source(p: &[u8]) -> bool {
    suffix(p).is_some_and(|x| SOURCE.contains(&x))
}

/// The walk's reading of the nearest package.json, with the arm a type absent takes (TsGoal.lean's `byType`).
fn by_type(pkg: &PkgFind, absent: GoalOutcome) -> GoalOutcome {
    match pkg {
        PkgFind::Nearest { path, read: PkgRead::NotRead } => outside(arm("notRegular", vec![("pkg", ArgValue::Path(path.clone()))])),
        PkgFind::Nearest { path, read: PkgRead::Failed } => outside(arm("readingFailed", vec![("pkg", ArgValue::Path(path.clone()))])),
        PkgFind::Nearest { read: PkgRead::Present(s), .. } if s == "module" => GoalOutcome::Decided(Goal::Module),
        PkgFind::Nearest { read: PkgRead::Present(s), .. } if s == "commonjs" => GoalOutcome::Decided(Goal::Script),
        PkgFind::Nearest { path, read: PkgRead::Present(_) } => outside(arm("otherType", vec![("pkg", ArgValue::Path(path.clone()))])),
        PkgFind::Nearest { read: PkgRead::Absent, .. } => absent,
        PkgFind::NoneToRoot => two(arm("noneToRoot", vec![])),
        PkgFind::NodeModules => two(arm("nodeModules", vec![])),
    }
}

/// Ambiguous input (TsGoal.lean's `ambiguous`).
fn ambiguous(form: &ModuleForm, det: Tri) -> GoalOutcome {
    match form {
        ModuleForm::None => GoalOutcome::Decided(Goal::Script),
        ModuleForm::Sure { .. } if det == Tri::Yes => GoalOutcome::Decided(Goal::Module),
        ModuleForm::Sure { kind, at } => two(arm(
            "sureForm",
            vec![("kind", ArgValue::Word(kind.clone())), ("offset", ArgValue::Offset(*at)), ("detects", tri(det))],
        )),
        ModuleForm::Retry { kind, at } => {
            two(arm("retryForm", vec![("kind", ArgValue::Word(kind.clone())), ("offset", ArgValue::Offset(*at))]))
        }
    }
}

/// G1, G2x, G2, G3 and G5 (TsGoal.lean's `core`).
fn core(sfx: &[u8], pkg: &PkgFind, form: &ModuleForm, det: Tri, str_: Tri) -> GoalOutcome {
    let nm = matches!(pkg, PkgFind::NodeModules);
    match sfx {
        b".mjs" => GoalOutcome::Decided(Goal::Module),
        b".cjs" => GoalOutcome::Decided(Goal::Script),
        b".mts" | b".cts" if nm => two(arm("nodeModules", vec![])),
        b".mts" | b".cts" if str_ != Tri::Yes => two(arm("suffixStrips", vec![("strips", tri(str_))])),
        b".mts" => GoalOutcome::Decided(Goal::Module),
        b".cts" => GoalOutcome::Decided(Goal::Script),
        b".jsx" | b".tsx" => two(arm("unregisteredSuffix", vec![])),
        b".js" => by_type(pkg, ambiguous(form, det)),
        // .ts
        _ if nm => two(arm("nodeModules", vec![])),
        _ if str_ == Tri::Yes => by_type(pkg, two(arm("tsUntyped", vec![]))),
        _ => two(arm("tsStrips", vec![("strips", tri(str_))])),
    }
}

/// The files a start flag reaches (TsGoal.lean's `flagReaches`): every TypeScript file, a stated type included, and
/// a `.js` file whose nearest package.json states no type.
fn flag_reaches(sfx: &[u8], pkg: &PkgFind) -> bool {
    match sfx {
        b".ts" | b".mts" | b".cts" | b".tsx" => true,
        b".js" => matches!(pkg, PkgFind::Nearest { read: PkgRead::Absent, .. }),
        _ => false,
    }
}

/// THE TABLE for one source path (TsGoal.lean's `goalOf`, arm for arm): a hook first; then `core`; then a start flag
/// over a decision it reaches; then G4 over a script decision. A path of no source suffix is read as `.ts`'s
/// remainder never: the caller asks the table only of the eight suffixes.
pub fn goal_of(path: &[u8], pkg: &PkgFind, form: &ModuleForm, annex: Option<usize>, f: &Facts) -> GoalOutcome {
    if let Start::Hook(file, at) = &f.start {
        let mut ms = vec![("file", ArgValue::Path(file.clone()))];
        if let Some(o) = at {
            ms.push(("offset", ArgValue::Offset(*o)));
        }
        return two(arm("startHook", ms));
    }
    let sfx = suffix(path).unwrap_or(b"");
    let o = core(sfx, pkg, form, f.detects, f.strips);
    let o = match (&f.start, o) {
        (Start::Flag(file), GoalOutcome::Decided(_)) if flag_reaches(sfx, pkg) => {
            two(arm("startFlag", vec![("file", ArgValue::Path(file.clone()))]))
        }
        (_, o) => o,
    };
    match (annex, o) {
        (Some(off), GoalOutcome::Decided(Goal::Script)) => two(arm("annexB", vec![("offset", ArgValue::Offset(off))])),
        (_, o) => o,
    }
}

// ---- the module form and Annex B finders ----

/// One record's node table with the names line it indexes.
pub struct Tree<'a> {
    pub nodes: &'a [Node],
    pub names: &'a Names,
}

/// The kinds the finders read, each turned into its number at setup through the pinned kinds table, by name.
#[derive(Clone, Debug)]
pub struct Forms {
    // the sure forms
    import_decl: usize,
    import_equals: usize,
    export_decl: usize,
    export_assign: usize,
    // the retry forms
    meta: usize,
    await_expr: usize,
    for_of: usize,
    decl_list: usize,
    identifier: usize,
    // the carriers
    export_kw: usize,
    import_kw: usize,
    var_decl: usize,
    class_decl: usize,
    object_pattern: usize,
    array_pattern: usize,
    binding_element: usize,
    await_using: usize,
    block_scoped: usize,
    wrapper: Vec<String>,
    // Annex B
    binary: usize,
    less_than: usize,
    prefix: usize,
    bang: usize,
    decrement: usize,
    // a node of these kinds between a form and the source file puts the form below the top level
    function_like: Vec<usize>,
}

/// MODULE-FORMS's lists, by name, in their order; the carriers are this module's, so the file's lists are closed.
const SURE: [&str; 5] = ["ImportDeclaration", "ImportEqualsDeclaration", "ExportDeclaration", "ExportAssignment", "ExportKeyword"];
const RETRY: [&str; 7] = [
    "MetaProperty",
    "AwaitExpression",
    "ForOfStatement",
    "VariableDeclarationList",
    "Identifier",
    "VariableDeclarationList",
    "ClassDeclaration",
];
const ANNEX_B: [&str; 1] = ["BinaryExpression"];
const FUNCTION_LIKE: [&str; 7] = [
    "FunctionDeclaration",
    "FunctionExpression",
    "ArrowFunction",
    "MethodDeclaration",
    "Constructor",
    "GetAccessor",
    "SetAccessor",
];

fn names_of(v: Option<&Value>) -> Option<Vec<String>> {
    let Some(Value::Arr(xs)) = v else {
        return None;
    };
    let mut out = Vec::new();
    for x in xs {
        let Value::Obj(m) = x else {
            return None;
        };
        let n = json::get(m, "name")?.as_str()?;
        json::get(m, "carrier")?.as_str()?;
        json::get(m, "why")?.as_str()?;
        out.push(n.to_string());
    }
    Some(out)
}

impl Forms {
    /// MODULE-FORMS from its bytes, each kind and flag by name through the given tables.
    pub fn from_bytes(
        b: &[u8],
        kind: &dyn Fn(&str) -> Option<usize>,
        flag: &dyn Fn(&str) -> Option<usize>,
    ) -> Result<Forms, String> {
        let bad = |what: &str| format!("the data file {FORMS_FILE} is not of its form ({what})");
        let v = json::parse_unique(b).map_err(|e| bad(e.reason()))?;
        let Value::Obj(m) = &v else {
            return Err(bad("not an object"));
        };
        if json::get(m, "table").and_then(Value::as_str) != Some("MODULE-FORMS") {
            return Err(bad("table"));
        }
        let lists = [("sure", &SURE[..]), ("retry", &RETRY[..]), ("annex_b", &ANNEX_B[..])];
        for (key, want) in lists {
            let got = names_of(json::get(m, key)).ok_or_else(|| bad(key))?;
            if got != want {
                return Err(bad(&format!("its {key} list is not the finders' list")));
            }
        }
        let Some(Value::Arr(ws)) = json::get(m, "wrapper_names") else {
            return Err(bad("wrapper_names"));
        };
        let mut wrapper = Vec::new();
        for w in ws {
            wrapper.push(w.as_str().ok_or_else(|| bad("wrapper_names"))?.to_string());
        }
        let k = |n: &str| kind(n).ok_or_else(|| format!("the data file {FORMS_FILE} names the kind {n}, which the pinned kinds table does not hold"));
        let g = |n: &str| flag(n).ok_or_else(|| format!("the data file {FORMS_FILE} needs the node flag {n}, which the pinned node_flags table does not hold"));
        let mut function_like = Vec::new();
        for n in FUNCTION_LIKE {
            function_like.push(k(n)?);
        }
        // Let and Const stay held by name at setup (a block-scoped list is any of the bits, these among them)
        g("Let")?;
        g("Const")?;
        Ok(Forms {
            import_decl: k("ImportDeclaration")?,
            import_equals: k("ImportEqualsDeclaration")?,
            export_decl: k("ExportDeclaration")?,
            export_assign: k("ExportAssignment")?,
            meta: k("MetaProperty")?,
            await_expr: k("AwaitExpression")?,
            for_of: k("ForOfStatement")?,
            decl_list: k("VariableDeclarationList")?,
            identifier: k("Identifier")?,
            export_kw: k("ExportKeyword")?,
            import_kw: k("ImportKeyword")?,
            var_decl: k("VariableDeclaration")?,
            class_decl: k("ClassDeclaration")?,
            object_pattern: k("ObjectBindingPattern")?,
            array_pattern: k("ArrayBindingPattern")?,
            binding_element: k("BindingElement")?,
            await_using: g("AwaitUsing")?,
            block_scoped: g("BlockScoped")?,
            wrapper,
            binary: k("BinaryExpression")?,
            less_than: k("LessThanToken")?,
            prefix: k("PrefixUnaryExpression")?,
            bang: k("ExclamationToken")?,
            decrement: k("MinusMinusToken")?,
            function_like,
        })
    }
}

impl Tree<'_> {
    /// The nodes under `p` held by the member named `member`, in the table's order.
    fn children<'b>(&'b self, kids: &'b [Vec<usize>], p: usize, member: &'b str) -> impl Iterator<Item = usize> + 'b {
        kids[p].iter().copied().filter(move |&c| {
            self.nodes[c].member.is_some_and(|m| self.names.member_names.get(m).is_some_and(|n| n == member))
        })
    }

    fn extra(&self, i: usize, key: &str) -> Option<&Value> {
        self.nodes[i].extra.iter().find(|(k, _)| self.names.extra_keys.get(*k).is_some_and(|n| n == key)).map(|(_, v)| v)
    }

    fn extra_number(&self, i: usize, key: &str) -> Option<usize> {
        match self.extra(i, key)? {
            Value::Int(s) => s.parse().ok(),
            _ => None,
        }
    }

    /// An identifier's name, THE ONE TEXT EVERY FINDER COMPARES: its `escapedText` with the compiler's escape undone
    /// (the compiler adds one underscore in front of any name that begins with two, so `__dirname` stands as
    /// `___dirname`; a text of three or more leading underscores loses exactly one, and a source's own `___dirname`
    /// stands as `____dirname` and reads back `___dirname`, no wrapper name).
    fn escaped(&self, i: usize) -> Option<&str> {
        let s = self.extra(i, "escapedText")?.as_str()?;
        Some(if s.starts_with("___") { &s[1..] } else { s })
    }

    /// Each node's children, by index.
    fn kids(&self) -> Vec<Vec<usize>> {
        let mut kids = vec![Vec::new(); self.nodes.len()];
        for (i, n) in self.nodes.iter().enumerate() {
            if let Some(p) = n.parent.filter(|&p| p < i) {
                kids[p].push(i);
            }
        }
        kids
    }
}

/// The module form of a record: the first SURE form by start, or else the first RETRY form. A sure form counts at
/// the top level (no function-like node between it and the source file); an `export` modifier counts on any
/// statement directly under the source file, whatever its kind; an import MetaProperty is a RETRY form at ANY depth;
/// a wrapper name counts where it is any binding identifier of a top-level declaration's name, at any depth of an
/// object or array pattern.
pub fn module_form(t: &Tree, f: &Forms) -> ModuleForm {
    let kids = t.kids();
    // below[i]: a function-like node stands strictly between node i and the source file
    let mut below = vec![false; t.nodes.len()];
    for (i, n) in t.nodes.iter().enumerate() {
        if let Some(p) = n.parent.filter(|&p| p < i) {
            below[i] = below[p] || f.function_like.contains(&t.nodes[p].kind);
        }
    }
    // the binding identifiers of a declaration's name: the name itself where an identifier; through a pattern, each
    // element's own `name` (never a property name or an initializer), at any depth
    fn binds(t: &Tree, f: &Forms, kids: &[Vec<usize>], i: usize, out: &mut Vec<usize>) {
        let k = t.nodes[i].kind;
        if k == f.identifier {
            out.push(i);
        } else if k == f.object_pattern || k == f.array_pattern {
            for e in t.children(kids, i, "elements").collect::<Vec<_>>() {
                if t.nodes[e].kind == f.binding_element {
                    for n in t.children(kids, e, "name").collect::<Vec<_>>() {
                        binds(t, f, kids, n, out);
                    }
                }
            }
        }
    }
    let wrapper_bound = |name: usize| {
        let mut ids = Vec::new();
        binds(t, f, &kids, name, &mut ids);
        ids.into_iter().any(|i| t.escaped(i).is_some_and(|s| f.wrapper.iter().any(|w| w == s)))
    };
    let top = |i: usize| t.nodes[i].parent.is_some_and(|p| t.nodes[p].parent.is_none());
    let exported = |i: usize| top(i) && t.children(&kids, i, "modifiers").any(|c| t.nodes[c].kind == f.export_kw);
    let mut first_sure: Option<(usize, &str)> = None;
    let mut first_retry: Option<(usize, &str)> = None;
    for (i, n) in t.nodes.iter().enumerate() {
        if n.parent.is_none() {
            continue;
        }
        let k = n.kind;
        if k == f.meta && t.extra_number(i, "keywordToken") == Some(f.import_kw) {
            if first_retry.is_none_or(|(at, _)| n.start < at) {
                first_retry = Some((n.start, "MetaProperty"));
            }
            continue;
        }
        if below[i] {
            continue;
        }
        let sure = if k == f.import_decl {
            Some("ImportDeclaration")
        } else if k == f.import_equals {
            Some("ImportEqualsDeclaration")
        } else if k == f.export_decl {
            Some("ExportDeclaration")
        } else if k == f.export_assign {
            Some("ExportAssignment")
        } else if exported(i) {
            Some("ExportKeyword")
        } else {
            None
        };
        if let Some(name) = sure {
            if first_sure.is_none_or(|(at, _)| n.start < at) {
                first_sure = Some((n.start, name));
            }
            continue;
        }
        let scoped = n.flags & f.block_scoped;
        let retry = if k == f.await_expr {
            Some("AwaitExpression")
        } else if k == f.for_of && t.children(&kids, i, "awaitModifier").next().is_some() {
            Some("ForOfStatement")
        } else if k == f.decl_list && scoped == f.await_using {
            Some("VariableDeclarationList")
        } else if k == f.decl_list
            && scoped != 0
            && t.children(&kids, i, "declarations").any(|d| {
                t.nodes[d].kind == f.var_decl && t.children(&kids, d, "name").any(|nm| wrapper_bound(nm))
            })
        {
            Some("VariableDeclarationList")
        } else if k == f.identifier && t.escaped(i) == Some("await") {
            Some("Identifier")
        } else if k == f.class_decl && t.children(&kids, i, "name").any(|nm| wrapper_bound(nm)) {
            Some("ClassDeclaration")
        } else {
            None
        };
        if let Some(name) = retry {
            if first_retry.is_none_or(|(at, _)| n.start < at) {
                first_retry = Some((n.start, name));
            }
        }
    }
    match (first_sure, first_retry) {
        (Some((at, kind)), _) => ModuleForm::Sure { kind: kind.to_string(), at },
        (None, Some((at, kind))) => ModuleForm::Retry { kind: kind.to_string(), at },
        (None, None) => ModuleForm::None,
    }
}

/// G4's lexeme form BY POSITIONS ALONE, wherever the nodes hang in the record: a less-than token that is a
/// BinaryExpression's operator, starting at o, and ANY prefix `!` starting at o+1 whose operand is a prefix `--`
/// starting at o+2 (the bytes `<!--` at o; an operator binding tighter than less-than hides the `!` under it, so the
/// `!` is never asked to be the less-than's right). The least such o.
pub fn annex_b(t: &Tree, f: &Forms) -> Option<usize> {
    let kids = t.kids();
    let mut bangs = std::collections::BTreeSet::new();
    for (i, n) in t.nodes.iter().enumerate() {
        if n.kind == f.prefix
            && t.extra_number(i, "operator") == Some(f.bang)
            && t.children(&kids, i, "operand").any(|d| {
                t.nodes[d].kind == f.prefix && t.nodes[d].start == n.start + 1 && t.extra_number(d, "operator") == Some(f.decrement)
            })
        {
            bangs.insert(n.start);
        }
    }
    let mut least: Option<usize> = None;
    for (i, n) in t.nodes.iter().enumerate() {
        if n.kind != f.binary {
            continue;
        }
        for op in t.children(&kids, i, "operatorToken").filter(|&c| t.nodes[c].kind == f.less_than) {
            let o = t.nodes[op].start;
            if bangs.contains(&(o + 1)) && least.is_none_or(|l| o < l) {
                least = Some(o);
            }
        }
    }
    least
}

// ---- the nearest package.json ----

const PACKAGE_JSON: &[u8] = b"package.json";

/// The walk from a source path's folder up to the tree's root: the nearest path named package.json that is an entry
/// or a folder of the tree, and its reading by the listing's answer for it.
#[cfg(test)]
pub fn nearest_package(i: &Input, answers: &[(Vec<u8>, Answer)], path: &[u8]) -> PkgFind {
    if path.split(|&c| c == b'/').any(|s| s == b"node_modules") {
        return PkgFind::NodeModules;
    }
    let mut dir: &[u8] = &path[..path.iter().rposition(|&c| c == b'/').unwrap_or(0)];
    loop {
        let mut cand = dir.to_vec();
        if !cand.is_empty() {
            cand.push(b'/');
        }
        cand.extend_from_slice(PACKAGE_JSON);
        let entry = answers.iter().find(|(p, _)| *p == cand);
        let mut under = cand.clone();
        under.push(b'/');
        let folder = i.entries.iter().any(|(p, _)| p.starts_with(&under));
        if entry.is_some() || folder {
            let read = match entry {
                Some((_, Answer::Data(b))) => match read_package_json(i.bounds.json_depth, b) {
                    PkgOutcome::Present(s) => PkgRead::Present(s),
                    PkgOutcome::Absent => PkgRead::Absent,
                    PkgOutcome::Failed(_) => PkgRead::Failed,
                },
                Some((_, Answer::Listed(Reason::DataReadingFailed(_)))) => PkgRead::Failed,
                _ => PkgRead::NotRead,
            };
            return PkgFind::Nearest { path: cand, read };
        }
        if dir.is_empty() {
            return PkgFind::NoneToRoot;
        }
        dir = &dir[..dir.iter().rposition(|&c| c == b'/').unwrap_or(0)];
    }
}

// ---- the pin and the release tables ----

type Release = (u64, u64, u64);

/// A release table: ranges [from, below) with their values.
#[derive(Clone, Debug)]
pub struct Releases {
    ranges: Vec<(Release, Option<Release>, Tri)>,
}

/// `vA.B.C` (the `v` optional) as three whole numbers.
fn release(s: &str) -> Option<Release> {
    let s = s.strip_prefix('v').unwrap_or(s);
    let mut it = s.split('.');
    let mut n = || -> Option<u64> {
        let x = it.next()?;
        (!x.is_empty() && x.bytes().all(|c| c.is_ascii_digit()) && x.len() <= 9).then(|| x.parse().ok())?
    };
    let r = (n()?, n()?, n()?);
    it.next().is_none().then_some(r)
}

impl Releases {
    /// DETECT-RELEASES or TYPES-RELEASES from its bytes, `table` its own name.
    pub fn from_bytes(b: &[u8], table: &str) -> Result<Releases, String> {
        let bad = |what: &str| format!("the data file {table}.json is not of its form ({what})");
        let v = json::parse_unique(b).map_err(|e| bad(e.reason()))?;
        let Value::Obj(m) = &v else {
            return Err(bad("not an object"));
        };
        if json::get(m, "table").and_then(Value::as_str) != Some(table) {
            return Err(bad("table"));
        }
        let Some(Value::Arr(rs)) = json::get(m, "ranges") else {
            return Err(bad("ranges"));
        };
        let mut ranges = Vec::new();
        for r in rs {
            let Value::Obj(x) = r else {
                return Err(bad("a range not an object"));
            };
            let from = json::get(x, "from").and_then(Value::as_str).and_then(release).ok_or_else(|| bad("from"))?;
            let below = match json::get(x, "below") {
                Some(Value::Null) => None,
                Some(Value::Str(s)) => Some(release(s).ok_or_else(|| bad("below"))?),
                _ => return Err(bad("below")),
            };
            let value = match json::get(x, "value").and_then(Value::as_str) {
                Some("yes") => Tri::Yes,
                Some("no") => Tri::No,
                Some("unknown") => Tri::Unknown,
                _ => return Err(bad("value")),
            };
            if below.is_some_and(|e| e <= from) || json::get(x, "why").and_then(Value::as_str).is_none() {
                return Err(bad("a range"));
            }
            if !matches!(json::get(x, "source"), Some(Value::Obj(_))) {
                return Err(bad("source"));
            }
            ranges.push((from, below, value));
        }
        Ok(Releases { ranges })
    }
}

/// The pin the tree's pin files give.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Pin {
    /// no pin file at the root
    None,
    /// a pin that names no one range (lts/*, node, a codename), pins that differ, a pin file not read
    Unknown,
    /// the releases [lo, hi) the pin names: one release, a line, or a line and minor
    Range(Release, Release),
}

/// A pin's text: `N`, `N.M` or `N.M.P`, a leading `v` admitted; anything else names no one range.
fn pin_range(s: &str) -> Option<(Release, Release)> {
    let s = s.strip_prefix('v').unwrap_or(s);
    let parts: Vec<&str> = s.split('.').collect();
    let mut n = Vec::new();
    for p in &parts {
        if p.is_empty() || p.len() > 9 || !p.bytes().all(|c| c.is_ascii_digit()) {
            return None;
        }
        n.push(p.parse::<u64>().ok()?);
    }
    match n.as_slice() {
        [a] => Some(((*a, 0, 0), (a + 1, 0, 0))),
        [a, b] => Some(((*a, *b, 0), (*a, b + 1, 0))),
        [a, b, c] => Some(((*a, *b, *c), (*a, *b, c + 1))),
        _ => None,
    }
}

/// The three pin files, at the tree's root only.
const PIN_FILES: [&[u8]; 3] = [b".nvmrc", b".node-version", b".tool-versions"];

/// One pin file's pin: `.nvmrc` and `.node-version` their one word; `.tool-versions` the word after `nodejs` on its
/// one `nodejs` line (none: no pin from it).
fn pin_in(name: &[u8], b: &[u8]) -> Option<Option<(Release, Release)>> {
    let Ok(t) = std::str::from_utf8(b) else {
        return Some(None);
    };
    if name == b".tool-versions" {
        let lines: Vec<Vec<&str>> =
            t.lines().map(|l| l.split_whitespace().collect::<Vec<_>>()).filter(|w| w.first() == Some(&"nodejs")).collect();
        return match lines.as_slice() {
            [] => None,
            [w] if w.len() == 2 => Some(pin_range(w[1])),
            _ => Some(None),
        };
    }
    let words: Vec<&str> = t.split_whitespace().collect();
    match words.as_slice() {
        [w] => Some(pin_range(w)),
        _ => Some(None),
    }
}

/// G6: the pin from the root's pin files, each read only where the listing read it as data; two that differ, or one
/// that names no one range, is unknown.
pub fn pin_of(answers: &[(Vec<u8>, Answer)]) -> Pin {
    let mut pins: Vec<Option<(Release, Release)>> = Vec::new();
    for (p, a) in answers {
        if !PIN_FILES.contains(&p.as_slice()) {
            continue;
        }
        match a {
            Answer::Data(b) => {
                if let Some(x) = pin_in(p, b) {
                    pins.push(x);
                }
            }
            _ => pins.push(None),
        }
    }
    let Some(first) = pins.first().cloned() else {
        return Pin::None;
    };
    match first {
        Some(r) if pins.iter().all(|x| *x == Some(r)) => Pin::Range(r.0, r.1),
        _ => Pin::Unknown,
    }
}

/// A table's value for a pin: a range of releases holds a value only where every release in it is held by ranges
/// of that one value; no pin, or an unknown pin, is unknown.
pub fn value_at(t: &Releases, pin: &Pin) -> Tri {
    let Pin::Range(lo, hi) = pin else {
        return Tri::Unknown;
    };
    let mut at = *lo;
    let mut value: Option<Tri> = None;
    while at < *hi {
        let Some((_, below, v)) = t.ranges.iter().find(|(f, b, _)| *f <= at && b.is_none_or(|b| at < b)) else {
            return Tri::Unknown;
        };
        if value.is_some_and(|x| x != *v) {
            return Tri::Unknown;
        }
        value = Some(*v);
        match below {
            Some(b) => at = *b,
            None => break,
        }
    }
    value.unwrap_or(Tri::Unknown)
}

// ---- the start forms ----

/// START-FORMS: the forms' names and the start files, each by its path at the tree's root. The start finder
/// (start.rs) reads the forms by name and class; this reader holds the file's form.
#[derive(Clone, Debug)]
pub struct StartForms {
    #[allow(dead_code)]
    forms: Vec<(String, String)>,
}

/// The start files START-FORMS names, in its order; the file's list is closed to these.
const STARTS: [&str; 5] = ["Dockerfile", "Dockerfile.prod", "Dockerfile.production", "package.json", "Procfile"];

impl StartForms {
    pub fn from_bytes(b: &[u8]) -> Result<StartForms, String> {
        let bad = |what: &str| format!("the data file {START_FILE} is not of its form ({what})");
        let v = json::parse_unique(b).map_err(|e| bad(e.reason()))?;
        let Value::Obj(m) = &v else {
            return Err(bad("not an object"));
        };
        if json::get(m, "table").and_then(Value::as_str) != Some("START-FORMS") {
            return Err(bad("table"));
        }
        let (Some(Value::Arr(fs)), Some(Value::Arr(ss))) = (json::get(m, "forms"), json::get(m, "starts")) else {
            return Err(bad("forms and starts"));
        };
        let mut forms = Vec::new();
        for f in fs {
            let Value::Obj(x) = f else {
                return Err(bad("a form not an object"));
            };
            let name = json::get(x, "name").and_then(Value::as_str).filter(|n| !n.is_empty()).ok_or_else(|| bad("name"))?;
            let class = json::get(x, "class").and_then(Value::as_str);
            if !matches!(class, Some("flag" | "preload" | "environment"))
                || json::get(x, "why").and_then(Value::as_str).is_none()
                || !matches!(json::get(x, "source"), Some(Value::Obj(_)))
                || forms.iter().any(|(n, _)| n == name)
            {
                return Err(bad(name));
            }
            let arity = json::get(x, "arity").and_then(Value::as_str);
            let ok = if class == Some("environment") {
                arity == Some("environment")
            } else {
                matches!(arity, Some("none" | "joined" | "next"))
            };
            if !ok {
                return Err(bad(name));
            }
            forms.push((name.to_string(), class.unwrap_or_default().to_string()));
        }
        // THE ALLOW LIST: node's options footed as changing neither which file runs nor how node finds or reads a
        // file, each with its arity, its why and its source; no name twice and none a form's
        let Some(Value::Arr(ps)) = json::get(m, "passes") else {
            return Err(bad("passes"));
        };
        for p in ps {
            let Value::Obj(x) = p else {
                return Err(bad("a passing option not an object"));
            };
            let name = json::get(x, "name").and_then(Value::as_str).filter(|n| n.starts_with('-')).ok_or_else(|| bad("passes"))?;
            if !matches!(json::get(x, "arity").and_then(Value::as_str), Some("none" | "joined" | "next"))
                || json::get(x, "why").and_then(Value::as_str).is_none()
                || !matches!(json::get(x, "source"), Some(Value::Obj(_)))
                || forms.iter().any(|(n, _)| n == name)
            {
                return Err(bad(name));
            }
            forms.push((name.to_string(), "passes".to_string()));
        }
        let mut starts = Vec::new();
        for s in ss {
            let Value::Obj(x) = s else {
                return Err(bad("a start not an object"));
            };
            starts.push(json::get(x, "path").and_then(Value::as_str).ok_or_else(|| bad("path"))?.to_string());
        }
        if starts != STARTS {
            return Err(bad("its starts are not the starts this reader reads"));
        }
        Ok(StartForms { forms })
    }
}

// ---- the hook in code (HOOK-FORMS) ----

/// HOOK-FORMS's forms, by name, in its order; the file's list is closed to these.
const HOOKS: [&str; 7] = [
    "requireExtensions",
    "moduleExtensions",
    "moduleLoad",
    "moduleResolveFilename",
    "prototypeRequire",
    "register",
    "registerHooks",
];
/// The module module's members a mention of which is a hook form (the prototype's require apart).
const MODULE_MEMBERS: [&str; 5] = ["_extensions", "_load", "_resolveFilename", "register", "registerHooks"];

/// The kinds the hook finder reads, each by name through the pinned kinds table.
#[derive(Clone, Debug)]
pub struct HookForms {
    call: usize,
    prop: usize,
    elem: usize,
    ident: usize,
    string: usize,
    var_decl: usize,
    import_decl: usize,
    import_clause: usize,
    namespace_import: usize,
    import_spec: usize,
    object_pattern: usize,
    binding_element: usize,
    export_decl: usize,
    import_keyword: usize,
    binary: usize,
    equals: usize,
}

impl HookForms {
    pub fn from_bytes(b: &[u8], kind: &dyn Fn(&str) -> Option<usize>) -> Result<HookForms, String> {
        let bad = |what: &str| format!("the data file {HOOK_FILE} is not of its form ({what})");
        let v = json::parse_unique(b).map_err(|e| bad(e.reason()))?;
        let Value::Obj(m) = &v else {
            return Err(bad("not an object"));
        };
        if json::get(m, "table").and_then(Value::as_str) != Some("HOOK-FORMS") {
            return Err(bad("table"));
        }
        let Some(Value::Arr(fs)) = json::get(m, "forms") else {
            return Err(bad("forms"));
        };
        let mut names = Vec::new();
        for f in fs {
            if f.get("why").and_then(Value::as_str).is_none() || f.get("kind").and_then(Value::as_str).is_none() {
                return Err(bad("why"));
            }
            names.push(f.get("name").and_then(Value::as_str).unwrap_or("").to_string());
        }
        if names != HOOKS {
            return Err(bad("its forms are not the finder's list"));
        }
        let k = |n: &str| kind(n).ok_or_else(|| format!("the data file {HOOK_FILE} names the kind {n}, which the pinned kinds table does not hold"));
        Ok(HookForms {
            call: k("CallExpression")?,
            prop: k("PropertyAccessExpression")?,
            elem: k("ElementAccessExpression")?,
            ident: k("Identifier")?,
            string: k("StringLiteral")?,
            var_decl: k("VariableDeclaration")?,
            import_decl: k("ImportDeclaration")?,
            import_clause: k("ImportClause")?,
            namespace_import: k("NamespaceImport")?,
            import_spec: k("ImportSpecifier")?,
            object_pattern: k("ObjectBindingPattern")?,
            binding_element: k("BindingElement")?,
            export_decl: k("ExportDeclaration")?,
            import_keyword: k("ImportKeyword")?,
            binary: k("BinaryExpression")?,
            equals: k("EqualsToken")?,
        })
    }
}

/// THE HOOK IN CODE: the least offset of a MENTION of a HOOK-FORMS object in a record, with the form's name: read or
/// written, called or not, `require.extensions`; the module module's `_extensions`, `_load`, `_resolveFilename`,
/// `register`, `registerHooks` (as its members, by a property or a string-literal element access, or as names
/// imported from 'module' or 'node:module' or destructured from its require); its prototype's `require`. The module
/// module is `require('module')` or `require('node:module')`, a name bound to it (a declaration, a default or
/// namespace import), or `module.constructor`. Every name compared is the escape-undone text.
pub fn hook_in(t: &Tree, h: &HookForms) -> Option<(usize, &'static str)> {
    let kids = t.kids();
    let one = |i: usize, m: &str| t.children(&kids, i, m).next();
    let name = |i: usize| if t.nodes[i].kind == h.ident { t.escaped(i) } else { None };
    let spec = |i: usize| {
        t.nodes[i].kind == h.string && matches!(t.extra(i, "text").and_then(Value::as_str), Some("module" | "node:module"))
    };
    let require_module = |i: usize| {
        t.nodes[i].kind == h.call
            && one(i, "expression").and_then(name) == Some("require")
            && one(i, "arguments").is_some_and(spec)
    };
    let form_of = |m: &str| -> &'static str {
        match m {
            "_extensions" => "moduleExtensions",
            "_load" => "moduleLoad",
            "_resolveFilename" => "moduleResolveFilename",
            "register" => "register",
            _ => "registerHooks",
        }
    };
    let mut least: Option<(usize, &'static str)> = None;
    let mut meet = |at: usize, f: &'static str| {
        if least.is_none_or(|(o, _)| at < o) {
            least = Some((at, f));
        }
    };
    // a member access: its object and its member's name (a property, or an element by a string literal)
    let member = |i: usize| -> Option<(usize, &str)> {
        let x = one(i, "expression")?;
        if t.nodes[i].kind == h.prop {
            return one(i, "name").and_then(name).map(|m| (x, m));
        }
        if t.nodes[i].kind == h.elem {
            let a = one(i, "argumentExpression").filter(|&a| t.nodes[a].kind == h.string)?;
            return t.extra(a, "text").and_then(Value::as_str).map(|m| (x, m));
        }
        None
    };
    // A MODULE EXPRESSION: a require of 'module' or 'node:module', `module.constructor`, or a name already bound to one
    let is_mod = |i: usize, mods: &[String]| {
        name(i).is_some_and(|x| mods.iter().any(|m| m == x))
            || require_module(i)
            || member(i).is_some_and(|(x, m)| m == "constructor" && name(x) == Some("module"))
    };
    // THE NAMES BOUND to the module object: by a default or namespace import, and by any declaration or assignment
    // whose right side is a module expression, read again until no name is added (a name bound later in the text
    // than its use is bound too: the order of the text is not followed, which can only withhold more)
    let mut mods: Vec<String> = Vec::new();
    loop {
        let before = mods.len();
        for (i, n) in t.nodes.iter().enumerate() {
            let bound = if n.kind == h.var_decl && one(i, "initializer").is_some_and(|x| is_mod(x, &mods)) {
                one(i, "name").and_then(name)
            } else if n.kind == h.binary
                && one(i, "operatorToken").is_some_and(|o| t.nodes[o].kind == h.equals)
                && one(i, "right").is_some_and(|x| is_mod(x, &mods))
            {
                one(i, "left").and_then(name)
            } else {
                None
            };
            if let Some(x) = bound {
                if !mods.iter().any(|m| m == x) {
                    mods.push(x.to_string());
                }
            }
            if n.kind == h.import_decl && one(i, "moduleSpecifier").is_some_and(spec) {
                let Some(c) = one(i, "importClause") else { continue };
                if t.nodes[c].kind != h.import_clause {
                    continue;
                }
                let mut names: Vec<&str> = Vec::new();
                if let Some(x) = one(c, "name").and_then(name) {
                    names.push(x);
                }
                if let Some(nb) = one(c, "namedBindings") {
                    if t.nodes[nb].kind == h.namespace_import {
                        if let Some(x) = one(nb, "name").and_then(name) {
                            names.push(x);
                        }
                    }
                }
                for x in names {
                    if !mods.iter().any(|m| m == x) {
                        mods.push(x.to_string());
                    }
                }
            }
        }
        if mods.len() == before {
            break;
        }
    }
    // THE DESTRUCTURINGS: a watched member destructured from any module expression, or imported by name
    for (i, n) in t.nodes.iter().enumerate() {
        if n.kind == h.var_decl && one(i, "initializer").is_some_and(|x| is_mod(x, &mods)) {
            let Some(nm) = one(i, "name") else { continue };
            if t.nodes[nm].kind == h.object_pattern {
                for e in t.children(&kids, nm, "elements").filter(|&e| t.nodes[e].kind == h.binding_element) {
                    let key = one(e, "propertyName").and_then(name).or_else(|| one(e, "name").and_then(name));
                    if let Some(k) = key.filter(|k| MODULE_MEMBERS.contains(k)) {
                        meet(t.nodes[e].start, form_of(k));
                    }
                }
            }
        }
        if n.kind == h.import_decl && one(i, "moduleSpecifier").is_some_and(spec) {
            let Some(c) = one(i, "importClause") else { continue };
            if t.nodes[c].kind != h.import_clause {
                continue;
            }
            if let Some(nb) = one(c, "namedBindings") {
                if t.nodes[nb].kind != h.namespace_import {
                    for e in t.children(&kids, nb, "elements").filter(|&e| t.nodes[e].kind == h.import_spec) {
                        let key = one(e, "propertyName").and_then(name).or_else(|| one(e, "name").and_then(name));
                        if let Some(k) = key.filter(|k| MODULE_MEMBERS.contains(k)) {
                            meet(t.nodes[e].start, form_of(k));
                        }
                    }
                }
            }
        }
    }
    let module_expr = |i: usize| is_mod(i, &mods);
    for i in 0..t.nodes.len() {
        let Some((x, m)) = member(i) else { continue };
        let form = if m == "extensions" && name(x) == Some("require") {
            Some("requireExtensions")
        } else if MODULE_MEMBERS.contains(&m) && module_expr(x) {
            Some(form_of(m))
        } else if m == "require" && member(x).is_some_and(|(y, p)| p == "prototype" && module_expr(y)) {
            Some("prototypeRequire")
        } else if m == "prototype" && module_expr(x) {
            // the prototype taken whole: what it is handed to is not followed, so the mention itself withholds
            Some("prototypeRequire")
        } else {
            None
        };
        if let Some(f) = form {
            meet(t.nodes[i].start, f);
        }
    }
    least
}

/// Every LOAD with a string-literal argument in a record: a `require` call, an import or export-from statement, an
/// `import()` call; the literal's escape-undone text.
pub fn loads_in(t: &Tree, h: &HookForms) -> Vec<String> {
    let kids = t.kids();
    let one = |i: usize, m: &str| t.children(&kids, i, m).next();
    let lit = |i: usize| (t.nodes[i].kind == h.string).then(|| t.extra(i, "text").and_then(Value::as_str)).flatten();
    let mut out = Vec::new();
    for (i, n) in t.nodes.iter().enumerate() {
        let x = if n.kind == h.call {
            let callee = one(i, "expression");
            let ok = callee.is_some_and(|c| {
                t.nodes[c].kind == h.import_keyword || (t.nodes[c].kind == h.ident && t.escaped(c) == Some("require"))
            });
            if ok { one(i, "arguments").and_then(lit) } else { None }
        } else if n.kind == h.import_decl || n.kind == h.export_decl {
            one(i, "moduleSpecifier").and_then(lit)
        } else {
            None
        };
        if let Some(x) = x {
            out.push(x.to_string());
        }
    }
    out
}

// ---- the held files ----

/// The computed road's tables, from the files the manifest holds; `files` the manifest's `files` table (name and
/// sha256, in its order), the one object the reading's member is built from.
#[derive(Clone, Debug)]
pub struct Tables {
    pub files: Vec<(String, String)>,
    detect: Releases,
    types: Releases,
    forms: Forms,
    start: StartData,
    hooks: HookForms,
}

/// TEST-FILES's closed rule: a path with one of these segments, or a last segment holding one of these name parts.
const TEST_SEGMENTS: [&str; 4] = ["test", "tests", "__tests__", "spec"];
const TEST_NAMES: [&str; 2] = [".test.", ".spec."];

/// The test-file rule, held to TEST-FILES's lists.
#[derive(Clone, Debug)]
pub struct TestFiles;

impl TestFiles {
    pub fn from_bytes(b: &[u8]) -> Result<TestFiles, String> {
        let bad = |what: &str| format!("the data file {TEST_FILE} is not of its form ({what})");
        let v = json::parse_unique(b).map_err(|e| bad(e.reason()))?;
        let Value::Obj(m) = &v else {
            return Err(bad("not an object"));
        };
        if json::get(m, "table").and_then(Value::as_str) != Some("TEST-FILES") || json::get(m, "why").and_then(Value::as_str).is_none() {
            return Err(bad("table"));
        }
        let names = |k: &str| -> Option<Vec<String>> {
            let Some(Value::Arr(xs)) = json::get(m, k) else { return None };
            xs.iter().map(|x| x.get("why").and_then(Value::as_str).and(x.get("name").and_then(Value::as_str)).map(str::to_string)).collect()
        };
        if names("segments").as_deref().map(|v| v.iter().map(String::as_str).collect::<Vec<_>>()) != Some(TEST_SEGMENTS.to_vec())
            || names("names").as_deref().map(|v| v.iter().map(String::as_str).collect::<Vec<_>>()) != Some(TEST_NAMES.to_vec())
        {
            return Err(bad("its rule is not the finder's rule"));
        }
        Ok(TestFiles)
    }
}

/// A TEST FILE by the closed rule.
pub fn is_test_file(p: &[u8]) -> bool {
    let segs: Vec<&[u8]> = p.split(|&c| c == b'/').collect();
    let last = segs.last().copied().unwrap_or(b"");
    segs.iter().any(|s| TEST_SEGMENTS.iter().any(|t| t.as_bytes() == *s))
        || TEST_NAMES.iter().any(|n| last.windows(n.len()).any(|w| w == n.as_bytes()))
}

/// Whether a load's text names the test file `p`: a segment naming a test folder of the rule, or a last segment that
/// is the file's own name with or without its suffix.
pub fn load_names(text: &str, p: &[u8]) -> bool {
    let last = p.rsplit(|&c| c == b'/').next().unwrap_or(b"");
    let stem = match suffix(last) {
        Some(x) => &last[..last.len() - x.len()],
        None => last,
    };
    text.split('/').any(|s| TEST_SEGMENTS.contains(&s))
        || text.rsplit('/').next().is_some_and(|l| l.as_bytes() == last || l.as_bytes() == stem)
}

/// `load_names` over a list of loads' texts as ONE TABLE, built once: whether any text holds a segment naming a test
/// folder of the rule, and every text's last segment. A test file is named by some load of the list exactly where
/// `load_names` holds for one of them: the table answers that by a look-up, not by a pass over every load.
struct LoadNames {
    test_segment: bool,
    lasts: std::collections::BTreeSet<Vec<u8>>,
}

impl LoadNames {
    fn of(loads: &[String]) -> LoadNames {
        LoadNames {
            test_segment: loads.iter().any(|text| text.split('/').any(|s| TEST_SEGMENTS.contains(&s))),
            lasts: loads.iter().map(|text| text.rsplit('/').next().unwrap_or("").as_bytes().to_vec()).collect(),
        }
    }

    /// Whether some load of the list names the test file `p`, as `load_names` reads one.
    fn names(&self, p: &[u8]) -> bool {
        let last = p.rsplit(|&c| c == b'/').next().unwrap_or(b"");
        let stem = match suffix(last) {
            Some(x) => &last[..last.len() - x.len()],
            None => last,
        };
        self.test_segment || self.lasts.contains(last) || self.lasts.contains(stem)
    }
}

fn sums_of(v: Option<&Value>) -> Option<Vec<(String, String)>> {
    let Some(Value::Obj(m)) = v else {
        return None;
    };
    let mut out = Vec::new();
    for (n, x) in m {
        let s = x.as_str()?;
        if s.len() != 64 || !s.bytes().all(|c| matches!(c, b'0'..=b'9' | b'a'..=b'f')) {
            return None;
        }
        out.push((n.clone(), s.to_string()));
    }
    Some(out)
}

/// Each data file the manifest names, held to its sha256: its bytes, or the setup refusal of its own line. The name is
/// one of the closed list's (`DATA_FILES`), never a name the manifest's text gives.
fn held_file(dir: &Path, name: &'static str, sum: &str) -> Result<Vec<u8>, String> {
    let b = std::fs::read(dir.join(name))
        .map_err(|_| format!("the data file {name} the manifest {MANIFEST_FILE} names is not in the folder"))?;
    if sha256::hex(&b) != sum {
        return Err(format!("the data file {name} is not of the sha256 the manifest {MANIFEST_FILE} names"));
    }
    Ok(b)
}

/// The computed road's setup: the manifest, then each file its one `files` table names held to its sum (the four
/// data files, START-FORMS.json among them), then each file's form, its kinds and flags by name through the pinned
/// copy.
pub fn read_tables(dir: &Path, pinned: &Pinned) -> Result<Tables, String> {
    let mb = std::fs::read(dir.join(MANIFEST_FILE))
        .map_err(|_| format!("the manifest {MANIFEST_FILE} is not in the folder"))?;
    let bad = |what: &str| format!("the manifest {MANIFEST_FILE} is not of its form ({what})");
    let v = json::parse_unique(&mb).map_err(|e| bad(e.reason()))?;
    let Value::Obj(m) = &v else {
        return Err(bad("not an object"));
    };
    if m.iter().any(|(k, _)| !matches!(k.as_str(), "manifest" | "files")) {
        return Err(bad("a member it does not name"));
    }
    let files = sums_of(json::get(m, "files")).ok_or_else(|| bad("files"))?;
    // the names held to the closed list before any file is opened: each file opened is one of the list's names
    let names: Vec<&str> = files.iter().map(|(n, _)| n.as_str()).collect();
    if names != DATA_FILES {
        return Err(bad("its files are not the twelve data files"));
    }
    let mut got: Vec<(String, Vec<u8>)> = Vec::new();
    for (n, (_, s)) in DATA_FILES.iter().zip(&files) {
        got.push((n.to_string(), held_file(dir, n, s)?));
    }
    let bytes = |n: &str| got.iter().find(|(x, _)| x == n).map(|(_, b)| b.as_slice()).unwrap_or(&[]);
    // the test-file rule is the finder's own, held to TEST-FILES's lists
    TestFiles::from_bytes(bytes(TEST_FILE))?;
    Ok(Tables {
        files: files.clone(),
        detect: Releases::from_bytes(bytes(DETECT_FILE), "DETECT-RELEASES")?,
        types: Releases::from_bytes(bytes(TYPES_FILE), "TYPES-RELEASES")?,
        forms: Forms::from_bytes(bytes(FORMS_FILE), &|n| pinned.kind_number(n), &|n| pinned.flag_value(n))?,
        start: {
            StartForms::from_bytes(bytes(START_FILE))?;
            StartData::from_bytes(
                bytes(STARTS_FILE),
                bytes(NODE_FILE),
                bytes(SHELL_FILE),
                bytes(BASE_FILE),
                bytes(ENV_FILE),
                bytes(START_FILE),
                bytes(SETTINGS_FILE),
            )?
        },
        hooks: HookForms::from_bytes(bytes(HOOK_FILE), &|n| pinned.kind_number(n))?,
    })
}

// ---- the decided goal, for the reading and for the makers ----

/// THE DECIDED GOAL OF EACH SOURCE PATH (G7), in the input's order: the table's outcome over the finders' facts.
/// A path of no source suffix has no goal and is not listed. Where the input stops (TsIngest's `stop`), no path is.
/// THE LISTING IS ASKED FIRST: a path the listing lists by reasons 1 to 6 (a path's form, an unusable entry, not a
/// regular file, over the bound, not UTF-8, a failed package.json reading) has no record a maker can read, so it is
/// given NO decided goal (it is not in the list).
#[cfg(test)]
#[allow(dead_code)]
pub fn decided_goals(i: &Input, trees: &Trees, t: &Tables) -> Vec<(Vec<u8>, GoalOutcome)> {
    let answers = match super::listing::reading(&|_: &Input, _: &[u8]| None, i) {
        super::listing::Reading::Paths(a) => a,
        super::listing::Reading::Stop(_) => return Vec::new(),
    };
    let early = |p: &[u8]| {
        answers.iter().any(|(q, a)| {
            q == p
                && matches!(
                    a,
                    Answer::Listed(
                        Reason::PathForm(_)
                            | Reason::EntryUnusable(_)
                            | Reason::NotARegularFile
                            | Reason::OverSizeBound { .. }
                            | Reason::NotUtf8 { .. }
                            | Reason::DataReadingFailed(_)
                    )
                )
        })
    };
    computed(i, trees, t).0.into_iter().filter(|(p, _)| !early(p)).collect()
}

/// The computed road whole: each source path's outcome, and the `goals` member the reading carries (its files the
/// manifest's one table; the start read; whether any source path's outcome rests on none up to the root; hook_met
/// `notRead`, as this unit reads no code for a hook). Where the input stops, no path, and the member's facts are
/// none shown, false and notRead.
#[cfg(test)]
pub fn computed(i: &Input, trees: &Trees, t: &Tables) -> (Vec<(Vec<u8>, GoalOutcome)>, GoalsMember) {
    let mut member =
        GoalsMember::new(t.files.clone());
    let answers = match super::listing::reading(&|_: &Input, _: &[u8]| None, i) {
        super::listing::Reading::Paths(a) => a,
        super::listing::Reading::Stop(_) => return (Vec::new(), member),
    };
    let pin = pin_of(&answers);
    let (seen, below, beside, locks) = t.start.starts_all(i, &answers);
    member.starts_below_root = below;
    member.run_scripts_beside = beside;
    member.locks_unread = locks;
    // THE ENTRY WORDS of every shown node start: node loads the entry, so a test file it names is not passed over
    let entries: Vec<String> = match &seen {
        StartSeen::Shown { starts, .. } => starts.iter().filter(|e| e.node).filter_map(|e| e.entry.clone()).collect(),
        StartSeen::None => Vec::new(),
    };
    let mut start = match &seen {
        StartSeen::Shown { shows, by: Some((file, _, _)), .. } if shows == "hook" => Start::Hook(file.clone(), None),
        StartSeen::Shown { shows, by: Some((file, _, _)), .. } if shows == "flag" => Start::Flag(file.clone()),
        _ => Start::None,
    };
    member.start = seen;
    // THE HOOK IN CODE: every read source file's first record, in the input's order; the first file holding a
    // mention withholds every goal (a hook a start shows is named first), but a TEST FILE's mention is passed over
    // (and counted) where no read source file that is not a test file names it in a load
    member.hook_met = HookMet::NotMet;
    let mut mentions: Vec<(Vec<u8>, usize)> = Vec::new();
    let mut loads: Vec<String> = Vec::new();
    for (p, e) in &i.entries {
        if !is_source(p) || !matches!(e, Entry::File { .. }) {
            continue;
        }
        let Some((_, n)) = trees.first.iter().find(|(q, _)| q == p) else {
            continue;
        };
        let tree = Tree { nodes: n, names: &trees.names };
        if let Some((at, _)) = hook_in(&tree, &t.hooks) {
            mentions.push((p.clone(), at));
        }
        if !is_test_file(p) {
            loads.extend(loads_in(&tree, &t.hooks));
        }
    }
    for (p, at) in mentions {
        if is_test_file(&p) && !loads.iter().any(|x| load_names(x, &p)) && !entries.iter().any(|x| load_names(x, &p)) {
            member.hooks_passed_over += 1;
            continue;
        }
        if member.hook_met != HookMet::Met {
            member.hook_met = HookMet::Met;
            if !matches!(start, Start::Hook(..)) {
                start = Start::Hook(p.clone(), Some(at));
            }
        }
    }
    let facts = Facts { detects: value_at(&t.detect, &pin), strips: value_at(&t.types, &pin), start };
    let mut out = Vec::new();
    for (p, e) in &i.entries {
        if !is_source(p) {
            continue;
        }
        let nodes = match e {
            Entry::File { .. } => trees.first.iter().find(|(q, _)| q == p).map(|(_, n)| n.as_slice()),
            Entry::Unreadable => None,
        };
        let (form, annex) = match nodes {
            Some(n) => {
                let tree = Tree { nodes: n, names: &trees.names };
                (module_form(&tree, &t.forms), annex_b(&tree, &t.forms))
            }
            None => (ModuleForm::None, None),
        };
        let pkg = nearest_package(i, &answers, p);
        let o = goal_of(p, &pkg, &form, annex, &facts);
        member.root_none |= matches!(&o, GoalOutcome::Case(GoalCase::TwoTrees(CaseArg::Arm("noneToRoot", _))));
        out.push((p.clone(), o));
    }
    (out, member)
}

/// What the finders take from a source file's FIRST record as it passes (the load by lines hands it over before the
/// next line replaces the record): its module form (kind and offset), its Annex B offset, its least hook mention and,
/// for a file that is not a test file, its string-literal loads. What outlives the line is these facts, never the
/// node table.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct FileFacts {
    pub form: ModuleForm,
    pub annex: Option<usize>,
    pub hook: Option<usize>,
    pub loads: Vec<String>,
}

/// The finders over one first record's rows, for a source path (none for a path of no source suffix): the same
/// finders, over the same rows, the computed road read from the whole table.
pub fn file_facts(path: &[u8], nodes: &[Node], names: &Names, t: &Tables) -> Option<FileFacts> {
    if !is_source(path) {
        return None;
    }
    let tree = Tree { nodes, names };
    Some(FileFacts {
        form: module_form(&tree, &t.forms),
        annex: annex_b(&tree, &t.forms),
        hook: hook_in(&tree, &t.hooks).map(|(at, _)| at),
        loads: if is_test_file(path) { Vec::new() } else { loads_in(&tree, &t.hooks) },
    })
}

/// `nearest_package` by the input's ORDER: the answers and the entries are in path-byte order with no path twice, so
/// the candidate package.json is found by a binary search and a folder of it by the first path at or after its
/// prefix; the same finding, no search over every entry.
pub fn nearest_package_sorted(i: &Input, answers: &[(Vec<u8>, Answer)], path: &[u8]) -> PkgFind {
    if path.split(|&c| c == b'/').any(|s| s == b"node_modules") {
        return PkgFind::NodeModules;
    }
    let mut dir: &[u8] = &path[..path.iter().rposition(|&c| c == b'/').unwrap_or(0)];
    loop {
        let mut cand = dir.to_vec();
        if !cand.is_empty() {
            cand.push(b'/');
        }
        cand.extend_from_slice(PACKAGE_JSON);
        let entry = answers.binary_search_by(|(p, _)| p.as_slice().cmp(&cand)).ok().map(|k| &answers[k]);
        let mut under = cand.clone();
        under.push(b'/');
        let at = i.entries.partition_point(|(p, _)| p.as_slice() < under.as_slice());
        let folder = i.entries.get(at).is_some_and(|(p, _)| p.starts_with(&under));
        if entry.is_some() || folder {
            let read = match entry {
                Some((_, Answer::Data(b))) => match read_package_json(i.bounds.json_depth, b) {
                    PkgOutcome::Present(s) => PkgRead::Present(s),
                    PkgOutcome::Absent => PkgRead::Absent,
                    PkgOutcome::Failed(_) => PkgRead::Failed,
                },
                Some((_, Answer::Listed(Reason::DataReadingFailed(_)))) => PkgRead::Failed,
                _ => PkgRead::NotRead,
            };
            return PkgFind::Nearest { path: cand, read };
        }
        if dir.is_empty() {
            return PkgFind::NoneToRoot;
        }
        dir = &dir[..dir.iter().rposition(|&c| c == b'/').unwrap_or(0)];
    }
}

/// THE COMPUTED ROAD OVER THE FACTS: `computed` arm for arm, each source file's finder facts read from `facts` (the
/// load's, one per entry in the input's order) where `computed` ran the finders over the kept node tables; each file's
/// goal still decided after the last line, from the facts, the nearest package.json, the pins, the start and the
/// loads of every file that is not a test file.
pub fn computed_from_facts(
    i: &Input,
    facts: &[Option<FileFacts>],
    t: &Tables,
) -> (Vec<(Vec<u8>, GoalOutcome)>, GoalsMember) {
    let mut member = GoalsMember::new(t.files.clone());
    let answers = match super::listing::reading(&|_: &Input, _: &[u8]| None, i) {
        super::listing::Reading::Paths(a) => a,
        super::listing::Reading::Stop(_) => return (Vec::new(), member),
    };
    let fact = |k: usize| facts.get(k).and_then(Option::as_ref);
    let pin = pin_of(&answers);
    let (seen, below, beside, locks) = t.start.starts_all(i, &answers);
    member.starts_below_root = below;
    member.run_scripts_beside = beside;
    member.locks_unread = locks;
    let entries: Vec<String> = match &seen {
        StartSeen::Shown { starts, .. } => starts.iter().filter(|e| e.node).filter_map(|e| e.entry.clone()).collect(),
        StartSeen::None => Vec::new(),
    };
    let mut start = match &seen {
        StartSeen::Shown { shows, by: Some((file, _, _)), .. } if shows == "hook" => Start::Hook(file.clone(), None),
        StartSeen::Shown { shows, by: Some((file, _, _)), .. } if shows == "flag" => Start::Flag(file.clone()),
        _ => Start::None,
    };
    member.start = seen;
    member.hook_met = HookMet::NotMet;
    let mut mentions: Vec<(Vec<u8>, usize)> = Vec::new();
    let mut loads: Vec<String> = Vec::new();
    for (k, (p, e)) in i.entries.iter().enumerate() {
        if !is_source(p) || !matches!(e, Entry::File { .. }) {
            continue;
        }
        let Some(f) = fact(k) else {
            continue;
        };
        if let Some(at) = f.hook {
            mentions.push((p.clone(), at));
        }
        if !is_test_file(p) {
            loads.extend(f.loads.iter().cloned());
        }
    }
    let named = LoadNames::of(&loads);
    for (p, at) in mentions {
        if is_test_file(&p) && !named.names(&p) && !entries.iter().any(|x| load_names(x, &p)) {
            member.hooks_passed_over += 1;
            continue;
        }
        if member.hook_met != HookMet::Met {
            member.hook_met = HookMet::Met;
            if !matches!(start, Start::Hook(..)) {
                start = Start::Hook(p.clone(), Some(at));
            }
        }
    }
    let facts_all = Facts { detects: value_at(&t.detect, &pin), strips: value_at(&t.types, &pin), start };
    let mut out = Vec::new();
    for (k, (p, e)) in i.entries.iter().enumerate() {
        if !is_source(p) {
            continue;
        }
        let f = match e {
            Entry::File { .. } => fact(k),
            Entry::Unreadable => None,
        };
        let (form, annex) = match f {
            Some(f) => (f.form.clone(), f.annex),
            None => (ModuleForm::None, None),
        };
        let pkg = nearest_package_sorted(i, &answers, p);
        let o = goal_of(p, &pkg, &form, annex, &facts_all);
        member.root_none |= matches!(&o, GoalOutcome::Case(GoalCase::TwoTrees(CaseArg::Arm("noneToRoot", _))));
        out.push((p.clone(), o));
    }
    (out, member)
}

/// The record a maker reads for a decided goal: the record of that goal by the pinned goals table's order for the
/// suffix (`.js`, `.ts`: the first record script, the second module); a case has no record for the makers.
#[allow(dead_code)]
pub fn maker_record(pinned: &Pinned, path: &[u8], o: &GoalOutcome) -> Option<Place> {
    let GoalOutcome::Decided(g) = o else {
        return None;
    };
    let word = match g {
        Goal::Script => "script",
        Goal::Module => "module",
    };
    match pinned.suffix_goals(suffix(path)?)?.iter().position(|x| x == word)? {
        0 => Some(Place::First),
        1 => Some(Place::Second),
        _ => None,
    }
}

// ---- reading the member back (R3) ----

/// The road a reading was made on.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Road {
    Planted,
    Computed,
}

/// R3's read-back: a reading with no `goals` member is PLANTED, never computed; one with it is COMPUTED only where
/// the member holds exactly its nine members, each closed in its own values: `road` the one word `computed`;
/// `files` the sums held (`held`, the pinned manifest's `files`); `start` {seen: "none"} or {seen: "shown", file (a
/// path as the reading spells paths), form, class: "flag" | "preload" | "environment"}; `root_none` a boolean;
/// `hook_met` "notRead" | "met" | "notMet"; `starts_below_root` and `hooks_passed_over` numbers;
/// `run_scripts_beside` the pre and post scripts' names (`pre` or `post`, then one or more of the shell grammar's
/// word characters); `locks_unread` each {file, why: overSizeBound | notRead};
/// a start entry by `environment` whose program holds `=` is refused (the name alone is handed up). A member lacking one,
/// holding an eighth, or holding a value outside its own, another road word, other sums, or a member where no files
/// are held (the planted road) is refused. THE START's ARMS ARE HELD TO THE MEMBER: a case `startHook` with no offset
/// (the start's shape of the arm) or `startFlag` is admitted only where `start` is shown, its `shows` is hook or flag
/// to match and its `file` is the case's file; a `startHook` with an offset (the code's shape) only where `hook_met`
/// is `met`.
pub fn read_back(reading: &[u8], held: Option<&[(String, String)]>) -> Result<Road, String> {
    let v = json::parse_unique(reading).map_err(|e| format!("the reading is not JSON ({})", e.reason()))?;
    let Value::Obj(m) = &v else {
        return Err("the reading is not an object".into());
    };
    let Some(g) = json::get(m, "goals") else {
        return Ok(Road::Planted);
    };
    let Some(held) = held else {
        return Err("a goals member on a reading of the planted road".into());
    };
    let Value::Obj(gm) = g else {
        return Err("the goals member is not an object".into());
    };
    const NINE: [&str; 9] = [
        "files",
        "hook_met",
        "hooks_passed_over",
        "locks_unread",
        "road",
        "root_none",
        "run_scripts_beside",
        "start",
        "starts_below_root",
    ];
    let mut keys: Vec<&str> = gm.iter().map(|(k, _)| k.as_str()).collect();
    keys.sort();
    if keys != NINE {
        return Err("the goals member does not hold exactly its nine members".into());
    }
    // a pre or post script's name in the form the finder writes it: `pre` or `post`, then one or more of the shell
    // grammar's word characters (the script's name is the customer's own, a name and never a value)
    let beside_ok = |n: &str| {
        n.strip_prefix("pre").or_else(|| n.strip_prefix("post")).is_some_and(|w| !w.is_empty() && w.chars().all(super::start::word_char))
    };
    if !matches!(json::get(gm, "run_scripts_beside"), Some(Value::Arr(xs)) if xs.iter().all(|x| x.as_str().is_some_and(beside_ok))) {
        return Err("the goals member's run_scripts_beside is not of its form".into());
    }
    let lock_ok = |x: &Value| {
        let Value::Obj(l) = x else { return false };
        let mut ks: Vec<&str> = l.iter().map(|(k, _)| k.as_str()).collect();
        ks.sort();
        ks == ["file", "why"]
            && json::get(l, "file").and_then(Value::as_str).and_then(crate::base64::decode).is_some()
            && matches!(json::get(l, "why").and_then(Value::as_str), Some("overSizeBound" | "notRead"))
    };
    if !matches!(json::get(gm, "locks_unread"), Some(Value::Arr(xs)) if xs.iter().all(lock_ok)) {
        return Err("the goals member's locks_unread is not of its form".into());
    }
    for k in ["starts_below_root", "hooks_passed_over"] {
        if !matches!(json::get(gm, k), Some(Value::Int(x)) if !x.starts_with('-')) {
            return Err(format!("the goals member's {k} is not a number"));
        }
    }
    if json::get(gm, "road").and_then(Value::as_str) != Some("computed") {
        return Err("the goals member's road is not the one word computed".into());
    }
    let files = sums_of(json::get(gm, "files")).ok_or("the goals member's files are not of their form")?;
    let mut a = files.clone();
    let mut b = held.to_vec();
    a.sort();
    b.sort();
    if a != b {
        return Err("the goals member's files are not the sums the pinned manifest holds".into());
    }
    if !matches!(json::get(gm, "root_none"), Some(Value::Bool(_))) {
        return Err("the goals member's root_none is not a boolean".into());
    }
    if !matches!(json::get(gm, "hook_met").and_then(Value::as_str), Some("notRead" | "met" | "notMet")) {
        return Err("the goals member's hook_met is not one of its words".into());
    }
    let Some(Value::Obj(st)) = json::get(gm, "start") else {
        return Err("the goals member's start is not an object".into());
    };
    let mut sk: Vec<&str> = st.iter().map(|(k, _)| k.as_str()).collect();
    sk.sort();
    const BY: [&str; 14] = [
        "node",
        "program",
        "shell",
        "environment",
        "base",
        "variable",
        "entry",
        "nodeFile",
        "unread",
        "unresolved",
        "parserDirective",
        "hereDocument",
        "shellInstruction",
        "variablePath",
    ];
    let entry_ok = |e: &Value| {
        let Value::Obj(m) = e else {
            return false;
        };
        let mut ks: Vec<&str> = m.iter().map(|(k, _)| k.as_str()).collect();
        ks.sort();
        let by = json::get(m, "by").and_then(Value::as_str);
        let node = json::get(m, "node");
        let entry_ok = match json::get(m, "entry") {
            None => true,
            Some(Value::Str(x)) => by == Some("node") && !x.is_empty(),
            Some(_) => false,
        };
        let mut ks2 = ks.clone();
        ks2.retain(|k| *k != "entry");
        ks2 == ["by", "file", "node", "place", "program"]
            && entry_ok
            && json::get(m, "file").and_then(Value::as_str).and_then(crate::base64::decode).is_some()
            && matches!(json::get(m, "place").and_then(Value::as_str), Some("scriptStart" | "procfileWeb" | "dockerfile"))
            && json::get(m, "program").and_then(Value::as_str).is_some_and(|p| by != Some("environment") || !p.contains('='))
            && by.is_some_and(|b| BY.contains(&b))
            && matches!(node, Some(Value::Bool(n)) if *n == (by == Some("node")))
    };
    let ok = match json::get(st, "seen").and_then(Value::as_str) {
        Some("none") => sk == ["seen"],
        Some("shown") => {
            let shows = json::get(st, "shows").and_then(Value::as_str);
            let starts_ok = matches!(json::get(st, "starts"), Some(Value::Arr(xs)) if !xs.is_empty() && xs.iter().all(entry_ok));
            let by_ok = match shows {
                Some("none") => sk == ["seen", "shows", "starts"],
                Some("flag" | "hook") => {
                    sk == ["class", "file", "form", "seen", "shows", "starts"]
                        && json::get(st, "file").and_then(Value::as_str).and_then(crate::base64::decode).is_some()
                        && json::get(st, "form").and_then(Value::as_str).is_some_and(|x| !x.is_empty())
                        && matches!(json::get(st, "class").and_then(Value::as_str), Some("flag" | "preload" | "environment" | "unread" | "dependency_node"))
                }
                _ => false,
            };
            starts_ok && by_ok
        }
        _ => false,
    };
    if !ok {
        return Err("the goals member's start is not of its form".into());
    }
    // the start's arms held to the member
    let shown = |w: &str| json::get(st, "seen").and_then(Value::as_str) == Some("shown") && json::get(st, "shows").and_then(Value::as_str) == Some(w);
    let met = json::get(gm, "hook_met").and_then(Value::as_str) == Some("met");
    if let Some(Value::Arr(ps)) = json::get(m, "paths") {
        for x in ps {
            let Some(Value::Obj(r)) = x.get("answer").and_then(|a| a.get("reason")) else { continue };
            let Some(Value::Obj(c)) = json::get(r, "c") else { continue };
            let file = json::get(c, "file").and_then(Value::as_str);
            let held = |w: &str| shown(w) && file.is_some() && file == json::get(st, "file").and_then(Value::as_str);
            let ok = match json::get(c, "arm").and_then(Value::as_str) {
                Some("startHook") if json::get(c, "offset").is_some() => met,
                Some("startHook") => held("hook"),
                Some("startFlag") => held("flag"),
                _ => true,
            };
            if !ok {
                return Err("a case of the start's arms is not the one the goals member shows".into());
            }
        }
    }
    Ok(Road::Computed)
}
