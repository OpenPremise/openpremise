//! The reader's load: one JavaScript snapshot document of its frozen form (the form's sections 7 to 12 over its
//! earlier ones) to grammar/TsIngest.lean's `Input`, or the reading's stop. Every line is read by the kernel's reader
//! that refuses a key written twice (`json::parse_unique`); the form's `{"units": [...]}` texts are read back and its
//! cut records expanded. Each refusal is the reading's stop and never an error: `frameUnreadable` for the trailer
//! (absent, wrong or followed), a line the reader refuses, a line not of its form, the names line (absent, elsewhere,
//! a name twice, an index out of range, a stop document's tables not empty), a node not of its form (its root, its
//! hold, a cache bit set, a root repeating its entry, an extra key index twice in one node's pairs by T28), H2, H3
//! (by the PINNED copy's goals table), H4 and a `units` not of its form, and a node whose parent's kind and member
//! make a pair of DOUBLE-HELD (T26 c); `otherRelease` for H1 (the head's eight compared members against the pinned
//! copy) and H6 (a `members_unread` name outside MEMBERS-UNREAD, the one home of that set). The document's own stop
//! line is exactly {"stop": "frameUnreadable", "detail": text}; its detail is held a text and dropped. The pinned
//! copy is a folder the caller names, read at run time; nothing of it is in the code. An error is only a setup fault
//! of the pinned copy.
//!
//! The order: the trailer; every line; the head's `schema` (H8 c: a document of another schema is another release
//! whether or not it has a names line); the names line; the rest of the head (exactly its eleven members, then `dropped_members` held to its three shapes, then the other H1 members against the pinned
//! copy, then the head's own form); the stop line or the entries; H2's counts; H6.
//!
//! Kept from the form's first reads (H8): (a) the source file node at depth 0, a record's `depth` the largest depth
//! of its node table, the table in pre-order, every node's kind a number of the head's `kinds`; (b) an `other` entry
//! of size 0, bytes null and no records, a mark only on an entry of no records, `threw_class` exactly with
//! parse_threw and walk_threw; (e) LF only (no CR byte in the document) and canonical base64.
//!
//! Three marked places call what the reader computes from the node table by its closed sets (sets.rs, marks.rs):
//! the record's missing nodes (h1, M1), its error marks (h2, M2) and a node's parent kind and member held to the
//! double-held pairs (h3, T26 c).

use super::json_stream;
use super::marks::{self, NodeRow};
use super::sets::{self, Sets};
use super::sha256_stream;
use crate::base64;
use crate::json::{self, Value};
#[cfg(test)]
use crate::sha256;
use std::collections::HashMap;
use std::path::Path;

/// TsIngest's `FileMode`.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum FileMode {
    Regular,
    Executable,
    Other,
}

/// TsIngest's `ParseRecord`: diagnostics as (code, start), the error marks' offsets, the missing nodes' offsets, the
/// compiler's line starts, the tree's depth and its positions (the form's D6: every node's pos, start and end,
/// then every diagnostic's start and start plus length).
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ParseRecord {
    pub diagnostics: Vec<(usize, usize)>,
    pub error_marks: Vec<usize>,
    pub missing_nodes: Vec<usize>,
    pub line_starts: Vec<usize>,
    pub depth: usize,
    pub positions: Vec<usize>,
}

/// TsIngest's `Records`: none, one, or two in order.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Records {
    Zero,
    One(ParseRecord),
    Two(ParseRecord, ParseRecord),
}

/// TsIngest's `Entry`. The document's form has no spelling of `Unreadable`; the load never gives it.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Entry {
    Unreadable,
    File { mode: FileMode, bytes: Vec<u8>, records: Records },
}

/// TsIngest's `Bounds`, the reader's six parameters.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Bounds {
    pub path_bytes: usize,
    pub file_bytes: usize,
    pub tree_depth: usize,
    pub json_depth: usize,
    pub file_count: usize,
    pub total_bytes: usize,
}

/// TsIngest's `Input`: the entries in the document's order (path-byte order, no path twice) and the bounds.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Input {
    pub entries: Vec<(Vec<u8>, Entry)>,
    pub bounds: Bounds,
}

/// TsIngest's `Stop`.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Stop {
    FrameUnreadable,
    OtherRelease,
    TooManyFiles { count: usize, bound: usize },
    TooManyBytes { total: usize, bound: usize },
}

/// What the load gives: the reading's stop, or the input for the listing.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Loaded {
    Stop(Stop),
    Input(Input),
}

/// One node of a record's table as the load has held it (the form's node: kind number, flags, pos, start, end,
/// parent index, member index, index in member, extra), handed to the three marked places. The root alone has no
/// parent and no member; `member` indexes the document's own `member_names`, each `extra` key its `extra_keys`. The
/// kind and the flags are read by the marked places (and the kind of a node's parent by h3).
#[derive(Clone, Debug)]
#[allow(dead_code)]
pub struct Node {
    pub kind: usize,
    pub flags: usize,
    pub pos: usize,
    pub start: usize,
    pub end: usize,
    pub parent: Option<usize>,
    pub member: Option<usize>,
    pub index_in_member: Option<usize>,
    pub extra: Vec<(usize, Value)>,
}

/// The document's names line: its two tables, each name once.
#[derive(Clone, Debug)]
pub struct Names {
    pub member_names: Vec<String>,
    pub extra_keys: Vec<String>,
}

/// The head's members H1 compares with the pinned copy, in the form's order.
const H1_NAMES: [&str; 8] =
    ["schema", "runtime", "compiler", "compiler_sha256", "kinds", "node_flags", "goals", "dropped_members"];

/// The head's eleven members, every one required and no other (no `constants`: the program has no bounds).
const HEAD_NAMES: [&str; 11] = [
    "schema",
    "runtime",
    "compiler",
    "compiler_sha256",
    "kinds",
    "node_flags",
    "goals",
    "dropped_members",
    "members",
    "content_bytes",
    "computed_tree",
];

/// The source file node's members that repeat the entry and are never written (the root repeats nothing).
const ROOT_REPEATS: [&str; 5] = ["text", "fileName", "path", "resolvedPath", "originalFileName"];

/// The source file node's format marker, the member a cut record's `format` stands for.
const FORMAT_KEY: &str = "impliedNodeFormat";

/// The pinned copy's file in the folder the caller names.
pub const PINNED_FILE: &str = "JS-HEAD.json";

