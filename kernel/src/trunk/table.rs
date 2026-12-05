//! The load of the table of what is built (BUILT-MAKERS.json beside this file): for each kind, whether a maker of it
//! is built and, where it is, which. The table is handed in as bytes at run time; the compiler never reads it. The load
//! checks the document's own form first, then each line in the file's order, then the rule sets handed beside it: every
//! kind a rule set reads, by the one function that says which (`kinds_read`, which the driver asks too), has a line,
//! but a kind the evaluator writes and the kind that carries a construct operand. The kinds a rule set reads are each
//! row's input kind and each kind it binds, and, followed through, the kind each lookup of such a kind's declaration
//! looks into and the kind its `empty` member names. Each refusal is one line beginning `table: `. Lines and rows count
//! from 0 in their file's order.

use crate::eval::kinds::{self, KindList, Writer};
use crate::eval::lookup::Empty;
use crate::eval::pattern::Pattern;
use crate::eval::rows::Row;
use crate::json::{self, Value};

/// The table's schema word.
pub const SCHEMA: &str = "assure-core.trunk.built-makers/v1";

/// The document's keys, all required, no other taken.
const DOCUMENT_KEYS: [&str; 3] = ["schema", "note", "lines"];

/// The two states of a line.
const BUILT: &str = "built";
const NOT_BUILT: &str = "not_built";

/// Who makes a built line's kind: a module relative to kernel/src, or an entry word.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Maker {
    Module(String),
    Entry(String),
}

/// One line of the table, as read.
#[derive(Clone, Debug)]
pub struct Line {
    pub kind: String,
    /// Where the line is built, its maker; none where it is not built.
    pub maker: Option<Maker>,
}

/// A table that passed its load, its lines in the file's order.
#[derive(Clone, Debug)]
pub struct Table {
    pub lines: Vec<Line>,
}

impl Table {
    /// The line of a kind, where it has one.
    pub fn line(&self, kind: &str) -> Option<&Line> {
        self.lines.iter().find(|l| l.kind == kind)
    }
}

/// Whether a kind carries a construct operand: an operand with the two construct operand keys.
pub fn carries_construct(k: &kinds::KindDecl) -> bool {
    k.operands.iter().any(|o| o.construct_kind_operand.is_some() && o.construct_extent_operand.is_some())
}

/// A word: a lowercase letter, then lowercase letters, digits and the underscore (`underscore`) or the hyphen (not
/// `underscore`).
fn word(s: &str, underscore: bool) -> bool {
    let mut cs = s.chars();
    match cs.next() {
        Some(c) if c.is_ascii_lowercase() => {}
        _ => return false,
    }
    cs.all(|c| c.is_ascii_lowercase() || c.is_ascii_digit() || if underscore { c == '_' } else { c == '-' })
}

/// A module relative to kernel/src: words with the underscore joined by `/`, the last ending `.rs`.
fn module_form(s: &str) -> bool {
    let parts: Vec<&str> = s.split('/').collect();
    match parts.split_last() {
        Some((last, before)) => {
            before.iter().all(|p| word(p, true)) && last.strip_suffix(".rs").is_some_and(|stem| word(stem, true))
        }
        None => false,
    }
}

fn place(n: usize, kind: &str) -> String {
    format!("table: line {n} ({kind})")
}

/// A line read in the form's own terms, its state as written.
struct Read {
    kind: String,
    state: Value,
    maker: Option<Maker>,
}

/// The form's own checks of one line: its keys alone, its kind's form, its maker's shape and pattern.
fn read_line(n: usize, v: &Value, kind_form: &Pattern) -> Result<Read, String> {
    let shape = || format!("table: line {n}: not an object of the keys kind and state and at most maker");
    let m = match v {
        Value::Obj(m) => m,
        _ => return Err(shape()),
    };
    let known = m.iter().all(|(k, _)| k == "kind" || k == "state" || k == "maker");
    let state = match json::get(m, "state") {
        Some(s) if known && json::get(m, "kind").is_some() => s.clone(),
        _ => return Err(shape()),
    };
    let kind = match json::get(m, "kind") {
        Some(Value::Str(s)) if kind_form.matches(s) => s.clone(),
        _ => return Err(format!("table: line {n}: kind is not of the kind id's form")),
    };
    let maker = match json::get(m, "maker") {
        None => None,
        Some(Value::Obj(mm)) if mm.len() == 1 => match mm.first() {
            Some((k, Value::Str(s))) if k == "module" => {
                if !module_form(s) {
                    return Err(format!("{}: maker's module is not of its pattern", place(n, &kind)));
                }
                Some(Maker::Module(s.clone()))
            }
            Some((k, Value::Str(s))) if k == "entry" => {
                if !word(s, false) {
                    return Err(format!("{}: maker's entry is not of its pattern", place(n, &kind)));
                }
                Some(Maker::Entry(s.clone()))
            }
            Some((k, _)) if k == "module" => {
                return Err(format!("{}: maker's module is not of its pattern", place(n, &kind)));
            }
            Some((k, _)) if k == "entry" => {
                return Err(format!("{}: maker's entry is not of its pattern", place(n, &kind)));
            }
            _ => return Err(format!("{}: maker is not an object of exactly one of the keys module, entry", place(n, &kind))),
        },
        Some(_) => return Err(format!("{}: maker is not an object of exactly one of the keys module, entry", place(n, &kind))),
    };
    Ok(Read { kind, state, maker })
}

