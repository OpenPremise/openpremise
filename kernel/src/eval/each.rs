//! O14 DECIDE_EACH, the decision for each group of a key, transcribing grammar/OpsEach.lean's `decideEach` and the
//! definitions it is made of: the groups (`groupsOf`), the first case that applies (`eachCase`), the answer for a group
//! (`answerOf`) and the one fact a row over its cap writes (`overCapFact`). Each function is pure and total over its
//! arguments. A row of the operator loads where it meets the load's rules of admit.rs.
//!
//! THE DECIDERS OF A ROW. Beside `rests_on`, the member an answer rests on (the first known member, in member order,
//! that meets the row), `deciders` gives every member of a group that is known and meets the row, in member order
//! (grammar/OpsEach.lean, `deciders`): the first of them is the one `rests_on` gives, and a member that is not known
//! is never one. Nothing here calls it: no answer and no case reads it, and `rests_on` and every answer are as before.
//! The run calls it with the firing row (`firing_row`) of each known answer of a row that ran (kernel/src/eval/run.rs).
//!
//! AN EXPECTED ROW THAT READ ITS RELATION WHOLE AND EMPTY. The run hands the rule ids of the rows of the operator
//! whose relation held no fact and was whole by its kind's own `empty` (kernel/src/eval/lookup.rs, `whole_empty`).
//! An expected entry of such a row reads no case: it is set aside, and the fold reads on over the answers it has; a
//! group with no member every agreeing entry of which is so is known with the no-case word. An entry of any other
//! row that no member matches is missing input, as before. `decide_each_over` transcribes grammar/OpsFoldPart.lean's
//! `decideEachE` (its cases `eachCaseE`), which is `decideEach` where no row read its relation whole and empty.

use super::gate;
use super::ops::{self, Tri};
use super::rows;
use super::types::*;
use super::values::{EVALUATOR, FIXED_SIX};
use super::words::NO_CASE;
use std::collections::{HashMap, HashSet};

/// The ways this operator's code refuses, each with its closed code and its one fixed line.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum EachWay {
    ExpectedNotLiteral,
    CapAbsent,
    IdTwice,
}

pub const EACH_WAYS: [EachWay; 3] = [EachWay::ExpectedNotLiteral, EachWay::CapAbsent, EachWay::IdTwice];

impl EachWay {
    pub fn code(self) -> &'static str {
        match self {
            EachWay::ExpectedNotLiteral => "each_expected_not_literal",
            EachWay::CapAbsent => "each_cap_absent",
            EachWay::IdTwice => "each_id_twice",
        }
    }

    pub fn text(self) -> &'static str {
        match self {
            EachWay::ExpectedNotLiteral => "an entry of the expected list stamps a field that is not a literal",
            EachWay::CapAbsent => "the row's cap is not an integer of at least 1",
            EachWay::IdTwice => "an answer's id is the id of a fact the run already holds",
        }
    }
}

/// firingRow: the first row of the table, in rule order, whose firing over the facts is not no.
pub(super) fn firing_row<'a>(facts: &[Fact], rows: &'a [PrecedenceRow]) -> Option<&'a PrecedenceRow> {
    rows.iter().find(|r| ops::fires(r, facts) != Tri::No)
}

/// isStampField: some entry of the expected list stamps the field.
fn is_stamp_field(expects: &[Expected], n: &str) -> bool {
    expects.iter().any(|e| e.stamp.iter().any(|(s, _)| s == n))
}

/// One group of the form (EachGroup).
#[derive(Clone, Debug, PartialEq, Eq)]
struct EachGroup {
    key: Vec<Capture>,
    stamp: Vec<(String, String)>,
    outer: Option<Fact>,
    members: Vec<Fact>,
}

/// valueKeys: the key's fields that are no stamp fields, in the key's order.
fn value_keys(keys: &[IdentityKey], expects: &[Expected]) -> Vec<IdentityKey> {
    keys.iter().filter(|ik| !is_stamp_field(expects, &ik.field.name)).cloned().collect()
}

