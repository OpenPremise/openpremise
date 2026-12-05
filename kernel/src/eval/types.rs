//! The contract types of kernel/vocab/TYPES.json, field for field as grammar/Ops.lean states them (its section "The
//! contract types"), with Assure.Vocab's Status, Reason and Scope and Ops.lean's `Gated`. Each type writes itself in its
//! TYPES.json shape (`to_json`: keys in the file's field order, null for none, enum values as the file spells them) and
//! reads itself back (`from_json`: every field present, no other key, enum spellings, patterns, int bounds, nullable and
//! required_when as the file states them). A type that holds a List<Fact> reads it as the name of one of the row's
//! bindings, resolved against `Env` (run.rs's reading). A `caps` entry keeps its decimal text; positions and depth caps
//! are u64. AggregateKind and ChoosePolicy are objects with their one field, as TYPES.json lists them. A Predicate is
//! read and written with exactly its kind's fields: literal and type with kind, field and value; member with kind, field
//! and set; cmp with kind, field, value and op.

use super::lookup::Fill;
use super::pattern::Pattern;
use crate::json::{self, Value};

pub type R<T> = Result<T, String>;

const IDENT: &str = "^[a-z][a-z0-9_]{0,63}$";
const NODE: &str = "^[A-Za-z0-9_.:/-]{1,256}$";
const FACT_ID: &str = "^[A-Za-z0-9_.:-]{1,256}$";
const KIND: &str = "^[a-z][a-z0-9]{0,7}\\.[a-z][a-z0-9_]{0,63}$";

/// A fieldless enum with its TYPES.json spellings.
macro_rules! spelled {
    ($(#[$m:meta])* $name:ident { $($var:ident = $text:literal),+ $(,)? }) => {
        $(#[$m])*
        #[derive(Clone, Copy, Debug, PartialEq, Eq)]
        pub enum $name {
            $($var),+
        }

        impl $name {
            /// The spelling.
            pub fn id(&self) -> &'static str {
                match self {
                    $($name::$var => $text),+
                }
            }

            pub fn parse(s: &str) -> Option<$name> {
                match s {
                    $($text => Some($name::$var),)+
                    _ => None,
                }
            }

            pub fn json(&self) -> Value {
                Value::Str(self.id().to_string())
            }
        }
    };
}

spelled! {
    /// A fact's status (Assure.Vocab.Status).
    Status { Known = "known", Absent = "absent", Uncertain = "uncertain" }
}
spelled! {
    /// Why a fact is uncertain (Assure.Vocab.Reason); `id()` is REASONS.json's id.
    Reason {
        Unread = "unread", Ambiguous = "ambiguous", Unsupported = "unsupported", ParseFailed = "parse_failed",
        BoundExhausted = "bound_exhausted", MissingInput = "missing_input", IncompleteTraversal = "incomplete_traversal"
    }
}
spelled! {
    /// A consequence's reach (Assure.Vocab.Scope).
    Scope { Scoped = "scoped", Global = "global" }
}
spelled! {
    RelOrder { Source = "source", Registration = "registration", Precedence = "precedence", Witness = "witness", Unordered = "unordered" }
}
spelled! {
    DeclaredOrder { Source = "source", Registration = "registration", Precedence = "precedence", Witness = "witness" }
}
spelled! {
    TieKind { OriginalOrder = "original_order" }
}
spelled! {
    Presence { Present = "present", Omitted = "omitted", Null = "null", Empty = "empty" }
}
spelled! {
    PredicateKind { Literal = "literal", Member = "member", Type = "type", Cmp = "cmp" }
}
spelled! {
    /// CmpOp.
    CmpOp { Lt = "lt", Le = "le", Eq = "eq", Ge = "ge", Gt = "gt" }
}
spelled! {
    KeyType { Str = "string", Int = "int", Locator = "locator", Identity = "identity" }
}
spelled! {
    DuplicateKind { KeepAll = "keep_all", CollapseKeepFirst = "collapse_keep_first" }
}
spelled! {
    Purpose { Attribution = "attribution", Diagnostic = "diagnostic" }
}
spelled! {
    OnCycle { StopAtSeen = "stop_at_seen" }
}
spelled! {
    WalkOrder { BreadthFirst = "breadth_first", DepthFirst = "depth_first", SourceOrder = "source_order" }
}
spelled! {
    DispositionKind { Withheld = "withheld", Refused = "refused" }
}
spelled! {
    SelectionKind { Row = "row", Ambiguous = "ambiguous", Empty = "empty", Disposition = "disposition" }
}
spelled! {
    Outcome { Selection = "selection", Withheld = "withheld", Refused = "refused", Emit = "emit", Unknown = "unknown" }
}
spelled! {
    DecisionKind { Selection = "selection", Withheld = "withheld", Refused = "refused", Emit = "emit" }
}
spelled! {
    AggregateKind { Count = "count", Exists = "exists", All = "all" }
}
spelled! {
    ChoosePolicy { First = "first", Unique = "unique" }
}

/// A reading at the row's closure gate: the operator's output, produced, or uncertain with its reason.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Gated<T> {
    Produced(T),
    Uncertain(Reason),
}

/// What a row's `facts` names resolve against: the row's bindings (name, fact kind) and the run's facts.
#[derive(Clone, Debug)]
pub struct Env<'a> {
    pub kinds: Vec<(String, String)>,
    pub facts: &'a [Fact],
    /// The lookup reader emits fills by fact position, then in declaration order. Only O14 reads them.
    pub fills: &'a [Fill],
}

