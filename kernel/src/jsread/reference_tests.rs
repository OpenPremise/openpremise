//! The load's reference test: a NAMED load (`UNDER_TEST`) and the reference load (`REFERENCE`) each run over every
//! row's document of ci/spec/kernel_js_read and over single-edit copies of the control row's document (each line
//! dropped, doubled and swapped with the next; each byte value the document holds changed once at its first place,
//! and each byte value of each line after the head once in that line),
//! each copy as edited and with its trailer summed again over the edited lines so the edit reaches the checks after
//! the trailer. Each document's READING is taken on the computed road, as the word takes it with no `--goals`: the
//! goal function computed from the computed pinned folder's data files, the reading in form 0 carrying its `goals`
//! member. The two readings are compared member for member (the goals member and each of its members, every path and
//! answer, every case argument) and then byte for byte. Here both names are the load that stands; a load that
//! replaces it is named in `UNDER_TEST` and held to the same readings.

use super::goal::{self, GoalOutcome};
use super::listing;
use super::load::{self, Bounds, Input, Loaded, Pinned, Trees};
use super::word;
use crate::json::{self, Value};
use crate::sha256;
use std::io::Read;
use std::path::PathBuf;

/// The source a load reads a document from: a reader over the test's bytes, which serves as the open file does
/// (read from its start, and sought back to it for a second pass).
type Source<'a> = std::io::Cursor<&'a [u8]>;

/// A load AS THE COMPUTED ROAD CALLS IT: a document source, the pinned copy, the tables and the bounds, to the computed
/// road's reading bytes (form 0 with its `goals` member). The seam is the reading: what a load holds on the way (the
/// whole document, a node table) is the load's own.
type LoadFn = fn(&mut Source, &Pinned, &goal::Tables, Bounds) -> Vec<u8>;

/// The reference: the load that stands, kept whole in the test build, with the goal function over its kept node
/// tables, as the word took it.
const REFERENCE: LoadFn = standing_road;

/// The load under test: the load by lines end to end, as the word takes it (two passes over one open source, the
/// finders per record, the goal function over the facts).
const UNDER_TEST: LoadFn = lines_road;

/// The standing road: the whole document read from the source, `load_with_trees`, `goal::computed` over the trees.
fn standing_road(src: &mut Source, pinned: &Pinned, t: &goal::Tables, bounds: Bounds) -> Vec<u8> {
    let mut doc = Vec::new();
    src.read_to_end(&mut doc).expect("the source reads");
    let (loaded, trees) = load::load_with_trees(&doc, pinned, bounds);
    let mut member = listing::GoalsMember::new(t.files.clone());
    let reading = match loaded {
        Loaded::Stop(s) => listing::Reading::Stop(s),
        Loaded::Input(i) => {
            let empty = Trees { names: load::Names { member_names: vec![], extra_keys: vec![] }, first: vec![] };
            let (decided, m) = goal::computed(&i, trees.as_ref().unwrap_or(&empty), t);
            member = m;
            let goal = |_: &Input, p: &[u8]| match decided.iter().find(|(q, _)| q == p) {
                Some((_, GoalOutcome::Case(c))) => Some(c.clone()),
                _ => None,
            };
            listing::reading(&goal, &i)
        }
    };
    listing::form0_with(&reading, Some(&member))
}

/// The road by lines: `load::load_lines` over the source, `word::computed_bytes` over its facts.
fn lines_road(src: &mut Source, pinned: &Pinned, t: &goal::Tables, bounds: Bounds) -> Vec<u8> {
    let (loaded, facts) = load::load_lines(src, pinned, Some(t), bounds).expect("the source reads");
    word::computed_bytes(loaded, &facts, t)
}

fn root() -> PathBuf {
    PathBuf::from(std::env::var_os("CARGO_MANIFEST_DIR").expect("CARGO_MANIFEST_DIR is not set; run the tests under cargo"))
        .join("..")
}

fn group() -> PathBuf {
    root().join("ci").join("spec").join("kernel_js_read")
}

/// The computed pinned folder: its pinned copy and the tables its manifest holds.
fn computed_pinned() -> (Pinned, goal::Tables) {
    let dir = group().join("BASES").join("js-computed-pinned").join("pinned");
    let pinned = load::read_pinned(&dir).expect("the computed pinned folder reads");
    let tables = goal::read_tables(&dir, &pinned).expect("the computed pinned folder's tables read");
    (pinned, tables)
}

/// The reading on the computed road by the given load, over a source of the document's bytes.
fn computed_reading(f: LoadFn, doc: &[u8], pinned: &Pinned, t: &goal::Tables, bounds: Bounds) -> Vec<u8> {
    f(&mut std::io::Cursor::new(doc), pinned, t, bounds)
}

