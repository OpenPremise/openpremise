//! The declared MySQL profile's fact-makers, the folder named by its kinds file's prefix `my`: the list of steps
//! (`STEPS`), in the order of making, and one module a maker. Each maker reads the profile's input as the driver hands
//! it (trunk/step.rs, `Input::My`: the one file `raw/submission.json` and the shared filter's typed word on it) and
//! the checked vocabulary list, and nothing else: no table, no rule set, no facts document, no file and no clock; it
//! calls no function of the evaluator, holds no state between calls, gives no fact an id and no gap an index, and
//! changes no fact an earlier step made. Each maker writes what the submission holds at the key named, as sent: it
//! folds no letter case, trims nothing, fills no default and drops no entry, and it decides nothing about any
//! requirement.
//!
//! The reader's admission is read here once for every maker, from the bytes as sent, by the reader of this folder:
//! the tree's JSON reader refuses a number with a fraction and a lone half of a two-part character outright, where
//! the admission's tests must tell them apart. The shared filter's scan is not run here: its word is handed, and the
//! admission reads it as its second test. A document not admitted has its one my.intake fact and no other fact.
//!
//! Nothing the customer wrote stops a maker. A maker stops only on a fault of ours, its closed list: the checked list
//! holds its kind with operands its code does not know (or does not hold it); the driver hands it another stage's
//! input; the handed word and the reader's own first test disagree on whether the file reads (the entry holds the
//! word to the bytes); a text of an admitted document is no text (the admission's last test says it cannot be).

use std::collections::HashSet;

use crate::eval::kinds::KindList;
use crate::json::Value;
use crate::trunk::step::{Entry, FilterWord, Input, MyInput, Stop};

mod intake;
mod m2_doc;
mod m2_entry;
mod m2_urow;
mod release;
mod scope;

/// The steps' names: a closed list in code, never taken from an input.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Name {
    Intake,
    Scope,
    M2Doc,
    M2Entry,
    M2Urow,
    Release,
}

impl Name {
    /// The step's name as the driver's lines write it.
    pub const fn word(self) -> &'static str {
        match self {
            Name::Intake => "intake",
            Name::Scope => "scope",
            Name::M2Doc => "m2_doc",
            Name::M2Entry => "m2_entry",
            Name::M2Urow => "m2_urow",
            Name::Release => "release",
        }
    }
}

/// The list of steps, in the order of making (the kinds' order on the paper): one entry a step, its name, its maker's
/// module, its function and the earlier steps whose facts it reads. No step reads another's facts: each reads the
/// admission from the input itself.
pub const STEPS: &[Entry] = &[
    Entry { name: Name::Intake.word(), module: "my/intake.rs", step: intake::make, reads: &[] },
    Entry { name: Name::Scope.word(), module: "my/scope.rs", step: scope::make, reads: &[] },
    Entry { name: Name::M2Doc.word(), module: "my/m2_doc.rs", step: m2_doc::make, reads: &[] },
    Entry { name: Name::M2Entry.word(), module: "my/m2_entry.rs", step: m2_entry::make, reads: &[] },
    Entry { name: Name::M2Urow.word(), module: "my/m2_urow.rs", step: m2_urow::make, reads: &[] },
    Entry { name: Name::Release.word(), module: "my/release.rs", step: release::make, reads: &[] },
];

/// The profile's input, or a stop where the driver hands another stage's.
fn input(given: &Input) -> Result<&MyInput, Stop> {
    match given {
        Input::My(m) => Ok(m),
        Input::Pd(_) => Err(Stop),
        Input::Po(_) => Err(Stop),
        Input::Ho(_) => Err(Stop),
        Input::Py(_) => Err(Stop),
        Input::Js(_) | Input::Express { .. } => Err(Stop),
    }
}

/// A stop where the checked list does not hold the kind with exactly these operands in this order: the step's code
/// knows no other form of its kind.
fn known(kinds: &KindList, kind: &str, operands: &[&str]) -> Result<(), Stop> {
    let decl = kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == kind).ok_or(Stop)?;
    let names: Vec<&str> = decl.operands.iter().map(|o| o.name.as_str()).collect();
    if names == operands { Ok(()) } else { Err(Stop) }
}

