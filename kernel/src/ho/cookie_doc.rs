//! The maker of ho.cookie_doc, step 12, after ho.framing: one fact for each key of the facts' `selected_scope.
//! endpoint_tokens`, in the object's order, made only where the selection reads `complete` (mod.rs, `selection`);
//! none otherwise. `endpoint` is the key as sent and "the record" the first item of `endpoints` that is an object
//! whose `endpoint_id` is that text (mod.rs, `record`). The words it shares by name with the other endpoint kinds
//! (`records_read`, `record`, `capture`, `head_word`, `header_coverage`, `status_code`, `policy_status`,
//! `withheld_read`) are written by the functions of mod.rs those makers call, `status_code` among them, which reads
//! `unread` where the record's `facts.status_code` is an integer outside 100 to 599, which the pinned collector never
//! writes; `field_identity` as ho.framing writes it (framing.rs), by a function of this file.
//!
//! `cookie_coverage`: the record's `facts.cookie_coverage` where it is the text `complete` or `unknown`; `unread` where
//! there is no record, `facts` is absent or no object, or the member is absent or another value.
//!
//! The record's `facts.cookies`, read whole: `cookies_read` is `unread` where there is no record, `facts` is absent or
//! no object, or the member is absent or no list; `item_unreadable` where an item is not of the collector's form
//! (`item`); `listed` otherwise, an empty list among them. `cookie_count`, the count word of the list: `none` for a
//! list read whole with no item, `some` for one with an item, `unread` where it does not read `listed`. Of the items,
//! each word `some` where the list reads `listed` and an item has it, `none` where it reads `listed` and none has,
//! `unread` otherwise: `ck_observed` and `ck_not_observed`, the item's `capture_status`; `ck_pair_invalid` and
//! `ck_pair_unknown`, its `pair_syntax` `invalid` and `unknown`; `ck_pair_syntax`, `ck_attribute_syntax` and
//! `ck_attribute_duplicate`, its `violations` naming COOKIE-PAIR-SYNTAX, COOKIE-ATTRIBUTE-SYNTAX and
//! COOKIE-ATTRIBUTE-DUPLICATE, the closed list of the names the collector writes there. `ck_fields`, from the record's
//! `fields` against the list, for the identity `allowlisted:set-cookie`: the words of ho.framing's `cl_fields`
//! (framing.rs), an item of the list counted where it is of the collector's form.
//!
//! The maker decides nothing of a requirement: whether a Set-Cookie line is withheld is read by the kind's lookups
//! into ho.withheld, and the words are joined by the rules alone.

use super::{capture, get, head_word, header_coverage, policy_status, record_word, status_code, Node};
use super::Node as Json;
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "ho.cookie_doc";

/// The identity the collector writes on a field of the Set-Cookie name.
const SC_IDENTITY: &str = "allowlisted:set-cookie";

/// The closed list of the names the collector writes in a cookie's `violations`.
const VIOLATIONS: [&str; 3] = ["COOKIE-PAIR-SYNTAX", "COOKIE-ATTRIBUTE-SYNTAX", "COOKIE-ATTRIBUTE-DUPLICATE"];

/// The operands of the kind, in the order the maker writes them.
const OPERANDS: [&str; 21] = [
    "endpoint",
    "records_read",
    "record",
    "capture",
    "head_word",
    "header_coverage",
    "withheld_read",
    "field_identity",
    "status_code",
    "policy_status",
    "cookie_coverage",
    "cookies_read",
    "cookie_count",
    "ck_observed",
    "ck_not_observed",
    "ck_pair_invalid",
    "ck_pair_unknown",
    "ck_pair_syntax",
    "ck_attribute_syntax",
    "ck_attribute_duplicate",
    "ck_fields",
];

/// One item of `facts.cookies` as read: its `capture_status`, its `pair_syntax` and its `violations`.
struct Cookie {
    capture: &'static str,
    pair: &'static str,
    /// for each name of `VIOLATIONS`, in its order, whether the item's `violations` names it
    violations: [bool; 3],
}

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
            let (read, items) = super::listed_items(rec, "cookies", item);
            let has = |f: &dyn Fn(&Cookie) -> bool| match read {
                "listed" if items.iter().any(f) => "some",
                "listed" => "none",
                _ => "unread",
            };
            let count = match read {
                "listed" if items.is_empty() => "none",
                "listed" => "some",
                _ => "unread",
            };
            let words = [
                records,
                record_word(&files, rec),
                capture(&files, rec),
                head_word(rec),
                header_coverage(rec),
                withheld,
                field_identity(rec),
                status_code(rec),
                policy_status(rec),
                coverage(rec),
                read,
                count,
                has(&|c| c.capture == "observed"),
                has(&|c| c.capture == "not_observed"),
                has(&|c| c.pair == "invalid"),
                has(&|c| c.pair == "unknown"),
                has(&|c| c.violations[0]),
                has(&|c| c.violations[1]),
                has(&|c| c.violations[2]),
                fields(rec),
            ];
            let mut values = vec![Value::Str(id.to_string())];
            values.extend(words.iter().map(|w| Value::Str(w.to_string())));
            Made { kind: KIND.to_string(), status: Status::Known, values }
        })
        .collect())
}

