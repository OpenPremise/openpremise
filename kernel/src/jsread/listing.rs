//! The reader's listing: grammar/TsIngest.lean's `reading` over the load's `Input`, a goal function and the six
//! bounds, by TsIngest's definitions and nothing else. The stop (`stop`: more files than the count bound, then more
//! bytes in all than the total bound, each strict); otherwise every path in the input's order with its answer
//! (`listing`): listed with the LEAST reason whose predicate holds (P1 to P14) and that reason's arguments by
//! `ArgsOf`, or, where none holds, `source` for a path of the eight suffixes and `data` with the entry's bytes for any
//! other. The goal function is a parameter (TsIngest's `GoalFn`): nothing here decides a goal. The reading's written
//! form ("form 0": canonical JSON, keys sorted, no white space, ASCII only, one line feed) is `form0`.

use super::load::{Entry, FileMode, Input, ParseRecord, Records, Stop};
use super::pkg::{read_package_json, PkgOutcome, PkgStep};
use super::text::{self, NoByteOffset};

/// TsIngest's `PathFault`: the seven faults of form of a path, in their order.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum PathFault {
    TooLong,
    Absolute,
    BadSegment,
    Nul,
    Backslash,
    NotUtf8,
    PrefixOfOther,
}

/// TsIngest's `GoalCase`, its argument `c` (the planted goal function's text, or the computed road's structured
/// argument).
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum GoalCase {
    OutsideText(CaseArg),
    TwoTrees(CaseArg),
}

/// A case's argument `c`. On the planted road it is the planted text. On the computed road it is STRUCTURED: one
/// arm word of a closed list (grammar/TsGoal.lean's `G` constructors, one for one) and that arm's arguments as
/// members by name; no sentence.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum CaseArg {
    Text(String),
    Arm(&'static str, Vec<(&'static str, ArgValue)>),
}

/// One member of a structured argument: a path (written as the reading spells paths), a word of a closed list
/// (a kind name, a table value), or an offset.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum ArgValue {
    Path(Vec<u8>),
    Word(String),
    Offset(usize),
}

impl From<&str> for CaseArg {
    fn from(s: &str) -> CaseArg {
        CaseArg::Text(s.to_string())
    }
}

impl From<String> for CaseArg {
    fn from(s: String) -> CaseArg {
        CaseArg::Text(s)
    }
}

/// What the computed road's `goals` member hands up beside `road` and `files`: the start read, whether any source
/// path's walk read none up to the tree's root, whether a hook form in code was met (each closed in its own
/// values), and two counts: the start files below the root the finder passed over, and the files with a hook
/// mention passed over as test files.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct GoalsMember {
    pub files: Vec<(String, String)>,
    pub start: StartSeen,
    pub root_none: bool,
    pub hook_met: HookMet,
    pub starts_below_root: usize,
    pub hooks_passed_over: usize,
    /// the names of the pre and post scripts the package.json shows around each script the start runs
    pub run_scripts_beside: Vec<String>,
    /// each root lock sent and not read as data, with the closed word saying why (its size against the bound, or
    /// another listing)
    pub locks_unread: Vec<(Vec<u8>, String)>,
}

impl GoalsMember {
    /// The member where nothing is read yet: none shown, false, notRead, no count.
    pub fn new(files: Vec<(String, String)>) -> GoalsMember {
        GoalsMember { files, start: StartSeen::None, root_none: false, hook_met: HookMet::NotRead, starts_below_root: 0, hooks_passed_over: 0, run_scripts_beside: Vec::new(), locks_unread: Vec::new() }
    }
}

/// The starts the finders read: none shown; or EVERY shown start (its file, its place, its program, whether that
/// program is Node itself, and the closed word `by` saying why), with what they show for the table's StartShows
/// (`shows` none, flag or hook) and, where one is shown, the file, the form's name and its class that show it.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum StartSeen {
    None,
    Shown { shows: String, by: Option<(Vec<u8>, String, String)>, starts: Vec<StartEntry> },
}

/// One shown start, handed up as data: a start that is not Node itself is the line's refusal, made elsewhere.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct StartEntry {
    pub file: Vec<u8>,
    pub place: String,
    pub program: String,
    pub node: bool,
    pub by: String,
    /// the entry word as written, where node itself starts and an entry word stands
    pub entry: Option<String>,
}

/// Whether a hook registered in code was met: the finder that reads every read source file's script record writes
/// `met` or `notMet`; `notRead` stands only where the input stops and no file is read.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum HookMet {
    NotRead,
    Met,
    NotMet,
}

impl HookMet {
    pub fn word(self) -> &'static str {
        match self {
            HookMet::NotRead => "notRead",
            HookMet::Met => "met",
            HookMet::NotMet => "notMet",
        }
    }
}

/// TsIngest's `UnusableCase`.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum UnusableCase {
    Unreadable,
    NoParseRecord,
}

/// TsIngest's `Place`.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Place {
    First,
    Second,
}

/// TsIngest's `Reason`: the fourteen reasons, in order, each with its typed arguments.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Reason {
    PathForm(PathFault),
    EntryUnusable(UnusableCase),
    NotARegularFile,
    OverSizeBound { bytes: usize, bound: usize },
    NotUtf8 { offset: usize },
    DataReadingFailed(PkgStep),
    ModuleGoalOutsideText(CaseArg),
    DiagnosticReported { code: usize, offset: usize, place: Place },
    ErrorMarkWithoutDiagnostic { offset: usize, place: Place },
    MissingNodeWithoutDiagnostic { offset: usize, place: Place },
    ModuleGoalTwoTrees(CaseArg),
    LineStartsDiffer { index: usize, place: Place },
    PositionWithoutByteOffset { offset: usize, which: NoByteOffset, place: Place },
    TooDeepForTheForm { depth: usize, bound: usize, place: Place },
}

/// TsIngest's `Answer`.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Answer {
    Source,
    Data(Vec<u8>),
    Listed(Reason),
}

