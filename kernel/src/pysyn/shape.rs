//! The maker `shape`: in one walk over one file's tree it writes the shape facts of that file (the import, reference,
//! literal, parameter, decorator, class base, call, call argument, statement, enclosure, exit, comparison, boolean
//! operand and node kinds) and the gaps of a cap reached and of a value over a bound for them. It decides nothing: each
//! fact is a node at its place, read by its fields. It reads the tree through the second stage's accessors, the scope
//! facts made before it, and the caps handed to it by id; it reads no file, no clock and no table, and holds no state
//! between calls. It gives no fact an id and no gap an index: a reference operand is spelled by the referred kind's id
//! form. The reference kind is complete for every parsed file: every Attribute and Subscript in Store or Del context is
//! a fact, and every Name is a fact or the root of exactly one.
//! A node fact's place: the four place operands are null on the fact of a file's root, and on the fact of a node
//! whose class the pinned syntax gives no position; on no other. Those classes are the closed list `NO_PLACE`; the
//! maker gives such a node no made-up place (not its parent's, not its first child's), and a node with no place
//! whose class is not on the list stops the step, with no fact of it written. The classes with no position that the
//! maker writes no node fact of are the third list `NO_NODE`: a fact that would name a node of one stops the step.
//! A gap withholds the kind it names, at its extent, and no other kind: the maker writes none of a file's facts only
//! under a gap of extent input, or of extent file for that path, whose withheld kind is one of the maker's own
//! fourteen (`KINDS`); under a gap of the module's name the file's facts are all written. The test withholds the
//! file's fourteen together, the reading that can only withhold more: a test of one kind at a time would write
//! `pysyn.boolean_operand` facts, a kind the outcome maker's list does not hold, on an input that is not whole, with
//! no gap saying so.
//! Past the depth (the cap `syn.enclosure_depth`) a node's enclosure facts are written up to the depth, and one gap of
//! the cap at the extent of the FILE, on that file's path and naming no fact: the enclosure facts it stands for are
//! written by no line, so the gap says the file's enclosure facts are not whole, and a reader meets it by the path.
//! Both gaps are a bound of ours passed: each carries the reason `bound_exhausted` and its cap's id, and a fact
//! written not known for a value over its bound carries that same reason.
//!
//! THE IMPORT's NAME TAKEN. An import fact's `imported` is the name AS WRITTEN; inside a class the language takes the
//! rewritten one (a name of the private form rewritten with the class's name).

use std::cell::Cell;
use std::collections::{BTreeMap, BTreeSet};

use super::node_index;
use crate::eval::kinds::{KindList, Sort};
use crate::eval::types::Reason;
use crate::json::{self, Value};
use crate::k2::tree::Tree;
use crate::k2::NodeId;
use crate::trunk::step::{self, Caps, Handed, Input, Made, Returned, Status, Stop};

/// The cap of the syntax kinds' own caps file this maker reads, and the two of the evaluator's caps file.
pub const DEPTH_CAP: &str = "syn.enclosure_depth";
pub const STRING_CAP: &str = "value.string_bytes";
pub const INTEGER_CAP: &str = "value.integer_magnitude";

/// The constructs of the two gap rows this maker writes, each declared in the Python kinds' vocabulary file.
pub const CAP_REACHED: &str = "pysyn.cap_reached";
pub const VALUE_OVER_BOUND: &str = "pysyn.value_over_bound";

const FUNCS: [&str; 3] = ["FunctionDef", "AsyncFunctionDef", "Lambda"];
const DEFS: [&str; 3] = ["FunctionDef", "AsyncFunctionDef", "ClassDef"];
const OPENERS: [&str; 5] = ["Module", "FunctionDef", "AsyncFunctionDef", "ClassDef", "Lambda"];
const CONTAINERS: [&str; 4] = ["List", "Tuple", "Set", "Dict"];
const COMPS: [&str; 4] = ["ListComp", "SetComp", "DictComp", "GeneratorExp"];
/// The closed list of the node classes whose node fact may have a null place: the file's root's class, and the
/// classes the pinned syntax gives no position that this maker writes a node fact for.
const NO_PLACE: [&str; 5] = ["Module", "arguments", "comprehension", "match_case", "withitem"];

/// The third list: the classes the pinned syntax gives no position that this maker writes no node fact of; a fact
/// that would name a node of one stops the step. The expression contexts and the operators, which the snapshot
/// writes as nodes (32), then the classes the parser does not make (7).
const NO_NODE: [&str; 39] = [
    "Load", "Store", "Del",
    "Add", "Sub", "Mult", "MatMult", "Div", "Mod", "Pow", "LShift", "RShift", "BitOr", "BitXor", "BitAnd", "FloorDiv",
    "And", "Or", "Invert", "Not", "UAdd", "USub",
    "Eq", "NotEq", "Lt", "LtE", "Gt", "GtE", "Is", "IsNot", "In", "NotIn",
    "TypeIgnore", "AugLoad", "AugStore", "Param", "Index", "ExtSlice", "Suite",
];
const STMTS: [&str; 28] = [
    "FunctionDef", "AsyncFunctionDef", "ClassDef", "Return", "Delete", "Assign", "TypeAlias", "AugAssign", "AnnAssign",
    "For", "AsyncFor", "While", "If", "With", "AsyncWith", "Match", "Raise", "Try", "TryStar", "Assert", "Import",
    "ImportFrom", "Global", "Nonlocal", "Expr", "Pass", "Break", "Continue",
];
const BODY_FIELDS: [&str; 3] = ["body", "orelse", "finalbody"];

/// The fourteen kinds, each with its operands in the declared order.
const KINDS: [(&str, &[&str]); 14] = [
    ("syn.import", &["path", "node", "line", "col", "end_line", "end_col", "scope", "form", "module", "level",
        "imported", "local", "dotted", "root", "last", "receiver", "receiver_last", "parts", "language"]),
    ("syn.reference", &["path", "node", "line", "col", "end_line", "end_col", "scope", "form", "root_form", "context",
        "key_str", "key_int", "parent_role", "dotted", "root", "last", "receiver", "receiver_last", "parts", "language"]),
    ("syn.literal", &["path", "node", "line", "col", "end_line", "end_col", "literal_type", "value_str", "value_int",
        "value_bool", "text", "items", "all_items_literal", "parent", "index", "key_str", "key_form", "has_spread",
        "sign_written", "language"]),
    ("syn.parameter", &["path", "node", "line", "col", "end_line", "end_col", "definition", "name", "parameter_kind",
        "index", "has_default", "default_form", "default", "has_annotation", "language"]),
    ("syn.decorator", &["path", "node", "line", "col", "end_line", "end_col", "definition", "index", "is_call", "form",
        "dotted", "root", "last", "receiver", "receiver_last", "parts", "language"]),
    ("syn.class_base", &["path", "node", "line", "col", "end_line", "end_col", "class", "index", "is_keyword",
        "keyword", "form", "dotted", "root", "last", "receiver", "receiver_last", "parts", "language"]),
    ("syn.call", &["path", "node", "line", "col", "end_line", "end_col", "scope", "callee_form", "positional",
        "keywords", "attr", "receiver_form", "has_star", "has_double_star", "awaited", "statement", "dotted", "root",
        "last", "receiver", "receiver_last", "parts", "language"]),
    ("syn.call_argument", &["path", "node", "line", "col", "end_line", "end_col", "call", "position", "keyword",
        "is_star", "is_double_star", "form", "literal", "value", "dotted", "root", "last", "receiver", "receiver_last",
        "parts", "language"]),
    ("syn.statement", &["path", "node", "line", "col", "end_line", "end_col", "statement_class", "owner_statement",
        "owner_definition", "body_field", "branch", "case_irrefutable", "index", "is_last", "scope", "first_on_line",
        "language"]),
    ("syn.enclosure", &["path", "node", "line", "col", "end_line", "end_col", "inner", "ancestor", "ancestor_class",
        "role", "field_index", "distance", "language"]),
    ("syn.exit", &["path", "node", "line", "col", "end_line", "end_col", "exit_kind", "statement", "value_form",
        "dotted", "root", "last", "receiver", "receiver_last", "parts", "language"]),
    ("pysyn.comparison", &["path", "node", "line", "col", "end_line", "end_col", "test_form", "operators",
        "first_operator", "left", "right", "polarity"]),
    ("pysyn.boolean_operand", &["path", "operation", "index", "line", "col", "end_line", "end_col", "operator", "count",
        "operand", "language"]),
    ("syn.node", &["path", "node", "line", "col", "end_line", "end_col", "language"]),
];

/// The gap kind's operands this maker fills, in the kind's declared order, the index left out.
const GAP_KIND: &str = "syn.gap";
const GAP_OPERANDS: [&str; 20] = [
    "path", "node", "line", "col", "end_line", "end_col", "construct", "withholds_kind", "extent", "withholds_path",
    "withholds_scope", "origin_scope", "withholds_name", "withholds_fact", "withholds_field", "cap", "met_by_kind",
    "met_by", "gap_reason", "language",
];

