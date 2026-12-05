//! FA-058, the always-runs tests at 343cd51a: `_NOT_ALWAYS` (x:4240-4242), the statement-exit helper (x:4269-4280),
//! `_always_runs` (x:4283-4327) with `_owner` (x:4330-4337), and `_inner_runs` (x:4645-4709). The parents are
//! `_parents_in(fn)` (x:4257-4262): K2's `Tree::parent` with the walk stopped at `f`, and None for a node outside `f`.
//! `_owner(x, s, parents)` is K2's `queries::owned(s)`.

use std::collections::HashSet;

use crate::json::Value;
use crate::k2::queries::owned;
use crate::k2::tree::SCOPES;
use crate::k2::{NodeId, Tree};

/// x:4240-4242 `_NOT_ALWAYS` (Match and match_case exist in 3.14).
const NOT_ALWAYS: [&str; 18] = [
    "If", "IfExp", "BoolOp", "While", "For", "AsyncFor", "ExceptHandler", "Lambda", "FunctionDef", "AsyncFunctionDef",
    "ClassDef", "ListComp", "SetComp", "DictComp", "GeneratorExp", "Assert", "Match", "match_case",
];

/// `_parents_in(f).get(id(n))`: the parent of a node strictly inside `f`, else None.
fn parent_in(t: &Tree, n: NodeId, f: NodeId) -> Option<NodeId> {
    if n == f {
        return None;
    }
    let mut cur = t.parent(n);
    while let Some(c) = cur {
        if c == f {
            return t.parent(n);
        }
        cur = t.parent(c);
    }
    None
}

/// x:4265-4266 `_pos(node)`: (lineno, col_offset), 0 where absent.
fn pos(t: &Tree, n: NodeId) -> (i64, i64) {
    t.pos(n).map(|p| (p[0], p[1])).unwrap_or((0, 0))
}

fn owned_set(t: &Tree, s: NodeId) -> HashSet<NodeId> {
    owned(t, s).into_iter().collect()
}

/// The ancestors of `node` below `stop` (x:4314-4319, x:4695-4699).
fn holding(t: &Tree, node: NodeId, f: NodeId, stop: NodeId) -> HashSet<NodeId> {
    let mut out = HashSet::new();
    let mut c = parent_in(t, node, f);
    while let Some(x) = c {
        if x == stop {
            break;
        }
        out.insert(x);
        c = parent_in(t, x, f);
    }
    out
}

pub fn stmts_exit(t: &Tree, stmts: &[NodeId]) -> bool {
    let mut todo: Vec<NodeId> = stmts.to_vec();
    while let Some(n) = todo.pop() {
        if t.is(n, &SCOPES) {
            continue;
        }
        if t.is(n, &["Return", "Break", "Continue"]) {
            return true;
        }
        todo.extend(t.kids(n).iter().copied());
    }
    false
}

pub fn always_runs(t: &Tree, node: NodeId, f: NodeId, no_claims_returns: bool) -> bool {
    always_runs_in(t, node, f, f, no_claims_returns)
}

/// `_always_runs(node, fn, parents)` where `parents` is `_parents_in(outer)` and `fn` lies in `outer` (x:4693 passes
/// the inner function with the outer function's parents).
fn always_runs_in(t: &Tree, node: NodeId, f: NodeId, outer: NodeId, no_claims_returns: bool) -> bool {
    let mut cur = node;
    loop {
        let Some(p) = parent_in(t, cur, outer) else { break };
        if p == f {
            break;
        }
        let first = (t.is(p, &["If", "While", "IfExp"]) && t.node(p, "test") == Some(cur))
            || (t.ty(p) == "BoolOp" && t.list(p, "values").first() == Some(&cur));
        if t.is(p, &NOT_ALWAYS) && !first {
            return false;
        }
        if t.is(p, &["With", "AsyncWith"]) && t.list(p, "body").contains(&cur) {
            return false;
        }
        if t.is(p, &["Try", "TryStar"]) {
            let mut run = t.list(p, "body");
            run.extend(t.list(p, "orelse"));
            if run.contains(&cur) && stmts_exit(t, &t.list(p, "finalbody")) {
                return false;
            }
            if run.contains(&cur)
                && !t.list(p, "handlers").into_iter().all(|h| {
                    let body = t.list(h, "body");
                    body.iter().any(|&s| t.ty(s) == "Raise") && !stmts_exit(t, &body)
                })
            {
                return false;
            }
        }
        cur = p;
    }
    let here = pos(t, node);
    let held = if no_claims_returns { holding(t, node, outer, f) } else { HashSet::new() };
    let mine = owned_set(t, f);
    let exits = |s: NodeId| {
        if !no_claims_returns {
            return true;
        }
        let none = match t.node(s, "value") {
            None => true,
            Some(v) => t.ty(v) == "Constant" && matches!(t.scalar(v, "value"), Some(Value::Null)),
        };
        !held.contains(&s) && !none
    };
    !t.walk(f).into_iter().any(|s| t.ty(s) == "Return" && pos(t, s) < here && mine.contains(&s) && exits(s))
}

