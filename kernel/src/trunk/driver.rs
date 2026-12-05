//! The driver of fact-making: for each kind the handed rule sets read whose line of the table is not built, one gap
//! of the trunk's construct `trunk.no_built_maker`, extent input, at the null place of the whole input. The kinds a
//! rule set reads are those of the table's one function (table.rs `kinds_read`), which the table's load asks too: a
//! row's input_kind, a binding's fact_kind and, followed through, the kind a lookup of such a kind's declaration looks
//! into and the kind its `empty` member names; the driver keeps no list of its own. The gap's kind is the one kind of the handed files that carries
//! a construct operand, told by data. The driver finds each of its two constructs, `trunk.no_built_maker` and
//! `trunk.maker_stopped`, by its id among the constructs of the handed files. The driver reads the vocabulary list
//! (checked by the evaluator's list check), the table and the rule sets (read by the evaluator's load, which reads no
//! facts document); it reads no facts document and evaluates no row.
//!
//! Then it calls the steps of the handed lists (step.rs), list by list in the order handed and each list in its order,
//! handing each step the facts made so far that are left. A step is called only where a line of the table names its
//! module, and so is built (rule (i): a maker with two entries has both called or neither). Where one step name stands
//! in two handed lists, or one module has called steps in two handed lists, or a called step's name is not of the
//! form (a lower-case letter, then lower-case letters, digits and the underscore, 64 characters at most), it refuses
//! the handing, before any step runs. Where a step it
//! would call names a step that no list up to the step's own, in the order handed, holds as a called step (the step's
//! own list, or a list handed before it; never a later list), it refuses the table (rule (iii)).
//!
//! A list is stopped, and none of its steps is called after that point, where a called step of it returns its stop, or
//! returns a fact that is not returnable (among them a gap whose status is not known, and a gap whose withheld
//! kind's line names no module with a called step in the gap's own list); or, at the list's end and before any
//! step of a later list is called, where a made fact
//! of it has no id by the one id function, or two made facts of it of one kind have one identity. A list a called step
//! of which reads a step of a stopped list is stopped before its first step is called. A stopped list leaves no fact:
//! every fact its steps made, and every made fact of a kind it withholds, is left out; for each kind whose line names
//! the module of a called step of it, it has one gap of the construct `trunk.maker_stopped`, reason
//! `incomplete_traversal`, otherwise as the driver's gap of a kind with no built maker, and a kind two stopped lists
//! withhold has one gap. The other lists go on, and a stopped list is no refusal. Beside the document the driver
//! gives back one record for each stopped list, in the order the lists are handed: the list's place, counted from 0;
//! the way it stopped, one word of the five of `Way`; and the name of the step that way names. The document is the
//! same bytes with the records or without them.
//!
//! Then, once, over the facts that are left: the last step's leaving out (`last_step`: a made fact a gap of a wider
//! extent made later covers, with the gaps of extent fact on it, and a null ground on the gaps that stay; where such a
//! gap's key asks an operand the fact's kind does not declare, the entry ends on the driver's fixed line); the gaps,
//! the driver's of kinds with no built maker first, then the stopped lists' (the lists in the order handed, each
//! list's kinds in the order the load makes the kind ids in), then the makers' in the order made, numbered in one
//! count; each made fact its id from its kind and its identity operands; each made fact's producer the module of the
//! step that made it.

use super::step::{self, Caps, FactKind, Handed, Input, Made, Prepared, Status};
use super::table::{self, Maker, Table};
use crate::eval::kinds::{self, ConstructKinds, Entry, KindDecl, KindList, OperandType, Sort};
use crate::eval::rows::Row;
use crate::json::{self, Value};
use std::collections::{HashMap, HashSet};

/// The producer of every gap the driver writes.
pub const PRODUCER: &str = "trunk_driver";

/// The gap's extent, and the id's place: the whole input.
const EXTENT: &str = "input";

/// The gap's reason.
const GAP_REASON: &str = "unsupported";

/// The gap kind's operands named by their own names, beside the ones its construct operand's keys name.
const GAP_REASON_OPERAND: &str = "gap_reason";
const INDEX_OPERAND: &str = "index";
const LANGUAGE_OPERAND: &str = "language";

/// The one kind of the list that carries a construct operand.
fn gap_kind(kinds: &KindList) -> Result<&KindDecl, String> {
    let found: Vec<&KindDecl> =
        kinds.files.iter().flat_map(|f| f.kinds.iter()).filter(|k| table::carries_construct(k)).collect();
    let n = found.len();
    let mut each = found.into_iter();
    match (each.next(), each.next()) {
        (Some(one), None) => Ok(one),
        _ => Err(format!("driver: the handed files hold {n} kinds that carry a construct operand, not exactly one")),
    }
}

/// The trunk's construct of a kind with no built maker.
const NO_BUILT_MAKER: &str = "trunk.no_built_maker";

/// The trunk's construct of a kind a stopped list withholds.
const MAKER_STOPPED: &str = "trunk.maker_stopped";

/// The reason of a gap of a kind a stopped list withholds.
const STOPPED_REASON: &str = "incomplete_traversal";

/// One of the trunk's constructs, found by its id among the constructs of the handed files: refused where the id is
/// absent, or the construct is not over every kind, or does not list the extent `input`, in this order.
fn construct_by_id(kinds: &KindList, id: &str) -> Result<String, String> {
    let found = kinds.files.iter().flat_map(|f| f.constructs.iter()).find(|c| c.id == id);
    match found {
        None => Err(format!("driver: the handed files hold no construct {id}")),
        Some(c) if c.kinds != ConstructKinds::Every => {
            Err(format!("driver: the construct {id} is not over every kind"))
        }
        Some(c) if !c.extents.iter().any(|x| x == EXTENT) => {
            Err(format!("driver: the construct {id} does not list the extent {EXTENT}"))
        }
        Some(c) => Ok(c.id.clone()),
    }
}

