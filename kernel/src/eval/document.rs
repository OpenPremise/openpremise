//! The document of one run of the evaluator, as the `eval` subcommand writes it: a pure function of the vocabulary
//! list handed in, the list of words files handed in, whether the caller says the rows are a served claim's, the rule set's bytes and the facts
//! document's bytes (no I/O, no clock, no environment). It returns the document's bytes or the one line of a stop. The
//! document is one JSON object written with its keys sorted and no white space, ended by one line feed: `readings`,
//! `facts` and `certificates` as the run gives them, in run order, and `stamp`, whose key set is closed: `mode`
//! (`served` or `migration`), `rules_sha256`, `facts_sha256` and `vocabulary_sha256`. The list's digest is the sha256
//! of one line for each entry, `kinds <sha256>` for an entry opened to served claims and `migration-kinds <sha256>`
//! for one marked migration-only, each ended by a line feed, the lines in ascending byte order and joined with nothing
//! between them; so it does not depend on the order the entries are handed in. For each words file handed in (a list
//! of none or more), one line more, `words <sha256>` ended by a line feed, stands among them in that one ascending
//! byte order, whatever order the words files are handed in. One digest handed in twice with one mark, or one words
//! file's digest handed in twice, stops the run with one line before the evaluator is called.

use super::kinds::Entry;
use super::values::Stop;
use crate::json::{self, Value};
use crate::sha256;
use crate::trunk::facts::StagedFacts;

/// The line of a stop where the evaluator gives none of its own: a value of type kind that names no kind of the list.
pub const NOT_TOGETHER: &str = "eval: refused: a value of type kind in the facts document names no kind of the vocabulary list";
/// The line of one digest handed in twice with one mark, and of one words file's digest handed in twice.
pub const TWICE: &str = "eval: vocabulary: one vocabulary file is handed in twice";

const CHECK_ANSWER_MALFORMED: &str = "check: answer: not the evaluating word's document";

/// The digest of the list, over the stated lines in ascending byte order: one for each vocabulary file and one for
/// each words file.
pub fn list_digest(list: &[Entry], words: &[Entry]) -> String {
    let mut lines: Vec<String> = list
        .iter()
        .map(|e| format!("{} {}\n", if e.open_to_served { "kinds" } else { "migration-kinds" }, e.sha256))
        .collect();
    for w in words {
        lines.push(format!("words {}\n", w.sha256));
    }
    lines.sort();
    sha256::hex(lines.concat().as_bytes())
}

/// The document's bytes, or the stop's one line: the evaluator's own refusal line, as `Refusal::line` gives it, or
/// the line of a digest handed in twice.
pub fn run(list: &[Entry], words: &[Entry], served: bool, rules: &[u8], facts: &[u8]) -> Result<Vec<u8>, String> {
    let doc = build(list, words, served, rules, FactsSource::Bytes(facts))?;
    let mut bytes = json::canonical(&doc);
    bytes.push(b'\n');
    Ok(bytes)
}

/// The canonical answer with a declaration digest. Its owned JSON has already passed the
/// unique reader's checks and stands in the same key order as the canonical bytes.
pub(crate) struct BoundAnswer(Value);

impl BoundAnswer {
    pub(crate) fn document(&self) -> &Value {
        &self.0
    }

    pub(crate) fn bytes(&self) -> Vec<u8> {
        let mut bytes = json::ordered(&self.0);
        bytes.push(b'\n');
        bytes
    }
}

pub(crate) enum FactsSource<'a> {
    Bytes(&'a [u8]),
    Staged(StagedFacts),
}

pub(crate) fn bound(
    list: &[Entry],
    words: &[Entry],
    served: bool,
    rules: &[u8],
    facts: FactsSource<'_>,
    declaration_sha256: &str,
) -> Result<BoundAnswer, String> {
    let mut doc = build(list, words, served, rules, facts)?;
    bind_declaration(&mut doc, declaration_sha256)?;
    Ok(BoundAnswer(doc))
}

fn build(
    list: &[Entry],
    words: &[Entry],
    served: bool,
    rules: &[u8],
    facts: FactsSource<'_>,
) -> Result<Value, String> {
    for (n, e) in list.iter().enumerate() {
        for d in &list[..n] {
            if d.sha256 == e.sha256 && d.open_to_served == e.open_to_served {
                return Err(TWICE.to_string());
            }
        }
    }
    for (n, e) in words.iter().enumerate() {
        if words[..n].iter().any(|d| d.sha256 == e.sha256) {
            return Err(TWICE.to_string());
        }
    }
    let evaluated = match facts {
        FactsSource::Bytes(bytes) => super::evaluate(list, words, served, rules, bytes)
            .map(|run| (run, sha256::hex(bytes))),
        FactsSource::Staged(StagedFacts { bytes, items, sha256 }) => {
            let input = super::run::FactDocument::Staged { bytes, items };
            super::evaluate_document(list, words, served, rules, input).map(|run| (run, sha256))
        }
    };
    let (ran, facts_sha256) = match evaluated {
        Ok(r) => r,
        Err(Stop::Refused(r)) => return Err(r.line()),
        Err(Stop::NotTogether(_)) => return Err(NOT_TOGETHER.to_string()),
    };
    let stamp = Value::Obj(vec![
        ("mode".to_string(), Value::Str((if served { "served" } else { "migration" }).to_string())),
        ("rules_sha256".to_string(), Value::Str(sha256::hex(rules))),
        ("facts_sha256".to_string(), Value::Str(facts_sha256)),
        ("vocabulary_sha256".to_string(), Value::Str(list_digest(list, words))),
    ]);
    let mut doc = match ran.into_json() {
        Value::Obj(items) => items,
        _ => Vec::new(),
    };
    doc.push(("stamp".to_string(), stamp));
    Ok(Value::Obj(doc))
}

