//! The maker `outcome`: for each file of the Python half's input, one fact of syn.file_outcome, never a gap, and, for
//! a file whose outcome is a ground word of gap rows 1 to 5 or 24, that row's gaps: one for each kind of row 1's
//! closed list, at extent file (rows 1 to 5) or input (row 24), each naming its file's syn.file_outcome fact in
//! `met_by`, `cap` null. It reads the per-file entries, the declaration's roots (`app_roots`) and the walk's one fact
//! (its step, which it names in its `reads`). It copies the entry's path, count, digest, word, line, column and
//! warnings count as the entry holds them and decides nothing of them.
//!
//! ROOTS THAT READ NO SOURCE FILE ARE SAID. Where no handed path ending `.py` stands under a declared root, by the
//! module-name maker's own reading of the roots and its own test of a root (modules.rs, `listed_and_roots` and
//! `root_of`: the member absent, an empty list, roots that are no list, or roots none of which holds such a path),
//! this maker writes, after every file's outcome fact and row gaps, one gap of the input's extent for each kind of
//! row 1's closed list under `pysyn.roots_read_no_source_file`: its field `/app_roots`, no ground (there is no file to
//! name), its reason `missing_input` where the member is absent from the declaration and `unread` where it stands
//! there, whatever its value. A source the first stage refused still stands under its root here: its own gap says it
//! was not read. Where a gap of row 24 stands the kinds are withheld once, by that row, and this gap is not written.
//!
//! WHAT THE WALK LEFT OUT (the walk's row, construct `pysyn.walk_left_out`, reason `unread`, extent input): after
//! every file's facts and the roots' gap, where the one fact of `trunk.walk_left_out` the walk's maker wrote stands
//! among the facts made before it (its step, which this maker names in its `reads`) and a count of that fact's input
//! side is not 0 (`symlinks`, `under_pycache` or `not_regular`; not `folders_with_no_listed_file`, see
//! `WALK_INPUT_SIDE`), one gap for each kind of row 1's closed list, its place null as row 24's, `withholds_field`
//! the count's place (`walk_left_out.` and the first such count's name, in the kind's order), `met_by` that fact,
//! `cap` null. The snapshot's listing is then not the whole folder a reader of the input would read, so no list a
//! later maker makes of a kind of row 1's list is whole. WHERE THE WALK IS NOT TOLD (no fact of the walk's kind
//! stands, and the walk's maker's one gap of `trunk.walk_left_out_not_told` stands in its place: the snapshot has no
//! member of the four counts, or one not of its form), the walk's row writes the same gaps, as for a count that is
//! not 0: the listing is then not known to be the whole folder either. Their `withholds_field` is the member's place
//! alone (`walk_left_out`), and they name NO ground (`met_by_kind` and `met_by` null), as the pair's gap for a walk
//! not told names none (trunk/input_pair.rs): the gap form takes a gap as ground only under that gap's own construct
//! and with a withheld fact named (eval/values.rs, `check_gap`), and a step cannot name a gap, which has no index
//! until the driver numbers it. Where a gap of row 24 or the roots' gap is already written, each of which withholds
//! the same kinds at the same extent, the walk's row writes nothing, told or not: the kinds are written once, in
//! this maker's order (the files in the input's order, each file's outcome fact and then its gaps, then the roots'
//! gap, the walk's row last).
//!
//! WHY `cap` IS NULL on row 5's gaps, whose reason says a bound of ours was passed: the bound is the snapshot
//! tool's own (a file's size, the input's size, a constant's size, the tree's depth as the tool bounds it) and no
//! caps file declares an id for it. The limit is named by another operand: the file's syn.file_outcome fact, which
//! the gap names in `met_by`, carries the tool's own word for which of the four it was. Every other gap of that
//! reason in this folder names its cap; a gap that rests on one of these copies the null with the ground.
//!
//! Its closed list of stops, each a fault of ours that cannot be: (1) the checked list does not hold syn.file_outcome
//! or the gap kind with exactly the operands this code writes, in this order, or holds a kind of row 1's list not at
//! all (a kind of the list, or a form of it, that this code does not know); (2) an operand its kind does not declare
//! (the same check); (3) an outcome word of an entry that is no word of the checked list's `outcome` operand, or a
//! word of that list that this code does not know (the tool's, the list's and this code's words disagreeing); (4)
//! not exactly one fact of the walk's kind or one gap of the walk's maker's construct among the facts made (neither,
//! both, or two of either), or the fact not known or not of the four integers its kind declares, or that gap not
//! withholding the walk's kind, or, where the walk's row is to be written, its construct not declared over every
//! kind of row 1's list; and the driver handing it another stage's input, the one stop of the roots' reading too. A
//! count that has no bound is no stop: it is copied.
//!
//! THE RULE FOR A GAP OF THE INPUT'S EXTENT, which every maker after it reads by `input_gap` and by no list of its
//! own, but the shape maker, which keeps a test of its own that is no narrower (shape.rs: a gap of extent input
//! whose withheld kind is one of the shape maker's own fourteen, thirteen of them on this maker's list, withholds
//! every shape fact of the file): where a gap of a row whose
//! extent is the input's (row 24's or the walk's row's), or of roots that read no source file, stands among the facts
//! made, no maker writes a fact of a kind of row 1's list for any file, and each maker of a kind derived from one of
//! those kinds writes no fact of its kind and exactly one gap for it, of the input's extent, under the met gap's
//! construct and reason, naming the same outcome fact where the met gap names one (row 24's), and no ground where it
//! names another fact or none (the walk's row's, told or not: links.rs, `ground_of`, passes on a file's outcome fact
//! alone; the roots' gap, which names none); never silence. The facts made from a listed path alone (the outcome
//! facts, the module names, the path's parts) stand.