/// One gap fact in the evaluator's Fact shape: its keys sorted, its values in the gap kind's declared order.
fn gap(kind: &KindDecl, construct: &str, reason: &str, withheld: &str, index: usize, language: &str) -> Value {
    let mut values: Vec<(String, Value)> = Vec::new();
    for o in &kind.operands {
        let v = if o.construct_kind_operand.is_some() && o.construct_extent_operand.is_some() {
            Value::Str(construct.to_string())
        } else if kind.operands.iter().any(|c| c.construct_kind_operand.as_deref() == Some(o.name.as_str())) {
            Value::Str(withheld.to_string())
        } else if kind.operands.iter().any(|c| c.construct_extent_operand.as_deref() == Some(o.name.as_str())) {
            Value::Str(EXTENT.to_string())
        } else if o.name == GAP_REASON_OPERAND {
            Value::Str(reason.to_string())
        } else if o.name == INDEX_OPERAND {
            Value::Int(index.to_string())
        } else if o.name == LANGUAGE_OPERAND {
            Value::Str(language.to_string())
        } else {
            Value::Null
        };
        values.push((o.name.clone(), v));
    }
    Value::Obj(vec![
        ("certificate".to_string(), Value::Null),
        ("evidence".to_string(), Value::Arr(Vec::new())),
        ("id".to_string(), Value::Str(format!("{}:{EXTENT}:{index}", kind.id))),
        ("kind".to_string(), Value::Str(kind.id.clone())),
        ("producer".to_string(), Value::Str(PRODUCER.to_string())),
        ("reason".to_string(), Value::Null),
        ("status".to_string(), Value::Str("known".to_string())),
        ("values".to_string(), Value::Obj(values)),
    ])
}

/// The way a handed list stopped, a closed list in this order, each the driver's own case of a stopped list, and the
/// step it names: `step_stopped`, a called step of the list returned its stop (that step); `fact_not_returnable`, a
/// called step returned a fact that is not returnable (that step); `fact_without_id`, a made fact of the list has no
/// id by the one id function (the step that made it); `identity_twice`, two made facts of the list, of one kind, have
/// one identity (the step that made the second); `reads_a_stopped_list`, a called step of the list reads a step of a
/// list that is stopped, so no step of the list ran (the first called step of the list, in its order, that reads one).
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Way {
    StepStopped,
    FactNotReturnable,
    FactWithoutId,
    IdentityTwice,
    ReadsAStoppedList,
}

/// The five ways, in their order.
pub const WAYS: [Way; 5] =
    [Way::StepStopped, Way::FactNotReturnable, Way::FactWithoutId, Way::IdentityTwice, Way::ReadsAStoppedList];

impl Way {
    /// The way's word.
    pub const fn word(self) -> &'static str {
        match self {
            Way::StepStopped => "step_stopped",
            Way::FactNotReturnable => "fact_not_returnable",
            Way::FactWithoutId => "fact_without_id",
            Way::IdentityTwice => "identity_twice",
            Way::ReadsAStoppedList => "reads_a_stopped_list",
        }
    }
}

/// One stopped list, as the driver gives it back beside the document: the list's place in the order handed, counted
/// from 0; the way it stopped; and the name, as the step list gives it, of the step that way names.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Stopped {
    pub place: usize,
    pub way: Way,
    pub step: &'static str,
}

/// The one line of a stopped list, with its three places as given: `WORD: a list stopped on a fault of ours: list N,
/// step NAME, WAY`, no line feed. Its only caller with a stopped list's values is `line`; the check word's closed lists
/// write it with the three places marked.
pub fn line_form(word: &str, place: &str, step: &str, way: &str) -> String {
    format!("{word}: a list stopped on a fault of ours: list {place}, step {step}, {way}")
}

/// A stopped list's line, as the word `word` writes it on standard error: the place in decimal.
pub fn line(word: &str, s: &Stopped) -> String {
    line_form(word, &s.place.to_string(), s.step, s.way.word())
}

/// The bound of a step's name.
const NAME_BOUND: usize = 64;

/// A step's name of the form: a lower-case letter, then lower-case letters, digits and the underscore, 64 characters
/// at most.
fn name_of_the_form(name: &str) -> bool {
    let mut each = name.bytes();
    name.len() <= NAME_BOUND
        && each.next().is_some_and(|b| b.is_ascii_lowercase())
        && each.all(|b| b.is_ascii_lowercase() || b.is_ascii_digit() || b == b'_')
}

/// Order of the finished facts document, after all steps and gap IDs are resolved.
pub(super) enum FactOrder {
    Maker,
    KindThenId,
}

/// The refusal of a handing in which a called step's name is not of the form, one fixed line.
const NAME_NOT_OF_THE_FORM: &str = "driver: the handing refused: a called step's name is not of the form: a lower-case \
                                    letter, then lower-case letters, digits and the underscore, 64 characters at most";

/// The driver's print: one JSON list of the facts, its own gaps in the order of their indexes and then the made facts
/// that are left in the order made, and one trailing newline; `[]` where there is none; and beside it one record for
/// each stopped list, in the order the lists are handed (none where no list stopped). `served` is the caller's,
/// handed to the evaluator's load unchanged, and so is `words`, the list of words files handed (none or more);
/// `language` is the caller's language word; `steps` are the lists of steps, `input` the input as its stage hands it
/// and `caps` the caps by id, each handed to the steps unchanged. Each refusal is one line, and the first met ends the
/// driver, in this order: the evaluator's list check's; the driver's own (the count of gap
/// kinds; for each of the three names it fills, a missing operand, then one given a role of the construct, any of the
/// five the list check gives a construct's operands; for `trunk.no_built_maker` and then `trunk.maker_stopped`, its id
/// absent, then its construct not over every kind, then not listing the extent `input`); the evaluator's load's, for
/// each rule set in the order handed; the table's load's; for the first step name, in the order handed, that stands
/// also in an earlier handed list, the handing refused; for the first called step, in the order handed, whose module
/// has a called step in an earlier handed list, the handing refused; for any called step whose name is not of the
/// form (a lower-case letter, then lower-case letters, digits and the underscore, 64 characters at most), the handing
/// refused, by one fixed line; rule (iii)'s; for the first kind, in the list's
/// order, that a handed rule set reads (table.rs `kinds_read`, a kind read through a lookup or an `empty` member
/// among them) and whose line names a module no handed step is of, the table refused; for the
/// first kind, in the list's order, whose line names a module and whose id plus 65 is over its file's max_id_length,
/// the table refused; the last step's fixed line. A stopped list is no refusal.
#[allow(clippy::too_many_arguments)]
pub(super) fn drive(
    list: &[Entry],
    served: bool,
    rule_sets: &[Vec<u8>],
    words: &[Entry],
    table_bytes: &[u8],
    language: &str,
    fact_order: FactOrder,
    steps: &[&[step::Entry]],
    input: &Input,
    caps: &Caps,
) -> Result<(Vec<u8>, Vec<Stopped>), String> {
    let (bytes, stopped, _) =
        drive_with_document(list, served, rule_sets, words, table_bytes, language, fact_order, steps, input, caps)?;
    Ok((bytes, stopped))
}

