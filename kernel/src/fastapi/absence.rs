//! The absence test's reading of a dependency's callee (a def or async def): what the callee's parameters and its
//! first statement hold, each a word of a closed list, for the dependency's operands `carrier_form`,
//! `carrier_default`, `first_test`, `test_body` and `callee_generator` (dependency.rs).
//!
//! THE CARRIER is the callee's one parameter, where it has exactly one: `header`, `cookie` or `query` where that
//! parameter is positional_or_keyword or keyword_only, its annotation is none or the one builtin name `str`, and its
//! default is a call whose callee resolves by its import to the framework's Header, Cookie or Query; `other` for any
//! other parameter list or parameter; `unread` where the default's call or its callee's binding site is not told. `carrier_default` reads the call's arguments: `required` where it
//! has none; `none_literal` or `empty_text` where its one argument (the first positional, or the keyword `default`)
//! is the literal None or the empty text literal; `other` for any other argument list or value (`...`, a name, a
//! keyword besides `default`, a star argument among them); `unread` where an argument's literal is not told;
//! `no_carrier` where the carrier is no Header, Cookie or Query call.
//!
//! THE FIRST TEST is read off the callee's FIRST statement of its own body (index 0 of the body field `body`, owned
//! by no statement): `no_if` where it is no `if`; else Q-ABSENT, the value the `if`'s test takes, over a closed list
//! of written forms of v, the carrier's name (or form 2's header read, body.rs: `V`), for v None and for v the empty text: `not v` (true, true); `v is None`
//! and `v == None` (true, false); `v is not None` and `v != None` (false, true); `v == ""` (false, true) and
//! `v != ""` (true, false) for the empty str literal; `v == S` (false, false) and `v != S`
//! (true, true) for S a non-empty str literal; and `or` / `and` of these, read operand by operand in their written
//! order by short circuit, so that an operand outside the list after one that decides is not read. Where it is true
//! for both, it is taken again at any other non-empty text and at each non-empty text the test writes as a literal
//! (`first_test` below). Its word: `absent_true` (true for the absent values ALONE: false at any other text and at
//! each written literal), `all_but_one_literal` (true for the absent values and for every text but ONE written
//! literal), `none_only` (true for None, false for the empty text), `absent_false` (false for None),
//! `outside_list` (true for both absent values and of neither of the first two forms, or an operand reached is of
//! no form of the list), `no_carrier` where the carrier is read as no carrier, and `unread` where the carrier is
//! not read (`carrier_form` `unread`) or where the comparison fact at the test, or a fact an operand
//! asks, is not known. The carrier's name is a load of a name whose
//! binding site is told and leads to the callee's own parameter binding of that name.
//! THE TEST's BODY: `one_raise` where the `if`'s body (field `body`) is exactly one statement, a Raise that owns
//! nothing, whose syn.exit is of kind `raise` (an exception written, no cause), the `if` has no other branch, AND
//! what follows the `if` in the callee's own body is nothing or one `return` of a literal, the last statement
//! (every other statement holds expressions this reading does not hold); `other` else; `no_if` where the first statement is no `if`; `unread`
//! where a statement or the exit is not known. The `if` is a statement of the callee's own body, so no try, with or
//! loop of the callee encloses that raise. THE TEST's RAISE (`test_raise`): where the body is one raise, what its
//! exception is, by the one refusing-raise reading of these makers (body.rs `refusing_raise`): `refusing`,
//! `other` or `unread`; `no_raise` where the body is no one raise.
//! THE CALLEE's OWN STATEMENT LIST is held whole by this reading itself (`read`), as body.rs holds it at its two
//! places: where the statements the callee's own body owns are not exactly as many as the definition's statement
//! count (one withheld by a gap of one fact stands missing), or the count is not told, `first_test`, `test_body`
//! and `test_raise` read `unread`; the carrier's words, read off the parameters, stand.
//! WHERE A FACT OF THE FILE IS NOT KNOWN: a statement, parameter, call, argument, literal, reference, enclosure,
//! exit or comparison fact of the callee's file that stands not known, or a gap that covers the bindings of the
//! callee's scope, makes every word `unread`: the one not known may be the one the reading would take.
//! `callee_generator` copies syn.definition `is_generator` (null where it is null).
//!
//! Every word OBSERVES a written form but two, `first_test` and `test_body`, each a word for the body's shape made
//! inside this maker over a closed list (the evaluator has no operator that evaluates a test's value); and the
//! dependency's `absence_form` (dependency.rs), which concludes from these words and the dependency's own.

