//! The declaration check: the function `check` of grammar/DeclCheck.lean, over the declaration's bytes and one stack's
//! rows handed in as an argument. It is total over every value and every list of rows `rowOf` gives, and refuses
//! nothing of its own: every stop is the entry's (kernel/src/declaration_entry.rs), at load, before it is called, but
//! for the declaration's parse refusal, which `check` returns as `parse_unique`'s and the entry turns into its stop. It
//! opens no file, keeps no state and reads no tree. The declaration is read by `json::parse_unique` on the bytes as
//! handed in, so an object that names a member twice is that reader's refusal before any row runs. Each definition
//! below names the Lean definition it computes.

use crate::json::{self, ParseError, Value};
use std::cmp::Ordering;
pub(crate) mod text_place;

/// `JType`.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub(crate) enum JType {
    Null,
    Boolean,
    Integer,
    String,
    Array,
    Object,
}

impl JType {
    pub(crate) fn word(self) -> &'static str {
        match self {
            JType::Null => "null",
            JType::Boolean => "boolean",
            JType::Integer => "integer",
            JType::String => "string",
            JType::Array => "array",
            JType::Object => "object",
        }
    }
    fn of_name(s: &str) -> Option<JType> {
        match s {
            "null" => Some(JType::Null),
            "boolean" => Some(JType::Boolean),
            "integer" => Some(JType::Integer),
            "string" => Some(JType::String),
            "array" => Some(JType::Array),
            "object" => Some(JType::Object),
            _ => None,
        }
    }
}

/// `typeOf`.
fn type_of(v: &Value) -> JType {
    match v {
        Value::Null => JType::Null,
        Value::Bool(_) => JType::Boolean,
        Value::Int(_) => JType::Integer,
        Value::Str(_) => JType::String,
        Value::Arr(_) => JType::Array,
        Value::Obj(_) => JType::Object,
    }
}

/// `Seg`.
#[derive(Clone, PartialEq, Eq, Debug)]
pub(crate) enum Seg {
    Index(usize),
    Member,
    Name(String),
}

/// `Step`.
#[derive(Clone, PartialEq, Eq, Debug)]
pub(crate) enum Step {
    Name(String),
    EveryItem,
    EveryMember,
}

/// `Pattern`.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub(crate) enum Pattern {
    DottedName16,
    Identifier64,
    Identifier128,
    TextColonLine,
    RelativePath256Line7,
    QualifiedNameHyphenHead,
    NameDotHyphen64,
    RelativePath256,
    Label128,
    UnrootedNoBackslash,
    StartsWithSlash,
    Label64,
    LabelPlus64,
    LowerPairAfterFixedPrefix,
    Digits,
    VersionText64,
    VersionRange8,
    RootedNoSpace256,
    NameDotHyphen164,
    NameColon64,
    DottedNameHyphenHead16,
    LowerIdentifier32,
    UpperIdentifier64,
    PythonFileLine,
}

/// `Keyword`.
#[derive(Clone, Debug)]
pub(crate) enum Keyword {
    JsonType(Vec<JType>),
    Equals(Value),
    MemberOf(Vec<Value>),
    HasKey(String),
    KeysWithin(Vec<String>),
    MapNames(usize),
    KeysByValueOf(String, Vec<(String, (Vec<String>, Vec<String>))>),
    NullOnlyWhenEquals(String, String, Value),
    MinLength(usize),
    MaxLength(usize),
    Matches(Pattern),
    MinItems(usize),
    MaxItems(usize),
    UniqueItems,
    MinInteger(String),
    MaxInteger(String),
    MaxMembers(usize),
    /// `itemsWithinMember`: the pairs (list, of), in the order written.
    ItemsWithinMember(Vec<(String, String)>),
    /// `itemsApart`: list, within, apart (in the order written).
    ItemsApart(String, String, Vec<String>),
    /// `nonemptyWhenNonempty`: member, when.
    NonemptyWhenNonempty(String, String),
    /// `oneKeyOf`.
    OneKeyOf(Vec<String>),
    /// `fixedOrOneList`: fixed, member, min, max.
    FixedOrOneList(String, String, usize, usize),
}

