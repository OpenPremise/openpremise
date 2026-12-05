//! The row reader: a profile's rule-table rows, read and validated against kernel/vocab/ROW-SCHEMA.json before
//! anything else runs. The profile is one JSON document (UTF-8, no float, no object with a repeated key): a list of
//! rows, each an object holding every ROW-SCHEMA.json column in the file's order and no other key (the schema's note:
//! keys in this order, not sorted). Each column's constraint is applied as the schema writes it (vocab.rs reads it):
//! the anchored pattern, enum, range, ref into the other vocabulary files' ids, items, fields, min_items, nullable,
//! required_when, unique_within, and `parameters` keyed exactly by the row's operation's OPERATORS.json input names.
//! Then the checks of Assure.Vocab.Row.valid (grammar/Vocab.lean:217-229) that do not place the row in a stratum, in
//! its order; its placement checks are the scheduler's (schedule.rs). The first invalid row, at its first failing
//! column in column order, refuses the whole load: nothing is scheduled or evaluated.

use std::cmp::Ordering;
use std::collections::BTreeSet;

use super::vocab::{Check, Kind, Spec, Unique, Vocab, When, ASKS_QUESTION, QUESTION_OTHER};
use super::Refusal;
use crate::json::{self, Value};

/// One `bindings` item: an identity join on a typed key.
#[derive(Clone)] pub struct Binding {
    pub name: String,
    pub fact_kind: String,
    pub key: String,
}

/// A valid row: the columns the scheduler reads, typed, and every column as read (for the evaluator). Integers stay
/// the exact decimal text json.rs keeps; `cap` is carried as written, never recomputed.
#[derive(Clone)] pub struct Row {
    /// The row's 0-based place in the profile document.
    pub position: usize,
    pub rule_id: String,
    pub profile: String,
    pub phase: String,
    /// The phase's STRATA.json rank (S-5; rank 1 runs first).
    pub rank: usize,
    pub priority: String,
    pub source_order: String,
    pub input_kind: Vec<String>,
    pub bindings: Vec<Binding>,
    pub operation: String,
    pub domain: Option<String>,
    pub cap: Option<String>,
    pub coverage_required: bool,
    pub question: String,
    pub emit: String,
    pub columns: Vec<(String, Value)>,
}

/// The order of two signed decimal integers as json.rs keeps them (no leading zero; "-0" read as "0").
pub fn int_cmp(a: &str, b: &str) -> Ordering {
    fn magnitude(x: &str, y: &str) -> Ordering {
        x.len().cmp(&y.len()).then_with(|| x.cmp(y))
    }
    match (a.strip_prefix('-'), b.strip_prefix('-')) {
        (None, Some(_)) => Ordering::Greater,
        (Some(_), None) => Ordering::Less,
        (None, None) => magnitude(a, b),
        (Some(ma), Some(mb)) => magnitude(mb, ma),
    }
}

/// Equality of two JSON scalars (an enum's values are scalars).
fn same(a: &Value, b: &Value) -> bool {
    match (a, b) {
        (Value::Null, Value::Null) => true,
        (Value::Bool(x), Value::Bool(y)) => x == y,
        (Value::Int(x), Value::Int(y)) => x == y,
        (Value::Str(x), Value::Str(y)) => x == y,
        _ => false,
    }
}

fn not_kind(kind: Kind, what: &str) -> Result<(), String> {
    Err(format!("is not {} ({what} reads {}s)", kind.name(), kind.name().trim_start_matches("an ").trim_start_matches("a ")))
}