/// TsIngest's `reading`: a stop, or every path with its answer, in the input's order.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Reading {
    Stop(Stop),
    Paths(Vec<(Vec<u8>, Answer)>),
}

/// TsIngest's `GoalFn`: from an input and a path to an optional goal case.
pub type GoalFn<'a> = &'a dyn Fn(&Input, &[u8]) -> Option<GoalCase>;

/// TsIngest's `Entry.size`.
fn entry_size(e: &Entry) -> usize {
    match e {
        Entry::Unreadable => 0,
        Entry::File { bytes, .. } => bytes.len(),
    }
}

/// TsIngest's `stop`: the count first, then the bytes in all; each bound strict.
pub fn stop(i: &Input) -> Option<Stop> {
    let count = i.entries.len();
    if i.bounds.file_count < count {
        return Some(Stop::TooManyFiles { count, bound: i.bounds.file_count });
    }
    let total: u128 = i.entries.iter().map(|(_, e)| entry_size(e) as u128).sum();
    if (i.bounds.total_bytes as u128) < total {
        return Some(Stop::TooManyBytes { total: total as usize, bound: i.bounds.total_bytes });
    }
    None
}

/// TsIngest's `reading`.
pub fn reading(goal: GoalFn, i: &Input) -> Reading {
    if let Some(s) = stop(i) {
        return Reading::Stop(s);
    }
    let mut sorted: Vec<&[u8]> = i.entries.iter().map(|(p, _)| p.as_slice()).collect();
    sorted.sort();
    Reading::Paths(i.entries.iter().map(|(p, e)| (p.clone(), listing(goal, i, &sorted, p, e))).collect())
}

/// TsIngest's `lastSegment`: the bytes after the last `/` (the whole path where it has none).
fn last_segment(p: &[u8]) -> &[u8] {
    &p[p.iter().rposition(|&c| c == b'/').map_or(0, |k| k + 1)..]
}

/// TsIngest's `suffix` (`suffixOfSegment` of the last segment): from the last `.`, where that `.` is not the
/// segment's first byte.
fn suffix(p: &[u8]) -> Option<&[u8]> {
    let s = last_segment(p);
    let dot = s.iter().rposition(|&c| c == b'.')?;
    (dot > 0).then(|| &s[dot..])
}

/// TsIngest's `suffixTable`, the eight suffixes by their bytes.
const SUFFIXES: [&[u8]; 8] = [b".ts", b".tsx", b".mts", b".cts", b".js", b".jsx", b".mjs", b".cjs"];

/// TsIngest's `HasSourceSuffix`.
fn has_source_suffix(p: &[u8]) -> bool {
    suffix(p).is_some_and(|x| SUFFIXES.contains(&x))
}

/// TsIngest's `pathFault`: the first of the seven faults of form that holds, or none. `sorted` is the input's
/// paths in byte order, for `prefixOfOther`.
fn path_fault(i: &Input, sorted: &[&[u8]], p: &[u8]) -> Option<PathFault> {
    if i.bounds.path_bytes < p.len() {
        return Some(PathFault::TooLong);
    }
    if p.first() == Some(&b'/') {
        return Some(PathFault::Absolute);
    }
    if p.split(|&c| c == b'/').any(|s| s.is_empty() || s == b"." || s == b"..") {
        return Some(PathFault::BadSegment);
    }
    if p.contains(&0) {
        return Some(PathFault::Nul);
    }
    if p.contains(&b'\\') {
        return Some(PathFault::Backslash);
    }
    if !text::well_formed(p) {
        return Some(PathFault::NotUtf8);
    }
    // IsSegmentPrefixOf p q: q is p, a `/`, and any rest; such paths stand together in byte order, from the least
    // path at or after p ++ "/".
    let mut slash = p.to_vec();
    slash.push(b'/');
    let at = sorted.partition_point(|q| *q < slash.as_slice());
    if sorted.get(at).is_some_and(|q| q.starts_with(&slash)) {
        return Some(PathFault::PrefixOfOther);
    }
    None
}

/// The records of an entry with their places, in the entry's order.
fn placed(rs: &Records) -> Vec<(Place, &ParseRecord)> {
    match rs {
        Records::Zero => Vec::new(),
        Records::One(r) => vec![(Place::First, r)],
        Records::Two(a, b) => vec![(Place::First, a), (Place::Second, b)],
    }
}

/// TsIngest's `FirstMeets`: the first record, in the entry's order, that meets the condition, with its place.
fn first_meets<'a>(rs: &'a Records, c: impl Fn(&ParseRecord) -> bool) -> Option<(Place, &'a ParseRecord)> {
    placed(rs).into_iter().find(|(_, r)| c(r))
}

/// TsIngest's `IsLeastDiagnostic`: the least offset and, among those, the least code (diagnostics are (code,
/// offset)).
fn least_diagnostic(ds: &[(usize, usize)]) -> Option<(usize, usize)> {
    ds.iter().copied().min_by_key(|&(code, offset)| (offset, code))
}

/// For each code unit offset 0..=the text's length in units: none where it falls between a pair's two units, else
/// its byte offset. TsIngest's `byteOffset` at every offset at once; past the table is `pastEnd`.
fn offset_table(t: &[u32]) -> Vec<Option<usize>> {
    let mut out = vec![Some(0)];
    let mut bytes = 0;
    for &c in t {
        bytes += char::from_u32(c).map_or(0, char::len_utf8);
        if text::u16_units(c) == 2 {
            out.push(None);
        }
        out.push(Some(bytes));
    }
    out
}

/// TsIngest's `IsLeastNoOffset` over one record's positions: the least position with no byte offset, and its case
/// by `byteOffset`.
fn least_no_offset(t: &[u32], table: &[Option<usize>], qs: &[usize]) -> Option<(usize, NoByteOffset)> {
    let q = qs.iter().copied().filter(|&q| table.get(q).is_none_or(|o| o.is_none())).min()?;
    match text::byte_offset(t, q) {
        Err(w) => Some((q, w)),
        Ok(_) => None,
    }
}