impl Keyword {
    /// `Keyword.rank`.
    fn rank(&self) -> u32 {
        match self {
            Keyword::JsonType(_) => 1,
            Keyword::Equals(_) => 2,
            Keyword::MemberOf(_) => 3,
            Keyword::HasKey(_) => 4,
            Keyword::KeysWithin(_) => 5,
            Keyword::MapNames(_) => 6,
            Keyword::KeysByValueOf(_, _) => 7,
            Keyword::NullOnlyWhenEquals(_, _, _) => 8,
            Keyword::MinLength(_) => 9,
            Keyword::MaxLength(_) => 10,
            Keyword::Matches(_) => 11,
            Keyword::MinItems(_) => 12,
            Keyword::MaxItems(_) => 13,
            Keyword::UniqueItems => 14,
            Keyword::MinInteger(_) => 15,
            Keyword::MaxInteger(_) => 16,
            Keyword::MaxMembers(_) => 17,
            Keyword::ItemsWithinMember(_) => 18,
            Keyword::ItemsApart(_, _, _) => 19,
            Keyword::NonemptyWhenNonempty(_, _) => 20,
            Keyword::OneKeyOf(_) => 21,
            Keyword::FixedOrOneList(_, _, _, _) => 22,
        }
    }
    /// `Keyword.name`.
    fn name(&self) -> &'static str {
        match self {
            Keyword::JsonType(_) => "json_type",
            Keyword::Equals(_) => "equals",
            Keyword::MemberOf(_) => "member_of",
            Keyword::HasKey(_) => "has_key",
            Keyword::KeysWithin(_) => "keys_within",
            Keyword::MapNames(_) => "map_names",
            Keyword::KeysByValueOf(_, _) => "keys_by_value_of",
            Keyword::NullOnlyWhenEquals(_, _, _) => "null_only_when_equals",
            Keyword::MinLength(_) => "min_length",
            Keyword::MaxLength(_) => "max_length",
            Keyword::Matches(_) => "matches",
            Keyword::MinItems(_) => "min_items",
            Keyword::MaxItems(_) => "max_items",
            Keyword::UniqueItems => "unique_items",
            Keyword::MinInteger(_) => "min_integer",
            Keyword::MaxInteger(_) => "max_integer",
            Keyword::MaxMembers(_) => "max_members",
            Keyword::ItemsWithinMember(_) => "items_within_member",
            Keyword::ItemsApart(_, _, _) => "items_apart",
            Keyword::NonemptyWhenNonempty(_, _) => "nonempty_when_nonempty",
            Keyword::OneKeyOf(_) => "one_key_of",
            Keyword::FixedOrOneList(_, _, _, _) => "fixed_or_one_list",
        }
    }
    /// `Keyword.carriesMember`.
    fn carries_member(&self) -> bool {
        matches!(self, Keyword::KeysWithin(_) | Keyword::MapNames(_) | Keyword::KeysByValueOf(_, _))
    }
    /// `Keyword.tailNames`: the names a keyword adds to a pointer. A definition the Lean's statements name
    /// (`copy_bounded`), not a part of `check`: `hits` below adds exactly these names; no call of `check` reads it.
    #[allow(dead_code)]
    pub(crate) fn tail_names(&self) -> Vec<&str> {
        match self {
            Keyword::HasKey(k) => vec![k.as_str()],
            Keyword::KeysByValueOf(_, table) => table.iter().flat_map(|e| e.1 .0.iter().map(|k| k.as_str())).collect(),
            Keyword::NullOnlyWhenEquals(a, _, _) => vec![a.as_str()],
            Keyword::ItemsWithinMember(ps) => ps.iter().map(|p| p.0.as_str()).collect(),
            Keyword::ItemsApart(a, _, _) => vec![a.as_str()],
            Keyword::NonemptyWhenNonempty(a, _) => vec![a.as_str()],
            _ => Vec::new(),
        }
    }
}

/// `Row`.
#[derive(Clone, Debug)]
pub(crate) struct Row {
    pub(crate) steps: Vec<Step>,
    pub(crate) kw: Keyword,
    pub(crate) name: &'static str,
    pub(crate) rank: u32,
    pub(crate) expected: String,
}

/// `DRefusal`: these seven fields and no other.
#[derive(Clone, PartialEq, Eq, Debug)]
pub(crate) struct Refusal {
    pub(crate) pointer: Vec<Seg>,
    pub(crate) rank: u32,
    pub(crate) keyword: &'static str,
    pub(crate) expected: String,
    pub(crate) actual_type: Option<JType>,
    pub(crate) member: Option<String>,
    pub(crate) member_cut: bool,
}

/// `Hit`.
struct Hit {
    tail: Vec<Seg>,
    member: Option<String>,
    actual: Option<JType>,
}

/// `DKeyed`: the refusal with the whole member name the order reads.
struct Keyed {
    refusal: Refusal,
    member_whole: Option<String>,
}

/// `cap`.
const CAP: usize = 64;

/// `takeBytes cap` and `cut`.
pub(crate) fn cut(s: &str) -> (String, bool) {
    if s.len() <= CAP {
        return (s.to_string(), false);
    }
    let mut out = String::new();
    let mut left = CAP;
    for c in s.chars() {
        let n = c.len_utf8();
        if n > left {
            break;
        }
        out.push(c);
        left = left.saturating_sub(n);
    }
    (out, true)
}

/// `intOf` compared: two integers as the reader's decimal text (no leading zero, "-0" read as "0").
fn int_cmp(a: &str, b: &str) -> Ordering {
    let (na, da) = match a.strip_prefix('-') {
        Some(d) => (true, d),
        None => (false, a),
    };
    let (nb, db) = match b.strip_prefix('-') {
        Some(d) => (true, d),
        None => (false, b),
    };
    let mag = da.len().cmp(&db.len()).then_with(|| da.as_bytes().cmp(db.as_bytes()));
    match (na, nb) {
        (false, false) => mag,
        (true, true) => mag.reverse(),
        (true, false) => Ordering::Less,
        (false, true) => Ordering::Greater,
    }
}

/// `lookup`: the first member of that name.
fn lookup<'a>(k: &str, m: &'a [(String, Value)]) -> Option<&'a Value> {
    json::get(m, k)
}