// ---- the submission as read: one value a node, the document itself node 0

/// A text or a key as sent: its UTF-16 units, so that a lone half of a two-part character is kept as it was written
/// and two texts are equal exactly where the reader's parser holds them equal.
type Text = Vec<u16>;

/// One value of the submission. A number keeps its written text.
#[derive(Debug)]
enum Node {
    Null,
    Bool(bool),
    Num(String),
    Str(Text),
    Arr(Vec<usize>),
    Obj(Vec<(Text, usize)>),
}

/// The submission as read: every value a node, and each node's depth (the document itself at depth 1). The nodes
/// stand in one flat list, so that no nesting of the customer's reaches the stack.
struct Doc {
    nodes: Vec<Node>,
    depth: Vec<usize>,
}

/// An object or a list still open while the reader reads its members.
enum Open {
    Arr(usize, Vec<usize>),
    Obj(usize, Vec<(Text, usize)>, HashSet<Text>, Text),
}

/// The reader: the bytes as one JSON document, as the reader's parser takes it, or none (the admission's `unread`).
/// None for bytes that are no UTF-8, a document of no JSON form, one of the three constants that are no JSON (NaN,
/// Infinity, -Infinity), and one key twice in one object at any depth. A number of any size and a lone half of a
/// two-part character are read; the admission's later tests judge them.
fn read(bytes: &[u8]) -> Option<Doc> {
    let s = std::str::from_utf8(bytes).ok()?;
    let b = s.as_bytes();
    let mut r = Reader { s, b, i: 0 };
    let mut doc = Doc { nodes: Vec::new(), depth: Vec::new() };
    let mut stack: Vec<Open> = Vec::new();
    'value: loop {
        // a value starts here, at depth stack.len() + 1
        r.ws();
        let depth = stack.len() + 1;
        let at = doc.nodes.len();
        let mut done: usize = match r.peek()? {
            b'{' => {
                r.i += 1;
                doc.nodes.push(Node::Null);
                doc.depth.push(depth);
                r.ws();
                if r.peek()? == b'}' {
                    r.i += 1;
                    doc.nodes[at] = Node::Obj(Vec::new());
                    at
                } else {
                    let key = r.key()?;
                    stack.push(Open::Obj(at, Vec::new(), HashSet::new(), key));
                    continue 'value;
                }
            }
            b'[' => {
                r.i += 1;
                doc.nodes.push(Node::Null);
                doc.depth.push(depth);
                r.ws();
                if r.peek()? == b']' {
                    r.i += 1;
                    doc.nodes[at] = Node::Arr(Vec::new());
                    at
                } else {
                    stack.push(Open::Arr(at, Vec::new()));
                    continue 'value;
                }
            }
            _ => {
                let n = r.scalar()?;
                doc.nodes.push(n);
                doc.depth.push(depth);
                at
            }
        };
        // the value `done` is whole: hand it to the object or list it stands in, closing each that ends here
        loop {
            let top = match stack.last_mut() {
                None => {
                    r.ws();
                    return if r.i == b.len() { Some(doc) } else { None };
                }
                Some(t) => t,
            };
            r.ws();
            match top {
                Open::Arr(_, items) => {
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
                Open::Obj(_, members, seen, key) => {
                    let k = std::mem::take(key);
                    if !seen.insert(k.clone()) {
                        return None;
                    }
                    members.push((k, done));
                    match r.peek()? {
                        b',' => {
                            r.i += 1;
                            r.ws();
                            *key = r.key()?;
                            continue 'value;
                        }
                        b'}' => r.i += 1,
                        _ => return None,
                    }
                }
            }
            done = match stack.pop()? {
                Open::Arr(at, items) => {
                    doc.nodes[at] = Node::Arr(items);
                    at
                }
                Open::Obj(at, members, _, _) => {
                    doc.nodes[at] = Node::Obj(members);
                    at
                }
            };
        }
    }
}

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

    /// A key, then its colon.
    fn key(&mut self) -> Option<Text> {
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
            // NaN, Infinity and anything else: no JSON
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

    /// A number as JSON writes it: `-`, then `0` or a digit not 0 and digits, then a fraction, then an exponent.
    fn number(&mut self) -> Option<Node> {
        let start = self.i;
        if self.peek() == Some(b'-') {
            self.i += 1;
        }
        match self.peek()? {
            b'0' => self.i += 1,
            b'1'..=b'9' => {
                self.digits();
            }
            _ => return None,
        }
        if self.peek() == Some(b'.') {
            self.i += 1;
            if self.digits() == 0 {
                return None;
            }
        }
        if matches!(self.peek(), Some(b'e') | Some(b'E')) {
            self.i += 1;
            if matches!(self.peek(), Some(b'+') | Some(b'-')) {
                self.i += 1;
            }
            if self.digits() == 0 {
                return None;
            }
        }
        Some(Node::Num(self.s[start..self.i].to_string()))
    }

    fn hex4(&mut self) -> Option<u16> {
        let h = self.s.get(self.i..self.i + 4)?;
        if !h.bytes().all(|c| c.is_ascii_hexdigit()) {
            return None;
        }
        self.i += 4;
        u16::from_str_radix(h, 16).ok()
    }

    /// A text, its quotes included: a raw control character is no JSON; an escape `\uXXXX` is kept as its unit.
    fn text(&mut self) -> Option<Text> {
        self.i += 1;
        let mut out: Text = Vec::new();
        loop {
            let run = self.i;
            while self.i < self.b.len() && !matches!(self.b[self.i], b'"' | b'\\' | 0x00..=0x1f) {
                self.i += 1;
            }
            out.extend(self.s[run..self.i].encode_utf16());
            match self.peek()? {
                b'"' => {
                    self.i += 1;
                    return Some(out);
                }
                b'\\' => {
                    self.i += 1;
                    let c = self.peek()?;
                    self.i += 1;
                    let unit = match c {
                        b'"' => 0x22,
                        b'\\' => 0x5c,
                        b'/' => 0x2f,
                        b'b' => 0x08,
                        b'f' => 0x0c,
                        b'n' => 0x0a,
                        b'r' => 0x0d,
                        b't' => 0x09,
                        b'u' => self.hex4()?,
                        _ => return None,
                    };
                    out.push(unit);
                }
                _ => return None,
            }
        }
    }
}

