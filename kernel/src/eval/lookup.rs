//! The lookup's three ways keyed on values: an operand of a kind that the read fills, before any row runs, from the
//! other facts of the same document found by a key of value pairs. Its declaration is held when the vocabulary list
//! is checked (`parse_listing`, `parse_lookups`, read inside a kind's entry, and `check_list`, over the checked list);
//! its fill is made at the read of the facts document (`fill`), after the document's own checks and before any row
//! runs.
//!
//! A kind may say how its list is read (`listing`): absent, the kind is read from source; `document`, a document's
//! listing of something else; `declared`, a customer's declaration or a table of ours, with `omit` saying whether the
//! list can be left out (`may`) or not (`never`). Every kind asks the gaps that withhold it, whatever its listing,
//! each by `kind_wide` (`withholding`). A list that declares its listing and that a kind-wide gap withholds is
//! withheld: it is not whole, whatever says it is whole (an operand of the asker at its word, or `always`), and a
//! lookup into it reads nothing that only a whole list gives: a membership reads its `some` word where a fact agrees
//! and null where none does, never its `none` word; a copy reads null; a count reads null, and the read asks no check
//! of its number against the facts or the gaps of that list, so no gap refuses the document there. A KNOWN COUNT
//! THAT IS A NUMBER INTO A KIND READ FROM SOURCE is refused where a kind-wide gap withholds that kind
//! (`lookup_count_over_gap`, `count`); a gap at the extent `fact` of an unsafe shape is kind-wide, so such a count is
//! refused over it as over any kind-wide gap. A gap's shape turns one thing more of the count's checks: into a kind
//! that declares its listing, a gap of an unsafe shape withholds the list, so the count's second check, its number
//! above the facts that agree or may agree (`lookup_count_above_bound`), is not asked, where beside a gap of a safe
//! shape, which takes no part, it is asked; and into a kind read from source, where both would stand, the refusal
//! over the gap is met before the one of the number above its bound. Those are the refusals of the read that a gap's
//! shape can turn.
//!
//! A GAP's EXTENT IS READ AGAINST THE WORD OF ONE FACT BY ONE FUNCTION, `named_fact` (with `kind_wide`, its
//! negation), which says of a gap of the document whether it is kind-wide and, where it is not, which fact it names;
//! a lookup's read and the test of an empty relation's whole ask it through `withholding`, and the row's cover asks
//! it (kernel/src/eval/run.rs, `gaps_of`). In kernel/src/eval one other line reads a gap's extent: the load's check of
//! the form (kernel/src/eval/values.rs, `check_gap`), which holds it among its construct's extents and compares it
//! with no word; outside kernel/src/eval the makers read the gaps they write by rules of their own and ask neither.
//! A gap is kind-wide unless its extent operand holds `fact`, its kind's one reference to the withheld fact (as
//! kernel/src/eval/values.rs `check_gap` finds it) holds a text that is the id of exactly one fact of the document,
//! that fact is of the gap's withheld kind, and it is not known (any status but known) or is known and holds null on
//! at least one operand. A gap that is not kind-wide takes no part in a lookup or in the test of an empty relation's
//! whole: the fact it names stands in the list as the document wrote it, and a lookup reads it as any fact (a fact
//! that holds null on a key of the lookup may agree). It still withholds its kind from a row: it covers every row
//! that reads that kind but a row of the fourteenth operator over it as its relation whose key holds none of
//! `status`, `reason` and `certificate` and is not null on the named fact (kernel/src/eval/run.rs, `covering`). Every other gap withholds its kind at its widest. The null may
//! stand on any operand of the named fact: the kinds form gives no role to the operand that names a gap's field.
//!
//! A membership names the kind looked in by its id, a key of one to four pairs (an operand of the asker, an operand
//! of the kind looked in), the word it reads where a fact agrees (`some`) and the word where none is written
//! (`none`), and, for a list that declares its listing, what says the list is whole: an operand of the asker at one
//! word of its closed list, or `always` for a list that cannot be left out.
//!
//! A copy names the kind looked in, a key of one to four pairs of operands, and the operand of the kind looked in
//! that it copies (`take`), an integer operand among them; it declares no `none` word. A copy by part of the identity
//! into a document's listing or a declared list that can be left out names that list's whole (`whole`) as a membership does,
//! under the same checks; any other copy names none. A count's name is an integer operand of the asker, which the
//! maker writes and which says it counts the facts of the kind looked in (`in`) that agree with its key: none to
//! four pairs, each an operand of the asker or a literal of the counted operand's type against an operand of the
//! counted kind. On every way a pair's left side may be a literal (`{"literal": V, "in": R}`): a word for a string
//! operand R, inside R's closed list where it has one, or a boolean for a boolean R; the read sets it against R as it
//! sets an operand of the asker. A pair's asker side may name one copy declared before the lookup on the same kind,
//! itself keyed on operands and literals only (the depth of two): the read fills a kind's lookups in declaration
//! order, and the later lookup reads that copy's fill, null where it is null. A key on an earlier membership and a
//! deeper key are refused, a count keyed on a copy is refused as not built, and so are a key on a reference, a key
//! whose left side is the asker's own id or is spelled `copy`, an integer side, a closure kind, a holder, a measure
//! and a named function.
//!
//! A row of the fourteenth operator may test a membership or a copy the read fills (kernel/src/eval/run.rs hands it
//! the fills; no row of any other operator reads one). The load holds the rule on a line that reads a membership's
//! `none` word (kernel/src/eval/admit.rs, by each word's reading in the words file), and the rule on a line that
//! tests a copy by part of the identity into a list that can be left out, or a lookup keyed on one: the line tests
//! that list's whole. No row reads a count's fill.

use super::kinds::{shown, KindDecl, KindList, Operand, OperandType, Sort, Writer, FIXED};
use super::pattern::Pattern;
use super::types::{Fact, FactValue, Status};
use super::values::Stop;
use super::Refusal;
use crate::json::{self, Value};
use std::collections::hash_map::Entry;
use std::collections::HashMap;

/// The cap: the most ids one lookup records for one fact, counting facts that agree or may agree and gaps that
/// withhold the kind looked in. Past it the lookup is null and its record says the cap was passed and keeps no ids.
/// The figure is the first served rule set's own line; the operators' file does not carry it yet.
pub const MAX_LOOKUP_IDS: usize = 64;
/// The cap's id, as a record that passed it names it.
pub const CAP_ID: &str = "max_lookup_ids";
/// The extent that names one fact: a gap at it that names one fact of a safe shape is not kind-wide (`named_fact`)
/// and takes no part in a lookup or the test of an empty relation's whole; a row's cover reads it (run.rs, `covering`).
pub const FACT_EXTENT: &str = "fact";

const IDENT: &str = "^[a-z][a-z0-9_]{0,63}$";
const KIND: &str = "^[a-z][a-z0-9]{0,7}\\.[a-z][a-z0-9_]{0,63}$";
const WORD: &str = "^[A-Za-z0-9][A-Za-z0-9_.-]{0,63}$";
const LOOKUP_KEYS: [&str; 8] = ["name", "way", "in", "key", "some", "none", "whole", "take"];
const MEMBER_REQUIRED: [&str; 6] = ["name", "way", "in", "key", "some", "none"];
const COPY_REQUIRED: [&str; 5] = ["name", "way", "in", "key", "take"];
const COUNT_REQUIRED: [&str; 4] = ["name", "way", "in", "key"];
const PAIR_KEYS: [&str; 2] = ["asker", "in"];
/// A pair's left side that names the asker's own id, and one spelled `copy`: each not built (an earlier copy is named as
/// `asker`).
const PAIR_OWN_ID: &str = "own_id";
const PAIR_COPY: &str = "copy";
const LITERAL: &str = "literal";
const WHOLE_KEYS: [&str; 2] = ["operand", "at"];
/// The word for a list whole by its nature.
pub const ALWAYS: &str = "always";

/// The three ways a lookup reads.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Way {
    /// A membership: `some` where a fact agrees, `none` where none is written.
    Member,
    /// A copy of the operand `take` of the one fact that agrees.
    Copy { take: String },
    /// A count: the lookup's name is an integer operand of the asker, written by the maker, that says it counts the
    /// facts of the kind looked in by the key; the read holds the number written.
    Count,
}

/// A key's left side: an operand of the asker, or a literal of the right side's type (every way).
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Left {
    Operand(String),
    Literal(FactValue),
}

/// How a kind's list is read.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Listing {
    /// Read from source: no listing word.
    Source,
    /// A document's listing of something else (`document`).
    Document,
    /// A customer's declaration or a pinned table (`declared`); `omit_may` where its list can be left out.
    Declared { omit_may: bool },
}

/// What says a list is whole.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Whole {
    Always,
    At { operand: String, word: String },
}

/// A lookup a kind declares: a membership, a copy or a count.
#[derive(Clone, Debug)]
pub struct Member {
    pub name: String,
    pub way: Way,
    pub in_kind: String,
    /// (the asker's side, an operand of the kind looked in), in the declaration's order.
    pub key: Vec<(Left, String)>,
    /// A membership's two words; empty on a copy and a count.
    pub some: String,
    pub none: String,
    pub whole: Option<Whole>,
}

/// One refusal of a lookup's declaration or of the read it makes, each by its own code and line.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum LookupWay {
    ListingWord,
    ListingOmit,
    LookupsForm,
    NameTaken,
    WayUnknown,
    NotBuiltClosure,
    NotBuiltClosureCount,
    NotBuiltHolder,
    NotBuiltMeasure,
    NotBuiltFunction,
    WayKey,
    CopyNone,
    TakeUndeclared,
    CountOperand,
    KeyLiteralSide,
    KeyLiteralType,
    KeyLiteralOutside,
    CountNeverNull,
    CountBelowZero,
    CountOverNotKnown,
    CountMayAgree,
    CountOverGap,
    CountAboveBound,
    KeyLength,
    CountKeyLength,
    KeyPairForm,
    NotBuiltKeyOwnId,
    NotBuiltKeyCopy,
    NotBuiltReferenceKey,
    LiteralNotWord,
    LiteralsOne,
    WholeForm,
    IntoUndeclared,
    IntoGapKind,
    IntoEmitted,
    OnEmitted,
    OnGapKind,
    KeyAskerUndeclared,
    KeyInUndeclared,
    KeySideNote,
    KeyTypesDiffer,
    NotBuiltIntegerKey,
    KeyRightTwice,
    WholeOnSource,
    WholeAbsent,
    WholeAlwaysMayOmit,
    WholeNotAlways,
    WholeOperandUndeclared,
    WholeWordOutside,
    CopyWholeAbsent,
    CopyWholeOwesNone,
    KeyCopyDepth,
    KeyOnMembership,
    NotBuiltCountKeyCopy,
    IdentityTwice,
    AskerIdentityTwice,
    EmptyForm,
    EmptyGapsNotSource,
    EmptyAlwaysNotNever,
    EmptyFactNotListed,
    EmptyOnEmitted,
    EmptyKindUnknown,
    EmptyKindItself,
    EmptyKindNotListedMaker,
    EmptyKindOpenIdentity,
    EmptyOperandUndeclared,
    EmptyWordOutside,
    EmptyWorkWithoutId,
    EmptyWorkNotWorkKind,
    EmptyNoneAbsent,
    EmptyNoneNotWorkKind,
}

