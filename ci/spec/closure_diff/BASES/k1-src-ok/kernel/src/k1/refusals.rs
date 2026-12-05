//! the refusal table, read at build time
use crate::json;

const TABLE: &str = include_str!(concat!(env!("CARGO_MANIFEST_DIR"), "/vocab/K1-REFUSALS.json"));

pub fn load() { let _ = TABLE; json::parse(); }
