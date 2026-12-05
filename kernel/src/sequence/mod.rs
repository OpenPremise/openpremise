//! The reader of a snapshot written as a sequence of parts: `read` opens the names part-000000.json on in order (a
//! name is made from its number, never found by listing the folder), reads no part whose own name is a link, holds
//! one part's bytes at a time and reads at most one byte past the cap of one part, and gives one document: the
//! sequence held whole, or the first answer the checks meet, in the order `part` runs them. Every answer is a
//! document; the only stop is a name of the sequence that cannot be examined (any error but no such file), opened or
//! read. The caps and the pins are values of the files handed in, never figures of this code.

use crate::base64;
use crate::json::{self, ParseError, Value};
use crate::sha256;
use std::fs::File;
use std::io::{ErrorKind, Read};
use std::os::unix::fs::MetadataExt;
use std::path::Path;

/// The part's constant.
const PART_SCHEMA: &str = "assure.ts-snapshot-part/v1";
/// The snapshot's constant, which part 0's head must name (the reader's own, never a value handed in).
const SNAPSHOT_SCHEMA: &str = "assure.ts-snapshot/v1";
/// The document's constant.
const DOCUMENT_SCHEMA: &str = "assure-core.kernel.sequence/v1";
const CAPS_SCHEMA: &str = "assure-core.vocab.caps/v1";
const PINS_SCHEMA: &str = "assure-core.vocab.pins/v1";

const CAP_PART_BYTES: &str = "sequence.part_bytes";
const CAP_PARTS: &str = "sequence.parts";
const CAP_LISTING_ENTRIES: &str = "sequence.listing_entries";

const PIN_COMPILER_RELEASE: &str = "sequence.compiler_release";
const PIN_COMPILER_MAIN_FILE: &str = "sequence.compiler_main_file_sha256";
const PIN_RUNTIME_RELEASE: &str = "sequence.runtime_release";

/// The three caps of the caps file, each a positive integer.
pub struct Caps {
    part_bytes: u64,
    parts: u64,
    listing_entries: u64,
}

/// The three pins of the pins file, each a JSON value as `json::ordered` writes it.
pub struct Pins {
    compiler_release: Vec<u8>,
    compiler_main_file_sha256: Vec<u8>,
    runtime_release: Vec<u8>,
}

/// The one answer of a document that does not hold the sequence.
struct Answer {
    word: &'static str,
    id: Option<&'static str>,
    part: Option<u64>,
    place: Option<u64>,
    reader_word: Option<&'static str>,
}

fn answer(word: &'static str, part: u64) -> Answer {
    Answer { word, id: None, part: Some(part), place: None, reader_word: None }
}

fn at_entry(word: &'static str, part: u64, place: u64) -> Answer {
    Answer { word, id: None, part: Some(part), place: Some(place), reader_word: None }
}

fn cap_met(id: &'static str, part: u64, place: Option<u64>) -> Answer {
    Answer { word: "cap_met", id: Some(id), part: Some(part), place, reader_word: None }
}

/// One entry of the listing, as data.
struct Entry {
    path: Vec<u8>,
    sha256: Option<String>,
    size: Option<u64>,
    record_part: Option<u64>,
    reason: Option<String>,
}

/// What the walk keeps between parts, and nothing else.
struct Walk {
    part_0_sha256: Option<String>,
    previous_sha256: Option<String>,
    last_read_sha256: Option<String>,
    parts_read: u64,
    most_bytes: u64,
    listing_parts: u64,
    counts: Option<(u64, u64, u64)>,
    entries: Vec<Entry>,
    final_part: Option<u64>,
}

/// What a part's walk gives: go on to the next part, the sequence held, an answer, or the stop for part K.
enum Step {
    Next,
    Held,
    Answer(Answer),
    Stop(u64),
}