/// stampKeys: the stamp fields the row keys on, in the key's order.
fn stamp_keys(keys: &[IdentityKey], expects: &[Expected]) -> Vec<String> {
    keys.iter().filter(|ik| is_stamp_field(expects, &ik.field.name)).map(|ik| ik.field.name.clone()).collect()
}

/// The second read of a fact's key fields.
fn key_v(keys: &[IdentityKey], f: &Fact) -> Vec<Option<String>> {
    keys.iter().map(|ik| ops::fact_get_v(f, &ik.field.name)).collect()
}

/// groupSetV with every duplicate kept: one group per distinct second-read key value, in first-occurrence order,
/// members in the relation's order, the key the captures of the group's first member.
///
/// ONE PASS, INDEXED BY KEY. Each distinct key value is mapped to its group's place the first time it is met, and
/// every fact is pushed onto its group's members as it is met, so a group's members stand in the relation's order and
/// the groups in first-occurrence order: exactly the groups the scan of every distinct value over the whole relation
/// gave (`group_set_v_scan`, kept under test), in time linear in the relation and not quadratic. The map is asked
/// and filled and never walked, so nothing of the output depends on its order.
fn group_set_v(relation: &Relation, keys: &[IdentityKey]) -> Vec<(Vec<Capture>, Vec<Fact>)> {
    let mut place: HashMap<Vec<Option<String>>, usize> = HashMap::new();
    let mut groups: Vec<Vec<Fact>> = Vec::new();
    for f in &relation.facts {
        let k = key_v(keys, f);
        match place.get(&k) {
            Some(&i) => groups[i].push(f.clone()),
            None => {
                place.insert(k, groups.len());
                groups.push(vec![f.clone()]);
            }
        }
    }
    groups
        .into_iter()
        .map(|ms| {
            let key: Vec<Capture> = keys.iter().map(|ik| ops::fact_capture(&ms[0], &ik.field)).collect();
            (key, ms)
        })
        .collect()
}

/// The scan `group_set_v` replaced: every distinct value in first-occurrence order, then each value's members by a
/// filter of the whole relation. Kept under test as the reference the indexed pass is held to.
#[cfg(test)]
fn group_set_v_scan(relation: &Relation, keys: &[IdentityKey]) -> Vec<(Vec<Capture>, Vec<Fact>)> {
    let mut firsts: Vec<Vec<Option<String>>> = Vec::new();
    for f in &relation.facts {
        let k = key_v(keys, f);
        if !firsts.contains(&k) {
            firsts.push(k);
        }
    }
    let mut out: Vec<(Vec<Capture>, Vec<Fact>)> = Vec::new();
    for v in &firsts {
        let ms: Vec<Fact> = relation.facts.iter().filter(|f| key_v(keys, f) == *v).cloned().collect();
        if let Some(rep) = ms.first() {
            let key: Vec<Capture> = keys.iter().map(|ik| ops::fact_capture(rep, &ik.field)).collect();
            out.push((key, ms));
        }
    }
    out
}

/// firstOccurrences: the distinct elements, in the order each first occurs.
fn first_occurrences(xs: Vec<Vec<String>>) -> Vec<Vec<String>> {
    let mut acc: Vec<Vec<String>> = Vec::new();
    for x in xs {
        if !acc.contains(&x) {
            acc.push(x);
        }
    }
    acc
}

/// Expected.tuple: an entry's literals on the given stamp fields, the empty string for a field it does not stamp.
fn tuple(e: &Expected, fields: &[String]) -> Vec<String> {
    fields
        .iter()
        .map(|s| e.stamp.iter().find(|(n, _)| n == s).map(|(_, l)| l.clone()).unwrap_or_default())
        .collect()
}

/// outerGroups: one group of the whole relation, even over no facts, where the key has no value field; else the
/// second-read grouping on those fields, each with its first member.
fn outer_groups(relation: &Relation, keys: &[IdentityKey], expects: &[Expected]) -> Vec<EachGroup> {
    let vk = value_keys(keys, expects);
    if vk.is_empty() {
        return vec![EachGroup { key: Vec::new(), stamp: Vec::new(), outer: None, members: relation.facts.clone() }];
    }
    group_set_v(relation, &vk)
        .into_iter()
        .map(|(key, ms)| EachGroup { key, stamp: Vec::new(), outer: ms.first().cloned(), members: ms })
        .collect()
}

