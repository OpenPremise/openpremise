//! CPython 3.14.8's own texts the old core puts in refusals: `ast.dump(node)` (Lib/ast.py `dump`, with
//! annotate_fields=True, include_attributes=False, indent=None, show_empty=False), `ast.unparse(node)`
//! (Lib/_ast_unparse.py) for all 29 expression classes and arg, arguments, comprehension and keyword, and `repr()` of
//! the constants they print. The field arities `ast.dump` needs (optional, list, required) come from a pinned 3.14.8
//! ASDL table, a K3 data file added with the first dump commit.
//!
//! The table is kernel/tables/ASDL-3.14.8.json: every concrete node class of 3.14.8's `ast` module (the 119 the
//! snapshot schema lists), its `_fields` in order, each with the arity `dump` tests: `?` when `getattr(cls, name, ...)
//! is None` (a None value is omitted), `*` when `cls._field_types[name].__origin__ is list` (an empty list is
//! omitted), `""` otherwise. The tree holds the file only, and no check of it against 3.14.8's `ast` module.
//!
//! Strings: a str repr is K1's (`k1::pyrepr::str_repr`): ASCII only, since a code point above U+007F needs
//! `str.isprintable` from the Unicode database, which K3 does not port; such a text is outside K3's subset. Identifiers
//! are written raw by `ast.unparse` and need no printability. A lone surrogate never reaches here: the snapshot tool
//! cannot encode one and K1's reader refuses a `\udXXX` sequence, so the input has no snapshot at all (SPEC T19).
//!
//! Depth: `dump` and `unparse` recurse once per node level. K3 does not model CPython's frame limit: on an input
//! nested past it the previous implementation raises RecursionError and has no artifact, and K3, where the input has
//! a snapshot, writes one.

use std::collections::BTreeMap;
use std::sync::OnceLock;

use super::{K3Result, Stop};
use crate::json::{self, Value};
use crate::k2::{NodeId, Tree};

const ASDL: &str = include_str!(concat!(env!("CARGO_MANIFEST_DIR"), "/tables/ASDL-3.14.8.json"));

/// A field's arity in the ASDL table.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum Arity {
    One,
    Opt,
    List,
}

/// class -> its fields in `_fields` order with their arities.
fn asdl() -> &'static BTreeMap<String, Vec<(String, Arity)>> {
    static TABLE: OnceLock<BTreeMap<String, Vec<(String, Arity)>>> = OnceLock::new();
    TABLE.get_or_init(|| {
        let doc = json::parse(ASDL.as_bytes()).expect("the pinned ASDL table is JSON");
        let mut out = BTreeMap::new();
        let Some(Value::Obj(classes)) = doc.get("classes") else { panic!("the pinned ASDL table has classes") };
        for (name, fields) in classes {
            let Value::Arr(fields) = fields else { panic!("an ASDL class lists its fields") };
            let mut fs = Vec::with_capacity(fields.len());
            for f in fields {
                let (Some(n), Some(a)) = (f_at(f, 0), f_at(f, 1)) else { panic!("an ASDL field is [name, arity]") };
                let a = match a {
                    "" => Arity::One,
                    "?" => Arity::Opt,
                    "*" => Arity::List,
                    _ => panic!("an ASDL arity is '', '?' or '*'"),
                };
                fs.push((n.to_string(), a));
            }
            out.insert(name.clone(), fs);
        }
        out
    })
}

fn f_at(v: &Value, i: usize) -> Option<&str> {
    match v {
        Value::Arr(a) => a.get(i).and_then(Value::as_str),
        _ => None,
    }
}

const OUTSIDE_TABLE: Stop = Stop::Outside("a node class outside the 3.14.8 ASDL table");
const OUTSIDE_CONSTANT: Stop = Stop::Outside("a constant outside the snapshot's tags");
const OUTSIDE_PRINTABLE: Stop = Stop::Outside("a str repr needing Unicode printability");

/// How a str leaf is written: CPython's repr, or (for `dump_eq` only) an injective stand-in that needs no Unicode
/// database: ASCII as repr writes it, every other code point raw.
#[derive(Clone, Copy, PartialEq, Eq)]
enum Strs {
    Repr,
    Raw,
}

/// `ast.dump(node)`: `Class(field=value, ...)` over `_fields` in order; a None field whose class default is None and
/// an empty list in a list field are omitted; `Constant(value=None)` is kept; positions are not dumped.
pub fn dump(t: &Tree, n: NodeId) -> K3Result<String> {
    let mut out = String::new();
    dump_node(t, n, Strs::Repr, &mut out)?;
    Ok(out)
}

/// `ast.dump(a) == ast.dump(b)` (x:412): structural equality without positions, constants by type and repr.
pub fn dump_eq(ta: &Tree, a: NodeId, tb: &Tree, b: NodeId) -> K3Result<bool> {
    // dump is injective on trees, and so is the stand-in, so the two texts are equal exactly when CPython's are
    let (mut x, mut y) = (String::new(), String::new());
    dump_node(ta, a, Strs::Raw, &mut x)?;
    dump_node(tb, b, Strs::Raw, &mut y)?;
    Ok(x == y)
}