/// The caps of a caps file's bytes, or None where the file is not of the caps form with each of the three cap ids
/// once and a positive integer value (caps of other ids are passed over).
pub fn caps(bytes: &[u8]) -> Option<Caps> {
    let doc = json::parse_unique(bytes).ok()?;
    if doc.get("schema").and_then(Value::as_str) != Some(CAPS_SCHEMA) {
        return None;
    }
    let list = match doc.get("caps") {
        Some(Value::Arr(a)) => a,
        _ => return None,
    };
    let mut part_bytes = None;
    let mut parts = None;
    let mut listing_entries = None;
    for cap in list {
        let id = cap.get("id").and_then(Value::as_str)?;
        let slot = match id {
            CAP_PART_BYTES => &mut part_bytes,
            CAP_PARTS => &mut parts,
            CAP_LISTING_ENTRIES => &mut listing_entries,
            _ => continue,
        };
        if slot.is_some() {
            return None;
        }
        cap.get("unit").and_then(Value::as_str)?;
        let value = cap.get("value").and_then(uint)?;
        if value == 0 {
            return None;
        }
        *slot = Some(value);
    }
    Some(Caps { part_bytes: part_bytes?, parts: parts?, listing_entries: listing_entries? })
}

/// The pins of a pins file's bytes, or None where the file is not of the pins form with each of the three pin ids
/// once (pins of other ids are passed over).
pub fn pins(bytes: &[u8]) -> Option<Pins> {
    let doc = json::parse_unique(bytes).ok()?;
    if doc.get("schema").and_then(Value::as_str) != Some(PINS_SCHEMA) {
        return None;
    }
    let list = match doc.get("pins") {
        Some(Value::Arr(a)) => a,
        _ => return None,
    };
    let mut compiler_release = None;
    let mut compiler_main_file_sha256 = None;
    let mut runtime_release = None;
    for pin in list {
        let id = pin.get("id").and_then(Value::as_str)?;
        let slot = match id {
            PIN_COMPILER_RELEASE => &mut compiler_release,
            PIN_COMPILER_MAIN_FILE => &mut compiler_main_file_sha256,
            PIN_RUNTIME_RELEASE => &mut runtime_release,
            _ => continue,
        };
        if slot.is_some() {
            return None;
        }
        pin.get("unit").and_then(Value::as_str)?;
        *slot = Some(json::ordered(pin.get("value")?));
    }
    Some(Pins {
        compiler_release: compiler_release?,
        compiler_main_file_sha256: compiler_main_file_sha256?,
        runtime_release: runtime_release?,
    })
}

/// The document for the folder `dir`, or the stop's reason (`part K cannot be opened or read`). It never lists `dir`.
pub fn read(dir: &Path, caps: &Caps, pins: &Pins, caps_sha256: &str, pins_sha256: &str) -> Result<Vec<u8>, String> {
    let mut w = Walk {
        part_0_sha256: None,
        previous_sha256: None,
        last_read_sha256: None,
        parts_read: 0,
        most_bytes: 0,
        listing_parts: 0,
        counts: None,
        entries: Vec::new(),
        final_part: None,
    };
    let mut k: u64 = 0;
    let outcome = loop {
        match part(dir, k, caps, pins, &mut w) {
            Step::Next => {}
            Step::Held => break None,
            Step::Answer(a) => break Some(a),
            Step::Stop(n) => return Err(format!("part {n} cannot be opened or read")),
        }
        k = match k.checked_add(1) {
            Some(n) => n,
            None => break Some(cap_met(CAP_PARTS, k, None)),
        };
    };
    Ok(document(&w, outcome, caps_sha256, pins_sha256))
}

fn name(dir: &Path, k: u64) -> std::path::PathBuf {
    dir.join(format!("part-{k:06}.json"))
}

