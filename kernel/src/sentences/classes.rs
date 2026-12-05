//! The closed list of quantity classes (kernel/lists/QUANTITY-CLASSES.json, schema assure-core.quantity-classes/v1),
//! taken in at build time as the kernel's other lists are, and its refusals, pure over the bytes it is handed.
//!
//! The file is one object of two keys, each closed and required: `schema` and `classes`. `classes` holds one class or
//! more, each an object of two keys, closed and required: `class`, a class name (an ASCII lower-case letter, then at
//! most 31 of those or `_`), none twice in the list, and `words`, one word or more, none twice in the class. A word is
//! one or more parts joined by one space: each part ASCII lower-case letters, or `...`, a gap where other words stand
//! (never the first or the last part, and never two side by side). No word stands in two classes. The list says which
//! words carry which quantity and nothing more: a word outside every class carries none, and the reader of the frame
//! (a later unit) is to give no reading for a class no slot of the kind's frame holds.
//!
//! A refusal is one line, `sentences: quantity classes: [class <name or n>: ][<place>: ]<condition>`, every place
//! counted from 1; a class name is shown only after it passes the name form, and a key outside the form is shown as
//! the load's `shown` shows it. No other byte of the file is shown. The word `quantity-classes` writes the load's
//! document: the schema, the classes and their words in the file's order, and the sha256 of the file's bytes.

use crate::json::{self, Value};
use crate::k1::Fail;
use crate::sha256;

/// The build's copy of kernel/lists/QUANTITY-CLASSES.json.
pub const FILE: &[u8] = include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/lists/QUANTITY-CLASSES.json"));
/// The class list's schema.
pub const SCHEMA: &str = "assure-core.quantity-classes/v1";
/// The load document's schema.
pub const LOAD_SCHEMA: &str = "assure-core.quantity-classes-load/v1";
const FILE_KEYS: [&str; 2] = ["schema", "classes"];
const CLASS_KEYS: [&str; 2] = ["class", "words"];
/// The most characters a class name holds.
const CLASS_MAX: usize = 32;
/// A gap part of a word.
const GAP: &str = "...";

/// One quantity class: its name and its words, in the file's order.
#[derive(Clone, Debug)]
pub struct Class {
    pub class: String,
    pub words: Vec<String>,
}

/// A class name: an ASCII lower-case letter, then at most 31 of those or `_`.
fn is_class(s: &str) -> bool {
    let mut cs = s.chars();
    cs.next().is_some_and(|c| c.is_ascii_lowercase())
        && s.chars().count() <= CLASS_MAX
        && cs.all(|c| c.is_ascii_lowercase() || c == '_')
}

/// A word of the list: parts joined by one space, each ASCII lower-case letters or the gap, the gap neither first,
/// last nor beside another gap.
fn is_word(s: &str) -> bool {
    let parts: Vec<&str> = s.split(' ').collect();
    let n = parts.len();
    parts.iter().enumerate().all(|(i, p)| {
        if *p == GAP {
            i != 0 && i + 1 != n && parts[i - 1] != GAP
        } else {
            !p.is_empty() && p.chars().all(|c| c.is_ascii_lowercase())
        }
    })
}

/// The class list from its bytes: the refusal is the part of the line after `sentences: quantity classes: `.
pub fn check(bytes: &[u8]) -> Result<Vec<Class>, String> {
    let doc = json::parse_unique(bytes).map_err(|x| format!("not one JSON document: {}", x.reason()))?;
    let Value::Obj(m) = &doc else { return Err("not an object".to_string()) };
    super::keys(m, &FILE_KEYS)?;
    if super::string(m, "schema")? != SCHEMA {
        return Err("key schema: not the form's schema".to_string());
    }
    let given = super::list(m, "classes")?;
    if given.is_empty() {
        return Err("key classes: no class".to_string());
    }
    let mut out: Vec<Class> = Vec::new();
    for (x, v) in given.iter().enumerate() {
        let i = x + 1;
        let Value::Obj(c) = v else { return Err(format!("class {i}: not an object")) };
        let name = super::string(c, "class").map_err(|w| format!("class {i}: {w}"))?;
        if !is_class(name) {
            return Err(format!("class {i}: key class: not a class name of the form"));
        }
        let at = |w: String| format!("class {name}: {w}");
        super::keys(c, &CLASS_KEYS).map_err(at)?;
        if let Some(k) = out.iter().position(|o| o.class == name) {
            return Err(at(format!("a class twice in the list (class {})", k + 1)));
        }
        let ws = super::list(c, "words").map_err(at)?;
        if ws.is_empty() {
            return Err(at("key words: no word".to_string()));
        }
        let mut words: Vec<String> = Vec::new();
        for (y, w) in ws.iter().enumerate() {
            let j = y + 1;
            let Value::Str(w) = w else { return Err(at(format!("word {j}: not a text"))) };
            if !is_word(w) {
                return Err(at(format!("word {j}: not a word of the form")));
            }
            if let Some(k) = words.iter().position(|o| o == w) {
                return Err(at(format!("word {j}: a word twice in the class (word {})", k + 1)));
            }
            for o in &out {
                if let Some(k) = o.words.iter().position(|ow| ow == w) {
                    return Err(at(format!("word {j}: the word of class {} word {}, a word in two classes", o.class, k + 1)));
                }
            }
            words.push(w.clone());
        }
        out.push(Class { class: name.to_string(), words });
    }
    Ok(out)
}

/// The build's copy, checked; the refusal as `check` gives it.
pub fn built() -> Result<Vec<Class>, String> {
    check(FILE)
}

/// The word `quantity-classes`: the handed file's bytes, or the build's copy where none is handed, checked, and the
/// load's document `{"schema", "classes": [{"class", "words"}], "sha256"}`.
pub fn run(handed: Option<&[u8]>) -> Result<Vec<u8>, Fail> {
    let bytes = handed.unwrap_or(FILE);
    let classes = check(bytes).map_err(|w| Fail(format!("sentences: quantity classes: {w}")))?;
    let rows: Vec<Value> = classes
        .iter()
        .map(|c| {
            Value::Obj(vec![
                ("class".to_string(), Value::Str(c.class.clone())),
                ("words".to_string(), Value::Arr(c.words.iter().map(|w| Value::Str(w.clone())).collect())),
            ])
        })
        .collect();
    let doc = Value::Obj(vec![
        ("schema".to_string(), Value::Str(LOAD_SCHEMA.to_string())),
        ("classes".to_string(), Value::Arr(rows)),
        ("sha256".to_string(), Value::Str(sha256::hex(bytes))),
    ]);
    Ok(json::ordered(&doc))
}