/// The driver's canonical bytes, stopped-list records, and the ordered values used to write the bytes.
#[allow(clippy::too_many_arguments)]
pub(super) fn drive_with_document(
    list: &[Entry],
    served: bool,
    rule_sets: &[Vec<u8>],
    words: &[Entry],
    table_bytes: &[u8],
    language: &str,
    fact_order: FactOrder,
    steps: &[&[step::Entry]],
    input: &Input,
    caps: &Caps,
) -> Result<(Vec<u8>, Vec<Stopped>, Vec<Value>), String> {
    let kinds = kinds::check(list).map_err(|r| r.line())?;
    let gap_kind = gap_kind(&kinds)?;
    // for each of the three names the driver fills, in this order: the gap kind declares an operand of that name,
    // and that operand is one the driver fills by its name, in none of the five roles the list check gives the
    // operands of a construct: it does not carry the two construct keys; no operand's kind key, extent key or
    // ground key names it; and, where a ground is declared, it is not the reference, other than the ground, whose
    // kind operand is the kind key's operand. The first name at fault ends the driver.
    for name in [GAP_REASON_OPERAND, INDEX_OPERAND, LANGUAGE_OPERAND] {
        let found = match gap_kind.operands.iter().find(|o| o.name == name) {
            Some(o) => o,
            None => return Err(format!("driver: the gap kind {} declares no operand {name}", gap_kind.id)),
        };
        let carries_keys = found.construct_kind_operand.is_some() && found.construct_extent_operand.is_some();
        let kind_key_names_it = gap_kind.operands.iter().any(|c| c.construct_kind_operand.as_deref() == Some(name));
        let extent_key_names_it =
            gap_kind.operands.iter().any(|c| c.construct_extent_operand.as_deref() == Some(name));
        let ground_key_names_it =
            gap_kind.operands.iter().any(|c| c.construct_ground_operand.as_deref() == Some(name));
        // the fifth role, read from the operand that carries the ground key
        let grounded = gap_kind.operands.iter().find(|c| c.construct_ground_operand.is_some());
        let tied_to_kind_key = match grounded {
            Some(c) => {
                found.ty == OperandType::Reference
                    && c.construct_ground_operand.as_deref() != Some(name)
                    && found.kind_operand.is_some()
                    && found.kind_operand == c.construct_kind_operand
            }
            None => false,
        };
        if carries_keys || kind_key_names_it || extent_key_names_it || ground_key_names_it || tied_to_kind_key {
            return Err(format!(
                "driver: the gap kind {} gives the operand {name} a role of its construct",
                gap_kind.id
            ));
        }
    }
    let construct = construct_by_id(&kinds, NO_BUILT_MAKER)?;
    let stopped_construct = construct_by_id(&kinds, MAKER_STOPPED)?;
    let mut schedules = Vec::new();
    for profile in rule_sets {
        let (_, schedule) = crate::eval::load(list, words, served, profile).map_err(|r| r.line())?;
        schedules.push(schedule);
    }
    // each rule set's rows in its file's order
    let rows: Vec<Vec<&Row>> = schedules
        .iter()
        .map(|s| {
            let mut rs: Vec<&Row> = s.rows.iter().collect();
            rs.sort_by_key(|r| r.position);
            rs
        })
        .collect();
    let table: Table = table::load(table_bytes, &kinds, &rows)?;
    // the kinds the handed rule sets read, by the table's one function, the load's own: a row's input kind, a kind it
    // binds and, followed through, a kind looked into or named by an `empty` member
    let read: Vec<Vec<table::KindRead>> = rows.iter().map(|rs| table::kinds_read(&kinds, rs)).collect();
    // the withheld kinds: the kinds read whose line has no maker, in the order the load makes the kind ids in, file
    // by file in the list's order (not the order the walk finds them in), a kind read only through a lookup or an
    // `empty` member among them
    let withheld: Vec<String> = kinds
        .ids()
        .into_iter()
        .filter(|k| table::is_read(&read, k) && table.line(k).is_some_and(|l| l.maker.is_none()))
        .collect();
    // one step name in two handed lists refuses the handing, before rule (iii) and before any step runs
    for (j, each) in steps.iter().enumerate() {
        for e in each.iter() {
            if let Some(i) = steps[..j].iter().position(|earlier| earlier.iter().any(|o| o.name == e.name)) {
                return Err(refused_handing(e.name, i, j));
            }
        }
    }
    // which steps are called (rule (i))
    let called = |e: &step::Entry| {
        table.lines.iter().any(|l| matches!(&l.maker, Some(Maker::Module(m)) if m == e.module))
    };
    // one module with called steps in two handed lists refuses the handing, before rule (iii) and before any step runs
    for (j, each) in steps.iter().enumerate() {
        for e in each.iter().filter(|e| called(e)) {
            if let Some(i) =
                steps[..j].iter().position(|earlier| earlier.iter().any(|o| called(o) && o.module == e.module))
            {
                return Err(refused_module(e.module, i, j));
            }
        }
    }
    // a called step's name of the form, so that a stopped list's line is closed, before any step runs
    if steps.iter().flat_map(|each| each.iter()).any(|e| called(e) && !name_of_the_form(e.name)) {
        return Err(NAME_NOT_OF_THE_FORM.to_string());
    }
    // rule (iii) over the called steps, before any step runs: a read is met by a called step of the entry's own list
    // or of a list handed before it, never of a later list
    for (n, each) in steps.iter().enumerate() {
        for e in each.iter().filter(|e| called(e)) {
            for r in e.reads {
                if !steps[..=n].iter().flat_map(|l| l.iter()).any(|o| o.name == *r && called(o)) {
                    return Err(refused_table(e.name, r));
                }
            }
        }
    }
    // a kind a handed rule set reads (by the same function, a kind read only through a lookup or an `empty` member
    // among them) whose line names a module has a handed step of that module, before any step runs
    for k in kinds.ids().into_iter().filter(|k| table::is_read(&read, k)) {
        if let Some(Maker::Module(m)) = table.line(&k).and_then(|l| l.maker.as_ref())
            && !steps.iter().any(|each| each.iter().any(|e| e.module == m))
        {
            return Err(no_step_handed(&k));
        }
    }
    // a kind whose line names a module has room for its facts' ids (its id, a colon and 64 hex digits) within its
    // file's max_id_length, before any step runs
    for k in kinds.ids() {
        if let (Some(Maker::Module(_)), Some(max)) =
            (table.line(&k).and_then(|l| l.maker.as_ref()), kinds.file_of(&k).and_then(|f| f.max_id_length))
            && k.len() as u64 + 65 > max
        {
            return Err(id_too_long(&k, k.len() as u64 + 65, max));
        }
    }
    // the steps, list by list, each handed the facts made so far that are left; beside each made fact, the step that
    // made it, the place in the order of calling of that step, and its id (none for a gap)
    let mut made: Vec<Made> = Vec::new();
    let mut made_by: Vec<&step::Entry> = Vec::new();
    let mut made_at: Vec<usize> = Vec::new();
    let mut prepared = Vec::new();
    let declarations: HashMap<_, _> = kinds.files.iter().flat_map(|file| &file.kinds)
        .map(|decl| {
            let is_gap = decl.id == gap_kind.id;
            let names = decl.operands.iter().filter(|o| !(is_gap && o.name == INDEX_OPERAND))
                .map(|o| o.name.as_str()).collect();
            (decl.id.as_str(), FactKind { decl, is_gap, names })
        }).collect();
    let owners: HashMap<_, _> = table.lines.iter().filter_map(|line| match &line.maker {
        Some(Maker::Module(module)) => Some((line.kind.as_str(), module.as_str())),
        _ => None,
    }).collect();
    let mut at = 0usize;
    // for each handed list, whether it is stopped; and for each stopped list, its record
    let mut stopped: Vec<bool> = Vec::new();
    let mut records: Vec<Stopped> = Vec::new();
    for (n, each) in steps.iter().enumerate() {
        // the modules of the list's called steps: the gap's withheld kind of a step of the list is of one of them
        let modules: Vec<&str> = each.iter().filter(|e| called(e)).map(|e| e.module).collect();
        // (e) a called step reads a step of a list that is stopped: the list is stopped before its first step
        let reads_stopped = each.iter().filter(|e| called(e)).find(|e| {
            e.reads.iter().any(|r| {
                steps[..n].iter().zip(&stopped).any(|(l, &s)| s && l.iter().any(|o| o.name == *r && called(o)))
            })
        });
        if let Some(e) = reads_stopped {
            stopped.push(true);
            records.push(Stopped { place: n, way: Way::ReadsAStoppedList, step: e.name });
            continue;
        }
        let start = made.len();
        // the way the list stopped and the step it names, where it stopped
        let mut stop: Option<(Way, &'static str)> = None;
        'list: for e in each.iter().filter(|e| called(e)) {
            at += 1;
            let handed = Handed { input, kinds: &kinds, caps, made: &made, prepared: &prepared };
            // (a) the step returns its stop, whatever it carries
            let Ok(returned) = (e.step)(&handed) else {
                stop = Some((Way::StepStopped, e.name));
                break 'list;
            };
            // (b) a fact that is not returnable
            for f in returned {
                let Some(kind) = declarations.get(f.kind.as_str()) else {
                    stop = Some((Way::FactNotReturnable, e.name));
                    break 'list;
                };
                if !returnable(&f, e, kind, &declarations, &owners, &modules) {
                    stop = Some((Way::FactNotReturnable, e.name));
                    break 'list;
                }
                made.push(f);
                made_by.push(e);
                made_at.push(at);
                prepared.push(Prepared::new(kind));
            }
        }
        // At the list's end, check canonical identity keys in maker order. Readers may already
        // have asked for a key's ID. In that case reuse its validated bytes and digest.
        if stop.is_none() {
            let mut identities = HashSet::new();
            for ((f, e), metadata) in made[start..].iter().zip(&made_by[start..]).zip(&mut prepared[start..]) {
                if metadata.kind.is_gap {
                    continue;
                }
                let Ok(key) = metadata.take_key(f) else {
                    stop = Some((Way::FactWithoutId, e.name));
                    break;
                };
                if !identities.insert((metadata.kind.decl.id.as_str(), key)) {
                    stop = Some((Way::IdentityTwice, e.name));
                    break;
                }
            }
        }
        // a stopped list leaves no fact
        if let Some((way, step)) = stop {
            made.truncate(start);
            made_by.truncate(start);
            made_at.truncate(start);
            prepared.truncate(start);
            records.push(Stopped { place: n, way, step });
        }
        stopped.push(stop.is_some());
    }
    // the kinds the stopped lists withhold: the lists in the order handed, each list's kinds in the order the load
    // makes the kind ids in, a kind once
    let mut stopped_kinds: Vec<String> = Vec::new();
    for (each, _) in steps.iter().zip(&stopped).filter(|(_, s)| **s) {
        for k in kinds.ids() {
            let of_list = table.line(&k).is_some_and(|l| {
                matches!(&l.maker, Some(Maker::Module(m)) if each.iter().any(|e| called(e) && e.module == m))
            });
            if of_list && !stopped_kinds.contains(&k) {
                stopped_kinds.push(k);
            }
        }
    }
    // every made fact of a kind a stopped list withholds is left out, whichever step made it
    let left: Vec<bool> = made.iter().map(|f| !stopped_kinds.contains(&f.kind)).collect();
    let mut kept_left = left.iter();
    made.retain(|_| *kept_left.next().unwrap_or(&true));
    let mut kept_left = left.iter();
    made_by.retain(|_| *kept_left.next().unwrap_or(&true));
    let mut kept_left = left.iter();
    made_at.retain(|_| *kept_left.next().unwrap_or(&true));
    let mut kept_left = left.iter();
    prepared.retain(|_| *kept_left.next().unwrap_or(&true));
    let ids: Vec<_> = prepared.into_iter().map(Prepared::into_id).collect();
    // the last step's leaving out, over what is left, before the gaps' numbers
    let (keep, made) = last_step(&kinds, gap_kind, made, &made_at, &ids)?;
    // once, over the finished document: the driver's gaps for kinds with no built maker, then the stopped lists'
    // gaps, then the makers' gaps in the order made, in one count
    let mut facts: Vec<Value> = withheld
        .iter()
        .enumerate()
        .map(|(i, k)| gap(gap_kind, &construct, GAP_REASON, k, i, language))
        .collect();
    for k in &stopped_kinds {
        facts.push(gap(gap_kind, &stopped_construct, STOPPED_REASON, k, facts.len(), language));
    }
    let mut index = facts.len();
    let producers: HashMap<_, _> = steps.iter().flat_map(|group| group.iter())
        .map(|e| (e.module, producer(e.module))).collect();
    for (((f, e), kept), id) in made.into_iter().zip(made_by).zip(keep).zip(ids) {
        if !kept {
            continue;
        }
        // every made fact's kind is of the list: `returnable` passed it
        let Some(kind) = declarations.get(f.kind.as_str()) else {
            continue;
        };
        let producer = &producers[e.module];
        let decl = kind.decl;
        if kind.is_gap {
            facts.push(made_fact(decl, f, producer, Given::Gap(index)));
            index += 1;
        } else if let Some(id) = id {
            facts.push(made_fact(decl, f, producer, Given::Id(id)));
        }
    }
    if matches!(fact_order, FactOrder::KindThenId) {
        fn key(fact: &Value) -> (Option<&str>, Option<&str>) {
            (fact.get("kind").and_then(Value::as_str), fact.get("id").and_then(Value::as_str))
        }
        facts.sort_by(|a, b| key(a).cmp(&key(b)));
    }
    let mut out = json::ordered_array(facts.iter());
    out.push(b'\n');
    Ok((out, records, facts))
}

