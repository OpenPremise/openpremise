//! The maker of my.scope, the envelope's scope: one fact for an admitted submission, none for a document not admitted.
//! `doc` the literal `submission`; `material` of the key `material`: `mysql` where it is exactly that text,
//! `other_text` for any other text (the empty text and another letter case among them), `other_type` where it is no
//! text, `not_sent` where the key is not there; `series` of `version.series`, by the number's written text and
//! never its value: `800`, `840` or `970` where it is written as exactly that integer, with no fraction and no
//! exponent; `other_series` for any other integer so written from 100 to 999; `no_series` for every other number (one
//! written with a fraction or an exponent, 840.0 and 8.4e2 among them, an integer below 100 or above 999, zero, and
//! one with a leading minus); `other_type` where it is no number (a text of digits among them) or `version` is no
//! object, `not_sent` where there is no `version` or no key `series`; `exact_series` of
//! `version.exact`: `800` for a text that opens with `8.0.`, `840` with `8.4.`, `970` with `9.7.`, `none` for any
//! other text, `other_type` where it is no text or `version` is no object, `not_sent` where there is no `version` or
//! no key `exact`. The maker compares nothing and judges none of the three.

use super::{Doc, Node, admitted, known};
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

const KIND: &str = "my.scope";

/// The three series the profile reads, each as its word and as the opening of a release text.
const SERIES: [(&str, &str); 3] = [("800", "8.0."), ("840", "8.4."), ("970", "9.7.")];

pub fn make(given: &Handed) -> Returned {
    known(given.kinds, KIND, &["doc", "material", "series", "exact_series"])?;
    let doc = match admitted(given.input)? {
        Some(d) => d,
        None => return Ok(Vec::new()),
    };
    let s = |w: &str| Value::Str(w.to_string());
    Ok(vec![Made {
        kind: KIND.to_string(),
        status: Status::Known,
        values: vec![s("submission"), s(material(&doc)), s(series(&doc)), s(exact_series(&doc))],
    }])
}

fn material(doc: &Doc) -> &'static str {
    match doc.get(0, "material").map(|v| &doc.nodes[v]) {
        None => "not_sent",
        Some(Node::Str(t)) if t.iter().copied().eq("mysql".encode_utf16()) => "mysql",
        Some(Node::Str(_)) => "other_text",
        Some(_) => "other_type",
    }
}

/// The value at `version.<key>`: `Err` with the word where `version` is not sent (`not_sent`) or is no object
/// (`other_type`), or where it lacks the key (`not_sent`).
fn version_at<'d>(doc: &'d Doc, key: &str) -> Result<&'d Node, &'static str> {
    let v = doc.get(0, "version").ok_or("not_sent")?;
    if !matches!(doc.nodes[v], Node::Obj(_)) {
        return Err("other_type");
    }
    doc.get(v, key).map(|at| &doc.nodes[at]).ok_or("not_sent")
}

fn series(doc: &Doc) -> &'static str {
    match version_at(doc, "series") {
        Err(w) => w,
        Ok(Node::Num(written)) => match SERIES.iter().find(|(w, _)| written == w) {
            Some((w, _)) => w,
            None if three_digits(written) => "other_series",
            None => "no_series",
        },
        Ok(_) => "other_type",
    }
}

/// Whether a number is written as three digits and nothing else: no minus, no fraction, no exponent. JSON writes no
/// leading zero but for 0 itself, and the reader holds it to that, so these are the integers from 100 to 999.
fn three_digits(written: &str) -> bool {
    written.len() == 3 && written.bytes().all(|c| c.is_ascii_digit())
}

fn exact_series(doc: &Doc) -> &'static str {
    match version_at(doc, "exact") {
        Err(w) => w,
        Ok(Node::Str(t)) => {
            let opens = |open: &str| t.starts_with(&open.encode_utf16().collect::<Vec<u16>>());
            SERIES.iter().find(|(_, open)| opens(open)).map_or("none", |(w, _)| w)
        }
        Ok(_) => "other_type",
    }
}
