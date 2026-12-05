//! The kinds' two words over a loaded obligation (a KIND): `print`, the one sentence of a filling, and `parse`, the
//! filling of a text or none. Pure over what it is handed: it opens no file and reads or writes no rule file,
//! declaration or claims document.
//!
//! A values document is one JSON object naming each parameter of the kind once and no other key: a parameter of type
//! string, kind or reference takes a JSON string, integer a JSON integer, boolean true or false; a `many` parameter a
//! list of such values, none twice (compared by its printed text), the list possibly empty. A string value that is
//! the empty text, or holds the join text `, `, a `{`, a `}` or a control character, is refused, so that the inverse
//! is exact (and no `many` place reads as a list holding the empty text). The printed sentence
//! is the FIRST of the kind's sentences, in the file's order, whose places are exactly the parameters that hold a value
//! (a `many` parameter holding the empty list holds none), each place replaced by its value's text: integers as
//! written, booleans `true` and `false`, a list's items joined by the join text in the order given. The sentence is
//! whole whatever its length. A refusal is the part of the word's line after `<word>: `: `values: ...` or
//! `obligation <id>: ...`.
//!
//! `parse` gives the values object, its keys in the kind's order (the empty list for a `many` place the sentence
//! leaves out), where exactly one filling is read; else `null`. It reads every way the text matches every sentence of
//! the kind, in the file's order, and makes the filling each way gives. A filling is kept where every value passes the
//! printer's refusals and THAT sentence, its own places filled with it (a list's items joined by the join text), is
//! the text byte for byte. So a line written in any phrasing of the kind is read. One filling, the same over all the
//! sentences, gives the values; none, or two or more different fillings, give `null`. A text that is not UTF-8 is no
//! sentence. `print` of the values is still the kind's FIRST sentence of those places, so it need not be the line.
//!
//! The bound, a limit of `parsed`: past `TRIES` (`65536`) match tries over all the sentences, `kind-parse` gives
//! `null`, never a guess. A line the bound cuts off reads no higher than its other grounds allow.

use super::{Obligation, Part, Sentence};
use crate::json::{self, Value};

/// The text a `many` value's items are joined by.
pub const JOIN: &str = ", ";
/// The most match tries `parse` makes, over all the sentences, before it gives `null` (a limit of `parsed`).
const TRIES: usize = 1 << 16;

/// A value's printed text, where it is of the type.
fn scalar(ty: &str, v: &Value) -> Option<String> {
    match (ty, v) {
        ("integer", Value::Int(s)) => Some(s.clone()),
        ("boolean", Value::Bool(b)) => Some(if *b { "true" } else { "false" }.to_string()),
        ("string" | "kind" | "reference", Value::Str(s)) => Some(s.clone()),
        _ => None,
    }
}

/// A value's text held to the printer's four refusals.
fn plain(t: &str) -> Result<(), &'static str> {
    if t.is_empty() {
        Err("an empty text")
    } else if t.contains(JOIN) {
        Err("a value holding the join text")
    } else if t.contains(['{', '}']) {
        Err("a value holding a brace")
    } else if t.chars().any(char::is_control) {
        Err("a value holding a control character")
    } else {
        Ok(())
    }
}

/// A key of a values document as a refusal shows it (the load's rule).
fn shown(s: &str) -> String {
    if s.chars().any(char::is_control) {
        "(a text holding a control character)".to_string()
    } else {
        s.to_string()
    }
}

/// The printed text of each parameter's value, in the kind's order, and whether it holds a value.
fn texts(o: &Obligation, v: &Value) -> Result<Vec<(String, bool)>, String> {
    let m = match v {
        Value::Obj(m) => m,
        _ => return Err("values: not an object".to_string()),
    };
    if let Some((k, _)) = m.iter().find(|(k, _)| !o.parameters.iter().any(|p| p.name == *k)) {
        return Err(format!("values: key {}: no parameter of the kind", shown(k)));
    }
    let mut out: Vec<(String, bool)> = Vec::new();
    for p in &o.parameters {
        let at = |w: String| format!("values: parameter {}: {w}", p.name);
        let given = json::get(m, &p.name).ok_or_else(|| at("no value".to_string()))?;
        if !p.many {
            let t = scalar(&p.ty, given).ok_or_else(|| at(format!("not a value of type {}", p.ty)))?;
            plain(&t).map_err(|w| at(w.to_string()))?;
            out.push((t, true));
            continue;
        }
        let items = match given {
            Value::Arr(a) => a,
            _ => return Err(at(format!("not a list of values of type {}", p.ty))),
        };
        let mut seen: Vec<String> = Vec::new();
        for (x, item) in items.iter().enumerate() {
            let j = x + 1;
            let t = scalar(&p.ty, item).ok_or_else(|| at(format!("item {j}: not a value of type {}", p.ty)))?;
            if let Some(k) = seen.iter().position(|s| *s == t) {
                return Err(at(format!("item {j}: the item of item {} again", k + 1)));
            }
            plain(&t).map_err(|w| at(format!("item {j}: {w}")))?;
            seen.push(t);
        }
        out.push((seen.join(JOIN), !seen.is_empty()));
    }
    Ok(out)
}

/// The one sentence of a filling: the first sentence whose places are exactly the parameters holding a value.
pub fn print(o: &Obligation, values: &Value) -> Result<String, String> {
    let filled = texts(o, values)?;
    let holding: Vec<usize> = (0..filled.len()).filter(|i| filled[*i].1).collect();
    let fits = o.sentences.iter().find(|s| {
        let mut here = s.places();
        here.sort_unstable();
        here == holding
    });
    let s = match fits {
        Some(s) => s,
        None => {
            return Err(format!(
                "obligation {}: no sentence of the kind has exactly the places of the parameters holding a value",
                o.id
            ))
        }
    };
    let mut out = String::new();
    for part in &s.parts {
        match part {
            Part::Text(t) => out.push_str(t),
            Part::Place(i) => out.push_str(&filled[*i].0),
        }
    }
    Ok(out)
}

