//! The tree arena: one snapshot tree (tools/py_ast_snapshot.py's node form) flattened into nodes numbered in ast.walk
//! order, with each node's children in `_fields` order (ast.iter_child_nodes), its field slots, its positions and the
//! skeleton of its ref (oracle/projections/k2.py refs()).

use std::collections::{HashMap, VecDeque};

use super::{NodeId, TreeId};
use crate::json::Value;
use crate::k1::Fail;

/// A node's ref as the projection names it (k2.py's refs()). Singleton nodes (contexts and operators) have none.
#[derive(Clone, Debug, PartialEq, Eq, Hash)]
pub enum NodeRef {
    /// `[path, type, lineno, col_offset, end_lineno, end_col_offset, k]`, where k counts the same type and position
    /// within the path, in ast.walk order.
    Positioned { path: String, ty: String, pos: [i64; 4], k: u32 },
    /// `[parent_ref, field, index]` for the classes with no position (arguments, comprehension, withitem,
    /// match_case), assigned by a depth-first walk over `_fields` in order. Index is the raw list position, or 0 for a
    /// field that is not a list.
    Positionless { parent: Box<NodeRef>, field: String, index: u32 },
    /// `[path, "Module"]`.
    Module { path: String },
}

/// One parsed tree, read from K1's artifact: the snapshot's node form flattened into an arena in ast.walk order.
pub struct Tree {
    pub id: TreeId,
    /// The node form of each node, by NodeId.
    pub nodes: Vec<Value>,
    /// Each node's children in `_fields` order (ast.iter_child_nodes), by NodeId.
    pub children: Vec<Vec<NodeId>>,
    /// Whether each node is a singleton (a context or an operator), by NodeId.
    pub singleton: Vec<bool>,
    /// Each node's class, field slots, positions, parent and ref skeleton, by NodeId. `nodes` holds each node's own
    /// fields only: a child node's slot there is null, and the child is reached through these slots.
    extra: Extra,
}

pub(super) const POSITIONS: [&str; 4] = ["lineno", "col_offset", "end_lineno", "end_col_offset"];

/// The function, definition and scope classes the old core tests with isinstance.
pub(crate) const FUNCS: [&str; 2] = ["FunctionDef", "AsyncFunctionDef"];
pub(crate) const DEFS: [&str; 3] = ["FunctionDef", "AsyncFunctionDef", "ClassDef"];
pub(crate) const SCOPES: [&str; 4] = ["FunctionDef", "AsyncFunctionDef", "ClassDef", "Lambda"];

/// The instances of expr_context, boolop, operator, unaryop and cmpop the 3.14 parser produces.
const SINGLETONS: [&str; 32] = [
    "Load", "Store", "Del", "And", "Or", "Add", "Sub", "Mult", "MatMult", "Div", "Mod", "Pow", "LShift", "RShift",
    "BitOr", "BitXor", "BitAnd", "FloorDiv", "Invert", "Not", "UAdd", "USub", "Eq", "NotEq", "Lt", "LtE", "Gt", "GtE",
    "Is", "IsNot", "In", "NotIn",
];

/// The ast.stmt classes of 3.14.
const STMTS: [&str; 28] = [
    "FunctionDef", "AsyncFunctionDef", "ClassDef", "Return", "Delete", "Assign", "TypeAlias", "AugAssign", "AnnAssign",
    "For", "AsyncFor", "While", "If", "With", "AsyncWith", "Match", "Raise", "Try", "TryStar", "Assert", "Import",
    "ImportFrom", "Global", "Nonlocal", "Expr", "Pass", "Break", "Continue",
];

/// One field of a node: a child node, a list (each item a child node or not), or a plain value.
pub(super) enum Slot {
    Node(NodeId),
    List(Vec<Option<NodeId>>),
    Scalar,
}

