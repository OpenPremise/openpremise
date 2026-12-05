//! rfa_ctl, the old core's FastAPI control and denial producers in their faithful modes: the shared guard denial rule
//! (assure/checkers/identity/adapters/python_fastapi/guard_denial.py, blob 4831954a, one blob at 668d7a3e and 343cd51a,
//! cited `gd:N`) and the extract.py producers that read it (cited `x:N`, extract.py at 343cd51a).
//!
//! `assure-kernel rfa-ctl --snapshot S --declaration D --out A` takes K1's inputs but refuses its two optional paths
//! (kernel/src/main.rs:64-65). It reads them through `k2::load` (K2's declaration check, K1's ingest and parse, the
//! tree arenas and the View; never K2's domains) and writes the document oracle/projections/rfa_ctl.py fixes
//! (artifact.rs). The contract:
//!
//! - Exit 0 after writing A, exit 2 with one stderr line and no output file written on a usage or setup error or a
//!   stop, any other exit a crash. It reads only S and D and prints no input byte. Two runs write byte-identical files.
//! - K1's and K2's stops are the entry's, line for line: K1's setup errors and K2's declaration and tree refusals stop
//!   it with the line K1 or K2 gives. A stop of this module's own exits 2 with the stop line `k3::stop_line` forms
//!   (`stop`); it names a kind and holds no input byte.
//! - The entry does not model CPython's frame limit: on an input nested past it the previous implementation raises
//!   RecursionError and has no document, and this entry writes one where the snapshot holds the file's tree; where
//!   the snapshot records the parser's stack limit for a file, K1's stop is the entry's.
//! - One implementation. K2's `module_imports`, `dotted` and `dynamic_reach` (gd:174-236) are re-exported here, never
//!   ported again. From K3 the module calls `pyast::dump_eq` (in absence_tests.rs), passes up its `Stop`, and turns
//!   a stop into the exit-2 line by `stop_line` (`stop`); it calls no other K3 function. artifact.rs also makes six
//!   `Stop::Outside` values of its own.
//! - Node identity is K2's: a tree's content digest plus the node's index in it, so identical bytes at two paths share
//!   one tree. An old `x is y` on nodes is equality of `At`. A ref is formed in artifact.rs alone, from K2's
//!   `Tree::refs` at the path the row is written under.
//! - The guard denial rule keeps its own parent map, built from its own walk of the function's body (gd:404-406): a
//!   top-level statement of the body has no parent there. K2's `Tree::parent` is never used in its place. The cfg
//!   producers read K2's parents with the walk stopped at the function (x:4257-4262, x:4330-4337).
//! - A producer that can raise where the old one raises returns `Py<T>`. Only AttributeError is reachable (gd:65:
//!   `ast.walk(None)` when the module's tree is None and `algorithms=` is a name): it is the one exception the cited
//!   rule raises as an answer, and a document writes it as the string "AttributeError". extract's dispatch maps it to
//!   false (x:1724-1725); every other caller passes it on. The rule raises it only where the module context has no
//!   tree (guard_denial.rs:102); the entry gives every row a context holding its own path's tree, so no row of the
//!   document carries the answer, and the answer is compared on no input.
//! - Recursion. The walks here are iterative but for these sites, each recursing once per level of its input:
//!   `absence_tests::is_absence_test` (absence_tests.rs:15, calling itself at :26; a level is a `BoolOp` nested in a
//!   `BoolOp` operand), `absence_tests::values` (absence_tests.rs:95, calling itself at :109 and :116; a level is a
//!   `not` operand or a `BoolOp` operand), and `absence_tests::same` (absence_tests.rs:35-37), which calls K3's
//!   `pyast::dump_eq`, recursive by K3's own contract (a node level). K2's contract lists no recursive function, so a
//!   call into K2 is not a site by this rule. The list was made by a call-cycle scan over the `fn` items of this
//!   module (each `fn` reaching itself through calls among them, and each call into a function K3's contract lists as
//!   recursive); the scan tells a method call from a free function of the same name (`cfg::pos` calls the method
//!   `Tree::pos` and is not recursive). It cannot see a call through a closure held in a variable, a function
//!   pointer or a trait, or recursion inside a callee outside this module that its contract does not list. Not
//!   established: that the list is complete, since no tool of the tree made it; and that each site recurses only
//!   where the cited function recurses, since the cited source is not in the tree.
//! - No panic an input can reach: a stop from K3's `dump_eq` (a node class outside K3's 3.14.8 table, or a constant
//!   outside the snapshot's tags) is passed up as a value, by `same`, `values` and `absence_condition_values`.
//! - A snapshot whose tree is not the snapshot tool's reading of its bytes is outside conformance: the kernel's first
//!   module checks each file's bytes against its hash, not the tree (k1/mod.rs:111-126).
//! - Not established: that K3's table lists every node class the pinned parser can produce; its work is a row
//!   comparing the table with the schema the snapshot tool writes.