fn sv(s: &str) -> Value {
    Value::Str(s.to_string())
}

fn onull(x: &Option<String>) -> Value {
    match x {
        Some(s) => Value::Str(s.clone()),
        None => Value::Null,
    }
}

fn obj(items: Vec<(&str, Value)>) -> Value {
    Value::Obj(items.into_iter().map(|(k, v)| (k.to_string(), v)).collect())
}

fn arr<T>(xs: &[T], f: fn(&T) -> Value) -> Value {
    Value::Arr(xs.iter().map(f).collect())
}

fn ojson<T>(x: &Option<T>, f: fn(&T) -> Value) -> Value {
    match x {
        Some(v) => f(v),
        None => Value::Null,
    }
}

/// An object's values in the order of `names`: every name present, no other key.
fn record<'a>(v: &'a Value, ty: &str, names: &[&str]) -> R<Vec<&'a Value>> {
    let m = match v {
        Value::Obj(m) => m,
        _ => return Err(format!("{ty} is not an object")),
    };
    for (k, _) in m {
        if !names.contains(&k.as_str()) {
            return Err(format!("{ty} has the field {k}, which its type does not list"));
        }
    }
    let mut out: Vec<&Value> = Vec::new();
    for n in names {
        match json::get(m, n) {
            Some(x) => out.push(x),
            None => return Err(format!("{ty} lacks the field {n}")),
        }
    }
    Ok(out)
}

fn text(v: &Value, what: &str) -> R<String> {
    match v {
        Value::Str(s) => Ok(s.clone()),
        _ => Err(format!("{what} is not a string")),
    }
}

fn pat(v: &Value, what: &str, pattern: &str) -> R<String> {
    let s = text(v, what)?;
    if Pattern::compile(pattern).matches(&s) {
        Ok(s)
    } else {
        Err(format!("{what} does not match the pattern {pattern}"))
    }
}

fn opt_pat(v: &Value, what: &str, pattern: &str) -> R<Option<String>> {
    match v {
        Value::Null => Ok(None),
        _ => pat(v, what, pattern).map(Some),
    }
}

fn opt_text(v: &Value, what: &str) -> R<Option<String>> {
    match v {
        Value::Null => Ok(None),
        _ => text(v, what).map(Some),
    }
}

fn flag(v: &Value, what: &str) -> R<bool> {
    match v {
        Value::Bool(b) => Ok(*b),
        _ => Err(format!("{what} is not a boolean")),
    }
}

fn int_text(v: &Value) -> R<String> {
    match v {
        Value::Int(s) => Ok(s.clone()),
        _ => Err("is not an integer".to_string()),
    }
}

/// A natural number at least `min`.
fn nat(v: &Value, what: &str, min: u64) -> R<u64> {
    match v {
        Value::Int(s) => match s.parse::<u64>() {
            Ok(n) if n >= min => Ok(n),
            Ok(_) => Err(format!("{what} is below {min}")),
            Err(_) if s.starts_with('-') => Err(format!("{what} is below {min}")),
            Err(_) => Err(format!("{what} is too large")),
        },
        _ => Err(format!("{what} is not an integer")),
    }
}

fn variant<T>(v: &Value, what: &str, parse: fn(&str) -> Option<T>) -> R<T> {
    match v {
        Value::Str(s) => parse(s).ok_or_else(|| format!("{what} is not one of its type's spellings")),
        _ => Err(format!("{what} is not a string")),
    }
}

pub fn list<T>(v: &Value, f: fn(&Value) -> R<T>) -> R<Vec<T>> {
    match v {
        Value::Arr(a) => {
            let mut out: Vec<T> = Vec::new();
            for (i, x) in a.iter().enumerate() {
                out.push(f(x).map_err(|e| format!("item {i}: {e}"))?);
            }
            Ok(out)
        }
        _ => Err("is not a list".to_string()),
    }
}

/// DomainRef: a named finite universe.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct DomainRef {
    pub id: String,
}

impl DomainRef {
    pub fn from_json(v: &Value) -> R<DomainRef> {
        let f = record(v, "DomainRef", &["id"])?;
        Ok(DomainRef { id: pat(f[0], "id", IDENT)? })
    }

    pub fn to_json(&self) -> Value {
        obj(vec![("id", sv(&self.id))])
    }
}

/// Field: a field name of a fact or record.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Field {
    pub name: String,
}

impl Field {
    pub fn from_json(v: &Value) -> R<Field> {
        let f = record(v, "Field", &["name"])?;
        Ok(Field { name: pat(f[0], "name", IDENT)? })
    }

    pub fn to_json(&self) -> Value {
        obj(vec![("name", sv(&self.name))])
    }
}

/// NodeRef: a graph node, a fact id or a locator.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct NodeRef {
    pub id: String,
}

impl NodeRef {
    pub fn from_json(v: &Value) -> R<NodeRef> {
        let f = record(v, "NodeRef", &["id"])?;
        Ok(NodeRef { id: pat(f[0], "id", NODE)? })
    }

    pub fn to_json(&self) -> Value {
        obj(vec![("id", sv(&self.id))])
    }
}

/// EdgeKind: an admitted edge kind.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct EdgeKind {
    pub id: String,
}

impl EdgeKind {
    pub fn from_json(v: &Value) -> R<EdgeKind> {
        let f = record(v, "EdgeKind", &["id"])?;
        Ok(EdgeKind { id: pat(f[0], "id", IDENT)? })
    }

    pub fn to_json(&self) -> Value {
        obj(vec![("id", sv(&self.id))])
    }
}

