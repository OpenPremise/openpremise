//! K3, ordered composition: the old core's FastAPI registration and composition facts (declared app objects and
//! factories, the include/mount graph and its prefix chains, dependency lists and their order, bound and parameter
//! registration, and each registration's path, method and guard listing up to the in-body guards), fixed by P0-7's
//! projection oracle/projections/k3.py (schema rebuild.k3-projection/v1) against the old producer k3_capture.py, which
//! runs extract.py's _app_objects, the composition graph and a restatement of _routes' K3 part at the comparator's
//! old sha. Line citations `x:N` are assure/checkers/identity/adapters/python_fastapi/extract.py at 343cd51a; `cap:N`
//! are k3_capture.py (sha256 367fac7b...).
//!
//! `assure-kernel k3 --snapshot S --declaration D --out A` takes K1's inputs but refuses its two optional paths (kernel/src/main.rs:61-63). It reads them through
//! `k2::load` (K2's declaration check, K1's ingest and parse, the tree arenas and the View; never K2's domains) and
//! writes the K3 artifact. The contract:
//!
//! - Exit 0 after writing A, exit 2 with one stderr line and no output file written on a usage or setup error, any other exit
//!   a crash. It reads only S and D and prints no input byte. Two runs write byte-identical files.
//! - K2's refusals are K3's, line for line: K1's setup errors and K2's declaration refusal stop K3 with the line K1 or
//!   K2 gives. K2's reserved-name refusal is not K3's, since K3 never draws K2's domains.
//! - Where the old side itself raises on an input (an attribute read on a declaration value of the wrong type, a
//!   missing guard id, an unhashable value in a set or dict test, an unorderable sort), the port raises at the same
//!   point, in Python's order of evaluation, and exits 2 naming the kind and no value. The old side has no artifact
//!   there either: each such input is a diff the receipt counts and expects to be 0. IndexError is k4's to raise, not K3's.
//! - K3 does not model CPython's frame limit: on an input nested past it the previous implementation raises
//!   RecursionError and has no artifact, and K3 writes one. Each such input is a diff the receipt counts. The sites,
//!   each recursing (for the three `py` entries, looping) once per level where the previous implementation's function
//!   recurses: `deps::depends_chain` (deps.rs:354-385; a dependency guard reached through the previous one's
//!   default), the `visit` of `routes::settings_flag_scope` (routes.rs:84-105; a settings-flag `if` nested in
//!   another's body or `else`, an `elif` arm included), the `go` of `routes::chains` (routes.rs:309-332; an include
//!   link), `objects::ends_in_return` (objects.rs:492-500; an `if` ending a branch of another), `pyast::unparse`
//!   (pyast.rs:228-232, its `Unparser::node` at :453-772 with `need`, `comma_list`, `items_view`, `arguments`,
//!   `ftstring`, `ftstring_inner` and `interpolation` to :965; a node level), `pyast::dump` (pyast.rs:85-89) and
//!   `pyast::dump_eq` (pyast.rs:92-98, which enters `dump_node` itself, not through `dump`), with their `dump_node`
//!   (a node level) and `leaf` (a level of nested plain list) at :101-181, and `py::name` (py.rs:220-225; an
//!   attribute of a dotted name),
//!   `py::call_name` (py.rs:228-230; an attribute of the called name, where `_call_name` x:74-75 recurses through
//!   `_name`) and `py::dotted_name` (py.rs:248-250; an attribute of a dotted name, where `_dotted_name` x:8368-8374
//!   recurses), the three reaching K2's helpers, which are loops, without going through one another. The list is
//!   every `fn` under kernel/src/k3 that calls itself directly or through another `fn` there, and every K3 function
//!   that loops where the function it cites recurses, less two whose depth is bounded: `py::py_eq` (py.rs:14-37) by
//!   the declaration's nesting limit (256 containers, kernel/src/json.rs:91), since it compares declared guard ids
//!   only, and `compose::resolve_declared` (compose.rs:139-166) by its own depth guard (a call at depth 9 returns
//!   without a further call).
//!   K3 writes that artifact only where the input has a snapshot: tools/py_ast_snapshot.py refuses a tree deeper than
//!   its node form carries (exit 2, no snapshot written), so such an input never reaches K3. The tool's own figure is
//!   a left-nested chain of about 1,200 terms (tools/py_ast_snapshot.py:19-20); measured under CPython 3.14.8's
//!   default limit, it refuses a module-level `elif` chain at 496 arms, a dotted name at 992 attributes and a
//!   left-nested sum at 993 terms. For the `elif` chain the tool's refusal comes first. For a dotted name or a sum it
//!   does not: `ast.unparse` spends more than one frame per level, so a sum well under the tool's limit can have a
//!   snapshot and still raise on the old side, and for those shapes K3 writes an artifact where the old side raises.
//! - A text the port cannot form exactly (a repr needing Unicode printability, an `ast.unparse` of a class outside the
//!   ported set) exits 2 as outside K3's subset, counted the same way.
//! - The view is the capture's: the declared guards with their defaults (x:222), the declared test paths
//!   (pipeline.py:183-193), and no de-duplication of the registration loop's refusals (the previous implementation's
//!   own function de-duplicates the wrapper and the dependencies refusals; the capture does not).
//! - `python` is the snapshot's own, from `k2::load`. K1's read of the snapshot refuses a snapshot whose `python` is
//!   not exactly "3.14.8" (`python_pinned`, kernel/src/k1/mod.rs:57-59, used in `read_snapshot`) before K3 runs, and
//!   the projection pins the same release.
//!
//! Node identity is K2's: a tree's content digest plus the node's index in it, so identical bytes at two paths share
//! one tree. A ref names a node at a path: the first sorted path holding the tree for the capture's `ref()`
//! (cap:48-54), the current path for the helper tables but `direct_return_ctor`'s returned node, which is written
//! with the first path, and the last for `_node_module` (x:599-605).
//!
//! Every map a projected leaf iterates is a `PyDict`, and every inner object keeps the capture's insertion order.

