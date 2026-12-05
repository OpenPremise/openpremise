//! The Python half's fact-makers, the folder named by Python's own kinds file's prefix `pysyn`: the list of steps
//! (`STEPS`), in the ruled order of making, and one module a maker. Each maker reads the Python half's input as the
//! driver hands it (trunk/step.rs, `Input::Py`), the checked vocabulary list and the facts the steps before it made,
//! and nothing else: no table, no rule set, no facts document, no file and no clock; it calls no function of the
//! evaluator, holds no state between calls, gives no fact an id and no gap an index, and changes no fact an earlier
//! step made. Nothing the customer wrote stops a maker. A maker stops only on a fault of ours, each named in its
//! module.

use crate::trunk::step::Entry;

pub mod binding_forms;
pub mod bindings;
pub mod census;
pub mod conditional;
pub mod control;
pub mod declared_import_root;
pub mod declared_release;
pub mod dynamic;
pub mod dynamic_bindings;
pub mod edges;
mod fact_index;
pub mod import_roots;
pub mod imports;
pub mod interpreter_files;
pub mod links;
pub mod modules;
pub mod node_index;
pub mod package_imported_unread;
pub mod pinned_package;
mod outcome;
pub mod reach;
pub mod receiver_write;
pub mod release_stores;
pub mod resolve;
pub(crate) mod runtime_scope;
pub mod scopes;
pub mod shape;
pub mod writes;
#[cfg(test)]
mod import_resolution_tests;
#[cfg(test)]
mod reach_tests;
#[cfg(test)]
mod release_stores_tests;
#[cfg(test)]
mod withheld_file_tests;
#[cfg(test)]
mod writes_tests;

/// The steps' names: a closed list in code, never taken from an input, one a step of the ruled order.
#[allow(dead_code)] // every entry but the first is another unit's
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Name {
    DeclNotes,
    InputListing,
    InputPair,
    WalkLeftOut,
    Outcome,
    DeclaredImportRoot,
    Modules,
    Scopes,
    Shape,
    BindingsSource,
    DynamicSpelling,
    Imports,
    BindingsSecondRun,
    DynamicLeastSet,
    Census,
    Links,
    Resolve,
    Edges,
    Control,
    DeclaredRelease,
    PinnedPackage,
    Conditional,
    ReceiverWrite,
    PackageImportedUnread,
    InterpreterFiles,
}

impl Name {
    /// The step's name as the driver's lines write it.
    pub const fn word(self) -> &'static str {
        match self {
            Name::DeclNotes => "decl_notes",
            Name::InputListing => "input_listing",
            Name::InputPair => "input_pair",
            Name::WalkLeftOut => "walk_left_out",
            Name::Outcome => "outcome",
            Name::DeclaredImportRoot => "declared_import_root",
            Name::Modules => "modules",
            Name::Scopes => "scopes",
            Name::Shape => "shape",
            Name::BindingsSource => "bindings_source",
            Name::DynamicSpelling => "dynamic_spelling",
            Name::Imports => "imports",
            Name::BindingsSecondRun => "bindings_second_run",
            Name::DynamicLeastSet => "dynamic_least_set",
            Name::Census => "census",
            Name::Links => "links",
            Name::Resolve => "resolve",
            Name::Edges => "edges",
            Name::Control => "control",
            Name::DeclaredRelease => "declared_release",
            Name::PinnedPackage => "pinned_package",
            Name::Conditional => "conditional",
            Name::ReceiverWrite => "receiver_write",
            Name::PackageImportedUnread => "package_imported_unread",
            Name::InterpreterFiles => "interpreter_files",
        }
    }
}

