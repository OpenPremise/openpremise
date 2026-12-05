//! The file outcome's lists, read at build time with include_str! from the data file kernel/vocab/SYNTAX-DATA.json
//! (schema vocab.syntax-data/v1; nothing is read at run time): each stage's words, `stages` in order and
//! `unplaced_stages` with no order, and the one passing word. A word's stage is found by its name, never by an order
//! number. Read only under the snapshot's next schema word.

use crate::json::{self, Value};

const DATA: &str = include_str!(concat!(env!("CARGO_MANIFEST_DIR"), "/vocab/SYNTAX-DATA.json"));

/// The decode stage's word for bytes that fail the strict UTF-8 decode, held to stand in that stage's list.
const NOT_UTF8: &str = "not_utf8";
/// The entry stage's word for a name that is not a path; it never stands in `files`, held to stand in that list.
const NAME_WORD: &str = "path_form";

/// What a word's stage asks of an entry's members (the entry-and-word table).
#[derive(Clone, Copy, PartialEq, Eq)]
pub enum Form {
    /// Either cap's word: no tree, no error, no content_b64, sha256 or bytes.
    Capped,
    /// A decode or node-form word: no tree, no error, all three of the bytes' members.
    Bytes,
    /// A parse word: an error, no tree, all three of the bytes' members.
    Error,
    /// A symbol-table or code word, or the passing word: a tree, no error, all three of the bytes' members.
    Tree,
}

pub struct Lists {
    stages: Vec<(String, Vec<String>)>,
    pub passing: String,
}

fn words(v: &Value) -> Vec<String> {
    match v.get("outcomes") {
        Some(Value::Arr(a)) => a.iter().filter_map(|w| w.as_str().map(str::to_string)).collect(),
        _ => Vec::new(),
    }
}

fn stage_lists(doc: &Value, key: &str, out: &mut Vec<(String, Vec<String>)>) {
    if let Some(Value::Arr(items)) = doc.get(key) {
        for item in items {
            if let Some(name) = item.get("stage").and_then(Value::as_str) {
                out.push((name.to_string(), words(item)));
            }
        }
    }
}

impl Lists {
    /// The lists of the data file. A data file without them gives empty lists, under which no word is admitted.
    pub fn load() -> Lists {
        let mut stages = Vec::new();
        let mut passing = String::new();
        if let Ok(doc) = json::parse(DATA.as_bytes()) {
            stage_lists(&doc, "stages", &mut stages);
            stage_lists(&doc, "unplaced_stages", &mut stages);
            if let Some(p) = doc.get("passing").and_then(Value::as_str) {
                passing = p.to_string();
            }
        }
        Lists { stages, passing }
    }

    fn stage_of(&self, word: &str) -> Option<&str> {
        self.stages.iter().find(|(_, ws)| ws.iter().any(|w| w == word)).map(|(s, _)| s.as_str())
    }

    fn is_of(&self, stage: &str, word: &str, named: &str) -> bool {
        word == named && self.stage_of(word) == Some(stage)
    }

    /// Whether `word` is one word of the lists or the passing word.
    pub fn admits(&self, word: &str) -> bool {
        (!self.passing.is_empty() && word == self.passing) || self.stage_of(word).is_some()
    }

    /// The form a word asks of its entry; None for the entry stage's name word, which never stands in `files`, and
    /// for a word outside the lists.
    pub fn form(&self, word: &str) -> Option<Form> {
        if !self.passing.is_empty() && word == self.passing {
            return Some(Form::Tree);
        }
        match self.stage_of(word) {
            Some("entry") if self.is_of("entry", word, NAME_WORD) => None,
            Some("entry") => Some(Form::Capped),
            Some("decode") | Some("node_form") => Some(Form::Bytes),
            Some("parse") => Some(Form::Error),
            Some("symbol_table") | Some("code") => Some(Form::Tree),
            _ => None,
        }
    }

    /// Whether `word` is the decode stage's not-UTF-8 word.
    pub fn is_not_utf8(&self, word: &str) -> bool {
        self.is_of("decode", word, NOT_UTF8)
    }
}