/// The print of a values document from a JSON document's bytes; the refusal of a document that is not one.
pub fn print_bytes(o: &Obligation, bytes: &[u8]) -> Result<String, String> {
    let v = json::parse_unique(bytes).map_err(|x| format!("values: not one JSON document: {}", x.reason()))?;
    print(o, &v)
}

/// Every way `parts[k..]` matches `text[at..]`: each place's text, by part, pushed to `ways` (at most `TRIES`
/// tries; false where the bound is passed).
fn ways(parts: &[Part], k: usize, text: &str, at: usize, got: &mut Vec<(usize, String)>, out: &mut Vec<Vec<(usize, String)>>, tries: &mut usize) -> bool {
    *tries += 1;
    if *tries > TRIES {
        return false;
    }
    let rest = &text[at..];
    match parts.get(k) {
        None => {
            if rest.is_empty() {
                out.push(got.clone());
            }
            true
        }
        Some(Part::Text(t)) => !rest.starts_with(t.as_str()) || ways(parts, k + 1, text, at + t.len(), got, out, tries),
        Some(Part::Place(i)) => {
            let ends: Vec<usize> = match parts.get(k + 1) {
                None => vec![rest.len()],
                // every end at which the next text stands, overlapping ones among them
                Some(Part::Text(t)) => (0..=rest.len()).filter(|e| rest.is_char_boundary(*e) && rest[*e..].starts_with(t.as_str())).collect(),
                // two places side by side: every end the text allows
                Some(Part::Place(_)) => rest.char_indices().map(|(e, _)| e).chain([rest.len()]).collect(),
            };
            for e in ends {
                got.push((*i, rest[..e].to_string()));
                let ok = ways(parts, k + 1, text, at + e, got, out, tries);
                got.pop();
                if !ok {
                    return false;
                }
            }
            true
        }
    }
}

/// A value of the type from its printed text, where one prints so.
fn value_of(ty: &str, t: &str) -> Option<Value> {
    match ty {
        "integer" => {
            let d = t.strip_prefix('-').unwrap_or(t);
            let ok = !d.is_empty() && d.bytes().all(|b| b.is_ascii_digit()) && (d == "0" || !d.starts_with('0'));
            ok.then(|| Value::Int(t.to_string()))
        }
        "boolean" => match t {
            "true" => Some(Value::Bool(true)),
            "false" => Some(Value::Bool(false)),
            _ => None,
        },
        _ => Some(Value::Str(t.to_string())),
    }
}

/// The filling one way gives: each parameter's value from its place's text, the empty list for a `many` parameter
/// with no place; none where a parameter that is not `many` has no place or a text is of no value of its type.
fn filling(o: &Obligation, got: &[(usize, String)]) -> Option<Value> {
    let mut m: Vec<(String, Value)> = Vec::new();
    for (i, p) in o.parameters.iter().enumerate() {
        let t = got.iter().find(|(j, _)| *j == i).map(|(_, t)| t.as_str());
        let v = match (t, p.many) {
            (None, true) => Value::Arr(Vec::new()),
            (None, false) => return None,
            (Some(t), false) => value_of(&p.ty, t)?,
            (Some(t), true) => Value::Arr(t.split(JOIN).map(|x| value_of(&p.ty, x)).collect::<Option<Vec<Value>>>()?),
        };
        m.push((p.name.clone(), v));
    }
    Some(Value::Obj(m))
}

/// Whether sentence `s`, each of its places filled with its parameter's printed text, is `text` byte for byte.
fn is_text(s: &Sentence, filled: &[(String, bool)], text: &str) -> bool {
    let mut out = String::new();
    for part in &s.parts {
        match part {
            Part::Text(t) => out.push_str(t),
            Part::Place(i) => out.push_str(&filled[*i].0),
        }
    }
    out == text
}

/// The values of a text: the one filling, over all the sentences, that passes the printer's refusals and with which
/// the sentence that matched is the text byte for byte; else `null`.
pub fn parse(o: &Obligation, text: &[u8]) -> Value {
    parse_counted(o, text).0
}

/// What `parse` gives, and beside it the matcher's COUNT of the different fillings it found (`Some(n)`), or `None`
/// where the bound of tries was reached (or the text is not UTF-8, which no sentence is): the read-back's lift asks
/// for `Some(0)`, no filling at all, since `parse` gives `null` for none, for two or more and past the bound alike.
pub fn parse_counted(o: &Obligation, text: &[u8]) -> (Value, Option<usize>) {
    let text = match std::str::from_utf8(text) {
        Ok(t) => t,
        Err(_) => return (Value::Null, None),
    };
    let mut found: Vec<(Vec<u8>, Value)> = Vec::new();
    let mut tries = 0;
    for s in &o.sentences {
        let mut all: Vec<Vec<(usize, String)>> = Vec::new();
        if !ways(&s.parts, 0, text, 0, &mut Vec::new(), &mut all, &mut tries) {
            return (Value::Null, None);
        }
        for got in all {
            let Some(v) = filling(o, &got) else { continue };
            let Ok(filled) = texts(o, &v) else { continue };
            if !is_text(s, &filled, text) {
                continue;
            }
            let key = json::ordered(&v);
            if !found.iter().any(|(k, _)| *k == key) {
                found.push((key, v));
            }
        }
    }
    let n = found.len();
    match n {
        1 => (found.pop().map(|(_, v)| v).unwrap_or(Value::Null), Some(1)),
        _ => (Value::Null, Some(n)),
    }
}