/// The gap kind's operands of an extent's key, each named by its own name, with the operand of a withheld fact that
/// it is held to: the file, the scope and the one name.
const EXTENT_KEYS: [(&str, &str); 3] =
    [("withholds_path", "path"), ("withholds_scope", "scope"), ("withholds_name", "name")];

/// The one extent no wider than a fact.
const EXTENT_FACT: &str = "fact";

type ExtentKey = [Option<Vec<u8>>; EXTENT_KEYS.len()];
const EXTENT_MASKS: usize = 1 << EXTENT_KEYS.len();

fn extent_mask<T>(key: &[Option<T>; EXTENT_KEYS.len()]) -> usize {
    key.iter().enumerate().fold(0, |mask, (i, field)| mask | ((field.is_some() as usize) << i))
}

#[derive(Default)]
struct WiderGaps {
    latest_by_mask: [Option<usize>; EXTENT_MASKS],
    latest_by_key: HashMap<ExtentKey, usize>,
}

impl WiderGaps {
    fn insert(&mut self, key: ExtentKey, step: usize) {
        let slot = &mut self.latest_by_mask[extent_mask(&key)];
        *slot = (*slot).max(Some(step));
        let latest = self.latest_by_key.entry(key).or_insert(step);
        *latest = (*latest).max(step);
    }

