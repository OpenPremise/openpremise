//! values.rs

use super::kinds::{shown, ConstructKinds, KindDecl, KindFile, KindList, Operand, OperandType, Sort, Writer};
use super::rows::{int_cmp, Row};
use super::types::{Fact, FactValue, Predicate, PredicateKind, R};
use super::Refusal;
use crate::json::{self, Value};
use std::cmp::Ordering;
use std::collections::HashMap;

pub const STRING_MAX_BYTES: usize = 4096;
pub const INTEGER_MAX_MAGNITUDE: &str = "9223372036854775807";
pub const CAPS: [&str; 2] = ["value.string_bytes", "value.integer_magnitude"];
pub const FIXED_SIX: [&str; 6] = ["id", "kind", "status", "reason", "certificate", "producer"];
pub const EVALUATOR: &str = "evaluator";
pub const SET_MAX: usize = 256;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Way {
    FactLacksValues,
    ValuesNotObject,
    ValueNotScalar,
    OperandMissing,
    OperandUndeclared,
    OutOfOrder,
    ValueOnFrozenKind,
    WrongType,
    StringOverBound,
    IntegerOverBound,
    WordOutsideList,
    NullNotNullable,
    ValueOnUnknownFact,
    ReferenceNoColon,
    ReferenceKindPart,
    IdOverLength,
    KindEvaluatorWrites,
    ProducerEvaluator,
    DuplicateId,
    NamesNoFact,
    CopyEvidenceNone,
    CopyEvidenceMany,
    CountKindNoNumber,
    CountKindTwoNumbers,
    CopyNotCount,
    CountBelowZero,
    LandedReadsOperands,
    FieldUndeclared,
    PredicateOnNote,
    LiteralNotInteger,
    LiteralNotBoolean,
    LiteralOutsideList,
    CmpOnFixedField,
    CmpOnNonInteger,
    BoundNotCanonical,
    BoundOutsideForm,
    MemberSetEmpty,
    MemberSetOverBound,
    NotAPredicate,
    CaptureOfNote,
    TypeFieldUndeclared,
    GapNotKnown,
}

pub const WAYS: [Way; 42] = [
    Way::FactLacksValues,
    Way::ValuesNotObject,
    Way::ValueNotScalar,
    Way::OperandMissing,
    Way::OperandUndeclared,
    Way::OutOfOrder,
    Way::ValueOnFrozenKind,
    Way::WrongType,
    Way::StringOverBound,
    Way::IntegerOverBound,
    Way::WordOutsideList,
    Way::NullNotNullable,
    Way::ValueOnUnknownFact,
    Way::ReferenceNoColon,
    Way::ReferenceKindPart,
    Way::IdOverLength,
    Way::KindEvaluatorWrites,
    Way::ProducerEvaluator,
    Way::DuplicateId,
    Way::NamesNoFact,
    Way::CopyEvidenceNone,
    Way::CopyEvidenceMany,
    Way::CountKindNoNumber,
    Way::CountKindTwoNumbers,
    Way::CopyNotCount,
    Way::CountBelowZero,
    Way::LandedReadsOperands,
    Way::FieldUndeclared,
    Way::PredicateOnNote,
    Way::LiteralNotInteger,
    Way::LiteralNotBoolean,
    Way::LiteralOutsideList,
    Way::CmpOnFixedField,
    Way::CmpOnNonInteger,
    Way::BoundNotCanonical,
    Way::BoundOutsideForm,
    Way::MemberSetEmpty,
    Way::MemberSetOverBound,
    Way::NotAPredicate,
    Way::CaptureOfNote,
    Way::TypeFieldUndeclared,
    Way::GapNotKnown,
];