/// Certificate: a coverage certificate binding producer, options, snapshot, domain and caps.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Certificate {
    pub id: String,
    pub producer: String,
    pub options_ref: String,
    pub snapshot: String,
    pub domain: DomainRef,
    /// Decimal text, as json.rs keeps integers.
    pub caps: Vec<String>,
}

impl Certificate {
    pub fn from_json(v: &Value) -> R<Certificate> {
        let f = record(v, "Certificate", &["id", "producer", "options_ref", "snapshot", "domain", "caps"])?;
        Ok(Certificate {
            id: pat(f[0], "id", IDENT)?,
            producer: pat(f[1], "producer", IDENT)?,
            options_ref: pat(f[2], "options_ref", IDENT)?,
            snapshot: pat(f[3], "snapshot", IDENT)?,
            domain: DomainRef::from_json(f[4])?,
            caps: list(f[5], int_text).map_err(|e| format!("caps {e}"))?,
        })
    }

    pub fn to_json(&self) -> Value {
        obj(vec![
            ("id", sv(&self.id)),
            ("producer", sv(&self.producer)),
            ("options_ref", sv(&self.options_ref)),
            ("snapshot", sv(&self.snapshot)),
            ("domain", self.domain.to_json()),
            ("caps", Value::Arr(self.caps.iter().map(|c| Value::Int(c.clone())).collect())),
        ])
    }
}

/// FactValue.
#[derive(Clone, Debug, PartialEq, Eq, Hash)]
pub enum FactValue {
    Str(String),
    Int(String),
    Bool(bool),
    Null,
}

impl FactValue {
    pub fn render(&self) -> Option<String> {
        match self {
            FactValue::Str(s) => Some(s.clone()),
            FactValue::Int(s) => Some(s.clone()),
            FactValue::Bool(b) => Some((if *b { "true" } else { "false" }).to_string()),
            FactValue::Null => None,
        }
    }

    pub fn to_json(&self) -> Value {
        match self {
            FactValue::Str(s) => Value::Str(s.clone()),
            FactValue::Int(s) => Value::Int(s.clone()),
            FactValue::Bool(b) => Value::Bool(*b),
            FactValue::Null => Value::Null,
        }
    }
}

/// Fact: one typed fact; `reason` is set when uncertain, `certificate` when absent.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Fact {
    pub id: String,
    pub kind: String,
    pub status: Status,
    pub reason: Option<Reason>,
    pub certificate: Option<String>,
    pub evidence: Vec<NodeRef>,
    pub producer: String,
    pub values: Vec<(String, FactValue)>,
}

impl Fact {
    pub fn from_json(v: &Value) -> R<Fact> {
        let f = record(v, "Fact", &["id", "kind", "status", "reason", "certificate", "evidence", "producer", "values"])?;
        let status = variant(f[2], "status", Status::parse)?;
        let reason = match f[3] {
            Value::Null => None,
            x => Some(variant(x, "reason", Reason::parse)?),
        };
        let certificate = opt_pat(f[4], "certificate", IDENT)?;
        if status == Status::Uncertain && reason.is_none() {
            return Err("an uncertain fact has no reason".to_string());
        }
        if status == Status::Absent && certificate.is_none() {
            return Err("an absent fact has no certificate".to_string());
        }
        Ok(Fact {
            id: pat(f[0], "id", FACT_ID)?,
            kind: pat(f[1], "kind", KIND)?,
            status,
            reason,
            certificate,
            evidence: list(f[5], NodeRef::from_json).map_err(|e| format!("evidence {e}"))?,
            producer: pat(f[6], "producer", IDENT)?,
            values: super::values::values_from_json(f[7])?,
        })
    }

    pub fn to_json(&self) -> Value {
        let reason = match self.reason {
            Some(r) => r.json(),
            None => Value::Null,
        };
        obj(vec![
            ("id", sv(&self.id)),
            ("kind", sv(&self.kind)),
            ("status", self.status.json()),
            ("reason", reason),
            ("certificate", onull(&self.certificate)),
            ("evidence", arr(&self.evidence, NodeRef::to_json)),
            ("producer", sv(&self.producer)),
            ("values", Value::Obj(self.values.iter().map(|(n, x)| (n.clone(), x.to_json())).collect())),
        ])
    }
}

/// The facts of a row's binding, by the binding's name.
fn resolve(v: &Value, env: &Env<'_>) -> R<Vec<Fact>> {
    let name = text(v, "facts")?;
    match env.kinds.iter().find(|(n, _)| *n == name) {
        Some((_, kind)) => Ok(env.facts.iter().enumerate().filter(|(_, f)| f.kind == *kind).map(|(i, f)| {
            let mut selected = f.clone();
            let first = env.fills.partition_point(|fill| fill.fact < i);
            selected.values.extend(env.fills[first..].iter().take_while(|fill| fill.fact == i)
                .map(|fill| (fill.name.clone(), fill.value.clone())));
            selected
        }).collect()),
        None => Err(format!("facts names {name}, which is not one of the row's bindings")),
    }
}

/// Relation: a finite fact relation; the order kinds stay distinct.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Relation {
    pub facts: Vec<Fact>,
    pub order: RelOrder,
}

impl Relation {
    pub fn from_json(v: &Value, env: &Env<'_>) -> R<Relation> {
        let f = record(v, "Relation", &["facts", "order"])?;
        Ok(Relation { facts: resolve(f[0], env)?, order: variant(f[1], "order", RelOrder::parse)? })
    }