/// innerGroups: within an outer group, one group for every value the expected stamps take on the keyed stamp fields.
fn inner_groups(fields: &[String], expects: &[Expected], o: &EachGroup) -> Vec<EachGroup> {
    let ts = first_occurrences(expects.iter().map(|e| tuple(e, fields)).collect());
    ts.into_iter()
        .map(|t| {
            let mut key: Vec<Capture> = o.key.clone();
            let mut stamp: Vec<(String, String)> = Vec::new();
            for (f, l) in fields.iter().zip(t.iter()) {
                key.push(Capture { field: Field { name: f.clone() }, value: l.clone(), presence: Presence::Present });
                stamp.push((f.clone(), l.clone()));
            }
            let members: Vec<Fact> = o
                .members
                .iter()
                .filter(|m| fields.iter().zip(t.iter()).all(|(f, l)| ops::fact_get_v(m, f).as_deref() == Some(l.as_str())))
                .cloned()
                .collect();
            EachGroup { key, stamp, outer: o.outer.clone(), members }
        })
        .collect()
}

/// groupsOf: the outer groups, each followed in place by its inner groups where the row keys on stamp fields.
fn groups_of(relation: &Relation, keys: &[IdentityKey], expects: &[Expected]) -> Vec<EachGroup> {
    let fs = stamp_keys(keys, expects);
    let outer = outer_groups(relation, keys, expects);
    if fs.is_empty() {
        outer
    } else {
        outer.iter().flat_map(|o| inner_groups(&fs, expects, o)).collect()
    }
}

/// EachGroup.nullKey: one of the key's captures is not present.
fn null_key(g: &EachGroup) -> bool {
    g.key.iter().any(|c| c.presence != Presence::Present)
}

/// Expected.agrees: on every keyed stamp field the entry's literal is the group's.
fn agrees(e: &Expected, g: &EachGroup) -> bool {
    g.stamp.iter().all(|(n, l)| e.stamp.iter().find(|(m, _)| m == n).map(|(_, x)| x) == Some(l))
}

/// Expected.matchedBy: the member's stamp fields equal the entry's, by the second read.
fn matched_by(e: &Expected, m: &Fact) -> bool {
    e.stamp.iter().all(|(n, l)| ops::fact_get_v(m, n).as_deref() == Some(l.as_str()))
}

/// firstUnmatched: the first entry, in order, that agrees with the group's key, whose row did not read its relation
/// whole and empty (`empty`, the rule ids of such rows), and that no member matches.
fn first_unmatched<'a>(expects: &'a [Expected], empty: &[String], g: &EachGroup) -> Option<&'a Expected> {
    expects.iter().find(|e| agrees(e, g) && !empty.contains(&e.rule_id) && !g.members.iter().any(|m| matched_by(e, m)))
}

/// noCase: the group holds no member, some entry agrees with its key, and every entry that agrees is of a row that
/// read its relation whole and empty.
fn no_case(expects: &[Expected], empty: &[String], g: &EachGroup) -> bool {
    let agreeing: Vec<&Expected> = expects.iter().filter(|e| agrees(e, g)).collect();
    g.members.is_empty() && !agreeing.is_empty() && agreeing.iter().all(|e| empty.contains(&e.rule_id))
}

/// restsOn: the first known member, in member order, that meets the row.
fn rests_on<'a>(row: &PrecedenceRow, members: &'a [Fact]) -> Option<&'a Fact> {
    members.iter().find(|m| m.status == Status::Known && ops::all_hold(&row.when, m) == Tri::Yes)
}