/// The operands a made fact of a kind of this maker carries, in the kind's declared order (for the gap, `index` left
/// out).
fn operands_of(kind: &str) -> &'static [&'static str] {
    if kind == GAP_KIND {
        return &GAP_OPERANDS;
    }
    KINDS.iter().find(|(k, _)| *k == kind).map_or(&[], |(_, o)| *o)
}

/// A made fact of the shared type from its operands by name: its values in the kind's declared order.
fn made(kind: &str, status: Status, pairs: Vec<(String, Value)>) -> Made {
    let values = operands_of(kind)
        .iter()
        .map(|o| pairs.iter().find(|(k, _)| k == o).map_or(Value::Null, |(_, v)| v.clone()))
        .collect();
    Made { kind: kind.to_string(), status, values }
}

/// An operand's value of a fact this maker made, by its name.
fn value_of<'m>(m: &'m Made, name: &str) -> Option<&'m Value> {
    operands_of(&m.kind).iter().zip(m.values.iter()).find(|(k, _)| **k == name).map(|(_, v)| v)
}

/// An operand's value of a fact an earlier step made, by its name as the checked list declares it (for the gap kind,
/// `index` left out).
fn earlier_value<'m>(kinds: &KindList, m: &'m Made, name: &str) -> Option<&'m Value> {
    let decl = kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == m.kind)?;
    decl.operands
        .iter()
        .filter(|o| !(m.kind == GAP_KIND && o.name == "index"))
        .zip(m.values.iter())
        .find(|(o, _)| o.name == name)
        .map(|(_, v)| v)
}

/// A kind's operands' names as the checked list declares them, in order; none where the list does not hold it.
fn declared(kinds: &KindList, kind: &str) -> Option<Vec<String>> {
    let decl = kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == kind)?;
    Some(decl.operands.iter().map(|o| o.name.clone()).collect())
}

fn s(v: &str) -> Value {
    Value::Str(v.to_string())
}

fn int(v: u32) -> Value {
    Value::Int(format!("{v}"))
}

fn opt_s(v: Option<&str>) -> Value {
    v.map_or(Value::Null, s)
}

/// The walk's own state for one call: nothing outlives the call.
struct Walk<'a> {
    t: &'a Tree,
    path: &'a str,
    index: BTreeMap<u32, u32>,
    /// Scope openers with a scope fact made before this step: (node index, scope kind).
    scopes: BTreeSet<(u32, String)>,
    depth: u32,
    string_bytes: String,
    integer_magnitude: String,
    out: Vec<Made>,
    named: BTreeSet<u32>,
    overflow: bool,
    /// The enclosure facts written, each by its values, so that one called again for a node is written once.
    enclosed: BTreeSet<Vec<u8>>,
    /// The checked list, for the one id function.
    kinds: &'a KindList,
    /// Set where the one id function stopped: the walk then ends on the step's stop, and the value it wrote in the
    /// id's place is never returned.
    stopped: Cell<bool>,
    /// Where the file's logical lines begin, each [line, column], in increasing order, as the first stage hands it;
    /// none where the snapshot does not say.
    starts: Option<&'a [(i64, i64)]>,
}

/// The scope, of those the scopes step opens for type parameters, that `child` of `a` stands in, where it is one of a
/// definition's own parts that has type parameters (`below` the child of `child` on the way up, none where `child`
/// is the node asked of): a function's annotations, its parameters' and its return's, in its annotation scope; a
/// class's bases and keywords in its scope for the type parameters; an alias statement's value in its alias scope;
/// and a type parameter's bound (its constraints among them) and default in their own scopes, each under the scope
/// for the type parameters. Decorators and parameters' defaults are no such part. None for a definition with no type
/// parameters. THE ONE PLACEMENT of those parts: the reference maker (`Walk::scope_of`) and the dynamic maker
/// (`dynamic_bindings::site_scope`) both take a place from it.
pub(super) fn own_part(t: &Tree, a: NodeId, child: NodeId, below: Option<NodeId>) -> Option<&'static str> {
    let ty = t.ty(a);
    if matches!(ty, "TypeVar" | "ParamSpec" | "TypeVarTuple") {
        if t.node(a, "bound") == Some(child) {
            return Some("type_parameter_bound");
        }
        return (t.node(a, "default_value") == Some(child)).then_some("type_parameter_default");
    }
    if t.list(a, "type_params").is_empty() {
        return None;
    }
    match ty {
        "FunctionDef" | "AsyncFunctionDef" => {
            let annotation = t.node(a, "returns") == Some(child)
                || (t.node(a, "args") == Some(child) && below.is_some_and(|g| t.ty(g) == "arg"));
            annotation.then_some("annotation")
        }
        "ClassDef" => {
            (t.list(a, "bases").contains(&child) || t.list(a, "keywords").contains(&child)).then_some("type_parameters")
        }
        "TypeAlias" => (t.node(a, "value") == Some(child)).then_some("type_alias"),
        _ => None,
    }
}