/// The table's bytes, loaded against the checked vocabulary list and the rows of the handed rule sets (each rule set's
/// rows in its file's order, the rule sets in the order handed).
pub fn load(bytes: &[u8], kinds: &KindList, rule_sets: &[Vec<&Row>]) -> Result<Table, String> {
    let whole = || "table: the document is not one object of exactly the keys schema, note, lines".to_string();
    // the form's own: the document, then every line
    let doc = json::parse_unique(bytes)
        .map_err(|x| format!("table: the document is not one JSON document: {}", x.reason()))?;
    let m = match &doc {
        Value::Obj(m) => m,
        _ => return Err(whole()),
    };
    if m.len() != DOCUMENT_KEYS.len() || !DOCUMENT_KEYS.iter().all(|k| json::get(m, k).is_some()) {
        return Err(whole());
    }
    match json::get(m, "schema") {
        Some(Value::Str(s)) if s == SCHEMA => {}
        _ => return Err(format!("table: schema is not {SCHEMA}")),
    }
    match json::get(m, "note") {
        Some(Value::Str(_)) => {}
        _ => return Err("table: note is not a text".to_string()),
    }
    let items = match json::get(m, "lines") {
        Some(Value::Arr(a)) => a,
        _ => return Err("table: lines is not a list".to_string()),
    };
    let kind_form = Pattern::compile(kinds::KIND);
    let mut read: Vec<Read> = Vec::new();
    for (n, v) in items.iter().enumerate() {
        read.push(read_line(n, v, &kind_form)?);
    }
    // each line in the file's order
    let mut lines: Vec<Line> = Vec::new();
    for (n, r) in read.into_iter().enumerate() {
        let at = place(n, &r.kind);
        let built = match &r.state {
            Value::Str(s) if s == BUILT => true,
            Value::Str(s) if s == NOT_BUILT => false,
            _ => return Err(format!("{at}: state is neither built nor not_built")),
        };
        if built && r.maker.is_none() {
            return Err(format!("{at}: a built line with no maker"));
        }
        if !built && r.maker.is_some() {
            return Err(format!("{at}: a not-built line with a maker"));
        }
        if let Some(m) = lines.iter().position(|l| l.kind == r.kind) {
            return Err(format!("{at}: the kind stands also in line {m}"));
        }
        let decl = kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == r.kind);
        let decl = match decl {
            Some(d) => d,
            None => return Err(format!("{at}: the kind is declared by no handed file")),
        };
        if decl.writer == Writer::Evaluator {
            return Err(format!("{at}: the kind's declared writer is the evaluator"));
        }
        if carries_construct(decl) {
            return Err(format!("{at}: the kind carries a construct operand"));
        }
        if lines.last().is_some_and(|l| l.kind.as_bytes() >= r.kind.as_bytes()) {
            return Err(format!("{at}: the lines are not in the order of their kinds' ids"));
        }
        lines.push(Line { kind: r.kind, maker: r.maker });
    }
    let table = Table { lines };
    // the rule sets: each kind a rule set reads (`kinds_read`) has a line, but a kind the evaluator writes and the kind
    // that carries a construct operand. First, over every rule set in the order handed, the kinds a row reads itself,
    // each row's input kind and then its bindings' kinds, rows in their file's order, by today's line; only then the
    // kinds found only through a lookup or an `empty` member, by the walk's own two lines.
    let read: Vec<Vec<KindRead>> = rule_sets.iter().map(|rows| kinds_read(kinds, rows)).collect();
    for k in read.iter().flatten().filter(|k| k.asker.is_none()) {
        if table.line(&k.kind).is_some() || left_out(kinds, &k.kind) {
            continue;
        }
        return Err(format!(
            "table: the rule sets: row {} ({}), column {}: kind {} has no line of the table",
            k.row.position,
            k.row.rule_id,
            k.column.word(),
            k.kind
        ));
    }
    for k in read.iter().flatten() {
        let asker = match &k.asker {
            Some(a) => a,
            None => continue,
        };
        if table.line(&k.kind).is_some() || left_out(kinds, &k.kind) {
            continue;
        }
        let (row, id, kind) = (k.row.position, &k.row.rule_id, &k.kind);
        return Err(match k.column {
            Column::Empty => format!(
                "table: the rule sets: row {row} ({id}), column empty: kind {kind}, named by the empty member of \
                 {asker}, has no line of the table"
            ),
            _ => format!(
                "table: the rule sets: row {row} ({id}), column lookup: kind {kind}, looked into from {asker}, has \
                 no line of the table"
            ),
        });
    }
    Ok(table)
}