/// How a node's ref is formed: the Module, a positioned node with its ordinal, a positionless node under its parent, or
/// a singleton with no ref.
pub(super) enum Skeleton {
    Module,
    Positioned { k: u32 },
    Positionless { parent: NodeId, field: String, index: u32 },
    Singleton,
}

/// Per-node facts kept beside the frozen arena fields.
pub(super) struct Extra {
    pub ty: Vec<String>,
    pub fields: Vec<Vec<(String, Slot)>>,
    pub pos: Vec<Option<[i64; 4]>>,
    pub parent: Vec<Option<NodeId>>,
    pub skeleton: Vec<Skeleton>,
}

fn bad(reason: &str) -> Fail {
    Fail(format!("k2: snapshot: {reason}"))
}

/// A path or a class as the walk's lines write it: the declaration check's `cut` (64 bytes at a character boundary),
/// then json.rs's ASCII JSON text of that string (the short escapes, every other character outside 0x20..=0x7e as
/// `\uXXXX`, so no line feed, carriage return, C1 control, U+2028 or U+2029 is written raw), then ` (first 64 bytes)`
/// where it cut. At most 2 + 6 * 64 + 17 = 403 bytes: a byte below 0x20 or 0x7f is written in six, any other character
/// in at most three a byte. The JSON text is ASCII, so the lossy turn into a String changes no byte and cannot fail.
fn shown(text: &str) -> String {
    let (kept, was_cut) = crate::declaration::cut(text);
    let mut out = String::from_utf8_lossy(&crate::json::py_dumps_sorted(&Value::Str(kept))).into_owned();
    if was_cut {
        out.push_str(" (first 64 bytes)");
    }
    out
}

fn int(v: &Value) -> Result<i64, Fail> {
    match v {
        Value::Int(s) => s.parse::<i64>().map_err(|_| bad("a position out of range")),
        _ => Err(bad("a position that is not an integer")),
    }
}