/// deciders: every known member, in member order, that meets the row (grammar/OpsEach.lean, `deciders`); the first
/// of them is the member `rests_on` gives, and a member that is not known is never one.
pub(super) fn deciders<'a>(row: &PrecedenceRow, members: &'a [Fact]) -> Vec<&'a Fact> {
    members.iter().filter(|m| m.status == Status::Known && ops::all_hold(&row.when, m) == Tri::Yes).collect()
}

/// Which of the five cases a group's answer is (EachCase).
#[derive(Clone, Debug, PartialEq, Eq)]
enum EachCase {
    NullKey,
    Missing(Expected),
    NoCase,
    Known(PrecedenceRow),
    NotKnown,
}

/// eachCase: a null key value; an agreeing entry, of a row that did not read its relation whole and empty, that no
/// member matches; no member, and every agreeing entry of a row that read its relation whole and empty (the no-case
/// word); the firing row met by a known member; otherwise.
fn each_case(table: &PrecedenceTable, expects: &[Expected], empty: &[String], g: &EachGroup) -> EachCase {
    if null_key(g) {
        return EachCase::NullKey;
    }
    if let Some(e) = first_unmatched(expects, empty, g) {
        return EachCase::Missing(e.clone());
    }
    if no_case(expects, empty, g) {
        return EachCase::NoCase;
    }
    match firing_row(&g.members, &table.rows) {
        Some(r) => match rests_on(r, &g.members) {
            Some(_) => EachCase::Known(r.clone()),
            None => EachCase::NotKnown,
        },
        None => EachCase::NotKnown,
    }
}

/// answerId: the rule id, a colon and a fixed letter, then the first member's id, or the stamp literals and the outer
/// group's first member's id.
fn answer_id(rule_id: &str, g: &EachGroup) -> String {
    match g.members.first() {
        Some(m) => format!("{rule_id}:m:{}", m.id),
        None => {
            let mut s = format!("{rule_id}:e");
            for (_, l) in &g.stamp {
                s.push(':');
                s.push_str(l);
            }
            if let Some(o) = &g.outer {
                s.push(':');
                s.push_str(&o.id);
            }
            s
        }
    }
}

/// copiedKeys: the key's value fields that are no reserved names.
fn copied_keys(keys: &[IdentityKey], expects: &[Expected]) -> Vec<String> {
    value_keys(keys, expects)
        .into_iter()
        .map(|ik| ik.field.name)
        .filter(|n| !FIXED_SIX.contains(&n.as_str()) && n != "evidence")
        .collect()
}

/// stampValues: each literal entry of the stamp with its literal.
fn stamp_values(stamp: &FieldMap) -> Vec<(String, FactValue)> {
    stamp.entries.iter().filter_map(|e| e.literal.as_ref().map(|l| (e.out.name.clone(), FactValue::Str(l.clone())))).collect()
}

/// EachCase.word and EachCase.note.
fn word(c: &EachCase) -> FactValue {
    match c {
        EachCase::Known(r) => r.reason_ref.clone().map(FactValue::Str).unwrap_or(FactValue::Null),
        EachCase::NoCase => FactValue::Str(NO_CASE.to_string()),
        _ => FactValue::Null,
    }
}

fn note(c: &EachCase) -> FactValue {
    match c {
        EachCase::Missing(e) => FactValue::Str(e.rule_id.clone()),
        _ => FactValue::Null,
    }
}

/// answerOf: the answer for one group, every field.
fn answer_of(row: &rows::Row, keys: &[IdentityKey], table: &PrecedenceTable, stamp: &FieldMap, expects: &[Expected], empty: &[String], g: &EachGroup) -> Fact {
    let c = each_case(table, expects, empty, g);
    let (status, reason) = match &c {
        EachCase::Known(_) | EachCase::NoCase => (Status::Known, None),
        EachCase::NullKey | EachCase::Missing(_) => (Status::Uncertain, Some(Reason::MissingInput)),
        EachCase::NotKnown => (Status::Uncertain, Some(gate::row_unknown(row))),
    };
    let mut values: Vec<(String, FactValue)> = copied_keys(keys, expects)
        .into_iter()
        .map(|n| {
            let v = g.outer.as_ref().and_then(|o| ops::fact_value(o, &n)).unwrap_or(FactValue::Null);
            (n, v)
        })
        .collect();
    values.extend(stamp_values(stamp));
    values.push(("word".to_string(), word(&c)));
    values.push(("missing".to_string(), note(&c)));
    Fact {
        id: answer_id(&row.rule_id, g),
        kind: row.emit.clone(),
        status,
        reason,
        certificate: None,
        evidence: g.members.iter().map(|m| NodeRef { id: m.id.clone() }).collect(),
        producer: EVALUATOR.to_string(),
        values,
    }
}

