//! The module's unit tests. Every expected value below was written by hand from grammar/TsIngest.lean,
//! grammar/K1JsonRfc.lean and grammar/Utf8.lean before the module's code, one test row for each row of the
//! hand-written list (its ids, P, S, T, L, K and B, are the ids here).

use super::pkg::{read_package_json, PkgOutcome, PkgStep};
use super::text::{byte_offset, compare_starts, line_starts, scan_offset, text, well_formed, NoByteOffset};

fn failed(s: PkgStep) -> PkgOutcome {
    PkgOutcome::Failed(s)
}

fn present(s: &str) -> PkgOutcome {
    PkgOutcome::Present(s.to_string())
}

fn read(bound: usize, s: &str) -> PkgOutcome {
    read_package_json(bound, s.as_bytes())
}

/// Half a million, written in words as the brief asks.
fn half_a_million() -> usize {
    500 * 1000
}

/// n open brackets and then n close brackets.
fn nested(n: usize) -> Vec<u8> {
    let mut b = vec![b'['; n];
    b.extend(std::iter::repeat_n(b']', n));
    b
}

#[test]
fn p01_open_brackets_only() {
    let j = 4;
    let b = vec![b'['; j + 2];
    assert_eq!(read_package_json(j, &b), failed(PkgStep::NotJsonText));
}

#[test]
fn p02_p03_p04_half_a_million_levels() {
    let n = half_a_million();
    let b = nested(n);
    assert_eq!(read_package_json(4, &b), failed(PkgStep::TooDeep));
    assert_eq!(read_package_json(n - 1, &b), failed(PkgStep::NotObject));
    assert_eq!(read_package_json(n - 2, &b), failed(PkgStep::TooDeep));
}

#[test]
fn p05_integer_of_5000_digits() {
    let mut s = String::from("{\"n\": 1");
    for _ in 0..4999 {
        s.push('0');
    }
    s.push('}');
    assert_eq!(s.bytes().filter(u8::is_ascii_digit).count(), 5000);
    assert_eq!(read(4, &s), PkgOutcome::Absent);
}

