//! The Flask profile's fact-makers, the folder named by its kinds file's prefix `flask`: the list of steps (`STEPS`),
//! in the order of making, and one module a maker. The profile's input is the Python half's (`Input::Py`): a maker
//! reads the declaration's bytes and the pinned tables of that input, and the facts the Python half's steps made
//! before it, by kind and by operand name through the checked list. It walks no tree and opens no source; it reads no
//! table of the driver, no rule set and no facts document, no file and no clock; it calls no function of the
//! evaluator, holds no state between calls, gives no fact an id and no gap an index, and changes no fact an earlier
//! step made. Nothing the customer wrote stops a maker. A maker stops only on a fault of ours: the checked list holds
//! one of its kinds, or a kind it reads, with operands its code does not know; or the driver hands it another
//! stage's input; or the declaration's bytes are not one JSON object with no key twice (the entry holds the bytes it
//! hands a profile's makers to be one object by the same reader, so no declaration raises it).
//!
//! A value written null because it is not known is a gap fact of the one kind of the handed files that carries a
//! construct operand (the syntax file's), its construct one of the profile's kinds file's (`Word::construct`): its
//! withheld kind, the extent of what it withholds, the operand it leaves null and, on one route, that route's fact.
//! Where the application is not read, one such gap stands for every route. A maker prints nothing.

use std::borrow::Cow;
use std::collections::{BTreeMap, BTreeSet};

use crate::eval::kinds::{KindList, Sort};
use crate::json::{self, Value};
use crate::pysyn;
use crate::pysyn::runtime_scope::RuntimeScope;
use crate::trunk::step::{self, Entry, Handed, Input, Made, Prepared, PyInput, Returned, Stop};

mod decl_public;
mod role_guard;
mod bearer_token;
mod principal_read;
mod signout;
mod signing_key;
mod second_factor;
mod elevation;
mod route;

/// The steps' names: a closed list in code, never taken from an input.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Name {
    DeclPublic,
    Route,
    RoleGuard,
    BearerToken,
    PrincipalRead,
    Signout,
    SigningKey,
    SecondFactor,
    Census,
    Elevation,
}

impl Name {
    /// The step's name as the driver's lines write it.
    pub const fn word(self) -> &'static str {
        match self {
            Name::DeclPublic => "decl_public",
            Name::Route => "route",
            Name::RoleGuard => "flask_role_guard",
            Name::BearerToken => "bearer_token",
            Name::PrincipalRead => "principal_read",
            Name::Signout => "signout",
            Name::SigningKey => "signing_key",
            Name::SecondFactor => "second_factor",
            Name::Census => "sinks",
            Name::Elevation => "elevation",
        }
    }
}

/// The list of steps, in the order of making: one entry a step, its name, its maker's module, its function and the
/// steps whose facts it reads: the Python half's steps by their names in kernel/src/pysyn/mod.rs, in that list's
/// order, and the earlier steps of this list. The driver meets a read by a called step of the entry's own list or of a
/// list handed before it, so the Python half's list is handed first.
#[allow(dead_code)] // no entry reaches the driver yet
pub const STEPS: &[Entry] = &[
    Entry { name: Name::DeclPublic.word(), module: "flask/decl_public.rs", step: decl_public::make, reads: &[] },
    Entry {
        name: Name::Route.word(),
        module: "flask/route.rs",
        step: route::make,
        reads: &[
            pysyn::Name::Outcome.word(),
            pysyn::Name::Modules.word(),
            pysyn::Name::Scopes.word(),
            pysyn::Name::Shape.word(),
            pysyn::Name::BindingsSource.word(),
            pysyn::Name::DynamicSpelling.word(),
            pysyn::Name::Imports.word(),
            pysyn::Name::BindingsSecondRun.word(),
            pysyn::Name::DynamicLeastSet.word(),
            pysyn::Name::Census.word(),
            pysyn::Name::Links.word(),
            pysyn::Name::Resolve.word(),
            pysyn::Name::PinnedPackage.word(),
            Name::DeclPublic.word(),
        ],
    },
    Entry {
        name: Name::Census.word(),
        module: "flask/route/census.rs",
        step: route::census::make,
        reads: &[
            pysyn::Name::Outcome.word(),
            pysyn::Name::Modules.word(),
            pysyn::Name::Scopes.word(),
            pysyn::Name::Shape.word(),
            pysyn::Name::BindingsSource.word(),
            pysyn::Name::DynamicSpelling.word(),
            pysyn::Name::Imports.word(),
            pysyn::Name::BindingsSecondRun.word(),
            pysyn::Name::DynamicLeastSet.word(),
            pysyn::Name::Census.word(),
            pysyn::Name::Links.word(),
            pysyn::Name::Resolve.word(),
            pysyn::Name::PinnedPackage.word(),
            Name::DeclPublic.word(),
            Name::Route.word(),
        ],
    },
    Entry {
        name: Name::RoleGuard.word(),
        module: "flask/role_guard.rs",
        step: role_guard::make,
        reads: &[
            pysyn::Name::Outcome.word(),
            pysyn::Name::Modules.word(),
            pysyn::Name::Scopes.word(),
            pysyn::Name::Shape.word(),
            pysyn::Name::BindingsSource.word(),
            pysyn::Name::DynamicSpelling.word(),
            pysyn::Name::Imports.word(),
            pysyn::Name::BindingsSecondRun.word(),
            pysyn::Name::DynamicLeastSet.word(),
            pysyn::Name::Census.word(),
            pysyn::Name::Links.word(),
            pysyn::Name::Resolve.word(),
            pysyn::Name::PinnedPackage.word(),
            Name::Route.word(),
        ],
    },
    Entry {
        name: Name::BearerToken.word(),
        module: "flask/bearer_token.rs",
        step: bearer_token::make,
        reads: &[
            pysyn::Name::Outcome.word(),
            pysyn::Name::Modules.word(),
            pysyn::Name::Scopes.word(),
            pysyn::Name::Shape.word(),
            pysyn::Name::BindingsSource.word(),
            pysyn::Name::DynamicSpelling.word(),
            pysyn::Name::Imports.word(),
            pysyn::Name::BindingsSecondRun.word(),
            pysyn::Name::DynamicLeastSet.word(),
            pysyn::Name::Census.word(),
            pysyn::Name::Links.word(),
            pysyn::Name::Resolve.word(),
            pysyn::Name::Control.word(),
            pysyn::Name::PinnedPackage.word(),
            Name::DeclPublic.word(),
            Name::Route.word(),
        ],
    },
    Entry {
        name: Name::PrincipalRead.word(),
        module: "flask/principal_read.rs",
        step: principal_read::make,
        reads: &[
            pysyn::Name::PinnedPackage.word(),
            pysyn::Name::Outcome.word(),
            pysyn::Name::Modules.word(),
            pysyn::Name::Scopes.word(),
            pysyn::Name::Shape.word(),
            pysyn::Name::BindingsSource.word(),
            pysyn::Name::DynamicSpelling.word(),
            pysyn::Name::Imports.word(),
            pysyn::Name::BindingsSecondRun.word(),
            pysyn::Name::DynamicLeastSet.word(),
            pysyn::Name::Census.word(),
            pysyn::Name::Links.word(),
            pysyn::Name::Resolve.word(),
            Name::DeclPublic.word(),
            Name::Route.word(),
        ],
    },
    Entry {
        name: Name::Signout.word(),
        module: "flask/signout.rs",
        step: signout::make,
        reads: &[
            pysyn::Name::Outcome.word(),
            pysyn::Name::Modules.word(),
            pysyn::Name::Scopes.word(),
            pysyn::Name::Shape.word(),
            pysyn::Name::BindingsSource.word(),
            pysyn::Name::DynamicSpelling.word(),
            pysyn::Name::Imports.word(),
            pysyn::Name::BindingsSecondRun.word(),
            pysyn::Name::DynamicLeastSet.word(),
            pysyn::Name::Census.word(),
            pysyn::Name::Links.word(),
            pysyn::Name::Resolve.word(),
            pysyn::Name::Control.word(),
            pysyn::Name::PinnedPackage.word(),
            Name::Route.word(),
            Name::Census.word(),
        ],
    },
    Entry {
        name: Name::SigningKey.word(),
        module: "flask/signing_key.rs",
        step: signing_key::make,
        reads: &[
            pysyn::Name::Outcome.word(),
            pysyn::Name::Modules.word(),
            pysyn::Name::Scopes.word(),
            pysyn::Name::Shape.word(),
            pysyn::Name::BindingsSource.word(),
            pysyn::Name::DynamicSpelling.word(),
            pysyn::Name::Imports.word(),
            pysyn::Name::BindingsSecondRun.word(),
            pysyn::Name::DynamicLeastSet.word(),
            pysyn::Name::Census.word(),
            pysyn::Name::Links.word(),
            pysyn::Name::Resolve.word(),
        ],
    },
    Entry {
        name: Name::SecondFactor.word(),
        module: "flask/second_factor.rs",
        step: second_factor::make,
        reads: &[
            pysyn::Name::Outcome.word(),
            pysyn::Name::Modules.word(),
            pysyn::Name::Scopes.word(),
            pysyn::Name::Shape.word(),
            pysyn::Name::BindingsSource.word(),
            pysyn::Name::DynamicSpelling.word(),
            pysyn::Name::Imports.word(),
            pysyn::Name::BindingsSecondRun.word(),
            pysyn::Name::DynamicLeastSet.word(),
            pysyn::Name::Census.word(),
            pysyn::Name::Links.word(),
            pysyn::Name::Resolve.word(),
            pysyn::Name::Control.word(),
            pysyn::Name::PinnedPackage.word(),
            Name::DeclPublic.word(),
            Name::Route.word(),
        ],
    },
    Entry {
        name: Name::Elevation.word(),
        module: "flask/elevation.rs",
        step: elevation::make,
        reads: &[
            pysyn::Name::Outcome.word(),
            pysyn::Name::Modules.word(),
            pysyn::Name::Scopes.word(),
            pysyn::Name::Shape.word(),
            pysyn::Name::BindingsSource.word(),
            pysyn::Name::DynamicSpelling.word(),
            pysyn::Name::Imports.word(),
            pysyn::Name::BindingsSecondRun.word(),
            pysyn::Name::DynamicLeastSet.word(),
            pysyn::Name::Census.word(),
            pysyn::Name::Links.word(),
            pysyn::Name::Resolve.word(),
            Name::DeclPublic.word(),
            Name::Route.word(),
            Name::Census.word(),
        ],
    },
];

