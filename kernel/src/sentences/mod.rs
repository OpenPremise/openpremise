//! The load of the profile sentences files (schema assure-core.profile.sentences/v1, and v2 and v3 beside it)
//! and its refusals, pure over the bytes it is handed: the files in the order the caller gives them and the vocabulary
//! list. Each vocabulary file is handed in as not open to a served claim, so that the load holds a scope kind DECLARED
//! by a handed file and does not judge whether its file is open to a served claim.
//!
//! A file is one object of four keys, each closed and required: `schema`, `profile_id` (a name of the form below),
//! `obligations` and `parameter_documents`. An obligation holds `obligation_id` (a name of the form), `sentences` (at
//! least one, each its `text` and the `sha256` of the text's UTF-8 bytes as 64 lower-case hex; the first is the
//! obligation's canonical sentence and the rest are its further sentences), `parameters` (each a `name` of the form and
//! a `type`, one of string, integer, boolean, kind and reference), `scope_kinds` (each a kind a handed vocabulary file
//! declares) and `stacks` (each a name of the form); no list of names holds a name twice. Each entry of
//! `parameter_documents` names one parameter of one obligation of the file and the name of its document, and every
//! parameter is named by exactly one entry; the load holds no order of the entries. The same bytes stand at most once
//! in one obligation, and never under two obligation ids of the profiles handed in; the same obligation id in two
//! profiles may hold the same sentence.
//!
//! A refusal is one line, `sentences: <doc>: [profile <id>: ][obligation <id or n>: ][<place>: ]<condition>`, every
//! place counted from 1; a profile id or an obligation id is shown only after it passes the name form, and a key
//! outside the form as `shown` shows it. No other byte of a sentences file is shown. The load's document names each
//! profile, its count of obligations and the sha256 of its file's bytes, in the order given.
//!
//! A v2 file (schema assure-core.profile.sentences/v2) is a v1 file but for three things; a v1 file loads as it did,
//! its braces no places and its document the same bytes. In a v2 file each sentence's text is a TEMPLATE: `{name}` is
//! a place, `name` one of the obligation's parameters (`sentence <j>: place <k>: names no parameter of the
//! obligation`); a `{` or `}` that opens or closes no place of that form is refused, with no escape form (`sentence
//! <j>: a brace that opens or closes no place`); the sha256 is over the template's bytes as written. Each further
//! sentence holds the first's places or fewer, each left out of a parameter whose `many` is true (`sentence <j>: place
//! <k>: a place the first sentence has not`; `sentence <j>: the place of parameter <m> left out, and parameter <m> is
//! not many`). A parameter holds `many` (true or false) and `held_to` (one or more of "declaration" and "line", none
//! twice, nothing else), both required. A parameter held to "declaration" is held, where the caller hands the
//! declaration's rows, to their members (the literal of the root `keys_within` row): its document must be one of them;
//! where the caller asks it and hands no rows, it is refused (`Members` below). The kinds' words (words.rs beside
//! this file) read the loaded kinds; nothing of this module reads or writes a rule file, a declaration or a claims
//! document.
//!
//! A v3 file (schema assure-core.profile.sentences/v3) is a v2 file but for one thing; a v1 or a v2 file loads as it
//! did, and a `frame` in one is a key outside the form, as before. A v3 obligation may hold `frame`, an object of two
//! keys, closed and required: `attribute`, one word or more, none twice (the kind's own words for what its lines
//! speak of; `frame: key attribute: no word`), and `slots`, one slot or more (`frame: key slots: no slot`). A slot is
//! an object of three keys, closed and required: `parameter`, the name of one of the obligation's parameters (`frame:
//! slot <j>: names no parameter of the obligation`) whose `many` is true (`frame: slot <j>: parameter <m>: not
//! many`), no parameter in two slots (`frame: slot <j>: the parameter of slot <k> again`); `polarity`, the name of a
//! class of the build's closed list of quantity classes (classes.rs beside this file; `frame: slot <j>: a polarity
//! outside the quantity classes`); and `role_words`, words naming that party in the kind's own terms, none twice, the
//! list possibly empty. A frame word is one or more parts joined by one space, each ASCII lower-case letters, digits,
//! `'` or `-`. Once the frame is read, each slot whose polarity is one of `eq`, `le`, `all_but` and `may` (the
//! classes whose empty list states a claim: exactly none, at most none, all with no exception, none may) is held to
//! the sentences, the slots in the frame's order: its parameter has a place in the first sentence (`frame: slot <j>: a
//! slot of polarity <word> names a parameter with no place in the first sentence`), and then no further sentence leaves
//! that place out (`sentence <j>: the place of parameter <m> left out, and its slot's polarity is <word>`), `<word>`
//! the slot's class; `none`, `ge`, `include` and `must` are not held, their empty list stating nothing. The templates
//! are a v2 file's, the printer's source, and the frame changes no word of `print` or `parse`; the load's document is a
//! v2 file's. A v3 file is not loaded where the build's class list is refused.