/// The reader's pinned copy: the values H1 compares, the tables, the cache masks, the goals table H3 reads, and the
/// closed sets beside it (the four data files: the marks, the double-held pairs and the set H6 reads).
#[derive(Clone, Debug)]
pub struct Pinned {
    h1: Vec<(&'static str, Vec<u8>)>,
    kinds: Vec<(usize, String)>,
    flags: Vec<(usize, String)>,
    masks: Vec<usize>,
    goals: Vec<(Vec<u8>, Vec<String>)>,
    sets: Sets,
}

/// The pinned copy read from the folder `dir` (its file `JS-HEAD.json`) with the closed sets beside it.
pub fn read_pinned(dir: &Path) -> Result<Pinned, String> {
    let b = std::fs::read(dir.join(PINNED_FILE)).map_err(|e| format!("the pinned copy {PINNED_FILE} is not readable ({e})"))?;
    let sets = sets::read_sets(dir)?;
    pinned_from_bytes(&b, sets)
}

/// The pinned copy from its file's bytes and the closed sets: the eight H1 members required, each of the head's own
/// form (`dropped_members` of its three shapes), `planted` admitted, no other member (a `constants` member among
/// them: the head has none to compare; a `members_unread` member: that set's one home is MEMBERS-UNREAD).
pub fn pinned_from_bytes(b: &[u8], sets: Sets) -> Result<Pinned, String> {
    let bad = |what: &str| format!("the pinned copy is not of its form ({what})");
    let v = json::parse_unique(b).map_err(|e| bad(e.reason()))?;
    let Value::Obj(m) = &v else {
        return Err(bad("not an object"));
    };
    for (k, _) in m {
        if !H1_NAMES.contains(&k.as_str()) && k != "planted" {
            return Err(bad(&format!("a member {k:?} it does not name")));
        }
    }
    let mut h1 = Vec::new();
    for name in H1_NAMES {
        let x = json::get(m, name).ok_or_else(|| bad(&format!("no {name}")))?;
        h1.push((name, json::canonical(x)));
    }
    let g = |n: &str| json::get(m, n).unwrap_or(&NULL);
    let goals = goals_table(g("goals")).ok_or_else(|| bad("goals"))?;
    if !["schema", "runtime", "compiler", "compiler_sha256"].iter().all(|n| g(n).as_str().is_some()) {
        return Err(bad("a text member not a text"));
    }
    let kinds = number_names(g("kinds")).ok_or_else(|| bad("kinds"))?;
    let flags = number_names(g("node_flags")).ok_or_else(|| bad("node_flags"))?;
    let masks = dropped_form(g("dropped_members")).ok_or_else(|| bad("dropped_members"))?;
    Ok(Pinned { h1, kinds, flags, masks, goals, sets })
}

impl Pinned {
    /// A kind's number by its NAME, through the pinned copy's own kinds table (a number may have several names).
    pub fn kind_number(&self, name: &str) -> Option<usize> {
        self.kinds.iter().find(|(_, n)| n == name).map(|(k, _)| *k)
    }
    /// A node flag's value by its NAME, through the pinned copy's own node_flags table.
    pub fn flag_value(&self, name: &str) -> Option<usize> {
        self.flags.iter().find(|(_, n)| n == name).map(|(k, _)| *k)
    }
    /// The goals the pinned goals table gives a suffix, in its order (the records' order).
    pub fn suffix_goals(&self, sfx: &[u8]) -> Option<&[String]> {
        self.goals.iter().find(|(s, _)| s.as_slice() == sfx).map(|(_, g)| g.as_slice())
    }
}

/// Each entry's FIRST record's node table (its script record where it has two), by path, with the document's names
/// line the nodes index: what the goal function's finders read. An entry of no record has none here.
#[cfg(test)]
#[derive(Clone, Debug)]
pub struct Trees {
    pub names: Names,
    pub first: Vec<(Vec<u8>, Vec<Node>)>,
}

/// A goals table [[suffix, [goal, ...]], ...].
fn goals_table(v: &Value) -> Option<Vec<(Vec<u8>, Vec<String>)>> {
    let Value::Arr(rows) = v else {
        return None;
    };
    let mut out = Vec::new();
    for r in rows {
        let Value::Arr(p) = r else {
            return None;
        };
        let [Value::Str(x), Value::Arr(gs)] = p.as_slice() else {
            return None;
        };
        let mut goals = Vec::new();
        for g in gs {
            goals.push(g.as_str()?.to_string());
        }
        out.push((x.as_bytes().to_vec(), goals));
    }
    Some(out)
}

/// The load: the reading's stop, or the input with the caller's bounds.
#[cfg(test)]
pub fn load(doc: &[u8], pinned: &Pinned, bounds: Bounds) -> Loaded {
    load_with_trees(doc, pinned, bounds).0
}

/// The load, with each entry's first record's node table where the load gives the input (the same reading of the
/// same lines: the trees are what the load held, not a second read).
#[cfg(test)]
pub fn load_with_trees(doc: &[u8], pinned: &Pinned, bounds: Bounds) -> (Loaded, Option<Trees>) {
    match load_or_stop(doc, pinned) {
        Ok((entries, trees)) => (Loaded::Input(Input { entries, bounds }), Some(trees)),
        Err(s) => (Loaded::Stop(s), None),
    }
}

const FRAME: Stop = Stop::FrameUnreadable;

/// The value a missing member is read as, where its form is then refused.
static NULL: Value = Value::Null;

/// The entries, or the stop (a refusal, or the document's own stop line).
#[cfg(test)]
fn load_or_stop(doc: &[u8], pinned: &Pinned) -> Result<(Vec<(Vec<u8>, Entry)>, Trees), Stop> {
    // H8(e): lines end in LF only. A JSON string holds no CR byte (the reader refuses it there), so a CR byte anywhere
    // is one outside a string.
    if doc.contains(&b'\r') {
        return Err(FRAME);
    }
    // D5: the trailer last, then its line feed and no byte more; its sha256 over every byte before its line.
    let body_and_trailer = doc.strip_suffix(b"\n").ok_or(FRAME)?;
    let trailer_at = body_and_trailer.iter().rposition(|&c| c == b'\n').map_or(0, |i| i + 1);
    let (before, trailer) = doc.split_at(trailer_at);
    let trailer = &trailer[..trailer.len() - 1];
    let t = json::parse_unique(trailer).map_err(|_| FRAME)?;
    let digest = sha256::hex(before);
    match &t {
        Value::Obj(m) if m.len() == 1 && m[0].0 == "sha256" && m[0].1.as_str() == Some(digest.as_str()) => {}
        _ => return Err(FRAME),
    }
    // H7: every other line by the reader that refuses a key twice; a document of no head is refused.
    if before.is_empty() {
        return Err(FRAME);
    }
    let mut lines = Vec::new();
    for line in before[..before.len() - 1].split(|&c| c == b'\n') {
        lines.push(json::parse_unique(line).map_err(|_| FRAME)?);
    }
    // H8 (c): the head's `schema` first, before the names line is required: another text (or another shape) is another
    // release, whether or not the document has a names line.
    let first = lines.first().ok_or(FRAME)?;
    if !matches!(first, Value::Obj(_)) {
        return Err(FRAME);
    }
    let schema = first.get("schema").ok_or(FRAME)?;
    if pinned.h1.iter().any(|(n, b)| *n == "schema" && json::canonical(schema) != *b) {
        return Err(Stop::OtherRelease);
    }
    // T2 and T8: the names line stands directly before the trailer and nowhere else.
    let (names_line, body) = lines.split_last().ok_or(FRAME)?;
    let names = names_form(names_line).ok_or(FRAME)?;
    if body.iter().any(|v| v.get("names").is_some()) {
        return Err(FRAME);
    }
    let (head, rest) = body.split_first().ok_or(FRAME)?;
    // The rest of the head (its `schema` read above): the eleven members and no other; then `dropped_members` held
    // to its three shapes (T19); then the other H1 members against the pinned copy, in value and in shape; then the
    // head's own form.
    exactly(head, &HEAD_NAMES).ok_or(FRAME)?;
    dropped_form(head.get("dropped_members").ok_or(FRAME)?).ok_or(FRAME)?;
    for (name, pinned_bytes) in &pinned.h1 {
        if json::canonical(head.get(name).ok_or(FRAME)?) != *pinned_bytes {
            return Err(Stop::OtherRelease);
        }
    }
    let (members, content_bytes) = head_form(head).ok_or(FRAME)?;
    // T18 and T8: the document's own stop line, alone in place of entries, is exactly {stop, detail}, its stop the
    // one word frameUnreadable and its detail a text, under a head of no member, no byte and no tree and before a
    // names line of two empty tables. The detail is dropped here: it is carried into nothing. Whether the stop
    // document is of its form or not, the reading is frameUnreadable; no other stop is the program's.
    if rest.iter().any(|v| v.get("stop").is_some()) {
        return Err(FRAME);
    }
    let mut entries: Vec<(Vec<u8>, Entry)> = Vec::new();
    let mut first: Vec<(Vec<u8>, Vec<Node>)> = Vec::new();
    let mut unread: Vec<String> = Vec::new();
    let mut total: usize = 0;
    for v in rest {
        let (path, entry, nodes) = entry_form(v, pinned, &names, &mut unread).ok_or(FRAME)?;
        // H2: path-byte order, no path twice.
        if let Some((last, _)) = entries.last() {
            if *last >= path {
                return Err(FRAME);
            }
        }
        if let Entry::File { bytes, .. } = &entry {
            total = total.checked_add(bytes.len()).ok_or(FRAME)?;
        }
        if let Some(nodes) = nodes {
            first.push((path.clone(), nodes));
        }
        entries.push((path, entry));
    }
    // H2: the head's counts are the entries' own.
    if members != entries.len() || content_bytes != total {
        return Err(FRAME);
    }
    // H6, by MEMBERS-UNREAD alone.
    if unread.iter().any(|n| marks::unread_name(n, &pinned.sets).is_err()) {
        return Err(Stop::OtherRelease);
    }
    Ok((entries, Trees { names, first }))
}

// ---- THE LOAD BY LINES: one open source read in two passes, a line at a time, each node table a node at a time ----

/// What pass one holds of the frame: the sum of every byte before the trailer, the number of lines (the trailer's
/// among them), the names line's tables and the head's counts.
#[derive(Clone, Debug)]
pub struct Frame {
    digest: [u8; 32],
    lines: usize,
    names: Names,
    members: usize,
    content_bytes: usize,
}

/// One line's read of pass one: what its top level holds (an object, a `names` member, a `stop` member, the number
/// of its members and its `sha256` text where it has one).
#[derive(Default)]
struct LineTop {
    object: bool,
    names: bool,
    stop: bool,
    members: usize,
    sha256: Option<String>,
}

/// A line read strictly through, by the kernel's reader a value at a time (no value of the line held whole), and its
/// top level.
fn line_top(line: &[u8]) -> Option<LineTop> {
    let mut top = LineTop::default();
    let mut c = json_stream::Cursor::unique(line).ok()?;
    if c.peek() == Some(b'{') {
        top.object = true;
        c.object(0, &mut |k, c| {
            top.members += 1;
            top.names |= k == "names";
            top.stop |= k == "stop";
            if k == "sha256" {
                if let Value::Str(t) = c.value(1)? {
                    top.sha256 = Some(t);
                }
                Ok(())
            } else {
                c.skip(1)
            }
        })
        .ok()?;
    } else {
        c.skip(0).ok()?;
    }
    c.end().ok()?;
    Some(top)
}

/// The next line into `line` (its line feed kept): false at the end of the source.
fn next_line<R: std::io::BufRead>(r: &mut R, line: &mut Vec<u8>) -> std::io::Result<bool> {
    line.clear();
    Ok(r.read_until(b'\n', line)? > 0)
}

/// PASS ONE, the frame: every line read strictly (not only hashed: each line is read before the head) and hashed as it passes; the trailer held against the sum
/// of every byte before it; the head and the names line, in the standing load's order of refusals.
pub fn pass_one<R: std::io::Read>(src: &mut R, pinned: &Pinned) -> std::io::Result<Result<Frame, Stop>> {
    let mut r = std::io::BufReader::with_capacity(1 << 20, src);
    let mut line = Vec::new();
    let mut hasher = sha256_stream::Hasher::new();
    let mut before_last = sha256_stream::Hasher::new();
    let mut tops: Vec<(bool, bool)> = Vec::new();
    let mut head: Option<Vec<u8>> = None;
    let mut names_line: Option<(usize, Vec<u8>)> = None;
    let mut last: Option<LineTop> = None;
    let mut fault = false;
    let mut ended = true;
    let mut cr = false;
    while next_line(&mut r, &mut line)? {
        cr |= line.contains(&b'\r');
        ended = line.last() == Some(&b'\n');
        before_last = hasher.clone();
        hasher.update(&line);
        if fault || cr {
            continue;
        }
        let text = line.strip_suffix(b"\n").unwrap_or(&line);
        let Some(top) = line_top(text) else {
            fault = true;
            continue;
        };
        if tops.is_empty() {
            head = Some(text.to_vec());
        }
        if top.names {
            names_line = Some((tops.len(), text.to_vec()));
        }
        tops.push((top.names, top.stop));
        last = Some(top);
    }
    Ok(frame_of(pinned, cr, fault, ended, tops, head, names_line, last, before_last.finish()))
}

/// The frame from pass one's reads, by the standing load's order: a CR byte; the trailer; every line; the head's
/// `schema`; the names line; the rest of the head; the stop line.
#[allow(clippy::too_many_arguments)]
fn frame_of(
    pinned: &Pinned,
    cr: bool,
    fault: bool,
    ended: bool,
    tops: Vec<(bool, bool)>,
    head: Option<Vec<u8>>,
    names_line: Option<(usize, Vec<u8>)>,
    last: Option<LineTop>,
    digest: [u8; 32],
) -> Result<Frame, Stop> {
    // H8(e) and D5, as the standing load: a CR byte anywhere; the trailer last and its line feed; its sum; then every
    // other line read by the strict reader (a line it refuses is frameUnreadable whichever it is).
    if cr || fault || !ended {
        return Err(FRAME);
    }
    let last = last.ok_or(FRAME)?;
    if !(last.object && last.members == 1 && last.sha256.as_deref() == Some(sha256_stream::hex_of(&digest).as_str())) {
        return Err(FRAME);
    }
    let lines = tops.len();
    // no head before the trailer
    if lines < 2 {
        return Err(FRAME);
    }
    // H8 (c): the head's `schema` first.
    let head = json::parse_unique(&head.ok_or(FRAME)?).map_err(|_| FRAME)?;
    if !matches!(head, Value::Obj(_)) {
        return Err(FRAME);
    }
    let schema = head.get("schema").ok_or(FRAME)?;
    if pinned.h1.iter().any(|(n, b)| *n == "schema" && json::canonical(schema) != *b) {
        return Err(Stop::OtherRelease);
    }
    // T2 and T8: the names line directly before the trailer and nowhere else.
    let at = lines - 2;
    let names = match names_line {
        Some((i, b)) if i == at => names_form(&json::parse_unique(&b).map_err(|_| FRAME)?).ok_or(FRAME)?,
        _ => return Err(FRAME),
    };
    if tops[..at].iter().any(|(n, _)| *n) {
        return Err(FRAME);
    }
    // the body before the names line holds the head
    if at == 0 {
        return Err(FRAME);
    }
    exactly(&head, &HEAD_NAMES).ok_or(FRAME)?;
    dropped_form(head.get("dropped_members").ok_or(FRAME)?).ok_or(FRAME)?;
    for (name, pinned_bytes) in &pinned.h1 {
        if json::canonical(head.get(name).ok_or(FRAME)?) != *pinned_bytes {
            return Err(Stop::OtherRelease);
        }
    }
    let (members, content_bytes) = head_form(&head).ok_or(FRAME)?;
    // T18 and T8: a stop line among the entries.
    if tops[1..at].iter().any(|(_, s)| *s) {
        return Err(FRAME);
    }
    Ok(Frame { digest, lines, names, members, content_bytes })
}

/// What a pass-two entry gives beside the entry: its first record's finder facts, where its path is a source path.
pub type FirstFacts = Option<super::goal::FileFacts>;

/// PASS TWO, the entries: the same source from its start, hashed again; each entry line from the second line to the
/// names line streamed into its entry, its node tables a node at a time into rows, and (where `tables` is given, the
/// computed road) its first record's finder facts taken before the next line replaces it. The reading is given only
/// where this pass's sum equals pass one's; else frameUnreadable.
pub fn pass_two<R: std::io::Read>(
    src: &mut R,
    pinned: &Pinned,
    tables: Option<&super::goal::Tables>,
    frame: &Frame,
) -> std::io::Result<Result<(Vec<(Vec<u8>, Entry)>, Vec<FirstFacts>), Stop>> {
    let mut r = std::io::BufReader::with_capacity(1 << 20, src);
    let mut line = Vec::new();
    let mut hasher = sha256_stream::Hasher::new();
    let mut entries: Vec<(Vec<u8>, Entry)> = Vec::new();
    let mut facts: Vec<FirstFacts> = Vec::new();
    let mut unread: Vec<String> = Vec::new();
    let mut total: usize = 0;
    let mut fault = false;
    for n in 0..frame.lines - 1 {
        if !next_line(&mut r, &mut line)? {
            return Ok(Err(FRAME));
        }
        hasher.update(&line);
        if fault || n == 0 || n == frame.lines - 2 {
            continue;
        }
        let text = line.strip_suffix(b"\n").unwrap_or(&line);
        let Some((path, entry, nodes)) = entry_line(text, pinned, &frame.names, &mut unread) else {
            fault = true;
            continue;
        };
        // H2: path-byte order, no path twice.
        if entries.last().is_some_and(|(last, _)| *last >= path) {
            fault = true;
            continue;
        }
        if let Entry::File { bytes, .. } = &entry {
            match total.checked_add(bytes.len()) {
                Some(t) => total = t,
                None => {
                    fault = true;
                    continue;
                }
            }
        }
        facts.push(match (tables, nodes) {
            (Some(t), Some(nodes)) => super::goal::file_facts(&path, &nodes, &frame.names, t),
            _ => None,
        });
        entries.push((path, entry));
    }
    // one source read twice: the reading only where the second read is the first.
    if hasher.finish() != frame.digest || fault {
        return Ok(Err(FRAME));
    }
    // H2: the head's counts are the entries' own.
    if frame.members != entries.len() || frame.content_bytes != total {
        return Ok(Err(FRAME));
    }
    // H6, by MEMBERS-UNREAD alone.
    if unread.iter().any(|n| marks::unread_name(n, &pinned.sets).is_err()) {
        return Ok(Err(Stop::OtherRelease));
    }
    Ok(Ok((entries, facts)))
}

/// THE LOAD BY LINES: one open source, two passes; the reading's stop or the input with the caller's bounds, and each
/// entry's first-record finder facts in the input's order (none on the planted road, where `tables` is none).
pub fn load_lines<R: std::io::Read + std::io::Seek>(
    src: &mut R,
    pinned: &Pinned,
    tables: Option<&super::goal::Tables>,
    bounds: Bounds,
) -> std::io::Result<(Loaded, Vec<FirstFacts>)> {
    let frame = match pass_one(src, pinned)? {
        Ok(f) => f,
        Err(s) => return Ok((Loaded::Stop(s), Vec::new())),
    };
    src.seek(std::io::SeekFrom::Start(0))?;
    Ok(match pass_two(src, pinned, tables, &frame)? {
        Ok((entries, facts)) => (Loaded::Input(Input { entries, bounds }), facts),
        Err(s) => (Loaded::Stop(s), Vec::new()),
    })
}

/// One record of an entry line as streamed: the record's value with its `nodes` member's table left out (an empty
/// list in its place) and that table's rows, where the member was a list.
type StreamedRecord = (Value, Option<Vec<Node>>);

/// An entry line streamed: the entry object's members read whole but `records`, whose records are read a member at a
/// time and each node table a node at a time (each node held to its form as it passes, by `node_form`); then the
/// entry's form as the standing load reads it.
fn entry_line(
    line: &[u8],
    pinned: &Pinned,
    names: &Names,
    unread: &mut Vec<String>,
) -> Option<(Vec<u8>, Entry, Option<Vec<Node>>)> {
    let mut c = json_stream::Cursor::unique(line).ok()?;
    if c.peek() != Some(b'{') {
        return None;
    }
    let mut members: Vec<(String, Value)> = Vec::new();
    let mut records: Option<Vec<StreamedRecord>> = None;
    // a form fault met inside a node table: the line is refused there
    let form = json::ParseError::Syntax;
    c.object(0, &mut |k, c| {
        if k == "records" && c.peek() == Some(b'[') {
            let mut rs: Vec<StreamedRecord> = Vec::new();
            c.array(1, &mut |_, c| {
                if c.peek() != Some(b'{') {
                    rs.push((c.value(2)?, None));
                    return Ok(());
                }
                let mut rm: Vec<(String, Value)> = Vec::new();
                let mut table: Option<Vec<Node>> = None;
                c.object(2, &mut |k, c| {
                    if k == "nodes" && c.peek() == Some(b'[') {
                        let mut rows: Vec<Node> = Vec::new();
                        c.array(3, &mut |i, c| {
                            let n = c.value(4)?;
                            rows.push(node_form(&n, i, pinned, names).ok_or(form)?);
                            Ok(())
                        })?;
                        rm.push((k.to_string(), Value::Arr(Vec::new())));
                        table = Some(rows);
                    } else {
                        rm.push((k.to_string(), c.value(3)?));
                    }
                    Ok(())
                })?;
                rs.push((Value::Obj(rm), table));
                Ok(())
            })?;
            members.push((k.to_string(), Value::Arr(Vec::new())));
            records = Some(rs);
        } else {
            members.push((k.to_string(), c.value(1)?));
        }
        Ok(())
    })
    .ok()?;
    c.end().ok()?;
    entry_form_streamed(&Value::Obj(members), records?, pinned, names, unread)
}

/// D2, an entry line, its records as streamed: the standing load's `entry_form` over the same members.
fn entry_form_streamed(
    v: &Value,
    rs: Vec<StreamedRecord>,
    pinned: &Pinned,
    names: &Names,
    unread: &mut Vec<String>,
) -> Option<(Vec<u8>, Entry, Option<Vec<Node>>)> {
    let Value::Obj(m) = v else {
        return None;
    };
    let g = |n: &str| json::get(m, n);
    let mark = match g("mark")? {
        Value::Null => None,
        Value::Str(s) if MARKS.contains(&s.as_str()) => Some(s.as_str()),
        _ => return None,
    };
    let threw = matches!(mark, Some("parse_threw") | Some("walk_threw"));
    let member_list: &[&str] = if threw {
        &["path", "type", "size", "blob", "bytes", "mark", "records", "threw_class"]
    } else {
        &["path", "type", "size", "blob", "bytes", "mark", "records"]
    };
    exactly(v, member_list)?;
    if threw {
        g("threw_class")?.as_str()?;
    }
    let path = canonical_base64(g("path")?.as_str()?)?;
    let mode = match g("type")?.as_str()? {
        "regular" => FileMode::Regular,
        "executable" => FileMode::Executable,
        "other" => FileMode::Other,
        _ => return None,
    };
    let size = whole(g("size")?)?;
    let bytes = match (mode, g("bytes")?, g("blob")?) {
        (FileMode::Other, Value::Null, Value::Null) => Vec::new(),
        (FileMode::Other, Value::Null, Value::Str(b)) if lower_hex(b, 40) => Vec::new(),
        (FileMode::Regular | FileMode::Executable, Value::Str(s), Value::Str(b)) if lower_hex(b, 40) => {
            let bytes = canonical_base64(s)?;
            if bytes.len() != size {
                return None;
            }
            bytes
        }
        _ => return None,
    };
    if (mode == FileMode::Other && (size != 0 || !rs.is_empty())) || (mark.is_some() && !rs.is_empty()) {
        return None;
    }
    let mut goals: Vec<String> = Vec::new();
    let mut records: Vec<(ParseRecord, Option<Option<usize>>)> = Vec::new();
    let mut first_nodes: Option<Vec<Node>> = None;
    for (i, (r, table)) in rs.into_iter().enumerate() {
        goals.push(r.get("goal")?.as_str()?.to_string());
        let rec = if let Some(j) = r.get("same_as") {
            let c = exactly(&r, &["goal", "same_as", "format"])?;
            let j = whole(j)?;
            let format = whole(json::get(c, "format")?)?;
            if j >= i {
                return None;
            }
            let (whole_record, Some(own)) = &records[j] else {
                return None;
            };
            if *own == Some(format) {
                return None;
            }
            (whole_record.clone(), None)
        } else {
            let (rec, format, nodes) = record_form_streamed(&r, table?, pinned, names, unread)?;
            if i == 0 {
                first_nodes = Some(nodes);
            }
            (rec, Some(format))
        };
        records.push(rec);
    }
    if !goals.is_empty() {
        let want = suffix(&path).and_then(|x| pinned.goals.iter().find(|(s, _)| s.as_slice() == x))?;
        if want.1.len() != goals.len() || want.1.iter().zip(&goals).any(|(a, b)| a != b) {
            return None;
        }
    }
    let mut records: Vec<ParseRecord> = records.into_iter().map(|(r, _)| r).collect();
    let records = match records.len() {
        0 => Records::Zero,
        1 => Records::One(records.remove(0)),
        2 => {
            let second = records.remove(1);
            Records::Two(records.remove(0), second)
        }
        _ => return None,
    };
    Some((path, Entry::File { mode, bytes, records }, first_nodes))
}

/// D3 and T12, a record written whole, its node table already read into rows by `node_form`: the standing load's
/// `record_form` over the same members and rows.
fn record_form_streamed(
    r: &Value,
    nodes: Vec<Node>,
    pinned: &Pinned,
    names: &Names,
    unread: &mut Vec<String>,
) -> Option<(ParseRecord, Option<usize>, Vec<Node>)> {
    let m = exactly(r, &["goal", "diagnostics", "line_starts", "depth", "nodes", "members_unread"])?;
    let g = |n: &str| json::get(m, n).unwrap_or(&NULL);
    let mut diags = Vec::new();
    let mut spans = Vec::new();
    let Value::Arr(ds) = g("diagnostics") else {
        return None;
    };
    for d in ds {
        let d = whole_list(d)?;
        let [code, start, length] = d.as_slice() else {
            return None;
        };
        diags.push((*code, *start));
        spans.push((*start, start.checked_add(*length)?));
    }
    if nodes.is_empty() {
        return None;
    }
    for node in &nodes {
        if let Some(mi) = node.member {
            // HOOK (h3), as `record_form`: the parent stands before the node (node_form).
            let parent_kind = nodes.get(node.parent?)?.kind;
            if hook_double_held(pinned, parent_kind, &names.member_names[mi]) {
                return None;
            }
        }
    }
    if nodes[0].extra.iter().any(|(k, _)| ROOT_REPEATS.contains(&names.extra_keys[*k].as_str())) {
        return None;
    }
    let format = nodes[0]
        .extra
        .iter()
        .find(|(k, _)| names.extra_keys[*k] == FORMAT_KEY)
        .and_then(|(_, x)| whole(x));
    if !held(&nodes) {
        return None;
    }
    let mut node_depths: Vec<usize> = Vec::with_capacity(nodes.len());
    let mut open: Vec<usize> = Vec::new();
    for (i, n) in nodes.iter().enumerate() {
        node_depths.push(n.parent.map_or(Some(0), |p| node_depths.get(p).map(|d| d + 1))?);
        if let Some(p) = n.parent {
            while open.last().is_some_and(|&a| a != p) {
                open.pop();
            }
            open.last()?;
        }
        open.push(i);
    }
    if node_depths.iter().max().copied() != whole(g("depth")) {
        return None;
    }
    let mut positions = Vec::with_capacity(3 * nodes.len() + 2 * spans.len());
    for n in &nodes {
        positions.extend([n.pos, n.start, n.end]);
    }
    for (s, e) in spans {
        positions.push(s);
        positions.push(e);
    }
    let Value::Arr(us) = g("members_unread") else {
        return None;
    };
    for u in us {
        let Value::Arr(p) = u else {
            return None;
        };
        let [Value::Str(name), count] = p.as_slice() else {
            return None;
        };
        whole(count)?;
        unread.push(name.clone());
    }
    let missing_nodes = hook_missing_nodes(pinned, &nodes);
    let error_marks = hook_error_marks(pinned, &nodes);
    let rec = ParseRecord {
        diagnostics: diags,
        error_marks,
        missing_nodes,
        line_starts: whole_list(g("line_starts"))?,
        depth: whole(g("depth"))?,
        positions,
    };
    Some((rec, format, nodes))
}

/// A whole number of the reader's text, within usize.
fn whole(v: &Value) -> Option<usize> {
    match v {
        Value::Int(s) if !s.starts_with('-') => s.parse().ok(),
        _ => None,
    }
}

fn whole_list(v: &Value) -> Option<Vec<usize>> {
    let Value::Arr(a) = v else {
        return None;
    };
    a.iter().map(whole).collect()
}

fn lower_hex(s: &str, n: usize) -> bool {
    s.len() == n && s.bytes().all(|c| c.is_ascii_digit() || (b'a'..=b'f').contains(&c))
}

/// An object holding exactly the members `names` (any order; the reader has refused a name twice).
fn exactly<'a>(v: &'a Value, names: &[&str]) -> Option<&'a [(String, Value)]> {
    let Value::Obj(m) = v else {
        return None;
    };
    (m.len() == names.len() && names.iter().all(|n| json::get(m, n).is_some())).then_some(m.as_slice())
}