/// The words of a value written null because it is not known (KINDS.txt, and the second group's), of the application
/// not read, and of a Python file of the input with no module name: each names one gap construct of the kinds file,
/// `flask.` and the word.
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub(super) enum Word {
    ListingNotClosed,
    ApplicationUseUnread,
    RegistrationUnread,
    RouteTwice,
    RouteOverLength,
    StaticRuleUnknown,
    FileRefused,
    SyntaxGap,
    OwnRoutesUnruled,
    RulePartNotReduced,
    HookMayAnswer,
    SignalUseUnread,
    RunModeFormUnread,
    ViewNotPlainFunction,
    DecoratorUnread,
    EndingFormUnread,
    AppObjectsAbsent,
    AppObjectsSeveral,
    FactoryDeclared,
    ModuleNotFound,
    BindingNotOne,
    ConstructorNotRead,
    PublicListNotOfType,
    PublicRowOverLength,
    FileInNoRoot,
    FileOverBound,
    FileNotDecoded,
    DecoratorFactMissing,
    DecoratorDefElsewhere,
    DecoratorCalled,
    DecoratorAboveRegistration,
    DecoratorCountOver,
    DecoratorFormUnread,
    DecoratorNameRebound,
    DecoratorStackUnread,
    ViewObjectWritten,
    LeanedNameWritten,
    SessionKeysNotOfType,
    HandoffsNotOfType,
    AppObjectsNotOfType,
    DecoratorNotDeclared,
    DecoratorNameUnread,
    GuardsNotRead,
    AppObjectUndeclared,
    AppConstructionUnread,
    GuardDefinitionDiffers,
    NameOffList,
    NameTableAbsent,
    ExtensionReleaseUnlisted,
    ExtensionSetupTwice,
    LoginManagerNotTheApps,
    ExtensionSetupUnread,
    ModuleDunderUnread,
    FactoryShadowedByApp,
    FactoryShadowedByCreateApp,
    #[allow(dead_code)]
    FactoryRequiredParamUnbound,
    FactoryArityMismatch,
    FactoryMultipleApps,
    FactoryReturnUnbound,
    FactoryUnadmittedCtorArg,
    FactoryNonLiteralDefault,
    FactoryStatementOutsideList,
    FactoryImportSideEffect,
    FactoryExternalConfigUnread,
    FactorySensitiveConfigWrite,
    FactoryReservedAttrWrite,
    FactoryAppEscape,
    FactoryBpMutated,
    FactoryBlueprintMutated,
    FactoryConditionalRegistration,
    FactoryConditionalImportOrHook,
    FactoryWithAppContextUnread,
    FactoryNonLiteralPrefix,
    FactoryDottedNameOrEndpoint,
    FactoryDuplicateBp,
    FactoryNestedBp,
    FactoryBpStaticFolder,
    FactorySetupAfterRegistration,
    FactoryAddUrlRuleMissingViewFunc,
    FactoryUnadmittedRouteOrBpArg,
    FactoryHelperDiamondOrGlobal,
    FactoryExternalCallUnread,
    FactoryExtensionActive,
    FactoryExtensionVersionUnpinnedOrUnlisted,
    FactoryExternalCallConditionsNotOfType,
}

