//! The maker `pinned_package`: at most one fact of `pysyn.pinned_package` a package, the release the check's own files
//! PIN EXACTLY for it. Its identity `package` is the package's name in the package index's normal form (ASCII letters
//! lowered, every run of `-`, `_` and `.` written as one `-`); its values are `release`, the pinned version text for
//! text, and `locator`, the file and line the pin stands at, `<path>:<line>`. It judges no release.
//!
//! THE KIND'S OWN SENTENCE (the kinds file's form gives a kind no member for one, so it stands here): the fact holds
//! what the check's own files PIN, not what is installed and not what ran; one fact a package and never two; no fact
//! is no word: a row reads a release only from a fact, and the day a row needs the absence said, a gap construct
//! lands with that unit.
//!
//! A GAP OF THE INPUT'S EXTENT (outcome.rs, its head). This maker reads no file's tree and no fact of another maker:
//! its facts are made from the declaration, the bytes of the files its items name and the handed record alone, and
//! stand under such a gap. So it calls neither `outcome::input_gap` nor `links::input_derived`.
//!
//! THE FIRST READING, the declaration's library items. The declaration's made form (`PyInput.declaration_made`, the
//! bytes the entry's declaration step gave back; for the three identity-form stacks the handed bytes after one
//! leading mark), by
//! the tree's refusing parse (`json::parse_unique`); where that parse gives no object the step STOPS (the entry holds
//! the same bytes to be one object by the same reader, so no declaration raises it); its top-level member `libraries`
//! where it is a list (absent, or no list: no item, and no stop). An item is
//! read where it is an object of exactly the members `name`, `version` and `lock_locator`, each a text, and its name
//! is of the index's form (ASCII letters, digits, `-`, `_`, `.`, beginning and ending with a letter or a digit). The
//! locator is `<path>:<line>`, split at its last colon: the line ASCII digits with no leading zero, the path relative,
//! no part of it empty, `.` or `..`, and no backslash in it. The file is the source row of the second stage's load at
//! that path (`PyInput.loaded.sources`, which keeps every file of the input folder that is not over the load's bound,
//! with its bytes); its bytes strict UTF-8 with no byte order mark; its lines ended by a line feed, one carriage
//! return before it dropped. A line is trimmed: a comment taken off (a `#` at the line's start or after a blank, to
//! the end), blanks at both ends taken off, and one backslash at the end with the blanks before it taken off. An
//! EXACT PIN LINE so trimmed is NAME, optional blanks, `==`, optional blanks, VERSION and nothing else; VERSION a
//! letter or a digit followed by letters, digits, `.`, `+`, `!`, `_`, `-` (so no `*`). A package has a pin where
//! exactly one item has its normal name, that item's line is an exact pin line, the line's name has the same normal
//! name, and no other line of the same file is a requirement of that package (a trimmed line that begins with a name
//! of that normal form followed by its end, a blank, or one of `=<>!~[;@`). Where the item's `version` equals the
//! line's version text for text, the release is that version text and the locator is the item's `lock_locator` text for
//! text. Where the item's `version` differs from the line's version text, no `pysyn.pinned_package` fact is written
//! (and no handed record overrides that disagreement), and one `syn.gap` of construct
//! `pysyn.pinned_package_version_disagrees` (extent `input`, withholding `pysyn.pinned_package`, naming the package,
//! lock file path, line, declared version, lock version and locator) is written. No other file is opened.
//!
//! THE SECOND READING, the record of package versions handed BESIDE the input's folder (`PyInput.record`; no file of
//! the folder is opened for it). By the tree's refusing parse, one JSON object: bytes that do not parse, a key written
//! twice or a value that is no object give no pin from it, and no stop. A member is a pin where its key equals its own
//! normal form and its value is an object of exactly `version` and `source`, each a text, the version a digit
//! followed by at most 63 of letters, digits, `.`, `+`, `!`, `-`, and the source of the locator's form: the release
//! its version, the locator its source. Any other member (a range, an unread entry, another form) is no pin.
//!
//! BOTH, for one package: the same release text from both, one fact with the declaration's item's locator; two
//! different release texts, no fact; a pin from one and none from the other, that pin. A fact whose name, release or
//! locator is longer than the evaluator's bound on a text (`STRING_MAX_BYTES`; the first pass would refuse it) is not
//! written: a line's version and an item's locator or a record's source can be that long, a record's version cannot.
//! Where it writes nothing, nothing means no fact, no word and no gap. Facts are written in the order of the
//! packages' normal names.
//!
//! It reads the checked vocabulary list and the input as handed, and nothing else: no step's facts, no other file, no
//! table, no clock. It holds no state between calls, gives no fact an id and writes no gap. Its closed list of stops,
//! each a fault of ours that cannot be: its kind not declared with the operands this code writes, in this order; the
//! driver handing it another stage's input; its own parse of the declaration's made form giving no object.

