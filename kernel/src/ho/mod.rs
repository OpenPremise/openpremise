//! The observed HTTP profile's fact-makers, the folder named by its kinds file's prefix `ho`: the list of steps
//! (`STEPS`), in the order of making, and one module a maker. Each maker reads the profile's input as the driver hands
//! it (trunk/step.rs, `Input::Ho`: the facts file `raw/HTTP-FACTS.json` and the side file
//! `raw/COLLECTION-SIDECAR.json`; and, for ho.intake alone, the entry's own word on the bundle, `intake`, which is no
//! file of it and which `nesting_refusal` does not speak of) and the checked vocabulary list, and nothing else: no
//! table, no rule set, no facts
//! document, no file and no clock; it calls no function of the evaluator, holds no state between calls, gives no fact
//! an id and no gap an index, and changes no fact an earlier step made. Every maker writes what the bundle holds at
//! the member named, as sent: it folds no letter case, trims nothing, fills no default and drops no entry, and it
//! decides nothing about the requirement. Nothing the customer wrote stops a maker: for that it writes the closed word
//! the kind's paper gives. A maker stops only on a fault of ours: the checked list holds its kind with operands its
//! code does not know, or the driver hands it another stage's input.
//!
//! A JSON file of the bundle is read by the reader of this folder (`read`), from its bytes as sent: no byte is changed
//! before or during the read. It reads by the JSON grammar: a number is kept as its written text and judged as well
//! formed or not, and by two tests at the read, at any depth: an integer (no point and no exponent) written with more
//! than `MAX_INT_DIGITS` digits, the sign aside, and a number with a point or an exponent whose text does not parse
//! to a finite double are not JSON to this reader (the file reads `unreadable`). The second is the one judgement of a
//! number's value the reader makes: finite or not, nothing else; the double is kept nowhere and written nowhere.
//! Past the read, nothing of a number's value is read but whether it is an integer and, for two operands, its
//! written digits; a name written twice in one object, at any depth, is not JSON to this reader (the file reads
//! `unreadable`), the name already seen found in an ordered set of the object's names; a byte-order mark, the
//! constants NaN and Infinity, a lone surrogate escape and bytes that are no UTF-8 are not JSON. A file whose lists and
//! objects stand nested more than `MAX_NESTING` deep is not read and is never `unreadable`: the reader ends it by a
//! word of its own (`NESTED_PAST_BOUND`) at the list or object that would stand one past the bound, and nothing it
//! read leaves it. `nesting_refusal` gives the entry that refusal, the file named as the input hands it and the bound,
//! and every step of this folder stops on it (`input`), so no maker writes a fact of such a bundle. The reader holds
//! its open lists and objects in a list of its own, so that no file the customer hands reaches the stack by its
//! nesting.

use std::collections::BTreeSet;

use crate::eval::kinds::KindList;
use crate::trunk::step::{Entry, HoInput, Input, Optional, Stop};

mod cache_entry;
mod cookie_doc;
mod doc;
mod endpoint;
mod framing;
mod hdr_endpoint;
mod intake;
mod nosniff_entry;
mod raw_file;
mod sts_doc;
mod sts_entry;
mod sts_syntax;
mod withheld;

/// The steps' names: a closed list in code, never taken from an input. A later step's name is a later member.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Name {
    RawFile,
    Doc,
    Endpoint,
    NosniffEntry,
    Withheld,
    StsDoc,
    HdrEndpoint,
    CacheEntry,
    StsEntry,
    Intake,
    LengthFraming,
    SetCookieDoc,
    StsSyntax,
}

impl Name {
    /// The step's name as the driver's lines write it.
    pub const fn word(self) -> &'static str {
        match self {
            Name::RawFile => "raw_file",
            Name::Doc => "doc",
            Name::Endpoint => "endpoint",
            Name::NosniffEntry => "nosniff_entry",
            Name::Withheld => "withheld",
            Name::StsDoc => "sts_doc",
            Name::HdrEndpoint => "hdr_endpoint",
            Name::CacheEntry => "cache_entry",
            Name::StsEntry => "sts_entry",
            Name::Intake => "intake",
            Name::LengthFraming => "framing",
            Name::SetCookieDoc => "cookie_doc",
            Name::StsSyntax => "sts_syntax",
        }
    }
}

/// The list of steps, in the order of making: one entry a step, its name, its maker's module, its function and the
/// earlier steps whose facts it reads. The two files first, then the bundle's own words of coverage, then each
/// selected endpoint, whose entries_read the entry facts stand on, then the withheld lines. Each maker reads the
/// words it shares with an earlier kind from the input by this folder's functions, not from an earlier step's facts.
pub const STEPS: &[Entry] = &[
    Entry { name: Name::RawFile.word(), module: "ho/raw_file.rs", step: raw_file::make, reads: &[] },
    Entry { name: Name::Doc.word(), module: "ho/doc.rs", step: doc::make, reads: &[] },
    Entry { name: Name::Endpoint.word(), module: "ho/endpoint.rs", step: endpoint::make, reads: &[] },
    Entry {
        name: Name::NosniffEntry.word(),
        module: "ho/nosniff_entry.rs",
        step: nosniff_entry::make,
        reads: &[],
    },
    Entry { name: Name::Withheld.word(), module: "ho/withheld.rs", step: withheld::make, reads: &[] },
    // the second group's kinds, after the built ones: the bundle's words, each selected endpoint, its entries
    Entry { name: Name::StsDoc.word(), module: "ho/sts_doc.rs", step: sts_doc::make, reads: &[] },
    Entry {
        name: Name::HdrEndpoint.word(),
        module: "ho/hdr_endpoint.rs",
        step: hdr_endpoint::make,
        reads: &[],
    },
    Entry { name: Name::CacheEntry.word(), module: "ho/cache_entry.rs", step: cache_entry::make, reads: &[] },
    Entry { name: Name::StsEntry.word(), module: "ho/sts_entry.rs", step: sts_entry::make, reads: &[] },
    // a group of its own, after the bundle's kinds: the entry's word on the bundle, written as handed
    Entry { name: Name::Intake.word(), module: "ho/intake.rs", step: intake::make, reads: &[] },
    // the third group's kinds, after the intake: each selected endpoint's framing words
    Entry { name: Name::LengthFraming.word(), module: "ho/framing.rs", step: framing::make, reads: &[] },
    Entry { name: Name::SetCookieDoc.word(), module: "ho/cookie_doc.rs", step: cookie_doc::make, reads: &[] },
    // the fourth group's kind, after the third's: each selected endpoint's Strict-Transport-Security lines read whole
    Entry { name: Name::StsSyntax.word(), module: "ho/sts_syntax.rs", step: sts_syntax::make, reads: &[] },
];