impl Word {
    /// The gap construct the word names, as the kinds file declares it.
    pub const fn construct(self) -> &'static str {
        match self {
            Word::ListingNotClosed => "flask.listing_not_closed",
            Word::NameOffList => "flask.name_off_list",
            Word::NameTableAbsent => "flask.name_table_absent",
            Word::ApplicationUseUnread => "flask.application_use_unread",
            Word::RegistrationUnread => "flask.registration_unread",
            Word::RouteTwice => "flask.route_twice",
            Word::RouteOverLength => "flask.route_over_length",
            Word::StaticRuleUnknown => "flask.static_rule_unknown",
            Word::FileRefused => "flask.file_refused",
            Word::SyntaxGap => "flask.syntax_gap",
            Word::OwnRoutesUnruled => "flask.own_routes_unruled",
            Word::RulePartNotReduced => "flask.rule_part_not_reduced",
            Word::HookMayAnswer => "flask.hook_may_answer",
            Word::SignalUseUnread => "flask.signal_use_unread",
            Word::RunModeFormUnread => "flask.run_mode_form_unread",
            Word::ViewNotPlainFunction => "flask.view_not_plain_function",
            Word::DecoratorUnread => "flask.decorator_unread",
            Word::EndingFormUnread => "flask.ending_form_unread",
            Word::AppObjectsAbsent => "flask.app_objects_absent",
            Word::AppObjectsSeveral => "flask.app_objects_several",
            Word::FactoryDeclared => "flask.factory_declared",
            Word::ModuleNotFound => "flask.module_not_found",
            Word::BindingNotOne => "flask.binding_not_one",
            Word::ConstructorNotRead => "flask.constructor_not_read",
            Word::PublicListNotOfType => "flask.public_list_not_of_type",
            Word::PublicRowOverLength => "flask.public_row_over_length",
            Word::FileInNoRoot => "flask.file_in_no_root",
            Word::FileOverBound => "flask.file_over_bound",
            Word::FileNotDecoded => "flask.file_not_decoded",
            Word::DecoratorFactMissing => "flask.decorator_fact_missing",
            Word::DecoratorDefElsewhere => "flask.decorator_def_elsewhere",
            Word::DecoratorCalled => "flask.decorator_called",
            Word::DecoratorAboveRegistration => "flask.decorator_above_registration",
            Word::DecoratorCountOver => "flask.decorator_count_over",
            Word::DecoratorFormUnread => "flask.decorator_form_unread",
            Word::DecoratorNameRebound => "flask.decorator_name_rebound",
            Word::DecoratorStackUnread => "flask.decorator_stack_unread",
            Word::ViewObjectWritten => "flask.view_object_written",
            Word::LeanedNameWritten => "flask.leaned_name_written",
            Word::SessionKeysNotOfType => "flask.session_keys_not_of_type",
            Word::HandoffsNotOfType => "flask.handoffs_not_of_type",
            Word::AppObjectsNotOfType => "flask.app_objects_not_of_type",
            Word::DecoratorNotDeclared => "flask.decorator_not_declared",
            Word::DecoratorNameUnread => "flask.decorator_name_unread",
            Word::GuardsNotRead => "flask.guards_not_read",
            Word::AppObjectUndeclared => "flask.app_object_undeclared",
            Word::AppConstructionUnread => "flask.app_construction_unread",
            Word::GuardDefinitionDiffers => "flask.guard_definition_differs",
            Word::ExtensionReleaseUnlisted => "flask.extension_release_unlisted",
            Word::ExtensionSetupTwice => "flask.extension_setup_twice",
            Word::LoginManagerNotTheApps => "flask.login_manager_not_the_apps",
            Word::ExtensionSetupUnread => "flask.extension_setup_unread",
            Word::ModuleDunderUnread => "flask.module_dunder_unread",
            Word::FactoryShadowedByApp => "flask.factory_shadowed_by_app",
            Word::FactoryShadowedByCreateApp => "flask.factory_shadowed_by_create_app",
            Word::FactoryRequiredParamUnbound => "flask.factory_required_param_unbound",
            Word::FactoryArityMismatch => "flask.factory_arity_mismatch",
            Word::FactoryMultipleApps => "flask.factory_multiple_apps",
            Word::FactoryReturnUnbound => "flask.factory_return_unbound",
            Word::FactoryUnadmittedCtorArg => "flask.factory_unadmitted_ctor_arg",
            Word::FactoryNonLiteralDefault => "flask.factory_non_literal_default",
            Word::FactoryStatementOutsideList => "flask.factory_statement_outside_list",
            Word::FactoryImportSideEffect => "flask.factory_import_side_effect",
            Word::FactoryExternalConfigUnread => "flask.factory_external_config_unread",
            Word::FactorySensitiveConfigWrite => "flask.factory_sensitive_config_write",
            Word::FactoryReservedAttrWrite => "flask.factory_reserved_attr_write",
            Word::FactoryAppEscape => "flask.factory_app_escape",
            Word::FactoryBpMutated => "flask.factory_bp_mutated",
            Word::FactoryBlueprintMutated => "flask.factory_blueprint_mutated",
            Word::FactoryConditionalRegistration => "flask.factory_conditional_registration",
            Word::FactoryConditionalImportOrHook => "flask.factory_conditional_import_or_hook",
            Word::FactoryWithAppContextUnread => "flask.factory_with_app_context_unread",
            Word::FactoryNonLiteralPrefix => "flask.factory_non_literal_prefix",
            Word::FactoryDottedNameOrEndpoint => "flask.factory_dotted_name_or_endpoint",
            Word::FactoryDuplicateBp => "flask.factory_duplicate_bp",
            Word::FactoryNestedBp => "flask.factory_nested_bp",
            Word::FactoryBpStaticFolder => "flask.factory_bp_static_folder",
            Word::FactorySetupAfterRegistration => "flask.factory_setup_after_registration",
            Word::FactoryAddUrlRuleMissingViewFunc => "flask.factory_add_url_rule_missing_view_func",
            Word::FactoryUnadmittedRouteOrBpArg => "flask.factory_unadmitted_route_or_bp_arg",
            Word::FactoryHelperDiamondOrGlobal => "flask.factory_helper_diamond_or_global",
            Word::FactoryExternalCallUnread => "flask.factory_external_call_unread",
            Word::FactoryExtensionActive => "flask.factory_extension_active",
            Word::FactoryExtensionVersionUnpinnedOrUnlisted => "flask.factory_extension_version_unpinned_or_unlisted",
            Word::FactoryExternalCallConditionsNotOfType => "flask.factory_external_call_conditions_not_of_type",
        }
    }

    /// The gap's reason, one of the gap kind's seven words, by whose the cause is: a bound of ours met (a route's
    /// text over the evaluating word's bound on a string value; a public row's fact id over the kinds file's bound on
    /// an id, `max_id_length`; a file outcome that is a limit of ours, by `FILE_OUTCOMES`) is `bound_exhausted`; a file that decodes and that the pinned parser or compiler
    /// refuses, which does not parse, is `parse_failed`; one the customer mends by what they send or declare, or by a
    /// table or a requirement's text, is `missing_input`; every other, a construct the reader does not read, is
    /// `unread`, a file whose bytes do not decode as the reader reads them among them (it never reached the parser and
    /// met no bound).
    const fn reason(self) -> &'static str {
        match self {
            Word::RouteOverLength | Word::PublicRowOverLength | Word::FileOverBound => "bound_exhausted",
            Word::FileRefused => "parse_failed",
            Word::FileNotDecoded => "unread",
            Word::StaticRuleUnknown
            | Word::OwnRoutesUnruled
            | Word::AppObjectsAbsent
            | Word::ModuleNotFound
            | Word::PublicListNotOfType
            | Word::SessionKeysNotOfType
            | Word::HandoffsNotOfType
            | Word::AppObjectsNotOfType
            | Word::DecoratorNotDeclared
            | Word::AppObjectUndeclared
            | Word::GuardDefinitionDiffers
            | Word::NameTableAbsent
            | Word::ExtensionReleaseUnlisted
            | Word::FileInNoRoot
            | Word::FactoryRequiredParamUnbound
            | Word::FactoryArityMismatch
            | Word::FactoryExtensionVersionUnpinnedOrUnlisted
            | Word::FactoryExternalCallConditionsNotOfType => "missing_input",
            _ => "unread",
        }
    }

    /// The bound a gap of this word names in its `cap` operand, by its id in the evaluator's caps file: a route's
    /// text over the bound on a string value (`value.string_bytes`, the figure `STRING_BOUND` copies). None for every
    /// other word: a public row's bound is the kinds file's `max_id_length` (`public_keys`), which no caps file
    /// holds by an id. The file word's bound is a limit of the snapshot tool, for which no caps
    /// file holds an id, and its gap names NO CAP AND NO FILE: it is written once for the application (route.rs),
    /// whatever the number of files, and which files met which limit is told only by the document's outcome facts.
    const fn cap(self) -> Option<&'static str> {
        match self {
            Word::RouteOverLength => Some("value.string_bytes"),
            _ => None,
        }
    }
}

