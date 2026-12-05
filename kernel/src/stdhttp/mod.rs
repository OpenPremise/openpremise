//! The standard-library HTTP server profile's fact-makers for the handler class group, the folder named by its kinds
//! file's prefix `stdhttp`: the list of steps (`STEPS`), in the order of making, and one module a maker. The profile's
//! input is the Python half's (`Input::Py`): each maker reads the declaration's bytes (parsed by the tree's refusing
//! parse), the release's pinned tables by their file's name, the checked vocabulary list and the facts the steps
//! before it made (the Python half's among them, read by kind and by operand name through the checked list), and
//! nothing else: no rule set, no facts document, no file and no clock; it walks no tree, calls no function of the
//! evaluator, holds no state between calls, gives no fact an id and no gap an index, and changes no fact an earlier
//! step made. A naming operand's value is given by the one id function of trunk/step.rs. Nothing the customer wrote
//! stops a maker. A maker stops only on a fault of ours: the driver hands it another stage's input; the release's
//! tables are not handed or not of their form; the checked list holds a kind this code writes with other operands,
//! in another order, or does not hold it; a fact it reads names an operand its kind does not declare.
//!
//! A FILE NOT READ WHOLE: the folder asks one test (`Withheld`, `not_read_whole`) of each file for the kinds a step
//! lists by a test on a value operand. Where a file is not read whole for one of them, the step (`listed`) writes no
//! fact of its own kind from that file and one gap of `stdhttp.listing_not_read_in_file` at the file's extent; a
//! class in such a file is an unread base of the walk.

#![allow(dead_code)] // no entry reaches the driver yet

use std::cell::{OnceCell, RefCell};
use std::collections::{BTreeMap, BTreeSet};
use std::rc::Rc;

use crate::eval::kinds::{KindDecl, KindList, Sort};
use crate::eval::types::Reason;
use crate::json::{self, Value};
use crate::trunk::step::{self, Entry, Handed, Input, Made, PyInput, Returned, Status, Stop};

mod branch_answer_path;
mod call_enclosure;
mod command_attribute_store;
mod command_method;
mod counts;
mod declared_app;
mod declared_carrier;
mod declared_guard;
mod declared_public_route;
mod derived;
mod dispatch_branch;
mod dispatch_branch_literal;
mod dispatch_counts;
mod dispatcher_error_call_and_raise_count;
mod dispatcher_repository_call_count;
mod entry_form;
mod exempt_branch_count;
mod guard_call_count;
mod guard_call_reach;
mod guard_shape;
mod guard_statement_count;
mod handler_class;
mod header_read;
mod in_n0_f;
mod in_n0_s;
mod in_n1_h;
mod in_n1_m;
mod in_n2_b;
mod in_n2_g;
mod in_n2_s;
mod in_n3_b;
mod in_n3_p;
mod in_n4;
mod in_n5;
mod method_call_join;
mod pre_guard_helper;
mod pre_guard_statement;
mod pre_guard_statement_count;
mod release_name_override;
mod release_name_store;
mod request_path_override;
mod response_write;
mod ring_zero;
mod route_table_lookup_binding;
mod selected_entry;
mod selected_pair;
mod server_construction;

/// The steps' names: a closed list in code, never taken from an input.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Name {
    HandlerClass,
    CommandMethod,
    RequestPathOverride,
    CommandAttributeStore,
    ReleaseNameOverride,
    ReleaseNameStore,
    ServerConstruction,
    DeclaredApp,
    DeclaredPublicRoute,
    DeclaredGuard,
    DeclaredCarrier,
    Counts,
    MethodCallJoin,
    HeaderRead,
    GuardShape,
    GuardStatementCount,
    DispatchBranch,
    DispatchBranchLiteral,
    ResponseWrite,
    PreGuardStatement,
    SelectedEntry,
    SelectedPair,
    CallEnclosure,
    PreGuardStatementCount,
    ExemptBranchCount,
    GuardCallCount,
    DispatcherErrorCallAndRaiseCount,
    DispatcherRepositoryCallCount,
    PreGuardHelper,
    BranchAnswerPath,
    GuardCallReach,
    RouteTableLookupBinding,
    InN1M,
    InN1H,
    InN0F,
    InN0S,
    InN4,
    InN2B,
    InN3B,
    InN3P,
    InN2S,
    InN2G,
    InN5,
}

impl Name {
    /// The step's name as the driver's lines write it.
    pub const fn word(self) -> &'static str {
        match self {
            Name::HandlerClass => "stdhttp_handler_class",
            Name::CommandMethod => "stdhttp_command_method",
            Name::RequestPathOverride => "stdhttp_request_path_override",
            Name::CommandAttributeStore => "stdhttp_command_attribute_store",
            Name::ReleaseNameOverride => "stdhttp_release_name_override",
            Name::ReleaseNameStore => "stdhttp_release_name_store",
            Name::ServerConstruction => "stdhttp_server_construction",
            Name::DeclaredApp => "stdhttp_declared_app",
            Name::DeclaredPublicRoute => "stdhttp_declared_public_route",
            Name::DeclaredGuard => "stdhttp_declared_guard",
            Name::DeclaredCarrier => "stdhttp_declared_carrier",
            Name::Counts => "stdhttp_counts",
            Name::MethodCallJoin => "stdhttp_method_call_join",
            Name::HeaderRead => "stdhttp_header_read",
            Name::GuardShape => "stdhttp_guard_shape",
            Name::GuardStatementCount => "stdhttp_guard_statement_count",
            Name::DispatchBranch => "stdhttp_dispatch_branch",
            Name::DispatchBranchLiteral => "stdhttp_dispatch_branch_literal",
            Name::ResponseWrite => "stdhttp_response_write",
            Name::PreGuardStatement => "stdhttp_pre_guard_statement",
            Name::SelectedEntry => "stdhttp_selected_entry",
            Name::SelectedPair => "stdhttp_selected_pair",
            Name::CallEnclosure => "stdhttp_call_enclosure",
            Name::PreGuardStatementCount => "stdhttp_pre_guard_statement_count",
            Name::ExemptBranchCount => "stdhttp_exempt_branch_count",
            Name::GuardCallCount => "stdhttp_guard_call_count",
            Name::DispatcherErrorCallAndRaiseCount => "stdhttp_dispatcher_error_call_and_raise_count",
            Name::DispatcherRepositoryCallCount => "stdhttp_dispatcher_repository_call_count",
            Name::RouteTableLookupBinding => "stdhttp_route_table_lookup_binding",
            Name::GuardCallReach => "stdhttp_guard_call_reach",
            Name::BranchAnswerPath => "stdhttp_branch_answer_path",
            Name::PreGuardHelper => "stdhttp_pre_guard_helper",
            Name::InN1M => "stdhttp_in_n1_m",
            Name::InN1H => "stdhttp_in_n1_h",
            Name::InN0F => "stdhttp_in_n0_f",
            Name::InN0S => "stdhttp_in_n0_s",
            Name::InN4 => "stdhttp_in_n4",
            Name::InN2B => "stdhttp_in_n2_b",
            Name::InN3B => "stdhttp_in_n3_b",
            Name::InN3P => "stdhttp_in_n3_p",
            Name::InN2S => "stdhttp_in_n2_s",
            Name::InN2G => "stdhttp_in_n2_g",
            Name::InN5 => "stdhttp_in_n5",
        }
    }
}

/// The list of steps, in the order of making: one entry a step, its name, its maker's module, its function and the
/// steps whose facts it reads: the Python half's, by their names in kernel/src/pysyn/mod.rs, and the earlier steps
/// of this list. The driver meets a read by a called step of this list or of a list handed before it (rule (iii)),
/// so the list is handed after the Python half's.
/// The kinds each step's code lists by a test on a value operand, the half's and the folder's own: the kinds the one
/// test is asked for, for each file, before the step's facts stand.
// handler_class: half and folder kinds listed by value test 6; folder kinds of its reads 0; folder makers missing from reads: []
const L_HANDLER_CLASS: &[&str] = &["pysyn.module_name", "syn.binding", "syn.binding_count", "syn.class_base", "syn.decorator", "syn.definition"];
// command_method: half and folder kinds listed by value test 7; folder kinds of its reads 1; folder makers missing from reads: []
const L_COMMAND_METHOD: &[&str] = &["pysyn.module_name", "syn.binding", "syn.binding_count", "syn.class_base", "syn.enclosure", "syn.reference", "syn.statement"];
// request_path_override: half and folder kinds listed by value test 6; folder kinds of its reads 1; folder makers missing from reads: []
const L_REQUEST_PATH_OVERRIDE: &[&str] = &["pysyn.module_name", "syn.binding_count", "syn.call", "syn.class_base", "syn.definition", "syn.enclosure"];
// command_attribute_store: half and folder kinds listed by value test 1; folder kinds of its reads 0; folder makers missing from reads: []
const L_COMMAND_ATTRIBUTE_STORE: &[&str] = &["syn.reference"];
// release_name_override: half and folder kinds listed by value test 2; folder kinds of its reads 0; folder makers missing from reads: []
const L_RELEASE_NAME_OVERRIDE: &[&str] = &["syn.binding", "syn.class_base"];
// release_name_store: half and folder kinds listed by value test 3; folder kinds of its reads 0; folder makers missing from reads: []
const L_RELEASE_NAME_STORE: &[&str] = &["syn.definition", "syn.dynamic_site", "syn.reference"];
// server_construction: half and folder kinds listed by value test 8; folder kinds of its reads 1; folder makers missing from reads: []
const L_SERVER_CONSTRUCTION: &[&str] = &["pysyn.module_name", "pysyn.scope_declaration", "syn.binding_count", "syn.call", "syn.call_argument", "syn.class_base", "syn.enclosure", "syn.reference"];
// counts: half and folder kinds listed by value test 9; folder kinds of its reads 4; folder makers missing from reads: []
const L_COUNTS: &[&str] = &["pysyn.module_name", "pysyn.scope_declaration", "syn.binding", "syn.binding_count", "syn.binding_site", "syn.call", "syn.class_base", "syn.dynamic_site", "syn.reference"];
// method_call_join: half and folder kinds listed by value test 10; folder kinds of its reads 1; folder makers missing from reads: []
const L_METHOD_CALL_JOIN: &[&str] = &["pysyn.module_name", "syn.binding", "syn.binding_count", "syn.call", "syn.class_base", "syn.definition", "syn.dynamic_site", "syn.parameter", "syn.reference", "syn.scope"];
// header_read: half and folder kinds listed by value test 10; folder kinds of its reads 3; folder makers missing from reads: []
const L_HEADER_READ: &[&str] = &["stdhttp.declared_app", "stdhttp.release_name_override", "stdhttp.release_name_store", "syn.binding", "syn.call", "syn.call_argument", "syn.class_base", "syn.enclosure", "syn.parameter", "syn.reference"];
// guard_shape: half and folder kinds listed by value test 16 (the join is read by the call, the declared app and the
// header read by id or place, each with its status asked); folder kinds of its reads 5; folder makers missing from reads: []
const L_GUARD_SHAPE: &[&str] = &["pysyn.module_name", "pysyn.scope_declaration", "stdhttp.declared_guard", "stdhttp.release_name_override", "syn.binding", "syn.call", "syn.call_argument", "syn.class_base", "syn.definition", "syn.definition_edge", "syn.enclosure", "syn.import", "syn.literal", "syn.parameter", "syn.reference", "syn.statement"];
// guard_statement_count: half and folder kinds listed by value test 16 (as the guard shape's); folder kinds of its reads 5; folder makers missing from reads: []
const L_GUARD_STATEMENT_COUNT: &[&str] = &["pysyn.module_name", "pysyn.scope_declaration", "stdhttp.declared_guard", "stdhttp.release_name_override", "syn.binding", "syn.call", "syn.call_argument", "syn.class_base", "syn.definition", "syn.definition_edge", "syn.enclosure", "syn.import", "syn.literal", "syn.parameter", "syn.reference", "syn.statement"];
// dispatch_branch: half and folder kinds listed by value test 15; folder kinds of its reads 7; folder makers missing from reads: []
const L_DISPATCH_BRANCH: &[&str] = &["pysyn.scope_declaration", "stdhttp.declared_app", "stdhttp.release_name_override", "stdhttp.release_name_store", "syn.binding", "syn.call", "syn.call_argument", "syn.class_base", "syn.definition", "syn.enclosure", "syn.import", "syn.literal", "syn.parameter", "syn.reference", "syn.statement"];
// dispatch_branch_literal: half and folder kinds listed by value test 15; folder kinds of its reads 8; folder makers missing from reads: []
const L_DISPATCH_BRANCH_LITERAL: &[&str] = &["pysyn.scope_declaration", "stdhttp.declared_app", "stdhttp.release_name_override", "stdhttp.release_name_store", "syn.binding", "syn.call", "syn.call_argument", "syn.class_base", "syn.definition", "syn.enclosure", "syn.import", "syn.literal", "syn.parameter", "syn.reference", "syn.statement"];
// route_table_lookup_binding: half and folder kinds listed by value test 12; folder kinds of its reads 8; folder makers missing from reads: []
const L_ROUTE_TABLE_LOOKUP_BINDING: &[&str] = &["pysyn.comparison", "pysyn.module_name", "stdhttp.declared_app", "stdhttp.release_name_override", "stdhttp.release_name_store", "syn.binding", "syn.call", "syn.call_argument", "syn.class_base", "syn.literal", "syn.reference", "syn.statement"];
// response_write: half and folder kinds listed by value test 9; folder kinds of its reads 8; folder makers missing from reads: []
const L_RESPONSE_WRITE: &[&str] = &["stdhttp.declared_app", "stdhttp.release_name_override", "stdhttp.release_name_store", "syn.binding", "syn.call", "syn.call_argument", "syn.class_base", "syn.reference", "syn.statement"];
// pre_guard_helper: half and folder kinds listed by value test 15; folder kinds of its reads 10; folder makers missing from reads: []
const L_PRE_GUARD_HELPER: &[&str] = &["pysyn.scope_declaration", "stdhttp.declared_app", "stdhttp.release_name_override", "stdhttp.release_name_store", "syn.binding", "syn.call", "syn.call_argument", "syn.class_base", "syn.definition", "syn.enclosure", "syn.import", "syn.literal", "syn.parameter", "syn.reference", "syn.statement"];
// pre_guard_statement: half and folder kinds listed by value test 16; folder kinds of its reads 11; folder makers missing from reads: []
const L_PRE_GUARD_STATEMENT: &[&str] = &["pysyn.scope_declaration", "stdhttp.declared_app", "stdhttp.release_name_override", "stdhttp.release_name_store", "syn.binding", "syn.call", "syn.call_argument", "syn.class_base", "syn.decorator", "syn.definition", "syn.enclosure", "syn.import", "syn.literal", "syn.parameter", "syn.reference", "syn.statement"];
// selected_pair: half and folder kinds listed by value test 15; folder kinds of its reads 9; folder makers missing from reads: []
const L_SELECTED_PAIR: &[&str] = &["pysyn.scope_declaration", "stdhttp.declared_app", "stdhttp.release_name_override", "stdhttp.release_name_store", "syn.binding", "syn.call", "syn.call_argument", "syn.class_base", "syn.definition", "syn.enclosure", "syn.import", "syn.literal", "syn.parameter", "syn.reference", "syn.statement"];
// call_enclosure: half and folder kinds listed by value test 9; folder kinds of its reads 11; folder makers missing from reads: []
const L_CALL_ENCLOSURE: &[&str] = &["stdhttp.declared_app", "stdhttp.release_name_override", "stdhttp.release_name_store", "syn.binding", "syn.call", "syn.call_argument", "syn.class_base", "syn.reference", "syn.statement"];
// branch_answer_path: half and folder kinds listed by value test 15; folder kinds of its reads 11; folder makers missing from reads: []
const L_BRANCH_ANSWER_PATH: &[&str] = &["pysyn.scope_declaration", "stdhttp.declared_app", "stdhttp.release_name_override", "stdhttp.release_name_store", "syn.binding", "syn.call", "syn.call_argument", "syn.class_base", "syn.definition", "syn.enclosure", "syn.import", "syn.literal", "syn.parameter", "syn.reference", "syn.statement"];
// guard_call_reach: half and folder kinds listed by value test 16; folder kinds of its reads 14; folder makers missing from reads: []
const L_GUARD_CALL_REACH: &[&str] = &["pysyn.scope_declaration", "stdhttp.declared_app", "stdhttp.release_name_override", "stdhttp.release_name_store", "syn.binding", "syn.call", "syn.call_argument", "syn.class_base", "syn.decorator", "syn.definition", "syn.enclosure", "syn.import", "syn.literal", "syn.parameter", "syn.reference", "syn.statement"];
// pre_guard_statement_count: half and folder kinds listed by value test 9; folder kinds of its reads 9; folder makers missing from reads: []
const L_PRE_GUARD_STATEMENT_COUNT: &[&str] = &["stdhttp.declared_app", "stdhttp.release_name_override", "stdhttp.release_name_store", "syn.binding", "syn.call", "syn.call_argument", "syn.class_base", "syn.reference", "syn.statement"];
// exempt_branch_count: half and folder kinds listed by value test 15; folder kinds of its reads 9; folder makers missing from reads: []
const L_EXEMPT_BRANCH_COUNT: &[&str] = &["pysyn.scope_declaration", "stdhttp.declared_app", "stdhttp.release_name_override", "stdhttp.release_name_store", "syn.binding", "syn.call", "syn.call_argument", "syn.class_base", "syn.definition", "syn.enclosure", "syn.import", "syn.literal", "syn.parameter", "syn.reference", "syn.statement"];
// guard_call_count: half and folder kinds listed by value test 9; folder kinds of its reads 10; folder makers missing from reads: []
const L_GUARD_CALL_COUNT: &[&str] = &["stdhttp.declared_app", "stdhttp.release_name_override", "stdhttp.release_name_store", "syn.binding", "syn.call", "syn.call_argument", "syn.class_base", "syn.reference", "syn.statement"];
// dispatcher_error_call_and_raise_count: half and folder kinds listed by value test 9; folder kinds of its reads 9; folder makers missing from reads: []
const L_DISPATCHER_ERROR_CALL_AND_RAISE_COUNT: &[&str] = &["stdhttp.declared_app", "stdhttp.release_name_override", "stdhttp.release_name_store", "syn.binding", "syn.call", "syn.call_argument", "syn.class_base", "syn.reference", "syn.statement"];
// dispatcher_repository_call_count: half and folder kinds listed by value test 9; folder kinds of its reads 10; folder makers missing from reads: []
const L_DISPATCHER_REPOSITORY_CALL_COUNT: &[&str] = &["stdhttp.declared_app", "stdhttp.release_name_override", "stdhttp.release_name_store", "syn.binding", "syn.call", "syn.call_argument", "syn.class_base", "syn.reference", "syn.statement"];