use super::{Facts, Q_COOKIE, Q_HEADER, Q_QUERY, Told, body};
use crate::json::Value;
use crate::trunk::step::{Made, Status, Stop};

/// The kinds this reading asks of the callee's file, each read whole there.
const READ_KINDS: [&str; 9] = [
    "syn.statement",
    "syn.parameter",
    "syn.call",
    "syn.call_argument",
    "syn.literal",
    "syn.reference",
    "syn.enclosure",
    "syn.exit",
    "pysyn.comparison",
];

/// What the absence test reads of one callee.
pub(super) struct Absence {
    pub carrier_form: &'static str,
    pub carrier_default: &'static str,
    pub first_test: &'static str,
    pub test_body: &'static str,
    pub test_raise: &'static str,
    pub generator: Value,
}

impl Absence {
    /// The reading where nothing of the callee is told (a name of it not told, its scope's bindings covered).
    pub(super) fn unread(generator: Value) -> Absence {
        Absence { carrier_form: "unread", carrier_default: "unread", first_test: "unread", test_body: "unread", test_raise: "unread",
                  generator }
    }
}

/// The carrier's form and its default's word, and the carrier's name where it is one.
pub(super) fn carrier<'a>(facts: &Facts<'a>, c: &'a Made) -> Result<(&'static str, &'static str, Option<&'a str>), Stop> {
    let (path, _) = facts.place(c)?;
    // a parameter fact of the file that is not known may be one of this callee's: the list is not told
    for p in facts.of("syn.parameter") {
        if !matches!(p.status, Status::Known) && facts.s(p, "path")? == Some(path) {
            return Ok(("unread", "unread", None));
        }
    }
    let ps = super::parameters(facts, c)?;
    let [p] = ps.as_slice() else { return Ok(("other", "no_carrier", None)) };
    if !matches!(facts.s(p, "parameter_kind")?, Some("positional_or_keyword") | Some("keyword_only"))
        || facts.b(p, "has_default")? != Some(true)
        || facts.s(p, "default_form")? != Some("call")
    {
        return Ok(("other", "no_carrier", None));
    }
    // the annotation: none, or the one builtin name str
    match super::dependency::annotation_form(facts, p)? {
        "none" => {}
        "one_name" => {
            let (pp, pn) = facts.place(p)?;
            let Some(n) = super::one_under(facts, pp, pn, "annotation")? else { return Ok(("unread", "unread", None)) };
            let Some(r) = facts.at("syn.reference", pp, n)? else { return Ok(("unread", "unread", None)) };
            match super::told(facts, r)? {
                Told::Site(bs) => {
                    if facts.s(bs, "target")? != Some("builtin_name") || facts.s(r, "dotted")? != Some("str") {
                        return Ok(("other", "no_carrier", None));
                    }
                }
                Told::NotTold(_) => return Ok(("unread", "unread", None)),
                Told::None => return Ok(("other", "no_carrier", None)),
            }
        }
        _ => return Ok(("other", "no_carrier", None)),
    }
    let Some(id) = facts.s(p, "default")? else { return Ok(("unread", "unread", None)) };
    let Some(call) = body::with_node_id(facts, "syn.call", path, id)? else { return Ok(("unread", "unread", None)) };
    let Some(r) = super::callee(facts, call)? else { return Ok(("other", "no_carrier", None)) };
    if matches!(super::told(facts, r)?, Told::NotTold(_)) {
        return Ok(("unread", "unread", None));
    }
    let form = if super::names(facts, r, &Q_HEADER)? {
        "header"
    } else if super::names(facts, r, &Q_COOKIE)? {
        "cookie"
    } else if super::names(facts, r, &Q_QUERY)? {
        "query"
    } else {
        return Ok(("other", "no_carrier", None));
    };
    Ok((form, default_word(facts, call)?, facts.s(p, "name")?))
}