    pub fn to_json(&self) -> Value {
        obj(vec![("facts", arr(&self.facts, Fact::to_json)), ("order", self.order.json())])
    }
}

/// KeyTuple: a declared ordering key.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct KeyTuple {
    pub fields: Vec<Field>,
}

impl KeyTuple {
    pub fn from_json(v: &Value) -> R<KeyTuple> {
        let f = record(v, "KeyTuple", &["fields"])?;
        let fields = list(f[0], Field::from_json).map_err(|e| format!("fields {e}"))?;
        if fields.is_empty() {
            return Err("fields has fewer than 1 items".to_string());
        }
        Ok(KeyTuple { fields })
    }

    pub fn to_json(&self) -> Value {
        obj(vec![("fields", arr(&self.fields, Field::to_json))])
    }
}

/// TiePolicy: ties keep their original order.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct TiePolicy {
    pub policy: TieKind,
}

impl TiePolicy {
    pub fn from_json(v: &Value) -> R<TiePolicy> {
        let f = record(v, "TiePolicy", &["policy"])?;
        Ok(TiePolicy { policy: variant(f[0], "policy", TieKind::parse)? })
    }

    pub fn to_json(&self) -> Value {
        obj(vec![("policy", self.policy.json())])
    }
}

/// OrderedRelation: a relation in a declared order.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct OrderedRelation {
    pub facts: Vec<Fact>,
    pub order: DeclaredOrder,
    pub key: KeyTuple,
    pub tie: TiePolicy,
}

impl OrderedRelation {
    pub fn from_json(v: &Value, env: &Env<'_>) -> R<OrderedRelation> {
        let f = record(v, "OrderedRelation", &["facts", "order", "key", "tie"])?;
        Ok(OrderedRelation {
            facts: resolve(f[0], env)?,
            order: variant(f[1], "order", DeclaredOrder::parse)?,
            key: KeyTuple::from_json(f[2])?,
            tie: TiePolicy::from_json(f[3])?,
        })
    }

    pub fn to_json(&self) -> Value {
        obj(vec![
            ("facts", arr(&self.facts, Fact::to_json)),
            ("order", self.order.json()),
            ("key", self.key.to_json()),
            ("tie", self.tie.to_json()),
        ])
    }
}

/// Capture: a captured value; omitted, null and empty stay distinct.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Capture {
    pub field: Field,
    pub value: String,
    pub presence: Presence,
}

impl Capture {
    pub fn from_json(v: &Value) -> R<Capture> {
        let f = record(v, "Capture", &["field", "value", "presence"])?;
        Ok(Capture {
            field: Field::from_json(f[0])?,
            value: text(f[1], "value")?,
            presence: variant(f[2], "presence", Presence::parse)?,
        })
    }

    pub fn to_json(&self) -> Value {
        obj(vec![("field", self.field.to_json()), ("value", sv(&self.value)), ("presence", self.presence.json())])
    }
}

/// Binding: one match, its parent fact and captured values.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Binding {
    pub parent: String,
    pub captures: Vec<Capture>,
}

impl Binding {
    pub fn to_json(&self) -> Value {
        obj(vec![("parent", sv(&self.parent)), ("captures", arr(&self.captures, Capture::to_json))])
    }
}

/// OrderedBindings: matching bindings in order.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct OrderedBindings {
    pub rows: Vec<Binding>,
}

impl OrderedBindings {
    pub fn to_json(&self) -> Value {
        obj(vec![("rows", arr(&self.rows, Binding::to_json))])
    }
}

/// Predicate.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Predicate {
    pub kind: PredicateKind,
    pub field: Field,
    pub value: String,
    pub set: Vec<String>,
    pub op: Option<CmpOp>,
}

impl Predicate {
    pub fn from_json(v: &Value) -> R<Predicate> {
        let kind: PredicateKind = match v {
            Value::Obj(m) => match json::get(m, "kind") {
                Some(k) => variant(k, "kind", PredicateKind::parse)?,
                None => return Err("Predicate lacks the field kind".to_string()),
            },
            _ => return Err("Predicate is not an object".to_string()),
        };
        let names: &[&str] = match kind {
            PredicateKind::Member => &["kind", "field", "set"],
            PredicateKind::Cmp => &["kind", "field", "value", "op"],
            PredicateKind::Literal | PredicateKind::Type => &["kind", "field", "value"],
        };
        let f = record(v, "Predicate", names)?;
        Ok(Predicate {
            kind,
            field: Field::from_json(f[1])?,
            value: if kind == PredicateKind::Member { String::new() } else { text(f[2], "value")? },
            set: if kind == PredicateKind::Member { list(f[2], set_item).map_err(|e| format!("set {e}"))? } else { Vec::new() },
            op: if kind == PredicateKind::Cmp { Some(variant(f[3], "op", CmpOp::parse)?) } else { None },
        })
    }

    pub fn to_json(&self) -> Value {
        let mut fields: Vec<(&str, Value)> = vec![("kind", self.kind.json()), ("field", self.field.to_json())];
        match self.kind {
            PredicateKind::Member => fields.push(("set", Value::Arr(self.set.iter().map(|s| sv(s)).collect()))),
            PredicateKind::Cmp => {
                fields.push(("value", sv(&self.value)));
                fields.push(("op", ojson(&self.op, CmpOp::json)));
            }
            PredicateKind::Literal | PredicateKind::Type => fields.push(("value", sv(&self.value))),
        }
        obj(fields)
    }
}

