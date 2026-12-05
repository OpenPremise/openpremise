//! The indexed reads of O14 held to the scans they replaced, over seeded inputs: the grouping (`group_set_v`, against
//! `group_set_v_scan`) and the run's check of an id held twice (`id_twice`, against `id_twice_scan`). Each input is
//! drawn from small pools of ids and values, so groups of many members, keys that are null or absent, fixed fields
//! and ids written twice all occur.

use super::*;
use crate::eval::seq::Seq;

const VALUES: [Option<FactValue>; 7] = [
    None,
    Some(FactValue::Null),
    Some(FactValue::Bool(true)),
    Some(FactValue::Bool(false)),
    Some(FactValue::Str(String::new())),
    Some(FactValue::Int(String::new())),
    Some(FactValue::Str(String::new())),
];

fn value(seq: &mut Seq) -> Option<FactValue> {
    match seq.pick(&VALUES) {
        Some(FactValue::Str(_)) => Some(FactValue::Str(seq.pick(&["a", "b", "c", "<withheld>"]).to_string())),
        Some(FactValue::Int(_)) => Some(FactValue::Int(seq.pick(&["0", "1", "2"]).to_string())),
        v => v.clone(),
    }
}

/// A fact of the pools: an id of eight, one of two kinds, any status, the fixed fields set or not, and two value
/// fields, each absent, null or one of a few values.
pub(super) fn fact(seq: &mut Seq) -> Fact {
    let mut values: Vec<(String, FactValue)> = Vec::new();
    for name in ["g", "h"] {
        if let Some(v) = value(seq) {
            values.push((name.to_string(), v));
        }
    }
    Fact {
        id: format!("f{}", seq.below(8)),
        kind: seq.pick(&["k.a", "k.b"]).to_string(),
        status: *seq.pick(&[Status::Known, Status::Known, Status::Uncertain, Status::Absent]),
        reason: *seq.pick(&[None, None, Some(Reason::Unread), Some(Reason::Ambiguous)]),
        certificate: seq.pick(&[None, Some("c1"), Some("c2")]).map(str::to_string),
        evidence: (0..seq.below(3)).map(|i| NodeRef { id: format!("e{i}") }).collect(),
        producer: seq.pick(&["p1", "p2"]).to_string(),
        values,
    }
}

fn keys(seq: &mut Seq) -> Vec<IdentityKey> {
    let names = ["g", "h", "id", "kind", "status", "reason", "certificate", "producer", "missing"];
    (0..seq.below(4))
        .map(|_| IdentityKey {
            field: Field { name: seq.pick(&names).to_string() },
            key_type: *seq.pick(&[KeyType::Str, KeyType::Identity, KeyType::Locator]),
        })
        .collect()
}

#[test]
fn the_indexed_grouping_is_the_scan() {
    let mut seq = Seq(0x4f31_0014);
    let mut groups_met = 0usize;
    for round in 0..4000 {
        let n = seq.below(if round % 10 == 0 { 300 } else { 40 });
        let relation = Relation { facts: (0..n).map(|_| fact(&mut seq)).collect(), order: RelOrder::Source };
        let k = keys(&mut seq);
        let got = group_set_v(&relation, &k);
        assert_eq!(got, group_set_v_scan(&relation, &k), "round {round}");
        groups_met += got.len();
    }
    assert!(groups_met > 10_000, "the pools made too few groups to hold the grouping to the scan: {groups_met}");
}

#[test]
fn the_indexed_check_of_an_id_held_twice_is_the_scan() {
    let mut seq = Seq(0x4f31_1d7e);
    let (mut found, mut none) = (0usize, 0usize);
    for round in 0..4000 {
        let before: Vec<Fact> = (0..seq.below(12)).map(|_| fact(&mut seq)).collect();
        let written: Vec<Fact> = (0..seq.below(12)).map(|_| fact(&mut seq)).collect();
        let got = id_twice(&before, &written);
        assert_eq!(got, id_twice_scan(&before, &written), "round {round}");
        if got.is_some() { found += 1 } else { none += 1 }
    }
    assert!(found > 100 && none > 100, "both answers must be met: {found} found, {none} none");
}