/// The word of a Header, Cookie or Query call's arguments.
fn default_word(facts: &Facts, call: &Made) -> Result<&'static str, Stop> {
    let (Some(pos), Some(kw)) = (facts.i(call, "positional")?, facts.i(call, "keywords")?) else { return Ok("unread") };
    if facts.b(call, "has_star")? != Some(false) || facts.b(call, "has_double_star")? != Some(false) {
        return Ok("other");
    }
    // the arguments read whole (mod.rs `arguments_whole`): the call known, the facts as many as its two counts
    let Some(args) = super::arguments_whole(facts, call)? else { return Ok("unread") };
    let one = match (pos, kw) {
        (0, 0) => return Ok("required"),
        (1, 0) => args[0],
        (0, 1) if facts.s(args[0], "keyword")? == Some("default") => args[0],
        _ => return Ok("other"),
    };
    if facts.b(one, "is_star")? != Some(false) || facts.b(one, "is_double_star")? != Some(false) {
        return Ok("other");
    }
    if facts.s(one, "form")? != Some("literal") {
        return Ok("other");
    }
    let Some(l) = super::literal_of(facts, one)? else { return Ok("unread") };
    Ok(match facts.s(l, "literal_type")? {
        Some("none") => "none_literal",
        Some("str") => match facts.s(l, "value_str")? {
            Some("") => "empty_text",
            Some(_) => "other",
            None => "unread",
        },
        Some(_) => "other",
        None => "unread",
    })
}

/// THE VALUE v Q-ABSENT READS: the carrier's name `name`, a load bound to the parameter of that name of the
/// callee's scope `scope` (the absence test's road); or FORM 2's HEADER READ (body.rs, forms 2 and 4), a call on
/// the request's headers with the one str literal `key`, the request the guard's parameter `param`.
#[derive(Clone, Copy)]
pub(super) enum V<'v> {
    Name { name: &'v str, scope: &'v str },
    Read { key: &'v str, param: Option<&'v str> },
}

impl V<'_> {
    /// The kind of the fact v is written as at its node.
    fn kind(&self) -> &'static str {
        match self {
            V::Name { .. } => "syn.reference",
            V::Read { .. } => "syn.call",
        }
    }
}

/// Whether the node is v, three ways, None where it is not told: for the carrier's name, a load of that name that
/// leads to the callee's own parameter binding (None where the reference's site, or the binding it leads to, is
/// not told); for form 2's header read, a call that is the header read of the same key (body.rs `reads_header`,
/// None where its receiver's binding or its arguments are not told).
fn is_v(facts: &Facts, path: &str, node: i64, v: V) -> Result<Option<bool>, Stop> {
    let (v, scope) = match v {
        V::Name { name, scope } => (name, scope),
        V::Read { key, param } => {
            let Some(call) = facts.at("syn.call", path, node)? else { return Ok(Some(false)) };
            return body::reads_header(facts, call, param, key);
        }
    };
    let Some(r) = facts.at("syn.reference", path, node)? else { return Ok(Some(false)) };
    if facts.s(r, "form")? != Some("name") || facts.s(r, "context")? != Some("load") || facts.s(r, "dotted")? != Some(v) {
        return Ok(Some(false));
    }
    match super::binding_of(facts, r)? {
        super::Taken::Told(b) => Ok(Some(
            facts.s(b, "construct")? == Some("parameter") && facts.s(b, "scope")? == Some(scope) && facts.s(b, "name")? == Some(v),
        )),
        super::Taken::NotTold(_) => Ok(None),
        super::Taken::None => Ok(Some(false)),
    }
}

/// Why Q-ABSENT gives no value.
enum Q {
    /// An operand reached is of no form of the list.
    Outside,
    /// A fact an operand asks is not known.
    Unread,
}

/// The value Q-ABSENT takes the carrier at: None, the empty text, a non-empty text written as a literal of the
/// test, or ANY OTHER non-empty text (one equal to no literal the test writes).
#[derive(Clone, Copy)]
enum At<'t> {
    None,
    Empty,
    Text(&'t str),
    OtherText,
}

