//! The load's rules for a row of O14 DECIDE_EACH, the decision for each group of a key, and for the rows around it:
//! who writes and who reads a kind (run before the values code's check of the rows); then, where words files are
//! handed, a row's own words file, the one handed file that lists its emit kind (a row whose emit kind no handed file
//! lists refused before any test of the new form's own of any row); the new form's own checks (its
//! relation of one kind, its table, the bar on a reserved name, the values code's predicate check over its table, the
//! stamp, the answer kind's declaration, the expected list, and an absence read only over a whole listing, by each
//! word's reading where the row's words file carries readings and by its name under a bare one; the none rule, by each
//! word's reading, the rule on a line reached past a line that tests a membership whose list declares a whole
//! word or a copy by part of the identity that owes its list's whole, and the fold rule, a fold's table made from
//! the row's words file's order; and the refusal of a predicate of the type kind in a table's line); and, over
//! the schedule, the order across the rule set, the depth of the answer kinds and the longest id. Each refusal names
//! the row by its position and its rule id (two rows where the rule is of two) and takes a closed code of `AdmitWay`.

use super::kinds::{KindDecl, KindList, OperandType, Sort, Writer, FIXED};
use super::rows::Row;
use super::schedule::Schedule;
use super::fold;
use super::lookup::{copy_owes, Left, Member, Way, Whole};
use super::types::{CmpOp, Expected, FieldMap, IdentityKey, Outcome, PrecedenceRow, PrecedenceTable, Predicate, PredicateKind};
use super::values::{check_predicate_in, decl_of, FIXED_SIX};
use super::words::{listing, CountKind, Reading, Words};
use super::{Named, Refusal};
use crate::json::{self, Value};

const OPERATORS: &str = include_str!(concat!(env!("CARGO_MANIFEST_DIR"), "/vocab/OPERATORS.json"));

/// The ways the load refuses a rule set by these rules, each with its closed code and its one fixed line.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum AdmitWay {
    EmitNotEvaluator,
    OlderReadsEvaluatorKind,
    WordsAbsent,
    RelationNotOneKind,
    ParametersUnread,
    TableRowNotSelection,
    WordNotInWords,
    PredicateOnReserved,
    ReadsIdOrNote,
    KeyUndeclared,
    NamesWordOrMissing,
    StampFields,
    StampLiteral,
    StampKeyed,
    StampTwice,
    EmitUndeclared,
    ExpectedStampsFixed,
    ExpectedLacksStamp,
    ExpectsNotEmitters,
    CountUndeclared,
    WholeNullable,
    StampIsCountCopy,
    CountCopyIsWhole,
    CountKeyNotIdentity,
    AbsenceNotWhole,
    BindingOutsideInputKind,
    ReadsBeforeEmitter,
    KindDepthOver,
    IdOverLimit,
    NoneNotWhole,
    NoneNeedsReadings,
    PartFoldNotPartTable,
    FoldNotPartTable,
    CopyByPartNotWhole,
    LinePastMember,
    LinePastCopy,
    TypeInTable,
    BoundKeyNotIdentity,
    EmitUnlisted,
}

pub const ADMIT_WAYS: [AdmitWay; 39] = [
    AdmitWay::EmitNotEvaluator,
    AdmitWay::OlderReadsEvaluatorKind,
    AdmitWay::WordsAbsent,
    AdmitWay::RelationNotOneKind,
    AdmitWay::ParametersUnread,
    AdmitWay::TableRowNotSelection,
    AdmitWay::WordNotInWords,
    AdmitWay::PredicateOnReserved,
    AdmitWay::ReadsIdOrNote,
    AdmitWay::KeyUndeclared,
    AdmitWay::NamesWordOrMissing,
    AdmitWay::StampFields,
    AdmitWay::StampLiteral,
    AdmitWay::StampKeyed,
    AdmitWay::StampTwice,
    AdmitWay::EmitUndeclared,
    AdmitWay::ExpectedStampsFixed,
    AdmitWay::ExpectedLacksStamp,
    AdmitWay::ExpectsNotEmitters,
    AdmitWay::CountUndeclared,
    AdmitWay::WholeNullable,
    AdmitWay::StampIsCountCopy,
    AdmitWay::CountCopyIsWhole,
    AdmitWay::CountKeyNotIdentity,
    AdmitWay::AbsenceNotWhole,
    AdmitWay::BindingOutsideInputKind,
    AdmitWay::ReadsBeforeEmitter,
    AdmitWay::KindDepthOver,
    AdmitWay::IdOverLimit,
    AdmitWay::NoneNotWhole,
    AdmitWay::NoneNeedsReadings,
    AdmitWay::PartFoldNotPartTable,
    AdmitWay::FoldNotPartTable,
    AdmitWay::CopyByPartNotWhole,
    AdmitWay::LinePastMember,
    AdmitWay::LinePastCopy,
    AdmitWay::TypeInTable,
    AdmitWay::BoundKeyNotIdentity,
    AdmitWay::EmitUnlisted,
];

