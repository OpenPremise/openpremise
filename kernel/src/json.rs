//! JSON reading and writing, standard library only. The reader is RFC 8259 as Python's json.loads reads it: objects keep
//! their insertion order and a duplicate key keeps its first position with its last value (a dict's behaviour; the
//! declaration is read with `parse_unique`, which refuses a duplicate key instead), integers
//! stay exact decimal text, and a number with a fraction or an exponent is refused (no float occurs in a K1 value), as
//! is a lone surrogate escape (the old core cannot encode one) and an integer of more than 4300 digits (json.loads
//! raises at CPython's default int_max_str_digits). The writers are json.dumps with separators (',', ':')
//! and ensure_ascii=False: `write_canonical` adds sort_keys=True (the old core's canonical(),
//! assure/checkers/identity/adapters/python_fastapi/pipeline.py:37-39; oracle/projections/k1.py:149-151) and
//! `write_ordered` keeps key order (the artifact, so reruns are byte-identical).

/// A JSON value. `Int` holds validated decimal text ("-0" read as "0"); `Obj` keeps insertion order.
#[derive(Clone, Debug)]
pub enum Value {
    Null,
    Bool(bool),
    Int(String),
    Str(String),
    Arr(Vec<Value>),
    Obj(Vec<(String, Value)>),
}

/// Why a document was refused.
#[derive(Clone, Copy, Debug)]
pub enum ParseError {
    NotUtf8,
    Syntax,
    Float,
    Surrogate,
    Depth,
    DuplicateKey,
    IntDigits,
}

impl ParseError {
    pub fn reason(self) -> &'static str {
        match self {
            ParseError::NotUtf8 => "not UTF-8",
            ParseError::Syntax => "not valid JSON",
            ParseError::Float => "a JSON number with a fraction or an exponent (a float)",
            ParseError::Surrogate => "a lone surrogate escape",
            ParseError::Depth => "nested too deep",
            ParseError::DuplicateKey => "an object with a duplicate key",
            ParseError::IntDigits => "an integer of more than 4300 digits",
        }
    }
}

impl Value {
    /// The value at `key` of an object (None for a missing key or a non-object).
    pub fn get(&self, key: &str) -> Option<&Value> {
        match self {
            Value::Obj(m) => get(m, key),
            _ => None,
        }
    }

    pub fn as_str(&self) -> Option<&str> {
        match self {
            Value::Str(s) => Some(s),
            _ => None,
        }
    }

    /// Python truthiness of the value json.loads makes.
    pub fn truthy(&self) -> bool {
        match self {
            Value::Null => false,
            Value::Bool(b) => *b,
            Value::Int(s) => s != "0",
            Value::Str(s) => !s.is_empty(),
            Value::Arr(a) => !a.is_empty(),
            Value::Obj(m) => !m.is_empty(),
        }
    }

    /// A node of the snapshot's node form: an object with a `_type` key.
    pub fn is_node(&self) -> bool {
        self.get("_type").is_some()
    }
}

/// The value at `key` of an object's entries.
pub fn get<'a>(m: &'a [(String, Value)], key: &str) -> Option<&'a Value> {
    m.iter().find(|(k, _)| k == key).map(|(_, v)| v)
}

const MAX_DEPTH: usize = 1 << 16;

/// The declaration's nesting limit in containers (an array or object at the top is 1): the old core walks the
/// declaration recursively (declared_locator_paths, pipeline.py:965-977) and raises RecursionError near 1000 levels.
pub(crate) const DECLARATION_MAX_NESTING: usize = 256;

/// CPython's default int_max_str_digits: json.loads raises ValueError on an integer of more digits (sign excluded).
pub(crate) const MAX_INT_DIGITS: usize = 4300;

/// Parse one JSON document from UTF-8 bytes.
pub fn parse(bytes: &[u8]) -> Result<Value, ParseError> {
    parse_with(bytes, false, usize::MAX)
}

/// The same, refusing an object that repeats a key and containers nested deeper than DECLARATION_MAX_NESTING (the
/// declaration).
pub fn parse_unique(bytes: &[u8]) -> Result<Value, ParseError> {
    parse_with(bytes, true, DECLARATION_MAX_NESTING)
}