impl Walk<'_> {
    fn ix(&self, n: NodeId) -> u32 {
        self.index.get(&n.0).copied().unwrap_or_default()
    }

    fn id(&self, kind: &str, n: NodeId) -> Value {
        self.fact_id(kind, &[s(self.path), int(self.ix(n))])
    }

    /// The id the one id function gives a fact of the kind over these identity values; where it stops, `stopped`.
    fn fact_id(&self, kind: &str, identity: &[Value]) -> Value {
        match step::fact_id(self.kinds, kind, identity) {
            Ok(x) => Value::Str(x),
            Err(_) => {
                self.stopped.set(true);
                Value::Null
            }
        }
    }

    fn name_node(&mut self, n: NodeId) -> Value {
        self.named.insert(n.0);
        self.id("syn.node", n)
    }

    fn place(&self, n: NodeId) -> Vec<(String, Value)> {
        let p = self.t.pos(n);
        let at = |k: usize| p.and_then(|q| q.get(k).copied()).map_or(Value::Null, |x| Value::Int(format!("{x}")));
        vec![
            ("path".to_string(), s(self.path)),
            ("node".to_string(), int(self.ix(n))),
            ("line".to_string(), at(0)),
            ("col".to_string(), at(1)),
            ("end_line".to_string(), at(2)),
            ("end_col".to_string(), at(3)),
        ]
    }

    fn push(&mut self, kind: &str, n: NodeId, mut own: Vec<(&str, Value)>) {
        let mut values = self.place(n);
        if kind != "pysyn.comparison" {
            own.push(("language", s("python")));
        }
        values.extend(own.into_iter().map(|(k, v)| (k.to_string(), v)));
        self.out.push(made(kind, Status::Known, values));
    }

    /// The nearest scope opener of a node by the rule on the parts of a scope-opening node: a def's or class's
    /// decorators and defaults, and a comprehension's first iterable, stand in the enclosing scope; of a
    /// comprehension, its first generator's iterable alone, and its target, its conditions, every later generator
    /// and the element stand in the comprehension's own. A definition with no type parameters keeps its annotations,
    /// bases and keywords in the enclosing scope too. Where a function, a class or an alias statement has type
    /// parameters, its own parts stand in the scopes the language opens for them (`own_part`).
    fn scope_of(&self, n: NodeId) -> (NodeId, &'static str) {
        // the child of the candidate on the way up, and that child's own child on the way (none at the node itself)
        let mut below: Option<NodeId> = None;
        let mut child = n;
        let mut cur = self.t.parent(n);
        while let Some(a) = cur {
            if let Some(kind) = own_part(self.t, a, child, below) {
                return (a, kind);
            }
            // a lambda's parameter stands in the lambda; its defaults stand in the scope that encloses the lambda
            let default = self.t.ty(a) == "Lambda"
                && self.t.node(a, "args") == Some(child)
                && below.is_some_and(|g| self.t.ty(g) != "arg");
            if self.inside(a, child, below) && !default {
                let kind = match self.t.ty(a) {
                    "Module" => "module",
                    "ClassDef" => "class",
                    "Lambda" => "lambda",
                    "GeneratorExp" => "generator_expression",
                    "ListComp" | "SetComp" | "DictComp" => "comprehension",
                    _ => "function",
                };
                return (a, kind);
            }
            below = Some(child);
            child = a;
            cur = self.t.parent(a);
        }
        (NodeId(0), "module")
    }

    /// Whether `child`, a child of the opener candidate `a`, stands inside the scope `a` opens; `below` is the child
    /// of `child` on the way up from the node asked of, none where `child` is that node.
    fn inside(&self, a: NodeId, child: NodeId, below: Option<NodeId>) -> bool {
        let ty = self.t.ty(a);
        if ty == "Module" {
            return true;
        }
        if self.t.is(a, &DEFS) || ty == "Lambda" {
            if self.t.list(a, "body").contains(&child) || self.t.node(a, "body") == Some(child) {
                return true;
            }
            return self.t.node(a, "args") == Some(child) && ty == "Lambda";
        }
        if self.t.is(a, &COMPS) {
            // of the first generator, its iterable alone stands in the enclosing scope
            let first = self.t.list(a, "generators").first().copied();
            if first == Some(child) {
                return below.is_none() || below != self.t.node(child, "iter");
            }
            return true;
        }
        false
    }

    fn scope_ref(&self, n: NodeId) -> Option<Value> {
        let (opener, kind) = self.scope_of(n);
        let at = self.ix(opener);
        if self.scopes.contains(&(at, kind.to_string())) {
            Some(self.fact_id("syn.scope", &[s(self.path), int(at), s(kind)]))
        } else {
            None
        }
    }

    /// The name parts of a dotted name: a Name, or Attributes over a Name root.
    fn parts_of(&self, n: NodeId) -> Option<Vec<String>> {
        let mut parts: Vec<String> = Vec::new();
        let mut cur = n;
        while self.t.ty(cur) == "Attribute" {
            parts.push(self.t.str_of(cur, "attr")?.to_string());
            cur = self.t.node(cur, "value")?;
        }
        if self.t.ty(cur) != "Name" {
            return None;
        }
        parts.push(self.t.str_of(cur, "id")?.to_string());
        parts.reverse();
        Some(parts)
    }

    fn dotted_values(&mut self, parts: Option<Vec<String>>) -> Vec<(&'static str, Value)> {
        let p = parts.unwrap_or_default();
        let count = match u32::try_from(p.len()) {
            Ok(c) => c,
            Err(_) => {
                self.overflow = true;
                0
            }
        };
        let (dotted, root, last) = if p.is_empty() {
            (Value::Null, Value::Null, Value::Null)
        } else {
            (s(&p.join(".")), opt_s(p.first().map(String::as_str)), opt_s(p.last().map(String::as_str)))
        };
        let recv: Vec<String> = p.iter().take(p.len().saturating_sub(1)).cloned().collect();
        let (receiver, receiver_last) =
            if recv.is_empty() { (Value::Null, Value::Null) } else { (s(&recv.join(".")), opt_s(recv.last().map(String::as_str))) };
        vec![
            ("dotted", dotted),
            ("root", root),
            ("last", last),
            ("receiver", receiver),
            ("receiver_last", receiver_last),
            ("parts", int(count)),
        ]
    }

    fn is_literal(&self, n: NodeId) -> bool {
        match self.t.ty(n) {
            "Constant" => true,
            "UnaryOp" => {
                let op = self.t.node(n, "op").map(|o| self.t.ty(o));
                matches!(op, Some("USub") | Some("UAdd"))
                    && self.t.node(n, "operand").is_some_and(|o| self.is_number(o))
            }
            "BinOp" => {
                let op = self.t.node(n, "op").map(|o| self.t.ty(o));
                matches!(op, Some("Add") | Some("Sub"))
                    && self.t.node(n, "left").is_some_and(|o| self.is_number(o) || self.is_signed_number(o))
                    && self.t.node(n, "right").is_some_and(|o| self.is_imaginary(o))
            }
            _ => false,
        }
    }

    fn is_signed_number(&self, n: NodeId) -> bool {
        self.t.ty(n) == "UnaryOp" && self.is_literal(n)
    }

    fn is_number(&self, n: NodeId) -> bool {
        if self.t.ty(n) != "Constant" {
            return false;
        }
        match self.t.scalar(n, "value") {
            Some(Value::Int(_)) => true,
            Some(v) => v.get("_int").is_some() || v.get("_float").is_some() || v.get("_complex").is_some(),
            None => false,
        }
    }

    fn is_imaginary(&self, n: NodeId) -> bool {
        self.t.ty(n) == "Constant" && self.t.scalar(n, "value").is_some_and(|v| v.get("_complex").is_some())
    }

    /// The closed list FORM of an expression.
    fn form(&self, n: NodeId) -> &'static str {
        match self.t.ty(n) {
            "Name" => "name",
            "Attribute" if self.parts_of(n).is_some() => "attribute_chain",
            "Call" => "call",
            "Lambda" => "lambda",
            "Starred" => "starred",
            ty if CONTAINERS.contains(&ty) => "container_literal",
            _ if self.is_literal(n) => "literal",
            _ => "other",
        }
    }

    /// The field of `parent` that holds `child`, and its index where that field is a list.
    fn role(&self, parent: NodeId, child: NodeId) -> (String, Option<u32>) {
        let mut found: (String, Option<u32>) = (String::new(), None);
        for field in FIELDS {
            if self.t.node(parent, field) == Some(child) {
                return (field.to_string(), None);
            }
            let holes = self.t.list_holes(parent, field);
            if let Some(i) = holes.iter().position(|h| *h == Some(child)) {
                found = (field.to_string(), u32::try_from(i).ok());
                return found;
            }
        }
        found
    }

    fn statement_of(&self, n: NodeId) -> Option<NodeId> {
        let mut cur = self.t.parent(n);
        while let Some(a) = cur {
            if self.t.is(a, &STMTS) {
                return Some(a);
            }
            cur = self.t.parent(a);
        }
        None
    }

    /// S18: the enclosure facts of a named node: of a reference, a call, a statement, an exit, a lambda's body, a
    /// literal that is no item of a display (its `parent` null), and every node with a comparison fact. `every` keeps
    /// every ancestor up to the opener of the nearest scope a function, a class or a file opens, at most the depth;
    /// otherwise the parent alone, at distance 1, which no depth cap meets. A literal's and a comparison's is the
    /// parent alone; an item or a key of a display has none, unless it has a comparison fact.
    fn enclose(&mut self, n: NodeId, every: bool) {
        let mut distance: u32 = 0;
        let mut child = n;
        let mut cur = self.t.parent(n);
        while let Some(a) = cur {
            distance = match distance.checked_add(1) {
                Some(d) => d,
                None => {
                    self.overflow = true;
                    return;
                }
            };
            if every && distance > self.depth {
                self.cap_reached(n);
                return;
            }
            let (role, field_index) = self.role(a, child);
            let inner = self.name_node(n);
            let ancestor = self.name_node(a);
            let own = vec![
                ("inner", inner),
                ("ancestor", ancestor),
                ("ancestor_class", s(self.t.ty(a))),
                ("role", s(&role)),
                ("field_index", field_index.map_or(Value::Null, int)),
                ("distance", int(distance)),
            ];
            let mut values = self.place(n);
            values.extend(own.into_iter().map(|(k, v)| (k.to_string(), v)));
            values.push(("language".to_string(), s("python")));
            let fact = made("syn.enclosure", Status::Known, values);
            // one fact an identity: a fact equal in every value to one written before is not written again
            if self.enclosed.insert(json::ordered(&Value::Arr(fact.values.clone()))) {
                self.out.push(fact);
            }
            // (no comprehension is of OPENERS, so `below` is never read here)
            if !every || (self.t.is(a, &OPENERS) && self.inside(a, child, None)) {
                return;
            }
            child = a;
            cur = self.t.parent(a);
        }
    }

    fn gap(&mut self, n: NodeId, construct: &str, kind: &str, fact: Option<Value>, field: Option<&str>, cap: Option<&str>, met_by: Option<Value>) {
        let mut values = self.place(n);
        let met_kind = if met_by.is_some() { s("syn.enclosure") } else { Value::Null };
        // both constructs this function writes are a bound of ours passed: the depth cap's, and a value's
        let reason = "bound_exhausted";
        // the cap's gap stands for facts never written, so it is of the file; a value's is of the one fact it names
        let extent = if construct == CAP_REACHED { "file" } else { "fact" };
        let own = vec![
            ("construct", s(construct)),
            ("withholds_kind", s(kind)),
            ("extent", s(extent)),
            ("withholds_path", s(self.path)),
            ("withholds_scope", Value::Null),
            ("origin_scope", Value::Null),
            ("withholds_name", Value::Null),
            ("withholds_fact", fact.unwrap_or(Value::Null)),
            ("withholds_field", opt_s(field)),
            ("cap", opt_s(cap)),
            ("met_by_kind", met_kind),
            ("met_by", met_by.unwrap_or(Value::Null)),
            ("gap_reason", s(reason)),
            ("language", s("python")),
        ];
        values.extend(own.into_iter().map(|(k, v)| (k.to_string(), v)));
        self.out.push(made(GAP_KIND, Status::Known, values));
    }

    /// Gap 15 for a node past the depth: the cap's id and the enclosure fact at the cap's distance, at the extent of
    /// the file (its path the file's, no fact named): the enclosure facts past the depth are written by no line, so
    /// the file's enclosure facts are not whole.
    fn cap_reached(&mut self, n: NodeId) {
        let met = self.out.iter().rev().find(|m| {
            m.kind == "syn.enclosure"
                && value_of(m, "node").is_some_and(|v| matches!(v, Value::Int(x) if *x == format!("{}", self.ix(n))))
        });
        let met_by = met.and_then(|m| {
            value_of(m, "ancestor").cloned()
        });
        let met_by = met_by.and_then(|a| match a {
            Value::Str(_) => Some(self.fact_id("syn.enclosure", &[s(self.path), int(self.ix(n)), a])),
            _ => None,
        });
        self.gap(n, CAP_REACHED, "syn.enclosure", None, None, Some(DEPTH_CAP), met_by);
    }

    /// Row 21 over the value operands of the last fact pushed: a str over the bound in bytes, an int past the bound in
    /// magnitude. A nullable operand is written null with a gap naming it; any other makes the fact not known. Every
    /// operand over its bound is held so on that one fact, by its place in the output: the gaps pushed after it are not
    /// it.
    fn bound_last(&mut self, n: NodeId, nullable: &[&str]) {
        let Some(at) = self.out.len().checked_sub(1) else { return };
        let kind = match self.out.get(at) {
            Some(m) => m.kind.clone(),
            None => return,
        };
        let mut over: Vec<(String, &'static str)> = Vec::new();
        if let Some(m) = self.out.get(at) {
            for (k, v) in operands_of(&m.kind).iter().zip(m.values.iter()).skip(6) {
                match v {
                    Value::Str(x) if exceeds_len(x.len(), &self.string_bytes) => over.push((k.to_string(), STRING_CAP)),
                    Value::Int(x) if exceeds_digits(x, &self.integer_magnitude) => over.push((k.to_string(), INTEGER_CAP)),
                    _ => {}
                }
            }
        }
        let fact = self.id(&kind, n);
        for (field, cap) in over {
            if nullable.contains(&field.as_str()) {
                if let Some(m) = self.out.get_mut(at) {
                    for (k, v) in operands_of(&m.kind).iter().zip(m.values.iter_mut()) {
                        if *k == field {
                            *v = Value::Null;
                        }
                    }
                }
                self.gap(n, VALUE_OVER_BOUND, &kind, Some(fact.clone()), Some(&field), Some(cap), None);
            } else {
                let kinds = self.kinds;
                if let Some(m) = self.out.get_mut(at) {
                    m.status = Status::Uncertain(Reason::BoundExhausted);
                    unknown_values(kinds, m);
                }
                self.gap(n, VALUE_OVER_BOUND, &kind, Some(fact.clone()), None, Some(cap), None);
            }
        }
    }
}