/// overCapFact: the one fact a row over its cap writes.
fn over_cap_fact(row: &rows::Row, keys: &[IdentityKey], stamp: &FieldMap, expects: &[Expected]) -> Fact {
    let mut values: Vec<(String, FactValue)> = copied_keys(keys, expects).into_iter().map(|n| (n, FactValue::Null)).collect();
    values.extend(stamp_values(stamp));
    values.push(("word".to_string(), FactValue::Null));
    values.push(("missing".to_string(), FactValue::Null));
    Fact {
        id: format!("{}:b", row.rule_id),
        kind: row.emit.clone(),
        status: Status::Uncertain,
        reason: Some(Reason::BoundExhausted),
        certificate: None,
        evidence: Vec::new(),
        producer: EVALUATOR.to_string(),
        values,
    }
}

/// decideEach, at the row that names it, where no row read its relation whole and empty.
pub fn decide_each(row: &rows::Row, relation: &Relation, keys: &[IdentityKey], table: &PrecedenceTable, stamp: &FieldMap, expects: &[Expected], cap: u64) -> Relation {
    decide_each_over(row, relation, keys, table, stamp, expects, &[], cap)
}

/// decideEach, at the row that names it, `empty` the rule ids of the rows the run read whole and empty: one answer for
/// each group, in the groups' order, where the groups are at most `cap`; else the one over-cap fact and nothing else.
pub fn decide_each_over(row: &rows::Row, relation: &Relation, keys: &[IdentityKey], table: &PrecedenceTable, stamp: &FieldMap, expects: &[Expected], empty: &[String], cap: u64) -> Relation {
    let gs = groups_of(relation, keys, expects);
    let facts: Vec<Fact> = if (gs.len() as u64) <= cap {
        gs.iter().map(|g| answer_of(row, keys, table, stamp, expects, empty, g)).collect()
    } else {
        vec![over_cap_fact(row, keys, stamp, expects)]
    };
    Relation { facts, order: relation.order }
}

/// The run's check after an O14 row: the first written id that is the id of another fact of the run, if any.
///
/// The ids held are a set: the run's ids before the row, then each written id put in after it is asked. Written fact
/// i is asked against exactly the ids of `before` and of written facts 0 to i-1, so the first id the set already
/// holds is the first the two scans found (`id_twice_scan`, kept under test), in time linear in the run.
pub fn id_twice(before: &[Fact], written: &[Fact]) -> Option<String> {
    let mut held: HashSet<&str> = before.iter().map(|g| g.id.as_str()).collect();
    for f in written {
        if !held.insert(f.id.as_str()) {
            return Some(f.id.clone());
        }
    }
    None
}

/// The two scans `id_twice` replaced, kept under test as its reference.
#[cfg(test)]
fn id_twice_scan(before: &[Fact], written: &[Fact]) -> Option<String> {
    for (i, f) in written.iter().enumerate() {
        if before.iter().any(|g| g.id == f.id) || written.iter().take(i).any(|g| g.id == f.id) {
            return Some(f.id.clone());
        }
    }
    None
}

/// Whether an O14 row's output is the one fact of a row over its cap: exactly one fact, its id the rule id, a colon
/// and `b` (overCapFact's id; an answer's id has `m` or `e` in that place).
pub fn over_cap(row: &rows::Row, written: &[Fact]) -> bool {
    written.len() == 1 && written.iter().all(|f| f.id == format!("{}:b", row.rule_id))
}

#[cfg(test)]
mod index_tests;