/// `jsonEq`, `arrEq` and `objSub`.
fn json_eq(a: &Value, b: &Value) -> bool {
    match (a, b) {
        (Value::Null, Value::Null) => true,
        (Value::Bool(x), Value::Bool(y)) => x == y,
        (Value::Int(x), Value::Int(y)) => int_cmp(x, y) == Ordering::Equal,
        (Value::Str(x), Value::Str(y)) => x == y,
        (Value::Arr(x), Value::Arr(y)) => x.len() == y.len() && x.iter().zip(y.iter()).all(|(p, q)| json_eq(p, q)),
        (Value::Obj(m), Value::Obj(n)) => {
            m.len() == n.len() && m.iter().all(|(k, v)| lookup(k, n).is_some_and(|w| json_eq(v, w)))
        }
        _ => false,
    }
}

/// `pairwiseDistinct`.
fn pairwise_distinct(a: &[Value]) -> bool {
    a.iter().enumerate().all(|(i, x)| a.iter().skip(i.saturating_add(1)).all(|y| !json_eq(x, y)))
}

/// `places`: each place of the steps in `v`, with its pointer and the member name an every-member step carried.
fn places<'a>(steps: &[Step], p: &[Seg], nm: Option<&'a str>, v: &'a Value, out: &mut Vec<(Vec<Seg>, Option<&'a str>, &'a Value)>) {
    let Some((first, rest)) = steps.split_first() else {
        out.push((p.to_vec(), nm, v));
        return;
    };
    match (first, v) {
        (Step::Name(k), Value::Obj(m)) => {
            if let Some(x) = lookup(k, m) {
                let mut q = p.to_vec();
                q.push(Seg::Name(k.clone()));
                places(rest, &q, nm, x, out);
            }
        }
        (Step::EveryItem, Value::Arr(a)) => {
            for (i, x) in a.iter().enumerate() {
                let mut q = p.to_vec();
                q.push(Seg::Index(i));
                places(rest, &q, nm, x, out);
            }
        }
        (Step::EveryMember, Value::Obj(m)) => {
            for (k, x) in m.iter() {
                let mut q = p.to_vec();
                q.push(Seg::Member);
                places(rest, &q, Some(k.as_str()), x, out);
            }
        }
        _ => {}
    }
}

fn hit(v: &Value) -> Vec<Hit> {
    vec![Hit { tail: Vec::new(), member: None, actual: Some(type_of(v)) }]
}

fn absent_at(k: &str) -> Hit {
    Hit { tail: vec![Seg::Name(k.to_string())], member: None, actual: None }
}

/// `arrItems`: the items of a member that is an array, and none where it is absent or of another type.
fn arr_items(v: Option<&Value>) -> &[Value] {
    match v {
        Some(Value::Arr(ys)) => ys,
        _ => &[],
    }
}

/// `apartValues`: an array's items, any other value itself, and none where the member is absent.
fn apart_values(v: Option<&Value>) -> &[Value] {
    match v {
        Some(Value::Arr(ys)) => ys,
        Some(y) => std::slice::from_ref(y),
        None => &[],
    }
}

/// `itemHits`'s hit at the item `i` of the array member `a`. `itemHits` itself is the walk at each caller: the items
/// of `a` (`arr_items`, none where `a` is absent or not an array), in the order of the indexes, filtered by `bad`.
fn item_hit(a: &str, i: usize, x: &Value) -> Hit {
    Hit { tail: vec![Seg::Name(a.to_string()), Seg::Index(i)], member: None, actual: Some(type_of(x)) }
}

/// `jsonEq x` held of some item of `ys` (`List.any (jsonEq x)`).
fn any_eq(ys: &[Value], x: &Value) -> bool {
    ys.iter().any(|y| json_eq(x, y))
}

/// `fixedOrOneListOk`: of strings, the string `s`; of objects, an object whose one member is `k`, an array of `lo`
/// to `hi` items; every value of another type.
fn fixed_or_one_list_ok(s: &str, k: &str, lo: usize, hi: usize, v: &Value) -> bool {
    match v {
        Value::Str(t) => t == s,
        Value::Obj(m) => match m.as_slice() {
            [(k2, Value::Arr(xs))] => k2 == k && lo <= xs.len() && xs.len() <= hi,
            _ => false,
        },
        _ => true,
    }
}

