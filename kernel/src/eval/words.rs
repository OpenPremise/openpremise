//! The words files, the part of each the load reads: the load is handed a list of them, none or more, beside the
//! vocabulary files, each by its bytes and its sha256 as a vocabulary file is (`kinds::Entry`'s form), in the
//! caller's order; each is read by `read` as one file, in the order handed, and the first fault of the first file that
//! has one refuses the load. A file's form's name is its `schema` member: the bare form
//! `assure-core.vocab.words-file.bare/v1`, or the later form `assure-core.vocab.words-file/v1`, which adds two keys
//! after the bare form's four and changes none of these. A load the caller says is a served claim's refuses where any
//! handed file is of the bare form. The bare form's keys, closed, in this order: `schema`; `answer_kinds`, each `{"kind", "stamp": [{"field",
//! "literals"}]}` (an answer kind's stamp fields with their closed lists); `count_kinds`, each `{"kind", "number",
//! "by", "whole": {"operand", "value"}}` (the kind whose facts carry a count's copy, that copy's integer operand, the
//! closed words it counts by, and the operand and value that say the listing is whole); `words`, the closed list of
//! words a row of the decision for each group may write, `no_case` among them. The later form adds, in this order:
//! `readings`, each `{"word", "reading"}`, one for each word of `words` in that list's order, the reading one of
//! `holds`, `disproven`, `not_established` and `none`, where `none` is the no-case word's reading and no other word's;
//! and `order`, the profile's order of words, highest first: every word of `words` once, the no-case word among them,
//! not beginning with the no-case word, not beginning with a word that reads holds, and no word that reads disproven or
//! not established after one that reads holds. A fold's table is made from that order (fold.rs; admit.rs holds it).
//! A row of the decision for each group is held to the one handed file whose `answer_kinds` lists its emit kind
//! (`listing`; admit.rs): so no answer kind may stand in two handed files, and where two list one kind the load is
//! refused after every file is read and before any row is held (`two_files`), by a way of its own that names no file.
//! The reader reads the kinds of the checked list and no row; each refusal has its own closed code and one fixed line.

use super::kinds::{Entry, KindList, OperandType, Sort, FIXED};
use super::pattern::Pattern;
use super::values::decl_of;
use super::Refusal;
use crate::json::{self, Value};
use crate::sha256;

/// The bare form's name.
pub const BARE_SCHEMA: &str = "assure-core.vocab.words-file.bare/v1";
/// The later form's name: the bare form's keys and two more, `readings` and `order`.
pub const SCHEMA: &str = "assure-core.vocab.words-file/v1";
/// The bare form's keys, closed, in this order.
const KEYS: [&str; 4] = ["schema", "answer_kinds", "count_kinds", "words"];
/// The later form's keys, closed, in this order.
const KEYS_LATER: [&str; 6] = ["schema", "answer_kinds", "count_kinds", "words", "readings", "order"];

/// A word's reading, in the later form.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Reading {
    Holds,
    Disproven,
    NotEstablished,
    /// The no-case word's, and no other word's.
    None,
}

/// The four reading words, each with its reading, in the order `Reading::parse` takes them: the one place each is
/// typed; the parse matches through it, and the answer words' list renders from it (kernel/src/lists.rs).
pub const READING_WORDS: [(&str, Reading); 4] = [
    ("holds", Reading::Holds),
    ("disproven", Reading::Disproven),
    ("not_established", Reading::NotEstablished),
    ("none", Reading::None),
];

impl Reading {
    fn parse(s: &str) -> Option<Reading> {
        READING_WORDS.iter().find(|(w, _)| *w == s).map(|(_, r)| *r)
    }
}
/// A literal and a word: the kind file form's word of a closed list.
const WORD: &str = "^[A-Za-z0-9][A-Za-z0-9_.-]{0,63}$";
/// The word every words file holds.
pub const NO_CASE: &str = "no_case";

