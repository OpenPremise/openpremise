//! The maker `input_listing`: at most one fact of `trunk.input_listing` a document, the input folder's LISTING SUM,
//! made from the snapshot's entries alone (`PyInput.entries`, trunk/step.rs). Its one operand `listing_sha256` is a
//! value, 64 lower-case hex characters; the kind has no identity operand, so the fact's id is its kind's alone and two
//! folders are never two facts of one document.
//!
//! THE KIND'S OWN SENTENCE (the kinds file's form gives a kind no member for one, so it stands here): the fact holds
//! the sha256 of the canonical list of the entries of the snapshot as the load read them, the list's bytes as stated
//! below; where a snapshot's map repeats a path, the list holds the value the load reads; it says the folder's bytes
//! and paths and nothing of what the files mean; NO FACT IS NO WORD.
//!
//! THE CANONICAL LIST, to the byte: one line an entry; the entries in the order of their paths' bytes (UTF-8),
//! ascending, whole paths compared, never folder by folder; a line is the path's bytes, one tab, the entry's sha256 as
//! 64 lower-case hex characters, one tab, the entry's byte count in decimal with no sign and no leading zero (a single
//! `0` for an empty file), one line feed. No head line; nothing after the last entry's line. A snapshot of no entry
//! has the empty list, whose sha256 is the sha256 of no bytes. The entry at the path `declaration.json` is one line
//! like any other, although the first stage leaves it out of its file map.
//!
//! THIS MAKER HASHES NO FILE: it takes each entry's sha256 and byte count from the snapshot as the tool wrote them,
//! and it is handed no entry's bytes.
//!
//! NO SUM, where the list cannot be made: no fact and exactly one gap of `trunk.input_listing_not_summed`, extent
//! input, withholding `trunk.input_listing`; never a guessed line. That is: an entry whose name is not UTF-8 (the
//! entry holds no path's text); an entry the snapshot holds under a cap's word, with no sha256 or no byte count; an
//! entry whose sha256 is not 64 lower-case hex characters; a path that holds a tab or a line feed; one path held by
//! two entries (the entries are a list, so the type allows it; the list would hold two lines for one path). The gap
//! is of the one kind of the list that carries a construct operand, its operands filled by their roles, as the
//! driver fills its own; its reason, the first of these met in this order: `unread`, `bound_exhausted`, `unread`,
//! `unsupported`, `ambiguous`. Each is tested over every entry before the next is tested, so the reason does not
//! depend on the entries' order: where an entry with no path and an entry under a cap's word both stand, the reason
//! is `unread`, the customer's side first.
//!
//! A GAP OF THE INPUT'S EXTENT (pysyn/outcome.rs, its head). This maker reads no file's tree and no fact of another
//! maker: its fact is made from the snapshot's entries alone. So it calls neither `outcome::input_gap` nor
//! `links::input_derived`.
//!
//! It is language-neutral: the list is made from paths, digests and counts. The Python half calls it first of its
//! steps (pysyn/mod.rs, `STEPS`), its gap's language word being that half's. It reads the checked vocabulary list and
//! the entries, and nothing else: no step's facts, no file, no table, no clock. It holds no state between calls and
//! gives no fact an id and no gap an index. Its closed list of stops, each a fault of ours that cannot be: its kind
//! not declared with exactly the one value operand `listing_sha256`; its construct not declared over its kind; the
//! list holding not exactly one kind that carries a construct operand; the driver handing it another stage's input;
//! the entries not handed (step.rs, `Entries`), which are never a folder of no entry.

use crate::eval::kinds::{ConstructKinds, KindDecl, KindList, Sort};
use crate::json::Value;
use crate::sha256;
use crate::trunk::step::{Entries, Handed, Input, Listed, Made, Returned, Status, Stop};
use crate::trunk::table;

/// The kind made, its one operand, and the gap construct written where there is no sum.
const KIND: &str = "trunk.input_listing";
const OPERAND: &str = "listing_sha256";
const CONSTRUCT: &str = "trunk.input_listing_not_summed";

/// The gap's extent: the whole input.
const EXTENT: &str = "input";

/// The gap kind's operands this code fills by their own names, beside the ones its construct operand's keys name.
const GAP_REASON_OPERAND: &str = "gap_reason";
const INDEX_OPERAND: &str = "index";
const LANGUAGE_OPERAND: &str = "language";

/// The language word of the Python half, the one half whose input holds the snapshot's entries today.
const PYTHON: &str = "python";

