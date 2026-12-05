//! The run: the schedule's rows evaluated in order over a list of facts. A pure function of the vocabulary list handed
//! in, the rows and the facts (no I/O, no clock, no environment). The facts are one JSON document, a list of Fact objects in TYPES.json shape; an
//! invalid document or fact refuses the run before any row runs. Every row's `parameters` (an object keyed by the
//! operation's input names, already checked by rows.rs) is decoded into the operation's typed inputs before any row
//! runs; a value that does not decode refuses the run naming the row and column `parameters`, and nothing is evaluated.
//!
//! The reading of the parameters: each input is a JSON value in its TYPES.json shape, except a value of type List<Fact>
//! (Relation.facts, OrderedRelation.facts), which is a string naming one of the row's `bindings` by its `name` (an
//! unknown name refuses): the run's facts whose kind is that binding's fact_kind, in run order, resolved when the row
//! runs. So a Relation is {"facts": "<binding name>", "order": "<RelOrder>"}, a Group is {"key": [...], "members":
//! {"facts": "<binding name>", "order": ...}}, an OrderedGroup's members add "key" and "tie". O11's `domain` is the string
//! equal to the row's `domain` column, the gate's certificate lookup supplying the Certificate; O13's `certificates` is a
//! list of DomainRef, each supplying the run's certificate for that domain when the closure stratum produced one (a
//! certificate is never a profile literal); O08's `depth_cap` equals the row's `cap`, the row's own cap being its only
//! bound. An O14 row's cap is applied by the operator itself, which writes one fact and no answer where its groups are
//! more than the cap; its reading is then truncated with reason bound_exhausted.
//!
//! For a row other than O08 or O14, a `cap` the run reads (its text an unsigned 64-bit number; any other is applied as none)
//! bounds the items of four kinds of output (the facts of a Relation or OrderedRelation, the rows of OrderedBindings,
//! the groups of Groups): such an output that reaches the cap keeps its first `cap` items and the reading is truncated
//! with reason bound_exhausted, never an empty or complete result. O08's cap is its depth cap, and its reading carries
//! the walk's own mark. Every other output is left whole and its reading is not marked truncated. A Relation
//! output's facts, after any cap, get the row's `emit` as their kind and join the run's facts, in order. An O10 row
//! whose gate produces a certificate adds it to the run's certificates, where later rows' gates find it. O06, O07 and
//! O10 read as their Gated result, O11 as closedAntiJoinAt, the others as the operator.
//!
//! A GAP OF THE DOCUMENT IS READ INTO A ROW'S REASON. A gap is a fact of the document whose kind has an operand that
//! names a gap construct; it withholds the kind its withheld-kind operand holds. A gap in a taken document is known:
//! kernel/src/eval/values.rs `check_fact`, asked by `check_document` in `read_facts`, refuses first a fact of a gap
//! kind whose status is not known (`gap_not_known`), so `gaps_of` reads no gap's status. Each gap is kind-wide or not by one
//! function (kernel/src/eval/lookup.rs, `named_fact`, and `kind_wide`, its negation; `gaps_of` asks it of each gap,
//! once, over the facts document): a gap at the extent `fact` whose one reference to the withheld fact names exactly
//! one fact of the document, of the withheld kind, that is not known (any status but known) or is known and holds
//! null on an operand, is not kind-wide, and names that fact; every other gap is kind-wide. A gap that is not
//! kind-wide takes no part in a lookup; it still withholds its kind from every row but one shape (`covering`).
//! A ROW IS COVERED by every gap that withholds a kind it reads (its input_kind or a binding's fact_kind), save that
//! a gap that is not kind-wide leaves a row uncovered where the row is of the fourteenth operator, reads the
//! withheld kind as its relation and by no other binding, no field of its key is `status`, `reason` or
//! `certificate`, and every field of its key is not null on the named fact as the document wrote it (a row with no
//! key meets that); this is tested at the run, on the fact, and where several such gaps withhold the kind each is
//! tested apart, so one that fails covers the row. A KEY THAT HOLDS `status`, `reason` OR `certificate` never meets
//! that test, whatever the named fact holds there, and the row is covered as by a gap at a kind's width: those three
//! are written by the withholding, so a fact that is not known stands, by its status, in a group apart from every
//! known fact, and every known group would decide without it (`WRITTEN_BY_WITHHOLDING`). `id`, `kind` and `producer`
//! are of the fact and are met as any written field is. The test is made on the document's fact as read, before any
//! lookup's fill: a key on a membership's or a copy's name is never written there, so such a row is always covered.
//! A row is covered too by the emit kind of an earlier covered row. THE COVER STAYS ON THE KINDS A ROW READS: it does
//! not cover a row that reads a kind a maker made from a withheld kind, and it does not follow what a kind was made
//! from. That is the makers' to carry: a fact made from a withheld ground is written not known, under a gap that
//! leads to the ground's gap. The emit kind of an earlier row that a gap of one
//! fact left uncovered, or of a row that ran above one, covers a later row that reads it, as by that gap, unless the
//! later row's operator is on a closed list held here (`RUNS_ABOVE_ONE_FACT`, the fourteenth alone), the cover reads
//! that row's key (`key_fields`: the fourteenth's alone; a listed row whose key is not read is covered), no field of
//! its key is `status`, `reason` or `certificate`, and every field of its own key is not null on every fact of that
//! kind in the run that is not known, tested at the run (a row with no key meets that).
//! A covered row, of any operator, is not run: its reading is uncertain (not established), its reason the construct
//! of the first gap, in the document's order, of those it names, which may be a gap that by itself would have left
//! it uncovered, and it names every gap that withholds a kind it reads and every gap of the earlier rows whose emit
//! kinds it reads, by id, in the document's order, as the cover at a kind's width named them. So an empty set of a
//! withheld kind is never read as none. A row a gap of one fact leaves uncovered runs over its
//! relation as the document wrote it, the named fact in its group, not known or with its nulls, and its reading
//! names no gap; such a row, or one that runs above it, can reach the run's stop for an answer id the run already
//! holds (`each::id_twice`, below): a stop of the run and never an answer. A row no gap covers names none.
//!
//! A RELATION WHOLE AND EMPTY. A row of the fourteenth operator that no gap covers, whose relation holds no fact, and
//! whose relation's kind is whole when empty by its own `empty` over the facts document (kernel/src/eval/lookup.rs,
//! `whole_empty`, where `gaps` asks that no kind-wide gap withhold the kind), reads its relation whole and empty: its
//! reading lists that kind (`empty`, a member the reading has only then), and a later row of the operator that
//! expects its answers reads no case of it (kernel/src/eval/each.rs).
//!
//! A LIST WITHHELD BY ITS NAMED FACT. A row of the fourteenth operator that no gap covers, whose relation holds no
//! fact, and whose relation's kind's `empty` names a fact by which the relation is not whole (kernel/src/eval/lookup.rs,
//! `withheld`), is withheld: it is not run, as a covered row is not; its reading is uncertain, its reason the one
//! reason `list_withheld`, and it names what withheld it (`withheld`, a member the reading has only then): for each
//! fact of the named kind, in the document's order, that is not known or does not hold the named operand at the named
//! word, the list's kind, the named kind, the operand, the word it stands at (null where none) and the fact's id; and
//! where no fact of the named kind stands, one entry with a null word and a null fact. Its emit kind is covered as a
//! gap-covered row's is: a later row that reads it, of any operator, is not run, its reading uncertain with the same
//! reason, naming the same entries. A row that a gap covers is covered by the gap and never asked whether it is
//! withheld; where it also reads the emit kind of a withheld row, its reason is the gap's and its reading names both
//! the gaps and the entries. The cover reads the document's facts of the named kind and nothing of the list's content.
//!
//! THE DECIDERS OF A ROW'S ANSWERS. The reading of a row of the fourteenth operator that ran (no gap covers it, it is
//! not withheld, and it is not over its cap) names, for each answer of the row that is known and is not the no-case
//! word, where the firing row over the members it reads again from the answer's evidence (`deciders_of`) gives one,
//! in the answers' order, the answer's id and the ids of ALL its deciders (`deciders`, a member the reading has
//! only then; where that firing row gives none, the answer has no entry; where it gives a row that no known member
//! meets, the entry's list is empty, a case not reached where a relation holds no id twice): every member of the
//! answer's group that is known and meets the row the answer's case is known at, in
//! member order and uncapped (kernel/src/eval/each.rs, `deciders`; the first is the member the answer rests on). They
//! are a subset of the answer's evidence. A member that is not known is never a decider; an answer that is not known,
//! and an answer at the no-case word, has no entry; where a row wrote no such answer, the reading has no member for
//! it. No reading of another operator, of a covered or withheld row or of a row over its cap has it. No answer, no
//! other member of a reading, and nothing else of the document is changed by it.

