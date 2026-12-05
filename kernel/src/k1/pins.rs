//! Parser pins read at call time: the old core's `_pins()` (assure/checkers/identity/adapters/python_fastapi/
//! pipeline.py:168-171 at 343cd51a) and the pin checks and record of parse() (:878-894, :931). K1-DESIGN-r2 section 3
//! moves the pin logic here (OQ-11's narrower pins), so json.rs stays outside kernel/src/k1.
//!
//! `read_pins` is `list(P or [])` (:171): the `--parser-pins P` document, or the constant PARSER_PINS when P is
//! absent. `pin_refusals` and `record_value` are pipeline.py:882-894 and :931. The row-12 variant texts are built with
//! refusals::Table::refusal_variant and json::py_dumps_sorted.

use crate::json::{self, Value, get};
use super::refusals::Table;
use super::{Fail, pyrepr};

/// The empty string's sha256 (pipeline.py:24), the `.py` pin's grammar_sha256.
const EMPTY_SHA256: &str = "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855";
/// The adapter's one pin suffix (PARSER_PINS, assure/checkers/identity/adapters/python_fastapi/__init__.py:26-34).
const SUFFIX: &str = ".py";

/// The constant PARSER_PINS (__init__.py:26-34), the pins when `--parser-pins` is absent: one `.py` pin, keys in the
/// source's order (suffixes, grammar, package, version, grammar_sha256). `_pins()` returns `list(PARSER_PINS or [])`,
/// so the kernel's default pin list is this one element.
pub fn default_pins() -> Vec<Value> {
    let s = |x: &str| Value::Str(x.to_string());
    vec![Value::Obj(vec![
        ("suffixes".to_string(), Value::Arr(vec![s(SUFFIX)])),
        ("grammar".to_string(), s("none")),
        ("package".to_string(), s("none")),
        ("version".to_string(), s("3.14")),
        ("grammar_sha256".to_string(), s(EMPTY_SHA256)),
    ])]
}

/// The wanted pin for `.py` (pipeline.py:880), its four keys in that source order: grammar, package, version,
/// grammar_sha256. `version` is the snapshot's Python major.minor, which K1-SK's 3.14 prefix check keeps at "3.14"
/// (mod.rs:47-51). The `suffixes` key is **not** part of `want`: :890 compares only `{k: pin.get(k) for k in want}`,
/// and suffixes are collected separately at :894.
pub fn want(version: &str) -> Value {
    let s = |x: &str| Value::Str(x.to_string());
    Value::Obj(vec![
        ("grammar".to_string(), s("none")),
        ("package".to_string(), s("none")),
        ("version".to_string(), s(version)),
        ("grammar_sha256".to_string(), s(EMPTY_SHA256)),
    ])
}

/// `list(x or [])` over a value json.loads makes (pipeline.py:171, :894, :931): a falsy value is empty, a list its
/// elements, a dict its keys, a str its characters; a truthy int or bool cannot be iterated (the old core raises
/// TypeError), so it is exit 2.
fn iter_value(v: Option<&Value>) -> Result<Vec<Value>, Fail> {
    Ok(match v {
        None => Vec::new(),
        Some(x) if !x.truthy() => Vec::new(),
        Some(Value::Arr(a)) => a.clone(),
        Some(Value::Obj(m)) => m.iter().map(|(k, _)| Value::Str(k.clone())).collect(),
        Some(Value::Str(s)) => s.chars().map(|c| Value::Str(c.to_string())).collect(),
        Some(_) => return Err(Fail::setup("parser-pins", "a pin list is a value the old core cannot iterate")),
    })
}

/// `_pins()` (pipeline.py:168-171): `list(P or [])`. Without P the pins are the constant (`default_pins`); with P the
/// document (read by `json::parse` in mod.rs) is iterated as above.
pub fn read_pins(p: Option<&Value>) -> Result<Vec<Value>, Fail> {
    match p {
        None => Ok(default_pins()),
        Some(v) => iter_value(Some(v)),
    }
}