use crate::eval::kinds;
use crate::json::{self, Value};
use crate::k1::Fail;
use crate::sha256;

pub mod classes;
pub mod words;

/// The quantity classes whose empty list states a claim (`eq` exactly none, `le` at most none, `all_but` all with no
/// exception, `may` none may): a frame's slot of one of them is held to the sentences' places.
const CLAIM_WHEN_EMPTY: [&str; 4] = ["eq", "le", "all_but", "may"];

/// The sentences file's schema.
pub const SCHEMA: &str = "assure-core.profile.sentences/v1";
/// The second version's schema, taken beside the first.
pub const SCHEMA_V2: &str = "assure-core.profile.sentences/v2";
/// The third version's schema: a v2 file whose obligations may hold a frame.
pub const SCHEMA_V3: &str = "assure-core.profile.sentences/v3";
/// The load document's schema.
pub const LOAD_SCHEMA: &str = "assure-core.profile.sentences-load/v1";
const FILE_KEYS: [&str; 4] = ["schema", "profile_id", "obligations", "parameter_documents"];
const OBLIGATION_KEYS: [&str; 5] = ["obligation_id", "sentences", "parameters", "scope_kinds", "stacks"];
/// A v3 obligation's keys: the five, and `frame`, which it may leave out.
const OBLIGATION_KEYS_V3: [&str; 6] = ["obligation_id", "sentences", "parameters", "scope_kinds", "stacks", "frame"];
const FRAME_KEYS: [&str; 2] = ["attribute", "slots"];
const SLOT_KEYS: [&str; 3] = ["parameter", "polarity", "role_words"];
const SENTENCE_KEYS: [&str; 2] = ["text", "sha256"];
const PARAMETER_KEYS: [&str; 2] = ["name", "type"];
const PARAMETER_KEYS_V2: [&str; 4] = ["name", "type", "many", "held_to"];
/// The entries a v2 parameter's `held_to` may hold, and no other.
const HELD_TO: [&str; 2] = ["declaration", "line"];
const ENTRY_KEYS: [&str; 3] = ["obligation", "parameter", "document"];
const TYPES: [&str; 5] = ["string", "integer", "boolean", "kind", "reference"];
/// The most characters a name of the form holds.
const NAME_MAX: usize = 64;

/// One sentence of an obligation: its text and the sha256 of the text's bytes.
/// First user: the matcher of requirements lines, which reads the tables the load gives.
#[allow(dead_code)]
#[derive(Clone, Debug)]
pub struct Sentence {
    pub text: String,
    pub sha256: String,
    /// The template's parts in order: in a v1 file the whole text, one fixed part.
    pub parts: Vec<Part>,
}

/// A part of a template: fixed text, or the place of the parameter of that index.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Part {
    Text(String),
    Place(usize),
}

impl Sentence {
    /// The parameters this sentence has a place of, each once, by index.
    pub fn places(&self) -> Vec<usize> {
        let mut out: Vec<usize> = Vec::new();
        for p in &self.parts {
            if let Part::Place(i) = p {
                if !out.contains(i) {
                    out.push(*i);
                }
            }
        }
        out
    }
}

/// One parameter of an obligation: its name and its type, one of the five.
/// First user: the matcher of requirements lines, which reads the tables the load gives.
#[allow(dead_code)]
#[derive(Clone, Debug)]
pub struct Parameter {
    pub name: String,
    pub ty: String,
    /// v2: a set of values of the type (false in a v1 file).
    pub many: bool,
    /// v2: "declaration" and/or "line" (empty in a v1 file).
    pub held_to: Vec<String>,
}

/// One obligation: its id, its canonical sentence first and then its further sentences, its parameters, its scope kinds
/// and its stacks.
/// First user: the matcher of requirements lines, which reads the tables the load gives.
#[allow(dead_code)]
#[derive(Clone, Debug)]
pub struct Obligation {
    pub id: String,
    pub sentences: Vec<Sentence>,
    pub parameters: Vec<Parameter>,
    pub scope_kinds: Vec<String>,
    pub stacks: Vec<String>,
    /// v3: the kind's frame, where its obligation holds one.
    pub frame: Option<Frame>,
}

/// A v3 obligation's frame: the kind's words for what its lines speak of, and its slots.
/// First user: the frame's reader of requirements lines (a later unit).
#[allow(dead_code)]
#[derive(Clone, Debug)]
pub struct Frame {
    pub attribute: Vec<String>,
    pub slots: Vec<Slot>,
}

