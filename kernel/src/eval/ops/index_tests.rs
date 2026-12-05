//! The indexed operators held to the scans they replaced, over seeded inputs: O04's order (`sort_by_key`, against the
//! insertion sort), O05's groups under both duplicate policies (`group_set`, against `group_set_scan`) and O11's
//! anti-join (`closed_anti_join`, against `closed_anti_join_scan`). The inputs draw ids from a small pool, so ties,
//! ids written twice and hits of every status occur.

use super::*;
use crate::eval::seq::Seq;

fn fact(seq: &mut Seq) -> Fact {
    let mut values: Vec<(String, FactValue)> = Vec::new();
    if seq.below(2) == 0 {
        values.push(("g".to_string(), FactValue::Str(seq.pick(&["a", "b"]).to_string())));
    }
    Fact {
        id: format!("f{}", seq.below(6)),
        kind: seq.pick(&["k.a", "k.b", "k.c"]).to_string(),
        status: *seq.pick(&[Status::Known, Status::Uncertain, Status::Absent]),
        reason: *seq.pick(&[None, Some(Reason::Unread), Some(Reason::Ambiguous)]),
        certificate: seq.pick(&[None, Some("f1"), Some("f2"), Some("c")]).map(str::to_string),
        evidence: (0..seq.below(3)).map(|i| NodeRef { id: format!("e{}", seq.below(4) + i) }).collect(),
        producer: seq.pick(&["f1", "f3", "p"]).to_string(),
        values,
    }
}

fn relation(seq: &mut Seq, most: usize) -> Relation {
    let n = seq.below(most);
    Relation { facts: (0..n).map(|_| fact(seq)).collect(), order: *seq.pick(&[RelOrder::Source, RelOrder::Unordered]) }
}

const NAMES: [&str; 8] = ["id", "kind", "status", "reason", "certificate", "producer", "g", "missing"];

fn key(seq: &mut Seq) -> IdentityKey {
    IdentityKey {
        field: Field { name: seq.pick(&NAMES).to_string() },
        key_type: *seq.pick(&[KeyType::Str, KeyType::Int, KeyType::Identity, KeyType::Locator]),
    }
}

#[test]
fn the_stable_sort_is_the_insertion_sort() {
    let mut seq = Seq(0x4f30_0004);
    for round in 0..3000 {
        let r = relation(&mut seq, 60);
        let k = KeyTuple { fields: (0..seq.below(4)).map(|_| Field { name: seq.pick(&NAMES).to_string() }).collect() };
        assert_eq!(sort_by_key(&k, &r.facts), sort_by_key_insertion(&k, &r.facts), "round {round}");
    }
}

#[test]
fn the_indexed_groups_are_the_scan_under_both_policies() {
    let mut seq = Seq(0x4f30_0005);
    for round in 0..3000 {
        let r = relation(&mut seq, 60);
        let k: Vec<IdentityKey> = (0..seq.below(4)).map(|_| key(&mut seq)).collect();
        for policy in [DuplicateKind::KeepAll, DuplicateKind::CollapseKeepFirst] {
            let d = DuplicatePolicy { policy };
            assert_eq!(group_set(&r, &k, &d), group_set_scan(&r, &k, &d), "round {round}");
        }
        assert_eq!(collapse_keep_first(&r.facts), collapse_keep_first_scan(&r.facts), "round {round}");
    }
}

#[test]
fn the_indexed_anti_join_is_the_scan() {
    let mut seq = Seq(0x4f30_0011);
    let cert = Certificate {
        id: "cert".to_string(),
        producer: "closure".to_string(),
        options_ref: "o".to_string(),
        snapshot: "s".to_string(),
        domain: DomainRef { id: "d".to_string() },
        caps: Vec::new(),
    };
    let (mut kept, mut dropped) = (0usize, 0usize);
    for round in 0..3000 {
        let r = relation(&mut seq, 40);
        let p = JoinPredicate { left: key(&mut seq), right: key(&mut seq) };
        let got = closed_anti_join(&r, &cert, &p);
        assert_eq!(got, closed_anti_join_scan(&r, &cert, &p), "round {round}");
        kept += got.facts.len();
        dropped += r.facts.len() - got.facts.len();
    }
    assert!(kept > 1000 && dropped > 1000, "both a kept and a dropped candidate must be met: {kept} kept, {dropped} dropped");
}