pub const STEPS: &[Entry] = &[
    Entry {
        name: Name::HandlerClass.word(),
        module: "stdhttp/handler_class.rs",
        step: |g| listed(g, handler_class::make, L_HANDLER_CLASS, &["stdhttp.handler_class"]),
        reads: &["outcome", "modules", "scopes", "shape", "bindings_source", "bindings_second_run", "census", "resolve"],
    },
    Entry {
        name: Name::CommandMethod.word(),
        module: "stdhttp/command_method.rs",
        step: |g| listed(g, command_method::make, L_COMMAND_METHOD, &["stdhttp.command_method"]),
        reads: &["outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "bindings_second_run",
            "census",
            "resolve",
            "stdhttp_handler_class",
        ],
    },
    Entry {
        name: Name::RequestPathOverride.word(),
        module: "stdhttp/request_path_override.rs",
        step: |g| listed(g, request_path_override::make, L_REQUEST_PATH_OVERRIDE, &["stdhttp.request_path_override"]),
        reads: &["outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "bindings_second_run",
            "census",
            "resolve",
            "stdhttp_handler_class",
        ],
    },
    Entry {
        name: Name::CommandAttributeStore.word(),
        module: "stdhttp/command_attribute_store.rs",
        step: |g| listed(g, command_attribute_store::make, L_COMMAND_ATTRIBUTE_STORE, &["stdhttp.command_attribute_store"]),
        reads: &["modules", "outcome", "scopes", "shape"],
    },
    Entry {
        name: Name::ReleaseNameOverride.word(),
        module: "stdhttp/release_name_override.rs",
        step: |g| listed(g, release_name_override::make, L_RELEASE_NAME_OVERRIDE, &["stdhttp.release_name_override"]),
        reads: &["modules", "outcome", "scopes", "shape", "bindings_source", "bindings_second_run", "resolve"],
    },
    Entry {
        name: Name::ReleaseNameStore.word(),
        module: "stdhttp/release_name_store.rs",
        step: |g| listed(g, release_name_store::make, L_RELEASE_NAME_STORE, &["stdhttp.release_name_store"]),
        reads: &["modules", "outcome", "scopes", "shape", "dynamic_spelling", "dynamic_least_set"],
    },
    Entry {
        name: Name::ServerConstruction.word(),
        module: "stdhttp/server_construction.rs",
        step: |g| listed(g, server_construction::make, L_SERVER_CONSTRUCTION, &["stdhttp.server_construction"]),
        reads: &["outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "bindings_second_run",
            "census",
            "resolve",
            "stdhttp_release_name_override",
        ],
    },
    Entry {
        name: Name::DeclaredApp.word(),
        module: "stdhttp/declared_app.rs",
        step: declared_app::make,
        reads: &[
            "outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "bindings_second_run",
            "census",
            "resolve",
            "stdhttp_command_attribute_store",
            "stdhttp_server_construction",
        ],
    },
    Entry {
        name: Name::DeclaredPublicRoute.word(),
        module: "stdhttp/declared_public_route.rs",
        step: declared_public_route::make,
        reads: &[],
    },
    Entry {
        name: Name::DeclaredGuard.word(),
        module: "stdhttp/declared_guard.rs",
        step: declared_guard::make,
        reads: &["modules", "scopes", "census"],
    },
    Entry {
        name: Name::DeclaredCarrier.word(),
        module: "stdhttp/declared_carrier.rs",
        step: declared_carrier::make,
        reads: &[],
    },
    Entry {
        name: Name::Counts.word(),
        module: "stdhttp/counts.rs",
        step: |g| listed(g, counts::make, L_COUNTS, &["stdhttp.command_binding_count"]),
        reads: &[
            "outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "stdhttp_handler_class",
            "stdhttp_command_method",
            "stdhttp_command_attribute_store",
            "stdhttp_server_construction",
        ],
    },
    Entry {
        name: Name::MethodCallJoin.word(),
        module: "stdhttp/method_call_join.rs",
        step: |g| listed(g, method_call_join::make, L_METHOD_CALL_JOIN, &["stdhttp.method_call_join"]),
        reads: &["outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "stdhttp_handler_class",
        ],
    },
    Entry {
        name: Name::HeaderRead.word(),
        module: "stdhttp/header_read.rs",
        step: |g| listed(g, header_read::make, L_HEADER_READ, &["stdhttp.header_read"]),
        reads: &["outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "bindings_second_run",
            "census",
            "resolve",
            "stdhttp_release_name_override",
            "stdhttp_release_name_store",
            "stdhttp_declared_app",
        ],
    },
    Entry {
        name: Name::GuardShape.word(),
        module: "stdhttp/guard_shape.rs",
        step: |g| listed(g, guard_shape::make, L_GUARD_SHAPE, &["stdhttp.guard_shape"]),
        reads: &[
            "outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "stdhttp_release_name_override",
            "stdhttp_declared_app",
            "stdhttp_declared_guard",
            "stdhttp_declared_carrier",
            "stdhttp_method_call_join",
            "stdhttp_header_read",
            "edges",
            "conditional",
            "dynamic_spelling",
            "stdhttp_handler_class",
            "stdhttp_command_method",
            "stdhttp_release_name_store",
        ],
    },
    Entry {
        name: Name::GuardStatementCount.word(),
        module: "stdhttp/guard_statement_count.rs",
        step: |g| listed(g, guard_statement_count::make, L_GUARD_STATEMENT_COUNT, &["stdhttp.guard_statement_count"]),
        reads: &[
            "outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "stdhttp_release_name_override",
            "stdhttp_declared_app",
            "stdhttp_declared_guard",
            "stdhttp_declared_carrier",
            "stdhttp_method_call_join",
            "stdhttp_header_read",
            "edges",
            "conditional",
            "dynamic_spelling",
            "stdhttp_handler_class",
            "stdhttp_command_method",
            "stdhttp_release_name_store",
        ],
    },
    Entry {
        name: Name::DispatchBranch.word(),
        module: "stdhttp/dispatch_branch.rs",
        step: |g| listed(g, dispatch_branch::make, L_DISPATCH_BRANCH, &["stdhttp.dispatch_branch"]),
        reads: &[
            "outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "conditional",
            "stdhttp_handler_class",
            "stdhttp_command_method",
            "stdhttp_release_name_override",
            "stdhttp_release_name_store",
            "stdhttp_declared_app",
            "stdhttp_declared_guard",
            "stdhttp_method_call_join",
        ],
    },
    Entry {
        name: Name::DispatchBranchLiteral.word(),
        module: "stdhttp/dispatch_branch_literal.rs",
        step: |g| listed(g, dispatch_branch_literal::make, L_DISPATCH_BRANCH_LITERAL, &["stdhttp.dispatch_branch_literal"]),
        reads: &["outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "stdhttp_handler_class",
            "stdhttp_command_method",
            "stdhttp_release_name_override",
            "stdhttp_release_name_store",
            "stdhttp_declared_app",
            "stdhttp_declared_guard",
            "stdhttp_method_call_join",
            "stdhttp_dispatch_branch",
        ],
    },
    Entry {
        name: Name::RouteTableLookupBinding.word(),
        module: "stdhttp/route_table_lookup_binding.rs",
        step: |g| listed(g, route_table_lookup_binding::make, L_ROUTE_TABLE_LOOKUP_BINDING, &["stdhttp.route_table_lookup_binding"]),
        reads: &["outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "stdhttp_handler_class",
            "stdhttp_command_method",
            "stdhttp_release_name_override",
            "stdhttp_release_name_store",
            "stdhttp_declared_app",
            "stdhttp_declared_guard",
            "stdhttp_method_call_join",
            "stdhttp_dispatch_branch",
        ],
    },
    Entry {
        name: Name::ResponseWrite.word(),
        module: "stdhttp/response_write.rs",
        step: |g| listed(g, response_write::make, L_RESPONSE_WRITE, &["stdhttp.response_write"]),
        reads: &["outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "stdhttp_handler_class",
            "stdhttp_command_method",
            "stdhttp_release_name_override",
            "stdhttp_release_name_store",
            "stdhttp_declared_app",
            "stdhttp_declared_guard",
            "stdhttp_method_call_join",
            "stdhttp_dispatch_branch",
        ],
    },
    Entry {
        name: Name::PreGuardHelper.word(),
        module: "stdhttp/pre_guard_helper.rs",
        step: |g| listed(g, pre_guard_helper::make, L_PRE_GUARD_HELPER, &["stdhttp.pre_guard_helper"]),
        reads: &["outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "stdhttp_handler_class",
            "stdhttp_command_method",
            "stdhttp_release_name_override",
            "stdhttp_release_name_store",
            "stdhttp_declared_app",
            "stdhttp_declared_guard",
            "stdhttp_declared_public_route",
            "stdhttp_method_call_join",
            "stdhttp_dispatch_branch",
            "stdhttp_route_table_lookup_binding",
            "stdhttp_response_write",
        ],
    },
    Entry {
        name: Name::PreGuardStatement.word(),
        module: "stdhttp/pre_guard_statement.rs",
        step: |g| listed(g, pre_guard_statement::make, L_PRE_GUARD_STATEMENT, &["stdhttp.pre_guard_statement"]),
        reads: &[
            "outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "conditional",
            "stdhttp_handler_class",
            "stdhttp_command_method",
            "stdhttp_release_name_override",
            "stdhttp_release_name_store",
            "stdhttp_declared_app",
            "stdhttp_declared_guard",
            "stdhttp_declared_public_route",
            "stdhttp_method_call_join",
            "stdhttp_dispatch_branch",
            "stdhttp_route_table_lookup_binding",
            "stdhttp_response_write",
            "stdhttp_pre_guard_helper",
        ],
    },
    Entry {
        name: Name::SelectedPair.word(),
        module: "stdhttp/selected_pair.rs",
        step: |g| listed(g, selected_pair::make, L_SELECTED_PAIR, &["stdhttp.selected_pair"]),
        reads: &["outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "stdhttp_handler_class",
            "stdhttp_command_method",
            "stdhttp_release_name_override",
            "stdhttp_release_name_store",
            "stdhttp_declared_app",
            "stdhttp_declared_guard",
            "stdhttp_method_call_join",
            "stdhttp_dispatch_branch",
            "stdhttp_dispatch_branch_literal",
        ],
    },
    Entry {
        name: Name::CallEnclosure.word(),
        module: "stdhttp/call_enclosure.rs",
        step: |g| listed(g, call_enclosure::make, L_CALL_ENCLOSURE, &["stdhttp.call_enclosure"]),
        reads: &["outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "stdhttp_handler_class",
            "stdhttp_command_method",
            "stdhttp_release_name_override",
            "stdhttp_release_name_store",
            "stdhttp_declared_app",
            "stdhttp_declared_guard",
            "stdhttp_method_call_join",
            "stdhttp_dispatch_branch",
            "stdhttp_response_write",
            "stdhttp_pre_guard_helper",
            "stdhttp_pre_guard_statement",
        ],
    },
    Entry {
        name: Name::BranchAnswerPath.word(),
        module: "stdhttp/branch_answer_path.rs",
        step: |g| listed(g, branch_answer_path::make, L_BRANCH_ANSWER_PATH, &["stdhttp.branch_answer_path"]),
        reads: &["outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "stdhttp_handler_class",
            "stdhttp_command_method",
            "stdhttp_release_name_override",
            "stdhttp_release_name_store",
            "stdhttp_declared_app",
            "stdhttp_declared_guard",
            "stdhttp_method_call_join",
            "stdhttp_dispatch_branch",
            "stdhttp_response_write",
            "stdhttp_pre_guard_helper",
            "stdhttp_pre_guard_statement",
        ],
    },
    Entry {
        name: Name::GuardCallReach.word(),
        module: "stdhttp/guard_call_reach.rs",
        step: |g| listed(g, guard_call_reach::make, L_GUARD_CALL_REACH, &["stdhttp.guard_call_reach"]),
        reads: &["outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "stdhttp_handler_class",
            "stdhttp_command_method",
            "stdhttp_release_name_override",
            "stdhttp_release_name_store",
            "stdhttp_declared_app",
            "stdhttp_declared_guard",
            "stdhttp_declared_public_route",
            "stdhttp_method_call_join",
            "stdhttp_dispatch_branch",
            "stdhttp_route_table_lookup_binding",
            "stdhttp_response_write",
            "stdhttp_pre_guard_helper",
            "stdhttp_pre_guard_statement",
            "stdhttp_selected_pair",
            "stdhttp_branch_answer_path",
        ],
    },
    Entry {
        name: Name::PreGuardStatementCount.word(),
        module: "stdhttp/pre_guard_statement_count.rs",
        step: |g| listed(g, pre_guard_statement_count::make, L_PRE_GUARD_STATEMENT_COUNT, &["stdhttp.pre_guard_statement_count"]),
        reads: &["outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "stdhttp_handler_class",
            "stdhttp_command_method",
            "stdhttp_release_name_override",
            "stdhttp_release_name_store",
            "stdhttp_declared_app",
            "stdhttp_declared_guard",
            "stdhttp_method_call_join",
            "stdhttp_dispatch_branch",
            "stdhttp_pre_guard_statement",
        ],
    },
    Entry {
        name: Name::ExemptBranchCount.word(),
        module: "stdhttp/exempt_branch_count.rs",
        step: |g| listed(g, exempt_branch_count::make, L_EXEMPT_BRANCH_COUNT, &["stdhttp.exempt_branch_count"]),
        reads: &["outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "stdhttp_handler_class",
            "stdhttp_command_method",
            "stdhttp_release_name_override",
            "stdhttp_release_name_store",
            "stdhttp_declared_app",
            "stdhttp_declared_guard",
            "stdhttp_method_call_join",
            "stdhttp_dispatch_branch",
            "stdhttp_branch_answer_path",
        ],
    },
    Entry {
        name: Name::GuardCallCount.word(),
        module: "stdhttp/guard_call_count.rs",
        step: |g| listed(g, guard_call_count::make, L_GUARD_CALL_COUNT, &["stdhttp.guard_call_count"]),
        reads: &["outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "stdhttp_handler_class",
            "stdhttp_command_method",
            "stdhttp_release_name_override",
            "stdhttp_release_name_store",
            "stdhttp_declared_app",
            "stdhttp_declared_guard",
            "stdhttp_method_call_join",
            "stdhttp_dispatch_branch",
            "stdhttp_response_write",
            "stdhttp_pre_guard_helper",
        ],
    },
    Entry {
        name: Name::DispatcherErrorCallAndRaiseCount.word(),
        module: "stdhttp/dispatcher_error_call_and_raise_count.rs",
        step: |g| listed(g, dispatcher_error_call_and_raise_count::make, L_DISPATCHER_ERROR_CALL_AND_RAISE_COUNT, &["stdhttp.dispatcher_error_call_and_raise_count"]),
        reads: &["outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "stdhttp_handler_class",
            "stdhttp_command_method",
            "stdhttp_release_name_override",
            "stdhttp_release_name_store",
            "stdhttp_declared_app",
            "stdhttp_declared_guard",
            "stdhttp_method_call_join",
            "stdhttp_dispatch_branch",
            "stdhttp_response_write",
        ],
    },
    Entry {
        name: Name::DispatcherRepositoryCallCount.word(),
        module: "stdhttp/dispatcher_repository_call_count.rs",
        step: |g| listed(g, dispatcher_repository_call_count::make, L_DISPATCHER_REPOSITORY_CALL_COUNT, &["stdhttp.dispatcher_repository_call_count"]),
        reads: &["outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "stdhttp_handler_class",
            "stdhttp_command_method",
            "stdhttp_release_name_override",
            "stdhttp_release_name_store",
            "stdhttp_declared_app",
            "stdhttp_declared_guard",
            "stdhttp_method_call_join",
            "stdhttp_dispatch_branch",
            "stdhttp_response_write",
            "stdhttp_pre_guard_helper",
        ],
    },
    Entry {
        name: Name::InN1M.word(),
        module: "stdhttp/in_n1_m.rs",
        step: in_n1_m::make,
        reads: &[
            "scopes",
            "census",
            "stdhttp_handler_class",
            "stdhttp_command_method",
            "stdhttp_declared_app",
            "stdhttp_counts",
        ],
    },
    Entry {
        name: Name::InN1H.word(),
        module: "stdhttp/in_n1_h.rs",
        step: in_n1_h::make,
        reads: &[
            "control",
            "stdhttp_handler_class",
            "stdhttp_request_path_override",
            "stdhttp_declared_app",
        ],
    },
    Entry {
        name: Name::InN0F.word(),
        module: "stdhttp/in_n0_f.rs",
        step: in_n0_f::make,
        reads: &[
            "scopes",
            "bindings_source",
            "bindings_second_run",
            "resolve",
            "stdhttp_declared_app",
            "stdhttp_server_construction",
            "stdhttp_counts",
        ],
    },
    Entry {
        name: Name::InN0S.word(),
        module: "stdhttp/in_n0_s.rs",
        step: in_n0_s::make,
        reads: &[
            "outcome",
            "stdhttp_handler_class",
            "stdhttp_release_name_override",
            "stdhttp_declared_app",
        ],
    },
    Entry {
        name: Name::InN4.word(),
        module: "stdhttp/in_n4.rs",
        step: in_n4::make,
        reads: &[
            "scopes",
            "census",
            "stdhttp_declared_guard",
            "stdhttp_guard_shape",
            "stdhttp_guard_statement_count",
        ],
    },
    Entry {
        name: Name::InN2B.word(),
        module: "stdhttp/in_n2_b.rs",
        step: in_n2_b::make,
        reads: &[
            "stdhttp_declared_app",
            "stdhttp_dispatch_branch",
            "stdhttp_pre_guard_statement_count",
            "stdhttp_branch_answer_path",
        ],
    },
    Entry {
        name: Name::InN3B.word(),
        module: "stdhttp/in_n3_b.rs",
        step: in_n3_b::make,
        reads: &[
            "stdhttp_declared_app",
            "stdhttp_dispatch_branch",
            "stdhttp_exempt_branch_count",
            "stdhttp_branch_answer_path",
        ],
    },
    Entry {
        name: Name::InN3P.word(),
        module: "stdhttp/in_n3_p.rs",
        step: in_n3_p::make,
        reads: &[
            "stdhttp_declared_app",
            "stdhttp_declared_public_route",
            "stdhttp_dispatch_branch",
            "stdhttp_selected_pair",
            "stdhttp_exempt_branch_count",
            "stdhttp_branch_answer_path",
        ],
    },
    Entry {
        name: Name::InN2S.word(),
        module: "stdhttp/in_n2_s.rs",
        step: in_n2_s::make,
        reads: &[
            "scopes",
            "shape",
            "stdhttp_declared_app",
            "stdhttp_method_call_join",
            "stdhttp_dispatch_branch",
            "stdhttp_response_write",
            "stdhttp_pre_guard_statement",
            "stdhttp_pre_guard_statement_count",
            "stdhttp_pre_guard_helper",
            "stdhttp_branch_answer_path",
        ],
    },
    Entry {
        name: Name::InN2G.word(),
        module: "stdhttp/in_n2_g.rs",
        step: in_n2_g::make,
        reads: &[
            "scopes",
            "census",
            "stdhttp_handler_class",
            "stdhttp_declared_app",
            "stdhttp_declared_guard",
            "stdhttp_method_call_join",
            "stdhttp_call_enclosure",
            "stdhttp_guard_call_count",
            "stdhttp_dispatcher_error_call_and_raise_count",
            "stdhttp_dispatcher_repository_call_count",
            "stdhttp_guard_call_reach",
        ],
    },
    Entry {
        name: Name::InN5.word(),
        module: "stdhttp/in_n5.rs",
        step: in_n5::make,
        reads: &[
            "outcome",
            "stdhttp_handler_class",
            "stdhttp_command_method",
            "stdhttp_request_path_override",
            "stdhttp_command_attribute_store",
            "stdhttp_release_name_override",
            "stdhttp_server_construction",
            "stdhttp_declared_app",
            "stdhttp_declared_public_route",
            "stdhttp_declared_guard",
            "stdhttp_declared_carrier",
            "stdhttp_counts",
            "stdhttp_method_call_join",
            "stdhttp_header_read",
            "stdhttp_guard_shape",
            "stdhttp_guard_statement_count",
            "stdhttp_dispatch_branch",
            "stdhttp_dispatch_branch_literal",
            "stdhttp_response_write",
            "stdhttp_pre_guard_helper",
            "stdhttp_pre_guard_statement",
            "stdhttp_selected_pair",
            "stdhttp_call_enclosure",
            "stdhttp_branch_answer_path",
            "stdhttp_guard_call_reach",
            "stdhttp_pre_guard_statement_count",
            "stdhttp_exempt_branch_count",
            "stdhttp_guard_call_count",
            "stdhttp_dispatcher_error_call_and_raise_count",
            "stdhttp_dispatcher_repository_call_count",
        ],
    },
    Entry {
        name: Name::SelectedEntry.word(),
        module: "stdhttp/selected_entry.rs",
        step: selected_entry::make,
        reads: &["modules", "outcome", "bindings_source", "bindings_second_run", "resolve", "shape", "dynamic_spelling"],
    },
];

