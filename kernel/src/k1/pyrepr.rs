//! Python's repr() and type(v).__name__ of the values json.loads makes, only as far as ingest's refusal texts need them
//! (assure/checkers/identity/adapters/python_fastapi/pipeline.py:72, :74, :85 repr a declaration value of any JSON type;
//! :78 names a type). A string with a character above U+007F is outside K1's subset (exit 2, nothing written): its repr
//! depends on Unicode printability. An ASCII str is single-quoted unless it holds `'` and no `"`; `\\`, `\t`, `\n`,
//! `\r` and, under single quotes, `\'` are escaped, every other code point below 0x20 and 0x7f is `\xNN` lowercase.
//! :100 and :1165 are not reached: the kernel's stored digest is always 64 lowercase hex (the :97-100 check is kept, it
//! never fires), and it forms repository.files itself, every entry an object with a path (:1165 is not ported).

use super::Fail;
use crate::json::Value;

/// type(v).__name__ (a float never reaches here: the reader refuses it).
pub fn type_name(v: &Value) -> &'static str {
    match v {
        Value::Null => "NoneType",
        Value::Bool(_) => "bool",
        Value::Int(_) => "int",
        Value::Str(_) => "str",
        Value::Arr(_) => "list",
        Value::Obj(_) => "dict",
    }
}

/// repr(s) for a str: single quotes unless it holds a single quote and no double quote; backslash, the quote,
/// \t \n \r escaped, other control characters and DEL as \xNN; a non-ASCII str is exit 2.
pub fn str_repr(s: &str) -> Result<String, Fail> {
    if !s.is_ascii() {
        return Err(Fail::non_ascii_repr());
    }
    let quote = if s.contains('\'') && !s.contains('"') { '"' } else { '\'' };
    let mut out = String::with_capacity(s.len() + 2);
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
    Ok(out)
}

/// repr(v); `None` for an absent key (dict.get's default). A list is `[a, b]`, an object `{'k': v}` in the
/// declaration's key order, an int its decimal digits (a float never reaches here: the reader refuses it).
pub fn repr(v: Option<&Value>) -> Result<String, Fail> {
    match v {
        None => Ok("None".to_string()),
        Some(v) => repr_value(v),
    }
}

fn repr_value(v: &Value) -> Result<String, Fail> {
    Ok(match v {
        Value::Null => "None".to_string(),
        Value::Bool(true) => "True".to_string(),
        Value::Bool(false) => "False".to_string(),
        Value::Int(s) => s.clone(),
        Value::Str(s) => str_repr(s)?,
        Value::Arr(a) => {
            let mut parts = Vec::with_capacity(a.len());
            for x in a {
                parts.push(repr_value(x)?);
            }
            format!("[{}]", parts.join(", "))
        }
        Value::Obj(m) => {
            let mut parts = Vec::with_capacity(m.len());
            for (k, x) in m {
                parts.push(format!("{}: {}", str_repr(k)?, repr_value(x)?));
            }
            format!("{{{}}}", parts.join(", "))
        }
    })
}