pub mod absence_tests;
pub mod artifact;
pub mod cfg;
pub mod dispatch;
pub mod guard_denial;
pub mod lex;

use crate::k1::Fail;
use crate::k2::{self, NodeId, PyDict};
use crate::k3;

/// K2's import.identity, re-exported (gd:174-236 is ported once, in kernel/src/k2/identity.rs).
pub use crate::k2::identity::{dotted, dynamic_reach, module_imports};

/// A Python exception the old helper raises. Only AttributeError is reachable (gd:65, `ast.walk(None)` when a module's
/// tree is None and `algorithms=` is a Name).
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Raised {
    Attribute,
}

/// A producer's result where the old one can raise.
pub type Py<T> = Result<T, Raised>;

/// A node: K2's identity (the tree, whose content digest names it, and the arena index).
pub type At<'a> = (&'a k2::Tree, NodeId);

/// guard_denial's duck-typed `module` (getattr with defaults, gd:250, gd:313-314). `None` for the whole value models
/// `module=None`; a None field models an attribute present with the value None (`SimpleNamespace(tree=None)`, x:1770,
/// x:6423). Built by `dispatch::module_ctx_at`, for both callers, exactly as x:1719-1722 builds it.
pub struct ModuleCtx<'a> {
    /// The module's parsed tree, or None.
    pub tree: Option<&'a k2::Tree>,
    /// `view.module_of(path)`, or None.
    pub name: Option<String>,
    /// `view.trees`: {path: tree} in sorted path order.
    pub repo: Option<Vec<(String, &'a k2::Tree)>>,
    /// x:1720: {.py repo_paths} <= set(trees); vacuously true on an empty repo_paths.
    pub complete: bool,
    /// {path: view.module_of(path)} over `view.trees`.
    pub names: Option<PyDict<String, String>>,
}

/// The literal reader's `kinds` (gd:56-78): the class names accepted (the callers pass List and Tuple).
#[derive(Clone, Copy, Debug)]
pub struct LitKinds(pub &'static [&'static str]);

/// The kinds every caller of the literal reader passes: `(ast.List, ast.Tuple)` (gd:109).
pub const LIST_OR_TUPLE: LitKinds = LitKinds(&["List", "Tuple"]);

/// The `rfa-ctl` document as bytes, built fully in memory.
pub fn run(snapshot: &[u8], declaration: &[u8]) -> Result<Vec<u8>, Fail> {
    // K1 and K2 in process: their setup errors and refusals stop the entry with their own line
    let loaded = k2::load(snapshot, declaration)?;
    let doc = artifact::build(&loaded).map_err(stop)?;
    Ok(artifact::write(&doc))
}

/// The stop line: this module's prefix and subset, in K3's one form.
fn stop(s: k3::Stop) -> Fail {
    k3::stop_line("rfa-ctl", "R-FA-CTL's subset", s)
}