impl Way {
    pub fn code(self) -> &'static str {
        match self {
            Way::FactLacksValues => "fact_lacks_values",
            Way::ValuesNotObject => "values_not_object",
            Way::ValueNotScalar => "value_not_scalar",
            Way::OperandMissing => "values_operand_missing",
            Way::OperandUndeclared => "values_operand_undeclared",
            Way::OutOfOrder => "values_out_of_order",
            Way::ValueOnFrozenKind => "values_on_frozen_kind",
            Way::WrongType => "value_wrong_type",
            Way::StringOverBound => "string_over_bound",
            Way::IntegerOverBound => "integer_over_bound",
            Way::WordOutsideList => "word_outside_list",
            Way::NullNotNullable => "null_not_nullable",
            Way::ValueOnUnknownFact => "value_on_unknown_fact",
            Way::ReferenceNoColon => "reference_no_colon",
            Way::ReferenceKindPart => "reference_kind_part",
            Way::IdOverLength => "id_over_length",
            Way::KindEvaluatorWrites => "kind_evaluator_writes",
            Way::ProducerEvaluator => "producer_evaluator",
            Way::DuplicateId => "duplicate_id",
            Way::NamesNoFact => "names_no_fact",
            Way::CopyEvidenceNone => "copy_evidence_none",
            Way::CopyEvidenceMany => "copy_evidence_many",
            Way::CountKindNoNumber => "count_kind_no_number",
            Way::CountKindTwoNumbers => "count_kind_two_numbers",
            Way::CopyNotCount => "copy_not_count",
            Way::CountBelowZero => "count_below_zero",
            Way::LandedReadsOperands => "landed_reads_operands",
            Way::FieldUndeclared => "field_undeclared",
            Way::PredicateOnNote => "predicate_on_note",
            Way::LiteralNotInteger => "literal_not_integer",
            Way::LiteralNotBoolean => "literal_not_boolean",
            Way::LiteralOutsideList => "literal_outside_list",
            Way::CmpOnFixedField => "cmp_on_fixed_field",
            Way::CmpOnNonInteger => "cmp_on_non_integer",
            Way::BoundNotCanonical => "bound_not_canonical",
            Way::BoundOutsideForm => "bound_outside_form",
            Way::MemberSetEmpty => "member_set_empty",
            Way::MemberSetOverBound => "member_set_over_bound",
            Way::NotAPredicate => "predicate_not_decoded",
            Way::CaptureOfNote => "capture_of_note",
            Way::TypeFieldUndeclared => "type_field_undeclared",
            Way::GapNotKnown => "gap_not_known",
        }
    }

    pub fn text(self) -> &'static str {
        match self {
            Way::FactLacksValues => "Fact lacks the field values",
            Way::ValuesNotObject => "values is not an object",
            Way::ValueNotScalar => "values holds a value that is not a string, an integer, a boolean or null",
            Way::OperandMissing => "its values lack an operand its kind declares",
            Way::OperandUndeclared => "its values name an operand its kind does not declare",
            Way::OutOfOrder => "its values are not in its kind's declared order",
            Way::ValueOnFrozenKind => "a value on a kind of the frozen file",
            Way::WrongType => "not of its declared type",
            Way::StringOverBound => "a string longer than the value form's bound",
            Way::IntegerOverBound => "an integer outside the value form's bound",
            Way::WordOutsideList => "a word outside its closed list",
            Way::NullNotNullable => "null on a known fact, and the operand is not declared nullable",
            Way::ValueOnUnknownFact => "a value on a fact that is not known, and the operand is of sort value",
            Way::ReferenceNoColon => "a reference with no colon",
            Way::ReferenceKindPart => "the id's kind part is not the value of its kind operand",
            Way::IdOverLength => "its id is longer than its vocabulary file's max_id_length",
            Way::KindEvaluatorWrites => "its kind is one the evaluator writes",
            Way::ProducerEvaluator => "its producer is the evaluator",
            Way::DuplicateId => "its id is the id of fact",
            Way::NamesNoFact => "not the id of a fact of the kind it names in the document",
            Way::CopyEvidenceNone => "its evidence names no fact of the count kind it copies",
            Way::CopyEvidenceMany => "its evidence names more than one fact of the count kind it copies",
            Way::CountKindNoNumber => "a count kind that declares no integer operand of sort value",
            Way::CountKindTwoNumbers => "a count kind that declares more than one integer operand of sort value",
            Way::CopyNotCount => "the copy is not its count's value",
            Way::CountBelowZero => "a count below zero",
            Way::LandedReadsOperands => "a row of an operator other than O01 reads a kind that declares an operand",
            Way::FieldUndeclared => "it names a field its relation's kind does not declare",
            Way::PredicateOnNote => "it names a note",
            Way::LiteralNotInteger => "an integer literal that is not a canonical decimal inside the value form's bound",
            Way::LiteralNotBoolean => "a boolean literal that is not true or false",
            Way::LiteralOutsideList => "a literal outside the operand's closed list",
            Way::CmpOnFixedField => "a cmp on a fixed field",
            Way::CmpOnNonInteger => "a cmp on an operand that is not an integer",
            Way::BoundNotCanonical => "a bound that is not a canonical decimal",
            Way::BoundOutsideForm => "a bound outside the value form's bound",
            Way::MemberSetEmpty => "a member set with no literal",
            Way::MemberSetOverBound => "a member set of more than 256 literals",
            Way::NotAPredicate => "it does not read as a predicate",
            Way::CaptureOfNote => "it names a note",
            Way::TypeFieldUndeclared => "a type predicate on a field this kind does not declare",
            Way::GapNotKnown => "a fact of a gap kind whose status is not known",
        }
    }
}