/// Python dict/value equality of `actual != want` (:891): structural, with objects compared order-independently. Every
/// `want` value is a string here, so an int/bool/None actual value is simply unequal (as `5 == "none"` is False).
fn json_eq(a: &Value, b: &Value) -> bool {
    match (a, b) {
        (Value::Null, Value::Null) => true,
        (Value::Bool(x), Value::Bool(y)) => x == y,
        (Value::Int(x), Value::Int(y)) => x == y,
        (Value::Str(x), Value::Str(y)) => x == y,
        (Value::Arr(x), Value::Arr(y)) => x.len() == y.len() && x.iter().zip(y).all(|(p, q)| json_eq(p, q)),
        (Value::Obj(x), Value::Obj(y)) => {
            x.len() == y.len() && x.iter().all(|(k, v)| get(y, k).map_or(false, |w| json_eq(v, w)))
        }
        _ => false,
    }
}

/// pipeline.py:882-894: the row-12 pin refusals, and the suffixes collected from the pins. An empty pin list is the
/// "no pin" variant (slot 0); a non-object pin is the "a pin object" variant (slot 1, `{type}`); an object pin whose
/// `{k: pin.get(k) for k in want}` differs from `want` is the mismatch variant (slot 2, the two sorted-JSON texts).
/// Suffixes are the str elements of `(pin.get("suffixes") or [])` over object pins, mismatched ones included (:894);
/// a non-object pin contributes none (:889). A truthy-int/bool `suffixes` cannot be iterated (the old core raises).
pub fn pin_refusals(t: &Table, pins: &[Value], want: &Value) -> Result<(Vec<Value>, Vec<String>), Fail> {
    let mut refusals: Vec<Value> = Vec::new();
    let mut suffixes: Vec<String> = Vec::new();
    // :882-884
    if pins.is_empty() {
        refusals.push(t.refusal_variant("parser_pin", 0, &[]));
    }
    let want_keys: Vec<&str> = match want {
        Value::Obj(m) => m.iter().map(|(k, _)| k.as_str()).collect(),
        _ => Vec::new(),
    };
    for (i, pin) in pins.iter().enumerate() {
        let idx = i.to_string();
        match pin {
            Value::Obj(pm) => {
                // :890-893
                let actual = Value::Obj(
                    want_keys.iter().map(|&k| (k.to_string(), get(pm, k).cloned().unwrap_or(Value::Null))).collect(),
                );
                if !json_eq(&actual, want) {
                    // json.dumps(want, sort_keys=True) and json.dumps(actual, sort_keys=True, default=str); every
                    // actual value is a JSON value, so default=str never fires
                    let want_json = String::from_utf8(json::py_dumps_sorted(want)).unwrap();
                    let actual_json = String::from_utf8(json::py_dumps_sorted(&actual)).unwrap();
                    refusals.push(t.refusal_variant(
                        "parser_pin",
                        2,
                        &[("want_json", want_json.as_str()), ("actual_json", actual_json.as_str()), ("i", idx.as_str())],
                    ));
                }
                // :894: str elements of (pin.get("suffixes") or [])
                for s in iter_value(get(pm, "suffixes"))? {
                    if let Value::Str(ss) = s {
                        suffixes.push(ss);
                    }
                }
            }
            // :886-888
            _ => refusals.push(t.refusal_variant("parser_pin", 1, &[("type", pyrepr::type_name(pin)), ("i", idx.as_str())])),
        }
    }
    Ok((refusals, suffixes))
}

/// pipeline.py:931: each object pin kept in its key order with `suffixes` replaced in place (or appended last) by
/// `list(p.get("suffixes") or [])` — every element, not only the str ones (unlike :894); a non-object pin passes
/// through unchanged.
pub fn record_value(pins: &[Value]) -> Result<Value, Fail> {
    let mut out = Vec::with_capacity(pins.len());
    for pin in pins {
        match pin {
            Value::Obj(m) => {
                let suffixes = Value::Arr(iter_value(get(m, "suffixes"))?);
                let mut entries: Vec<(String, Value)> = m.clone();
                match entries.iter_mut().find(|(k, _)| *k == "suffixes") {
                    Some(slot) => slot.1 = suffixes,
                    None => entries.push(("suffixes".to_string(), suffixes)),
                }
                out.push(Value::Obj(entries));
            }
            other => out.push(other.clone()),
        }
    }
    Ok(Value::Arr(out))
}