/// The profile's input, or a stop where the driver hands another stage's; and a stop where a file of the input is
/// nested past the reader's bound (`nesting_refusal`): the entry stops such a bundle before any step, so a step
/// handed one is a fault of ours. Every step of this folder takes its input here, so none writes a fact of it.
fn input(given: &Input) -> Result<&HoInput, Stop> {
    let h = match given {
        Input::Ho(h) => h,
        Input::Pd(_) => return Err(Stop),
        Input::My(_) => return Err(Stop),
        Input::Po(_) => return Err(Stop),
        Input::Py(_) => return Err(Stop),
        Input::Js(_) | Input::Express { .. } => return Err(Stop),
    };
    match nesting_refusal(h) {
        None => Ok(h),
        Some(_) => Err(Stop),
    }
}

/// The word of the reader's refusal of a file nested past its bound: a word of its own for this one cause, never
/// `unreadable`.
pub const NESTED_PAST_BOUND: &str = "nested_past_bound";

/// The facts file's name as the input hands it (trunk/step.rs, `HoInput::facts`).
pub const FACTS_FILE: &str = "raw/HTTP-FACTS.json";

/// The side file's name as the input hands it (trunk/step.rs, `HoInput::sidecar`).
pub const SIDECAR_FILE: &str = "raw/COLLECTION-SIDECAR.json";

/// The reader's refusal of a file of the input nested past its bound: the word (`NESTED_PAST_BOUND`), the file by
/// its name as the input hands it, and the bound as the reader holds it (`MAX_NESTING`). It carries nothing of the
/// file.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct NestingRefusal {
    pub word: &'static str,
    pub file: &'static str,
    pub bound: usize,
}

/// The entry's one function to read the refusal from: none where no file of the input is nested past the bound;
/// else the refusal for the first such file in the order of the input's members (`facts`, then `sidecar`). Each
/// handed file is read by this folder's reader (`outcome`); a file not handed, a file that reads, and a file that
/// is no JSON before its nesting passes the bound give none.
pub fn nesting_refusal(input: &HoInput) -> Option<NestingRefusal> {
    [(FACTS_FILE, &input.facts), (SIDECAR_FILE, &input.sidecar)]
        .into_iter()
        .find(|(_, o)| handed(o).is_some_and(|b| matches!(outcome(b), Outcome::NestedPastBound)))
        .map(|(file, _)| NestingRefusal { word: NESTED_PAST_BOUND, file, bound: MAX_NESTING })
}

/// A stop where the checked list does not hold the kind with exactly these operands in this order: the step's code
/// knows no other form of its kind.
fn known(kinds: &KindList, kind: &str, operands: &[&str]) -> Result<(), Stop> {
    let decl = kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == kind).ok_or(Stop)?;
    let names: Vec<&str> = decl.operands.iter().map(|o| o.name.as_str()).collect();
    if names == operands { Ok(()) } else { Err(Stop) }
}

/// A file of the input: its bytes where handed.
fn handed(o: &Optional) -> Option<&[u8]> {
    match o {
        Optional::Handed(b) => Some(b),
        Optional::NotHanded => None,
    }
}

/// How a JSON file of the bundle reads: none where it is not handed; else its read by this folder's reader, none
/// within where its bytes are not one JSON value by the JSON grammar (`read`).
fn read_json(o: &Optional) -> Option<Option<Node>> {
    handed(o).map(read)
}

/// The greatest depth of lists and objects a JSON file of the bundle is read at (the file's top value at depth 1): a
/// file nested deeper is not read and is never `unreadable`; the reader ends it as nested past the bound
/// (`Outcome::NestedPastBound`, `nesting_refusal`). It is a bound of this folder's reader alone.
const MAX_NESTING: usize = 256;

/// The most digits an integer of a JSON file of the bundle is read with, the sign aside (`-` is no digit): an integer
/// written with more is not read (`unreadable`). It is the figure the tree's own reader holds, counted as it counts
/// (kernel/src/json.rs, `const MAX_INT_DIGITS: usize = 4300;`, line 94, and its `number`): the digits of a number
/// with no point and no exponent, as written, its leading minus sign not among them.
const MAX_INT_DIGITS: usize = 4300;

/// A JSON file's members where it reads as a JSON object; none otherwise.
fn object(o: &Optional) -> Option<Vec<(String, Node)>> {
    match read_json(o) {
        Some(Some(Node::Obj(m))) => Some(m),
        _ => None,
    }
}

// ---- a JSON file as read by this folder's reader

/// One value of a JSON file as sent. A number keeps its written text: past the reader's two tests of a number
/// (`read`), it is read only as an integer or not (no point and no exponent), and, for `facts.status_code` and a
/// withheld row's `line`, by its written digits.
#[derive(Debug)]
enum Node {
    Null,
    Bool(bool),
    Num(String),
    Str(String),
    Arr(Vec<Node>),
    Obj(Vec<(String, Node)>),
}

impl Node {
    /// The value at `key` of an object; none for a missing key or a value that is no object.
    fn get(&self, key: &str) -> Option<&Node> {
        match self {
            Node::Obj(m) => get(m, key),
            _ => None,
        }
    }