/// THE SIDE OF A FILE OUTCOME, one closed list, written from the outcome words' table in its third form (its column
/// that marks each word as the file's or a limit) and from the kinds file's construct for a file not decoded, and
/// never taken from the word's look. The three words of the decode stage, `not_utf8`, `byte_order_mark` and
/// `encoding_declared`, are a file whose bytes do not decode as the reader reads them (`FileNotDecoded`): nothing
/// parsed it and no bound was met. A word the table marks the file's that is not one of those three is a file that
/// decodes and that the pinned parser or compiler refuses, the customer's (`FileRefused`). A word it marks a limit is
/// a bound of ours met (`FileOverBound`). Every limit word stands here by name as a limit: the parse, symbol-table
/// and code stages' recursion and memory limits and the code stage's time bound (`code_time_limit`), the seven the
/// outcome maker's table grounds in the row of a file not read, where it grounds the caps' words and the node form's
/// two limits too. A word the table marks as neither that is not one of the three, or does not hold (`path_form`,
/// and any word not in this list), and a null take the side that lays nothing on the customer (`FileOverBound`):
/// an unknown word never stops the input. `accepted` is no gap. The gap of `FileOverBound` names the application
/// and not the file: which files met which limit is told only by the outcome facts themselves.
const FILE_OUTCOMES: &[(&str, Word)] = &[
    ("not_utf8", Word::FileNotDecoded),
    ("byte_order_mark", Word::FileNotDecoded),
    ("encoding_declared", Word::FileNotDecoded),
    ("syntax_error", Word::FileRefused),
    ("value_error", Word::FileOverBound),
    ("parse_recursion_limit", Word::FileOverBound),
    ("parse_memory_limit", Word::FileOverBound),
    ("symbol_table_refused", Word::FileRefused),
    ("symbol_table_recursion_limit", Word::FileOverBound),
    ("symbol_table_memory_limit", Word::FileOverBound),
    ("code_refused", Word::FileRefused),
    ("code_recursion_limit", Word::FileOverBound),
    ("code_memory_limit", Word::FileOverBound),
    ("code_time_limit", Word::FileOverBound),
    ("over_size_cap", Word::FileOverBound),
    ("not_read_input_cap", Word::FileOverBound),
    ("node_form_constant_limit", Word::FileOverBound),
    ("node_form_depth_limit", Word::FileOverBound),
];

/// The word of a file's outcome (null where the operand is not a text): none for `accepted`; otherwise its side by
/// `FILE_OUTCOMES` (`FileNotDecoded`, `FileRefused` or `FileOverBound`), and `FileOverBound` for a word the list does
/// not hold and for a null.
pub(super) fn file_word(outcome: Option<&str>) -> Option<Word> {
    match outcome {
        Some("accepted") => None,
        Some(w) => Some(FILE_OUTCOMES.iter().find(|(o, _)| *o == w).map_or(Word::FileOverBound, |(_, s)| *s)),
        None => Some(Word::FileOverBound),
    }
}

/// The extent of a gap of this folder, in the gap kind's words: every route of the application, the application's
/// module (`module`, its file named); one route, its fact (`fact`, the fact named); the declaration's list, the whole
/// input (`input`).
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub(super) enum Extent {
    Module,
    Fact,
    Input,
}

impl Extent {
    const fn word(self) -> &'static str {
        match self {
            Extent::Module => "module",
            Extent::Fact => "fact",
            Extent::Input => "input",
        }
    }
}

/// A gap a maker writes: its construct's word, the kind it withholds, its extent, the file (for `module`), the
/// withheld fact's id (for `fact`) and the operand left null (none where no fact of the kind is written).
#[derive(Clone, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub(super) struct GapDraft {
    pub word: Word,
    pub withholds: &'static str,
    pub extent: Extent,
    pub path: Option<String>,
    pub fact: Option<String>,
    pub field: Option<&'static str>,
    /// the first opener of the reach rule (route.rs `reach_opener`): its file, line, column and
    /// text as written, written at the gap's own place and as the name it withholds
    pub off: Option<(String, i64, i64, String)>,
    /// the name of what is not read where no place is written: a declared object no file read names
    pub name: Option<String>,
}

/// The gaps in the shared form, each once, in their order: values by the gap kind's own operands, the construct
/// operand's keys and the operands named here, every other null, the driver's `index` left out. A stop where the
/// handed files hold not exactly one gap kind, or it lacks an operand this code writes.
pub(super) fn gaps(kinds: &KindList, mut drafts: Vec<GapDraft>) -> Result<Vec<Made>, Stop> {
    drafts.sort();
    drafts.dedup();
    let mut found = kinds.files.iter().flat_map(|f| f.kinds.iter()).filter(|k| {
        k.operands.iter().any(|o| o.construct_kind_operand.is_some() && o.construct_extent_operand.is_some())
    });
    let kind = match (found.next(), found.next()) {
        (Some(k), None) => k,
        _ => return Err(Stop),
    };
    let construct = kind
        .operands
        .iter()
        .find(|o| o.construct_kind_operand.is_some() && o.construct_extent_operand.is_some())
        .ok_or(Stop)?;
    for name in ["withholds_path", "withholds_fact", "withholds_field", "cap", "gap_reason", "language", "index"] {
        if !kind.operands.iter().any(|o| o.name == name) {
            return Err(Stop);
        }
    }
    let mut out = Vec::with_capacity(drafts.len());
    for g in drafts {
        let mut values = Vec::with_capacity(kind.operands.len());
        for o in kind.operands.iter().filter(|o| o.name != "index") {
            let text = |t: &str| Value::Str(t.to_string());
            let v = if o.name == construct.name {
                text(g.word.construct())
            } else if construct.construct_kind_operand.as_deref() == Some(o.name.as_str()) {
                text(g.withholds)
            } else if construct.construct_extent_operand.as_deref() == Some(o.name.as_str()) {
                text(g.extent.word())
            } else {
                match o.name.as_str() {
                    "withholds_path" => g.path.as_deref().map_or(Value::Null, text),
                    "path" => g.off.as_ref().map_or(Value::Null, |o| text(&o.0)),
                    "line" => g.off.as_ref().map_or(Value::Null, |o| Value::Int(o.1.to_string())),
                    "col" => g.off.as_ref().map_or(Value::Null, |o| Value::Int(o.2.to_string())),
                    "withholds_name" => match (&g.off, &g.name) {
                        (Some(o), _) => text(&o.3),
                        (None, Some(n)) => text(n),
                        (None, None) => Value::Null,
                    },
                    "withholds_fact" => g.fact.as_deref().map_or(Value::Null, text),
                    "withholds_field" => g.field.map_or(Value::Null, text),
                    "cap" => g.word.cap().map_or(Value::Null, text),
                    "gap_reason" => text(g.word.reason()),
                    "language" => text("python"),
                    _ => Value::Null,
                }
            };
            values.push(v);
        }
        out.push(Made { kind: kind.id.clone(), status: step::Status::Known, values });
    }
    Ok(out)
}