impl LookupWay {
    pub fn code(self) -> &'static str {
        match self {
            LookupWay::ListingWord => "listing_word",
            LookupWay::ListingOmit => "listing_omit",
            LookupWay::LookupsForm => "lookups_form",
            LookupWay::NameTaken => "lookup_name_taken",
            LookupWay::WayUnknown => "lookup_way_unknown",
            LookupWay::NotBuiltClosure => "lookup_not_built_closure",
            LookupWay::NotBuiltClosureCount => "lookup_not_built_closure_count",
            LookupWay::NotBuiltHolder => "lookup_not_built_holder",
            LookupWay::NotBuiltMeasure => "lookup_not_built_measure",
            LookupWay::NotBuiltFunction => "lookup_not_built_function",
            LookupWay::WayKey => "lookup_way_key",
            LookupWay::CopyNone => "lookup_copy_none",
            LookupWay::TakeUndeclared => "lookup_take_undeclared",
            LookupWay::CountOperand => "lookup_count_operand",
            LookupWay::KeyLiteralSide => "lookup_key_literal_side",
            LookupWay::KeyLiteralType => "lookup_key_literal_type",
            LookupWay::KeyLiteralOutside => "lookup_key_literal_outside",
            LookupWay::CountNeverNull => "lookup_count_never_null",
            LookupWay::CountBelowZero => "lookup_count_below_zero",
            LookupWay::CountOverNotKnown => "lookup_count_over_not_known",
            LookupWay::CountMayAgree => "lookup_count_may_agree",
            LookupWay::CountOverGap => "lookup_count_over_gap",
            LookupWay::CountAboveBound => "lookup_count_above_bound",
            LookupWay::KeyLength => "lookup_key_length",
            LookupWay::CountKeyLength => "lookup_count_key_length",
            LookupWay::KeyPairForm => "lookup_key_pair_form",
            LookupWay::NotBuiltKeyOwnId => "lookup_not_built_key_own_id",
            LookupWay::NotBuiltKeyCopy => "lookup_not_built_key_copy",
            LookupWay::NotBuiltReferenceKey => "lookup_not_built_reference_key",
            LookupWay::LiteralNotWord => "lookup_literal_not_word",
            LookupWay::LiteralsOne => "lookup_literals_one",
            LookupWay::WholeForm => "lookup_whole_form",
            LookupWay::IntoUndeclared => "lookup_into_undeclared",
            LookupWay::IntoGapKind => "lookup_into_gap_kind",
            LookupWay::IntoEmitted => "lookup_into_emitted",
            LookupWay::OnEmitted => "lookup_on_emitted",
            LookupWay::OnGapKind => "lookup_on_gap_kind",
            LookupWay::KeyAskerUndeclared => "lookup_key_asker_undeclared",
            LookupWay::KeyInUndeclared => "lookup_key_in_undeclared",
            LookupWay::KeySideNote => "lookup_key_side_note",
            LookupWay::KeyTypesDiffer => "lookup_key_types_differ",
            LookupWay::NotBuiltIntegerKey => "lookup_not_built_integer_key",
            LookupWay::KeyRightTwice => "lookup_key_right_twice",
            LookupWay::WholeOnSource => "lookup_whole_on_source",
            LookupWay::WholeAbsent => "lookup_whole_absent",
            LookupWay::WholeAlwaysMayOmit => "lookup_whole_always_may_omit",
            LookupWay::WholeNotAlways => "lookup_whole_not_always",
            LookupWay::WholeOperandUndeclared => "lookup_whole_operand_undeclared",
            LookupWay::WholeWordOutside => "lookup_whole_word_outside",
            LookupWay::CopyWholeAbsent => "lookup_copy_whole_absent",
            LookupWay::CopyWholeOwesNone => "lookup_copy_whole_owes_none",
            LookupWay::KeyCopyDepth => "lookup_key_copy_depth",
            LookupWay::KeyOnMembership => "lookup_key_on_membership",
            LookupWay::NotBuiltCountKeyCopy => "lookup_not_built_count_key_copy",
            LookupWay::IdentityTwice => "lookup_identity_twice",
            LookupWay::AskerIdentityTwice => "asker_identity_twice",
            LookupWay::EmptyForm => "empty_form",
            LookupWay::EmptyGapsNotSource => "empty_gaps_not_source",
            LookupWay::EmptyAlwaysNotNever => "empty_always_not_never",
            LookupWay::EmptyFactNotListed => "empty_fact_not_listed",
            LookupWay::EmptyOnEmitted => "empty_on_emitted",
            LookupWay::EmptyKindUnknown => "empty_kind_unknown",
            LookupWay::EmptyKindItself => "empty_kind_itself",
            LookupWay::EmptyKindNotListedMaker => "empty_kind_not_listed_maker",
            LookupWay::EmptyKindOpenIdentity => "empty_kind_open_identity",
            LookupWay::EmptyOperandUndeclared => "empty_operand_undeclared",
            LookupWay::EmptyWordOutside => "empty_word_outside",
            LookupWay::EmptyWorkWithoutId => "empty_work_without_id",
            LookupWay::EmptyWorkNotWorkKind => "empty_work_not_work_kind",
            LookupWay::EmptyNoneAbsent => "empty_none_absent",
            LookupWay::EmptyNoneNotWorkKind => "empty_none_not_work_kind",
        }
    }

    pub fn text(self) -> &'static str {
        match self {
            LookupWay::ListingWord => "listing is neither document nor declared",
            LookupWay::ListingOmit => "omit is may or never on a kind whose listing is declared, and on no other",
            LookupWay::LookupsForm => "lookups is not a non-empty list of objects",
            LookupWay::NameTaken => "the lookup's name is a fixed field's, an operand's of its kind or another lookup's",
            LookupWay::WayUnknown => "the lookup's way is not member, copy or count",
            LookupWay::NotBuiltClosure => "a lookup into a closure kind made by a walk is not built at this head",
            LookupWay::NotBuiltClosureCount => "a count of a closure kind is not built at this head",
            LookupWay::NotBuiltHolder => "a lookup's holder is not built at this head",
            LookupWay::NotBuiltMeasure => "a lookup that names a measure is not built at this head",
            LookupWay::NotBuiltFunction => "a lookup that names a named function is not built at this head",
            LookupWay::WayKey => "the lookup carries a key its way does not take",
            LookupWay::CopyNone => "a copy declares a none literal",
            LookupWay::TakeUndeclared => "the copy's take is no operand of the kind looked in, or is a note",
            LookupWay::CountOperand => "a count's name is no integer operand of the asker that is not a note and copies no count kind",
            LookupWay::KeyLiteralSide => "a literal on the looked-in fact's side of a key",
            LookupWay::KeyLiteralType => "a key's literal is no value of the type of the right operand it is set against",
            LookupWay::KeyLiteralOutside => "a key's literal is no word of the closed list of the right operand",
            LookupWay::CountNeverNull => "a count declared never null whose key sets a side that may be null",
            LookupWay::CountBelowZero => "a count operand holds a number below zero",
            LookupWay::CountOverNotKnown => "a known count over an entry it may count that is not known",
            LookupWay::CountMayAgree => "a count that is a number beside a known fact of the counted kind that may agree",
            LookupWay::CountOverGap => "a known count over a gap that covers or may cover its place",
            LookupWay::CountAboveBound => "a known count above the number of facts of its kind that agree or may agree with its key",
            LookupWay::KeyLength => "the key is not a list of one to four pairs",
            LookupWay::CountKeyLength => "a count's key is not a list of none to four pairs",
            LookupWay::KeyPairForm => "a key pair is not an object of the two keys asker and in, each an operand's name",
            LookupWay::NotBuiltKeyOwnId => "a key whose left side is the asker's own id is not built at this head",
            LookupWay::NotBuiltKeyCopy => "a key pair whose left side is spelled copy is not built at this head (an earlier copy stands as asker)",
            LookupWay::NotBuiltReferenceKey => "a key on a reference (the looked-in fact's own id) is not built at this head",
            LookupWay::LiteralNotWord => "some or none is not a word",
            LookupWay::LiteralsOne => "the membership's some and none are one literal",
            LookupWay::WholeForm => "whole is neither always nor an object of the two keys operand and at",
            LookupWay::IntoUndeclared => "the kind looked in is no kind of the list",
            LookupWay::IntoGapKind => "a lookup into the gap kind",
            LookupWay::IntoEmitted => "a lookup into a kind a row emits",
            LookupWay::OnEmitted => "a lookup on a kind a row emits",
            LookupWay::OnGapKind => "a lookup on the gap kind",
            LookupWay::KeyAskerUndeclared => "a key's left side is no operand of the asker",
            LookupWay::KeyInUndeclared => "a key's right side is no operand of the kind looked in",
            LookupWay::KeySideNote => "a key's side is a note",
            LookupWay::KeyTypesDiffer => "a key pair of two types",
            LookupWay::NotBuiltIntegerKey => "a key's side is an integer operand, whose word (a count or a number of the fact's own node) is not built at this head",
            LookupWay::KeyRightTwice => "a key gives one right side twice",
            LookupWay::WholeOnSource => "whole written on a lookup into a kind read from source",
            LookupWay::WholeAbsent => "no whole on a lookup into a kind that declares its listing",
            LookupWay::WholeAlwaysMayOmit => "whole always into a document's listing or a declared list that can be left out",
            LookupWay::WholeNotAlways => "whole into a declared list that cannot be left out is not always",
            LookupWay::WholeOperandUndeclared => "whole's operand is no string operand of the asker with a closed list",
            LookupWay::WholeWordOutside => "whole's word is outside its operand's closed list",
            LookupWay::CopyWholeAbsent => "no whole on a copy by part of the identity into a document's listing or a declared list that can be left out",
            LookupWay::CopyWholeOwesNone => "whole written on a copy that owes none (by the whole identity, or into a declared list that cannot be left out)",
            LookupWay::KeyCopyDepth => "a key's left side is an earlier copy that is itself keyed on an earlier copy (the depth is pinned at two)",
            LookupWay::KeyOnMembership => "a key's left side is an earlier membership",
            LookupWay::NotBuiltCountKeyCopy => "a count keyed on an earlier copy is not built at this head",
            LookupWay::IdentityTwice => "two written facts of one kind looked in agree on every identity operand",
            LookupWay::AskerIdentityTwice => "two written facts of one kind that declares a lookup agree on every identity operand",
            LookupWay::EmptyForm => "empty is not gaps, always or an object of exactly kind, operand, word and none, none optional",
            LookupWay::EmptyGapsNotSource => "empty gaps on a kind that is not read from source",
            LookupWay::EmptyAlwaysNotNever => "empty always on a kind that is not a declared list that cannot be left out",
            LookupWay::EmptyFactNotListed => "empty names a fact on a kind read from source or on a declared list that cannot be left out",
            LookupWay::EmptyOnEmitted => "empty on a kind a row emits",
            LookupWay::EmptyKindUnknown => "the kind empty names is no kind of the list",
            LookupWay::EmptyKindItself => "the kind empty names is the kind itself",
            LookupWay::EmptyKindNotListedMaker => "the kind empty names is not written by a fact-maker or does not declare its listing",
            LookupWay::EmptyKindOpenIdentity => "an identity operand of the kind empty names has no closed list",
            LookupWay::EmptyOperandUndeclared => "the operand empty names is not a string operand with a closed list that the named kind's maker writes",
            LookupWay::EmptyWordOutside => "the word empty names is not a word of the operand's closed list",
            LookupWay::EmptyWorkWithoutId => "a word of the closed list of the operand empty names, other than the word it names, has no work id on that operand",
            LookupWay::EmptyWorkNotWorkKind => "a work id on an operand is no id of the form's work_kinds",
            LookupWay::EmptyNoneAbsent => "empty names a fact and holds no work id for the case that no known fact of the named kind stands",
            LookupWay::EmptyNoneNotWorkKind => "the work id empty holds for the case that no known fact of the named kind stands is no id of the form's work_kinds",
        }
    }

    pub fn line(self) -> String {
        format!("{}: {}", self.code(), self.text())
    }
}

