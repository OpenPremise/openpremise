//! The `rfa-ctl` subcommand's document, schema rebuild.rfa-ctl-projection/v1, whose key skeleton and domains
//! oracle/projections/rfa_ctl.py fixes. One JSON object with five top-level keys (`complete`, `paths`, `python`,
//! `repo_paths`, `schema`) and, per parsed path, seven row families (`absence`, `decode`, `denies`, `dotted`,
//! `dynamic_reach`, `module_imports`, `runs`), every object's keys sorted, written by `json::ordered` with one closing
//! newline. Rows are in `Tree::walk` order from the module, which is `ast.walk` order.
//!
//! A ref is K2's: `Tree::refs` at the path the row is written under, so a tree two paths share is projected under each
//! path with that path's refs. The module context of a path's `decode` rows and of its `raw` answers is that path's
//! own (`dispatch::module_ctx_at`); `dispatch` keeps the context of the last path holding the tree
//! (`dispatch::module_ctx`), as the old dispatch builds it.
//!
//! Order: `view.trees`, the arenas and `module_imports` are ordered maps, and every set this file iterates into the
//! document is a `BTreeSet`. The hash maps and hash sets of the guard denial rule, of cfg.rs and of dispatch.rs are
//! read for bools and never iterated into the document, so their order cannot reach its bytes.

use super::absence_tests::{absence_condition_values, is_absence_test};
use super::cfg::{always_runs, inner_runs};
use super::dispatch::{denies_directly_guard, module_ctx_at};
use super::guard_denial::{authlib_decode, decode_key, denies_directly, last_binding_instance, stored_elsewhere, verifying_decode};
use super::lex::swallow_capable;
use super::{ModuleCtx, Py, Raised, dotted, dynamic_reach, module_imports};
use crate::json::{self, Value};
use crate::k2::tree::FUNCS;
use crate::k2::{Loaded, NodeId, PyDict, Tree};
use crate::k3::Stop;

const SCHEMA: &str = "rebuild.rfa-ctl-projection/v1";
const ROOT: NodeId = NodeId(0);
/// The node classes whose `test` the `absence` family reads.
const TESTED: [&str; 4] = ["If", "While", "IfExp", "Assert"];
/// The node classes of the `runs` family's second member.
const RUN_NODES: [&str; 2] = ["Call", "Assign"];

/// An object with its keys in sorted order.
fn obj(mut kv: Vec<(&str, Value)>) -> Value {
    kv.sort_by(|a, b| a.0.cmp(b.0));
    Value::Obj(kv.into_iter().map(|(k, v)| (k.to_string(), v)).collect())
}

fn text(s: &str) -> Value {
    Value::Str(s.to_string())
}

fn text_or_null(s: Option<String>) -> Value {
    match s {
        Some(s) => Value::Str(s),
        None => Value::Null,
    }
}

/// An answer of the rule: a bool, or the string naming the exception the old side raises there.
fn answer(p: Py<bool>) -> Value {
    match p {
        Ok(b) => Value::Bool(b),
        Err(Raised::Attribute) => text("AttributeError"),
    }
}

/// The node's ref from the path's refs, by its index; an index past the platform's or a node with no ref is a stop.
fn ref_of(refs: &[Value], n: NodeId) -> Result<Value, Stop> {
    let i = usize::try_from(n.0).map_err(|_| Stop::Outside("a node index wider than this platform's index"))?;
    match refs.get(i) {
        Some(r) => Ok(r.clone()),
        None => Err(Stop::Outside("a node with no ref in its tree")),
    }
}

/// `complete` for the document (x:1720): every `.py` path of `repo_paths` is a parsed path; true on an empty
/// `repo_paths`. `dispatch::module_ctx_at` makes the same test for each context; this one stands where no context
/// exists, when no path parsed.
fn document_complete(v: &Loaded) -> bool {
    v.repo_paths.iter().filter(|p| p.ends_with(".py")).all(|p| v.view.trees.contains(p))
}

/// One `decode` row: `call`, `recv`, `dotted_recv`, `decode_key`, `verifying`, `authlib`, and for a Name receiver
/// `last_binding_instance` and `stored_elsewhere`.
fn decode_row(
    t: &Tree,
    refs: &[Value],
    call: NodeId,
    recv: NodeId,
    imports: &PyDict<String, String>,
    ctx: &ModuleCtx,
) -> Result<Value, Stop> {
    let key = match decode_key(t, call) {
        Some(k) => ref_of(refs, k)?,
        None => Value::Null,
    };
    let mut row = vec![
        ("authlib", Value::Bool(authlib_decode(t, call, Some(ctx)))),
        ("call", ref_of(refs, call)?),
        ("decode_key", key),
        ("dotted_recv", text_or_null(dotted(t, recv, imports))),
        ("recv", ref_of(refs, recv)?),
        ("verifying", answer(verifying_decode(t, call, Some(ctx)))),
    ];
    if t.ty(recv) == "Name" {
        let name = t.str_of(recv, "id").ok_or(Stop::Outside("a Name without its id"))?;
        row.push(("last_binding_instance", Value::Bool(last_binding_instance(t, name, imports))));
        row.push(("stored_elsewhere", Value::Bool(stored_elsewhere(Some(ctx), name))));
    }
    Ok(obj(row))
}