impl AdmitWay {
    pub fn code(self) -> &'static str {
        match self {
            AdmitWay::EmitNotEvaluator => "each_emit_not_evaluator",
            AdmitWay::OlderReadsEvaluatorKind => "older_reads_evaluator_kind",
            AdmitWay::WordsAbsent => "each_words_absent",
            AdmitWay::RelationNotOneKind => "each_relation_not_one_kind",
            AdmitWay::ParametersUnread => "each_parameters_unread",
            AdmitWay::TableRowNotSelection => "each_table_row_not_selection",
            AdmitWay::WordNotInWords => "each_word_not_in_words",
            AdmitWay::PredicateOnReserved => "each_predicate_on_reserved",
            AdmitWay::ReadsIdOrNote => "each_reads_id_or_note",
            AdmitWay::KeyUndeclared => "each_key_undeclared",
            AdmitWay::NamesWordOrMissing => "each_names_word_or_missing",
            AdmitWay::StampFields => "each_stamp_fields",
            AdmitWay::StampLiteral => "each_stamp_literal",
            AdmitWay::StampKeyed => "each_stamp_keyed",
            AdmitWay::StampTwice => "each_stamp_twice",
            AdmitWay::EmitUndeclared => "each_emit_undeclared",
            AdmitWay::ExpectedStampsFixed => "each_expected_stamps_fixed",
            AdmitWay::ExpectedLacksStamp => "each_expected_lacks_stamp",
            AdmitWay::ExpectsNotEmitters => "each_expects_not_emitters",
            AdmitWay::CountUndeclared => "each_count_undeclared",
            AdmitWay::WholeNullable => "each_whole_nullable",
            AdmitWay::StampIsCountCopy => "each_stamp_is_count_copy",
            AdmitWay::CountCopyIsWhole => "each_count_copy_is_whole",
            AdmitWay::CountKeyNotIdentity => "each_count_key_not_identity",
            AdmitWay::AbsenceNotWhole => "each_absence_not_whole",
            AdmitWay::BindingOutsideInputKind => "binding_outside_input_kind",
            AdmitWay::ReadsBeforeEmitter => "reads_before_emitter",
            AdmitWay::KindDepthOver => "kind_depth_over",
            AdmitWay::IdOverLimit => "each_id_over_limit",
            AdmitWay::NoneNotWhole => "each_none_not_whole",
            AdmitWay::NoneNeedsReadings => "each_none_needs_readings",
            AdmitWay::PartFoldNotPartTable => "each_part_fold_not_part_table",
            AdmitWay::FoldNotPartTable => "each_fold_not_part_table",
            AdmitWay::CopyByPartNotWhole => "each_copy_by_part_not_whole",
            AdmitWay::LinePastMember => "each_line_past_member",
            AdmitWay::LinePastCopy => "each_line_past_copy",
            AdmitWay::TypeInTable => "each_type_in_table",
            AdmitWay::BoundKeyNotIdentity => "each_bound_key_not_identity",
            AdmitWay::EmitUnlisted => "each_emit_unlisted",
        }
    }

    pub fn text(self) -> &'static str {
        match self {
            AdmitWay::EmitNotEvaluator => "a row of the fourteenth operator emits a kind a fact-maker writes",
            AdmitWay::OlderReadsEvaluatorKind => "a row of an operator other than the fourteenth reads, by a binding, a kind the evaluator writes",
            AdmitWay::WordsAbsent => "a row of the fourteenth operator is in the rule set and no words file is handed in",
            AdmitWay::RelationNotOneKind => "the row's relation is not of exactly one kind: one input kind, one binding of that kind, and the relation naming it",
            AdmitWay::ParametersUnread => "the row's parameters do not read as the operator's typed inputs",
            AdmitWay::TableRowNotSelection => "a row of the table is not a selection with a reason_ref",
            AdmitWay::WordNotInWords => "a row of the table writes a word that is no word of the words file",
            AdmitWay::PredicateOnReserved => "a predicate of the table is on a reserved name (a fixed field or evidence)",
            AdmitWay::ReadsIdOrNote => "the row keys or tests the id of a kind the evaluator writes, or a note",
            AdmitWay::KeyUndeclared => "a key of the row is on a name its relation's kind does not declare",
            AdmitWay::NamesWordOrMissing => "a copied key or a stamp field of the row is named word or missing",
            AdmitWay::StampFields => "the row's stamp does not hold exactly the stamp fields the words file declares for its emit kind",
            AdmitWay::StampLiteral => "a stamp entry of the row is not a literal of its field's list",
            AdmitWay::StampKeyed => "a stamp field of the row is also one of its keys",
            AdmitWay::StampTwice => "the row's whole stamp is the whole stamp of another row that emits the kind",
            AdmitWay::EmitUndeclared => "the row's emit kind does not declare exactly the answer's operands with their types and sorts",
            AdmitWay::ExpectedStampsFixed => "an entry of the expected list stamps a fixed name",
            AdmitWay::ExpectedLacksStamp => "an entry of the expected list does not stamp every stamp field the words file declares for the kind",
            AdmitWay::ExpectsNotEmitters => "the expected list is not every row that emits the relation's kind, each with its whole stamp, in the rule set's order",
            AdmitWay::CountUndeclared => "a predicate tests a count's copy that the words file declares no count for",
            AdmitWay::WholeNullable => "a count's whole-listing operand is nullable in the relation's kind",
            AdmitWay::StampIsCountCopy => "a stamp field of the expected list is a count's copy",
            AdmitWay::CountCopyIsWhole => "a count's copy is a count's whole-listing operand",
            AdmitWay::CountKeyNotIdentity => "the row tests a count's copy and its key does not hold every identity operand of its relation's kind",
            AdmitWay::AbsenceNotWhole => "a row of the table whose word reads an absence or a disproven does not test the whole-listing value of a count it rests on",
            AdmitWay::BindingOutsideInputKind => "a binding of the row names a kind outside its input_kind",
            AdmitWay::ReadsBeforeEmitter => "a row reads a kind that a row scheduled after it emits",
            AdmitWay::KindDepthOver => "the rule set's answer kinds chain deeper than max_kind_depth",
            AdmitWay::IdOverLimit => "the rule set can form an answer id longer than its kind's file allows",
            AdmitWay::NoneNotWhole => "a line whose word reads holds, disproven or none tests a membership at its none word and does not test the word the membership declares its list whole by",
            AdmitWay::NoneNeedsReadings => "a line tests a membership at its none word without the word the membership declares its list whole by, and the words file of the bare form carries no reading of the line's word",
            AdmitWay::PartFoldNotPartTable => "the table of a part's fold is not the table partTable makes from the words file's order",
            AdmitWay::FoldNotPartTable => "the table of an obligation's fold is not the table partTable makes from the words file's order",
            AdmitWay::CopyByPartNotWhole => "a line tests a copy by part of the identity into a document's listing or a declared list that can be left out, or a lookup keyed on such a copy, and does not test that list's whole operand at its whole word",
            AdmitWay::LinePastMember => "a line whose word reads holds, disproven or none is reached past a line that tests a membership whose list declares a whole word, and the table's text does not show the line sound",
            AdmitWay::LinePastCopy => "a line whose word reads holds, disproven or none is reached past a line that tests a copy by part of the identity that owes its list's whole, and the table's text does not show the line sound",
            AdmitWay::TypeInTable => "a line of the table carries a predicate of the type kind",
            AdmitWay::BoundKeyNotIdentity => "a line of the table tests a bound lookup and the row's key does not hold every identity operand of its relation's kind",
            AdmitWay::EmitUnlisted => "a row of the fourteenth operator emits a kind that no words file handed in lists among its answer kinds",
        }
    }
}

fn named(r: &Row) -> Named {
    Named { position: r.position, rule_id: Some(r.rule_id.clone()) }
}

fn refuse(r: &Row, column: &str, w: AdmitWay) -> Refusal {
    Refusal::row(r.position, Some(r.rule_id.clone()), Some(column), w.text().to_string())
}

fn refuse_at(r: &Row, column: &str, place: String, w: &str) -> Refusal {
    Refusal::row(r.position, Some(r.rule_id.clone()), Some(column), format!("{place}: {w}"))
}

/// `max_kind_depth`, held in OPERATORS.json beside O14.
pub fn max_kind_depth() -> usize {
    let doc = json::parse(OPERATORS.as_bytes()).unwrap_or(Value::Null);
    let ops: &[Value] = match doc.get("operators") {
        Some(Value::Arr(a)) => a.as_slice(),
        _ => panic!("OPERATORS.json: no operators"),
    };
    for o in ops {
        if let (Some(Value::Str(id)), Some(Value::Int(n))) = (o.get("id"), o.get("max_kind_depth")) {
            if id == "O14" {
                return n.parse::<usize>().unwrap_or_else(|_| panic!("OPERATORS.json: max_kind_depth is not a count"));
            }
        }
    }
    panic!("OPERATORS.json: O14 holds no max_kind_depth")
}