/// One slot of a frame: the index of a `many` parameter, a class of the quantity classes and the party's words.
/// First user: the frame's reader of requirements lines (a later unit).
#[allow(dead_code)]
#[derive(Clone, Debug)]
pub struct Slot {
    pub parameter: usize,
    pub polarity: String,
    pub role_words: Vec<String>,
}

/// One entry of `parameter_documents`: an obligation, one of its parameters and the name of that parameter's document.
/// First user: the matcher of requirements lines, which reads the tables the load gives.
#[allow(dead_code)]
#[derive(Clone, Debug)]
pub struct ParameterDocument {
    pub obligation: String,
    pub parameter: String,
    pub document: String,
}

/// One loaded profile: its id, the sha256 of its file's bytes, its obligations in the file's order and its entries.
/// First user: the matcher of requirements lines, which reads the tables the load gives.
#[allow(dead_code)]
#[derive(Clone, Debug)]
pub struct Profile {
    pub profile_id: String,
    pub sha256: String,
    /// Schema version of the sentences file: 1, 2, or 3.
    pub schema_version: u8,
    pub obligations: Vec<Obligation>,
    pub parameter_documents: Vec<ParameterDocument>,
}

/// A sentence held by the load, for the check of the same bytes under another obligation id.
struct Held {
    file: usize,
    profile: String,
    obligation: String,
    place: usize,
    text: String,
}

/// A file's own text as a refusal shows it: the rule of kinds.rs's `shown`.
fn shown(s: &str) -> String {
    if s.chars().any(char::is_control) {
        "(a text holding a control character)".to_string()
    } else {
        s.to_string()
    }
}

/// A name of the form: an ASCII letter or digit, `_` or `-`, then at most 63 of those or `.`.
pub fn is_name(s: &str) -> bool {
    let mut cs = s.chars();
    let first = match cs.next() {
        Some(c) => c.is_ascii_alphanumeric() || c == '_' || c == '-',
        None => false,
    };
    first && s.chars().count() <= NAME_MAX && cs.all(|c| c.is_ascii_alphanumeric() || c == '_' || c == '-' || c == '.')
}

/// 64 lower-case hex digits.
fn is_hex64(s: &str) -> bool {
    s.chars().count() == 64 && s.chars().all(|c| c.is_ascii_digit() || ('a'..='f').contains(&c))
}

fn obj(v: &Value) -> Result<&[(String, Value)], String> {
    match v {
        Value::Obj(m) => Ok(m.as_slice()),
        _ => Err("not an object".to_string()),
    }
}

/// Every key closed, then every key of the form present.
fn keys(m: &[(String, Value)], form: &[&str]) -> Result<(), String> {
    if let Some((k, _)) = m.iter().find(|(k, _)| !form.contains(&k.as_str())) {
        return Err(format!("key {}: a key outside the form", shown(k)));
    }
    match form.iter().find(|k| json::get(m, k).is_none()) {
        Some(k) => Err(format!("key {k}: a required key missing")),
        None => Ok(()),
    }
}

fn string<'a>(m: &'a [(String, Value)], key: &str) -> Result<&'a str, String> {
    match json::get(m, key) {
        Some(Value::Str(s)) => Ok(s.as_str()),
        Some(_) => Err(format!("key {key}: not a string")),
        None => Err(format!("key {key}: a required key missing")),
    }
}

fn list<'a>(m: &'a [(String, Value)], key: &str) -> Result<&'a [Value], String> {
    match json::get(m, key) {
        Some(Value::Arr(a)) => Ok(a.as_slice()),
        Some(_) => Err(format!("key {key}: not a list")),
        None => Err(format!("key {key}: a required key missing")),
    }
}

fn id_of(m: &[(String, Value)], key: &str) -> Result<String, String> {
    let s = string(m, key)?;
    if is_name(s) { Ok(s.to_string()) } else { Err(format!("key {key}: not an id of the form")) }
}

fn name_of(m: &[(String, Value)], key: &str) -> Result<String, String> {
    let s = string(m, key)?;
    if is_name(s) { Ok(s.to_string()) } else { Err(format!("key {key}: not a name of the form")) }
}

/// A list of names: each a string, passing `fits` (or refused with `why`), and none twice.
fn names(m: &[(String, Value)], key: &str, what: &str, fits: &dyn Fn(&str) -> bool, why: &str) -> Result<Vec<String>, String> {
    let mut out: Vec<String> = Vec::new();
    for (n, v) in list(m, key)?.iter().enumerate() {
        let j = n + 1;
        let s = match v {
            Value::Str(s) => s,
            _ => return Err(format!("{what} {j}: not a string")),
        };
        if !fits(s) {
            return Err(format!("{what} {j}: {why}"));
        }
        if let Some(k) = out.iter().position(|o| o == s) {
            return Err(format!("{what} {j}: a name twice in the list ({what} {})", k + 1));
        }
        out.push(s.clone());
    }
    Ok(out)
}