/// `hits`.
fn hits(kw: &Keyword, v: &Value) -> Vec<Hit> {
    match (kw, v) {
        (Keyword::JsonType(ts), _) => if ts.contains(&type_of(v)) { Vec::new() } else { hit(v) },
        (Keyword::Equals(c), _) => if json_eq(v, c) { Vec::new() } else { hit(v) },
        (Keyword::MemberOf(cs), _) => if cs.iter().any(|c| json_eq(v, c)) { Vec::new() } else { hit(v) },
        (Keyword::HasKey(k), Value::Obj(m)) => if lookup(k, m).is_some() { Vec::new() } else { vec![absent_at(k)] },
        (Keyword::KeysWithin(ks), Value::Obj(m)) => m
            .iter()
            .filter(|(k, _)| !ks.contains(k))
            .map(|(k, x)| Hit { tail: Vec::new(), member: Some(k.clone()), actual: Some(type_of(x)) })
            .collect(),
        (Keyword::MapNames(n), Value::Obj(m)) => m
            .iter()
            .filter(|(k, _)| k.len() > *n)
            .map(|(k, x)| Hit { tail: Vec::new(), member: Some(k.clone()), actual: Some(type_of(x)) })
            .collect(),
        (Keyword::KeysByValueOf(tag, table), Value::Obj(m)) => {
            let Some(Value::Str(t)) = lookup(tag, m) else { return Vec::new() };
            let Some((_, (req, adm))) = table.iter().find(|(name, _)| name == t) else { return Vec::new() };
            let mut out: Vec<Hit> = req.iter().filter(|k| lookup(k, m).is_none()).map(|k| absent_at(k)).collect();
            out.extend(
                m.iter()
                    .filter(|(k, _)| !adm.contains(k))
                    .map(|(k, x)| Hit { tail: Vec::new(), member: Some(k.clone()), actual: Some(type_of(x)) }),
            );
            out
        }
        (Keyword::NullOnlyWhenEquals(a, b, lit), Value::Obj(m)) => match lookup(a, m) {
            Some(Value::Null) => match lookup(b, m) {
                Some(w) if json_eq(w, lit) => Vec::new(),
                _ => vec![Hit { tail: vec![Seg::Name(a.clone())], member: None, actual: Some(JType::Null) }],
            },
            _ => Vec::new(),
        },
        (Keyword::MinLength(n), Value::Str(s)) => if s.chars().count() < *n { hit(v) } else { Vec::new() },
        (Keyword::MaxLength(n), Value::Str(s)) => if s.chars().count() > *n { hit(v) } else { Vec::new() },
        (Keyword::Matches(p), Value::Str(s)) => if admits(*p, s) { Vec::new() } else { hit(v) },
        (Keyword::MinItems(n), Value::Arr(a)) => if a.len() < *n { hit(v) } else { Vec::new() },
        (Keyword::MaxItems(n), Value::Arr(a)) => if a.len() > *n { hit(v) } else { Vec::new() },
        (Keyword::UniqueItems, Value::Arr(a)) => if pairwise_distinct(a) { Vec::new() } else { hit(v) },
        (Keyword::MinInteger(i), Value::Int(s)) => if int_cmp(s, i) == Ordering::Less { hit(v) } else { Vec::new() },
        (Keyword::MaxInteger(i), Value::Int(s)) => if int_cmp(s, i) == Ordering::Greater { hit(v) } else { Vec::new() },
        (Keyword::MaxMembers(n), Value::Obj(m)) => if m.len() > *n { hit(v) } else { Vec::new() },
        (Keyword::ItemsWithinMember(ps), Value::Obj(m)) => ps
            .iter()
            .flat_map(|(a, c)| {
                arr_items(lookup(a, m))
                    .iter()
                    .enumerate()
                    .filter(|(_, x)| !any_eq(arr_items(lookup(c, m)), x))
                    .map(|(i, x)| item_hit(a, i, x))
            })
            .collect(),
        (Keyword::ItemsApart(a, c, bs), Value::Obj(m)) => arr_items(lookup(a, m))
            .iter()
            .enumerate()
            .filter(|(_, x)| any_eq(arr_items(lookup(c, m)), x) && bs.iter().any(|b| any_eq(apart_values(lookup(b, m)), x)))
            .map(|(i, x)| item_hit(a, i, x))
            .collect(),
        (Keyword::NonemptyWhenNonempty(a, b), Value::Obj(m)) => match (lookup(b, m), lookup(a, m)) {
            (Some(Value::Arr(w)), Some(Value::Arr(e))) if !w.is_empty() && e.is_empty() => {
                vec![Hit { tail: vec![Seg::Name(a.clone())], member: None, actual: Some(JType::Array) }]
            }
            _ => Vec::new(),
        },
        (Keyword::OneKeyOf(ks), Value::Obj(m)) => {
            if ks.iter().filter(|k| lookup(k, m).is_some()).count() == 1 { Vec::new() } else { hit(v) }
        }
        (Keyword::FixedOrOneList(s, k, lo, hi), _) => {
            if fixed_or_one_list_ok(s, k, *lo, *hi, v) { Vec::new() } else { hit(v) }
        }
        _ => Vec::new(),
    }
}

/// `refusalOf` with `keyedOf`.
fn keyed_of(r: &Row, p: &[Seg], place_member: Option<&str>, h: Hit) -> Keyed {
    let whole: Option<String> = match h.member {
        Some(k) => Some(k),
        None => place_member.map(|k| k.to_string()),
    };
    let m = whole.as_deref().map(cut);
    let mut pointer = p.to_vec();
    pointer.extend(h.tail);
    Keyed {
        refusal: Refusal {
            pointer,
            rank: r.rank,
            keyword: r.name,
            expected: r.expected.clone(),
            actual_type: h.actual,
            member: m.as_ref().map(|x| x.0.clone()),
            member_cut: m.is_some_and(|x| x.1),
        },
        member_whole: whole,
    }
}

/// `segLt`, as an order.
fn seg_cmp(a: &Seg, b: &Seg) -> Ordering {
    match (a, b) {
        (Seg::Index(x), Seg::Index(y)) => x.cmp(y),
        (Seg::Index(_), _) => Ordering::Less,
        (_, Seg::Index(_)) => Ordering::Greater,
        (Seg::Member, Seg::Member) => Ordering::Equal,
        (Seg::Member, Seg::Name(_)) => Ordering::Less,
        (Seg::Name(_), Seg::Member) => Ordering::Greater,
        (Seg::Name(x), Seg::Name(y)) => x.as_bytes().cmp(y.as_bytes()),
    }
}

