//! The place of a fault in a declaration's text. With this file the tree holds two readers of one grammar: the
//! reader `json::parse_unique` (kernel/src/json.rs), which gives the fault's word and no place, and this second read
//! of the same bytes, which walks that grammar in the reader's own order and keeps the path it stands on. It is run
//! only after the first reader has refused the text with a word that has a place (a float, a duplicate key, a lone
//! surrogate escape, nested too deep, an integer of more than 4300 digits), and only to find that place; the entry
//! takes its place only where it ends on the reader's own word. If the first reader gave its own place, that would
//! replace this file.
//!
//! The place it gives: for a float and for an integer of more than 4300 digits, the value that is the number; for a
//! duplicate key, the object that holds the name written twice (read, as the reader reads it, after the second
//! member's value); for a lone surrogate, the value whose text holds it, or, inside a name, the object that holds the
//! name; for nested too deep, the first array or object that stands past the reader's bound. It reads no file and
//! keeps no state.

use super::Seg;
use crate::json::ParseError;

// The three bounds below are COPIES of the reader's private constants in kernel/src/json.rs: a change there does
// not reach this file. The second (any value's depth) cannot be met here: the first is met long before it.
/// The reader's bound on the declaration's nesting in containers (json.rs, `DECLARATION_MAX_NESTING`).
const NESTING: usize = 256;

/// The reader's bound on the depth of any value (json.rs, `MAX_DEPTH`).
const MAX_DEPTH: usize = 1 << 16;

/// The reader's bound on an integer's digits, the sign apart (json.rs, `MAX_INT_DIGITS`).
const MAX_INT_DIGITS: usize = 4300;

/// Where the second read ended: the reader's word as this read finds it, the place, and for a duplicate key the
/// whole name written twice.
#[derive(Debug)]
pub(crate) struct TextFault {
    pub(crate) word: ParseError,
    pub(crate) pointer: Vec<Seg>,
    pub(crate) member: Option<String>,
}

/// The second read over the bytes the reader was handed (its leading byte order mark already taken off), or None
/// where it reads the whole text with no fault.
pub(crate) fn fault_place(bytes: &[u8]) -> Option<TextFault> {
    let Ok(text) = std::str::from_utf8(bytes) else {
        return Some(TextFault { word: ParseError::NotUtf8, pointer: Vec::new(), member: None });
    };
    let mut w = Walk { s: text, b: text.as_bytes(), i: 0, path: Vec::new() };
    if let Err(f) = w.value(0) {
        return Some(f);
    }
    w.ws();
    if w.i != w.b.len() {
        return Some(w.fault(ParseError::Syntax));
    }
    None
}

struct Walk<'a> {
    s: &'a str,
    b: &'a [u8],
    i: usize,
    /// The place of the value being read: each name and index from the root, in order.
    path: Vec<Seg>,
}

impl<'a> Walk<'a> {
    fn fault(&self, word: ParseError) -> TextFault {
        TextFault { word, pointer: self.path.clone(), member: None }
    }

    fn ws(&mut self) {
        while self.i < self.b.len() && matches!(self.b[self.i], b' ' | b'\t' | b'\n' | b'\r') {
            self.i += 1;
        }
    }

    fn peek(&self) -> Option<u8> {
        self.b.get(self.i).copied()
    }

    fn literal(&mut self, word: &str) -> Result<(), TextFault> {
        if self.s[self.i..].starts_with(word) {
            self.i += word.len();
            Ok(())
        } else {
            Err(self.fault(ParseError::Syntax))
        }
    }

    /// One value at the place `path` holds.
    fn value(&mut self, depth: usize) -> Result<(), TextFault> {
        if depth > MAX_DEPTH {
            return Err(self.fault(ParseError::Depth));
        }
        self.ws();
        match self.peek() {
            Some(b'{') | Some(b'[') if depth >= NESTING => Err(self.fault(ParseError::Depth)),
            Some(b'{') => self.object(depth),
            Some(b'[') => self.array(depth),
            Some(b'"') => self.string().map(|_| ()).map_err(|e| self.fault(e)),
            Some(b't') => self.literal("true"),
            Some(b'f') => self.literal("false"),
            Some(b'n') => self.literal("null"),
            Some(b'N') | Some(b'I') => Err(self.fault(ParseError::Float)),
            Some(b'-') if self.b.get(self.i + 1) == Some(&b'I') => Err(self.fault(ParseError::Float)),
            Some(b'-') | Some(b'0'..=b'9') => self.number(),
            _ => Err(self.fault(ParseError::Syntax)),
        }
    }