/// Lib/ast.py dump's `_format` for a node, with indent=None (so `allsimple` changes nothing) and keywords always on.
fn dump_node(t: &Tree, n: NodeId, strs: Strs, out: &mut String) -> K3Result<()> {
    let ty = t.ty(n);
    let fields = asdl().get(ty).ok_or(OUTSIDE_TABLE)?;
    out.push_str(ty);
    out.push('(');
    let mut first = true;
    for (name, arity) in fields {
        let mut sep = |out: &mut String| {
            if !first {
                out.push_str(", ");
            }
            first = false;
            out.push_str(name);
            out.push('=');
        };
        if let Some(c) = t.node(n, name) {
            sep(out);
            dump_node(t, c, strs, out)?;
            continue;
        }
        match t.scalar(n, name) {
            // getattr raises AttributeError: the field is skipped (a parsed tree has every field)
            None => {}
            Some(Value::Null) if *arity == Arity::Opt => {}
            Some(Value::Arr(items)) => {
                if items.is_empty() && *arity == Arity::List {
                    continue;
                }
                sep(out);
                let holes = t.list_holes(n, name);
                out.push('[');
                for (i, it) in items.iter().enumerate() {
                    if i > 0 {
                        out.push_str(", ");
                    }
                    match holes.get(i).copied().flatten() {
                        Some(c) => dump_node(t, c, strs, out)?,
                        None => leaf(it, strs, out)?,
                    }
                }
                out.push(']');
            }
            Some(v) => {
                sep(out);
                leaf(v, strs, out)?;
            }
        }
    }
    out.push(')');
    Ok(())
}

/// `repr(value)` of a plain field value as dump prints it.
fn leaf(v: &Value, strs: Strs, out: &mut String) -> K3Result<()> {
    match v {
        Value::Null => out.push_str("None"),
        Value::Bool(true) => out.push_str("True"),
        Value::Bool(false) => out.push_str("False"),
        Value::Int(s) => out.push_str(s),
        Value::Str(s) => match strs {
            Strs::Repr => out.push_str(&str_repr(s)?),
            Strs::Raw => raw_repr(s, out),
        },
        Value::Arr(items) => {
            out.push('[');
            for (i, x) in items.iter().enumerate() {
                if i > 0 {
                    out.push_str(", ");
                }
                leaf(x, strs, out)?;
            }
            out.push(']');
        }
        Value::Obj(_) => match tagged(v)? {
            Tagged::Int(s) | Tagged::Float(s) | Tagged::Complex(s) => out.push_str(s),
            Tagged::Bytes(hex) => out.push_str(&bytes_repr(hex)?),
            Tagged::Ellipsis => out.push_str("Ellipsis"),
        },
    }
    Ok(())
}