/// Why `v` fails `spec`, or Ok. `inputs` is the row's operation's OPERATORS.json input names, when it has one.
fn check(spec: &Spec, v: &Value, inputs: Option<&[String]>) -> Result<(), String> {
    for c in &spec.checks {
        match c {
            Check::Pattern(src, p) => match v {
                Value::Str(s) if p.matches(s) => {}
                Value::Str(_) => return Err(format!("does not match the pattern {src}")),
                _ => return not_kind(Kind::Str, "a pattern"),
            },
            Check::Enum(values) => {
                if !values.iter().any(|x| same(x, v)) {
                    return Err("is not one of the enum's values".to_string());
                }
            }
            Check::Min(n) => match v {
                Value::Int(x) if int_cmp(x, n) != Ordering::Less => {}
                Value::Int(_) => return Err(format!("is below the range's min {n}")),
                _ => return not_kind(Kind::Int, "a range"),
            },
            Check::Max(n) => match v {
                Value::Int(x) if int_cmp(x, n) != Ordering::Greater => {}
                Value::Int(_) => return Err(format!("is above the range's max {n}")),
                _ => return not_kind(Kind::Int, "a range"),
            },
            Check::Ref(name, ids) => match v {
                Value::Str(s) if ids.iter().any(|id| id == s) => {}
                Value::Str(_) => return Err(format!("is not one of the {name} ids")),
                _ => return not_kind(Kind::Str, "a ref"),
            },
            Check::Items(item) => match v {
                Value::Arr(a) => {
                    for (i, x) in a.iter().enumerate() {
                        check(item, x, inputs).map_err(|w| format!("item {i} {w}"))?;
                    }
                }
                _ => return not_kind(Kind::List, "items"),
            },
            Check::MinItems(n) => match v {
                Value::Arr(a) if a.len() >= *n => {}
                Value::Arr(_) => return Err(format!("has fewer than {n} items")),
                _ => return not_kind(Kind::List, "min_items"),
            },
            Check::Fields(fields) => match v {
                Value::Obj(m) => {
                    for (k, _) in m {
                        if !fields.iter().any(|(f, _)| f == k) {
                            return Err(format!("has the field {k}, which the schema does not list"));
                        }
                    }
                    for (f, s) in fields {
                        match json::get(m, f) {
                            Some(x) => check(s, x, inputs).map_err(|w| format!("field {f} {w}"))?,
                            None => return Err(format!("lacks the field {f}")),
                        }
                    }
                }
                _ => return not_kind(Kind::Object, "fields"),
            },
            Check::KeysOfOperation => match (v, inputs) {
                (Value::Obj(m), Some(names)) => {
                    for (k, _) in m {
                        if !names.iter().any(|n| n == k) {
                            return Err(format!("has the key {k}, which is not an input of the row's operation"));
                        }
                    }
                    for n in names {
                        if json::get(m, n).is_none() {
                            return Err(format!("lacks the key {n}, an input of the row's operation"));
                        }
                    }
                }
                (Value::Obj(_), None) => return Err("cannot be keyed: the row's operation is no operator".to_string()),
                _ => return not_kind(Kind::Object, "keys_ref"),
            },
            Check::Values(s) => match v {
                Value::Obj(m) => {
                    for (k, x) in m {
                        check(s, x, inputs).map_err(|w| format!("value of {k} {w}"))?;
                    }
                }
                _ => return not_kind(Kind::Object, "values"),
            },
            Check::Type(Some(kind)) => {
                if Kind::of(v) != Some(*kind) {
                    return Err(format!("is not {}", kind.name()));
                }
            }
            // "bounded": any value the reader admits (json.rs refuses a float; every value it reads is finite)
            Check::Type(None) => {}
        }
    }
    Ok(())
}

fn string(fields: &[(String, Value)], key: &str) -> String {
    match json::get(fields, key) {
        Some(Value::Str(s)) => s.clone(),
        _ => panic!("eval: column {key} was admitted without its string"),
    }
}

fn int(fields: &[(String, Value)], key: &str) -> String {
    match json::get(fields, key) {
        Some(Value::Int(n)) => n.clone(),
        _ => panic!("eval: column {key} was admitted without its integer"),
    }
}

fn nullable(fields: &[(String, Value)], key: &str) -> Option<String> {
    match json::get(fields, key) {
        Some(Value::Str(s)) | Some(Value::Int(s)) => Some(s.clone()),
        Some(Value::Null) => None,
        _ => panic!("eval: column {key} was admitted without its value"),
    }
}

fn strings(fields: &[(String, Value)], key: &str) -> Vec<String> {
    match json::get(fields, key) {
        Some(Value::Arr(a)) => a
            .iter()
            .map(|x| match x {
                Value::Str(s) => s.clone(),
                _ => panic!("eval: column {key} was admitted with an item that is not a string"),
            })
            .collect(),
        _ => panic!("eval: column {key} was admitted without its list"),
    }
}

fn bindings(fields: &[(String, Value)]) -> Vec<Binding> {
    match json::get(fields, "bindings") {
        Some(Value::Arr(a)) => a
            .iter()
            .map(|x| {
                let field = |k: &str| match x.get(k) {
                    Some(Value::Str(s)) => s.clone(),
                    _ => panic!("eval: a binding was admitted without its {k}"),
                };
                Binding { name: field("name"), fact_kind: field("fact_kind"), key: field("key") }
            })
            .collect(),
        _ => panic!("eval: column bindings was admitted without its list"),
    }
}

