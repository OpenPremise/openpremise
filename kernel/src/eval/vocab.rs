//! The K0 vocabulary the row reader and the scheduler read, at build time with include_str! (the crate directory's
//! vocab/; nothing is read at run time): kernel/vocab/ROW-SCHEMA.json's columns and their constraints in machine form,
//! STRATA.json's strata in rank order, OPERATORS.json's operators with their typed inputs and flags, and STATUS.json's
//! disposition kinds. The fact-kind ids, the target of the `ref` FACT-KINDS.id, are not compiled in: they are the ids of
//! the vocabulary list the caller hands in (kinds.rs), taken as an argument. Nothing here adds a column, an operator, a stratum, a status or a
//! reason: every name is the file's. A constraint key, a column type, a `ref`, a `required_when` or a `unique_within`
//! form this reader does not know panics at load, so no constraint is ever skipped.

use super::kinds::KindList;
use super::pattern::Pattern;
use crate::json::{self, Value};

const ROW_SCHEMA: &str = include_str!(concat!(env!("CARGO_MANIFEST_DIR"), "/vocab/ROW-SCHEMA.json"));
const STRATA: &str = include_str!(concat!(env!("CARGO_MANIFEST_DIR"), "/vocab/STRATA.json"));
const OPERATORS: &str = include_str!(concat!(env!("CARGO_MANIFEST_DIR"), "/vocab/OPERATORS.json"));
const STATUS: &str = include_str!(concat!(env!("CARGO_MANIFEST_DIR"), "/vocab/STATUS.json"));

/// The disposition kind a refused load carries (STATUS.json `disposition.kinds`).
pub const REFUSED: &str = "refused";

/// The closure stratum's id (STRATA.json; Assure.Vocab.Stratum.closure, grammar/Vocab.lean:60-63).
const CLOSURE: &str = "closure";

/// The operators that take a question other than `other`: O06 AGGREGATE and O07 CHOOSE (Assure.Vocab.Op.asksQuestion,
/// grammar/Vocab.lean:175-178).
pub const ASKS_QUESTION: [&str; 2] = ["O06", "O07"];

/// The question every row that is not O06 or O07 asks, and the one question that needs no closure
/// (Assure.Vocab.Question.closureConditional, grammar/Vocab.lean:170-172).
pub const QUESTION_OTHER: &str = "other";

/// The JSON kind a value must have.
#[derive(Clone, Copy, PartialEq, Eq)]
pub enum Kind {
    Str,
    Int,
    Bool,
    List,
    Object,
}

impl Kind {
    pub fn name(self) -> &'static str {
        match self {
            Kind::Str => "a string",
            Kind::Int => "an integer",
            Kind::Bool => "a boolean",
            Kind::List => "a list",
            Kind::Object => "an object",
        }
    }

    pub fn of(v: &Value) -> Option<Kind> {
        match v {
            Value::Str(_) => Some(Kind::Str),
            Value::Int(_) => Some(Kind::Int),
            Value::Bool(_) => Some(Kind::Bool),
            Value::Arr(_) => Some(Kind::List),
            Value::Obj(_) => Some(Kind::Object),
            Value::Null => None,
        }
    }
}

/// One constraint, as ROW-SCHEMA.json writes it.
pub enum Check {
    /// `pattern`: the whole string matches.
    Pattern(String, Pattern),
    /// `enum`: one of these scalars.
    Enum(Vec<Value>),
    /// `range.min` / `range.max`: an integer at least / at most this decimal.
    Min(String),
    Max(String),
    /// `ref`: one of the named file's ids (the name, the ids).
    Ref(String, Vec<String>),
    /// `items`: a list whose every item meets the spec.
    Items(Box<Spec>),
    /// `min_items`: a list of at least this many items.
    MinItems(usize),
    /// `fields`: an object with exactly these keys, each value meeting its spec.
    Fields(Vec<(String, Spec)>),
    /// `keys_ref` "OPERATORS.inputs.name of the row's operation": an object keyed exactly by the row's operation's
    /// typed input names.
    KeysOfOperation,
    /// `values`: an object whose every value meets the spec.
    Values(Box<Spec>),
    /// `type`: "string" is a string; "bounded" is any JSON value the reader admits (it refuses a float).
    Type(Option<Kind>),
}

/// A value's constraints, in the order the constraint object lists them.
pub struct Spec {
    pub checks: Vec<Check>,
}

/// When a nullable column must not be null (`required_when`).
pub enum When {
    /// "<column>": that column is `true`.
    True(String),
    /// "<column> = <value>": that column is the string.
    Equals(String, String),
}

/// Where a column's value is unique (`unique_within`).
pub enum Unique {
    /// "profile": among the rows of the same profile.
    Profile,
    /// "row (<field>)": among the column's list items, by that field.
    RowField(String),
}