    fn object(&mut self, depth: usize) -> Result<(), TextFault> {
        self.i += 1;
        let mut names: Vec<String> = Vec::new();
        self.ws();
        if self.peek() == Some(b'}') {
            self.i += 1;
            return Ok(());
        }
        loop {
            self.ws();
            if self.peek() != Some(b'"') {
                return Err(self.fault(ParseError::Syntax));
            }
            // a fault inside a name is at the object's place: the name is no text to name
            let name = self.string().map_err(|e| self.fault(e))?;
            self.ws();
            if self.peek() != Some(b':') {
                return Err(self.fault(ParseError::Syntax));
            }
            self.i += 1;
            self.path.push(Seg::Name(name.clone()));
            self.value(depth + 1)?;
            self.path.pop();
            // as the reader does: the name written twice is refused after the second member's value is read
            if names.iter().any(|k| *k == name) {
                return Err(TextFault { word: ParseError::DuplicateKey, pointer: self.path.clone(), member: Some(name) });
            }
            names.push(name);
            self.ws();
            match self.peek() {
                Some(b',') => self.i += 1,
                Some(b'}') => {
                    self.i += 1;
                    return Ok(());
                }
                _ => return Err(self.fault(ParseError::Syntax)),
            }
        }
    }

    fn array(&mut self, depth: usize) -> Result<(), TextFault> {
        self.i += 1;
        let mut n = 0usize;
        self.ws();
        if self.peek() == Some(b']') {
            self.i += 1;
            return Ok(());
        }
        loop {
            self.path.push(Seg::Index(n));
            self.value(depth + 1)?;
            self.path.pop();
            n += 1;
            self.ws();
            match self.peek() {
                Some(b',') => self.i += 1,
                Some(b']') => {
                    self.i += 1;
                    return Ok(());
                }
                _ => return Err(self.fault(ParseError::Syntax)),
            }
        }
    }

    fn number(&mut self) -> Result<(), TextFault> {
        let start = self.i;
        let negative = self.peek() == Some(b'-');
        if negative {
            self.i += 1;
        }
        match self.peek() {
            Some(b'0') => self.i += 1,
            Some(b'1'..=b'9') => {
                while matches!(self.peek(), Some(b'0'..=b'9')) {
                    self.i += 1;
                }
            }
            _ => return Err(self.fault(ParseError::Syntax)),
        }
        if matches!(self.peek(), Some(b'.') | Some(b'e') | Some(b'E')) {
            return Err(self.fault(ParseError::Float));
        }
        if self.i - start - usize::from(negative) > MAX_INT_DIGITS {
            return Err(self.fault(ParseError::IntDigits));
        }
        Ok(())
    }

    fn hex4(&mut self) -> Result<u32, ParseError> {
        if self.i + 4 > self.b.len() {
            return Err(ParseError::Syntax);
        }
        let mut n = 0u32;
        for k in 0..4 {
            let d = match self.b[self.i + k] {
                c @ b'0'..=b'9' => (c - b'0') as u32,
                c @ b'a'..=b'f' => (c - b'a') as u32 + 10,
                c @ b'A'..=b'F' => (c - b'A') as u32 + 10,
                _ => return Err(ParseError::Syntax),
            };
            n = n * 16 + d;
        }
        self.i += 4;
        Ok(n)
    }

    /// One string's text, as the reader decodes it; the caller gives a fault its place.
    fn string(&mut self) -> Result<String, ParseError> {
        self.i += 1;
        let mut out = String::new();
        loop {
            let run = self.i;
            while self.i < self.b.len() && !matches!(self.b[self.i], b'"' | b'\\' | 0x00..=0x1f) {
                self.i += 1;
            }
            out.push_str(&self.s[run..self.i]);
            match self.peek() {
                Some(b'"') => {
                    self.i += 1;
                    return Ok(out);
                }
                Some(b'\\') => {
                    self.i += 1;
                    let c = self.peek().ok_or(ParseError::Syntax)?;
                    self.i += 1;
                    match c {
                        b'"' => out.push('"'),
                        b'\\' => out.push('\\'),
                        b'/' => out.push('/'),
                        b'b' => out.push('\u{08}'),
                        b'f' => out.push('\u{0c}'),
                        b'n' => out.push('\n'),
                        b'r' => out.push('\r'),
                        b't' => out.push('\t'),
                        b'u' => {
                            let hi = self.hex4()?;
                            let cp = if (0xD800..0xDC00).contains(&hi) {
                                if self.b.get(self.i) == Some(&b'\\') && self.b.get(self.i + 1) == Some(&b'u') {
                                    self.i += 2;
                                    let lo = self.hex4()?;
                                    if !(0xDC00..0xE000).contains(&lo) {
                                        return Err(ParseError::Surrogate);
                                    }
                                    (1 << 16) + ((hi - 0xD800) << 10) + (lo - 0xDC00)
                                } else {
                                    return Err(ParseError::Surrogate);
                                }
                            } else if (0xDC00..0xE000).contains(&hi) {
                                return Err(ParseError::Surrogate);
                            } else {
                                hi
                            };
                            out.push(char::from_u32(cp).ok_or(ParseError::Surrogate)?);
                        }
                        _ => return Err(ParseError::Syntax),
                    }
                }
                _ => return Err(ParseError::Syntax),
            }
        }
    }
}