/// [[number, name], ...] (kinds, node_flags).
fn number_names(v: &Value) -> Option<Vec<(usize, String)>> {
    let Value::Arr(a) = v else {
        return None;
    };
    let mut out = Vec::new();
    for p in a {
        let Value::Arr(p) = p else {
            return None;
        };
        let [n, Value::Str(s)] = p.as_slice() else {
            return None;
        };
        out.push((whole(n)?, s.clone()));
    }
    Some(out)
}

/// T19: `dropped_members`, a list of objects of exactly three shapes, each with its `reason` text: {member, reason},
/// {flags_mask, reason}, {rule, reason}. The cache masks, in the list's order.
fn dropped_form(v: &Value) -> Option<Vec<usize>> {
    let Value::Arr(d) = v else {
        return None;
    };
    let mut masks = Vec::new();
    for e in d {
        let Value::Obj(m) = e else {
            return None;
        };
        json::get(m, "reason")?.as_str()?;
        if exactly(e, &["member", "reason"]).is_some() {
            json::get(m, "member")?.as_str()?;
        } else if exactly(e, &["flags_mask", "reason"]).is_some() {
            masks.push(whole(json::get(m, "flags_mask")?)?);
        } else if exactly(e, &["rule", "reason"]).is_some() {
            json::get(m, "rule")?.as_str()?;
        } else {
            return None;
        }
    }
    Some(masks)
}