/// NotTogether.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct NotTogether;

/// Stop.
pub enum Stop {
    Refused(Refusal),
    NotTogether(NotTogether),
}

impl From<Refusal> for Stop {
    fn from(r: Refusal) -> Stop {
        Stop::Refused(r)
    }
}

pub fn int_in_bounds(text: &str) -> bool {
    let magnitude: &str = text.strip_prefix('-').unwrap_or(text);
    int_cmp(magnitude, INTEGER_MAX_MAGNITUDE) != Ordering::Greater
}

pub fn canonical_int(text: &str) -> bool {
    let digits: &str = text.strip_prefix('-').unwrap_or(text);
    let mut chars = digits.chars();
    match chars.next() {
        Some('0') => text == "0",
        Some(c) if c.is_ascii_digit() => chars.all(|d| d.is_ascii_digit()),
        _ => false,
    }
}

pub fn values_from_json(v: &Value) -> R<Vec<(String, FactValue)>> {
    let m = match v {
        Value::Obj(m) => m,
        _ => return Err(Way::ValuesNotObject.text().to_string()),
    };
    let mut out: Vec<(String, FactValue)> = Vec::new();
    for (k, x) in m {
        let value = match x {
            Value::Null => FactValue::Null,
            Value::Bool(b) => FactValue::Bool(*b),
            Value::Int(s) => FactValue::Int(s.clone()),
            Value::Str(s) => FactValue::Str(s.clone()),
            _ => return Err(Way::ValueNotScalar.text().to_string()),
        };
        out.push((k.clone(), value));
    }
    Ok(out)
}

pub fn decl_of<'a>(kinds: &'a KindList, id: &str) -> Option<(&'a KindDecl, &'a KindFile)> {
    for f in &kinds.files {
        if let Some(k) = f.kinds.iter().find(|k| k.id == id) {
            return Some((k, f));
        }
    }
    None
}

/// count_kinds.
pub fn count_kinds(kinds: &KindList) -> Vec<String> {
    let mut out: Vec<String> = Vec::new();
    for f in &kinds.files {
        for k in &f.kinds {
            for o in &k.operands {
                if let Some(c) = &o.copy_of {
                    if !out.contains(c) {
                        out.push(c.clone());
                    }
                }
            }
        }
    }
    out
}

fn is_number(o: &Operand) -> bool {
    o.ty == OperandType::Integer && o.sort == Sort::Value
}

/// check_list.
pub fn check_list(kinds: &KindList) -> Result<(), Refusal> {
    let counted: Vec<String> = count_kinds(kinds);
    for (fi, f) in kinds.files.iter().enumerate() {
        for (ki, k) in f.kinds.iter().enumerate() {
            if !counted.contains(&k.id) {
                continue;
            }
            let numbers: usize = k.operands.iter().filter(|o| is_number(o)).count();
            let at = |w: Way| Refusal::document(format!("vocabulary file {fi}: kind {ki}: {}", w.text()));
            if numbers == 0 {
                return Err(at(Way::CountKindNoNumber));
            }
            if numbers > 1 {
                return Err(at(Way::CountKindTwoNumbers));
            }
        }
    }
    Ok(())
}