fn bind_declaration(doc: &mut Value, sum: &str) -> Result<(), String> {
    let Value::Obj(fields) = doc else { return Err(CHECK_ANSWER_MALFORMED.to_owned()) };
    fields.push(("declaration_sha256".to_owned(), Value::Str(sum.to_owned())));
    normalize_unique(doc, 0).then_some(()).ok_or_else(|| CHECK_ANSWER_MALFORMED.to_owned())
}

/// Preserve the unique JSON read formerly performed on the serialized answer.
/// Strings are valid by construction. The container and integer bounds match
/// json::parse_unique, including normalization of negative zero. Sorting keys as
/// canonical JSON writes them lets claims read the same order without reparsing.
fn normalize_unique(value: &mut Value, depth: usize) -> bool {
    match value {
        Value::Obj(fields) => {
            if depth >= json::DECLARATION_MAX_NESTING {
                return false;
            }
            fields.sort_unstable_by(|a, b| a.0.cmp(&b.0));
            fields.windows(2).all(|pair| pair[0].0 != pair[1].0)
                && fields.iter_mut().all(|(_, child)| normalize_unique(child, depth + 1))
        }
        Value::Arr(items) => {
            depth < json::DECLARATION_MAX_NESTING && items.iter_mut().all(|child| normalize_unique(child, depth + 1))
        }
        Value::Int(text) => {
            let digits = text.strip_prefix('-').unwrap_or(text);
            if !digits.is_empty() && digits.len() <= json::MAX_INT_DIGITS
                && (digits.len() == 1 || !digits.starts_with('0'))
                && digits.bytes().all(|byte| byte.is_ascii_digit())
            {
                if text == "-0" {
                    *text = "0".to_owned();
                }
                true
            } else if let Ok(Value::Int(parsed)) = json::parse_unique(text.as_bytes()) {
                *text = parsed;
                true
            } else {
                false
            }
        }
        Value::Null | Value::Bool(_) | Value::Str(_) => true,
    }
}

#[cfg(test)]
mod declaration_tests {
    use super::*;

    #[test]
    fn bound_document_matches_the_previous_serialize_and_read_path() {
        let mut generated = Value::Obj(vec![
            ("text".to_owned(), Value::Str("é\n".to_owned())),
            ("facts".to_owned(), Value::Arr(vec![Value::Int("-0".to_owned())])),
            ("stamp".to_owned(), Value::Obj(vec![("facts_sha256".to_owned(), Value::Str("facts".to_owned()))])),
        ]);
        let Value::Obj(mut prior) = json::parse_unique(&json::canonical(&generated)).unwrap() else { unreachable!() };
        prior.push(("declaration_sha256".to_owned(), Value::Str("declaration".to_owned())));
        bind_declaration(&mut generated, "declaration").unwrap();
        let generated = BoundAnswer(generated);
        let prior = json::canonical(&Value::Obj(prior));
        assert_eq!(generated.bytes().strip_suffix(b"\n"), Some(prior.as_slice()));
        assert_eq!(json::ordered(generated.document()), prior);
    }

    #[test]
    fn bound_document_keeps_unique_read_refusals() {
        let duplicate = Value::Obj(vec![("key".to_owned(), Value::Null), ("key".to_owned(), Value::Null)]);
        let over_depth = (0..json::DECLARATION_MAX_NESTING).fold(Value::Null, |inner, _| Value::Arr(vec![inner]));
        for invalid in [duplicate, over_depth, Value::Int("9".repeat(json::MAX_INT_DIGITS + 1))] {
            let mut generated = Value::Obj(vec![("nested".to_owned(), invalid)]);
            assert!(json::parse_unique(&json::canonical(&generated)).is_err());
            assert_eq!(bind_declaration(&mut generated, "sum").unwrap_err(), CHECK_ANSWER_MALFORMED);
        }
        let mut already_bound = Value::Obj(vec![("declaration_sha256".to_owned(), Value::Null)]);
        assert_eq!(bind_declaration(&mut already_bound, "sum").unwrap_err(), CHECK_ANSWER_MALFORMED);
    }
}

#[cfg(test)]
mod gap_chain_cases;
