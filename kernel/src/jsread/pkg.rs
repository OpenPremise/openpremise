//! The reading of a `package.json`, TsIngest's five steps (`PkgReads`, `readPackageJson`), over K1JsonRfc's
//! `Rfc8259Text` and `TextTree`: the bytes are well-formed UTF-8 and their text is an RFC 8259 JSON text
//! (notJsonText); no value stands deeper than the bound (tooDeep); the top-level value is an object (notObject); at
//! most one top-level member has the name `type` (typeTwice); where one has, its value is a string whose units have a
//! reading (typeNotString). Each step is taken only where every step before it held.
//!
//! The reader is this module's own, not kernel/src/json.rs: it reads the RFC's grammar whole (a number of any length
//! of digits, a fraction, an exponent, `-0`; a backslash-u escape of any code unit, a lone surrogate included, which
//! reads as JSON text and has no reading by `Decode`). It walks by a position and an explicit stack of the open
//! containers, never by its own call depth, so the depth of the text bounds only that stack's length.

use super::text::text;

/// TsIngest's `PkgStep`: the five steps, in their order.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum PkgStep {
    NotJsonText,
    TooDeep,
    NotObject,
    TypeTwice,
    TypeNotString,
}

/// TsIngest's `PkgOutcome`: `type` absent, or the reading of its value's units, or the first step that fails.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum PkgOutcome {
    Absent,
    Present(String),
    Failed(PkgStep),
}

/// K1JsonRfc's `SUnit`: a character written literally or by a short escape, or the code unit of a `\uXXXX` escape.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum SUnit {
    Ch(u32),
    Cu(u32),
}

/// K1JsonRfc's `Decode`: the units as scalar values; a code unit outside the surrogate range is that value, a high
/// surrogate directly followed by a low one is the pair's value; any other surrogate unit has no reading (`None`).
fn decode(us: &[SUnit]) -> Option<String> {
    let mut s = String::new();
    let mut i = 0;
    while i < us.len() {
        let c = match us[i] {
            SUnit::Ch(c) => c,
            SUnit::Cu(n) if !(0xD800..0xE000).contains(&n) => n,
            SUnit::Cu(hi) if hi < 0xDC00 => match us.get(i + 1) {
                Some(&SUnit::Cu(lo)) if (0xDC00..0xE000).contains(&lo) => {
                    i += 1;
                    0x1_0000 + (hi - 0xD800) * 1024 + (lo - 0xDC00)
                }
                _ => return None,
            },
            SUnit::Cu(_) => return None,
        };
        s.push(char::from_u32(c)?);
        i += 1;
    }
    Some(s)
}

/// TsIngest's `IsTypeName`: the units read `type` by `Decode`.
fn is_type_name(us: &[SUnit]) -> bool {
    decode(us).as_deref() == Some("type")
}

/// An open container on the reader's stack.
#[derive(Clone, Copy, PartialEq, Eq)]
enum Open {
    Arr,
    Obj,
}

/// A top-level member of the top-level object, as far as the steps need it: its name's units, and its value's
/// units where the value is a string (`None` for any other value).
struct Member {
    name: Vec<SUnit>,
    value: Option<Vec<SUnit>>,
}

/// What the reader keeps of a JSON text's tree: the greatest depth at which a value stands, whether the top-level
/// value is an object, and that object's members in order.
struct Read {
    max_depth: usize,
    top_is_object: bool,
    members: Vec<Member>,
}

/// RFC 8259 §2 `ws`.
fn is_ws(c: u32) -> bool {
    c == 0x20 || c == 0x09 || c == 0x0A || c == 0x0D
}

fn is_digit(c: u32) -> bool {
    (0x30..=0x39).contains(&c)
}

/// K1JsonRfc's `hexDigitValue`.
fn hex_value(c: u32) -> Option<u32> {
    match c {
        0x30..=0x39 => Some(c - 0x30),
        0x61..=0x66 => Some(c - 0x61 + 10),
        0x41..=0x46 => Some(c - 0x41 + 10),
        _ => None,
    }
}

struct Reader<'a> {
    cs: &'a [u32],
    p: usize,
}