/// D1, the head's form: the eleven members and no other; its counts. The H1 members are equal to the pinned copy's,
/// which is held to their form at setup.
fn head_form(v: &Value) -> Option<(usize, usize)> {
    let m = exactly(v, &HEAD_NAMES)?;
    let g = |n: &str| json::get(m, n).unwrap_or(&NULL);
    match g("computed_tree") {
        Value::Null => {}
        Value::Str(s) if lower_hex(s, 40) => {}
        _ => return None,
    }
    Some((whole(g("members"))?, whole(g("content_bytes"))?))
}

/// T2: {"names": {"member_names": [...], "extra_keys": [...]}}, every name a text and each table holding a name once
/// (two indices for one name are two spellings).
fn names_form(v: &Value) -> Option<Names> {
    let m = exactly(v, &["names"])?;
    let t = exactly(&m[0].1, &["member_names", "extra_keys"])?;
    let table = |k: &str| -> Option<Vec<String>> {
        let Value::Arr(a) = json::get(t, k)? else {
            return None;
        };
        let mut out: Vec<String> = Vec::new();
        for x in a {
            let s = x.as_str()?;
            if out.iter().any(|y| y == s) {
                return None;
            }
            out.push(s.to_string());
        }
        Some(out)
    };
    Some(Names { member_names: table("member_names")?, extra_keys: table("extra_keys")? })
}

/// TsIngest's `suffix`: the last segment's part from its last `.`, where that `.` is not the segment's first byte.
fn suffix(p: &[u8]) -> Option<&[u8]> {
    let seg = &p[p.iter().rposition(|&c| c == b'/').map_or(0, |i| i + 1)..];
    let dot = seg.iter().rposition(|&c| c == b'.')?;
    (dot > 0).then(|| &seg[dot..])
}

/// T14: the marks, a closed set (`over_parse_bytes` is not among them).
const MARKS: [&str; 3] = ["not_utf8", "parse_threw", "walk_threw"];

/// D2, an entry line: its path's bytes and TsIngest's entry; `members_unread` names gathered for H6.
#[cfg(test)]
fn entry_form(
    v: &Value,
    pinned: &Pinned,
    names: &Names,
    unread: &mut Vec<String>,
) -> Option<(Vec<u8>, Entry, Option<Vec<Node>>)> {
    let Value::Obj(m) = v else {
        return None;
    };
    let g = |n: &str| json::get(m, n);
    let mark = match g("mark")? {
        Value::Null => None,
        Value::Str(s) if MARKS.contains(&s.as_str()) => Some(s.as_str()),
        _ => return None,
    };
    let threw = matches!(mark, Some("parse_threw") | Some("walk_threw"));
    let member_list: &[&str] = if threw {
        &["path", "type", "size", "blob", "bytes", "mark", "records", "threw_class"]
    } else {
        &["path", "type", "size", "blob", "bytes", "mark", "records"]
    };
    exactly(v, member_list)?;
    if threw {
        g("threw_class")?.as_str()?;
    }
    let path = canonical_base64(g("path")?.as_str()?)?;
    let mode = match g("type")?.as_str()? {
        "regular" => FileMode::Regular,
        "executable" => FileMode::Executable,
        "other" => FileMode::Other,
        _ => return None,
    };
    let size = whole(g("size")?)?;
    let bytes = match (mode, g("bytes")?, g("blob")?) {
        (FileMode::Other, Value::Null, Value::Null) => Vec::new(),
        (FileMode::Other, Value::Null, Value::Str(b)) if lower_hex(b, 40) => Vec::new(),
        (FileMode::Regular | FileMode::Executable, Value::Str(s), Value::Str(b)) if lower_hex(b, 40) => {
            let bytes = canonical_base64(s)?;
            if bytes.len() != size {
                return None;
            }
            bytes
        }
        _ => return None,
    };
    let Value::Arr(rs) = g("records")? else {
        return None;
    };
    // H8(b): an `other` entry of size 0 (its bytes null, above) and no records; a mark only on an entry of no records
    // (`threw_class` exactly with parse_threw and walk_threw is held by the member list above).
    if (mode == FileMode::Other && (size != 0 || !rs.is_empty())) || (mark.is_some() && !rs.is_empty()) {
        return None;
    }
    let mut goals: Vec<&str> = Vec::new();
    // Each record with its root's format marker; a cut record has none of its own to be cut against.
    let mut records: Vec<(ParseRecord, Option<Option<usize>>)> = Vec::new();
    let mut first_nodes: Option<Vec<Node>> = None;
    for (i, r) in rs.iter().enumerate() {
        goals.push(r.get("goal")?.as_str()?);
        let rec = if let Some(j) = r.get("same_as") {
            // T6 and the cut's expansion: {goal, same_as, format}, same_as an earlier index of the same entry naming
            // a record written whole; the record there with its root's format set to `format`, which differs from
            // the whole record's own. TsIngest reads no format, so the expansion is the record itself.
            let c = exactly(r, &["goal", "same_as", "format"])?;
            let j = whole(j)?;
            let format = whole(json::get(c, "format")?)?;
            if j >= i {
                return None;
            }
            let (whole_record, Some(own)) = &records[j] else {
                return None;
            };
            if *own == Some(format) {
                return None;
            }
            (whole_record.clone(), None)
        } else {
            let (rec, format, nodes) = record_form(r, pinned, names, unread)?;
            if i == 0 {
                first_nodes = Some(nodes);
            }
            (rec, Some(format))
        };
        records.push(rec);
    }
    // H3: none, or exactly the suffix's goals by the pinned table, in its order.
    if !goals.is_empty() {
        let want = suffix(&path).and_then(|x| pinned.goals.iter().find(|(s, _)| s.as_slice() == x))?;
        if want.1.len() != goals.len() || want.1.iter().zip(&goals).any(|(a, b)| a != b) {
            return None;
        }
    }
    let mut records: Vec<ParseRecord> = records.into_iter().map(|(r, _)| r).collect();
    let records = match records.len() {
        0 => Records::Zero,
        1 => Records::One(records.remove(0)),
        2 => {
            let second = records.remove(1);
            Records::Two(records.remove(0), second)
        }
        _ => return None,
    };
    Some((path, Entry::File { mode, bytes, records }, first_nodes))
}