/// One part: checks 1 to 27 in turn.
fn part(dir: &Path, k: u64, caps: &Caps, pins: &Pins, w: &mut Walk) -> Step {
    // check 1: below the cap of parts, before opening
    if k >= caps.parts {
        return Step::Answer(cap_met(CAP_PARTS, k, None));
    }
    // check 2: the closed pair (no such file: the answer; any other error: the stop), no link, the file looked at
    let path = name(dir, k);
    let look = match std::fs::symlink_metadata(&path) {
        Ok(m) => m,
        Err(e) if e.kind() == ErrorKind::NotFound => return Step::Answer(answer("part_missing", k)),
        Err(_) => return Step::Stop(k),
    };
    if look.file_type().is_symlink() {
        return Step::Answer(answer("part_not_regular_file", k));
    }
    if !look.file_type().is_file() {
        return Step::Stop(k);
    }
    let file = match File::open(&path) {
        Ok(f) => f,
        Err(e) if e.kind() == ErrorKind::NotFound => return Step::Answer(answer("part_missing", k)),
        Err(_) => return Step::Stop(k),
    };
    let opened = match file.metadata() {
        Ok(m) => m,
        Err(_) => return Step::Stop(k),
    };
    if !opened.file_type().is_file() || opened.dev() != look.dev() || opened.ino() != look.ino() {
        return Step::Answer(answer("part_not_regular_file", k));
    }
    // check 3: at most the cap of bytes, reading at most one byte past it
    let limit = match caps.part_bytes.checked_add(1) {
        Some(n) => n,
        None => caps.part_bytes,
    };
    let mut bytes = Vec::new();
    if file.take(limit).read_to_end(&mut bytes).is_err() {
        return Step::Stop(k);
    }
    let read = match u64::try_from(bytes.len()) {
        Ok(n) => n,
        Err(_) => return Step::Stop(k),
    };
    w.most_bytes = w.most_bytes.max(read);
    if read > caps.part_bytes {
        return Step::Answer(cap_met(CAP_PART_BYTES, k, None));
    }
    // check 4: the bytes hashed; the part read whole
    let digest = sha256::hex(&bytes);
    w.parts_read = w.parts_read.saturating_add(1);
    w.last_read_sha256 = Some(digest.clone());
    if k == 0 {
        w.part_0_sha256 = Some(digest.clone());
    }
    // check 5: the frame
    let parsed = json::parse_unique(&bytes);
    drop(bytes);
    let value = match parsed {
        Ok(v) => v,
        Err(e) => {
            return Step::Answer(Answer {
                word: "part_not_json_text",
                id: None,
                part: Some(k),
                place: None,
                reader_word: Some(reader_word(e)),
            });
        }
    };
    let m = match &value {
        Value::Obj(m) => m,
        _ => return Step::Answer(answer("member_missing", k)),
    };
    match head_of_part(m, k, w) {
        Ok(last) => {
            w.previous_sha256 = Some(digest);
            let step = match w.final_part {
                None => listing_part(m, k, last, caps, pins, w),
                Some(f) => records_part(m, k, last, f, w),
            };
            match step {
                Step::Held => after_last(dir, k),
                other => other,
            }
        }
        Err(a) => Step::Answer(a),
    }
}

/// Checks 6 to 10: the part's own five members. Gives the part's `last`.
fn head_of_part(m: &[(String, Value)], k: u64, w: &Walk) -> Result<bool, Answer> {
    // check 6
    let schema = match json::get(m, "schema") {
        Some(s) => s,
        None => return Err(answer("member_missing", k)),
    };
    if schema.as_str() != Some(PART_SCHEMA) {
        return Err(answer("schema_not_part_constant", k));
    }
    // check 7
    let number = match json::get(m, "part") {
        Some(Value::Int(s)) => s,
        _ => return Err(answer("member_missing", k)),
    };
    let last = match json::get(m, "last") {
        Some(Value::Bool(b)) => *b,
        _ => return Err(answer("member_missing", k)),
    };
    let previous = match json::get(m, "previous_sha256").map(null_or_hex) {
        Some(Some(p)) => p,
        _ => return Err(answer("member_missing", k)),
    };
    let first = match json::get(m, "part_0_sha256").map(null_or_hex) {
        Some(Some(p)) => p,
        _ => return Err(answer("member_missing", k)),
    };
    // check 8
    if number.parse::<u64>().ok() != Some(k) {
        return Err(answer("part_number_not_name_place", k));
    }
    // check 9
    if k == 0 {
        if previous.is_some() {
            return Err(answer("previous_on_part_0", k));
        }
    } else if previous != w.previous_sha256.as_deref() {
        return Err(answer("chain_broken", k));
    }
    // check 10
    if k == 0 {
        if first.is_some() {
            return Err(answer("part_0_digest_differs", k));
        }
    } else if first != w.part_0_sha256.as_deref() {
        return Err(answer("part_0_digest_differs", k));
    }
    Ok(last)
}