/// The release's tables' file, as it is handed among the Python half's pinned tables.
pub const RELEASE_TABLES: &str = "RELEASE-TABLES.json";

/// The gap kind's operand the driver gives and a step does not return.
const INDEX: &str = "index";

/// The profile's input, or a stop where the driver hands another stage's.
pub(super) fn input<'a>(given: &'a Handed) -> Result<&'a PyInput, Stop> {
    match given.input {
        Input::Py(p) => Ok(p),
        Input::Pd(_) => Err(Stop),
        Input::My(_) => Err(Stop),
        Input::Po(_) => Err(Stop),
        Input::Ho(_) => Err(Stop),
        Input::Js(_) | Input::Express { .. } => Err(Stop),
    }
}

/// The declaration's members, its bytes one JSON object with no key twice. The entry has held the same bytes to be
/// one object by the same reader before any maker runs, so bytes that are not one is a fault of ours: the plain stop.
pub(super) fn declaration(p: &PyInput) -> Result<Vec<(String, Value)>, Stop> {
    match json::parse_unique(&p.declaration) {
        Ok(Value::Obj(m)) => Ok(m),
        _ => Err(Stop),
    }
}

/// The entries of one list member of the declaration, each with its index; none where the member is absent or no
/// list. Entries that are no object are left out (the trunk's check accepted the declaration).
pub(super) fn entries<'a>(decl: &'a [(String, Value)], key: &str) -> Vec<(usize, &'a [(String, Value)])> {
    match json::get(decl, key) {
        Some(Value::Arr(a)) => a
            .iter()
            .enumerate()
            .filter_map(|(i, v)| match v {
                Value::Obj(m) => Some((i, m.as_slice())),
                _ => None,
            })
            .collect(),
        _ => Vec::new(),
    }
}

