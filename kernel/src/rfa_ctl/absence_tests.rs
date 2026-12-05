//! FA-059, the absence tests (x:4971-5034), pure functions of one test expression. `ast.dump` equality is K3's
//! `pyast::dump_eq`.

use std::collections::BTreeSet;

use crate::json::Value;
use crate::k2::{NodeId, Tree};
use crate::k3::pyast::dump_eq;
use crate::k3;

fn is_none_const(t: &Tree, n: NodeId) -> bool {
    t.ty(n) == "Constant" && matches!(t.scalar(n, "value"), Some(Value::Null))
}

pub fn is_absence_test(t: &Tree, test: NodeId) -> bool {
    match t.ty(test) {
        "Compare" => {
            let ops = t.list(test, "ops");
            let comps = t.list(test, "comparators");
            ops.len() == 1 && t.is(ops[0], &["Is", "Eq"]) && comps.first().is_some_and(|&c| is_none_const(t, c))
        }
        "UnaryOp" => {
            t.node(test, "op").is_some_and(|o| t.ty(o) == "Not")
                && t.node(test, "operand").is_some_and(|o| t.is(o, &["Name", "Attribute"]))
        }
        "BoolOp" => t.list(test, "values").into_iter().any(|v| is_absence_test(t, v)),
        _ => false,
    }
}

/// `ast.dump(a, include_attributes=False) == ast.dump(b, include_attributes=False)` through K3's dump (ctx included,
/// positions left out). K3's dump_eq stops only on a node class outside the 3.14.8 table or a constant outside the
/// snapshot's tags. No snapshot the snapshot tool writes holds either; a snapshot altered after the tool wrote it can,
/// and the stop is passed up.
fn same(t: &Tree, a: NodeId, b: NodeId) -> Result<bool, k3::Stop> {
    dump_eq(t, a, t, b)
}

/// A float's repr is zero.
fn zero_float(r: &str) -> bool {
    r.parse::<f64>().is_ok_and(|x| x == 0.0)
}

/// `bool(node.value)` for a Constant in node form.
fn truthy_const(v: Option<&Value>) -> bool {
    match v {
        None | Some(Value::Null) => false,
        Some(Value::Obj(m)) => match m.first() {
            Some((tag, Value::Str(r))) if tag == "_float" => !zero_float(r),
            Some((tag, Value::Str(r))) if tag == "_complex" => {
                // repr of a complex: "<imag>j" or "(<real><sign><imag>j)"
                let s = r.trim_start_matches('(').trim_end_matches(')').trim_end_matches('j');
                let split = s.char_indices().skip(1).filter(|&(i, c)| {
                    (c == '+' || c == '-') && !matches!(s.as_bytes()[i - 1], b'e' | b'E')
                });
                match split.last() {
                    Some((i, _)) if r.starts_with('(') => !(zero_float(&s[..i]) && zero_float(&s[i..])),
                    _ => !zero_float(s),
                }
            }
            Some((tag, Value::Str(h))) if tag == "_bytes" => !h.is_empty(),
            _ => true,
        },
        Some(v) => v.truthy(),
    }
}

/// x:4990-5000 `null_test(node)`: (subject, the test's truth when the subject is None).
fn null_test(t: &Tree, n: NodeId) -> Option<(NodeId, bool)> {
    if t.ty(n) != "Compare" {
        return None;
    }
    let ops = t.list(n, "ops");
    if ops.len() != 1 {
        return None;
    }
    let op = t.ty(ops[0]);
    if !matches!(op, "Is" | "Eq" | "IsNot" | "NotEq") {
        return None;
    }
    let positive = matches!(op, "Is" | "Eq");
    let comp = *t.list(n, "comparators").first()?;
    let left = t.node(n, "left")?;
    if is_none_const(t, comp) {
        return Some((left, positive));
    }
    if is_none_const(t, left) {
        return Some((comp, positive));
    }
    None
}

const UNKNOWN: [bool; 2] = [false, true];

fn values(t: &Tree, n: NodeId, subject: NodeId) -> Result<BTreeSet<bool>, k3::Stop> {
    if let Some((s, b)) = null_test(t, n) {
        return Ok(if same(t, s, subject)? { BTreeSet::from([b]) } else { BTreeSet::from(UNKNOWN) });
    }
    Ok(match t.ty(n) {
        "Name" | "Attribute" => {
            if same(t, n, subject)? {
                BTreeSet::from([false])
            } else {
                BTreeSet::from(UNKNOWN)
            }
        }
        "Constant" => BTreeSet::from([truthy_const(t.scalar(n, "value"))]),
        "UnaryOp" if t.node(n, "op").is_some_and(|o| t.ty(o) == "Not") => match t.node(n, "operand") {
            Some(o) => values(t, o, subject)?.into_iter().map(|v| !v).collect(),
            None => BTreeSet::from(UNKNOWN),
        },
        "BoolOp" => {
            let and = t.node(n, "op").is_some_and(|o| t.ty(o) == "And");
            let mut result = BTreeSet::from([and]);
            for child in t.list(n, "values") {
                let rights = values(t, child, subject)?;
                result = result
                    .iter()
                    .flat_map(|&l| rights.iter().map(move |&r| if and { l && r } else { l || r }))
                    .collect();
            }
            result
        }
        _ => BTreeSet::from(UNKNOWN),
    })
}

pub fn absence_condition_values(t: &Tree, test: NodeId) -> Result<Option<BTreeSet<bool>>, k3::Stop> {
    // the old set of dumps, held as one node per distinct dump
    let mut subjects: Vec<NodeId> = Vec::new();
    let mut add = |s: NodeId| -> Result<(), k3::Stop> {
        for &x in subjects.iter() {
            if same(t, x, s)? {
                return Ok(());
            }
        }
        subjects.push(s);
        Ok(())
    };
    for n in t.walk(test) {
        if let Some((s, _)) = null_test(t, n) {
            add(s)?;
        } else if t.ty(n) == "UnaryOp"
            && t.node(n, "op").is_some_and(|o| t.ty(o) == "Not")
            && let Some(o) = t.node(n, "operand").filter(|&o| t.is(o, &["Name", "Attribute"]))
        {
            add(o)?;
        }
    }
    if subjects.is_empty() {
        // a negated compound such as `not (a or b)` is no plain absence atom
        let negated_compound = t.ty(test) == "UnaryOp"
            && t.node(test, "op").is_some_and(|o| t.ty(o) == "Not")
            && t.node(test, "operand").is_some_and(|o| t.ty(o) == "BoolOp");
        return Ok(if negated_compound { Some(BTreeSet::from(UNKNOWN)) } else { None });
    }
    let mut out = BTreeSet::new();
    for s in subjects {
        out.extend(values(t, test, s)?);
    }
    Ok(Some(out))
}
