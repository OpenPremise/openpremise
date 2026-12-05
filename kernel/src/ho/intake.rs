//! The maker of ho.intake, step 10, a group of its own: at most one fact, its `doc` the word `bundle`, written from
//! the entry's own word on the bundle (trunk/step.rs, `HoInput::intake`), which is no file of the bundle. The member
//! is read by this folder's one reader (mod.rs, `read`) as a JSON object, and the three values are written exactly
//! as they stand at their keys: `word` at `word`, `intake_sha256` at `intake_sha256`, `helper_sha256` at
//! `helper_sha256`; no letter folded, nothing trimmed, no default, and no sum judged. No fact is written where the
//! member is not handed; where its bytes are no JSON object to the reader, a member nested past the reader's bound
//! among them (it is no file of the bundle, so `nesting_refusal` does not speak of it and nothing stops on it); where
//! `word` is not the text `accepts`; or where `intake_sha256` or `helper_sha256` is absent or no text. Its other
//! keys are the entry's and are not read. No file of the bundle is read for this kind.
//! `helper_sha256` IS CARRIED AND JUDGED BY NOTHING: no rule reads it, and the claims table's one under item
//! (kernel/profiles/http-observed/CLAIMS-TABLE.json, `under`, subject `host.intake`) holds `intake_sha256` alone to
//! the footing record's `under` text. No under item is added for it: the intake's file pins its helper by the
//! helper's sum and compares the helper's bytes with that pin before every call (the intake premise's statement), so
//! the sum the intake item holds fixes the helper's sum, and a second item would judge a sum the first already fixes;
//! where the two sums an entry hands disagree with that pin, nothing here says so.

use super::Node;
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "ho.intake";

/// The one word the kind's `word` takes.
const ACCEPTS: &str = "accepts";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["doc", "word", "intake_sha256", "helper_sha256"])?;
    let p = super::input(given.input)?;
    let Some(m) = super::object(&p.intake) else {
        return Ok(Vec::new());
    };
    let text = |key: &str| super::get(&m, key).and_then(Node::as_str).map(str::to_string);
    let (Some(word), Some(intake), Some(helper)) = (text("word"), text("intake_sha256"), text("helper_sha256")) else {
        return Ok(Vec::new());
    };
    if word != ACCEPTS {
        return Ok(Vec::new());
    }
    Ok(vec![Made {
        kind: KIND.to_string(),
        status: Status::Known,
        values: vec![Value::Str("bundle".to_string()), Value::Str(word), Value::Str(intake), Value::Str(helper)],
    }])
}