/// Every field name of the 3.14 node classes that can hold a child node, in no order the facts depend on.
const FIELDS: [&str; 62] = [
    "body", "orelse", "finalbody", "handlers", "cases", "test", "value", "values", "targets", "target", "iter",
    "args", "keywords", "func", "left", "right", "ops", "comparators", "operand", "op", "ctx", "slice", "elts",
    "keys", "generators", "ifs", "elt", "key", "decorator_list", "bases", "returns", "annotation", "type_params",
    "posonlyargs", "kwonlyargs", "vararg", "kwarg", "defaults", "kw_defaults", "items", "context_expr",
    "optional_vars", "exc", "cause", "msg", "subject", "argtypes", "bound", "cls", "default_value", "format_spec",
    "guard", "kwd_patterns", "lower", "name", "names", "pattern", "patterns", "step", "type", "type_ignores", "upper",
];

fn exceeds_len(len: usize, bound: &str) -> bool {
    bound.parse::<usize>().is_ok_and(|b| len > b)
}

/// Whether a decimal integer's magnitude passes a decimal bound, compared as text.
fn exceeds_digits(x: &str, bound: &str) -> bool {
    let m = x.trim_start_matches('-');
    let b = bound.trim_start_matches('+');
    match m.len().cmp(&b.len()) {
        std::cmp::Ordering::Greater => true,
        std::cmp::Ordering::Less => false,
        std::cmp::Ordering::Equal => m > b,
    }
}

fn cap_of(caps: &Caps, id: &str) -> Option<String> {
    caps.get(id).map(|v| format!("{v}"))
}

/// The step: for each tree of the Python half's input, in the order of the second stage's map of paths to trees (its
/// order of insertion, the parsed paths in sorted order), one walk over that file's tree; the shape facts out, or a
/// stop. Its closed list of stops, each a fault of ours that cannot be: a kind of the vocabulary list that the maker's
/// own code does not know; an operand its kind does not declare; a count that does not fit its type; the caps handed
/// hold no depth of at least 1; a constant of a form outside the snapshot tool's own list; an import's level that
/// cannot be parsed; and the driver handing it another stage's input.
pub fn make(given: &Handed) -> Returned {
    let Input::Py(p) = given.input else { return Err(Stop) };
    let mut out = Vec::new();
    for (path, id) in p.loaded.view.trees.iter() {
        let Some(tree) = p.loaded.arenas.get(id) else { continue };
        // where the file's logical lines begin, as the first stage hands it with the file; none where it does not say
        let starts = p.loaded.sources.rows.iter().find(|r| r.path == *path).and_then(|r| r.line_starts.as_deref());
        out.extend(file(given, path, tree, starts)?);
    }
    Ok(out)
}

/// THE ONE ANSWER to "does the shape maker write this file's facts?", as `written_reference` is the one answer for a
/// node: `file` asks it before it walks, and `file` alone asks it. A maker that names a fact of one of the fourteen
/// kinds asks `stands` instead: this answer is read from the gaps handed BEFORE the walk, and the walk writes a gap
/// of its own of extent file (the depth cap's, `cap_reached`) beside facts it does write, so asked after the walk it
/// would say yes of a file whose facts stand. A gap withholds the kind it names, at its extent, and no other kind:
/// none of these facts only under a gap of extent input, or of extent file for this path, whose withheld kind is
/// one of the maker's own fourteen (`KINDS`); a gap of the module's name withholds the name alone.
pub(super) fn file_withheld(kinds: &KindList, made: &[Made], path: &str) -> bool {
    made.iter().any(|m| {
        m.kind == GAP_KIND && {
            let get = |name: &str| earlier_value(kinds, m, name);
            let extent = get("extent").and_then(Value::as_str);
            get("withholds_kind").and_then(Value::as_str).is_some_and(|k| KINDS.iter().any(|(own, _)| *own == k))
                && (extent == Some("input")
                    || (extent == Some("file") && get("withholds_path").and_then(Value::as_str) == Some(path)))
        }
    })
}

/// The ids of the facts made of one kind, each the id the driver gives it (its kind's id and the sha256 of its
/// identity operands' values in declared order, by the one id function, `step::fact_id`), built from the made list
/// ONCE per run of the maker that asks (`FactIds::of`) and read by `stands`. A made fact whose id the one function
/// does not give stands at no id; a kind the checked list does not hold has none. The empty set (`default`) is for a
/// maker run that names no fact of the kind.
#[derive(Debug, Default)]
pub(super) struct FactIds(BTreeSet<String>);

impl FactIds {
    /// The ids of the facts of `kind` in `made`, in one pass over it.
    pub(super) fn of(kinds: &KindList, made: &[Made], kind: &str) -> FactIds {
        let Some(decl) = kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == kind) else {
            return FactIds::default();
        };
        let ids = made
            .iter()
            .filter(|m| m.kind == kind)
            .filter_map(|m| {
                let identity: Vec<Value> = decl
                    .operands
                    .iter()
                    .zip(m.values.iter())
                    .filter(|(o, _)| o.sort == Sort::Identity)
                    .map(|(_, v)| v.clone())
                    .collect();
                step::fact_id(kinds, kind, &identity).ok()
            })
            .collect();
        FactIds(ids)
    }
}

/// THE ONE ANSWER to "does this fact stand in the document?", as `written_reference` is the one answer for a node
/// and `file_withheld` the shape maker's own for a file: yes only where a fact made before the asking maker's run
/// carries the id. A maker that names a fact by an id it builds from a node (the dynamic sites' `target`,
/// dynamic.rs, `site_fact`; the binding's `statement`, bindings.rs, `bindings_source`) asks it of that id over the
/// ids of the kind it built once (`FactIds::of`), and writes the operand null where it says no: a null only where the
/// fact does not stand, and a fact that stands always named.
pub(super) fn stands(ids: &FactIds, id: &str) -> bool {
    ids.0.contains(id)
}