use super::each;
use super::lookup::Withheld;
use super::gate;
use super::kinds::{KindDecl, KindList};
use super::ops;
use super::rows::Row;
use super::schedule::Schedule;
use super::types::*;
use super::vocab::Vocab;
use super::words::NO_CASE;
use super::Refusal;
use crate::json::{self, Value};
use std::collections::HashMap;

/// One row's reading: the gate's verdict, whether a cap or the walk truncated it, and the typed output as JSON.
#[derive(Clone, Debug)]
pub struct Reading {
    pub rule_id: String,
    pub operation: String,
    pub produced: bool,
    pub reason: Option<Reason>,
    pub truncated: bool,
    pub output: Option<Value>,
    /// Where gaps cover the row: the construct of the first, which is the reading's reason.
    pub gap_reason: Option<String>,
    /// Every covering gap's id, in the document's order; empty where no gap covers the row.
    pub gaps: Vec<String>,
    /// The kind of a row of the fourteenth operator whose relation held no fact and was whole by the kind's own
    /// `empty`: the kind read whole and empty. Empty where the row read none, and then the reading has no member for it.
    pub empty: Vec<String>,
    /// What withheld the row, or the rows whose emit kinds it reads (`lookup::withheld`), in run order of the withheld
    /// rows and each entry once; empty where nothing withheld it, and then the reading has no member for it.
    pub withheld: Vec<Withheld>,
    /// The deciders of a row of the fourteenth operator that ran: for each known answer of the row that is not the
    /// no-case word, in the answers' order, the answer's id and the ids of every decider (`each::deciders` at the
    /// answer's firing row), in member order and uncapped. Empty for every other reading, and then the reading has no
    /// member for it.
    pub deciders: Vec<(String, Vec<String>)>,
}

/// The reason of a row withheld by its named fact, and of a row covered through one that no gap covers.
pub const LIST_WITHHELD: &str = "list_withheld";

/// The run: the readings in run order, the facts (the document's, then each Relation output's) and the certificates.
#[derive(Clone, Debug)]
pub struct Run {
    pub readings: Vec<Reading>,
    pub facts: Vec<Fact>,
    pub certificates: Vec<Certificate>,
    /// The memberships the read filled on the facts document, before any row ran (kernel/src/eval/lookup.rs); a row
    /// of the fourteenth operator reads them, no row of any other operator does, and the run's JSON does not carry them.
    pub lookups: Vec<super::lookup::Fill>,
}

impl Run {
    pub fn to_json(&self) -> Value {
        run_json(
            self.readings.iter().cloned().map(Reading::into_json),
            self.facts.iter().map(Fact::to_json),
            self.certificates.iter().map(Certificate::to_json),
        )
    }

    pub(crate) fn into_json(self) -> Value {
        run_json(
            self.readings.into_iter().map(Reading::into_json),
            self.facts.into_iter().map(|f| f.to_json()),
            self.certificates.into_iter().map(|c| c.to_json()),
        )
    }
}