/// The first member at which two values differ, by its path from the reading's top, or none.
fn first_difference(a: &Value, b: &Value, at: &str) -> Option<String> {
    match (a, b) {
        (Value::Null, Value::Null) => None,
        (Value::Bool(x), Value::Bool(y)) if x == y => None,
        (Value::Int(x), Value::Int(y)) if x == y => None,
        (Value::Str(x), Value::Str(y)) if x == y => None,
        (Value::Arr(x), Value::Arr(y)) => {
            if x.len() != y.len() {
                return Some(format!("{at} (lengths {} and {})", x.len(), y.len()));
            }
            x.iter().zip(y).enumerate().find_map(|(i, (p, q))| first_difference(p, q, &format!("{at}[{i}]")))
        }
        (Value::Obj(x), Value::Obj(y)) => {
            let names = |m: &[(String, Value)]| m.iter().map(|(k, _)| k.clone()).collect::<Vec<_>>();
            if names(x) != names(y) {
                return Some(format!("{at} (members {:?} and {:?})", names(x), names(y)));
            }
            x.iter().zip(y).find_map(|((k, p), (_, q))| first_difference(p, q, &format!("{at}.{k}")))
        }
        _ => Some(at.to_string()),
    }
}

/// Both loads' readings of one document, held equal member for member and then byte for byte.
fn hold_equal(what: &str, doc: &[u8], pinned: &Pinned, t: &goal::Tables, bounds: Bounds) {
    let want = computed_reading(REFERENCE, doc, pinned, t, bounds);
    let got = computed_reading(UNDER_TEST, doc, pinned, t, bounds);
    let a = json::parse(&want).expect("the reference reading is JSON");
    let b = json::parse(&got).expect("the reading under test is JSON");
    assert!(a.get("goals").is_some(), "{what}: the reference reading carries no goals member");
    if let Some(d) = first_difference(&a, &b, "reading") {
        panic!("{what}: the readings differ at {d}");
    }
    assert_eq!(sha256::hex(&want), sha256::hex(&got), "{what}: the readings differ in their bytes");
}

/// A whole number of a bounds file's member.
fn bound(m: &[(String, Value)], name: &str) -> usize {
    match json::get(m, name) {
        Some(Value::Int(s)) => s.parse().expect("a bound within the word"),
        _ => panic!("a bounds file without {name}"),
    }
}

/// A row's bounds, from its aux bounds.json text.
fn row_bounds(row: &Value) -> Bounds {
    let text = row.get("fixture").and_then(|f| f.get("aux")).and_then(|a| a.get("bounds.json")).and_then(|b| b.get("text"));
    let text = text.and_then(Value::as_str).expect("every row holds its bounds file's text");
    let Value::Obj(m) = json::parse(text.as_bytes()).expect("a bounds file is JSON") else {
        panic!("a bounds file is an object");
    };
    Bounds {
        path_bytes: bound(&m, "pathBytes"),
        file_bytes: bound(&m, "fileBytes"),
        tree_depth: bound(&m, "treeDepth"),
        json_depth: bound(&m, "jsonDepth"),
        file_count: bound(&m, "fileCount"),
        total_bytes: bound(&m, "totalBytes"),
    }
}

/// The group's rows: each id, its document and its bounds.
fn rows() -> Vec<(String, Vec<u8>, Bounds)> {
    let raw = std::fs::read(group().join("ROWS.json")).expect("the group's rows read");
    let Value::Arr(rows) = json::parse(&raw).expect("the group's rows are JSON") else {
        panic!("the group's rows are a list");
    };
    let mut out = Vec::new();
    for r in &rows {
        let id = r.get("id").and_then(Value::as_str).expect("a row id").to_string();
        let doc = r.get("fixture").and_then(|f| f.get("overlay")).and_then(|o| o.get("snapshot.jsonl"));
        let doc = doc.and_then(Value::as_str).unwrap_or_else(|| panic!("{id}: no document"));
        out.push((id, doc.as_bytes().to_vec(), row_bounds(r)));
    }
    out
}

/// The document's lines before the trailer and the trailer summed again over them.
fn framed(lines: &[&[u8]]) -> Vec<u8> {
    let mut before = Vec::new();
    for l in lines {
        before.extend_from_slice(l);
        before.push(b'\n');
    }
    let mut out = before.clone();
    out.extend_from_slice(format!("{{\"sha256\":\"{}\"}}\n", sha256::hex(&before)).as_bytes());
    out
}

