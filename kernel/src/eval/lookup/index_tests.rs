//! The indexed reads of the lookups held to the scans they replaced, over seeded documents: a gap's named fact
//! (`named_fact_in`, against `named_fact_scan`), the kind-wide gaps of every kind (`withholding_by_kind`, against
//! `withholding_scan`), the facts a lookup meets on each asker (`meet`, against `meet_scan`) and the read's check of
//! two facts of one identity (`identity_twice`, against `identity_twice_scan`). The documents draw ids and values from
//! small pools, so ids held twice, null and absent sides, the withheld text, gaps of every shape and keys of every
//! shape occur.

use super::*;
use crate::eval::kinds::Writer;
use crate::eval::seq::Seq;

fn operand(name: &str, ty: OperandType, sort: Sort) -> Operand {
    Operand {
        name: name.to_string(),
        ty,
        nullable: true,
        words: None,
        sort,
        copy_of: None,
        names: None,
        kind_operand: None,
        construct_kind_operand: None,
        construct_extent_operand: None,
        construct_ground_operand: None,
        work: Vec::new(),
    }
}

fn kind(id: &str, operands: Vec<Operand>, lookups: Vec<Member>) -> KindDecl {
    KindDecl { id: id.to_string(), lean: String::new(), writer: Writer::FactMaker, operands, listing: Listing::Source, lookups, empty: None }
}

fn member(name: &str, in_kind: &str, key: Vec<(Left, &str)>) -> Member {
    Member {
        name: name.to_string(),
        way: Way::Member,
        in_kind: in_kind.to_string(),
        key: key.into_iter().map(|(l, r)| (l, r.to_string())).collect(),
        some: "some".to_string(),
        none: "none".to_string(),
        whole: None,
    }
}

/// A gap kind: its construct operand names the withheld-kind and extent operands (and a ground, where given), and it
/// holds the reference operands named.
fn gap_kind(id: &str, ground: Option<&str>, refs: &[&str]) -> KindDecl {
    let mut construct = operand("construct", OperandType::String, Sort::Value);
    construct.construct_kind_operand = Some("withholds".to_string());
    construct.construct_extent_operand = Some("extent".to_string());
    construct.construct_ground_operand = ground.map(str::to_string);
    let mut ops = vec![construct, operand("withholds", OperandType::Kind, Sort::Value), operand("extent", OperandType::String, Sort::Value)];
    for r in refs {
        let mut o = operand(r, OperandType::Reference, Sort::Value);
        o.kind_operand = Some("withholds".to_string());
        ops.push(o);
    }
    kind(id, ops, Vec::new())
}

fn kinds() -> Vec<KindDecl> {
    let lit = |s: &str| Left::Literal(FactValue::Str(s.to_string()));
    let op = |s: &str| Left::Operand(s.to_string());
    vec![
        kind(
            "ix.in",
            vec![
                operand("a", OperandType::String, Sort::Identity),
                operand("b", OperandType::String, Sort::Identity),
                operand("c", OperandType::Integer, Sort::Value),
            ],
            Vec::new(),
        ),
        kind(
            "ix.ask",
            vec![operand("x", OperandType::String, Sort::Identity), operand("y", OperandType::String, Sort::Value)],
            vec![
                member("m0", "ix.in", Vec::new()),
                member("m1", "ix.in", vec![(op("x"), "a")]),
                member("m2", "ix.in", vec![(op("x"), "a"), (op("y"), "b")]),
                member("m3", "ix.in", vec![(lit("v1"), "a")]),
                member("m4", "ix.in", vec![(op("y"), "b"), (lit("<withheld: q>"), "a")]),
                member("m5", "ix.in", vec![(op("missing"), "a")]),
                member("m6", "ix.ask", vec![(op("x"), "x")]),
                member("m7", "ix.in", vec![(op("x"), "c"), (op("y"), "missing")]),
            ],
        ),
        gap_kind("ix.gap", None, &["named"]),
        gap_kind("ix.gap2", Some("base"), &["named", "base"]),
        gap_kind("ix.gap3", None, &["named", "other"]),
    ]
}

const KINDS_MET: [&str; 6] = ["ix.in", "ix.ask", "ix.gap", "ix.gap2", "ix.gap3", "ix.other"];

fn value(seq: &mut Seq) -> Option<FactValue> {
    match seq.below(9) {
        0 => None,
        1 => Some(FactValue::Null),
        2 => Some(FactValue::Str("<withheld: q>".to_string())),
        3 => Some(FactValue::Int("1".to_string())),
        4 => Some(FactValue::Bool(true)),
        _ => Some(FactValue::Str(seq.pick(&["v1", "v2", "v3"]).to_string())),
    }
}