    fn asks_undeclared(&self, missing: usize, step: usize) -> bool {
        self.latest_by_mask.iter().enumerate().any(|(mask, latest)| {
            mask & missing != 0 && latest.is_some_and(|s| s > step)
        })
    }

    fn covers(&self, values: &[Value], positions: &[Option<usize>; EXTENT_KEYS.len()], step: usize) -> bool {
        let fields = positions.map(|place| place.and_then(|i| values.get(i)).map(json::ordered));
        let present = extent_mask(&fields);
        self.latest_by_mask.iter().enumerate().any(|(mask, latest)| {
            if mask & !present != 0 || !latest.is_some_and(|s| s > step) {
                return false;
            }
            let key = std::array::from_fn(|i| if mask & (1 << i) == 0 { None } else { fields[i].clone() });
            self.latest_by_key.get(&key).is_some_and(|s| *s > step)
        })
    }
}

/// A made fact's value by its operand's name, the gap kind's `index` apart, as a step returns it.
fn value_of<'a>(decl: &KindDecl, is_gap: bool, f: &'a Made, name: &str) -> Option<&'a Value> {
    let place =
        decl.operands.iter().filter(|o| !(is_gap && o.name == INDEX_OPERAND)).position(|o| o.name == name)?;
    f.values.get(place)
}

/// THE LAST STEP, over the made facts in the order made, beside each the place in the order of calling of the step
/// that made it; it gives, for each, whether it is written, and the facts with the grounds it writes null.
/// (c) A made fact that is no gap is left out where a gap of an extent wider than `fact`, made by a step called later
/// than the step that made the fact, withholds the fact's kind and holds it in its extent's key: each of the key's
/// operands that is not null (the file, the scope, the one name) equal to the fact's operand of that name; a key with
/// none (`global`, `input`) holds every fact of the kind. Where such a gap's key holds an operand, not null, that the
/// fact's kind does not declare, the fact is not read as not covered: the entry ends on the driver's one fixed line
/// (`EXTENT_ASKS_UNDECLARED`), a fault of ours, before any fact is left out.
/// (A) Where a fact is left out, every gap of extent `fact` whose withheld fact is that fact's id is left out with it,
/// whatever its ground.
/// (B) A gap that stays, of any extent, whose ground is a left-out fact's id has its ground and the ground's kind
/// both written null.
fn last_step(
    kinds: &KindList,
    gap_kind: &KindDecl,
    made: Vec<Made>,
    made_at: &[usize],
    ids: &[Option<String>],
) -> Result<(Vec<bool>, Vec<Made>), String> {
    let gap_value = |f: &'_ Made, name: &str| value_of(gap_kind, true, f, name).cloned();
    // the gap kind's construct operand names its withheld kind's operand, its extent's operand and its ground's
    let construct = gap_kind.operands.iter().find(|o| o.construct_kind_operand.is_some());
    let kind_name = construct.and_then(|o| o.construct_kind_operand.clone()).unwrap_or_default();
    let extent_name = construct.and_then(|o| o.construct_extent_operand.clone()).unwrap_or_default();
    let ground_name = construct.and_then(|o| o.construct_ground_operand.clone());
    let ground_kind_name = ground_name
        .as_ref()
        .and_then(|g| gap_kind.operands.iter().find(|o| &o.name == g))
        .and_then(|o| o.kind_operand.clone());
    // the reference, other than the ground, whose kind operand is the withheld kind's: the withheld fact
    let fact_name = gap_kind
        .operands
        .iter()
        .find(|o| {
            o.ty == OperandType::Reference
                && Some(&o.name) != ground_name.as_ref()
                && o.kind_operand.as_deref() == Some(kind_name.as_str())
        })
        .map(|o| o.name.clone());
    let is_gap = |f: &Made| f.kind == gap_kind.id;
    let text = |v: Option<Value>| match v {
        Some(Value::Str(s)) => Some(s),
        _ => None,
    };
    // For a wider gap, an absent or null field is a wildcard. For each kind and full key the
    // latest maker suffices: earlier gaps with that same key add no coverage.
    // Undeclared field checks do not depend on the values of the other fields. They use the latest
    // maker for each presence mask and still precede all removals.
    let mut wider = HashMap::<String, WiderGaps>::new();
    for (g, &g_at) in made.iter().zip(made_at) {
        if !is_gap(g) {
            continue;
        }
        let Some(w) = text(gap_value(g, &kind_name)) else { continue };
        if !text(gap_value(g, &extent_name)).is_some_and(|x| x != EXTENT_FACT) {
            continue;
        }
        let key = EXTENT_KEYS.map(|(field, _)| {
            value_of(gap_kind, true, g, field)
                .filter(|v| !matches!(v, Value::Null))
                .map(json::ordered)
        });
        wider.entry(w).or_default().insert(key, g_at);
    }
    let positions: HashMap<_, _> = kinds.files.iter().flat_map(|file| &file.kinds)
        .filter(|decl| wider.contains_key(&decl.id))
        .map(|decl| {
            let fields = EXTENT_KEYS.map(|(_, name)| decl.operands.iter().position(|o| o.name == name));
            (decl.id.as_str(), fields)
        })
        .collect();
    let indexed = |f: &Made, i: usize| {
        if is_gap(f) {
            return None;
        }
        Some((wider.get(&f.kind)?, positions.get(f.kind.as_str())?, *made_at.get(i)?))
    };
    for (i, f) in made.iter().enumerate() {
        if let Some((gaps, fields, step)) = indexed(f, i) {
            let missing = (EXTENT_MASKS - 1) ^ extent_mask(fields);
            if gaps.asks_undeclared(missing, step) {
                return Err(EXTENT_ASKS_UNDECLARED.to_string());
            }
        }
    }
    let mut keep: Vec<bool> = made.iter().enumerate().map(|(i, f)| {
        !indexed(f, i).is_some_and(|(gaps, fields, step)| gaps.covers(&f.values, fields, step))
    }).collect();
    // a set of the left-out ids: `contains` answers as the list's did
    let left: HashSet<String> =
        ids.iter().zip(&keep).filter(|(_, k)| !**k).filter_map(|(id, _)| id.clone()).collect();
    let names_left = |v: Option<Value>| text(v).is_some_and(|s| left.contains(&s));
    // (A)
    for (f, k) in made.iter().zip(keep.iter_mut()) {
        if is_gap(f)
            && text(gap_value(f, &extent_name)).as_deref() == Some(EXTENT_FACT)
            && fact_name.as_ref().is_some_and(|n| names_left(gap_value(f, n)))
        {
            *k = false;
        }
    }
    // (B)
    let place = |name: &str| {
        gap_kind.operands.iter().filter(|o| o.name != INDEX_OPERAND).position(|o| o.name == name)
    };
    let mut out = made;
    for (f, k) in out.iter_mut().zip(&keep) {
        if !*k || !is_gap(f) {
            continue;
        }
        if let Some(g) = ground_name.as_deref()
            && names_left(gap_value(f, g))
        {
            for name in [Some(g), ground_kind_name.as_deref()].into_iter().flatten() {
                if let Some(v) = place(name).and_then(|p| f.values.get_mut(p)) {
                    *v = Value::Null;
                }
            }
        }
    }
    Ok((keep, out))
}