fn parse_with(bytes: &[u8], unique: bool, nesting: usize) -> Result<Value, ParseError> {
    let text = std::str::from_utf8(bytes).map_err(|_| ParseError::NotUtf8)?;
    let mut p = Parser { s: text, b: text.as_bytes(), i: 0, unique, nesting };
    let v = p.value(0)?;
    p.ws();
    if p.i != p.b.len() {
        return Err(ParseError::Syntax);
    }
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

/// A string as json.dumps(ensure_ascii=False) writes it: the short escapes, \u00XX for the other control characters,
/// everything else literal UTF-8.
fn write_str(s: &str, out: &mut String) {
    const HEX: &[u8; 16] = b"0123456789abcdef";
    out.push('"');
    let mut start = 0;
    // Only ASCII bytes need escaping. Each escape therefore splits at a UTF-8 boundary.
    for (i, byte) in s.bytes().enumerate() {
        let escaped = match byte {
            b'"' => "\\\"",
            b'\\' => "\\\\",
            b'\n' => "\\n",
            b'\r' => "\\r",
            b'\t' => "\\t",
            8 => "\\b",
            12 => "\\f",
            0..=31 => {
                out.push_str(&s[start..i]);
                out.push_str("\\u00");
                out.push(HEX[(byte >> 4) as usize] as char);
                out.push(HEX[(byte & 15) as usize] as char);
                start = i + 1;
                continue;
            }
            _ => continue,
        };
        out.push_str(&s[start..i]);
        out.push_str(escaped);
        start = i + 1;
    }
    out.push_str(&s[start..]);
    out.push('"');
}

fn write(v: &Value, sorted: bool, out: &mut String) {
    match v {
        Value::Null => out.push_str("null"),
        Value::Bool(true) => out.push_str("true"),
        Value::Bool(false) => out.push_str("false"),
        Value::Int(s) => out.push_str(s),
        Value::Str(s) => write_str(s, out),
        Value::Arr(a) => {
            out.push('[');
            for (i, x) in a.iter().enumerate() {
                if i > 0 {
                    out.push(',');
                }
                write(x, sorted, out);
            }
            out.push(']');
        }
        Value::Obj(m) => {
            if sorted && !m.windows(2).all(|pair| pair[0].0 <= pair[1].0) {
                let mut entries: Vec<_> = m.iter().collect();
                // Python sorts str keys by code point, which is the byte order of their UTF-8.
                entries.sort_by(|a, b| a.0.cmp(&b.0));
                write_object(entries.into_iter(), sorted, out);
            } else {
                write_object(m.iter(), sorted, out);
            }
        }
    }
}

fn write_object<'a>(entries: impl Iterator<Item = &'a (String, Value)>, sorted: bool, out: &mut String) {
    out.push('{');
    for (i, (k, x)) in entries.enumerate() {
        if i > 0 {
            out.push(',');
        }
        write_str(k, out);
        out.push(':');
        write(x, sorted, out);
    }
    out.push('}');
}

/// json.dumps(value, ensure_ascii=False, sort_keys=True, separators=(",", ":")) as UTF-8 bytes.
pub fn canonical(v: &Value) -> Vec<u8> {
    let mut out = String::new();
    write(v, true, &mut out);
    out.into_bytes()
}

/// The same with key order kept.
pub fn ordered(v: &Value) -> Vec<u8> {
    let mut out = String::new();
    write(v, false, &mut out);
    out.into_bytes()
}

/// Write an array in order from borrowed elements, with the same spelling as `ordered`.
pub(crate) fn ordered_array<'a>(values: impl Iterator<Item = &'a Value>) -> Vec<u8> {
    let mut out = String::new();
    out.push('[');
    for (i, value) in values.enumerate() {
        if i != 0 {
            out.push(',');
        }
        write(value, false, &mut out);
    }
    out.push(']');
    out.into_bytes()
}

/// A string as json.dumps(ensure_ascii=True) writes it: the short escapes, then every character outside the printable
/// ASCII range 0x20..=0x7e as `\uXXXX` lowercase (a character above U+FFFF as a UTF-16 surrogate pair). The same set
/// Python's `ESCAPE_ASCII` covers, so 0x7f (DEL) and above escape.
fn write_str_ascii(s: &str, out: &mut String) {
    out.push('"');
    for c in s.chars() {
        match c {
            '"' => out.push_str("\\\""),
            '\\' => out.push_str("\\\\"),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            '\t' => out.push_str("\\t"),
            '\u{08}' => out.push_str("\\b"),
            '\u{0c}' => out.push_str("\\f"),
            c if ('\u{20}'..='\u{7e}').contains(&c) => out.push(c),
            c if (c as u32) > 0xffff => {
                let v = c as u32 - 0x10000;
                out.push_str(&format!("\\u{:04x}\\u{:04x}", 0xd800 + (v >> 10), 0xdc00 + (v & 0x3ff)));
            }
            c => out.push_str(&format!("\\u{:04x}", c as u32)),
        }
    }
    out.push('"');
}

/// json.dumps(value, sort_keys=True, ensure_ascii=True) with the default separators ", " and ": " (not the compact
/// separators the K1 artifact uses): the spelling pipeline.py:892-893 gives the row-12 pin texts. A typed seam frozen
/// at the interface freeze; k1/pins.rs::pin_refusals calls it for the row-12 mismatch variant (plan step 4).
pub fn py_dumps_sorted(v: &Value) -> Vec<u8> {
    let mut out = String::new();
    write_ascii(v, &mut out);
    out.into_bytes()
}

fn write_ascii(v: &Value, out: &mut String) {
    match v {
        Value::Null => out.push_str("null"),
        Value::Bool(true) => out.push_str("true"),
        Value::Bool(false) => out.push_str("false"),
        Value::Int(s) => out.push_str(s),
        Value::Str(s) => write_str_ascii(s, out),
        Value::Arr(a) => {
            out.push('[');
            for (i, x) in a.iter().enumerate() {
                if i > 0 {
                    out.push_str(", ");
                }
                write_ascii(x, out);
            }
            out.push(']');
        }
        Value::Obj(m) => {
            let mut entries: Vec<&(String, Value)> = m.iter().collect();
            entries.sort_by(|a, b| a.0.cmp(&b.0));
            out.push('{');
            for (i, (k, x)) in entries.into_iter().enumerate() {
                if i > 0 {
                    out.push_str(", ");
                }
                write_str_ascii(k, out);
                out.push_str(": ");
                write_ascii(x, out);
            }
            out.push('}');
        }
    }
}