fn matches(pattern: &str, s: &str) -> bool {
    Pattern::compile(pattern).matches(s)
}

fn word_of(m: &[(String, Value)], key: &str, pattern: &str) -> Option<String> {
    match json::get(m, key) {
        Some(Value::Str(s)) if matches(pattern, s) => Some(s.clone()),
        _ => None,
    }
}

/// A kind entry's `listing` and `omit`, as read inside the kind's entry.
pub fn parse_listing(m: &[(String, Value)], what: &str) -> Result<Listing, String> {
    let listing = match json::get(m, "listing") {
        None => Listing::Source,
        Some(Value::Str(s)) if s == "document" => Listing::Document,
        Some(Value::Str(s)) if s == "declared" => match json::get(m, "omit") {
            Some(Value::Str(o)) if o == "may" => Listing::Declared { omit_may: true },
            Some(Value::Str(o)) if o == "never" => Listing::Declared { omit_may: false },
            _ => return Err(format!("{what}: {}", LookupWay::ListingOmit.line())),
        },
        Some(_) => return Err(format!("{what}: {}", LookupWay::ListingWord.line())),
    };
    if !matches!(listing, Listing::Declared { .. }) && json::get(m, "omit").is_some() {
        return Err(format!("{what}: {}", LookupWay::ListingOmit.line()));
    }
    Ok(listing)
}

/// What a kind's own declaration says of its list when it holds no fact (`empty`), of three shapes: whole by the
/// gaps (`gaps`, a kind read from source), whole by its nature (`always`, a declared list that cannot be left out), or
/// whole where every fact of a named kind holds a named operand at a named word. A kind that says none is never empty.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Empty {
    Gaps,
    Always,
    /// `none`: the work_kinds id the claims word gives every entry of a withheld row that names no word of a known
    /// fact; none where the member holds none, which the load refuses (`check_empty`).
    At { kind: String, operand: String, word: String, none: Option<String> },
}

/// The word of the first shape, and the keys of the third.
pub const GAPS: &str = "gaps";
const EMPTY_KEYS: [&str; 4] = ["kind", "operand", "word", "none"];

/// A kind entry's `empty`, as read inside the kind's entry: absent, or one of its three shapes and no other.
pub fn parse_empty(m: &[(String, Value)], what: &str) -> Result<Option<Empty>, String> {
    let bad = || Err(format!("{what}: {}", LookupWay::EmptyForm.line()));
    match json::get(m, "empty") {
        None => Ok(None),
        Some(Value::Str(s)) if s == GAPS => Ok(Some(Empty::Gaps)),
        Some(Value::Str(s)) if s == ALWAYS => Ok(Some(Empty::Always)),
        Some(Value::Obj(e)) => {
            let has_none = json::get(e, "none").is_some();
            if e.len() != EMPTY_KEYS.len() - usize::from(!has_none) || !e.iter().all(|(k, _)| EMPTY_KEYS.contains(&k.as_str())) {
                return bad();
            }
            let none = match json::get(e, "none") {
                None => None,
                Some(_) => match word_of(e, "none", IDENT) {
                    Some(n) => Some(n),
                    None => return bad(),
                },
            };
            match (word_of(e, "kind", KIND), word_of(e, "operand", IDENT), word_of(e, "word", WORD)) {
                (Some(kind), Some(operand), Some(word)) => Ok(Some(Empty::At { kind, operand, word, none })),
                _ => bad(),
            }
        }
        Some(_) => bad(),
    }
}

/// Every kind's `empty`, held against the checked list. (E1) the shape fits the kind: `gaps` on a kind read from
/// source, `always` on a declared list that cannot be left out, a named fact on a document's listing or a declared
/// list that can be left out; and a kind a row emits declares none. (E2) the named kind is a kind of the list, not the
/// kind itself, written by a fact-maker and declaring its listing, and every operand of its identity has a closed
/// list. (E3) the named operand is a string operand of the named kind, no note and no count's copy, with a closed
/// list that holds the named word. (E4) the named operand's work table: an id beside every word of its closed list
/// other than the named word, each an id of the form's work_kinds; and on the member its own id for the case that no
/// known fact of the named kind stands (`none`), an id of work_kinds. An id the table holds beside the named word
/// itself is held to work_kinds and read by no withholding of this member.
pub fn check_empty(kinds: &KindList) -> Result<(), Refusal> {
    let work_kinds: Vec<String> = super::kinds::work_kinds();
    // every id of every operand's work table is a work_kinds id, whether or not an `empty` names the operand
    for k in kinds.files.iter().flat_map(|f| f.kinds.iter()) {
        for o in &k.operands {
            if let Some((w, id)) = o.work.iter().find(|(_, id)| !work_kinds.contains(id)) {
                let way = LookupWay::EmptyWorkNotWorkKind;
                let at = format!("operand {}.{}, word {}, id {}", k.id, o.name, shown(w), shown(id));
                return Err(Refusal::document(format!("the vocabulary list: kind {}: {} ({at})", k.id, way.line())));
            }
        }
    }
    for k in kinds.files.iter().flat_map(|f| f.kinds.iter()) {
        let e = match &k.empty {
            Some(e) => e,
            None => continue,
        };
        let refuse = |w: LookupWay| -> Result<(), Refusal> {
            Err(Refusal::document(format!("the vocabulary list: kind {}: {}", k.id, w.line())))
        };
        if k.writer == Writer::Evaluator {
            return refuse(LookupWay::EmptyOnEmitted);
        }
        match (e, &k.listing) {
            (Empty::Gaps, Listing::Source) => {}
            (Empty::Gaps, _) => return refuse(LookupWay::EmptyGapsNotSource),
            (Empty::Always, Listing::Declared { omit_may: false }) => {}
            (Empty::Always, _) => return refuse(LookupWay::EmptyAlwaysNotNever),
            (Empty::At { .. }, Listing::Document) | (Empty::At { .. }, Listing::Declared { omit_may: true }) => {}
            (Empty::At { .. }, _) => return refuse(LookupWay::EmptyFactNotListed),
        }
        if let Empty::At { kind, operand, word, none } = e {
            let n = match decl(kinds, kind) {
                Some(n) => n,
                None => return refuse(LookupWay::EmptyKindUnknown),
            };
            if n.id == k.id {
                return refuse(LookupWay::EmptyKindItself);
            }
            if n.writer != Writer::FactMaker || n.listing == Listing::Source || is_gap_kind(n) {
                return refuse(LookupWay::EmptyKindNotListedMaker);
            }
            if n.operands.iter().any(|o| o.sort == Sort::Identity && o.words.is_none()) {
                return refuse(LookupWay::EmptyKindOpenIdentity);
            }
            let o = match n.operands.iter().find(|o| &o.name == operand) {
                Some(o) if o.ty == OperandType::String && o.sort != Sort::Note && o.copy_of.is_none() && o.words.is_some() => o,
                _ => return refuse(LookupWay::EmptyOperandUndeclared),
            };
            if !o.words.as_ref().is_some_and(|ws| ws.iter().any(|w| w == word)) {
                return refuse(LookupWay::EmptyWordOutside);
            }
            let named = |w: LookupWay, at: String| -> Result<(), Refusal> {
                Err(Refusal::document(format!("the vocabulary list: kind {}: {} ({at})", k.id, w.line())))
            };
            for w in o.words.iter().flatten() {
                if w != word && !o.work.iter().any(|(x, _)| x == w) {
                    return named(LookupWay::EmptyWorkWithoutId, format!("operand {}.{}, word {}", n.id, o.name, shown(w)));
                }
            }
            match none {
                None => return named(LookupWay::EmptyNoneAbsent, format!("the member empty {}.{}={}", n.id, o.name, shown(word))),
                Some(id) if !work_kinds.contains(id) => {
                    return named(LookupWay::EmptyNoneNotWorkKind, format!("the member empty {}.{}={}, none {}", n.id, o.name, shown(word), shown(id)))
                }
                Some(_) => {}
            }
        }
    }
    Ok(())
}

/// The keys of a lookup entry that name a part of the form this unit does not build, each refused by its own line.
fn not_built_key(k: &str, count: bool) -> Option<LookupWay> {
    match k {
        "closure" if count => Some(LookupWay::NotBuiltClosureCount),
        "closure" => Some(LookupWay::NotBuiltClosure),
        "holder" => Some(LookupWay::NotBuiltHolder),
        "measure" => Some(LookupWay::NotBuiltMeasure),
        "function" => Some(LookupWay::NotBuiltFunction),
        _ => None,
    }
}