#[test]
fn p06_to_p12_rfc_numbers_and_surrogates() {
    assert_eq!(read(4, r#"{"n":1E+2}"#), PkgOutcome::Absent);
    assert_eq!(read(4, r#"{"n":-0}"#), PkgOutcome::Absent);
    assert_eq!(read(4, r#"{"\ud800":1,"type":"commonjs"}"#), present("commonjs"));
    assert_eq!(read(4, r#"{"type":"module","v":-0.5e-3,"w":1.5,"x":2e10,"y":0E0}"#), present("module"));
    assert_eq!(read(4, r#"{"version":1.5,"description":"\ud800"}"#), PkgOutcome::Absent);
    assert_eq!(read(4, r#"{"type":"\ud800"}"#), failed(PkgStep::TypeNotString));
    assert_eq!(read(4, r#"{"\ud800":1,"type":"a","type":"b"}"#), failed(PkgStep::TypeTwice));
}

#[test]
fn p13_to_p32_not_json_text() {
    let n = failed(PkgStep::NotJsonText);
    assert_eq!(read(4, r#"{"type":"module",}"#), n);
    let p14: [u8; 12] = [0x7B, 0x22, 0x74, 0x79, 0x70, 0x65, 0x22, 0x3A, 0x22, 0xFF, 0x22, 0x7D];
    assert_eq!(read_package_json(4, &p14), n);
    assert_eq!(read_package_json(4, &[0xEF, 0xBB, 0xBF, b'{', b'}']), n);
    assert_eq!(read_package_json(4, b""), n);
    assert_eq!(read(4, "{} {}"), n);
    assert_eq!(read(4, "{\"type\":\"a\t\"}"), n);
    assert_eq!(read(4, r#"{"a":01}"#), n);
    assert_eq!(read(4, r#"{"a":1.}"#), n);
    assert_eq!(read(4, r#"{"a":.5}"#), n);
    assert_eq!(read(4, r#"{"a":+1}"#), n);
    assert_eq!(read(4, r#"{"a":1e}"#), n);
    assert_eq!(read(4, r#"{"a":-}"#), n);
    assert_eq!(read(4, r#"{"type":"\x"}"#), n);
    assert_eq!(read(4, r#"{"type":"\u12"}"#), n);
    assert_eq!(read_package_json(4, &[0xC2, 0xA0, b'{', b'}']), n);
    assert_eq!(read(0, "[[1]"), n);
    assert_eq!(read(4, r#"{"a":True}"#), n);
    assert_eq!(read(4, r#"{"a" 1}"#), n);
    assert_eq!(read(4, "{1:2}"), n);
    assert_eq!(read(4, "\"abc"), n);
}

#[test]
fn p33_to_p39_too_deep() {
    assert_eq!(read(1, r#"{"a":{"b":1}}"#), failed(PkgStep::TooDeep));
    assert_eq!(read(2, r#"{"a":{"b":1}}"#), PkgOutcome::Absent);
    assert_eq!(read(0, r#"{"type":"x"}"#), failed(PkgStep::TooDeep));
    assert_eq!(read(0, "{}"), PkgOutcome::Absent);
    assert_eq!(read(2, "[[[]]]"), failed(PkgStep::NotObject));
    assert_eq!(read(1, "[[[]]]"), failed(PkgStep::TooDeep));
    assert_eq!(read(2, r#"{"type":[[1]]}"#), failed(PkgStep::TooDeep));
}

#[test]
fn p40_to_p44_not_object() {
    let n = failed(PkgStep::NotObject);
    assert_eq!(read(4, "[]"), n);
    assert_eq!(read(4, "\"type\""), n);
    assert_eq!(read(4, "1"), n);
    assert_eq!(read(4, "null"), n);
    assert_eq!(read(4, " \t\r\n true \n"), n);
}

#[test]
fn p45_to_p47_type_twice() {
    let n = failed(PkgStep::TypeTwice);
    assert_eq!(read(4, r#"{"type":"a","type":"b"}"#), n);
    assert_eq!(read(4, r#"{"type":1,"type":"b"}"#), n);
    assert_eq!(read(4, r#"{"type":"a","type":"a"}"#), n);
}

#[test]
fn p48_to_p52_type_not_string() {
    let n = failed(PkgStep::TypeNotString);
    assert_eq!(read(4, r#"{"type":1}"#), n);
    assert_eq!(read(4, r#"{"type":null}"#), n);
    assert_eq!(read(4, r#"{"type":{}}"#), n);
    assert_eq!(read(4, r#"{"type":"\udc00\ud800"}"#), n);
    assert_eq!(read(4, r#"{"type":"a\ud83dz"}"#), n);
}

#[test]
fn p53_to_p64_absent_and_present() {
    assert_eq!(read(4, "{}"), PkgOutcome::Absent);
    assert_eq!(read(4, r#"{"Type":"x","types":"y"}"#), PkgOutcome::Absent);
    assert_eq!(read(4, r#"{"a":{"type":"x"}}"#), PkgOutcome::Absent);
    assert_eq!(read(4, r#"{"type":"module"}"#), present("module"));
    assert_eq!(read(4, r#"{"type":"😀"}"#), present("\u{1F600}"));
    assert_eq!(read(4, r#"{"type":"a\\n\"\/\b\f\n\r\t"}"#), present("a\\n\"/\u{8}\u{c}\n\r\t"));
    assert_eq!(read(4, r#"{"type":""}"#), present(""));
    assert_eq!(read(4, " \t\r\n{ \"type\" : \"x\" }\n"), present("x"));
    assert_eq!(read(4, r#"{"type":"\u004D\u004d\u00E9"}"#), present("MM\u{e9}"));
    assert_eq!(read(4, "{\"type\":\"caf\u{e9} \u{1F600}\"}"), present("caf\u{e9} \u{1F600}"));
    assert_eq!(read(4, r#"{"\ud800":1,"\ud800":2}"#), PkgOutcome::Absent);
    assert_eq!(read(4, r#"{"type":"\u0000"}"#), present("\u{0}"));
}

#[test]
fn s01_to_s19_scan_offsets() {
    let rows: [(&[u8], usize); 19] = [
        (&[0x61, 0xC0, 0x80], 1),
        (&[0xE2, 0x82], 0),
        (&[0xED, 0xA0, 0x80], 0),
        (&[0xF4, 0x90, 0x80, 0x80], 0),
        (&[], 0),
        (&[0x61], 1),
        (&[0xF0, 0x9F, 0x98, 0x80], 4),
        (&[0xE2, 0x82, 0xAC, 0x61, 0xFF], 4),
        (&[0xC2], 0),
        (&[0x80], 0),
        (&[0xEF, 0xBB, 0xBF], 3),
        (&[0xE0, 0x80, 0x80], 0),
        (&[0xF0, 0x80, 0x80, 0x80], 0),
        (&[0xF5, 0x80, 0x80, 0x80], 0),
        (&[0xC1, 0xBF], 0),
        (&[0xED, 0x9F, 0xBF], 3),
        (&[0xEE, 0x80, 0x80], 3),
        (&[0xF4, 0x8F, 0xBF, 0xBF], 4),
        (&[0x61, 0x62, 0xE2, 0x82], 2),
    ];
    for (b, want) in rows {
        assert_eq!(scan_offset(b), want, "{:02X?}", b);
        assert_eq!(well_formed(b), want == b.len(), "{:02X?}", b);
    }
    assert!(well_formed(&[]));
    assert!(well_formed(&[0xF4, 0x8F, 0xBF, 0xBF]));
    assert!(!well_formed(&[0xE2, 0x82, 0xAC, 0x61, 0xFF]));
}

/// std's reading of the same bytes: the length when they are UTF-8, else `valid_up_to`.
fn std_offset(b: &[u8]) -> usize {
    match std::str::from_utf8(b) {
        Ok(_) => b.len(),
        Err(e) => e.valid_up_to(),
    }
}

#[test]
fn s20_scan_offset_is_std_valid_up_to_on_short_inputs() {
    let mut count = 0usize;
    for a in 0..=255u8 {
        assert_eq!(scan_offset(&[a]), std_offset(&[a]));
        for b in 0..=255u8 {
            assert_eq!(scan_offset(&[a, b]), std_offset(&[a, b]));
            count += 2;
        }
    }
    for a in 0xC0..=255u8 {
        for b in 0..=255u8 {
            for c in 0..=255u8 {
                let x = [a, b, c];
                assert_eq!(scan_offset(&x), std_offset(&x), "{:02X?}", x);
                count += 1;
            }
        }
    }
    let later = [0x00u8, 0x7F, 0x80, 0x8F, 0x90, 0x9F, 0xA0, 0xBF, 0xC0, 0xFF];
    for a in 0xE0..=255u8 {
        for &b in &later {
            for &c in &later {
                for &d in &later {
                    let x = [a, b, c, d];
                    assert_eq!(scan_offset(&x), std_offset(&x), "{:02X?}", x);
                    count += 1;
                }
            }
        }
    }
    assert!(count > 0);
}

#[test]
fn t01_to_t05_text() {
    assert_eq!(text(&[0xEF, 0xBB, 0xBF, 0x61]), Some(vec![0xFEFF, 0x61]));
    assert_eq!(text(&[0x61, 0xC0, 0x80]), None);
    assert_eq!(text(&[0xF0, 0x9F, 0x98, 0x80]), Some(vec![0x1F600]));
    assert_eq!(text(&[]), Some(vec![]));
    assert_eq!(text(&[0xC3, 0xA9, 0xE2, 0x82, 0xAC]), Some(vec![0xE9, 0x20AC]));
}

fn scalars(s: &str) -> Vec<u32> {
    s.chars().map(|c| c as u32).collect()
}

#[test]
fn l01_to_l12_line_starts() {
    let rows: [(&str, &[usize]); 12] = [
        ("a\nb", &[0, 2]),
        ("a\rb", &[0, 2]),
        ("a\u{2028}b", &[0, 2]),
        ("a\u{2029}b", &[0, 2]),
        ("a\r\nb", &[0, 3]),
        ("\r\r\n", &[0, 1, 3]),
        ("\n\r", &[0, 1, 2]),
        ("", &[0]),
        ("\u{1F600}\nx", &[0, 3]),
        ("x\n", &[0, 2]),
        ("a\u{85}b", &[0]),
        ("\u{2028}\u{2029}\r\n\n", &[0, 1, 2, 4, 5]),
    ];
    for (s, want) in rows {
        assert_eq!(line_starts(&scalars(s)), want.to_vec(), "{:?}", s);
    }
}

#[test]
fn k01_to_k07_compare_starts() {
    assert_eq!(compare_starts(&[0, 2], &[0, 2]), None);
    assert_eq!(compare_starts(&[0, 2, 5], &[0, 2]), Some(2));
    assert_eq!(compare_starts(&[0, 2], &[0, 3]), Some(1));
    assert_eq!(compare_starts(&[0], &[]), Some(0));
    assert_eq!(compare_starts(&[], &[]), None);
    assert_eq!(compare_starts(&[1], &[0, 1]), Some(0));
    assert_eq!(compare_starts(&[0, 2], &[0, 2, 5]), Some(2));
}

#[test]
fn b01_to_b14_byte_offset() {
    let t = scalars("a\u{1F600}b");
    assert_eq!(byte_offset(&t, 0), Ok(0));
    assert_eq!(byte_offset(&t, 1), Ok(1));
    assert_eq!(byte_offset(&t, 2), Err(NoByteOffset::InsideCharacter));
    assert_eq!(byte_offset(&t, 3), Ok(5));
    assert_eq!(byte_offset(&t, 4), Ok(6));
    assert_eq!(byte_offset(&t, 5), Err(NoByteOffset::PastEnd));
    assert_eq!(byte_offset(&[], 0), Ok(0));
    assert_eq!(byte_offset(&[], 1), Err(NoByteOffset::PastEnd));
    let u = scalars("\u{e9}\u{20AC}");
    assert_eq!(byte_offset(&u, 1), Ok(2));
    assert_eq!(byte_offset(&u, 2), Ok(5));
    assert_eq!(byte_offset(&u, 3), Err(NoByteOffset::PastEnd));
    let v = scalars("\u{1F600}");
    assert_eq!(byte_offset(&v, 1), Err(NoByteOffset::InsideCharacter));
    assert_eq!(byte_offset(&v, 2), Ok(4));
    assert_eq!(byte_offset(&v, 3), Err(NoByteOffset::PastEnd));
}