/// The code points of a text: a two-part character is one, a lone half is one.
fn code_points(t: &[u16]) -> usize {
    let mut n = 0;
    let mut k = 0;
    while k < t.len() {
        let pair = (0xD800..0xDC00).contains(&t[k]) && t.get(k + 1).is_some_and(|l| (0xDC00..0xE000).contains(l));
        k += if pair { 2 } else { 1 };
        n += 1;
    }
    n
}

/// Whether a text holds one half of a two-part character with no partner.
fn lone_half(t: &[u16]) -> bool {
    let mut k = 0;
    while k < t.len() {
        let u = t[k];
        if (0xD800..0xDC00).contains(&u) {
            if t.get(k + 1).is_some_and(|l| (0xDC00..0xE000).contains(l)) {
                k += 2;
                continue;
            }
            return true;
        }
        if (0xDC00..0xE000).contains(&u) {
            return true;
        }
        k += 1;
    }
    false
}

/// Whether a number is written with no fraction part and no exponent.
fn whole(written: &str) -> bool {
    !written.bytes().any(|c| matches!(c, b'.' | b'e' | b'E'))
}

/// The largest magnitude the admission takes.
const MAX_MAGNITUDE: &str = "9007199254740991";

/// Whether a number's magnitude is past 9007199254740991: a whole number by its digits, exactly; any other by the
/// nearest double, one too large to be finite included.
fn past(written: &str) -> bool {
    let digits = written.strip_prefix('-').unwrap_or(written);
    if whole(written) {
        // JSON writes no leading zero but for 0 itself
        digits.len() > MAX_MAGNITUDE.len() || (digits.len() == MAX_MAGNITUDE.len() && digits > MAX_MAGNITUDE)
    } else {
        match digits.parse::<f64>() {
            Ok(f) => !f.is_finite() || f > 9007199254740991.0,
            Err(_) => true,
        }
    }
}