    /// The text of a text value; none for any other value.
    fn as_str(&self) -> Option<&str> {
        match self {
            Node::Str(t) => Some(t),
            _ => None,
        }
    }

    /// The written text of an integer: a number with no point and no exponent; none for any other value (`true` and
    /// `false` are no integers).
    fn as_int(&self) -> Option<&str> {
        match self {
            Node::Num(t) if !t.contains(['.', 'e', 'E']) => Some(t),
            _ => None,
        }
    }

    /// An object's members; none for any other value.
    fn as_obj(&self) -> Option<&[(String, Node)]> {
        match self {
            Node::Obj(m) => Some(m),
            _ => None,
        }
    }

    /// A list's items; none for any other value.
    fn as_arr(&self) -> Option<&[Node]> {
        match self {
            Node::Arr(a) => Some(a),
            _ => None,
        }
    }
}

/// The value at `key` among an object's members: its one place (the reader reads no object with a name twice).
fn get<'a>(m: &'a [(String, Node)], key: &str) -> Option<&'a Node> {
    m.iter().find(|(k, _)| k == key).map(|(_, v)| v)
}

/// A list or an object still open while the reader reads its members; for an object, the ordered set of the names
/// read so far and the name awaiting its value.
enum Open {
    Arr(Vec<Node>),
    Obj(Vec<(String, Node)>, BTreeSet<String>, String),
}

/// A file's value as this folder's reader (`outcome`) reads it: the bytes as sent as one JSON value by the JSON
/// grammar (RFC 8259), white space around it, or none.
/// None for bytes that are no UTF-8 (a byte-order mark included, which is no JSON), anything of no JSON form, a number
/// not well formed (a leading zero, a plus sign, no integer part, no digit after the point or after the exponent), an
/// integer of more than `MAX_INT_DIGITS` digits, a number with a point or an exponent that a double does not hold as
/// finite, a constant that is no JSON (NaN, Infinity), a raw control character or a lone surrogate escape in a text,
/// a name written twice in one object (found in the object's ordered set of names, not by walking its members). A
/// file whose lists and objects stand nested more than `MAX_NESTING` deep is none here, and is told apart by
/// `outcome`, the reader itself.
fn read(bytes: &[u8]) -> Option<Node> {
    match outcome(bytes) {
        Outcome::Value(n) => Some(n),
        Outcome::NoJson | Outcome::NestedPastBound => None,
    }
}

/// The reader's three outcomes for a file's bytes as sent.
enum Outcome {
    /// One JSON value, read whole.
    Value(Node),
    /// No JSON to this reader: every cause `read` names (a file a maker writes `unreadable` of).
    NoJson,
    /// Nested past the bound: the list or object that would stand at depth `MAX_NESTING` + 1 was met before any byte
    /// that is no JSON. Nothing read leaves the reader; no tree is kept.
    NestedPastBound,
}

/// The reader, by the order of the bytes: the first cause met decides. Bytes that are no UTF-8 are judged where they
/// stand: the bytes before the first of them are read, and a list or object one past the bound among them ends the
/// file as nested past the bound; else, with such a byte, the file is no JSON. Nothing is written to the bytes and no
/// copy of them is made.
fn outcome(bytes: &[u8]) -> Outcome {
    let (s, whole) = match std::str::from_utf8(bytes) {
        Ok(s) => (s, true),
        Err(e) => match std::str::from_utf8(&bytes[..e.valid_up_to()]) {
            Ok(s) => (s, false),
            Err(_) => return Outcome::NoJson,
        },
    };
    let mut past = false;
    match value(s, &mut past) {
        _ if past => Outcome::NestedPastBound,
        Some(n) if whole => Outcome::Value(n),
        _ => Outcome::NoJson,
    }
}

/// The JSON grammar over a text: its one value, white space around it, or none; `past` set, and none, at the list or
/// object that would stand at depth `MAX_NESTING` + 1, before it is opened and before any byte after it is read. Open
/// lists and objects stand in the list `stack`, so the reader does not recurse, and the stack never holds more than
/// `MAX_NESTING` of them.
fn value(s: &str, past: &mut bool) -> Option<Node> {
    let mut r = Reader { s, b: s.as_bytes(), i: 0 };
    let mut stack: Vec<Open> = Vec::new();
    'value: loop {
        // a value starts here; a list or an object here stands at depth stack.len() + 1
        r.ws();
        let mut done = match r.peek()? {
            c @ (b'{' | b'[') => {
                if stack.len() + 1 > MAX_NESTING {
                    *past = true;
                    return None;
                }
                r.i += 1;
                r.ws();
                if c == b'{' {
                    if r.peek()? == b'}' {
                        r.i += 1;
                        Node::Obj(Vec::new())
                    } else {
                        let key = r.key()?;
                        let names = BTreeSet::from([key.clone()]);
                        stack.push(Open::Obj(Vec::new(), names, key));
                        continue 'value;
                    }
                } else if r.peek()? == b']' {
                    r.i += 1;
                    Node::Arr(Vec::new())
                } else {
                    stack.push(Open::Arr(Vec::new()));
                    continue 'value;
                }
            }
            _ => r.scalar()?,
        };
        // the value `done` is whole: hand it to the list or object it stands in, closing each that ends here
        loop {
            r.ws();
            let Some(top) = stack.last_mut() else {
                return if r.i == r.b.len() { Some(done) } else { None };
            };
            match top {
                Open::Arr(items) => {
                    items.push(done);
                    match r.peek()? {
                        b',' => {
                            r.i += 1;
                            continue 'value;
                        }
                        b']' => r.i += 1,
                        _ => return None,
                    }
                }
                Open::Obj(members, names, key) => {
                    members.push((std::mem::take(key), done));
                    match r.peek()? {
                        b',' => {
                            r.i += 1;
                            r.ws();
                            let k = r.key()?;
                            // a name the object already holds: no JSON to this reader
                            if !names.insert(k.clone()) {
                                return None;
                            }
                            *key = k;
                            continue 'value;
                        }
                        b'}' => r.i += 1,
                        _ => return None,
                    }
                }
            }
            done = match stack.pop()? {
                Open::Arr(items) => Node::Arr(items),
                Open::Obj(members, _, _) => Node::Obj(members),
            };
        }
    }
}
/// The reader's place in the bytes; it reads them and writes nothing.
struct Reader<'a> {
    s: &'a str,
    b: &'a [u8],
    i: usize,
}