/// One node of the form: [kind number, flags, pos, start, end, parent_index, member_index, index_in_member,
/// [[key_index, value], ...]], at index `i` of its table. The root (index 0) has parent_index -1 and member_index and
/// index_in_member null; every other node a parent before it and a member_index in the names line's range, its
/// index_in_member null or a whole number. The kind is a number of the head's kinds table (equal to the pinned
/// copy's by H1); no bit of a cache mask is set; every extra key index is in range, once in the node's pairs (T28),
/// and its value a scalar.
fn node_form(n: &Value, i: usize, pinned: &Pinned, names: &Names) -> Option<Node> {
    let Value::Arr(f) = n else {
        return None;
    };
    let [kind, flags, pos, start, end, parent, member, index, extra] = f.as_slice() else {
        return None;
    };
    let kind = whole(kind)?;
    if !pinned.kinds.iter().any(|(k, _)| *k == kind) {
        return None;
    }
    let flags = whole(flags)?;
    if pinned.masks.iter().any(|m| flags & m != 0) {
        return None;
    }
    let (parent, member, index_in_member) = if i == 0 {
        match (parent, member, index) {
            (Value::Int(p), Value::Null, Value::Null) if p == "-1" => (None, None, None),
            _ => return None,
        }
    } else {
        let p = whole(parent).filter(|&p| p < i)?;
        let m = whole(member).filter(|&m| m < names.member_names.len())?;
        let x = match index {
            Value::Null => None,
            x => Some(whole(x)?),
        };
        (Some(p), Some(m), x)
    };
    let Value::Arr(ex) = extra else {
        return None;
    };
    let mut pairs = Vec::new();
    for p in ex {
        let Value::Arr(p) = p else {
            return None;
        };
        let [k, x] = p.as_slice() else {
            return None;
        };
        let k = whole(k).filter(|&k| k < names.extra_keys.len())?;
        if !scalar(x) {
            return None;
        }
        pairs.push((k, x.clone()));
    }
    // T28: a node's extra pairs hold each key index once.
    let mut keys: Vec<usize> = pairs.iter().map(|(k, _)| *k).collect();
    keys.sort_unstable();
    if keys.windows(2).any(|w| w[0] == w[1]) {
        return None;
    }
    Some(Node {
        kind,
        flags,
        pos: whole(pos)?,
        start: whole(start)?,
        end: whole(end)?,
        parent,
        member,
        index_in_member,
        extra: pairs,
    })
}

/// D3 and T12, a record written whole: {goal, diagnostics, line_starts, depth, nodes, members_unread} and no other
/// member (no `missing`, no `error_marks`); TsIngest's `ParseRecord`, the node table held to the root, the hold and
/// H4, positions by D6; with its root's format marker (a whole number, or none).
#[cfg(test)]
fn record_form(
    r: &Value,
    pinned: &Pinned,
    names: &Names,
    unread: &mut Vec<String>,
) -> Option<(ParseRecord, Option<usize>, Vec<Node>)> {
    let m = exactly(r, &["goal", "diagnostics", "line_starts", "depth", "nodes", "members_unread"])?;
    let g = |n: &str| json::get(m, n).unwrap_or(&NULL);
    let mut diags = Vec::new();
    let mut spans = Vec::new();
    let Value::Arr(ds) = g("diagnostics") else {
        return None;
    };
    for d in ds {
        let d = whole_list(d)?;
        let [code, start, length] = d.as_slice() else {
            return None;
        };
        diags.push((*code, *start));
        spans.push((*start, start.checked_add(*length)?));
    }
    let Value::Arr(table) = g("nodes") else {
        return None;
    };
    if table.is_empty() {
        return None;
    }
    let mut nodes: Vec<Node> = Vec::with_capacity(table.len());
    for (i, n) in table.iter().enumerate() {
        let node = node_form(n, i, pinned, names)?;
        if let Some(mi) = node.member {
            // HOOK (h3): a node's parent kind and member held to the double-held pairs; a pair of it is
            // frameUnreadable. The parent stands before the node (node_form).
            let parent_kind = nodes.get(node.parent?)?.kind;
            if hook_double_held(pinned, parent_kind, &names.member_names[mi]) {
                return None;
            }
        }
        nodes.push(node);
    }
    // T20: the source file node repeats nothing of its entry.
    if nodes[0].extra.iter().any(|(k, _)| ROOT_REPEATS.contains(&names.extra_keys[*k].as_str())) {
        return None;
    }
    let format = nodes[0]
        .extra
        .iter()
        .find(|(k, _)| names.extra_keys[*k] == FORMAT_KEY)
        .and_then(|(_, x)| whole(x));
    if !held(&nodes) {
        return None;
    }
    // H4 and H8(a): the record's `depth` is the largest depth its node table's parent indices give (the source file
    // node at depth 0; each node one deeper than its parent, which stands before it). The table is in pre-order: every
    // node after the first has for its parent the node just before it or an ancestor of that node (`open`, the chain
    // from the root to the node before, is cut back to the parent; a parent not on it is refused).
    let mut node_depths: Vec<usize> = Vec::with_capacity(nodes.len());
    let mut open: Vec<usize> = Vec::new();
    for (i, n) in nodes.iter().enumerate() {
        node_depths.push(n.parent.map_or(Some(0), |p| node_depths.get(p).map(|d| d + 1))?);
        if let Some(p) = n.parent {
            while open.last().is_some_and(|&a| a != p) {
                open.pop();
            }
            open.last()?;
        }
        open.push(i);
    }
    if node_depths.iter().max().copied() != whole(g("depth")) {
        return None;
    }
    let mut positions = Vec::new();
    for n in &nodes {
        positions.extend([n.pos, n.start, n.end]);
    }
    for (s, e) in spans {
        positions.push(s);
        positions.push(e);
    }
    let Value::Arr(us) = g("members_unread") else {
        return None;
    };
    for u in us {
        let Value::Arr(p) = u else {
            return None;
        };
        let [Value::Str(name), count] = p.as_slice() else {
            return None;
        };
        whole(count)?;
        unread.push(name.clone());
    }
    // HOOK (h1): the record's missing nodes, computed from the node table.
    let missing_nodes = hook_missing_nodes(pinned, &nodes);
    // HOOK (h2): the record's error marks, computed from the node table.
    let error_marks = hook_error_marks(pinned, &nodes);
    let rec = ParseRecord {
        diagnostics: diags,
        error_marks,
        missing_nodes,
        line_starts: whole_list(g("line_starts"))?,
        depth: whole(g("depth"))?,
        positions,
    };
    Some((rec, format, nodes))
}

/// T26 (b), the hold: for each parent and member, exactly one node with a null index_in_member, or nodes whose
/// indices are 0, 1, 2 and so on in the table's order with no gap. The state of each (parent, member) pair is kept
/// in a map keyed by the pair (the next index a list awaits, or none for a member of one node), so the hold is read
/// in time proportional to the record's nodes.
fn held(nodes: &[Node]) -> bool {
    let mut holds: HashMap<(usize, usize), Option<usize>> = HashMap::with_capacity(nodes.len());
    for n in nodes.iter().skip(1) {
        let (Some(parent), Some(member)) = (n.parent, n.member) else {
            return false;
        };
        match (holds.get_mut(&(parent, member)), n.index_in_member) {
            (None, None) => {
                holds.insert((parent, member), None);
            }
            (None, Some(0)) => {
                holds.insert((parent, member), Some(1));
            }
            (Some(Some(next)), Some(x)) if x == *next => *next += 1,
            _ => return false,
        }
    }
    true
}

/// The columns of a node the marks read.
fn rows(nodes: &[Node]) -> Vec<NodeRow> {
    nodes.iter().map(|n| NodeRow { kind: n.kind, flags: n.flags, pos: n.pos, start: n.start, end: n.end }).collect()
}

/// The marked place (h1): the record's missing nodes' offsets from its node table (M1, by ZERO-WIDTH-KINDS).
fn hook_missing_nodes(pinned: &Pinned, nodes: &[Node]) -> Vec<usize> {
    marks::missing_nodes(&rows(nodes), &pinned.sets)
}

/// The marked place (h2): the record's error marks' offsets from its node table (M2, by ERROR-FLAG).
fn hook_error_marks(pinned: &Pinned, nodes: &[Node]) -> Vec<usize> {
    marks::error_marks(&rows(nodes), &pinned.sets)
}

/// The marked place (h3): whether a node's parent kind and member make a pair of DOUBLE-HELD (T26 c).
fn hook_double_held(pinned: &Pinned, parent_kind: usize, member_name: &str) -> bool {
    marks::double_held_member(parent_kind, member_name, &pinned.sets).is_err()
}

/// H8(e): base64 in its one spelling: padded standard base64 (base64::decode) whose unused bits are zero.
fn canonical_base64(s: &str) -> Option<Vec<u8>> {
    let out = base64::decode(s)?;
    let b = s.as_bytes();
    let unused = match (b.len() >= 4, b.ends_with(b"=="), b.ends_with(b"=")) {
        (false, _, _) => return Some(out),
        (true, true, _) => base64_sextet(b[b.len() - 3])? & 0x0f,
        (true, false, true) => base64_sextet(b[b.len() - 2])? & 0x03,
        _ => 0,
    };
    (unused == 0).then_some(out)
}

fn base64_sextet(c: u8) -> Option<u8> {
    match c {
        b'A'..=b'Z' => Some(c - b'A'),
        b'a'..=b'z' => Some(c - b'a' + 26),
        b'0'..=b'9' => Some(c - b'0' + 52),
        b'+' => Some(62),
        b'/' => Some(63),
        _ => None,
    }
}

/// D3's scalar member: a text (D7: a string, or `units` of a text that is not well-formed), a number, a truth value.
fn scalar(v: &Value) -> bool {
    match v {
        Value::Str(_) | Value::Int(_) | Value::Bool(_) => true,
        Value::Obj(_) => units(v).is_some(),
        _ => false,
    }
}

/// D7: {"units": [...]}, each unit exactly four lower-case hex digits, the units NOT well-formed UTF-16.
fn units(v: &Value) -> Option<Vec<u16>> {
    let m = exactly(v, &["units"])?;
    let Value::Arr(a) = &m[0].1 else {
        return None;
    };
    let mut out = Vec::new();
    for u in a {
        let s = u.as_str()?;
        if !lower_hex(s, 4) {
            return None;
        }
        out.push(u16::from_str_radix(s, 16).ok()?);
    }
    if char::decode_utf16(out.iter().copied()).all(|c| c.is_ok()) {
        return None;
    }
    Some(out)
}
#[cfg(test)]
mod tests {
    //! Every expectation below was written by hand from the snapshot document's frozen form (its sections 7 to 12
    //! over the earlier ones) and the reader's page for the load (L1 to L6) before this module's code, and summed:
    //! one test for each refusal of the head, the names line, the node, the record and the stop line, and one
    //! control each. The documents are the control's lines with one replacement and a fresh trailer, or the stop
    //! document's; the pinned copy is a small one of the copy's own form written here.

    use super::*;