fn set_item(v: &Value) -> R<String> {
    text(v, "a set item")
}

/// IdentityKey: a typed identity key.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct IdentityKey {
    pub field: Field,
    pub key_type: KeyType,
}

impl IdentityKey {
    pub fn from_json(v: &Value) -> R<IdentityKey> {
        let f = record(v, "IdentityKey", &["field", "key_type"])?;
        Ok(IdentityKey { field: Field::from_json(f[0])?, key_type: variant(f[1], "key_type", KeyType::parse)? })
    }

    pub fn to_json(&self) -> Value {
        obj(vec![("field", self.field.to_json()), ("key_type", self.key_type.json())])
    }
}

/// FieldMapEntry: one output field from an input field or a literal.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct FieldMapEntry {
    pub out: Field,
    pub from_field: Option<Field>,
    pub literal: Option<String>,
}

impl FieldMapEntry {
    pub fn from_json(v: &Value) -> R<FieldMapEntry> {
        let f = record(v, "FieldMapEntry", &["out", "from_field", "literal"])?;
        let from_field = match f[1] {
            Value::Null => None,
            x => Some(Field::from_json(x)?),
        };
        Ok(FieldMapEntry { out: Field::from_json(f[0])?, from_field, literal: opt_text(f[2], "literal")? })
    }

    pub fn to_json(&self) -> Value {
        obj(vec![
            ("out", self.out.to_json()),
            ("from_field", ojson(&self.from_field, Field::to_json)),
            ("literal", onull(&self.literal)),
        ])
    }
}

/// FieldMap: a closed field/literal mapping.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct FieldMap {
    pub entries: Vec<FieldMapEntry>,
}

impl FieldMap {
    pub fn from_json(v: &Value) -> R<FieldMap> {
        let f = record(v, "FieldMap", &["entries"])?;
        Ok(FieldMap { entries: list(f[0], FieldMapEntry::from_json).map_err(|e| format!("entries {e}"))? })
    }

    pub fn to_json(&self) -> Value {
        obj(vec![("entries", arr(&self.entries, FieldMapEntry::to_json))])
    }
}

/// Expected: an entry of a decision's expected list: the rule id of a row that emits the relation's kind, with that
/// row's whole stamp, each stamp field with its literal (Assure.Ops.Expected).
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Expected {
    pub rule_id: String,
    pub stamp: Vec<(String, String)>,
}

impl Expected {
    pub fn from_json(v: &Value) -> R<Expected> {
        let f = record(v, "Expected", &["rule_id", "stamp"])?;
        let m = FieldMap::from_json(f[1]).map_err(|e| format!("stamp: {e}"))?;
        let mut stamp: Vec<(String, String)> = Vec::new();
        for e in &m.entries {
            match (&e.from_field, &e.literal) {
                (None, Some(l)) => stamp.push((e.out.name.clone(), l.clone())),
                _ => return Err(super::each::EachWay::ExpectedNotLiteral.text().to_string()),
            }
        }
        Ok(Expected { rule_id: text(f[0], "rule_id")?, stamp })
    }

    pub fn to_json(&self) -> Value {
        let entries: Vec<Value> = self
            .stamp
            .iter()
            .map(|(n, l)| obj(vec![("out", obj(vec![("name", Value::Str(n.clone()))])), ("from_field", Value::Null), ("literal", Value::Str(l.clone()))]))
            .collect();
        obj(vec![("rule_id", Value::Str(self.rule_id.clone())), ("stamp", obj(vec![("entries", Value::Arr(entries))]))])
    }
}

/// DuplicatePolicy: how duplicates collapse; `keep_provenance` is always true.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct DuplicatePolicy {
    pub policy: DuplicateKind,
}

impl DuplicatePolicy {
    pub fn from_json(v: &Value) -> R<DuplicatePolicy> {
        let f = record(v, "DuplicatePolicy", &["policy", "keep_provenance"])?;
        if !flag(f[1], "keep_provenance")? {
            return Err("keep_provenance is not true".to_string());
        }
        Ok(DuplicatePolicy { policy: variant(f[0], "policy", DuplicateKind::parse)? })
    }

    pub fn to_json(&self) -> Value {
        obj(vec![("policy", self.policy.json()), ("keep_provenance", Value::Bool(true))])
    }
}

/// Group: one group of a relation.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Group {
    pub key: Vec<Capture>,
    pub members: Relation,
}

impl Group {
    pub fn from_json(v: &Value, env: &Env<'_>) -> R<Group> {
        let f = record(v, "Group", &["key", "members"])?;
        Ok(Group {
            key: list(f[0], Capture::from_json).map_err(|e| format!("key {e}"))?,
            members: Relation::from_json(f[1], env).map_err(|e| format!("members: {e}"))?,
        })
    }

    pub fn to_json(&self) -> Value {
        obj(vec![("key", arr(&self.key, Capture::to_json)), ("members", self.members.to_json())])
    }
}

/// Groups: the finite groups of a relation.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Groups {
    pub groups: Vec<Group>,
}

impl Groups {
    pub fn to_json(&self) -> Value {
        obj(vec![("groups", arr(&self.groups, Group::to_json))])
    }
}

/// GraphEdge: one typed edge.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct GraphEdge {
    pub source: NodeRef,
    pub target: NodeRef,
    pub kind: EdgeKind,
}

impl GraphEdge {
    pub fn from_json(v: &Value) -> R<GraphEdge> {
        let f = record(v, "GraphEdge", &["source", "target", "kind"])?;
        Ok(GraphEdge {
            source: NodeRef::from_json(f[0])?,
            target: NodeRef::from_json(f[1])?,
            kind: EdgeKind::from_json(f[2])?,
        })
    }