/// A tagged constant of the snapshot's node form.
enum Tagged<'a> {
    Int(&'a str),
    Float(&'a str),
    Complex(&'a str),
    Bytes(&'a str),
    Ellipsis,
}

fn tagged(v: &Value) -> K3Result<Tagged<'_>> {
    let Value::Obj(m) = v else { return Err(OUTSIDE_CONSTANT) };
    let [(k, x)] = m.as_slice() else { return Err(OUTSIDE_CONSTANT) };
    Ok(match (k.as_str(), x) {
        ("_int", Value::Str(s)) => Tagged::Int(s),
        ("_float", Value::Str(s)) => Tagged::Float(s),
        ("_complex", Value::Str(s)) => Tagged::Complex(s),
        ("_bytes", Value::Str(s)) => Tagged::Bytes(s),
        ("_ellipsis", Value::Bool(true)) => Tagged::Ellipsis,
        _ => return Err(OUTSIDE_CONSTANT),
    })
}

/// The injective stand-in for repr in `dump_eq`: repr's quoting for ASCII, other code points raw.
fn raw_repr(s: &str, out: &mut String) {
    let quote = if s.contains('\'') && !s.contains('"') { '"' } else { '\'' };
    out.push(quote);
    for c in s.chars() {
        match c {
            '\\' => out.push_str("\\\\"),
            '\t' => out.push_str("\\t"),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            c if c == quote => {
                out.push('\\');
                out.push(c);
            }
            c if (c as u32) < 0x20 || c as u32 == 0x7f => out.push_str(&format!("\\x{:02x}", c as u32)),
            c => out.push(c),
        }
    }
    out.push(quote);
}

/// `ast.unparse(node)` for the 29 expression classes and arg, arguments, comprehension and keyword; Outside for any
/// other class.
pub fn unparse(t: &Tree, n: NodeId) -> K3Result<String> {
    let mut u = Unparser { t, out: String::new() };
    u.top(n)?;
    Ok(u.out)
}

/// `repr(s)` of a str: Outside when it needs Unicode printability (a code point above U+007F), as K1's pyrepr.
pub fn str_repr(s: &str) -> K3Result<String> {
    crate::k1::pyrepr::str_repr(s).map_err(|_| OUTSIDE_PRINTABLE)
}

/// `repr(b)` of a bytes constant, from the snapshot's lowercase hex.
pub fn bytes_repr(hex: &str) -> K3Result<String> {
    let h = hex.as_bytes();
    if !h.len().is_multiple_of(2) {
        return Err(OUTSIDE_CONSTANT);
    }
    let digit = |c: u8| match c {
        b'0'..=b'9' => Ok(c - b'0'),
        b'a'..=b'f' => Ok(c - b'a' + 10),
        _ => Err(OUTSIDE_CONSTANT),
    };
    let mut bytes = Vec::with_capacity(h.len() / 2);
    for p in h.chunks(2) {
        bytes.push(digit(p[0])? << 4 | digit(p[1])?);
    }
    // Objects/bytesobject.c PyBytes_Repr with smartquotes
    let quote = if bytes.contains(&b'\'') && !bytes.contains(&b'"') { b'"' } else { b'\'' };
    let mut out = String::with_capacity(bytes.len() + 3);
    out.push('b');
    out.push(quote as char);
    for &b in &bytes {
        match b {
            b'\\' => out.push_str("\\\\"),
            b'\t' => out.push_str("\\t"),
            b'\n' => out.push_str("\\n"),
            b'\r' => out.push_str("\\r"),
            b if b == quote => {
                out.push('\\');
                out.push(b as char);
            }
            b if !(0x20..0x7f).contains(&b) => out.push_str(&format!("\\x{b:02x}")),
            b => out.push(b as char),
        }
    }
    out.push(quote as char);
    Ok(out)
}

// ---------------------------------------------------------------------------------------------------------------------
// ast.unparse: a transcription of Lib/_ast_unparse.py (3.14.8) for the expression classes and the four helper classes
// expressions hold (keyword, comprehension, arguments, arg). The K3 sites unparse only expressions: R3's constructor
// Call (x:338), R11's decorator (cap:194) and a settings-flag `if` test (x:137); a Call's arguments and a decorator can
// be any expression, so every expression class is reachable. A statement, a module, a pattern, a type parameter and the
// other non-expression classes cannot reach a K3 site and are refused by name.

/// `_Precedence` (an IntEnum: BOR is an alias of EXPR, so BXOR is 10).
mod prec {
    pub const NAMED_EXPR: u8 = 1;
    pub const TUPLE: u8 = 2;
    pub const YIELD: u8 = 3;
    pub const TEST: u8 = 4;
    pub const OR: u8 = 5;
    pub const AND: u8 = 6;
    pub const NOT: u8 = 7;
    pub const CMP: u8 = 8;
    pub const EXPR: u8 = 9;
    pub const BOR: u8 = 9;
    pub const BXOR: u8 = 10;
    pub const BAND: u8 = 11;
    pub const SHIFT: u8 = 12;
    pub const ARITH: u8 = 13;
    pub const TERM: u8 = 14;
    pub const FACTOR: u8 = 15;
    pub const POWER: u8 = 16;
    pub const AWAIT: u8 = 17;
    pub const ATOM: u8 = 18;

    /// `_Precedence.next()`: one up, ATOM stays ATOM.
    pub fn next(p: u8) -> u8 {
        if p < ATOM { p + 1 } else { p }
    }
}

/// The classes `unparse` refuses by name, with the exit-2 text naming each.
pub(crate) const UNPARSE_REFUSED: &[(&str, &str)] = &[
    // mod
    ("Module", "ast.unparse of a Module node"),
    ("Interactive", "ast.unparse of a Interactive node"),
    ("Expression", "ast.unparse of a Expression node"),
    ("FunctionType", "ast.unparse of a FunctionType node"),
    // stmt
    ("FunctionDef", "ast.unparse of a FunctionDef node"),
    ("AsyncFunctionDef", "ast.unparse of a AsyncFunctionDef node"),
    ("ClassDef", "ast.unparse of a ClassDef node"),
    ("Return", "ast.unparse of a Return node"),
    ("Delete", "ast.unparse of a Delete node"),
    ("Assign", "ast.unparse of a Assign node"),
    ("TypeAlias", "ast.unparse of a TypeAlias node"),
    ("AugAssign", "ast.unparse of a AugAssign node"),
    ("AnnAssign", "ast.unparse of a AnnAssign node"),
    ("For", "ast.unparse of a For node"),
    ("AsyncFor", "ast.unparse of a AsyncFor node"),
    ("While", "ast.unparse of a While node"),
    ("If", "ast.unparse of a If node"),
    ("With", "ast.unparse of a With node"),
    ("AsyncWith", "ast.unparse of a AsyncWith node"),
    ("Match", "ast.unparse of a Match node"),
    ("Raise", "ast.unparse of a Raise node"),
    ("Try", "ast.unparse of a Try node"),
    ("TryStar", "ast.unparse of a TryStar node"),
    ("Assert", "ast.unparse of a Assert node"),
    ("Import", "ast.unparse of a Import node"),
    ("ImportFrom", "ast.unparse of a ImportFrom node"),
    ("Global", "ast.unparse of a Global node"),
    ("Nonlocal", "ast.unparse of a Nonlocal node"),
    ("Expr", "ast.unparse of a Expr node"),
    ("Pass", "ast.unparse of a Pass node"),
    ("Break", "ast.unparse of a Break node"),
    ("Continue", "ast.unparse of a Continue node"),
    // the other non-expression classes
    ("ExceptHandler", "ast.unparse of a ExceptHandler node"),
    ("alias", "ast.unparse of a alias node"),
    ("withitem", "ast.unparse of a withitem node"),
    ("match_case", "ast.unparse of a match_case node"),
    ("MatchValue", "ast.unparse of a MatchValue node"),
    ("MatchSingleton", "ast.unparse of a MatchSingleton node"),
    ("MatchSequence", "ast.unparse of a MatchSequence node"),
    ("MatchMapping", "ast.unparse of a MatchMapping node"),
    ("MatchClass", "ast.unparse of a MatchClass node"),
    ("MatchStar", "ast.unparse of a MatchStar node"),
    ("MatchAs", "ast.unparse of a MatchAs node"),
    ("MatchOr", "ast.unparse of a MatchOr node"),
    ("TypeVar", "ast.unparse of a TypeVar node"),
    ("ParamSpec", "ast.unparse of a ParamSpec node"),
    ("TypeVarTuple", "ast.unparse of a TypeVarTuple node"),
    ("TypeIgnore", "ast.unparse of a TypeIgnore node"),
    // contexts and operators (generic_visit writes nothing for them), and the classes the 3.14 parser never makes
    ("Load", "ast.unparse of a Load node"),
    ("Store", "ast.unparse of a Store node"),
    ("Del", "ast.unparse of a Del node"),
    ("And", "ast.unparse of a And node"),
    ("Or", "ast.unparse of a Or node"),
    ("Add", "ast.unparse of a Add node"),
    ("Sub", "ast.unparse of a Sub node"),
    ("Mult", "ast.unparse of a Mult node"),
    ("MatMult", "ast.unparse of a MatMult node"),
    ("Div", "ast.unparse of a Div node"),
    ("Mod", "ast.unparse of a Mod node"),
    ("Pow", "ast.unparse of a Pow node"),
    ("LShift", "ast.unparse of a LShift node"),
    ("RShift", "ast.unparse of a RShift node"),
    ("BitOr", "ast.unparse of a BitOr node"),
    ("BitXor", "ast.unparse of a BitXor node"),
    ("BitAnd", "ast.unparse of a BitAnd node"),
    ("FloorDiv", "ast.unparse of a FloorDiv node"),
    ("Invert", "ast.unparse of a Invert node"),
    ("Not", "ast.unparse of a Not node"),
    ("UAdd", "ast.unparse of a UAdd node"),
    ("USub", "ast.unparse of a USub node"),
    ("Eq", "ast.unparse of a Eq node"),
    ("NotEq", "ast.unparse of a NotEq node"),
    ("Lt", "ast.unparse of a Lt node"),
    ("LtE", "ast.unparse of a LtE node"),
    ("Gt", "ast.unparse of a Gt node"),
    ("GtE", "ast.unparse of a GtE node"),
    ("Is", "ast.unparse of a Is node"),
    ("IsNot", "ast.unparse of a IsNot node"),
    ("In", "ast.unparse of a In node"),
    ("NotIn", "ast.unparse of a NotIn node"),
    ("AugLoad", "ast.unparse of a AugLoad node"),
    ("AugStore", "ast.unparse of a AugStore node"),
    ("Param", "ast.unparse of a Param node"),
    ("Suite", "ast.unparse of a Suite node"),
    ("Index", "ast.unparse of a Index node"),
    ("ExtSlice", "ast.unparse of a ExtSlice node"),
];

const INFSTR: &str = "1e309";
const SINGLE_QUOTES: [&str; 2] = ["'", "\""];
const MULTI_QUOTES: [&str; 2] = ["\"\"\"", "'''"];
const ALL_QUOTES: [&str; 4] = ["'", "\"", "\"\"\"", "'''"];
const OUTSIDE_FSTRING: Stop = Stop::Outside("an f-string part the 3.14.8 unparser raises on");

struct Unparser<'a> {
    t: &'a Tree,
    out: String,
}

impl<'a> Unparser<'a> {
    fn w(&mut self, s: &str) {
        self.out.push_str(s);
    }

    /// `visit(node)` at the top: a node no one set a precedence for reads TEST.
    fn top(&mut self, n: NodeId) -> K3Result<()> {
        let ty = self.t.ty(n);
        if let Some((_, why)) = UNPARSE_REFUSED.iter().find(|(c, _)| *c == ty) {
            return Err(Stop::Outside(why));
        }
        self.node(n, prec::TEST)
    }

    fn kid(&self, n: NodeId, f: &str) -> Option<NodeId> {
        self.t.node(n, f)
    }

    fn kids(&self, n: NodeId, f: &str) -> Vec<NodeId> {
        self.t.list(n, f)
    }

    /// `require_parens(p, node)`: the node's own precedence above p.
    fn open(&mut self, cond: bool) {
        if cond {
            self.w("(");
        }
    }

    fn close(&mut self, cond: bool) {
        if cond {
            self.w(")");
        }
    }

    /// `traverse(node)` with the precedence its parent set (TEST when none).
    fn node(&mut self, n: NodeId, p: u8) -> K3Result<()> {
        let t = self.t;
        match t.ty(n) {
            "NamedExpr" => {
                let par = p > prec::NAMED_EXPR;
                self.open(par);
                self.need(n, "target", prec::ATOM)?;
                self.w(" := ");
                self.need(n, "value", prec::ATOM)?;
                self.close(par);
            }
            "Await" | "Yield" | "YieldFrom" => {
                let (own, word) = match t.ty(n) {
                    "Await" => (prec::AWAIT, "await"),
                    "Yield" => (prec::YIELD, "yield"),
                    _ => (prec::YIELD, "yield from "),
                };
                let par = p > own;
                self.open(par);
                self.w(word);
                match (self.kid(n, "value"), t.ty(n)) {
                    (Some(v), "YieldFrom") => self.node(v, prec::ATOM)?,
                    (None, "YieldFrom") => return Err(Stop::Outside("a YieldFrom without a value")),
                    (Some(v), _) => {
                        self.w(" ");
                        self.node(v, prec::ATOM)?;
                    }
                    (None, _) => {}
                }
                self.close(par);
            }
            "FormattedValue" => self.interpolation(n, false)?,
            "Interpolation" => {
                let use_str = !matches!(t.scalar(n, "str"), None | Some(Value::Null));
                self.interpolation(n, use_str)?
            }
            "JoinedStr" => self.ftstring(n, "f")?,
            "TemplateStr" => self.ftstring(n, "t")?,
            "Name" => {
                let id = t.str_of(n, "id").ok_or(OUTSIDE_CONSTANT)?;
                self.w(id);
            }
            "Constant" => self.constant(n)?,
            "List" => {
                self.w("[");
                self.comma_list(&self.kids(n, "elts"), prec::TEST)?;
                self.w("]");
            }
            "ListComp" | "GeneratorExp" | "SetComp" => {
                let (a, b) = match t.ty(n) {
                    "ListComp" => ("[", "]"),
                    "GeneratorExp" => ("(", ")"),
                    _ => ("{", "}"),
                };
                self.w(a);
                self.need(n, "elt", prec::TEST)?;
                for g in self.kids(n, "generators") {
                    self.node(g, prec::TEST)?;
                }
                self.w(b);
            }
            "DictComp" => {
                self.w("{");
                self.need(n, "key", prec::TEST)?;
                self.w(": ");
                self.need(n, "value", prec::TEST)?;
                for g in self.kids(n, "generators") {
                    self.node(g, prec::TEST)?;
                }
                self.w("}");
            }
            "comprehension" => {
                let is_async = t.scalar(n, "is_async").is_some_and(Value::truthy);
                self.w(if is_async { " async for " } else { " for " });
                self.need(n, "target", prec::TUPLE)?;
                self.w(" in ");
                self.need(n, "iter", prec::next(prec::TEST))?;
                for c in self.kids(n, "ifs") {
                    self.w(" if ");
                    self.node(c, prec::next(prec::TEST))?;
                }
            }
            "IfExp" => {
                let par = p > prec::TEST;
                self.open(par);
                self.need(n, "body", prec::next(prec::TEST))?;
                self.w(" if ");
                self.need(n, "test", prec::next(prec::TEST))?;
                self.w(" else ");
                self.need(n, "orelse", prec::TEST)?;
                self.close(par);
            }
            "Set" => {
                let elts = self.kids(n, "elts");
                if elts.is_empty() {
                    self.w("{*()}");
                } else {
                    self.w("{");
                    self.comma_list(&elts, prec::TEST)?;
                    self.w("}");
                }
            }
            "Dict" => {
                let keys = t.list_holes(n, "keys");
                let values = t.list_holes(n, "values");
                self.w("{");
                for (i, (k, v)) in keys.iter().zip(values.iter()).enumerate() {
                    if i > 0 {
                        self.w(", ");
                    }
                    let v = v.ok_or(OUTSIDE_CONSTANT)?;
                    match k {
                        None => {
                            self.w("**");
                            self.node(v, prec::EXPR)?;
                        }
                        Some(k) => {
                            self.node(*k, prec::TEST)?;
                            self.w(": ");
                            self.node(v, prec::TEST)?;
                        }
                    }
                }
                self.w("}");
            }
            "Tuple" => {
                let elts = self.kids(n, "elts");
                let par = elts.is_empty() || p > prec::TUPLE;
                self.open(par);
                self.items_view(&elts)?;
                self.close(par);
            }
            "UnaryOp" => {
                let op = self.op(n)?;
                let (sym, own) = match op {
                    "Invert" => ("~", prec::FACTOR),
                    "Not" => ("not", prec::NOT),
                    "UAdd" => ("+", prec::FACTOR),
                    "USub" => ("-", prec::FACTOR),
                    _ => return Err(OUTSIDE_TABLE),
                };
                let par = p > own;
                self.open(par);
                self.w(sym);
                if own != prec::FACTOR {
                    self.w(" ");
                }
                self.need(n, "operand", own)?;
                self.close(par);
            }
            "BinOp" => {
                let (sym, own) = match self.op(n)? {
                    "Add" => ("+", prec::ARITH),
                    "Sub" => ("-", prec::ARITH),
                    "Mult" => ("*", prec::TERM),
                    "MatMult" => ("@", prec::TERM),
                    "Div" => ("/", prec::TERM),
                    "Mod" => ("%", prec::TERM),
                    "LShift" => ("<<", prec::SHIFT),
                    "RShift" => (">>", prec::SHIFT),
                    "BitOr" => ("|", prec::BOR),
                    "BitXor" => ("^", prec::BXOR),
                    "BitAnd" => ("&", prec::BAND),
                    "FloorDiv" => ("//", prec::TERM),
                    "Pow" => ("**", prec::POWER),
                    _ => return Err(OUTSIDE_TABLE),
                };
                let par = p > own;
                self.open(par);
                let (left, right) = if sym == "**" { (prec::next(own), own) } else { (own, prec::next(own)) };
                self.need(n, "left", left)?;
                self.w(" ");
                self.w(sym);
                self.w(" ");
                self.need(n, "right", right)?;
                self.close(par);
            }
            "Compare" => {
                let par = p > prec::CMP;
                self.open(par);
                let inner = prec::next(prec::CMP);
                self.need(n, "left", inner)?;
                let ops = self.kids(n, "ops");
                let comparators = self.kids(n, "comparators");
                for (o, e) in ops.iter().zip(comparators.iter()) {
                    let sym = match t.ty(*o) {
                        "Eq" => "==",
                        "NotEq" => "!=",
                        "Lt" => "<",
                        "LtE" => "<=",
                        "Gt" => ">",
                        "GtE" => ">=",
                        "Is" => "is",
                        "IsNot" => "is not",
                        "In" => "in",
                        "NotIn" => "not in",
                        _ => return Err(OUTSIDE_TABLE),
                    };
                    self.w(" ");
                    self.w(sym);
                    self.w(" ");
                    self.node(*e, inner)?;
                }
                self.close(par);
            }
            "BoolOp" => {
                let (sym, own) = match self.op(n)? {
                    "And" => (" and ", prec::AND),
                    "Or" => (" or ", prec::OR),
                    _ => return Err(OUTSIDE_TABLE),
                };
                let par = p > own;
                self.open(par);
                // increasing_level_traverse: each value one level above the one before it
                let mut level = own;
                for (i, v) in self.kids(n, "values").into_iter().enumerate() {
                    if i > 0 {
                        self.w(sym);
                    }
                    level = prec::next(level);
                    self.node(v, level)?;
                }
                self.close(par);
            }
            "Attribute" => {
                let v = self.kid(n, "value").ok_or(OUTSIDE_CONSTANT)?;
                self.node(v, prec::ATOM)?;
                // `3.__abs__()` is a syntax error: an int constant (bool included) gets a space
                if t.ty(v) == "Constant" && is_int_constant(t.scalar(v, "value")) {
                    self.w(" ");
                }
                self.w(".");
                let attr = t.str_of(n, "attr").ok_or(OUTSIDE_CONSTANT)?;
                self.w(attr);
            }
            "Call" => {
                self.need(n, "func", prec::ATOM)?;
                self.w("(");
                let mut comma = false;
                for e in self.kids(n, "args").into_iter().chain(self.kids(n, "keywords")) {
                    if comma {
                        self.w(", ");
                    } else {
                        comma = true;
                    }
                    self.node(e, prec::TEST)?;
                }
                self.w(")");
            }
            "Subscript" => {
                self.need(n, "value", prec::ATOM)?;
                self.w("[");
                let s = self.kid(n, "slice").ok_or(OUTSIDE_CONSTANT)?;
                let elts = if t.ty(s) == "Tuple" { self.kids(s, "elts") } else { Vec::new() };
                if !elts.is_empty() {
                    self.items_view(&elts)?;
                } else {
                    self.node(s, prec::TEST)?;
                }
                self.w("]");
            }
            "Starred" => {
                self.w("*");
                self.need(n, "value", prec::EXPR)?;
            }
            "Slice" => {
                if let Some(x) = self.kid(n, "lower") {
                    self.node(x, prec::TEST)?;
                }
                self.w(":");
                if let Some(x) = self.kid(n, "upper") {
                    self.node(x, prec::TEST)?;
                }
                if let Some(x) = self.kid(n, "step") {
                    self.w(":");
                    self.node(x, prec::TEST)?;
                }
            }
            "arg" => {
                let a = t.str_of(n, "arg").ok_or(OUTSIDE_CONSTANT)?;
                self.w(a);
                if let Some(x) = self.kid(n, "annotation") {
                    self.w(": ");
                    self.node(x, prec::TEST)?;
                }
            }
            "arguments" => self.arguments(n)?,
            "keyword" => {
                match t.str_of(n, "arg") {
                    None => self.w("**"),
                    Some(a) => {
                        self.w(a);
                        self.w("=");
                    }
                }
                self.need(n, "value", prec::TEST)?;
            }
            "Lambda" => {
                let par = p > prec::TEST;
                self.open(par);
                self.w("lambda");
                let args = self.kid(n, "args").ok_or(OUTSIDE_CONSTANT)?;
                let mark = self.out.len();
                self.arguments(args)?;
                if self.out.len() > mark {
                    self.out.insert(mark, ' ');
                }
                self.w(": ");
                self.need(n, "body", prec::TEST)?;
                self.close(par);
            }
            ty => {
                return Err(match UNPARSE_REFUSED.iter().find(|(c, _)| *c == ty) {
                    Some((_, why)) => Stop::Outside(why),
                    None => OUTSIDE_TABLE,
                });
            }
        }
        Ok(())
    }

    /// A required child field, traversed at precedence p.
    fn need(&mut self, n: NodeId, f: &str, p: u8) -> K3Result<()> {
        let c = self.kid(n, f).ok_or(OUTSIDE_CONSTANT)?;
        self.node(c, p)
    }

    /// The class name of the node's `op` singleton.
    fn op(&self, n: NodeId) -> K3Result<&'a str> {
        let t = self.t;
        Ok(t.ty(self.kid(n, "op").ok_or(OUTSIDE_TABLE)?))
    }

    /// `interleave(lambda: self.write(", "), self.traverse, items)`.
    fn comma_list(&mut self, items: &[NodeId], p: u8) -> K3Result<()> {
        for (i, x) in items.iter().enumerate() {
            if i > 0 {
                self.w(", ");
            }
            self.node(*x, p)?;
        }
        Ok(())
    }

    /// `items_view(self.traverse, items)`: a single item takes a trailing comma.
    fn items_view(&mut self, items: &[NodeId]) -> K3Result<()> {
        if items.len() == 1 {
            self.node(items[0], prec::TEST)?;
            self.w(",");
            Ok(())
        } else {
            self.comma_list(items, prec::TEST)
        }
    }

    fn arguments(&mut self, n: NodeId) -> K3Result<()> {
        let t = self.t;
        let mut first = true;
        let posonly = self.kids(n, "posonlyargs");
        let mut all_args = posonly.clone();
        all_args.extend(self.kids(n, "args"));
        let defaults = self.kids(n, "defaults");
        // defaults align to the right; zip stops at the shorter
        let pad = all_args.len().saturating_sub(defaults.len());
        for (i, a) in all_args.iter().enumerate() {
            let d = if i >= pad { defaults.get(i - pad).copied() } else { None };
            if first {
                first = false;
            } else {
                self.w(", ");
            }
            self.node(*a, prec::TEST)?;
            if let Some(d) = d {
                self.w("=");
                self.node(d, prec::TEST)?;
            }
            if i + 1 == posonly.len() {
                self.w(", /");
            }
        }
        let vararg = self.kid(n, "vararg");
        let kwonly = self.kids(n, "kwonlyargs");
        if vararg.is_some() || !kwonly.is_empty() {
            if first {
                first = false;
            } else {
                self.w(", ");
            }
            self.w("*");
            if let Some(v) = vararg {
                let a = t.str_of(v, "arg").ok_or(OUTSIDE_CONSTANT)?;
                self.w(a);
                if let Some(x) = self.kid(v, "annotation") {
                    self.w(": ");
                    self.node(x, prec::TEST)?;
                }
            }
        }
        if !kwonly.is_empty() {
            let kw_defaults = t.list_holes(n, "kw_defaults");
            for (a, d) in kwonly.iter().zip(kw_defaults.iter()) {
                self.w(", ");
                self.node(*a, prec::TEST)?;
                if let Some(d) = d {
                    self.w("=");
                    self.node(*d, prec::TEST)?;
                }
            }
        }
        if let Some(k) = self.kid(n, "kwarg") {
            if !first {
                self.w(", ");
            }
            let a = t.str_of(k, "arg").ok_or(OUTSIDE_CONSTANT)?;
            self.w("**");
            self.w(a);
            if let Some(x) = self.kid(k, "annotation") {
                self.w(": ");
                self.node(x, prec::TEST)?;
            }
        }
        Ok(())
    }

    fn constant(&mut self, n: NodeId) -> K3Result<()> {
        let t = self.t;
        let v = t.scalar(n, "value").ok_or(OUTSIDE_CONSTANT)?;
        if let Value::Obj(_) = v
            && let Tagged::Ellipsis = tagged(v)?
        {
            self.w("...");
            return Ok(());
        }
        if t.str_of(n, "kind") == Some("u") {
            self.w("u");
        }
        let text = constant_text(v)?;
        self.w(&text);
        Ok(())
    }

    /// `_write_ftstring(values, prefix)` for a JoinedStr or a TemplateStr.
    fn ftstring(&mut self, n: NodeId, prefix: &str) -> K3Result<()> {
        let t = self.t;
        self.w(prefix);
        let mut parts: Vec<(String, bool)> = Vec::new();
        for v in self.kids(n, "values") {
            let mut sub = Unparser { t, out: String::new() };
            sub.ftstring_inner(v, false)?;
            parts.push((sub.out, t.ty(v) == "Constant"));
        }
        self.ftstring_helper(&parts)
    }

    fn ftstring_inner(&mut self, n: NodeId, is_format_spec: bool) -> K3Result<()> {
        let t = self.t;
        match t.ty(n) {
            "JoinedStr" => {
                for v in self.kids(n, "values") {
                    self.ftstring_inner(v, is_format_spec)?;
                }
            }
            "Constant" if matches!(t.scalar(n, "value"), Some(Value::Str(_))) => {
                let s = t.str_of(n, "value").unwrap_or_default();
                let mut value = s.replace('{', "{{").replace('}', "}}");
                if is_format_spec {
                    value = value.replace('\\', "\\\\").replace('\'', "\\'").replace('"', "\\\"").replace('\n', "\\n");
                }
                self.w(&value);
            }
            "FormattedValue" => self.interpolation(n, false)?,
            "Interpolation" => {
                let use_str = !matches!(t.scalar(n, "str"), None | Some(Value::Null));
                self.interpolation(n, use_str)?
            }
            _ => return Err(OUTSIDE_FSTRING),
        }
        Ok(())
    }

    /// `_write_interpolation(node, use_str_attr)`.
    fn interpolation(&mut self, n: NodeId, use_str: bool) -> K3Result<()> {
        let t = self.t;
        self.w("{");
        let expr = if use_str {
            t.str_of(n, "str").ok_or(OUTSIDE_CONSTANT)?.to_string()
        } else {
            // a fresh Unparser, the value at TEST.next()
            let v = self.kid(n, "value").ok_or(OUTSIDE_CONSTANT)?;
            let mut sub = Unparser { t, out: String::new() };
            sub.node(v, prec::next(prec::TEST))?;
            sub.out
        };
        if expr.starts_with('{') {
            self.w(" ");
        }
        self.w(&expr);
        let conversion = match t.scalar(n, "conversion") {
            Some(Value::Int(s)) => s.parse::<i64>().map_err(|_| OUTSIDE_CONSTANT)?,
            _ => return Err(OUTSIDE_CONSTANT),
        };
        if conversion != -1 {
            let c = u32::try_from(conversion).ok().and_then(char::from_u32).ok_or(OUTSIDE_FSTRING)?;
            self.w("!");
            self.out.push(c);
        }
        if let Some(spec) = self.kid(n, "format_spec") {
            self.w(":");
            self.ftstring_inner(spec, true)?;
        }
        self.w("}");
        Ok(())
    }

    /// `_ftstring_helper(parts)`.
    fn ftstring_helper(&mut self, parts: &[(String, bool)]) -> K3Result<()> {
        let mut new_parts: Vec<String> = Vec::with_capacity(parts.len());
        let mut quote_types: Vec<&'static str> = ALL_QUOTES.to_vec();
        let mut fallback_to_repr = false;
        for (value, is_constant) in parts {
            if *is_constant {
                let (v, new_quote_types) = str_literal_helper(value, &quote_types, true)?;
                if new_quote_types.iter().all(|q| !quote_types.contains(q)) {
                    fallback_to_repr = true;
                    break;
                }
                quote_types = new_quote_types;
                new_parts.push(v);
            } else {
                if value.contains('\n') {
                    quote_types.retain(|q| MULTI_QUOTES.contains(q));
                    if quote_types.is_empty() {
                        return Err(OUTSIDE_FSTRING);
                    }
                }
                let new_quote_types: Vec<&'static str> =
                    quote_types.iter().copied().filter(|q| !value.contains(q)).collect();
                if !new_quote_types.is_empty() {
                    quote_types = new_quote_types;
                }
                new_parts.push(value.clone());
            }
        }
        if fallback_to_repr {
            quote_types = vec!["'''"];
            new_parts.clear();
            for (value, is_constant) in parts {
                if *is_constant {
                    // repr('"' + value) always takes single quotes; drop the leading '" and the closing '
                    let r = str_repr(&format!("\"{value}"))?;
                    new_parts.push(r[2..r.len() - 1].to_string());
                } else {
                    new_parts.push(value.clone());
                }
            }
        }
        let q = quote_types[0];
        self.w(q);
        for p in &new_parts {
            self.w(p);
        }
        self.w(q);
        Ok(())
    }
}