pub mod artifact;
pub(crate) mod common;
pub mod compose;
pub mod deps;
pub mod domains;
pub mod objects;
pub mod py;
pub mod pyast;
pub mod routes;
pub mod view;

use crate::json::Value;
use crate::k1::Fail;
use crate::k2::{self, NodeId, PyDict, TreeId};

/// The artifact's top-level keys, in the capture's insertion order (cap:327-335), the order the kernel writes them.
pub const ARTIFACT_KEYS: [&str; 34] = [
    "python",
    "basis",
    "objects",
    "factory_keys",
    "object_refusals",
    "edges",
    "includes",
    "chains",
    "registrations",
    "route_refusals",
    "is_factory",
    "local_apps",
    "call_bindings",
    "call_bindings_every",
    "r3124",
    "param_defaults",
    "decorator_keys",
    "registration_decorator",
    "call_through",
    "composer_loop",
    "is_registration",
    "depends_guard",
    "dependency_guards",
    "direct_return_ctor",
    "r3124_factory",
    "named_dependency_list",
    "copying_call",
    "plain_dependency",
    "is_bound_registration",
    "is_parameter_registration",
    "depends_chain",
    "unknown_registration_forms",
    "constructor_middlewares",
    "middleware_bindings",
];

/// The per-path helper tables, in the capture's order (cap:246-250).
pub const TABLE_KEYS: [&str; 20] = [
    "is_factory",
    "local_apps",
    "call_bindings",
    "call_bindings_every",
    "r3124",
    "param_defaults",
    "decorator_keys",
    "registration_decorator",
    "call_through",
    "composer_loop",
    "is_registration",
    "depends_guard",
    "dependency_guards",
    "direct_return_ctor",
    "r3124_factory",
    "named_dependency_list",
    "copying_call",
    "plain_dependency",
    "is_bound_registration",
    "is_parameter_registration",
];

/// `basis`'s keys (cap:327).
pub const BASIS_KEYS: [&str; 2] = ["trees", "gaps"];

/// An `objects` entry's keys (cap:62).
pub const OBJECT_KEYS: [&str; 8] = ["module", "name", "kind", "path", "line", "prefix", "prefix_notes", "group_guards"];

/// A registration's keys (cap:236-243; k3.py's REGISTRATION_KEYS, which the projection enforces in order).
pub const REGISTRATION_KEYS: [&str; 19] = [
    "handler",
    "decorator",
    "slot",
    "obj",
    "attr",
    "chain_key",
    "chain",
    "raw_path",
    "full_path",
    "method",
    "registration",
    "prefix_source",
    "registration_condition",
    "request_params",
    "listing_k3",
    "route_index",
    "guards_effective_k3",
    "id",
    "sort_key",
];