use crate::eval::kinds::{ConstructKinds, KindList};
use crate::json::Value;
use crate::trunk::step::{self, Handed, Input, Made, PyFile, Returned, Status, Stop};

/// The fact's kind and its operands, in the kind's declared order.
const OUTCOME_KIND: &str = "syn.file_outcome";
const OUTCOME_OPERANDS: &[&str] =
    &["path", "path_byte_count", "path_sha256", "outcome", "line", "col", "warnings", "language"];

/// The gap kind and its operands as a step returns them, in the kind's declared order, `index` the driver's.
const GAP_KIND: &str = "syn.gap";
const GAP_OPERANDS: &[&str] = &[
    "path",
    "node",
    "line",
    "col",
    "end_line",
    "end_col",
    "construct",
    "withholds_kind",
    "extent",
    "withholds_path",
    "withholds_scope",
    "origin_scope",
    "withholds_name",
    "withholds_fact",
    "withholds_field",
    "cap",
    "met_by_kind",
    "met_by",
    "gap_reason",
    "index",
    "language",
];
const INDEX_OPERAND: &str = "index";

/// The language word of every fact this maker writes.
const LANGUAGE: &str = "python";

/// Row 1's closed list, the kinds rows 1 to 5 and 24 each withhold, in the gap table's order (S03, S04, S05, S07,
/// S09 to S20, S22, S26), the conditional expression's kind directly after the comparison's, as it has no row of
/// that table: the kinds a file with no tree to read gives no fact of. The shape maker tests its own fourteen kinds,
/// not this list (shape.rs).
pub(crate) const WITHHELD: &[&str] = &[
    "syn.scope",
    "pysyn.scope_declaration",
    "syn.binding",
    "syn.import",
    "syn.reference",
    "syn.literal",
    "syn.definition",
    "syn.parameter",
    "syn.decorator",
    "syn.class_base",
    "syn.call",
    "syn.call_argument",
    "syn.statement",
    "syn.enclosure",
    "syn.exit",
    "pysyn.comparison",
    "pysyn.conditional_expression",
    "syn.dynamic_site",
    "syn.node",
    "pysyn.receiver_write",
    "pysyn.package_imported_unread",
];

/// A gap row: its construct, spelled under the prefix of Python's own kinds file; its extent; its reason word; the
/// kind of the fact its gaps name as their ground in `met_by`, or none where they name no ground.
struct Row {
    construct: &'static str,
    extent: &'static str,
    gap_reason: &'static str,
    ground: Option<&'static str>,
}

const ROW_1: Row =
    Row { construct: "pysyn.file_not_decoded", extent: "file", gap_reason: "unread", ground: Some(OUTCOME_KIND) };