/// The bound of the evaluating word on a string value, in bytes (kernel/src/eval/values.rs): a route's `at` over it
/// is not written (route.rs, `flask.route_over_length`). It is a copy of the figure the evaluator's caps file gives
/// `value.string_bytes`: a change of that file's figure is a change of this constant. A public row is bound by the
/// kinds list's own bound on a fact's id instead (`public_keys`).
pub(super) const STRING_BOUND: usize = 4096;

/// The profile's input, or a stop where the driver hands another stage's.
pub(super) fn input<'a>(given: &'a Input) -> Result<&'a PyInput, Stop> {
    match given {
        Input::Py(p) => Ok(p),
        Input::Pd(_) => Err(Stop),
        Input::My(_) => Err(Stop),
        Input::Po(_) => Err(Stop),
        Input::Ho(_) => Err(Stop),
        Input::Js(_) | Input::Express { .. } => Err(Stop),
    }
}

/// The declaration's members, where its bytes are one JSON object with no key twice (the tree's refusing parse);
/// the stop otherwise: the entry holds those bytes to be one object by the same reader before any maker runs.
pub(super) fn declaration(p: &PyInput) -> Result<Vec<(String, Value)>, Stop> {
    match json::parse_unique(&p.declaration) {
        Ok(Value::Obj(m)) => Ok(m),
        _ => Err(Stop),
    }
}

/// THE MADE FORM's GUARDS: the names of the guards the entry step's made form holds (`declaration_made`, the
/// bytes the second stage's load was given), read through the arm's own table as the step was handed it (the pinned
/// table `declared-form-table.json`): the made member is the one its row of the operation `guards` names, and a made
/// guard's name is the place the arm writes it under (`IDENTITY_NAMES`, the guard's `name`). The member absent from
/// the made form (the arm leaves it out where the declaration holds no `guards`) is no guard declared: an empty
/// list. None where it is not read: the table not handed or not one row of that operation with a text `made`, the
/// made form not one object, the member no list, or a guard no object with a text name. Never the handed bytes.
///
/// With each name, the guard's DEFINITION: the text the made guard holds under `definition` where the table's row of
/// the operation `guards` carries that handed member as written (its `as_written`), none where the row does not carry
/// it or the made guard holds no text there.
pub(super) fn made_guards(p: &PyInput) -> Option<Vec<(String, Option<String>)>> {
    let t = table(p, crate::trunk::declared_form::TABLE_NAME)?;
    let Some(Value::Arr(rows)) = json::get(&t, "rows") else { return None };
    let mut made = rows.iter().filter_map(|r| match r {
        Value::Obj(o) if matches!(json::get(o, "operation"), Some(Value::Str(w)) if w == GUARDS_OPERATION) => Some(o),
        _ => None,
    });
    let row = match (made.next(), made.next()) {
        (Some(o), None) => o,
        _ => return None,
    };
    let member = match json::get(row, "made") {
        Some(Value::Str(m)) => m.clone(),
        _ => return None,
    };
    let carried = matches!(json::get(row, "as_written"), Some(Value::Arr(a))
        if a.iter().any(|v| v.as_str() == Some(GUARD_DEFINITION)));
    let form = match json::parse_unique(&p.declaration_made) {
        Ok(Value::Obj(m)) => m,
        _ => return None,
    };
    let items = match json::get(&form, &member) {
        None => return Some(Vec::new()),
        Some(Value::Arr(a)) => a,
        Some(_) => return None,
    };
    let name = crate::trunk::declared_form::IDENTITY_NAMES[1];
    items
        .iter()
        .map(|g| match g {
            Value::Obj(o) => match json::get(o, name) {
                Some(Value::Str(n)) => {
                    let def = match json::get(o, GUARD_DEFINITION) {
                        Some(Value::Str(d)) if carried => Some(d.clone()),
                        _ => None,
                    };
                    Some((n.clone(), def))
                }
                _ => None,
            },
            _ => None,
        })
        .collect()
}

/// THE MADE GUARDS' KEY AND REQUIRES: with each made guard's name, the text it holds under `key` where the table's row
/// of the operation `guards` carries that handed member as written (none where the row does not carry it or the made
/// guard holds no text there), and the word it holds under `requires` (the arm's word, through its row's table; none
/// where it holds no text). None where the made guards are not read, as `made_guards`.
pub(super) fn made_guard_tests(p: &PyInput) -> Option<Vec<(String, Option<String>, Option<String>)>> {
    let t = table(p, crate::trunk::declared_form::TABLE_NAME)?;
    let Some(Value::Arr(rows)) = json::get(&t, "rows") else { return None };
    let mut made = rows.iter().filter_map(|r| match r {
        Value::Obj(o) if matches!(json::get(o, "operation"), Some(Value::Str(w)) if w == GUARDS_OPERATION) => Some(o),
        _ => None,
    });
    let row = match (made.next(), made.next()) {
        (Some(o), None) => o,
        _ => return None,
    };
    let member = match json::get(row, "made") {
        Some(Value::Str(m)) => m.clone(),
        _ => return None,
    };
    let carried = matches!(json::get(row, "as_written"), Some(Value::Arr(a))
        if a.iter().any(|v| v.as_str() == Some(GUARD_KEY)));
    let form = match json::parse_unique(&p.declaration_made) {
        Ok(Value::Obj(m)) => m,
        _ => return None,
    };
    let items = match json::get(&form, &member) {
        None => return Some(Vec::new()),
        Some(Value::Arr(a)) => a,
        Some(_) => return None,
    };
    let name = crate::trunk::declared_form::IDENTITY_NAMES[1];
    let requires = crate::trunk::declared_form::IDENTITY_NAMES[3];
    let text = |o: &[(String, Value)], k: &str| match json::get(o, k) {
        Some(Value::Str(v)) => Some(v.clone()),
        _ => None,
    };
    items
        .iter()
        .map(|g| match g {
            Value::Obj(o) => match json::get(o, name) {
                Some(Value::Str(n)) => {
                    Some((n.clone(), if carried { text(o, GUARD_KEY) } else { None }, text(o, requires)))
                }
                _ => None,
            },
            _ => None,
        })
        .collect()
}

/// THE MADE FORM's LIBRARIES: the names the made form's `libraries` holds (the arm's row of the operation
/// `names_to_items` whose `made` is that member, each item's text under the row's `name_member`). An empty set where
/// the table is not handed, the row is not one, the made form is not one object, the member is absent or no list,
/// or an item holds no text there: no library is named, never a guess.
pub(super) fn made_libraries(p: &PyInput) -> std::collections::BTreeSet<String> {
    let mut out = std::collections::BTreeSet::new();
    let Some(t) = table(p, crate::trunk::declared_form::TABLE_NAME) else { return out };
    let Some(Value::Arr(rows)) = json::get(&t, "rows") else { return out };
    let mut made = rows.iter().filter_map(|r| match r {
        Value::Obj(o)
            if matches!(json::get(o, "operation"), Some(Value::Str(w)) if w == "names_to_items")
                && matches!(json::get(o, "made"), Some(Value::Str(m)) if m == "libraries") =>
        {
            Some(o)
        }
        _ => None,
    });
    let row = match (made.next(), made.next()) {
        (Some(o), None) => o,
        _ => return out,
    };
    let Some(Value::Str(member)) = json::get(row, "name_member") else { return out };
    let form = match json::parse_unique(&p.declaration_made) {
        Ok(Value::Obj(m)) => m,
        _ => return out,
    };
    let Some(Value::Arr(items)) = json::get(&form, "libraries") else { return out };
    for i in items {
        match i {
            Value::Obj(o) => match json::get(o, member) {
                Some(Value::Str(n)) => {
                    out.insert(n.clone());
                }
                _ => return std::collections::BTreeSet::new(),
            },
            _ => return std::collections::BTreeSet::new(),
        }
    }
    out
}