/// A kind the check of the rule sets leaves out: its declared writer is the evaluator, or it carries a construct
/// operand. Only a kind a row reads itself can be such a kind: among the kinds `kinds_read` finds through a lookup or
/// an `empty` member neither stands, since the vocabulary list's own check, run before any table is read, refuses a
/// lookup into a kind the evaluator writes and a lookup into the gap kind (kernel/src/eval/lookup.rs `check_list`,
/// the ways `IntoEmitted` and `IntoGapKind`), and an `empty` member that names a kind not written by a fact-maker or
/// the gap kind (`check_empty`, the way `EmptyKindNotListedMaker`); and it refuses a lookup on, or an `empty` member
/// of, a kind the evaluator writes or the gap kind, so the walk never goes on from either.
fn left_out(kinds: &KindList, k: &str) -> bool {
    kinds
        .files
        .iter()
        .flat_map(|f| f.kinds.iter())
        .find(|d| d.id == k)
        .is_some_and(|d| d.writer == Writer::Evaluator || carries_construct(d))
}

/// The column by which a rule set reads a kind: a row's input kind, a kind a row binds, a kind a lookup looks into, or
/// a kind an `empty` member names.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Column {
    InputKind,
    Bindings,
    Lookup,
    Empty,
}

impl Column {
    /// The column's word in a refusal.
    pub fn word(self) -> &'static str {
        match self {
            Column::InputKind => "input_kind",
            Column::Bindings => "bindings",
            Column::Lookup => "lookup",
            Column::Empty => "empty",
        }
    }
}

/// One kind a rule set reads, with where it was found: the row (for a kind a row reads itself, the first row in the
/// file's order that reads it; for a kind found through the walk, the row the walk was in when it first reached it),
/// the column, and, for a kind found only through a lookup or an `empty` member, the kind that asks: the kind whose own
/// declaration named it at that step (the last link of the chain, not the fewest steps from any row).
#[derive(Clone)]
pub struct KindRead<'r> {
    pub kind: String,
    pub column: Column,
    pub row: &'r Row,
    pub asker: Option<String>,
}

/// THE KINDS A RULE SET READS, its rows in their file's order, each kind once: the one list the table's load and the
/// driver both ask (for its withheld kinds and for its stop for a kind that is read and built with no handed step of
/// its module), and no second list stands. First the kinds a row reads itself, as the rows are read: each row's input
/// kind, then the kind of each of its bindings in order, each kind where first met (asker none). Then the kinds found
/// ONLY through a lookup or an `empty` member, by one walk: the rows in their file's order; in a row its input kind,
/// then its bindings' kinds in order; from a kind, by its declaration in the handed kinds files, the kind each of its
/// lookups looks into in the declaration's order and then the kind its `empty` member names where it names one; and
/// from each kind so reached the same, before the walk goes on to the next lookup, the next binding or the next row.
/// Each kind is walked from once; a kind is found where the walk first reaches it, and a kind a row reads itself is
/// walked through but not found again. A kind of no handed declaration has nothing to walk.
pub fn kinds_read<'r>(kinds: &KindList, rows: &[&'r Row]) -> Vec<KindRead<'r>> {
    let mut out: Vec<KindRead<'r>> = Vec::new();
    for row in rows {
        let named = row
            .input_kind
            .iter()
            .map(|k| (Column::InputKind, k))
            .chain(row.bindings.iter().map(|b| (Column::Bindings, &b.fact_kind)));
        for (column, k) in named {
            if !out.iter().any(|r| &r.kind == k) {
                out.push(KindRead { kind: k.clone(), column, row, asker: None });
            }
        }
    }
    let mut walked: Vec<String> = Vec::new();
    for row in rows {
        let starts = row.input_kind.iter().chain(row.bindings.iter().map(|b| &b.fact_kind));
        for k in starts {
            walk(kinds, row, k, &mut walked, &mut out);
        }
    }
    out
}

/// One step of the walk of `kinds_read`, from the kind `from` in the row `row`: where `from` is not yet walked from,
/// each kind its declaration names, its lookups in order and then its `empty` member's kind, found where it is not yet
/// in the list and walked from in its turn, before the next.
fn walk<'r>(kinds: &KindList, row: &'r Row, from: &str, walked: &mut Vec<String>, out: &mut Vec<KindRead<'r>>) {
    if walked.iter().any(|w| w == from) {
        return;
    }
    walked.push(from.to_string());
    let decl = match kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|d| d.id == from) {
        Some(d) => d,
        None => return,
    };
    let named = decl.lookups.iter().map(|m| (Column::Lookup, &m.in_kind)).chain(match &decl.empty {
        Some(Empty::At { kind, .. }) => Some((Column::Empty, kind)),
        _ => None,
    });
    for (column, k) in named {
        if !out.iter().any(|r| &r.kind == k) {
            out.push(KindRead { kind: k.clone(), column, row, asker: Some(from.to_string()) });
        }
        walk(kinds, row, k, walked, out);
    }
}

/// Whether a kind is one of the kinds the handed rule sets read, by `kinds_read` of each.
pub fn is_read(read: &[Vec<KindRead>], kind: &str) -> bool {
    read.iter().flatten().any(|r| r.kind == kind)
}