/// The admission's limits.
const MAX_DEPTH: usize = 32;
const MAX_NODES: usize = 20000;
const MAX_TEXT: usize = 4096;

/// The reader's admission of the submission as sent, with the shared filter's handed word: its word, and the
/// document where it is admitted. The tests in the paper's order, the first that refuses: unread, filter, depth,
/// nodes, text, number, lone_half. `filter` is the handed word `finds`; the scan itself is not run here. The word and
/// the first test must agree on whether the file reads: a word `unread` for a file the reader reads, or `finds` or
/// `passes` for one it does not, is a stop.
/// A file whose top-level value is no object is one the reader does not read.
fn admission(given: &MyInput) -> Result<(&'static str, Option<Doc>), Stop> {
    let read = match read(&given.submission) {
        Some(d) if matches!(d.nodes.first(), Some(Node::Obj(_))) => Some(d),
        _ => None,
    };
    let doc = match (read, given.word.word) {
        (None, FilterWord::Unread) => return Ok(("unread", None)),
        (None, _) | (Some(_), FilterWord::Unread) => return Err(Stop),
        (Some(_), FilterWord::Finds) => return Ok(("filter", None)),
        (Some(d), FilterWord::Passes) => d,
    };
    let texts = || {
        doc.nodes.iter().flat_map(|n| match n {
            Node::Str(t) => vec![t],
            Node::Obj(m) => m.iter().map(|(k, _)| k).collect(),
            _ => Vec::new(),
        })
    };
    let refused = if doc
        .nodes
        .iter()
        .zip(doc.depth.iter())
        .any(|(n, d)| matches!(n, Node::Arr(_) | Node::Obj(_)) && *d > MAX_DEPTH)
    {
        Some("depth")
    } else if doc.nodes.len() > MAX_NODES {
        Some("nodes")
    } else if texts().any(|t| code_points(t) > MAX_TEXT) {
        Some("text")
    } else if doc.nodes.iter().any(|n| matches!(n, Node::Num(w) if past(w))) {
        Some("number")
    } else if texts().any(|t| lone_half(t)) {
        Some("lone_half")
    } else {
        None
    };
    Ok(match refused {
        Some(w) => (w, None),
        None => ("admitted", Some(doc)),
    })
}

/// The submission's document where it is admitted; none otherwise (no fact of the later kinds).
fn admitted(given: &Input) -> Result<Option<Doc>, Stop> {
    Ok(admission(input(given)?)?.1)
}

impl Doc {
    /// The value at `key` of the object at node `at`; none where that node is no object or lacks the key.
    fn get(&self, at: usize, key: &str) -> Option<usize> {
        match &self.nodes[at] {
            Node::Obj(m) => {
                let k: Text = key.encode_utf16().collect();
                m.iter().find(|(x, _)| *x == k).map(|(_, v)| *v)
            }
            _ => None,
        }
    }