/// An item of `facts.cookies` read in the collector's form: an object whose `capture_status` is the text `observed`
/// or `not_observed`, whose `pair_syntax` is the text `valid`, `invalid` or `unknown`, and whose `violations` is a
/// list of texts each of the closed list (`VIOLATIONS`). None for any other item.
fn item(n: &Node) -> Option<Cookie> {
    let capture = match n.get("capture_status")?.as_str()? {
        "observed" => "observed",
        "not_observed" => "not_observed",
        _ => return None,
    };
    let pair = match n.get("pair_syntax")?.as_str()? {
        "valid" => "valid",
        "invalid" => "invalid",
        "unknown" => "unknown",
        _ => return None,
    };
    let violations: Option<Vec<&str>> = n
        .get("violations")?
        .as_arr()?
        .iter()
        .map(|v| v.as_str().filter(|t| VIOLATIONS.contains(t)))
        .collect();
    let violations = violations?;
    Some(Cookie { capture, pair, violations: VIOLATIONS.map(|v| violations.contains(&v)) })
}

/// The record's `metadata.field_identity_coverage` read, as ho.framing reads it.
fn field_identity(rec: Option<&[(String, Node)]>) -> &'static str {
    match rec.and_then(|r| get(r, "metadata")).and_then(|m| m.get("field_identity_coverage")).and_then(Json::as_str) {
        Some("complete") => "complete",
        Some("unknown") => "unknown",
        _ => "unread",
    }
}

/// The record's `fields` read against its `facts.cookies`, for the fields of the identity `allowlisted:set-cookie`:
/// the words of ho.framing's `cl_fields`.
fn fields(rec: Option<&[(String, Node)]>) -> &'static str {
    let Some(rec) = rec else { return "unread" };
    let Some(items) = get(rec, "fields").and_then(Json::as_arr) else { return "unread" };
    let items: Option<Vec<(&str, &str)>> = items
        .iter()
        .map(|f| Some((f.get("identity_status")?.as_str()?, f.get("occurrence_id")?.as_str()?)))
        .collect();
    let Some(items) = items else { return "unread" };
    let named: Vec<&str> = items.iter().filter(|(i, _)| *i == SC_IDENTITY).map(|(_, o)| *o).collect();
    if named.is_empty() {
        return "none_named";
    }
    let list: &[Node] = super::record_facts(rec).and_then(|f| get(f, "cookies")).and_then(Json::as_arr).unwrap_or(&[]);
    let listed = |occurrence: &str| {
        list.iter().any(|n| {
            item(n).is_some()
                && n.get("source").and_then(|s| s.get("occurrence_id")).and_then(Json::as_str) == Some(occurrence)
        })
    };
    if named.iter().all(|o| listed(o)) { "each_listed" } else { "one_unlisted" }
}

/// The record's `facts.cookie_coverage` read.
fn coverage(rec: Option<&[(String, Node)]>) -> &'static str {
    match rec.and_then(super::record_facts).and_then(|f| get(f, "cookie_coverage")).and_then(Json::as_str) {
        Some("complete") => "complete",
        Some("unknown") => "unknown",
        _ => "unread",
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn status_of(facts: &str) -> &'static str {
        let f = super::super::Files::of(&crate::trunk::step::HoInput {
            facts: crate::trunk::step::Optional::Handed(
                format!(r#"{{"endpoints":[{{"endpoint_id":"endpoint-001","facts":{facts}}}]}}"#).into_bytes(),
            ),
            sidecar: crate::trunk::step::Optional::NotHanded,
            intake: crate::trunk::step::Optional::NotHanded,
        });
        status_code(super::super::record(&f, "endpoint-001"))
    }

    #[test]
    fn a_status_outside_100_to_599_reads_unread() {
        assert_eq!(status_of(r#"{"status_code":405}"#), "405");
        assert_eq!(status_of(r#"{"status_code":501}"#), "501");
        assert_eq!(status_of(r#"{"status_code":100}"#), "other");
        assert_eq!(status_of(r#"{"status_code":599}"#), "other");
        assert_eq!(status_of(r#"{"status_code":600}"#), "unread");
        assert_eq!(status_of(r#"{"status_code":700}"#), "unread");
        assert_eq!(status_of(r#"{"status_code":99}"#), "unread");
        assert_eq!(status_of(r#"{"status_code":-405}"#), "unread");
        assert_eq!(status_of(r#"{"status_code":"405"}"#), "unread");
        assert_eq!(status_of(r#"{}"#), "unread");
    }

    #[test]
    fn an_item_reads_only_in_the_collectors_form() {
        let r = |t: &str| super::super::read(t.as_bytes()).unwrap();
        let ok = r(r#"{"capture_status":"observed","pair_syntax":"invalid","violations":["COOKIE-PAIR-SYNTAX"]}"#);
        let c = item(&ok).unwrap();
        assert_eq!((c.capture, c.pair, c.violations), ("observed", "invalid", [true, false, false]));
        assert!(item(&r(r#"{"capture_status":"observed","pair_syntax":"valid","violations":["OTHER"]}"#)).is_none());
        assert!(item(&r(r#"{"status":"observed","pair_syntax":"valid","violations":[]}"#)).is_none());
        assert!(item(&r(r#"{"capture_status":"observed","pair_syntax":"valid"}"#)).is_none());
    }
}