fn fits(v: &FactValue, t: OperandType) -> bool {
    matches!(
        (v, t),
        (FactValue::Str(_), OperandType::String)
            | (FactValue::Str(_), OperandType::Kind)
            | (FactValue::Str(_), OperandType::Reference)
            | (FactValue::Int(_), OperandType::Integer)
            | (FactValue::Bool(_), OperandType::Boolean)
    )
}

/// One fact held to its kind's declaration. Its first test is the gap's: a fact of a GAP KIND (`gap_operand`, as
/// `check_gap` finds it) whose status is not known is refused (`gap_not_known`), whatever its operands hold, before
/// any other test of the fact and so before the general refusal of a value on a fact that is not known
/// (`value_on_unknown_fact`, in `check_value`), which a gap that still carries its construct would meet first.
fn check_fact(i: usize, f: &Fact, k: &KindDecl, file: &KindFile, is_count: bool, kind_ids: &[String]) -> Result<(), Stop> {
    let at = |w: Way| Refusal::document(format!("fact {i}: {}", w.text()));
    if f.status != super::types::Status::Known && gap_operand(k).is_some() {
        return Err(at(Way::GapNotKnown).into());
    }
    if k.writer == Writer::Evaluator {
        return Err(at(Way::KindEvaluatorWrites).into());
    }
    if f.producer == EVALUATOR {
        return Err(at(Way::ProducerEvaluator).into());
    }
    if let Some(n) = file.max_id_length {
        if f.id.len() as u64 > n {
            return Err(at(Way::IdOverLength).into());
        }
    }
    if file.lean.is_none() && !f.values.is_empty() {
        return Err(at(Way::ValueOnFrozenKind).into());
    }
    if f.values.iter().any(|(n, _)| !k.operands.iter().any(|o| o.name == *n)) {
        return Err(at(Way::OperandUndeclared).into());
    }
    if k.operands.iter().any(|o| !f.values.iter().any(|(n, _)| *n == o.name)) {
        return Err(at(Way::OperandMissing).into());
    }
    if f.values.len() != k.operands.len() || f.values.iter().zip(k.operands.iter()).any(|((n, _), o)| *n != o.name) {
        return Err(at(Way::OutOfOrder).into());
    }
    let known = f.status == super::types::Status::Known;
    for (n, ((_, v), o)) in f.values.iter().zip(k.operands.iter()).enumerate() {
        check_value(i, n, f, v, o, known, is_count, kind_ids)?;
    }
    Ok(())
}

fn check_value(
    i: usize,
    n: usize,
    f: &Fact,
    v: &FactValue,
    o: &Operand,
    known: bool,
    is_count: bool,
    kind_ids: &[String],
) -> Result<(), Stop> {
    let at = |w: Way| Refusal::document(format!("fact {i}: operand {n}: {}", w.text()));
    if *v == FactValue::Null {
        if known && !o.nullable {
            return Err(at(Way::NullNotNullable).into());
        }
        return Ok(());
    }
    if !known && o.sort == Sort::Value {
        return Err(at(Way::ValueOnUnknownFact).into());
    }
    if !fits(v, o.ty) {
        return Err(at(Way::WrongType).into());
    }
    match v {
        FactValue::Str(s) if s.len() > STRING_MAX_BYTES => return Err(at(Way::StringOverBound).into()),
        FactValue::Int(s) if !int_in_bounds(s) => return Err(at(Way::IntegerOverBound).into()),
        _ => {}
    }
    if let (Some(ws), FactValue::Str(s)) = (&o.words, v) {
        if !ws.contains(s) {
            return Err(at(Way::WordOutsideList).into());
        }
    }
    if let FactValue::Int(s) = v {
        if (o.copy_of.is_some() || (is_count && is_number(o))) && s.starts_with('-') {
            return Err(at(Way::CountBelowZero).into());
        }
    }
    if let (OperandType::Kind, FactValue::Str(s)) = (o.ty, v) {
        if !kind_ids.contains(s) {
            return Err(Stop::NotTogether(NotTogether));
        }
    }
    if let (OperandType::Reference, FactValue::Str(s), Some(ko)) = (o.ty, v, &o.kind_operand) {
        let named: Option<&FactValue> = f.values.iter().find(|(n, _)| n == ko).map(|(_, x)| x);
        let part: &str = match s.split_once(':') {
            Some((p, _)) => p,
            None => return Err(at(Way::ReferenceNoColon).into()),
        };
        match named {
            Some(FactValue::Str(k)) if k == part => {}
            _ => return Err(at(Way::ReferenceKindPart).into()),
        }
    }
    Ok(())
}

