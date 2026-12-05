//! The maker of ho.hdr_endpoint, step 7: one fact for each key of the facts' `selected_scope.endpoint_tokens`, in
//! the object's order, made only where the selection reads `complete` (mod.rs, `selection`); none otherwise. It is
//! the second group's own kind of an endpoint, beside the built ho.endpoint. `endpoint` is the key as sent and "the
//! record" the first item of `endpoints` that is an object whose `endpoint_id` is that text (mod.rs, `record`). The
//! eight words it shares by name with ho.endpoint (`records_read`, `record`, `capture`, `head_word`,
//! `header_coverage`, `status_code`, `policy_status`, `withheld_read`) are written by the functions of mod.rs that
//! the maker of ho.endpoint calls, so that the two kinds cannot write them apart: among them `record` and `capture`
//! write `endpoints_not_read` where there is no record and the facts' `endpoints` was not read whole, and `absent`
//! and `no_record` only where the whole list was read and holds no such record. `scheme`: the record's `scheme`
//! where it is the text `https` or `http`; `unread` where there is no record, or the member is absent or any other
//! value. `cc_entries_read` and `sts_entries_read`: the reads of the record's `facts.cache_control` and `facts.hsts`
//! (mod.rs, `cache_items` and `sts_items`). `cc_fields` and `sts_fields`, from the record's `fields` against those
//! lists: `unread` where there is no record, or `fields` is absent or no list, or an item of it is no object, or an
//! item's `identity_status` or `occurrence_id` is absent or no text; `none_named` where no item's `identity_status`
//! is the text `allowlisted:cache-control` (or `allowlisted:strict-transport-security`); `each_listed` where every
//! item of that identity has an item of the list that is one of its kind's shapes (mod.rs, `cache_shape` and
//! `sts_shape`) and whose `source.occurrence_id` is the text of the item's `occurrence_id` (where the list is absent
//! or no list it holds no such item); `one_unlisted` otherwise.

use super::{capture, get, head_word, header_coverage, policy_status, record_word, status_code, Node};
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "ho.hdr_endpoint";

/// The identity the collector writes on a field of the Cache-Control name.
const CC_IDENTITY: &str = "allowlisted:cache-control";

/// The identity the collector writes on a field of the Strict-Transport-Security name.
const STS_IDENTITY: &str = "allowlisted:strict-transport-security";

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
            "withheld_read",
            "scheme",
            "cc_entries_read",
            "cc_fields",
            "sts_entries_read",
            "sts_fields",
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
                withheld,
                scheme(rec),
                super::cache_items(rec).0,
                fields(rec, CC_IDENTITY, "cache_control", |n| super::cache_shape(n).is_some()),
                super::sts_items(rec).0,
                fields(rec, STS_IDENTITY, "hsts", |n| super::sts_shape(n).is_some()),
            ];
            let mut values = vec![Value::Str(id.to_string())];
            values.extend(words.iter().map(|w| Value::Str(w.to_string())));
            Made { kind: KIND.to_string(), status: Status::Known, values }
        })
        .collect())
}

/// The record's `scheme` read: `https` or `http` where it is that text; `unread` otherwise, or where there is no
/// record.
fn scheme(rec: Option<&[(String, Node)]>) -> &'static str {
    match rec.and_then(|r| get(r, "scheme")).and_then(Node::as_str) {
        Some("https") => "https",
        Some("http") => "http",
        _ => "unread",
    }
}

/// The record's `fields` read against its `facts.<member>` list, for the fields of one identity (`cc_fields`,
/// `sts_fields`): the words as this file's doc gives them, `shape` telling an item of the list that is one of its
/// kind's shapes.
fn fields(rec: Option<&[(String, Node)]>, identity: &str, member: &str, shape: fn(&Node) -> bool) -> &'static str {
    let Some(rec) = rec else { return "unread" };
    let Some(items) = get(rec, "fields").and_then(Node::as_arr) else { return "unread" };
    // each item's (identity_status, occurrence_id), both texts; unread where one item has them not
    let items: Option<Vec<(&str, &str)>> = items
        .iter()
        .map(|f| Some((f.get("identity_status")?.as_str()?, f.get("occurrence_id")?.as_str()?)))
        .collect();
    let Some(items) = items else { return "unread" };
    let named: Vec<&str> = items.iter().filter(|(i, _)| *i == identity).map(|(_, o)| *o).collect();
    if named.is_empty() {
        return "none_named";
    }
    let list: &[Node] = super::record_facts(rec).and_then(|f| get(f, member)).and_then(Node::as_arr).unwrap_or(&[]);
    let listed = |occurrence: &str| {
        list.iter().any(|n| {
            shape(n) && n.get("source").and_then(|s| s.get("occurrence_id")).and_then(Node::as_str) == Some(occurrence)
        })
    };
    if named.iter().all(|o| listed(o)) { "each_listed" } else { "one_unlisted" }
}