use std::collections::{BTreeMap, BTreeSet};

use super::modules::{self, Draft, STRING_CAP};
use crate::eval::kinds::KindList;
use crate::eval::values::STRING_MAX_BYTES;
use crate::json::{self, Value};
use crate::trunk::step::{Handed, Input, Made, Optional, PyInput, Returned, Status, Stop};

/// The kind made, with its operands in the declared order.
const KIND: &str = "pysyn.pinned_package";
const OPERANDS: [&str; 3] = ["package", "release", "locator"];
/// The gap kind, construct, and extent written when a declaration item's version differs from its lock line.
const GAP: &str = "syn.gap";
const DISAGREES: &str = "pysyn.pinned_package_version_disagrees";
const EXTENT: &str = "input";

/// The kind's declaration held to what this code writes: the three operands in order.
fn held(kinds: &KindList) -> Result<(), Stop> {
    let decl = kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == KIND).ok_or(Stop)?;
    if !decl.operands.iter().map(|o| o.name.as_str()).eq(OPERANDS.iter().copied()) {
        return Err(Stop);
    }
    Ok(())
}

fn alnum(b: u8) -> bool {
    b.is_ascii_alphanumeric()
}

fn name_byte(b: u8) -> bool {
    alnum(b) || b == b'-' || b == b'_' || b == b'.'
}

/// A name of the index's form: ASCII letters, digits, `-`, `_`, `.`, beginning and ending with a letter or a digit.
fn name_form(s: &str) -> bool {
    let b = s.as_bytes();
    !b.is_empty() && alnum(b[0]) && alnum(b[b.len() - 1]) && b.iter().all(|&c| name_byte(c))
}

/// The name's normal form, where it is of the form: letters lowered, every run of `-`, `_`, `.` one `-`. The import
/// target's maker asks it of a top-level module name, to hold that name to the declaration's library items.
pub(crate) fn normal(s: &str) -> Option<String> {
    if !name_form(s) {
        return None;
    }
    let mut out = String::with_capacity(s.len());
    let mut run = false;
    for c in s.bytes() {
        if alnum(c) {
            out.push(c.to_ascii_lowercase() as char);
            run = false;
        } else if !run {
            out.push('-');
            run = true;
        }
    }
    Some(out)
}

/// A locator `<path>:<line>`, split at its last colon: the path and the line number.
fn locator(text: &str) -> Option<(&str, u64)> {
    if text.contains('\\') {
        return None;
    }
    let (path, num) = text.rsplit_once(':')?;
    let nb = num.as_bytes();
    if nb.is_empty() || nb[0] == b'0' || !nb.iter().all(u8::is_ascii_digit) {
        return None;
    }
    if path.is_empty() || path.split('/').any(|p| p.is_empty() || p == "." || p == "..") {
        return None;
    }
    // a line number too long for the count is past any file's last line
    Some((path, num.parse::<u64>().unwrap_or(u64::MAX)))
}

/// A file's lines: strict UTF-8 with no byte order mark; ended by a line feed, one carriage return before it dropped.
fn lines_of(data: &[u8]) -> Option<Vec<&str>> {
    if data.starts_with(b"\xef\xbb\xbf") {
        return None;
    }
    let text = std::str::from_utf8(data).ok()?;
    let mut out: Vec<&str> = text.split('\n').collect();
    if out.last() == Some(&"") {
        out.pop();
    }
    Some(out.into_iter().map(|l| l.strip_suffix('\r').unwrap_or(l)).collect())
}

fn blank(c: u8) -> bool {
    c == b' ' || c == b'\t'
}