/// TsIngest's `listing`: the least reason that applies with its arguments, else source or data.
fn listing(goal: GoalFn, i: &Input, sorted: &[&[u8]], p: &[u8], e: &Entry) -> Answer {
    let b = &i.bounds;
    // 1. P1: a fault of form; its argument the first fault.
    if let Some(f) = path_fault(i, sorted, p) {
        return Answer::Listed(Reason::PathForm(f));
    }
    let src = has_source_suffix(p);
    let (mode, bytes, rs) = match e {
        // 2. P2's first case.
        Entry::Unreadable => return Answer::Listed(Reason::EntryUnusable(UnusableCase::Unreadable)),
        Entry::File { mode, bytes, records } => (*mode, bytes.as_slice(), records),
    };
    let wf = text::well_formed(bytes);
    // 2. P2's second case: a regular or executable file within the bound for one file, well-formed, of the eight
    // suffixes, with no parse record.
    if matches!(rs, Records::Zero) && mode != FileMode::Other && bytes.len() <= b.file_bytes && wf && src {
        return Answer::Listed(Reason::EntryUnusable(UnusableCase::NoParseRecord));
    }
    // 3. P3.
    if mode == FileMode::Other {
        return Answer::Listed(Reason::NotARegularFile);
    }
    // 4. P4.
    if b.file_bytes < bytes.len() {
        return Answer::Listed(Reason::OverSizeBound { bytes: bytes.len(), bound: b.file_bytes });
    }
    // 5. P5: the offset by `ScanStop`.
    if src && !wf {
        return Answer::Listed(Reason::NotUtf8 { offset: text::scan_offset(bytes) });
    }
    // 6. P6: the last segment `package.json` and a failing step.
    if last_segment(p) == b"package.json" {
        if let PkgOutcome::Failed(s) = read_package_json(b.json_depth, bytes) {
            return Answer::Listed(Reason::DataReadingFailed(s));
        }
    }
    let g = if src { goal(i, p) } else { None };
    // 7. P7.
    if let Some(GoalCase::OutsideText(c)) = &g {
        return Answer::Listed(Reason::ModuleGoalOutsideText(c.clone()));
    }
    if src {
        // 8. P8: the first record holding a diagnostic; its least diagnostic.
        if let Some((place, r)) = first_meets(rs, |r| !r.diagnostics.is_empty()) {
            if let Some((code, offset)) = least_diagnostic(&r.diagnostics) {
                return Answer::Listed(Reason::DiagnosticReported { code, offset, place });
            }
        }
        // 9. P9: the first record with no diagnostic and an error mark; its least mark.
        if let Some((place, r)) = first_meets(rs, |r| r.diagnostics.is_empty() && !r.error_marks.is_empty()) {
            if let Some(&offset) = r.error_marks.iter().min() {
                return Answer::Listed(Reason::ErrorMarkWithoutDiagnostic { offset, place });
            }
        }
        // 10. P10: the same for a missing node.
        if let Some((place, r)) = first_meets(rs, |r| r.diagnostics.is_empty() && !r.missing_nodes.is_empty()) {
            if let Some(&offset) = r.missing_nodes.iter().min() {
                return Answer::Listed(Reason::MissingNodeWithoutDiagnostic { offset, place });
            }
        }
    }
    // 11. P11.
    if let Some(GoalCase::TwoTrees(c)) = &g {
        return Answer::Listed(Reason::ModuleGoalTwoTrees(c.clone()));
    }
    if src {
        if let Some(t) = text::text(bytes) {
            // 12. P12: the first record whose line starts differ from the text's; the first index of difference.
            let ours = text::line_starts(&t);
            if let Some((place, r)) = first_meets(rs, |r| text::compare_starts(&ours, &r.line_starts).is_some()) {
                if let Some(index) = text::compare_starts(&ours, &r.line_starts) {
                    return Answer::Listed(Reason::LineStartsDiffer { index, place });
                }
            }
            // 13. P13: the first record holding a position with no byte offset; the least such and its case.
            let table = offset_table(&t);
            if let Some((place, r)) = first_meets(rs, |r| least_no_offset(&t, &table, &r.positions).is_some()) {
                if let Some((offset, which)) = least_no_offset(&t, &table, &r.positions) {
                    return Answer::Listed(Reason::PositionWithoutByteOffset { offset, which, place });
                }
            }
        }
        // 14. P14: the first record deeper than the bound for a tree.
        if let Some((place, r)) = first_meets(rs, |r| b.tree_depth < r.depth) {
            return Answer::Listed(Reason::TooDeepForTheForm { depth: r.depth, bound: b.tree_depth, place });
        }
        return Answer::Source;
    }
    Answer::Data(bytes.to_vec())
}

// ---- form 0 ----