/// Build the arena from a Module in node form. Children are numbered as they are queued, so the numbering is ast.walk's
/// breadth-first order. Where the snapshot schema table is handed (`held`: the file's path in the snapshot and the
/// table, schema.rs), each node, once its own entries are read (so a position that is present and no integer ends on
/// `int`'s standing line first), is refused where the table does not name its class, or where the table marks its
/// class `positions: true` and it lacks any of the four fields, the first missing in POSITIONS' order named; a class
/// marked false is read as with no table. With none handed nothing is tested. Each of the two lines writes the path,
/// and the second the class, as `shown` gives them, so a line is one line of printable ASCII whatever the snapshot
/// holds. A limit: only a node is checked, and an object with a `_type` inside a list within a list, or inside an
/// object with none, is never made a node here, so it is not checked; its value stays in the parent's kept fields,
/// which every reader reads as a value, never as a node (by a reading of this file's accessors, k3/pyast.rs, rfa_ctl,
/// pysyn and k2's identity.rs, queries.rs and view.rs). The caller (artifact.rs) walks the trees in the reverse of
/// their path order and stops at the first refusal, so where two files fault the line names the later path in that
/// order; a tree two paths share is walked once, under the later path.
pub(super) fn build(id: TreeId, root: Value, held: Option<(&str, &super::schema::Schema)>) -> Result<Tree, Fail> {
    if root.get("_type").and_then(Value::as_str) != Some("Module") {
        return Err(bad("a tree that is not a Module"));
    }
    let mut nodes = Vec::new();
    let mut children = Vec::new();
    let mut singleton = Vec::new();
    let mut ex = Extra { ty: Vec::new(), fields: Vec::new(), pos: Vec::new(), parent: vec![None], skeleton: Vec::new() };
    // (field, index) of each node under its parent, by NodeId
    let mut slot_of: Vec<(String, u32)> = vec![(String::new(), 0)];
    let mut queue: VecDeque<Value> = VecDeque::new();
    queue.push_back(root);
    let mut next: u32 = 1;
    while let Some(v) = queue.pop_front() {
        let me = NodeId(nodes.len() as u32);
        let entries = match v {
            Value::Obj(m) => m,
            _ => return Err(bad("a node that is not an object")),
        };
        let mut shallow = Vec::with_capacity(entries.len());
        let mut fields = Vec::new();
        let mut kids = Vec::new();
        let mut ty = String::new();
        let mut pos: [Option<i64>; 4] = [None; 4];
        let mut push = |x: Value, field: &str, index: u32, queue: &mut VecDeque<Value>| -> NodeId {
            let c = NodeId(next);
            next += 1;
            queue.push_back(x);
            ex.parent.push(Some(me));
            slot_of.push((field.to_string(), index));
            c
        };
        for (k, x) in entries {
            if k == "_type" {
                ty = x.as_str().ok_or_else(|| bad("a _type that is not a string"))?.to_string();
                shallow.push((k, x));
                continue;
            }
            if let Some(i) = POSITIONS.iter().position(|p| *p == k) {
                pos[i] = Some(int(&x)?);
                shallow.push((k, x));
                continue;
            }
            match x {
                x if x.is_node() => {
                    let c = push(x, &k, 0, &mut queue);
                    kids.push(c);
                    fields.push((k.clone(), Slot::Node(c)));
                    shallow.push((k, Value::Null));
                }
                Value::Arr(items) => {
                    let mut ids = Vec::with_capacity(items.len());
                    let mut kept = Vec::with_capacity(items.len());
                    for (i, it) in items.into_iter().enumerate() {
                        if it.is_node() {
                            let c = push(it, &k, i as u32, &mut queue);
                            kids.push(c);
                            ids.push(Some(c));
                            kept.push(Value::Null);
                        } else {
                            ids.push(None);
                            kept.push(it);
                        }
                    }
                    fields.push((k.clone(), Slot::List(ids)));
                    shallow.push((k, Value::Arr(kept)));
                }
                other => {
                    fields.push((k.clone(), Slot::Scalar));
                    shallow.push((k, other));
                }
            }
        }
        if let Some((path, schema)) = held {
            match schema.positions(&ty) {
                None => {
                    let (path, ty) = (shown(path), shown(&ty));
                    return Err(bad(&format!("{path}: node {} of a class the schema does not name: {ty}", me.0)));
                }
                Some(true) => {
                    if let Some(i) = pos.iter().position(Option::is_none) {
                        let path = shown(path);
                        return Err(bad(&format!("{path}: node {} of class {ty} lacks {}", me.0, POSITIONS[i])));
                    }
                }
                Some(false) => {}
            }
        }
        let positioned = match pos {
            [Some(a), Some(b), Some(c), Some(d)] => Some([a, b, c, d]),
            _ => None,
        };
        singleton.push(SINGLETONS.contains(&ty.as_str()));
        ex.ty.push(ty);
        ex.fields.push(fields);
        ex.pos.push(positioned);
        children.push(kids);
        nodes.push(Value::Obj(shallow));
    }
    // refs(): the Module, then the positioned nodes counted per (type, positions) in ast.walk order, then every other
    // non-singleton under its parent
    let mut count: HashMap<(String, [i64; 4]), u32> = HashMap::new();
    for i in 0..nodes.len() {
        let sk = if i == 0 {
            Skeleton::Module
        } else if singleton[i] {
            Skeleton::Singleton
        } else if let Some(p) = ex.pos[i] {
            let c = count.entry((ex.ty[i].clone(), p)).and_modify(|c| *c += 1).or_insert(0);
            Skeleton::Positioned { k: *c }
        } else {
            let (field, index) = std::mem::take(&mut slot_of[i]);
            Skeleton::Positionless { parent: ex.parent[i].expect("a child has a parent"), field, index }
        };
        ex.skeleton.push(sk);
    }
    Ok(Tree { id, nodes, children, singleton, extra: ex })
}

pub(super) fn is_stmt(ty: &str) -> bool {
    STMTS.contains(&ty)
}