fn writer(kinds: &KindList, kind: &str) -> Option<Writer> {
    decl_of(kinds, kind).map(|(k, _)| k.writer)
}

/// A ROW's WORDS FILE, after who-writes and before any test the new form's own checks make of any row (`check_form`,
/// where every reading of a words file is made): where one words file or more is handed,
/// each row of O14, in the rows' order, is held to the one handed file whose `answer_kinds` lists its emit kind
/// (`words::listing`), and the first row whose emit kind no handed file lists refuses the load at its column `emit`.
/// Where no words file is handed this asks nothing: `check_form` refuses such a row as before (words absent).
pub fn listed(files: &[Words], rows: &[Row]) -> Result<(), Refusal> {
    if files.is_empty() {
        return Ok(());
    }
    for r in rows.iter().filter(|r| r.operation == "O14") {
        if listing(files, &r.emit).is_none() {
            return Err(refuse(r, "emit", AdmitWay::EmitUnlisted));
        }
    }
    Ok(())
}

/// WHO WRITES AND WHO READS A KIND, before the values code's check of the rows: a row of O14 that emits a kind a
/// fact-maker writes (this clause is of the new form's rows alone: what a row of an older operator emits is not
/// changed); a row of any other operator that reads, by a binding, a kind the evaluator writes, named with the first
/// row that emits that kind where there is one.
pub fn who_writes(kinds: &KindList, rows: &[Row]) -> Result<(), Refusal> {
    for r in rows {
        if r.operation == "O14" {
            if writer(kinds, &r.emit) == Some(Writer::FactMaker) {
                return Err(refuse(r, "emit", AdmitWay::EmitNotEvaluator));
            }
            continue;
        }
        for b in &r.bindings {
            if writer(kinds, &b.fact_kind) == Some(Writer::Evaluator) {
                let mut names: Vec<Named> = vec![named(r)];
                if let Some(e) = rows.iter().find(|e| e.emit == b.fact_kind && e.position != r.position) {
                    names.push(named(e));
                }
                return Err(Refusal { rows: names, column: Some("bindings".to_string()), why: AdmitWay::OlderReadsEvaluatorKind.text().to_string() });
            }
        }
    }
    Ok(())
}

/// A row of O14's parameters, typed.
pub struct Form {
    pub kind: String,
    pub keys: Vec<IdentityKey>,
    pub table: PrecedenceTable,
    pub stamp: FieldMap,
    pub expects: Vec<Expected>,
}

fn read_form(r: &Row) -> Result<Form, Refusal> {
    // the relation of one kind: one input kind, one binding of that kind, the relation naming that binding
    if r.input_kind.len() != 1 || r.bindings.len() != 1 || r.bindings[0].fact_kind != r.input_kind[0] {
        return Err(refuse(r, "bindings", AdmitWay::RelationNotOneKind));
    }
    let m: &[(String, Value)] = match json::get(&r.columns, "parameters") {
        Some(Value::Obj(m)) => m.as_slice(),
        _ => return Err(refuse(r, "parameters", AdmitWay::ParametersUnread)),
    };
    match json::get(m, "relation").and_then(|v| v.get("facts")) {
        Some(Value::Str(s)) if *s == r.bindings[0].name => {}
        _ => return Err(refuse(r, "parameters", AdmitWay::RelationNotOneKind)),
    }
    let unread = |_e: String| refuse(r, "parameters", AdmitWay::ParametersUnread);
    let get = |n: &str| json::get(m, n).ok_or_else(|| refuse(r, "parameters", AdmitWay::ParametersUnread));
    Ok(Form {
        kind: r.input_kind[0].clone(),
        keys: super::types::list(get("keys")?, IdentityKey::from_json).map_err(unread)?,
        table: PrecedenceTable::from_json(get("table")?).map_err(unread)?,
        stamp: FieldMap::from_json(get("stamp")?).map_err(unread)?,
        expects: super::types::list(get("expects")?, Expected::from_json).map_err(unread)?,
    })
}

fn reserved(n: &str) -> bool {
    FIXED.contains(&n)
}

/// The row's own stamp as (field, literal) pairs, or None where an entry is not a literal.
fn literal_stamp(s: &FieldMap) -> Option<Vec<(String, String)>> {
    s.entries.iter().map(|e| match (&e.from_field, &e.literal) {
        (None, Some(l)) => Some((e.out.name.clone(), l.clone())),
        _ => None,
    }).collect()
}

fn is_stamp_field(expects: &[Expected], n: &str) -> bool {
    expects.iter().any(|e| e.stamp.iter().any(|(s, _)| s == n))
}

/// The copied keys, as the operator writes them (`copiedKeys`): the key's fields that no entry stamps and that are no
/// reserved name, in the key's order.
fn copied_keys(f: &Form) -> Vec<String> {
    f.keys.iter().map(|k| k.field.name.clone()).filter(|n| !is_stamp_field(&f.expects, n) && !reserved(n)).collect()
}

fn tests(p: &Predicate, c: &CountKind) -> bool {
    p.field.name == c.number
}

fn tests_whole(p: &Predicate, c: &CountKind) -> bool {
    p.kind == PredicateKind::Literal && p.field.name == c.whole && p.value == c.whole_value
}

fn row_tests_whole(when: &[Predicate], c: &CountKind) -> bool {
    when.iter().any(|p| tests_whole(p, c))
}

fn tests_down(p: &Predicate, c: &CountKind) -> bool {
    tests(p, c)
        && (matches!(p.kind, PredicateKind::Literal | PredicateKind::Member)
            || (p.kind == PredicateKind::Cmp && matches!(p.op, Some(CmpOp::Eq) | Some(CmpOp::Le) | Some(CmpOp::Lt))))
}

fn tests_up(p: &Predicate, c: &CountKind) -> bool {
    tests(p, c)
        && (matches!(p.kind, PredicateKind::Literal | PredicateKind::Member)
            || (p.kind == PredicateKind::Cmp && matches!(p.op, Some(CmpOp::Eq) | Some(CmpOp::Ge) | Some(CmpOp::Gt))))
}