/// The ways the words file's reader refuses, each with its closed code and its one fixed line.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum WordsWay {
    Digest,
    NotJson,
    Keys,
    Schema,
    Shape,
    KindUnknown,
    AnswerKindTwice,
    StampFieldTwice,
    StampFieldReserved,
    LiteralColon,
    LiteralPattern,
    CountNumber,
    WholeUndeclared,
    WordPattern,
    WordTwice,
    NoCaseAbsent,
    ReadingsNotWords,
    ReadingUnknown,
    ReadingNone,
    OrderTwice,
    OrderNotClosed,
    OrderNotTotal,
    OrderFirstNoCase,
    OrderFirstHolds,
    OrderAfterHolds,
    BareServed,
    AnswerKindTwoFiles,
}

pub const WORDS_WAYS: [WordsWay; 27] = [
    WordsWay::Digest,
    WordsWay::NotJson,
    WordsWay::Keys,
    WordsWay::Schema,
    WordsWay::Shape,
    WordsWay::KindUnknown,
    WordsWay::AnswerKindTwice,
    WordsWay::StampFieldTwice,
    WordsWay::StampFieldReserved,
    WordsWay::LiteralColon,
    WordsWay::LiteralPattern,
    WordsWay::CountNumber,
    WordsWay::WholeUndeclared,
    WordsWay::WordPattern,
    WordsWay::WordTwice,
    WordsWay::NoCaseAbsent,
    WordsWay::ReadingsNotWords,
    WordsWay::ReadingUnknown,
    WordsWay::ReadingNone,
    WordsWay::OrderTwice,
    WordsWay::OrderNotClosed,
    WordsWay::OrderNotTotal,
    WordsWay::OrderFirstNoCase,
    WordsWay::OrderFirstHolds,
    WordsWay::OrderAfterHolds,
    WordsWay::BareServed,
    WordsWay::AnswerKindTwoFiles,
];

impl WordsWay {
    pub fn code(self) -> &'static str {
        match self {
            WordsWay::Digest => "words_digest",
            WordsWay::NotJson => "words_not_json",
            WordsWay::Keys => "words_keys",
            WordsWay::Schema => "words_schema",
            WordsWay::Shape => "words_shape",
            WordsWay::KindUnknown => "words_kind_unknown",
            WordsWay::AnswerKindTwice => "words_answer_kind_twice",
            WordsWay::StampFieldTwice => "words_stamp_field_twice",
            WordsWay::StampFieldReserved => "words_stamp_field_reserved",
            WordsWay::LiteralColon => "words_literal_colon",
            WordsWay::LiteralPattern => "words_literal_pattern",
            WordsWay::CountNumber => "words_count_number",
            WordsWay::WholeUndeclared => "words_whole_undeclared",
            WordsWay::WordPattern => "words_word_pattern",
            WordsWay::WordTwice => "words_word_twice",
            WordsWay::NoCaseAbsent => "words_no_case_absent",
            WordsWay::ReadingsNotWords => "words_readings_not_words",
            WordsWay::ReadingUnknown => "words_reading_unknown",
            WordsWay::ReadingNone => "words_reading_none",
            WordsWay::OrderTwice => "words_order_twice",
            WordsWay::OrderNotClosed => "words_order_not_closed",
            WordsWay::OrderNotTotal => "words_order_not_total",
            WordsWay::OrderFirstNoCase => "words_order_first_no_case",
            WordsWay::OrderFirstHolds => "words_order_first_holds",
            WordsWay::OrderAfterHolds => "words_order_after_holds",
            WordsWay::BareServed => "words_bare_served",
            WordsWay::AnswerKindTwoFiles => "words_answer_kind_two_files",
        }
    }

    pub fn text(self) -> &'static str {
        match self {
            WordsWay::Digest => "the words file's sha256 is not the sha256 of its bytes",
            WordsWay::NotJson => "the words file is not one JSON document with no repeated key",
            WordsWay::Keys => "the words file's keys are not schema, answer_kinds, count_kinds and words, and in the later form readings and order, in that order",
            WordsWay::Schema => "the words file's schema is not the bare form's name nor the later form's",
            WordsWay::Shape => "an entry of the words file is not of the entry's form",
            WordsWay::KindUnknown => "a kind the words file names is not a kind of the list handed in",
            WordsWay::AnswerKindTwice => "an answer kind stands twice in the words file",
            WordsWay::StampFieldTwice => "a stamp field stands twice in one answer kind of the words file",
            WordsWay::StampFieldReserved => "a stamp field of the words file is a fixed name, evidence, word or missing",
            WordsWay::LiteralColon => "a stamp literal of the words file holds a colon",
            WordsWay::LiteralPattern => "a stamp literal of the words file is outside the word pattern of the kind file form",
            WordsWay::CountNumber => "a count kind's number is not an integer operand of sort value of that kind",
            WordsWay::WholeUndeclared => "a count kind's whole operand is not an operand that kind declares",
            WordsWay::WordPattern => "a word of the words file is outside the word pattern of the kind file form",
            WordsWay::WordTwice => "a word stands twice in the words file",
            WordsWay::NoCaseAbsent => "the words file's words do not hold no_case",
            WordsWay::ReadingsNotWords => "the words file's readings are not one for each of its words, in their order",
            WordsWay::ReadingUnknown => "a reading of the words file is not holds, disproven, not_established or none",
            WordsWay::ReadingNone => "the words file reads none on a word other than no_case, or reads no_case other than none",
            WordsWay::OrderTwice => "the words file's order names a word twice",
            WordsWay::OrderNotClosed => "the words file's order names a word that is no word of the file",
            WordsWay::OrderNotTotal => "the words file's order does not name every word of the file",
            WordsWay::OrderFirstNoCase => "the words file's order begins with no_case",
            WordsWay::OrderFirstHolds => "the words file's order begins with a word that reads holds",
            WordsWay::OrderAfterHolds => "the words file's order puts a word that reads disproven or not established after a word that reads holds",
            WordsWay::BareServed => "a words file of the bare form is handed to a load the caller says is a served claim's",
            WordsWay::AnswerKindTwoFiles => "an answer kind stands in two of the words files handed in",
        }
    }
}