/// One walk over one file's tree, the shape facts out, or a stop.
fn file(h: &Handed, path: &str, tree: &Tree, starts: Option<&[(i64, i64)]>) -> Returned {
    // the kinds of the list this maker makes, each with exactly the operands its code writes
    for (kind, ops) in KINDS {
        match declared(h.kinds, kind) {
            Some(declared) if declared.iter().map(String::as_str).eq(ops.iter().copied()) => {}
            Some(_) => return Err(Stop),
            None => return Err(Stop),
        }
    }
    match declared(h.kinds, GAP_KIND) {
        Some(declared) if declared.iter().map(String::as_str).filter(|d| *d != "index").eq(GAP_OPERANDS.iter().copied()) => {}
        Some(_) => return Err(Stop),
        None => return Err(Stop),
    }
    let depth = match cap_of(h.caps, DEPTH_CAP).and_then(|v| v.parse::<u32>().ok()) {
        Some(d) if d >= 1 => d,
        _ => return Err(Stop),
    };
    if file_withheld(h.kinds, h.made, path) {
        return Ok(Vec::new());
    }
    let index = node_index::number(tree).ok_or(Stop)?;
    let scopes: BTreeSet<(u32, String)> = h
        .made
        .iter()
        .filter(|m| m.kind == "syn.scope" && m.status == Status::Known)
        .filter_map(|m| {
            let get = |name: &str| earlier_value(h.kinds, m, name);
            if get("path").and_then(Value::as_str) != Some(path) {
                return None;
            }
            let node = match get("node") {
                Some(Value::Int(x)) => x.parse::<u32>().ok()?,
                _ => return None,
            };
            Some((node, get("scope_kind").and_then(Value::as_str)?.to_string()))
        })
        .collect();
    let mut w = Walk {
        t: tree,
        path,
        index,
        scopes,
        depth,
        string_bytes: cap_of(h.caps, STRING_CAP).unwrap_or_default(),
        integer_magnitude: cap_of(h.caps, INTEGER_CAP).unwrap_or_default(),
        out: Vec::new(),
        named: BTreeSet::new(),
        overflow: false,
        enclosed: BTreeSet::new(),
        kinds: h.kinds,
        stopped: Cell::new(false),
        starts,
    };
    // one walk, in the node index's order
    let mut order: Vec<(u32, NodeId)> = w.index.iter().map(|(a, p)| (*p, NodeId(*a))).collect();
    order.sort();
    for (_, n) in order {
        visit(&mut w, n);
    }
    // S26: one fact for each node another fact names
    let named: Vec<u32> = {
        let mut v: Vec<(u32, u32)> = w.named.iter().map(|a| (w.ix(NodeId(*a)), *a)).collect();
        v.sort();
        v.into_iter().map(|(_, a)| a).collect()
    };
    for a in named {
        let n = NodeId(a);
        if NO_NODE.contains(&w.t.ty(n)) || (w.t.pos(n).is_none() && !NO_PLACE.contains(&w.t.ty(n))) {
            return Err(Stop);
        }
        w.push("syn.node", n, Vec::new());
    }
    if w.overflow || w.stopped.get() {
        return Err(Stop);
    }
    Ok(w.out)
}

fn visit(w: &mut Walk, n: NodeId) {
    let ty = w.t.ty(n).to_string();
    match ty.as_str() {
        "alias" => import(w, n),
        "Name" | "Attribute" | "Subscript" => reference(w, n),
        "arg" => parameter(w, n),
        "Call" => call(w, n),
        "Compare" | "BoolOp" => comparison(w, n),
        "UnaryOp" if w.t.node(n, "op").is_some_and(|o| w.t.ty(o) == "Not") => comparison(w, n),
        _ => {}
    }
    if w.is_literal(n) || CONTAINERS.contains(&ty.as_str()) {
        literal(w, n);
    }
    if w.t.is(n, &DEFS) {
        decorators(w, n);
    }
    if ty == "ClassDef" {
        class_bases(w, n);
    }
    if w.t.is(n, &STMTS) {
        statement(w, n);
    }
    if matches!(ty.as_str(), "Return" | "Raise" | "Break" | "Continue") {
        exit(w, n);
    }
    if ty == "Lambda" {
        if let Some(b) = w.t.node(n, "body") {
            lambda_exit(w, b);
        }
    }
    // the node fact of a conditional expression's test, which that kind's fact names (conditional.rs)
    if ty == "IfExp" {
        if let Some(test) = w.t.node(n, "test") {
            w.name_node(test);
        }
    }
    if matches!(ty.as_str(), "If" | "While" | "IfExp" | "Assert") {
        if let Some(test) = w.t.node(n, "test") {
            if !matches!(w.t.ty(test), "Compare" | "BoolOp") && !is_not(w, test) {
                comparison(w, test);
            }
        }
    }
}

fn is_not(w: &Walk, n: NodeId) -> bool {
    w.t.ty(n) == "UnaryOp" && w.t.node(n, "op").is_some_and(|o| w.t.ty(o) == "Not")
}

fn not_known(w: &mut Walk, kind: &str, n: NodeId) {
    let mut m = made(kind, Status::Uncertain(Reason::MissingInput), w.place(n));
    unknown_values(w.kinds, &mut m);
    w.out.push(m);
}

/// A fact made not known: every operand of sort value null, its identity operands kept, by the checked list's
/// declaration of its kind. An operand the list does not declare for the kind is left as it is: the list's check of
/// the kinds this maker makes stops the step before any fact is returned.
fn unknown_values(kinds: &KindList, m: &mut Made) {
    let Some(decl) = kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == m.kind) else { return };
    for (name, v) in operands_of(&m.kind).iter().zip(m.values.iter_mut()) {
        if decl.operands.iter().find(|o| o.name == *name).is_some_and(|o| o.sort == Sort::Value) {
            *v = Value::Null;
        }
    }
}

fn import(w: &mut Walk, n: NodeId) {
    let Some(stmt) = w.t.parent(n) else { return };
    let Some(scope) = w.scope_ref(stmt) else { return not_known(w, "syn.import", n) };
    let name = w.t.str_of(n, "name").unwrap_or("").to_string();
    let asname = w.t.str_of(n, "asname").map(str::to_string);
    let from = w.t.ty(stmt) == "ImportFrom";
    let (form, module, level, imported, local) = if from {
        let module = w.t.str_of(stmt, "module").map(str::to_string);
        // the tool writes a level as digits: one that cannot be parsed is the step's stop
        let level = match w.t.scalar(stmt, "level").and_then(|v| match v {
            Value::Int(x) => x.parse::<u32>().ok(),
            _ => None,
        }) {
            Some(l) => l,
            None => {
                w.stopped.set(true);
                return;
            }
        };
        if name == "*" {
            ("star", module, level, None, None)
        } else if let Some(a) = asname {
            ("from_import_as", module, level, Some(name.clone()), Some(a))
        } else {
            ("from_import", module, level, Some(name.clone()), Some(name.clone()))
        }
    } else if let Some(a) = asname {
        ("import_as", Some(name.clone()), 0, None, Some(a))
    } else {
        let first = name.split('.').next().unwrap_or("").to_string();
        ("import", Some(name.clone()), 0, None, Some(first))
    };
    let parts = module.as_ref().map(|m| m.split('.').map(str::to_string).collect::<Vec<_>>());
    let mut own = vec![
        ("scope", scope),
        ("form", s(form)),
        ("module", opt_s(module.as_deref())),
        ("level", int(level)),
        ("imported", opt_s(imported.as_deref())),
        ("local", opt_s(local.as_deref())),
    ];
    own.extend(w.dotted_values(parts));
    w.push("syn.import", n, own);
    w.bound_last(n, &["module", "imported", "local", "dotted", "root", "last", "receiver", "receiver_last"]);
}

/// A node the reference maker writes a fact of, as `written_reference` reads it: its class, the node below a
/// Subscript at the outermost end (the node itself otherwise), the root it reaches through Attributes, whether that
/// root is a Name, and the form and context words its fact carries.
pub(super) struct Written<'a> {
    ty: &'a str,
    below: Option<NodeId>,
    bottom: NodeId,
    chained: bool,
    form: &'static str,
    context: &'static str,
}

/// THE ONE ANSWER to "does the reference maker write a `syn.reference` fact of this node?", by the tests `reference`
/// makes, and `reference` makes them by this function alone, so a maker that names a reference by its node (the
/// dynamic sites' `target`, dynamic.rs) names one only where this says yes. No fact: a node that is not a Name, an
/// Attribute or a Subscript; an inner Name or Attribute of a chain (the value of an Attribute or a Subscript); a
/// node whose root side ends with no node; and a node of the form `other_root` (its root, through Attributes and one
/// Subscript at the outermost end, is not a Name) in load context. The scope is asked after this, by `reference`:
/// where the scope facts hold no scope for the node the fact is still written, not known (`not_known`), at the same
/// id, so the scope's test never decides whether a fact is written. A file withheld by a gap (`file_withheld`) is
/// the other way no fact of the file is written; that test is the file's, not the node's.
pub(super) fn written_reference(t: &Tree, n: NodeId) -> Option<Written<'_>> {
    let ty = t.ty(n);
    if !matches!(ty, "Name" | "Attribute" | "Subscript") {
        return None;
    }
    // an inner Name or Attribute of a chain is no fact of its own
    if let Some(p) = t.parent(n) {
        if matches!(ty, "Name" | "Attribute") && t.is(p, &["Attribute", "Subscript"]) && t.node(p, "value") == Some(n) {
            return None;
        }
    }
    // the root side: through Attributes (and one Subscript at the outermost end) down to a Name or another node
    let below = if ty == "Subscript" { t.node(n, "value") } else { Some(n) };
    let mut bottom = below;
    while let Some(b) = bottom {
        if t.ty(b) == "Attribute" {
            bottom = t.node(b, "value");
        } else {
            break;
        }
    }
    let bottom = bottom?;
    let chained = t.ty(bottom) == "Name";
    let form = match (ty, chained) {
        ("Name", _) => "name",
        ("Attribute", true) => "attribute_chain",
        ("Subscript", true) => "subscript_on_chain",
        _ => "other_root",
    };
    let ctx = t.node(n, "ctx").map(|c| t.ty(c)).unwrap_or_default();
    let aug = t.parent(n).is_some_and(|p| t.ty(p) == "AugAssign" && t.node(p, "target") == Some(n));
    let context = match ctx {
        "Store" if aug => "update",
        "Store" => "store",
        "Del" => "delete",
        _ => "load",
    };
    if form == "other_root" && context == "load" {
        return None;
    }
    Some(Written { ty, below, bottom, chained, form, context })
}