fn run_json(
    readings: impl Iterator<Item = Value>,
    facts: impl Iterator<Item = Value>,
    certificates: impl Iterator<Item = Value>,
) -> Value {
    Value::Obj(vec![
        ("readings".to_owned(), Value::Arr(readings.collect())),
        ("facts".to_owned(), Value::Arr(facts.collect())),
        ("certificates".to_owned(), Value::Arr(certificates.collect())),
    ])
}

impl Reading {
    fn into_json(self) -> Value {
        let reason = match (self.gap_reason, self.reason) {
            (Some(c), _) => Value::Str(c),
            (None, Some(x)) => x.json(),
            (None, None) => Value::Null,
        };
        let texts = |items: Vec<String>| Value::Arr(items.into_iter().map(Value::Str).collect());
        let mut items = vec![
            ("rule_id", Value::Str(self.rule_id)),
            ("operation", Value::Str(self.operation)),
            ("status", Value::Str((if self.produced { "produced" } else { "uncertain" }).to_owned())),
            ("reason", reason),
            ("truncated", Value::Bool(self.truncated)),
            ("output", self.output.unwrap_or(Value::Null)),
            ("gaps", texts(self.gaps)),
        ];
        if !self.empty.is_empty() {
            items.push(("empty", texts(self.empty)));
        }
        if !self.withheld.is_empty() {
            items.push(("withheld", Value::Arr(self.withheld.iter().map(Withheld::to_json).collect())));
        }
        if !self.deciders.is_empty() {
            let entry = |(answer, deciders)| {
                Value::Obj(vec![
                    ("answer".to_owned(), Value::Str(answer)),
                    ("deciders".to_owned(), texts(deciders)),
                ])
            };
            items.push(("deciders", Value::Arr(self.deciders.into_iter().map(entry).collect())));
        }
        Value::Obj(items.into_iter().map(|(k, v)| (k.to_owned(), v)).collect())
    }
}

/// A row's typed inputs, in OPERATORS.json's order.
enum Args {
    SelectMatch(Relation, Vec<Predicate>, Vec<Field>),
    IdentityJoin(Relation, Relation, Vec<IdentityKey>),
    Project(Relation, FieldMap),
    StableOrder(Relation, KeyTuple, TiePolicy),
    GroupSet(Relation, Vec<IdentityKey>, DuplicatePolicy),
    Aggregate(Group, AggregateKind, DomainRef),
    Choose(OrderedGroup, ChoosePolicy),
    BoundedReach(Graph, Vec<NodeRef>, Vec<EdgeKind>, PurposeKey, TerminationPolicy),
    OrderedCompose(Vec<CompositionEdge>, CompositionPolicy),
    DomainClose(InventoryRef, Relation, Relation, Worklist),
    ClosedAntiJoin(Relation, JoinPredicate),
    OrderedDecide(Relation, PrecedenceTable),
    DependencyProject(Relation, Relation, Relation, Vec<DomainRef>, FrameMap),
    DecideEach(Relation, Vec<IdentityKey>, PrecedenceTable, FieldMap, Vec<Expected>, u64),
}

/// A row's typed output.
enum Out {
    Bindings(OrderedBindings),
    Rel(Relation),
    Ordered(OrderedRelation),
    Groups(Groups),
    Scalar(ScalarFact),
    Sel(Selection),
    Walk(Reach),
    Cert(Certificate),
    Dec(Decision),
    Deps(Dependencies),
}

impl Out {
    fn to_json(&self) -> Value {
        match self {
            Out::Bindings(x) => x.to_json(),
            Out::Rel(x) => x.to_json(),
            Out::Ordered(x) => x.to_json(),
            Out::Groups(x) => x.to_json(),
            Out::Scalar(x) => x.to_json(),
            Out::Sel(x) => x.to_json(),
            Out::Walk(x) => x.to_json(),
            Out::Cert(x) => x.to_json(),
            Out::Dec(x) => x.to_json(),
            Out::Deps(x) => x.to_json(),
        }
    }
}

/// The facts document: a JSON list of Fact objects, each valid, its kind an id of a file of the list handed in.
fn read_facts(kinds: &KindList, bytes: &[u8]) -> Result<Vec<Fact>, super::values::Stop> {
    let doc = json::parse_unique(bytes).map_err(|e| Refusal::document(format!("the facts document: {}", e.reason())))?;
    let items: Vec<Value> = match doc {
        Value::Arr(a) => a,
        _ => return Err(Refusal::document("the facts document is not a JSON list of facts".to_string()).into()),
    };
    decode_facts(kinds, items)
}

pub(super) enum FactDocument<'a> {
    Bytes(&'a [u8]),
    Staged { bytes: Vec<u8>, items: Vec<Value> },
}

impl FactDocument<'_> {
    fn read(self, kinds: &KindList) -> Result<Vec<Fact>, super::values::Stop> {
        match self {
            Self::Bytes(bytes) => read_facts(kinds, bytes),
            Self::Staged { bytes, mut items } => {
                // Match the strict byte reader before any typed checking. If the driver ever
                // constructs a value outside the lexical subset, the byte reader decides.
                if items.iter_mut().all(|item| matches_unique_read(item, 1)) {
                    drop(bytes);
                    decode_facts(kinds, items)
                } else {
                    drop(items);
                    read_facts(kinds, &bytes)
                }
            }
        }
    }
}

/// Confirm that ordered serialization followed by a unique read gives this value.
fn matches_unique_read(value: &mut Value, depth: usize) -> bool {
    match value {
        Value::Obj(fields) => {
            depth < json::DECLARATION_MAX_NESTING
                && fields.iter().enumerate().all(|(i, (key, _))| {
                    fields[..i].iter().all(|(earlier, _)| earlier != key)
                })
                && fields.iter_mut().all(|(_, child)| matches_unique_read(child, depth + 1))
        }
        Value::Arr(items) => {
            depth < json::DECLARATION_MAX_NESTING
                && items.iter_mut().all(|child| matches_unique_read(child, depth + 1))
        }
        Value::Int(text) => {
            let digits = text.strip_prefix('-').unwrap_or(text);
            if digits.is_empty() || digits.len() > json::MAX_INT_DIGITS
                || (digits.len() > 1 && digits.starts_with('0'))
                || !digits.bytes().all(|byte| byte.is_ascii_digit())
            {
                return false;
            }
            if text == "-0" {
                text.remove(0);
            }
            true
        }
        Value::Null | Value::Bool(_) | Value::Str(_) => true,
    }
}