/// A kind entry's `lookups`, as read inside the kind's entry: the form of each, held without the rest of the list.
pub fn parse_lookups(m: &[(String, Value)], what: &str, operand_names: &[String]) -> Result<Vec<Member>, String> {
    let items = match json::get(m, "lookups") {
        None => return Ok(Vec::new()),
        Some(Value::Arr(xs)) if !xs.is_empty() => xs,
        Some(_) => return Err(format!("{what}: {}", LookupWay::LookupsForm.line())),
    };
    let mut out: Vec<Member> = Vec::new();
    for (n, x) in items.iter().enumerate() {
        let at = format!("{what}: lookup {}", n + 1);
        let lm = match x {
            Value::Obj(lm) => lm.as_slice(),
            _ => return Err(format!("{what}: {}", LookupWay::LookupsForm.line())),
        };
        let is_count = matches!(json::get(lm, "way"), Some(Value::Str(s)) if s == "count");
        for (k, _) in lm {
            if let Some(w) = not_built_key(k, is_count) {
                return Err(format!("{at}: {}", w.line()));
            }
            if !LOOKUP_KEYS.contains(&k.as_str()) {
                return Err(format!("{at}: unknown key {}", shown(k)));
            }
        }
        let name = match word_of(lm, "name", IDENT) {
            Some(s) => s,
            None => return Err(format!("{at}: name is not a string of {IDENT}")),
        };
        let at = format!("{what}: lookup {name}");
        let (required, not_taken): (&[&str], &[&str]) = match json::get(lm, "way") {
            Some(Value::Str(s)) if s == "member" => (&MEMBER_REQUIRED, &["take"]),
            Some(Value::Str(s)) if s == "copy" => {
                if json::get(lm, "none").is_some() {
                    return Err(format!("{at}: {}", LookupWay::CopyNone.line()));
                }
                (&COPY_REQUIRED, &["some"])
            }
            Some(Value::Str(s)) if s == "count" => (&COUNT_REQUIRED, &["some", "none", "whole", "take"]),
            _ => return Err(format!("{at}: {}", LookupWay::WayUnknown.line())),
        };
        if not_taken.iter().any(|k| json::get(lm, k).is_some()) {
            return Err(format!("{at}: {}", LookupWay::WayKey.line()));
        }
        for k in required {
            if json::get(lm, k).is_none() {
                return Err(format!("{at}: no key {k}"));
            }
        }
        // a count's name is the asker's integer operand it says of (held in check_list); a membership's or a copy's
        // is no operand's of its kind
        let operand_taken = !is_count && operand_names.contains(&name);
        if FIXED.contains(&name.as_str()) || operand_taken || out.iter().any(|o| o.name == name) {
            return Err(format!("{at}: {}", LookupWay::NameTaken.line()));
        }
        let in_kind = match word_of(lm, "in", KIND) {
            Some(s) => s,
            None => return Err(format!("{at}: in is not a kind id of {KIND}")),
        };
        let least = if is_count { 0 } else { 1 };
        let pairs = match json::get(lm, "key") {
            Some(Value::Arr(ps)) if (least..=4).contains(&ps.len()) => ps,
            _ if is_count => return Err(format!("{at}: {}", LookupWay::CountKeyLength.line())),
            _ => return Err(format!("{at}: {}", LookupWay::KeyLength.line())),
        };
        let mut key: Vec<(Left, String)> = Vec::new();
        for (pn, p) in pairs.iter().enumerate() {
            let pm = match p {
                Value::Obj(pm) => pm.as_slice(),
                _ => return Err(format!("{at}: {}", LookupWay::KeyPairForm.line())),
            };
            // the pair by its place in the key, for the refusals of a pair's left side
            let pat = format!("{at}: pair {}", pn + 1);
            if json::get(pm, PAIR_OWN_ID).is_some() {
                return Err(format!("{pat}: {}", LookupWay::NotBuiltKeyOwnId.line()));
            }
            if json::get(pm, PAIR_COPY).is_some() {
                return Err(format!("{pat}: {}", LookupWay::NotBuiltKeyCopy.line()));
            }
            if let Some(lit) = json::get(pm, LITERAL) {
                if json::get(pm, "asker").is_some() && json::get(pm, "in").is_none() {
                    return Err(format!("{pat}: {}", LookupWay::KeyLiteralSide.line()));
                }
                if pm.len() != 2 || json::get(pm, "in").is_none() {
                    return Err(format!("{at}: {}", LookupWay::KeyPairForm.line()));
                }
                let v = match lit {
                    Value::Str(s) if matches(WORD, s) => FactValue::Str(s.clone()),
                    Value::Bool(b) => FactValue::Bool(*b),
                    Value::Int(s) => FactValue::Int(s.clone()),
                    _ => return Err(format!("{pat}: {}", LookupWay::KeyLiteralType.line())),
                };
                if matches!(json::get(pm, "in"), Some(Value::Str(s)) if s == "id") {
                    return Err(format!("{at}: {}", LookupWay::NotBuiltReferenceKey.line()));
                }
                match word_of(pm, "in", IDENT) {
                    Some(b) => key.push((Left::Literal(v), b)),
                    None => return Err(format!("{at}: {}", LookupWay::KeyPairForm.line())),
                }
                continue;
            }
            if pm.len() != 2 || pm.iter().any(|(k, _)| !PAIR_KEYS.contains(&k.as_str())) {
                return Err(format!("{at}: {}", LookupWay::KeyPairForm.line()));
            }
            if matches!(json::get(pm, "in"), Some(Value::Str(s)) if s == "id") {
                return Err(format!("{at}: {}", LookupWay::NotBuiltReferenceKey.line()));
            }
            if matches!(json::get(pm, "asker"), Some(Value::Str(s)) if s == "id") {
                return Err(format!("{pat}: {}", LookupWay::NotBuiltKeyOwnId.line()));
            }
            match (word_of(pm, "asker", IDENT), word_of(pm, "in", IDENT)) {
                (Some(a), Some(b)) => key.push((Left::Operand(a), b)),
                _ => return Err(format!("{at}: {}", LookupWay::KeyPairForm.line())),
            }
        }
        let way = match json::get(lm, "way") {
            Some(Value::Str(s)) if s == "copy" => match word_of(lm, "take", IDENT) {
                Some(take) => Way::Copy { take },
                None => return Err(format!("{at}: {}", LookupWay::TakeUndeclared.line())),
            },
            Some(Value::Str(s)) if s == "count" => Way::Count,
            _ => Way::Member,
        };
        if way == Way::Count {
            out.push(Member { name, way, in_kind, key, some: String::new(), none: String::new(), whole: None });
            continue;
        }
        let (some, none) = if way == Way::Member {
            match (word_of(lm, "some", WORD), word_of(lm, "none", WORD)) {
                (Some(s), Some(n)) => (s, n),
                _ => return Err(format!("{at}: {}", LookupWay::LiteralNotWord.line())),
            }
        } else {
            (String::new(), String::new())
        };
        if way == Way::Member && some.to_lowercase() == none.to_lowercase() {
            return Err(format!("{at}: {}", LookupWay::LiteralsOne.line()));
        }
        // a membership's whole and a copy's, one form
        let whole = match json::get(lm, "whole") {
            None => None,
            Some(Value::Str(s)) if s == ALWAYS => Some(Whole::Always),
            Some(Value::Obj(wm)) => {
                if wm.len() != 2 || wm.iter().any(|(k, _)| !WHOLE_KEYS.contains(&k.as_str())) {
                    return Err(format!("{at}: {}", LookupWay::WholeForm.line()));
                }
                match (word_of(wm, "operand", IDENT), word_of(wm, "at", WORD)) {
                    (Some(operand), Some(word)) => Some(Whole::At { operand, word }),
                    _ => return Err(format!("{at}: {}", LookupWay::WholeForm.line())),
                }
            }
            Some(_) => return Err(format!("{at}: {}", LookupWay::WholeForm.line())),
        };
        out.push(Member { name, way, in_kind, key, some, none, whole });
    }
    Ok(out)
}

fn decl<'a>(kinds: &'a KindList, id: &str) -> Option<&'a KindDecl> {
    kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == id)
}

/// The gap kind: a kind one of whose operands names a gap construct. A gap in a taken document is known:
/// kernel/src/eval/values.rs `check_fact` refuses first a fact of a gap kind whose status is not known
/// (`gap_not_known`), before any lookup is filled, so no reader here asks a gap's status.
pub fn is_gap_kind(k: &KindDecl) -> bool {
    k.operands.iter().any(|o| o.construct_kind_operand.is_some() && o.construct_extent_operand.is_some())
}