/// Q-ABSENT at a node, for v at one value (`At`). Each non-empty str literal a comparison reached writes is added to
/// `seen`, in no order the words depend on.
fn q_absent<'f>(facts: &Facts<'f>, path: &str, node: i64, v: V, at: At, seen: &mut Vec<&'f str>)
    -> Result<Result<bool, Q>, Stop> {
    // the Python half writes a comparison fact for every test it reads, of whatever form: none is not told
    let Some(c) = facts.at("pysyn.comparison", path, node)? else { return Ok(Err(Q::Unread)) };
    match facts.s(c, "test_form")? {
        Some("not") => {
            let Some(n) = super::one_under(facts, path, node, "operand")? else { return Ok(Err(Q::Unread)) };
            Ok(match is_v(facts, path, n, v)? {
                // `not v`: true for None and the empty text, false for a non-empty text
                Some(true) => Ok(matches!(at, At::None | At::Empty)),
                Some(false) => Err(Q::Outside),
                None => Err(Q::Unread),
            })
        }
        Some("compare") => {
            if facts.i(c, "operators")? != Some(1) {
                return Ok(Err(Q::Outside));
            }
            let (Some(l), Some(r)) = (facts.s(c, "left")?, facts.s(c, "right")?) else { return Ok(Err(Q::Unread)) };
            let Some(left) = body::with_node_id(facts, v.kind(), path, l)? else { return Ok(Err(Q::Outside)) };
            let (_, ln) = facts.place(left)?;
            match is_v(facts, path, ln, v)? {
                Some(true) => {}
                Some(false) => return Ok(Err(Q::Outside)),
                None => return Ok(Err(Q::Unread)),
            }
            let Some(lit) = body::with_node_id(facts, "syn.literal", path, r)? else { return Ok(Err(Q::Outside)) };
            let op = facts.s(c, "first_operator")?;
            let is_none = matches!(at, At::None);
            Ok(match facts.s(lit, "literal_type")? {
                Some("none") => match op {
                    Some("Is") | Some("Eq") => Ok(is_none),
                    Some("IsNot") | Some("NotEq") => Ok(!is_none),
                    _ => Err(Q::Outside),
                },
                // a comparison with the empty text literal: the empty text alone equals it, None does not
                Some("str") => match (facts.s(lit, "value_str")?, op) {
                    (None, _) => Err(Q::Unread),
                    (Some(""), Some(o @ ("Eq" | "NotEq"))) => {
                        let equal = matches!(at, At::Empty);
                        Ok(if o == "Eq" { equal } else { !equal })
                    }
                    // a comparison with a non-empty text literal: neither absent value equals it, nor any other text
                    (Some(s), Some(o @ ("Eq" | "NotEq"))) => {
                        if !seen.contains(&s) {
                            seen.push(s);
                        }
                        let equal = matches!(at, At::Text(t) if t == s);
                        Ok(if o == "Eq" { equal } else { !equal })
                    }
                    _ => Err(Q::Outside),
                },
                _ => Err(Q::Outside),
            })
        }
        Some(form @ ("bool_or" | "bool_and")) => {
            let or = form == "bool_or";
            let mut values = super::under(facts, path, node, "values")?;
            if values.is_empty() {
                return Ok(Err(Q::Unread));
            }
            if values.iter().any(|(_, i)| i.is_none()) {
                return Ok(Err(Q::Unread));
            }
            values.sort_by_key(|(_, i)| i.unwrap_or(0));
            for (n, _) in values {
                match q_absent(facts, path, n, v, at, seen)? {
                    Ok(b) if b == or => return Ok(Ok(or)),
                    Ok(_) => {}
                    Err(q) => return Ok(Err(q)),
                }
            }
            Ok(Ok(!or))
        }
        Some(_) => Ok(Err(Q::Outside)),
        None => Ok(Err(Q::Unread)),
    }
}