fn sentence(v: &Value, j: usize) -> Result<Sentence, String> {
    let at = |w: String| format!("sentence {j}: {w}");
    let m = obj(v).map_err(at)?;
    keys(m, &SENTENCE_KEYS).map_err(at)?;
    let text = string(m, "text").map_err(at)?;
    let held = string(m, "sha256").map_err(at)?;
    if !is_hex64(held) {
        return Err(at("key sha256: not 64 lower-case hex".to_string()));
    }
    if sha256::hex(text.as_bytes()) != held {
        return Err(at("a held sha256 that is not the sha256 of its bytes".to_string()));
    }
    Ok(Sentence { text: text.to_string(), sha256: held.to_string(), parts: vec![Part::Text(text.to_string())] })
}

fn parameter(v: &Value, j: usize, earlier: &[Parameter], v2: bool) -> Result<Parameter, String> {
    let at = |w: String| format!("parameter {j}: {w}");
    let m = obj(v).map_err(at)?;
    if v2 {
        keys(m, &PARAMETER_KEYS_V2).map_err(at)?;
    } else {
        keys(m, &PARAMETER_KEYS).map_err(at)?;
    }
    let name = name_of(m, "name").map_err(at)?;
    if let Some(k) = earlier.iter().position(|p| p.name == name) {
        return Err(at(format!("a name twice in the list (parameter {})", k + 1)));
    }
    let ty = string(m, "type").map_err(at)?;
    if !TYPES.contains(&ty) {
        return Err(at("a type outside string, integer, boolean, kind and reference".to_string()));
    }
    if !v2 {
        return Ok(Parameter { name, ty: ty.to_string(), many: false, held_to: Vec::new() });
    }
    let many = match json::get(m, "many") {
        Some(Value::Bool(b)) => *b,
        _ => return Err(at("key many: not true or false".to_string())),
    };
    let given = match json::get(m, "held_to") {
        Some(Value::Arr(a)) => a,
        _ => return Err(at("key held_to: not a list".to_string())),
    };
    if given.is_empty() {
        return Err(at("key held_to: no entry".to_string()));
    }
    let mut held_to: Vec<String> = Vec::new();
    for (x, e) in given.iter().enumerate() {
        let k = x + 1;
        let s = match e {
            Value::Str(s) => s,
            _ => return Err(at(format!("held_to entry {k}: not a text"))),
        };
        if !HELD_TO.contains(&s.as_str()) {
            return Err(at(format!("held_to entry {k}: not declaration or line")));
        }
        if let Some(i) = held_to.iter().position(|h| h == s) {
            return Err(at(format!("held_to entry {k}: an entry twice in the list (held_to entry {})", i + 1)));
        }
        held_to.push(s.clone());
    }
    Ok(Parameter { name, ty: ty.to_string(), many, held_to })
}

/// A v2 sentence's text as a template over the obligation's parameters: each `{name}` a place, `name` a parameter;
/// any other `{` or `}` refused.
fn template(text: &str, parameters: &[Parameter]) -> Result<Vec<Part>, String> {
    let stray = || "a brace that opens or closes no place".to_string();
    let mut parts: Vec<Part> = Vec::new();
    let mut fixed = String::new();
    let mut k = 0;
    let mut rest = text;
    while let Some(c) = rest.chars().next() {
        match c {
            '}' => return Err(stray()),
            '{' => {
                let after = &rest[1..];
                let close = match after.find(['{', '}']) {
                    Some(e) if after[e..].starts_with('}') => e,
                    _ => return Err(stray()),
                };
                k += 1;
                let name = &after[..close];
                let i = match parameters.iter().position(|p| p.name == name) {
                    Some(i) => i,
                    None => return Err(format!("place {k}: names no parameter of the obligation")),
                };
                if !fixed.is_empty() {
                    parts.push(Part::Text(std::mem::take(&mut fixed)));
                }
                parts.push(Part::Place(i));
                rest = &after[close + 1..];
            }
            _ => {
                fixed.push(c);
                rest = &rest[c.len_utf8()..];
            }
        }
    }
    if !fixed.is_empty() {
        parts.push(Part::Text(fixed));
    }
    Ok(parts)
}

/// Each further sentence holds the first's places, or fewer where each left out is of a `many` parameter.
fn phrasings(sentences: &[Sentence], parameters: &[Parameter]) -> Result<(), String> {
    let first = sentences[0].places();
    for (x, s) in sentences.iter().enumerate().skip(1) {
        let j = x + 1;
        let mut k = 0;
        for p in &s.parts {
            if let Part::Place(i) = p {
                k += 1;
                if !first.contains(i) {
                    return Err(format!("sentence {j}: place {k}: a place the first sentence has not"));
                }
            }
        }
        let here = s.places();
        for (i, p) in parameters.iter().enumerate() {
            if first.contains(&i) && !here.contains(&i) && !p.many {
                let m = i + 1;
                return Err(format!("sentence {j}: the place of parameter {m} left out, and parameter {m} is not many"));
            }
        }
    }
    Ok(())
}