const ROW_2: Row = Row {
    construct: "pysyn.file_parse_failed",
    extent: "file",
    gap_reason: "parse_failed",
    ground: Some(OUTCOME_KIND),
};
const ROW_3: Row = Row {
    construct: "pysyn.file_symbol_table_refused",
    extent: "file",
    gap_reason: "parse_failed",
    ground: Some(OUTCOME_KIND),
};
const ROW_4: Row = Row {
    construct: "pysyn.file_code_refused",
    extent: "file",
    gap_reason: "parse_failed",
    ground: Some(OUTCOME_KIND),
};
const ROW_5: Row =
    Row { construct: "pysyn.file_not_read", extent: "file", gap_reason: "bound_exhausted", ground: Some(OUTCOME_KIND) };
const ROW_24: Row =
    Row { construct: "pysyn.file_path_form", extent: "input", gap_reason: "unsupported", ground: Some(OUTCOME_KIND) };

/// THE WALK's ROW: what the snapshot tool's walk left out of the input, read from the one fact of the walk's maker
/// (trunk/walk_left_out.rs) among the facts made before this maker, its ground that fact. Of the input's extent,
/// as row 24's, and written once for the input, never for a file.
const ROW_WALK: Row =
    Row { construct: "pysyn.walk_left_out", extent: "input", gap_reason: "unread", ground: Some(WALK_KIND) };

/// THE WALK's ROW WHERE THE WALK IS NOT TOLD: the same construct, extent and reason, written where the walk's maker
/// wrote no fact and its one gap instead; no ground (see the head text).
const ROW_WALK_NOT_TOLD: Row =
    Row { construct: "pysyn.walk_left_out", extent: "input", gap_reason: "unread", ground: None };

/// The rows, each once: the closed list the rule for a gap of the input's extent reads an extent by.
const ROWS: &[&Row] = &[&ROW_1, &ROW_2, &ROW_3, &ROW_4, &ROW_5, &ROW_24, &ROW_WALK, &ROW_WALK_NOT_TOLD];

/// The gap of roots that read no source file: its construct, its field, and its reason by the member's state (absent;
/// present, whatever its value). It is no row: it has no outcome word, two reasons and no ground.
const ROOTS_READ_NO_SOURCE_FILE: &str = "pysyn.roots_read_no_source_file";
const ROOTS_FIELD: &str = "/app_roots";
const ROOTS_ABSENT: &str = "missing_input";
const ROOTS_PRESENT: &str = "unread";

/// The suffix of a source path, as the module-name maker reads a source (modules.rs).
const SOURCE_SUFFIX: &str = ".py";

/// The walk's kind, its four counts in the kind's declared order, and the counts of them that stand for something
/// a reader of the input would have read, in that order: a symbolic link (a linked file or folder, nothing beneath
/// it met), a regular file under a `__pycache__` folder (a `.py` file among them) and an entry that is no regular
/// file, folder or link. The fourth, a folder with no listed file at any depth beneath it, is not one: by the
/// tool's own text every entry such a folder holds is a folder or is counted by one of the first three (one entry
/// is counted in one count), so it stands for nothing unread beside them.
const WALK_KIND: &str = "trunk.walk_left_out";
const WALK_OPERANDS: &[&str] = &["symlinks", "under_pycache", "not_regular", "folders_with_no_listed_file"];
const WALK_INPUT_SIDE: &[&str] = &["symlinks", "under_pycache", "not_regular"];

/// The construct of the walk's maker's one gap, written in place of its fact where the counts are not told.
const WALK_NOT_TOLD: &str = "trunk.walk_left_out_not_told";

/// The place the walk's gaps name in `withholds_field`: the snapshot's top-level member and, after a dot, the first
/// count of the input side, in that order, that is not 0; where the walk is not told, the member alone.
const WALK_MEMBER: &str = "walk_left_out";