/// The list of steps, in the ruled order of making: one entry a step, its name, its maker's module, its function and
/// the earlier steps whose facts it reads. Each line but the first says which entry goes at its place.
#[allow(dead_code)] // no entry reaches the driver yet
pub const STEPS: &[Entry] = &[
    // first, the entry's declaration step's notes (the trunk's three kinds): it reads no step, and with the step as
    // it stands its two lists are empty, so it writes no gap and no gap's number moves; it writes one fact, of
    // `trunk.decl_mark`, where the step took a leading mark off
    Entry { name: Name::DeclNotes.word(), module: "trunk/decl_notes.rs", step: crate::trunk::decl_notes::make, reads: &[] },
    // then the input's listing sum (the trunk's kind): it reads no step, and it writes a gap only where it writes
    // no fact, so where the sum is made no gap's number moves
    Entry {
        name: Name::InputListing.word(),
        module: "trunk/input_listing.rs",
        step: crate::trunk::input_listing::make,
        reads: &[],
    },
    // then what the snapshot tool's walk left out (the trunk's kind): it is handed the facts made before it (the
    // listing's) and reads none of them, so it names no step; it writes a gap only where it writes no fact, and where
    // the snapshot has no member of the four counts, or one not of its form, it writes its gap, and every gap after
    // it, the pair's among them, is numbered one higher
    Entry {
        name: Name::WalkLeftOut.word(),
        module: "trunk/walk_left_out.rs",
        step: crate::trunk::walk_left_out::make,
        reads: &[],
    },
    // then the pair of the listing and the declaration handed beside it (the trunk's kind): it reads the walk's
    // step, the one fact or the one gap the walk's maker wrote among the facts made before it, and writes the pair
    // only where the walk is told and left nothing out; else no pair and one gap, numbered after the listing's gap
    // and the walk's where either wrote one, and every gap after it is numbered one higher again
    Entry {
        name: Name::InputPair.word(),
        module: "trunk/input_pair.rs",
        step: crate::trunk::input_pair::make,
        reads: &[Name::WalkLeftOut.word()],
    },
    // then the files' outcomes; it reads the walk's step, the one fact or the one gap the walk's maker wrote, and
    // writes the gaps of what the walk left out of the input where a count of its input side is not 0, and the same
    // gaps where the walk is not told (outcome.rs, the walk's row), numbered after every file's own gaps
    Entry {
        name: Name::Outcome.word(),
        module: "pysyn/outcome.rs",
        step: outcome::make,
        reads: &[Name::WalkLeftOut.word()],
    },
    // before the module names', which read the same one reading of the member (import_roots.rs): it reads no step,
    // and with the member absent it writes nothing, so no gap's number moves
    Entry {
        name: Name::DeclaredImportRoot.word(),
        module: "pysyn/declared_import_root.rs",
        step: declared_import_root::make,
        reads: &[],
    },
    Entry { name: Name::Modules.word(), module: "pysyn/modules.rs", step: modules::make, reads: &[] },
    Entry { name: Name::Scopes.word(), module: "pysyn/scopes.rs", step: scopes::scopes, reads: &[Name::Outcome.word()] },
    Entry { name: Name::Shape.word(), module: "pysyn/shape.rs", step: shape::make, reads: &[Name::Outcome.word(), Name::Scopes.word()] },
    Entry {
        name: Name::BindingsSource.word(),
        module: "pysyn/bindings.rs",
        step: bindings::bindings_source,
        reads: &["outcome", "scopes", "shape"],
    },
    Entry {
        name: Name::DynamicSpelling.word(),
        module: "pysyn/dynamic.rs",
        step: dynamic::dynamic_spelling,
        reads: &[Name::Outcome.word(), Name::Shape.word()],
    },
    Entry {
        name: Name::Imports.word(),
        module: "pysyn/imports.rs",
        step: imports::make,
        reads: &["outcome", "modules", "scopes", "shape", "bindings_source", "dynamic_spelling"],
    },
    Entry {
        name: Name::BindingsSecondRun.word(),
        module: "pysyn/bindings.rs",
        step: bindings::bindings_second_run,
        reads: &["outcome", "modules", "shape", "dynamic_spelling", "imports"],
    },
    Entry {
        name: Name::DynamicLeastSet.word(),
        module: "pysyn/dynamic.rs",
        step: dynamic::dynamic_least_set,
        reads: &[
            Name::Outcome.word(),
            Name::Scopes.word(),
            Name::Shape.word(),
            Name::BindingsSource.word(),
            Name::DynamicSpelling.word(),
            Name::BindingsSecondRun.word(),
        ],
    },
    Entry {
        name: Name::Census.word(),
        module: "pysyn/census.rs",
        step: census::census,
        reads: &["outcome", "bindings_source", "bindings_second_run", "dynamic_least_set"],
    },
    Entry {
        name: Name::Links.word(),
        module: "pysyn/links.rs",
        step: links::links,
        reads: &[
            Name::Outcome.word(),
            Name::Shape.word(),
            Name::BindingsSource.word(),
            Name::DynamicSpelling.word(),
            Name::Imports.word(),
            Name::BindingsSecondRun.word(),
            Name::DynamicLeastSet.word(),
            Name::Census.word(),
        ],
    },
    Entry {
        name: Name::Resolve.word(),
        module: "pysyn/resolve.rs",
        step: resolve::resolve,
        reads: &[
            Name::Outcome.word(),
            Name::Scopes.word(),
            Name::Shape.word(),
            Name::BindingsSource.word(),
            Name::DynamicSpelling.word(),
            Name::BindingsSecondRun.word(),
            Name::DynamicLeastSet.word(),
            Name::Census.word(),
            Name::Links.word(),
        ],
    },
    Entry {
        name: Name::Edges.word(),
        module: "pysyn/edges.rs",
        step: edges::edges,
        reads: &[
            Name::Outcome.word(),
            Name::Scopes.word(),
            Name::Shape.word(),
            Name::BindingsSource.word(),
            Name::DynamicSpelling.word(),
            Name::Imports.word(),
            Name::BindingsSecondRun.word(),
            Name::DynamicLeastSet.word(),
            Name::Census.word(),
            Name::Links.word(),
            Name::Resolve.word(),
        ],
    },
    Entry {
        name: Name::Control.word(),
        module: "pysyn/control.rs",
        step: control::make,
        reads: &[Name::Shape.word()],
    },
    // before the conditional step, which stays last: it reads no step and writes at most one gap, a release stated
    // and not read; where it writes one, every gap the steps after it make is numbered one higher
    Entry {
        name: Name::DeclaredRelease.word(),
        module: "pysyn/declared_release.rs",
        step: declared_release::make,
        reads: &[],
    },
    // before the conditional step, which stays last: it reads no step and writes no gap, so no gap's number moves
    Entry {
        name: Name::PinnedPackage.word(),
        module: "pysyn/pinned_package.rs",
        step: pinned_package::make,
        reads: &[],
    },
    // last but two, so that its facts come after every gap the steps before it make, and no gap's number moves
    Entry {
        name: Name::Conditional.word(),
        module: "pysyn/conditional.rs",
        step: conditional::make,
        reads: &[Name::Outcome.word(), Name::Shape.word()],
    },
    // last but one, after every step whose facts it reads, so that its gaps come after every gap the steps before
    // it make, and no gap's number moves
    Entry {
        name: Name::ReceiverWrite.word(),
        module: "pysyn/receiver_write.rs",
        step: receiver_write::make,
        reads: &[
            Name::Outcome.word(),
            Name::Modules.word(),
            Name::Scopes.word(),
            Name::Shape.word(),
            Name::BindingsSource.word(),
            Name::DynamicSpelling.word(),
            Name::Imports.word(),
            Name::BindingsSecondRun.word(),
            Name::DynamicLeastSet.word(),
            Name::Census.word(),
            Name::Links.word(),
            Name::Resolve.word(),
        ],
    },
    // last, after the import target's and the dynamic least set's whose facts and gaps it reads: its one gap, where
    // the list is not whole, is numbered after every other gap, and no gap's number moves
    Entry {
        name: Name::PackageImportedUnread.word(),
        module: "pysyn/package_imported_unread.rs",
        step: package_imported_unread::make,
        reads: &[Name::Outcome.word(), Name::Imports.word(), Name::DynamicLeastSet.word()],
    },
    // after the last, reading no step: its gaps are numbered after every other gap, and no gap's number moves
    Entry {
        name: Name::InterpreterFiles.word(),
        module: "pysyn/interpreter_files.rs",
        step: interpreter_files::make,
        reads: &[],
    },
];
