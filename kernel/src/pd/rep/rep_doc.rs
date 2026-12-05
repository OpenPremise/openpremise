//! The maker of pd.rep_doc: one fact a document, its operands the closed words of the group's one reading of the
//! input (`Doc::read`), in the kind's declared order.

use super::{made, Doc};
use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.rep_doc";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 16] = [
    "doc",
    "major",
    "snapshot",
    "sources",
    "standbys",
    "standby_count",
    "recreation",
    "roles",
    "slots",
    "physical",
    "consumer",
    "consumer_mode",
    "keep",
    "unbounded",
    "no_loss",
    "commit",
];

pub fn make(given: &Handed) -> Returned {
    let p = super::start(given, KIND, &OPERANDS)?;
    let d = Doc::read(p)?;
    Ok(vec![made(
        KIND,
        &[
            "server",
            d.major,
            d.snapshot,
            d.sources,
            d.standbys,
            d.standby_count,
            d.recreation,
            d.roles,
            d.slots,
            d.physical,
            d.consumer,
            d.consumer_mode,
            d.keep,
            d.unbounded,
            d.no_loss,
            d.commit,
        ],
    )])
}