/// The single-edit copies of a document, each named: every line dropped, doubled and swapped with the next, and every
/// byte value the document holds changed once at its first place (to the next value), each as edited and, for an edit
/// before the trailer, with the trailer summed again; and every byte value of each line after the head changed once
/// at its first place in that line.
fn single_edits(doc: &[u8]) -> Vec<(String, Vec<u8>)> {
    let all: Vec<&[u8]> = doc.strip_suffix(b"\n").expect("the control ends in a line feed").split(|&c| c == b'\n').collect();
    let body = &all[..all.len() - 1];
    let mut out = Vec::new();
    let joined = |ls: &[&[u8]]| {
        let mut v = Vec::new();
        for l in ls {
            v.extend_from_slice(l);
            v.push(b'\n');
        }
        v
    };
    for i in 0..all.len() {
        let mut d: Vec<&[u8]> = all.clone();
        d.remove(i);
        out.push((format!("line {i} dropped"), joined(&d)));
        let mut d: Vec<&[u8]> = all.clone();
        d.insert(i, all[i]);
        out.push((format!("line {i} doubled"), joined(&d)));
        if i + 1 < all.len() {
            let mut d: Vec<&[u8]> = all.clone();
            d.swap(i, i + 1);
            out.push((format!("lines {i} and {} swapped", i + 1), joined(&d)));
        }
    }
    for i in 0..body.len() {
        let mut d: Vec<&[u8]> = body.to_vec();
        d.remove(i);
        out.push((format!("line {i} dropped, summed again"), framed(&d)));
        let mut d: Vec<&[u8]> = body.to_vec();
        d.insert(i, body[i]);
        out.push((format!("line {i} doubled, summed again"), framed(&d)));
        if i + 1 < body.len() {
            let mut d: Vec<&[u8]> = body.to_vec();
            d.swap(i, i + 1);
            out.push((format!("lines {i} and {} swapped, summed again", i + 1), framed(&d)));
        }
    }
    let body_bytes = joined(body);
    for v in 0..=255u8 {
        if let Some(at) = doc.iter().position(|&c| c == v) {
            let mut d = doc.to_vec();
            d[at] = v.wrapping_add(1);
            out.push((format!("byte {v} changed at {at}"), d));
            if at < body_bytes.len() {
                let mut b = body_bytes.clone();
                b[at] = v.wrapping_add(1);
                let ls: Vec<&[u8]> = b.strip_suffix(b"\n").unwrap_or(&b).split(|&c| c == b'\n').collect();
                out.push((format!("byte {v} changed at {at}, summed again"), framed(&ls)));
            }
        }
    }
    // and inside each line after the head (the entries and the names line), each byte value the line holds changed
    // once at its first place in that line, the trailer summed again, so the edit reaches the entries' checks
    for i in 1..body.len() {
        for v in 0..=255u8 {
            if let Some(at) = body[i].iter().position(|&c| c == v) {
                let mut line = body[i].to_vec();
                line[at] = v.wrapping_add(1);
                let mut d: Vec<&[u8]> = body.to_vec();
                d[i] = &line;
                out.push((format!("line {i}: byte {v} changed at {at}, summed again"), framed(&d)));
            }
        }
    }
    out
}

#[test]
fn r01_every_row_reads_the_reference_reading() {
    let (pinned, tables) = computed_pinned();
    let rows = rows();
    assert!(rows.len() >= 448, "the group holds {} rows", rows.len());
    for (id, doc, bounds) in &rows {
        hold_equal(id, doc, &pinned, &tables, *bounds);
    }
    println!("r01: {} rows' documents read the same by both loads on the computed road", rows.len());
}

#[test]
fn r02_every_single_edit_of_the_control_reads_the_reference_reading() {
    let (pinned, tables) = computed_pinned();
    let rows = rows();
    let (_, control, bounds) = rows.iter().find(|(id, _, _)| id == "kernel_js_read/lines-control").expect("the control row");
    let edits = single_edits(control);
    let mut stops = 0;
    let mut readings: Vec<String> = Vec::new();
    for (what, doc) in &edits {
        hold_equal(what, doc, &pinned, &tables, *bounds);
        let r = computed_reading(REFERENCE, doc, &pinned, &tables, *bounds);
        stops += usize::from(json::parse(&r).ok().and_then(|v| v.get("reading").and_then(Value::as_str).map(|s| s == "stop")) == Some(true));
        let h = sha256::hex(&r);
        if !readings.contains(&h) {
            readings.push(h);
        }
    }
    // the edits reach past the trailer: not every copy is a stop, and the copies read more than two readings
    assert!(edits.len() > 200, "{} single edits", edits.len());
    assert!(stops < edits.len(), "every single edit stopped");
    assert!(readings.len() > 3, "the single edits read {} readings", readings.len());
    println!("r02: {} single edits of the control ({stops} of them stops, {} readings) read the same by both loads", edits.len(), readings.len());
}