/// The seven families of one parsed path, its tree read under that path.
fn path_rows(v: &Loaded, path: &str, t: &Tree) -> Result<Value, Stop> {
    let refs = t.refs(path);
    let imports = module_imports(t);
    let ctx = module_ctx_at(v, Some(path), Some(t));
    let mut dotted_rows = Vec::new();
    let mut decode = Vec::new();
    let mut denies = Vec::new();
    let mut runs = Vec::new();
    let mut absence = Vec::new();
    for n in t.walk(ROOT) {
        if t.is(n, &["Name", "Attribute"]) {
            dotted_rows.push(Value::Arr(vec![ref_of(&refs, n)?, text_or_null(dotted(t, n, &imports))]));
        }
        if t.ty(n) == "Call"
            && let Some(func) = t.node(n, "func")
            && t.ty(func) == "Attribute"
            && t.str_of(func, "attr") == Some("decode")
        {
            let recv = t.node(func, "value").ok_or(Stop::Outside("an Attribute without its value"))?;
            decode.push(decode_row(t, &refs, n, recv, &imports, &ctx)?);
        }
        if t.is(n, &FUNCS) {
            let f = ref_of(&refs, n)?;
            denies.push(obj(vec![
                ("dispatch", Value::Bool(denies_directly_guard(v, t, n))),
                ("fn", f.clone()),
                ("raw", answer(denies_directly(t, n, false, Some(&ctx)))),
                ("swallow_capable", Value::Bool(swallow_capable(t, n))),
            ]));
            for x in t.walk(n) {
                if t.is(x, &RUN_NODES) {
                    runs.push(obj(vec![
                        ("always", Value::Bool(always_runs(t, x, n, false))),
                        ("always_ncr", Value::Bool(always_runs(t, x, n, true))),
                        ("fn", f.clone()),
                        ("inner", Value::Bool(inner_runs(t, x, n))),
                        ("node", ref_of(&refs, x)?),
                    ]));
                }
            }
        }
        if t.is(n, &TESTED) {
            let test = t.node(n, "test").ok_or(Stop::Outside("a test-holding node without its test"))?;
            let values = match absence_condition_values(t, test)? {
                Some(set) => Value::Arr(set.into_iter().map(Value::Bool).collect()),
                None => Value::Null,
            };
            absence.push(obj(vec![
                ("is_absence", Value::Bool(is_absence_test(t, test))),
                ("node", ref_of(&refs, test)?),
                ("values", values),
            ]));
        }
    }
    let pairs = imports.iter().map(|(local, target)| Value::Arr(vec![text(local), text(target)])).collect();
    Ok(obj(vec![
        ("absence", Value::Arr(absence)),
        ("decode", Value::Arr(decode)),
        ("denies", Value::Arr(denies)),
        ("dotted", Value::Arr(dotted_rows)),
        ("dynamic_reach", Value::Bool(dynamic_reach(t))),
        ("module_imports", Value::Arr(pairs)),
        ("runs", Value::Arr(runs)),
    ]))
}

/// The document: one entry of `paths` per path of `view.trees`, its tree from the arenas.
pub fn build(v: &Loaded) -> Result<Value, Stop> {
    let mut paths: Vec<(String, Value)> = Vec::new();
    for (path, tid) in v.view.trees.iter() {
        let t = v.arenas.get(tid).ok_or(Stop::Outside("a parsed path without its tree"))?;
        paths.push((path.clone(), path_rows(v, path, t)?));
    }
    paths.sort_by(|a, b| a.0.cmp(&b.0));
    Ok(obj(vec![
        ("complete", Value::Bool(document_complete(v))),
        ("paths", Value::Obj(paths)),
        ("python", text(&v.python)),
        ("repo_paths", Value::Arr(v.repo_paths.iter().map(|p| text(p)).collect())),
        ("schema", text(SCHEMA)),
    ]))
}

/// The document's bytes: `json::ordered` over the sorted objects, and one closing newline.
pub fn write(doc: &Value) -> Vec<u8> {
    let mut out = json::ordered(doc);
    out.push(b'\n');
    out
}