/// The construct of a declared kind withheld whole because its list member is present and not read.
pub(super) const MEMBER_NOT_READ: &str = "stdhttp.declaration_member_not_read";
/// The construct of a declared kind withheld whole because its list member is absent.
pub(super) const MEMBER_NOT_GIVEN: &str = "stdhttp.declaration_member_not_given";

/// What a declared kind reads at one member of an entry: a text; a text or null (absent reads as null); or a text
/// that is one of a closed list of words.
pub(super) enum Want {
    Text,
    TextOrNull,
    Word(&'static [&'static str]),
}

/// How one list member of the declaration reads for a declared kind.
pub(super) enum Member<'a> {
    /// A list whose every entry is an object holding every member the kind reads in its type: the entries, each
    /// with its index (an empty list is read and has none).
    Read(Vec<(usize, &'a [(String, Value)])>),
    /// Present and no list (null among them); or an entry no object; or an entry's member absent or not of its type
    /// (a key in another letter case is absent); or a closed word not of the list.
    NotRead,
    /// The member absent.
    NotGiven,
}

/// One list member of the declaration read whole for a kind that reads, at each entry, the members `wants` names.
pub(super) fn list_member<'a>(decl: &'a [(String, Value)], key: &str, wants: &[(&str, Want)]) -> Member<'a> {
    let Some(v) = json::get(decl, key) else { return Member::NotGiven };
    let Value::Arr(a) = v else { return Member::NotRead };
    let mut out = Vec::with_capacity(a.len());
    for (i, e) in a.iter().enumerate() {
        let Value::Obj(m) = e else { return Member::NotRead };
        for (k, want) in wants {
            let ok = match (want, json::get(m, k)) {
                (Want::Text, Some(Value::Str(_))) => true,
                (Want::TextOrNull, None | Some(Value::Null) | Some(Value::Str(_))) => true,
                (Want::Word(words), Some(Value::Str(s))) => words.contains(&s.as_str()),
                _ => false,
            };
            if !ok {
                return Member::NotRead;
            }
        }
        out.push((i, m.as_slice()));
    }
    Member::Read(out)
}

/// A text member of a declaration entry.
pub(super) fn text<'a>(m: &'a [(String, Value)], key: &str) -> Option<&'a str> {
    json::get(m, key).and_then(Value::as_str)
}

/// A text member as a value: its text, or null where it is absent or no text.
pub(super) fn text_or_null(m: &[(String, Value)], key: &str) -> Value {
    text(m, key).map_or(Value::Null, |s| Value::Str(s.to_string()))
}

/// The release's tables this group reads, by name: each a set of names (T-CLASSES and T-SERVERS by qualified class
/// name), and the do_ methods of each T-CLASSES class.
pub(super) struct Release {
    pub classes: BTreeSet<String>,
    pub servers: BTreeSet<String>,
    /// The modules T-SERVERS's rows live in: each row's qualified class name less its last part.
    pub server_modules: BTreeSet<String>,
    /// For each T-SERVERS class: the parameter its own signature takes the handler class by (name and position,
    /// self not counted), from the row's `handler_parameter` member where the row carries one; None where it does not.
    pub server_params: BTreeMap<String, Option<(String, i64)>>,
    pub hooks: BTreeSet<String>,
    pub handler_names: BTreeSet<String>,
    pub server_hooks: BTreeSet<String>,
    /// For each T-CLASSES class: its do_ methods (command, decorators, defined_by), in the table's order.
    pub do_methods: BTreeMap<String, Vec<(String, i64, String)>>,
}

/// The release's tables, from the one pinned table handed by its file's name. A stop where it is not handed or not
/// of its form: the entry hands it, and the maker cannot read its kinds without it.
pub(super) fn release(p: &PyInput) -> Result<Release, Stop> {
    let bytes = p.tables.get(RELEASE_TABLES).ok_or(Stop)?;
    let doc = json::parse_unique(bytes).map_err(|_| Stop)?;
    let tables = doc.get("tables").ok_or(Stop)?;
    let rows = |name: &str| -> Result<Vec<&Value>, Stop> {
        match tables.get(name).and_then(|t| t.get("rows")) {
            Some(Value::Arr(a)) => Ok(a.iter().collect()),
            _ => Err(Stop),
        }
    };
    let names = |name: &str, key: &str| -> Result<BTreeSet<String>, Stop> {
        rows(name)?.iter().map(|r| r.get(key).and_then(Value::as_str).map(str::to_string).ok_or(Stop)).collect()
    };
    // a T-CLASSES class or row of the paper is a row of in_table_as handler_class; a chain_class row is read for its
    // chain columns only, and no kind of this group reads those
    let handler_rows: Vec<&Value> = rows("T-CLASSES")?
        .into_iter()
        .filter(|r| r.get("in_table_as").and_then(Value::as_str) == Some("handler_class"))
        .collect();
    let mut classes = BTreeSet::new();
    let mut do_methods = BTreeMap::new();
    for r in handler_rows {
        let class = r.get("class_").and_then(Value::as_str).ok_or(Stop)?.to_string();
        let mut ms = Vec::new();
        if let Some(Value::Arr(a)) = r.get("do_methods") {
            for m in a {
                let command = m.get("command").and_then(Value::as_str).ok_or(Stop)?.to_string();
                let decorators = match m.get("decorators") {
                    Some(Value::Int(t)) => t.parse::<i64>().map_err(|_| Stop)?,
                    _ => return Err(Stop),
                };
                let by = m.get("defined_by").and_then(Value::as_str).ok_or(Stop)?.to_string();
                ms.push((command, decorators, by));
            }
        }
        classes.insert(class.clone());
        do_methods.insert(class, ms);
    }
    let servers = names("T-SERVERS", "class_")?;
    let server_modules = servers.iter().filter_map(|s| s.rsplit_once('.').map(|(m, _)| m.to_string())).collect();
    let mut server_params = BTreeMap::new();
    for r in rows("T-SERVERS")? {
        let class = r.get("class_").and_then(Value::as_str).ok_or(Stop)?.to_string();
        let param = match r.get("handler_parameter") {
            None => None,
            Some(h) => {
                let name = h.get("name").and_then(Value::as_str).ok_or(Stop)?.to_string();
                let position = match h.get("position") {
                    Some(Value::Int(t)) => t.parse::<i64>().map_err(|_| Stop)?,
                    _ => return Err(Stop),
                };
                Some((name, position))
            }
        };
        server_params.insert(class, param);
    }
    Ok(Release {
        classes,
        servers,
        server_modules,
        server_params,
        hooks: names("T-HOOKS", "name")?,
        handler_names: names("F9-HANDLER-NAMES", "name")?,
        server_hooks: names("T-SERVER-HOOKS", "name")?,
        do_methods,
    })
}

/// The facts made before a step, read by kind and by operand name through the checked list. Beside them, the indexes
/// a step's helpers read in place of a scan of a whole kind: each is made at its first use, once for the step's
/// facts, and answers what the scan it stands for answers, a stop where the scan meets one first (see `Scan`).
pub(super) struct Facts<'a> {
    pub kinds: &'a KindList,
    by_kind: BTreeMap<&'a str, Vec<&'a Made>>,
    made: &'a [Made],
    prepared: &'a [step::Prepared<'a>],
    ids: RefCell<BTreeMap<String, Rc<Scan<String>>>>,
    texts: RefCell<BTreeMap<(String, String), Rc<Scan<String>>>>,
    places: RefCell<BTreeMap<String, Rc<PlaceScan>>>,
    callees: OnceCell<Scan<String>>,
    not_read: RefCell<BTreeMap<String, Result<bool, Stop>>>,
    named_like: RefCell<Option<(BTreeSet<String>, Result<Vec<String>, Stop>)>>,
    aliases: RefCell<(BTreeSet<String>, BTreeMap<usize, Result<Option<bool>, Stop>>)>,
    accepted_files: OnceCell<Result<BTreeSet<String>, Stop>>,
    withheld_kinds: RefCell<BTreeMap<String, Result<(bool, BTreeSet<String>), Stop>>>,
}

/// A scan of one kind's facts in the order made, each fact giving a stop, a key or nothing, read as an index: for a
/// key, the place of the first fact that gives it; and the first stop met, with its place. A scan for a key ends at
/// whichever of the two comes first, so the index answers as the scan does.
pub(super) struct Scan<K> {
    first: BTreeMap<K, usize>,
    stop: Option<(usize, Stop)>,
}

impl<K: Ord> Scan<K> {
    fn new() -> Scan<K> {
        Scan { first: BTreeMap::new(), stop: None }
    }

    /// The scan over the keys each fact gives, in order; it ends at the first stop, since no key after it is read.
    fn of<T>(items: impl Iterator<Item = T>, key: impl Fn(T) -> Result<Option<K>, Stop>) -> Scan<K> {
        let mut scan = Scan::new();
        for (n, item) in items.enumerate() {
            match key(item) {
                Err(e) => {
                    scan.stop = Some((n, e));
                    break;
                }
                Ok(Some(k)) => {
                    scan.first.entry(k).or_insert(n);
                }
                Ok(None) => {}
            }
        }
        scan
    }

    /// The place of the first fact that gives the key, or the stop met before it.
    fn find<Q: Ord + ?Sized>(&self, key: &Q) -> Result<Option<usize>, Stop>
    where
        K: std::borrow::Borrow<Q>,
    {
        let found = self.first.get(key).copied();
        match &self.stop {
            Some((n, e)) if found.is_none_or(|f| *n < f) => Err(e.clone()),
            _ => Ok(found),
        }
    }
}

/// The scan `Facts::at` makes, by path and node: a stop on a fact's path stops every scan; a stop on its node stops
/// only a scan for that path, since a node is read only where the path is the one sought.
pub(super) struct PlaceScan {
    first: BTreeMap<(String, i64), usize>,
    path_stop: BTreeMap<String, (usize, Stop)>,
    stop: Option<(usize, Stop)>,
}

impl<'a> Facts<'a> {
    pub fn new(given: &'a Handed) -> Facts<'a> {
        let mut by_kind: BTreeMap<&str, Vec<&Made>> = BTreeMap::new();
        for f in given.made {
            by_kind.entry(f.kind.as_str()).or_default().push(f);
        }
        Facts {
            kinds: given.kinds,
            by_kind,
            made: given.made,
            prepared: given.prepared,
            ids: RefCell::new(BTreeMap::new()),
            texts: RefCell::new(BTreeMap::new()),
            places: RefCell::new(BTreeMap::new()),
            callees: OnceCell::new(),
            not_read: RefCell::new(BTreeMap::new()),
            named_like: RefCell::new(None),
            aliases: RefCell::new((BTreeSet::new(), BTreeMap::new())),
            accepted_files: OnceCell::new(),
            withheld_kinds: RefCell::new(BTreeMap::new()),
        }
    }

    /// The facts of one kind, in the order made.
    pub fn of(&self, kind: &str) -> &[&'a Made] {
        self.by_kind.get(kind).map_or(&[], Vec::as_slice)
    }

    /// The value of a fact's operand by its name; a stop where its kind does not declare it.
    pub fn v(&self, f: &'a Made, name: &str) -> Result<&'a Value, Stop> {
        if let Some(pos) = self.made.element_offset(f)
            && let Some(prep) = self.prepared.get(pos)
        {
            let i = prep.kind.names.iter().position(|n| *n == name).ok_or(Stop)?;
            return f.values.get(i).ok_or(Stop);
        }
        let names = operands(self.kinds, &f.kind).ok_or(Stop)?;
        let i = names.iter().position(|n| *n == name).ok_or(Stop)?;
        f.values.get(i).ok_or(Stop)
    }

    pub fn s(&self, f: &'a Made, name: &str) -> Result<Option<&'a str>, Stop> {
        Ok(self.v(f, name)?.as_str())
    }

    pub fn i(&self, f: &'a Made, name: &str) -> Result<Option<i64>, Stop> {
        Ok(match self.v(f, name)? {
            Value::Int(t) => t.parse::<i64>().ok(),
            _ => None,
        })
    }

    pub fn b(&self, f: &'a Made, name: &str) -> Result<Option<bool>, Stop> {
        Ok(match self.v(f, name)? {
            Value::Bool(b) => Some(*b),
            _ => None,
        })
    }

    /// The fact's id, by the one id function: its kind and its identity operands' values in declared order.
    pub fn id(&self, f: &Made) -> Result<String, Stop> {
        if let Some(pos) = self.made.element_offset(f)
            && let Some(prep) = self.prepared.get(pos)
            && let Some(id) = prep.id(f)?
        {
            return Ok(id.to_owned());
        }
        let decl = kind_decl(self.kinds, &f.kind).ok_or(Stop)?;
        let names = operands(self.kinds, &f.kind).ok_or(Stop)?;
        let mut identity = Vec::new();
        for o in decl.operands.iter().filter(|o| o.sort == Sort::Identity) {
            let i = names.iter().position(|n| *n == o.name).ok_or(Stop)?;
            identity.push(f.values.get(i).cloned().ok_or(Stop)?);
        }
        step::fact_id(self.kinds, &f.kind, &identity)
    }

    /// The fact of a kind at a place (path, node).
    pub fn at(&self, kind: &str, path: &str, node: i64) -> Result<Option<&'a Made>, Stop> {
        for f in self.of(kind) {
            if self.s(f, "path")? == Some(path) && self.i(f, "node")? == Some(node) {
                return Ok(Some(f));
            }
        }
        Ok(None)
    }

    /// The fact of a kind with this id.
    pub fn by_id(&self, kind: &str, id: &str) -> Result<Option<&'a Made>, Stop> {
        for f in self.of(kind) {
            if self.id(f)? == id {
                return Ok(Some(f));
            }
        }
        Ok(None)
    }

    /// What `at` answers, by an index of the kind made once.
    pub fn at_indexed(&self, kind: &str, path: &str, node: i64) -> Result<Option<&'a Made>, Stop> {
        let scan = {
            let mut places = self.places.borrow_mut();
            match places.get(kind) {
                Some(s) => Rc::clone(s),
                None => {
                    let s = Rc::new(self.place_scan(kind));
                    places.insert(kind.to_string(), Rc::clone(&s));
                    s
                }
            }
        };
        let mut first: Option<(usize, Result<usize, Stop>)> = scan.first.get(&(path.to_string(), node)).map(|n| (*n, Ok(*n)));
        for (n, e) in [&scan.stop, &scan.path_stop.get(path).cloned()].into_iter().flatten() {
            if first.as_ref().is_none_or(|(f, _)| n < f) {
                first = Some((*n, Err(e.clone())));
            }
        }
        match first {
            None => Ok(None),
            Some((_, Ok(n))) => Ok(Some(self.of(kind)[n])),
            Some((_, Err(e))) => Err(e),
        }
    }