/// THE FIRST TEST's WORD: Q-ABSENT taken at None and at the empty text and, where both are true, at any other
/// non-empty text and at each non-empty text the test writes as a literal of a comparison (each literal any of
/// these takings reaches, taken again until no new one is reached). `absent_true` where the test is true for the
/// two absent values ALONE (false at any other text and at each written literal); `all_but_one_literal` where it is
/// true for the two absent values and for every text but ONE written literal (true at any other text, the
/// literals reached exactly one, and false at that one); `outside_list` where the test is true for both absent
/// values and of neither form, or an operand reached at any taking is of no form of the list; `none_only`,
/// `absent_false` as the first two takings give; `unread` where a fact any taking asks is not known.
pub(super) fn first_test(facts: &Facts, path: &str, t: i64, v: V) -> Result<&'static str, Stop> {
    let mut seen: Vec<&str> = Vec::new();
    let mut taken: Vec<Result<bool, Q>> = Vec::new();
    for at in [At::None, At::Empty] {
        taken.push(q_absent(facts, path, t, v, at, &mut seen)?);
    }
    let both = matches!((&taken[0], &taken[1]), (Ok(true), Ok(true)));
    let mut other = None;
    let mut on_literals: Vec<bool> = Vec::new();
    if both {
        let r = q_absent(facts, path, t, v, At::OtherText, &mut seen)?;
        if let Ok(b) = r {
            other = Some(b);
        }
        taken.push(r);
        let mut i = 0;
        while i < seen.len() {
            let s = seen[i];
            let r = q_absent(facts, path, t, v, At::Text(s), &mut seen)?;
            if let Ok(b) = r {
                on_literals.push(b);
            }
            taken.push(r);
            i += 1;
        }
    }
    if taken.iter().any(|r| matches!(r, Err(Q::Unread))) {
        return Ok("unread");
    }
    if taken.iter().any(|r| matches!(r, Err(Q::Outside))) {
        return Ok("outside_list");
    }
    Ok(match (&taken[0], &taken[1]) {
        (Ok(true), Ok(true)) => match other {
            Some(false) if on_literals.iter().all(|b| !b) => "absent_true",
            Some(true) if seen.len() == 1 && on_literals == [false] => "all_but_one_literal",
            _ => "outside_list",
        },
        (Ok(true), Ok(false)) => "none_only",
        _ => "absent_false",
    })
}

/// The absence test's reading of a callee.
pub(super) fn read(facts: &Facts, c: &Made) -> Result<Absence, Stop> {
    let generator = facts.v(c, "is_generator")?.clone();
    let (path, _) = facts.place(c)?;
    let Some(scope) = facts.s(c, "opens")? else { return Ok(Absence::unread(generator)) };
    if facts.bindings_covered(scope, None) {
        return Ok(Absence::unread(generator));
    }
    // a fact of a kind this reading asks that stands not known in the callee's file may be the one it would read
    // (an enclosure, an operand, an argument): nothing of the file is read
    for k in READ_KINDS {
        for f in facts.of(k) {
            if !matches!(f.status, Status::Known) && facts.s(f, "path")? == Some(path) {
                return Ok(Absence::unread(generator));
            }
        }
    }
    let (carrier_form, carrier_default, v) = carrier(facts, c)?;
    let id = facts.id(c)?;
    // THE CALLEE's OWN STATEMENT LIST, HELD WHOLE BY THIS READING ITSELF, as body.rs holds it at its two places: the
    // statements the callee's own body owns (owner_definition the callee, owned by no statement) are exactly as
    // many as the definition's statement count. A list short by a gap of one fact (which the file's own test above
    // passes over), or a count not told, reads every word of the body `unread`: the statement missing may be the
    // first, or one after the test
    let mut own = 0i64;
    for s in facts.of("syn.statement") {
        if facts.s(s, "path")? == Some(path)
            && facts.s(s, "owner_definition")? == Some(id.as_str())
            && matches!(facts.v(s, "owner_statement")?, Value::Null)
        {
            own += 1;
        }
    }
    if facts.i(c, "statements")? != Some(own) {
        return Ok(Absence { carrier_form, carrier_default, first_test: "unread", test_body: "unread", test_raise: "unread", generator });
    }
    // the first statement of the callee's own body
    let mut first = None;
    for s in facts.of("syn.statement") {
        if facts.s(s, "path")? != Some(path) {
            continue;
        }
        if !matches!(s.status, Status::Known) {
            return Ok(Absence { carrier_form, carrier_default, first_test: "unread", test_body: "unread", test_raise: "unread", generator });
        }
        if facts.s(s, "owner_definition")? == Some(id.as_str())
            && matches!(facts.v(s, "owner_statement")?, Value::Null)
            && facts.s(s, "body_field")? == Some("body")
            && facts.i(s, "index")? == Some(0)
        {
            first = Some(*s);
        }
    }
    let Some(s0) = first else {
        return Ok(Absence { carrier_form, carrier_default, first_test: "unread", test_body: "unread", test_raise: "unread", generator });
    };
    if facts.s(s0, "statement_class")? != Some("If") {
        return Ok(Absence { carrier_form, carrier_default, first_test: "no_if", test_body: "no_if", test_raise: "no_raise", generator });
    }
    let (test_body, test_raise) = if_body(facts, path, s0)?;
    // what follows the test in the callee's own body: nothing, or one `return` of a literal, the last statement;
    // any other statement is an expression this reading does not hold, and the body reads `other`
    let test_body = match rest_of_body(facts, path, &id, s0)? {
        Some(true) => test_body,
        Some(false) => "other",
        None => "unread",
    };
    // no carrier's name: where the carrier is not read the test is not read either; `no_carrier` is for a carrier
    // read as a definite word that is no carrier
    let Some(v) = v else {
        let first_test = if carrier_form == "unread" { "unread" } else { "no_carrier" };
        return Ok(Absence { carrier_form, carrier_default, first_test, test_body, test_raise, generator });
    };
    let (_, node) = facts.place(s0)?;
    let Some(t) = super::one_under(facts, path, node, "test")? else {
        return Ok(Absence { carrier_form, carrier_default, first_test: "unread", test_body, test_raise, generator });
    };
    let first_test = first_test(facts, path, t, V::Name { name: v, scope })?;
    Ok(Absence { carrier_form, carrier_default, first_test, test_body, test_raise, generator })
}

