//! This is a second implementation, used by the JavaScript reader alone, and no K1 premise speaks of it: the strict
//! reader of kernel/src/json.rs (`parse_unique`'s grammar, its lexer and its refusals, copied line for line because a
//! cursor cannot reach that file's private parser) driven a value at a time, so a line of the snapshot is read
//! through without its whole value held. Its values are json.rs's own `Value`, its refusals json.rs's own
//! `ParseError`, and its limits json.rs's: nesting past 256 containers, an integer of more than 4300 digits, a depth
//! past 65536. The unit tests in json_stream_tests.rs hold it equal to `json::parse_unique`, value for value and
//! refusal for refusal.

use crate::json::{ParseError, Value};

/// json.rs's MAX_DEPTH.
const MAX_DEPTH: usize = 1 << 16;

/// json.rs's DECLARATION_MAX_NESTING: `parse_unique`'s nesting limit in containers.
pub const NESTING: usize = 256;

/// json.rs's MAX_INT_DIGITS.
pub const MAX_INT_DIGITS: usize = 4300;

/// Parse one JSON document as `json::parse_unique` does, by this file's parser (the tests' side of the equality).
#[cfg(test)]
pub fn parse_unique(bytes: &[u8]) -> Result<Value, ParseError> {
    let mut c = Cursor::unique(bytes)?;
    let v = c.value(0)?;
    c.end()?;
    Ok(v)
}

struct Parser<'a> {
    s: &'a str,
    b: &'a [u8],
    i: usize,
    unique: bool,
    nesting: usize,
}

impl<'a> Parser<'a> {
    fn ws(&mut self) {
        while self.i < self.b.len() && matches!(self.b[self.i], b' ' | b'\t' | b'\n' | b'\r') {
            self.i += 1;
        }
    }

    fn peek(&self) -> Option<u8> {
        self.b.get(self.i).copied()
    }

    fn literal(&mut self, word: &str, v: Value) -> Result<Value, ParseError> {
        if self.s[self.i..].starts_with(word) {
            self.i += word.len();
            Ok(v)
        } else {
            Err(ParseError::Syntax)
        }
    }

    fn value(&mut self, depth: usize) -> Result<Value, ParseError> {
        if depth > MAX_DEPTH {
            return Err(ParseError::Depth);
        }
        self.ws();
        match self.peek() {
            // a container here is nested depth + 1 deep
            Some(b'{') | Some(b'[') if depth >= self.nesting => Err(ParseError::Depth),
            Some(b'{') => self.object(depth),
            Some(b'[') => self.array(depth),
            Some(b'"') => Ok(Value::Str(self.string()?)),
            Some(b't') => self.literal("true", Value::Bool(true)),
            Some(b'f') => self.literal("false", Value::Bool(false)),
            Some(b'n') => self.literal("null", Value::Null),
            // NaN, Infinity and -Infinity: json.loads reads them as floats
            Some(b'N') | Some(b'I') => Err(ParseError::Float),
            Some(b'-') if self.b.get(self.i + 1) == Some(&b'I') => Err(ParseError::Float),
            Some(b'-') | Some(b'0'..=b'9') => self.number(),
            _ => Err(ParseError::Syntax),
        }
    }

    fn object(&mut self, depth: usize) -> Result<Value, ParseError> {
        self.i += 1;
        let mut m: Vec<(String, Value)> = Vec::new();
        self.ws();
        if self.peek() == Some(b'}') {
            self.i += 1;
            return Ok(Value::Obj(m));
        }
        loop {
            self.ws();
            if self.peek() != Some(b'"') {
                return Err(ParseError::Syntax);
            }
            let key = self.string()?;
            self.ws();
            if self.peek() != Some(b':') {
                return Err(ParseError::Syntax);
            }
            self.i += 1;
            let v = self.value(depth + 1)?;
            match m.iter_mut().find(|(k, _)| *k == key) {
                Some(_) if self.unique => return Err(ParseError::DuplicateKey),
                Some(slot) => slot.1 = v,
                None => m.push((key, v)),
            }
            self.ws();
            match self.peek() {
                Some(b',') => self.i += 1,
                Some(b'}') => {
                    self.i += 1;
                    return Ok(Value::Obj(m));
                }
                _ => return Err(ParseError::Syntax),
            }
        }
    }

    fn array(&mut self, depth: usize) -> Result<Value, ParseError> {
        self.i += 1;
        let mut a = Vec::new();
        self.ws();
        if self.peek() == Some(b']') {
            self.i += 1;
            return Ok(Value::Arr(a));
        }
        loop {
            a.push(self.value(depth + 1)?);
            self.ws();
            match self.peek() {
                Some(b',') => self.i += 1,
                Some(b']') => {
                    self.i += 1;
                    return Ok(Value::Arr(a));
                }
                _ => return Err(ParseError::Syntax),
            }
        }
    }