/// The new form's own checks, row by row, after who-writes and before the values code's check of the rows. Each row
/// is held to its own words file, the handed file that lists its emit kind (`listed` has refused a row no handed
/// file lists), and every reading of a words file for the row below is of that file but two: the expected list's
/// stamps, of the kind the row reads, are asked of the handed file that lists that kind, and pass where none does.
/// With no words file handed, a row of O14 is refused (words absent).
pub fn check_form(kinds: &KindList, files: &[Words], rows: &[Row]) -> Result<(), Refusal> {
    for r in rows.iter().filter(|r| r.operation == "O14") {
        let words: &Words = match listing(files, &r.emit) {
            Some(w) => w,
            None if files.is_empty() => return Err(refuse(r, "operation", AdmitWay::WordsAbsent)),
            None => return Err(refuse(r, "emit", AdmitWay::EmitUnlisted)),
        };
        let f: Form = read_form(r)?;
        let rel: &KindDecl = match decl_of(kinds, &f.kind) {
            Some((k, _)) => k,
            None => return Err(refuse(r, "input_kind", AdmitWay::RelationNotOneKind)),
        };
        let rel_evaluator = rel.writer == Writer::Evaluator;

        // the table: selections with a word of the words file
        for (i, t) in f.table.rows.iter().enumerate() {
            match (&t.outcome, &t.reason_ref) {
                (Outcome::Selection, Some(w)) => {
                    if !words.words.contains(w) {
                        return Err(refuse_at(r, "parameters", format!("table row {i}"), AdmitWay::WordNotInWords.text()));
                    }
                }
                _ => return Err(refuse_at(r, "parameters", format!("table row {i}"), AdmitWay::TableRowNotSelection.text())),
            }
        }
        // THE TYPE PREDICATE: no line of the table carries a predicate of the type kind.
        for (i, t) in f.table.rows.iter().enumerate() {
            for (j, p) in t.when.iter().enumerate() {
                if p.kind == PredicateKind::Type {
                    return Err(refuse_at(r, "parameters", format!("table row {i}, predicate {j}"), AdmitWay::TypeInTable.text()));
                }
            }
        }
        // THE NONE RULE: a line whose word reads holds, disproven or none and that tests a membership at its none word
        // tests in the same line the operand and word the membership declares its list whole by. A membership declared
        // whole always, or with no whole word (a list read from source or a document's listing), asks nothing here; a
        // line whose word reads not established may read a none bare.
        for (i, t) in f.table.rows.iter().enumerate() {
            let w: &str = t.reason_ref.as_deref().unwrap_or("");
            for (j, p) in t.when.iter().enumerate() {
                for m in rel.lookups.iter().filter(|m| m.name == p.field.name && m.way == Way::Member) {
                    let at_none = match p.kind {
                        PredicateKind::Literal => p.value == m.none,
                        PredicateKind::Member => p.set.iter().any(|x| *x == m.none),
                        _ => false,
                    };
                    let (wo, wv) = match &m.whole {
                        Some(Whole::At { operand, word }) => (operand, word),
                        _ => continue,
                    };
                    let whole = t.when.iter().any(|q| q.kind == PredicateKind::Literal && q.field.name == *wo && q.value == *wv);
                    if !at_none || whole {
                        continue;
                    }
                    match words.reading(w) {
                        Some(Reading::NotEstablished) => {}
                        Some(_) => return Err(refuse_at(r, "parameters", format!("table row {i}, predicate {j}"), AdmitWay::NoneNotWhole.text())),
                        None => return Err(refuse_at(r, "parameters", format!("table row {i}, predicate {j}"), AdmitWay::NoneNeedsReadings.text())),
                    }
                }
            }
        }
        // THE TERM FOR A COPY BY PART OF THE IDENTITY: a line that tests a copy by part of the identity into a
        // document's listing or a declared list that can be left out, or a membership or copy keyed on such a copy, tests in the
        // same line the operand and word that copy's declaration names its list whole by, whatever the line's word. A
        // copy by the whole identity, a copy into a list that cannot be left out, and anything keyed on either owe
        // nothing. The word owed is the list the copy looked in; a membership keyed on it owes its own by the none rule.
        for (i, t) in f.table.rows.iter().enumerate() {
            for (j, p) in t.when.iter().enumerate() {
                for m in rel.lookups.iter().filter(|m| m.name == p.field.name) {
                    let mut owed: Vec<(String, String)> = copy_owes(kinds, m).into_iter().collect();
                    for (l, _) in &m.key {
                        if let super::lookup::Left::Operand(n) = l {
                            if let Some(c) = rel.lookups.iter().find(|c| c.name == *n) {
                                owed.extend(copy_owes(kinds, c));
                            }
                        }
                    }
                    for (wo, wv) in &owed {
                        if !t.when.iter().any(|q| q.kind == PredicateKind::Literal && q.field.name == *wo && q.value == *wv) {
                            return Err(refuse_at(r, "parameters", format!("table row {i}, predicate {j}"), AdmitWay::CopyByPartNotWhole.text()));
                        }
                    }
                }
            }
        }
        // THE RULE ON A LINE REACHED PAST A LINE THAT TESTS A MEMBERSHIP OR A COPY (`line_past`).
        line_past(kinds, words, rel, &f.table).map_err(|(i, w)| refuse_at(r, "parameters", format!("table row {i}"), w.text()))?;
        // THE FOLD RULE: a row that folds answers (its expected list is not empty) carries exactly the table the built
        // function makes from the words file's order, each row's place, tests, outcome and word (the rank, which no
        // step of the decision reads, set aside): partTable's, the one table of a fold, where it folds a part (a row
        // whose emit kind another row of the decision for each group reads) and where it folds an obligation (a row
        // whose answers no such row reads); each fold has its own refusal. A words file of the bare form carries no order and asks nothing here: it is read only for a
        // load the caller does not say is a served claim's (mod.rs refuses it for one), as before this rule.
        if let (false, Some(order)) = (f.expects.is_empty(), &words.order) {
            let part: bool = rows.iter().any(|o| o.operation == "O14" && o.position != r.position && o.input_kind.iter().any(|k| *k == r.emit));
            let want = fold::fold_table(super::words::NO_CASE, order);
            let way = if part { AdmitWay::PartFoldNotPartTable } else { AdmitWay::FoldNotPartTable };
            let same = |a: &PrecedenceRow, b: &PrecedenceRow| a.when == b.when && a.outcome == b.outcome && a.reason_ref == b.reason_ref;
            let n = f.table.rows.len().max(want.rows.len());
            for i in 0..n {
                let fine = match (f.table.rows.get(i), want.rows.get(i)) {
                    (Some(a), Some(b)) => same(a, b),
                    _ => false,
                };
                if !fine {
                    return Err(refuse_at(r, "parameters", format!("table row {i}"), way.text()));
                }
            }
        }
        // the bar on a reserved name, then a note or an evaluator kind's id, then the values code's predicate check
        for (i, t) in f.table.rows.iter().enumerate() {
            for (j, p) in t.when.iter().enumerate() {
                if reserved(&p.field.name) {
                    return Err(refuse_at(r, "parameters", format!("table row {i}, predicate {j}"), AdmitWay::PredicateOnReserved.text()));
                }
                if rel.operands.iter().any(|o| o.name == p.field.name && o.sort == Sort::Note) {
                    return Err(refuse_at(r, "parameters", format!("table row {i}, predicate {j}"), AdmitWay::ReadsIdOrNote.text()));
                }
                if let Err(w) = check_predicate_in(p, rel, Some(kinds)) {
                    return Err(refuse_at(r, "parameters", format!("table row {i}, predicate {j}"), w.text()));
                }
            }
        }
        for (i, k) in f.keys.iter().enumerate() {
            let n: &str = k.field.name.as_str();
            if (n == "id" && rel_evaluator) || rel.operands.iter().any(|o| o.name == n && o.sort == Sort::Note) {
                return Err(refuse_at(r, "parameters", format!("key {i}"), AdmitWay::ReadsIdOrNote.text()));
            }
            if !reserved(n) && !rel.operands.iter().any(|o| o.name == n) {
                return Err(refuse_at(r, "parameters", format!("key {i}"), AdmitWay::KeyUndeclared.text()));
            }
        }
        let copied: Vec<String> = copied_keys(&f);
        if copied.iter().any(|n| n == "word" || n == "missing") || f.stamp.entries.iter().any(|e| e.out.name == "word" || e.out.name == "missing") {
            return Err(refuse(r, "parameters", AdmitWay::NamesWordOrMissing));
        }

        // the stamp
        let stamp: Vec<(String, String)> = match literal_stamp(&f.stamp) {
            Some(s) => s,
            None => return Err(refuse(r, "parameters", AdmitWay::StampLiteral)),
        };
        let declared = match words.answer_kind(&r.emit) {
            Some(a) => a,
            None => return Err(refuse(r, "emit", AdmitWay::StampFields)),
        };
        let fields: Vec<&String> = stamp.iter().map(|(n, _)| n).collect();
        let want: Vec<&String> = declared.stamp.iter().map(|(n, _)| n).collect();
        if fields != want {
            return Err(refuse(r, "parameters", AdmitWay::StampFields));
        }
        for ((_, l), (_, list)) in stamp.iter().zip(declared.stamp.iter()) {
            if !list.contains(l) {
                return Err(refuse(r, "parameters", AdmitWay::StampLiteral));
            }
        }
        if stamp.iter().any(|(n, _)| f.keys.iter().any(|k| k.field.name == *n)) {
            return Err(refuse(r, "parameters", AdmitWay::StampKeyed));
        }
        for o in rows.iter().filter(|o| o.operation == "O14" && o.position != r.position && o.emit == r.emit) {
            let other: Option<Vec<(String, String)>> = json::get(&o.columns, "parameters")
                .and_then(|m| m.get("stamp"))
                .and_then(|s| FieldMap::from_json(s).ok())
                .and_then(|s| literal_stamp(&s));
            if other.as_ref() == Some(&stamp) {
                return Err(Refusal { rows: vec![named(r), named(o)], column: Some("parameters".to_string()), why: AdmitWay::StampTwice.text().to_string() });
            }
        }

        // an absence needs the listing whole: a line of the strict branch that rests on a count (a line at or above it
        // tests the count) tests the count's whole-listing value itself; a line of any other word tests it where it
        // tests the count down, and so does each line above it that tests the count up. The strict branch is taken,
        // where the words file carries readings, for a word that reads holds or none; under a words file of the bare
        // form, by name, for the word named holds and the no-case word.
        let counts: Vec<&CountKind> = words.counts_of(&f.kind);
        for (i, t) in f.table.rows.iter().enumerate() {
            for (j, p) in t.when.iter().enumerate() {
                let copy = rel.operands.iter().any(|o| o.name == p.field.name && o.copy_of.is_some());
                if copy && !counts.iter().any(|c| c.number == p.field.name) {
                    return Err(refuse_at(r, "parameters", format!("table row {i}, predicate {j}"), AdmitWay::CountUndeclared.text()));
                }
            }
        }
        if counts.iter().any(|c| counts.iter().any(|d| d.number == c.whole)) {
            return Err(refuse(r, "input_kind", AdmitWay::CountCopyIsWhole));
        }
        for (i, e) in f.expects.iter().enumerate() {
            if e.stamp.iter().any(|(n, _)| counts.iter().any(|c| c.number == *n)) {
                return Err(refuse_at(r, "parameters", format!("expects item {i}"), AdmitWay::StampIsCountCopy.text()));
            }
        }
        for c in &counts {
            if rel.operands.iter().any(|o| o.name == c.whole && o.nullable) {
                return Err(refuse(r, "input_kind", AdmitWay::WholeNullable));
            }
        }
        let tests_a_count = f.table.rows.iter().any(|t| t.when.iter().any(|p| counts.iter().any(|c| tests(p, c))));
        if tests_a_count {
            let keyed: Vec<&str> = f.keys.iter().map(|k| k.field.name.as_str()).collect();
            if rel.operands.iter().any(|o| o.sort == Sort::Identity && !keyed.contains(&o.name.as_str())) {
                return Err(refuse(r, "parameters", AdmitWay::CountKeyNotIdentity));
            }
        }
        // THE KEY OF A ROW THAT TESTS A BOUND LOOKUP: a row a line of whose table tests a bound lookup (`bound`,
        // `tests_bound`) keys every identity operand of its relation's kind, so that each group it decides is of one
        // fact where no identity operand is null and no two written facts of the kind agree on every identity
        // operand. A row no line of which tests a bound lookup is not refused by this rule, whatever its key.
        let bs: Vec<Bound> = bound(kinds, rel);
        if f.table.rows.iter().any(|t| t.when.iter().any(|p| bs.iter().any(|b| tests_bound(rel, b, p)))) {
            let keyed: Vec<&str> = f.keys.iter().map(|k| k.field.name.as_str()).collect();
            if rel.operands.iter().any(|o| o.sort == Sort::Identity && !keyed.contains(&o.name.as_str())) {
                return Err(refuse(r, "parameters", AdmitWay::BoundKeyNotIdentity));
            }
        }
        for (i, t) in f.table.rows.iter().enumerate() {
            let w: &str = t.reason_ref.as_deref().unwrap_or("");
            let strict: bool = match &words.readings {
                Some(_) => matches!(words.reading(w), Some(Reading::Holds | Reading::None)),
                None => w == "holds" || w == super::words::NO_CASE,
            };
            let mut fine = true;
            for c in &counts {
                if strict {
                    let tested = f.table.rows[..=i].iter().any(|u| u.when.iter().any(|p| tests(p, c)));
                    fine = fine && (!tested || row_tests_whole(&t.when, c));
                } else {
                    let a = !t.when.iter().any(|p| tests_down(p, c)) || row_tests_whole(&t.when, c);
                    let b = f.table.rows[..i].iter().all(|u| !u.when.iter().any(|q| tests_up(q, c)) || row_tests_whole(&u.when, c));
                    fine = fine && a && b;
                }
            }
            if !fine {
                return Err(refuse_at(r, "parameters", format!("table row {i}"), AdmitWay::AbsenceNotWhole.text()));
            }
        }
        // the answer kind's declaration: exactly the answer's operands, in its order, with their types and sorts
        let emit: &KindDecl = match decl_of(kinds, &r.emit) {
            Some((k, _)) => k,
            None => return Err(refuse(r, "emit", AdmitWay::EmitUndeclared)),
        };
        let mut names: Vec<String> = copied.clone();
        names.extend(stamp.iter().map(|(n, _)| n.clone()));
        names.push("word".to_string());
        names.push("missing".to_string());
        let mut ok = emit.operands.len() == names.len() && emit.operands.iter().zip(names.iter()).all(|(o, n)| o.name == *n);
        ok = ok
            && emit.operands.iter().all(|o| {
                o.copy_of.is_none()
                    && o.names.is_none()
                    && o.kind_operand.is_none()
                    && o.construct_kind_operand.is_none()
                    && o.construct_extent_operand.is_none()
                    && o.construct_ground_operand.is_none()
            });
        if ok {
            for (idx, o) in emit.operands.iter().enumerate() {
                let fine = if idx < copied.len() {
                    // a copy: the relation's operand's type and closed list, nullable, an identity, no reference
                    match rel.operands.iter().find(|x| x.name == o.name) {
                        Some(x) => o.sort == Sort::Identity && o.nullable && x.ty == o.ty && x.words == o.words && o.ty != OperandType::Reference,
                        None => false,
                    }
                } else if idx < copied.len() + stamp.len() {
                    // a stamp field: an identity string whose closed list, if any, holds the row's literal
                    let lit: &String = &stamp[idx - copied.len()].1;
                    o.sort == Sort::Identity && o.ty == OperandType::String && o.words.as_ref().is_none_or(|ws| ws.contains(lit))
                } else if o.name == "word" {
                    o.sort == Sort::Value && o.ty == OperandType::String && o.nullable && o.words.as_ref() == Some(&words.words)
                } else {
                    o.sort == Sort::Note && o.ty == OperandType::String && o.nullable && o.words.is_none()
                };
                ok = ok && fine;
            }
        }
        if !ok {
            return Err(refuse(r, "emit", AdmitWay::EmitUndeclared));
        }

        // the expected list
        for (i, e) in f.expects.iter().enumerate() {
            if e.stamp.iter().any(|(n, _)| FIXED_SIX.contains(&n.as_str())) {
                return Err(refuse_at(r, "parameters", format!("expects item {i}"), AdmitWay::ExpectedStampsFixed.text()));
            }
            if let Some(a) = listing(files, &f.kind).and_then(|w| w.answer_kind(&f.kind)) {
                if a.stamp.iter().any(|(n, _)| !e.stamp.iter().any(|(m, _)| m == n)) {
                    return Err(refuse_at(r, "parameters", format!("expects item {i}"), AdmitWay::ExpectedLacksStamp.text()));
                }
            }
        }
        let emitters: Vec<Expected> = if rel_evaluator {
            rows.iter()
                .filter(|o| o.emit == f.kind)
                .map(|o| Expected {
                    rule_id: o.rule_id.clone(),
                    stamp: json::get(&o.columns, "parameters")
                        .and_then(|m| m.get("stamp"))
                        .and_then(|s| FieldMap::from_json(s).ok())
                        .and_then(|s| literal_stamp(&s))
                        .unwrap_or_default(),
                })
                .collect()
        } else {
            Vec::new()
        };
        if emitters != f.expects {
            return Err(refuse(r, "parameters", AdmitWay::ExpectsNotEmitters));
        }

    }
    Ok(())
}