/// The row an outcome word grounds: none for the passing word; a stop for a word this code does not know. Rows 2 to
/// 4 are a stage's refusal of the file alone. Every limit word, of the caps, of a stage (the parse, symbol-table and
/// code stages' recursion and memory limits, and the code stage's time bound) and of the node form, grounds row 5,
/// a file not read, whose reason is that a bound was exhausted: a limit says nothing of the file, and a gap that
/// said the parse failed would say of the customer's file a thing no stage found.
fn row_of(word: &str) -> Result<Option<&'static Row>, Stop> {
    Ok(Some(match word {
        "accepted" => return Ok(None),
        "not_utf8" | "byte_order_mark" | "encoding_declared" => &ROW_1,
        "syntax_error" | "value_error" => &ROW_2,
        "symbol_table_refused" => &ROW_3,
        "code_refused" => &ROW_4,
        "over_size_cap"
        | "not_read_input_cap"
        | "parse_recursion_limit"
        | "parse_memory_limit"
        | "symbol_table_recursion_limit"
        | "symbol_table_memory_limit"
        | "code_recursion_limit"
        | "code_memory_limit"
        | "code_time_limit"
        | "node_form_constant_limit"
        | "node_form_depth_limit" => &ROW_5,
        "path_form" => &ROW_24,
        _ => return Err(Stop),
    }))
}

/// The checked list's declaration of a kind's operands by name, or a stop where it does not hold the kind with
/// exactly these operands in this order.
fn known<'k>(kinds: &'k KindList, kind: &str, operands: &[&str]) -> Result<&'k crate::eval::kinds::KindDecl, Stop> {
    let decl = kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == kind).ok_or(Stop)?;
    let names: Vec<&str> = decl.operands.iter().map(|o| o.name.as_str()).collect();
    if names == operands { Ok(decl) } else { Err(Stop) }
}

/// The maker's step.
pub fn make(given: &Handed) -> Returned {
    let files = match given.input {
        Input::Py(p) => &p.files,
        _ => return Err(Stop),
    };
    let outcome_decl = known(given.kinds, OUTCOME_KIND, OUTCOME_OPERANDS)?;
    known(given.kinds, GAP_KIND, GAP_OPERANDS)?;
    for k in WITHHELD {
        if !given.kinds.files.iter().flat_map(|f| f.kinds.iter()).any(|d| d.id == *k) {
            return Err(Stop);
        }
    }
    // the list's outcome words, each one this code knows
    let words: &[String] = outcome_decl.operands[3].words.as_deref().ok_or(Stop)?;
    for w in words {
        row_of(w)?;
    }
    let mut made = Vec::new();
    for f in files {
        if !words.iter().any(|w| *w == f.word) {
            return Err(Stop);
        }
        made.push(file_outcome(f));
        if let Some(row) = row_of(&f.word)? {
            let met_by = outcome_ref(given.kinds, f)?;
            for k in WITHHELD {
                made.push(gap(Some(f), row, k, &met_by, None));
            }
        }
    }
    // roots that read no source file, after every file's facts; not where a row of the input's extent stands
    let row_of_input = files.iter().any(|f| matches!(row_of(&f.word), Ok(Some(r)) if r.extent == "input"));
    let mut roots_written = false;
    if !row_of_input && let Some(reason) = roots_read_no_source(given)? {
        roots_written = true;
        for k in WITHHELD {
            made.push(roots_gap(k, reason));
        }
    }
    // then the walk's row, once for the input, after every file's facts and the roots' gap: where a gap of a row of
    // the input's extent (row 24's) or the roots' gap already stands, it withholds these same kinds for every file,
    // and they are not written twice
    if !row_of_input && !roots_written && let Some((row, field)) = walk_left_out(given.kinds, given.made)? {
        let met_by = match row.ground {
            Some(_) => Value::Str(step::fact_id(given.kinds, WALK_KIND, &[])?),
            None => Value::Null,
        };
        for k in WITHHELD {
            made.push(gap(None, row, k, &met_by, Some(&field)));
        }
    }
    Ok(made)
}