/// `refusalLe`: the pointer (`ptrLt`), then the rank, then the whole member name (`memLt`, none first).
fn keyed_cmp(x: &Keyed, y: &Keyed) -> Ordering {
    let mut ptr = Ordering::Equal;
    for (a, b) in x.refusal.pointer.iter().zip(y.refusal.pointer.iter()) {
        ptr = seg_cmp(a, b);
        if ptr != Ordering::Equal {
            break;
        }
    }
    let ptr = ptr.then_with(|| x.refusal.pointer.len().cmp(&y.refusal.pointer.len()));
    let mem = match (&x.member_whole, &y.member_whole) {
        (None, None) => Ordering::Equal,
        (None, Some(_)) => Ordering::Less,
        (Some(_), None) => Ordering::Greater,
        (Some(a), Some(b)) => a.as_bytes().cmp(b.as_bytes()),
    };
    ptr.then_with(|| x.refusal.rank.cmp(&y.refusal.rank)).then(mem)
}

/// `check` over the parsed value: `ordered` (every row, place and hit, then a stable sort by `refusalLe`), each
/// refusal handed on without the whole member name.
pub(crate) fn check_value(d: &Value, rows: &[Row]) -> Vec<Refusal> {
    let mut all: Vec<Keyed> = Vec::new();
    for r in rows {
        let mut ps = Vec::new();
        places(&r.steps, &[], None, d, &mut ps);
        for (p, nm, v) in ps {
            for h in hits(&r.kw, v) {
                all.push(keyed_of(r, &p, nm, h));
            }
        }
    }
    all.sort_by(keyed_cmp);
    all.into_iter().map(|k| k.refusal).collect()
}

/// The checker: the declaration's bytes read by `json::parse_unique` (grammar/K1Json.lean's `parseUnique`), a stop where it
/// refuses them, else `check` over the value and the rows handed in.
pub(crate) fn check(declaration: &[u8], rows: &[Row]) -> Result<Vec<Refusal>, ParseError> {
    let d = json::parse_unique(declaration)?;
    Ok(check_value(&d, rows))
}

/// The three conditions of `wellFormed`, each as found on the rows, in the Lean's order (a function, not a stop).
pub(crate) fn well_formed(rows: &[Row]) -> [bool; 3] {
    let every = |s: &Step| *s == Step::EveryMember;
    let one = rows.iter().all(|r| r.steps.iter().filter(|s| every(s)).count() <= 1);
    let two = rows.iter().all(|r| !r.steps.iter().any(every) || !r.kw.carries_member());
    let three = rows.iter().all(|a| {
        rows.iter().all(|b| {
            let both_has = matches!((&a.kw, &b.kw), (Keyword::HasKey(x), Keyword::HasKey(y)) if x != y);
            a.steps != b.steps || a.kw.rank() != b.kw.rank() || both_has || same_row(a, b)
        })
    });
    [one, two, three]
}

/// Two values one value of Lean's `Value` (insertion order and integer text kept), by the ordered writer's bytes.
fn same_value(a: &Value, b: &Value) -> bool {
    json::ordered(a) == json::ordered(b)
}

fn same_values(a: &[Value], b: &[Value]) -> bool {
    a.len() == b.len() && a.iter().zip(b.iter()).all(|(x, y)| same_value(x, y))
}

/// `Keyword`'s equality.
fn same_keyword(a: &Keyword, b: &Keyword) -> bool {
    match (a, b) {
        (Keyword::JsonType(x), Keyword::JsonType(y)) => x == y,
        (Keyword::Equals(x), Keyword::Equals(y)) => same_value(x, y),
        (Keyword::MemberOf(x), Keyword::MemberOf(y)) => same_values(x, y),
        (Keyword::HasKey(x), Keyword::HasKey(y)) => x == y,
        (Keyword::KeysWithin(x), Keyword::KeysWithin(y)) => x == y,
        (Keyword::MapNames(x), Keyword::MapNames(y)) => x == y,
        (Keyword::KeysByValueOf(t, x), Keyword::KeysByValueOf(u, y)) => t == u && x == y,
        (Keyword::NullOnlyWhenEquals(p, q, x), Keyword::NullOnlyWhenEquals(r, s, y)) => p == r && q == s && same_value(x, y),
        (Keyword::MinLength(x), Keyword::MinLength(y)) => x == y,
        (Keyword::MaxLength(x), Keyword::MaxLength(y)) => x == y,
        (Keyword::Matches(x), Keyword::Matches(y)) => x == y,
        (Keyword::MinItems(x), Keyword::MinItems(y)) => x == y,
        (Keyword::MaxItems(x), Keyword::MaxItems(y)) => x == y,
        (Keyword::UniqueItems, Keyword::UniqueItems) => true,
        (Keyword::MinInteger(x), Keyword::MinInteger(y)) => x == y,
        (Keyword::MaxInteger(x), Keyword::MaxInteger(y)) => x == y,
        (Keyword::MaxMembers(x), Keyword::MaxMembers(y)) => x == y,
        (Keyword::ItemsWithinMember(x), Keyword::ItemsWithinMember(y)) => x == y,
        (Keyword::ItemsApart(p, q, x), Keyword::ItemsApart(r, s, y)) => p == r && q == s && x == y,
        (Keyword::NonemptyWhenNonempty(p, q), Keyword::NonemptyWhenNonempty(r, s)) => p == r && q == s,
        (Keyword::OneKeyOf(x), Keyword::OneKeyOf(y)) => x == y,
        (Keyword::FixedOrOneList(p, q, a, b), Keyword::FixedOrOneList(r, s, c, d)) => p == r && q == s && a == c && b == d,
        _ => false,
    }
}