/// Every lookup of the checked list, held against the list: the kind looked in, the key's two sides, the whole word.
pub fn check_list(kinds: &KindList) -> Result<(), Refusal> {
    for k in kinds.files.iter().flat_map(|f| f.kinds.iter()) {
        for m in &k.lookups {
            let refuse = |w: LookupWay| -> Result<(), Refusal> {
                Err(Refusal::document(format!("the vocabulary list: kind {}: lookup {}: {}", k.id, m.name, w.line())))
            };
            // a refusal of one pair's literal names the pair by its place in the key
            let refuse_pair = |p: usize, w: LookupWay| -> Result<(), Refusal> {
                let why = format!("the vocabulary list: kind {}: lookup {}: pair {}: {}", k.id, m.name, p + 1, w.line());
                Err(Refusal::document(why))
            };
            if k.writer == Writer::Evaluator {
                return refuse(LookupWay::OnEmitted);
            }
            if is_gap_kind(k) {
                return refuse(LookupWay::OnGapKind);
            }
            let b = match decl(kinds, &m.in_kind) {
                Some(b) => b,
                None => return refuse(LookupWay::IntoUndeclared),
            };
            if is_gap_kind(b) {
                return refuse(LookupWay::IntoGapKind);
            }
            if b.writer == Writer::Evaluator {
                return refuse(LookupWay::IntoEmitted);
            }
            // a count's name is an integer operand of the asker, the one the maker writes
            let counted = if m.way == Way::Count {
                match k.operands.iter().find(|o| o.name == m.name) {
                    Some(o) if o.ty == OperandType::Integer && o.sort != Sort::Note && o.copy_of.is_none() => Some(o),
                    _ => return refuse(LookupWay::CountOperand),
                }
            } else {
                None
            };
            let mut rights: Vec<&String> = Vec::new();
            let mut may_null = false;
            for (pn, (l, r)) in m.key.iter().enumerate() {
                let ro = match b.operands.iter().find(|o| &o.name == r) {
                    Some(o) => o,
                    None => return refuse(LookupWay::KeyInUndeclared),
                };
                match l {
                    Left::Operand(l) => {
                        // an operand of the asker, or one copy declared before this lookup on the same kind, itself
                        // keyed on operands and literals only (the depth of two); a later lookup's name is no operand
                        let earlier = || k.lookups.iter().take_while(|e| e.name != m.name).find(|e| &e.name == l);
                        let copied: Operand;
                        let lo = match (k.operands.iter().find(|o| &o.name == l), earlier()) {
                            (Some(o), _) => o,
                            (None, Some(e)) => match &e.way {
                                Way::Copy { take } => {
                                    if m.way == Way::Count {
                                        return refuse(LookupWay::NotBuiltCountKeyCopy);
                                    }
                                    if keyed_on_copy(k, e) {
                                        return refuse(LookupWay::KeyCopyDepth);
                                    }
                                    let t = match decl(kinds, &e.in_kind).and_then(|eb| eb.operands.iter().find(|o| &o.name == take)) {
                                        Some(t) => t,
                                        None => return refuse(LookupWay::KeyAskerUndeclared),
                                    };
                                    copied = Operand { nullable: true, sort: Sort::Value, ..t.clone() };
                                    &copied
                                }
                                _ => return refuse(LookupWay::KeyOnMembership),
                            },
                            (None, None) => return refuse(LookupWay::KeyAskerUndeclared),
                        };
                        if lo.sort == Sort::Note || ro.sort == Sort::Note {
                            return refuse(LookupWay::KeySideNote);
                        }
                        if lo.ty != ro.ty {
                            return refuse(LookupWay::KeyTypesDiffer);
                        }
                        if lo.ty == OperandType::Integer {
                            return refuse(LookupWay::NotBuiltIntegerKey);
                        }
                        may_null |= lo.nullable;
                    }
                    Left::Literal(v) => {
                        if ro.sort == Sort::Note {
                            return refuse(LookupWay::KeySideNote);
                        }
                        if ro.ty == OperandType::Integer {
                            return refuse(LookupWay::NotBuiltIntegerKey);
                        }
                        match (v, ro.ty) {
                            (FactValue::Str(s), OperandType::String) => {
                                if ro.words.as_ref().is_some_and(|ws| !ws.contains(s)) {
                                    return refuse_pair(pn, LookupWay::KeyLiteralOutside);
                                }
                            }
                            (FactValue::Bool(_), OperandType::Boolean) => {}
                            _ => return refuse_pair(pn, LookupWay::KeyLiteralType),
                        }
                    }
                }
                may_null |= ro.nullable;
                if rights.contains(&r) {
                    return refuse(LookupWay::KeyRightTwice);
                }
                rights.push(r);
            }
            if let Some(o) = counted {
                if !o.nullable && may_null {
                    return refuse(LookupWay::CountNeverNull);
                }
            }
            if let Way::Copy { take } = &m.way {
                // an integer operand is taken as any other: a row tests the copy as the load would take that test of
                // the operand itself on a fact of the kind looked in (by a comparison against literals)
                match b.operands.iter().find(|o| &o.name == take) {
                    Some(o) if o.sort != Sort::Note => {}
                    _ => return refuse(LookupWay::TakeUndeclared),
                }
            }
            if let Way::Copy { .. } = &m.way {
                // a copy by part of the identity into a document's listing or a declared list that can be left out names that
                // list's whole as a membership does, by an operand of the asker at one word; any other copy names none
                let owes = by_part(b, m) && matches!(b.listing, Listing::Document | Listing::Declared { omit_may: true });
                match (&b.listing, &m.whole, owes) {
                    (Listing::Source, Some(_), _) => return refuse(LookupWay::WholeOnSource),
                    (_, None, false) => {}
                    (_, None, true) => return refuse(LookupWay::CopyWholeAbsent),
                    (_, Some(_), false) => return refuse(LookupWay::CopyWholeOwesNone),
                    (_, Some(Whole::Always), true) => return refuse(LookupWay::WholeAlwaysMayOmit),
                    (_, Some(Whole::At { operand, word }), true) => check_whole_at(k, operand, word).or_else(|w| refuse(w))?,
                }
                continue;
            }
            if m.way != Way::Member {
                continue;
            }
            match (&b.listing, &m.whole) {
                (Listing::Source, Some(_)) => return refuse(LookupWay::WholeOnSource),
                (Listing::Source, None) => {}
                (_, None) => return refuse(LookupWay::WholeAbsent),
                (Listing::Document, Some(Whole::Always)) | (Listing::Declared { omit_may: true }, Some(Whole::Always)) => {
                    return refuse(LookupWay::WholeAlwaysMayOmit)
                }
                (Listing::Declared { omit_may: false }, Some(Whole::At { .. })) => return refuse(LookupWay::WholeNotAlways),
                (Listing::Declared { omit_may: false }, Some(Whole::Always)) => {}
                (_, Some(Whole::At { operand, word })) => check_whole_at(k, operand, word).or_else(|w| refuse(w))?,
            }
        }
    }
    Ok(())
}

/// Whether a lookup of the kind `k` has a key pair whose left side is another lookup of `k` (an earlier copy).
fn keyed_on_copy(k: &KindDecl, m: &Member) -> bool {
    m.key.iter().any(|(l, _)| match l {
        Left::Operand(n) => !k.operands.iter().any(|o| &o.name == n) && k.lookups.iter().any(|e| &e.name == n),
        Left::Literal(_) => false,
    })
}

/// A whole word on the asker: a string operand of it, not a note, with a closed list that holds the word. The same
/// check for a membership's whole and a copy's.
fn check_whole_at(k: &KindDecl, operand: &str, word: &str) -> Result<(), LookupWay> {
    let wo = match k.operands.iter().find(|o| o.name == operand) {
        Some(o) if o.ty == OperandType::String && o.sort != Sort::Note && o.words.is_some() => o,
        _ => return Err(LookupWay::WholeOperandUndeclared),
    };
    if !wo.words.as_ref().is_some_and(|ws| ws.iter().any(|w| w == word)) {
        return Err(LookupWay::WholeWordOutside);
    }
    Ok(())
}

/// Whether a lookup is keyed by part of the identity of the kind looked in: some identity operand of that kind stands
/// on the right of no pair of its key.
pub fn by_part(b: &KindDecl, m: &Member) -> bool {
    !b.operands.iter().filter(|o| o.sort == Sort::Identity).all(|o| m.key.iter().any(|(_, r)| r == &o.name))
}

/// The list's whole a copy owes to a line that tests it, or a lookup keyed on it: a copy by part of the identity into
/// a document's listing or a declared list that can be left out owes the operand and word its declaration names; any other
/// lookup owes none. The kinds list is checked (`check_list`), so such a copy names one.
pub fn copy_owes(kinds: &KindList, m: &Member) -> Option<(String, String)> {
    if !matches!(m.way, Way::Copy { .. }) {
        return None;
    }
    let b = decl(kinds, &m.in_kind)?;
    if !by_part(b, m) || !matches!(b.listing, Listing::Document | Listing::Declared { omit_may: true }) {
        return None;
    }
    match &m.whole {
        Some(Whole::At { operand, word }) => Some((operand.clone(), word.clone())),
        _ => None,
    }
}

/// What a lookup records of the facts it read, for one asker fact.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Record {
    /// Within the cap: the ids counted (facts that agree, facts that may agree, gaps that withhold the kind looked
    /// in), each once, in the document's order within each of the three; none where the lookup asked no fact.
    Ids(Vec<String>),
    /// Past the cap: the cap's id, and no ids.
    CapPassed(&'static str),
}

/// One filled lookup: the asker fact, the lookup's name, the value read and the record.
#[derive(Clone, Debug)]
pub struct Fill {
    pub fact: usize,
    pub asker: String,
    pub name: String,
    pub value: FactValue,
    pub record: Record,
}

impl Fill {
    /// One line: `ASKER NAME=VALUE ids [a,b]` or `ASKER NAME=null cap_passed max_lookup_ids`.
    pub fn line(&self) -> String {
        let v = match &self.value {
            FactValue::Str(s) => s.clone(),
            FactValue::Null => "null".to_string(),
            FactValue::Int(s) => s.clone(),
            FactValue::Bool(b) => b.to_string(),
        };
        match &self.record {
            Record::Ids(ids) => format!("{} {}={} ids [{}]", self.asker, self.name, v, ids.join(",")),
            Record::CapPassed(c) => format!("{} {}={} cap_passed {}", self.asker, self.name, v, c),
        }
    }
}

fn value_of<'a>(f: &'a Fact, name: &str) -> Option<&'a FactValue> {
    f.values.iter().find(|(n, _)| n == name).map(|(_, v)| v)
}

/// The asker's side of a pair: its operand's value, or the literal, on every way. A literal is never null, so a pair
/// with a literal agrees where the looked-in fact's operand holds that value, differs where it holds another, and is
/// unknown where that operand is null (2.1's pair of two values); a literal pair on an identity operand counts toward
/// a copy's whole identity like any other pair.
fn left_of<'a>(f: &'a Fact, l: &'a Left) -> Option<&'a FactValue> {
    match l {
        Left::Operand(n) => value_of(f, n),
        Left::Literal(v) => Some(v),
    }
}

/// A pair agrees where both values are present, of one type and the same; differs where both are present and are
/// not; is unknown where either is null or is a text that is the withheld text (`is_withheld_text`), read as a null
/// side is read.
#[derive(PartialEq, Eq)]
enum Pair {
    Agree,
    Differ,
    Unknown,
}

/// THE WITHHELD TEXT: whether a text is one the collector writes where it withholds a value. With the white space
/// of Unicode's White_Space property and the four separators U+001C to U+001F taken off its two ends, the text begins
/// `<withheld` or `[collect_pg:`. The trim is the widest the tree uses (kernel/src/po/repl_doc.rs, `withheld`), its
/// line copied here so that this module reads no maker's module.
fn is_withheld_text(s: &str) -> bool {
    let t = s.trim_matches(|c: char| c.is_whitespace() || ('\u{1c}'..='\u{1f}').contains(&c));
    t.starts_with("<withheld") || t.starts_with("[collect_pg:")
}

fn pair(a: Option<&FactValue>, b: Option<&FactValue>) -> Pair {
    match (a, b) {
        (None, _) | (_, None) | (Some(FactValue::Null), _) | (_, Some(FactValue::Null)) => Pair::Unknown,
        (Some(FactValue::Str(s)), _) if is_withheld_text(s) => Pair::Unknown,
        (_, Some(FactValue::Str(t))) if is_withheld_text(t) => Pair::Unknown,
        (Some(x), Some(y)) if x == y => Pair::Agree,
        _ => Pair::Differ,
    }
}

/// Whether two values are one identity for the read's check of two written facts: both present, neither null, and
/// the same. It is the reading `pair` gave before the withheld text was read as null, kept so that two facts holding
/// one withheld text on every identity operand still refuse the document.
fn same_identity(a: Option<&FactValue>, b: Option<&FactValue>) -> bool {
    matches!((a, b), (Some(x), Some(y)) if *x != FactValue::Null && x == y)
}

