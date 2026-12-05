//! The maker of ho.sts_syntax, step 13, after ho.cookie_doc: one fact for each key of the facts' `selected_scope.
//! endpoint_tokens`, in the object's order, made only where the selection reads `complete` (mod.rs, `selection`);
//! none otherwise. `endpoint` is the key as sent and "the record" the first item of `endpoints` that is an object
//! whose `endpoint_id` is that text (mod.rs, `record`). The words it shares by name with the other endpoint kinds
//! (`records_read`, `record`, `capture`, `head_word`, `header_coverage`, `policy_status`, `withheld_read`) are
//! written by the functions of mod.rs those makers call; `field_identity` as ho.framing writes it (framing.rs), by a
//! function of this file; `scheme` as ho.hdr_endpoint writes it (hdr_endpoint.rs), by a function of this file.
//!
//! `status_class`: the record's `facts.status_code` read by its written digits: `405` and `501` for those integers;
//! `error` for any other integer of three digits whose first is 4 or 5 (400 to 599); `other` for any other integer
//! of three digits whose first is 1 to 5 (100 to 599, the range a response's status takes); `unread` for an integer
//! outside that range, and where there is no record, `facts` is absent or no object, or the member is absent, null
//! or no integer. The range is read by `status_in_range` of ho.framing (framing.rs), which this file calls, so the
//! makers read the range by one function.
//!
//! The record's `facts.hsts`, read whole, each item as one of the collector's three shapes (mod.rs, `sts_shape`):
//! `sts_read` is `unread` where there is no record, `facts` is absent or no object, or the member is absent or no
//! list; `item_unreadable` where an item is not one of the three shapes; `listed` otherwise, an empty list among
//! them. `count`, the count word of the list read whole: `none` for no item, `one` for one, `several` for more than
//! one; `observed_count` the same word over the items whose status is `observed`; each `unread` where the list does
//! not read `listed`. Each item's syntax word is its `syntax` where that is the text `valid`, `invalid` or
//! `unknown`, as the collector writes it, and `unread` for any other value or none. Of the items, each word `some`
//! where the list reads `listed` and an item has it, `none` where it reads `listed` and none has, `unread`
//! otherwise: `representation` and `not_observed`, the item's status; `invalid`, `unknown` and `syntax_unread`, the
//! item's syntax word; `observed_invalid`, an item whose status is `observed` and whose syntax word is `invalid`.
//! `sts_fields`, from the record's `fields` against the list, for the identity
//! `allowlisted:strict-transport-security`: the words of ho.hdr_endpoint's `sts_fields` (hdr_endpoint.rs).
//!
//! `collector_generation`: the facts file's top-level `collector_generation`, the collector's word on its own
//! release, the same on every fact of the file: `1` where the member is absent; an integer greater than zero as its
//! written digits; `unread` where the facts file is not read as an object, and for any other value (zero, a negative
//! integer, a text, a number with a point or an exponent, null, a list or an object). A member written twice is a
//! name twice in one object, which the folder's reader does not read: the file reads `unreadable`, and no fact is
//! made. The maker reads no other top-level member for it and judges nothing of the number: which generations a
//! collector premise names is the rules' to read.
//!
//! The maker decides nothing of a requirement: whether a Strict-Transport-Security line is withheld is read by the
//! kind's lookups into ho.withheld, and the words are joined by the rules alone.

use super::{capture, get, head_word, header_coverage, policy_status, record_word, Node};
use super::Node as Json;
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "ho.sts_syntax";

/// The identity the collector writes on a field of the Strict-Transport-Security name.
const STS_IDENTITY: &str = "allowlisted:strict-transport-security";

/// The operands of the kind, in the order the maker writes them.
const OPERANDS: [&str; 22] = [
    "endpoint",
    "records_read",
    "record",
    "capture",
    "head_word",
    "header_coverage",
    "withheld_read",
    "field_identity",
    "status_class",
    "policy_status",
    "scheme",
    "sts_read",
    "count",
    "observed_count",
    "representation",
    "not_observed",
    "invalid",
    "unknown",
    "syntax_unread",
    "observed_invalid",
    "sts_fields",
    "collector_generation",
];

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &OPERANDS)?;
    let files = super::Files::of(super::input(given.input)?);
    let (selection, keys) = super::selection(&files);
    if selection != "complete" {
        return Ok(Vec::new());
    }
    let records = super::records_read(&files);
    let withheld = super::withheld(&files).0;
    let generation = generation(&files);
    Ok(keys
        .iter()
        .map(|id| {
            let rec = super::record(&files, id);
            let (read, items) = items(rec);
            let listed = read == "listed";
            let has = |f: &dyn Fn(&(&str, &str)) -> bool| match (listed, items.iter().any(f)) {
                (true, true) => "some",
                (true, false) => "none",
                _ => "unread",
            };
            let observed = items.iter().filter(|(s, _)| *s == "observed").count();
            let words = [
                records,
                record_word(&files, rec),
                capture(&files, rec),
                head_word(rec),
                header_coverage(rec),
                withheld,
                field_identity(rec),
                status_class(rec),
                policy_status(rec),
                scheme(rec),
                read,
                count(listed, items.len()),
                count(listed, observed),
                has(&|(s, _)| *s == "representation"),
                has(&|(s, _)| *s == "not_observed"),
                has(&|(_, y)| *y == "invalid"),
                has(&|(_, y)| *y == "unknown"),
                has(&|(_, y)| *y == "unread"),
                has(&|(s, y)| *s == "observed" && *y == "invalid"),
                fields(rec),
            ];
            let mut values = vec![Value::Str(id.to_string())];
            values.extend(words.iter().map(|w| Value::Str(w.to_string())));
            values.push(Value::Str(generation.clone()));
            Made { kind: KIND.to_string(), status: Status::Known, values }
        })
        .collect())
}