/// A refusal record's keys (pipeline.py:49-58 `refusal`, re-emitted by cap:36-37). K3 always sets `path`, never
/// `pointer`.
pub const REFUSAL_KEYS: [&str; 6] = ["class", "rule", "expected", "actual", "stage", "path"];

/// A prefix note's keys (x:359-360, cap:81).
pub const PREFIX_NOTE_KEYS: [&str; 4] = ["kind", "name", "read_as", "at"];

/// A settings-flag condition's keys (x:137).
pub const CONDITION_KEYS: [&str; 3] = ["kind", "test", "at"];

/// An include edge's notes' keys (cap:79). A chain's root link carries `{}` instead.
pub const NOTES_KEYS: [&str; 2] = ["prefix", "cond"];

/// Object identity: a node of a tree, whatever path names it.
#[derive(Clone, Debug, PartialEq, Eq, Hash)]
pub struct NodeKey {
    pub tree: TreeId,
    pub node: NodeId,
}

/// A declared app object's key, `[module, name]` in the artifact (cap:31-33).
#[derive(Clone, Debug, PartialEq, Eq, Hash)]
pub struct ObjKey {
    pub module: String,
    pub name: String,
}

/// What a U29 binding binds a parameter to: a declared object, or the mount chain's root (`_ROOT`, x:1556), written
/// as null.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Bound {
    Obj(ObjKey),
    Root,
}

/// A declared object's kind: "app" for a FastAPI construction, else "router" (x:365).
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum ObjKind {
    App,
    Router,
}

/// One `objects` entry (x:365-368); `includes` is always empty there and is not written (cap:62).
#[derive(Clone, Debug)]
pub struct AppObject {
    pub module: String,
    pub name: String,
    pub kind: ObjKind,
    pub path: String,
    pub line: i64,
    pub prefix: String,
    pub prefix_notes: Vec<PrefixNote>,
    pub group_guards: Vec<Value>,
}

/// `{"kind": "settings", "name": name, "read_as": "", "at": at}` (DD-167 (1); x:359-360, cap:81).
#[derive(Clone, Debug)]
pub struct PrefixNote {
    pub name: String,
    pub at: String,
}

/// `{"kind": "settings_flag", "test": test, "at": at}` (DD-167 (2); x:137, x:139).
#[derive(Clone, Debug)]
pub struct Condition {
    pub test: String,
    pub at: String,
}

/// An include or mount edge's notes (cap:79).
#[derive(Clone, Debug)]
pub struct Notes {
    pub prefix: Vec<PrefixNote>,
    pub cond: Vec<Condition>,
}

/// One refusal (pipeline.py:49-58), stage "extract".
#[derive(Clone, Debug)]
pub struct Refusal {
    pub class: &'static str,
    pub rule: &'static str,
    pub expected: String,
    pub actual: String,
    pub path: String,
}

/// A declared guard as `_View` reads it: `dict(_GUARD_DEFAULTS, **g)` (x:222, x:40-42), the defaults' keys first.
#[derive(Clone, Debug)]
pub struct Guard(pub PyDict<String, Value>);

/// A hashable JSON scalar under Python's dict rules: `True == 1`, `False == 0` (K1's reader admits no float, and K2
/// refuses a list or an object where `_View` hashes).
#[derive(Clone, Debug, PartialEq, Eq, Hash)]
pub enum PyAtom {
    None,
    Int(String),
    Str(String),
}

/// A key of `_View.app_objects`, `(o.get("module"), o.get("name"))` (x:224).
#[derive(Clone, Debug, PartialEq, Eq, Hash)]
pub struct DeclKey(pub PyAtom, pub PyAtom);

/// The declared app object stored under a key: the first inserted key's `name` value (a dict keeps its first key
/// object, x:224).
#[derive(Clone, Debug)]
pub struct DeclObject {
    pub name: Value,
}

/// One include or mount entry of `includes[child]` (cap:89-90).
#[derive(Clone, Debug)]
pub struct Include {
    pub parent: Option<ObjKey>,
    pub extra: String,
    pub guards: Vec<Value>,
    pub notes: Notes,
}

/// One link of a mount chain (cap:95-101): the root link carries no notes (`{}`).
#[derive(Clone, Debug)]
pub struct Link {
    pub key: ObjKey,
    pub extra: String,
    pub guards: Vec<Value>,
    pub notes: Option<Notes>,
}

