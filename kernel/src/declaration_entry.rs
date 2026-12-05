//! The declaration checker's entry, apart from the module: what is done at load, before the module's `check` is
//! called. It reads a rows file's bytes into rows, each by `rowOf`, and stops on a rows file it cannot read as a list
//! of rows of the row form, on a row that `rowOf` gives no row for, on a row whose name is given by a line of a source,
//! and on rows that fail a condition of `wellFormed`, naming the condition; it takes a leading byte order mark off the
//! declaration's bytes as the first two stages do; and it writes the document. Every stop is one fixed text.
//! Where the reader refuses the declaration's text with any of its seven words, the document holds one refusal of
//! the text (`text_refusal`) in place of the module's list; an integer of too many digits is one of the seven.
//! The word `check` (kernel/src/check.rs) reads the declaration by this entry's `check_bytes` before it holds the
//! declaration to its profile by the same reader (kernel/src/trunk/facts.rs, `declared`), so through that word too,
//! where its pinned folder names declaration rows, a fault of the text ends as the document's one refusal.
//! It opens no file: main.rs reads the two inputs and writes the out file.

use crate::declaration::text_place;
use crate::declaration::{self, Refusal, Row, Seg, Step};
use crate::json::{self, ParseError, Value};
use crate::sha256;

/// The most refusals the document lists; `count` is the whole number and `refusals_cut` says when the list is cut.
pub(crate) const LISTED: usize = 4096;

/// Why the entry stops at load on the rows file. Every reason is one fixed text.
#[derive(Clone, Copy, Debug)]
pub(crate) enum LoadStop {
    Read(ParseError),
    NoRows,
    RowForm,
    StepForm,
    NamedAt,
    RowUnread,
    Condition(usize),
}

impl LoadStop {
    pub(crate) fn reason(self) -> &'static str {
        match self {
            LoadStop::Read(e) => e.reason(),
            LoadStop::NoRows => "no list of rows",
            LoadStop::RowForm => "a row that is not an object with at, keyword and literal",
            LoadStop::StepForm => "a step of an at that is not a name, an every-item step or an every-member step",
            LoadStop::NamedAt => "a row whose name is given by a line of a source",
            LoadStop::RowUnread => "a row whose keyword and literal give no keyword",
            LoadStop::Condition(0) => "at_most_one_every_member_step",
            LoadStop::Condition(1) => "no_member_keyword_under_every_member",
            LoadStop::Condition(_) => "one_row_per_at_and_rank",
        }
    }
}

/// The three names of `wellFormed`'s conditions, in the Lean's order, as the document's keys.
pub(crate) const CONDITIONS: [&str; 3] =
    ["at_most_one_every_member_step", "no_member_keyword_under_every_member", "one_row_per_at_and_rank"];

/// A leading UTF-8 byte order mark taken off, by the body of `without_bom` in kernel/src/k1/mod.rs and in kernel/src/k2/mod.rs.
pub(crate) fn without_bom(b: &[u8]) -> &[u8] {
    b.strip_prefix(b"\xef\xbb\xbf").unwrap_or(b)
}

/// True where a value holds an object whose one member is `key_named_at`, at any depth.
fn names_a_line(v: &Value) -> bool {
    match v {
        Value::Obj(m) => m.iter().any(|(k, _)| k == "key_named_at") || m.iter().any(|(_, x)| names_a_line(x)),
        Value::Arr(a) => a.iter().any(names_a_line),
        _ => false,
    }
}

/// The rows of a rows file's bytes, each by `rowOf`, or the stop; then the three conditions of `wellFormed`, the
/// first that fails a stop.
pub(crate) fn load_rows(bytes: &[u8]) -> Result<Vec<Row>, LoadStop> {
    let doc = json::parse_unique(bytes).map_err(LoadStop::Read)?;
    let Some(Value::Arr(rows)) = doc.get("rows") else { return Err(LoadStop::NoRows) };
    let mut out = Vec::new();
    for r in rows {
        let (Some(Value::Arr(at)), Some(Value::Str(kw)), Some(lit)) = (r.get("at"), r.get("keyword"), r.get("literal")) else {
            return Err(LoadStop::RowForm);
        };
        let mut steps = Vec::new();
        for s in at {
            let every = s.get("every").and_then(|x| x.as_str());
            steps.push(match (s, every) {
                (Value::Str(k), _) => Step::Name(k.clone()),
                (Value::Obj(m), Some("item")) if m.len() == 1 => Step::EveryItem,
                (Value::Obj(m), Some("member")) if m.len() == 1 => Step::EveryMember,
                (Value::Obj(_), _) if names_a_line(s) => return Err(LoadStop::NamedAt),
                _ => return Err(LoadStop::StepForm),
            });
        }
        if names_a_line(lit) {
            return Err(LoadStop::NamedAt);
        }
        out.push(declaration::row_of(steps, kw, lit).ok_or(LoadStop::RowUnread)?);
    }
    let well = declaration::well_formed(&out);
    match well.iter().position(|b| !*b) {
        Some(i) => Err(LoadStop::Condition(i)),
        None => Ok(out),
    }
}

fn seg_value(s: &Seg) -> Value {
    match s {
        Seg::Index(i) => Value::Int(i.to_string()),
        Seg::Member => Value::Obj(vec![("every".to_string(), Value::Str("member".to_string()))]),
        Seg::Name(k) => Value::Str(k.clone()),
    }
}