/// THE SECOND CONTROL, the frozen program's document of an upload whose source files hold finder facts: a module
/// form (an import and an export in `c.js`, an `.mjs` file), an Annex B lexeme (`<!--` in `a.js`), a hook mention
/// (`node:module` in a test file no other file loads, passed over) and string-literal loads across several files;
/// and every `.js` file of TWO records (its script record written whole, its module record cut against it), since
/// the finders read the first record alone.
const CONTROL_FINDERS: &[u8] = include_bytes!("reference_control_finders.jsonl");

#[test]
fn r03_the_finders_control_and_its_single_edits_read_the_reference_reading() {
    let (pinned, tables) = computed_pinned();
    let rows = rows();
    let (_, _, bounds) = rows.iter().find(|(id, _, _)| id == "kernel_js_read/lines-control").expect("the control row");
    let control = computed_reading(REFERENCE, CONTROL_FINDERS, &pinned, &tables, *bounds);
    let v = json::parse(&control).expect("the reading is JSON");
    assert_eq!(v.get("reading").and_then(Value::as_str), Some("paths"), "the second control reads its paths");
    let goals = v.get("goals").expect("the goals member");
    assert_eq!(goals.get("hooks_passed_over").map(json::canonical), Some(b"1".to_vec()), "the test file's mention is passed over");
    hold_equal("the second control", CONTROL_FINDERS, &pinned, &tables, *bounds);
    let edits = single_edits(CONTROL_FINDERS);
    let mut stops = 0;
    let mut readings: Vec<String> = Vec::new();
    for (what, doc) in &edits {
        hold_equal(what, doc, &pinned, &tables, *bounds);
        let r = computed_reading(REFERENCE, doc, &pinned, &tables, *bounds);
        stops += usize::from(json::parse(&r).ok().and_then(|v| v.get("reading").and_then(Value::as_str).map(|s| s == "stop")) == Some(true));
        let h = sha256::hex(&r);
        if !readings.contains(&h) {
            readings.push(h);
        }
    }
    assert!(edits.len() > 200, "{} single edits", edits.len());
    assert!(stops < edits.len(), "every single edit stopped");
    assert!(readings.len() > 3, "the single edits read {} readings", readings.len());
    println!("r03: {} single edits of the second control ({stops} of them stops, {} readings) read the same by both loads", edits.len(), readings.len());
}

/// Both passes read one source; a source that gives other bytes the second time (here one byte of an entry
/// changed, the length kept) reads frameUnreadable, whatever the second bytes would read alone.
#[test]
fn r04_a_source_changed_between_the_passes_reads_frame_unreadable() {
    let (pinned, tables) = computed_pinned();
    let frame = load::pass_one(&mut std::io::Cursor::new(CONTROL_FINDERS), &pinned).expect("reads").expect("the frame holds");
    let same = load::pass_two(&mut std::io::Cursor::new(CONTROL_FINDERS), &pinned, Some(&tables), &frame).expect("reads");
    assert!(same.is_ok(), "the same bytes the second time read the entries");
    // a.js's size 55 read as 56 the second time: only the second read sees it
    let other: Vec<u8> = String::from_utf8(CONTROL_FINDERS.to_vec()).expect("text").replacen("\"size\":55,", "\"size\":56,", 1).into_bytes();
    assert_ne!(other, CONTROL_FINDERS);
    assert_eq!(other.len(), CONTROL_FINDERS.len());
    let changed = load::pass_two(&mut std::io::Cursor::new(&other[..]), &pinned, Some(&tables), &frame).expect("reads");
    assert!(matches!(changed, Err(load::Stop::FrameUnreadable)), "a second read of other bytes is frameUnreadable");
    // and a byte changed that leaves the line of its form (a.js's blob, one hex digit) is caught by the sum alone
    let at = CONTROL_FINDERS.windows(6).position(|w| w == b"9b7e2f").expect("a.js's blob");
    let mut quiet = CONTROL_FINDERS.to_vec();
    quiet[at] = b'8';
    let quiet_read = load::pass_two(&mut std::io::Cursor::new(&quiet[..]), &pinned, Some(&tables), &frame).expect("reads");
    assert!(matches!(quiet_read, Err(load::Stop::FrameUnreadable)), "a quiet change between the passes is frameUnreadable");
}