/// A frame word: parts joined by one space, each ASCII lower-case letters, digits, `'` or `-`.
fn is_frame_word(s: &str) -> bool {
    s.split(' ').all(|p| !p.is_empty() && p.chars().all(|c| c.is_ascii_lowercase() || c.is_ascii_digit() || c == '\'' || c == '-'))
}

/// A list of frame words under `key`: each a text of the form and none twice; refused empty where `one` is set.
fn frame_words(m: &[(String, Value)], key: &str, what: &str, one: bool) -> Result<Vec<String>, String> {
    let given = list(m, key)?;
    if one && given.is_empty() {
        return Err(format!("key {key}: no word"));
    }
    let mut out: Vec<String> = Vec::new();
    for (x, v) in given.iter().enumerate() {
        let j = x + 1;
        let Value::Str(s) = v else { return Err(format!("{what} {j}: not a text")) };
        if !is_frame_word(s) {
            return Err(format!("{what} {j}: not a word of the form"));
        }
        if let Some(k) = out.iter().position(|o| o == s) {
            return Err(format!("{what} {j}: a word twice in the list ({what} {})", k + 1));
        }
        out.push(s.clone());
    }
    Ok(out)
}

/// A v3 obligation's frame over its parameters and the quantity classes: its refusal is the part of the line after
/// `obligation <id>: `.
fn frame(v: &Value, parameters: &[Parameter], classes: &[classes::Class]) -> Result<Frame, String> {
    let at = |w: String| format!("frame: {w}");
    let m = obj(v).map_err(|w| format!("key frame: {w}"))?;
    keys(m, &FRAME_KEYS).map_err(at)?;
    let attribute = frame_words(m, "attribute", "attribute word", true).map_err(at)?;
    let given = list(m, "slots").map_err(at)?;
    if given.is_empty() {
        return Err(at("key slots: no slot".to_string()));
    }
    let mut slots: Vec<Slot> = Vec::new();
    for (x, sv) in given.iter().enumerate() {
        let j = x + 1;
        let here = |w: String| at(format!("slot {j}: {w}"));
        let s = obj(sv).map_err(here)?;
        keys(s, &SLOT_KEYS).map_err(here)?;
        let name = string(s, "parameter").map_err(here)?;
        let i = match parameters.iter().position(|p| p.name == name) {
            Some(i) => i,
            None => return Err(here("names no parameter of the obligation".to_string())),
        };
        if !parameters[i].many {
            return Err(here(format!("parameter {}: not many", i + 1)));
        }
        if let Some(k) = slots.iter().position(|o| o.parameter == i) {
            return Err(here(format!("the parameter of slot {} again", k + 1)));
        }
        let polarity = string(s, "polarity").map_err(here)?;
        if !classes.iter().any(|c| c.class == polarity) {
            return Err(here("a polarity outside the quantity classes".to_string()));
        }
        let role_words = frame_words(s, "role_words", "role word", false).map_err(here)?;
        slots.push(Slot { parameter: i, polarity: polarity.to_string(), role_words });
    }
    Ok(Frame { attribute, slots })
}

/// A v3 obligation's sentences over its frame, once the frame is read, for each slot whose polarity is a class whose
/// empty list states a claim, the slots in the frame's order: first the frame's own fault, a slot whose parameter has
/// no place in the first sentence; then each further sentence holds the first's place of each such parameter. Its
/// refusal is the part of the line after `obligation <id>: `.
fn claim_slot_places(sentences: &[Sentence], frame: &Frame) -> Result<(), String> {
    let first = sentences[0].places();
    let held = |o: &Slot| CLAIM_WHEN_EMPTY.contains(&o.polarity.as_str());
    for (x, slot) in frame.slots.iter().enumerate() {
        if held(slot) && !first.contains(&slot.parameter) {
            let j = x + 1;
            let word = &slot.polarity;
            return Err(format!(
                "frame: slot {j}: a slot of polarity {word} names a parameter with no place in the first sentence"
            ));
        }
    }
    for (x, s) in sentences.iter().enumerate().skip(1) {
        let j = x + 1;
        let here = s.places();
        for slot in frame.slots.iter().filter(|o| held(o)) {
            let i = slot.parameter;
            if first.contains(&i) && !here.contains(&i) {
                let m = i + 1;
                let word = &slot.polarity;
                return Err(format!(
                    "sentence {j}: the place of parameter {m} left out, and its slot's polarity is {word}"
                ));
            }
        }
    }
    Ok(())
}