/// The record's `facts.hsts` read, with each item's (status, syntax) words where it reads `listed`.
fn items(rec: Option<&[(String, Node)]>) -> (&'static str, Vec<(&'static str, &'static str)>) {
    super::listed_items(rec, "hsts", |n| Some((super::sts_shape(n)?, syntax(n))))
}

/// An item's `syntax` read: the collector's three words as written, `unread` for any other value or none.
fn syntax(item: &Node) -> &'static str {
    match item.get("syntax").and_then(Json::as_str) {
        Some("valid") => "valid",
        Some("invalid") => "invalid",
        Some("unknown") => "unknown",
        _ => "unread",
    }
}

/// The facts file's top-level `collector_generation` read: `1` where absent, an integer above zero as its written
/// digits, `unread` for a file not read as an object and for any other value.
fn generation(files: &super::Files) -> String {
    let Some(facts) = files.facts.as_deref() else { return "unread".to_string() };
    match get(facts, "collector_generation") {
        None => "1".to_string(),
        Some(n) => match n.as_int() {
            Some(t) if !t.starts_with(['-', '0']) && t.bytes().all(|b| b.is_ascii_digit()) => t.to_string(),
            _ => "unread".to_string(),
        },
    }
}

/// The count word of a list read whole: `none`, `one` or `several`; `unread` where it was not read whole.
fn count(listed: bool, n: usize) -> &'static str {
    match (listed, n) {
        (false, _) => "unread",
        (true, 0) => "none",
        (true, 1) => "one",
        (true, _) => "several",
    }
}

/// The record's `metadata.field_identity_coverage` read, as ho.framing reads it.
fn field_identity(rec: Option<&[(String, Node)]>) -> &'static str {
    match rec.and_then(|r| get(r, "metadata")).and_then(|m| m.get("field_identity_coverage")).and_then(Json::as_str) {
        Some("complete") => "complete",
        Some("unknown") => "unknown",
        _ => "unread",
    }
}

/// The record's `scheme` read, as ho.hdr_endpoint reads it.
fn scheme(rec: Option<&[(String, Node)]>) -> &'static str {
    match rec.and_then(|r| get(r, "scheme")).and_then(Json::as_str) {
        Some("https") => "https",
        Some("http") => "http",
        _ => "unread",
    }
}

/// The record's `facts.status_code` read by its written digits into the closed word.
fn status_class(rec: Option<&[(String, Node)]>) -> &'static str {
    match rec.and_then(super::record_facts).and_then(|f| get(f, "status_code")).and_then(Json::as_int) {
        Some("405") => "405",
        Some("501") => "501",
        Some(t) if t.len() == 3 && (t.starts_with('4') || t.starts_with('5')) && t.bytes().all(|b| b.is_ascii_digit()) => {
            "error"
        }
        Some(t) if super::framing::status_in_range(t) => "other",
        Some(_) | None => "unread",
    }
}

