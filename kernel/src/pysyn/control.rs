//! The maker `control`: one control-reach fact (`syn.control_reach`) for each statement fact handed to it, tied to
//! its statement by place. A known fact says three things of its statement, each a value of one definition stated
//! over the control graph of the statement's body: whether a path from the body's entry arrives at it (`reached`);
//! whether every normal path through the body passes it (`passed_on_every_normal_path`); whether no normal path
//! leaves the body past it (`no_normal_exit_past`). A body is a module, a function's body or a class's body; a
//! normal path leaves its body by a `return` or by its end, never by a raise that goes out of it. A path passes a
//! statement when it arrives at it: the first flag, where true, says that every normal path arrives at the
//! statement; it does not say that the statement ran to its end or that a test was decided. The fact is derived
//! and decides nothing: it has no judgement and no requirement's word, and nothing in it says that a statement
//! always runs, since any statement arrived at may raise.
//!
//! THE GRAPH. Each statement has a set of outcomes: next, break, continue, return, and "raised here", which every
//! statement arrived at has. A `return` returns; a `raise` has no normal outcome; `break` and `continue` are
//! themselves. An `if` has its two branches' outcomes, or one branch's where its test is a bare constant. A loop
//! turns its body's break into next and keeps its return; where it can end by its test (every `for`; a `while`
//! whose test is no bare constant of true truth) it goes on through its `else`. A try's body goes on through its
//! `else`; its handlers are entered from every statement of its body, at any depth, and from no statement of its
//! `else` or of a handler; its `finally` is entered on every outcome of the three, and gives that outcome back
//! where it ends by next, and its own outcomes where it does not. A `with` has its body's outcomes, and next
//! whenever a statement of its body is arrived at. A `match` has its cases' bodies' outcomes, and next unless its
//! last case is unguarded and matches every subject. Every other statement, a nested definition among them, goes
//! on to the next. A nested function's or class's body is a body of its own, read from its own entry; an
//! asynchronous function's body and a generator's are read as written, as any other function's. The flags speak
//! of the paths a body can take, and not of whether a suspended body is resumed.
//!
//! THE TWO FLAGS are read from a pair of outcome sets of the body: the outcomes of its paths that do not arrive at
//! the statement, and of those that do. The first flag is true where the first set holds neither next nor return;
//! the second where the second set holds neither. For a statement of a body with no normal path at all both
//! flags are true, the first because there is no normal path to quantify over. On a statement no path reaches,
//! `reached` is false and both flags are null.
//!
//! WHAT THE DEFINITION DOES NOT COVER is a gap and never a value. Where a body's own statements hold a starred
//! handler (`except*`); an `if`, `while` or `assert` test, or a case's guard, that names `__debug__`; such a test
//! made only of constants and operators and no bare constant; a case's guard that is a bare constant; a `while`
//! or `assert` test that is a bare constant of false truth; or such a test that is a bare constant whose value
//! the tree does not carry in a form of the snapshot tool's own list, every fact of that body is written not
//! known, each with one gap of the construct `syn.control_not_covered` at extent fact naming it: no value is
//! computed from a part of a tree. The maker reads no interpreter's mode and assumes none.
//!
//! WHAT IT READS: each file's tree, through the second stage's accessors, as the shape maker reads it; the checked
//! vocabulary list; and the statement facts made before it, for which statements stand and whether each is known.
//! A statement fact that is not known gives a control-reach fact not known, with that fact's own reason and one
//! gap of the same construct at extent fact naming it, its ground that statement fact. It reads no enclosure, exit
//! or literal fact, no file, no clock and no table, holds no state between calls, gives no fact an id and no gap
//! an index. Its facts follow the files' order and, in a file, the statement facts' order; its gaps follow its
//! facts. It stops only on a fault of ours: a kind or an operand the list does not declare as the code writes it;
//! a statement fact with no path, no node, or a node that is no statement of its file's tree; a count of facts
//! made that is not the count of statement facts handed.