/// `Row`'s equality.
fn same_row(a: &Row, b: &Row) -> bool {
    a.steps == b.steps && same_keyword(&a.kw, &b.kw) && a.name == b.name && a.rank == b.rank && a.expected == b.expected
}

// ---- the rows: `FileRow`, `Keyword.ofFile` and `rowOf` ----

fn str_of(v: &Value) -> Option<String> {
    v.as_str().map(|s| s.to_string())
}

fn strs_of(v: &Value) -> Option<Vec<String>> {
    match v {
        Value::Arr(a) => a.iter().map(str_of).collect(),
        _ => None,
    }
}

/// `natOf`: an integer at least 0 (one past `usize::MAX` reads as `usize::MAX`, which no length reaches).
fn nat_of(v: &Value) -> Option<usize> {
    match v {
        Value::Int(s) if !s.starts_with('-') => Some(s.parse::<usize>().unwrap_or(usize::MAX)),
        _ => None,
    }
}

/// `natOf`'s text: the reader's decimal text of an integer at least 0, compared by `int_cmp` and never parsed.
fn nat_text(v: &Value) -> Option<&str> {
    match v {
        Value::Int(s) if !s.starts_with('-') => Some(s.as_str()),
        _ => None,
    }
}

/// No name twice (`List.Nodup`).
fn nodup(ks: &[&str]) -> bool {
    ks.iter().enumerate().all(|(i, k)| ks.iter().skip(i.saturating_add(1)).all(|j| j != k))
}

/// `itemsWithinMemberLit`: its pairs (list, of) in the order written; none where a `list` name stands twice.
fn items_within_member_lit(lit: &Value) -> Option<Keyword> {
    let Value::Arr(a) = lit else { return None };
    let ps = a
        .iter()
        .map(|e| Some((e.get("list").and_then(str_of)?, e.get("of").and_then(str_of)?)))
        .collect::<Option<Vec<_>>>()?;
    let names: Vec<&str> = ps.iter().map(|p| p.0.as_str()).collect();
    if nodup(&names) { Some(Keyword::ItemsWithinMember(ps)) } else { None }
}

/// `oneKeyOfLit`: its names in the order written; none where it holds fewer than two names or a name twice.
fn one_key_of_lit(lit: &Value) -> Option<Keyword> {
    let ks = strs_of(lit)?;
    let names: Vec<&str> = ks.iter().map(|k| k.as_str()).collect();
    if names.len() >= 2 && nodup(&names) { Some(Keyword::OneKeyOf(ks)) } else { None }
}

/// `fixedOrOneListLit`: an object of the four members `fixed`, `member`, `min` and `max` and no other, `fixed` and
/// `member` strings, `min` and `max` naturals; none where a member is not of that form, another member stands, or
/// `min` is above `max` (compared as the reader's decimal text, before `nat_of`).
fn fixed_or_one_list_lit(lit: &Value) -> Option<Keyword> {
    let s = lit.get("fixed").and_then(str_of)?;
    let k = lit.get("member").and_then(str_of)?;
    let lo = lit.get("min")?;
    let hi = lit.get("max")?;
    let (lo_text, hi_text) = (nat_text(lo)?, nat_text(hi)?);
    let Value::Obj(m) = lit else { return None };
    if m.len() == 4 && int_cmp(lo_text, hi_text) != Ordering::Greater {
        Some(Keyword::FixedOrOneList(s, k, nat_of(lo)?, nat_of(hi)?))
    } else {
        None
    }
}

pub(crate) fn pattern_of(s: &str) -> Option<Pattern> {
    Some(match s {
        "dotted_name_16" => Pattern::DottedName16,
        "identifier_64" => Pattern::Identifier64,
        "identifier_128" => Pattern::Identifier128,
        "text_colon_line" => Pattern::TextColonLine,
        "relative_path_256_line_7" => Pattern::RelativePath256Line7,
        "qualified_name_hyphen_head" => Pattern::QualifiedNameHyphenHead,
        "name_dot_hyphen_64" => Pattern::NameDotHyphen64,
        "relative_path_256" => Pattern::RelativePath256,
        "label_128" => Pattern::Label128,
        "unrooted_no_backslash" => Pattern::UnrootedNoBackslash,
        "starts_with_slash" => Pattern::StartsWithSlash,
        "label_64" => Pattern::Label64,
        "label_plus_64" => Pattern::LabelPlus64,
        "lower_pair_after_fixed_prefix" => Pattern::LowerPairAfterFixedPrefix,
        "digits" => Pattern::Digits,
        "version_text_64" => Pattern::VersionText64,
        "version_range_8" => Pattern::VersionRange8,
        "rooted_no_space_256" => Pattern::RootedNoSpace256,
        "name_dot_hyphen_1_64" => Pattern::NameDotHyphen164,
        "name_colon_64" => Pattern::NameColon64,
        "dotted_name_hyphen_head_16" => Pattern::DottedNameHyphenHead16,
        "lower_identifier_32" => Pattern::LowerIdentifier32,
        "upper_identifier_64" => Pattern::UpperIdentifier64,
        "python_file_line" => Pattern::PythonFileLine,
        _ => return None,
    })
}