/// Checks 11 to 22: a listing part.
fn listing_part(m: &[(String, Value)], k: u64, last: bool, caps: &Caps, pins: &Pins, w: &mut Walk) -> Step {
    // check 11
    if json::get(m, "records").is_some() {
        return Step::Answer(answer("member_of_other_kind", k));
    }
    if k > 0 && (json::get(m, "head").is_some() || json::get(m, "counts").is_some()) {
        return Step::Answer(answer("head_or_counts_not_on_part_0", k));
    }
    let named = |key: &str| part_head_member(key) || key == "listing" || key == "listing_more" || (k == 0 && (key == "head" || key == "counts"));
    if m.iter().any(|(key, _)| !named(key)) {
        return Step::Answer(answer("member_not_in_form", k));
    }
    let wanted: &[&str] = if k == 0 { &["head", "counts", "listing", "listing_more"] } else { &["listing", "listing_more"] };
    if wanted.iter().any(|key| json::get(m, key).is_none()) {
        return Step::Answer(answer("member_missing", k));
    }
    let more = match json::get(m, "listing_more") {
        Some(Value::Bool(b)) => *b,
        _ => return Step::Answer(answer("member_missing", k)),
    };
    // check 12
    if last && more {
        return Step::Answer(answer("listing_more_on_final_part", k));
    }
    // check 13
    if k == 0 {
        match head_of_snapshot(m, pins) {
            Ok(c) => w.counts = Some(c),
            Err(a) => return Step::Answer(a),
        }
    }
    // check 14
    let listing = match json::get(m, "listing") {
        Some(Value::Arr(a)) => a,
        _ => return Step::Answer(answer("member_missing", k)),
    };
    if listing.is_empty() && !(k == 0 && !more) {
        return Step::Answer(answer("piece_empty", k));
    }
    // checks 15 to 20, for each entry in turn
    for (i, item) in listing.iter().enumerate() {
        let place = match u64::try_from(w.entries.len()) {
            Ok(p) => p,
            Err(_) => return Step::Answer(cap_met(CAP_LISTING_ENTRIES, k, None)),
        };
        match entry(item, k, place, i == 0, caps, w) {
            Ok(e) => w.entries.push(e),
            Err(a) => return Step::Answer(a),
        }
    }
    w.listing_parts = w.listing_parts.saturating_add(1);
    if more {
        return Step::Next;
    }
    // check 21: the listing ends here
    let entries = count(w.entries.len());
    let records = count(w.entries.iter().filter(|e| e.record_part.is_some()).count());
    let reasons = count(w.entries.iter().filter(|e| e.reason.is_some()).count());
    if w.counts != Some((entries, records, reasons)) {
        return Step::Answer(answer("counts_differ", 0));
    }
    // check 22: the final part
    let final_part = match w.entries.iter().filter_map(|e| e.record_part).max() {
        Some(r) => w.listing_parts.saturating_add(r),
        None => k,
    };
    w.final_part = Some(final_part);
    if last && final_part != k {
        return Step::Answer(answer("last_not_where_listing_ends", k));
    }
    if final_part == k && !last {
        return Step::Answer(answer("last_mark_missing", k));
    }
    if last { Step::Held } else { Step::Next }
}