/// Obligation i of file n: its refusal is the part of the line after `profile <id>: `. `classes` is the quantity
/// classes where the file is a v3 file, and none where it is not.
#[allow(clippy::too_many_arguments)]
fn obligation(v: &Value, i: usize, n: usize, earlier: &[Obligation], held: &[Held], kinds: &[String], v2: bool, classes: Option<&[classes::Class]>) -> Result<Obligation, String> {
    let m = obj(v).map_err(|w| format!("obligation {i}: {w}"))?;
    let id = id_of(m, "obligation_id").map_err(|w| format!("obligation {i}: {w}"))?;
    let at = |w: String| format!("obligation {id}: {w}");
    if classes.is_some() {
        // the sixth key, `frame`, may be left out: every key closed, then the five required
        if let Some((k, _)) = m.iter().find(|(k, _)| !OBLIGATION_KEYS_V3.contains(&k.as_str())) {
            return Err(at(format!("key {}: a key outside the form", shown(k))));
        }
        keys(&m.iter().filter(|(k, _)| k != "frame").cloned().collect::<Vec<_>>(), &OBLIGATION_KEYS).map_err(at)?;
    } else {
        keys(m, &OBLIGATION_KEYS).map_err(at)?;
    }
    if earlier.iter().any(|o| o.id == id) {
        return Err(at("an obligation id twice in the profile".to_string()));
    }
    let given = list(m, "sentences").map_err(at)?;
    if given.is_empty() {
        return Err(at("key sentences: no canonical sentence".to_string()));
    }
    let mut sentences: Vec<Sentence> = Vec::new();
    for (x, sv) in given.iter().enumerate() {
        let j = x + 1;
        let s = sentence(sv, j).map_err(at)?;
        // the same bytes: first this obligation's earlier sentences, then those held before it, in load order
        if let Some(k) = sentences.iter().position(|o| o.text == s.text) {
            return Err(at(format!("sentences {} and {j}: the same bytes twice in one obligation", k + 1)));
        }
        if let Some(h) = held.iter().find(|h| h.obligation != id && h.text == s.text) {
            let other = if h.file == n {
                String::new()
            } else {
                format!(" of sentences file {} (profile {})", h.file, h.profile)
            };
            return Err(at(format!(
                "sentence {j}: the bytes of obligation {} sentence {}{other}, under another obligation id",
                h.obligation, h.place
            )));
        }
        sentences.push(s);
    }
    let mut parameters: Vec<Parameter> = Vec::new();
    for (x, pv) in list(m, "parameters").map_err(at)?.iter().enumerate() {
        let p = parameter(pv, x + 1, &parameters, v2).map_err(at)?;
        parameters.push(p);
    }
    if v2 {
        for (x, s) in sentences.iter_mut().enumerate() {
            let j = x + 1;
            s.parts = template(&s.text, &parameters).map_err(|w| at(format!("sentence {j}: {w}")))?;
        }
        phrasings(&sentences, &parameters).map_err(at)?;
    }
    let declared = |s: &str| kinds.iter().any(|k| k == s);
    let scope_kinds = names(m, "scope_kinds", "scope kind", &declared, "a kind no handed vocabulary file declares").map_err(at)?;
    let stacks = names(m, "stacks", "stack", &is_name, "not a name of the form").map_err(at)?;
    let frame = match (classes, json::get(m, "frame")) {
        (Some(cs), Some(f)) => Some(frame(f, &parameters, cs).map_err(at)?),
        _ => None,
    };
    if let Some(f) = &frame {
        claim_slot_places(&sentences, f).map_err(at)?;
    }
    Ok(Obligation { id, sentences, parameters, scope_kinds, stacks, frame })
}

/// The member: each entry, then each parameter of each obligation named by one.
fn member(m: &[(String, Value)], obligations: &[Obligation]) -> Result<Vec<ParameterDocument>, String> {
    let at = |w: String| format!("key parameter_documents: {w}");
    let mut out: Vec<ParameterDocument> = Vec::new();
    for (x, v) in list(m, "parameter_documents")?.iter().enumerate() {
        let j = x + 1;
        let here = |w: String| at(format!("entry {j}: {w}"));
        let e = obj(v).map_err(here)?;
        keys(e, &ENTRY_KEYS).map_err(here)?;
        for k in ENTRY_KEYS {
            string(e, k).map_err(here)?;
        }
        let document = name_of(e, "document").map_err(here)?;
        let ob = string(e, "obligation").map_err(here)?;
        let pa = string(e, "parameter").map_err(here)?;
        let o = match obligations.iter().find(|o| o.id == ob) {
            Some(o) => o,
            None => return Err(here("key obligation: no obligation of the file".to_string())),
        };
        if !o.parameters.iter().any(|p| p.name == pa) {
            return Err(here("key parameter: no parameter of that obligation".to_string()));
        }
        if let Some(k) = out.iter().position(|d| d.obligation == ob && d.parameter == pa) {
            return Err(here(format!("the obligation and parameter of entry {} again", k + 1)));
        }
        out.push(ParameterDocument { obligation: ob.to_string(), parameter: pa.to_string(), document });
    }
    for o in obligations {
        for (x, p) in o.parameters.iter().enumerate() {
            if !out.iter().any(|d| d.obligation == o.id && d.parameter == p.name) {
                return Err(format!(
                    "obligation {}: parameter {}: a parameter no entry of the key parameter_documents names",
                    o.id,
                    x + 1
                ));
            }
        }
    }
    Ok(out)
}