fn decode_facts(kinds: &KindList, items: Vec<Value>) -> Result<Vec<Fact>, super::values::Stop> {
    let ids: std::collections::HashSet<_> = kinds.ids().into_iter().collect();
    let mut facts = Vec::with_capacity(items.len());
    for (i, item) in items.into_iter().enumerate() {
        let f = Fact::from_json(&item).map_err(|why| Refusal::document(format!("fact {i}: {why}")))?;
        if !ids.contains(&f.kind) {
            return Err(Refusal::document(format!("fact {i}: kind {} is the id of no file of the vocabulary list", f.kind)).into());
        }
        facts.push(f);
    }
    super::values::check_document(kinds, &facts)?;
    Ok(facts)
}

/// The gaps of the document, in its order: each gap's place in the document, the kind it withholds, its construct and,
/// where it is not kind-wide, the place of the one fact of a safe shape it names (kernel/src/eval/lookup.rs,
/// `named_fact`, whose negation is `kind_wide`); none where it is kind-wide.
/// The document's ids are indexed once (`lookup::Ids`) for every gap's named fact, so the read of the gaps is linear in
/// the document and not a scan of it for each gap.
fn gaps_of(kinds: &KindList, facts: &[Fact]) -> Vec<Gap> {
    let all: Vec<&KindDecl> = kinds.files.iter().flat_map(|f| f.kinds.iter()).collect();
    let ids = super::lookup::Ids::of(facts);
    let mut out: Vec<Gap> = Vec::new();
    for (i, f) in facts.iter().enumerate() {
        let k = match super::values::decl_of(kinds, &f.kind) {
            Some((k, _)) => k,
            None => continue,
        };
        let value = |name: &str| match f.values.iter().find(|(n, _)| n == name) {
            Some((_, FactValue::Str(s))) => Some(s.clone()),
            _ => None,
        };
        for o in &k.operands {
            if let (Some(ko), Some(_)) = (&o.construct_kind_operand, &o.construct_extent_operand) {
                if let (Some(c), Some(w)) = (value(&o.name), value(ko)) {
                    out.push((i, w, c, super::lookup::named_fact_in(&all, f, facts, &ids)));
                }
            }
        }
    }
    out
}

/// One gap of the document: its place, the kind it withholds, its construct and the place of the fact of a safe
/// shape it names (none: kind-wide).
type Gap = (usize, String, String, Option<usize>);

/// THE CLOSED LIST of the operators a row of which may run above a row that a gap of one fact leaves uncovered: such
/// a row, reading that row's emit kind (or, through rows of a listed operator, a later one), is not covered by that
/// gap where the cover reads its key (`key_fields`), no field of the key is one the withholding writes
/// (`WRITTEN_BY_WITHHOLDING`), and every field of it is written on every answer it reads that is not known. The test
/// is not met by default: a row of a listed operator whose key the cover does not read is covered (`key_testable`),
/// so an operator put on the list runs above such a row only once `key_fields` reads its key. An operator is put on
/// it by a case that shows its reading of a member that is not known. The fourteenth alone at this head: the read of
/// a rule set refuses every row of another operator that reads a kind the evaluator writes.
const RUNS_ABOVE_ONE_FACT: [&str; 1] = ["O14"];

/// The fixed fields a key may name that the WITHHOLDING writes: `status`, `reason` and `certificate`. A key that holds
/// one never meets the cover's key test, of R2 (c) or of the closed list, whatever the fact or answer holds there: a
/// fact that is not known stands, by its status, in a group apart from every known fact, and every known group would
/// decide without it, the parting a key null on that fact makes, made by a field that is never null. `id`, `kind` and
/// `producer` are of the fact and not of what was withheld, and are tested as any written field is (`key_written`).
const WRITTEN_BY_WITHHOLDING: [&str; 3] = ["status", "reason", "certificate"];

/// The key fields of a row as the cover reads them: for a row of the fourteenth operator, its `keys` parameter, each
/// entry's field name; none (the key NOT READ) for a row of any other operator, or where an entry names no field.
fn key_fields(row: &Row) -> Option<Vec<String>> {
    if row.operation != "O14" {
        return None;
    }
    let m: &[(String, Value)] = match json::get(&row.columns, "parameters") {
        Some(Value::Obj(m)) => m.as_slice(),
        _ => return None,
    };
    match json::get(m, "keys") {
        Some(Value::Arr(ks)) => ks
            .iter()
            .map(|k| match k {
                Value::Obj(k) => match json::get(k, "field") {
                    Some(Value::Obj(f)) => match json::get(f, "name") {
                        Some(Value::Str(n)) => Some(n.clone()),
                        _ => None,
                    },
                    _ => None,
                },
                _ => None,
            })
            .collect(),
        _ => None,
    }
}

/// Whether a key can meet the cover's key test at all: it is read (`key_fields` gives it), and no field of it is one
/// the withholding writes (`WRITTEN_BY_WITHHOLDING`). A key of no field can. A key that cannot covers the row, over
/// every fact and answer.
fn key_testable(key: &Option<Vec<String>>) -> bool {
    match key {
        Some(k) => k.iter().all(|n| !WRITTEN_BY_WITHHOLDING.contains(&n.as_str())),
        None => false,
    }
}