/// A line trimmed: its comment off, blanks at both ends off, one backslash at the end with the blanks before it off.
fn trimmed(line: &str) -> &str {
    let b = line.as_bytes();
    let cut = (0..b.len()).find(|&i| b[i] == b'#' && (i == 0 || blank(b[i - 1]))).unwrap_or(b.len());
    let t = line[..cut].trim_matches(|c| c == ' ' || c == '\t');
    match t.strip_suffix('\\') {
        Some(r) => r.trim_end_matches(|c| c == ' ' || c == '\t'),
        None => t,
    }
}

/// A line's version: a letter or a digit followed by letters, digits, `.`, `+`, `!`, `_`, `-`.
fn version_form(s: &str) -> bool {
    let b = s.as_bytes();
    !b.is_empty() && alnum(b[0]) && b.iter().all(|&c| alnum(c) || matches!(c, b'.' | b'+' | b'!' | b'_' | b'-'))
}

/// An exact pin line, trimmed: NAME, optional blanks, `==`, optional blanks, VERSION and nothing else.
fn exact_pin(t: &str) -> Option<(&str, &str)> {
    let (left, right) = t.split_once("==")?;
    let name = left.trim_end_matches(|c| c == ' ' || c == '\t');
    let version = right.trim_start_matches(|c| c == ' ' || c == '\t');
    (name_form(name) && version_form(version)).then_some((name, version))
}

/// The name a trimmed line begins with, where it is followed by its end, a blank, or one of `=<>!~[;@`.
fn head_name(t: &str) -> Option<&str> {
    let b = t.as_bytes();
    let end = b.iter().position(|&c| !name_byte(c)).unwrap_or(b.len());
    let follows = end == b.len() || matches!(b[end], b' ' | b'\t' | b'=' | b'<' | b'>' | b'!' | b'~' | b'[' | b';' | b'@');
    (follows && name_form(&t[..end])).then_some(&t[..end])
}

/// A declaration item whose stated `version` differs from the exact pin at its `lock_locator`.
struct Disagreement {
    package: String,
    declared: String,
    lock: String,
    path: String,
    line: u64,
    locator: String,
}

/// The first reading: each package with an agreeing pin, its release and the item's locator, plus any
/// declaration-vs-lock version disagreements (which withhold the pin and emit a gap); the stop where the declaration's
/// made form is no object.
fn from_declaration(p: &PyInput) -> Result<(BTreeMap<String, (String, String)>, Vec<Disagreement>), Stop> {
    let mut got = BTreeMap::new();
    let mut disagreements = Vec::new();
    let Ok(Value::Obj(members)) = json::parse_unique(&p.declaration_made) else { return Err(Stop) };
    let Some(Value::Arr(libs)) = json::get(&members, "libraries") else { return Ok((got, disagreements)) };
    let mut items: Vec<(String, &str, &str)> = Vec::new();
    for it in libs {
        let Value::Obj(m) = it else { continue };
        let mut keys: Vec<&str> = m.iter().map(|(k, _)| k.as_str()).collect();
        keys.sort_unstable();
        if keys != ["lock_locator", "name", "version"] {
            continue;
        }
        let (Some(Value::Str(name)), Some(Value::Str(declared)), Some(Value::Str(loc))) =
            (json::get(m, "name"), json::get(m, "version"), json::get(m, "lock_locator"))
        else {
            continue;
        };
        if let Some(n) = normal(name) {
            items.push((n, declared.as_str(), loc.as_str()));
        }
    }
    for (n, declared, loc) in &items {
        if items.iter().filter(|(o, _, _)| o == n).count() != 1 {
            continue;
        }
        let Some((path, num)) = locator(loc) else { continue };
        let Some(row) = p.loaded.sources.rows.iter().find(|r| r.path == path) else { continue };
        let Some(bytes) = &row.bytes else { continue };
        let Some(lines) = lines_of(bytes) else { continue };
        if num == 0 || num > lines.len() as u64 {
            continue;
        }
        let at = (num - 1) as usize;
        let Some((name, version)) = exact_pin(trimmed(lines[at])) else { continue };
        if normal(name).as_deref() != Some(n.as_str()) {
            continue;
        }
        let other = lines
            .iter()
            .enumerate()
            .any(|(i, l)| i != at && head_name(trimmed(l)).and_then(normal).as_deref() == Some(n.as_str()));
        if other {
            continue;
        }
        if *declared != version {
            disagreements.push(Disagreement {
                package: n.clone(),
                declared: (*declared).to_string(),
                lock: version.to_string(),
                path: path.to_string(),
                line: num,
                locator: (*loc).to_string(),
            });
            continue;
        }
        got.insert(n.clone(), (version.to_string(), (*loc).to_string()));
    }
    disagreements.sort_by(|a, b| a.package.cmp(&b.package));
    Ok((got, disagreements))
}

