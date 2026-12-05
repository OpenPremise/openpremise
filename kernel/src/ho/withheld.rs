//! The maker of ho.withheld, step 5: one fact for each row of the side file's `redaction_withheld`, in the list's
//! order, made only where that list reads `complete` (mod.rs, `withheld`); none otherwise. An endpoint id that stands
//! on two records of the facts' `endpoints` gives no fact (mod.rs, `on_two_records`). `endpoint` is the
//! `endpoint-NNN` of the row's `file` between `raw/response-heads/` and `.txt`; `line` the row's integer as written;
//! `name` the row's `identity_status`, its one colon written as a full stop; `how` `read_value_withheld` where the
//! row's `reason` is the text `HEADER-SENSITIVE`, `not_read` where it is one of the collector's six others.

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "ho.withheld";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["endpoint", "line", "name", "how"])?;
    let files = super::Files::of(super::input(given.input)?);
    let (word, rows) = super::withheld(&files);
    if word != "complete" {
        return Ok(Vec::new());
    }
    Ok(rows
        .into_iter()
        .filter(|r| !super::on_two_records(&files, r.endpoint))
        .map(|r| Made {
            kind: KIND.to_string(),
            status: Status::Known,
            values: vec![
                Value::Str(r.endpoint.to_string()),
                Value::Int(r.line.to_string()),
                Value::Str(r.name),
                Value::Str(r.how.to_string()),
            ],
        })
        .collect())
}
