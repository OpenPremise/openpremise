//! The maker of po.release, step 4, the profile's release fact: one fact, always written, its `doc` the word
//! `sidecar`. `exact` is the text at the side file's `server.server_version_num` as sent, nothing trimmed and its form
//! held to no pattern, or null where the side file is not handed or does not read as a JSON object, or its `server` is
//! absent or no object, or `server` lacks the key, or the key holds no text; `exact_sent` is what the key holds by its
//! JSON type (mod.rs, `Node::sent`), a whole number `number`; `side_file_not_read` where the side file is not handed,
//! is unreadable or does not read as a JSON object, so that nothing of it was read; `not_sent` where the side file was
//! read and there is no key to read (its `server` absent or no object, or the key absent).
//! One source: it reads no other member of the side file, nothing of the snapshot, no path and no roster.

use super::Node;
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "po.release";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["doc", "exact", "exact_sent"])?;
    let p = super::input(given.input)?;
    let sidecar = super::object(&p.sidecar);
    // `get` finds nothing where `server` is no object, so a text or a list there reads `not_sent`
    let at = sidecar.as_deref().and_then(|m| super::get(m, "server")).and_then(|s| s.get("server_version_num"));
    let exact = match at {
        Some(Node::Str(t)) => Value::Str(t.clone()),
        _ => Value::Null,
    };
    let sent = exact_sent(sidecar.as_deref(), at);
    Ok(vec![Made {
        kind: KIND.to_string(),
        status: Status::Known,
        values: vec![Value::Str("sidecar".to_string()), exact, Value::Str(sent.to_string())],
    }])
}

/// The word of `exact_sent`: `side_file_not_read` where the side file did not read as a JSON object; else what the key
/// holds by its JSON type, or `not_sent` where there is no key.
fn exact_sent(sidecar: Option<&[(String, Node)]>, at: Option<&Node>) -> &'static str {
    if sidecar.is_none() {
        return "side_file_not_read";
    }
    at.map_or("not_sent", Node::sent)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::trunk::step::Optional;

    fn word(side: Optional) -> &'static str {
        let sidecar = super::super::object(&side);
        let at = sidecar
            .as_deref()
            .and_then(|m| super::super::get(m, "server"))
            .and_then(|s| s.get("server_version_num"));
        exact_sent(sidecar.as_deref(), at)
    }

    fn handed(t: &str) -> Optional {
        Optional::Handed(t.as_bytes().to_vec())
    }

    #[test]
    fn an_unread_side_file_says_side_file_not_read() {
        assert_eq!(word(Optional::NotHanded), "side_file_not_read");
        assert_eq!(word(handed("[1]")), "side_file_not_read");
        assert_eq!(word(handed(r#"{"server":{},"server":{}}"#)), "side_file_not_read");
        assert_eq!(word(handed("\u{feff}{}")), "side_file_not_read");
        assert_eq!(word(handed("")), "side_file_not_read");
    }

    #[test]
    fn a_read_side_file_keeps_its_words() {
        assert_eq!(word(handed("{}")), "not_sent");
        assert_eq!(word(handed(r#"{"server":"x"}"#)), "not_sent");
        assert_eq!(word(handed(r#"{"server":{}}"#)), "not_sent");
        assert_eq!(word(handed(r#"{"server":{"server_version_num":"150004"}}"#)), "string");
        assert_eq!(word(handed(r#"{"server":{"server_version_num":150004}}"#)), "number");
    }
}