/// The handed guard's member that names the session key its test reads, which the arm's guards row carries as
/// written (`as_written`).
const GUARD_KEY: &str = "key";

/// The handed guard's member that names the module and the name of its definition, which the arm's guards row
/// carries as written (`as_written`).
const GUARD_DEFINITION: &str = "definition";

/// The arm's operation word whose row makes the guards (one of the table's closed `operations`).
const GUARDS_OPERATION: &str = "guards";

/// A pinned table by its file's name, where it is handed and is one JSON object with no key twice.
pub(super) fn table(p: &PyInput, name: &str) -> Option<Vec<(String, Value)>> {
    match p.tables.get(name).map(|b| json::parse_unique(b)) {
        Some(Ok(Value::Obj(m))) => Some(m),
        _ => None,
    }
}

/// What the declaration's `public_routes` is: absent, not of the form, or its items' method and path.
pub(super) enum Public {
    Absent,
    NotOfType,
    Items(Vec<(String, String)>),
}

pub(super) fn public_routes(decl: &[(String, Value)]) -> Public {
    let Some(v) = json::get(decl, "public_routes") else { return Public::Absent };
    let Value::Arr(items) = v else { return Public::NotOfType };
    let mut out = Vec::new();
    for it in items {
        let Value::Obj(o) = it else { return Public::NotOfType };
        match (json::get(o, "method"), json::get(o, "path")) {
            (Some(Value::Str(mth)), Some(Value::Str(path))) => out.push((mth.clone(), path.clone())),
            _ => return Public::NotOfType,
        }
    }
    Public::Items(out)
}

/// The kind of a declared public row's fact.
pub(super) const DECL_PUBLIC: &str = "flask.decl_public";

/// The declared public rows' route keys, in the items' order, one each: none where an item's fact id is over THE
/// KINDS LIST's BOUND. The kinds list (KINDS.txt) bounds a fact's id at its kind file's `max_id_length` (180), an id
/// being the kind's id, a colon and the identity operand's text: so a row whose `flask.decl_public:` and key pass
/// the figure is over the bound, and no fact is written for any row (`over_length`). The figure is read from the
/// checked list's file that declares the kind; a stop where none declares it or the file gives no figure.
pub(super) fn public_keys(kinds: &KindList, items: &[(String, String)]) -> Result<Option<Vec<String>>, Stop> {
    let bound = kinds.file_of(DECL_PUBLIC).and_then(|f| f.max_id_length).ok_or(Stop)?;
    let mut keys: Vec<String> = Vec::new();
    for (m, p) in items {
        let k = format!("{m} {}", reduce(p).0);
        if (DECL_PUBLIC.len() + 1 + k.len()) as u64 > bound {
            return Ok(None);
        }
        if !keys.contains(&k) {
            keys.push(k);
        }
    }
    Ok(Some(keys))
}

/// THE REDUCED RULE: each variable part of a read form (`<name>`, `<converter:name>`) reduced to `<name>`; and whether
/// the string holds a part not reduced (`<` or `>` outside a part of a read form).
pub(super) fn reduce(rule: &str) -> (String, bool) {
    let ident = |s: &str| {
        let b = s.as_bytes();
        !b.is_empty() && !b[0].is_ascii_digit() && b.iter().all(|c| c.is_ascii_alphanumeric() || *c == b'_')
    };
    let conv = |s: &str| !s.is_empty() && s.bytes().all(|c| c.is_ascii_alphabetic() || c == b'_');
    let mut out = String::new();
    let mut not_reduced = false;
    let mut rest = rule;
    while let Some(c) = rest.chars().next() {
        if c == '<' {
            let close = rest.find('>');
            let open2 = rest[1..].find('<').map(|i| i + 1);
            match close {
                Some(j) if open2.is_none_or(|o| o > j) => {
                    let inner = &rest[1..j];
                    let name = match inner.split_once(':') {
                        Some((cv, n)) if conv(cv) && ident(n) => Some(n),
                        None if ident(inner) => Some(inner),
                        _ => None,
                    };
                    match name {
                        Some(n) => {
                            out.push('<');
                            out.push_str(n);
                            out.push('>');
                        }
                        None => {
                            not_reduced = true;
                            out.push_str(&rest[..=j]);
                        }
                    }
                    rest = &rest[j + 1..];
                }
                _ => {
                    not_reduced = true;
                    out.push('<');
                    rest = &rest[1..];
                }
            }
        } else {
            if c == '>' {
                not_reduced = true;
            }
            out.push(c);
            rest = &rest[c.len_utf8()..];
        }
    }
    (out, not_reduced)
}

/// The assumed-shape fact kind declared in `kernel/profiles/python/flask/identity/KINDS.maker.json`
/// and wired in `kernel/profiles/python/flask/CLAIMS-TABLE.json` (`assumed_shapes`).
pub(super) const ASSUMED_SHAPE_KIND: &str = "flask.assumed_shape";

/// Active shape words emitted by the Flask reader, each listed in `CLAIMS-TABLE.json`.
pub(super) const SHAPE_REGISTERED_WRAPPER: &str = "flask.registered_guard_wrapper";
pub(super) const SHAPE_FACTORY_DEFAULT: &str = "flask.factory_config_default";
pub(super) const SHAPE_FACTORY_SESSION_KEY: &str = "flask.factory_session_signing_key";
pub(super) const SHAPE_GUARD_FORM: &str = "flask.guard_form";
pub(super) const SHAPE_GUARD_INDIRECT_STORE: &str = "flask.guard_indirect_store";
pub(super) const SHAPE_ABORT_INDIRECT_STORE: &str = "flask.abort_indirect_store";
pub(super) const SHAPE_VIEW_OBJECT_LOAD: &str = "flask.view_object_load";
pub(super) const SHAPE_CONFIG_UNREAD: &str = "flask.config_unread";
pub(super) const SHAPE_LOGIN_MANAGER_UNREAD: &str = "flask.login_manager_unread";
pub(super) const SHAPE_SIGNIN_HELPER_UNREAD: &str = "flask.signin_helper_unread";
pub(super) const SHAPE_IN_REACH_STORE: &str = "flask.in_reach_store";
pub(super) const SHAPE_DYNAMIC_SYNTAX: &str = "flask.dynamic_syntax";

/// One unread-shape shape site emitted as a `flask.assumed_shape` fact anchored to a route.
#[derive(Clone, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub(super) struct AssumedSite {
    pub shape: &'static str,
    pub path: String,
    pub line: i64,
}

/// Build an `AssumedSite` from a handed syntax fact carrying `path` and `line`.
pub(super) fn assumed_site_of(x: &Facts, shape: &'static str, f: &Made) -> AssumedSite {
    AssumedSite {
        shape,
        path: x.s(f, "path").unwrap_or("").to_string(),
        line: x.i(f, "line").unwrap_or(0).max(0),
    }
}

/// Build a `flask.assumed_shape` draft anchored to `on_route_id` (`flask.route`).
pub(super) fn assumed_shape_draft(site: &AssumedSite, on_route_id: &str) -> Draft {
    assumed_fact_draft(ASSUMED_SHAPE_KIND, site, "flask.route", on_route_id)
}