/// A lookup the rule on a line reached past binds: a membership whose list declares a whole word (its `whole` at an
/// operand of the asker), or a copy by part of the identity that owes its list's whole (`copy_owes`), with the
/// asker's operand and word that say the list whole. A membership whole always, or with no whole word, binds nothing.
struct Bound<'a> {
    m: &'a Member,
    copy: bool,
    operand: String,
    word: String,
}

fn bound<'a>(kinds: &KindList, rel: &'a KindDecl) -> Vec<Bound<'a>> {
    let mut out: Vec<Bound<'a>> = Vec::new();
    for m in &rel.lookups {
        if m.way == Way::Member {
            if let Some(Whole::At { operand, word }) = &m.whole {
                out.push(Bound { m, copy: false, operand: operand.clone(), word: word.clone() });
            }
        } else if let Some((operand, word)) = copy_owes(kinds, m) {
            out.push(Bound { m, copy: true, operand, word });
        }
    }
    out
}

/// A predicate tests a bound lookup where it names the lookup, or names a lookup keyed on it (a membership and a copy
/// alike; a predicate of the type kind is refused before this rule, so a predicate here is a literal, a member set
/// or a comparison).
fn tests_bound(rel: &KindDecl, b: &Bound, p: &Predicate) -> bool {
    p.field.name == b.m.name
        || rel.lookups.iter().any(|k| k.name == p.field.name && k.key.iter().any(|(l, _)| matches!(l, Left::Operand(n) if *n == b.m.name)))
}