/// Check 13: part 0's head and counts. Gives the three counts.
fn head_of_snapshot(m: &[(String, Value)], pins: &Pins) -> Result<(u64, u64, u64), Answer> {
    let head = json::get(m, "head");
    let lists: [(Option<&Value>, &[&str]); 5] = [
        (
            head,
            &[
                "schema",
                "compiler",
                "runtime",
                "language_version",
                "documentation_comment_mode",
                "program_options",
                "module_detection_options",
                "walk",
                "bounds",
            ],
        ),
        (head.and_then(|h| h.get("compiler")), &["release", "main_file_sha256"]),
        (head.and_then(|h| h.get("runtime")), &["release", "start_arguments"]),
        (head.and_then(|h| h.get("bounds")), &["path_bytes", "file_bytes", "part_bytes"]),
        (json::get(m, "counts"), &["entries", "records", "reasons"]),
    ];
    for (value, names) in lists {
        if let Some(word) = closed(value, names) {
            return Err(answer(word, 0));
        }
    }
    let field = |outer: &str, inner: &str| head.and_then(|h| h.get(outer)).and_then(|v| v.get(inner));
    if head.and_then(|h| h.get("schema")).and_then(Value::as_str) != Some(SNAPSHOT_SCHEMA) {
        return Err(answer("head_schema_not_snapshot_constant", 0));
    }
    let checks = [
        (PIN_COMPILER_RELEASE, &pins.compiler_release, field("compiler", "release")),
        (PIN_COMPILER_MAIN_FILE, &pins.compiler_main_file_sha256, field("compiler", "main_file_sha256")),
        (PIN_RUNTIME_RELEASE, &pins.runtime_release, field("runtime", "release")),
    ];
    for (id, pinned, given) in checks {
        if given.map(json::ordered).as_ref() != Some(pinned) {
            return Err(Answer { word: "pin_differs", id: Some(id), part: Some(0), place: None, reader_word: None });
        }
    }
    // the three bounds non-negative integers, the walk a string
    let bounds = ["path_bytes", "file_bytes", "part_bytes"];
    if !bounds.into_iter().all(|key| field("bounds", key).and_then(uint).is_some()) {
        return Err(answer("member_missing", 0));
    }
    if head.and_then(|h| h.get("walk")).and_then(Value::as_str).is_none() {
        return Err(answer("member_missing", 0));
    }
    let counts = json::get(m, "counts");
    let number = |key: &str| counts.and_then(|c| c.get(key)).and_then(uint);
    match (number("entries"), number("records"), number("reasons")) {
        (Some(e), Some(r), Some(n)) => Ok((e, r, n)),
        _ => Err(answer("member_missing", 0)),
    }
}

/// A closed member list: a member it does not name first, then a named member missing (a value not an object has
/// every member missing).
fn closed(value: Option<&Value>, names: &[&str]) -> Option<&'static str> {
    let m = match value {
        Some(Value::Obj(m)) => m,
        _ => return Some("member_missing"),
    };
    if m.iter().any(|(key, _)| !names.contains(&key.as_str())) {
        return Some("member_not_in_form");
    }
    if names.iter().any(|key| json::get(m, key).is_none()) {
        return Some("member_missing");
    }
    None
}