fn refusal_value(r: &Refusal) -> Value {
    Value::Obj(vec![
        ("pointer".to_string(), Value::Arr(r.pointer.iter().map(seg_value).collect())),
        ("rank".to_string(), Value::Int(r.rank.to_string())),
        ("keyword".to_string(), Value::Str(r.keyword.to_string())),
        ("expected".to_string(), Value::Str(r.expected.clone())),
        ("actual_type".to_string(), r.actual_type.map_or(Value::Null, |t| Value::Str(t.word().to_string()))),
        ("member".to_string(), r.member.clone().map_or(Value::Null, Value::Str)),
        ("member_cut".to_string(), Value::Bool(r.member_cut)),
    ])
}

/// The document: what was read (the two digests), the three conditions by name, the whole count, whether the list
/// is cut, and the first `LISTED` refusals in the function's own order, each with the seven fields of `DRefusal`.
pub(crate) fn document(rows_bytes: &[u8], declaration_bytes: &[u8], well: [bool; 3], refusals: &[Refusal]) -> Vec<u8> {
    let well_obj = CONDITIONS.iter().zip(well.iter()).map(|(k, b)| (k.to_string(), Value::Bool(*b))).collect();
    let doc = Value::Obj(vec![
        ("schema".to_string(), Value::Str("assure-core.declaration-check/v1".to_string())),
        ("rows_sha256".to_string(), Value::Str(sha256::hex(rows_bytes))),
        ("declaration_sha256".to_string(), Value::Str(sha256::hex(declaration_bytes))),
        ("well_formed".to_string(), Value::Obj(well_obj)),
        ("count".to_string(), Value::Int(refusals.len().to_string())),
        ("refusals_cut".to_string(), Value::Bool(refusals.len() > LISTED)),
        ("refusals".to_string(), Value::Arr(refusals.iter().take(LISTED).map(refusal_value).collect())),
    ]);
    let mut out = json::ordered(&doc);
    out.push(b'\n');
    out
}

/// The word whose stops the entry writes: each stop line begins with it.
const WORD: &str = "declaration-check";

/// The seven keywords of a refusal of the declaration's text, one for each word of the reader; none is a row's
/// keyword.
pub(crate) const TEXT_NUMBER_FRACTION: &str = "text.number_fraction";
pub(crate) const TEXT_NAME_TWICE: &str = "text.name_twice";
pub(crate) const TEXT_LONE_SURROGATE: &str = "text.lone_surrogate";
pub(crate) const TEXT_NESTING: &str = "text.nesting";
pub(crate) const TEXT_NOT_UTF8: &str = "text.not_utf8";
pub(crate) const TEXT_NOT_JSON: &str = "text.not_json";
pub(crate) const TEXT_INTEGER_DIGITS: &str = "text.integer_digits";
/// The seven, in the constants' order: the check word's lists document is written from this list.
pub(crate) const TEXT_KEYWORDS: [&str; 7] = [
    TEXT_NUMBER_FRACTION,
    TEXT_NAME_TWICE,
    TEXT_LONE_SURROGATE,
    TEXT_NESTING,
    TEXT_NOT_UTF8,
    TEXT_NOT_JSON,
    TEXT_INTEGER_DIGITS,
];

/// The one refusal of a declaration's text the reader refused with `e`, or the stop's line. Not UTF-8 and not JSON
/// are at the root, with no deeper place claimed. For the five words that have a place, the place is the second
/// read's (declaration/text_place.rs), taken only where that read ends on the reader's own word; on another word or
/// on none the entry stops. For an integer of more than 4300 digits the place is the value that is the number.
fn text_refusal(text: &[u8], e: ParseError) -> Result<Refusal, String> {
    let at_root = |keyword: &'static str| (keyword, Vec::new(), None);
    let (keyword, pointer, member): (&'static str, Vec<Seg>, Option<String>) = match e {
        ParseError::NotUtf8 => at_root(TEXT_NOT_UTF8),
        ParseError::Syntax => at_root(TEXT_NOT_JSON),
        ParseError::Float
        | ParseError::DuplicateKey
        | ParseError::Surrogate
        | ParseError::Depth
        | ParseError::IntDigits => {
            let keyword = match e {
                ParseError::Float => TEXT_NUMBER_FRACTION,
                ParseError::DuplicateKey => TEXT_NAME_TWICE,
                ParseError::Surrogate => TEXT_LONE_SURROGATE,
                ParseError::IntDigits => TEXT_INTEGER_DIGITS,
                _ => TEXT_NESTING,
            };
            match text_place::fault_place(text) {
                Some(f) if std::mem::discriminant(&f.word) == std::mem::discriminant(&e) => {
                    (keyword, f.pointer, f.member)
                }
                _ => return Err(format!("{WORD}: fault: text_fault_place")),
            }
        }
    };
    let m = member.as_deref().map(declaration::cut);
    Ok(Refusal {
        pointer,
        rank: 0,
        keyword,
        expected: String::new(),
        actual_type: None,
        member: m.as_ref().map(|x| x.0.clone()),
        member_cut: m.is_some_and(|x| x.1),
    })
}

/// The whole check from the rows file's bytes and the declaration's bytes: the document's bytes with its count, or
/// the stop's line (no line feed). The rows are loaded and held to `wellFormed` first; the declaration, its leading
/// byte order mark taken off, goes to the module's `check`, and a refusal of its text becomes the document's one
/// refusal.
pub(crate) fn check_bytes(rows_bytes: &[u8], declaration_bytes: &[u8]) -> Result<(Vec<u8>, usize), String> {
    let rows = load_rows(rows_bytes).map_err(|e| format!("{WORD}: rows: {}", e.reason()))?;
    let well = declaration::well_formed(&rows);
    let text = without_bom(declaration_bytes);
    let refusals = match declaration::check(text, &rows) {
        Ok(refusals) => refusals,
        Err(e) => vec![text_refusal(text, e)?],
    };
    Ok((document(rows_bytes, declaration_bytes, well, &refusals), refusals.len()))
}
