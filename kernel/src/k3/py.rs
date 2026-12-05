//! Python's semantics where the old core leans on them: equality and hashing of declaration values, `str()` and
//! code-point slicing in refusal texts, Unicode case mapping, the route path normaliser (x:3736-3738), and extract.py's
//! small AST helpers (x:64-86, :3400-3402, :8368-8374).

use std::collections::HashMap;
use std::sync::OnceLock;

use super::{K3Result, PyAtom, PyErr, Stop};
use crate::json::{self, Value};
use crate::k2::py as k2py;
use crate::k2::{NodeId, Tree};

/// `a == b` for two values json.loads made: `True == 1` and `False == 0`; containers element by element.
pub fn py_eq(a: &Value, b: &Value) -> bool {
    // bool is an int subclass: True == 1, False == 0 (K1's reader admits no float)
    fn num(v: &Value) -> Option<&str> {
        match v {
            Value::Bool(true) => Some("1"),
            Value::Bool(false) => Some("0"),
            Value::Int(s) => Some(s),
            _ => None,
        }
    }
    if let (Some(x), Some(y)) = (num(a), num(b)) {
        return x == y;
    }
    match (a, b) {
        (Value::Null, Value::Null) => true,
        (Value::Str(x), Value::Str(y)) => x == y,
        (Value::Arr(x), Value::Arr(y)) => x.len() == y.len() && x.iter().zip(y).all(|(p, q)| py_eq(p, q)),
        // dicts compare by key set and values, whatever their order
        (Value::Obj(x), Value::Obj(y)) => {
            x.len() == y.len() && x.iter().all(|(k, v)| json::get(y, k).is_some_and(|w| py_eq(v, w)))
        }
        _ => false,
    }
}

/// `x in items` (list membership: identity, then `==`).
pub fn py_in(x: &Value, items: &[Value]) -> bool {
    items.iter().any(|i| py_eq(x, i))
}

/// A value as a dict key or set member: TypeError for a list or an object (unhashable).
pub fn atom(v: Option<&Value>) -> K3Result<PyAtom> {
    match v {
        None | Some(Value::Null) => Ok(PyAtom::None),
        Some(Value::Bool(b)) => Ok(PyAtom::Int(if *b { "1" } else { "0" }.to_string())),
        Some(Value::Int(s)) => Ok(PyAtom::Int(s.clone())),
        Some(Value::Str(s)) => Ok(PyAtom::Str(s.clone())),
        Some(Value::Arr(_)) | Some(Value::Obj(_)) => Err(PyErr::Type.into()),
    }
}

/// `str(v)` of a declaration scalar in a refusal text (`f"{dname}"`, x:297).
pub fn py_str(v: &Value) -> K3Result<String> {
    Ok(match v {
        Value::Null => "None".to_string(),
        Value::Bool(true) => "True".to_string(),
        Value::Bool(false) => "False".to_string(),
        Value::Int(s) | Value::Str(s) => s.clone(),
        // a list or dict here is refused by K2's declaration check (it is hashed first)
        Value::Arr(_) | Value::Obj(_) => return Err(Stop::Outside("str() of a container")),
    })
}

/// `s[:n]`: the first n code points.
pub fn prefix_chars(s: &str, n: usize) -> &str {
    match s.char_indices().nth(n) {
        Some((i, _)) => &s[..i],
        None => s,
    }
}

/// `str.upper()`: full Unicode case mapping (SpecialCasing included; premise P-K3-UNICODE).
pub fn upper(s: &str) -> String {
    let case = case();
    let mut out = String::with_capacity(s.len());
    for c in s.chars() {
        match case.overrides.get(&c) {
            Some((u, _)) => out.push_str(u),
            None => out.extend(c.to_uppercase()),
        }
    }
    out
}

/// `str.lower()`: full Unicode case mapping, final sigma included (premise P-K3-UNICODE).
pub fn lower(s: &str) -> String {
    let case = case();
    let chars: Vec<char> = s.chars().collect();
    let mut out = String::with_capacity(s.len());
    for (i, &c) in chars.iter().enumerate() {
        if c == '\u{3a3}' {
            out.push(final_sigma(case, &chars, i));
            continue;
        }
        match case.overrides.get(&c) {
            Some((_, l)) => out.push_str(l),
            None => out.extend(c.to_lowercase()),
        }
    }
    out
}

/// Objects/unicodeobject.c `handle_capital_sigma`: U+03A3 lowers to U+03C2 when a cased letter precedes it
/// (case-ignorable code points skipped) and none follows it (the same skip); otherwise to U+03C3.
fn final_sigma(case: &Case, chars: &[char], i: usize) -> char {
    let before = chars[..i].iter().rev().find(|c| !case.ignorable(**c));
    let mut fin = before.is_some_and(|c| case.cased(*c));
    if fin && i + 1 < chars.len() {
        fin = match chars[i + 1..].iter().find(|c| !case.ignorable(**c)) {
            None => true,
            Some(c) => !case.cased(*c),
        };
    }
    if fin { '\u{3c2}' } else { '\u{3c3}' }
}

const CASE: &str = include_str!(concat!(env!("CARGO_MANIFEST_DIR"), "/tables/CASE-3.14.8.json"));