/// An answer kind's stamp, as the words file declares it.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct AnswerKind {
    pub kind: String,
    /// Each stamp field with its closed list of literals, in the file's order.
    pub stamp: Vec<(String, Vec<String>)>,
}

/// A count the words file declares: the kind whose facts carry its copy, the copy's operand, the words it counts by,
/// and the operand and value that say the listing is whole.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct CountKind {
    pub kind: String,
    pub number: String,
    pub by: Vec<String>,
    pub whole: String,
    pub whole_value: String,
}

/// A read words file.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Words {
    pub answer_kinds: Vec<AnswerKind>,
    pub count_kinds: Vec<CountKind>,
    pub words: Vec<String>,
    /// The later form's: each word's reading, in the order of `words`; none for a file of the bare form.
    pub readings: Option<Vec<(String, Reading)>>,
    /// The later form's: the profile's order of words, highest first; none for a file of the bare form.
    pub order: Option<Vec<String>>,
}

impl Words {
    /// A word's reading; none for a file of the bare form or a word the file does not hold.
    pub fn reading(&self, w: &str) -> Option<Reading> {
        self.readings.as_ref().and_then(|rs| rs.iter().find(|(x, _)| x == w).map(|(_, r)| *r))
    }

    pub fn answer_kind(&self, kind: &str) -> Option<&AnswerKind> {
        self.answer_kinds.iter().find(|a| a.kind == kind)
    }

    /// The counts whose copy a fact of `kind` carries, in the file's order.
    pub fn counts_of(&self, kind: &str) -> Vec<&CountKind> {
        self.count_kinds.iter().filter(|c| c.kind == kind).collect()
    }
}

/// The refusal of a load the caller says is a served claim's, handed a file of the bare form.
pub fn refuse_bare_served() -> Refusal {
    refuse(WordsWay::BareServed)
}

/// NO ANSWER KIND IN TWO HANDED FILES: the read files, in the order handed; where the `answer_kinds` of two of them
/// list one kind, the load is refused by its one line, which names no file.
pub fn two_files(files: &[Words]) -> Result<(), Refusal> {
    for (n, w) in files.iter().enumerate() {
        if w.answer_kinds.iter().any(|a| files[..n].iter().any(|e| e.answer_kind(&a.kind).is_some())) {
            return Err(refuse(WordsWay::AnswerKindTwoFiles));
        }
    }
    Ok(())
}