/// Checks 15 to 20 for one entry at `place` of the whole listing.
fn entry(item: &Value, k: u64, place: u64, first_of_piece: bool, caps: &Caps, w: &Walk) -> Result<Entry, Answer> {
    let fail = |word: &'static str| at_entry(word, k, place);
    // check 15
    if place >= caps.listing_entries {
        return Err(cap_met(CAP_LISTING_ENTRIES, k, Some(place)));
    }
    // check 16
    let m = match item {
        Value::Obj(m) => m,
        _ => return Err(fail("member_missing")),
    };
    let record_part = json::get(m, "record_part");
    let reason = json::get(m, "reason");
    match (record_part, reason) {
        (Some(_), Some(_)) => return Err(fail("entry_record_and_reason")),
        (None, None) => return Err(fail("entry_neither_record_nor_reason")),
        _ => {}
    }
    // check 17
    let reason = match reason {
        None => None,
        Some(r) => match r.as_str() {
            Some(s) if is_reason(s) => Some(s),
            _ => return Err(fail("member_missing")),
        },
    };
    let names: &[&str] = match reason {
        None => &["path_base64", "kind", "size", "sha256", "record_part"],
        Some("over_part_bound") => &["path_base64", "kind", "size", "sha256", "reason"],
        Some("unreadable") => &["path_base64", "kind", "size", "reason", "step"],
        Some(_) => &["path_base64", "kind", "size", "reason"],
    };
    if let Some(word) = closed(Some(item), names) {
        return Err(fail(word));
    }
    // check 18
    let mut at_stat = false;
    if reason == Some("unreadable") {
        match json::get(m, "step").and_then(Value::as_str) {
            Some("stat") => at_stat = true,
            Some("open") | Some("read") => {}
            _ => return Err(fail("member_missing")),
        }
    }
    // the kind taken: null at the step stat; any of the three at the step open or read; other under
    // not_regular_file; regular or executable beside a record part and under every other reason
    let kind = json::get(m, "kind");
    let kind_taken = match reason {
        Some("unreadable") if at_stat => matches!(kind, Some(Value::Null)),
        Some("unreadable") => {
            matches!(kind, Some(Value::Str(s)) if s == "regular" || s == "executable" || s == "other")
        }
        Some("not_regular_file") => matches!(kind, Some(Value::Str(s)) if s == "other"),
        _ => matches!(kind, Some(Value::Str(s)) if s == "regular" || s == "executable"),
    };
    if !kind_taken {
        return Err(fail("member_missing"));
    }
    // the size taken: null at the step stat; a non-negative integer otherwise
    let size = match json::get(m, "size") {
        Some(Value::Null) if at_stat => None,
        Some(v) if !at_stat => match uint(v) {
            Some(n) => Some(n),
            None => return Err(fail("member_missing")),
        },
        _ => return Err(fail("member_missing")),
    };
    let record_part = match record_part {
        None => None,
        Some(v) => match uint(v) {
            Some(n) => Some(n),
            None => return Err(fail("member_missing")),
        },
    };
    let sha256 = match json::get(m, "sha256") {
        None => None,
        Some(v) => match v.as_str() {
            Some(s) if is_hex64(s) => Some(s.to_string()),
            _ => return Err(fail("member_missing")),
        },
    };
    let text = match json::get(m, "path_base64").and_then(Value::as_str) {
        Some(t) => t,
        None => return Err(fail("member_missing")),
    };
    // check 19
    let path = match base64::decode(text) {
        Some(p) => p,
        None => return Err(fail("bytes_text_not_decoded")),
    };
    // the decoded path holds at least one byte
    if path.is_empty() {
        return Err(fail("member_missing"));
    }
    // check 20
    if let Some(before) = w.entries.last() {
        let (twice, below) = if first_of_piece {
            ("path_in_two_pieces", "piece_not_above_piece_before")
        } else {
            ("path_given_twice", "paths_out_of_order")
        };
        if path == before.path {
            return Err(fail(twice));
        }
        if path < before.path {
            return Err(fail(below));
        }
    }
    Ok(Entry { path, sha256, size, record_part, reason: reason.map(str::to_string) })
}