    pub fn to_json(&self) -> Value {
        obj(vec![("source", self.source.to_json()), ("target", self.target.to_json()), ("kind", self.kind.to_json())])
    }
}

/// Graph: a supplied finite typed graph.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Graph {
    pub nodes: Vec<NodeRef>,
    pub edges: Vec<GraphEdge>,
}

impl Graph {
    pub fn from_json(v: &Value) -> R<Graph> {
        let f = record(v, "Graph", &["nodes", "edges"])?;
        Ok(Graph {
            nodes: list(f[0], NodeRef::from_json).map_err(|e| format!("nodes {e}"))?,
            edges: list(f[1], GraphEdge::from_json).map_err(|e| format!("edges {e}"))?,
        })
    }

    pub fn to_json(&self) -> Value {
        obj(vec![("nodes", arr(&self.nodes, NodeRef::to_json)), ("edges", arr(&self.edges, GraphEdge::to_json))])
    }
}

/// PurposeKey: attribution caps stay separate from cycle-safe diagnostic discovery.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PurposeKey {
    pub purpose: Purpose,
    pub context: String,
}

impl PurposeKey {
    pub fn from_json(v: &Value) -> R<PurposeKey> {
        let f = record(v, "PurposeKey", &["purpose", "context"])?;
        Ok(PurposeKey { purpose: variant(f[0], "purpose", Purpose::parse)?, context: pat(f[1], "context", IDENT)? })
    }

    pub fn to_json(&self) -> Value {
        obj(vec![("purpose", self.purpose.json()), ("context", sv(&self.context))])
    }
}

/// TerminationPolicy: the exact existing termination policy; `depth_cap` is the row's `cap`.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct TerminationPolicy {
    pub depth_cap: Option<u64>,
    pub on_cycle: OnCycle,
    pub order: WalkOrder,
}

impl TerminationPolicy {
    pub fn from_json(v: &Value) -> R<TerminationPolicy> {
        let f = record(v, "TerminationPolicy", &["depth_cap", "on_cycle", "order"])?;
        let depth_cap = match f[0] {
            Value::Null => None,
            x => Some(nat(x, "depth_cap", 1)?),
        };
        Ok(TerminationPolicy {
            depth_cap,
            on_cycle: variant(f[1], "on_cycle", OnCycle::parse)?,
            order: variant(f[2], "order", WalkOrder::parse)?,
        })
    }

    pub fn to_json(&self) -> Value {
        let cap = match self.depth_cap {
            Some(n) => Value::Int(n.to_string()),
            None => Value::Null,
        };
        obj(vec![("depth_cap", cap), ("on_cycle", self.on_cycle.json()), ("order", self.order.json())])
    }
}

/// Reach: visited facts, frontier and coverage; truncation never means complete empty.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Reach {
    pub visited: Vec<NodeRef>,
    pub frontier: Vec<NodeRef>,
    pub truncated: bool,
    pub coverage: Option<String>,
}

impl Reach {
    pub fn to_json(&self) -> Value {
        obj(vec![
            ("visited", arr(&self.visited, NodeRef::to_json)),
            ("frontier", arr(&self.frontier, NodeRef::to_json)),
            ("truncated", Value::Bool(self.truncated)),
            ("coverage", onull(&self.coverage)),
        ])
    }
}

/// CompositionEdge: one composition event with its prefix, original position and entry context.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct CompositionEdge {
    pub parent: NodeRef,
    pub child: NodeRef,
    pub prefix: Option<String>,
    pub position: u64,
    pub context: String,
}

impl CompositionEdge {
    pub fn from_json(v: &Value) -> R<CompositionEdge> {
        let f = record(v, "CompositionEdge", &["parent", "child", "prefix", "position", "context"])?;
        Ok(CompositionEdge {
            parent: NodeRef::from_json(f[0])?,
            child: NodeRef::from_json(f[1])?,
            prefix: opt_text(f[2], "prefix")?,
            position: nat(f[3], "position", 0)?,
            context: pat(f[4], "context", IDENT)?,
        })
    }

    pub fn to_json(&self) -> Value {
        obj(vec![
            ("parent", self.parent.to_json()),
            ("child", self.child.to_json()),
            ("prefix", onull(&self.prefix)),
            ("position", Value::Int(self.position.to_string())),
            ("context", sv(&self.context)),
        ])
    }
}

/// CompositionPolicy: a pinned existing prefix/method/dependency/context policy.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct CompositionPolicy {
    pub policy_ref: String,
}

impl CompositionPolicy {
    pub fn from_json(v: &Value) -> R<CompositionPolicy> {
        let f = record(v, "CompositionPolicy", &["policy_ref"])?;
        Ok(CompositionPolicy { policy_ref: pat(f[0], "policy_ref", IDENT)? })
    }

    pub fn to_json(&self) -> Value {
        obj(vec![("policy_ref", sv(&self.policy_ref))])
    }
}

/// Disposition: the reader's exact reason, class, stage, locator and scope.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Disposition {
    pub kind: DispositionKind,
    pub reason: String,
    pub refusal_class: Option<String>,
    pub stage: String,
    pub locator: Option<NodeRef>,
    pub scope: Scope,
}