/// A ROW's FILE: the one handed file whose `answer_kinds` lists `kind` (one at most, by `two_files`); none where no
/// handed file lists it.
pub fn listing<'a>(files: &'a [Words], kind: &str) -> Option<&'a Words> {
    files.iter().find(|w| w.answer_kind(kind).is_some())
}

fn refuse(w: WordsWay) -> Refusal {
    Refusal::document(format!("the words file: {}", w.text()))
}

fn s(v: &Value) -> Result<&str, Refusal> {
    match v {
        Value::Str(x) => Ok(x.as_str()),
        _ => Err(refuse(WordsWay::Shape)),
    }
}

fn arr(v: &Value) -> Result<&[Value], Refusal> {
    match v {
        Value::Arr(a) => Ok(a.as_slice()),
        _ => Err(refuse(WordsWay::Shape)),
    }
}

/// An object with exactly these keys in this order.
fn obj<'a>(v: &'a Value, keys: &[&str]) -> Result<Vec<&'a Value>, Refusal> {
    match v {
        Value::Obj(m) if m.len() == keys.len() && m.iter().zip(keys.iter()).all(|((k, _), want)| k == want) => {
            Ok(m.iter().map(|(_, x)| x).collect())
        }
        _ => Err(refuse(WordsWay::Shape)),
    }
}