use std::collections::BTreeMap;

use super::links::{Gap, PLACE, gap_fact, gap_keys, gap_kind, kind, made, not_known, own_id, stop};
use super::node_index;
use crate::json::Value;
use crate::k2::tree::Tree;
use crate::k2::NodeId;
use crate::trunk::step::{self, Handed, Input, Made, Returned, Status, Stop};

/// The kind made, the two kinds its facts name, and the kind it reads.
const REACH: &str = "syn.control_reach";
const STATEMENT: &str = "syn.statement";
const DEFINITION: &str = "syn.definition";

/// The one construct of this maker's gap, and its reason.
const NOT_COVERED: &str = "syn.control_not_covered";
const UNSUPPORTED: &str = "unsupported";

/// The outcomes of a statement, one bit each: next, break, continue, return, raised here.
const N: u8 = 1;
const B: u8 = 2;
const C: u8 = 4;
const R: u8 = 8;
const X: u8 = 16;

/// The classes that open a body.
const BODIES: [&str; 4] = ["Module", "FunctionDef", "AsyncFunctionDef", "ClassDef"];

/// The classes a test made only of constants and operators may hold: the constant, the operations over values, the
/// displays, and the operators' and the load context's own nodes.
const CLOSED: [&str; 42] = [
    "Constant", "UnaryOp", "BinOp", "BoolOp", "Compare", "IfExp", "Tuple", "List", "Set", "Dict", "JoinedStr",
    "FormattedValue", "Load",
    "Add", "Sub", "Mult", "MatMult", "Div", "Mod", "Pow", "LShift", "RShift", "BitOr", "BitXor", "BitAnd", "FloorDiv",
    "And", "Or", "Invert", "Not", "UAdd", "USub",
    "Eq", "NotEq", "Lt", "LtE", "Gt", "GtE", "Is", "IsNot", "In", "NotIn",
];

/// Where a statement stands under the statement that owns its list.
#[derive(Clone, Copy, PartialEq, Eq)]
enum Role {
    /// The owner's `body`.
    Body,
    /// The owner's `orelse`.
    Else,
    /// A try's `finalbody`.
    Last,
    /// A handler's or a case's body.
    Arm,
}

/// `v` where `c`, nothing otherwise.
fn when(c: bool, v: u8) -> u8 {
    if c { v } else { 0 }
}

/// `first`, and then `then` where `first` goes on to the next.
fn through(first: u8, then: u8) -> u8 {
    (first & !N) | when(first & N != 0, then)
}

/// A loop body's outcomes as its loop's: its return and its raise as they are, its break as next.
fn leaves(body: u8) -> u8 {
    (body & (R | X)) | when(body & B != 0, N)
}

/// Whether a number's text is zero: its digits before any exponent or imaginary mark, at least one, all `0`.
fn zero(text: &str) -> bool {
    let mantissa = text.split(['e', 'E', 'j', 'J']).next().unwrap_or("");
    let mut digits = mantissa.chars().filter(char::is_ascii_digit).peekable();
    digits.peek().is_some() && digits.all(|c| c == '0')
}

/// One file's graph: nothing outlives the call.
struct Graph<'a> {
    t: &'a Tree,
    /// Each statement's outcomes, by its arena number.
    out: BTreeMap<u32, u8>,
    /// The outcomes, next apart, of the statements before it in its list.
    before: BTreeMap<u32, u8>,
    /// The outcomes of the statements after it in its list, read as one sequence; next where it is the last.
    after: BTreeMap<u32, u8>,
    /// A list's outcomes read as one sequence, by its first statement.
    whole: BTreeMap<u32, u8>,
    /// Where it stands under its owner; none for a statement of a body's own list.
    role: BTreeMap<u32, Role>,
    /// Whether a path from its body's entry arrives at it.
    reached: BTreeMap<u32, bool>,
}