impl Disposition {
    pub fn to_json(&self) -> Value {
        obj(vec![
            ("kind", self.kind.json()),
            ("reason", sv(&self.reason)),
            ("refusal_class", onull(&self.refusal_class)),
            ("stage", sv(&self.stage)),
            ("locator", ojson(&self.locator, NodeRef::to_json)),
            ("scope", self.scope.json()),
        ])
    }
}

/// Selection: a chosen row, an ambiguity, an empty selection or a disposition.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Selection {
    pub kind: SelectionKind,
    pub row: Option<String>,
    pub disposition: Option<Disposition>,
}

impl Selection {
    pub fn to_json(&self) -> Value {
        obj(vec![
            ("kind", self.kind.json()),
            ("row", onull(&self.row)),
            ("disposition", ojson(&self.disposition, Disposition::to_json)),
        ])
    }
}

/// PrecedenceRow: one precedence row; unknown branches are explicit.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PrecedenceRow {
    pub rank: u64,
    pub when: Vec<Predicate>,
    pub outcome: Outcome,
    pub reason_ref: Option<String>,
}

impl PrecedenceRow {
    pub fn from_json(v: &Value) -> R<PrecedenceRow> {
        let f = record(v, "PrecedenceRow", &["rank", "when", "outcome", "reason_ref"])?;
        Ok(PrecedenceRow {
            rank: nat(f[0], "rank", 0)?,
            when: list(f[1], Predicate::from_json).map_err(|e| format!("when {e}"))?,
            outcome: variant(f[2], "outcome", Outcome::parse)?,
            reason_ref: opt_pat(f[3], "reason_ref", IDENT)?,
        })
    }

    pub fn to_json(&self) -> Value {
        obj(vec![
            ("rank", Value::Int(self.rank.to_string())),
            ("when", arr(&self.when, Predicate::to_json)),
            ("outcome", self.outcome.json()),
            ("reason_ref", onull(&self.reason_ref)),
        ])
    }
}

/// PrecedenceTable: a finite precedence table in its current rule order.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PrecedenceTable {
    pub rows: Vec<PrecedenceRow>,
}

impl PrecedenceTable {
    pub fn from_json(v: &Value) -> R<PrecedenceTable> {
        let f = record(v, "PrecedenceTable", &["rows"])?;
        let rows = list(f[0], PrecedenceRow::from_json).map_err(|e| format!("rows {e}"))?;
        if rows.is_empty() {
            return Err("rows has fewer than 1 items".to_string());
        }
        Ok(PrecedenceTable { rows })
    }

    pub fn to_json(&self) -> Value {
        obj(vec![("rows", arr(&self.rows, PrecedenceRow::to_json))])
    }
}

/// Decision: a scoped selection, a withheld or refused disposition, or an emission instruction.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Decision {
    pub kind: DecisionKind,
    pub selection: Option<Selection>,
    pub disposition: Option<Disposition>,
    pub emit: Option<String>,
}

impl Decision {
    pub fn to_json(&self) -> Value {
        obj(vec![
            ("kind", self.kind.json()),
            ("selection", ojson(&self.selection, Selection::to_json)),
            ("disposition", ojson(&self.disposition, Disposition::to_json)),
            ("emit", onull(&self.emit)),
        ])
    }
}

/// FrameMapEntry: one frame translation.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct FrameMapEntry {
    pub source_frame: String,
    pub target_frame: String,
}

impl FrameMapEntry {
    pub fn from_json(v: &Value) -> R<FrameMapEntry> {
        let f = record(v, "FrameMapEntry", &["source_frame", "target_frame"])?;
        Ok(FrameMapEntry {
            source_frame: pat(f[0], "source_frame", IDENT)?,
            target_frame: pat(f[1], "target_frame", IDENT)?,
        })
    }

    pub fn to_json(&self) -> Value {
        obj(vec![("source_frame", sv(&self.source_frame)), ("target_frame", sv(&self.target_frame))])
    }
}

/// FrameMap: an explicit coordinate-frame mapping.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct FrameMap {
    pub entries: Vec<FrameMapEntry>,
}

impl FrameMap {
    pub fn from_json(v: &Value) -> R<FrameMap> {
        let f = record(v, "FrameMap", &["entries"])?;
        Ok(FrameMap { entries: list(f[0], FrameMapEntry::from_json).map_err(|e| format!("entries {e}"))? })
    }

    pub fn to_json(&self) -> Value {
        obj(vec![("entries", arr(&self.entries, FrameMapEntry::to_json))])
    }
}

/// Dependencies: positive and negative dependencies with their certificates; unresolved stays unresolved.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Dependencies {
    pub positive: Vec<NodeRef>,
    pub negative: Vec<NodeRef>,
    pub reads: Vec<NodeRef>,
    pub certificates: Vec<NodeRef>,
    pub unresolved: Vec<NodeRef>,
}

impl Dependencies {
    pub fn to_json(&self) -> Value {
        obj(vec![
            ("positive", arr(&self.positive, NodeRef::to_json)),
            ("negative", arr(&self.negative, NodeRef::to_json)),
            ("reads", arr(&self.reads, NodeRef::to_json)),
            ("certificates", arr(&self.certificates, NodeRef::to_json)),
            ("unresolved", arr(&self.unresolved, NodeRef::to_json)),
        ])
    }
}

impl AggregateKind {
    pub fn from_json(v: &Value) -> R<AggregateKind> {
        let f = record(v, "AggregateKind", &["kind"])?;
        variant(f[0], "kind", AggregateKind::parse)
    }

    pub fn to_json(&self) -> Value {
        obj(vec![("kind", self.json())])
    }
}