/// Read one handed words file against the checked list; its first fault refuses the load.
pub fn read(entry: &Entry, kinds: &KindList) -> Result<Words, Refusal> {
    if sha256::hex(&entry.bytes) != entry.sha256 {
        return Err(refuse(WordsWay::Digest));
    }
    let doc: Value = json::parse_unique(&entry.bytes).map_err(|_| refuse(WordsWay::NotJson))?;
    let top: &[(String, Value)] = match &doc {
        Value::Obj(m) => m.as_slice(),
        _ => return Err(refuse(WordsWay::NotJson)),
    };
    let later: bool = top.len() == KEYS_LATER.len();
    let keys: &[&str] = if later { &KEYS_LATER } else { &KEYS };
    if top.len() != keys.len() || !top.iter().zip(keys.iter()).all(|((k, _), want)| k == want) {
        return Err(refuse(WordsWay::Keys));
    }
    let schema: &str = s(&top[0].1).map_err(|_| refuse(WordsWay::Schema))?;
    if schema != if later { SCHEMA } else { BARE_SCHEMA } {
        return Err(refuse(WordsWay::Schema));
    }
    let word = Pattern::compile(WORD);
    let known = |k: &str| -> Result<(), Refusal> {
        match decl_of(kinds, k) {
            Some(_) => Ok(()),
            None => Err(refuse(WordsWay::KindUnknown)),
        }
    };

    let mut answer_kinds: Vec<AnswerKind> = Vec::new();
    for a in arr(&top[1].1)? {
        let f = obj(a, &["kind", "stamp"])?;
        let kind = s(f[0])?.to_string();
        known(&kind)?;
        if answer_kinds.iter().any(|x| x.kind == kind) {
            return Err(refuse(WordsWay::AnswerKindTwice));
        }
        let mut stamp: Vec<(String, Vec<String>)> = Vec::new();
        for e in arr(f[1])? {
            let g = obj(e, &["field", "literals"])?;
            let field = s(g[0])?.to_string();
            if stamp.iter().any(|(n, _)| *n == field) {
                return Err(refuse(WordsWay::StampFieldTwice));
            }
            if FIXED.contains(&field.as_str()) || field == "word" || field == "missing" {
                return Err(refuse(WordsWay::StampFieldReserved));
            }
            let mut literals: Vec<String> = Vec::new();
            for l in arr(g[1])? {
                let l = s(l)?;
                if l.contains(':') {
                    return Err(refuse(WordsWay::LiteralColon));
                }
                if !word.matches(l) {
                    return Err(refuse(WordsWay::LiteralPattern));
                }
                literals.push(l.to_string());
            }
            stamp.push((field, literals));
        }
        answer_kinds.push(AnswerKind { kind, stamp });
    }

    let mut count_kinds: Vec<CountKind> = Vec::new();
    for c in arr(&top[2].1)? {
        let f = obj(c, &["kind", "number", "by", "whole"])?;
        let kind = s(f[0])?.to_string();
        known(&kind)?;
        let k = match decl_of(kinds, &kind) {
            Some((k, _)) => k,
            None => return Err(refuse(WordsWay::KindUnknown)),
        };
        let number = s(f[1])?.to_string();
        if !k.operands.iter().any(|o| o.name == number && o.ty == OperandType::Integer && o.sort == Sort::Value) {
            return Err(refuse(WordsWay::CountNumber));
        }
        let mut by: Vec<String> = Vec::new();
        for w in arr(f[2])? {
            let w = s(w)?;
            if !word.matches(w) {
                return Err(refuse(WordsWay::WordPattern));
            }
            by.push(w.to_string());
        }
        let g = obj(f[3], &["operand", "value"])?;
        let whole = s(g[0])?.to_string();
        let whole_value = s(g[1])?.to_string();
        if !k.operands.iter().any(|o| o.name == whole) {
            return Err(refuse(WordsWay::WholeUndeclared));
        }
        count_kinds.push(CountKind { kind, number, by, whole, whole_value });
    }

    let mut words: Vec<String> = Vec::new();
    for w in arr(&top[3].1)? {
        let w = s(w)?;
        if !word.matches(w) {
            return Err(refuse(WordsWay::WordPattern));
        }
        if words.iter().any(|x| x == w) {
            return Err(refuse(WordsWay::WordTwice));
        }
        words.push(w.to_string());
    }
    if !words.iter().any(|w| w == NO_CASE) {
        return Err(refuse(WordsWay::NoCaseAbsent));
    }
    if !later {
        return Ok(Words { answer_kinds, count_kinds, words, readings: None, order: None });
    }

    // the later form: each word's reading, then the order
    let rs: &[Value] = arr(&top[4].1)?;
    if rs.len() != words.len() {
        return Err(refuse(WordsWay::ReadingsNotWords));
    }
    let mut readings: Vec<(String, Reading)> = Vec::new();
    for (e, w) in rs.iter().zip(words.iter()) {
        let f = obj(e, &["word", "reading"])?;
        if s(f[0])? != w {
            return Err(refuse(WordsWay::ReadingsNotWords));
        }
        let r: Reading = Reading::parse(s(f[1])?).ok_or_else(|| refuse(WordsWay::ReadingUnknown))?;
        if (r == Reading::None) != (w == NO_CASE) {
            return Err(refuse(WordsWay::ReadingNone));
        }
        readings.push((w.clone(), r));
    }
    let mut order: Vec<String> = Vec::new();
    for w in arr(&top[5].1)? {
        let w = s(w)?;
        if order.iter().any(|x| x == w) {
            return Err(refuse(WordsWay::OrderTwice));
        }
        if !words.iter().any(|x| x == w) {
            return Err(refuse(WordsWay::OrderNotClosed));
        }
        order.push(w.to_string());
    }
    if words.iter().any(|w| !order.contains(w)) {
        return Err(refuse(WordsWay::OrderNotTotal));
    }
    let reading_of = |w: &str| readings.iter().find(|(x, _)| x == w).map(|(_, r)| *r);
    if order.first().map(|w| w.as_str()) == Some(NO_CASE) {
        return Err(refuse(WordsWay::OrderFirstNoCase));
    }
    if order.first().and_then(|w| reading_of(w)) == Some(Reading::Holds) {
        return Err(refuse(WordsWay::OrderFirstHolds));
    }
    let mut seen_holds = false;
    for w in &order {
        match reading_of(w) {
            Some(Reading::Holds) => seen_holds = true,
            Some(Reading::Disproven) | Some(Reading::NotEstablished) if seen_holds => return Err(refuse(WordsWay::OrderAfterHolds)),
            _ => {}
        }
    }
    Ok(Words { answer_kinds, count_kinds, words, readings: Some(readings), order: Some(order) })
}