/// check_document: the read's check of a facts document, over the facts handed in and no other (the facts a row
/// writes are never asked). Each fact is held to its kind's declaration (`check_fact`), the first test of which refuses
/// a fact of a gap kind whose status is not known: SO A GAP IN A TAKEN DOCUMENT IS KNOWN. Then each gap is held to
/// its construct (`check_gap`) and each chain reaches a plain gap. Then no id may stand twice, and each name of a
/// fact and each copy of a count is held to the document.
pub fn check_document(kinds: &KindList, facts: &[Fact]) -> Result<(), Stop> {
    let kind_ids: Vec<String> = kinds.ids();
    let counted: Vec<String> = count_kinds(kinds);
    for (i, f) in facts.iter().enumerate() {
        if let Some((k, file)) = decl_of(kinds, &f.kind) {
            check_fact(i, f, k, file, counted.contains(&k.id), &kind_ids)?;
        }
    }
    // Each (kind, id) to the index of its FIRST fact, filled in document order: `entry().or_insert` keeps the first,
    // so a lookup gives the j that `facts.iter().position(|g| g.kind == k && g.id == id)` gives, and none where that
    // gives none. Built once, from `facts` alone.
    let mut first_at: HashMap<(&str, &str), usize> = HashMap::new();
    for (j, g) in facts.iter().enumerate() {
        first_at.entry((g.kind.as_str(), g.id.as_str())).or_insert(j);
    }
    let mut parents = vec![None; facts.len()];
    for (i, f) in facts.iter().enumerate() {
        if let Some((k, _)) = decl_of(kinds, &f.kind) {
            parents[i] = check_gap(i, f, k, kinds, &first_at, facts)?;
        }
    }
    check_gap_chains(&parents)?;
    // Each id to the index of its first fact, filled in document order and asked before fact i is put in: it holds
    // exactly the ids of facts[..i], each at its first index, so it finds the j `facts[..i].iter().position` finds.
    // The pass stops at the first i found, as the scan did.
    let mut first_of_id: HashMap<&str, usize> = HashMap::new();
    for (i, f) in facts.iter().enumerate() {
        if let Some(&j) = first_of_id.get(f.id.as_str()) {
            return Err(Refusal::document(format!("fact {i}: {} {j}", Way::DuplicateId.text())).into());
        }
        first_of_id.insert(f.id.as_str(), i);
    }
    for (i, f) in facts.iter().enumerate() {
        let k: &KindDecl = match decl_of(kinds, &f.kind) {
            Some((k, _)) => k,
            None => continue,
        };
        for (n, ((_, v), o)) in f.values.iter().zip(k.operands.iter()).enumerate() {
            let at = |w: Way| Refusal::document(format!("fact {i}: operand {n}: {}", w.text()));
            // The keys of `first_at` are the set of the document's (kind, id) pairs: a fact g with g.kind == c and
            // g.id == s stands in the document exactly where the pair is a key, as the `any` asked.
            if let (Some(c), FactValue::Str(s)) = (&o.names, v) {
                if !first_at.contains_key(&(c.as_str(), s.as_str())) {
                    return Err(at(Way::NamesNoFact).into());
                }
            }
            // After the duplicate-id pass no id stands twice, so each evidence id names at most one fact, and a fact
            // of kind c with that id is the one `first_at` gives for (c, id). Their indices, sorted and each kept
            // once, are the facts the filter took, in document order, each once however often its id is evidence.
            if let Some(c) = &o.copy_of {
                let mut at_of: Vec<usize> =
                    f.evidence.iter().filter_map(|e| first_at.get(&(c.as_str(), e.id.as_str())).copied()).collect();
                at_of.sort_unstable();
                at_of.dedup();
                let counted: Vec<&Fact> = at_of.iter().map(|&j| &facts[j]).collect();
                if counted.is_empty() {
                    return Err(at(Way::CopyEvidenceNone).into());
                }
                if counted.len() > 1 {
                    return Err(at(Way::CopyEvidenceMany).into());
                }
                if count_value(kinds, counted[0]) != *v {
                    return Err(at(Way::CopyNotCount).into());
                }
            }
        }
    }
    Ok(())
}