/// The walk's row to write and the place it names: the told row, where the walk's maker's one fact stands known among
/// the facts made and a count of its input side is not 0; the row not told, the member's place alone, where no fact
/// of the kind stands and the walk's maker's one gap stands in its place; none where that fact stands with those
/// counts all 0. A stop where not exactly one of that fact and that gap stands, or the fact is not known, or not of
/// the kind's four integers as the checked list declares them, or the gap withholds another kind, or where the list
/// does not declare the walk's row's construct over every kind it withholds: each a fault of ours.
fn walk_left_out(kinds: &KindList, handed: &[Made]) -> Result<Option<(&'static Row, String)>, Stop> {
    let facts: Vec<&Made> = handed.iter().filter(|m| m.kind == WALK_KIND).collect();
    let at = |name: &str| GAP_OPERANDS.iter().filter(|o| **o != INDEX_OPERAND).position(|o| *o == name);
    let (construct_at, kind_at) = (at("construct").ok_or(Stop)?, at("withholds_kind").ok_or(Stop)?);
    let gaps: Vec<&Made> = handed
        .iter()
        .filter(|m| m.kind == GAP_KIND && m.values.get(construct_at).and_then(Value::as_str) == Some(WALK_NOT_TOLD))
        .collect();
    let (row, field) = match (facts.as_slice(), gaps.as_slice()) {
        ([f], []) if f.status == Status::Known && f.values.len() == WALK_OPERANDS.len() => {
            known(kinds, WALK_KIND, WALK_OPERANDS)?;
            let mut first = None;
            for (name, v) in WALK_OPERANDS.iter().zip(&f.values) {
                let Value::Int(t) = v else { return Err(Stop) };
                if first.is_none() && t != "0" && WALK_INPUT_SIDE.contains(name) {
                    first = Some(*name);
                }
            }
            let Some(name) = first else { return Ok(None) };
            (&ROW_WALK, format!("{WALK_MEMBER}.{name}"))
        }
        ([], [g]) if g.values.get(kind_at).and_then(Value::as_str) == Some(WALK_KIND) => {
            (&ROW_WALK_NOT_TOLD, WALK_MEMBER.to_string())
        }
        _ => return Err(Stop),
    };
    let construct =
        kinds.files.iter().flat_map(|f| f.constructs.iter()).find(|c| c.id == ROW_WALK.construct).ok_or(Stop)?;
    if !matches!(&construct.kinds, ConstructKinds::List(ks) if WITHHELD.iter().all(|w| ks.iter().any(|k| k == w))) {
        return Err(Stop);
    }
    Ok(Some((row, field)))
}

/// The reason of the roots' gap where no handed source path stands under a declared root, by the module-name maker's
/// own reading of the roots and its own test of a root; none where one does.
fn roots_read_no_source(given: &Handed) -> Result<Option<&'static str>, Stop> {
    let Input::Py(p) = given.input else { return Err(Stop) };
    let (paths, roots) = super::modules::listed_and_roots(given)?;
    if paths.iter().any(|q| q.ends_with(SOURCE_SUFFIX) && super::modules::root_of(q, &roots).is_some()) {
        return Ok(None);
    }
    Ok(Some(if p.loaded.decl.get("app_roots").is_some() { ROOTS_PRESENT } else { ROOTS_ABSENT }))
}

/// One gap of roots that read no source file for one withheld kind, its values in the gap kind's declared order,
/// `index` left out: of the input's extent, naming no file (its place null), its field the member's place, no ground.
fn roots_gap(withheld: &str, reason: &str) -> Made {
    let values: Vec<Value> = GAP_OPERANDS
        .iter()
        .filter(|o| **o != INDEX_OPERAND)
        .map(|o| match *o {
            "construct" => Value::Str(ROOTS_READ_NO_SOURCE_FILE.to_string()),
            "withholds_kind" => Value::Str(withheld.to_string()),
            "extent" => Value::Str("input".to_string()),
            "withholds_field" => Value::Str(ROOTS_FIELD.to_string()),
            "gap_reason" => Value::Str(reason.to_string()),
            "language" => Value::Str(LANGUAGE.to_string()),
            _ => Value::Null,
        })
        .collect();
    Made { kind: GAP_KIND.to_string(), status: Status::Known, values }
}

/// An integer value.
fn int(n: impl ToString) -> Value {
    Value::Int(n.to_string())
}

/// A text value, or null.
fn text_or_null(s: Option<&str>) -> Value {
    s.map_or(Value::Null, |t| Value::Str(t.to_string()))
}

/// The file's one syn.file_outcome fact, its values in the kind's declared order.
fn file_outcome(f: &PyFile) -> Made {
    Made {
        kind: OUTCOME_KIND.to_string(),
        status: Status::Known,
        values: vec![
            text_or_null(f.path.as_deref()),
            int(f.path_byte_count),
            Value::Str(f.path_sha256.clone()),
            Value::Str(f.word.clone()),
            f.line.map_or(Value::Null, int),
            f.col.map_or(Value::Null, int),
            int(f.warnings),
            Value::Str(LANGUAGE.to_string()),
        ],
    }
}

