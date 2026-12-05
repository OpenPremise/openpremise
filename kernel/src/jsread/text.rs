//! Text, lines and spans, as grammar/TsIngest.lean states them (its sections Text, Lines and Spans).
//!
//! UTF-8 is grammar/Utf8.lean's: a scalar value's form (`encode`, Table 3-6) and one character's bytes
//! (`EncodesChar`). The scan below reads one character by Table 3-7 (the lead byte's continuation ranges, K1Spec's
//! `contRanges`), which Utf8.lean's `encodesChar_iff` proves is `EncodesChar`. The kernel's own UTF-8 rule elsewhere
//! is std's `from_utf8` and `valid_up_to`, whose agreement with the model is a premise about std (Utf8.lean's
//! `utf8ErrorMatches_iff`), so this module does not lean on it; its tests compare the two on short inputs.

/// Table 3-7: the ranges of the continuation bytes a lead byte takes, or `None` where the byte begins no character.
fn cont_ranges(lead: u8) -> Option<&'static [(u8, u8)]> {
    const ANY: (u8, u8) = (0x80, 0xBF);
    match lead {
        0x00..=0x7F => Some(&[]),
        0x80..=0xC1 => None,
        0xC2..=0xDF => Some(&[ANY]),
        0xE0 => Some(&[(0xA0, 0xBF), ANY]),
        0xE1..=0xEC | 0xEE..=0xEF => Some(&[ANY, ANY]),
        0xED => Some(&[(0x80, 0x9F), ANY]),
        0xF0 => Some(&[(0x90, 0xBF), ANY, ANY]),
        0xF1..=0xF3 => Some(&[ANY, ANY, ANY]),
        0xF4 => Some(&[(0x80, 0x8F), ANY, ANY]),
        0xF5..=0xFF => None,
    }
}

/// The length of the one character the bytes begin with, and its scalar value; `None` where no character of one to
/// four bytes is at their head (`EncodesChar (l.take k)` for no k). A character's length is fixed by its lead byte,
/// so at most one k can hold.
fn char_at(b: &[u8]) -> Option<(usize, u32)> {
    let (&lead, rest) = b.split_first()?;
    let rs = cont_ranges(lead)?;
    if rest.len() < rs.len() {
        return None;
    }
    let mut c = match rs.len() {
        0 => lead as u32,
        1 => (lead & 0x1F) as u32,
        2 => (lead & 0x0F) as u32,
        _ => (lead & 0x07) as u32,
    };
    for (i, &(lo, hi)) in rs.iter().enumerate() {
        let x = rest[i];
        if x < lo || x > hi {
            return None;
        }
        c = (c << 6) | (x & 0x3F) as u32;
    }
    Some((1 + rs.len(), c))
}

/// Reason 5's offset, TsIngest's `ScanStop`: from the head, step over each character of one to four bytes; the offset
/// is the first at which the bytes begin with none, or the count of bytes.
pub fn scan_offset(b: &[u8]) -> usize {
    let mut p = 0;
    while let Some((k, _)) = char_at(&b[p..]) {
        p += k;
    }
    p
}

/// Utf8.lean's `WellFormed`: by TsIngest's `scanStop_lt_iff`, exactly where the scan reaches the end.
pub fn well_formed(b: &[u8]) -> bool {
    scan_offset(b) == b.len()
}

/// TsIngest's `text`: the scalar values whose UTF-8 forms are the bytes, every one, an initial U+FEFF kept; `None`
/// where the bytes are not well-formed.
pub fn text(b: &[u8]) -> Option<Vec<u32>> {
    let mut out = Vec::new();
    let mut p = 0;
    while p < b.len() {
        let (k, c) = char_at(&b[p..])?;
        out.push(c);
        p += k;
    }
    Some(out)
}

/// TsIngest's `u16`: a scalar value's length in UTF-16 code units.
pub fn u16_units(c: u32) -> usize {
    if c < 0x1_0000 { 1 } else { 2 }
}

/// TsIngest's `IsTerminator` (ECMA-262, Line Terminators): LF, CR, U+2028, U+2029.
fn is_terminator(c: u32) -> bool {
    c == 0x0A || c == 0x0D || c == 0x2028 || c == 0x2029
}

/// Number of UTF-8 bytes in the leading ECMAScript LineTerminatorSequence, counting CRLF as one break.
pub fn line_terminator_len(bytes: &[u8]) -> usize {
    if bytes.starts_with(b"\r\n") {
        return 2;
    }
    match char_at(bytes) {
        Some((len, c)) if is_terminator(c) => len,
        _ => 0,
    }
}

/// TsIngest's `lineStarts`: 0, and the code unit offset after each terminator, a CR directly followed by a LF one
/// terminator (`startsFrom`).
pub fn line_starts(t: &[u32]) -> Vec<usize> {
    let mut out = vec![0];
    let mut pos = 0;
    let mut i = 0;
    while i < t.len() {
        let c = t[i];
        if c == 0x0D && t.get(i + 1) == Some(&0x0A) {
            pos += 2;
            out.push(pos);
            i += 2;
            continue;
        }
        pos += u16_units(c);
        if is_terminator(c) {
            out.push(pos);
        }
        i += 1;
    }
    out
}

/// TsIngest's `compareStarts` (`firstDiff ours theirs 0`): the first index at which the lists differ, a difference of
/// length counted at the shorter list's length; `None` where they are equal.
pub fn compare_starts(ours: &[usize], theirs: &[usize]) -> Option<usize> {
    let mut i = 0;
    loop {
        match (ours.get(i), theirs.get(i)) {
            (None, None) => return None,
            (Some(a), Some(b)) if a == b => i += 1,
            _ => return Some(i),
        }
    }
}

/// TsIngest's `NoByteOffset`: the two cases in which a code unit offset has no byte offset.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum NoByteOffset {
    InsideCharacter,
    PastEnd,
}

/// Utf8.lean's `encode`, by its length only: the bytes of a scalar value's UTF-8 form.
fn utf8_len(c: u32) -> usize {
    if c < 0x80 {
        1
    } else if c < 0x800 {
        2
    } else if c < 0x1_0000 {
        3
    } else {
        4
    }
}

/// TsIngest's `byteOffset`: the bytes of the UTF-8 forms of the scalar values the text's first `n` code units make up;
/// `InsideCharacter` at the offset between a pair's two units, `PastEnd` past the text's length in units.
pub fn byte_offset(t: &[u32], n: usize) -> Result<usize, NoByteOffset> {
    let mut left = n;
    let mut bytes = 0;
    let mut i = 0;
    while left > 0 {
        let Some(&c) = t.get(i) else {
            return Err(NoByteOffset::PastEnd);
        };
        let u = u16_units(c);
        if u == 2 && left == 1 {
            return Err(NoByteOffset::InsideCharacter);
        }
        left -= u;
        bytes += utf8_len(c);
        i += 1;
    }
    Ok(bytes)
}