fn reference(w: &mut Walk, n: NodeId) {
    let Some(Written { ty, below, bottom, chained, form, context }) = written_reference(w.t, n) else { return };
    let ty = ty.to_string();
    let Some(scope) = w.scope_ref(n) else { return not_known(w, "syn.reference", n) };
    let root_form = if chained {
        "name"
    } else {
        match w.form(bottom) {
            "call" => "call",
            "literal" => "literal",
            "container_literal" => "container_literal",
            "lambda" => "lambda",
            _ => "other",
        }
    };
    let (key_str, key_int) = match (ty.as_str(), w.t.node(n, "slice")) {
        ("Subscript", Some(k)) if w.t.ty(k) == "Constant" => match w.t.scalar(k, "value") {
            Some(Value::Str(x)) => (s(x), Value::Null),
            Some(Value::Int(x)) => (Value::Null, Value::Int(x.clone())),
            Some(v) => (Value::Null, v.get("_int").cloned().map_or(Value::Null, |i| match i {
                Value::Str(x) => Value::Int(x),
                _ => Value::Null,
            })),
            None => (Value::Null, Value::Null),
        },
        _ => (Value::Null, Value::Null),
    };
    let parent_role = match w.t.parent(n) {
        Some(p) => w.fact_id("syn.enclosure", &[s(w.path), int(w.ix(n)), w.id("syn.node", p)]),
        None => Value::Null,
    };
    let parts = if form == "other_root" {
        None
    } else {
        below.and_then(|b| w.parts_of(b))
    };
    let mut own = vec![
        ("scope", scope),
        ("form", s(form)),
        ("root_form", s(root_form)),
        ("context", s(context)),
        ("key_str", key_str),
        ("key_int", key_int),
        ("parent_role", parent_role),
    ];
    let mut dv = w.dotted_values(parts);
    if form == "other_root" && ty == "Attribute" {
        for (k, v) in dv.iter_mut() {
            if *k == "last" {
                *v = opt_s(w.t.str_of(n, "attr"));
            }
        }
    }
    own.extend(dv);
    w.push("syn.reference", n, own);
    w.bound_last(n, &["key_str", "key_int", "dotted", "root", "last", "receiver", "receiver_last"]);
    w.enclose(n, matches!(context, "store" | "update"));
}

fn literal(w: &mut Walk, n: NodeId) {
    let Some(p) = w.t.parent(n) else { return };
    // the number under a signed or complex literal is part of that literal; the string parts of an f-string or a
    // t-string, and the parts of a format spec, are none; the value of an interpolation is a literal of the source
    if (w.t.is(p, &["UnaryOp", "BinOp"]) && w.is_literal(p)) || w.t.is(p, &["JoinedStr", "TemplateStr"]) {
        return;
    }
    if w.t.ty(n) == "BinOp" && w.t.parent(n).is_some_and(|q| w.t.ty(q) == "UnaryOp" && w.is_literal(q)) {
        return;
    }
    let ty = w.t.ty(n).to_string();
    let mut value_str = Value::Null;
    let mut value_int = Value::Null;
    let mut value_bool = Value::Null;
    let mut text = Value::Null;
    let mut items = Value::Null;
    let mut all_items = Value::Null;
    let mut has_spread = false;
    // `sign_written`, the sign this one fact folds, on a number's fact alone and null on every other literal:
    // `minus` where a minus is folded (before a zero, a float zero, a number in brackets, or with a space before the
    // number), `plus` where a plus is folded and dropped (before a zero or a number in brackets), `none` where the
    // number stands unsigned (in brackets too). Two signs written, or a minus before a plus: the fact is the inner
    // signed number's, with its own sign, and the outer sign gives no literal fact. A tilde gives no literal fact;
    // the number under it stands unsigned.
    let mut sign_written = Value::Null;
    let literal_type = match ty.as_str() {
        "List" | "Tuple" | "Set" | "Dict" => {
            let field = if ty == "Dict" { "values" } else { "elts" };
            let elts = w.t.list(n, field);
            let count = u32::try_from(elts.len()).unwrap_or(0);
            items = int(count);
            has_spread = elts.iter().any(|e| w.t.ty(*e) == "Starred")
                || (ty == "Dict" && w.t.list_holes(n, "keys").iter().any(Option::is_none));
            all_items = Value::Bool(elts.iter().all(|e| w.is_literal(*e) || CONTAINERS.contains(&w.t.ty(*e))));
            match ty.as_str() {
                "List" => "list",
                "Tuple" => "tuple",
                "Set" => "set",
                _ => "dict",
            }
        }
        "Constant" => match w.t.scalar(n, "value") {
            Some(Value::Str(x)) => {
                value_str = s(x);
                "str"
            }
            Some(Value::Bool(b)) => {
                value_bool = Value::Bool(*b);
                "bool"
            }
            Some(Value::Int(x)) => {
                value_int = Value::Int(x.clone());
                sign_written = s("none");
                "int"
            }
            Some(Value::Null) | None => "none",
            Some(v) => {
                if let Some(Value::Str(x)) = v.get("_int") {
                    value_int = Value::Int(x.clone());
                    sign_written = s("none");
                    "int"
                } else if let Some(Value::Str(x)) = v.get("_float") {
                    text = s(x);
                    sign_written = s("none");
                    "float"
                } else if let Some(Value::Str(x)) = v.get("_complex") {
                    text = s(x);
                    sign_written = s("none");
                    "complex"
                } else if let Some(Value::Str(x)) = v.get("_bytes") {
                    text = s(x);
                    "bytes"
                } else if matches!(v.get("_ellipsis"), Some(Value::Bool(true))) {
                    "ellipsis"
                } else {
                    // a form outside the snapshot tool's own list: a fault of ours between the tool and the maker
                    w.stopped.set(true);
                    return;
                }
            }
        },
        _ => {
            // a signed number or a complex literal. A literal of one part under a minus sign (`-1`, `-1.5`, `-2j`):
            // the sign joined to the number's text, its int value, or its float's or complex's text. A literal of
            // two parts (a number added to or taken from an imaginary one, `1+2j`): the word `complex` alone, its
            // text null; neither part is read. A plus sign is not written.
            // `sign_written` is the sign the fact folds: of a signed number its own sign, `minus` or `plus`; of a
            // literal of two parts the sign written before its first part, or `none`.
            let signed = if ty == "BinOp" { w.t.node(n, "left").filter(|l| w.t.ty(*l) == "UnaryOp") } else { Some(n) };
            sign_written = s(match signed.and_then(|u| w.t.node(u, "op")).map(|o| w.t.ty(o)) {
                Some("USub") => "minus",
                Some("UAdd") => "plus",
                _ => "none",
            });
            let sign = w.t.node(n, "op").map(|o| w.t.ty(o)) == Some("USub");
            let inner = w.t.node(n, "operand").or_else(|| w.t.node(n, "right"));
            let ret = if ty == "BinOp" { "complex" } else { "int" };
            match inner.and_then(|i| w.t.scalar(i, "value")) {
                // the integer zero's one text is `0`, sign or no sign: a minus before a zero is the value zero
                Some(Value::Int(x)) if ty == "UnaryOp" => {
                    value_int = Value::Int(if sign && x != "0" { format!("-{x}") } else { x.clone() });
                    "int"
                }
                Some(v) if ty == "UnaryOp" && v.get("_float").is_some() => {
                    text = v.get("_float").and_then(Value::as_str).map_or(Value::Null, |x| s(&if sign { format!("-{x}") } else { x.to_string() }));
                    "float"
                }
                Some(v) if ty == "UnaryOp" && v.get("_int").is_some() => {
                    value_int = v.get("_int").and_then(Value::as_str).map_or(Value::Null, |x| Value::Int(if sign && x != "0" { format!("-{x}") } else { x.to_string() }));
                    "int"
                }
                Some(v) if ty == "UnaryOp" && v.get("_complex").is_some() => {
                    text = v.get("_complex").and_then(Value::as_str).map_or(Value::Null, |x| s(&if sign { format!("-{x}") } else { x.to_string() }));
                    "complex"
                }
                _ => ret,
            }
        }
    };
    // the item's place in the container that holds it
    let (parent, index, key_str, key_form) = if CONTAINERS.contains(&w.t.ty(p)) {
        let field = if w.t.ty(p) == "Dict" { "values" } else { "elts" };
        let holes = w.t.list_holes(p, field);
        let at = holes.iter().position(|h| *h == Some(n));
        let (ks, kf) = if w.t.ty(p) == "Dict" {
            let keys = w.t.list_holes(p, "keys");
            match at.and_then(|i| keys.get(i).copied()).flatten() {
                Some(k) => {
                    let ks = match (w.t.ty(k), w.t.scalar(k, "value")) {
                        ("Constant", Some(Value::Str(x))) => s(x),
                        _ => Value::Null,
                    };
                    (ks, s(w.form(k)))
                }
                None => (Value::Null, Value::Null),
            }
        } else {
            (Value::Null, Value::Null)
        };
        (w.id("syn.literal", p), at.and_then(|i| u32::try_from(i).ok()).map_or(Value::Null, int), ks, kf)
    } else {
        (Value::Null, Value::Null, Value::Null, Value::Null)
    };
    let item = !matches!(parent, Value::Null);
    let own = vec![
        ("literal_type", s(literal_type)),
        ("value_str", value_str),
        ("value_int", value_int),
        ("value_bool", value_bool),
        ("text", text),
        ("items", items),
        ("all_items_literal", all_items),
        ("parent", parent),
        ("index", index),
        ("key_str", key_str),
        ("key_form", key_form),
        ("has_spread", Value::Bool(has_spread)),
        ("sign_written", sign_written),
    ];
    w.push("syn.literal", n, own);
    w.bound_last(n, &["value_str", "value_int", "text", "key_str"]);
    // a literal that is no item of a display has the one enclosure fact a reference has: its parent alone
    if !item {
        w.enclose(n, false);
    }
}