/// The read's checks this unit adds, then every lookup filled, at the paper's cap.
pub fn fill(kinds: &KindList, facts: &[Fact]) -> Result<Vec<Fill>, Stop> {
    fill_at(kinds, facts, MAX_LOOKUP_IDS)
}

/// The same at a cap handed in (at least 1), so that a case can reach it with few facts.
pub fn fill_at(kinds: &KindList, facts: &[Fact], cap: usize) -> Result<Vec<Fill>, Stop> {
    let all: Vec<&KindDecl> = kinds.files.iter().flat_map(|f| f.kinds.iter()).collect();
    let decl = decls(&all);
    if let Some((i, j, way)) = identity_twice(&all, facts) {
        let why = format!("fact {i}: {} (fact {j})", way.line());
        return Err(Refusal::document(why).into());
    }
    // a count operand that holds a number below zero, in any fact, known or not
    for (i, f) in facts.iter().enumerate() {
        let k = match decl.get(f.kind.as_str()) {
            Some(k) => k,
            None => continue,
        };
        for m in k.lookups.iter().filter(|m| m.way == Way::Count) {
            if let Some(FactValue::Int(s)) = value_of(f, &m.name) {
                if s.starts_with('-') {
                    let why = format!("fact {i}: lookup {}: {}", m.name, LookupWay::CountBelowZero.line());
                    return Err(Refusal::document(why).into());
                }
            }
        }
    }
    let mut read = Read::new(&all, facts);
    let mut out: Vec<Fill> = Vec::new();
    for (i, f) in facts.iter().enumerate() {
        let k = match decl.get(f.kind.as_str()) {
            Some(k) => k,
            None => continue,
        };
        // in declaration order: a key's left side that names an earlier copy reads that copy's fill on this fact
        let mut asker = f.clone();
        for (at, m) in k.lookups.iter().enumerate() {
            let asked = (k.id.as_str(), at);
            let (value, record) = match &m.way {
                Way::Member => member(&mut read, asked, &asker, m, cap),
                Way::Copy { take } => copy(&mut read, asked, &asker, m, take, cap),
                Way::Count => count(&mut read, asked, i, m, cap)?,
            };
            if matches!(m.way, Way::Copy { .. }) {
                asker.values.push((m.name.clone(), value.clone()));
            }
            out.push(Fill { fact: i, asker: f.id.clone(), name: m.name.clone(), value, record });
        }
    }
    Ok(out)
}

/// The first fact that is one identity with an earlier fact, the place of that earlier fact and the code it is refused
/// by: two written facts of one kind looked in that agree on every identity operand, a fact not known included; and,
/// by a code of its own, two of one kind that declares a lookup (an asker's kind, the only kind a row that tests a
/// bound lookup can ask over), so that such a row, keyed on every identity operand, decides groups of one fact.
///
/// INDEXED BY IDENTITY: a fact can be one identity with an earlier fact (`same_identity` on every identity operand)
/// only where each of its identity operands is present and not null, and then exactly where the earlier fact is of
/// its kind and holds the same values there. Each such fact is put in under (its kind, those values) after it is
/// asked, so fact i is asked against exactly the earlier facts that could agree with it, and the place a key holds
/// is the first such fact: the first i and the j the scan of facts[..i] found (`identity_twice_scan`, kept under test),
/// in time linear in the document.
fn identity_twice(all: &[&KindDecl], facts: &[Fact]) -> Option<(usize, usize, LookupWay)> {
    let decl = decls(all);
    let looked_in: Vec<&str> = all.iter().flat_map(|k| k.lookups.iter().map(|m| m.in_kind.as_str())).collect();
    let mut identities: HashMap<(&str, Vec<&FactValue>), usize> = HashMap::new();
    for (i, f) in facts.iter().enumerate() {
        let k = match decl.get(f.kind.as_str()) {
            Some(k) => k,
            None => continue,
        };
        let way = if looked_in.contains(&f.kind.as_str()) {
            LookupWay::IdentityTwice
        } else if !k.lookups.is_empty() {
            LookupWay::AskerIdentityTwice
        } else {
            continue;
        };
        let ident: Option<Vec<&FactValue>> = k
            .operands
            .iter()
            .filter(|o| o.sort == Sort::Identity)
            .map(|o| value_of(f, &o.name).filter(|v| **v != FactValue::Null))
            .collect();
        let ident = match ident {
            Some(v) => v,
            None => continue,
        };
        match identities.entry((f.kind.as_str(), ident)) {
            Entry::Occupied(e) => return Some((i, *e.get(), way)),
            Entry::Vacant(e) => {
                e.insert(i);
            }
        }
    }
    None
}

/// The scan `identity_twice` replaced, kept under test as its reference.
#[cfg(test)]
fn identity_twice_scan(all: &[&KindDecl], facts: &[Fact]) -> Option<(usize, usize, LookupWay)> {
    let looked_in: Vec<&str> = all.iter().flat_map(|k| k.lookups.iter().map(|m| m.in_kind.as_str())).collect();
    for (i, f) in facts.iter().enumerate() {
        let k = match all.iter().find(|k| k.id == f.kind) {
            Some(k) => k,
            None => continue,
        };
        let way = if looked_in.contains(&f.kind.as_str()) {
            LookupWay::IdentityTwice
        } else if !k.lookups.is_empty() {
            LookupWay::AskerIdentityTwice
        } else {
            continue;
        };
        let ident: Vec<&str> = k.operands.iter().filter(|o| o.sort == Sort::Identity).map(|o| o.name.as_str()).collect();
        if let Some(j) = facts[..i].iter().position(|g| {
            g.kind == f.kind && ident.iter().all(|n| same_identity(value_of(f, n), value_of(g, n)))
        }) {
            return Some((i, j, way));
        }
    }
    None
}

/// The operand of the gap kind that holds the withheld kind's id, and the one that holds the extent.
fn withheld_operand(gk: &KindDecl) -> Option<&str> {
    gk.operands.iter().find_map(|o| o.construct_kind_operand.as_deref())
}

fn extent_operand(gk: &KindDecl) -> Option<&str> {
    gk.operands.iter().find_map(|o| o.construct_extent_operand.as_deref())
}

/// The facts and gaps one lookup meets on one asker fact: the facts of the kind looked in that agree (known, every
/// pair agrees), the facts that may agree (no pair differs, and the fact is not known or a pair is unknown), and the
/// gaps that withhold the kind looked in, whatever its listing. Each in the document's order.
struct Met {
    agree: Vec<usize>,
    may: Vec<usize>,
    gaps: Vec<usize>,
}

impl Met {
    fn ids(&self, facts: &[Fact]) -> Vec<String> {
        self.agree.iter().chain(self.may.iter()).chain(self.gaps.iter()).map(|i| facts[*i].id.clone()).collect()
    }
}

/// The facts and gaps a lookup meets on an asker, read through the lookup's index (`KeyIndex`): the facts that can
/// pair with the asker without a pair that differs are the facts of the kind looked in whose values on the key are
/// the asker's (where every side of the asker is a value: no pair is unknown on its side), with the facts that hold
/// a side that is no value (`open`); where a side of the asker is no value, every fact of the kind looked in. Each is
/// then classed as the scan of every fact of that kind classed it (`meet_scan`, kept under test), in the document's
/// order, so the Met is the scan's; the gaps are the kind's kind-wide gaps, read once for the whole fill.
fn meet<'a>(read: &mut Read<'a>, asked: (&'a str, usize), f: &Fact, m: &Member) -> Met {
    let facts = read.facts;
    let left: Vec<Option<&FactValue>> = m.key.iter().map(|(l, _)| left_of(f, l)).collect();
    let index = read.index(asked, m);
    let mut met = Met { agree: Vec::new(), may: Vec::new(), gaps: Vec::new() };
    let mut class = |i: usize| {
        let g = &facts[i];
        let rs: Vec<Pair> = m.key.iter().zip(left.iter()).map(|((_, r), l)| pair(*l, value_of(g, r))).collect();
        if rs.contains(&Pair::Differ) {
            return;
        }
        if g.status == Status::Known && rs.iter().all(|p| *p == Pair::Agree) {
            met.agree.push(i);
        } else {
            met.may.push(i);
        }
    };
    let values: Option<Vec<&FactValue>> = left.iter().map(|l| l.filter(|v| is_value(v))).collect();
    match values {
        Some(key) => {
            let exact: &[usize] = index.exact.get(&key).map(|v| v.as_slice()).unwrap_or(&[]);
            let (mut a, mut b) = (0, 0);
            while a < exact.len() || b < index.open.len() {
                if b == index.open.len() || (a < exact.len() && exact[a] < index.open[b]) {
                    class(exact[a]);
                    a += 1;
                } else {
                    class(index.open[b]);
                    b += 1;
                }
            }
        }
        None => index.every.iter().for_each(|&i| class(i)),
    }
    met.gaps = read.gaps.get(m.in_kind.as_str()).cloned().unwrap_or_default();
    met
}

/// The scan `meet` replaced: every fact of the kind looked in, in the document's order, then the gaps that withhold
/// it. Kept under test as the reference the index is held to.
#[cfg(test)]
fn meet_scan(all: &[&KindDecl], f: &Fact, m: &Member, facts: &[Fact]) -> Met {
    let left: Vec<Option<&FactValue>> = m.key.iter().map(|(l, _)| left_of(f, l)).collect();
    let mut met = Met { agree: Vec::new(), may: Vec::new(), gaps: Vec::new() };
    for (i, g) in facts.iter().enumerate().filter(|(_, g)| g.kind == m.in_kind) {
        let rs: Vec<Pair> = m.key.iter().zip(left.iter()).map(|((_, r), l)| pair(*l, value_of(g, r))).collect();
        if rs.contains(&Pair::Differ) {
            continue;
        }
        if g.status == Status::Known && rs.iter().all(|p| *p == Pair::Agree) {
            met.agree.push(i);
        } else {
            met.may.push(i);
        }
    }
    met.gaps = withholding_scan(all, &m.in_kind, facts);
    met
}

/// Whether one side of a pair is a value a pair can agree or differ on: present, not null and not the withheld text.
/// Two such sides agree where they are equal and differ where they are not (`pair`); a side that is not one makes
/// the pair unknown, whatever the other side holds.
fn is_value(v: &FactValue) -> bool {
    match v {
        FactValue::Null => false,
        FactValue::Str(s) => !is_withheld_text(s),
        _ => true,
    }
}

/// One lookup's index of the facts of the kind it looks in, each list in the document's order: by the tuple of their
/// values on the key's right sides where every one is a value (`is_value`), the facts that hold a side that is none
/// (`open`), and every fact of the kind (`every`).
struct KeyIndex<'a> {
    exact: HashMap<Vec<&'a FactValue>, Vec<usize>>,
    open: Vec<usize>,
    every: Vec<usize>,
}

