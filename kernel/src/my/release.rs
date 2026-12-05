//! The maker of my.release, the profile's release fact: one fact for an admitted submission, none for a document not
//! admitted. `doc` the literal `submission`; `exact` the text at `version.exact` as sent, nothing trimmed and its form
//! not held to any pattern, or null where `version` is not sent or is no object, lacks the key, or holds no text
//! there; `exact_sent` what `version.exact` holds by its JSON type, a whole number `number` too, or `not_sent` where
//! `version` is not sent or is no object, or lacks the key. It reads no other member, the series beside it included.

use super::{Node, admitted, known};
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

const KIND: &str = "my.release";

pub fn make(given: &Handed) -> Returned {
    known(given.kinds, KIND, &["doc", "exact", "exact_sent"])?;
    let doc = match admitted(given.input)? {
        Some(d) => d,
        None => return Ok(Vec::new()),
    };
    // `get` finds nothing where `version` is no object, so a text or a list there reads `not_sent`
    let at = doc.get(0, "version").and_then(|v| doc.get(v, "exact"));
    let exact = match at.map(|v| &doc.nodes[v]) {
        // a lone half cannot stand in an admitted document: the admission's last test refuses it
        Some(Node::Str(t)) => Value::Str(String::from_utf16(t).map_err(|_| Stop)?),
        _ => Value::Null,
    };
    let sent = at.map_or("not_sent", |v| doc.sent(v, false));
    Ok(vec![Made {
        kind: KIND.to_string(),
        status: Status::Known,
        values: vec![Value::Str("submission".to_string()), exact, Value::Str(sent.to_string())],
    }])
}
