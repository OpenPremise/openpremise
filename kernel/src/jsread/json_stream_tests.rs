//! The streaming parse held equal to the kernel's strict reader: over every text the group's rows hold (each row's
//! document line by line, the document whole, and every other text of its fixture) and over a set built to the
//! parser's edges, the value and the refusal's reason `json::parse_unique` gives are the ones `json_stream` gives, by
//! three roads: its `parse_unique`, a value built a member at a time through `Cursor::object` and `Cursor::array`,
//! and `Cursor::skip`. A difference is red.

use super::json_stream::{self, Cursor};
use crate::json::{self, ParseError, Value};
use std::path::PathBuf;

/// A value built through the cursor's container drivers a member at a time, every scalar by `value`; a key twice
/// keeps the parser's refusal (the cursor refuses it).
fn walked(c: &mut Cursor, depth: usize) -> Result<Value, ParseError> {
    match c.peek() {
        Some(b'{') => {
            let mut m: Vec<(String, Value)> = Vec::new();
            c.object(depth, &mut |k, c| {
                let v = walked(c, depth + 1)?;
                m.push((k.to_string(), v));
                Ok(())
            })?;
            Ok(Value::Obj(m))
        }
        Some(b'[') => {
            let mut a = Vec::new();
            c.array(depth, &mut |_, c| {
                a.push(walked(c, depth + 1)?);
                Ok(())
            })?;
            Ok(Value::Arr(a))
        }
        _ => c.value(depth),
    }
}

fn by_walk(t: &[u8]) -> Result<Value, ParseError> {
    let mut c = Cursor::unique(t)?;
    let v = walked(&mut c, 0)?;
    c.end()?;
    Ok(v)
}

fn by_skip(t: &[u8]) -> Result<(), ParseError> {
    let mut c = Cursor::unique(t)?;
    c.skip(0)?;
    c.end()
}

/// The read of one road as text: the value's whole form (members in their order) or the refusal's reason.
fn shown(r: &Result<Value, ParseError>) -> String {
    match r {
        Ok(v) => format!("value {v:?}"),
        Err(e) => format!("refused: {}", e.reason()),
    }
}

/// One text held equal by the three roads; the parser's own read is returned.
fn hold(what: &str, t: &[u8]) -> Result<Value, ParseError> {
    let want = json::parse_unique(t);
    let w = shown(&want);
    assert_eq!(w, shown(&json_stream::parse_unique(t)), "{what}: json_stream::parse_unique differs");
    assert_eq!(w, shown(&by_walk(t)), "{what}: the cursor's walk differs");
    let skipped = match by_skip(t) {
        Ok(()) => "read".to_string(),
        Err(e) => format!("refused: {}", e.reason()),
    };
    let w_skip = match &want {
        Ok(_) => "read".to_string(),
        Err(e) => format!("refused: {}", e.reason()),
    };
    assert_eq!(w_skip, skipped, "{what}: the cursor's skip differs");
    want
}

fn group() -> PathBuf {
    PathBuf::from(std::env::var_os("CARGO_MANIFEST_DIR").expect("CARGO_MANIFEST_DIR is not set; run the tests under cargo"))
        .join("..")
        .join("ci")
        .join("spec")
        .join("kernel_js_read")
}

/// Every text a fixture value holds: each string member's text under `overlay` and each `aux` text.
fn fixture_texts(v: &Value, out: &mut Vec<String>) {
    match v {
        Value::Str(s) => out.push(s.clone()),
        Value::Arr(a) => a.iter().for_each(|x| fixture_texts(x, out)),
        Value::Obj(m) => m.iter().for_each(|(_, x)| fixture_texts(x, out)),
        _ => {}
    }
}