/// A record's version: a digit followed by at most 63 of letters, digits, `.`, `+`, `!`, `-`.
fn record_version_form(s: &str) -> bool {
    let b = s.as_bytes();
    !b.is_empty()
        && b.len() <= 64
        && b[0].is_ascii_digit()
        && b.iter().all(|&c| alnum(c) || matches!(c, b'.' | b'+' | b'!' | b'-'))
}

/// The second reading: each member of the handed record that is a pin, its version and its source.
fn from_record(p: &PyInput) -> BTreeMap<String, (String, String)> {
    let mut got = BTreeMap::new();
    let Optional::Handed(bytes) = &p.record else { return got };
    let Ok(Value::Obj(members)) = json::parse_unique(bytes) else { return got };
    for (k, v) in &members {
        if normal(k).as_deref() != Some(k.as_str()) {
            continue;
        }
        let Value::Obj(m) = v else { continue };
        let mut keys: Vec<&str> = m.iter().map(|(k, _)| k.as_str()).collect();
        keys.sort_unstable();
        if keys != ["source", "version"] {
            continue;
        }
        let (Some(Value::Str(version)), Some(Value::Str(source))) = (json::get(m, "version"), json::get(m, "source"))
        else {
            continue;
        };
        if record_version_form(version) && locator(source).is_some() {
            got.insert(k.clone(), (version.clone(), source.clone()));
        }
    }
    got
}

/// Build one `syn.gap` draft recording a declared-vs-lock release disagreement for a package.
fn disagreement_gap(d: &Disagreement) -> Draft {
    let field = String::from_utf8(json::canonical(&Value::Obj(vec![
        ("declared".to_string(), Value::Str(d.declared.clone())),
        ("lock".to_string(), Value::Str(d.lock.clone())),
        ("locator".to_string(), Value::Str(d.locator.clone())),
    ]))).unwrap_or_default();
    let over = d.path.len() > STRING_MAX_BYTES
        || d.package.len() > STRING_MAX_BYTES
        || field.len() > STRING_MAX_BYTES;
    let path = if d.path.len() <= STRING_MAX_BYTES { Value::Str(d.path.clone()) } else { Value::Null };
    let name = if d.package.len() <= STRING_MAX_BYTES { Value::Str(d.package.clone()) } else { Value::Null };
    let (withholds_field, cap, reason) = if over {
        (Value::Null, Value::Str(STRING_CAP.to_string()), "bound_exhausted")
    } else {
        (Value::Str(field), Value::Null, "ambiguous")
    };
    Draft {
        kind: GAP,
        status: Status::Known,
        values: vec![
            ("path", path.clone()),
            ("node", Value::Null),
            ("line", Value::Int(d.line.to_string())),
            ("col", Value::Null),
            ("end_line", Value::Null),
            ("end_col", Value::Null),
            ("construct", Value::Str(DISAGREES.to_string())),
            ("withholds_kind", Value::Str(KIND.to_string())),
            ("extent", Value::Str(EXTENT.to_string())),
            ("withholds_path", path),
            ("withholds_scope", Value::Null),
            ("origin_scope", Value::Null),
            ("withholds_name", name),
            ("withholds_fact", Value::Null),
            ("withholds_field", withholds_field),
            ("cap", cap),
            ("met_by_kind", Value::Null),
            ("met_by", Value::Null),
            ("gap_reason", Value::Str(reason.to_string())),
            ("language", Value::Str("python".to_string())),
        ],
    }
}