fn parameter(w: &mut Walk, n: NodeId) {
    let Some(args) = w.t.parent(n) else { return };
    if w.t.ty(args) != "arguments" {
        return;
    }
    let Some(def) = w.t.parent(args) else { return };
    if !w.t.is(def, &FUNCS) {
        return;
    }
    let posonly = w.t.list(args, "posonlyargs");
    let plain = w.t.list(args, "args");
    let kwonly = w.t.list(args, "kwonlyargs");
    let vararg = w.t.node(args, "vararg");
    let kwarg = w.t.node(args, "kwarg");
    let mut all: Vec<(NodeId, &str)> = Vec::new();
    all.extend(posonly.iter().map(|a| (*a, "positional_only")));
    all.extend(plain.iter().map(|a| (*a, "positional_or_keyword")));
    all.extend(vararg.iter().map(|a| (*a, "var_positional")));
    all.extend(kwonly.iter().map(|a| (*a, "keyword_only")));
    all.extend(kwarg.iter().map(|a| (*a, "var_keyword")));
    let Some(at) = all.iter().position(|(a, _)| *a == n) else { return };
    let kind = all.iter().find(|(a, _)| *a == n).map_or("positional_or_keyword", |(_, k)| *k);
    // defaults align to the last positional parameters; keyword-only defaults hold holes
    let positional: Vec<NodeId> = posonly.iter().chain(plain.iter()).copied().collect();
    let defaults = w.t.list(args, "defaults");
    let default = if let Some(i) = positional.iter().position(|a| *a == n) {
        let skip = positional.len().saturating_sub(defaults.len());
        if i >= skip { defaults.get(i.saturating_sub(skip)).copied() } else { None }
    } else if let Some(i) = kwonly.iter().position(|a| *a == n) {
        w.t.list_holes(args, "kw_defaults").get(i).copied().flatten()
    } else {
        None
    };
    let default_ref = match default {
        Some(d) => w.name_node(d),
        None => Value::Null,
    };
    let own = vec![
        ("definition", w.id("syn.definition", def)),
        ("name", opt_s(w.t.str_of(n, "arg"))),
        ("parameter_kind", s(kind)),
        ("index", int(u32::try_from(at).unwrap_or(0))),
        ("has_default", Value::Bool(default.is_some())),
        ("default_form", default.map_or(Value::Null, |d| s(w.form(d)))),
        ("default", default_ref),
        ("has_annotation", Value::Bool(w.t.node(n, "annotation").is_some())),
    ];
    w.push("syn.parameter", n, own);
    w.bound_last(n, &["default_form", "default"]);
}

fn decorators(w: &mut Walk, def: NodeId) {
    for (i, d) in w.t.list(def, "decorator_list").into_iter().enumerate() {
        let is_call = w.t.ty(d) == "Call";
        let target = if is_call { w.t.node(d, "func").unwrap_or(d) } else { d };
        let mut own = vec![
            ("definition", w.id("syn.definition", def)),
            ("index", int(u32::try_from(i).unwrap_or(0))),
            ("is_call", Value::Bool(is_call)),
            ("form", s(w.form(d))),
        ];
        let parts = w.parts_of(target);
        own.extend(w.dotted_values(parts));
        w.push("syn.decorator", d, own);
        w.bound_last(d, &["dotted", "root", "last", "receiver", "receiver_last"]);
    }
}

fn class_bases(w: &mut Walk, class: NodeId) {
    let bases = w.t.list(class, "bases");
    let keywords = w.t.list(class, "keywords");
    let mut items: Vec<(NodeId, NodeId, Option<String>)> = bases.iter().map(|b| (*b, *b, None)).collect();
    for k in keywords {
        let v = w.t.node(k, "value").unwrap_or(k);
        items.push((k, v, w.t.str_of(k, "arg").map(str::to_string)));
    }
    for (i, (at, value, keyword)) in items.into_iter().enumerate() {
        let mut own = vec![
            ("class", w.id("syn.definition", class)),
            ("index", int(u32::try_from(i).unwrap_or(0))),
            ("is_keyword", Value::Bool(w.t.ty(at) == "keyword")),
            ("keyword", opt_s(keyword.as_deref())),
            ("form", s(w.form(value))),
        ];
        let parts = w.parts_of(value);
        own.extend(w.dotted_values(parts));
        w.push("syn.class_base", at, own);
        w.bound_last(at, &["keyword", "dotted", "root", "last", "receiver", "receiver_last"]);
    }
}

fn call(w: &mut Walk, n: NodeId) {
    let Some(scope) = w.scope_ref(n) else { return not_known(w, "syn.call", n) };
    let Some(func) = w.t.node(n, "func") else { return };
    let args = w.t.list(n, "args");
    let keywords = w.t.list(n, "keywords");
    let has_star = args.iter().any(|a| w.t.ty(*a) == "Starred");
    let has_double_star = keywords.iter().any(|k| w.t.str_of(*k, "arg").is_none());
    let positional = args.iter().filter(|a| w.t.ty(**a) != "Starred").count();
    let named = keywords.iter().filter(|k| w.t.str_of(**k, "arg").is_some()).count();
    let (Ok(positional), Ok(named)) = (u32::try_from(positional), u32::try_from(named)) else {
        w.overflow = true;
        return;
    };
    let attr = if w.t.ty(func) == "Attribute" { opt_s(w.t.str_of(func, "attr")) } else { Value::Null };
    let receiver_form = if w.t.ty(func) == "Attribute" {
        w.t.node(func, "value").map_or(Value::Null, |v| s(w.form(v)))
    } else {
        Value::Null
    };
    let awaited = w.t.parent(n).is_some_and(|p| w.t.ty(p) == "Await");
    let statement = match w.statement_of(n) {
        Some(st) => w.id("syn.statement", st),
        None => Value::Null,
    };
    let mut own = vec![
        ("scope", scope),
        ("callee_form", s(w.form(func))),
        ("positional", int(positional)),
        ("keywords", int(named)),
        ("attr", attr),
        ("receiver_form", receiver_form),
        ("has_star", Value::Bool(has_star)),
        ("has_double_star", Value::Bool(has_double_star)),
        ("awaited", Value::Bool(awaited)),
        ("statement", statement),
    ];
    let parts = w.parts_of(func);
    own.extend(w.dotted_values(parts));
    w.push("syn.call", n, own);
    w.bound_last(n, &["attr", "dotted", "root", "last", "receiver", "receiver_last"]);
    w.enclose(n, true);
    // S16: each item of the call's args, then each keyword
    let call_id = w.id("syn.call", n);
    for (i, a) in args.into_iter().enumerate() {
        let star = w.t.ty(a) == "Starred";
        argument(w, a, a, call_id.clone(), if star { None } else { u32::try_from(i).ok() }, None, star, false);
    }
    for k in keywords {
        let v = w.t.node(k, "value").unwrap_or(k);
        let name = w.t.str_of(k, "arg").map(str::to_string);
        let dstar = name.is_none();
        argument(w, k, v, call_id.clone(), None, name, false, dstar);
    }
}

#[allow(clippy::too_many_arguments)]
fn argument(w: &mut Walk, at: NodeId, value: NodeId, call: Value, position: Option<u32>, keyword: Option<String>, star: bool, dstar: bool) {
    let literal = if w.is_literal(value) || CONTAINERS.contains(&w.t.ty(value)) { w.id("syn.literal", value) } else { Value::Null };
    let value_ref = w.name_node(value);
    let mut own = vec![
        ("call", call),
        ("position", position.map_or(Value::Null, int)),
        ("keyword", opt_s(keyword.as_deref())),
        ("is_star", Value::Bool(star)),
        ("is_double_star", Value::Bool(dstar)),
        ("form", s(w.form(value))),
        ("literal", literal),
        ("value", value_ref),
    ];
    let parts = w.parts_of(value);
    own.extend(w.dotted_values(parts));
    w.push("syn.call_argument", at, own);
    w.bound_last(at, &["keyword", "literal", "dotted", "root", "last", "receiver", "receiver_last"]);
}