/// A predicate tests a membership at one word alone: a literal of that word, or a member set of that word and no other.
fn at_word(p: &Predicate, m: &Member, w: &str) -> bool {
    p.field.name == m.name
        && match p.kind {
            PredicateKind::Literal => p.value == w,
            PredicateKind::Member => !p.set.is_empty() && p.set.iter().all(|x| x == w),
            _ => false,
        }
}

/// A guard line for a list said whole by OPERAND at WORD: its only condition is OPERAND, by a literal or a member set,
/// naming every word of OPERAND's closed list other than WORD and no other word, and its word reads not established.
fn guard(rel: &KindDecl, words: &Words, t: &PrecedenceRow, operand: &str, word: &str) -> bool {
    if t.when.len() != 1 || !matches!(words.reading(t.reason_ref.as_deref().unwrap_or("")), Some(Reading::NotEstablished)) {
        return false;
    }
    let p: &Predicate = &t.when[0];
    let list: &Vec<String> = match rel.operands.iter().find(|o| o.name == operand).and_then(|o| o.words.as_ref()) {
        Some(l) if p.field.name == operand => l,
        _ => return false,
    };
    let mut named: Vec<&String> = match p.kind {
        PredicateKind::Literal => vec![&p.value],
        PredicateKind::Member => p.set.iter().collect(),
        _ => return false,
    };
    let mut others: Vec<&String> = list.iter().filter(|w| *w != word).collect();
    named.sort();
    named.dedup();
    others.sort();
    others.dedup();
    !others.is_empty() && named == others
}

/// THE PARTS OF ONE LINE'S TEXT that (c) reads, read once for each line of a table: its literals on an operand of
/// the asker that a fact-maker writes or one a copy fills, by operand; and the memberships it tests at one word alone,
/// at its `none` word and at its `some` word (`at_word`), each by its place in the relation's lookups. The maps are
/// for lookup alone: no order of theirs reaches the walk or a refusal.
struct Parts {
    literals: std::collections::BTreeMap<String, std::collections::BTreeSet<String>>,
    at_none: std::collections::BTreeSet<usize>,
    at_some: std::collections::BTreeSet<usize>,
}