/// The reference to the file's syn.file_outcome fact: the id the driver gives it, over its two identity operands.
fn outcome_ref(kinds: &KindList, f: &PyFile) -> Result<Value, Stop> {
    let id = step::fact_id(kinds, OUTCOME_KIND, &[int(f.path_byte_count), Value::Str(f.path_sha256.clone())])?;
    Ok(Value::Str(id))
}

/// One gap of a row for one withheld kind, its values in the gap kind's declared order, `index` left out. At extent
/// file its place is the file's own: its path, the root node 0, at line 1 column 0 to line 1 column 0. At extent input
/// it names no file: its path, node and the four place integers are null together. The walk's row has no file
/// (`f` none) and names its place in `withholds_field`; every other row's field is null.
fn gap(f: Option<&PyFile>, row: &Row, withheld: &str, met_by: &Value, field: Option<&str>) -> Made {
    let at_file = row.extent == "file";
    let place = |v: Value| if at_file { v } else { Value::Null };
    let path = || text_or_null(f.and_then(|f| f.path.as_deref()));
    let values: Vec<Value> = GAP_OPERANDS
        .iter()
        .filter(|o| **o != INDEX_OPERAND)
        .map(|o| match *o {
            "path" => place(path()),
            "node" => place(int(0)),
            "line" | "end_line" => place(int(1)),
            "col" | "end_col" => place(int(0)),
            "construct" => Value::Str(row.construct.to_string()),
            "withholds_kind" => Value::Str(withheld.to_string()),
            "extent" => Value::Str(row.extent.to_string()),
            "withholds_path" => place(path()),
            "withholds_field" => text_or_null(field),
            "met_by_kind" => text_or_null(row.ground),
            "met_by" => met_by.clone(),
            "gap_reason" => Value::Str(row.gap_reason.to_string()),
            "language" => Value::Str(LANGUAGE.to_string()),
            _ => Value::Null,
        })
        .collect();
    Made { kind: GAP_KIND.to_string(), status: Status::Known, values }
}

/// Whether a gap, read by its operands' names, is one this maker wrote under a row whose extent is the input's (its
/// construct, extent and reason a row's of that extent, its ground the kind that row names, or none where it names
/// none) or for roots that read no source file (its construct that gap's, its extent the input's, its reason one of
/// that gap's two, no ground), its withheld kind, in either arm, one of row 1's list. The one test of the rule for a
/// gap of the input's extent.
fn of_input_extent<'v>(get: impl Fn(&str) -> Option<&'v str>) -> bool {
    let of_row = ROWS.iter().any(|r| {
        r.extent == "input"
            && get("construct") == Some(r.construct)
            && get("extent") == Some(r.extent)
            && get("gap_reason") == Some(r.gap_reason)
            && get("met_by_kind") == r.ground
    });
    let of_roots = get("construct") == Some(ROOTS_READ_NO_SOURCE_FILE)
        && get("extent") == Some("input")
        && get("gap_reason").is_some_and(|r| r == ROOTS_ABSENT || r == ROOTS_PRESENT)
        && get("met_by_kind").is_none()
        && get("met_by").is_none();
    (of_row || of_roots) && get("withholds_kind").is_some_and(|k| WITHHELD.contains(&k))
}

/// The first gap among the facts made that this maker wrote under a row whose extent is the input's, where one
/// stands: the file's whose outcome comes first in the input's list, since this maker runs first and writes its
/// files in that order, and the roots' gap after every file's, and the walk's row's after the roots'. Under it no
/// maker writes a fact of a kind of `WITHHELD`, and each maker of a kind derived from one writes the one gap of its
/// kind that names this gap's ground where that is a file's outcome fact, else no ground (links.rs,
/// `input_derived`). A gap kind the list does not declare holds no such gap.
pub(super) fn input_gap<'m>(kinds: &KindList, made: &'m [Made]) -> Option<&'m Made> {
    let decl = kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == GAP_KIND)?;
    let names: Vec<&str> = decl.operands.iter().map(|o| o.name.as_str()).filter(|n| *n != INDEX_OPERAND).collect();
    made.iter().find(|m| {
        m.kind == GAP_KIND
            && of_input_extent(|n| {
                names.iter().position(|x| *x == n).and_then(|i| m.values.get(i)).and_then(Value::as_str)
            })
    })
}