    fn place_scan(&self, kind: &str) -> PlaceScan {
        let mut scan = PlaceScan { first: BTreeMap::new(), path_stop: BTreeMap::new(), stop: None };
        for (n, f) in self.of(kind).iter().enumerate() {
            let path = match self.s(f, "path") {
                Err(e) => {
                    scan.stop = Some((n, e));
                    break;
                }
                Ok(None) => continue,
                Ok(Some(p)) => p,
            };
            if scan.path_stop.contains_key(path) {
                continue;
            }
            match self.i(f, "node") {
                Err(e) => {
                    scan.path_stop.insert(path.to_string(), (n, e));
                }
                Ok(Some(node)) => {
                    scan.first.entry((path.to_string(), node)).or_insert(n);
                }
                Ok(None) => {}
            }
        }
        scan
    }

    /// What `by_id` answers, by an index of the kind made once.
    pub fn by_id_indexed(&self, kind: &str, id: &str) -> Result<Option<&'a Made>, Stop> {
        let scan = {
            let mut ids = self.ids.borrow_mut();
            match ids.get(kind) {
                Some(s) => Rc::clone(s),
                None => {
                    let s = Rc::new(Scan::of(self.of(kind).iter(), |f| self.id(f).map(Some)));
                    ids.insert(kind.to_string(), Rc::clone(&s));
                    s
                }
            }
        };
        Ok(scan.find(id)?.map(|n| self.of(kind)[n]))
    }

    /// The first fact of a kind whose operand reads as this text, as a scan of the kind in the order made finds it
    /// (`for f in of(kind) { if s(f, name)? == Some(text) ... }`), by an index of the kind and operand made once.
    pub fn first_with(&self, kind: &str, name: &str, text: &str) -> Result<Option<&'a Made>, Stop> {
        let key = (kind.to_string(), name.to_string());
        let scan = {
            let mut texts = self.texts.borrow_mut();
            match texts.get(&key) {
                Some(s) => Rc::clone(s),
                None => {
                    let s = Rc::new(Scan::of(self.of(kind).iter(), |f| Ok(self.s(f, name)?.map(str::to_string))));
                    texts.insert(key, Rc::clone(&s));
                    s
                }
            }
        };
        Ok(scan.find(text)?.map(|n| self.of(kind)[n]))
    }

    /// The syn.reference that `callee_reference` finds for a call's node id, by an index made once: for each
    /// reference in order, the node its parent role names as the ancestor of a role `func`.
    fn callee_at(&self, node: &str) -> Result<Option<&'a Made>, Stop> {
        let scan = self.callees.get_or_init(|| {
            Scan::of(self.of("syn.reference").iter(), |r| {
                let Some(e) = self.s(r, "parent_role")? else { return Ok(None) };
                let Some(enc) = self.by_id_indexed("syn.enclosure", e)? else { return Ok(None) };
                if self.s(enc, "role")? != Some("func") {
                    return Ok(None);
                }
                Ok(self.s(enc, "ancestor")?.map(str::to_string))
            })
        });
        Ok(scan.find(node)?.map(|n| self.of("syn.reference")[n]))
    }

    /// Whether a fact is one of the step's own facts (so that its place may key a memo).
    fn holds(&self, f: &Made) -> bool {
        self.made.as_ptr_range().contains(&std::ptr::from_ref(f))
    }

    /// A path's answer of `server_construction::file_not_read`, asked once for the step's facts.
    pub fn not_read_memo(&self, path: &str, ask: impl FnOnce() -> Result<bool, Stop>) -> Result<bool, Stop> {
        if let Some(r) = self.not_read.borrow().get(path) {
            return r.clone();
        }
        let r = ask();
        self.not_read.borrow_mut().insert(path.to_string(), r.clone());
        r
    }

    /// The answer of `server_construction::named_like_release`, asked once for the step's facts and the release's
    /// modules: the modules it names, each once, in the release's order.
    pub fn named_like_memo(&self, modules: &BTreeSet<String>, ask: impl FnOnce() -> Result<Vec<String>, Stop>) -> Result<Vec<String>, Stop> {
        if let Some((m, r)) = self.named_like.borrow().as_ref()
            && m == modules
        {
            return r.clone();
        }
        let r = ask();
        *self.named_like.borrow_mut() = Some((modules.clone(), r.clone()));
        r
    }

    /// A binding site's answer of `server_construction::alias_read`, asked once for the step's facts and the
    /// release's modules, where the site is one of the step's own facts; asked each time where it is not.
    pub fn alias_memo(&self, modules: &BTreeSet<String>, bs: &Made, ask: impl FnOnce() -> Result<Option<bool>, Stop>) -> Result<Option<bool>, Stop> {
        if !self.holds(bs) {
            return ask();
        }
        let at = std::ptr::from_ref(bs) as usize;
        {
            let memo = self.aliases.borrow();
            if memo.0 == *modules
                && let Some(r) = memo.1.get(&at)
            {
                return r.clone();
            }
        }
        let r = ask();
        let mut memo = self.aliases.borrow_mut();
        if memo.0 != *modules {
            *memo = (modules.clone(), BTreeMap::new());
        }
        memo.1.insert(at, r.clone());
        r
    }
}

/// A kind's declaration in the checked list.
pub(super) fn kind_decl<'k>(kinds: &'k KindList, kind: &str) -> Option<&'k KindDecl> {
    kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == kind)
}

/// The gap kind this group writes: the one kind of the handed list that carries a construct operand (the syntax
/// file's); this profile's kinds file declares its constructs and no gap kind.
pub(super) fn gap_kind(kinds: &KindList) -> Result<&str, Stop> {
    let found: Vec<&KindDecl> = kinds
        .files
        .iter()
        .flat_map(|f| f.kinds.iter())
        .filter(|k| k.operands.iter().any(|o| o.construct_kind_operand.is_some() && o.construct_extent_operand.is_some()))
        .collect();
    match found.as_slice() {
        [one] => Ok(one.id.as_str()),
        _ => Err(Stop),
    }
}

/// The declared operands of a kind as a step returns them: for a gap kind every operand but `index`.
pub(super) fn operands<'k>(kinds: &'k KindList, kind: &str) -> Option<Vec<&'k str>> {
    let decl = kind_decl(kinds, kind)?;
    let is_gap = decl.operands.iter().any(|o| o.construct_kind_operand.is_some());
    Some(decl.operands.iter().map(|o| o.name.as_str()).filter(|n| !(is_gap && *n == INDEX)).collect())
}

/// A fact as this folder's makers write it before it is returned: its kind, its status and its operands' values by
/// name. `finish` puts them in the kind's declared order.
pub(super) struct Draft {
    pub kind: String,
    pub status: Status,
    pub values: Vec<(&'static str, Value)>,
}

impl Draft {
    pub fn known(kind: &str, values: Vec<(&'static str, Value)>) -> Draft {
        Draft { kind: kind.to_string(), status: Status::Known, values }
    }

    pub fn get(&self, name: &str) -> &Value {
        self.values.iter().find(|(n, _)| *n == name).map_or(&Value::Null, |(_, v)| v)
    }

    pub fn set(&mut self, name: &str, v: Value) {
        if let Some(slot) = self.values.iter_mut().find(|(n, _)| *n == name) {
            slot.1 = v;
        }
    }
}

/// The drafts in the shared form, their values in declared order; a stop where the checked list does not hold a
/// kind this code writes, or holds it with operands this code does not write.
/// Where a draft holds not as many values as its kind declares operands, the stop carries the kind and the two
/// counts (`Stop::counted`).
pub(super) fn finish(kinds: &KindList, drafts: Vec<Draft>) -> Returned {
    let mut out = Vec::with_capacity(drafts.len());
    for d in drafts {
        let names = operands(kinds, &d.kind).ok_or(Stop)?;
        if d.values.len() != names.len() {
            return Err(Stop::counted(&d.kind, d.values.len(), names.len()));
        }
        let mut values = Vec::with_capacity(names.len());
        for n in &names {
            let v = d.values.iter().find(|(k, _)| k == n).ok_or(Stop)?;
            values.push(v.1.clone());
        }
        out.push(Made { kind: d.kind, status: d.status, values });
    }
    Ok(out)
}

/// The id of a draft that is no gap, by the one id function.
pub(super) fn draft_id(kinds: &KindList, d: &Draft) -> Result<String, Stop> {
    let decl = kind_decl(kinds, &d.kind).ok_or(Stop)?;
    let identity: Vec<Value> =
        decl.operands.iter().filter(|o| o.sort == Sort::Identity).map(|o| d.get(&o.name).clone()).collect();
    step::fact_id(kinds, &d.kind, &identity)
}

/// The trunk's one rule for null: a fact a gap of extent fact withholds with no field keeps its identity, every
/// value operand null, its status not known with the gap's reason.
pub(super) fn not_known(kinds: &KindList, d: &mut Draft, reason: &str) -> Result<(), Stop> {
    let decl = kind_decl(kinds, &d.kind).ok_or(Stop)?;
    for o in decl.operands.iter().filter(|o| o.sort != Sort::Identity) {
        d.set(&o.name, Value::Null);
    }
    d.status = Status::Uncertain(Reason::parse(reason).ok_or(Stop)?);
    Ok(())
}

/// A place: path, node, line, col, end_line, end_col.
#[derive(Clone, Debug)]
pub(super) struct Place {
    pub path: Value,
    pub node: Value,
    pub line: Value,
    pub col: Value,
    pub end_line: Value,
    pub end_col: Value,
}

impl Place {
    /// The place of a fact that sits at a node.
    pub fn of(facts: &Facts, f: &Made) -> Result<Place, Stop> {
        Ok(Place {
            path: facts.v(f, "path")?.clone(),
            node: facts.v(f, "node")?.clone(),
            line: facts.v(f, "line")?.clone(),
            col: facts.v(f, "col")?.clone(),
            end_line: facts.v(f, "end_line")?.clone(),
            end_col: facts.v(f, "end_col")?.clone(),
        })
    }

    /// The place of a draft that sits at a node.
    pub fn of_draft(d: &Draft) -> Place {
        Place {
            path: d.get("path").clone(),
            node: d.get("node").clone(),
            line: d.get("line").clone(),
            col: d.get("col").clone(),
            end_line: d.get("end_line").clone(),
            end_col: d.get("end_col").clone(),
        }
    }

    /// No place: a gap on a declaration fact.
    pub fn none() -> Place {
        Place {
            path: Value::Null,
            node: Value::Null,
            line: Value::Null,
            col: Value::Null,
            end_line: Value::Null,
            end_col: Value::Null,
        }
    }