/// Whether every field of a key is written (not null) on a fact as it stands; a key of no field is. Asked only of a
/// key `key_testable` holds of.
fn key_written(key: &[String], f: &Fact) -> bool {
    key.iter().all(|n| super::ops::fact_get_v(f, n).is_some())
}

/// A row's cover: the places of the gaps that cover it, and, where none does, the places of the gaps it runs past.
/// A gap that withholds a kind the row reads (its input_kind or a binding's fact_kind) covers it unless the gap is
/// not kind-wide, the row is of the fourteenth operator, it reads the withheld kind as its relation and by no other
/// binding, its key is one `key_testable` holds of, and every field of it is written on the named fact as the
/// document wrote it; each such gap is asked apart, so one that fails covers the row. The emit kind of an earlier
/// covered row covers it. The emit kind of an earlier row that ran past gaps covers it with those gaps unless its
/// operator is on the closed list, its key is one `key_testable` holds of, and every field of it is written on every
/// fact of that kind in the run that is not known. A covered row names every
/// gap that withholds a kind it reads and every gap of the earlier rows whose emit kinds it reads, in the document's
/// order, each once: as at the cover of a kind's width.
fn covering(
    row: &Row,
    gaps: &[Gap],
    covered: &[(String, Vec<usize>, Vec<Withheld>)],
    passed: &[(String, Vec<usize>)],
    run_facts: &[Fact],
    document: &[Fact],
) -> (Vec<usize>, Vec<usize>) {
    let mut read: Vec<&String> = row.input_kind.iter().collect();
    read.extend(row.bindings.iter().map(|b| &b.fact_kind));
    let key = key_fields(row);
    let testable = key_testable(&key);
    let key: Vec<String> = key.unwrap_or_default();
    let relation = if row.operation == "O14" { relation_kind(row) } else { None };
    let mut covers = false;
    let mut places: Vec<usize> = Vec::new();
    let mut past: Vec<usize> = Vec::new();
    for (p, w, _, named) in gaps.iter().filter(|(_, w, _, _)| read.contains(&w)) {
        places.push(*p);
        let runs = match named {
            Some(n) => {
                relation.as_ref() == Some(w)
                    && row.bindings.iter().filter(|b| &b.fact_kind == w).count() == 1
                    && testable
                    && key_written(&key, &document[*n])
            }
            None => false,
        };
        if runs {
            past.push(*p);
        } else {
            covers = true;
        }
    }
    for (emit, ps, _) in covered {
        if read.contains(&emit) {
            covers = true;
            places.extend(ps.iter().copied());
        }
    }
    for (emit, ps) in passed {
        if read.contains(&emit) {
            places.extend(ps.iter().copied());
            let listed = RUNS_ABOVE_ONE_FACT.contains(&row.operation.as_str());
            let mut not_known = run_facts.iter().filter(|f| &f.kind == emit && f.status != Status::Known);
            if listed && testable && not_known.all(|f| key_written(&key, f)) {
                past.extend(ps.iter().copied());
            } else {
                covers = true;
            }
        }
    }
    let mut out: Vec<usize> = if covers { places } else { Vec::new() };
    if covers {
        past.clear();
    }
    out.sort();
    out.dedup();
    past.sort();
    past.dedup();
    (out, past)
}

/// What withheld the earlier covered rows whose emit kinds a row reads: their entries, in run order, each once.
fn withheld_through(row: &Row, covered: &[(String, Vec<usize>, Vec<Withheld>)]) -> Vec<Withheld> {
    let mut read: Vec<&String> = row.input_kind.iter().collect();
    read.extend(row.bindings.iter().map(|b| &b.fact_kind));
    let mut out: Vec<Withheld> = Vec::new();
    for (emit, _, ws) in covered {
        if read.contains(&emit) {
            for w in ws {
                if !out.contains(w) {
                    out.push(w.clone());
                }
            }
        }
    }
    out
}

/// The kind a row's `relation` parameter names, by the binding it names; none where it names none.
fn relation_kind(row: &Row) -> Option<String> {
    let m: &[(String, Value)] = match json::get(&row.columns, "parameters") {
        Some(Value::Obj(m)) => m.as_slice(),
        _ => return None,
    };
    let name = match json::get(m, "relation") {
        Some(Value::Obj(r)) => match json::get(r, "facts") {
            Some(Value::Str(s)) => s.clone(),
            _ => return None,
        },
        _ => return None,
    };
    row.bindings.iter().find(|b| b.name == name).map(|b| b.fact_kind.clone())
}

fn env_for<'a>(row: &Row, facts: &'a [Fact], fills: &'a [super::lookup::Fill]) -> Env<'a> {
    Env {
        kinds: row.bindings.iter().map(|b| (b.name.clone(), b.fact_kind.clone())).collect(),
        facts,
        fills,
    }
}

/// One parameter, read by `f`.
fn get<T>(m: &[(String, Value)], name: &str, f: fn(&Value) -> R<T>) -> R<T> {
    match json::get(m, name) {
        Some(v) => f(v).map_err(|e| format!("{name}: {e}")),
        None => Err(format!("{name} is missing")),
    }
}

/// One list parameter, each item read by `f`.
fn getl<T>(m: &[(String, Value)], name: &str, f: fn(&Value) -> R<T>) -> R<Vec<T>> {
    match json::get(m, name) {
        Some(v) => list(v, f).map_err(|e| format!("{name} {e}")),
        None => Err(format!("{name} is missing")),
    }
}

/// One parameter that holds a List<Fact>, read by `f` against the row's bindings and the run's facts.
fn gete<T>(m: &[(String, Value)], name: &str, env: &Env<'_>, f: fn(&Value, &Env<'_>) -> R<T>) -> R<T> {
    match json::get(m, name) {
        Some(v) => f(v, env).map_err(|e| format!("{name}: {e}")),
        None => Err(format!("{name} is missing")),
    }
}