/// Truth of a Python constant as encoded by the snapshot producer.
pub(crate) fn constant_truth(t: &Tree, n: NodeId) -> Option<bool> {
    if t.ty(n) != "Constant" {
        return None;
    }
    match t.scalar(n, "value") {
        Some(Value::Bool(b)) => Some(*b),
        Some(Value::Null) | None => Some(false),
        Some(Value::Str(x)) => Some(!x.is_empty()),
        Some(Value::Int(x)) => Some(!zero(x)),
        Some(v) => {
            if v.get("_int").is_some() {
                Some(true)
            } else if let Some(Value::Str(x)) = v.get("_float") {
                Some(!zero(x))
            } else if let Some(Value::Str(x)) = v.get("_complex") {
                Some(!zero(x))
            } else if let Some(Value::Str(x)) = v.get("_bytes") {
                Some(!x.is_empty())
            } else if matches!(v.get("_ellipsis"), Some(Value::Bool(true))) {
                Some(true)
            } else {
                None
            }
        }
    }
}

impl Graph<'_> {
    /// The truth of a test that is a bare constant whose value the tree carries in a form of the snapshot tool's
    /// own list; none for any other test and for no test.
    fn truth(&self, test: Option<NodeId>) -> Option<bool> {
        constant_truth(self.t, test?)
    }

    /// Whether a test is made only of constants and operators.
    fn closed(&self, test: NodeId) -> bool {
        self.t.walk(test).iter().all(|n| CLOSED.contains(&self.t.ty(*n)))
    }

    /// Whether a test names `__debug__`.
    fn names_debug(&self, test: NodeId) -> bool {
        let t = self.t;
        t.walk(test).iter().any(|n| t.ty(*n) == "Name" && t.str_of(*n, "id") == Some("__debug__"))
    }

    /// The statement lists a statement owns, each with its role; none for a simple statement and for a definition.
    fn blocks(&self, s: NodeId) -> Vec<(Role, Vec<NodeId>)> {
        let t = self.t;
        match t.ty(s) {
            "If" | "While" | "For" | "AsyncFor" => {
                vec![(Role::Body, t.list(s, "body")), (Role::Else, t.list(s, "orelse"))]
            }
            "With" | "AsyncWith" => vec![(Role::Body, t.list(s, "body"))],
            "Try" | "TryStar" => {
                let mut v = vec![(Role::Body, t.list(s, "body"))];
                v.extend(t.list(s, "handlers").into_iter().map(|h| (Role::Arm, t.list(h, "body"))));
                v.push((Role::Else, t.list(s, "orelse")));
                v.push((Role::Last, t.list(s, "finalbody")));
                v
            }
            "Match" => t.list(s, "cases").into_iter().map(|c| (Role::Arm, t.list(c, "body"))).collect(),
            _ => Vec::new(),
        }
    }

    /// Whether a body's own statements hold a construct the definition does not cover.
    fn uncovered(&self, list: &[NodeId]) -> bool {
        let t = self.t;
        let mut found = false;
        for &s in list {
            let ty = t.ty(s);
            found |= ty == "TryStar";
            if matches!(ty, "If" | "While" | "Assert") {
                if let Some(q) = t.node(s, "test") {
                    let bare = t.ty(q) == "Constant";
                    found |= self.names_debug(q) || (!bare && self.closed(q));
                    // a bare constant whose value the tree does not carry: no value from a part of a tree
                    found |= bare && self.truth(Some(q)).is_none();
                    found |= bare && ty != "If" && self.truth(Some(q)) == Some(false);
                }
            }
            if ty == "Match" {
                for c in t.list(s, "cases") {
                    if let Some(g) = t.node(c, "guard") {
                        found |= self.names_debug(g) || self.closed(g);
                    }
                }
            }
            for (_, block) in self.blocks(s) {
                found |= self.uncovered(&block);
            }
        }
        found
    }

    /// A list's outcomes read as one sequence, as `seq` wrote them; next for a list of no statement.
    fn known(&self, list: &[NodeId]) -> u8 {
        list.first().map_or(N, |s| self.whole.get(&s.0).copied().unwrap_or(0))
    }

    /// Whether a loop can end by its test: every `for`, and a `while` whose test is no bare constant of true truth.
    fn ends(&self, s: NodeId) -> bool {
        self.t.ty(s) != "While" || self.truth(self.t.node(s, "test")) != Some(true)
    }

    /// Whether a case pattern matches every subject: a wildcard, a bare capture, or an or-pattern holding one.
    fn catches_all(&self, p: NodeId) -> bool {
        let t = self.t;
        match t.ty(p) {
            "MatchAs" => t.node(p, "pattern").is_none(),
            "MatchOr" => t.list(p, "patterns").iter().any(|q| self.catches_all(*q)),
            _ => false,
        }
    }

    /// Whether a match goes on to the next with no case taken: unless its last case is unguarded and matches every
    /// subject.
    fn falls(&self, s: NodeId) -> bool {
        let t = self.t;
        match t.list(s, "cases").last() {
            Some(c) => !(t.node(*c, "guard").is_none() && t.node(*c, "pattern").is_some_and(|p| self.catches_all(p))),
            None => true,
        }
    }

    /// The outcomes of a try's handlers, one left out where named.
    fn handled(&self, s: NodeId, but: Option<NodeId>) -> u8 {
        let t = self.t;
        t.list(s, "handlers")
            .into_iter()
            .filter(|h| Some(*h) != but)
            .fold(0, |o, h| o | self.known(&t.list(h, "body")))
    }

    /// The outcomes of a try's body, `else` and handlers, its `finally` apart.
    fn tried(&self, s: NodeId) -> u8 {
        let t = self.t;
        let body = self.known(&t.list(s, "body"));
        through(body, self.known(&t.list(s, "orelse"))) | when(body & X != 0, self.handled(s, None))
    }

    /// A try's outcomes from those of its body, `else` and handlers: through its `finally`, which is entered only
    /// where one of them is.
    fn finished(&self, s: NodeId, part: u8) -> u8 {
        when(part != 0, through(self.known(&self.t.list(s, "finalbody")), part))
    }

    /// A statement's outcomes, from those of the lists it owns.
    fn outcome(&self, s: NodeId) -> u8 {
        let t = self.t;
        match t.ty(s) {
            "Return" => R | X,
            "Raise" => X,
            "Break" => B | X,
            "Continue" => C | X,
            "If" => {
                let (body, orelse) = (self.known(&t.list(s, "body")), self.known(&t.list(s, "orelse")));
                X | match self.truth(t.node(s, "test")) {
                    Some(true) => body,
                    Some(false) => orelse,
                    None => body | orelse,
                }
            }
            "While" | "For" | "AsyncFor" => {
                X | leaves(self.known(&t.list(s, "body"))) | when(self.ends(s), self.known(&t.list(s, "orelse")))
            }
            "Try" | "TryStar" => X | self.finished(s, self.tried(s)),
            "With" | "AsyncWith" => {
                let body = self.known(&t.list(s, "body"));
                X | body | when(body & X != 0, N)
            }
            "Match" => {
                let cases = t.list(s, "cases").into_iter().fold(0, |o, c| o | self.known(&t.list(c, "body")));
                X | cases | when(self.falls(s), N)
            }
            _ => N | X,
        }
    }

    /// One list read as a sequence: each statement's outcomes, the outcomes before and after each, and the list's.
    fn seq(&mut self, list: &[NodeId]) -> u8 {
        let mut outs: Vec<u8> = Vec::with_capacity(list.len());
        let mut acc = 0u8;
        let mut live = true;
        for &s in list {
            self.before.insert(s.0, acc);
            for (role, block) in self.blocks(s) {
                for x in &block {
                    self.role.insert(x.0, role);
                }
                self.seq(&block);
            }
            let o = self.outcome(s);
            self.out.insert(s.0, o);
            outs.push(o);
            if live {
                acc |= o & !N;
                live = o & N != 0;
            }
        }
        let mut tail = N;
        for (&s, &o) in list.iter().zip(outs.iter()).rev() {
            self.after.insert(s.0, tail);
            tail = through(o, tail);
        }
        if let Some(first) = list.first() {
            self.whole.insert(first.0, tail);
        }
        tail
    }

    /// Whether a path from the body's entry arrives at each statement of a list, entered or not.
    fn arrive(&mut self, list: &[NodeId], entered: bool) {
        let t = self.t;
        let mut live = entered;
        for &s in list {
            self.reached.insert(s.0, live);
            match t.ty(s) {
                "If" => {
                    let truth = self.truth(t.node(s, "test"));
                    self.arrive(&t.list(s, "body"), live && truth != Some(false));
                    self.arrive(&t.list(s, "orelse"), live && truth != Some(true));
                }
                "While" | "For" | "AsyncFor" => {
                    let ends = self.ends(s);
                    self.arrive(&t.list(s, "body"), live);
                    self.arrive(&t.list(s, "orelse"), live && ends);
                }
                "Try" | "TryStar" => {
                    let body = t.list(s, "body");
                    let b = self.known(&body);
                    self.arrive(&body, live);
                    for h in t.list(s, "handlers") {
                        self.arrive(&t.list(h, "body"), live && b & X != 0);
                    }
                    self.arrive(&t.list(s, "orelse"), live && b & N != 0);
                    self.arrive(&t.list(s, "finalbody"), live);
                }
                "With" | "AsyncWith" => self.arrive(&t.list(s, "body"), live),
                "Match" => {
                    for c in t.list(s, "cases") {
                        self.arrive(&t.list(c, "body"), live);
                    }
                }
                _ => {}
            }
            live = live && self.out.get(&s.0).copied().unwrap_or(0) & N != 0;
        }
    }

    /// The pair of a list as its owner's: the outcomes of the owner's paths that do not arrive at the statement
    /// and of those that do, from the same pair of the one list of the owner's that holds it (`a`, `p`): the list
    /// in `role` under `holder` (the owner itself, or its handler or case). The owner's own arrival is a raise of a
    /// path that did not arrive at the statement.
    fn lifted(&self, owner: NodeId, holder: NodeId, role: Role, a: u8, p: u8) -> (u8, u8) {
        let t = self.t;
        let (body, orelse) = (self.known(&t.list(owner, "body")), self.known(&t.list(owner, "orelse")));
        match t.ty(owner) {
            "If" => {
                let other = if role == Role::Body { orelse } else { body };
                (X | a | when(self.truth(t.node(owner, "test")).is_none(), other), p)
            }
            "While" | "For" | "AsyncFor" => {
                if role == Role::Body {
                    // a pass that arrived may be followed by any later pass, and by the loop's end
                    let end = when(self.ends(owner), orelse);
                    let again = p & (N | C) != 0;
                    (X | leaves(a) | end, leaves(p) | when(again, leaves(a | p) | end))
                } else {
                    (X | leaves(body) | a, p)
                }
            }
            "Try" | "TryStar" => {
                if role == Role::Last {
                    let part = self.tried(owner);
                    return (X | through(a, part), through(p, part));
                }
                let (ta, tp) = match role {
                    Role::Body => {
                        let caught = |o: u8| through(o, orelse) | when(o & X != 0, self.handled(owner, None));
                        (caught(a), caught(p))
                    }
                    Role::Else => ((body & !N) | when(body & X != 0, self.handled(owner, None)) | a, p),
                    _ => (through(body, orelse) | self.handled(owner, Some(holder)) | a, p),
                };
                (X | self.finished(owner, ta), self.finished(owner, tp))
            }
            "With" | "AsyncWith" => (X | a | when(a & X != 0, N), p | when(p & X != 0, N)),
            "Match" => {
                let others = t
                    .list(owner, "cases")
                    .into_iter()
                    .filter(|c| *c != holder)
                    .fold(0, |o, c| o | self.known(&t.list(c, "body")));
                (X | a | others | when(self.falls(owner), N), p)
            }
            _ => (a, p),
        }
    }

    /// The pair of a reached statement over its whole body: the outcomes of the body's paths that do not arrive at
    /// it, and of those that do. None where the statement is no statement of a list of that body: a fault of ours.
    fn pair(&self, s: NodeId, opener: NodeId) -> Option<(u8, u8)> {
        let t = self.t;
        let mut avoid = *self.before.get(&s.0)?;
        let mut pass = through(*self.out.get(&s.0)?, *self.after.get(&s.0)?);
        let mut cur = s;
        loop {
            let holder = t.parent(cur)?;
            let owner = if t.is(holder, &["ExceptHandler", "match_case"]) { t.parent(holder)? } else { holder };
            if owner == opener {
                return Some((avoid, pass));
            }
            let role = *self.role.get(&cur.0)?;
            let (a, p) = self.lifted(owner, holder, role, avoid, pass);
            let after = *self.after.get(&owner.0)?;
            avoid = *self.before.get(&owner.0)? | through(a, after);
            pass = through(p, after);
            cur = owner;
        }
    }
}

