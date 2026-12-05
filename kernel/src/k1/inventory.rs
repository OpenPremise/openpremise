//! The parse inventory (K1-DESIGN-r2 sections 2 and 3): the snapshot's per-path source together with whether ingest
//! listed the row as `skipped` (size). It is a borrowing view, never a cache: ruling OQ-3 keeps caches run-local and
//! unobservable, so K1 adds no cache type (design section 2, "no new cache type").
//!
//! This is a typed seam frozen at the interface-freeze commit. The pin step (plan step 4, part (b)) reads it to pick
//! parse candidates and to take the b"" fallback for a `skipped` candidate (pipeline.py:905). Nothing calls it yet.
#![allow(dead_code)]

use std::collections::BTreeMap;

use super::Source;
use super::ingest::Row;

/// One path's parse inputs: the snapshot `Source` it borrows, and whether its ingest row was listed `skipped`.
pub struct Entry<'a> {
    pub src: &'a Source,
    pub skipped: bool,
}

/// The per-path inventory over the admitted ingest rows: each row's snapshot source plus its `skipped` flag, keyed by
/// path. Refused paths (no row) do not appear; a path listed without its snapshot entry is dropped (the caller's
/// `Fail`, not this view's).
pub fn of<'a>(files: &'a BTreeMap<String, Source>, rows: &[Row]) -> BTreeMap<String, Entry<'a>> {
    rows.iter()
        .filter_map(|r| files.get(&r.path).map(|src| (r.path.clone(), Entry { src, skipped: r.skipped })))
        .collect()
}