/// What one fill holds of the document, built once for it (`fill_at`): the document, its kinds (`all`), the kind-wide
/// gaps of every kind a gap withholds (`withholding`'s answer for each kind, read in one pass over the document), and
/// each lookup's index (`KeyIndex`), built the first time the lookup is asked and kept for the rest of the fill. Each
/// lookup is named by its kind's id and its place among that kind's lookups.
struct Read<'a> {
    all: &'a [&'a KindDecl],
    facts: &'a [Fact],
    gaps: HashMap<&'a str, Vec<usize>>,
    indexes: HashMap<(&'a str, usize), KeyIndex<'a>>,
}

impl<'a> Read<'a> {
    fn new(all: &'a [&'a KindDecl], facts: &'a [Fact]) -> Read<'a> {
        Read { all, facts, gaps: withholding_by_kind(all, facts), indexes: HashMap::new() }
    }

    fn index(&mut self, asked: (&'a str, usize), m: &Member) -> &KeyIndex<'a> {
        let facts = self.facts;
        self.indexes.entry(asked).or_insert_with(|| {
            let mut index = KeyIndex { exact: HashMap::new(), open: Vec::new(), every: Vec::new() };
            for (i, g) in facts.iter().enumerate().filter(|(_, g)| g.kind == m.in_kind) {
                index.every.push(i);
                let rights: Option<Vec<&FactValue>> =
                    m.key.iter().map(|(_, r)| value_of(g, r).filter(|v| is_value(v))).collect();
                match rights {
                    Some(t) => index.exact.entry(t).or_default().push(i),
                    None => index.open.push(i),
                }
            }
            index
        })
    }
}

/// Each kind's first declaration in the list's order, by its id: the kind `all.iter().find(|k| k.id == id)` gives.
fn decls<'a>(all: &[&'a KindDecl]) -> HashMap<&'a str, &'a KindDecl> {
    let mut out: HashMap<&str, &KindDecl> = HashMap::new();
    for k in all {
        out.entry(k.id.as_str()).or_insert(*k);
    }
    out
}

/// The facts of a document by id, built once from the document in its order: for each id, the place of its first fact
/// and how many facts hold it. A gap's named fact (`named_fact_in`) is asked of it in place of a scan of the document.
pub struct Ids<'a> {
    of: HashMap<&'a str, (usize, usize)>,
}

impl<'a> Ids<'a> {
    pub fn of(facts: &'a [Fact]) -> Ids<'a> {
        let mut of: HashMap<&str, (usize, usize)> = HashMap::new();
        for (i, f) in facts.iter().enumerate() {
            of.entry(f.id.as_str()).and_modify(|e| e.1 += 1).or_insert((i, 1));
        }
        Ids { of }
    }

    /// The place of the one fact that holds the id; none where no fact or more than one does.
    fn one(&self, id: &str) -> Option<usize> {
        match self.of.get(id) {
            Some(&(i, 1)) => Some(i),
            _ => None,
        }
    }
}

/// Whether a gap of the document is KIND-WIDE: `named_fact` finds no fact of a safe shape that it names. A kind-wide
/// gap withholds its kind for every reader of the kind: a row's cover (kernel/src/eval/run.rs, `covering`), a
/// lookup's read and the test of an empty relation's whole (both by `withholding`). A gap that is not kind-wide
/// takes no part in a lookup or in that test, and covers every row that reads its withheld kind but a row of the
/// fourteenth operator over that kind as its relation whose key holds none of `status`, `reason` and `certificate`
/// and is written on the named fact (run.rs, `covering`).
/// A fact that is not a gap is never asked.
pub fn kind_wide(all: &[&KindDecl], g: &Fact, facts: &[Fact]) -> bool {
    named_fact(all, g, facts).is_none()
}

/// `kind_wide` over the document's ids indexed once (`Ids`).
fn kind_wide_in(all: &[&KindDecl], g: &Fact, facts: &[Fact], ids: &Ids<'_>) -> bool {
    named_fact_in(all, g, facts, ids).is_none()
}

/// The place in the document of the one fact of a SAFE SHAPE a gap names, none where the gap is kind-wide; with
/// `kind_wide`, its negation, the one function that reads the value of a gap's extent operand against the word of one
/// fact (kernel/src/eval/values.rs `check_gap` holds that value among its construct's extents, a check of the form).
/// A gap names a fact of a safe shape only where ALL of these hold:
/// (a) its extent operand holds `fact`, and its kind declares exactly one reference operand to the withheld fact (of
/// type reference, its kind operand the gap's withheld-kind operand, and not the ground: as kernel/src/eval/values.rs
/// `check_gap` finds it), and the gap holds a text on it;
/// (b) exactly one fact of the document has that id, and its kind is the gap's withheld kind (where two facts held
/// the id the gap would be kind-wide; no document the run reads holds two, kernel/src/eval/values.rs `check_document`
/// refusing a fact whose id an earlier fact holds, before any gap is asked of);
/// (c) that fact is not known (any status but known: uncertain, or absent with a certificate), or it is known and
/// holds null on at least one operand its kind declares.
/// In every other case the gap is kind-wide and read at its widest. The null of (c) may stand on any operand, not
/// only the one the gap's field names: the kinds form gives no role to the operand that names a gap's field, a limit
/// said here. A shape is never refused here; the count (`count`) reads it through `withholding`: over a kind read from
/// source a known number is refused over a gap of an unsafe shape, and into a kind that declares its listing such a
/// gap withholds the list and the count's check of its number above its bound is not asked.
pub fn named_fact(all: &[&KindDecl], g: &Fact, facts: &[Fact]) -> Option<usize> {
    named_fact_in(all, g, facts, &Ids::of(facts))
}

/// `named_fact`, asked of the document's ids indexed once (`Ids`, built from the same facts): the fact that holds the
/// id is the one place the index gives where exactly one fact holds it, so (b) is read without a scan of the document.
pub fn named_fact_in(all: &[&KindDecl], g: &Fact, facts: &[Fact], ids: &Ids<'_>) -> Option<usize> {
    let gk = match all.iter().find(|k| k.id == g.kind) {
        Some(k) if is_gap_kind(k) => k,
        _ => return None,
    };
    if extent_operand(gk).and_then(|n| value_of(g, n)) != Some(&FactValue::Str(FACT_EXTENT.to_string())) {
        return None;
    }
    let (ko, w) = match withheld_operand(gk).and_then(|n| value_of(g, n).map(|v| (n, v))) {
        Some((n, FactValue::Str(w))) => (n, w),
        _ => return None,
    };
    let ground = gk.operands.iter().find_map(|o| o.construct_ground_operand.as_deref());
    let refs: Vec<&Operand> = gk
        .operands
        .iter()
        .filter(|o| o.ty == OperandType::Reference && o.kind_operand.as_deref() == Some(ko))
        .filter(|o| Some(o.name.as_str()) != ground)
        .collect();
    let id = match (refs.as_slice(), refs.first().and_then(|r| value_of(g, &r.name))) {
        ([_], Some(FactValue::Str(id))) => id,
        _ => return None,
    };
    let (i, f) = match ids.one(id) {
        Some(i) if &facts[i].kind == w => (i, &facts[i]),
        _ => return None,
    };
    if f.status != Status::Known {
        return Some(i);
    }
    let nk = match all.iter().find(|k| k.id == f.kind) {
        Some(k) => k,
        None => return None,
    };
    if nk.operands.iter().any(|o| matches!(value_of(f, &o.name), None | Some(FactValue::Null))) {
        Some(i)
    } else {
        None
    }
}

/// The scan of the document `named_fact_in`'s index replaced at (b), kept under test as its reference.
#[cfg(test)]
fn named_fact_scan(all: &[&KindDecl], g: &Fact, facts: &[Fact]) -> Option<usize> {
    let gk = match all.iter().find(|k| k.id == g.kind) {
        Some(k) if is_gap_kind(k) => k,
        _ => return None,
    };
    if extent_operand(gk).and_then(|n| value_of(g, n)) != Some(&FactValue::Str(FACT_EXTENT.to_string())) {
        return None;
    }
    let (ko, w) = match withheld_operand(gk).and_then(|n| value_of(g, n).map(|v| (n, v))) {
        Some((n, FactValue::Str(w))) => (n, w),
        _ => return None,
    };
    let ground = gk.operands.iter().find_map(|o| o.construct_ground_operand.as_deref());
    let refs: Vec<&Operand> = gk
        .operands
        .iter()
        .filter(|o| o.ty == OperandType::Reference && o.kind_operand.as_deref() == Some(ko))
        .filter(|o| Some(o.name.as_str()) != ground)
        .collect();
    let id = match (refs.as_slice(), refs.first().and_then(|r| value_of(g, &r.name))) {
        ([_], Some(FactValue::Str(id))) => id,
        _ => return None,
    };
    let named: Vec<(usize, &Fact)> = facts.iter().enumerate().filter(|(_, f)| &f.id == id).collect();
    let (i, f) = match named.as_slice() {
        [(i, f)] if &f.kind == w => (*i, *f),
        _ => return None,
    };
    if f.status != Status::Known {
        return Some(i);
    }
    let nk = match all.iter().find(|k| k.id == f.kind) {
        Some(k) => k,
        None => return None,
    };
    if nk.operands.iter().any(|o| matches!(value_of(f, &o.name), None | Some(FactValue::Null))) {
        Some(i)
    } else {
        None
    }
}

/// The scan `withholding_by_kind` replaced, for one kind, kept under test as its reference.
#[cfg(test)]
fn withholding_scan(all: &[&KindDecl], kind: &str, facts: &[Fact]) -> Vec<usize> {
    let mut out: Vec<usize> = Vec::new();
    for (i, g) in facts.iter().enumerate() {
        let gk = match all.iter().find(|k| k.id == g.kind) {
            Some(k) if is_gap_kind(k) => k,
            _ => continue,
        };
        let w = withheld_operand(gk).and_then(|n| value_of(g, n));
        if w == Some(&FactValue::Str(kind.to_string())) && named_fact_scan(all, g, facts).is_none() {
            out.push(i);
        }
    }
    out
}

/// The gaps that withhold a kind, whatever its listing, in the document's order: no kind declares its roles at this
/// head, so every role falls wide and every gap that withholds the kind and is kind-wide (`kind_wide`) covers or may
/// cover; a gap that names one fact of a safe shape takes no part. The one function a lookup's read and the test of
/// an empty relation's whole (`whole_empty`) ask; it reads no gap's extent but by `kind_wide`. A row's cover does not
/// ask it (kernel/src/eval/run.rs, `covering`, reads the gaps of `gaps_of`).
fn withholding(all: &[&KindDecl], kind: &str, facts: &[Fact]) -> Vec<usize> {
    withholding_by_kind(all, facts).remove(kind).unwrap_or_default()
}

/// `withholding` for every kind at once, in one pass over the document with its ids indexed once: each kind-wide gap
/// is put, in the document's order, under the kind its withheld-kind operand names as a text. A kind's list is the
/// list `withholding` gives for it (none where no gap withholds it).
fn withholding_by_kind<'a>(all: &[&KindDecl], facts: &'a [Fact]) -> HashMap<&'a str, Vec<usize>> {
    let decl = decls(all);
    let ids = Ids::of(facts);
    let mut out: HashMap<&str, Vec<usize>> = HashMap::new();
    for (i, g) in facts.iter().enumerate() {
        let gk = match decl.get(g.kind.as_str()) {
            Some(k) if is_gap_kind(k) => k,
            _ => continue,
        };
        if let Some(FactValue::Str(w)) = withheld_operand(gk).and_then(|n| value_of(g, n)) {
            if kind_wide_in(all, g, facts, &ids) {
                out.entry(w.as_str()).or_default().push(i);
            }
        }
    }
    out
}

