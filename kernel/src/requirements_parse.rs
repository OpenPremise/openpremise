//! The word `requirements-parse`: every line of a requirements file F offered to every obligation of the handed
//! sentences files, and every reading it gives kept, none chosen, written as the requirements parse document (schema
//! assure-core.requirements-parse/v2, `SCHEMA` below). Pure over what it is handed: F's bytes and the loaded
//! profiles (loaded by the caller as the kinds' words load them). It opens no file, reads or writes no rule file,
//! declaration or claims document, and decides no grade, hold or disproven.
//!
//! F's LINES are the grade word's (`reading_grades::lines`): from the start or a line feed to the next line feed or the
//! end, the line feed excluded, a carriage return kept, no line after a final line feed, so an empty F has none. Every
//! line is offered; none is skipped. A line's TEXT is what the grade word hands `parse` for it: `line_text` of the
//! grade word over the line's bytes and its word lists, with no value of a declaration (this word takes none), so a
//! label or tag the grade word sets aside is set aside here too; where the line is not UTF-8, its bytes as they are.
//! A LIMIT: the grade word keeps a label or tag that holds a declared value of the kind whole, and this word, handed
//! no declaration, sets it aside; there the two cut the line differently.
//!
//! The document is one JSON object, `{"schema", "lines"}`; `lines` holds one item per line of F, in F's order:
//! `line` (its number, from 1), `sha256` (of the line's bytes), `item` (whether it is a list item, the grade word's
//! `is_item`) and `readings`: for EVERY obligation of the handed files, in the files' order and each file's order,
//! whose parse of the line's text is not null, `{"profile", "obligation", "values"}`, in that order (the id of the
//! profile whose sentences file holds the obligation, the file's own `profile_id`; the obligation's id; and the values
//! the parse gives); the empty list where no obligation parses it. NONE CHOSEN: a line two obligations parse carries
//! both, and where two profiles hold one obligation id each gives its own reading under that id, in the files' order,
//! the two told apart by `profile`.
//!
//! A reading here is a parse of the line's text with no declared values; it is not the grade word's parse and is not
//! `parsed`: a consumer takes no reading as parsed, or as a claim, without the grade word's own parse of the line.
//!
//! THE READER: each line's parse is made through `read_line` below and nowhere else; it is the one place the data
//! lane's reader replaces `sentences::words::parse`, by one change and no other.

use crate::json::{self, Value};
use crate::k1::Fail;
use crate::reading_grades;
use crate::sentences::{words, Obligation, Profile};
use crate::sha256;

/// The document's schema word.
pub const SCHEMA: &str = "assure-core.requirements-parse/v2";

/// The reader: one obligation's parse of one line's text, the values or `null`. The one call of the per-line parse;
/// the data lane's reader replaces `words::parse` here and nowhere else.
fn read_line(o: &Obligation, text: &[u8]) -> Value {
    words::parse(o, text)
}

/// The requirements parse document of F over the handed profiles.
pub fn run(requirements: &[u8], profiles: &[Profile]) -> Result<Vec<u8>, Fail> {
    let l = reading_grades::lists().map_err(|e| Fail(format!("requirements-parse: {}", e.0)))?;
    let mut items: Vec<Value> = Vec::new();
    for (n, bytes) in reading_grades::lines(requirements).into_iter().enumerate() {
        let text = reading_grades::line_text(bytes, &l, &[]);
        let text: &[u8] = text.as_deref().map_or(bytes, str::as_bytes);
        let mut readings: Vec<Value> = Vec::new();
        for (p, o) in profiles.iter().flat_map(|p| p.obligations.iter().map(move |o| (p, o))) {
            let values = read_line(o, text);
            if !matches!(values, Value::Null) {
                readings.push(Value::Obj(vec![
                    ("profile".to_string(), Value::Str(p.profile_id.clone())),
                    ("obligation".to_string(), Value::Str(o.id.clone())),
                    ("values".to_string(), values),
                ]));
            }
        }
        items.push(Value::Obj(vec![
            ("line".to_string(), Value::Int((n + 1).to_string())),
            ("sha256".to_string(), Value::Str(sha256::hex(bytes))),
            ("item".to_string(), Value::Bool(reading_grades::is_item(bytes))),
            ("readings".to_string(), Value::Arr(readings)),
        ]));
    }
    let doc = Value::Obj(vec![
        ("schema".to_string(), Value::Str(SCHEMA.to_string())),
        ("lines".to_string(), Value::Arr(items)),
    ]);
    Ok(json::ordered(&doc))
}