#[test]
fn j01_every_text_the_rows_hold_reads_the_same_by_both_parsers() {
    let raw = std::fs::read(group().join("ROWS.json")).expect("the group's rows read");
    let Value::Arr(rows) = json::parse(&raw).expect("the group's rows are JSON") else {
        panic!("the group's rows are a list");
    };
    let (mut texts, mut read, mut refused) = (0usize, 0usize, 0usize);
    for r in &rows {
        let id = r.get("id").and_then(Value::as_str).expect("a row id").to_string();
        let mut all = Vec::new();
        for member in ["overlay", "aux"] {
            if let Some(v) = r.get("fixture").and_then(|f| f.get(member)) {
                fixture_texts(v, &mut all);
            }
        }
        for (k, t) in all.iter().enumerate() {
            let mut pieces: Vec<&[u8]> = vec![t.as_bytes()];
            pieces.extend(t.as_bytes().split(|&c| c == b'\n'));
            for (i, p) in pieces.iter().enumerate() {
                texts += 1;
                match hold(&format!("{id} text {k} piece {i}"), p) {
                    Ok(_) => read += 1,
                    Err(_) => refused += 1,
                }
            }
        }
    }
    assert!(read > 0 && refused > 0);
    println!("j01: {} rows, {texts} texts ({read} read, {refused} refused) read the same by both parsers", rows.len());
}

fn nested(open: &str, close: &str, n: usize, inner: &str) -> Vec<u8> {
    format!("{}{inner}{}", open.repeat(n), close.repeat(n)).into_bytes()
}