/// The words of an `if`'s body: its shape (`one_raise`, `other`, `unread`) and, where it is one raise, what that
/// raise's exception is, by the one refusing-raise reading (body.rs `refusing_raise`: `refusing`, `other`,
/// `unread`); `no_raise` where the body is no one raise.
fn if_body(facts: &Facts, path: &str, s0: &Made) -> Result<(&'static str, &'static str), Stop> {
    let id = facts.id(s0)?;
    let mut body: Vec<&Made> = Vec::new();
    for s in facts.of("syn.statement") {
        if facts.s(s, "path")? == Some(path) && facts.s(s, "owner_statement")? == Some(id.as_str()) {
            // a statement of the `if`'s other branch (field `orelse`) is an expression this reading does not hold
            if facts.s(s, "body_field")? != Some("body") {
                return Ok(("other", "no_raise"));
            }
            body.push(*s);
        }
    }
    let [one] = body.as_slice() else { return Ok(("other", "no_raise")) };
    if facts.s(one, "statement_class")? != Some("Raise") {
        return Ok(("other", "no_raise"));
    }
    let oid = facts.id(one)?;
    for s in facts.of("syn.statement") {
        if facts.s(s, "owner_statement")? == Some(oid.as_str()) {
            return Ok(("other", "no_raise"));
        }
    }
    let (_, node) = facts.place(one)?;
    let Some(exit) = facts.at("syn.exit", path, node)? else { return Ok(("unread", "unread")) };
    if facts.s(exit, "exit_kind")? != Some("raise") {
        return Ok(("other", "no_raise"));
    }
    Ok(("one_raise", body::refusing_raise(facts, path, node)?))
}

/// Whether the callee's own body after its first statement is nothing, or one `return` of a literal that is the
/// last statement: None where a statement or its exit is not known.
fn rest_of_body(facts: &Facts, path: &str, callee: &str, s0: &Made) -> Result<Option<bool>, Stop> {
    let first = facts.id(s0)?;
    let mut rest: Vec<&Made> = Vec::new();
    for s in facts.of("syn.statement") {
        if facts.s(s, "path")? == Some(path)
            && facts.s(s, "owner_definition")? == Some(callee)
            && matches!(facts.v(s, "owner_statement")?, Value::Null)
            && facts.id(s)? != first
        {
            rest.push(*s);
        }
    }
    match rest.as_slice() {
        [] => Ok(Some(true)),
        [r] => {
            if facts.s(r, "statement_class")? != Some("Return") || facts.b(r, "is_last")? != Some(true) {
                return Ok(Some(false));
            }
            let (_, node) = facts.place(r)?;
            let Some(exit) = facts.at("syn.exit", path, node)? else { return Ok(None) };
            Ok(Some(facts.s(exit, "exit_kind")? == Some("return") && facts.s(exit, "value_form")? == Some("literal")))
        }
        _ => Ok(Some(false)),
    }
}