    /// The six place operands, first in a draft's values.
    pub fn values(&self) -> Vec<(&'static str, Value)> {
        vec![
            ("path", self.path.clone()),
            ("node", self.node.clone()),
            ("line", self.line.clone()),
            ("col", self.col.clone()),
            ("end_line", self.end_line.clone()),
            ("end_col", self.end_col.clone()),
        ]
    }
}

/// One gap of this group, at extent fact.
pub(super) struct GapOn<'a> {
    pub construct: &'a str,
    pub at: Place,
    pub withholds_kind: &'a str,
    pub withholds_path: Value,
    pub withholds_fact: String,
    pub withholds_field: Option<&'a str>,
    pub met_by: Option<(&'a str, String)>,
    pub reason: &'a str,
}

/// The gap's draft, in the gap kind's operands but `index`.
pub(super) fn gap(kinds: &KindList, g: GapOn) -> Result<Draft, Stop> {
    let mut values = g.at.values();
    values.extend([
        ("construct", Value::Str(g.construct.to_string())),
        ("withholds_kind", Value::Str(g.withholds_kind.to_string())),
        ("extent", Value::Str("fact".to_string())),
        ("withholds_path", g.withholds_path),
        ("withholds_scope", Value::Null),
        ("origin_scope", Value::Null),
        ("withholds_name", Value::Null),
        ("withholds_fact", Value::Str(g.withholds_fact)),
        ("withholds_field", g.withholds_field.map_or(Value::Null, |f| Value::Str(f.to_string()))),
        ("cap", Value::Null),
        ("met_by_kind", g.met_by.as_ref().map_or(Value::Null, |(k, _)| Value::Str(k.to_string()))),
        ("met_by", g.met_by.map_or(Value::Null, |(_, id)| Value::Str(id))),
        ("gap_reason", Value::Str(g.reason.to_string())),
        ("language", Value::Str("python".to_string())),
    ]);
    Ok(Draft::known(gap_kind(kinds)?, values))
}

/// One gap of this group at extent input: it withholds the listing of a kind of the input, no one fact, so its
/// withheld fact, field and path are null; its place a node, its ground the fact named.
pub(super) fn gap_of_input(
    kinds: &KindList,
    construct: &str,
    at: Place,
    withholds_kind: &str,
    met_by: (&str, String),
    reason: &str,
) -> Result<Draft, Stop> {
    let mut values = at.values();
    values.extend([
        ("construct", Value::Str(construct.to_string())),
        ("withholds_kind", Value::Str(withholds_kind.to_string())),
        ("extent", Value::Str("input".to_string())),
        ("withholds_path", Value::Null),
        ("withholds_scope", Value::Null),
        ("origin_scope", Value::Null),
        ("withholds_name", Value::Null),
        ("withholds_fact", Value::Null),
        ("withholds_field", Value::Null),
        ("cap", Value::Null),
        ("met_by_kind", Value::Str(met_by.0.to_string())),
        ("met_by", Value::Str(met_by.1)),
        ("gap_reason", Value::Str(reason.to_string())),
        ("language", Value::Str("python".to_string())),
    ]);
    Ok(Draft::known(gap_kind(kinds)?, values))
}

/// One gap of this group at extent input that withholds a kind whole and names no fact: no place, its withheld
/// path, scope, name, fact and field null, and no fact meets it.
pub(super) fn gap_of_input_kind(kinds: &KindList, construct: &str, withholds_kind: &str, reason: &str) -> Result<Draft, Stop> {
    let mut values = Place::none().values();
    values.extend([
        ("construct", Value::Str(construct.to_string())),
        ("withholds_kind", Value::Str(withholds_kind.to_string())),
        ("extent", Value::Str("input".to_string())),
        ("withholds_path", Value::Null),
        ("withholds_scope", Value::Null),
        ("origin_scope", Value::Null),
        ("withholds_name", Value::Null),
        ("withholds_fact", Value::Null),
        ("withholds_field", Value::Null),
        ("cap", Value::Null),
        ("met_by_kind", Value::Null),
        ("met_by", Value::Null),
        ("gap_reason", Value::Str(reason.to_string())),
        ("language", Value::Str("python".to_string())),
    ]);
    Ok(Draft::known(gap_kind(kinds)?, values))
}

/// The gaps of a construct already made, by the gap kind's operands.
pub(super) fn gaps_of<'a>(facts: &Facts<'a>, construct: &str) -> Result<Vec<&'a Made>, Stop> {
    let kind = gap_kind(facts.kinds)?;
    let mut out = Vec::new();
    for g in facts.of(kind) {
        if facts.s(g, "construct")? == Some(construct) {
            out.push(*g);
        }
    }
    Ok(out)
}

/// An int value.
pub(super) fn int(n: i64) -> Value {
    Value::Int(n.to_string())
}

/// A text value.
pub(super) fn str_v(s: &str) -> Value {
    Value::Str(s.to_string())
}

/// What a written base resolves to.
pub(super) enum Base<'a> {
    /// A class of the release (T-CLASSES or T-SERVERS), by its qualified name.
    Release(String),
    /// A module-level class of the read set: its syn.definition.
    Class(&'a Made),
    /// The builtin name `object`.
    Object,
    /// Any other base: not read.
    Unread,
}

/// Whether a class's syn.definition is module-level: its statement is in a module's body, or in the body of a
/// module-level `if` (any depth of `if`), never in a function or a class.
pub(super) fn module_level(facts: &Facts, def: &Made) -> Result<bool, Stop> {
    if facts.s(def, "definition_kind")? != Some("class") {
        return Ok(false);
    }
    let (path, node) = match (facts.s(def, "path")?, facts.i(def, "node")?) {
        (Some(p), Some(n)) => (p, n),
        _ => return Ok(false),
    };
    let mut st = match facts.at_indexed("syn.statement", path, node)? {
        Some(s) => s,
        None => return Ok(false),
    };
    let mut first = true;
    loop {
        if !matches!(facts.v(st, "owner_definition")?, Value::Null) {
            return Ok(false);
        }
        if !first && facts.s(st, "statement_class")? != Some("If") {
            return Ok(false);
        }
        first = false;
        match facts.s(st, "owner_statement")? {
            None => return Ok(true),
            Some(id) => match facts.by_id_indexed("syn.statement", id)? {
                Some(o) => st = o,
                None => return Ok(false),
            },
        }
    }
}

/// The binding site of a written name or dotted name at a node: the site of the reference written there, of the
/// root name. The half writes a reference's binding site with the reference's own identity, its path and node
/// (pysyn/resolve.rs, the step `resolve`), and writes no reference at the inner nodes of a chain
/// (pysyn/shape.rs, `reference`), so the site is the one at the node itself: no node beside it is read.
pub(super) fn site_of<'a>(facts: &Facts<'a>, path: &str, node: i64, root: &str, _parts: i64) -> Result<Option<&'a Made>, Stop> {
    if let Some(bs) = facts.at_indexed("syn.binding_site", path, node)? {
        if facts.s(bs, "name")? == Some(root) {
            return Ok(Some(bs));
        }
    }
    Ok(None)
}

/// Whether the trunk writes a syn.binding_site not known (under a gap of its own) for the written name or dotted name
/// at a node (F1's and F10's sentences: a binding site not known resolves to nothing and is not read): the site at
/// the node itself, as `site_of` reads it.
pub(super) fn site_not_known(facts: &Facts, path: &str, node: i64, _parts: i64) -> Result<bool, Stop> {
    if let Some(bs) = facts.at_indexed("syn.binding_site", path, node)? {
        if !matches!(bs.status, Status::Known) {
            return Ok(true);
        }
    }
    Ok(false)
}

/// The callee of a call as the trunk writes it: the syn.reference whose parent role (the syn.enclosure its
/// `parent_role` names) is the role `func` of the call's own node, the first such in the order made. No node beside
/// the call's is read. The references are read once for the step's facts, by an index of the node each is the
/// callee of (`Facts::callee_at`).
pub(super) fn callee_reference<'a>(facts: &Facts<'a>, call: &Made) -> Result<Option<&'a Made>, Stop> {
    let node = node_id(facts, facts.v(call, "path")?, facts.i(call, "node")?.ok_or(Stop)?)?;
    facts.callee_at(&node)
}

/// Whether a binding site the F10 inventory reads is not known, so that a construction may stand in the source and
/// not be seen (F10's and F-CNT's sentences): the callee of a call written as a name or a dotted name, or a written
/// base of a module-level class of the read set.
pub(super) fn inventory_site_not_known(facts: &Facts) -> Result<bool, Stop> {
    for c in facts.of("syn.call") {
        if !matches!(facts.s(c, "callee_form")?, Some("name") | Some("attribute_chain")) {
            continue;
        }
        // the callee's own reference, by its enclosure fact; none found, or not known: not told
        let Some(r) = callee_reference(facts, c)? else { return Ok(true) };
        if !matches!(r.status, Status::Known) {
            return Ok(true);
        }
        let path = facts.s(r, "path")?.ok_or(Stop)?;
        let n = facts.i(r, "node")?.ok_or(Stop)?;
        if site_not_known(facts, path, n, facts.i(r, "parts")?.unwrap_or(1))? {
            return Ok(true);
        }
    }
    for d in module_classes(facts)? {
        for b in written_bases(facts, &facts.id(d)?)? {
            if !matches!(facts.s(b, "form")?, Some("name") | Some("attribute_chain")) {
                continue;
            }
            let (Some(path), Some(n)) = (facts.s(b, "path")?, facts.i(b, "node")?) else { continue };
            if site_not_known(facts, path, n, facts.i(b, "parts")?.unwrap_or(1))? {
                return Ok(true);
            }
        }
    }
    Ok(false)
}

/// The qualified name a site of a dotted name gives: the qualified name of the root and the rest of the written
/// name after the root. The root's qualified name is the site's own `qualified`, save where the site's one binding
/// is of construct `import_dotted_head` (a plain import of a dotted module, which binds the module's first part):
/// there the site's `qualified` is the import's whole target, the site's `module`, and the name bound is that
/// target's first part, which is the root itself; so the root's qualified name is the root, and the name given is
/// the written name whole. Where that first part is not the root, none is given. A site naming no single binding,
/// or a binding not found, is read by the site's `qualified` as before.
pub(super) fn qualified(facts: &Facts, bs: &Made, dotted: &str, root: &str) -> Result<Option<String>, Stop> {
    if facts.s(bs, "target")? != Some("outside_input") {
        return Ok(None);
    }
    let Some(q) = facts.s(bs, "qualified")? else { return Ok(None) };
    let rest = &dotted[root.len().min(dotted.len())..];
    if let Some(s) = facts.s(bs, "site")?
        && let Some(b) = facts.by_id_indexed("syn.binding", s)?
    {
        if facts.s(b, "construct")? == Some("import_dotted_head") {
            let head = facts.s(bs, "module")?.unwrap_or(q).split('.').next().unwrap_or("");
            if head != root {
                return Ok(None);
            }
            return Ok(Some(format!("{root}{rest}")));
        }
    }
    Ok(Some(format!("{q}{rest}")))
}

/// The module-level class of the read set a binding site names: the syn.definition at the place of the site's
/// binding, where it is a module-level class.
pub(super) fn class_of_site<'a>(facts: &Facts<'a>, bs: &Made) -> Result<Option<&'a Made>, Stop> {
    if facts.s(bs, "target")? != Some("binding_in_input") {
        return Ok(None);
    }
    let site = match facts.s(bs, "site")? {
        Some(s) => s,
        None => return Ok(None),
    };
    let binding = match facts.by_id_indexed("syn.binding", site)? {
        Some(b) => b,
        None => return Ok(None),
    };
    let (p, n) = match (facts.s(binding, "path")?, facts.i(binding, "node")?) {
        (Some(p), Some(n)) => (p, n),
        _ => return Ok(None),
    };
    match facts.at_indexed("syn.definition", p, n)? {
        Some(d) if module_level(facts, d)? => Ok(Some(d)),
        _ => Ok(None),
    }
}

/// What a written base (a syn.class_base fact that is no keyword) resolves to.
pub(super) fn resolve_base<'a>(facts: &Facts<'a>, rel: &Release, base: &'a Made) -> Result<Base<'a>, Stop> {
    let form = facts.s(base, "form")?;
    if !matches!(form, Some("name") | Some("attribute_chain")) {
        return Ok(Base::Unread);
    }
    let (path, node) = match (facts.s(base, "path")?, facts.i(base, "node")?) {
        (Some(p), Some(n)) => (p, n),
        _ => return Ok(Base::Unread),
    };
    let dotted = facts.s(base, "dotted")?.unwrap_or("");
    let root = facts.s(base, "root")?.unwrap_or("");
    let parts = facts.i(base, "parts")?.unwrap_or(1);
    let bs = match site_of(facts, path, node, root, parts)? {
        Some(b) => b,
        None => return Ok(Base::Unread),
    };
    if let Some(q) = qualified(facts, bs, dotted, root)? {
        if rel.classes.contains(&q) || rel.servers.contains(&q) {
            return Ok(Base::Release(q));
        }
        return Ok(Base::Unread);
    }
    if form == Some("name") {
        if let Some(d) = class_of_site(facts, bs)? {
            return Ok(Base::Class(d));
        }
        if dotted == "object" && matches!(facts.s(bs, "target")?, Some("unbound") | Some("builtin_name")) {
            return Ok(Base::Object);
        }
    }
    Ok(Base::Unread)
}

/// The walk of a class's written bases, depth first in written order.
pub(super) struct Walk<'a> {
    /// The release class of the walk's set reached: the one of fewest steps, ties to the first met; with its steps.
    pub reached: Option<(String, i64)>,
    /// The class_base facts on the way that are not read.
    pub unread: Vec<&'a Made>,
    /// The module-level classes of the read set reached, each once, in the order met.
    pub read_bases: Vec<&'a Made>,
}

/// The syn.class_base facts of a class that are no keyword, by their index.
pub(super) fn written_bases<'a>(facts: &Facts<'a>, def_id: &str) -> Result<Vec<&'a Made>, Stop> {
    let mut out = Vec::new();
    for b in facts.of("syn.class_base") {
        if facts.s(b, "class")? == Some(def_id) && facts.b(b, "is_keyword")? != Some(true) {
            out.push((facts.i(b, "index")?.unwrap_or(0), *b));
        }
    }
    out.sort_by_key(|(i, _)| *i);
    Ok(out.into_iter().map(|(_, b)| b).collect())
}

/// The kinds the walk reads of a class it enters: its written bases, its definition and its statement.
const BASE_KINDS: &[&str] = &["syn.class_base", "syn.definition", "syn.statement"];

/// The walk from a class over its written bases to the release classes of `targets`.
pub(super) fn walk<'a>(facts: &Facts<'a>, rel: &Release, def: &'a Made, targets: &BTreeSet<String>) -> Result<Walk<'a>, Stop> {
    let mut w = Walk { reached: None, unread: Vec::new(), read_bases: Vec::new() };
    let mut met: Vec<(i64, String)> = Vec::new();
    let mut seen: BTreeSet<String> = BTreeSet::new();
    seen.insert(facts.id(def)?);
    walk_from(facts, rel, def, targets, 0, &mut w, &mut met, &mut seen)?;
    let mut best: Option<(i64, String)> = None;
    for (h, q) in met {
        if best.as_ref().is_none_or(|(bh, _)| h < *bh) {
            best = Some((h, q));
        }
    }
    w.reached = best.map(|(h, q)| (q, h));
    Ok(w)
}

#[allow(clippy::too_many_arguments)]
fn walk_from<'a>(
    facts: &Facts<'a>,
    rel: &Release,
    def: &'a Made,
    targets: &BTreeSet<String>,
    hops: i64,
    w: &mut Walk<'a>,
    met: &mut Vec<(i64, String)>,
    seen: &mut BTreeSet<String>,
) -> Result<(), Stop> {
    let id = facts.id(def)?;
    for b in written_bases(facts, &id)? {
        match resolve_base(facts, rel, b)? {
            Base::Release(q) => {
                if targets.contains(&q) {
                    met.push((hops + 1, q));
                }
            }
            // a class in a file not read whole for the bases' kinds is an unread base: the walk ends there
            Base::Class(d) if facts.s(d, "path")?.is_none_or(|p| not_read_whole(facts, p, BASE_KINDS).unwrap_or(true)) => {
                w.unread.push(b)
            }
            Base::Class(d) => {
                let did = facts.id(d)?;
                if seen.insert(did) {
                    w.read_bases.push(d);
                    walk_from(facts, rel, d, targets, hops + 1, w, met, seen)?;
                }
            }
            Base::Object => {}
            Base::Unread => w.unread.push(b),
        }
    }
    Ok(())
}