/// The set built to the parser's edges, each case with the read it must give (a value, or the refusal's reason).
fn edges() -> Vec<(String, Vec<u8>, &'static str)> {
    let mut e: Vec<(String, Vec<u8>, &'static str)> = Vec::new();
    let mut add = |name: &str, t: Vec<u8>, want: &'static str| e.push((name.to_string(), t, want));
    let n = json_stream::NESTING;
    // depth at the bound and one past it
    add("arrays at the bound", nested("[", "]", n, ""), "value");
    add("arrays one past the bound", nested("[", "]", n + 1, ""), "nested too deep");
    add("objects at the bound", nested("{\"a\":", "}", n - 1, "{}"), "value");
    add("objects one past the bound", nested("{\"a\":", "}", n, "{}"), "nested too deep");
    add("a scalar inside the bound", nested("[", "]", n, "1"), "value");
    add("mixed one past the bound", nested("[{\"k\":", "}]", n / 2, "[]"), "nested too deep");
    add("mixed at the bound", nested("[{\"k\":", "}]", n / 2, "1"), "value");
    // a number of the most digits and one more, either sign
    let d = json_stream::MAX_INT_DIGITS;
    add("most digits", format!("1{}", "0".repeat(d - 1)).into_bytes(), "value");
    add("one digit more", format!("1{}", "0".repeat(d)).into_bytes(), "an integer of more than 4300 digits");
    add("most digits, negative", format!("-9{}", "9".repeat(d - 1)).into_bytes(), "value");
    add("one more, negative", format!("-9{}", "9".repeat(d)).into_bytes(), "an integer of more than 4300 digits");
    add("most digits in a list", format!("[1,{}]", "7".repeat(d)).into_bytes(), "value");
    add("one more in an object", format!("{{\"n\":{}}}", "7".repeat(d + 1)).into_bytes(), "an integer of more than 4300 digits");
    add("a leading zero", b"01".to_vec(), "not valid JSON");
    add("minus zero", b"-0".to_vec(), "value");
    add("a lone minus", b"-".to_vec(), "not valid JSON");
    add("a fraction", b"[1.5]".to_vec(), "a JSON number with a fraction or an exponent (a float)");
    add("an exponent", b"1e3".to_vec(), "a JSON number with a fraction or an exponent (a float)");
    add("NaN", b"NaN".to_vec(), "a JSON number with a fraction or an exponent (a float)");
    add("Infinity", b"Infinity".to_vec(), "a JSON number with a fraction or an exponent (a float)");
    add("minus Infinity", b"-Infinity".to_vec(), "a JSON number with a fraction or an exponent (a float)");
    // each backslash sequence of a string, and the ones the grammar has not
    for (name, seq) in [
        ("quote", "\\\""),
        ("backslash", "\\\\"),
        ("solidus", "\\/"),
        ("backspace", "\\b"),
        ("form feed", "\\f"),
        ("line feed", "\\n"),
        ("return", "\\r"),
        ("tab", "\\t"),
        ("u ascii", "\\u0041"),
        ("u latin", "\\u00e9"),
        ("u upper hex", "\\u00C9"),
        ("u null", "\\u0000"),
        ("u bmp", "\\u20ac"),
        ("u pair", "\\ud83d\\ude00"),
        ("u pair upper", "\\uD83D\\uDE00"),
    ] {
        add(&format!("escape {name}"), format!("[\"a{seq}b\"]").into_bytes(), "value");
    }
    for (name, seq) in [("x", "\\x41"), ("a", "\\a"), ("capital U", "\\U0041"), ("short u", "\\u12"), ("bad hex", "\\uZZZZ"), ("at end", "\\")] {
        add(&format!("escape {name}"), format!("\"a{seq}").into_bytes(), "not valid JSON");
        add(&format!("escape {name}, closed"), format!("\"a{seq}\"").into_bytes(), "not valid JSON");
    }
    // a lone surrogate, high and low, at the end and before other text
    for (name, seq) in [
        ("high alone", "\\ud800"),
        ("low alone", "\\udc00"),
        ("high then text", "\\ud800x"),
        ("high then a letter escape", "\\ud800\\u0041"),
        ("high then high", "\\ud800\\ud800"),
        ("low then high", "\\udfff\\ud800"),
    ] {
        add(&format!("surrogate {name}"), format!("\"{seq}\"").into_bytes(), "a lone surrogate escape");
    }
    add("surrogate high then another escape", b"\"\\ud800\\n\"".to_vec(), "a lone surrogate escape");
    // a duplicate key, at the top, deep, and as a key's twin in two objects (not a duplicate)
    add("a key twice", b"{\"a\":1,\"a\":2}".to_vec(), "an object with a duplicate key");
    add("a key twice, deep", b"[{\"x\":{\"a\":[],\"b\":0,\"a\":{}}}]".to_vec(), "an object with a duplicate key");
    add("a key twice, escaped", b"{\"a\":1,\"\\u0061\":2}".to_vec(), "an object with a duplicate key");
    add("a key in two objects", b"[{\"a\":1},{\"a\":2}]".to_vec(), "value");
    add("a key twice before a bad byte", b"{\"a\":1,\"a\":01}".to_vec(), "an object with a duplicate key");
    // bytes after the value
    add("a letter after", b"1 x".to_vec(), "not valid JSON");
    add("two objects", b"{} {}".to_vec(), "not valid JSON");
    add("a close too many", b"[]]".to_vec(), "not valid JSON");
    add("a comma after", b"{\"a\":1},".to_vec(), "not valid JSON");
    add("white space after", b"[1] \t\r\n".to_vec(), "value");
    add("a nul after", b"null\0".to_vec(), "not valid JSON");
    // the rest of the grammar's refusals
    add("empty", b"".to_vec(), "not valid JSON");
    add("white space only", b"  ".to_vec(), "not valid JSON");
    add("not UTF-8", b"\"\xff\"".to_vec(), "not UTF-8");
    add("a raw control byte", b"\"a\x01b\"".to_vec(), "not valid JSON");
    add("a raw line feed", b"\"a\nb\"".to_vec(), "not valid JSON");
    add("unclosed string", b"\"abc".to_vec(), "not valid JSON");
    add("unclosed array", b"[1,2".to_vec(), "not valid JSON");
    add("unclosed object", b"{\"a\":1".to_vec(), "not valid JSON");
    add("a trailing comma", b"[1,]".to_vec(), "not valid JSON");
    add("a key not a string", b"{1:2}".to_vec(), "not valid JSON");
    add("no colon", b"{\"a\" 1}".to_vec(), "not valid JSON");
    add("true", b"true".to_vec(), "value");
    add("false in a list", b"[false,null,true]".to_vec(), "value");
    add("tru", b"tru".to_vec(), "not valid JSON");
    add("an empty object and list", b"{\"\":[],\"o\":{}}".to_vec(), "value");
    add("non-ascii text", "{\"\u{e9}\":\"\u{1f600}\"}".as_bytes().to_vec(), "value");
    e
}

#[test]
fn j02_the_parsers_edges_read_the_same_by_both_parsers() {
    let cases = edges();
    for (name, t, want) in &cases {
        let got = hold(name, t);
        let said = match &got {
            Ok(_) => "value",
            Err(e) => e.reason(),
        };
        assert_eq!(*want, said, "{name}: the parser itself reads it otherwise than the case says");
    }
    // the bounds the reader stands under: json.rs's own
    assert_eq!(json_stream::NESTING, 256);
    assert_eq!(json_stream::MAX_INT_DIGITS, 4300);
    println!("j02: {} edge cases read the same by both parsers, each as the case says", cases.len());
}