    const KINDS: &str =
        r#"[[0,"Unknown"],[1,"EndOfFileToken"],[80,"Identifier"],[245,"ExpressionStatement"],[273,"ImportDeclaration"],[279,"ExportDeclaration"],[308,"SourceFile"]]"#;
    const FLAGS: &str = r#"[[0,"None"],[262144,"ThisNodeHasError"],[1048576,"ThisNodeOrAnySubNodesHasError"]]"#;
    const GOALS: &str = r#"[[".js",["script","module"]],[".mjs",["module"]]]"#;
    const DROPPED: &str =
        r#"[{"member":"id","reason":"a cache"},{"flags_mask":1048576,"reason":"a cache bit"},{"rule":"no_taken_form","reason":"a rule"}]"#;
    const DIGEST: &str = "569177652966bd528c319171c7dd22860dbf72bde116cbc4f644f1d02bb12e39";

    fn h1() -> String {
        format!(
            r#""schema":"openpremise.js-snapshot/v1","runtime":"v24.22.3","compiler":"6.0.3","compiler_sha256":"{DIGEST}","kinds":{KINDS},"node_flags":{FLAGS},"goals":{GOALS},"dropped_members":{DROPPED}"#,
        )
    }

    fn pinned_text() -> String {
        format!(r#"{{"planted":"a test copy",{}}}"#, h1())
    }

    const ZW: &str = r#"{"set":"ZERO-WIDTH-KINDS","about":"a","entries":[{"name":"SourceFile","why":"w"},{"name":"EndOfFileToken","why":"w"}]}"#;
    const EF: &str = r#"{"set":"ERROR-FLAG","about":"a","entries":[{"name":"ThisNodeHasError","why":"w"}]}"#;
    const DH: &str = r#"{"set":"DOUBLE-HELD","about":"a","entries":[{"kind":"SourceFile","member":"externalModuleIndicator","first_key":"statements","why":"w"},{"kind":"ImportDeclaration","member":"attributes","first_key":"assertClause","why":"w"},{"kind":"ExportDeclaration","member":"attributes","first_key":"assertClause","why":"w"}]}"#;
    const MU: &str = r#"{"set":"MEMBERS-UNREAD","about":"a","entries":[{"name":"externalModuleIndicator","why":"w"},{"name":"attributes","why":"w"},{"name":"planted_unread_member","why":"w"}]}"#;

    fn test_sets() -> Sets {
        let h = pinned_text();
        sets::sets_from_bytes(h.as_bytes(), ZW.as_bytes(), EF.as_bytes(), DH.as_bytes(), MU.as_bytes())
            .expect("the test sets set up")
    }

    fn pinned() -> Pinned {
        pinned_from_bytes(pinned_text().as_bytes(), test_sets()).expect("the test pinned copy reads")
    }

    fn bounds() -> Bounds {
        Bounds {
            path_bytes: 64,
            file_bytes: 1 << 20,
            tree_depth: 64,
            json_depth: 64,
            file_count: 64,
            total_bytes: 1 << 28,
        }
    }

    const README: &str = r#"{"path":"UkVBRE1FLm1k","type":"regular","size":7,"blob":"8178c76d627cade75005b40711b92f4177bc6cfc","bytes":"cmVhZG1lCg==","mark":null,"records":[]}"#;
    const AJS: &str = r#"{"path":"YS5qcw==","type":"regular","size":3,"blob":"6c650fc54be1b7583ab5e28f21c466928ab9488b","bytes":"eDsK","mark":null,"records":[{"goal":"script","diagnostics":[],"line_starts":[0,3],"depth":2,"nodes":[[308,0,0,0,3,-1,null,null,[[0,1]]],[245,0,0,0,2,0,0,0,[]],[80,0,0,0,1,1,1,null,[[1,"x"]]],[1,0,2,2,3,0,2,null,[]]],"members_unread":[]},{"goal":"module","same_as":0,"format":99}]}"#;
    const NAMES: &str = r#"{"names":{"member_names":["statements","expression","endOfFileToken"],"extra_keys":["impliedNodeFormat","escapedText"]}}"#;

    fn head(counts: &str) -> String {
        format!("{{{},{counts}}}", h1())
    }

    const COUNTS: &str = r#""members":2,"content_bytes":10,"computed_tree":null"#;
    const NONE: &str = r#""members":0,"content_bytes":0,"computed_tree":null"#;

    fn control_body() -> String {
        format!("{}\n{README}\n{AJS}\n{NAMES}\n", head(COUNTS))
    }

    fn with_trailer(body: &str) -> Vec<u8> {
        let mut b = body.as_bytes().to_vec();
        b.extend(format!("{{\"sha256\":\"{}\"}}\n", sha256::hex(&b)).into_bytes());
        b
    }

    fn edited(body: &str, edits: &[(&str, &str)]) -> String {
        let mut s = body.to_string();
        for (from, to) in edits {
            assert_eq!(s.matches(from).count(), 1, "the replacement {from:?} is not of one place");
            s = s.replacen(from, to, 1);
        }
        s
    }

    fn run(body: &str) -> Loaded {
        load(&with_trailer(body), &pinned(), bounds())
    }

    fn faulted(edits: &[(&str, &str)]) -> Loaded {
        run(&edited(&control_body(), edits))
    }

    fn rec(depth: usize, positions: &[usize]) -> ParseRecord {
        ParseRecord {
            diagnostics: vec![],
            error_marks: vec![],
            missing_nodes: vec![],
            line_starts: vec![0, 3],
            depth,
            positions: positions.to_vec(),
        }
    }

    /// The control's two entries: README.md data, a.js under both goals, the second its first expanded.
    fn control_with(r: ParseRecord) -> Loaded {
        Loaded::Input(Input {
            entries: vec![
                (
                    b"README.md".to_vec(),
                    Entry::File { mode: FileMode::Regular, bytes: b"readme\n".to_vec(), records: Records::Zero },
                ),
                (
                    b"a.js".to_vec(),
                    Entry::File { mode: FileMode::Regular, bytes: b"x;\n".to_vec(), records: Records::Two(r.clone(), r) },
                ),
            ],
            bounds: bounds(),
        })
    }

    fn control() -> Loaded {
        control_with(rec(2, &[0, 0, 3, 0, 0, 2, 0, 0, 1, 2, 2, 3]))
    }

    const F: Loaded = Loaded::Stop(Stop::FrameUnreadable);
    const O: Loaded = Loaded::Stop(Stop::OtherRelease);

    // C1, the head: eleven members, H1 against the pinned copy, dropped_members held first to its three shapes.

    #[test]
    fn c1_control() {
        assert_eq!(run(&control_body()), control());
    }

    #[test]
    fn c1_constants_is_one_member_more() {
        let to = r#""members":2,"constants":{"members":65536,"bytes":268435456,"parse_bytes":1048576},"#;
        assert_eq!(faulted(&[(r#""members":2,"#, to)]), F);
    }

    #[test]
    fn c1_member_missing() {
        assert_eq!(faulted(&[(r#","computed_tree":null"#, "")]), F);
    }

    #[test]
    fn c1_computed_tree_carried() {
        let tree = r#""computed_tree":"0123456789abcdef0123456789abcdef01234567""#;
        assert_eq!(faulted(&[(r#""computed_tree":null"#, tree)]), control());
        assert_eq!(faulted(&[(r#""computed_tree":null"#, r#""computed_tree":"none""#)]), F);
    }

    #[test]
    fn c1_h1_value_is_other_release() {
        assert_eq!(faulted(&[(r#""compiler":"6.0.3""#, r#""compiler":"6.0.4""#)]), O);
        assert_eq!(faulted(&[(r#""runtime":"v24.22.3""#, r#""runtime":"v24.22.4""#)]), O);
        assert_eq!(faulted(&[(r#"[308,"SourceFile"]"#, r#"[308,"SourceFile"],[309,"Bundle"]"#)]), O);
        assert_eq!(faulted(&[(r#"[262144,"ThisNodeHasError"]"#, r#"[262144,"Other"]"#)]), O);
        assert_eq!(faulted(&[(r#"[".mjs",["module"]]"#, r#"[".mjs",["script"]]"#)]), O);
        assert_eq!(faulted(&[(r#""reason":"a cache bit""#, r#""reason":"another""#)]), O);
        assert_eq!(faulted(&[(DIGEST, &"0".repeat(64))]), O);
    }

    #[test]
    fn c1_h1_shape_is_other_release() {
        assert_eq!(faulted(&[(GOALS, r#"{".js":["script","module"]}"#)]), O);
    }

    #[test]
    fn c1_schema_first() {
        let other = r#""schema":"openpremise.js-snapshot/v2""#;
        assert_eq!(faulted(&[(r#""schema":"openpremise.js-snapshot/v1""#, other)]), O);
        // read before the member count: another schema with one member more is another release
        assert_eq!(faulted(&[(r#""schema":"openpremise.js-snapshot/v1""#, other), (r#""members":2,"#, r#""members":2,"x":1,"#)]), O);
    }

    #[test]
    fn c1_dropped_fourth_shape() {
        let fourth = r#"{"rule":"no_taken_form","reason":"a rule"},{"bits":4,"reason":"a fourth"}"#;
        assert_eq!(faulted(&[(r#"{"rule":"no_taken_form","reason":"a rule"}"#, fourth)]), F);
        let two_keys = r#"{"member":"id","rule":"r","reason":"a cache"}"#;
        assert_eq!(faulted(&[(r#"{"member":"id","reason":"a cache"}"#, two_keys)]), F);
        let no_reason = r#"{"member":"id"}"#;
        assert_eq!(faulted(&[(r#"{"member":"id","reason":"a cache"}"#, no_reason)]), F);
        let mask_text = r#"{"flags_mask":"1048576","reason":"a cache bit"}"#;
        assert_eq!(faulted(&[(r#"{"flags_mask":1048576,"reason":"a cache bit"}"#, mask_text)]), F);
        let reason_number = r#"{"member":"id","reason":7}"#;
        assert_eq!(faulted(&[(r#"{"member":"id","reason":"a cache"}"#, reason_number)]), F);
        assert_eq!(faulted(&[(DROPPED, r#"{"member":"id"}"#)]), F);
    }

    #[test]
    fn c1_dropped_shape_before_h1() {
        let fourth = r#"{"rule":"no_taken_form","reason":"a rule"},{"bits":4,"reason":"a fourth"}"#;
        let edits = [(r#""compiler":"6.0.3""#, r#""compiler":"6.0.4""#), (r#"{"rule":"no_taken_form","reason":"a rule"}"#, fourth)];
        assert_eq!(faulted(&edits), F);
    }

    #[test]
    fn c1_counts_by_h2() {
        assert_eq!(faulted(&[(r#""members":2,"#, r#""members":3,"#)]), F);
        assert_eq!(faulted(&[(r#""content_bytes":10"#, r#""content_bytes":9"#)]), F);
    }

    #[test]
    fn c1_pinned_copy_form() {
        assert!(pinned_from_bytes(pinned_text().as_bytes(), test_sets()).is_ok());
        let with_constants = pinned_text().replacen(
            r#""planted":"a test copy","#,
            r#""planted":"a test copy","constants":{"members":65536,"bytes":268435456,"parse_bytes":1048576},"#,
            1,
        );
        assert!(pinned_from_bytes(with_constants.as_bytes(), test_sets()).is_err());
        let no_dropped = pinned_text().replacen(&format!(r#","dropped_members":{DROPPED}"#), "", 1);
        assert!(pinned_from_bytes(no_dropped.as_bytes(), test_sets()).is_err());
        let fourth = pinned_text().replacen(r#"{"member":"id","reason":"a cache"}"#, r#"{"bits":4,"reason":"x"}"#, 1);
        assert!(pinned_from_bytes(fourth.as_bytes(), test_sets()).is_err());
        // one home for H6's set: a pinned copy that carries a members_unread list of its own is a setup fault
        let with_unread = pinned_text().replacen(
            r#""planted":"a test copy","#,
            r#""planted":"a test copy","members_unread":[["planted_unread_member","planted"]],"#,
            1,
        );
        assert!(pinned_from_bytes(with_unread.as_bytes(), test_sets()).is_err());
    }

    // C2, the names line: read first, directly before the trailer and nowhere else, each name once, every index in
    // range, a stop document's tables empty.

    #[test]
    fn c2_names_absent() {
        assert_eq!(faulted(&[(&format!("{NAMES}\n"), "")]), F);
        // H8 (c), schema first: absent and another schema is another release, the schema read before the names line
        let other = r#""schema":"openpremise.js-snapshot/v2""#;
        assert_eq!(faulted(&[(&format!("{NAMES}\n"), ""), (r#""schema":"openpremise.js-snapshot/v1""#, other)]), O);
        // and elsewhere with another schema likewise
        let moved = [(&format!("{NAMES}\n") as &str, ""), (README, &format!("{NAMES}\n{README}") as &str)];
        let s = edited(&edited(&control_body(), &moved), &[(r#""schema":"openpremise.js-snapshot/v1""#, other)]);
        assert_eq!(run(&s), O);
    }

    #[test]
    fn c2_names_elsewhere() {
        let moved = format!("{NAMES}\n{README}\n");
        assert_eq!(faulted(&[(&format!("{NAMES}\n"), ""), (&format!("{README}\n"), &moved)]), F);
        let twice = format!("{NAMES}\n{README}\n");
        assert_eq!(faulted(&[(&format!("{README}\n"), &twice)]), F);
    }

    #[test]
    fn c2_name_twice() {
        let m = r#"["statements","expression","endOfFileToken","statements"]"#;
        assert_eq!(faulted(&[(r#"["statements","expression","endOfFileToken"]"#, m)]), F);
        let x = r#"["impliedNodeFormat","escapedText","escapedText"]"#;
        assert_eq!(faulted(&[(r#"["impliedNodeFormat","escapedText"]"#, x)]), F);
    }

    #[test]
    fn c2_index_out_of_range() {
        assert_eq!(faulted(&[("[1,0,2,2,3,0,2,null,[]]", "[1,0,2,2,3,0,3,null,[]]")]), F);
        assert_eq!(faulted(&[(r#"[[1,"x"]]"#, r#"[[2,"x"]]"#)]), F);
    }

    #[test]
    fn c2_names_line_form() {
        let more = r#"{"names":{"member_names":["statements","expression","endOfFileToken"],"extra_keys":["impliedNodeFormat","escapedText"],"x":[]}}"#;
        assert_eq!(faulted(&[(NAMES, more)]), F);
        let not_text = r#"["statements","expression",3]"#;
        assert_eq!(faulted(&[(r#"["statements","expression","endOfFileToken"]"#, not_text)]), F);
        assert_eq!(faulted(&[(NAMES, &format!("{{\"names\":{{\"member_names\":[],\"extra_keys\":[]}},\"x\":1}}"))]), F);
    }

    #[test]
    fn c2_unused_names_load() {
        let m = r#"["statements","expression","endOfFileToken","arguments"]"#;
        assert_eq!(faulted(&[(r#"["statements","expression","endOfFileToken"]"#, m)]), control());
    }

    // C5 (and C2's stop clause), the stop document: head, stop line, empty names line, trailer.

    const STOP: &str = r#"{"stop":"frameUnreadable","detail":"a frame fault"}"#;
    const EMPTY_NAMES: &str = r#"{"names":{"member_names":[],"extra_keys":[]}}"#;

    fn stop_body() -> String {
        format!("{}\n{STOP}\n{EMPTY_NAMES}\n", head(NONE))
    }

    fn stopped(edits: &[(&str, &str)]) -> Loaded {
        run(&edited(&stop_body(), edits))
    }

    #[test]
    fn c5_stop_control() {
        assert_eq!(stopped(&[]), F);
        // the detail is dropped: another detail, the same reading
        assert_eq!(stopped(&[("a frame fault", "another sentence")]), F);
    }

    #[test]
    fn c5_stop_head_is_read() {
        assert_eq!(stopped(&[(r#""compiler":"6.0.3""#, r#""compiler":"6.0.4""#)]), O);
    }

    #[test]
    fn c5_stop_other_word_or_shape() {
        for to in [
            r#"{"stop":"tooManyFiles","detail":"a frame fault"}"#,
            r#"{"stop":"otherRelease","detail":"a frame fault"}"#,
            r#"{"stop":{"name":"frameUnreadable"}}"#,
            r#"{"stop":"frameUnreadable"}"#,
            r#"{"stop":"frameUnreadable","detail":"a frame fault","count":1}"#,
            r#"{"stop":"frameUnreadable","detail":7}"#,
            r#"{"stop":"frameUnreadable","detail":null}"#,
        ] {
            assert_eq!(stopped(&[(STOP, to)]), F);
        }
    }

    #[test]
    fn c2_stop_tables_not_empty() {
        assert_eq!(stopped(&[(EMPTY_NAMES, NAMES)]), F);
        assert_eq!(stopped(&[(EMPTY_NAMES, r#"{"names":{"member_names":[],"extra_keys":["text"]}}"#)]), F);
    }

    // C3, the node.

    #[test]
    fn c3_tuple_form() {
        assert_eq!(faulted(&[("[1,0,2,2,3,0,2,null,[]]", "[1,0,2,2,3,0,2,null]")]), F);
        assert_eq!(faulted(&[("[1,0,2,2,3,0,2,null,[]]", "[1,0,2,2,3,0,2,null,[],0]")]), F);
        assert_eq!(faulted(&[("[1,0,2,2,3,0,2,null,[]]", "[1,0,2,2,3,0,2,null,{}]")]), F);
        assert_eq!(faulted(&[("[1,0,2,2,3,0,2,null,[]]", r#"[1,0,2,2,3,0,"endOfFileToken",null,[]]"#)]), F);
        assert_eq!(faulted(&[(r#"[[1,"x"]]"#, r#"[["1","x"]]"#)]), F);
        assert_eq!(faulted(&[(r#"[[1,"x"]]"#, r#"[[1,"x",2]]"#)]), F);
        assert_eq!(faulted(&[(r#"[[1,"x"]]"#, "[[1,null]]")]), F);
    }

    #[test]
    fn c3_kind_of_the_table() {
        assert_eq!(faulted(&[("[1,0,2,2,3,0,2,null,[]]", "[2,0,2,2,3,0,2,null,[]]")]), F);
    }

    #[test]
    fn c3_flags_cache_bit() {
        assert_eq!(faulted(&[("[1,0,2,2,3,0,2,null,[]]", "[1,1048576,2,2,3,0,2,null,[]]")]), F);
        assert_eq!(faulted(&[("[1,0,2,2,3,0,2,null,[]]", "[1,1048577,2,2,3,0,2,null,[]]")]), F);
        // a bit no mask covers is written as the compiler gives it; 262145 carries ThisNodeHasError (262144), so the
        // wired h2 gives the node an error mark at its start 2
        let mut r = rec(2, &[0, 0, 3, 0, 0, 2, 0, 0, 1, 2, 2, 3]);
        r.error_marks = vec![2];
        assert_eq!(faulted(&[("[1,0,2,2,3,0,2,null,[]]", "[1,262145,2,2,3,0,2,null,[]]")]), control_with(r));
    }

    #[test]
    fn c3_root() {
        let root = "[308,0,0,0,3,-1,null,null,[[0,1]]]";
        assert_eq!(faulted(&[(root, "[308,0,0,0,3,null,null,null,[[0,1]]]")]), F);
        assert_eq!(faulted(&[(root, "[308,0,0,0,3,-1,0,null,[[0,1]]]")]), F);
        assert_eq!(faulted(&[(root, "[308,0,0,0,3,-1,null,0,[[0,1]]]")]), F);
        assert_eq!(faulted(&[(root, "[308,0,0,0,3,-2,null,null,[[0,1]]]")]), F);
    }

    #[test]
    fn c3_only_the_root() {
        assert_eq!(faulted(&[("[1,0,2,2,3,0,2,null,[]]", "[1,0,2,2,3,-1,null,null,[]]")]), F);
        assert_eq!(faulted(&[("[1,0,2,2,3,0,2,null,[]]", "[1,0,2,2,3,-1,2,null,[]]")]), F);
        assert_eq!(faulted(&[("[1,0,2,2,3,0,2,null,[]]", "[1,0,2,2,3,0,null,null,[]]")]), F);
    }

    #[test]
    fn c3_the_hold() {
        // a list of two in order loads
        let two = "[245,0,0,0,2,0,0,0,[]],[80,0,0,0,1,1,1,null,[[1,\"x\"]]],[245,0,2,2,2,0,0,1,[]]";
        // the second ExpressionStatement is zero-width at 2 and of a kind off ZERO-WIDTH-KINDS: the wired h1 gives it
        // as a missing node at 2
        let mut r = rec(2, &[0, 0, 3, 0, 0, 2, 0, 0, 1, 2, 2, 2, 2, 2, 3]);
        r.missing_nodes = vec![2];
        let edits = [("[245,0,0,0,2,0,0,0,[]],[80,0,0,0,1,1,1,null,[[1,\"x\"]]]", two)];
        assert_eq!(faulted(&edits), control_with(r));
        // a gap
        let gap = two.replacen("[245,0,2,2,2,0,0,1,[]]", "[245,0,2,2,2,0,0,2,[]]", 1);
        assert_eq!(faulted(&[(edits[0].0, &gap)]), F);
        // out of order
        let swapped = "[245,0,0,0,2,0,0,1,[]],[80,0,0,0,1,1,1,null,[[1,\"x\"]]],[245,0,2,2,2,0,0,0,[]]";
        assert_eq!(faulted(&[(edits[0].0, swapped)]), F);
        // a list not from 0
        assert_eq!(faulted(&[("[245,0,0,0,2,0,0,0,[]]", "[245,0,0,0,2,0,0,1,[]]")]), F);
        // two nulls under one member
        let nulls = "[1,0,2,2,3,0,2,null,[]],[1,0,3,3,3,0,2,null,[]]";
        assert_eq!(faulted(&[("[1,0,2,2,3,0,2,null,[]]", nulls)]), F);
        // a null and an index under one member
        let mixed = "[245,0,0,0,2,0,0,0,[]],[80,0,0,0,1,1,1,null,[[1,\"x\"]]],[245,0,2,2,2,0,0,null,[]]";
        assert_eq!(faulted(&[(edits[0].0, mixed)]), F);
        // the same member name under two parents is two holds
        let other_parent = "[80,0,0,0,1,1,0,null,[[1,\"x\"]]]";
        let r = rec(2, &[0, 0, 3, 0, 0, 2, 0, 0, 1, 2, 2, 3]);
        assert_eq!(faulted(&[("[80,0,0,0,1,1,1,null,[[1,\"x\"]]]", other_parent)]), control_with(r));
    }

    #[test]
    fn c3_root_repeats_nothing() {
        for name in ["text", "fileName", "path", "resolvedPath", "originalFileName"] {
            let keys = format!(r#"["impliedNodeFormat","escapedText","{name}"]"#);
            let edits = [
                (r#"["impliedNodeFormat","escapedText"]"#, keys.as_str()),
                ("[308,0,0,0,3,-1,null,null,[[0,1]]]", "[308,0,0,0,3,-1,null,null,[[0,1],[2,\"x;\\n\"]]]"),
            ];
            assert_eq!(faulted(&edits), F, "{name}");
        }
        // a `text` on another node is written as before
        let edits = [
            (r#"["impliedNodeFormat","escapedText"]"#, r#"["impliedNodeFormat","escapedText","text"]"#),
            ("[80,0,0,0,1,1,1,null,[[1,\"x\"]]]", "[80,0,0,0,1,1,1,null,[[1,\"x\"],[2,\"x\"]]]"),
        ];
        assert_eq!(faulted(&edits), control());
    }

    #[test]
    fn c3_parent_and_depth_unchanged() {
        assert_eq!(faulted(&[("[1,0,2,2,3,0,2,null,[]]", "[1,0,2,2,3,4,2,null,[]]")]), F);
        assert_eq!(faulted(&[("[80,0,0,0,1,1,1,null,", "[80,0,0,0,1,2,1,null,")]), F);
        assert_eq!(faulted(&[(r#""depth":2"#, r#""depth":1"#)]), F);
        // not in pre-order: the end-of-file mark's child after it under the statement
        let late = "[1,0,2,2,3,0,2,null,[]],[80,0,2,2,2,1,1,null,[]]";
        assert_eq!(faulted(&[("[1,0,2,2,3,0,2,null,[]]", late)]), F);
    }

    #[test]
    fn hooks_wired() {
        // a zero-width Identifier (a kind off ZERO-WIDTH-KINDS) carrying ThisNodeHasError: missing at its pos 0 (h1)
        // and an error mark at its start 0 (h2)
        let mut r = rec(2, &[0, 0, 3, 0, 0, 2, 0, 0, 0, 2, 2, 3]);
        r.missing_nodes = vec![0];
        r.error_marks = vec![0];
        let edits = [("[80,0,0,0,1,1,1,null,", "[80,262144,0,0,0,1,1,null,")];
        assert_eq!(faulted(&edits), control_with(r));
        // a listed zero-width kind is no missing node: the end-of-file mark at 3 to 3
        let mut r = rec(2, &[0, 0, 3, 0, 0, 2, 0, 0, 1, 3, 3, 3]);
        r.missing_nodes = vec![];
        assert_eq!(faulted(&[("[1,0,2,2,3,0,2,null,[]]", "[1,0,3,3,3,0,2,null,[]]")]), control_with(r));
    }

    #[test]
    fn h3_double_held_pairs() {
        // (SourceFile, externalModuleIndicator): the end-of-file node's member renamed, under the root: frameUnreadable
        let names = |from: &str, to: &str| NAMES.replacen(from, to, 1);
        let emi = names(r#""endOfFileToken""#, r#""externalModuleIndicator""#);
        assert_eq!(faulted(&[(NAMES, &emi)]), F);
        // (ExpressionStatement, attributes) is no pair (as a JSX element's attributes): read as the control
        let attrs = names(r#""expression""#, r#""attributes""#);
        assert_eq!(faulted(&[(NAMES, &attrs)]), control());
        // (ImportDeclaration, attributes): the parent's kind made ImportDeclaration: frameUnreadable
        assert_eq!(faulted(&[(NAMES, &attrs), ("[245,0,0,0,2,0,0,0,[]]", "[273,0,0,0,2,0,0,0,[]]")]), F);
        // (ImportDeclaration, expression) is no pair
        assert_eq!(faulted(&[("[245,0,0,0,2,0,0,0,[]]", "[273,0,0,0,2,0,0,0,[]]")]), control());
    }

    #[test]
    fn t14_marks_closed() {
        // over_parse_bytes is not a mark of the form
        let m = r#""mark":"over_parse_bytes","records":[]}"#;
        assert_eq!(faulted(&[(r#""mark":null,"records":[]}"#, m)]), F);
    }

    // C4, the record.

    #[test]
    fn c4_no_missing_no_error_marks() {
        assert_eq!(faulted(&[(r#""members_unread":[]"#, r#""members_unread":[],"missing":[]"#)]), F);
        assert_eq!(faulted(&[(r#""members_unread":[]"#, r#""members_unread":[],"error_marks":[]"#)]), F);
        assert_eq!(faulted(&[(r#","members_unread":[]"#, "")]), F);
    }

    #[test]
    fn c4_cut_record() {
        let cut = r#"{"goal":"module","same_as":0,"format":99}"#;
        assert_eq!(faulted(&[(cut, r#"{"goal":"module","same_as":0,"format":1}"#)]), F);
        assert_eq!(faulted(&[(cut, r#"{"goal":"module","same_as":0}"#)]), F);
        assert_eq!(faulted(&[(cut, r#"{"goal":"module","same_as":0,"format":99,"depth":2}"#)]), F);
        assert_eq!(faulted(&[(cut, r#"{"goal":"module","same_as":1,"format":99}"#)]), F);
        assert_eq!(faulted(&[(cut, r#"{"goal":"module","same_as":0,"format":"99"}"#)]), F);
    }

    #[test]
    fn c4_members_unread_by_h6() {
        let inside = r#""members_unread":[["planted_unread_member",2]]"#;
        assert_eq!(faulted(&[(r#""members_unread":[]"#, inside)]), control());
        let outside = r#""members_unread":[["jsDoc",2]]"#;
        assert_eq!(faulted(&[(r#""members_unread":[]"#, outside)]), O);
    }

    // C6, unchanged: the trailer, a key twice, LF only, base64, H2, H3, D7's units.

    #[test]
    fn c6_unchanged() {
        let body = control_body();
        let mut b = with_trailer(&body);
        b.pop();
        assert_eq!(load(&b, &pinned(), bounds()), F);
        assert_eq!(load(body.as_bytes(), &pinned(), bounds()), F);
        let mut wrong = with_trailer(&body);
        let n = wrong.len();
        wrong[n - 4] = if wrong[n - 4] == b'0' { b'1' } else { b'0' };
        assert_eq!(load(&wrong, &pinned(), bounds()), F);
        assert_eq!(faulted(&[(r#""type":"regular","size":7"#, "\"type\":\"regular\",\"type\":\"regular\",\"size\":7")]), F);
        assert_eq!(faulted(&[("\"cmVhZG1lCg==\"", "\"cmVhZG1lCh==\"")]), F);
        assert_eq!(faulted(&[(&format!("{README}\n{AJS}\n"), &format!("{AJS}\n{README}\n"))]), F);
        assert_eq!(faulted(&[(r#"{"goal":"script","diagnostics""#, r#"{"goal":"module","diagnostics""#), (r#"{"goal":"module","same_as""#, r#"{"goal":"script","same_as""#)]), F);
        assert_eq!(faulted(&[(r#"[[1,"x"]]"#, r#"[[1,{"units":["0078"]}]]"#)]), F);
        assert_eq!(faulted(&[(r#"[[1,"x"]]"#, r#"[[1,{"units":["d800"]}]]"#)]), control());
        let mut cr = with_trailer(&body);
        let at = cr.iter().position(|&c| c == b'\n').unwrap();
        cr.insert(at, b'\r');
        assert_eq!(load(&cr, &pinned(), bounds()), F);
    }

    /// A planted record of 200000 nodes (written in words: two hundred thousand): the root, then a list of one
    /// hundred thousand statements under `statements` (indices 0 to 99999), each but the last holding one
    /// identifier under `expression` (a null index): one hundred thousand and one (parent, member) pairs.
    fn long_list() -> (String, Vec<usize>) {
        let statements = 100 * 1000;
        let mut nodes = vec!["[308,0,0,0,3,-1,null,null,[[0,1]]]".to_string()];
        let mut positions = vec![0, 0, 3];
        for i in 0..statements {
            let at = nodes.len();
            nodes.push(format!("[245,0,0,0,2,0,0,{i},[]]"));
            positions.extend([0, 0, 2]);
            if i + 1 < statements {
                nodes.push(format!("[80,0,0,0,1,{at},1,null,[]]"));
                positions.extend([0, 0, 1]);
            }
        }
        assert_eq!(nodes.len(), 200 * 1000);
        (nodes.join(","), positions)
    }

    #[test]
    fn c3_hold_linear_time() {
        // The hold of a record of 200000 nodes is read in time proportional to its nodes: the hold is one pass over
        // a map. The time is printed and not asserted, since a wall clock on a loaded host is no fact about the code.
        let (nodes, positions) = long_list();
        let control_nodes = "[308,0,0,0,3,-1,null,null,[[0,1]]],[245,0,0,0,2,0,0,0,[]],[80,0,0,0,1,1,1,null,[[1,\"x\"]]],[1,0,2,2,3,0,2,null,[]]";
        let doc = with_trailer(&edited(&control_body(), &[(control_nodes, &nodes)]));
        let began = std::time::Instant::now();
        let got = load(&doc, &pinned(), bounds());
        let seconds = began.elapsed().as_secs_f64();
        println!("c3_hold_linear_time: 200000 nodes loaded in {seconds:.3} s");
        assert_eq!(got, control_with(rec(2, &positions)));
    }

    #[test]
    fn c3_t28_key_index_once() {
        // T28: a key index twice in one node's pairs is frameUnreadable, on the root and on any other node, with the
        // same value or another.
        assert_eq!(faulted(&[("[308,0,0,0,3,-1,null,null,[[0,1]]]", "[308,0,0,0,3,-1,null,null,[[0,1],[0,1]]]")]), F);
        assert_eq!(faulted(&[("[80,0,0,0,1,1,1,null,[[1,\"x\"]]]", "[80,0,0,0,1,1,1,null,[[1,\"x\"],[1,\"y\"]]]")]), F);
        assert_eq!(faulted(&[("[1,0,2,2,3,0,2,null,[]]", "[1,0,2,2,3,0,2,null,[[1,\"x\"],[0,1],[1,\"x\"]]]")]), F);
        // two key indices, each once, on one node: as the control
        let edits = [("[80,0,0,0,1,1,1,null,[[1,\"x\"]]]", "[80,0,0,0,1,1,1,null,[[1,\"x\"],[0,1]]]")];
        assert_eq!(faulted(&edits), control());
    }
}