    /// What the node holds, by its JSON type: `integer` for a number with no fraction and no exponent where the
    /// operand's words hold that word (`integer`), else `number`.
    fn sent(&self, at: usize, integer: bool) -> &'static str {
        match &self.nodes[at] {
            Node::Null => "null",
            Node::Bool(_) => "boolean",
            Node::Num(w) if integer && whole(w) => "integer",
            Node::Num(_) => "number",
            Node::Str(_) => "string",
            Node::Arr(_) => "list",
            Node::Obj(_) => "object",
        }
    }

    /// What the object at `at` holds at `key`, as `sent` says; `not_sent` where that node is no object or lacks the
    /// key.
    fn sent_at(&self, at: usize, key: &str, integer: bool) -> &'static str {
        self.get(at, key).map_or("not_sent", |v| self.sent(v, integer))
    }

    /// `declared_policy.anonymous_access_allowed`, where `declared_policy` is an object holding the key.
    fn anon(&self) -> Option<usize> {
        self.policy("anonymous_access_allowed")
    }

    /// The value at `declared_policy.<key>`, where `declared_policy` is an object holding the key.
    fn policy(&self, key: &str) -> Option<usize> {
        self.get(0, "declared_policy").and_then(|p| self.get(p, key))
    }

    /// What the document holds at `declared_policy.<key>`, as `sent` says with the word `integer`; `not_sent` where
    /// `declared_policy` is no object or lacks the key.
    fn policy_sent(&self, key: &str) -> &'static str {
        self.policy(key).map_or("not_sent", |v| self.sent(v, true))
    }

    /// The yes-or-no at `declared_policy.<key>`; null where it is not sent or is no yes-or-no.
    fn policy_bool(&self, key: &str) -> Value {
        match self.policy(key).map(|v| &self.nodes[v]) {
            Some(Node::Bool(b)) => Value::Bool(*b),
            _ => Value::Null,
        }
    }

    /// The list at `declared_policy.<key>`: `not_sent` where `declared_policy` is no object or lacks the key,
    /// `other_type` where it is no list, `no_row` where it is a list with no item, `some` where it holds an item of
    /// any type.
    fn policy_list(&self, key: &str) -> &'static str {
        match self.policy(key).map(|v| self.items(v)) {
            None => "not_sent",
            Some(None) => "other_type",
            Some(Some([])) => "no_row",
            Some(Some(_)) => "some",
        }
    }

    /// The yes-or-no at `key` of the item at `at`; null where the item is no object, lacks the key or holds no
    /// yes-or-no there.
    fn bool_at(&self, at: usize, key: &str) -> Value {
        match self.get(at, key).map(|v| &self.nodes[v]) {
            Some(Node::Bool(b)) => Value::Bool(*b),
            _ => Value::Null,
        }
    }

    /// How a list was read: `not_sent` where the key is not there, `other_type` where it is no list, `no_row` where
    /// it is a list with no item, else `complete`.
    fn list_read(&self, at: Option<usize>) -> &'static str {
        match at.map(|v| self.items(v)) {
            None => "not_sent",
            Some(None) => "other_type",
            Some(Some([])) => "no_row",
            Some(Some(_)) => "complete",
        }
    }

    /// The document's word for `mysql_user`.
    fn mysql_user_read(&self) -> &'static str {
        self.list_read(self.get(0, "mysql_user"))
    }

    /// The document's `anon_sent`.
    fn anon_sent(&self) -> &'static str {
        self.anon().map_or("not_sent", |v| self.sent(v, true))
    }

    /// The yes-or-no at `declared_policy.anonymous_access_allowed`; null where it is not sent or is no yes-or-no.
    fn anon_value(&self) -> Value {
        match self.anon().map(|v| &self.nodes[v]) {
            Some(Node::Bool(b)) => Value::Bool(*b),
            _ => Value::Null,
        }
    }

    /// The items of the list at node `at`; none where it is no list.
    fn items(&self, at: usize) -> Option<&[usize]> {
        match &self.nodes[at] {
            Node::Arr(a) => Some(a),
            _ => None,
        }
    }

    /// The text at `User` of the item at `at`, and its trailing-ASCII-space-trimmed code-point count (matching MySQL
    /// `CHAR(32)` `utf8mb3_bin` `PAD SPACE` storage and comparison, where `' '` and `''` both denote the anonymous
    /// user); both null where the item is no object, lacks the key or holds no text there. A stop where the text is no
    /// text: the admission's last test says it cannot be.
    fn user(&self, at: usize) -> Result<(Value, Value), Stop> {
        match self.get(at, "User").map(|v| &self.nodes[v]) {
            Some(Node::Str(t)) => {
                let s = String::from_utf16(t).map_err(|_| Stop)?;
                let n = s.trim_end_matches(' ').chars().count();
                Ok((Value::Str(s), Value::Int(n.to_string())))
            }
            _ => Ok((Value::Null, Value::Null)),
        }
    }

    /// The text at `Host` of the item at `at`, and its shape: `wild_after_backslash` where the text holds a backslash
    /// (U+005C) anywhere and also the character `%` (U+0025) or `_` (U+005F) anywhere; else `wild` where it holds `%`
    /// or `_` anywhere; else `form_not_read` where it is the empty text or holds the character `/` (U+002F) anywhere,
    /// the forms of a Host written with a netmask or a prefix length, which no rule of this line reads as naming one
    /// host or many (a text that holds `%` or `_` keeps its wild shape whatever else it holds); `plain` for every
    /// other text, a text with a backslash and neither character among them included; both null where the item is no
    /// object, lacks the key or holds no text there. Nothing is folded or trimmed. A stop where the text is no text:
    /// the admission's last test says it cannot be.
    fn host(&self, at: usize) -> Result<(Value, Value), Stop> {
        match self.get(at, "Host").map(|v| &self.nodes[v]) {
            Some(Node::Str(t)) => {
                let s = String::from_utf16(t).map_err(|_| Stop)?;
                let wild = t.iter().any(|u| *u == 0x25 || *u == 0x5f);
                let backslash = t.iter().any(|u| *u == 0x5c);
                let form_not_read = t.is_empty() || t.iter().any(|u| *u == 0x2f);
                let shape = match (wild, backslash, form_not_read) {
                    (true, true, _) => "wild_after_backslash",
                    (true, false, _) => "wild",
                    (false, _, true) => "form_not_read",
                    (false, _, false) => "plain",
                };
                Ok((Value::Str(s), Value::Str(shape.to_string())))
            }
            _ => Ok((Value::Null, Value::Null)),
        }
    }
}