    fn number(&mut self) -> Result<Value, ParseError> {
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
            _ => return Err(ParseError::Syntax),
        }
        if matches!(self.peek(), Some(b'.') | Some(b'e') | Some(b'E')) {
            return Err(ParseError::Float);
        }
        if self.i - start - usize::from(negative) > MAX_INT_DIGITS {
            return Err(ParseError::IntDigits);
        }
        let text = &self.s[start..self.i];
        Ok(Value::Int(if text == "-0" { "0".to_string() } else { text.to_string() }))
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
                                    0x10000 + ((hi - 0xD800) << 10) + (lo - 0xDC00)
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
                // end of input, or a raw control character (json.loads is strict)
                _ => return Err(ParseError::Syntax),
            }
        }
    }
}

/// THE STRICT READER DRIVEN A VALUE AT A TIME: `parse_unique`'s grammar (its lexer, its refusals: a key twice, a
/// fraction, a lone surrogate, nesting past NESTING, a leading zero, a raw control byte) over one text, where the
/// caller walks the containers a member at a time and takes each value it wants whole with `value`. A depth is the
/// number of containers around the value, as the parser counts it (the text's top value at 0). A text read through
/// whole by `object`, `array`, `value` and `skip` and closed by `end` is refused exactly where `parse_unique` refuses
/// it (the order between two faults of one text may differ: both are refusals).
pub struct Cursor<'a> {
    p: Parser<'a>,
}
impl<'a> Cursor<'a> {
    /// A cursor at the start of `bytes`, read under `parse_unique`'s rules.
    pub fn unique(bytes: &'a [u8]) -> Result<Cursor<'a>, ParseError> {
        let text = std::str::from_utf8(bytes).map_err(|_| ParseError::NotUtf8)?;
        Ok(Cursor { p: Parser { s: text, b: text.as_bytes(), i: 0, unique: true, nesting: NESTING } })
    }

    /// The next byte after white space, not taken.
    pub fn peek(&mut self) -> Option<u8> {
        self.p.ws();
        self.p.peek()
    }

    /// One whole value at `depth`.
    pub fn value(&mut self, depth: usize) -> Result<Value, ParseError> {
        self.p.value(depth)
    }

    /// The container at `depth` opened by `open` (`{` or `[`), with the parser's depth refusals.
    fn open(&mut self, depth: usize, open: u8) -> Result<(), ParseError> {
        if depth > MAX_DEPTH {
            return Err(ParseError::Depth);
        }
        self.p.ws();
        if self.p.peek() != Some(open) {
            return Err(ParseError::Syntax);
        }
        if depth >= self.p.nesting {
            return Err(ParseError::Depth);
        }
        self.p.i += 1;
        Ok(())
    }

    /// An object at `depth`: `each` is handed every member's key and must read its value (at `depth + 1`) whole; a
    /// key twice is refused.
    pub fn object(
        &mut self,
        depth: usize,
        each: &mut dyn FnMut(&str, &mut Cursor<'a>) -> Result<(), ParseError>,
    ) -> Result<(), ParseError> {
        self.open(depth, b'{')?;
        let mut keys: Vec<String> = Vec::new();
        self.p.ws();
        if self.p.peek() == Some(b'}') {
            self.p.i += 1;
            return Ok(());
        }
        loop {
            self.p.ws();
            if self.p.peek() != Some(b'"') {
                return Err(ParseError::Syntax);
            }
            let key = self.p.string()?;
            self.p.ws();
            if self.p.peek() != Some(b':') {
                return Err(ParseError::Syntax);
            }
            self.p.i += 1;
            each(&key, self)?;
            if self.p.unique && keys.contains(&key) {
                return Err(ParseError::DuplicateKey);
            }
            keys.push(key);
            self.p.ws();
            match self.p.peek() {
                Some(b',') => self.p.i += 1,
                Some(b'}') => {
                    self.p.i += 1;
                    return Ok(());
                }
                _ => return Err(ParseError::Syntax),
            }
        }
    }

    /// An array at `depth`: `each` is handed every element's index and must read it (at `depth + 1`) whole.
    pub fn array(
        &mut self,
        depth: usize,
        each: &mut dyn FnMut(usize, &mut Cursor<'a>) -> Result<(), ParseError>,
    ) -> Result<(), ParseError> {
        self.open(depth, b'[')?;
        self.p.ws();
        if self.p.peek() == Some(b']') {
            self.p.i += 1;
            return Ok(());
        }
        let mut n = 0;
        loop {
            each(n, self)?;
            n += 1;
            self.p.ws();
            match self.p.peek() {
                Some(b',') => self.p.i += 1,
                Some(b']') => {
                    self.p.i += 1;
                    return Ok(());
                }
                _ => return Err(ParseError::Syntax),
            }
        }
    }

    /// One value at `depth` read through and dropped, a container a member at a time (no value of it held whole).
    pub fn skip(&mut self, depth: usize) -> Result<(), ParseError> {
        match self.peek() {
            Some(b'{') => self.object(depth, &mut |_, c| c.skip(depth + 1)),
            Some(b'[') => self.array(depth, &mut |_, c| c.skip(depth + 1)),
            _ => self.p.value(depth).map(drop),
        }
    }

    /// The text's end: white space only after the top value.
    pub fn end(&mut self) -> Result<(), ParseError> {
        self.p.ws();
        if self.p.i != self.p.b.len() {
            return Err(ParseError::Syntax);
        }
        Ok(())
    }
}