impl Reader<'_> {
    fn ws(&mut self) {
        while self.i < self.b.len() && matches!(self.b[self.i], b' ' | b'\t' | b'\n' | b'\r') {
            self.i += 1;
        }
    }

    fn peek(&self) -> Option<u8> {
        self.b.get(self.i).copied()
    }

    /// A name, then its colon.
    fn key(&mut self) -> Option<String> {
        if self.peek()? != b'"' {
            return None;
        }
        let k = self.text()?;
        self.ws();
        if self.peek()? != b':' {
            return None;
        }
        self.i += 1;
        Some(k)
    }

    fn scalar(&mut self) -> Option<Node> {
        match self.peek()? {
            b'"' => Some(Node::Str(self.text()?)),
            b't' => self.literal("true", Node::Bool(true)),
            b'f' => self.literal("false", Node::Bool(false)),
            b'n' => self.literal("null", Node::Null),
            b'-' | b'0'..=b'9' => self.number(),
            // NaN, Infinity, a plus sign, a point and anything else: no JSON
            _ => None,
        }
    }

    fn literal(&mut self, word: &str, n: Node) -> Option<Node> {
        if self.s[self.i..].starts_with(word) {
            self.i += word.len();
            Some(n)
        } else {
            None
        }
    }

    fn digits(&mut self) -> usize {
        let start = self.i;
        while matches!(self.peek(), Some(b'0'..=b'9')) {
            self.i += 1;
        }
        self.i - start
    }

    /// A number as JSON writes it, kept as its written text: `-`, then `0` or a digit not 0 and digits, then a point
    /// and one or more digits, then `e` or `E`, a sign, and one or more digits. A digit after a leading `0` is left
    /// for the caller, which finds no JSON there. Then the two tests of a number, each none where it fails: an integer
    /// (no point and no exponent) whose digits, the sign aside, are more than `MAX_INT_DIGITS`; a number with a point
    /// or an exponent whose written text, parsed as a double by the language's own correctly rounded parse, is not
    /// finite. Of the double nothing is used but finite or not; it is kept and written nowhere.
    fn number(&mut self) -> Option<Node> {
        let start = self.i;
        if self.peek() == Some(b'-') {
            self.i += 1;
        }
        let int_digits = match self.peek()? {
            b'0' => {
                self.i += 1;
                1
            }
            b'1'..=b'9' => self.digits(),
            _ => return None,
        };
        let mut integer = true;
        if self.peek() == Some(b'.') {
            integer = false;
            self.i += 1;
            if self.digits() == 0 {
                return None;
            }
        }
        if matches!(self.peek(), Some(b'e' | b'E')) {
            integer = false;
            self.i += 1;
            if matches!(self.peek(), Some(b'+' | b'-')) {
                self.i += 1;
            }
            if self.digits() == 0 {
                return None;
            }
        }
        let text = &self.s[start..self.i];
        if integer {
            // a count of digits as written, no judgement of value
            if int_digits > MAX_INT_DIGITS {
                return None;
            }
        } else if !text.parse::<f64>().ok()?.is_finite() {
            // finite or not, nothing else
            return None;
        }
        Some(Node::Num(text.to_string()))
    }

    fn hex4(&mut self) -> Option<u32> {
        let h = self.s.get(self.i..self.i + 4)?;
        if !h.bytes().all(|c| c.is_ascii_hexdigit()) {
            return None;
        }
        self.i += 4;
        u32::from_str_radix(h, 16).ok()
    }

    /// A text, its quotes included: a raw control character is no JSON; an escape `\uXXXX` is its character, a pair
    /// of escapes one character of two halves, and a half with no partner no JSON.
    fn text(&mut self) -> Option<String> {
        self.i += 1;
        let mut out = String::new();
        loop {
            let run = self.i;
            while self.i < self.b.len() && !matches!(self.b[self.i], b'"' | b'\\' | 0x00..=0x1f) {
                self.i += 1;
            }
            out.push_str(&self.s[run..self.i]);
            match self.peek()? {
                b'"' => {
                    self.i += 1;
                    return Some(out);
                }
                b'\\' => {
                    self.i += 1;
                    let c = self.peek()?;
                    self.i += 1;
                    let ch = match c {
                        b'"' => '"',
                        b'\\' => '\\',
                        b'/' => '/',
                        b'b' => '\u{08}',
                        b'f' => '\u{0c}',
                        b'n' => '\n',
                        b'r' => '\r',
                        b't' => '\t',
                        b'u' => {
                            let hi = self.hex4()?;
                            let cp = if (0xD800..0xDC00).contains(&hi) {
                                if self.b.get(self.i) != Some(&b'\\') || self.b.get(self.i + 1) != Some(&b'u') {
                                    return None;
                                }
                                self.i += 2;
                                let lo = self.hex4()?;
                                if !(0xDC00..0xE000).contains(&lo) {
                                    return None;
                                }
                                0x10000 + ((hi - 0xD800) << 10) + (lo - 0xDC00)
                            } else {
                                hi
                            };
                            // a lone second half (0xDC00 to 0xDFFF) is no character
                            char::from_u32(cp)?
                        }
                        _ => return None,
                    };
                    out.push(ch);
                }
                _ => return None,
            }
        }
    }
}


// ---- the bundle's words, each by its sentence on the kinds' page