fn statement(w: &mut Walk, n: NodeId) {
    let Some(scope) = w.scope_ref(n) else { return not_known(w, "syn.statement", n) };
    let Some(p) = w.t.parent(n) else { return };
    let pty = w.t.ty(p).to_string();
    let mut owner_statement = Value::Null;
    let mut owner_definition = Value::Null;
    let mut branch = Value::Null;
    let mut case_irrefutable = Value::Null;
    let (field, list) = match pty.as_str() {
        "Module" => ("module", w.t.list(p, "body")),
        "ExceptHandler" | "match_case" => {
            let field = if pty == "ExceptHandler" { "handler_body" } else { "case_body" };
            if let Some(owner) = w.t.parent(p) {
                owner_statement = w.id("syn.statement", owner);
                let arms = w.t.list(owner, if pty == "ExceptHandler" { "handlers" } else { "cases" });
                branch = arms.iter().position(|a| *a == p).and_then(|i| u32::try_from(i).ok()).map_or(Value::Null, int);
            }
            (field, w.t.list(p, "body"))
        }
        _ => {
            let f = BODY_FIELDS.iter().find(|f| w.t.list(p, f).contains(&n)).copied().unwrap_or("body");
            if w.t.is(p, &DEFS) {
                owner_definition = w.id("syn.definition", p);
            } else {
                owner_statement = w.id("syn.statement", p);
            }
            (f, w.t.list(p, f))
        }
    };
    let at = list.iter().position(|x| *x == n);
    if pty == "match_case" && at == Some(0) {
        let pattern = w.t.node(p, "pattern");
        let guard = w.t.node(p, "guard");
        let irrefutable = guard.is_none() && pattern.is_some_and(|q| irrefutable(w, q));
        case_irrefutable = Value::Bool(irrefutable);
    }
    let is_last = at.is_some_and(|i| i.saturating_add(1) == list.len());
    let own = vec![
        ("statement_class", s(w.t.ty(n))),
        ("owner_statement", owner_statement),
        ("owner_definition", owner_definition),
        ("body_field", s(field)),
        ("branch", branch),
        ("case_irrefutable", case_irrefutable),
        ("index", int(at.and_then(|i| u32::try_from(i).ok()).unwrap_or(0))),
        ("is_last", Value::Bool(is_last)),
        ("scope", scope),
        // `first_on_line`: true where the statement's first token begins a logical line by the release's own
        // tokenizer over the bytes the parser read; false where a token of the same logical line stands before it;
        // null where the snapshot carries no such member for the statement. Read from the file's list: true where
        // the statement's own start (its fact's line and column) stands in it, false where it does not. Before the
        // first token of a logical line only indentation stands, one byte and one character each, so the list's
        // character columns are the tree's byte columns at every entry, and a start not first on its line is in
        // the list under neither unit.
        ("first_on_line", first_on_line(w, n)),
    ];
    w.push("syn.statement", n, own);
    w.enclose(n, true);
}

/// Whether a statement stands first on its logical line, by the file's list: null where the file has no list or the
/// statement no place.
fn first_on_line(w: &Walk, n: NodeId) -> Value {
    match (w.starts, w.t.pos(n)) {
        (Some(list), Some(p)) => Value::Bool(list.binary_search(&(p[0], p[1])).is_ok()),
        _ => Value::Null,
    }
}

/// A case pattern that matches every subject: a wildcard, a bare capture, or an or-pattern holding one.
fn irrefutable(w: &Walk, q: NodeId) -> bool {
    match w.t.ty(q) {
        "MatchAs" => w.t.node(q, "pattern").is_none(),
        "MatchOr" => w.t.list(q, "patterns").iter().any(|p| irrefutable(w, *p)),
        _ => false,
    }
}

fn exit(w: &mut Walk, n: NodeId) {
    let ty = w.t.ty(n).to_string();
    let (kind, value) = match ty.as_str() {
        "Return" => ("return", w.t.node(n, "value")),
        "Raise" => match (w.t.node(n, "exc"), w.t.node(n, "cause")) {
            (None, _) => ("bare_raise", None),
            (Some(e), Some(_)) => ("raise_from", Some(e)),
            (Some(e), None) => ("raise", Some(e)),
        },
        "Break" => ("break", None),
        _ => ("continue", None),
    };
    let parts = match value {
        Some(v) if ty == "Raise" => {
            let target = if w.t.ty(v) == "Call" { w.t.node(v, "func").unwrap_or(v) } else { v };
            w.parts_of(target)
        }
        _ => None,
    };
    let mut own = vec![
        ("exit_kind", s(kind)),
        ("statement", w.id("syn.statement", n)),
        ("value_form", value.map_or(Value::Null, |v| s(w.form(v)))),
    ];
    own.extend(w.dotted_values(parts));
    w.push("syn.exit", n, own);
    w.bound_last(n, &["dotted", "root", "last", "receiver", "receiver_last"]);
    w.enclose(n, true);
}

fn lambda_exit(w: &mut Walk, body: NodeId) {
    let mut own = vec![
        ("exit_kind", s("expression_body")),
        ("statement", Value::Null),
        ("value_form", s(w.form(body))),
    ];
    own.extend(w.dotted_values(None));
    w.push("syn.exit", body, own);
    w.enclose(body, true);
}

/// The comparison fact of a test. Its form word alone says what the fact is. For a comparison `left` names the
/// node of its left side and `right` that of its first comparator; for a negation `left` names its operand's node,
/// whatever its form, and `right` is null; for every other form both are null by rule, which never says the test has
/// no operand. So a `left` that is not null does not by itself mean a comparison. A boolean operation's operands are
/// told by the kind `pysyn.boolean_operand`, written here after the operation's own fact and its enclosure. Every node
/// with this fact has one enclosure at distance 1, its parent and field, written directly after the fact.
///
/// THE BOOLEAN OPERAND: it tells a boolean operation's operands by facts, one fact an operand in the order they are
/// written: the operation's node (this fact's `node`), the operand's index from 0, the operator (`and`, `or`), the
/// operation's count of operands, and the node fact at the operand, whatever its class, made where none stood (by
/// `name_node`, the function that names a negation's operand). A nested operation is one operand of the outer and
/// has operand facts of its own: nothing is flattened. A chain's comparators are not told by it. NO ABSENCE IS READ:
/// an operation with no operand facts in a document is a file not read or a gap, never an operation of no operands,
/// and a reader asks the file's outcome first. `count` and the facts agree by construction, so a reader that needs
/// "exactly two" tests `count`.
fn comparison(w: &mut Walk, n: NodeId) {
    let ty = w.t.ty(n).to_string();
    let op = w.t.node(n, "op").map(|o| w.t.ty(o).to_string()).unwrap_or_default();
    let test_form = match ty.as_str() {
        "Compare" => "compare",
        "BoolOp" if op == "And" => "bool_and",
        "BoolOp" => "bool_or",
        "UnaryOp" if op == "Not" => "not",
        _ => match w.form(n) {
            "name" => "name",
            "call" => "call",
            "attribute_chain" => "attribute_chain",
            "literal" => "literal",
            _ => "other",
        },
    };
    let ops = w.t.list(n, "ops");
    let operators = if ty == "Compare" { u32::try_from(ops.len()).unwrap_or(0) } else { 0 };
    let first_operator = ops.first().map_or(Value::Null, |o| s(w.t.ty(*o)));
    let (left, right) = if ty == "Compare" {
        let l = w.t.node(n, "left");
        let r = w.t.list(n, "comparators").first().copied();
        let lv = match l {
            Some(x) => w.name_node(x),
            None => Value::Null,
        };
        let rv = match r {
            Some(x) => w.name_node(x),
            None => Value::Null,
        };
        (lv, rv)
    } else if test_form == "not" {
        let lv = match w.t.node(n, "operand") {
            Some(x) => w.name_node(x),
            None => Value::Null,
        };
        (lv, Value::Null)
    } else {
        (Value::Null, Value::Null)
    };
    let polarity = Value::Bool(test_form != "not");
    let own = vec![
        ("test_form", s(test_form)),
        ("operators", int(operators)),
        ("first_operator", first_operator),
        ("left", left),
        ("right", right),
        ("polarity", polarity),
    ];
    w.push("pysyn.comparison", n, own);
    // its parent alone, directly after this fact: one equal to an enclosure the node has already is written once
    w.enclose(n, false);
    if ty == "BoolOp" {
        let operator = if op == "And" { "and" } else { "or" };
        let values = w.t.list(n, "values");
        let count = u32::try_from(values.len()).unwrap_or(0);
        for (i, x) in values.iter().enumerate() {
            let operand = w.name_node(*x);
            let own = vec![
                ("operation", int(w.ix(n))),
                ("index", int(u32::try_from(i).unwrap_or(0))),
                ("operator", s(operator)),
                ("count", int(count)),
                ("operand", operand),
            ];
            w.push("pysyn.boolean_operand", *x, own);
        }
    }
}