/// The row's parameters as its operation's typed inputs.
fn decode(row: &Row, env: &Env<'_>) -> R<Args> {
    let m: &[(String, Value)] = match json::get(&row.columns, "parameters") {
        Some(Value::Obj(m)) => m.as_slice(),
        _ => return Err("parameters is not an object".to_string()),
    };
    match row.operation.as_str() {
        "O01" => Ok(Args::SelectMatch(
            gete(m, "relation", env, Relation::from_json)?,
            getl(m, "predicates", Predicate::from_json)?,
            getl(m, "captures", Field::from_json)?,
        )),
        "O02" => Ok(Args::IdentityJoin(
            gete(m, "left", env, Relation::from_json)?,
            gete(m, "right", env, Relation::from_json)?,
            getl(m, "keys", IdentityKey::from_json)?,
        )),
        "O03" => Ok(Args::Project(gete(m, "facts", env, Relation::from_json)?, get(m, "mapping", FieldMap::from_json)?)),
        "O04" => Ok(Args::StableOrder(
            gete(m, "relation", env, Relation::from_json)?,
            get(m, "key", KeyTuple::from_json)?,
            get(m, "tie", TiePolicy::from_json)?,
        )),
        "O05" => Ok(Args::GroupSet(
            gete(m, "relation", env, Relation::from_json)?,
            getl(m, "keys", IdentityKey::from_json)?,
            get(m, "duplicates", DuplicatePolicy::from_json)?,
        )),
        "O06" => Ok(Args::Aggregate(
            gete(m, "group", env, Group::from_json)?,
            get(m, "kind", AggregateKind::from_json)?,
            get(m, "domain", DomainRef::from_json)?,
        )),
        "O07" => Ok(Args::Choose(
            gete(m, "group", env, OrderedGroup::from_json)?,
            get(m, "policy", ChoosePolicy::from_json)?,
        )),
        "O08" => {
            let t: TerminationPolicy = get(m, "termination", TerminationPolicy::from_json)?;
            if t.depth_cap.map(|n| n.to_string()) != row.cap {
                return Err("termination: depth_cap is not the row's cap".to_string());
            }
            Ok(Args::BoundedReach(
                get(m, "graph", Graph::from_json)?,
                getl(m, "seeds", NodeRef::from_json)?,
                getl(m, "edge_kinds", EdgeKind::from_json)?,
                get(m, "purpose", PurposeKey::from_json)?,
                t,
            ))
        }
        "O09" => Ok(Args::OrderedCompose(
            getl(m, "edges", CompositionEdge::from_json)?,
            get(m, "policy", CompositionPolicy::from_json)?,
        )),
        "O10" => Ok(Args::DomainClose(
            get(m, "inventory", InventoryRef::from_json)?,
            gete(m, "observations", env, Relation::from_json)?,
            gete(m, "probes", env, Relation::from_json)?,
            get(m, "worklist", Worklist::from_json)?,
        )),
        "O11" => {
            match (json::get(m, "domain"), &row.domain) {
                (Some(Value::Str(s)), Some(d)) if s == d => {}
                _ => return Err("domain is not the string naming the row's own domain".to_string()),
            }
            Ok(Args::ClosedAntiJoin(
                gete(m, "candidates", env, Relation::from_json)?,
                get(m, "predicate", JoinPredicate::from_json)?,
            ))
        }
        "O12" => Ok(Args::OrderedDecide(
            gete(m, "facts", env, Relation::from_json)?,
            get(m, "table", PrecedenceTable::from_json)?,
        )),
        "O13" => Ok(Args::DependencyProject(
            gete(m, "parents", env, Relation::from_json)?,
            gete(m, "reads", env, Relation::from_json)?,
            gete(m, "probes", env, Relation::from_json)?,
            getl(m, "certificates", DomainRef::from_json)?,
            get(m, "frame", FrameMap::from_json)?,
        )),
        "O14" => {
            let cap: u64 = match row.cap.as_ref().and_then(|c| c.parse::<u64>().ok()) {
                Some(c) if c >= 1 => c,
                _ => return Err(each::EachWay::CapAbsent.text().to_string()),
            };
            Ok(Args::DecideEach(
                gete(m, "relation", env, Relation::from_json)?,
                getl(m, "keys", IdentityKey::from_json)?,
                get(m, "table", PrecedenceTable::from_json)?,
                get(m, "stamp", FieldMap::from_json)?,
                getl(m, "expects", Expected::from_json)?,
                cap,
            ))
        }
        other => Err(format!("{other} is not an operator")),
    }
}

fn lift<T>(g: Gated<T>, f: fn(T) -> Out) -> Gated<Out> {
    match g {
        Gated::Produced(x) => Gated::Produced(f(x)),
        Gated::Uncertain(r) => Gated::Uncertain(r),
    }
}

/// The row's reading of its inputs: the operator, or the closure operator at the row's gate.
fn compute(row: &Row, rank: usize, certs: &[Certificate], empty: &[String], args: &Args) -> Gated<Out> {
    match args {
        Args::SelectMatch(r, p, c) => Gated::Produced(Out::Bindings(ops::select_match(r, p, c))),
        Args::IdentityJoin(l, r, k) => Gated::Produced(Out::Rel(ops::identity_join(l, r, k))),
        Args::Project(f, m) => Gated::Produced(Out::Rel(ops::project(f, m))),
        Args::StableOrder(r, k, t) => Gated::Produced(Out::Ordered(ops::stable_order(r, k, t))),
        Args::GroupSet(r, k, d) => Gated::Produced(Out::Groups(ops::group_set(r, k, d))),
        Args::Aggregate(g, k, d) => lift(gate::aggregate_at(row, rank, certs, g, *k, d), Out::Scalar),
        Args::Choose(g, p) => lift(gate::choose_at(row, rank, certs, g, *p), Out::Sel),
        Args::BoundedReach(g, s, e, p, t) => Gated::Produced(Out::Walk(ops::bounded_reach(g, s, e, p, t))),
        Args::OrderedCompose(e, p) => Gated::Produced(Out::Rel(ops::ordered_compose(e, p))),
        Args::DomainClose(i, o, p, w) => lift(gate::domain_close_at(row, i, o, p, w), Out::Cert),
        Args::ClosedAntiJoin(c, p) => Gated::Produced(Out::Rel(gate::closed_anti_join_at(row, rank, certs, c, p))),
        Args::OrderedDecide(f, t) => Gated::Produced(Out::Dec(ops::ordered_decide(f, t))),
        Args::DependencyProject(a, b, c, d, e) => {
            // each named domain's certificate, when the closure stratum produced one; a domain without one supplies none
            let supplied: Vec<Certificate> =
                d.iter().filter_map(|n| certs.iter().find(|x| x.domain == *n).cloned()).collect();
            Gated::Produced(Out::Deps(ops::dependency_project(a, b, c, &supplied, e)))
        }
        Args::DecideEach(r, k, t, s, e, c) => Gated::Produced(Out::Rel(each::decide_each_over(row, r, k, t, s, e, empty, *c))),
    }
}

