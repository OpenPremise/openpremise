//! The JavaScript reader's pure half, by grammar/TsIngest.lean's definitions and nothing else: the reading of a
//! `package.json` (`pkg`: TsIngest's `PkgReads` and `readPackageJson`, over K1JsonRfc's `Rfc8259Text`, by a reader of
//! its own; kernel/src/json.rs is not called) and the text functions (`text`: well-formedness and the scan offset by
//! grammar/Utf8.lean, `text`, `lineStarts`, `compareStarts`, `byteOffset`). The goal function TsIngest takes as a
//! parameter is `goal`: its table, its finders and the held data files of the computed road.

pub mod goal;
pub mod json_stream;
pub mod listing;
pub mod load;
pub mod marks;
pub mod pkg;
pub mod sets;
pub mod sha256_stream;
pub mod start;
pub mod text;
pub mod word;

#[cfg(test)]
mod goal_tests;
#[cfg(test)]
mod json_stream_tests;
#[cfg(test)]
mod reference_tests;
#[cfg(test)]
mod sets_tests;
#[cfg(test)]
mod sha256_stream_tests;
#[cfg(test)]
mod start_tests;
#[cfg(test)]
mod tests;
