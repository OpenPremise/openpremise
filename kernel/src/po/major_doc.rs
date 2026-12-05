//! The maker of po.major_doc, step 6, THE MAJOR's WORD: one fact, always written, its `doc` the word `snapshot`, its
//! `major_word` the word of the folder's one reading of the major (mod.rs, `major_read`): V is the side file's
//! `server.server_version_num`, a text of ASCII digits alone and not empty (a JSON number there is not read: no major,
//! where po.release_num says `not_text`), divided by 10000; P1 the path proxy, the digits of the first whole `/postgresql/<digits>/bin/` in the first
//! item of raw/command_line.json's `postmaster_opts.argv`; P2 the roster proxy, the one major whose pinned roster
//! equals the set of the snapshot's `roles` names that begin `pg_`. A proxy absent, outside its form or equal to no
//! roster is not read and not counted. `not_observed` only where V is unread; `disagreeing` where a proxy that reads
//! names another major than V (digits compared as numbers); `out_of_range` where V is not 14 to 18; else `observed`.
//! It stops, as a fault of ours, where the pinned rosters do not name one major each.

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "po.major_doc";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["doc", "major_word"])?;
    let p = super::input(given.input)?;
    let (word, _) = super::major_read(p)?;
    Ok(vec![Made {
        kind: KIND.to_string(),
        status: Status::Known,
        values: vec![Value::Str("snapshot".to_string()), Value::Str(word.to_string())],
    }])
}
