//! The maker of my.intake: the reader's admission of the submission. It writes exactly one fact for everything it is
//! handed: `doc` the literal `submission`; `admission` the first of the paper's tests that refuses the submission as
//! sent, or `admitted` where none does, `filter` the second of them, where the handed word is `finds` (mod.rs,
//! `admission`); and `filter_sha256` and `filter_revision` copied from the handed word, tested by nothing. Where the
//! handed word and the reader's own first test disagree on whether the file reads, it stops and writes no fact.

use super::{admission, input, known};
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

const KIND: &str = "my.intake";

pub fn make(given: &Handed) -> Returned {
    known(given.kinds, KIND, &["doc", "admission", "filter_sha256", "filter_revision"])?;
    let my = input(given.input)?;
    let (word, _) = admission(my)?;
    let s = |w: &str| Value::Str(w.to_string());
    Ok(vec![Made {
        kind: KIND.to_string(),
        status: Status::Known,
        values: vec![s("submission"), s(word), s(&my.word.filter_sha256), s(&my.word.filter_revision)],
    }])
}