/// `Keyword.ofFile`.
fn keyword_of_file(kw: &str, lit: &Value) -> Option<Keyword> {
    match kw {
        "json_type" => match lit {
            Value::Arr(a) => a.iter().map(|t| t.as_str().and_then(JType::of_name)).collect::<Option<Vec<_>>>().map(Keyword::JsonType),
            _ => None,
        },
        "equals" => Some(Keyword::Equals(lit.clone())),
        "member_of" => match lit {
            Value::Arr(a) => Some(Keyword::MemberOf(a.clone())),
            _ => None,
        },
        "has_key" => str_of(lit).map(Keyword::HasKey),
        "keys_within" => strs_of(lit).map(Keyword::KeysWithin),
        "map_names" => nat_of(lit).map(Keyword::MapNames),
        "keys_by_value_of" => {
            let tag = lit.get("tag").and_then(str_of)?;
            let Some(Value::Obj(m)) = lit.get("table") else { return None };
            let table = m
                .iter()
                .map(|(t, e)| Some((t.clone(), (e.get("required").and_then(strs_of)?, e.get("admitted").and_then(strs_of)?))))
                .collect::<Option<Vec<_>>>()?;
            Some(Keyword::KeysByValueOf(tag, table))
        }
        "null_only_when_equals" => Some(Keyword::NullOnlyWhenEquals(
            lit.get("member").and_then(str_of)?,
            lit.get("when").and_then(str_of)?,
            lit.get("equals")?.clone(),
        )),
        "min_length" => nat_of(lit).map(Keyword::MinLength),
        "max_length" => nat_of(lit).map(Keyword::MaxLength),
        "matches" => lit.as_str().and_then(pattern_of).map(Keyword::Matches),
        "min_items" => nat_of(lit).map(Keyword::MinItems),
        "max_items" => nat_of(lit).map(Keyword::MaxItems),
        "unique_items" => match lit {
            Value::Bool(true) => Some(Keyword::UniqueItems),
            _ => None,
        },
        "min_integer" => match lit {
            Value::Int(s) => Some(Keyword::MinInteger(s.clone())),
            _ => None,
        },
        "max_integer" => match lit {
            Value::Int(s) => Some(Keyword::MaxInteger(s.clone())),
            _ => None,
        },
        "max_members" => nat_of(lit).map(Keyword::MaxMembers),
        "items_within_member" => items_within_member_lit(lit),
        "items_apart" => Some(Keyword::ItemsApart(
            lit.get("list").and_then(str_of)?,
            lit.get("within").and_then(str_of)?,
            lit.get("apart").and_then(strs_of)?,
        )),
        "nonempty_when_nonempty" => {
            Some(Keyword::NonemptyWhenNonempty(lit.get("member").and_then(str_of)?, lit.get("when").and_then(str_of)?))
        }
        "one_key_of" => one_key_of_lit(lit),
        "fixed_or_one_list" => fixed_or_one_list_lit(lit),
        _ => None,
    }
}

/// `rowOf`.
pub(crate) fn row_of(steps: Vec<Step>, keyword: &str, literal: &Value) -> Option<Row> {
    let kw = keyword_of_file(keyword, literal)?;
    let expected = String::from_utf8_lossy(&json::canonical(literal)).into_owned();
    Some(Row { name: kw.name(), rank: kw.rank(), steps, kw, expected })
}

// ---- the 24 named patterns (`Pattern.admits`), plain functions over the string's scalar values ----

fn is_letter(c: char) -> bool {
    c.is_ascii_alphabetic()
}
fn is_digit(c: char) -> bool {
    c.is_ascii_digit()
}
fn is_lower(c: char) -> bool {
    c.is_ascii_lowercase()
}
fn is_upper(c: char) -> bool {
    c.is_ascii_uppercase()
}
/// `isSpace`.
fn is_space(c: char) -> bool {
    let n = u32::from(c);
    (0x09..=0x0D).contains(&n)
        || (0x1C..=0x20).contains(&n)
        || n == 0x85
        || n == 0xA0
        || n == 0x1680
        || (0x2000..=0x200A).contains(&n)
        || n == 0x2028
        || n == 0x2029
        || n == 0x202F
        || n == 0x205F
        || n == 0x3000
}
/// `headRest`.
fn head_rest(first: fn(char) -> bool, rest: fn(char) -> bool, lo: usize, hi: usize, s: &str) -> bool {
    let mut cs = s.chars();
    let Some(c) = cs.next() else { return false };
    let n = s.chars().count();
    first(c) && cs.all(rest) && lo <= n && n <= hi
}
/// `runOf`.
fn run_of(set: fn(char) -> bool, lo: usize, hi: usize, s: &str) -> bool {
    let n = s.chars().count();
    s.chars().all(set) && lo <= n && n <= hi
}
fn ident_start(c: char) -> bool {
    is_letter(c) || c == '_'
}
fn ident_rest(c: char) -> bool {
    is_letter(c) || is_digit(c) || c == '_'
}
fn identifier(s: &str) -> bool {
    head_rest(ident_start, ident_rest, 1, s.chars().count(), s)
}
fn hyphen_head(s: &str) -> bool {
    head_rest(ident_start, |c| ident_rest(c) || c == '-', 1, s.chars().count(), s)
}
/// `dotted`.
fn dotted(head: fn(&str) -> bool, tail: fn(&str) -> bool, lo: usize, hi: usize, s: &str) -> bool {
    let mut parts = s.split('.');
    let Some(h) = parts.next() else { return false };
    let n = s.split('.').count();
    head(h) && parts.all(tail) && lo <= n && n <= hi
}
fn path_char(c: char) -> bool {
    is_letter(c) || is_digit(c) || "_.-/".contains(c)
}
/// `relPath`.
fn rel_path(n: usize, s: &str) -> bool {
    run_of(path_char, 1, n, s) && !s.starts_with('/') && !s.contains("..")
}
fn label_start(c: char) -> bool {
    is_letter(c) || is_digit(c)
}
fn lower_part(s: &str) -> bool {
    run_of(|c| is_lower(c) || is_digit(c) || c == '-', 1, s.chars().count(), s)
}
/// `versionClause`.
fn version_clause(c: &str) -> bool {
    ["===", "==", "!=", "~=", ">=", "<=", ">", "<"].iter().any(|o| {
        c.strip_prefix(o)
            .is_some_and(|r| head_rest(is_digit, |x| is_letter(x) || is_digit(x) || ".*+!-".contains(x), 1, 32, r))
    })
}