/// Keeps the first `cap` items when the list reaches the cap; whether it did.
fn bound<T>(items: &mut Vec<T>, cap: Option<u64>) -> bool {
    match cap {
        Some(c) if (items.len() as u64) >= c => {
            items.truncate(c as usize);
            true
        }
        _ => false,
    }
}

fn refuse(row: &Row, why: String) -> Refusal {
    Refusal::row(row.position, Some(row.rule_id.clone()), Some("parameters"), why)
}

/// The deciders of the answers a row of the fourteenth operator wrote over its relation: for each answer that is known
/// and is not the no-case word, in the answers' order, its id and the ids of every decider at its firing row, in member
/// order. An answer's members are the facts of the relation its evidence names, in its order, each the first fact of
/// the relation with that id (the document holds no id twice, values.rs, and no answer of the operator takes an id the
/// run holds, `each::id_twice`; a relation that held two facts of one id would be read at the first); for a known
/// answer the firing row is the row its case is known at, and its first decider is the member it rests on. An answer
/// that is not known has no entry, and a member that is not known is no decider.
///
/// Each id of the relation is indexed once to the place of its FIRST fact (`entry().or_insert` keeps the first), so an
/// evidence id gives the fact `relation.facts.iter().find(|f| f.id == e.id)` gives, and none where that gives none, in
/// time linear in the relation and the evidence.
fn deciders_of(relation: &Relation, table: &PrecedenceTable, answers: &[Fact]) -> Vec<(String, Vec<String>)> {
    let mut first_of_id: HashMap<&str, usize> = HashMap::new();
    for (i, f) in relation.facts.iter().enumerate() {
        first_of_id.entry(f.id.as_str()).or_insert(i);
    }
    let mut out: Vec<(String, Vec<String>)> = Vec::new();
    for a in answers {
        let no_case = a.values.iter().any(|(n, v)| n == "word" && *v == FactValue::Str(NO_CASE.to_string()));
        if a.status != Status::Known || no_case {
            continue;
        }
        let members: Vec<Fact> = a
            .evidence
            .iter()
            .filter_map(|e| first_of_id.get(e.id.as_str()).map(|&i| relation.facts[i].clone()))
            .collect();
        if let Some(row) = each::firing_row(&members, &table.rows) {
            let ds: Vec<String> = each::deciders(row, &members).iter().map(|m| m.id.clone()).collect();
            out.push((a.id.clone(), ds));
        }
    }
    out
}

/// The schedule's rows run in order over the facts document.
pub fn evaluate(vocab: &Vocab, kinds: &KindList, schedule: &Schedule, facts: &[u8]) -> Result<Run, super::values::Stop> {
    evaluate_document(vocab, kinds, schedule, FactDocument::Bytes(facts))
}