impl Reader<'_> {
    fn peek(&self) -> Option<u32> {
        self.cs.get(self.p).copied()
    }

    fn ws(&mut self) {
        while self.peek().is_some_and(is_ws) {
            self.p += 1;
        }
    }

    fn eat(&mut self, c: u32) -> Option<()> {
        if self.peek() == Some(c) {
            self.p += 1;
            Some(())
        } else {
            None
        }
    }

    /// §7 `string` from its opening quotation mark: its units (`SBody`), the position after the closing mark.
    fn string(&mut self) -> Option<Vec<SUnit>> {
        self.eat(0x22)?;
        let mut us = Vec::new();
        loop {
            let c = self.peek()?;
            self.p += 1;
            match c {
                0x22 => return Some(us),
                0x5C => {
                    let e = self.peek()?;
                    self.p += 1;
                    let u = match e {
                        0x22 | 0x5C | 0x2F => SUnit::Ch(e),
                        0x62 => SUnit::Ch(0x08),
                        0x66 => SUnit::Ch(0x0C),
                        0x6E => SUnit::Ch(0x0A),
                        0x72 => SUnit::Ch(0x0D),
                        0x74 => SUnit::Ch(0x09),
                        0x75 => {
                            let mut n = 0;
                            for _ in 0..4 {
                                n = n * 16 + hex_value(self.peek()?)?;
                                self.p += 1;
                            }
                            SUnit::Cu(n)
                        }
                        _ => return None,
                    };
                    us.push(u);
                }
                c if c < 0x20 => return None,
                c => us.push(SUnit::Ch(c)),
            }
        }
    }

    /// §6 `number = [ minus ] int [ frac ] [ exp ]`, any count of digits.
    fn number(&mut self) -> Option<()> {
        let _ = self.eat(0x2D);
        match self.peek()? {
            0x30 => self.p += 1,
            0x31..=0x39 => {
                while self.peek().is_some_and(is_digit) {
                    self.p += 1;
                }
            }
            _ => return None,
        }
        if self.eat(0x2E).is_some() {
            self.digits()?;
        }
        if matches!(self.peek(), Some(0x65 | 0x45)) {
            self.p += 1;
            if matches!(self.peek(), Some(0x2B | 0x2D)) {
                self.p += 1;
            }
            self.digits()?;
        }
        Some(())
    }

    /// `1*DIGIT`.
    fn digits(&mut self) -> Option<()> {
        if !self.peek().is_some_and(is_digit) {
            return None;
        }
        while self.peek().is_some_and(is_digit) {
            self.p += 1;
        }
        Some(())
    }

    fn literal(&mut self, word: &[u8]) -> Option<()> {
        for &b in word {
            self.eat(b as u32)?;
        }
        Some(())
    }

    /// §4's `member` up to its value: the name, blanks, the name separator and blanks.
    fn name_and_colon(&mut self) -> Option<Vec<SUnit>> {
        if self.peek() != Some(0x22) {
            return None;
        }
        let name = self.string()?;
        self.ws();
        self.eat(0x3A)?;
        self.ws();
        Some(name)
    }

    /// §2 `JSON-text = ws value ws`, read whole; `None` where the characters are not a JSON text.
    fn text(mut self) -> Option<Read> {
        let mut stack: Vec<Open> = Vec::new();
        let mut read = Read { max_depth: 0, top_is_object: false, members: Vec::new() };
        self.ws();
        'value: loop {
            // a value begins here, standing at the depth of the open containers around it
            let depth = stack.len();
            read.max_depth = read.max_depth.max(depth);
            if depth == 0 {
                read.top_is_object = self.peek() == Some(0x7B);
            }
            let top_member = depth == 1 && read.top_is_object;
            match self.peek()? {
                0x7B => {
                    self.p += 1;
                    self.ws();
                    if self.eat(0x7D).is_none() {
                        stack.push(Open::Obj);
                        let name = self.name_and_colon()?;
                        if stack.len() == 1 {
                            read.members.push(Member { name, value: None });
                        }
                        continue 'value;
                    }
                }
                0x5B => {
                    self.p += 1;
                    self.ws();
                    if self.eat(0x5D).is_none() {
                        stack.push(Open::Arr);
                        continue 'value;
                    }
                }
                0x22 => {
                    let us = self.string()?;
                    if top_member {
                        read.members.last_mut()?.value = Some(us);
                    }
                }
                0x74 => self.literal(b"true")?,
                0x66 => self.literal(b"false")?,
                0x6E => self.literal(b"null")?,
                0x2D | 0x30..=0x39 => self.number()?,
                _ => return None,
            }
            // the value is read: close containers until one takes a next value, or the text ends
            loop {
                self.ws();
                let Some(&open) = stack.last() else {
                    return if self.p == self.cs.len() { Some(read) } else { None };
                };
                match self.peek()? {
                    0x2C => {
                        self.p += 1;
                        self.ws();
                        if open == Open::Obj {
                            let name = self.name_and_colon()?;
                            if stack.len() == 1 {
                                read.members.push(Member { name, value: None });
                            }
                        }
                        continue 'value;
                    }
                    0x5D if open == Open::Arr => {
                        self.p += 1;
                        stack.pop();
                    }
                    0x7D if open == Open::Obj => {
                        self.p += 1;
                        stack.pop();
                    }
                    _ => return None,
                }
            }
        }
    }
}

/// TsIngest's `readPackageJson bound b`: the outcome its five steps give for the bytes and the bound for nesting.
pub fn read_package_json(bound: usize, b: &[u8]) -> PkgOutcome {
    // step 1: well-formed UTF-8 whose text is an RFC 8259 JSON text (a leading U+FEFF is no JSON text's head)
    let Some(cs) = text(b) else {
        return PkgOutcome::Failed(PkgStep::NotJsonText);
    };
    let Some(read) = (Reader { cs: &cs, p: 0 }).text() else {
        return PkgOutcome::Failed(PkgStep::NotJsonText);
    };
    // step 2: no value stands deeper than the bound
    if read.max_depth > bound {
        return PkgOutcome::Failed(PkgStep::TooDeep);
    }
    // step 3: the top-level value is an object
    if !read.top_is_object {
        return PkgOutcome::Failed(PkgStep::NotObject);
    }
    // step 4: at most one top-level member is named `type` (a name with no reading is not `type`)
    let mut typed = read.members.iter().filter(|m| is_type_name(&m.name));
    let first = typed.next();
    if typed.next().is_some() {
        return PkgOutcome::Failed(PkgStep::TypeTwice);
    }
    // step 5: that member's value is a string whose units have a reading
    match first {
        None => PkgOutcome::Absent,
        Some(m) => match m.value.as_deref().and_then(decode) {
            Some(s) => PkgOutcome::Present(s),
            None => PkgOutcome::Failed(PkgStep::TypeNotString),
        },
    }
}