/// Normal form for zero-parameter fixed sentences: trim leading and trailing ASCII spaces (`0x20`), collapse internal
/// runs of ASCII space (`0x20`) to one `' '`, strip at most one trailing `'.'`, and ASCII lowercase. Tabs, line
/// endings, non-ASCII whitespace, multiple trailing dots, other punctuation, and non-ASCII letter case are left
/// untouched.
pub(crate) fn normal_form(s: &str) -> String {
    let mut collapsed = String::with_capacity(s.len());
    let mut prev_space = false;
    for c in s.trim_matches(' ').chars() {
        if c == ' ' {
            if !prev_space {
                collapsed.push(' ');
                prev_space = true;
            }
        } else {
            collapsed.push(c);
            prev_space = false;
        }
    }
    let trimmed = collapsed.strip_suffix('.').unwrap_or(&collapsed);
    trimmed.to_ascii_lowercase()
}

/// File n, after the profiles of the files before it: its refusal is the part of the line after `sentences file <n>: `.
fn profile(bytes: &[u8], n: usize, earlier: &[Profile], held: &mut Vec<Held>, kinds: &[String], members: &Members) -> Result<Profile, String> {
    let doc = json::parse_unique(bytes).map_err(|x| format!("not one JSON document: {}", x.reason()))?;
    let m = obj(&doc)?;
    keys(m, &FILE_KEYS)?;
    let (schema_version, v2, v3) = match string(m, "schema")? {
        SCHEMA => (1u8, false, false),
        SCHEMA_V2 => (2u8, true, false),
        SCHEMA_V3 => (3u8, true, true),
        _ => return Err("key schema: not the form's schema".to_string()),
    };
    // a v3 file's slots are held to the build's class list, checked here; a v1 or v2 file reads no class
    let classes = if v3 { Some(classes::built().map_err(|w| format!("quantity classes: {w}"))?) } else { None };
    let id = id_of(m, "profile_id")?;
    let at = |w: String| format!("profile {id}: {w}");
    if let Some(k) = earlier.iter().position(|p| p.profile_id == id) {
        return Err(at(format!("a profile id twice (sentences file {})", k + 1)));
    }
    let mut obligations: Vec<Obligation> = Vec::new();
    for (x, v) in list(m, "obligations").map_err(at)?.iter().enumerate() {
        let o = obligation(v, x + 1, n, &obligations, held, kinds, v2, classes.as_deref()).map_err(at)?;
        for (y, s) in o.sentences.iter().enumerate() {
            held.push(Held { file: n, profile: id.clone(), obligation: o.id.clone(), place: y + 1, text: s.text.clone() });
        }
        obligations.push(o);
    }
    if v2 {
        let mut zero_param_nf: Vec<(String, String)> = Vec::new();
        for o in &obligations {
            if !o.parameters.is_empty() {
                continue;
            }
            for (y, s) in o.sentences.iter().enumerate() {
                if s.text.is_empty() {
                    continue;
                }
                let nf = normal_form(&s.text);
                if nf.is_empty() {
                    return Err(at(format!("obligation {}: sentence {}: normal form is empty", o.id, y + 1)));
                }
                if let Some((_, prev)) = zero_param_nf.iter().find(|(k, _)| *k == nf) {
                    return Err(at(format!(
                        "obligation {}: sentence {}: same normal form as obligation {prev}",
                        o.id,
                        y + 1
                    )));
                }
                zero_param_nf.push((nf, o.id.clone()));
            }
        }
    }
    let parameter_documents = member(m, &obligations).map_err(at)?;
    held_to_declaration(&obligations, &parameter_documents, members).map_err(at)?;
    Ok(Profile { profile_id: id, sha256: sha256::hex(bytes), schema_version, obligations, parameter_documents })
}

/// What the load holds a parameter held to "declaration" to: nothing (the kinds' words, which do not ask it), the
/// refusal that no rows are handed, or the members of the declaration's rows.
pub enum Members {
    NotAsked,
    NotHanded,
    Handed(Vec<String>),
}