pub(super) fn evaluate_document(
    vocab: &Vocab,
    kinds: &KindList,
    schedule: &Schedule,
    facts: FactDocument<'_>,
) -> Result<Run, super::values::Stop> {
    let mut run_facts = facts.read(kinds)?;
    // the lookups are filled on the facts read, before any row runs
    let lookups: Vec<super::lookup::Fill> = super::lookup::fill(kinds, &run_facts)?;
    // Rows only append to run_facts. The original document remains the same prefix.
    let document_len = run_facts.len();
    let gaps = gaps_of(kinds, &run_facts);
    let mut covered: Vec<(String, Vec<usize>, Vec<Withheld>)> = Vec::new();
    // the emit kinds of the rows that ran past gaps of one fact, each with those gaps' places
    let mut passed: Vec<(String, Vec<usize>)> = Vec::new();
    // the rule ids of the rows of the fourteenth operator read whole and empty, in run order
    let mut empty_rows: Vec<String> = Vec::new();
    // every row's parameters decode before any row runs
    for row in &schedule.rows {
        if let Err(why) = decode(row, &env_for(row, &[], &[])) {
            return Err(refuse(row, why).into());
        }
    }
    let mut certs: Vec<Certificate> = Vec::new();
    let mut readings: Vec<Reading> = Vec::new();
    for row in &schedule.rows {
        let document = &run_facts[..document_len];
        let (places, past) = covering(row, &gaps, &covered, &passed, &run_facts, document);
        let through = withheld_through(row, &covered);
        if !places.is_empty() || !through.is_empty() {
            // a gap's construct where a gap covers the row, and the one reason of a withheld list where none does
            let construct = match places.first() {
                Some(first) => gaps.iter().find(|(i, _, _, _)| i == first).map(|(_, _, c, _)| c.clone()),
                None => Some(LIST_WITHHELD.to_string()),
            };
            readings.push(Reading {
                rule_id: row.rule_id.clone(),
                operation: row.operation.clone(),
                produced: false,
                reason: None,
                truncated: false,
                output: None,
                gap_reason: construct,
                gaps: places.iter().map(|i| document[*i].id.clone()).collect(),
                empty: Vec::new(),
                withheld: through.clone(),
                deciders: Vec::new(),
            });
            covered.push((row.emit.clone(), places, through));
            continue;
        }
        let fills = if row.operation == "O14" { lookups.as_slice() } else { &[] };
        let args: Args = match decode(row, &env_for(row, &run_facts, fills)) {
            Ok(a) => a,
            Err(why) => return Err(refuse(row, why).into()),
        };
        // a row of the fourteenth operator whose relation holds no fact, of a kind whole by its own empty
        let read_empty: Vec<String> = match (&args, relation_kind(row)) {
            (Args::DecideEach(r, ..), Some(k)) if r.facts.is_empty() && super::lookup::whole_empty(kinds, &k, document) => vec![k],
            _ => Vec::new(),
        };
        if !read_empty.is_empty() {
            empty_rows.push(row.rule_id.clone());
        }
        // a row of the fourteenth operator whose relation holds no fact, of a kind whose `empty` names a fact by which
        // it is not whole: withheld, not run, and its emit kind covered
        let withheld: Vec<Withheld> = match (&args, relation_kind(row)) {
            (Args::DecideEach(r, ..), Some(k)) if r.facts.is_empty() => {
                super::lookup::withheld(kinds, &k, document).unwrap_or_default()
            }
            _ => Vec::new(),
        };
        if !withheld.is_empty() {
            readings.push(Reading {
                rule_id: row.rule_id.clone(),
                operation: row.operation.clone(),
                produced: false,
                reason: None,
                truncated: false,
                output: None,
                gap_reason: Some(LIST_WITHHELD.to_string()),
                gaps: Vec::new(),
                empty: Vec::new(),
                withheld: withheld.clone(),
                deciders: Vec::new(),
            });
            covered.push((row.emit.clone(), Vec::new(), withheld));
            continue;
        }
        let reading: Reading = match compute(row, vocab.closure_rank, &certs, &empty_rows, &args) {
            Gated::Uncertain(r) => Reading {
                rule_id: row.rule_id.clone(),
                operation: row.operation.clone(),
                produced: false,
                reason: Some(r),
                truncated: false,
                output: None,
                gap_reason: None,
                gaps: Vec::new(),
                empty: Vec::new(),
                withheld: Vec::new(),
                deciders: Vec::new(),
            },
            Gated::Produced(mut out) => {
                if let Out::Rel(r) = &mut out {
                    for f in r.facts.iter_mut() {
                        f.kind = row.emit.clone();
                    }
                }
                let cap: Option<u64> = if row.operation == "O08" || row.operation == "O14" {
                    None
                } else {
                    match &row.cap {
                        Some(c) => c.parse::<u64>().ok(),
                        None => None,
                    }
                };
                let truncated: bool = match &mut out {
                    Out::Bindings(b) => bound(&mut b.rows, cap),
                    Out::Rel(r) => bound(&mut r.facts, cap),
                    Out::Ordered(o) => bound(&mut o.facts, cap),
                    Out::Groups(g) => bound(&mut g.groups, cap),
                    Out::Walk(w) => w.truncated,
                    _ => false,
                };
                // an O14 row over its cap wrote one fact in the place of its answers: its reading is truncated
                let truncated: bool = match &out {
                    Out::Rel(r) if row.operation == "O14" => each::over_cap(row, &r.facts),
                    _ => truncated,
                };
                if let Out::Rel(r) = &out {
                    if row.operation == "O14" && each::id_twice(&run_facts, &r.facts).is_some() {
                        let why = each::EachWay::IdTwice.text().to_string();
                        return Err(Refusal::row(row.position, Some(row.rule_id.clone()), Some("operation"), why).into());
                    }
                    run_facts.extend(r.facts.iter().cloned());
                }
                if !past.is_empty() {
                    passed.push((row.emit.clone(), past.clone()));
                }
                if let Out::Cert(c) = &out {
                    certs.push(c.clone());
                }
                // a row of the fourteenth operator that ran and is not over its cap: its deciders
                let deciders: Vec<(String, Vec<String>)> = match (&args, &out) {
                    (Args::DecideEach(r, _, t, ..), Out::Rel(o)) if !truncated => deciders_of(r, t, &o.facts),
                    _ => Vec::new(),
                };
                Reading {
                    rule_id: row.rule_id.clone(),
                    operation: row.operation.clone(),
                    produced: true,
                    reason: if truncated { Some(Reason::BoundExhausted) } else { None },
                    truncated,
                    output: Some(out.to_json()),
                    gap_reason: None,
                    gaps: Vec::new(),
                    empty: read_empty.clone(),
                    withheld: Vec::new(),
                    deciders,
                }
            }
        };
        readings.push(reading);
    }
    Ok(Run { readings, facts: run_facts, certificates: certs, lookups })
}


#[cfg(test)]
mod staged_document_tests {
    use super::*;

    #[test]
    fn generated_facts_preserve_key_order_and_normalize_negative_zero() {
        let mut item = Value::Obj(vec![
            ("z".into(), Value::Int("-0".into())),
            ("a".into(), Value::Str("café\n".into())),
        ]);
        let bytes = json::ordered(&item);
        assert!(matches_unique_read(&mut item, 1));
        assert_eq!(json::ordered(&item), json::ordered(&json::parse_unique(&bytes).unwrap()));
    }

    #[test]
    fn generated_facts_fall_back_for_nonliteral_integer_text() {
        let item = Value::Int("0,false".into());
        let mut items = vec![item];
        let bytes = json::ordered_array(items.iter());
        assert!(!matches_unique_read(&mut items[0], 1));
        let kinds = KindList { files: Vec::new() };
        let source = FactDocument::Staged { bytes: bytes.clone(), items };
        let refusal = |result| match result {
            Err(super::super::values::Stop::Refused(refused)) => refused.line(),
            _ => panic!("expected a document refusal"),
        };
        assert_eq!(refusal(source.read(&kinds)), refusal(read_facts(&kinds, &bytes)));
    }
}