pub struct Column {
    pub name: String,
    pub kind: Kind,
    pub spec: Spec,
    pub nullable: bool,
    pub required_when: Option<When>,
    pub unique_within: Option<Unique>,
}

pub struct Stratum {
    pub id: String,
    pub rank: usize,
}

pub struct Operator {
    pub id: String,
    pub inputs: Vec<String>,
    pub closure_stratum: bool,
    pub coverage_required: bool,
    pub cap_required: bool,
}

pub struct Vocab {
    pub columns: Vec<Column>,
    pub strata: Vec<Stratum>,
    pub closure_rank: usize,
    pub operators: Vec<Operator>,
}

fn doc(text: &str, file: &str) -> Value {
    match json::parse(text.as_bytes()) {
        Ok(v) => v,
        Err(e) => panic!("{file}: {}", e.reason()),
    }
}

fn list<'a>(v: &'a Value, key: &str, file: &str) -> &'a [Value] {
    match v.get(key) {
        Some(Value::Arr(a)) => a.as_slice(),
        _ => panic!("{file}: no {key} list"),
    }
}

fn text(v: &Value, key: &str, file: &str) -> String {
    match v.get(key) {
        Some(Value::Str(s)) => s.clone(),
        _ => panic!("{file}: an entry without its {key}"),
    }
}

fn flag(v: &Value, key: &str, file: &str) -> bool {
    match v.get(key) {
        Some(Value::Bool(b)) => *b,
        _ => panic!("{file}: an entry without its {key} flag"),
    }
}

fn ids(v: &Value, key: &str, file: &str) -> Vec<String> {
    list(v, key, file).iter().map(|e| text(e, "id", file)).collect()
}

/// The JSON kind of a ROW-SCHEMA.json column `type`.
fn column_kind(ty: &str) -> Kind {
    match ty {
        "int" => Kind::Int,
        "bool" => Kind::Bool,
        "object" => Kind::Object,
        "key_tuple" => Kind::List,
        t if t.starts_with("list<") && t.ends_with('>') => Kind::List,
        "string" | "stratum" | "operator" | "domain_ref" | "enum" | "uncertain_reason" | "refusal_ref"
        | "record_ref" => Kind::Str,
        t => panic!("ROW-SCHEMA.json: column type {t} is not one this reader knows"),
    }
}

impl Vocab {
    /// The vocabulary, every file read and checked, over the fact kinds of the list handed in.
    pub fn load(fact_kinds: &KindList) -> Vocab {
        let status = doc(STATUS, "STATUS.json");
        let kinds = match status.get("disposition") {
            Some(d) => ids(d, "kinds", "STATUS.json"),
            None => panic!("STATUS.json: no disposition"),
        };
        if !kinds.iter().any(|k| k == REFUSED) {
            panic!("STATUS.json: no {REFUSED} disposition kind");
        }

        let strata_doc = doc(STRATA, "STRATA.json");
        let mut strata = Vec::new();
        for (i, s) in list(&strata_doc, "strata", "STRATA.json").iter().enumerate() {
            // S-5: the file's order is the rank order, rank 1 first
            match s.get("rank") {
                Some(Value::Int(r)) if *r == (i + 1).to_string() => {}
                _ => panic!("STRATA.json: a stratum out of its rank order"),
            }
            strata.push(Stratum { id: text(s, "id", "STRATA.json"), rank: i + 1 });
        }
        let closure_rank = match strata.iter().find(|s| s.id == CLOSURE) {
            Some(s) => s.rank,
            None => panic!("STRATA.json: no {CLOSURE} stratum"),
        };

        let ops_doc = doc(OPERATORS, "OPERATORS.json");
        let mut operators = Vec::new();
        for o in list(&ops_doc, "operators", "OPERATORS.json") {
            let inputs = list(o, "inputs", "OPERATORS.json").iter().map(|x| text(x, "name", "OPERATORS.json")).collect();
            operators.push(Operator {
                id: text(o, "id", "OPERATORS.json"),
                inputs,
                closure_stratum: flag(o, "closure_stratum", "OPERATORS.json"),
                coverage_required: flag(o, "coverage_required", "OPERATORS.json"),
                cap_required: flag(o, "cap_required", "OPERATORS.json"),
            });
        }

        let refs = [
            ("STRATA.id", strata.iter().map(|s| s.id.clone()).collect::<Vec<_>>()),
            ("OPERATORS.id", operators.iter().map(|o| o.id.clone()).collect()),
            ("FACT-KINDS.id", fact_kinds.ids()),
        ];

        let schema = doc(ROW_SCHEMA, "ROW-SCHEMA.json");
        let mut columns = Vec::new();
        for c in list(&schema, "columns", "ROW-SCHEMA.json") {
            let name = text(c, "name", "ROW-SCHEMA.json");
            let kind = column_kind(&text(c, "type", "ROW-SCHEMA.json"));
            let spec = match c.get("constraint") {
                Some(k) => spec(k, &refs),
                None => panic!("ROW-SCHEMA.json: column {name} without its constraint"),
            };
            let nullable = match c.get("nullable") {
                None => false,
                Some(Value::Bool(b)) => *b,
                Some(_) => panic!("ROW-SCHEMA.json: column {name}: nullable is not a boolean"),
            };
            let required_when = match c.get("required_when") {
                None => None,
                Some(Value::Str(w)) => Some(match w.split_once(" = ") {
                    Some((col, value)) => When::Equals(col.to_string(), value.to_string()),
                    None => When::True(w.clone()),
                }),
                Some(_) => panic!("ROW-SCHEMA.json: column {name}: required_when is not a string"),
            };
            let unique_within = match c.get("unique_within") {
                None => None,
                Some(Value::Str(u)) if u == "profile" => Some(Unique::Profile),
                Some(Value::Str(u)) => match u.strip_prefix("row (").and_then(|s| s.strip_suffix(')')) {
                    Some(field) => Some(Unique::RowField(field.to_string())),
                    None => panic!("ROW-SCHEMA.json: column {name}: unique_within {u} is not one this reader knows"),
                },
                Some(_) => panic!("ROW-SCHEMA.json: column {name}: unique_within is not a string"),
            };
            columns.push(Column { name, kind, spec, nullable, required_when, unique_within });
        }
        // a required_when names a column of the row
        for c in &columns {
            let named = match &c.required_when {
                Some(When::True(col)) | Some(When::Equals(col, _)) => col,
                None => continue,
            };
            if !columns.iter().any(|d| d.name == *named) {
                panic!("ROW-SCHEMA.json: column {}: required_when names no column", c.name);
            }
        }
        Vocab { columns, strata, closure_rank, operators }
    }

