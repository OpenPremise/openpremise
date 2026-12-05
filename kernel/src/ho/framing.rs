//! The maker of ho.framing, step 11, after ho.intake: one fact for each key of the facts' `selected_scope.endpoint_tokens`, in the
//! object's order, made only where the selection reads `complete` (mod.rs, `selection`); none otherwise. `endpoint` is
//! the key as sent and "the record" the first item of `endpoints` that is an object whose `endpoint_id` is that text
//! (mod.rs, `record`). The six words it shares by name with ho.endpoint and ho.hdr_endpoint (`records_read`,
//! `record`, `capture`, `head_word`, `header_coverage`, `withheld_read`) are written by the functions of mod.rs that
//! those makers call, so that the kinds cannot write them apart.
//!
//! `field_identity`: the record's `metadata.field_identity_coverage` where it is the text `complete` or `unknown`;
//! `unread` where there is no record, `metadata` is absent or no object, or the member is absent or another value.
//! `status_word`: the record's `facts.status_code` read by its written digits: `informational` for an integer of
//! three digits whose first is 1 (100 to 199), `no_content` for 204, `other` for any other integer of 100 to 599;
//! `unread` where there is no record, `facts` is absent or no object, or the member is absent, null, no integer or
//! an integer outside 100 to 599, which the pinned collector never writes (`status_in_range`). `cl_te`: the
//! record's `facts.content_length_and_transfer_encoding`, `true` or `false` for that JSON boolean and `null` for JSON
//! null, as the collector writes it; `unread` where there is no record, `facts` is absent or no object, or the member
//! is absent or another value.
//!
//! For each of the record's two lists, `facts.content_length` (the words `cl_…`) and `facts.transfer_encoding`
//! (`te_…`): `_read` is `unread` where there is no record, `facts` is absent or no object, or the member is absent or
//! no list; `item_unreadable` where an item is not one of the collector's three shapes (`shape`); `listed` otherwise,
//! the list read whole, an empty list among them. `_observed`, `_representation` and `_not_observed`: `some` where
//! the list reads `listed` and an item of it has that status, `none` where it reads `listed` and none has; `unread`
//! where the list does not read `listed`. `_fields`, from the record's `fields` against that list: `unread` where there
//! is no record, or `fields` is absent or no list, or an item of it is no object, or an item's `identity_status` or
//! `occurrence_id` is absent or no text; `none_named` where no item's `identity_status` is the text
//! `allowlisted:content-length` (or `allowlisted:transfer-encoding`); `each_listed` where every item of that identity
//! has an item of the list that is one of the three shapes and whose `source.occurrence_id` is the text of the item's
//! `occurrence_id`; `one_unlisted` otherwise. It is the reading ho.hdr_endpoint gives its `cc_fields`, over these
//! lists.
//!
//! The maker decides nothing of the three requirements: whether a line is withheld is read by the kind's lookups into
//! ho.withheld, and the words are joined by the rules alone.

use super::{capture, get, head_word, header_coverage, record_word, Node};
use super::Node as Json;
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "ho.framing";

/// The identity the collector writes on a field of the Content-Length name.
const CL_IDENTITY: &str = "allowlisted:content-length";

/// The identity the collector writes on a field of the Transfer-Encoding name.
const TE_IDENTITY: &str = "allowlisted:transfer-encoding";

/// The operands of the kind, in the order the maker writes them.
const OPERANDS: [&str; 20] = [
    "endpoint",
    "records_read",
    "record",
    "capture",
    "head_word",
    "header_coverage",
    "withheld_read",
    "field_identity",
    "status_word",
    "cl_te",
    "cl_read",
    "cl_observed",
    "cl_representation",
    "cl_not_observed",
    "cl_fields",
    "te_read",
    "te_observed",
    "te_representation",
    "te_not_observed",
    "te_fields",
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
    Ok(keys
        .iter()
        .map(|id| {
            let rec = super::record(&files, id);
            let mut words = vec![
                records,
                record_word(&files, rec),
                capture(&files, rec),
                head_word(rec),
                header_coverage(rec),
                withheld,
                field_identity(rec),
                status_word(rec),
                cl_te(rec),
            ];
            for (member, identity) in [("content_length", CL_IDENTITY), ("transfer_encoding", TE_IDENTITY)] {
                let (read, items) = super::listed_items(rec, member, shape);
                let has = |w: &str| match read {
                    "listed" if items.contains(&w) => "some",
                    "listed" => "none",
                    _ => "unread",
                };
                words.extend([read, has("observed"), has("representation"), has("not_observed")]);
                words.push(fields(rec, identity, member));
            }
            let mut values = vec![Value::Str(id.to_string())];
            values.extend(words.iter().map(|w| Value::Str(w.to_string())));
            Made { kind: KIND.to_string(), status: Status::Known, values }
        })
        .collect())
}

/// An item of `facts.content_length` or `facts.transfer_encoding` read as one of the collector's three shapes, its
/// status word: an object whose `status` is the text `observed` or `representation` (its other members not read); or
/// `status` the text `not_observed` with `value` JSON null. None for any other item.
fn shape(item: &Node) -> Option<&'static str> {
    match item.get("status")?.as_str()? {
        "observed" => Some("observed"),
        "representation" => Some("representation"),
        "not_observed" if matches!(item.get("value"), Some(Json::Null)) => Some("not_observed"),
        _ => None,
    }
}