/// A document of `n` facts whose ids are drawn from `ids` names, so some ids are held twice where `ids` is small.
fn document(seq: &mut Seq, all: &[KindDecl], n: usize, ids: usize) -> Vec<Fact> {
    let mut out: Vec<Fact> = Vec::new();
    for _ in 0..n {
        let k = seq.pick(&KINDS_MET).to_string();
        let mut values: Vec<(String, FactValue)> = Vec::new();
        if let Some(decl) = all.iter().find(|d| d.id == k) {
            for o in &decl.operands {
                let v = match o.name.as_str() {
                    "withholds" => match seq.below(6) {
                        0 => None,
                        1 => Some(FactValue::Null),
                        _ => Some(FactValue::Str(seq.pick(&["ix.in", "ix.ask", "ix.none"]).to_string())),
                    },
                    "extent" => match seq.below(5) {
                        0 => None,
                        1 => Some(FactValue::Str("file".to_string())),
                        _ => Some(FactValue::Str(FACT_EXTENT.to_string())),
                    },
                    "construct" => Some(FactValue::Str("c".to_string())),
                    "named" | "base" | "other" => match seq.below(6) {
                        0 => Some(FactValue::Null),
                        _ => Some(FactValue::Str(format!("i{}", seq.below(ids)))),
                    },
                    _ => value(seq),
                };
                if let Some(v) = v {
                    values.push((o.name.clone(), v));
                }
            }
        }
        out.push(Fact {
            id: format!("i{}", seq.below(ids)),
            kind: k,
            status: *seq.pick(&[Status::Known, Status::Known, Status::Uncertain, Status::Absent]),
            reason: None,
            certificate: None,
            evidence: Vec::new(),
            producer: "plant".to_string(),
            values,
        });
    }
    // half the gaps that name a fact are pointed at a fact of the document, withholding that fact's kind, so a named
    // fact of a safe shape is met as often as the shapes that are kind-wide
    for i in 0..out.len() {
        if out[i].kind.starts_with("ix.gap") && seq.below(2) == 0 {
            let t = seq.below(out.len());
            let (id, k) = (out[t].id.clone(), out[t].kind.clone());
            for (name, v) in out[i].values.iter_mut() {
                match name.as_str() {
                    "named" => *v = FactValue::Str(id.clone()),
                    "withholds" => *v = FactValue::Str(k.clone()),
                    "extent" => *v = FactValue::Str(FACT_EXTENT.to_string()),
                    _ => {}
                }
            }
        }
    }
    out
}

/// A seeded document's size and id pool: most rounds small, some large; the pool at most the size, so ids repeat.
fn shape(seq: &mut Seq, round: usize) -> (usize, usize) {
    let n = 1 + seq.below(if round % 8 == 0 { 160 } else { 30 });
    (n, 1 + seq.below(2 * n))
}

#[test]
fn the_indexed_named_fact_and_kind_wide_gaps_are_the_scans() {
    let decls = kinds();
    let all: Vec<&KindDecl> = decls.iter().collect();
    let mut seq = Seq(0x4c4b_0001);
    let (mut named, mut wide) = (0usize, 0usize);
    for round in 0..1500 {
        let (n, ids) = shape(&mut seq, round);
        let facts = document(&mut seq, &decls, n, ids);
        let index = Ids::of(&facts);
        for g in &facts {
            let got = named_fact_in(&all, g, &facts, &index);
            assert_eq!(got, named_fact_scan(&all, g, &facts), "round {round}, gap {}", g.id);
            if got.is_some() {
                named += 1;
            }
        }
        let by_kind = withholding_by_kind(&all, &facts);
        for k in ["ix.in", "ix.ask", "ix.none", "ix.gap", "ix.gap2", "ix.gap3", "ix.other"] {
            let got = by_kind.get(k).cloned().unwrap_or_default();
            assert_eq!(got, withholding_scan(&all, k, &facts), "round {round}, kind {k}");
            wide += got.len();
        }
        for (k, got) in &by_kind {
            assert_eq!(*got, withholding_scan(&all, k, &facts), "round {round}, kind {k}");
        }
    }
    assert!(named > 300 && wide > 300, "both a named fact and a kind-wide gap must be met: {named} named, {wide} wide");
}

#[test]
fn the_indexed_meet_is_the_scan_for_every_lookup_and_asker() {
    let decls = kinds();
    let all: Vec<&KindDecl> = decls.iter().collect();
    let ask = decls.iter().find(|k| k.id == "ix.ask").unwrap();
    let mut seq = Seq(0x4c4b_0002);
    let (mut agree, mut may) = (0usize, 0usize);
    for round in 0..1500 {
        let (n, ids) = shape(&mut seq, round);
        let facts = document(&mut seq, &decls, n, ids);
        let mut read = Read::new(&all, &facts);
        for f in &facts {
            for (at, m) in ask.lookups.iter().enumerate() {
                let got = meet(&mut read, ("ix.ask", at), f, m);
                let want = meet_scan(&all, f, m, &facts);
                assert_eq!((&got.agree, &got.may, &got.gaps), (&want.agree, &want.may, &want.gaps), "round {round}, asker {}, {}", f.id, m.name);
                agree += got.agree.len();
                may += got.may.len();
            }
        }
    }
    assert!(agree > 1000 && may > 1000, "both agreeing and possible facts must be met: {agree} agree, {may} may");
}

#[test]
fn the_indexed_identity_check_is_the_scan() {
    let decls = kinds();
    let all: Vec<&KindDecl> = decls.iter().collect();
    let mut seq = Seq(0x4c4b_0003);
    let (mut found, mut none) = (0usize, 0usize);
    for round in 0..4000 {
        let (n, ids) = shape(&mut seq, round);
        let facts = document(&mut seq, &decls, n, ids);
        let got = identity_twice(&all, &facts);
        assert_eq!(got, identity_twice_scan(&all, &facts), "round {round}");
        if got.is_some() { found += 1 } else { none += 1 }
    }
    assert!(found > 300 && none > 300, "both answers must be met: {found} found, {none} none");
}