fn parts_of(rel: &KindDecl, t: &PrecedenceRow) -> Parts {
    let filled = |n: &str| {
        (rel.writer == Writer::FactMaker && rel.operands.iter().any(|o| o.name == n && o.copy_of.is_none()))
            || rel.lookups.iter().any(|k| k.name == n && matches!(k.way, Way::Copy { .. }))
    };
    let mut literals: std::collections::BTreeMap<String, std::collections::BTreeSet<String>> = std::collections::BTreeMap::new();
    for p in t.when.iter().filter(|p| p.kind == PredicateKind::Literal && filled(&p.field.name)) {
        literals.entry(p.field.name.clone()).or_default().insert(p.value.clone());
    }
    let mut at_none: std::collections::BTreeSet<usize> = std::collections::BTreeSet::new();
    let mut at_some: std::collections::BTreeSet<usize> = std::collections::BTreeSet::new();
    for (x, k) in rel.lookups.iter().enumerate().filter(|(_, k)| k.way == Way::Member) {
        if t.when.iter().any(|p| at_word(p, k, &k.none)) {
            at_none.insert(x);
        }
        if t.when.iter().any(|p| at_word(p, k, &k.some)) {
            at_some.insert(x);
        }
    }
    Parts { literals, at_none, at_some }
}

/// (c): an earlier line E is not met where the later line L is met, at one member, by the two lines' texts: they
/// test one operand of the asker that a fact-maker writes, or one a copy fills, for equality with two different
/// literals; or they test one other membership, L at its `some` word and E at its `none` word; or (`one_fact`) E
/// tests a membership m at its `some` word and L tests at its `some` word a membership m2 into the same list, m and
/// m2 each keying every identity operand of that list by the same operands of the asker and one same value operand
/// of it by two different literals, and keying nothing else. Each group of a row that tests a bound lookup is one
/// member where no identity operand is null and no row of another operator adds facts of the row's kind to the run,
/// which neither refusal reads (`line_past` says both). It is decided from each line's `Parts` and, for the third
/// arm, from `one`, `one_fact` asked once of each pair of the relation's memberships (by their places).
fn not_met_where(rel: &KindDecl, one: &[Vec<bool>], b: &Bound, e: &Parts, l: &Parts) -> bool {
    let two_literals = e.literals.iter().any(|(n, ev)| l.literals.get(n).is_some_and(|lv| ev.iter().any(|v| lv.iter().any(|w| w != v))));
    let other_member = l.at_some.iter().any(|&x| rel.lookups[x].name != b.m.name && e.at_none.contains(&x));
    let same_fact = e.at_some.iter().any(|&x| l.at_some.iter().any(|&y| one[x][y]));
    two_literals || other_member || same_fact
}

/// `one_fact` of each ordered pair of the relation's memberships into one list, by their places in its lookups.
fn one_fact_pairs(kinds: &KindList, rel: &KindDecl) -> Vec<Vec<bool>> {
    let n = rel.lookups.len();
    let mut one: Vec<Vec<bool>> = vec![vec![false; n]; n];
    for (x, m) in rel.lookups.iter().enumerate().filter(|(_, m)| m.way == Way::Member) {
        for (y, m2) in rel.lookups.iter().enumerate().filter(|(_, m2)| m2.way == Way::Member) {
            one[x][y] = m2.in_kind == m.in_kind && one_fact(kinds, m, m2);
        }
    }
    one
}

/// The names a predicate names where it tests the bound lookup b (`tests_bound`): b's own and that of every lookup
/// keyed on it.
fn testers<'a>(rel: &'a KindDecl, b: &'a Bound) -> std::collections::BTreeSet<&'a str> {
    let mut names: std::collections::BTreeSet<&str> = std::collections::BTreeSet::new();
    names.insert(b.m.name.as_str());
    for k in rel.lookups.iter().filter(|k| k.key.iter().any(|(l, _)| matches!(l, Left::Operand(n) if *n == b.m.name))) {
        names.insert(k.name.as_str());
    }
    names
}

/// (c), its third arm, from the kinds file's text alone: two memberships m and m2 into one list key every identity
/// operand of that list (one at least), each by one pair whose left is an operand of the asker, the same for both;
/// and each keys one more operand, the same value operand of the list for both, by a literal, the two literals
/// different. Then the two select the same one fact, and one fact's operand is not two literals at once: where m2 is
/// at its `some` word, m is not, because the fact found holds the other literal and not because a row went unread.
/// It rests on the read's refusal of two written facts that agree on every identity operand of a kind some lookup
/// looks in (`lookup_identity_twice`, lookup.rs, `fill_at`), so that a list holds at most one written fact of an
/// identity; and it shows the later line sound where a group is one member, as the load makes each group of a row
/// that tests a bound lookup (`each_bound_key_not_identity`, `asker_identity_twice`), and no further. Two facts of
/// the list null at one identity operand and agreeing on every other are not refused by the read, and facts of the
/// list that a row of another operator adds to the run are read by neither refusal.
fn one_fact(kinds: &KindList, m: &Member, m2: &Member) -> bool {
    let list: &KindDecl = match decl_of(kinds, &m.in_kind) {
        Some((k, _)) if m2.in_kind == m.in_kind => k,
        _ => return false,
    };
    let ident: Vec<&str> = list.operands.iter().filter(|o| o.sort == Sort::Identity).map(|o| o.name.as_str()).collect();
    if ident.is_empty() {
        return false;
    }
    let asker_at = |k: &Member, o: &str| -> Option<String> {
        let on: Vec<&Left> = k.key.iter().filter(|(_, r)| r == o).map(|(x, _)| x).collect();
        match on.as_slice() {
            [Left::Operand(n)] => Some(n.clone()),
            _ => None,
        }
    };
    if !ident.iter().all(|o| asker_at(m, o).is_some() && asker_at(m, o) == asker_at(m2, o)) {
        return false;
    }
    let rest = |k: &'_ Member| -> Vec<(Left, String)> { k.key.iter().filter(|(_, r)| !ident.contains(&r.as_str())).cloned().collect() };
    let is_value = |v: &str| list.operands.iter().any(|o| o.name == v && o.sort == Sort::Value);
    match (rest(m).as_slice(), rest(m2).as_slice()) {
        ([(Left::Literal(x), v)], [(Left::Literal(y), w)]) => v == w && is_value(v) && x != y,
        _ => false,
    }
}