/// The step.
pub fn make(given: &Handed) -> Returned {
    let Input::Py(p) = given.input else { return Err(Stop) };
    held(given.kinds)?;
    let (mut a, disagreements) = from_declaration(p)?;
    let disagreed: BTreeSet<&str> = disagreements.iter().map(|d| d.package.as_str()).collect();
    let mut b = from_record(p);
    let names: BTreeSet<String> = a.keys().chain(b.keys()).cloned().collect();
    let mut made = Vec::new();
    for n in names {
        if disagreed.contains(n.as_str()) {
            continue;
        }
        let pin = match (a.remove(&n), b.remove(&n)) {
            (Some(x), Some(y)) if x.0 == y.0 => x,
            (Some(_), Some(_)) => continue,
            (Some(x), None) | (None, Some(x)) => x,
            (None, None) => continue,
        };
        let (release, locator) = pin;
        if n.len() > STRING_MAX_BYTES || release.len() > STRING_MAX_BYTES || locator.len() > STRING_MAX_BYTES {
            continue;
        }
        let values = vec![Value::Str(n), Value::Str(release), Value::Str(locator)];
        made.push(Made { kind: KIND.to_string(), status: Status::Known, values });
    }
    if !disagreements.is_empty() {
        let drafts: Vec<Draft> = disagreements.iter().map(disagreement_gap).collect();
        made.extend(modules::finish(given.kinds, drafts)?);
    }
    Ok(made)
}

#[cfg(test)]
mod disagreement_tests {
    use super::*;

    use crate::eval::kinds::{self, Entry};
    use crate::trunk::declared_form::Notes;
    use crate::trunk::step::{Caps, Entries, Member};

    fn load_kinds() -> KindList {
        const SYN_KINDS: &[u8] = include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/vocab/SYN-KINDS.json"));
        const TRUNK_KINDS: &[u8] = include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/vocab/TRUNK-KINDS.json"));
        const PYSYN_KINDS: &[u8] = include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/vocab/PYSYN-KINDS.json"));
        let entries: Vec<Entry> = [SYN_KINDS, TRUNK_KINDS, PYSYN_KINDS]
            .into_iter()
            .map(|raw| Entry { sha256: crate::sha256::hex(raw), bytes: raw.to_vec(), open_to_served: true })
            .collect();
        kinds::check(&entries).map_err(|r| r.line()).expect("kind list")
    }