/// A value of the reading's written form: a text, a whole number, an object (keys sorted on writing).
enum J {
    S(String),
    N(usize),
    B(bool),
    O(Vec<(&'static str, J)>),
    D(Vec<(String, J)>),
    A(Vec<J>),
}

fn s(x: &str) -> J {
    J::S(x.to_string())
}

/// RFC 4648 base64, the standard alphabet with padding.
pub fn base64(b: &[u8]) -> String {
    const A: &[u8; 64] = b"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    let mut out = String::with_capacity(b.len().div_ceil(3) * 4);
    for c in b.chunks(3) {
        let n = (c[0] as u32) << 16 | (*c.get(1).unwrap_or(&0) as u32) << 8 | *c.get(2).unwrap_or(&0) as u32;
        for k in 0..4 {
            if k <= c.len() {
                out.push(A[(n >> (18 - 6 * k) & 63) as usize] as char);
            } else {
                out.push('=');
            }
        }
    }
    out
}

fn write(v: &J, out: &mut String) {
    match v {
        J::N(n) => out.push_str(&n.to_string()),
        J::B(b) => out.push_str(if *b { "true" } else { "false" }),
        J::S(x) => {
            out.push('"');
            for c in x.chars() {
                match c {
                    '"' => out.push_str("\\\""),
                    '\\' => out.push_str("\\\\"),
                    '\n' => out.push_str("\\n"),
                    '\r' => out.push_str("\\r"),
                    '\t' => out.push_str("\\t"),
                    '\u{08}' => out.push_str("\\b"),
                    '\u{0c}' => out.push_str("\\f"),
                    c if ('\u{20}'..='\u{7e}').contains(&c) => out.push(c),
                    c => {
                        let mut u = [0u16; 2];
                        for unit in c.encode_utf16(&mut u) {
                            out.push_str(&format!("\\u{unit:04x}"));
                        }
                    }
                }
            }
            out.push('"');
        }
        J::A(a) => {
            out.push('[');
            for (k, x) in a.iter().enumerate() {
                if k > 0 {
                    out.push(',');
                }
                write(x, out);
            }
            out.push(']');
        }
        J::D(m) => {
            let mut m: Vec<(&str, &J)> = m.iter().map(|(k, x)| (k.as_str(), x)).collect();
            m.sort_by(|a, b| a.0.cmp(b.0));
            out.push('{');
            for (k, (key, x)) in m.into_iter().enumerate() {
                if k > 0 {
                    out.push(',');
                }
                write(&J::S(key.to_string()), out);
                out.push(':');
                write(x, out);
            }
            out.push('}');
        }
        J::O(m) => {
            let mut m: Vec<&(&str, J)> = m.iter().collect();
            m.sort_by(|a, b| a.0.cmp(b.0));
            out.push('{');
            for (k, (key, x)) in m.into_iter().enumerate() {
                if k > 0 {
                    out.push(',');
                }
                write(&J::S(key.to_string()), out);
                out.push(':');
                write(x, out);
            }
            out.push('}');
        }
    }
}

fn place(p: Place) -> J {
    s(match p {
        Place::First => "first",
        Place::Second => "second",
    })
}

fn fault_name(f: PathFault) -> &'static str {
    match f {
        PathFault::TooLong => "tooLong",
        PathFault::Absolute => "absolute",
        PathFault::BadSegment => "badSegment",
        PathFault::Nul => "nul",
        PathFault::Backslash => "backslash",
        PathFault::NotUtf8 => "notUtf8",
        PathFault::PrefixOfOther => "prefixOfOther",
    }
}

fn step_name(x: PkgStep) -> &'static str {
    match x {
        PkgStep::NotJsonText => "notJsonText",
        PkgStep::TooDeep => "tooDeep",
        PkgStep::NotObject => "notObject",
        PkgStep::TypeTwice => "typeTwice",
        PkgStep::TypeNotString => "typeNotString",
    }
}