/// The step: the control-reach facts of every file with a tree, in the files' order, then their gaps.
pub fn make(given: &Handed) -> Returned {
    let Input::Py(p) = given.input else { return Err(Stop) };
    let kinds = given.kinds;
    let statement = kind(kinds, STATEMENT).map_err(stop)?;
    let at = |name: &str| statement.operands.iter().position(|o| o.name == name);
    let Some(path_at) = at("path") else { return Err(Stop) };
    // the statement facts, in the order made, by their file
    let mut by_file: BTreeMap<&str, Vec<&Made>> = BTreeMap::new();
    let mut handed: usize = 0;
    for m in given.made.iter().filter(|m| m.kind == STATEMENT) {
        let Some(Value::Str(path)) = m.values.get(path_at) else { return Err(Stop) };
        by_file.entry(path.as_str()).or_default().push(m);
        handed = handed.checked_add(1).ok_or(Stop)?;
    }
    let mut facts: Vec<Made> = Vec::new();
    let mut gaps: Vec<Made> = Vec::new();
    for (path, id) in p.loaded.view.trees.iter() {
        let Some(tree) = p.loaded.arenas.get(id) else { continue };
        let path: &str = path;
        let Some(statements) = by_file.get(path) else { continue };
        file(given, path, tree, statements, &mut facts, &mut gaps)?;
    }
    // total over the statement facts handed: one fact each, and none of a file with no tree
    if facts.len() != handed {
        return Err(Stop);
    }
    facts.extend(gaps);
    Ok(facts)
}