/// The operand of a GAP KIND that names a gap construct, with its withheld-kind and extent operands: the first
/// operand that declares both construct keys (`construct_kind_operand` and `construct_extent_operand`). A kind with
/// such an operand is a gap kind, whatever its name; none where the kind is not one.
fn gap_operand(k: &KindDecl) -> Option<(&Operand, &String, &String)> {
    k.operands.iter().find_map(|o| match (&o.construct_kind_operand, &o.construct_extent_operand) {
        (Some(ko), Some(eo)) => Some((o, ko, eo)),
        _ => None,
    })
}

/// The value a fact holds for an operand, by the operand's name.
fn value_of<'a>(f: &'a Fact, name: &str) -> Option<&'a FactValue> {
    f.values.iter().find(|(n, _)| n == name).map(|(_, v)| v)
}

/// Check a gap against its construct and return its parent index when its ground names a gap of the same kind.
/// That ground must exist, share the construct, and the child's withheld-fact reference must not be null.
/// In either case the construct must be declared, and its declaration must allow the gap's withheld kind and
/// extent. `check_fact` already checked the status and operands of every gap.
fn check_gap(
    i: usize,
    f: &Fact,
    k: &KindDecl,
    kinds: &KindList,
    first_at: &HashMap<(&str, &str), usize>,
    facts: &[Fact],
) -> Result<Option<usize>, Stop> {
    let refuse = |why: String| Err(Refusal::document(format!("fact {i}: {why}")).into());
    let (o, ko, eo) = match gap_operand(k) {
        Some(x) => x,
        None => return Ok(None),
    };
    let c = match value_of(f, &o.name) {
        Some(FactValue::Str(c)) => c,
        _ => return Ok(None),
    };
    let mut parent = None;
    if let Some(go) = &o.construct_ground_operand {
        let ground = k.operands.iter().find(|p| &p.name == go);
        let named_kind = ground.and_then(|p| p.kind_operand.as_ref()).and_then(|n| value_of(f, n));
        if let (Some(FactValue::Str(gid)), Some(FactValue::Str(nk))) = (value_of(f, go), named_kind) {
            if *nk == f.kind {
                // `first_at` gives the FIRST index of (kind, id), the j the scan in document order gave
                let j = match first_at.get(&(f.kind.as_str(), gid.as_str())) {
                    Some(&j) => j,
                    None => return refuse("the gap's ground names a gap that is not in the document".to_string()),
                };
                let named_construct = facts.get(j).and_then(|g| value_of(g, &o.name));
                if !matches!(named_construct, Some(FactValue::Str(name)) if name == c) {
                    return refuse(format!("the gap's construct {} is not the construct of the gap it names (fact {j})", shown(c)));
                }
                let withheld = k
                    .operands
                    .iter()
                    .find(|p| p.ty == OperandType::Reference && &p.name != go && p.kind_operand.as_ref() == Some(ko));
                if let Some(r) = withheld {
                    if value_of(f, &r.name) == Some(&FactValue::Null) {
                        return refuse("the gap's ground is a gap and its reference to the withheld fact is null".to_string());
                    }
                }
                parent = Some(j);
            }
        }
    }
    let decl = match kinds.files.iter().flat_map(|file| file.constructs.iter()).find(|d| d.id == *c) {
        Some(d) => d,
        None => return refuse(format!("the gap's construct {} is declared by no handed file", shown(c))),
    };
    if let (Some(FactValue::Str(w)), ConstructKinds::List(ws)) = (value_of(f, ko), &decl.kinds) {
        if !ws.contains(w) {
            return refuse(format!("the gap's withheld kind {} is not in the kinds of construct {}", shown(w), decl.id));
        }
    }
    if let Some(FactValue::Str(x)) = value_of(f, eo) {
        if !decl.extents.contains(x) {
            return refuse(format!("the gap's extent {} is not an extent of construct {}", shown(x), decl.id));
        }
    }
    Ok(parent)
}