pub fn inner_runs(t: &Tree, node: NodeId, f: NodeId) -> bool {
    let mut inner = parent_in(t, node, f);
    while let Some(i) = inner {
        if i == f || t.is(i, &SCOPES) {
            break;
        }
        inner = parent_in(t, i, f);
    }
    let Some(inner) = inner else { return false };
    if !t.is(inner, &["FunctionDef", "AsyncFunctionDef", "Lambda"]) {
        return false;
    }
    let name: String = if t.ty(inner) == "Lambda" {
        let Some(p) = parent_in(t, inner, f) else { return false };
        let targets = t.list(p, "targets");
        if !(t.ty(p) == "Assign" && t.node(p, "value") == Some(inner) && targets.len() == 1 && t.ty(targets[0]) == "Name")
        {
            return false;
        }
        t.str_of(targets[0], "id").unwrap_or("").to_string()
    } else if !t.list(inner, "decorator_list").is_empty() {
        return false;
    } else {
        t.str_of(inner, "name").unwrap_or("").to_string()
    };
    let name = name.as_str();
    let mine = owned_set(t, f);
    // an inner function nested deeper is no binding of fn's
    if !mine.contains(&inner) {
        return false;
    }
    let mut binds = 0u32;
    for s in t.walk(f) {
        if t.is(s, &["Global", "Nonlocal"]) && t.strs(s, "names").contains(&name) {
            return false;
        }
        if !mine.contains(&s) {
            continue;
        }
        let hit = match t.ty(s) {
            "FunctionDef" | "AsyncFunctionDef" | "ClassDef" => s != f && t.str_of(s, "name") == Some(name),
            "Name" => t.str_of(s, "id") == Some(name) && t.ctx(s) != "Load",
            "arg" => t.str_of(s, "arg") == Some(name),
            "alias" => {
                let local = match t.str_of(s, "asname") {
                    Some(x) if !x.is_empty() => x,
                    _ => t.str_of(s, "name").unwrap_or("").split('.').next().unwrap_or(""),
                };
                local == name
            }
            "ExceptHandler" | "MatchAs" | "MatchStar" => t.str_of(s, "name") == Some(name),
            "MatchMapping" => t.str_of(s, "rest") == Some(name),
            _ => false,
        };
        binds += u32::from(hit);
    }
    if binds != 1 || !always_runs_in(t, node, inner, f, true) {
        return false;
    }
    let held = holding(t, node, f, inner);
    let theirs = owned_set(t, inner);
    let here = pos(t, node);
    if t.walk(inner).into_iter().any(|s| {
        t.ty(s) == "Return" && !held.contains(&s) && pos(t, s) < here && theirs.contains(&s)
    }) {
        return false;
    }
    if t.walk(inner).into_iter().any(|s| t.is(s, &["Yield", "YieldFrom"]) && theirs.contains(&s)) {
        return false;
    }
    let awaited = t.ty(inner) == "AsyncFunctionDef";
    t.walk(f).into_iter().any(|c| {
        t.ty(c) == "Call"
            && t.node(c, "func").is_some_and(|g| t.ty(g) == "Name" && t.str_of(g, "id") == Some(name))
            && (!awaited || parent_in(t, c, f).is_some_and(|p| t.ty(p) == "Await"))
            && mine.contains(&c)
            && always_runs(t, c, f, true)
    })
}