fn assumed_fact_draft(kind: &'static str, site: &AssumedSite, on_kind: &str, on: &str) -> Draft {
    Draft {
        kind,
        values: vec![
            ("shape", Value::Str(site.shape.to_string())),
            ("path", Value::Str(site.path.clone())),
            ("line", Value::Int(site.line.to_string())),
            ("on_kind", Value::Str(on_kind.to_string())),
            ("on", Value::Str(on.to_string())),
        ],
    }
}

/// A selected factory's deployment condition applies to the summary another Flask maker
/// derives from that application's registrations. Each maker writes its own registered
/// condition kind and binds it to the exact facts its rules consume.
fn with_factory_condition(given: &Handed, output: Returned, carrier: &'static str) -> Returned {
    let mut produced = output?;
    let incoming = Facts::new(given.kinds, given.made.iter().filter(|f| f.kind == ASSUMED_SHAPE_KIND))?;
    let sites: BTreeSet<_> = incoming.of(ASSUMED_SHAPE_KIND).iter().filter_map(|(_, f)| {
        let shape = match incoming.s(f, "shape")? {
            SHAPE_FACTORY_DEFAULT => SHAPE_FACTORY_DEFAULT,
            SHAPE_REGISTERED_WRAPPER => SHAPE_REGISTERED_WRAPPER,
            _ => return None,
        };
        Some((shape, incoming.s(f, "path")?, incoming.i(f, "line")?))
    }).collect();
    if sites.is_empty() || produced.is_empty() {
        return Ok(produced);
    }
    // An earlier layout cannot express a conditional decision for this group.
    if !given.kinds.files.iter().flat_map(|f| &f.kinds).any(|k| k.id == carrier) {
        return Ok(Vec::new());
    }
    let facts = Facts::new(given.kinds, produced.iter())?;
    let mut conditions = Vec::new();
    for (on, fact) in &facts.by_id {
        if fact.status != step::Status::Known || fact.kind == carrier {
            continue;
        }
        for &(shape, path, line) in &sites {
            let site = AssumedSite { shape, path: path.into(), line };
            conditions.push(assumed_fact_draft(carrier, &site, &fact.kind, on));
        }
    }
    produced.extend(finish(given.kinds, conditions)?);
    Ok(produced)
}

/// A fact as this folder's makers write it before it is returned: its kind and its operands' values by name, in the
/// kind's declared order. `finish` turns it into the shared form, every fact known.
pub(super) struct Draft {
    pub kind: &'static str,
    pub values: Vec<(&'static str, Value)>,
}

/// The drafts in the shared form; a stop where the checked list does not hold a kind this code writes with exactly
/// the operands this code writes, in this order.
/// Where a draft holds not as many values as its kind declares operands, the stop carries the kind and the two
/// counts (`Stop::counted`).
pub(super) fn finish(kinds: &KindList, drafts: Vec<Draft>) -> Result<Vec<Made>, Stop> {
    let mut out = Vec::with_capacity(drafts.len());
    for d in drafts {
        let decl = kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == d.kind).ok_or(Stop)?;
        if decl.operands.len() != d.values.len() {
            return Err(Stop::counted(d.kind, d.values.len(), decl.operands.len()));
        }
        if decl.operands.iter().zip(d.values.iter()).any(|(o, (n, _))| o.name != *n) {
            return Err(Stop);
        }
        out.push(Made {
            kind: d.kind.to_string(),
            status: step::Status::Known,
            values: d.values.into_iter().map(|(_, v)| v).collect(),
        });
    }
    Ok(out)
}

/// The facts earlier steps made, by kind, each with the id the driver gives it (through the one id function), and
/// their values by operand name through the checked list.
pub(super) struct Facts<'a> {
    kinds: &'a KindList,
    by_kind: BTreeMap<&'a str, Vec<(String, &'a Made)>>,
    by_id: BTreeMap<Cow<'a, str>, &'a Made>,
    names: BTreeMap<&'a str, Vec<&'a str>>,
}

/// The gap kind, whose `index` operand a step does not return.
const GAP: &str = "syn.gap";

impl<'a> Facts<'a> {
    pub(super) fn new(kinds: &'a KindList, made: impl IntoIterator<Item = &'a Made>) -> Result<Self, Stop> {
        Self::with_rows(kinds, made.into_iter().map(|fact| (fact, None)))
    }

    pub(super) fn from_handed(given: &Handed<'a>) -> Result<Self, Stop> {
        Self::handed_rows(given, None)
    }

    /// The scope used for production routes and their census. All indexes see
    /// the same facts, including lookups by id.
    pub(super) fn runtime(given: &Handed<'a>, scope: &RuntimeScope) -> Result<Self, Stop> {
        Self::handed_rows(given, Some(scope))
    }

    fn handed_rows(given: &Handed<'a>, scope: Option<&RuntimeScope>) -> Result<Self, Stop> {
        let rows = given.made.iter().enumerate()
            .filter(|(_, fact)| scope.is_none_or(|scope| scope.keeps_fact(fact)));
        if given.prepared.is_empty() {
            return Self::new(given.kinds, rows.map(|(_, fact)| fact));
        }
        Self::with_rows(given.kinds, rows.map(|(position, fact)| (fact, given.prepared.get(position))))
    }

    fn with_rows(
        kinds: &'a KindList,
        rows: impl IntoIterator<Item = (&'a Made, Option<&'a Prepared<'a>>)>,
    ) -> Result<Self, Stop> {
        let mut by_kind: BTreeMap<&'a str, Vec<(String, &'a Made)>> = BTreeMap::new();
        let mut by_id = BTreeMap::new();
        let mut names = BTreeMap::new();
        for (fact, prepared) in rows {
            let is_gap = fact.kind == GAP;
            let prepared = prepared.filter(|row| row.kind.decl.id == fact.kind && row.kind.is_gap == is_gap);
            let decl = match prepared {
                Some(row) => row.kind.decl,
                None => kinds.files.iter().flat_map(|file| &file.kinds).find(|kind| kind.id == fact.kind).ok_or(Stop)?,
            };
            let operands = names.entry(decl.id.as_str()).or_insert_with(|| match prepared {
                Some(row) => row.kind.names.clone(),
                None => decl.operands.iter().filter(|o| !(is_gap && o.name == "index"))
                    .map(|o| o.name.as_str()).collect(),
            });
            if operands.len() != fact.values.len() {
                return Err(Stop);
            }
            let id = if is_gap {
                Cow::Borrowed("")
            } else if let Some(row) = prepared {
                Cow::Borrowed(row.id(fact)?.ok_or(Stop)?)
            } else {
                let identity: Vec<_> = decl.operands.iter().zip(&fact.values)
                    .filter_map(|(operand, value)| (operand.sort == Sort::Identity).then_some(value.clone()))
                    .collect();
                Cow::Owned(step::fact_id(kinds, &decl.id, &identity)?)
            };
            if !is_gap {
                by_id.insert(id.clone(), fact);
            }
            by_kind.entry(decl.id.as_str()).or_default().push((id.into_owned(), fact));
        }
        Ok(Self { kinds, by_kind, by_id, names })
    }

    /// The facts of a kind with their ids, in the order made.
    pub(super) fn of(&self, kind: &str) -> &[(String, &'a Made)] {
        self.by_kind.get(kind).map(Vec::as_slice).unwrap_or(&[])
    }

    pub(super) fn by_id(&self, id: &str) -> Option<&'a Made> {
        self.by_id.get(id).copied()
    }