/// One file: its graph, then one fact for each of its statement facts, and the gaps of the facts not covered.
fn file(
    h: &Handed,
    path: &str,
    tree: &Tree,
    statements: &[&Made],
    facts: &mut Vec<Made>,
    gaps: &mut Vec<Made>,
) -> Result<(), Stop> {
    let kinds = h.kinds;
    let reach = kind(kinds, REACH).map_err(stop)?;
    let statement = kind(kinds, STATEMENT).map_err(stop)?;
    let gap = gap_kind(kinds).map_err(stop)?;
    let keys = gap_keys(gap).map_err(stop)?;
    let index = node_index::number(tree).ok_or(Stop)?;
    let back: BTreeMap<u32, NodeId> = index.iter().map(|(arena, ix)| (*ix, NodeId(*arena))).collect();
    let mut g = Graph {
        t: tree,
        out: BTreeMap::new(),
        before: BTreeMap::new(),
        after: BTreeMap::new(),
        whole: BTreeMap::new(),
        role: BTreeMap::new(),
        reached: BTreeMap::new(),
    };
    // each body from its own entry; whether it holds a construct the definition does not cover
    let mut uncovered: BTreeMap<u32, bool> = BTreeMap::new();
    for n in tree.walk(NodeId(0)) {
        if tree.is(n, &BODIES) {
            let body = tree.list(n, "body");
            g.seq(&body);
            g.arrive(&body, true);
            uncovered.insert(n.0, g.uncovered(&body));
        }
    }
    let at = |name: &str| statement.operands.iter().position(|o| o.name == name);
    for m in statements {
        let value = |name: &str| at(name).and_then(|i| m.values.get(i)).cloned().unwrap_or(Value::Null);
        let node = value("node");
        let s = match &node {
            Value::Int(x) => x.parse::<u32>().ok().and_then(|ix| back.get(&ix)).copied().ok_or(Stop)?,
            _ => return Err(Stop),
        };
        if !g.out.contains_key(&s.0) {
            return Err(Stop);
        }
        let mut own: Vec<(&str, Value)> = vec![("path", Value::Str(path.to_string())), ("node", node.clone())];
        let me = own_id(kinds, reach, &own).map_err(stop)?;
        // the statement fact's own id: the value of the operand that names it, and the ground of a gap met at it
        let named = step::fact_id(kinds, STATEMENT, &[Value::Str(path.to_string()), node])?;
        let mut opener = tree.parent(s).ok_or(Stop)?;
        while !tree.is(opener, &BODIES) {
            opener = tree.parent(opener).ok_or(Stop)?;
        }
        // not known: a statement fact that is not known, with that fact's reason and the fact as the gap's ground;
        // or a statement of a body that holds a construct the definition does not cover
        let cause: Option<(String, Option<(String, Option<String>)>)> = match &m.status {
            Status::Uncertain(reason) => {
                Some((reason.id().to_string(), Some((STATEMENT.to_string(), Some(named.clone())))))
            }
            Status::Known if uncovered.get(&opener.0).copied().unwrap_or(false) => {
                Some((UNSUPPORTED.to_string(), None))
            }
            Status::Known => None,
        };
        if let Some((reason, met_by)) = cause {
            let hole = Gap {
                construct: NOT_COVERED.to_string(),
                withheld: REACH,
                place: PLACE
                    .iter()
                    .map(|n| (*n, if *n == "path" { Value::Str(path.to_string()) } else { value(*n) }))
                    .collect(),
                fact: me,
                field: None,
                cap: None,
                met_by,
                reason,
            };
            facts.push(made(reach, not_known(&hole).map_err(stop)?, own).map_err(stop)?);
            gaps.push(gap_fact(gap, &keys, &hole).map_err(stop)?);
            continue;
        }
        let reached = g.reached.get(&s.0).copied().ok_or(Stop)?;
        let (passed, no_exit) = if reached {
            let (avoid, pass) = g.pair(s, opener).ok_or(Stop)?;
            (Value::Bool(avoid & (N | R) == 0), Value::Bool(pass & (N | R) == 0))
        } else {
            (Value::Null, Value::Null)
        };
        let body = if tree.ty(opener) == "Module" {
            Value::Null
        } else {
            let ix = index.get(&opener.0).copied().ok_or(Stop)?;
            Value::Str(step::fact_id(kinds, DEFINITION, &[Value::Str(path.to_string()), Value::Int(format!("{ix}"))])?)
        };
        for name in ["line", "col", "end_line", "end_col"] {
            own.push((name, value(name)));
        }
        own.push(("body", body));
        own.push(("statement", Value::Str(named)));
        own.push(("reached", Value::Bool(reached)));
        own.push(("passed_on_every_normal_path", passed));
        own.push(("no_normal_exit_past", no_exit));
        own.push(("language", Value::Str("python".to_string())));
        facts.push(made(reach, Status::Known, own).map_err(stop)?);
    }
    Ok(())
}