/// The last step's stop, a fault of ours: a gap of an extent wider than `fact`, made later, withholds a made fact's
/// kind and its extent's key holds an operand that kind does not declare.
const EXTENT_ASKS_UNDECLARED: &str = "driver: a gap's extent asks an operand the fact's kind does not declare";

/// The refusal of a handing in which one step name stands in two handed lists, one fixed text for each name and pair of
/// the lists' places in the order handed, counted from 0.
fn refused_handing(step: &str, first: usize, second: usize) -> String {
    format!(
        "driver: the handing refused: step {step} stands in handed lists {first} and {second}, \
         counted from 0 in the order handed"
    )
}

/// The refusal of a handing in which one module has called steps in two handed lists, one fixed text for each module
/// and pair of the lists' places in the order handed, counted from 0.
fn refused_module(module: &str, first: usize, second: usize) -> String {
    format!(
        "driver: the handing refused: module {module} has called steps in handed lists {first} and {second}, \
         counted from 0 in the order handed"
    )
}

/// Rule (iii)'s refusal of the table, one fixed text for each pair of step names: the read step is not called in the
/// reading step's own list or in a list handed before it.
fn refused_table(step: &str, reads: &str) -> String {
    format!("driver: the table refused: step {step} reads step {reads}, which is not called")
}

/// The refusal of a table whose line for a kind a handed rule set reads names a module no handed step is of.
fn no_step_handed(kind: &str) -> String {
    format!("driver: the table refused: kind {kind} is read and built, and no handed step is of its module")
}

/// The refusal of a table whose line for a kind names a module where the kind's facts' ids would not fit its file's
/// max_id_length.
fn id_too_long(kind: &str, length: u64, max: u64) -> String {
    format!(
        "driver: the table refused: kind {kind} is built, and its facts' ids would be {length} long, \
         over its file's max_id_length {max}"
    )
}

/// Whether a step may return a fact: its kind is of the list; its kind is the gap kind, or its kind's line of the
/// table names the step's module; and its values are its kind's operands in their declared order (the gap kind's
/// `index` apart), each of its operand's type, a null only where the operand is nullable or the fact is not known,
/// a word only of the operand's closed list; and, for a gap, its status known (A GAP IS ALWAYS KNOWN: it says that
/// something is not known, and a gap that is itself not known would be read as no gap by a reader that asks a gap's
/// status and by its operands alone by one that does not) and its withheld kind a kind whose line of the table names
/// one of `modules`, the modules with a called step in the step's own list. Anything else stops the step's list.
fn returnable(
    f: &Made,
    e: &step::Entry,
    kind: &FactKind<'_>,
    declarations: &HashMap<&str, FactKind<'_>>,
    owners: &HashMap<&str, &str>,
    modules: &[&str],
) -> bool {
    let FactKind { decl, is_gap, names } = kind;
    let is_gap = *is_gap;
    if !is_gap && owners.get(f.kind.as_str()) != Some(&e.module) {
        return false;
    }
    let operands = || decl.operands.iter().filter(|o| !(is_gap && o.name == INDEX_OPERAND));
    if names.len() != f.values.len() {
        return false;
    }
    if is_gap {
        if f.status != Status::Known {
            return false;
        }
        let kind_name = decl.operands.iter().find_map(|o| o.construct_kind_operand.as_deref()).unwrap_or_default();
        let of_list = match value_of(decl, true, f, kind_name) {
            Some(Value::Str(k)) => owners.get(k.as_str()).is_some_and(|m| modules.contains(m)),
            _ => false,
        };
        if !of_list {
            return false;
        }
    }
    // a fact that is not known may hold null in an operand of sort value; a gap that is not known never reaches
    // this line (it was refused above), so for the gap kind `known` is always true here
    let known = f.status == Status::Known;
    operands().zip(&f.values).all(|(o, v)| match v {
        Value::Null => o.nullable || (!known && o.sort == Sort::Value),
        Value::Str(s) => {
            matches!(o.ty, OperandType::String | OperandType::Kind | OperandType::Reference)
                && o.words.as_ref().is_none_or(|w| w.iter().any(|x| x == s))
                && (o.ty != OperandType::Kind || declarations.contains_key(s.as_str()))
        }
        Value::Int(_) => o.ty == OperandType::Integer,
        Value::Bool(_) => o.ty == OperandType::Boolean,
        Value::Arr(_) | Value::Obj(_) => false,
    })
}