/// kernel/tables/CASE-3.14.8.json, the case table of premise P-K3-UNICODE. CPython 3.14.8's tables are Unicode 16.0.0
/// and the pinned Rust 1.99.1's are Unicode 17.0.0. `overrides` lists the code points where CPython's `c.upper()` or
/// `c.lower()` differs from Rust's `char::to_uppercase` / `char::to_lowercase`, with CPython's two strings; every other
/// code point maps as Rust maps it. The tree holds the file only, and no check of it against CPython 3.14.8 or the
/// pinned Rust. The Final_Sigma classes are CPython's own, read through its `str.lower`: "ignorable" is skipped,
/// "cased" is cased and not ignorable, anything else ends the scan uncased. A lone surrogate never reaches here (no
/// snapshot holds one).
struct Case {
    overrides: HashMap<char, (String, String)>,
    ignorable: Vec<(u32, u32)>,
    cased: Vec<(u32, u32)>,
}

impl Case {
    fn ignorable(&self, c: char) -> bool {
        in_ranges(&self.ignorable, c)
    }

    fn cased(&self, c: char) -> bool {
        in_ranges(&self.cased, c)
    }
}

fn in_ranges(r: &[(u32, u32)], c: char) -> bool {
    let x = c as u32;
    let i = r.partition_point(|(_, hi)| *hi < x);
    i < r.len() && r[i].0 <= x
}

fn case() -> &'static Case {
    static TABLE: OnceLock<Case> = OnceLock::new();
    TABLE.get_or_init(|| {
        let doc = json::parse(CASE.as_bytes()).expect("the pinned case table is JSON");
        let int = |v: &Value| -> u32 {
            match v {
                Value::Int(s) => s.parse().expect("a code point"),
                _ => panic!("a code point is an integer"),
            }
        };
        let text = |v: &Value| -> String {
            let Value::Arr(cps) = v else { panic!("a mapping is a code point list") };
            cps.iter().map(|x| char::from_u32(int(x)).expect("a scalar value")).collect()
        };
        let ranges = |k: &str| -> Vec<(u32, u32)> {
            let Some(Value::Arr(rs)) = doc.get(k) else { panic!("the case table has {k}") };
            rs.iter()
                .map(|r| match r {
                    Value::Arr(p) if p.len() == 2 => (int(&p[0]), int(&p[1])),
                    _ => panic!("a range is [lo, hi]"),
                })
                .collect()
        };
        let mut overrides = HashMap::new();
        let Some(Value::Arr(os)) = doc.get("overrides") else { panic!("the case table has overrides") };
        for o in os {
            let Value::Arr(f) = o else { panic!("an override is [cp, upper, lower]") };
            let c = char::from_u32(int(&f[0])).expect("a scalar value");
            overrides.insert(c, (text(&f[1]), text(&f[2])));
        }
        Case { overrides, ignorable: ranges("final_sigma_ignorable"), cased: ranges("final_sigma_cased") }
    })
}

/// `_normalise(path)` x:3736-3738: `\{([A-Za-z_][A-Za-z0-9_]*)(?::[^}]*)?\}` to `{\1}`, leftmost, non-overlapping.
pub fn normalise(path: &str) -> String {
    // re.sub over code points: a match starts at "{", takes an ASCII identifier, optionally ":" and anything but "}",
    // and needs the closing "}"; with no match there the scan moves one code point on
    let c: Vec<char> = path.chars().collect();
    let ident_start = |x: char| x.is_ascii_alphabetic() || x == '_';
    let ident = |x: char| x.is_ascii_alphanumeric() || x == '_';
    let mut out = String::with_capacity(path.len());
    let mut i = 0;
    while i < c.len() {
        if c[i] == '{' && i + 1 < c.len() && ident_start(c[i + 1]) {
            let mut j = i + 2;
            while j < c.len() && ident(c[j]) {
                j += 1;
            }
            let close = match c.get(j) {
                Some('}') => Some(j),
                Some(':') => (j + 1..c.len()).find(|&k| c[k] == '}'),
                _ => None,
            };
            if let Some(k) = close {
                out.push('{');
                out.extend(&c[i + 1..j]);
                out.push('}');
                i = k + 1;
                continue;
            }
        }
        out.push(c[i]);
        i += 1;
    }
    out
}

/// `_name(node)` x:64-71: the dotted name of a Name or a Name-rooted Attribute chain.
pub fn name(t: &Tree, n: Option<NodeId>) -> K3Result<Option<String>> {
    // K2's FA-005 helper is a loop; `_name` recurses once per attribute. K3 does not model CPython's frame limit: on
    // an input nested past it the previous implementation raises RecursionError and has no artifact, and K3, where
    // the input has a snapshot, writes one
    Ok(k2py::name(t, n))
}

/// `_call_name(node)` x:74-75: `_name(node.func)` for a Call, else None.
pub fn call_name(t: &Tree, n: Option<NodeId>) -> K3Result<Option<String>> {
    Ok(k2py::call_name(t, n))
}

/// `_kw(call, key)` x:78-82: the first keyword's value with that arg.
pub fn kw(t: &Tree, call: NodeId, key: &str) -> Option<NodeId> {
    k2py::kw(t, call, key)
}

/// `_str(node)` x:85-86: a str Constant's value.
pub fn str_const(t: &Tree, n: Option<NodeId>) -> Option<String> {
    k2py::str_const(t, n)
}

/// `_bound_once(tree, name)` x:3400-3402: `_module_bindings(tree, name) == 1`.
pub fn bound_once(t: &Tree, name: &str) -> bool {
    crate::k2::module_bindings(t, name) == Some(1)
}

/// `_dotted_name(node)` x:8368-8374.
pub fn dotted_name(t: &Tree, n: NodeId) -> K3Result<Option<String>> {
    Ok(k2py::dotted_name(t, Some(n)))
}