impl ChoosePolicy {
    pub fn from_json(v: &Value) -> R<ChoosePolicy> {
        let f = record(v, "ChoosePolicy", &["policy"])?;
        variant(f[0], "policy", ChoosePolicy::parse)
    }

    pub fn to_json(&self) -> Value {
        obj(vec![("policy", self.json())])
    }
}

/// ScalarFact: an aggregate's answer; a count without the domain's closure is a lower bound (exact false).
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ScalarFact {
    pub kind: AggregateKind,
    pub value: String,
    pub exact: bool,
    pub domain: DomainRef,
    pub certificate: Option<String>,
}

impl ScalarFact {
    pub fn to_json(&self) -> Value {
        obj(vec![
            ("kind", self.kind.to_json()),
            ("value", sv(&self.value)),
            ("exact", Value::Bool(self.exact)),
            ("domain", self.domain.to_json()),
            ("certificate", onull(&self.certificate)),
        ])
    }
}

/// OrderedGroup: a group in a declared order.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct OrderedGroup {
    pub key: Vec<Capture>,
    pub members: OrderedRelation,
}

impl OrderedGroup {
    pub fn from_json(v: &Value, env: &Env<'_>) -> R<OrderedGroup> {
        let f = record(v, "OrderedGroup", &["key", "members"])?;
        Ok(OrderedGroup {
            key: list(f[0], Capture::from_json).map_err(|e| format!("key {e}"))?,
            members: OrderedRelation::from_json(f[1], env).map_err(|e| format!("members: {e}"))?,
        })
    }

    pub fn to_json(&self) -> Value {
        obj(vec![("key", arr(&self.key, Capture::to_json)), ("members", self.members.to_json())])
    }
}

/// InventoryRef: a producer-bound inventory or selector.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct InventoryRef {
    pub producer: String,
    pub selector: Vec<Predicate>,
    pub snapshot: String,
}

impl InventoryRef {
    pub fn from_json(v: &Value) -> R<InventoryRef> {
        let f = record(v, "InventoryRef", &["producer", "selector", "snapshot"])?;
        Ok(InventoryRef {
            producer: pat(f[0], "producer", IDENT)?,
            selector: list(f[1], Predicate::from_json).map_err(|e| format!("selector {e}"))?,
            snapshot: pat(f[2], "snapshot", IDENT)?,
        })
    }

    pub fn to_json(&self) -> Value {
        obj(vec![
            ("producer", sv(&self.producer)),
            ("selector", arr(&self.selector, Predicate::to_json)),
            ("snapshot", sv(&self.snapshot)),
        ])
    }
}

/// Worklist: closure needs it empty and not truncated.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Worklist {
    pub pending: Vec<NodeRef>,
    pub truncated: bool,
}

impl Worklist {
    pub fn from_json(v: &Value) -> R<Worklist> {
        let f = record(v, "Worklist", &["pending", "truncated"])?;
        Ok(Worklist {
            pending: list(f[0], NodeRef::from_json).map_err(|e| format!("pending {e}"))?,
            truncated: flag(f[1], "truncated")?,
        })
    }

    pub fn to_json(&self) -> Value {
        obj(vec![("pending", arr(&self.pending, NodeRef::to_json)), ("truncated", Value::Bool(self.truncated))])
    }
}

/// JoinPredicate: a typed join predicate.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct JoinPredicate {
    pub left: IdentityKey,
    pub right: IdentityKey,
}

impl JoinPredicate {
    pub fn from_json(v: &Value) -> R<JoinPredicate> {
        let f = record(v, "JoinPredicate", &["left", "right"])?;
        Ok(JoinPredicate { left: IdentityKey::from_json(f[0])?, right: IdentityKey::from_json(f[1])? })
    }

    pub fn to_json(&self) -> Value {
        obj(vec![("left", self.left.to_json()), ("right", self.right.to_json())])
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::eval::lookup::Record;

    #[test]
    fn relation_applies_lookup_fills_in_document_order_to_selected_facts() {
        let fact = |id: &str, kind: &str| Fact {
            id: id.to_string(),
            kind: kind.to_string(),
            status: Status::Known,
            reason: None,
            certificate: None,
            evidence: Vec::new(),
            producer: "fixture".to_string(),
            values: vec![("written".to_string(), FactValue::Bool(true))],
        };
        let facts = [fact("a", "fixture.selected"), fact("b", "fixture.other"), fact("c", "fixture.selected")];
        let fill = |index: usize, name: &str| Fill {
            fact: index,
            asker: facts[index].id.clone(),
            name: name.to_string(),
            value: FactValue::Null,
            record: Record::Ids(Vec::new()),
        };
        let fills = [fill(0, "second"), fill(0, "first"), fill(1, "not_selected"), fill(2, "last")];
        let mut env = Env { kinds: vec![("items".to_string(), "fixture.selected".to_string())],
                            facts: &facts, fills: &fills };
        let selected = resolve(&sv("items"), &env).unwrap();
        assert_eq!(selected.iter().map(|f| f.id.as_str()).collect::<Vec<_>>(), ["a", "c"]);
        assert_eq!(selected[0].values.iter().map(|(name, _)| name.as_str()).collect::<Vec<_>>(),
                   ["written", "second", "first"]);
        assert_eq!(selected[1].values.iter().map(|(name, _)| name.as_str()).collect::<Vec<_>>(),
                   ["written", "last"]);
        env.fills = &[];
        assert_eq!(resolve(&sv("items"), &env).unwrap(), [facts[0].clone(), facts[2].clone()]);
    }
}
