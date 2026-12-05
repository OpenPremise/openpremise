//! The maker of po.collector, step 12, THE COLLECTOR AS THE SIDE FILE STATES IT: one fact, always written, its `doc`
//! the word `sidecar`, read from the side file's member `collector` (the collector writes `tool`, `tool_sha256` and
//! `queries_sha256` there). For each of the three, the text where it reads and its word (mod.rs, `collector_member`):
//! `read`; `side_file_not_read` where the side file is not handed or does not read as a JSON object;
//! `collector_absent`; `collector_not_object`; `member_absent`; `not_a_text`; and `not_hex64` for a sum that is not
//! 64 lower-case hex digits, `empty_text` for a `tool` that is the empty text. The text is null wherever the word is
//! not `read`. `source_word`, whether the tree has read the source of the collector the side file states:
//! `source_read` where `tool_sha256` reads and is the program sum the role list's premise names (mod.rs,
//! `ROLES_UNFILTERED_COLLECTOR`); `collector_unread` where it reads and is another sum (the next collector generation's
//! among them): no reading of this tree reads that collector's role list whole; `sum_not_stated` where it does not
//! read. The claims table's `under` asks `tool_sha256` of the premise P-PG-COLLECTOR-ROLES-UNFILTERED on the
//! four login lines; no row reads this fact. Nothing ties the side file's bytes to the program: the fact is the
//! bundle's statement of its collector, read as sent.

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "po.collector";

pub fn make(given: &Handed) -> Returned {
    super::known(
        given.kinds,
        KIND,
        &[
            "doc",
            "tool",
            "tool_word",
            "tool_sha256",
            "tool_sha256_word",
            "queries_sha256",
            "queries_sha256_word",
            "source_word",
        ],
    )?;
    let p = super::input(given.input)?;
    let sidecar = super::object(&p.sidecar);
    let mut values = vec![Value::Str("sidecar".to_string())];
    for (key, hex) in [("tool", false), ("tool_sha256", true), ("queries_sha256", true)] {
        let (text, word) = super::collector_member(sidecar.as_deref(), key, hex);
        values.push(text.map_or(Value::Null, |t| Value::Str(t.to_string())));
        values.push(Value::Str(word.to_string()));
    }
    let source = match super::collector_member(sidecar.as_deref(), "tool_sha256", true) {
        (Some(sum), _) if sum == super::ROLES_UNFILTERED_COLLECTOR => "source_read",
        (Some(_), _) => "collector_unread",
        (None, _) => "sum_not_stated",
    };
    values.push(Value::Str(source.to_string()));
    Ok(vec![Made { kind: KIND.to_string(), status: Status::Known, values }])
}