/// All links preserve the construct, and every endpoint was declaration-checked above. A path must reach
/// a gap with no same-kind ground. A position visited from an earlier start already reaches such a gap.
fn check_gap_chains(parents: &[Option<usize>]) -> Result<(), Stop> {
    let mut visited_from = vec![None; parents.len()];
    for start in 0..parents.len() {
        let mut current = start;
        while let Some(parent) = parents[current] {
            match visited_from[current] {
                Some(origin) if origin == start => {
                    return Err(Refusal::document(format!(
                        "fact {start}: the gap's ground chain does not end in a gap with no same-kind ground"
                    )).into());
                }
                Some(_) => break,
                None => visited_from[current] = Some(start),
            }
            current = parent;
        }
    }
    Ok(())
}

/// count_value.
fn count_value(kinds: &KindList, g: &Fact) -> FactValue {
    let k: &KindDecl = match decl_of(kinds, &g.kind) {
        Some((k, _)) => k,
        None => return FactValue::Null,
    };
    match k.operands.iter().find(|o| is_number(o)) {
        Some(o) => match g.values.iter().find(|(n, _)| *n == o.name) {
            Some((_, v)) => v.clone(),
            None => FactValue::Null,
        },
        None => FactValue::Null,
    }
}

/// check_rows.
pub fn check_rows(kinds: &KindList, rows: &[Row]) -> Result<(), Refusal> {
    for row in rows {
        let refuse = |column: &str, why: String| Refusal::row(row.position, None, Some(column), why);
        if row.operation != "O01" {
            let mut read: Vec<(&str, &String)> = Vec::new();
            for k in &row.input_kind {
                read.push(("input_kind", k));
            }
            for b in &row.bindings {
                read.push(("bindings", &b.fact_kind));
            }
            for (column, kind) in read {
                if let Some((k, _)) = decl_of(kinds, kind) {
                    // a row of the decision for each group is exempt from this refusal alone (its own checks: admit.rs)
                    if !k.operands.is_empty() && row.operation != "O14" {
                        return Err(refuse(column, Way::LandedReadsOperands.text().to_string()));
                    }
                }
            }
            continue;
        }
        let m: &[(String, Value)] = match json::get(&row.columns, "parameters") {
            Some(Value::Obj(m)) => m.as_slice(),
            _ => continue,
        };
        let binding: &str = match json::get(m, "relation").and_then(|r| match r {
            Value::Obj(x) => json::get(x, "facts"),
            _ => None,
        }) {
            Some(Value::Str(s)) => s.as_str(),
            _ => continue,
        };
        let kind: &str = match row.bindings.iter().find(|b| b.name == binding) {
            Some(b) => b.fact_kind.as_str(),
            None => continue,
        };
        let place: Option<(usize, usize, &KindDecl)> = kinds.files.iter().enumerate().find_map(|(fi, f)| {
            f.kinds.iter().enumerate().find(|(_, k)| k.id == kind).map(|(ki, k)| (fi, ki, k))
        });
        let (fi, ki, k): (usize, usize, &KindDecl) = match place {
            Some(x) => x,
            None => continue,
        };
        if let Some(Value::Arr(items)) = json::get(m, "predicates") {
            for (j, item) in items.iter().enumerate() {
                let p: Predicate = match Predicate::from_json(item) {
                    Ok(p) => p,
                    Err(_) => return Err(refuse("parameters", format!("predicate {j}: {}", Way::NotAPredicate.text()))),
                };
                let name: &str = p.field.name.as_str();
                if p.kind == PredicateKind::Type && !FIXED_SIX.contains(&name) && !k.operands.iter().any(|o| o.name == name) {
                    let why: String = format!("predicate {j}: vocabulary file {fi}: kind {ki}: {}", Way::TypeFieldUndeclared.text());
                    return Err(refuse("parameters", why));
                }
                if let Err(w) = check_predicate(&p, k) {
                    return Err(refuse("parameters", format!("predicate {j}: {}", w.text())));
                }
            }
        }
        if let Some(Value::Arr(items)) = json::get(m, "captures") {
            for (j, item) in items.iter().enumerate() {
                let name: Option<&Value> = match item {
                    Value::Obj(x) => json::get(x, "name"),
                    _ => None,
                };
                if let Some(Value::Str(s)) = name {
                    if k.operands.iter().any(|o| o.name == *s && o.sort == Sort::Note) {
                        return Err(refuse("parameters", format!("capture {j}: {}", Way::CaptureOfNote.text())));
                    }
                }
            }
        }
    }
    Ok(())
}