    /// A stop where the checked list does not declare these operands of a kind this code reads.
    pub(super) fn knows(&self, kind: &str, operands: &[&str]) -> Result<(), Stop> {
        let decl = self.kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == kind).ok_or(Stop)?;
        if operands.iter().all(|n| decl.operands.iter().any(|o| o.name == *n)) { Ok(()) } else { Err(Stop) }
    }

    pub(super) fn v(&self, f: &'a Made, name: &str) -> &'a Value {
        const NULL: &Value = &Value::Null;
        self.names
            .get(f.kind.as_str())
            .and_then(|ns| ns.iter().position(|n| *n == name))
            .and_then(|i| f.values.get(i))
            .unwrap_or(NULL)
    }

    pub(super) fn s(&self, f: &'a Made, name: &str) -> Option<&'a str> {
        match self.v(f, name) {
            Value::Str(s) => Some(s.as_str()),
            _ => None,
        }
    }

    pub(super) fn i(&self, f: &'a Made, name: &str) -> Option<i64> {
        match self.v(f, name) {
            Value::Int(s) => s.parse().ok(),
            _ => None,
        }
    }

    pub(super) fn b(&self, f: &'a Made, name: &str) -> Option<bool> {
        match self.v(f, name) {
            Value::Bool(b) => Some(*b),
            _ => None,
        }
    }
}

#[cfg(test)]
mod factory_doc_tests {
    use std::path::PathBuf;

    use crate::json::{self, Value};

    const EXPECTED_3_5_PARAGRAPH: &str = "Optional list (at most 12 items) of standalone outside calls in your Flask factory or a helper it calls for which you state that it adds no URL rule or blueprint, registers no before/after-request, teardown or error handler, context processor, URL preprocessor or signal receiver, alters no registered route, blueprint or view function, alters no built-in Flask or guard-library attribute (WSGI callable, session interface, request/response class, dispatch methods, login manager, view table, URL map or others), writes, deletes or clears no routing, host, automatic-OPTIONS, session/remember cookie, signing-key, debug, testing, exception/error-trapping, user-ID or login-disable config key, patches no Flask, Werkzeug or guard-library module or class, and does not retain the application object to do so later. Items name call (path:line), callee, and effect (no_routing_hook_or_guard_effect). Known-active and inert-table extensions (unpinned or unlisted version) are never discharged here.";

    #[test]
    fn flask_declaration_readme_holds_exact_3_5_paragraph_and_members() {
        assert_eq!(EXPECTED_3_5_PARAGRAPH.len(), 993);
        let root = PathBuf::from(std::env::var_os("CARGO_MANIFEST_DIR").expect("CARGO_MANIFEST_DIR"));
        let claims_bytes = std::fs::read(root.join("profiles/python/flask/CLAIMS-TABLE.json"))
            .expect("read CLAIMS-TABLE.json");
        let Value::Obj(claims_doc) = json::parse_unique(&claims_bytes).expect("parse CLAIMS-TABLE.json") else {
            panic!("CLAIMS-TABLE.json not object");
        };
        let Some(Value::Obj(ai)) = json::get(&claims_doc, "answer_items") else {
            panic!("answer_items missing");
        };
        let Some(Value::Obj(ai_items)) = json::get(ai, "items") else {
            panic!("answer_items.items missing");
        };
        for key in ["stated_factory_calls", "stated_machinery_and_factory_calls", "factory_external_call_not_stated"] {
            let Some(Value::Obj(item)) = json::get(ai_items, key) else {
                panic!("missing answer_item {key}");
            };
            let Some(Value::Str(work)) = json::get(item, "work") else {
                panic!("missing work in {key}");
            };
            let Some(Value::Str(what)) = json::get(item, "what") else {
                panic!("missing what in {key}");
            };
            assert!(work.contains("On Enterprise: "), "missing On Enterprise closer in {key}");
            for bad in [
                "open-tier",
                "secure-tier",
                "plain holds",
                "inert-extension table",
                "kernel/declarations/python-flask/README.md",
                "factory_external_call_conditions",
                "no_routing_hook_or_guard_effect",
                "machinery: as_sent",
                "stated_factory_external_calls",
            ] {
                assert!(!what.contains(bad) && !work.contains(bad), "internal/barred term {bad} in {key}");
            }
        }
        let claims_txt = std::str::from_utf8(&claims_bytes).expect("utf8");
        assert!(!claims_txt.contains("Nothing was checked"));

        let readme = std::fs::read_to_string(root.join("declarations/python-flask/README.md"))
            .expect("read declarations/python-flask/README.md");
        assert!(readme.contains("## factory_external_call_conditions"));
        assert!(readme.contains(EXPECTED_3_5_PARAGRAPH));
        for fname in ["ROWS.json", "LISTING.json", "DECLARED-FORM-TABLE.json", "README.md"] {
            assert!(readme.contains(&format!("`{fname}`")), "missing folder file {fname} in README.md");
        }

        let rows_bytes = std::fs::read(root.join("declarations/python-flask/ROWS.json"))
            .expect("read ROWS.json");
        let Value::Obj(rows_doc) = json::parse_unique(&rows_bytes).expect("parse ROWS.json") else {
            panic!("ROWS.json not object");
        };
        let Some(Value::Arr(rows)) = json::get(&rows_doc, "rows") else {
            panic!("ROWS.json rows missing");
        };
        let top_keys = rows.iter().find_map(|r| {
            let Value::Obj(o) = r else { return None };
            let is_top = matches!(json::get(o, "at"), Some(Value::Arr(a)) if a.is_empty());
            let is_kw = matches!(json::get(o, "keyword"), Some(Value::Str(s)) if s == "keys_within");
            if is_top && is_kw {
                match json::get(o, "literal") {
                    Some(Value::Arr(ks)) => Some(ks.clone()),
                    _ => None,
                }
            } else {
                None
            }
        }).expect("top-level keys_within row");
        assert_eq!(top_keys.len(), 34);
        for k in &top_keys {
            let Value::Str(name) = k else { panic!("key not string") };
            assert!(readme.contains(&format!("`{name}`")), "missing admitted member {name} in README.md");
        }
    }

    #[test]
    fn flask_stated_calls_max_bytes_fits_string_bound() {
        use crate::declaration::{Pattern, admits};
        let max_call_s = format!("{}.py:999999", "a".repeat(255));
        assert_eq!(max_call_s.len(), 265);
        assert!(admits(Pattern::PythonFileLine, &max_call_s));
        assert!(!admits(Pattern::PythonFileLine, &format!("{}.py:999999", "a".repeat(256))));
        assert!(!admits(Pattern::PythonFileLine, "a.py:1000000"));
        assert!(!admits(Pattern::PythonFileLine, "é.py:1"));

        let max_callee_s = "a".repeat(64);
        assert_eq!(max_callee_s.len(), 64);
        assert!(admits(Pattern::Label64, &max_callee_s));
        assert!(!admits(Pattern::Label64, &"a".repeat(65)));
        assert!(!admits(Pattern::Label64, "é"));

        let item_len = max_call_s.len() + 1 + max_callee_s.len(); // "<call> <callee>" = 330
        let max_items = 12;
        let max_joined = max_items * item_len + (max_items - 1) * 2;
        assert_eq!(max_joined, 3982);
        assert!(max_joined <= super::STRING_BOUND);
    }
}