/// An edge's kind: Include for an include_router call, Mount for a mount call. artifact.rs writes each in lower case
/// (cap:73-74).
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum EdgeKind {
    Include,
    Mount,
}

/// One composition edge (x:3198-3256, cap:73-74). The call's ref is its first path's.
#[derive(Clone, Debug)]
pub struct Edge {
    pub path: String,
    pub call: NodeKey,
    pub parent: Option<ObjKey>,
    pub child: ObjKey,
    pub kind: EdgeKind,
}

/// One entry of a registration's K3 listing: a guard id (None for the registration slot) and its bypass flag.
#[derive(Clone, Debug)]
pub struct ListingEntry {
    pub gid: Option<Value>,
    pub bypassed: bool,
}

/// `[module, line, method, full_path]` (cap:243).
#[derive(Clone, Debug)]
pub struct SortKey {
    pub module: String,
    pub line: i64,
    pub method: String,
    pub full_path: String,
}

/// One registration (cap:236-243), its fields in REGISTRATION_KEYS order; `param_guards`, last, is not a key.
#[derive(Clone, Debug)]
pub struct Registration {
    pub handler: NodeKey,
    pub decorator: NodeKey,
    pub slot: Option<usize>,
    pub obj: String,
    pub attr: String,
    pub chain_key: Option<ObjKey>,
    pub chain: Vec<Link>,
    pub raw_path: String,
    pub full_path: String,
    pub method: String,
    pub registration: &'static str,
    pub prefix_source: Vec<PrefixNote>,
    pub registration_condition: Vec<Condition>,
    pub request_params: Vec<String>,
    pub listing: Vec<ListingEntry>,
    pub route_index: usize,
    pub guards_effective: Vec<Value>,
    pub id: String,
    pub sort_key: SortKey,
    /// Per handler argument, in argument order, the index into the view's guards that `depends_guard` gives for
    /// the argument's one `Depends` or `Security` default (x:3627-3633); an argument without one gives no row.
    /// First user: the k4 subcommand, not yet in the tree.
    #[allow(dead_code)]
    pub param_guards: Vec<(String, usize)>,
}

/// Why the old side has no artifact on an input: the Python exception it raises there.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum PyErr {
    Attribute,
    Key,
    Type,
    /// First user: the k4 subcommand, which ports the old core's `_ids` step; K3's own entry never raises it.
    #[allow(dead_code)]
    Index,
}

impl PyErr {
    /// The exception's class name.
    pub fn kind(self) -> &'static str {
        match self {
            PyErr::Attribute => "AttributeError",
            PyErr::Key => "KeyError",
            PyErr::Type => "TypeError",
            PyErr::Index => "IndexError",
        }
    }
}

/// Why a producer stops: the old side raises there, or the text it needs is outside K3's subset.
#[derive(Clone, Debug)]
pub enum Stop {
    Raises(PyErr),
    Outside(&'static str),
}

impl From<PyErr> for Stop {
    fn from(e: PyErr) -> Stop {
        Stop::Raises(e)
    }
}

/// A producer's result.
pub type K3Result<T> = Result<T, Stop>;

/// The exit-2 line for a stop: the kind or the reason only, never an input value. `unit` is the line's prefix and
/// `subset` names the calling unit's subset, each written in the caller's source; a module that turns a `Stop` into
/// a line calls this function for its format.
pub(crate) fn stop_line(unit: &'static str, subset: &'static str, s: Stop) -> Fail {
    match s {
        Stop::Raises(e) => {
            Fail(format!("{unit}: input: the old side raises {} here", e.kind()))
        }
        Stop::Outside(what) => Fail(format!("{unit}: input: {what} is outside {subset}")),
    }
}

/// The K3 artifact as bytes, built fully in memory.
pub fn run(snapshot: &[u8], declaration: &[u8]) -> Result<Vec<u8>, Fail> {
    // K1 and K2 in process: their setup errors and K2's declaration refusal stop K3 with their own line
    let loaded = k2::load(snapshot, declaration)?;
    let mut v = view::K3View::new(&loaded).map_err(|s| stop_line("k3", "K3's subset", s))?;
    let a = artifact::build(&mut v).map_err(|s| stop_line("k3", "K3's subset", s))?;
    Ok(artifact::write(&v, &a))
}