/// `Pattern.admits`.
pub(crate) fn admits(p: Pattern, s: &str) -> bool {
    match p {
        Pattern::DottedName16 => dotted(identifier, identifier, 1, 16, s),
        Pattern::Identifier64 => identifier(s) && s.chars().count() <= 64,
        Pattern::Identifier128 => identifier(s) && s.chars().count() <= 128,
        Pattern::TextColonLine => match s.rsplit_once(':') {
            Some((lhs, d)) => {
                run_of(is_digit, 1, d.chars().count(), d) && !lhs.is_empty() && !lhs.contains('\\')
            }
            None => false,
        },
        Pattern::RelativePath256Line7 => {
            let parts: Vec<&str> = s.split(':').collect();
            match parts.as_slice() {
                [r, d] => rel_path(256, r) && run_of(is_digit, 1, 7, d),
                _ => false,
            }
        }
        Pattern::QualifiedNameHyphenHead => dotted(hyphen_head, identifier, 2, 16, s),
        Pattern::NameDotHyphen64 => head_rest(ident_start, |c| ident_rest(c) || ".-".contains(c), 1, 64, s),
        Pattern::RelativePath256 => rel_path(256, s),
        Pattern::Label128 => head_rest(label_start, |c| label_start(c) || "_.-".contains(c), 1, 128, s),
        Pattern::UnrootedNoBackslash => {
            !s.is_empty() && !s.starts_with('/') && !s.contains('\\') && !s.ends_with('\n')
        }
        Pattern::StartsWithSlash => s.starts_with('/') && !s.ends_with('\n'),
        Pattern::Label64 => head_rest(label_start, |c| label_start(c) || "_.-".contains(c), 1, 64, s),
        Pattern::LabelPlus64 => head_rest(label_start, |c| label_start(c) || "_.+-".contains(c), 1, 64, s),
        Pattern::LowerPairAfterFixedPrefix => match s.strip_prefix("codeauth.") {
            Some(r) => {
                let parts: Vec<&str> = r.split('.').collect();
                matches!(parts.as_slice(), [a, b] if lower_part(a) && lower_part(b))
            }
            None => false,
        },
        Pattern::Digits => run_of(is_digit, 1, s.chars().count(), s),
        Pattern::VersionText64 => head_rest(is_digit, |c| is_letter(c) || is_digit(c) || ".+!-".contains(c), 1, 64, s),
        Pattern::VersionRange8 => {
            let n = s.split(',').count();
            (1..=8).contains(&n) && s.split(',').all(version_clause)
        }
        Pattern::RootedNoSpace256 => head_rest(|c| c == '/', |c| !is_space(c), 1, 256, s),
        Pattern::NameDotHyphen164 => run_of(|c| is_letter(c) || is_digit(c) || "_.-".contains(c), 1, 64, s),
        Pattern::NameColon64 => head_rest(ident_start, |c| ident_rest(c) || ".:-".contains(c), 1, 64, s),
        Pattern::DottedNameHyphenHead16 => dotted(hyphen_head, identifier, 1, 16, s),
        Pattern::LowerIdentifier32 => head_rest(is_lower, |c| is_lower(c) || is_digit(c) || c == '_', 1, 32, s),
        Pattern::UpperIdentifier64 => head_rest(is_upper, |c| is_upper(c) || is_digit(c) || c == '_', 1, 64, s),
        Pattern::PythonFileLine => {
            let parts: Vec<&str> = s.split(':').collect();
            match parts.as_slice() {
                [x, n] => match x.strip_suffix(".py") {
                    Some(stem) => {
                        head_rest(|c| label_start(c) || "_.".contains(c), |c| label_start(c) || "_.-/".contains(c), 1, 255, stem)
                            && head_rest(|c| ('1'..='9').contains(&c), is_digit, 1, 6, n)
                    }
                    None => false,
                },
                _ => false,
            }
        }
    }
}