/// The module-level classes of the read set, in the order made.
pub(super) fn module_classes<'a>(facts: &Facts<'a>) -> Result<Vec<&'a Made>, Stop> {
    let mut out = Vec::new();
    for d in facts.of("syn.definition") {
        if module_level(facts, d)? {
            out.push(*d);
        }
    }
    Ok(out)
}

/// The module name of a path (pysyn.module_name's `module`).
pub(super) fn module_of<'a>(facts: &Facts<'a>, path: &str) -> Result<Option<&'a str>, Stop> {
    for m in facts.of("pysyn.module_name") {
        if facts.s(m, "path")? == Some(path) {
            return facts.s(m, "module");
        }
    }
    Ok(None)
}

/// The paths whose module name is `module`.
pub(super) fn paths_of_module<'a>(facts: &Facts<'a>, module: &str) -> Result<Vec<&'a str>, Stop> {
    let mut out = Vec::new();
    for m in facts.of("pysyn.module_name") {
        if facts.s(m, "module")? == Some(module) {
            if let Some(p) = facts.s(m, "path")? {
                out.push(p);
            }
        }
    }
    Ok(out)
}

/// The count of bindings of a name in a scope (syn.binding_count's `count`); none where no count is made.
/// The binding count's three answers: a number (a count found and known); not known (a count found and not known,
/// or no count found while the scope's file holds a binding not known, found by its path); no count is made (no
/// count found and no binding of that file not known). Only the last says the scope does not bind the name.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(super) enum BindingCount {
    Number(i64),
    NotKnown,
    NoneMade,
}

/// The construct of a private-form name (two leading underscores, not two trailing) written in a class body and
/// looked up by its written name: the language binds it under a name rewritten by the class it is written in, so a
/// lookup by the written name does not find what the source names.
pub(super) const PRIVATE_IN_CLASS: &str = "stdhttp.private_name_in_class";

/// Whether a written name is of the private form: two leading underscores and not two trailing.
pub(super) fn private_form(name: &str) -> bool {
    name.starts_with("__") && !name.ends_with("__")
}

/// Whether a scope is a class body's.
pub(super) fn scope_is_class(facts: &Facts, scope: &str) -> Result<bool, Stop> {
    Ok(match facts.by_id("syn.scope", scope)? {
        Some(s) => facts.s(s, "scope_kind")? == Some("class"),
        None => false,
    })
}

/// The binding count of `name` in `scope`, its status asked first: one of the three answers. A written private-form
/// name asked in a class scope is not known: its count stands under the rewritten name.
pub(super) fn binding_count_read(facts: &Facts, scope: &str, name: &str) -> Result<BindingCount, Stop> {
    if private_form(name) && scope_is_class(facts, scope)? {
        return Ok(BindingCount::NotKnown);
    }
    for c in facts.of("syn.binding_count") {
        if facts.s(c, "scope")? == Some(scope) && facts.s(c, "name")? == Some(name) {
            if !matches!(c.status, Status::Known) {
                return Ok(BindingCount::NotKnown);
            }
            return Ok(match facts.i(c, "count")? {
                Some(n) => BindingCount::Number(n),
                None => BindingCount::NotKnown,
            });
        }
    }
    let file = match facts.by_id("syn.scope", scope)? {
        Some(s) => facts.s(s, "path")?,
        None => None,
    };
    for b in facts.of("syn.binding") {
        if !matches!(b.status, Status::Known) && (file.is_none() || facts.s(b, "path")? == file) {
            return Ok(BindingCount::NotKnown);
        }
    }
    Ok(BindingCount::NoneMade)
}

/// The binding count of `name` in `scope` where it is a number (`binding_count_read`); none for the two other answers.
pub(super) fn binding_count(facts: &Facts, scope: &str, name: &str) -> Result<Option<i64>, Stop> {
    if let BindingCount::Number(n) = binding_count_read(facts, scope, name)? {
        return Ok(Some(n));
    }
    Ok(None)
}

/// The definitions of a kind and name bound in a scope.
pub(super) fn defs_in<'a>(facts: &Facts<'a>, scope: &str, name: &str, kinds: &[&str]) -> Result<Vec<&'a Made>, Stop> {
    let mut out = Vec::new();
    for d in facts.of("syn.definition") {
        if facts.s(d, "bound_in")? == Some(scope)
            && facts.s(d, "name")? == Some(name)
            && facts.s(d, "definition_kind")?.is_some_and(|k| kinds.contains(&k))
        {
            out.push(*d);
        }
    }
    Ok(out)
}

/// The declared class of an app object of kind `app`: the syn.definition of the module-level class `name` in the
/// file whose module name is `module`, bound once at module level; none otherwise.
pub(super) fn declared_class<'a>(facts: &Facts<'a>, module: &str, name: &str) -> Result<Option<&'a Made>, Stop> {
    let mut found = Vec::new();
    for p in paths_of_module(facts, module)? {
        for d in module_classes(facts)? {
            if facts.s(d, "path")? == Some(p) && facts.s(d, "name")? == Some(name) {
                found.push(d);
            }
        }
    }
    match found.as_slice() {
        [one] => {
            let scope = facts.s(one, "bound_in")?.ok_or(Stop)?;
            if binding_count(facts, scope, name)? == Some(1) { Ok(Some(one)) } else { Ok(None) }
        }
        _ => Ok(None),
    }
}

/// The declared classes of the declaration's app objects of kind `app`, each with its entry's index; the class none
/// where it is absent.
pub(super) fn declared_classes<'a>(facts: &Facts<'a>, p: &PyInput) -> Result<Vec<(usize, Option<&'a Made>)>, Stop> {
    let decl = declaration(p)?;
    let mut out = Vec::new();
    for (i, e) in entries(&decl, "app_objects") {
        if text(e, "kind") != Some("app") {
            continue;
        }
        let (Some(m), Some(n)) = (text(e, "module"), text(e, "name")) else { continue };
        out.push((i, declared_class(facts, m, n)?));
    }
    Ok(out)
}

/// The module-level class statements a declared app object of kind `app` names (its `name` in a file of its
/// `module`) where the class is not known only because the trunk writes no known count of the name's bindings in
/// the scope it is bound in (a scope whose bindings are withheld): a class written and not resolved is not "no
/// class", so F1 is written at each such class statement (F1's sentence, as for a name bound more than once).
fn declared_count_withheld(facts: &Facts, p: &PyInput) -> Result<Vec<String>, Stop> {
    let decl = declaration(p)?;
    let mut out = Vec::new();
    for (_, e) in entries(&decl, "app_objects") {
        if text(e, "kind") != Some("app") {
            continue;
        }
        let (Some(m), Some(n)) = (text(e, "module"), text(e, "name")) else { continue };
        if declared_class(facts, m, n)?.is_some() {
            continue;
        }
        for path in paths_of_module(facts, m)? {
            for d in module_classes(facts)? {
                if facts.s(d, "path")? != Some(path) || facts.s(d, "name")? != Some(n) {
                    continue;
                }
                let scope = facts.s(d, "bound_in")?.ok_or(Stop)?;
                if binding_count(facts, scope, n)?.is_none() {
                    out.push(facts.id(d)?);
                }
            }
        }
    }
    Ok(out)
}

/// The handler classes: each module-level class whose written bases reach T-CLASSES, and each declared class
/// whatever its bases reach; with its walk to T-CLASSES. In the order made, each once.
pub(super) fn handler_classes<'a>(facts: &Facts<'a>, p: &PyInput, rel: &Release) -> Result<Vec<(&'a Made, Walk<'a>)>, Stop> {
    let mut declared: Vec<String> =
        declared_classes(facts, p)?.into_iter().filter_map(|(_, d)| d).map(|d| facts.id(d)).collect::<Result<_, _>>()?;
    declared.extend(declared_count_withheld(facts, p)?);
    let mut out = Vec::new();
    for d in module_classes(facts)? {
        let w = walk(facts, rel, d, &rel.classes)?;
        if w.reached.is_some() || declared.contains(&facts.id(d)?) {
            out.push((d, w));
        }
    }
    Ok(out)
}

/// The handler classes whose F1 is written: those in a file with a module name.
pub(super) fn written_handler_classes<'a>(facts: &Facts<'a>, p: &PyInput, rel: &Release) -> Result<Vec<(&'a Made, Walk<'a>)>, Stop> {
    let mut out = Vec::new();
    for (d, w) in handler_classes(facts, p, rel)? {
        let path = facts.s(d, "path")?.ok_or(Stop)?;
        if module_of(facts, path)?.is_some() {
            out.push((d, w));
        }
    }
    Ok(out)
}

/// The syn.node id of a place.
pub(super) fn node_id(facts: &Facts, path: &Value, node: i64) -> Result<String, Stop> {
    step::fact_id(facts.kinds, "syn.node", &[path.clone(), int(node)])
}

/// The id of a handler_class fact at a class's place.
pub(super) fn handler_class_id(facts: &Facts, def: &Made) -> Result<String, Stop> {
    step::fact_id(facts.kinds, "stdhttp.handler_class", &[facts.v(def, "path")?.clone(), facts.v(def, "node")?.clone()])
}

/// The bindings of a scope, in the order made.
pub(super) fn bindings_in<'a>(facts: &Facts<'a>, scope: &str) -> Result<Vec<&'a Made>, Stop> {
    let mut out = Vec::new();
    for b in facts.of("syn.binding") {
        if facts.s(b, "scope")? == Some(scope) {
            out.push(*b);
        }
    }
    Ok(out)
}

/// The owner search's three answers for a name written on the dispatcher's class C: the F9 (owner handler) found on
/// C or a class C's written bases reach in the read set; none, every base on the way read; not told, an unread base
/// on the way (a base's binding site, its binding or its class not known, or a class in a file not read whole for
/// the bases' kinds) or an F9 fact not known.
#[derive(Clone, Copy, Debug)]
enum Owner<'a> {
    Found(&'a Made),
    None,
    NotTold,
}

/// THE OWNER SEARCH, shared by every reader of whose a written method is: up C's written bases in the read set, each
/// fact found by place or id asked its status first.
fn owner_of<'a>(facts: &Facts<'a>, d: &dispatch_branch::Disp, name: &str) -> Result<Owner<'a>, Stop> {
    let Some(c) = d.c else { return Ok(Owner::None) };
    let mut classes = vec![facts.id(c)?];
    if let Some(h) = &d.hc_id {
        classes.push(h.clone());
    }
    let mut stack = vec![c];
    let mut seen = vec![facts.id(c)?];
    let mut told = true;
    // the walk's own unread bases, as the handler class step writes them (a gap of stdhttp.base_unread on C's fact): a
    // base on the way with no binding site at its node, or whose site names no class of the read set and no release
    // class; the search below passes over such a base and cannot enter it, so the owner is not told
    if let Some(h) = &d.hc_id {
        for g in gaps_of(facts, "stdhttp.base_unread")? {
            if facts.s(g, "withholds_fact")? == Some(h.as_str()) {
                told = false;
            }
        }
        // no known handler-class fact with C's id (left out where C's file is not read whole, or not known): its base
        // gaps went with it, and nothing says C's bases were read, so the owner is not told
        if !facts.by_id("stdhttp.handler_class", h)?.is_some_and(|f| matches!(f.status, Status::Known)) {
            told = false;
        }
    }
    while let Some(k) = stack.pop() {
        for b in written_bases(facts, &facts.id(k)?)? {
            let (Some(bp), Some(bn)) = (facts.s(b, "path")?, facts.i(b, "node")?) else {
                told = false;
                continue;
            };
            let Some(bs) = facts.at("syn.binding_site", bp, bn)? else { continue };
            if !matches!(bs.status, Status::Known) {
                told = false;
                continue;
            }
            if facts.s(bs, "target")? == Some("binding_in_input")
                && let Some(site) = facts.s(bs, "site")?
                && facts.by_id("syn.binding", site)?.is_some_and(|x| !matches!(x.status, Status::Known))
            {
                told = false;
                continue;
            }
            if let Some(def) = class_of_site(facts, bs)? {
                if !matches!(def.status, Status::Known)
                    || facts.s(def, "path")?.is_none_or(|p| not_read_whole(facts, p, BASE_KINDS).unwrap_or(true))
                {
                    told = false;
                }
                let id = facts.id(def)?;
                if !seen.contains(&id) {
                    seen.push(id.clone());
                    classes.push(id);
                    stack.push(def);
                }
            }
        }
    }
    for hcid in seen.iter().skip(1) {
        if let Some(def) = facts.by_id("syn.definition", hcid)? {
            classes.push(handler_class_id(facts, def)?);
        }
    }
    for f in facts.of("stdhttp.release_name_override") {
        if !matches!(f.status, Status::Known) {
            told = false;
            continue;
        }
        if facts.s(f, "owner")? == Some("handler")
            && facts.s(f, "name")? == Some(name)
            && facts.s(f, "class")?.is_some_and(|k| classes.iter().any(|x| x == k))
        {
            return Ok(Owner::Found(*f));
        }
    }
    Ok(if told { Owner::None } else { Owner::NotTold })
}

/// The construct a step writes where a file is not read whole for a kind it lists: no fact of the step's kind from
/// that file and one gap of this construct at extent file, or, on a fact that stands, at extent fact.
pub(super) const LISTING_NOT_READ: &str = "stdhttp.listing_not_read_in_file";