/// The bundle's facts file and side file, each its members where it reads as a JSON object.
struct Files {
    facts: Option<Vec<(String, Node)>>,
    sidecar: Option<Vec<(String, Node)>>,
}

impl Files {
    fn of(p: &HoInput) -> Files {
        Files { facts: object(&p.facts), sidecar: object(&p.sidecar) }
    }
}

/// Whether a text is an endpoint id of the collector's form, `endpoint-` and three digits, in full.
fn endpoint_id(t: &str) -> bool {
    t.len() == 12 && t.starts_with("endpoint-") && t.as_bytes()[9..].iter().all(u8::is_ascii_digit)
}

/// The facts' `selected_scope.endpoint_tokens` read, the first that applies: `unread` where the facts are not a JSON
/// object, or `selected_scope` is absent or no object, or `endpoint_tokens` is absent or no object; `empty` where it
/// is an object with no key; `id_unreadable` where a key is no endpoint id; `complete` otherwise. With the word, the
/// keys as sent, in their order (none but where the word is `complete`).
fn selection(files: &Files) -> (&'static str, Vec<&str>) {
    let tokens = files
        .facts
        .as_deref()
        .and_then(|f| get(f, "selected_scope"))
        .and_then(|s| s.get("endpoint_tokens"))
        .and_then(Node::as_obj);
    match tokens {
        None => ("unread", Vec::new()),
        Some([]) => ("empty", Vec::new()),
        Some(t) if t.iter().any(|(k, _)| !endpoint_id(k)) => ("id_unreadable", Vec::new()),
        Some(t) => ("complete", t.iter().map(|(k, _)| k.as_str()).collect()),
    }
}

/// The facts' `endpoints` list, where the facts are a JSON object and hold it as a list.
fn endpoints(files: &Files) -> Option<&[Node]> {
    files.facts.as_deref().and_then(|f| get(f, "endpoints")).and_then(Node::as_arr)
}

/// An item's `endpoint_id` where the item is an object and its `endpoint_id` a text.
fn item_id(item: &Node) -> Option<&str> {
    item.get("endpoint_id").and_then(Node::as_str)
}

/// The facts' `endpoints` read, the first that applies: `unread` where the facts are not a JSON object or `endpoints`
/// is absent or no list; `item_unreadable` where an item is no object or its `endpoint_id` is absent or no text;
/// `id_twice` where two items hold the same `endpoint_id`; `not_selected` where the selection reads `complete` and an
/// item's `endpoint_id` is no key of it; `complete` otherwise.
fn records_read(files: &Files) -> &'static str {
    let Some(items) = endpoints(files) else { return "unread" };
    let ids: Option<Vec<&str>> = items.iter().map(item_id).collect();
    let Some(ids) = ids else { return "item_unreadable" };
    let mut seen = BTreeSet::new();
    if !ids.iter().all(|id| seen.insert(*id)) {
        return "id_twice";
    }
    let (word, keys) = selection(files);
    if word == "complete" && ids.iter().any(|id| !keys.contains(id)) {
        return "not_selected";
    }
    "complete"
}

/// "The record" of an endpoint id: the first item of `endpoints` that is an object whose `endpoint_id` is that text.
fn record<'a>(files: &'a Files, id: &str) -> Option<&'a [(String, Node)]> {
    endpoints(files)?.iter().find(|item| item_id(item) == Some(id)).and_then(Node::as_obj)
}

/// Whether an endpoint id stands on two or more items of `endpoints`: then no entry fact and no withheld fact of that
/// id is written, and its one endpoint fact says `id_twice`.
fn on_two_records(files: &Files, id: &str) -> bool {
    endpoints(files).is_some_and(|items| items.iter().filter(|item| item_id(item) == Some(id)).count() > 1)
}

/// The collector's seven reasons of a withheld row.
const REASONS: [&str; 7] = [
    "HEADER-SENSITIVE",
    "HEADER-NOT-ALLOWLISTED",
    "HEADER-CONTINUATION",
    "HEADER-MALFORMED",
    "CONTROL-CHARACTER",
    "FIELD-OVER-BOUND",
    "MARKER-COLLISION",
];

/// The ten names of the collector's allowlist.
const ALLOW: [&str; 10] = [
    "content-length",
    "transfer-encoding",
    "location",
    "strict-transport-security",
    "content-security-policy",
    "content-security-policy-report-only",
    "x-content-type-options",
    "referrer-policy",
    "set-cookie",
    "cache-control",
];

/// A withheld row read: its endpoint (the `endpoint-NNN` of its `file`), its `line` as written, its `name` (its
/// `identity_status`, the one colon written as a full stop) and its `how` (from its `reason`).
struct Row<'a> {
    endpoint: &'a str,
    line: &'a str,
    name: String,
    how: &'static str,
}

/// A row of `redaction_withheld` read, none where it is unreadable: no object; its `file` no text of the form
/// `raw/response-heads/endpoint-NNN.txt`; its `line` no integer of at least 1; its `identity_status` no text among
/// `unknown`, `known_not_allowlisted` and `allowlisted:` followed by a name of the allowlist; its `reason` absent, no
/// text, or a text outside the collector's seven.
fn row(item: &Node) -> Option<Row<'_>> {
    let file = item.get("file").and_then(Node::as_str)?;
    let endpoint = file.strip_prefix("raw/response-heads/")?.strip_suffix(".txt")?;
    if !endpoint_id(endpoint) {
        return None;
    }
    // an integer of at least 1: digits alone (no sign) and not the one zero JSON writes
    let line = item.get("line").and_then(Node::as_int)?;
    if line.starts_with('-') || line == "0" {
        return None;
    }
    let status = item.get("identity_status").and_then(Node::as_str)?;
    let name = match status {
        "unknown" | "known_not_allowlisted" => status.to_string(),
        _ => match status.strip_prefix("allowlisted:") {
            Some(n) if ALLOW.contains(&n) => format!("allowlisted.{n}"),
            _ => return None,
        },
    };
    let reason = item.get("reason").and_then(Node::as_str)?;
    if !REASONS.contains(&reason) {
        return None;
    }
    let how = if reason == "HEADER-SENSITIVE" { "read_value_withheld" } else { "not_read" };
    Some(Row { endpoint, line, name, how })
}