/// Checks 23 to 26: a records part, the final part being `final_part`.
fn records_part(m: &[(String, Value)], k: u64, last: bool, final_part: u64, w: &Walk) -> Step {
    // check 23
    if json::get(m, "listing").is_some() {
        return Step::Answer(answer("listing_part_after_records_part", k));
    }
    if json::get(m, "listing_more").is_some() {
        return Step::Answer(answer("member_of_other_kind", k));
    }
    if json::get(m, "head").is_some() || json::get(m, "counts").is_some() {
        return Step::Answer(answer("head_or_counts_not_on_part_0", k));
    }
    if m.iter().any(|(key, _)| !(part_head_member(key) || key == "records")) {
        return Step::Answer(answer("member_not_in_form", k));
    }
    let records = match json::get(m, "records") {
        Some(Value::Arr(a)) => a,
        _ => return Step::Answer(answer("member_missing", k)),
    };
    // check 24
    if last && k != final_part {
        return Step::Answer(answer("last_not_where_listing_ends", k));
    }
    if k == final_part && !last {
        return Step::Answer(answer("last_mark_missing", k));
    }
    // check 25: the records the listing gives this part, in listing order
    let given = k.checked_sub(w.listing_parts);
    let mut held = records.iter();
    let mut named: u64 = 0;
    for (p, e) in w.entries.iter().enumerate() {
        if given.is_none() || e.record_part != given {
            continue;
        }
        let place = count(p);
        named = named.saturating_add(1);
        let rec = match held.next() {
            Some(r) => r,
            None => return Step::Answer(at_entry("record_not_in_named_part", k, place)),
        };
        if let Some(a) = record(rec, e, k, place) {
            return Step::Answer(a);
        }
    }
    // check 26
    if held.next().is_some() {
        return Step::Answer(answer("record_not_given_to_part", k));
    }
    if named == 0 {
        return Step::Answer(answer("records_part_empty", k));
    }
    if last { Step::Held } else { Step::Next }
}

/// Check 25 for one record against its entry.
fn record(rec: &Value, e: &Entry, k: u64, place: u64) -> Option<Answer> {
    let fail = |word: &'static str| Some(at_entry(word, k, place));
    if let Some(word) = closed(Some(rec), &["path_base64", "sha256", "bytes_base64", "parse_records", "parse_gaps"]) {
        return fail(word);
    }
    let path_text = rec.get("path_base64").and_then(Value::as_str);
    let sha = rec.get("sha256").and_then(Value::as_str);
    let bytes_text = rec.get("bytes_base64").and_then(Value::as_str);
    let arrays = matches!(rec.get("parse_records"), Some(Value::Arr(_))) && matches!(rec.get("parse_gaps"), Some(Value::Arr(_)));
    let (path_text, sha, bytes_text) = match (path_text, sha, bytes_text, arrays) {
        (Some(p), Some(s), Some(b), true) => (p, s, b),
        _ => return fail("member_missing"),
    };
    let path = match base64::decode(path_text) {
        Some(p) => p,
        None => return fail("bytes_text_not_decoded"),
    };
    if path != e.path {
        return fail("record_not_in_named_part");
    }
    if Some(sha) != e.sha256.as_deref() {
        return fail("record_bytes_differ");
    }
    let bytes = match base64::decode(bytes_text) {
        Some(b) => b,
        None => return fail("bytes_text_not_decoded"),
    };
    if Some(sha256::hex(&bytes)) != e.sha256 || u64::try_from(bytes.len()).ok() != e.size {
        return fail("record_bytes_differ");
    }
    None
}

/// Check 27: the part marked last held every check; the name after it is looked at, never opened.
fn after_last(dir: &Path, k: u64) -> Step {
    let next = match k.checked_add(1) {
        Some(n) => n,
        None => return Step::Held,
    };
    match std::fs::symlink_metadata(name(dir, next)) {
        Err(e) if e.kind() == ErrorKind::NotFound => Step::Held,
        Err(_) => Step::Stop(next),
        Ok(_) => Step::Answer(answer("name_after_last", next)),
    }
}