    pub fn stratum(&self, id: &str) -> Option<&Stratum> {
        self.strata.iter().find(|s| s.id == id)
    }

    pub fn operator(&self, id: &str) -> Option<&Operator> {
        self.operators.iter().find(|o| o.id == id)
    }
}

/// A constraint object's checks, in its key order.
fn spec(c: &Value, refs: &[(&str, Vec<String>)]) -> Spec {
    let entries = match c {
        Value::Obj(m) => m,
        _ => panic!("ROW-SCHEMA.json: a constraint that is not an object"),
    };
    let mut checks = Vec::new();
    for (key, v) in entries {
        let check = match (key.as_str(), v) {
            ("pattern", Value::Str(p)) => Check::Pattern(p.clone(), Pattern::compile(p)),
            ("enum", Value::Arr(values)) => {
                if values.iter().any(|x| matches!(x, Value::Arr(_) | Value::Obj(_) | Value::Null)) {
                    panic!("ROW-SCHEMA.json: an enum with a value that is not a scalar");
                }
                Check::Enum(values.clone())
            }
            ("range", Value::Obj(bounds)) => {
                for (b, n) in bounds {
                    match (b.as_str(), n) {
                        ("min", Value::Int(n)) => checks.push(Check::Min(n.clone())),
                        ("max", Value::Int(n)) => checks.push(Check::Max(n.clone())),
                        _ => panic!("ROW-SCHEMA.json: a range bound this reader does not know"),
                    }
                }
                continue;
            }
            ("ref", Value::Str(r)) => match refs.iter().find(|(name, _)| *name == r.as_str()) {
                Some((name, ids)) => Check::Ref(name.to_string(), ids.clone()),
                None => panic!("ROW-SCHEMA.json: ref {r} is not one this reader knows"),
            },
            ("items", item) => Check::Items(Box::new(spec(item, refs))),
            ("min_items", Value::Int(n)) => match n.parse::<usize>() {
                Ok(n) => Check::MinItems(n),
                Err(_) => panic!("ROW-SCHEMA.json: min_items {n}"),
            },
            ("fields", Value::Obj(fields)) => {
                Check::Fields(fields.iter().map(|(f, s)| (f.clone(), spec(s, refs))).collect())
            }
            ("keys_ref", Value::Str(k)) if k == "OPERATORS.inputs.name of the row's operation" => Check::KeysOfOperation,
            ("values", value) => Check::Values(Box::new(spec(value, refs))),
            ("type", Value::Str(t)) if t == "string" => Check::Type(Some(Kind::Str)),
            ("type", Value::Str(t)) if t == "bounded" => Check::Type(None),
            (k, _) => panic!("ROW-SCHEMA.json: constraint {k} is not one this reader knows"),
        };
        checks.push(check);
    }
    Spec { checks }
}