/// The side file's `redaction_withheld` read, the first that applies: `unread` where the side file is not a JSON
/// object or the member is absent or no list; `row_unreadable` where a row is unreadable (`row`); `row_twice` where
/// two rows hold the same `file` and `line`; `complete` otherwise (a list with no row is `complete`). With the word,
/// the rows in the list's order (none but where the word is `complete`).
fn withheld(files: &Files) -> (&'static str, Vec<Row<'_>>) {
    let Some(items) = files.sidecar.as_deref().and_then(|s| get(s, "redaction_withheld")).and_then(Node::as_arr)
    else {
        return ("unread", Vec::new());
    };
    let rows: Option<Vec<Row>> = items.iter().map(row).collect();
    let Some(rows) = rows else { return ("row_unreadable", Vec::new()) };
    let mut seen = BTreeSet::new();
    if !rows.iter().all(|r| seen.insert((r.endpoint, r.line))) {
        return ("row_twice", Vec::new());
    }
    ("complete", rows)
}

/// The record's `facts` where it is an object.
fn record_facts<'a>(rec: &'a [(String, Node)]) -> Option<&'a [(String, Node)]> {
    get(rec, "facts").and_then(Node::as_obj)
}

/// An item of `facts.nosniff` read as one of the collector's two pairs: `observed` for (`status` the text
/// `observed`, `value` the text `nosniff`); `representation` for (`status` the text `representation`, `value` null);
/// none for any other item (a `value` that is absent is neither).
fn pair(item: &Node) -> Option<&'static str> {
    match (item.get("status")?, item.get("value")?) {
        (Node::Str(s), Node::Str(v)) if s == "observed" && v == "nosniff" => Some("observed"),
        (Node::Str(s), Node::Null) if s == "representation" => Some("representation"),
        _ => None,
    }
}

/// The record's `facts.nosniff` read, with its items' words where it reads `listed`: `unread` where there is no
/// record, `facts` is absent, null or no object, or the member is absent or no list; `empty` for a list with no item;
/// `item_unreadable` where an item is not one of the two pairs (`pair`); `listed` otherwise.
fn entries(rec: Option<&[(String, Node)]>) -> (&'static str, Vec<&'static str>) {
    let Some(items) = rec.and_then(record_facts).and_then(|f| get(f, "nosniff")).and_then(Node::as_arr) else {
        return ("unread", Vec::new());
    };
    if items.is_empty() {
        return ("empty", Vec::new());
    }
    match items.iter().map(pair).collect::<Option<Vec<_>>>() {
        Some(words) => ("listed", words),
        None => ("item_unreadable", Vec::new()),
    }
}

// ---- the words an endpoint's two kinds share by name (ho.endpoint and ho.hdr_endpoint), each written by one
// function here that both makers call; `records_read` and `withheld_read` are the bundle's words above

/// Whether the facts' `endpoints` was read whole: a list, each item an object holding a text `endpoint_id`. Where it
/// is not (`endpoints` absent or no list, or an item that reads no `endpoint_id`), an id with no record found may
/// stand on what was not read.
fn endpoints_whole(files: &Files) -> bool {
    endpoints(files).is_some_and(|items| items.iter().all(|i| item_id(i).is_some()))
}

/// Whether the endpoint has a record (ho.endpoint and ho.hdr_endpoint `record`): `present` where there is one;
/// `endpoints_not_read` where there is none and the facts' `endpoints` was not read whole (`endpoints` absent or no
/// list, or an item with no readable `endpoint_id`: that item might be the record); `absent` where the whole list was
/// read and holds no such record.
fn record_word(files: &Files, rec: Option<&[(String, Node)]>) -> &'static str {
    if rec.is_some() {
        "present"
    } else if !endpoints_whole(files) {
        "endpoints_not_read"
    } else {
        "absent"
    }
}

/// The record's `capture_status` read (ho.endpoint and ho.hdr_endpoint `capture`): `endpoints_not_read` where there is
/// no record and the facts' `endpoints` was not read whole (as `record` says); `no_record` where the whole list was
/// read and holds none; `observed` or `not_observed` where the record's status is that text; `other` otherwise.
fn capture(files: &Files, rec: Option<&[(String, Node)]>) -> &'static str {
    let Some(rec) = rec else {
        return if endpoints_whole(files) { "no_record" } else { "endpoints_not_read" };
    };
    match get(rec, "capture_status").and_then(Node::as_str) {
        Some("observed") => "observed",
        Some("not_observed") => "not_observed",
        _ => "other",
    }
}

/// The record's `metadata.complete_head` read (ho.endpoint and ho.hdr_endpoint `head_word`).
fn head_word(rec: Option<&[(String, Node)]>) -> &'static str {
    match rec.and_then(|r| get(r, "metadata")).and_then(|m| m.get("complete_head")) {
        Some(Node::Bool(true)) => "complete",
        Some(Node::Bool(false)) => "not_complete",
        _ => "unread",
    }
}

/// The record's `facts.header_coverage` read (ho.endpoint and ho.hdr_endpoint `header_coverage`).
fn header_coverage(rec: Option<&[(String, Node)]>) -> &'static str {
    match rec.and_then(record_facts).and_then(|f| get(f, "header_coverage")).and_then(Node::as_str) {
        Some("complete") => "complete",
        Some("unknown") => "unknown",
        _ => "unread",
    }
}