/// The values of one item of a list of user rows (`mysql_user` or `grant_tables.user`), as both kinds' operands
/// write them, in their order; `other_keys` is my.m2_entry's alone. The operands after `user_len`, from `host` to
/// the second password list's word, stand in the same order on both kinds; my.m2_urow's three last are its maker's.
fn item_values(doc: &Doc, index: usize, at: usize, other_keys: bool) -> Result<Vec<Value>, Stop> {
    let s = |w: &str| Value::Str(w.to_string());
    let (user, user_len) = doc.user(at)?;
    let mut v = vec![
        Value::Int(index.to_string()),
        user,
        s(doc.sent_at(at, "User", true)),
        s(doc.sent_at(at, "Host", true)),
        s(doc.sent_at(at, "failed_login_attempts", true)),
        s(doc.sent_at(at, "password_lock_time", true)),
        s(doc.sent_at(at, "password_lifetime", true)),
        s(doc.sent(at, false)),
    ];
    if other_keys {
        v.push(match &doc.nodes[at] {
            Node::Obj(m) => {
                let n = m.iter().filter(|(k, _)| !EIGHT.iter().any(|e| e.encode_utf16().eq(k.iter().copied()))).count();
                Value::Int(n.to_string())
            }
            _ => Value::Null,
        });
    }
    v.extend([
        s(doc.sent_at(at, "account_locked", false)),
        s(doc.sent_at(at, "plugin", false)),
        s(doc.sent_at(at, "has_secondary_password", false)),
        doc.anon_value(),
        s(doc.anon_sent()),
        user_len,
    ]);
    let (host, host_wild) = doc.host(at)?;
    v.extend([
        host,
        host_wild,
        doc.policy_bool("wildcard_hosts_allowed"),
        s(doc.policy_sent("wildcard_hosts_allowed")),
        s(doc.policy_list("wildcard_host_accounts")),
        doc.bool_at(at, "has_secondary_password"),
        s(doc.policy_list("dual_password_accounts")),
    ]);
    Ok(v)
}

/// The eight keys of a user row the kinds read.
const EIGHT: [&str; 8] = [
    "User",
    "Host",
    "account_locked",
    "plugin",
    "failed_login_attempts",
    "password_lock_time",
    "has_secondary_password",
    "password_lifetime",
];

/// The six names of a user row whose count my.m2_urow's `m2u_lock_keys` gives.
const SIX: [&str; 6] = [
    "account_locked",
    "plugin",
    "failed_login_attempts",
    "password_lock_time",
    "has_secondary_password",
    "password_lifetime",
];