impl Tree {
    pub(super) fn len(&self) -> usize {
        self.nodes.len()
    }

    pub(crate) fn ty(&self, n: NodeId) -> &str {
        &self.extra.ty[n.0 as usize]
    }

    pub(crate) fn is(&self, n: NodeId, tys: &[&str]) -> bool {
        tys.contains(&self.ty(n))
    }

    pub(crate) fn parent(&self, n: NodeId) -> Option<NodeId> {
        self.extra.parent[n.0 as usize]
    }

    fn slot(&self, n: NodeId, f: &str) -> Option<&Slot> {
        self.extra.fields[n.0 as usize].iter().find(|(k, _)| k == f).map(|(_, s)| s)
    }

    /// The child node at a field (None when the field holds no node).
    pub(crate) fn node(&self, n: NodeId, f: &str) -> Option<NodeId> {
        match self.slot(n, f) {
            Some(Slot::Node(c)) => Some(*c),
            _ => None,
        }
    }

    /// The child nodes of a list field, in order, non-node items (None holes) skipped.
    pub(crate) fn list(&self, n: NodeId, f: &str) -> Vec<NodeId> {
        match self.slot(n, f) {
            Some(Slot::List(items)) => items.iter().flatten().copied().collect(),
            _ => Vec::new(),
        }
    }

    /// For K3 and CTL: a list field's items as stored, a non-node item (a None hole in kw_defaults or Dict.keys) kept
    /// as None, so lists can be zipped by position.
    #[allow(dead_code)]
    pub(crate) fn list_holes(&self, n: NodeId, f: &str) -> Vec<Option<NodeId>> {
        match self.slot(n, f) {
            Some(Slot::List(items)) => items.clone(),
            _ => Vec::new(),
        }
    }

    /// A plain field's value.
    pub(crate) fn scalar(&self, n: NodeId, f: &str) -> Option<&Value> {
        self.nodes[n.0 as usize].get(f)
    }

    /// A field holding a string (None for a null or another value).
    pub(crate) fn str_of(&self, n: NodeId, f: &str) -> Option<&str> {
        self.scalar(n, f).and_then(Value::as_str)
    }

    /// The strings of a list field (Global.names).
    pub(crate) fn strs(&self, n: NodeId, f: &str) -> Vec<&str> {
        match self.scalar(n, f) {
            Some(Value::Arr(a)) => a.iter().filter_map(Value::as_str).collect(),
            _ => Vec::new(),
        }
    }

    /// A Name's ctx class.
    pub(crate) fn ctx(&self, n: NodeId) -> &str {
        self.node(n, "ctx").map(|c| self.ty(c)).unwrap_or("")
    }

    pub(crate) fn line(&self, n: NodeId) -> i64 {
        self.extra.pos[n.0 as usize].map(|p| p[0]).unwrap_or(0)
    }

    /// For K3 and CTL: the node's (lineno, col_offset, end_lineno, end_col_offset), None for a positionless node.
    pub(crate) fn pos(&self, n: NodeId) -> Option<[i64; 4]> {
        self.extra.pos[n.0 as usize]
    }

    /// ast.walk(n): breadth first, n first, singletons included.
    pub(crate) fn walk(&self, n: NodeId) -> Vec<NodeId> {
        if n.0 == 0 {
            return (0..self.len() as u32).map(NodeId).collect();
        }
        let mut out = Vec::new();
        let mut q = VecDeque::from([n]);
        while let Some(x) = q.pop_front() {
            out.push(x);
            q.extend(self.children[x.0 as usize].iter().copied());
        }
        out
    }

    pub(crate) fn kids(&self, n: NodeId) -> &[NodeId] {
        &self.children[n.0 as usize]
    }