/// The document: its thirteen keys in order, then one line feed.
fn document(w: &Walk, outcome: Option<Answer>, caps_sha256: &str, pins_sha256: &str) -> Vec<u8> {
    let text = |s: &Option<String>| match s {
        Some(h) => Value::Str(h.clone()),
        None => Value::Null,
    };
    let int = |n: u64| Value::Int(n.to_string());
    let held = outcome.is_none();
    let (sequence, counts, reasons, answer) = match outcome {
        None => {
            let counts = match w.counts {
                Some((e, r, n)) => Value::Obj(vec![
                    ("entries".to_string(), int(e)),
                    ("records".to_string(), int(r)),
                    ("reasons".to_string(), int(n)),
                ]),
                None => Value::Null,
            };
            let reasons = w
                .entries
                .iter()
                .enumerate()
                .filter_map(|(p, e)| {
                    e.reason.as_ref().map(|r| {
                        Value::Obj(vec![("place".to_string(), int(count(p))), ("reason".to_string(), Value::Str(r.clone()))])
                    })
                })
                .collect();
            (text(&w.last_read_sha256), counts, Value::Arr(reasons), Value::Null)
        }
        Some(a) => {
            let word = |s: Option<&str>| s.map_or(Value::Null, |t| Value::Str(t.to_string()));
            let answer = Value::Obj(vec![
                ("word".to_string(), Value::Str(a.word.to_string())),
                ("id".to_string(), word(a.id)),
                ("part".to_string(), a.part.map_or(Value::Null, int)),
                ("place".to_string(), a.place.map_or(Value::Null, int)),
                ("reader_word".to_string(), word(a.reader_word)),
            ]);
            (Value::Null, Value::Null, Value::Null, answer)
        }
    };
    let doc = Value::Obj(vec![
        ("held".to_string(), Value::Bool(held)),
        ("schema".to_string(), Value::Str(DOCUMENT_SCHEMA.to_string())),
        ("answer_words_are_ours".to_string(), Value::Bool(true)),
        ("sequence_sha256".to_string(), sequence),
        ("part_0_sha256".to_string(), text(&w.part_0_sha256)),
        ("last_part_read_sha256".to_string(), text(&w.last_read_sha256)),
        ("parts_read".to_string(), int(w.parts_read)),
        ("most_bytes_read_of_one_part".to_string(), int(w.most_bytes)),
        ("caps_sha256".to_string(), Value::Str(caps_sha256.to_string())),
        ("pins_sha256".to_string(), Value::Str(pins_sha256.to_string())),
        ("counts".to_string(), counts),
        ("reasons".to_string(), reasons),
        ("answer".to_string(), answer),
    ]);
    let mut out = json::ordered(&doc);
    out.push(b'\n');
    out
}

/// The kernel JSON reader's own word for its refusal.
fn reader_word(e: ParseError) -> &'static str {
    match e {
        ParseError::NotUtf8 => "NotUtf8",
        ParseError::Syntax => "Syntax",
        ParseError::Float => "Float",
        ParseError::Surrogate => "Surrogate",
        ParseError::Depth => "Depth",
        ParseError::DuplicateKey => "DuplicateKey",
        ParseError::IntDigits => "IntDigits",
    }
}

/// The five members every part holds.
fn part_head_member(key: &str) -> bool {
    matches!(key, "schema" | "part" | "previous_sha256" | "last" | "part_0_sha256")
}

/// The five reasons an entry may carry in place of a record.
fn is_reason(s: &str) -> bool {
    matches!(s, "over_part_bound" | "not_regular_file" | "outside_list" | "over_file_bound" | "unreadable")
}

fn is_hex64(s: &str) -> bool {
    s.len() == 64 && s.bytes().all(|b| b.is_ascii_digit() || (b'a'..=b'f').contains(&b))
}

/// Null, or 64 lowercase hex: Some(None) for null, Some(Some(hex)) for hex, None for any other value.
fn null_or_hex(v: &Value) -> Option<Option<&str>> {
    match v {
        Value::Null => Some(None),
        Value::Str(s) if is_hex64(s) => Some(Some(s.as_str())),
        _ => None,
    }
}

/// A non-negative integer that fits u64.
fn uint(v: &Value) -> Option<u64> {
    match v {
        Value::Int(s) => s.parse::<u64>().ok(),
        _ => None,
    }
}

/// A count as u64 (a count past u64 is held at its greatest value, which no count of the caps reaches).
fn count(n: usize) -> u64 {
    match u64::try_from(n) {
        Ok(c) => c,
        Err(_) => u64::MAX,
    }
}