/// The record's `metadata.field_identity_coverage` read.
fn field_identity(rec: Option<&[(String, Node)]>) -> &'static str {
    match rec.and_then(|r| get(r, "metadata")).and_then(|m| m.get("field_identity_coverage")).and_then(Json::as_str) {
        Some("complete") => "complete",
        Some("unknown") => "unknown",
        _ => "unread",
    }
}

/// Whether an integer's written digits are of 100 to 599: three digits, the first of 1 to 5.
pub(super) fn status_in_range(t: &str) -> bool {
    t.len() == 3 && (b'1'..=b'5').contains(&t.as_bytes()[0]) && t.bytes().all(|b| b.is_ascii_digit())
}

/// The record's `facts.status_code` read by its written digits into the closed word; an integer outside 100 to
/// 599 reads `unread`.
fn status_word(rec: Option<&[(String, Node)]>) -> &'static str {
    match rec.and_then(super::record_facts).and_then(|f| get(f, "status_code")).and_then(Json::as_int) {
        Some(t) if !status_in_range(t) => "unread",
        Some(t) if t.len() == 3 && t.starts_with('1') && t.bytes().all(|b| b.is_ascii_digit()) => "informational",
        Some("204") => "no_content",
        Some(_) => "other",
        None => "unread",
    }
}

/// The record's `facts.content_length_and_transfer_encoding` read.
fn cl_te(rec: Option<&[(String, Node)]>) -> &'static str {
    match rec.and_then(super::record_facts).and_then(|f| get(f, "content_length_and_transfer_encoding")) {
        Some(Json::Bool(true)) => "true",
        Some(Json::Bool(false)) => "false",
        Some(Json::Null) => "null",
        _ => "unread",
    }
}

/// The record's `fields` read against its `facts.<member>` list, for the fields of one identity: the words as this
/// file's doc gives them.
fn fields(rec: Option<&[(String, Node)]>, identity: &str, member: &str) -> &'static str {
    let Some(rec) = rec else { return "unread" };
    let Some(items) = get(rec, "fields").and_then(Json::as_arr) else { return "unread" };
    let items: Option<Vec<(&str, &str)>> = items
        .iter()
        .map(|f| Some((f.get("identity_status")?.as_str()?, f.get("occurrence_id")?.as_str()?)))
        .collect();
    let Some(items) = items else { return "unread" };
    let named: Vec<&str> = items.iter().filter(|(i, _)| *i == identity).map(|(_, o)| *o).collect();
    if named.is_empty() {
        return "none_named";
    }
    let list: &[Node] = super::record_facts(rec).and_then(|f| get(f, member)).and_then(Json::as_arr).unwrap_or(&[]);
    let listed = |occurrence: &str| {
        list.iter().any(|n| {
            shape(n).is_some()
                && n.get("source").and_then(|s| s.get("occurrence_id")).and_then(Json::as_str) == Some(occurrence)
        })
    };
    if named.iter().all(|o| listed(o)) { "each_listed" } else { "one_unlisted" }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::trunk::step::{HoInput, Optional};

    fn rec_words(facts: &str) -> (&'static str, &'static str) {
        let f = super::super::Files::of(&HoInput {
            facts: Optional::Handed(
                format!(r#"{{"endpoints":[{{"endpoint_id":"endpoint-001","facts":{facts}}}]}}"#).into_bytes(),
            ),
            sidecar: Optional::NotHanded,
            intake: Optional::NotHanded,
        });
        let rec = super::super::record(&f, "endpoint-001");
        (status_word(rec), cl_te(rec))
    }

    #[test]
    fn the_status_and_presence_words_read_as_written() {
        assert_eq!(rec_words(r#"{"status_code":101,"content_length_and_transfer_encoding":null}"#), ("informational", "null"));
        assert_eq!(rec_words(r#"{"status_code":199,"content_length_and_transfer_encoding":true}"#), ("informational", "true"));
        assert_eq!(rec_words(r#"{"status_code":204,"content_length_and_transfer_encoding":false}"#), ("no_content", "false"));
        assert_eq!(rec_words(r#"{"status_code":200}"#), ("other", "unread"));
        assert_eq!(rec_words(r#"{"status_code":1000,"content_length_and_transfer_encoding":"true"}"#), ("unread", "unread"));
        assert_eq!(rec_words(r#"{"status_code":100}"#), ("informational", "unread"));
        assert_eq!(rec_words(r#"{"status_code":599}"#), ("other", "unread"));
        assert_eq!(rec_words(r#"{"status_code":600}"#), ("unread", "unread"));
        assert_eq!(rec_words(r#"{"status_code":700}"#), ("unread", "unread"));
        assert_eq!(rec_words(r#"{"status_code":99}"#), ("unread", "unread"));
        assert_eq!(rec_words(r#"{"status_code":0}"#), ("unread", "unread"));
        assert_eq!(rec_words(r#"{"status_code":-200}"#), ("unread", "unread"));
        assert_eq!(rec_words(r#"{"status_code":"204"}"#), ("unread", "unread"));
        assert_eq!(rec_words(r#"{"status_code":204.0}"#), ("unread", "unread"));
    }

    #[test]
    fn an_item_of_no_shape_is_no_item() {
        assert_eq!(shape(&super::super::read(br#"{"status":"observed"}"#).unwrap()), Some("observed"));
        assert_eq!(shape(&super::super::read(br#"{"status":"not_observed","value":null}"#).unwrap()), Some("not_observed"));
        assert_eq!(shape(&super::super::read(br#"{"status":"not_observed"}"#).unwrap()), None);
        assert_eq!(shape(&super::super::read(br#"{"status":"unknown"}"#).unwrap()), None);
    }
}