    /// The node's ref at `path` (None for a singleton).
    pub(crate) fn node_ref(&self, path: &str, n: NodeId) -> Option<NodeRef> {
        let i = n.0 as usize;
        match &self.extra.skeleton[i] {
            Skeleton::Module => Some(NodeRef::Module { path: path.to_string() }),
            Skeleton::Singleton => None,
            Skeleton::Positioned { k } => Some(NodeRef::Positioned {
                path: path.to_string(),
                ty: self.extra.ty[i].clone(),
                pos: self.extra.pos[i].expect("a positioned node"),
                k: *k,
            }),
            Skeleton::Positionless { parent, field, index } => Some(NodeRef::Positionless {
                parent: Box::new(self.node_ref(path, *parent)?),
                field: field.clone(),
                index: *index,
            }),
        }
    }

    /// Every node's ref at `path` as JSON, by NodeId (Null for a singleton).
    pub(crate) fn refs(&self, path: &str) -> Vec<Value> {
        let mut out: Vec<Value> = Vec::with_capacity(self.len());
        for i in 0..self.len() {
            let v = match &self.extra.skeleton[i] {
                // a positionless node's parent comes earlier in walk order, so its ref is already built
                Skeleton::Positionless { parent, field, index } => Value::Arr(vec![
                    out[parent.0 as usize].clone(),
                    Value::Str(field.clone()),
                    Value::Int(index.to_string()),
                ]),
                _ => self.node_ref(path, NodeId(i as u32)).map(|r| r.to_value()).unwrap_or(Value::Null),
            };
            out.push(v);
        }
        out
    }
}

impl NodeRef {
    pub(crate) fn to_value(&self) -> Value {
        let s = |x: &str| Value::Str(x.to_string());
        let n = |x: i64| Value::Int(x.to_string());
        match self {
            NodeRef::Module { path } => Value::Arr(vec![s(path), s("Module")]),
            NodeRef::Positioned { path, ty, pos, k } => {
                Value::Arr(vec![s(path), s(ty), n(pos[0]), n(pos[1]), n(pos[2]), n(pos[3]), n(*k as i64)])
            }
            NodeRef::Positionless { parent, field, index } => {
                Value::Arr(vec![parent.to_value(), s(field), n(*index as i64)])
            }
        }
    }
}

/// json.dumps(value) with its defaults (ensure_ascii=True, separators ", " and ": "): the text the old producer sorts
/// module_scope_nodes by.
pub(super) fn py_dumps_ascii(v: &Value, out: &mut String) {
    match v {
        Value::Null => out.push_str("null"),
        Value::Bool(b) => out.push_str(if *b { "true" } else { "false" }),
        Value::Int(s) => out.push_str(s),
        Value::Str(s) => {
            out.push('"');
            for c in s.chars() {
                match c {
                    '"' => out.push_str("\\\""),
                    '\\' => out.push_str("\\\\"),
                    '\n' => out.push_str("\\n"),
                    '\r' => out.push_str("\\r"),
                    '\t' => out.push_str("\\t"),
                    '\u{08}' => out.push_str("\\b"),
                    '\u{0c}' => out.push_str("\\f"),
                    ' '..='~' => out.push(c),
                    c if (c as u32) > 0xFFFF => {
                        let x = c as u32 - 0x10000;
                        out.push_str(&format!("\\u{:04x}\\u{:04x}", 0xD800 + (x >> 10), 0xDC00 + (x & 0x3FF)));
                    }
                    c => out.push_str(&format!("\\u{:04x}", c as u32)),
                }
            }
            out.push('"');
        }
        Value::Arr(a) => {
            out.push('[');
            for (i, x) in a.iter().enumerate() {
                if i > 0 {
                    out.push_str(", ");
                }
                py_dumps_ascii(x, out);
            }
            out.push(']');
        }
        Value::Obj(m) => {
            out.push('{');
            for (i, (k, x)) in m.iter().enumerate() {
                if i > 0 {
                    out.push_str(", ");
                }
                py_dumps_ascii(&Value::Str(k.clone()), out);
                out.push_str(": ");
                py_dumps_ascii(x, out);
            }
            out.push('}');
        }
    }
}