/// The kinds whose facts a fact of the folder with no path names by its first identity operand: the definition,
/// call, scope, statement, branch or class it is made for.
const PLACING_KINDS: [&str; 6] = ["syn.definition", "syn.call", "syn.scope", "syn.statement", "stdhttp.dispatch_branch", "stdhttp.handler_class"];

/// The ids of the facts of `PLACING_KINDS`, each with the file it stands in (`file_of`).
pub(super) fn placing_index(facts: &Facts) -> Result<BTreeMap<String, Option<String>>, Stop> {
    let mut m = BTreeMap::new();
    for k in PLACING_KINDS {
        for x in facts.of(k) {
            m.insert(facts.id(x)?, file_of(facts, x)?.map(str::to_string));
        }
    }
    Ok(m)
}

/// The file a fact stands in, by `file_of`, or, for a kind with neither path nor scope, by the fact its first
/// identity operand names (`placing_index`, made once where first needed); none where nothing places it.
pub(super) fn placed_file(
    facts: &Facts,
    kinds: &KindList,
    f: &Made,
    idx: &mut Option<BTreeMap<String, Option<String>>>,
) -> Result<Option<String>, Stop> {
    let names = operands(kinds, &f.kind).ok_or(Stop)?;
    if names.contains(&"path") || names.contains(&"scope") {
        let v = |n: &str| names.iter().position(|x| *x == n).and_then(|i| f.values.get(i));
        if names.contains(&"path") {
            return Ok(v("path").and_then(Value::as_str).map(str::to_string));
        }
        let Some(sc) = v("scope").and_then(Value::as_str) else { return Ok(None) };
        return Ok(match facts.by_id("syn.scope", sc)? {
            Some(s) => facts.s(s, "path")?.map(str::to_string),
            None => None,
        });
    }
    let decl = kind_decl(kinds, &f.kind).ok_or(Stop)?;
    let Some(first) = decl.operands.iter().find(|o| o.sort == Sort::Identity) else { return Ok(None) };
    let Some(id) = names.iter().position(|x| *x == first.name).and_then(|i| f.values.get(i)).and_then(Value::as_str) else {
        return Ok(None);
    };
    if idx.is_none() {
        *idx = Some(placing_index(facts)?);
    }
    Ok(idx.as_ref().and_then(|m| m.get(id).cloned().flatten()))
}

/// The file a fact stands in, for the one test: its `path` where its kind declares one; else, where its kind declares a
/// `scope`, the path of that syn.scope fact; else none (the fact is placed in no file).
pub(super) fn file_of<'a>(facts: &Facts<'a>, f: &'a Made) -> Result<Option<&'a str>, Stop> {
    let names = operands(facts.kinds, &f.kind).ok_or(Stop)?;
    if names.contains(&"path") {
        return facts.s(f, "path");
    }
    if names.contains(&"scope") {
        if let Some(sc) = facts.s(f, "scope")?
            && let Some(s) = facts.by_id("syn.scope", sc)?
        {
            return facts.s(s, "path");
        }
    }
    Ok(None)
}

/// What the one test reads, made once for a step's call: the kinds withheld for every file of the input, the kinds
/// withheld for one file, and the files with a known file outcome of the accepted word.
pub(super) struct Withheld {
    every: BTreeSet<String>,
    in_file: BTreeSet<(String, String)>,
    accepted: BTreeSet<String>,
}

impl Withheld {
    /// THE ONE TEST's reading of the facts made before a step. A kind K is not read whole for a file F where:
    /// (a) a fact of K placed in F is not known; a fact not known placed in no file holds K for every file;
    /// (b) a gap withholds K, read by its extent and, with it, its place: input or global, every file wherever it
    /// was raised; file, the file its `withholds_path` names; module, every file of the module of that path;
    /// scope or name_in_scope, the file of the scope it names; surface or surface_name, that scope's file, else its
    /// `withholds_path`; fact, the file of the fact it withholds (a gap with no field, or with any field: every
    /// field is read as one the step tests). Where the placing operand is null or names nothing found, every file;
    /// (d) no known file outcome of the accepted word stands for F.
    /// A gap is never placed by its own path alone.
    pub fn new(facts: &Facts) -> Result<Withheld, Stop> {
        Withheld::for_kinds(facts, None)
    }

    /// As `new`, restricted to `want` when `Some` so per-step filtering scans only the kinds that step lists.
    pub fn for_kinds(facts: &Facts, want: Option<&[&str]>) -> Result<Withheld, Stop> {
        let mut w = Withheld { every: BTreeSet::new(), in_file: BTreeSet::new(), accepted: BTreeSet::new() };
        for o in facts.of("syn.file_outcome") {
            if matches!(o.status, Status::Known)
                && facts.s(o, "outcome")? == Some("accepted")
                && let Some(p) = facts.s(o, "path")?
            {
                w.accepted.insert(p.to_string());
            }
        }
        // (a) every fact not known, of every kind, by its file
        let mut idx = None;
        for (kind, list) in &facts.by_kind {
            if want.is_some_and(|ks| !ks.contains(kind)) {
                continue;
            }
            for f in list {
                if matches!(f.status, Status::Known) {
                    continue;
                }
                match placed_file(facts, facts.kinds, f, &mut idx)? {
                    Some(p) => w.in_file.insert((kind.to_string(), p.to_string())),
                    None => w.every.insert(kind.to_string()),
                };
            }
        }
        // (b) every gap, by its extent
        let gk = gap_kind(facts.kinds)?;
        let mut ids: BTreeMap<String, BTreeMap<String, &Made>> = BTreeMap::new();
        for g in facts.of(gk) {
            let Some(k) = facts.s(g, "withholds_kind")? else { continue };
            if want.is_some_and(|ks| !ks.contains(&k)) {
                continue;
            }
            let wpath = facts.s(g, "withholds_path")?;
            let mut files: Option<Vec<String>> = None;
            match facts.s(g, "extent")? {
                Some("input") | Some("global") => {}
                Some("file") => files = wpath.map(|p| vec![p.to_string()]),
                Some("module") => {
                    if let Some(p) = wpath
                        && let Some(m) = module_of(facts, p)?
                    {
                        files = Some(paths_of_module(facts, m)?.into_iter().map(str::to_string).collect());
                    }
                }
                Some("scope") | Some("name_in_scope") | Some("surface") | Some("surface_name") => {
                    let scope_file = match facts.s(g, "withholds_scope")? {
                        Some(sc) => match facts.by_id("syn.scope", sc)? {
                            Some(s) => facts.s(s, "path")?.map(str::to_string),
                            None => None,
                        },
                        None => None,
                    };
                    files = match scope_file {
                        Some(p) => Some(vec![p]),
                        None if matches!(facts.s(g, "extent")?, Some("surface") | Some("surface_name")) => {
                            wpath.map(|p| vec![p.to_string()])
                        }
                        None => None,
                    };
                }
                Some("fact") => {
                    if let Some(id) = facts.s(g, "withholds_fact")? {
                        if !ids.contains_key(k) {
                            let mut m = BTreeMap::new();
                            for f in facts.of(k) {
                                m.insert(facts.id(f)?, *f);
                            }
                            ids.insert(k.to_string(), m);
                        }
                        if let Some(f) = ids.get(k).and_then(|m| m.get(id)) {
                            files = placed_file(facts, facts.kinds, f, &mut idx)?.map(|p| vec![p]);
                        }
                    }
                }
                _ => {}
            }
            match files {
                Some(fs) => {
                    for p in fs {
                        w.in_file.insert((k.to_string(), p));
                    }
                }
                None => {
                    w.every.insert(k.to_string());
                }
            }
        }
        Ok(w)
    }

    /// Whether the file `path` is not read whole for one of `kinds`.
    pub fn any(&self, path: &str, kinds: &[&str]) -> bool {
        !self.accepted.contains(path)
            || kinds.iter().any(|k| self.every.contains(*k) || self.in_file.contains(&(k.to_string(), path.to_string())))
    }

    /// Whether one of `kinds` is withheld for every file of the input.
    pub fn everywhere(&self, kinds: &[&str]) -> bool {
        kinds.iter().any(|k| self.every.contains(*k))
    }
}

/// THE ONE TEST, asked once: whether the file `path` is not read whole for one of `kinds` (`Withheld::new`).
/// Cached per kind on `facts` so repeated calls inside one step's loops reuse the same per-kind sets.
pub(super) fn not_read_whole(facts: &Facts, path: &str, kinds: &[&str]) -> Result<bool, Stop> {
    let accepted = facts.accepted_files.get_or_init(|| {
        let mut acc = BTreeSet::new();
        for o in facts.of("syn.file_outcome") {
            if matches!(o.status, Status::Known)
                && facts.s(o, "outcome")? == Some("accepted")
                && let Some(p) = facts.s(o, "path")?
            {
                acc.insert(p.to_string());
            }
        }
        Ok(acc)
    });
    let acc = accepted.as_ref().map_err(|e| e.clone())?;
    if !acc.contains(path) {
        return Ok(true);
    }
    for &k in kinds {
        let hit = {
            let mut map = facts.withheld_kinds.borrow_mut();
            let entry = map.entry(k.to_string()).or_insert_with(|| {
                let w = Withheld::for_kinds(facts, Some(&[k]))?;
                let every = w.every.contains(k);
                let files = w.in_file.into_iter().filter_map(|(wk, wp)| (wk == k).then_some(wp)).collect();
                Ok((every, files))
            });
            match entry {
                Ok((every, files)) => *every || files.contains(path),
                Err(e) => return Err(e.clone()),
            }
        };
        if hit {
            return Ok(true);
        }
    }
    Ok(false)
}

/// The gap a step writes where the file `path` is not read whole for a kind it lists: this group's construct at
/// extent file, placed at the file alone (its node, line and column null), withholding the step's kind for that
/// file; no field, no fact, no scope, no name and nothing that meets it.
pub(super) fn gap_of_file(kinds: &KindList, path: &str, withholds_kind: &str) -> Result<Draft, Stop> {
    let mut values = Place::none().values();
    for (n, v) in values.iter_mut() {
        if *n == "path" {
            *v = str_v(path);
        }
    }
    values.extend([
        ("construct", str_v(LISTING_NOT_READ)),
        ("withholds_kind", str_v(withholds_kind)),
        ("extent", str_v("file")),
        ("withholds_path", str_v(path)),
        ("withholds_scope", Value::Null),
        ("origin_scope", Value::Null),
        ("withholds_name", Value::Null),
        ("withholds_fact", Value::Null),
        ("withholds_field", Value::Null),
        ("cap", Value::Null),
        ("met_by_kind", Value::Null),
        ("met_by", Value::Null),
        ("gap_reason", str_v("unread")),
        ("language", str_v("python")),
    ]);
    Ok(Draft::known(gap_kind(kinds)?, values))
}

/// A made fact's operand by its name, as a step returns it.
fn made_v<'m>(kinds: &KindList, f: &'m Made, name: &str) -> Option<&'m Value> {
    let names = operands(kinds, &f.kind)?;
    f.values.get(names.iter().position(|n| *n == name)?)
}

/// A step's facts with the one test laid over them. `make` is the step; `lists` the kinds its code lists by a test
/// on a value operand (the half's and the folder's own); `own` the kinds it makes that stand in a file. For each file
/// of the input not read whole for a listed kind, the step's facts of its own kinds that stand in that file are
/// left out, with the gaps of extent fact on them, and one gap of extent file is written for each own kind. A fact
/// of an own kind with no path stands in the file of the definition, call, scope, branch or class its first
/// identity operand names; where that names nothing found, it is left out where any file is not read whole.
pub(super) fn listed(given: &Handed, make: step::Step, lists: &[&str], own: &[&str]) -> Returned {
    let made = make(given)?;
    let facts = Facts::new(given);
    let w = Withheld::for_kinds(&facts, Some(lists))?;
    let kinds = given.kinds;
    let gk = gap_kind(kinds)?.to_string();
    // the files of the input: by module name and by file outcome
    let mut files: BTreeSet<String> = BTreeSet::new();
    for m in facts.of("pysyn.module_name") {
        if let Some(p) = facts.s(m, "path")? {
            files.insert(p.to_string());
        }
    }
    for o in facts.of("syn.file_outcome") {
        if let Some(p) = facts.s(o, "path")? {
            files.insert(p.to_string());
        }
    }
    // a file the half did not read (a gap of extent file at it, `server_construction::file_not_read`) is not read
    // whole for any kind: the steps that skip its nodes write this gap for their own kinds there
    let mut unread: BTreeSet<String> = BTreeSet::new();
    for p in &files {
        if w.any(p, lists) || server_construction::file_not_read(&facts, p)? {
            unread.insert(p.clone());
        }
    }
    if unread.is_empty() && !w.everywhere(lists) {
        return Ok(made);
    }
    let mut idx = None;
    let mut out = Vec::with_capacity(made.len());
    let mut left: BTreeSet<String> = BTreeSet::new();
    for f in made {
        if f.kind == gk || !own.contains(&f.kind.as_str()) {
            out.push(f);
            continue;
        }
        let place = placed_file(&facts, kinds, &f, &mut idx)?;
        let out_of_read = match &place {
            Some(p) => unread.contains(p) || w.any(p, lists),
            None => true,
        };
        if out_of_read {
            left.insert(facts.id(&f)?);
        } else {
            out.push(f);
        }
    }
    // the gaps of extent fact on a fact left out go with it
    let mut kept = Vec::with_capacity(out.len());
    for f in out {
        if f.kind == gk
            && made_v(kinds, &f, "extent").and_then(Value::as_str) == Some("fact")
            && made_v(kinds, &f, "withholds_fact").and_then(Value::as_str).is_some_and(|id| left.contains(id))
        {
            continue;
        }
        kept.push(f);
    }
    let mut gaps = Vec::new();
    for p in &unread {
        for k in own {
            gaps.push(gap_of_file(kinds, p, k)?);
        }
    }
    kept.extend(finish(kinds, gaps)?);
    Ok(kept)
}