/// The record's `fields` read against its `facts.hsts` list, for the fields of the Strict-Transport-Security
/// identity: the words as ho.hdr_endpoint gives its `sts_fields`.
fn fields(rec: Option<&[(String, Node)]>) -> &'static str {
    let Some(rec) = rec else { return "unread" };
    let Some(items) = get(rec, "fields").and_then(Json::as_arr) else { return "unread" };
    let items: Option<Vec<(&str, &str)>> = items
        .iter()
        .map(|f| Some((f.get("identity_status")?.as_str()?, f.get("occurrence_id")?.as_str()?)))
        .collect();
    let Some(items) = items else { return "unread" };
    let named: Vec<&str> = items.iter().filter(|(i, _)| *i == STS_IDENTITY).map(|(_, o)| *o).collect();
    if named.is_empty() {
        return "none_named";
    }
    let list: &[Node] = super::record_facts(rec).and_then(|f| get(f, "hsts")).and_then(Json::as_arr).unwrap_or(&[]);
    let listed = |occurrence: &str| {
        list.iter().any(|n| {
            super::sts_shape(n).is_some()
                && n.get("source").and_then(|s| s.get("occurrence_id")).and_then(Json::as_str) == Some(occurrence)
        })
    };
    if named.iter().all(|o| listed(o)) { "each_listed" } else { "one_unlisted" }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::trunk::step::{HoInput, Optional};

    fn rec_words(facts: &str) -> (&'static str, &'static str, Vec<(&'static str, &'static str)>) {
        let f = super::super::Files::of(&HoInput {
            facts: Optional::Handed(
                format!(r#"{{"endpoints":[{{"endpoint_id":"endpoint-001","facts":{facts}}}]}}"#).into_bytes(),
            ),
            sidecar: Optional::NotHanded,
            intake: Optional::NotHanded,
        });
        let rec = super::super::record(&f, "endpoint-001");
        let (read, items) = items(rec);
        (status_class(rec), read, items)
    }

    #[test]
    fn the_status_class_reads_as_written() {
        assert_eq!(rec_words(r#"{"status_code":405}"#).0, "405");
        assert_eq!(rec_words(r#"{"status_code":501}"#).0, "501");
        assert_eq!(rec_words(r#"{"status_code":404}"#).0, "error");
        assert_eq!(rec_words(r#"{"status_code":503}"#).0, "error");
        assert_eq!(rec_words(r#"{"status_code":200}"#).0, "other");
        assert_eq!(rec_words(r#"{"status_code":100}"#).0, "other");
        assert_eq!(rec_words(r#"{"status_code":599}"#).0, "error");
        assert_eq!(rec_words(r#"{"status_code":4000}"#).0, "unread");
        assert_eq!(rec_words(r#"{"status_code":600}"#).0, "unread");
        assert_eq!(rec_words(r#"{"status_code":700}"#).0, "unread");
        assert_eq!(rec_words(r#"{"status_code":99}"#).0, "unread");
        assert_eq!(rec_words(r#"{"status_code":-200}"#).0, "unread");
        assert_eq!(rec_words(r#"{"status_code":"404"}"#).0, "unread");
        assert_eq!(rec_words(r#"{"status_code":null}"#).0, "unread");
        assert_eq!(rec_words(r#"{}"#).0, "unread");
    }

    #[test]
    fn each_item_keeps_its_status_and_syntax_words() {
        let (_, read, items) = rec_words(
            r#"{"hsts":[{"status":"observed","syntax":"valid"},{"status":"representation","syntax":"unknown"},{"status":"not_observed","syntax":"unknown","value":null},{"status":"observed"}]}"#,
        );
        assert_eq!(read, "listed");
        assert_eq!(
            items,
            vec![("observed", "valid"), ("representation", "unknown"), ("not_observed", "unknown"), ("observed", "unread")]
        );
        assert_eq!(rec_words(r#"{"hsts":[{"status":"maybe","syntax":"valid"}]}"#).1, "item_unreadable");
        assert_eq!(rec_words(r#"{"hsts":[]}"#).1, "listed");
        assert_eq!(rec_words(r#"{"hsts":{}}"#).1, "unread");
    }

    fn gen_of(body: &str) -> String {
        let f = super::super::Files::of(&HoInput {
            facts: Optional::Handed(body.as_bytes().to_vec()),
            sidecar: Optional::NotHanded,
            intake: Optional::NotHanded,
        });
        generation(&f)
    }

    #[test]
    fn the_generation_reads_as_written() {
        assert_eq!(gen_of(r#"{"endpoints":[]}"#), "1");
        assert_eq!(gen_of(r#"{"collector_generation":1}"#), "1");
        assert_eq!(gen_of(r#"{"collector_generation":2}"#), "2");
        assert_eq!(gen_of(r#"{"collector_generation":3}"#), "3");
        assert_eq!(gen_of(r#"{"collector_generation":0}"#), "unread");
        assert_eq!(gen_of(r#"{"collector_generation":-1}"#), "unread");
        assert_eq!(gen_of(r#"{"collector_generation":"2"}"#), "unread");
        assert_eq!(gen_of(r#"{"collector_generation":2.5}"#), "unread");
        assert_eq!(gen_of(r#"{"collector_generation":2e0}"#), "unread");
        assert_eq!(gen_of(r#"{"collector_generation":null}"#), "unread");
        assert_eq!(gen_of(r#"{"collector_generation":[2]}"#), "unread");
        assert_eq!(gen_of(r#"{"collector_generation":2,"collector_generation":2}"#), "unread");
        assert_eq!(gen_of(r#"[]"#), "unread");
        assert_eq!(gen_of(r#"{"endpoints":[{"collector_generation":2}]}"#), "1");
    }

    #[test]
    fn the_count_words() {
        assert_eq!(count(true, 0), "none");
        assert_eq!(count(true, 1), "one");
        assert_eq!(count(true, 2), "several");
        assert_eq!(count(false, 2), "unread");
    }
}