/// THE RULE ON A LINE REACHED PAST A LINE THAT TESTS A MEMBERSHIP OR A COPY. A table answers by the first line met,
/// and a bound lookup can read its `none` word, or no value, where the list was not read whole, so an earlier line
/// that tests it can be passed over wrongly. For each later line L whose word reads holds, disproven or none, and
/// each bound lookup x that a line above L tests, the load admits L where (a) L tests x's whole operand at its whole
/// word, or (b) L tests x (a membership at its `some` word; a copy at all, which by the term for a copy asks (a) on
/// the same line), or (d) a guard line for x's list stands above L; failing those, where each earlier line E that
/// tests x is (c) not met where L is met, at one member, by the two lines' texts, or (e) reads L's own word.
/// Otherwise the load refuses L, naming its line. (a), (b) and (c) show L sound where a group is one member, and
/// (d) and (e) for any group. A row that tests a bound lookup decides groups of one written fact where no identity
/// operand is null: the load refuses such a row whose key does not hold every identity operand of its relation's
/// kind (`each_bound_key_not_identity`, in `check_form`), and the read refuses two written facts that agree on every
/// identity operand of a kind some lookup looks in (`lookup_identity_twice`) or of a kind that declares a lookup
/// (`asker_identity_twice`), the only kind such a row asks over (lookup.rs, `fill_at`). Two facts null at one
/// identity operand and agreeing on every other are not refused, and the row's key puts them in one group; facts of
/// the kind that a row of another operator adds to the run are read by neither refusal. This rule does not read the
/// row's key. A line whose word
/// reads not established is never refused by this rule. Under a words file of the bare form a later line is bound
/// by its word's name, `holds` or the no-case word, and no other; no guard line is known there. The rule reads the
/// table's text alone.
fn line_past(kinds: &KindList, words: &Words, rel: &KindDecl, table: &PrecedenceTable) -> Result<(), (usize, AdmitWay)> {
    let bs: Vec<Bound> = bound(kinds, rel);
    if bs.is_empty() {
        return Ok(());
    }
    // what the walk has seen, kept as it goes, each line's text read once: for each bound lookup, in `bound`'s
    // order, the earlier lines that test it, in the table's order, and whether a guard line for its list stands
    // above; for each line, the parts (c) reads.
    let names: Vec<std::collections::BTreeSet<&str>> = bs.iter().map(|b| testers(rel, b)).collect();
    let one: Vec<Vec<bool>> = one_fact_pairs(kinds, rel);
    let parts: Vec<Parts> = table.rows.iter().map(|t| parts_of(rel, t)).collect();
    let mut earlier: Vec<Vec<usize>> = vec![Vec::new(); bs.len()];
    let mut guarded: Vec<bool> = vec![false; bs.len()];
    for (i, l) in table.rows.iter().enumerate() {
        let w: &str = l.reason_ref.as_deref().unwrap_or("");
        let binds: bool = match &words.readings {
            Some(_) => matches!(words.reading(w), Some(Reading::Holds | Reading::Disproven | Reading::None)),
            None => w == "holds" || w == super::words::NO_CASE,
        };
        if binds {
            for (x, b) in bs.iter().enumerate() {
                if earlier[x].is_empty() {
                    continue;
                }
                let a = l.when.iter().any(|q| q.kind == PredicateKind::Literal && q.field.name == b.operand && q.value == b.word);
                let tb = if b.copy { l.when.iter().any(|q| names[x].contains(q.field.name.as_str())) } else { l.when.iter().any(|q| at_word(q, b.m, &b.m.some)) };
                let d = words.readings.is_some() && guarded[x];
                if a || tb || d {
                    continue;
                }
                if earlier[x].iter().all(|&e| not_met_where(rel, &one, b, &parts[e], &parts[i]) || table.rows[e].reason_ref == l.reason_ref) {
                    continue;
                }
                let way = if b.copy { AdmitWay::LinePastCopy } else { AdmitWay::LinePastMember };
                return Err((i, way));
            }
        }
        // line i read: every line, binding or not, that tests a bound lookup is kept for the lines below it, and
        // every guard line sets its flag.
        for (x, b) in bs.iter().enumerate() {
            if l.when.iter().any(|p| names[x].contains(p.field.name.as_str())) {
                earlier[x].push(i);
            }
            if !guarded[x] && guard(rel, words, l, &b.operand, &b.word) {
                guarded[x] = true;
            }
        }
    }
    Ok(())
}

/// ORDER ACROSS THE RULE SET, over the schedule: a binding outside its row's input_kind; a row that reads, by a
/// binding, a kind that a row scheduled after it emits (naming both; the load does not reorder); answer kinds that
/// chain deeper than `max_kind_depth`; an answer id longer than its kind's file allows, worked out layer by layer from
/// the greatest id length the vocabulary files declare, the stamps of a row's first input kind asked of the handed
/// words file that lists that kind (none where no handed file lists it).
pub fn order(kinds: &KindList, files: &[Words], schedule: &Schedule) -> Result<(), Refusal> {
    let rows: &[Row] = &schedule.rows;
    for r in rows {
        if r.bindings.iter().any(|b| !r.input_kind.contains(&b.fact_kind)) {
            return Err(refuse(r, "bindings", AdmitWay::BindingOutsideInputKind));
        }
    }
    for (i, r) in rows.iter().enumerate() {
        for later in &rows[i + 1..] {
            if r.bindings.iter().any(|b| b.fact_kind == later.emit) {
                return Err(Refusal { rows: vec![named(r), named(later)], column: Some("bindings".to_string()), why: AdmitWay::ReadsBeforeEmitter.text().to_string() });
            }
        }
    }
    if !rows.iter().any(|r| r.operation == "O14") {
        return Ok(());
    }
    let max_depth: usize = max_kind_depth();
    let greatest: u64 = kinds.files.iter().filter_map(|f| f.max_id_length).max().unwrap_or(0);
    let mut depth: Vec<(String, usize)> = Vec::new();
    let mut longest: Vec<(String, u64)> = Vec::new();
    let at = |v: &Vec<(String, usize)>, k: &str| v.iter().find(|(n, _)| n == k).map(|(_, d)| *d).unwrap_or(0);
    // a kind no row of the form emits: its file's own greatest id length, else the greatest any file declares
    let len_of = |v: &Vec<(String, u64)>, k: &str| {
        v.iter().find(|(n, _)| n == k).map(|(_, d)| *d).unwrap_or_else(|| kinds.file_of(k).and_then(|f| f.max_id_length).unwrap_or(greatest))
    };
    for r in rows.iter().filter(|r| r.operation == "O14") {
        let rel: &str = r.input_kind[0].as_str();
        let d: usize = at(&depth, rel) + 1;
        if d > max_depth {
            return Err(refuse(r, "emit", AdmitWay::KindDepthOver));
        }
        match depth.iter_mut().find(|(n, _)| *n == r.emit) {
            Some(x) => x.1 = x.1.max(d),
            None => depth.push((r.emit.clone(), d)),
        }
        let m: u64 = len_of(&longest, rel);
        let stamps: u64 = listing(files, rel)
            .and_then(|w| w.answer_kind(rel))
            .map(|a| a.stamp.iter().map(|(_, ls)| 1 + ls.iter().map(|l| l.len() as u64).max().unwrap_or(0)).sum())
            .unwrap_or(0);
        let id: u64 = r.rule_id.len() as u64 + (3 + m).max(2 + stamps + 1 + m).max(2);
        let limit: u64 = kinds.file_of(&r.emit).and_then(|f| f.max_id_length).unwrap_or(greatest);
        if id > limit {
            return Err(refuse(r, "rule_id", AdmitWay::IdOverLimit));
        }
        match longest.iter_mut().find(|(n, _)| *n == r.emit) {
            Some(x) => x.1 = x.1.max(id),
            None => longest.push((r.emit.clone(), id)),
        }
    }
    Ok(())
}

#[cfg(test)]
mod planted_tests;

#[cfg(test)]
mod equal_tests;