    fn decl_names(kinds: &KindList, kind: &str) -> Vec<String> {
        let k = kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == kind).expect("declared kind");
        k.operands.iter().map(|o| o.name.clone()).filter(|n| !(kind == "syn.gap" && n == "index")).collect()
    }

    fn operand_of<'a>(kinds: &KindList, fact: &'a Made, name: &str) -> &'a Value {
        let idx = decl_names(kinds, &fact.kind).iter().position(|n| n == name).expect("operand");
        &fact.values[idx]
    }

    fn py_input(declaration: &str, record: Optional) -> Input {
        let req_bytes = b"Django==5.2.2\nPyJWT==2.9.0\n";
        let req_sha = crate::sha256::hex(req_bytes);
        let snap = format!(
            "{{\"schema\":\"assure.py-ast-snapshot/v2\",\"python\":\"3.14.8\",\"python_implementation\":\"CPython\",\"files\":{{\"requirements.txt\":{{\"bytes\":{},\"sha256\":\"{}\",\"content_b64\":\"RGphbmdvPT01LjIuMgpQeUpXVD09Mi45LjAK\"}}}},\"files_path_form\":[]}}",
            req_bytes.len(),
            req_sha,
        );
        let loaded = crate::k2::load(snap.as_bytes(), declaration.as_bytes()).map_err(|f| f.0).expect("load");
        Input::Py(PyInput {
            files: Vec::new(),
            loaded,
            declaration: declaration.as_bytes().to_vec(),
            declaration_made: declaration.as_bytes().to_vec(),
            declaration_notes: Notes::default(),
            tables: Default::default(),
            record,
            pinned_interpreter_release: Optional::NotHanded,
            entries: Entries::NotHanded,
            walk_left_out: Member::NotHanded,
        })
    }

    #[test]
    fn declared_version_disagrees_with_lock_emits_gap_and_no_pin() {
        let kinds = load_kinds();
        let decl = "{\"schema\":\"assure.identity.declaration/v1\",\"id\":\"case-5727\",\"stack\":\"python/django\",\"app_roots\":[\"app\"],\"credentials\":[],\"libraries\":[{\"name\":\"django\",\"version\":\"5.2.1\",\"lock_locator\":\"requirements.txt:1\"},{\"name\":\"pyjwt\",\"version\":\"2.9.0\",\"lock_locator\":\"requirements.txt:2\"}]}";
        let input = py_input(decl, Optional::NotHanded);
        let caps = Caps::new();
        let out = make(&Handed { input: &input, kinds: &kinds, caps: &caps, made: &[], prepared: &[] })
            .expect("pinned_package make");

        let pins: Vec<&Made> = out.iter().filter(|m| m.kind == KIND).collect();
        assert_eq!(pins.len(), 1, "only agreeing package should emit pysyn.pinned_package");
        assert_eq!(operand_of(&kinds, pins[0], "package").as_str(), Some("pyjwt"));
        assert_eq!(operand_of(&kinds, pins[0], "release").as_str(), Some("2.9.0"));
        assert_eq!(operand_of(&kinds, pins[0], "locator").as_str(), Some("requirements.txt:2"));

        let gaps: Vec<&Made> = out.iter().filter(|m| m.kind == "syn.gap").collect();
        assert_eq!(gaps.len(), 1, "disagreeing package must emit one syn.gap");
        let g = gaps[0];
        assert_eq!(operand_of(&kinds, g, "construct").as_str(), Some("pysyn.pinned_package_version_disagrees"));
        assert_eq!(operand_of(&kinds, g, "withholds_kind").as_str(), Some("pysyn.pinned_package"));
        assert_eq!(operand_of(&kinds, g, "extent").as_str(), Some("input"));
        assert_eq!(operand_of(&kinds, g, "path").as_str(), Some("requirements.txt"));
        assert!(matches!(operand_of(&kinds, g, "line"), Value::Int(s) if s == "1"));
        assert_eq!(operand_of(&kinds, g, "withholds_path").as_str(), Some("requirements.txt"));
        assert_eq!(operand_of(&kinds, g, "withholds_name").as_str(), Some("django"));
        assert_eq!(
            operand_of(&kinds, g, "withholds_field").as_str(),
            Some("{\"declared\":\"5.2.1\",\"locator\":\"requirements.txt:1\",\"lock\":\"5.2.2\"}")
        );
        assert_eq!(operand_of(&kinds, g, "gap_reason").as_str(), Some("ambiguous"));
        assert_eq!(operand_of(&kinds, g, "language").as_str(), Some("python"));
    }

    #[test]
    fn declared_version_disagreement_not_masked_by_handed_record() {
        let kinds = load_kinds();
        let decl = "{\"schema\":\"assure.identity.declaration/v1\",\"id\":\"case-5727-rec\",\"stack\":\"python/django\",\"app_roots\":[\"app\"],\"credentials\":[],\"libraries\":[{\"name\":\"django\",\"version\":\"5.2.1\",\"lock_locator\":\"requirements.txt:1\"}]}";
        let rec = Optional::Handed(
            "{\"django\":{\"version\":\"5.2.2\",\"source\":\"requirements.txt:1\"}}".as_bytes().to_vec(),
        );
        let input = py_input(decl, rec);
        let caps = Caps::new();
        let out = make(&Handed { input: &input, kinds: &kinds, caps: &caps, made: &[], prepared: &[] })
            .expect("pinned_package make");
        assert!(out.iter().all(|m| m.kind != KIND), "handed record must not mask declared-vs-lock disagreement");
        let gaps: Vec<&Made> = out.iter().filter(|m| m.kind == "syn.gap").collect();
        assert_eq!(gaps.len(), 1);
        assert_eq!(operand_of(&kinds, gaps[0], "withholds_name").as_str(), Some("django"));
    }

    #[test]
    fn declared_version_matches_lock_emits_pin_and_no_gap() {
        let kinds = load_kinds();
        let decl = "{\"schema\":\"assure.identity.declaration/v1\",\"id\":\"case-match\",\"stack\":\"python/django\",\"app_roots\":[\"app\"],\"credentials\":[],\"libraries\":[{\"name\":\"django\",\"version\":\"5.2.2\",\"lock_locator\":\"requirements.txt:1\"}]}";
        let input = py_input(decl, Optional::NotHanded);
        let caps = Caps::new();
        let out = make(&Handed { input: &input, kinds: &kinds, caps: &caps, made: &[], prepared: &[] })
            .expect("pinned_package make");
        assert_eq!(out.len(), 1);
        assert_eq!(out[0].kind, KIND);
        assert_eq!(operand_of(&kinds, &out[0], "package").as_str(), Some("django"));
        assert_eq!(operand_of(&kinds, &out[0], "release").as_str(), Some("5.2.2"));
    }
}