/// The record's `facts.status_code` read by its written digits (ho.endpoint, ho.hdr_endpoint and ho.cookie_doc
/// `status_code`): an integer outside 100 to 599, which the pinned collector never writes, reads `unread`, by
/// `status_in_range` of ho.framing (framing.rs), the one reading of the range.
fn status_code(rec: Option<&[(String, Node)]>) -> &'static str {
    match rec.and_then(record_facts).and_then(|f| get(f, "status_code")).and_then(Node::as_int) {
        Some(t) if !framing::status_in_range(t) => "unread",
        Some("405") => "405",
        Some("501") => "501",
        Some(_) => "other",
        None => "unread",
    }
}

/// The record's `policy_status` read (ho.endpoint and ho.hdr_endpoint `policy_status`).
fn policy_status(rec: Option<&[(String, Node)]>) -> &'static str {
    match rec.and_then(|r| get(r, "policy_status")).and_then(Node::as_str) {
        Some("observed") => "observed",
        Some("not_observed") => "not_observed",
        _ => "unread",
    }
}

// ---- the second group's lists of a record: `facts.cache_control` and `facts.hsts`

/// An item of `facts.cache_control` read as one of the collector's three shapes, its (`entry_status`, `no_store`)
/// words: (a) `status` the text `observed` with `no_store` JSON `true`: (`observed`, `true`); (b) `status` the text
/// `observed` with `no_store` JSON `false`: (`observed`, `false`); (c) `status` the text `not_observed` with `value`
/// JSON null and no `no_store` member: (`not_observed`, `absent`). None for any other item: no object, a `no_store`
/// that is no JSON boolean (the text `"false"` among them), or a `no_store` member on a `not_observed` item.
fn cache_shape(item: &Node) -> Option<(&'static str, &'static str)> {
    match (item.get("status")?.as_str()?, item.get("no_store")) {
        ("observed", Some(Node::Bool(true))) => Some(("observed", "true")),
        ("observed", Some(Node::Bool(false))) => Some(("observed", "false")),
        ("not_observed", None) if matches!(item.get("value"), Some(Node::Null)) => Some(("not_observed", "absent")),
        _ => None,
    }
}

/// An item of `facts.hsts` read as one of the collector's three shapes, its `entry_status` word: an object whose
/// `status` is the text `observed` or `representation` (its other members not read); or `status` the text
/// `not_observed` with `value` JSON null. None for any other item.
fn sts_shape(item: &Node) -> Option<&'static str> {
    match item.get("status")?.as_str()? {
        "observed" => Some("observed"),
        "representation" => Some("representation"),
        "not_observed" if matches!(item.get("value"), Some(Node::Null)) => Some("not_observed"),
        _ => None,
    }
}

/// A list of the record's `facts` read, with its items' words where it reads `listed`: `unread` where there is no
/// record, `facts` is absent, null or no object, or the member is absent or no list; `item_unreadable` where an item
/// is not one of its kind's shapes (`shape`); `listed` otherwise, a list read whole with no item included (it has no
/// entry, which the entry lookup's `none_found` says).
fn listed_items<T>(
    rec: Option<&[(String, Node)]>,
    member: &str,
    shape: fn(&Node) -> Option<T>,
) -> (&'static str, Vec<T>) {
    let Some(items) = rec.and_then(record_facts).and_then(|f| get(f, member)).and_then(Node::as_arr) else {
        return ("unread", Vec::new());
    };
    match items.iter().map(shape).collect::<Option<Vec<_>>>() {
        Some(words) => ("listed", words),
        None => ("item_unreadable", Vec::new()),
    }
}

/// The record's `facts.cache_control` read (ho.hdr_endpoint `cc_entries_read`; the items of ho.cache_entry).
fn cache_items(rec: Option<&[(String, Node)]>) -> (&'static str, Vec<(&'static str, &'static str)>) {
    listed_items(rec, "cache_control", cache_shape)
}

/// The record's `facts.hsts` read (ho.hdr_endpoint `sts_entries_read`; the items of ho.sts_entry).
fn sts_items(rec: Option<&[(String, Node)]>) -> (&'static str, Vec<&'static str>) {
    listed_items(rec, "hsts", sts_shape)
}

#[cfg(test)]
mod tests {
    use super::*;

    fn files(facts: &str) -> Files {
        Files::of(&HoInput {
            facts: Optional::Handed(facts.as_bytes().to_vec()),
            sidecar: Optional::NotHanded,
            intake: Optional::NotHanded,
        })
    }

    /// The pair (`record`, `capture`) of endpoint `endpoint-001` for a facts file.
    fn pair_of(facts: &Files) -> (&'static str, &'static str) {
        let rec = record(facts, "endpoint-001");
        (record_word(facts, rec), capture(facts, rec))
    }