/// The canonical list's bytes, or the gap's reason word where the list cannot be made: the first met of the
/// module head's five, each tested over every entry before the next.
pub fn canonical_list(entries: &[Listed]) -> Result<Vec<u8>, &'static str> {
    if entries.iter().any(|e| e.path.is_none()) {
        return Err("unread");
    }
    let mut lines: Vec<(&str, &str, u64)> = Vec::new();
    for e in entries {
        let (Some(path), Some(digest), Some(count)) = (e.path.as_deref(), e.sha256.as_deref(), e.byte_count) else {
            return Err("bound_exhausted");
        };
        lines.push((path, digest, count));
    }
    if !lines.iter().all(|(_, d, _)| d.len() == 64 && d.bytes().all(|b| b.is_ascii_digit() || (b'a'..=b'f').contains(&b))) {
        return Err("unread");
    }
    if lines.iter().any(|(p, _, _)| p.bytes().any(|b| b == b'\t' || b == b'\n')) {
        return Err("unsupported");
    }
    // a text's order is its UTF-8 bytes' order, whole paths compared
    lines.sort_by(|a, b| a.0.as_bytes().cmp(b.0.as_bytes()));
    if lines.windows(2).any(|w| w[0].0 == w[1].0) {
        return Err("ambiguous");
    }
    let mut out = Vec::new();
    for (path, digest, count) in lines {
        out.extend_from_slice(path.as_bytes());
        out.push(b'\t');
        out.extend_from_slice(digest.as_bytes());
        out.push(b'\t');
        out.extend_from_slice(count.to_string().as_bytes());
        out.push(b'\n');
    }
    Ok(out)
}

/// The checked list's declaration of a kind, by its id.
fn decl<'k>(kinds: &'k KindList, id: &str) -> Option<&'k KindDecl> {
    kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == id)
}

/// The one gap, its values in the gap kind's declared order, `index` the driver's.
fn gap(gap_kind: &KindDecl, reason: &str, language: &str) -> Made {
    let ops = &gap_kind.operands;
    let values = ops
        .iter()
        .filter(|o| o.name != INDEX_OPERAND)
        .map(|o| {
            if o.construct_kind_operand.is_some() && o.construct_extent_operand.is_some() {
                Value::Str(CONSTRUCT.to_string())
            } else if ops.iter().any(|c| c.construct_kind_operand.as_deref() == Some(o.name.as_str())) {
                Value::Str(KIND.to_string())
            } else if ops.iter().any(|c| c.construct_extent_operand.as_deref() == Some(o.name.as_str())) {
                Value::Str(EXTENT.to_string())
            } else if o.name == GAP_REASON_OPERAND {
                Value::Str(reason.to_string())
            } else if o.name == LANGUAGE_OPERAND {
                Value::Str(language.to_string())
            } else {
                Value::Null
            }
        })
        .collect();
    Made { kind: gap_kind.id.clone(), status: Status::Known, values }
}

/// The fact, or no fact and its one gap, from the entries; `language` the calling half's word.
pub fn of_entries(kinds: &KindList, entries: &[Listed], language: &str) -> Returned {
    let kind = decl(kinds, KIND).ok_or(Stop)?;
    match kind.operands.as_slice() {
        [o] if o.name == OPERAND && o.sort == Sort::Value && !o.nullable => {}
        _ => return Err(Stop),
    }
    let construct = kinds.files.iter().flat_map(|f| f.constructs.iter()).find(|c| c.id == CONSTRUCT).ok_or(Stop)?;
    if !matches!(&construct.kinds, ConstructKinds::List(ks) if ks.iter().any(|k| k == KIND)) {
        return Err(Stop);
    }
    let carrying: Vec<&KindDecl> =
        kinds.files.iter().flat_map(|f| f.kinds.iter()).filter(|k| table::carries_construct(k)).collect();
    let [gap_kind] = carrying.as_slice() else { return Err(Stop) };
    Ok(match canonical_list(entries) {
        Ok(list) => vec![Made {
            kind: KIND.to_string(),
            status: Status::Known,
            values: vec![Value::Str(sha256::hex(&list))],
        }],
        Err(reason) => vec![gap(gap_kind, reason, language)],
    })
}

/// The maker's step, in the Python half's list.
pub fn make(given: &Handed) -> Returned {
    match given.input {
        Input::Py(p) => match &p.entries {
            Entries::Handed(entries) => of_entries(given.kinds, entries, PYTHON),
            Entries::NotHanded => Err(Stop),
        },
        _ => Err(Stop),
    }
}