/// The members of the declaration's rows: the literal of each row at the root whose keyword is `keys_within`.
pub(crate) fn root_members(rows: &[crate::declaration::Row]) -> Vec<String> {
    let mut out: Vec<String> = Vec::new();
    for r in rows {
        if let (true, crate::declaration::Keyword::KeysWithin(ks)) = (r.steps.is_empty(), &r.kw) {
            out.extend(ks.iter().cloned());
        }
    }
    out
}

/// Each parameter held to "declaration" held to the members, as `members` asks.
fn held_to_declaration(obligations: &[Obligation], documents: &[ParameterDocument], members: &Members) -> Result<(), String> {
    for o in obligations {
        for (x, p) in o.parameters.iter().enumerate() {
            if !p.held_to.iter().any(|h| h == "declaration") {
                continue;
            }
            let at = |w: &str| format!("obligation {}: parameter {}: held to the declaration, and {w}", o.id, x + 1);
            match members {
                Members::NotAsked => {}
                Members::NotHanded => return Err(at("no declaration rows are handed")),
                Members::Handed(ms) => {
                    let named = documents.iter().find(|d| d.obligation == o.id && d.parameter == p.name);
                    if !named.is_some_and(|d| ms.iter().any(|m| *m == d.document)) {
                        return Err(at("its document names no member of the declaration's rows"));
                    }
                }
            }
        }
    }
    Ok(())
}

/// The load: the vocabulary list checked first, then each sentences file in the order given.
pub fn load(files: &[Vec<u8>], vocabulary: &[kinds::Entry], members: &Members) -> Result<Vec<Profile>, Fail> {
    let list = kinds::check(vocabulary).map_err(|r| Fail(format!("sentences: vocabulary: {}", r.why)))?;
    let ids = list.ids();
    let mut profiles: Vec<Profile> = Vec::new();
    let mut held: Vec<Held> = Vec::new();
    for (x, bytes) in files.iter().enumerate() {
        let n = x + 1;
        let p = profile(bytes, n, &profiles, &mut held, &ids, members).map_err(|w| Fail(format!("sentences: sentences file {n}: {w}")))?;
        profiles.push(p);
    }
    Ok(profiles)
}

/// The load's document: `{"schema", "profiles": [{"profile_id", "obligations", "sha256"}]}`, the profiles in the order
/// given, for a v2 or a v3 file as for a v1 file. `rows` is the members of the declaration's rows where the caller hands them;
/// handed where no handed file holds a parameter held to "declaration", the load is refused.
pub fn run(files: &[Vec<u8>], vocabulary: &[kinds::Entry], rows: Option<Vec<String>>) -> Result<Vec<u8>, Fail> {
    let handed = rows.is_some();
    let members = match rows {
        Some(ms) => Members::Handed(ms),
        None => Members::NotHanded,
    };
    let profiles = load(files, vocabulary, &members)?;
    let needed = profiles
        .iter()
        .any(|p| p.obligations.iter().any(|o| o.parameters.iter().any(|q| q.held_to.iter().any(|h| h == "declaration"))));
    if handed && !needed {
        return Err(Fail(
            "sentences: declaration-rows: handed, and no handed sentences file holds a parameter held to the declaration".to_string(),
        ));
    }
    let rows: Vec<Value> = profiles
        .iter()
        .map(|p| {
            Value::Obj(vec![
                ("profile_id".to_string(), Value::Str(p.profile_id.clone())),
                ("obligations".to_string(), Value::Int(p.obligations.len().to_string())),
                ("sha256".to_string(), Value::Str(p.sha256.clone())),
            ])
        })
        .collect();
    let doc = Value::Obj(vec![
        ("schema".to_string(), Value::Str(LOAD_SCHEMA.to_string())),
        ("profiles".to_string(), Value::Arr(rows)),
    ]);
    Ok(json::ordered(&doc))
}

#[cfg(test)]
mod tests {
    use super::normal_form;

    #[test]
    fn normal_form_rules_and_boundaries() {
        assert_eq!(
            normal_form("No backup job runs outside the maintenance window."),
            "no backup job runs outside the maintenance window"
        );
        assert_eq!(
            normal_form("  NO   backup  job runs outside the maintenance window  "),
            "no backup job runs outside the maintenance window"
        );
        assert_ne!(
            normal_form("No backup job runs outside the maintenance window.."),
            normal_form("No backup job runs outside the maintenance window.")
        );
        assert_ne!(
            normal_form("No backup\tjob runs outside the maintenance window."),
            normal_form("No backup job runs outside the maintenance window.")
        );
        assert_ne!(
            normal_form("No backup job runs outside the maintenance window?"),
            normal_form("No backup job runs outside the maintenance window.")
        );
        assert_eq!(normal_form("."), "");
        assert_eq!(normal_form("   "), "");
        assert_eq!(normal_form("É"), "É");
    }
}