pub(super) fn check_predicate(p: &Predicate, k: &KindDecl) -> Result<(), Way> {
    check_predicate_in(p, k, None)
}

/// A lookup the kind declares (kinds.rs `lookups`, filled by lookup.rs at the read), as the operand a row of the
/// fourteenth operator may test. A membership: a string value, nullable (the fill writes null where it cannot say), its
/// closed list the membership's two words, `some` then `none`. A copy: an operand of the asker of the type and the
/// closed list the kind looked in declares for the operand it takes, nullable whatever that operand says (the fill
/// writes null where it cannot say), with no `none` word of its own. A count is no such operand: its name is the
/// asker's own integer operand.
pub(super) fn member_operand(kinds: &KindList, k: &KindDecl, name: &str) -> Option<Operand> {
    let m = k.lookups.iter().find(|m| m.name == name)?;
    let (ty, words) = match &m.way {
        super::lookup::Way::Member => (OperandType::String, Some(vec![m.some.clone(), m.none.clone()])),
        super::lookup::Way::Copy { take } => {
            let (b, _) = decl_of(kinds, &m.in_kind)?;
            let t = b.operands.iter().find(|o| &o.name == take)?;
            (t.ty, t.words.clone())
        }
        super::lookup::Way::Count => return None,
    };
    Some(Operand {
        name: m.name.clone(),
        ty,
        nullable: true,
        words,
        sort: Sort::Value,
        copy_of: None,
        names: None,
        kind_operand: None,
        construct_kind_operand: None,
        construct_extent_operand: None,
        construct_ground_operand: None,
        work: Vec::new(),
    })
}

/// The predicate check; where the kinds list is handed, a name that is no operand of the kind but a membership or a
/// copy it declares is checked as `member_operand` gives it.
pub(super) fn check_predicate_in(p: &Predicate, k: &KindDecl, members: Option<&KindList>) -> Result<(), Way> {
    let name: &str = p.field.name.as_str();
    if p.kind == PredicateKind::Member {
        if p.set.is_empty() {
            return Err(Way::MemberSetEmpty);
        }
        if p.set.len() > SET_MAX {
            return Err(Way::MemberSetOverBound);
        }
    }
    if FIXED_SIX.contains(&name) {
        if p.kind == PredicateKind::Cmp {
            return Err(Way::CmpOnFixedField);
        }
        return Ok(());
    }
    let filled: Option<Operand> = members.and_then(|kinds| member_operand(kinds, k, name));
    let o: &Operand = match k.operands.iter().find(|o| o.name == name) {
        Some(o) => o,
        None => match &filled {
            Some(m) => m,
            None => return Err(Way::FieldUndeclared),
        },
    };
    if o.sort == Sort::Note {
        return Err(Way::PredicateOnNote);
    }
    match p.kind {
        PredicateKind::Cmp => {
            if o.ty != OperandType::Integer {
                return Err(Way::CmpOnNonInteger);
            }
            if !canonical_int(&p.value) {
                return Err(Way::BoundNotCanonical);
            }
            if !int_in_bounds(&p.value) {
                return Err(Way::BoundOutsideForm);
            }
            Ok(())
        }
        PredicateKind::Literal => literal_fits(&p.value, o),
        PredicateKind::Member => {
            for x in &p.set {
                literal_fits(x, o)?;
            }
            Ok(())
        }
        PredicateKind::Type => Ok(()),
    }
}

fn literal_fits(x: &str, o: &Operand) -> Result<(), Way> {
    match o.ty {
        OperandType::Integer if !(canonical_int(x) && int_in_bounds(x)) => return Err(Way::LiteralNotInteger),
        OperandType::Boolean if !(x == "true" || x == "false") => return Err(Way::LiteralNotBoolean),
        _ => {}
    }
    if let Some(ws) = &o.words {
        if !ws.iter().any(|w| w == x) {
            return Err(Way::LiteralOutsideList);
        }
    }
    Ok(())
}