/// A made fact's producer: its step's module, the path's words joined by `_` and the `.rs` left off
/// (`pd/role.rs` is `pd_role`).
fn producer(module: &str) -> String {
    module.strip_suffix(".rs").unwrap_or(module).replace('/', "_")
}

/// What the driver gives a made fact as `made_fact` writes it: a gap's index, or, for any other fact, the id the one id
/// function gave it.
enum Given {
    Gap(usize),
    Id(String),
}

/// One made fact in the evaluator's Fact shape: its keys sorted, its values in its kind's declared order. A gap's id
/// is the driver's own gaps' form, its kind, its extent and its index; any other fact's id is the one the id function
/// gave it, its kind and the sha256 of its identity operands' values as one JSON list in their declared order.
fn made_fact(decl: &KindDecl, f: Made, producer: &str, given_id: Given) -> Value {
    let index = match given_id {
        Given::Gap(n) => Some(n),
        Given::Id(_) => None,
    };
    let mut values: Vec<(String, Value)> = Vec::new();
    let mut given = f.values.into_iter();
    for o in &decl.operands {
        let v = match index {
            Some(n) if o.name == INDEX_OPERAND => Value::Int(n.to_string()),
            _ => given.next().unwrap_or(Value::Null),
        };
        values.push((o.name.clone(), v));
    }
    let id = match given_id {
        Given::Gap(n) => {
            let extent = decl
                .operands
                .iter()
                .find_map(|o| o.construct_extent_operand.as_deref())
                .and_then(|x| values.iter().find(|(name, _)| name == x))
                .and_then(|(_, v)| v.as_str())
                .unwrap_or(EXTENT)
                .to_string();
            format!("{}:{extent}:{n}", decl.id)
        }
        Given::Id(id) => id,
    };
    let (status, reason) = match &f.status {
        Status::Known => ("known", Value::Null),
        Status::Uncertain(r) => ("uncertain", r.json()),
    };
    Value::Obj(vec![
        ("certificate".to_string(), Value::Null),
        ("evidence".to_string(), Value::Arr(Vec::new())),
        ("id".to_string(), Value::Str(id)),
        ("kind".to_string(), Value::Str(f.kind)),
        ("producer".to_string(), Value::Str(producer.to_owned())),
        ("reason".to_string(), reason),
        ("status".to_string(), Value::Str(status.to_string())),
        ("values".to_string(), Value::Obj(values)),
    ])
}

#[cfg(test)]
mod last_step_planted {
    // Planted inputs of the last step: the same test is run at the base (as a scratch copy) and at the head, and
    // prints each result whole, so the two prints are compared byte for byte.
    use super::*;
    use crate::eval::kinds::Entry;

