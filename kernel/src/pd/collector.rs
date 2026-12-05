//! The maker of pd.collector: EXACTLY ONE FACT A DOCUMENT, whatever the bundle holds, saying what the bundle's side
//! file says its collector was, as sent. It reads the side file `COLLECTION-SIDECAR.json` and nothing else, and of it
//! only the member `collector` and that object's `tool` and `tool_sha256`; `queries_sha256` and every other member
//! are not read. It compares the sum with no pinned value and decides nothing. A member not sent is never read as a
//! value, and nothing a customer sent stops the maker: every case ends in one fact with its closed word.
//!
//! The side file is parsed by the parse that refuses a key written twice in one object, at any depth, and containers
//! nested deeper than its bound (mod.rs, `sidecar`, the profile's one reading of it), as the folder reads the
//! declaration and the snapshot; a side file that is handed and that this parse refuses is not read.
//!
//! `doc` is the one word `collector`. `tool` is `collector.tool` as sent where `collector` is an object and the
//! member is a text of 1 to 128 characters (characters, not bytes); null otherwise. `tool_sum` is
//! `collector.tool_sha256` as sent only where `tool_state` is `held`, null in every other state. `tool_state` is never
//! null: the first that applies, in this order, of `side_not_handed` (no side file is handed), `side_unread` (the side
//! file is no JSON, or writes a key twice in one object, or is nested deeper than the parse's bound, or is no
//! object, or holds no member `collector`, or that member is no object), `member_absent`
//! (`collector` is an object and its `tool` or its `tool_sha256` is absent or is no text), `sum_not_of_form` (both
//! are texts and `tool_sha256` is not exactly 64 characters each of 0-9 or a-f; capitals are not folded) and `held`
//! otherwise.

use crate::json::{ParseError, Value};
use crate::trunk::step::{Handed, Made, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "pd.collector";

/// Its identity operand.
const DOC: &str = "doc";

/// Its value operand: the tool's name as sent.
const TOOL: &str = "tool";

/// Its value operand: the tool's sum as sent.
const TOOL_SUM: &str = "tool_sum";

/// Its value operand: the closed word for the state.
const TOOL_STATE: &str = "tool_state";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 4] = [DOC, TOOL, TOOL_SUM, TOOL_STATE];

/// The one word of `doc`.
const DOC_WORD: &str = "collector";

/// The side file's member that holds the collector's word of itself.
const COLLECTOR: &str = "collector";

/// The member of `collector` that names the tool.
const TOOL_MEMBER: &str = "tool";

/// The member of `collector` that gives the tool's sum.
const SUM_MEMBER: &str = "tool_sha256";

/// The greatest length of a `tool` that is carried, in characters.
const TOOL_MAX_CHARS: usize = 128;

/// The length of a sum of the form, in characters.
const SUM_CHARS: usize = 64;

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &OPERANDS)?;
    let p = super::input(given.input)?;
    let side = super::sidecar(p);
    let (tool, tool_sum, tool_state) = word(side.as_ref().map(|r| r.as_ref().map_err(|e| *e)));
    Ok(vec![Made {
        kind: KIND.to_string(),
        status: Status::Known,
        values: vec![
            Value::Str(DOC_WORD.to_string()),
            tool.map_or(Value::Null, |t| Value::Str(t.to_string())),
            tool_sum.map_or(Value::Null, |s| Value::Str(s.to_string())),
            Value::Str(tool_state.to_string()),
        ],
    }])
}

/// The state word and the two values together, from the side file where one is handed, as its parse came out (an
/// `Err` is a file handed that the parse refuses): `tool`, `tool_sum` and `tool_state`, in that order. The sum is
/// given only with the word `held`.
fn word(side: Option<Result<&Value, ParseError>>) -> (Option<&str>, Option<&str>, &'static str) {
    let file = match side {
        None => return (None, None, "side_not_handed"),
        Some(Err(_)) => return (None, None, "side_unread"),
        Some(Ok(file)) => file,
    };
    let collector = match file.get(COLLECTOR) {
        Some(c @ Value::Obj(_)) => c,
        _ => return (None, None, "side_unread"),
    };
    let tool_text = collector.get(TOOL_MEMBER).and_then(Value::as_str);
    let tool = tool_text.filter(|t| (1..=TOOL_MAX_CHARS).contains(&t.chars().count()));
    let sum = match (tool_text, collector.get(SUM_MEMBER).and_then(Value::as_str)) {
        (Some(_), Some(s)) => s,
        _ => return (tool, None, "member_absent"),
    };
    if sum.len() != SUM_CHARS || !sum.bytes().all(|b| b.is_ascii_digit() || (b'a'..=b'f').contains(&b)) {
        return (tool, None, "sum_not_of_form");
    }
    (tool, Some(sum), "held")
}