fn case_arg(c: &CaseArg) -> J {
    match c {
        CaseArg::Text(x) => s(x),
        CaseArg::Arm(arm, ms) => {
            let mut m: Vec<(&'static str, J)> = ms
                .iter()
                .map(|(k, v)| {
                    (
                        *k,
                        match v {
                            ArgValue::Path(p) => J::S(base64(p)),
                            ArgValue::Word(w) => s(w),
                            ArgValue::Offset(o) => J::N(*o),
                        },
                    )
                })
                .collect();
            m.push(("arm", s(arm)));
            J::O(m)
        }
    }
}

fn reason(r: &Reason) -> J {
    let (name, mut m): (&str, Vec<(&'static str, J)>) = match r {
        Reason::PathForm(f) => ("pathForm", vec![("fault", s(fault_name(*f)))]),
        Reason::EntryUnusable(w) => (
            "entryUnusable",
            vec![(
                "which",
                s(match w {
                    UnusableCase::Unreadable => "unreadable",
                    UnusableCase::NoParseRecord => "noParseRecord",
                }),
            )],
        ),
        Reason::NotARegularFile => ("notARegularFile", vec![]),
        Reason::OverSizeBound { bytes, bound } => ("overSizeBound", vec![("bytes", J::N(*bytes)), ("bound", J::N(*bound))]),
        Reason::NotUtf8 { offset } => ("notUtf8", vec![("offset", J::N(*offset))]),
        Reason::DataReadingFailed(x) => ("dataReadingFailed", vec![("step", s(step_name(*x)))]),
        Reason::ModuleGoalOutsideText(c) => ("moduleGoalOutsideText", vec![("c", case_arg(c))]),
        Reason::DiagnosticReported { code, offset, place: p } => (
            "diagnosticReported",
            vec![("code", J::N(*code)), ("offset", J::N(*offset)), ("place", place(*p))],
        ),
        Reason::ErrorMarkWithoutDiagnostic { offset, place: p } => {
            ("errorMarkWithoutDiagnostic", vec![("offset", J::N(*offset)), ("place", place(*p))])
        }
        Reason::MissingNodeWithoutDiagnostic { offset, place: p } => {
            ("missingNodeWithoutDiagnostic", vec![("offset", J::N(*offset)), ("place", place(*p))])
        }
        Reason::ModuleGoalTwoTrees(c) => ("moduleGoalTwoTrees", vec![("c", case_arg(c))]),
        Reason::LineStartsDiffer { index, place: p } => {
            ("lineStartsDiffer", vec![("index", J::N(*index)), ("place", place(*p))])
        }
        Reason::PositionWithoutByteOffset { offset, which, place: p } => (
            "positionWithoutByteOffset",
            vec![
                ("offset", J::N(*offset)),
                (
                    "which",
                    s(match which {
                        NoByteOffset::InsideCharacter => "insideCharacter",
                        NoByteOffset::PastEnd => "pastEnd",
                    }),
                ),
                ("place", place(*p)),
            ],
        ),
        Reason::TooDeepForTheForm { depth, bound, place: p } => (
            "tooDeepForTheForm",
            vec![("depth", J::N(*depth)), ("bound", J::N(*bound)), ("place", place(*p))],
        ),
    };
    m.push(("name", s(name)));
    J::O(m)
}

fn stop_value(x: &Stop) -> J {
    J::O(match x {
        Stop::FrameUnreadable => vec![("name", s("frameUnreadable"))],
        Stop::OtherRelease => vec![("name", s("otherRelease"))],
        Stop::TooManyFiles { count, bound } => {
            vec![("name", s("tooManyFiles")), ("count", J::N(*count)), ("bound", J::N(*bound))]
        }
        Stop::TooManyBytes { total, bound } => {
            vec![("name", s("tooManyBytes")), ("total", J::N(*total)), ("bound", J::N(*bound))]
        }
    })
}

/// The reading's written form ("form 0"): `{"reading":"stop","stop":{...}}` or `{"paths":[...],"reading":"paths"}`,
/// canonical JSON, keys sorted, no white space, ASCII only, then one line feed.
pub fn form0(r: &Reading) -> Vec<u8> {
    form0_with(r, None)
}

/// Form 0 with the computed road's member: where `goals` is given (its files the held table, name and sha256, from
/// the one loaded manifest), a reading of paths or a stop carries one member more, `goals`, of exactly nine members:
/// {road: "computed", files: {name: sha256}, start: {seen: "none"} or {seen: "shown", shows, starts, and file, form,
/// class where a form is shown}, root_none:
/// a boolean, hook_met: "notRead" | "met" | "notMet", starts_below_root and hooks_passed_over: numbers,
/// run_scripts_beside: the pre and post scripts' names, locks_unread: [{file, why}]}; where it is none (the planted road) the reading is exactly
/// `form0`'s.
pub fn form0_with(r: &Reading, goals: Option<&GoalsMember>) -> Vec<u8> {
    let mut v = match r {
        Reading::Stop(x) => J::O(vec![("reading", s("stop")), ("stop", stop_value(x))]),
        Reading::Paths(ps) => J::O(vec![
            ("reading", s("paths")),
            (
                "paths",
                J::A(ps
                    .iter()
                    .map(|(p, a)| {
                        let a = match a {
                            Answer::Source => J::O(vec![("name", s("source"))]),
                            Answer::Data(b) => J::O(vec![("name", s("data")), ("bytes", J::S(base64(b)))]),
                            Answer::Listed(r) => J::O(vec![("name", s("listed")), ("reason", reason(r))]),
                        };
                        J::O(vec![("path", J::S(base64(p))), ("answer", a)])
                    })
                    .collect()),
            ),
        ]),
    };
    if let (Some(g), J::O(m)) = (goals, &mut v) {
        let files = g.files.iter().map(|(n, x)| (n.clone(), J::S(x.clone()))).collect();
        let start = match &g.start {
            StartSeen::None => J::O(vec![("seen", s("none"))]),
            StartSeen::Shown { shows, by, starts } => {
                let mut ms = vec![
                    ("seen", s("shown")),
                    ("shows", s(shows)),
                    (
                        "starts",
                        J::A(starts
                            .iter()
                            .map(|e| {
                                let mut em = vec![
                                    ("file", J::S(base64(&e.file))),
                                    ("place", s(&e.place)),
                                    ("program", s(&e.program)),
                                    ("node", J::B(e.node)),
                                    ("by", s(&e.by)),
                                ];
                                if let Some(x) = &e.entry {
                                    em.push(("entry", s(x)));
                                }
                                J::O(em)
                            })
                            .collect()),
                    ),
                ];
                if let Some((file, form, class)) = by {
                    ms.push(("file", J::S(base64(file))));
                    ms.push(("form", s(form)));
                    ms.push(("class", s(class)));
                }
                J::O(ms)
            }
        };
        m.push((
            "goals",
            J::O(vec![
                ("road", s("computed")),
                ("files", J::D(files)),
                ("start", start),
                ("root_none", J::B(g.root_none)),
                ("hook_met", s(g.hook_met.word())),
                ("starts_below_root", J::N(g.starts_below_root)),
                ("hooks_passed_over", J::N(g.hooks_passed_over)),
                ("run_scripts_beside", J::A(g.run_scripts_beside.iter().map(|x| s(x)).collect())),
                (
                    "locks_unread",
                    J::A(g
                        .locks_unread
                        .iter()
                        .map(|(f, w)| J::O(vec![("file", J::S(base64(f))), ("why", s(w))]))
                        .collect()),
                ),
            ]),
        ));
    }
    let mut out = String::new();
    write(&v, &mut out);
    out.push('\n');
    out.into_bytes()
}

#[cfg(test)]
mod tests {
    //! Each reason's argument rule, written by hand from grammar/TsIngest.lean (`ArgsOf`, `IsLeastDiagnostic`,
    //! `IsLeast`, `FirstMeets`, `compareStarts`, `IsLeastNoOffset`, `stop`) before the cases were run.

    use super::super::load::Bounds;
    use super::*;

    fn bounds() -> Bounds {
        Bounds { path_bytes: 64, file_bytes: 64, tree_depth: 8, json_depth: 8, file_count: 64, total_bytes: 1 << 20 }
    }

    fn rec(diags: &[(usize, usize)], marks: &[usize], missing: &[usize], starts: &[usize], depth: usize, pos: &[usize]) -> ParseRecord {
        ParseRecord {
            diagnostics: diags.to_vec(),
            error_marks: marks.to_vec(),
            missing_nodes: missing.to_vec(),
            line_starts: starts.to_vec(),
            depth,
            positions: pos.to_vec(),
        }
    }

    fn clean(bytes: &[u8]) -> ParseRecord {
        let t = text::text(bytes).unwrap();
        rec(&[], &[], &[], &text::line_starts(&t), 1, &[0])
    }

    fn file(p: &str, mode: FileMode, bytes: &[u8], records: Records) -> (Vec<u8>, Entry) {
        (p.as_bytes().to_vec(), Entry::File { mode, bytes: bytes.to_vec(), records })
    }

    fn none(_: &Input, _: &[u8]) -> Option<GoalCase> {
        None
    }

    fn read_with(entries: Vec<(Vec<u8>, Entry)>, b: Bounds, goal: GoalFn) -> Reading {
        reading(goal, &Input { entries, bounds: b })
    }

    /// The answer of the one path `p` of a reading of these entries.
    fn answer_with(entries: Vec<(Vec<u8>, Entry)>, b: Bounds, goal: GoalFn, p: &str) -> Answer {
        match read_with(entries, b, goal) {
            Reading::Paths(ps) => ps.into_iter().find(|(q, _)| q == p.as_bytes()).unwrap().1,
            Reading::Stop(s) => panic!("stopped {s:?}"),
        }
    }

    fn answer(entries: Vec<(Vec<u8>, Entry)>, p: &str) -> Answer {
        answer_with(entries, bounds(), &none, p)
    }

    fn one(p: &str, bytes: &[u8], r: ParseRecord) -> Vec<(Vec<u8>, Entry)> {
        vec![file(p, FileMode::Regular, bytes, Records::One(r))]
    }

    fn two(p: &str, bytes: &[u8], a: ParseRecord, b: ParseRecord) -> Vec<(Vec<u8>, Entry)> {
        vec![file(p, FileMode::Regular, bytes, Records::Two(a, b))]
    }

    fn listed(r: Reason) -> Answer {
        Answer::Listed(r)
    }

    #[test]
    fn stop_count_before_bytes_strict() {
        let e = |p: &str| file(p, FileMode::Regular, b"0123456789", Records::Zero);
        let mut b = bounds();
        b.file_count = 2;
        b.total_bytes = 20;
        assert!(matches!(read_with(vec![e("a"), e("b")], b, &none), Reading::Paths(_)));
        b.total_bytes = 19;
        assert_eq!(read_with(vec![e("a"), e("b")], b, &none), Reading::Stop(Stop::TooManyBytes { total: 20, bound: 19 }));
        b.file_count = 1;
        assert_eq!(read_with(vec![e("a"), e("b")], b, &none), Reading::Stop(Stop::TooManyFiles { count: 2, bound: 1 }));
        // an unreadable entry counts no bytes
        b = bounds();
        b.total_bytes = 0;
        assert!(matches!(read_with(vec![(b"a".to_vec(), Entry::Unreadable)], b, &none), Reading::Paths(_)));
    }

    #[test]
    fn r1_path_faults_in_order() {
        let d = |p: &[u8]| {
            let entries = vec![(p.to_vec(), Entry::File { mode: FileMode::Regular, bytes: vec![], records: Records::Zero })];
            match read_with(entries, bounds(), &none) {
                Reading::Paths(ps) => ps[0].1.clone(),
                _ => panic!(),
            }
        };
        let f = |x| listed(Reason::PathForm(x));
        let long = [b'/'; 65];
        assert_eq!(d(&long), f(PathFault::TooLong));
        assert_eq!(d(b"/a\\b"), f(PathFault::Absolute));
        assert_eq!(d(b""), f(PathFault::BadSegment));
        assert_eq!(d(b"a//b"), f(PathFault::BadSegment));
        assert_eq!(d(b"a/./b"), f(PathFault::BadSegment));
        assert_eq!(d(b"x//\0"), f(PathFault::BadSegment));
        assert_eq!(d(b"a/"), f(PathFault::BadSegment));
        assert_eq!(d(b"a\0\\"), f(PathFault::Nul));
        assert_eq!(d(b"a\\\xff"), f(PathFault::Backslash));
        assert_eq!(d(b"a\xff"), f(PathFault::NotUtf8));
        assert_eq!(d(b"...a"), Answer::Data(vec![]));
        // prefixOfOther: at a segment's end only
        let es = vec![
            file("a", FileMode::Regular, b"", Records::Zero),
            file("a.b", FileMode::Regular, b"", Records::Zero),
            file("a/b", FileMode::Regular, b"", Records::Zero),
            file("ab/c", FileMode::Regular, b"", Records::Zero),
        ];
        assert_eq!(answer(es.clone(), "a"), f(PathFault::PrefixOfOther));
        assert_eq!(answer(es.clone(), "a.b"), Answer::Data(vec![]));
        assert_eq!(answer(es, "ab/c"), Answer::Data(vec![]));
    }

    #[test]
    fn r2_to_r6() {
        let u = vec![(b"x.js".to_vec(), Entry::Unreadable)];
        assert_eq!(answer(u, "x.js"), listed(Reason::EntryUnusable(UnusableCase::Unreadable)));
        let z = vec![file("x.js", FileMode::Executable, b"x;", Records::Zero)];
        assert_eq!(answer(z, "x.js"), listed(Reason::EntryUnusable(UnusableCase::NoParseRecord)));
        // no records, not of the eight suffixes: data
        let z = vec![file("x.txt", FileMode::Regular, b"x;", Records::Zero)];
        assert_eq!(answer(z, "x.txt"), Answer::Data(b"x;".to_vec()));
        // no records and not UTF-8: reason 5, not 2
        let z = vec![file("x.js", FileMode::Regular, b"a\xc0\x80", Records::Zero)];
        assert_eq!(answer(z, "x.js"), listed(Reason::NotUtf8 { offset: 1 }));
        let o = vec![file("x.js", FileMode::Other, b"", Records::Zero)];
        assert_eq!(answer(o, "x.js"), listed(Reason::NotARegularFile));
        let big = vec![file("x.txt", FileMode::Regular, &[b'a'; 65], Records::Zero)];
        assert_eq!(answer(big, "x.txt"), listed(Reason::OverSizeBound { bytes: 65, bound: 64 }));
        // over the bound and of no record: reason 4 (P2 needs the bound)
        let big = vec![file("x.js", FileMode::Regular, &[b'a'; 65], Records::Zero)];
        assert_eq!(answer(big, "x.js"), listed(Reason::OverSizeBound { bytes: 65, bound: 64 }));
        for (b, o) in [(&b"a\xc0\x80"[..], 1), (b"\xe2\x82", 0), (b"\xed\xa0\x80", 0), (b"\xf4\x90\x80\x80", 0)] {
            let e = one("x.ts", b, rec(&[], &[], &[], &[0], 1, &[]));
            assert_eq!(answer(e, "x.ts"), listed(Reason::NotUtf8 { offset: o }));
        }
        // not UTF-8 and no suffix: data
        let e = vec![file("x.bin", FileMode::Regular, b"\xff", Records::Zero)];
        assert_eq!(answer(e, "x.bin"), Answer::Data(b"\xff".to_vec()));
        let pk = |b: &[u8]| answer(vec![file("d/package.json", FileMode::Regular, b, Records::Zero)], "d/package.json");
        assert_eq!(pk(b"[1"), listed(Reason::DataReadingFailed(PkgStep::NotJsonText)));
        assert_eq!(pk(b"[[[[[[[[[[1]]]]]]]]]]"), listed(Reason::DataReadingFailed(PkgStep::TooDeep)));
        assert_eq!(pk(b"[]"), listed(Reason::DataReadingFailed(PkgStep::NotObject)));
        assert_eq!(pk(b"{\"type\":1,\"t\\u0079pe\":\"m\"}"), listed(Reason::DataReadingFailed(PkgStep::TypeTwice)));
        assert_eq!(pk(b"{\"type\":\"\\ud800\"}"), listed(Reason::DataReadingFailed(PkgStep::TypeNotString)));
        assert_eq!(pk(b"{\"version\":1.5,\"d\":\"\\ud800\"}"), Answer::Data(b"{\"version\":1.5,\"d\":\"\\ud800\"}".to_vec()));
        // a type whose value is an object: no string
        assert_eq!(pk(b"{\"type\":{\"type\":\"x\"}}"), listed(Reason::DataReadingFailed(PkgStep::TypeNotString)));
        // only the last segment package.json
        let e = vec![file("package.json.txt", FileMode::Regular, b"[", Records::Zero)];
        assert_eq!(answer(e, "package.json.txt"), Answer::Data(b"[".to_vec()));
    }

    #[test]
    fn r7_r11_goal_cases() {
        let out = |_: &Input, p: &[u8]| (p == b"a.js" || p == b"n.txt").then(|| GoalCase::OutsideText("c1".into()));
        let two_t = |_: &Input, _: &[u8]| Some(GoalCase::TwoTrees("c2".into()));
        let diag = rec(&[(1005, 1)], &[], &[], &[0, 3], 1, &[0]);
        let bad_starts = rec(&[], &[], &[], &[0], 1, &[0]);
        let es = || {
            let mut v = one("a.js", b"x;\n", diag.clone());
            v.push(file("n.txt", FileMode::Regular, b"n", Records::Zero));
            v
        };
        // outsideText with a diagnostic: reason 7; on a path of no source suffix: ignored
        assert_eq!(answer_with(es(), bounds(), &out, "a.js"), listed(Reason::ModuleGoalOutsideText("c1".into())));
        assert_eq!(answer_with(es(), bounds(), &out, "n.txt"), Answer::Data(b"n".to_vec()));
        // twoTrees with a diagnostic: reason 8; with differing line starts: reason 11
        assert_eq!(
            answer_with(es(), bounds(), &two_t, "a.js"),
            listed(Reason::DiagnosticReported { code: 1005, offset: 1, place: Place::First })
        );
        assert_eq!(
            answer_with(one("a.js", b"x;\n", bad_starts), bounds(), &two_t, "a.js"),
            listed(Reason::ModuleGoalTwoTrees("c2".into()))
        );
    }

    #[test]
    fn r8_least_diagnostic_first_record() {
        let b = b"x;\n";
        let c = clean(b);
        let d = |ds: &[(usize, usize)]| rec(ds, &[], &[], &[0, 3], 1, &[0]);
        // least offset, then least code
        assert_eq!(
            answer(one("a.js", b, d(&[(1009, 2), (1010, 1), (1005, 1)])), "a.js"),
            listed(Reason::DiagnosticReported { code: 1005, offset: 1, place: Place::First })
        );
        // the first record holding one; a mark in the first record (no diagnostic) gives way to reason 8
        let m = rec(&[], &[0], &[], &[0, 3], 1, &[0]);
        assert_eq!(
            answer(two("a.js", b, m, d(&[(1005, 1)])), "a.js"),
            listed(Reason::DiagnosticReported { code: 1005, offset: 1, place: Place::Second })
        );
        assert_eq!(
            answer(two("a.js", b, d(&[(7, 2)]), d(&[(1, 0)])), "a.js"),
            listed(Reason::DiagnosticReported { code: 7, offset: 2, place: Place::First })
        );
        assert_eq!(answer(two("a.js", b, c.clone(), c), "a.js"), Answer::Source);
    }

    #[test]
    fn r9_r10_least_mark_first_record() {
        let b = b"x;\n";
        let c = clean(b);
        let m = |marks: &[usize], miss: &[usize]| rec(&[], marks, miss, &[0, 3], 1, &[0]);
        assert_eq!(
            answer(two("a.js", b, c.clone(), m(&[2, 1, 3], &[0])), "a.js"),
            listed(Reason::ErrorMarkWithoutDiagnostic { offset: 1, place: Place::Second })
        );
        // a record with a diagnostic and a mark does not meet reason 9's condition: the second record's mark
        let dm = rec(&[(1, 0)], &[0], &[0], &[0, 3], 1, &[0]);
        assert_eq!(
            answer(two("a.js", b, dm, c.clone()), "a.js"),
            listed(Reason::DiagnosticReported { code: 1, offset: 0, place: Place::First })
        );
        assert_eq!(
            answer(two("a.js", b, m(&[], &[3, 2]), m(&[], &[0])), "a.js"),
            listed(Reason::MissingNodeWithoutDiagnostic { offset: 2, place: Place::First })
        );
        assert_eq!(
            answer(two("a.js", b, c, m(&[], &[3])), "a.js"),
            listed(Reason::MissingNodeWithoutDiagnostic { offset: 3, place: Place::Second })
        );
    }

    #[test]
    fn r12_line_starts() {
        let b = b"a\r\nb\rc\nd\xe2\x80\xa8e"; // starts 0 3 5 7 9
        let t = text::text(b).unwrap();
        assert_eq!(text::line_starts(&t), vec![0, 3, 5, 7, 9]);
        let s = |st: &[usize]| rec(&[], &[], &[], st, 1, &[0]);
        // one fewer: the difference at the shorter list's length
        assert_eq!(
            answer(one("a.js", b, s(&[0, 3, 5, 7])), "a.js"),
            listed(Reason::LineStartsDiffer { index: 4, place: Place::First })
        );
        assert_eq!(
            answer(one("a.js", b, s(&[0, 3, 5, 7, 9, 10])), "a.js"),
            listed(Reason::LineStartsDiffer { index: 5, place: Place::First })
        );
        assert_eq!(
            answer(two("a.js", b, s(&[0, 3, 5, 7, 9]), s(&[0, 2, 5, 8, 9])), "a.js"),
            listed(Reason::LineStartsDiffer { index: 1, place: Place::Second })
        );
    }

    #[test]
    fn r13_positions() {
        let b = "a\u{1F600}b".as_bytes(); // units: a 0, pair 1..3, b 3; length 4
        let p = |pos: &[usize]| rec(&[], &[], &[], &[0], 1, pos);
        let w = |q, which, place| listed(Reason::PositionWithoutByteOffset { offset: q, which, place });
        assert_eq!(answer(one("a.js", b, p(&[0, 4, 3, 1])), "a.js"), Answer::Source);
        assert_eq!(answer(one("a.js", b, p(&[5, 2, 0])), "a.js"), w(2, NoByteOffset::InsideCharacter, Place::First));
        assert_eq!(answer(one("a.js", b, p(&[6, 5, 0])), "a.js"), w(5, NoByteOffset::PastEnd, Place::First));
        assert_eq!(
            answer(two("a.js", b, p(&[4]), p(&[7, 2])), "a.js"),
            w(2, NoByteOffset::InsideCharacter, Place::Second)
        );
        // the table agrees with byteOffset at every offset
        let t = text::text(b).unwrap();
        let table = offset_table(&t);
        for q in 0..8 {
            assert_eq!(table.get(q).copied().flatten(), text::byte_offset(&t, q).ok(), "offset {q}");
        }
    }

    #[test]
    fn r14_depth() {
        let b = b"x;\n";
        let d = |depth| rec(&[], &[], &[], &[0, 3], depth, &[0]);
        assert_eq!(answer(two("a.js", b, d(8), d(8)), "a.js"), Answer::Source);
        assert_eq!(
            answer(two("a.js", b, d(8), d(10)), "a.js"),
            listed(Reason::TooDeepForTheForm { depth: 10, bound: 8, place: Place::Second })
        );
        assert_eq!(
            answer(two("a.js", b, d(9), d(10)), "a.js"),
            listed(Reason::TooDeepForTheForm { depth: 9, bound: 8, place: Place::First })
        );
        // reasons 8 to 14 only on the eight suffixes
        assert_eq!(answer(two("a.txt", b, d(9), d(10)), "a.txt"), Answer::Data(b.to_vec()));
    }

    #[test]
    fn form0_written() {
        assert_eq!(base64(b""), "");
        assert_eq!(base64(b"x;\n"), "eDsK");
        assert_eq!(base64(b"readme\n"), "cmVhZG1lCg==");
        assert_eq!(base64(b"ab"), "YWI=");
        let r = Reading::Paths(vec![
            (b"README.md".to_vec(), Answer::Data(b"readme\n".to_vec())),
            (b"a.js".to_vec(), Answer::Source),
        ]);
        assert_eq!(
            form0(&r),
            b"{\"paths\":[{\"answer\":{\"bytes\":\"cmVhZG1lCg==\",\"name\":\"data\"},\"path\":\"UkVBRE1FLm1k\"},{\"answer\":{\"name\":\"source\"},\"path\":\"YS5qcw==\"}],\"reading\":\"paths\"}\n"
        );
        assert_eq!(form0(&Reading::Paths(vec![])), b"{\"paths\":[],\"reading\":\"paths\"}\n");
        assert_eq!(
            form0(&Reading::Stop(Stop::TooManyBytes { total: 268435457, bound: 268435456 })),
            b"{\"reading\":\"stop\",\"stop\":{\"bound\":268435456,\"name\":\"tooManyBytes\",\"total\":268435457}}\n"
        );
        let r = Reading::Paths(vec![(
            b"a.js".to_vec(),
            Answer::Listed(Reason::PositionWithoutByteOffset {
                offset: 2,
                which: NoByteOffset::InsideCharacter,
                place: Place::First,
            }),
        )]);
        assert_eq!(
            form0(&r),
            b"{\"paths\":[{\"answer\":{\"name\":\"listed\",\"reason\":{\"name\":\"positionWithoutByteOffset\",\"offset\":2,\"place\":\"first\",\"which\":\"insideCharacter\"}},\"path\":\"YS5qcw==\"}],\"reading\":\"paths\"}\n"
        );
        let r = Reading::Paths(vec![(b"a.js".to_vec(), Answer::Listed(Reason::ModuleGoalTwoTrees("\u{e9}\u{1F600}\"".into())))]);
        assert_eq!(
            form0(&r),
            b"{\"paths\":[{\"answer\":{\"name\":\"listed\",\"reason\":{\"c\":\"\\u00e9\\ud83d\\ude00\\\"\",\"name\":\"moduleGoalTwoTrees\"}},\"path\":\"YS5qcw==\"}],\"reading\":\"paths\"}\n"
        );
    }
}