    const KINDS: &str = r#"{"schema": "assure-core.vocab.kind-file/v1", "name": "planted", "prefix": "pl", "lean": "PlKind", "max_id_length": 64, "kinds": [
 {"id": "pl.item", "lean": "plItem", "writer": "fact_maker", "operands": [
  {"name": "key", "type": "string", "nullable": false, "sort": "identity"},
  {"name": "path", "type": "string", "nullable": true, "sort": "value"}]},
 {"id": "pl.bare", "lean": "plBare", "writer": "fact_maker", "operands": [
  {"name": "key", "type": "string", "nullable": false, "sort": "identity"}]},
 {"id": "pl.gap", "lean": "plGap", "writer": "fact_maker", "operands": [
  {"name": "construct", "type": "string", "nullable": false, "sort": "value", "construct_kind_operand": "withholds_kind", "construct_extent_operand": "extent", "construct_ground_operand": "met_by"},
  {"name": "withholds_kind", "type": "kind", "nullable": false, "sort": "value"},
  {"name": "extent", "type": "string", "nullable": false, "sort": "value"},
  {"name": "withholds_path", "type": "string", "nullable": true, "sort": "value"},
  {"name": "withholds_scope", "type": "string", "nullable": true, "sort": "value"},
  {"name": "withholds_name", "type": "string", "nullable": true, "sort": "value"},
  {"name": "withholds_fact", "type": "reference", "nullable": true, "sort": "value", "kind_operand": "withholds_kind"},
  {"name": "met_by_kind", "type": "kind", "nullable": true, "sort": "value"},
  {"name": "met_by", "type": "reference", "nullable": true, "sort": "value", "kind_operand": "met_by_kind"},
  {"name": "gap_reason", "type": "string", "nullable": false, "sort": "value"},
  {"name": "index", "type": "integer", "nullable": false, "sort": "identity"},
  {"name": "language", "type": "string", "nullable": false, "sort": "value"}]}],
 "gap_constructs": [{"id": "pl.c", "work": ["reader_construct"], "kinds": ["pl.item", "pl.bare"], "extents": ["fact", "file", "global"]}]}"#;

    fn s(x: &str) -> Value {
        Value::Str(x.to_string())
    }
    fn item(kind: &str, key: &str, path: Option<&str>) -> Made {
        let mut values = vec![s(key)];
        if kind == "pl.item" {
            values.push(path.map(s).unwrap_or(Value::Null));
        }
        Made { kind: kind.to_string(), status: Status::Known, values }
    }
    fn gap(kind: &str, extent: &str, path: Option<&str>, fact: Option<&str>, met: Option<&str>) -> Made {
        let o = |x: Option<&str>| x.map(s).unwrap_or(Value::Null);
        Made {
            kind: "pl.gap".to_string(),
            status: Status::Known,
            values: vec![s("pl.c"), s(kind), s(extent), o(path), Value::Null, Value::Null, o(fact),
                met.map(|_| s("pl.item")).unwrap_or(Value::Null), o(met), s("unread"), s("python")],
        }
    }
    fn run(made: Vec<Made>, made_at: &[usize], ids: &[Option<String>]) -> String {
        let bytes = KINDS.as_bytes().to_vec();
        let e = Entry { sha256: crate::sha256::hex(&bytes), bytes, open_to_served: false };
        let kinds = kinds::check(&[e]).map_err(|r| r.line()).expect("kinds");
        let gk = gap_kind(&kinds).expect("gap kind");
        match last_step(&kinds, gk, made, made_at, ids) {
            Ok((keep, out)) => {
                let vals: Vec<Value> = out.iter().map(|m| Value::Arr(m.values.clone())).collect();
                format!("keep {keep:?} values {}", String::from_utf8_lossy(&json::ordered(&Value::Arr(vals))))
            }
            Err(e) => format!("err {e}"),
        }
    }
    fn id(x: &str) -> Option<String> {
        Some(x.to_string())
    }

    #[test]
    fn prepared_identity_reuses_the_exact_ordered_key_and_id() {
        let bytes = KINDS.as_bytes().to_vec();
        let entry = Entry { sha256: crate::sha256::hex(&bytes), bytes, open_to_served: false };
        let kinds = kinds::check(&[entry]).map_err(|r| r.line()).expect("kinds");
        let decl = kinds.files[0].kinds.iter().find(|kind| kind.id == "pl.item").expect("item kind");
        let kind = FactKind { decl, is_gap: false, names: vec!["key", "path"] };
        let mut metadata = Prepared::new(&kind);
        let fact = item("pl.item", "quote \" and line\n café", Some("first.py"));
        let duplicate = item("pl.item", "quote \" and line\n café", Some("second.py"));
        let old_key = json::ordered(&Value::Arr(vec![fact.values[0].clone()]));
        let old_id = format!("pl.item:{}", crate::sha256::hex(&old_key));
        assert_eq!(metadata.id(&fact).expect("fact id"), Some(old_id.as_str()));
        assert_eq!(metadata.take_key(&fact).expect("fact key"), old_key);
        assert_eq!(Prepared::new(&kind).take_key(&duplicate).expect("duplicate key"), old_key);
        assert_eq!(metadata.id(&fact).expect("cached id"), Some(old_id.as_str()));
        assert_eq!(metadata.into_id(), Some(old_id));

        let mut invalid = item("pl.item", "unused", None);
        invalid.values[0] = Value::Null;
        let mut metadata = Prepared::new(&kind);
        assert!(metadata.id(&invalid).is_err());
        assert!(metadata.take_key(&invalid).is_err());
    }

    #[test]
    fn wider_gap_index_preserves_overlaps_and_strict_maker_order() {
        let mut gaps = WiderGaps::default();
        let path = || Some(json::ordered(&s("report.py")));
        let scope = || Some(json::ordered(&s("module")));
        gaps.insert([None, None, None], 1);
        gaps.insert([path(), scope(), None], 7);
        gaps.insert([path(), scope(), None], 3);
        gaps.insert([path(), None, None], 5);

        let f = |path: &str, scope: &str| vec![s(path), s(scope)];
        let positions = [Some(0), Some(1), None];
        assert!(gaps.covers(&f("elsewhere.py", "other"), &positions, 0));
        assert!(gaps.covers(&f("report.py", "other"), &positions, 4));
        assert!(!gaps.covers(&f("report.py", "other"), &positions, 5));
        assert!(gaps.covers(&f("report.py", "module"), &positions, 6));
        assert!(!gaps.covers(&f("report.py", "module"), &positions, 7));
        assert!(!gaps.covers(&f("elsewhere.py", "module"), &positions, 1));
        assert!(!gaps.covers(&[Value::Null, s("module")], &positions, 1));
        assert!(!gaps.covers(&[s("report.py")], &positions, 6));

        assert!(gaps.asks_undeclared(0b010, 6));
        assert!(!gaps.asks_undeclared(0b010, 7));
        assert!(!gaps.asks_undeclared(0b100, 0));
    }

    #[test]
    fn wider_gap_checks_missing_operand_before_matching_other_fields() {
        let mut keyed = gap("pl.item", "file", Some("other.py"), None, None);
        keyed.values[4] = s("missing.scope");
        let result = run(
            vec![item("pl.item", "i1", Some("report.py")), gap("pl.item", "global", None, None, None), keyed],
            &[1, 2, 2],
            &[id("pl.item:1"), None, None],
        );
        assert_eq!(result, format!("err {EXTENT_ASKS_UNDECLARED}"));
    }

    #[test]
    fn planted_last_step() {
        let mut lines: Vec<String> = Vec::new();
        // 1: a later file gap asks `path` of pl.bare, which does not declare it: the fixed line
        lines.push(run(vec![item("pl.bare", "b1", None), gap("pl.bare", "file", Some("f.py"), None, None)], &[0, 1],
            &[id("pl.bare:1"), None]));
        // 2: the same gap made by an EARLIER step asks nothing (g_at > f_at fails): no stop, nothing left out
        lines.push(run(vec![item("pl.bare", "b1", None), gap("pl.bare", "file", Some("f.py"), None, None)], &[1, 0],
            &[id("pl.bare:1"), None]));
        // 3: covered by a later file gap of its path; its fact gap is left out with it (A); a gap grounded on it is
        // nulled (B); an item of another path stays; a gap of another kind is not in its bucket
        lines.push(run(
            vec![
                item("pl.item", "i1", Some("f.py")),
                item("pl.item", "i2", Some("g.py")),
                gap("pl.item", "file", Some("f.py"), None, None),
                gap("pl.item", "fact", None, Some("pl.item:1"), None),
                gap("pl.bare", "global", None, None, Some("pl.item:1")),
                gap("pl.bare", "global", None, None, Some("pl.item:2")),
            ],
            &[0, 0, 1, 1, 1, 1],
            &[id("pl.item:1"), id("pl.item:2"), None, None, None, None],
        ));
        // 4: a global gap (no key) of a later step covers every fact of its kind; a fact gap never covers
        lines.push(run(
            vec![item("pl.item", "i1", Some("f.py")), item("pl.item", "i2", None), gap("pl.item", "global", None, None, None),
                gap("pl.item", "fact", None, None, None)],
            &[0, 0, 2, 3],
            &[id("pl.item:1"), id("pl.item:2"), None, None],
        ));
        // 5: made_at shorter than made: the zip bounds the gaps and the last facts are asked of none
        lines.push(run(vec![item("pl.item", "i1", Some("f.py")), gap("pl.item", "global", None, None, None)], &[0],
            &[id("pl.item:1"), None]));
        // 6: the first fact that asks an undeclared operand ends the step, even after a covered one
        lines.push(run(
            vec![item("pl.item", "i1", Some("f.py")), item("pl.bare", "b1", None), gap("pl.item", "file", Some("f.py"), None, None),
                gap("pl.bare", "file", Some("f.py"), None, None)],
            &[0, 0, 1, 1],
            &[id("pl.item:1"), id("pl.bare:1"), None, None],
        ));
        for (n, l) in lines.iter().enumerate() {
            println!("PLANTED {n}: {l}");
        }
        assert!(lines[0] == format!("err {EXTENT_ASKS_UNDECLARED}"));
        assert!(lines[5] == format!("err {EXTENT_ASKS_UNDECLARED}"));
    }
}