    /// `status_code` of endpoint `endpoint-001` whose `facts` is the text given.
    fn status_of(facts: &str) -> &'static str {
        let f = files(&format!(r#"{{"endpoints":[{{"endpoint_id":"endpoint-001","facts":{facts}}}]}}"#));
        status_code(record(&f, "endpoint-001"))
    }

    #[test]
    fn a_status_outside_100_to_599_reads_unread() {
        assert_eq!(status_of(r#"{"status_code":405}"#), "405");
        assert_eq!(status_of(r#"{"status_code":501}"#), "501");
        assert_eq!(status_of(r#"{"status_code":100}"#), "other");
        assert_eq!(status_of(r#"{"status_code":200}"#), "other");
        assert_eq!(status_of(r#"{"status_code":599}"#), "other");
        assert_eq!(status_of(r#"{"status_code":600}"#), "unread");
        assert_eq!(status_of(r#"{"status_code":700}"#), "unread");
        assert_eq!(status_of(r#"{"status_code":99}"#), "unread");
        assert_eq!(status_of(r#"{"status_code":-405}"#), "unread");
        assert_eq!(status_of(r#"{"status_code":"405"}"#), "unread");
        assert_eq!(status_of(r#"{"status_code":405.0}"#), "unread");
        assert_eq!(status_of(r#"{"status_code":null}"#), "unread");
        assert_eq!(status_of(r#"{}"#), "unread");
    }

    #[test]
    fn unread_endpoints_say_endpoints_not_read() {
        let nr = ("endpoints_not_read", "endpoints_not_read");
        assert_eq!(pair_of(&files("[1]")), nr);
        assert_eq!(pair_of(&files(r#"{"endpoints":[],"endpoints":[]}"#)), nr);
        assert_eq!(pair_of(&files("\u{feff}{}")), nr);
        assert_eq!(pair_of(&files("{}")), nr);
        assert_eq!(pair_of(&files(r#"{"endpoints":{}}"#)), nr);
        let not_handed = Files { facts: None, sidecar: None };
        assert_eq!(pair_of(&not_handed), nr);
    }

    /// A checked list holding ho.endpoint with the operands the maker knows, built by hand.
    fn endpoint_kinds() -> KindList {
        use crate::eval::kinds::{KindDecl, KindFile, Operand, OperandType, Sort, Writer};
        let operand = |name: &str| Operand {
            name: name.to_string(),
            ty: OperandType::String,
            nullable: false,
            words: None,
            sort: Sort::Value,
            copy_of: None,
            names: None,
            kind_operand: None,
            construct_kind_operand: None,
            construct_extent_operand: None,
            construct_ground_operand: None,
            work: Vec::new(),
        };
        let names = [
            "endpoint",
            "records_read",
            "record",
            "capture",
            "head_word",
            "header_coverage",
            "status_code",
            "policy_status",
            "entries_read",
            "withheld_read",
            "name_fields",
        ];
        let decl = KindDecl {
            id: KIND.to_string(),
            lean: String::new(),
            writer: Writer::FactMaker,
            operands: names.iter().map(|n| operand(n)).collect(),
            listing: crate::eval::lookup::Listing::Source,
            lookups: Vec::new(),
            empty: None,
        };
        KindList {
            files: vec![KindFile {
                name: "ho".to_string(),
                prefixes: vec!["ho".to_string()],
                lean: None,
                max_id_length: None,
                kinds: vec![decl],
                constructs: Vec::new(),
                sha256: String::new(),
                migration_only: false,
            }],
        }
    }

    const KIND: &str = "ho.endpoint";

    /// The maker run whole over a facts file: the words `record` and `capture` of its one fact.
    fn made_words(facts: &str) -> (String, String) {
        use crate::json::Value;
        let input = Input::Ho(HoInput {
            facts: Optional::Handed(facts.as_bytes().to_vec()),
            sidecar: Optional::NotHanded,
            intake: Optional::NotHanded,
        });
        let kinds = endpoint_kinds();
        let caps = std::collections::BTreeMap::new();
        let given = crate::trunk::step::Handed { input: &input, kinds: &kinds, caps: &caps, made: &[], prepared: &[] };
        let made = endpoint::make(&given).ok().expect("the maker does not stop");
        assert_eq!(made.len(), 1);
        let word = |i: usize| match &made[0].values[i] {
            Value::Str(s) => s.clone(),
            _ => panic!("not a text"),
        };
        (word(2), word(3))
    }

    #[test]
    fn the_maker_writes_the_new_word_end_to_end() {
        let scope = r#""selected_scope":{"endpoint_tokens":{"endpoint-001":"t"}}"#;
        let nr = ("endpoints_not_read".to_string(), "endpoints_not_read".to_string());
        assert_eq!(made_words(&format!("{{{scope},\"endpoints\":[1]}}")), nr);
        assert_eq!(made_words(&format!("{{{scope}}}")), nr);
        let read_empty = ("absent".to_string(), "no_record".to_string());
        assert_eq!(made_words(&format!("{{{scope},\"endpoints\":[]}}")), read_empty);
    }

    #[test]
    fn a_list_with_an_unreadable_item_and_no_record_found_says_endpoints_not_read() {
        let nr = ("endpoints_not_read", "endpoints_not_read");
        assert_eq!(pair_of(&files(r#"{"endpoints":[1]}"#)), nr);
        assert_eq!(pair_of(&files(r#"{"endpoints":[{"endpoint_id":7}]}"#)), nr);
        assert_eq!(pair_of(&files(r#"{"endpoints":[{"endpoint_id":"endpoint-002"},{}]}"#)), nr);
        // the record is found beside an unreadable item: it stands
        assert_eq!(pair_of(&files(r#"{"endpoints":[1,{"endpoint_id":"endpoint-001"}]}"#)), ("present", "other"));
    }

    #[test]
    fn a_cache_or_transport_list_read_whole_with_no_entry_reads_listed() {
        let rec = |facts: &str| {
            let f = files(&format!(r#"{{"endpoints":[{{"endpoint_id":"endpoint-001","facts":{facts}}}]}}"#));
            let words = (cache_items(record(&f, "endpoint-001")).0, sts_items(record(&f, "endpoint-001")).0);
            words
        };
        assert_eq!(rec(r#"{"cache_control":[],"hsts":[]}"#), ("listed", "listed"));
        let one = r#"{"cache_control":[{"status":"observed","no_store":true}],"hsts":[{"status":"observed"}]}"#;
        assert_eq!(rec(one), ("listed", "listed"));
        assert_eq!(rec(r#"{"cache_control":[1],"hsts":[1]}"#), ("item_unreadable", "item_unreadable"));
        assert_eq!(rec(r#"{}"#), ("unread", "unread"));
    }

    #[test]
    fn a_read_list_with_no_such_record_keeps_absent() {
        assert_eq!(pair_of(&files(r#"{"endpoints":[]}"#)), ("absent", "no_record"));
        assert_eq!(pair_of(&files(r#"{"endpoints":[{"endpoint_id":"endpoint-002"}]}"#)), ("absent", "no_record"));
        assert_eq!(
            pair_of(&files(r#"{"endpoints":[{"endpoint_id":"endpoint-001","capture_status":"observed"}]}"#)),
            ("present", "observed")
        );
    }
}
