//! The maker of ho.endpoint, step 3: one fact for each key of the facts' `selected_scope.endpoint_tokens`, in the
//! object's order, made only where the selection reads `complete` (mod.rs, `selection`); none otherwise. `endpoint` is
//! the key as sent, and "the record" the first item of `endpoints` that is an object whose `endpoint_id` is that text
//! (mod.rs, `record`). An id that stands on two records has this one fact, whose `records_read` says `id_twice`.
//! `records_read` and `withheld_read` are the ho.doc fact's, copied. `record`: `present` where there is a record,
//! `endpoints_not_read` where there is none and the facts' `endpoints` was not read whole (`endpoints` absent or no
//! list, or an item with no readable `endpoint_id`), `absent` where the whole list was read and holds none. `capture`:
//! `endpoints_not_read` where there is no record for that cause, `no_record` where the whole list was read and holds
//! none; the record's `capture_status` where it is the text `observed` or `not_observed`; `other` where it is absent,
//! no text, or another text. `head_word`: `complete` for the record's `metadata.complete_head` JSON `true`,
//! `not_complete` for `false`; `unread` where there is no record, `metadata` is absent, null or no object, or the
//! member is absent or no boolean. `header_coverage`: the record's `facts.header_coverage` where it is the text
//! `complete` or `unknown`; `unread` where there is no record, `facts` is absent, null or no object, or the member is
//! absent or another value. `status_code`: `405` or `501` where the record's `facts.status_code` is that integer,
//! `other` for any other integer of 100 to 599; `unread` where there is no record, `facts` is absent, null or no
//! object, or the member is absent, null, no integer or an integer outside 100 to 599, which the pinned collector
//! never writes (`status_in_range` of ho.framing, framing.rs, read by mod.rs). `policy_status`: the record's `policy_status` where it is the text `observed`
//! or `not_observed`; `unread` where there is no record or the member is absent or another value. `entries_read`: the
//! read of the record's `facts.nosniff` (mod.rs, `entries`). `name_fields`, from the record's `fields`: `unread` where
//! there is no record, or `fields` is absent or no list, or an item of it is no object, or an item's `identity_status`
//! or `occurrence_id` is absent or no text; `none_named` where no item's `identity_status` is the text
//! `allowlisted:x-content-type-options`; `each_listed` where every item of that identity has an item of the record's
//! `facts.nosniff` that is one of the collector's two pairs (mod.rs, `pair`) and whose `source.occurrence_id` is the
//! text of the item's `occurrence_id` (where `facts.nosniff` is absent or no list it holds no such item);
//! `one_unlisted` otherwise.

use super::{capture, get, head_word, header_coverage, policy_status, record_word, status_code, Node};
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "ho.endpoint";

/// The identity the collector writes on a field of the X-Content-Type-Options name.
const NAME_IDENTITY: &str = "allowlisted:x-content-type-options";

pub fn make(given: &Handed) -> Returned {
    super::known(
        given.kinds,
        KIND,
        &[
            "endpoint",
            "records_read",
            "record",
            "capture",
            "head_word",
            "header_coverage",
            "status_code",
            "policy_status",
            "entries_read",
            "withheld_read",
            "name_fields",
        ],
    )?;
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
            let words = [
                records,
                record_word(&files, rec),
                capture(&files, rec),
                head_word(rec),
                header_coverage(rec),
                status_code(rec),
                policy_status(rec),
                super::entries(rec).0,
                withheld,
                name_fields(rec),
            ];
            let mut values = vec![Value::Str(id.to_string())];
            values.extend(words.iter().map(|w| Value::Str(w.to_string())));
            Made { kind: KIND.to_string(), status: Status::Known, values }
        })
        .collect())
}

fn name_fields(rec: Option<&[(String, Node)]>) -> &'static str {
    let Some(rec) = rec else { return "unread" };
    let Some(fields) = get(rec, "fields").and_then(Node::as_arr) else { return "unread" };
    // each item's (identity_status, occurrence_id), both texts; unread where one item has them not
    let items: Option<Vec<(&str, &str)>> = fields
        .iter()
        .map(|f| Some((f.get("identity_status")?.as_str()?, f.get("occurrence_id")?.as_str()?)))
        .collect();
    let Some(items) = items else { return "unread" };
    let named: Vec<&str> = items.iter().filter(|(i, _)| *i == NAME_IDENTITY).map(|(_, o)| *o).collect();
    if named.is_empty() {
        return "none_named";
    }
    let nosniff: &[Node] =
        super::record_facts(rec).and_then(|f| get(f, "nosniff")).and_then(Node::as_arr).unwrap_or(&[]);
    let listed = |occurrence: &str| {
        nosniff.iter().any(|n| {
            super::pair(n).is_some()
                && n.get("source").and_then(|s| s.get("occurrence_id")).and_then(Node::as_str) == Some(occurrence)
        })
    };
    if named.iter().all(|o| listed(o)) { "each_listed" } else { "one_unlisted" }
}