/// How many of the six names the item at `at` holds; null where it is no object.
fn lock_keys(doc: &Doc, at: usize) -> Value {
    match &doc.nodes[at] {
        Node::Obj(m) => {
            let n = SIX.iter().filter(|k| m.iter().any(|(x, _)| k.encode_utf16().eq(x.iter().copied()))).count();
            Value::Int(n.to_string())
        }
        _ => Value::Null,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// The shape word of the one item's Host, from a submission whose `mysql_user` list holds that item first; a dot
    /// in a Host is written as its JSON escape, which the reader takes as the plain character.
    fn shape(submission: &str) -> String {
        let doc = read(submission.as_bytes()).expect("the planted submission reads");
        let list = doc.get(0, "mysql_user").expect("the list is sent");
        let at = doc.items(list).expect("the list is a list")[0];
        match doc.host(at).expect("the Host reads") {
            (Value::Str(_), Value::Str(w)) => w,
            _ => panic!("the Host reads as no text"),
        }
    }

    #[test]
    fn a_host_with_a_netmask_reads_form_not_read() {
        let s = r#"{"mysql_user":[{"User":"a","Host":"10\u002e0\u002e0\u002e0/255\u002e0\u002e0\u002e0"}]}"#;
        assert_eq!(shape(s), "form_not_read");
    }

    #[test]
    fn the_all_zero_host_with_the_all_zero_netmask_reads_form_not_read() {
        let s = r#"{"mysql_user":[{"User":"a","Host":"0\u002e0\u002e0\u002e0/0\u002e0\u002e0\u002e0"}]}"#;
        assert_eq!(shape(s), "form_not_read");
    }

    #[test]
    fn a_host_with_a_prefix_length_reads_form_not_read() {
        let s = r#"{"mysql_user":[{"User":"a","Host":"10\u002e0\u002e0\u002e0/8"}]}"#;
        assert_eq!(shape(s), "form_not_read");
    }

    #[test]
    fn the_empty_host_reads_form_not_read() {
        assert_eq!(shape(r#"{"mysql_user":[{"User":"a","Host":""}]}"#), "form_not_read");
    }

    #[test]
    fn a_host_holding_a_wildcard_and_a_stroke_keeps_its_wild_shape() {
        assert_eq!(shape(r#"{"mysql_user":[{"User":"a","Host":"10.0.%/8"}]}"#), "wild");
        assert_eq!(shape(r#"{"mysql_user":[{"User":"a","Host":"10._/8"}]}"#), "wild");
        assert_eq!(shape(r#"{"mysql_user":[{"User":"a","Host":"10\\%/8"}]}"#), "wild_after_backslash");
    }

    #[test]
    fn a_plain_host_name_still_reads_plain() {
        assert_eq!(shape(r#"{"mysql_user":[{"User":"a","Host":"localhost"}]}"#), "plain");
        assert_eq!(shape(r#"{"mysql_user":[{"User":"a","Host":"db.example.com"}]}"#), "plain");
    }

    fn user_len_of(submission: &str) -> String {
        let doc = read(submission.as_bytes()).expect("the planted submission reads");
        let list = doc.get(0, "mysql_user").expect("the list is sent");
        let at = doc.items(list).expect("the list is a list")[0];
        match doc.user(at).expect("the User reads") {
            (Value::Str(_), Value::Int(n)) => n,
            _ => panic!("the User reads as no text"),
        }
    }

    #[test]
    fn space_only_user_reads_zero_user_len() {
        assert_eq!(user_len_of(r#"{"mysql_user":[{"User":"","Host":"localhost"}]}"#), "0");
        assert_eq!(user_len_of(r#"{"mysql_user":[{"User":" ","Host":"localhost"}]}"#), "0");
        assert_eq!(user_len_of(r#"{"mysql_user":[{"User":"   ","Host":"localhost"}]}"#), "0");
    }

    #[test]
    fn named_user_keeps_trimmed_code_point_count() {
        assert_eq!(user_len_of(r#"{"mysql_user":[{"User":"app","Host":"localhost"}]}"#), "3");
        assert_eq!(user_len_of(r#"{"mysql_user":[{"User":"app   ","Host":"localhost"}]}"#), "3");
        assert_eq!(user_len_of(r#"{"mysql_user":[{"User":" a","Host":"localhost"}]}"#), "2");
    }
}