/// Whether a lookup looks into a list that declares its listing and that a gap withholds (`withholding`): such a list
/// is withheld, and the lookup reads not known.
fn listed_withheld(all: &[&KindDecl], m: &Member, met: &Met) -> bool {
    !met.gaps.is_empty() && all.iter().any(|k| k.id == m.in_kind && k.listing != Listing::Source)
}

/// Whether a relation of a kind that holds no fact is whole by the kind's own `empty`, over the facts document:
/// `gaps`, where no kind-wide gap withholds the kind (`withholding`); `always`; a named fact, where one known fact
/// of the named kind or more stands in the document and every fact of it known and at the word (the operand at that
/// word). A kind that says none is never whole when empty, and nor is a kind the list does not hold.
pub fn whole_empty(kinds: &KindList, kind: &str, facts: &[Fact]) -> bool {
    let all: Vec<&KindDecl> = kinds.files.iter().flat_map(|f| f.kinds.iter()).collect();
    let k = match all.iter().find(|k| k.id == kind) {
        Some(k) => k,
        None => return false,
    };
    match &k.empty {
        None => false,
        Some(Empty::Gaps) => withholding(&all, kind, facts).is_empty(),
        Some(Empty::Always) => true,
        Some(Empty::At { kind: n, operand, word, .. }) => {
            let of: Vec<&Fact> = facts.iter().filter(|f| &f.kind == n).collect();
            !of.is_empty()
                && of.iter().all(|f| f.status == Status::Known && value_of(f, operand) == Some(&FactValue::Str(word.clone())))
        }
    }
}

/// One entry of what withheld a list (`withheld`): the kind of the list, the kind its `empty` names, the named
/// operand, the word that operand stands at on one fact of the named kind (none where it is null or not a text, and
/// none with no fact where no fact of the named kind stands), and that fact's id.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Withheld {
    pub kind: String,
    pub by: String,
    pub operand: String,
    pub stands: Option<String>,
    pub fact: Option<String>,
}

impl Withheld {
    pub fn to_json(&self) -> Value {
        let t = |s: &Option<String>| s.as_ref().map(|x| Value::Str(x.clone())).unwrap_or(Value::Null);
        Value::Obj(vec![
            ("kind".to_string(), Value::Str(self.kind.clone())),
            ("by".to_string(), Value::Str(self.by.clone())),
            ("operand".to_string(), Value::Str(self.operand.clone())),
            ("stands".to_string(), t(&self.stands)),
            ("fact".to_string(), t(&self.fact)),
        ])
    }
}

/// What withholds a relation of a kind that holds no fact, where its `empty` names a fact and the relation is not
/// whole by it (`whole_empty` false): one entry for each fact of the named kind, in the document's order, that is not
/// known or does not hold the operand at the word; and where no fact of the named kind stands, one entry with no word
/// and no fact. None where the kind's `empty` names no fact, or the relation is whole by it.
pub fn withheld(kinds: &KindList, kind: &str, facts: &[Fact]) -> Option<Vec<Withheld>> {
    let all: Vec<&KindDecl> = kinds.files.iter().flat_map(|f| f.kinds.iter()).collect();
    let k = all.iter().find(|k| k.id == kind)?;
    let (n, operand, word) = match &k.empty {
        Some(Empty::At { kind: n, operand, word, .. }) => (n, operand, word),
        _ => return None,
    };
    if whole_empty(kinds, kind, facts) {
        return None;
    }
    let entry = |stands: Option<String>, fact: Option<String>| Withheld {
        kind: kind.to_string(),
        by: n.clone(),
        operand: operand.clone(),
        stands,
        fact,
    };
    let of: Vec<&Fact> = facts.iter().filter(|f| &f.kind == n).collect();
    if of.is_empty() {
        return Some(vec![entry(None, None)]);
    }
    let mut out: Vec<Withheld> = Vec::new();
    for f in of {
        let v = value_of(f, operand);
        if f.status != Status::Known || v != Some(&FactValue::Str(word.clone())) {
            let stands = match v {
                Some(FactValue::Str(s)) => Some(s.clone()),
                _ => None,
            };
            out.push(entry(stands, Some(f.id.clone())));
        }
    }
    Some(out)
}

/// Whether a key's asker side is null, absent or the withheld text (`is_withheld_text`) on the asker fact (a literal
/// side is never null, and is the withheld text only where it is written so; a key whose every pair is a literal of
/// another text is never null by this).
fn left_null(f: &Fact, m: &Member) -> bool {
    m.key.iter().any(|(l, _)| match left_of(f, l) {
        None | Some(FactValue::Null) => true,
        Some(FactValue::Str(s)) => is_withheld_text(s),
        Some(_) => false,
    })
}

/// One membership on one asker fact.
fn member<'a>(read: &mut Read<'a>, asked: (&'a str, usize), f: &Fact, m: &Member, cap: usize) -> (FactValue, Record) {
    if f.status != Status::Known || left_null(f, m) {
        return (FactValue::Null, Record::Ids(Vec::new()));
    }
    let met = meet(read, asked, f, m);
    let ids = met.ids(read.facts);
    if ids.len() > cap {
        return (FactValue::Null, Record::CapPassed(CAP_ID));
    }
    if !met.agree.is_empty() {
        return (FactValue::Str(m.some.clone()), Record::Ids(ids));
    }
    if ids.is_empty() {
        return (FactValue::Str(m.none.clone()), Record::Ids(ids));
    }
    (FactValue::Null, Record::Ids(ids))
}

/// One copy on one asker fact. The cap is asked first. Into a list that declares its listing and that a gap withholds
/// (`listed_withheld`), null. Else, by the whole identity of the kind looked in (every identity operand of it the
/// right side of a pair), the one fact that agrees is read where no other written fact may agree, whatever gaps stand
/// on a kind read from source; by part of it, only where one fact agrees, none may and no gap covers or may cover.
/// Else null.
fn copy<'a>(read: &mut Read<'a>, asked: (&'a str, usize), f: &Fact, m: &Member, take: &str, cap: usize) -> (FactValue, Record) {
    if f.status != Status::Known || left_null(f, m) {
        return (FactValue::Null, Record::Ids(Vec::new()));
    }
    let met = meet(read, asked, f, m);
    let (all, facts) = (read.all, read.facts);
    let ids = met.ids(facts);
    if ids.len() > cap {
        return (FactValue::Null, Record::CapPassed(CAP_ID));
    }
    let whole = match all.iter().find(|k| k.id == m.in_kind) {
        Some(b) => !by_part(b, m),
        None => false,
    };
    let read = met.agree.len() == 1 && met.may.is_empty() && (whole || met.gaps.is_empty()) && !listed_withheld(all, m, &met);
    if read {
        let v = value_of(&facts[met.agree[0]], take).cloned().unwrap_or(FactValue::Null);
        return (v, Record::Ids(ids));
    }
    (FactValue::Null, Record::Ids(ids))
}

/// One count on one asker fact: the read's checks of section 3 on the number written, then what it reads. The checks
/// are of the document and are asked whatever the cap: on a known asker whose count is a number, an entry it may
/// count that is not known, a known entry that may agree, a gap that covers or may cover the counted kind, and a
/// number above the facts that agree or may agree each refuse the document; the last two are not asked of a count
/// into a list that declares its listing and that a gap withholds (`listed_withheld`), which is not whole. Then the
/// cap is asked; past it the count reads null. A count reads null on an asker not known, where a key operand of the
/// asker is null or holds the withheld text (2.1) and into such a withheld list; else it reads the number written, or
/// null where the maker wrote null.
fn count<'a>(read: &mut Read<'a>, asked: (&'a str, usize), i: usize, m: &Member, cap: usize) -> Result<(FactValue, Record), Stop> {
    let (all, facts) = (read.all, read.facts);
    let f = &facts[i];
    if f.status != Status::Known {
        return Ok((FactValue::Null, Record::Ids(Vec::new())));
    }
    let met = meet(read, asked, f, m);
    let withheld = listed_withheld(all, m, &met);
    let written = value_of(f, &m.name).cloned().unwrap_or(FactValue::Null);
    if let FactValue::Int(s) = &written {
        let refuse = |w: LookupWay, j: Option<usize>| -> Result<(FactValue, Record), Stop> {
            let at = match j {
                Some(j) => format!(" ({})", facts[j].id),
                None => String::new(),
            };
            Err(Refusal::document(format!("fact {i}: lookup {}: {}{at}", m.name, w.line())).into())
        };
        for j in &met.may {
            if facts[*j].status != Status::Known {
                return refuse(LookupWay::CountOverNotKnown, Some(*j));
            }
        }
        if let Some(j) = met.may.first() {
            return refuse(LookupWay::CountMayAgree, Some(*j));
        }
        if !withheld {
            if let Some(j) = met.gaps.first() {
                return refuse(LookupWay::CountOverGap, Some(*j));
            }
            let bound = met.agree.len() + met.may.len();
            if s.parse::<u64>().map_or(true, |n| n > bound as u64) {
                return refuse(LookupWay::CountAboveBound, None);
            }
        }
    }
    let ids = met.ids(facts);
    if ids.len() > cap {
        return Ok((FactValue::Null, Record::CapPassed(CAP_ID)));
    }
    if left_null(f, m) || withheld {
        return Ok((FactValue::Null, Record::Ids(ids)));
    }
    Ok((written, Record::Ids(ids)))
}

#[cfg(test)]
mod withheld_key_tests;

#[cfg(test)]
mod index_tests;