/// Every row of the profile, validated, in document order; or the refusal of the first invalid row.
pub fn read(vocab: &Vocab, profile: &[u8]) -> Result<Vec<Row>, Refusal> {
    let doc = json::parse_unique(profile).map_err(|e| Refusal::document(format!("the profile document: {}", e.reason())))?;
    let items = match doc {
        Value::Arr(a) => a,
        _ => return Err(Refusal::document("the profile document is not a JSON list of rows".to_string())),
    };
    let rule_id_column = match vocab.columns.iter().find(|c| c.name == "rule_id") {
        Some(c) => c,
        None => panic!("ROW-SCHEMA.json: no rule_id column"),
    };
    let mut seen: BTreeSet<(String, String)> = BTreeSet::new();
    let mut rows = Vec::with_capacity(items.len());
    for (position, item) in items.into_iter().enumerate() {
        let fields = match item {
            Value::Obj(m) => m,
            _ => return Err(Refusal::row(position, None, None, "the row is not a JSON object".to_string())),
        };
        // the row is named by its rule_id once that column is itself valid
        let rule_id = match json::get(&fields, "rule_id") {
            Some(v) => match v {
                Value::Str(s) if check(&rule_id_column.spec, v, None).is_ok() => Some(s.clone()),
                _ => None,
            },
            None => None,
        };
        let refuse = |column: &str, why: String| Refusal::row(position, rule_id.clone(), Some(column), why);

        // every column, in ROW-SCHEMA.json's order, and no other key
        for (i, col) in vocab.columns.iter().enumerate() {
            match fields.get(i) {
                Some((k, _)) if *k == col.name => {}
                Some((k, _)) if !vocab.columns.iter().any(|c| c.name == *k) => {
                    return Err(refuse(k, format!("{k} is not a ROW-SCHEMA.json column")));
                }
                _ if json::get(&fields, &col.name).is_some() => {
                    return Err(refuse(&col.name, format!("column {} is out of ROW-SCHEMA.json's column order", col.name)));
                }
                _ => return Err(refuse(&col.name, format!("column {} is missing", col.name))),
            }
        }
        if let Some((k, _)) = fields.get(vocab.columns.len()) {
            return Err(refuse(k, format!("{k} is not a ROW-SCHEMA.json column")));
        }

        // each column's constraint, in column order
        let inputs = match json::get(&fields, "operation") {
            Some(Value::Str(op)) => vocab.operator(op).map(|o| o.inputs.as_slice()),
            _ => None,
        };
        for (col, (_, v)) in vocab.columns.iter().zip(fields.iter()) {
            if matches!(v, Value::Null) {
                if !col.nullable {
                    return Err(refuse(&col.name, format!("column {} is null and is not nullable", col.name)));
                }
                let required = match &col.required_when {
                    Some(When::True(other)) => matches!(json::get(&fields, other), Some(Value::Bool(true))),
                    Some(When::Equals(other, value)) => {
                        matches!(json::get(&fields, other), Some(Value::Str(s)) if s == value)
                    }
                    None => false,
                };
                if required {
                    return Err(refuse(&col.name, format!("column {} is null where its required_when holds", col.name)));
                }
                continue;
            }
            if Kind::of(v) != Some(col.kind) {
                return Err(refuse(&col.name, format!("column {} is not {}", col.name, col.kind.name())));
            }
            check(&col.spec, v, inputs).map_err(|w| refuse(&col.name, format!("column {} {w}", col.name)))?;
            if let (Some(Unique::RowField(f)), Value::Arr(list)) = (&col.unique_within, v) {
                let mut names = BTreeSet::new();
                for x in list {
                    if let Some(Value::Str(s)) = x.get(f) {
                        if !names.insert(s.clone()) {
                            return Err(refuse(&col.name, format!("column {} holds two items with the same {f}", col.name)));
                        }
                    }
                }
            }
        }

        let operation = string(&fields, "operation");
        let op = match vocab.operator(&operation) {
            Some(o) => o,
            None => panic!("eval: column operation was admitted without an operator"),
        };
        let coverage_required = matches!(json::get(&fields, "coverage_required"), Some(Value::Bool(true)));
        let question = string(&fields, "question");
        let cap = nullable(&fields, "cap");

        // Row.valid (grammar/Vocab.lean:217-229) clause by clause, placement aside: its rule_id, profile,
        // schema_version and input_kind clauses are those columns' constraints above (pattern, enum, min_items) and
        // its last clause (a cap at least 1) is the cap column's range; the closure-stratum operator and the
        // coverage-requiring row's stratum are the scheduler's placement refusals.
        if op.coverage_required && !coverage_required {
            return Err(refuse("coverage_required", format!("operation {operation} needs coverage_required true")));
        }
        if op.cap_required && cap.is_none() {
            return Err(refuse("cap", format!("operation {operation} needs its cap")));
        }
        if !ASKS_QUESTION.contains(&operation.as_str()) && question != QUESTION_OTHER {
            return Err(refuse("question", format!("operation {operation} asks no question but {QUESTION_OTHER}")));
        }
        if question != QUESTION_OTHER && !coverage_required {
            return Err(refuse("question", format!("question {question} needs its domain's closure, so coverage_required is true")));
        }

        let profile_id = string(&fields, "profile");
        let id = string(&fields, "rule_id");
        if !seen.insert((profile_id.clone(), id.clone())) {
            return Err(refuse("rule_id", "rule_id is not unique within its profile".to_string()));
        }
        let phase = string(&fields, "phase");
        let rank = match vocab.stratum(&phase) {
            Some(s) => s.rank,
            None => panic!("eval: column phase was admitted without a stratum"),
        };
        rows.push(Row {
            position,
            rule_id: id,
            profile: profile_id,
            phase,
            rank,
            priority: int(&fields, "priority"),
            source_order: int(&fields, "source_order"),
            input_kind: strings(&fields, "input_kind"),
            bindings: bindings(&fields),
            operation,
            domain: nullable(&fields, "domain"),
            cap,
            coverage_required,
            question,
            emit: string(&fields, "emit"),
            columns: fields,
        });
    }
    Ok(rows)
}
