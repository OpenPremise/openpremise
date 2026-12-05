//! The maker of po.release_num, step 5, the release as a whole number: one fact, always written, its `doc` the word
//! `sidecar`, from the side file's `server.server_version_num` alone, the one key po.release reads. `num_form`, the
//! first that applies, decided first from whether the side file was read, as po.release decides `exact_sent`:
//! `side_file_not_read` where the side file is not handed, is unreadable or does not read as a JSON object, so that
//! nothing of it was read; `not_sent` where the side file was read and there is no key to read (its `server` absent or
//! no object, or the key absent); `not_text` where the key holds anything but a text (a JSON number among them);
//! `not_digits` where the text is not 1 to 9 ASCII digits and nothing else (no sign, no space, no point); else
//! `digits`. `num` is that text read as a whole number in base ten where `num_form` is `digits`, and null otherwise.
//! Nothing is trimmed; it reads no other key, file, path or roster.
use super::Node;
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "po.release_num";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["doc", "num", "num_form"])?;
    let p = super::input(given.input)?;
    let sidecar = super::object(&p.sidecar);
    let (num, form) = read(sidecar.as_deref());
    Ok(vec![Made {
        kind: KIND.to_string(),
        status: Status::Known,
        values: vec![Value::Str("sidecar".to_string()), num, Value::Str(form.to_string())],
    }])
}

/// (`num`, `num_form`) of the side file's members where it read as a JSON object: `side_file_not_read` where it did
/// not, else what the key holds.
fn read(sidecar: Option<&[(String, Node)]>) -> (Value, &'static str) {
    let Some(members) = sidecar else { return (Value::Null, "side_file_not_read") };
    match super::version_num(Some(members)) {
        None => (Value::Null, "not_sent"),
        Some(Node::Str(t)) if (1..=9).contains(&t.len()) && t.bytes().all(|c| c.is_ascii_digit()) => {
            (Value::Int(super::canonical(t)), "digits")
        }
        Some(Node::Str(_)) => (Value::Null, "not_digits"),
        Some(_) => (Value::Null, "not_text"),
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::trunk::step::Optional;

    /// (`num` as its text, or none where null; `num_form`) of a side file's bytes.
    fn form(side: &str) -> (Option<String>, &'static str) {
        of(Optional::Handed(side.as_bytes().to_vec()))
    }

    fn of(side: Optional) -> (Option<String>, &'static str) {
        let s = super::super::object(&side);
        let (num, word) = read(s.as_deref());
        match num {
            Value::Int(t) => (Some(t), word),
            Value::Null => (None, word),
            _ => panic!("num is an integer or null"),
        }
    }

    #[test]
    fn each_word_of_num_form() {
        assert_eq!(form(r#"{"server":{"server_version_num":"160015"}}"#), (Some("160015".to_string()), "digits"));
        assert_eq!(form(r#"{"server":{"server_version_num":"000160015"}}"#), (Some("160015".to_string()), "digits"));
        assert_eq!(form(r#"{"server":{"server_version_num":"0000160015"}}"#), (None, "not_digits"));
        assert_eq!(form(r#"{"server":{"server_version_num":"-1"}}"#), (None, "not_digits"));
        assert_eq!(form(r#"{"server":{"server_version_num":""}}"#), (None, "not_digits"));
        assert_eq!(form(r#"{"server":{"server_version_num":160015}}"#), (None, "not_text"));
        assert_eq!(form(r#"{"server":{"server_version_num":null}}"#), (None, "not_text"));
        assert_eq!(form(r#"{"server":{}}"#), (None, "not_sent"));
        assert_eq!(form(r#"{"server":[]}"#), (None, "not_sent"));
        assert_eq!(form("{}"), (None, "not_sent"));
    }

    #[test]
    fn an_unread_side_file_says_side_file_not_read() {
        assert_eq!(of(Optional::NotHanded), (None, "side_file_not_read"));
        assert_eq!(form("[]"), (None, "side_file_not_read"));
        assert_eq!(form(r#""160015""#), (None, "side_file_not_read"));
        assert_eq!(form(r#"{"server":{},"server":{}}"#), (None, "side_file_not_read"));
        assert_eq!(form("\u{feff}{}"), (None, "side_file_not_read"));
        assert_eq!(form(""), (None, "side_file_not_read"));
    }
}