/// `isinstance(node.value.value, int)`: an int, a big int or a bool.
fn is_int_constant(v: Option<&Value>) -> bool {
    match v {
        Some(Value::Int(_) | Value::Bool(_)) => true,
        Some(v @ Value::Obj(_)) => matches!(tagged(v), Ok(Tagged::Int(_))),
        _ => false,
    }
}

/// `_write_constant(value)`: repr, with float and complex infinities and NaNs written as literals.
fn constant_text(v: &Value) -> K3Result<String> {
    Ok(match v {
        Value::Null => "None".to_string(),
        Value::Bool(true) => "True".to_string(),
        Value::Bool(false) => "False".to_string(),
        Value::Int(s) => s.clone(),
        Value::Str(s) => str_repr(s)?,
        Value::Arr(_) => return Err(OUTSIDE_CONSTANT),
        Value::Obj(_) => match tagged(v)? {
            Tagged::Int(s) => s.to_string(),
            Tagged::Float(s) | Tagged::Complex(s) => {
                s.replace("inf", INFSTR).replace("nan", &format!("({INFSTR}-{INFSTR})"))
            }
            Tagged::Bytes(h) => bytes_repr(h)?,
            Tagged::Ellipsis => "Ellipsis".to_string(),
        },
    })
}

/// `_str_literal_helper(string, quote_types, <special whitespace flag>)`: the text and the quote types that
/// can hold it, in preference order.
fn str_literal_helper(
    string: &str,
    quote_types: &[&'static str],
    quote_whitespace: bool,
) -> K3Result<(String, Vec<&'static str>)> {
    let mut text = String::with_capacity(string.len());
    for c in string.chars() {
        if !quote_whitespace && (c == '\n' || c == '\t') {
            text.push(c);
            continue;
        }
        if !c.is_ascii() {
            // c.isprintable() needs the Unicode database
            return Err(OUTSIDE_PRINTABLE);
        }
        let printable = (' '..='~').contains(&c);
        if c == '\\' || !printable {
            // the backslash form CPython's unicode codec writes for an ASCII character
            match c {
                '\\' => text.push_str("\\\\"),
                '\t' => text.push_str("\\t"),
                '\n' => text.push_str("\\n"),
                '\r' => text.push_str("\\r"),
                c => text.push_str(&format!("\\x{:02x}", c as u32)),
            }
        } else {
            text.push(c);
        }
    }
    let mut possible: Vec<&'static str> = quote_types.to_vec();
    if text.contains('\n') {
        possible.retain(|q| MULTI_QUOTES.contains(q));
    }
    possible.retain(|q| !text.contains(q));
    if possible.is_empty() {
        let r = str_repr(string)?;
        let first = &r[..1];
        let quote = quote_types.iter().copied().find(|q| q.contains(first)).unwrap_or(match first {
            "'" => SINGLE_QUOTES[0],
            _ => SINGLE_QUOTES[1],
        });
        return Ok((r[1..r.len() - 1].to_string(), vec![quote]));
    }
    if let Some(last) = text.chars().last() {
        // a stable sort: the quotes whose first character is not the text's last come first
        possible.sort_by_key(|q| q.starts_with(last));
        if possible[0].starts_with(last) {
            text.pop();
            text.push('\\');
            text.push(last);
        }
    }
    Ok((text, possible))
}
