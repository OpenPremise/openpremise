//! Bind a verifier input to the return value of one issuance. Only direct, consecutive
//! statements in an undecorated function establish the local value flow. A wrapper,
//! intervening assignment, nested branch or arbitrary expression keeps the flow open.

use super::*;
use crate::guard_dominance::same_binding;

#[derive(Clone, Debug, Eq, PartialEq)]
pub(super) struct Origin {
    path: String,
    scope: String,
    name: String,
}

#[derive(Debug)]
pub(super) struct Endpoint {
    origin: Origin,
    library: &'static str,
    key: KeyId,
    partition: Discriminator,
    line: i64,
    branch: Option<String>,
    role: String,
    selector: Option<String>,
    declared_kind: Option<String>,
    reached: BTreeSet<Vec<(String, String)>>,
}

impl Endpoint {
    fn linked_to(&self, verifier: &Endpoint) -> bool {
        same_binding(Some(&self.origin), Some(&verifier.origin))
            && self.library == verifier.library
            && self.key != KeyId::Dynamic
            && self.key == verifier.key
            && self.partition != Discriminator::Dynamic
            && self.partition == verifier.partition
    }
}

pub(super) fn complete(issuers: &[Endpoint], verifiers: &[Endpoint], seen: usize) -> bool {
    !issuers.is_empty()
        && issuers.len() + verifiers.len() == seen
        && issuers
            .iter()
            .all(|issuer| verifiers.iter().any(|v| issuer.linked_to(v)))
        && verifiers
            .iter()
            .all(|v| issuers.iter().any(|issuer| issuer.linked_to(v)))
}

pub(super) fn bind_consumers(
    ends: &mut [Endpoint],
    calls: &super::super::signout::ConsumerCalls,
    declaration: Option<&Value>,
) {
    for end in ends {
        if let Some(Value::Arr(rows)) = declaration {
            let at = site_note(end);
            let mut kinds = rows
                .iter()
                .filter(|r| {
                    r.get("verifier").and_then(|v| {
                        v.as_str()
                            .or_else(|| v.get("locator").and_then(Value::as_str))
                    }) == Some(at.as_str())
                })
                .filter_map(|r| r.get("kind").and_then(Value::as_str))
                .filter(|kind| !kind.is_empty() && *kind != "session");
            end.declared_kind = match (kinds.next(), kinds.next()) {
                (Some(kind), None) => Some(kind.to_owned()),
                _ => None,
            };
        }
        for args in calls.get(&end.origin.scope).into_iter().flatten() {
            let mut identity = args.clone();
            if let Some(selector) = &end.selector {
                let value = identity.remove(selector);
                if !matches!(
                    (end.branch.as_deref(), value.as_deref()),
                    (Some("body"), Some("bool:true")) | (Some("orelse"), Some("bool:false"))
                ) {
                    continue;
                }
            }
            end.reached.insert(identity.into_iter().collect());
        }
    }
}

pub(super) fn reached(e: &Endpoint) -> bool {
    !e.reached.is_empty()
}

/// Different salts establish separated serialization domains, but a second application
/// credential kind must itself be declared. Until its issuer is bound, keep the result open.
pub(super) fn separate(a: &Endpoint, b: &Endpoint) -> bool {
    a.library == "django"
        && b.library == "django"
        && matches!((&a.declared_kind, &b.declared_kind), (Some(x), Some(y)) if x != y)
        && matches!((&a.partition, &b.partition), (Discriminator::Literal(x), Discriminator::Literal(y))
            if x.starts_with("salt:") && y.starts_with("salt:") && x != y)
}

/// Complementary executable branches of one dispatch consume the same local token.
pub(super) fn overlap(a: &Endpoint, b: &Endpoint) -> bool {
    !a.reached.is_disjoint(&b.reached)
        && a.origin == b.origin
        && a.role != b.role
        && a.library == "django"
        && b.library == "django"
        && a.key == b.key
        && a.key != KeyId::Dynamic
        && a.partition == b.partition
        && matches!(&a.partition, Discriminator::Literal(s) if s.starts_with("salt:"))
        && matches!(
            (a.branch.as_deref(), b.branch.as_deref()),
            (Some("body"), Some("orelse")) | (Some("orelse"), Some("body"))
        )
}

pub(super) fn site_note(e: &Endpoint) -> String {
    format!("{}:{}", e.origin.path, e.line)
}

pub(super) fn direct_value(
    facts: &Facts,
    fi: &FileIndex,
    stmt: &Made,
    node: i64,
) -> Result<bool, Stop> {
    let Some(st_node) = facts.i(stmt, "node")? else {
        return Ok(false);
    };
    let id = node_id(facts, fi.path, st_node)?;
    Ok(fi
        .enclosures_by_ancestor
        .get(&id)
        .into_iter()
        .flatten()
        .any(|e| {
            facts.i(e, "node").ok().flatten() == Some(node)
                && facts.i(e, "distance").ok().flatten() == Some(1)
                && facts.s(e, "role").ok().flatten() == Some("value")
        }))
}

fn assignment<'a>(
    facts: &Facts<'a>,
    fi: &FileIndex<'a>,
    stmt: &Made,
    scope: &str,
) -> Result<Option<&'a str>, Stop> {
    let sid = facts.id(stmt)?;
    let Some(sn) = facts.i(stmt, "node")? else {
        return Ok(None);
    };
    let nid = node_id(facts, fi.path, sn)?;
    let targets: Vec<_> = fi
        .enclosures_by_ancestor
        .get(&nid)
        .into_iter()
        .flatten()
        .filter(|e| {
            facts.i(e, "distance").ok().flatten() == Some(1)
                && facts.s(e, "role").ok().flatten() == Some("targets")
        })
        .collect();
    if targets.len() != 1 {
        return Ok(None);
    }
    let target = facts
        .i(targets[0], "node")?
        .and_then(|n| fi.refs_by_node.get(&n));
    let Some(target) = target else {
        return Ok(None);
    };
    if facts.s(target, "form")? != Some("name") {
        return Ok(None);
    }
    let Some(name) = facts.s(target, "dotted")? else {
        return Ok(None);
    };
    let binds: Vec<_> = fi
        .bindings
        .iter()
        .filter(|b| {
            facts.s(b, "name").ok().flatten() == Some(name)
                && facts.s(b, "scope").ok().flatten() == Some(scope)
        })
        .collect();
    Ok((binds.len() == 1
        && facts.s(binds[0], "construct")? == Some("assign")
        && facts.s(binds[0], "statement")? == Some(sid.as_str()))
    .then_some(name))
}

pub(super) fn root_read(facts: &Facts, fi: &FileIndex, call: &Made) -> Result<bool, Stop> {
    let Some(root) = facts.s(call, "root")? else {
        return Ok(false);
    };
    let Some(ms) = fi.module_scope.as_deref() else {
        return Ok(false);
    };
    let bindings: Vec<_> = fi
        .bindings
        .iter()
        .filter(|b| facts.s(b, "name").ok().flatten() == Some(root))
        .collect();
    if bindings.len() != 1
        || facts.s(bindings[0], "scope")? != Some(ms)
        || !matches!(
            facts.s(bindings[0], "construct")?,
            Some("import" | "import_from" | "import_dotted_head")
        )
    {
        return Ok(false);
    }
    Ok(!fi.refs.iter().any(|r| {
        facts.s(r, "root").ok().flatten() == Some(root)
            && matches!(
                facts.s(r, "context").ok().flatten(),
                Some("store" | "update" | "delete")
            )
    }))
}

pub(super) fn argument<'a>(
    facts: &Facts<'a>,
    args: &[&'a Made],
    name: &str,
    position: i64,
) -> Option<&'a Made> {
    let mut matches = args
        .iter()
        .copied()
        .filter(|a| match facts.s(a, "keyword").ok().flatten() {
            Some(kw) => kw == name,
            None => facts.i(a, "position").ok().flatten() == Some(position),
        });
    let arg = matches.next()?;
    matches.next().is_none().then_some(arg)
}

pub(super) fn endpoint(
    facts: &Facts,
    fi: &FileIndex,
    call: &Made,
    issuance: bool,
    token_pos: i64,
    token_kw: &str,
    library: &'static str,
    key: KeyId,
    partition: Discriminator,
) -> Result<Option<Endpoint>, Stop> {
    if facts.b(call, "has_star")? != Some(false) || facts.b(call, "has_double_star")? != Some(false)
    {
        return Ok(None);
    }
    let Some(scope) = facts.s(call, "scope")? else {
        return Ok(None);
    };
    let Some(def) = fi
        .defs
        .iter()
        .find(|d| facts.s(d, "opens").ok().flatten() == Some(scope))
    else {
        return Ok(None);
    };
    if facts.s(def, "definition_kind")? != Some("function")
        || facts.i(def, "decorators")? != Some(0)
        || facts.s(def, "written_in")? != fi.module_scope.as_deref()
        || facts.b(def, "is_generator")? != Some(false)
        || facts.b(def, "is_async")? != Some(false)
    {
        return Ok(None);
    }
    let Some(sid) = facts.s(call, "statement")? else {
        return Ok(None);
    };
    let Some(stmt) = fi.statements_by_id.get(sid) else {
        return Ok(None);
    };
    let Some(n) = facts.i(call, "node")? else {
        return Ok(None);
    };
    if !direct_value(facts, fi, stmt, n)? {
        return Ok(None);
    }
    let mut branch = None;
    let mut selector = None;
    if let Some(parent) = facts.s(stmt, "owner_statement")? {
        if issuance
            || library != "django"
            || facts.s(stmt, "statement_class")? != Some("Return")
            || facts.i(stmt, "index")? != Some(0)
            || facts.b(stmt, "is_last")? != Some(true)
        {
            return Ok(None);
        }
        let Some(if_stmt) = fi.statements_by_id.get(parent) else {
            return Ok(None);
        };
        if facts.s(if_stmt, "statement_class")? != Some("If")
            || facts.i(if_stmt, "index")? != Some(1)
            || facts.s(if_stmt, "owner_statement")?.is_some()
            || facts.b(if_stmt, "is_last")? != Some(true)
        {
            return Ok(None);
        }
        let Some(i) = facts.i(if_stmt, "node")? else {
            return Ok(None);
        };
        let nid = node_id(facts, fi.path, i)?;
        let mut caller_choice = false;
        for e in fi.enclosures_by_ancestor.get(&nid).into_iter().flatten() {
            if facts.i(e, "distance")? != Some(1) || facts.s(e, "role")? != Some("test") {
                continue;
            }
            let Some(reference) = facts.i(e, "node")?.and_then(|n| fi.refs_by_node.get(&n)) else {
                continue;
            };
            if facts.s(reference, "form")? != Some("name") {
                continue;
            }
            let name = facts.s(reference, "dotted")?;
            let writes: Vec<_> = fi
                .bindings
                .iter()
                .filter(|b| {
                    facts.s(b, "name").ok().flatten() == name
                        && facts.s(b, "scope").ok().flatten() == Some(scope)
                })
                .collect();
            selector = name.map(str::to_owned);
            caller_choice =
                writes.len() == 1 && facts.s(writes[0], "construct")? == Some("parameter");
            for c in &fi.calls {
                if facts.s(c, "scope")? != Some(scope) {
                    continue;
                }
                let Some(st) = facts
                    .s(c, "statement")?
                    .and_then(|id| fi.statements_by_id.get(id))
                else {
                    continue;
                };
                if facts.s(st, "owner_statement")?.is_some() || facts.i(st, "index")? != Some(0) {
                    continue;
                }
                let cid = facts.id(c)?;
                for arg in fi.call_args_by_call.get(&cid).into_iter().flatten() {
                    if facts.s(arg, "form")? == Some("name") && facts.s(arg, "dotted")? == name {
                        caller_choice = false;
                    }
                }
            }
        }
        if !caller_choice {
            return Ok(None);
        }
        branch = match facts.s(stmt, "body_field")? {
            Some(b @ ("body" | "orelse")) => Some(b.to_owned()),
            _ => return Ok(None),
        };
    } else if facts.s(stmt, "body_field")? != Some("body") {
        return Ok(None);
    }
    let name = if issuance {
        if facts.i(stmt, "index")? != Some(0) || facts.s(stmt, "statement_class")? != Some("Assign")
        {
            return Ok(None);
        }
        assignment(facts, fi, stmt, scope)?
    } else {
        if branch.is_none() && facts.i(stmt, "index")? != Some(1) {
            return Ok(None);
        }
        if library == "authlib" {
            if !validated_return(facts, fi, stmt, def, scope)? {
                return Ok(None);
            }
        } else if facts.s(stmt, "statement_class")? != Some("Return")
            || facts.b(stmt, "is_last")? != Some(true)
        {
            return Ok(None);
        }
        let cid = facts.id(call)?;
        let args = fi
            .call_args_by_call
            .get(&cid)
            .map_or(&[][..], Vec::as_slice);
        let Some(arg) = argument(facts, args, token_kw, token_pos) else {
            return Ok(None);
        };
        if facts.s(arg, "form")? != Some("name") {
            return Ok(None);
        }
        facts.s(arg, "dotted")?
    };
    Ok(name.map(|name| Endpoint {
        origin: Origin {
            path: fi.path.to_owned(),
            scope: scope.to_owned(),
            name: name.to_owned(),
        },
        library,
        key,
        partition,
        role: scope.to_string(),
        selector,
        declared_kind: None,
        reached: BTreeSet::new(),
        branch,
        line: facts.i(call, "line").ok().flatten().unwrap_or(0),
    }))
}

/// The decoded claims are the full assignment RHS. The next statement directly
/// validates that same object, and the final return reads that same binding.
fn validated_return(
    facts: &Facts,
    fi: &FileIndex,
    stmt: &Made,
    def: &Made,
    scope: &str,
) -> Result<bool, Stop> {
    if facts.s(stmt, "statement_class")? != Some("Assign") {
        return Ok(false);
    }
    let Some(name) = assignment(facts, fi, stmt, scope)? else {
        return Ok(false);
    };
    let def_id = facts.id(def)?;
    let Some(body) = fi.statements_by_owner_def.get(&def_id) else {
        return Ok(false);
    };
    if body.len() != 4 {
        return Ok(false);
    }
    let at = |index| {
        body.iter()
            .copied()
            .find(|s| facts.i(s, "index").ok().flatten() == Some(index))
    };
    let (Some(check), Some(ret)) = (at(2), at(3)) else {
        return Ok(false);
    };
    if facts.s(check, "statement_class")? != Some("Expr")
        || facts.s(ret, "statement_class")? != Some("Return")
        || facts.b(ret, "is_last")? != Some(true)
    {
        return Ok(false);
    }
    let target = format!("{name}.validate");
    let mut validates = false;
    for c in &fi.calls {
        if facts.s(c, "scope")? == Some(scope)
            && facts.s(c, "dotted")? == Some(target.as_str())
            && facts.i(c, "positional")? == Some(0)
            && facts.i(c, "keywords")? == Some(0)
        {
            if let Some(n) = facts.i(c, "node")? {
                validates |= direct_value(facts, fi, check, n)?;
            }
        }
    }
    if !validates {
        return Ok(false);
    }
    for r in &fi.refs {
        if facts.s(r, "scope")? == Some(scope)
            && facts.s(r, "form")? == Some("name")
            && facts.s(r, "dotted")? == Some(name)
        {
            if let Some(n) = facts.i(r, "node")? {
                if direct_value(facts, fi, ret, n)? {
                    return Ok(true);
                }
            }
        }
    }
    Ok(false)
}

pub(super) fn literal_text<'a>(
    facts: &Facts<'a>,
    fi: &FileIndex<'a>,
    arg: &'a Made,
) -> Result<Option<&'a str>, Stop> {
    let Some(id) = facts.s(arg, "literal")? else {
        return Ok(None);
    };
    let Some(lit) = fi.literals_by_id.get(id) else {
        return Ok(None);
    };
    if facts.s(lit, "literal_type")? != Some("str") {
        return Ok(None);
    }
    facts.s(lit, "value_str")
}

fn simple_input(facts: &Facts, fi: &FileIndex, call: &Made, arg: &Made) -> Result<bool, Stop> {
    if facts.s(arg, "form")? != Some("name") {
        return Ok(false);
    }
    let (Some(scope), Some(name)) = (facts.s(call, "scope")?, facts.s(arg, "dotted")?) else {
        return Ok(false);
    };
    let mut writes = fi.bindings.iter().filter(|b| {
        facts.s(b, "scope").ok().flatten() == Some(scope)
            && facts.s(b, "name").ok().flatten() == Some(name)
    });
    let Some(binding) = writes.next() else {
        return Ok(false);
    };
    Ok(writes.next().is_none() && facts.s(binding, "construct")? == Some("parameter"))
}

/// Read one role at the recognized lookup. A call with optional arguments that can
/// change the verification domain stays unread until those arguments are modelled.
pub(super) fn record(
    facts: &Facts,
    fi: &FileIndex,
    call: &Made,
    args: &[&Made],
    function: &str,
    analysis: &mut Analysis,
) -> Result<(), Stop> {
    let (library, issuance, key_pos, token_kw, token_pos) = match function {
        "jwt.encode" => ("pyjwt", true, 1, "", 0),
        "jwt.decode" => ("pyjwt", false, 1, "jwt", 0),
        "authlib.jose.jwt.encode" => ("authlib", true, 2, "", 0),
        "authlib.jose.jwt.decode" => ("authlib", false, 1, "s", 0),
        "django.core.signing.dumps" => ("django", true, 1, "", 0),
        "django.core.signing.loads" => ("django", false, 1, "s", 0),
        "django.contrib.auth.tokens.default_token_generator.make_token" => {
            ("django", true, -1, "", 0)
        }
        "django.contrib.auth.tokens.default_token_generator.check_token" => {
            ("django", false, -1, "token", 1)
        }
        _ => return Ok(()),
    };
    if !root_read(facts, fi, call)? {
        return Ok(());
    }
    let reset = key_pos < 0;
    let allowed: &[&str] = match (library, reset, issuance) {
        ("pyjwt", _, true) => &["payload", "algorithm", "key"],
        ("pyjwt", _, false) => &["jwt", "key", "algorithms", "options"],
        ("authlib", _, true) => &["header", "payload", "key"],
        ("authlib", _, false) => &["s", "key"],
        ("django", false, true) => &["obj", "key", "salt"],
        ("django", false, false) => &["s", "key", "salt", "max_age"],
        (_, true, true) => &["user"],
        (_, true, false) => &["user", "token"],
        _ => return Ok(()),
    };
    let max_position = match (library, issuance, reset) {
        (_, true, true) => 1,
        ("authlib", true, false) => 3,
        _ => 2,
    };
    let mut supplied = BTreeSet::new();
    for arg in args {
        let slot = match facts.s(arg, "keyword")? {
            Some(kw) => kw,
            None => {
                let Some(pos) = facts.i(arg, "position")? else {
                    return Ok(());
                };
                if pos < 0 || pos >= max_position {
                    return Ok(());
                }
                match (library, issuance, reset, pos) {
                    (_, _, true, 0) => "user",
                    (_, false, true, 1) => "token",
                    ("authlib", true, _, 0) => "header",
                    ("authlib", true, _, 1) | ("pyjwt", true, _, 0) => "payload",
                    ("authlib", false, _, 0) | ("django", false, _, 0) => "s",
                    ("pyjwt", false, _, 0) => "jwt",
                    ("django", true, _, 0) => "obj",
                    _ => "key",
                }
            }
        };
        if !supplied.insert(slot) {
            return Ok(());
        }
        match facts.s(arg, "keyword")? {
            Some(kw) if !allowed.contains(&kw) => return Ok(()),
            _ => {}
        }
    }
    if library == "django" && !reset {
        if let Some(salt) = argument(facts, args, "salt", -1) {
            if literal_text(facts, fi, salt)?.is_none_or(str::is_empty) {
                return Ok(());
            }
        }
        if issuance {
            let Some(obj) = argument(facts, args, "obj", 0) else {
                return Ok(());
            };
            if !simple_input(facts, fi, call, obj)? {
                return Ok(());
            }
        } else if let Some(age) = argument(facts, args, "max_age", -1) {
            let Some(lit) = facts
                .s(age, "literal")?
                .and_then(|id| fi.literals_by_id.get(id))
            else {
                return Ok(());
            };
            if literal_number(facts, lit)?.is_none_or(|n| !n.is_finite() || n <= 0.) {
                return Ok(());
            }
        }
    }
    if issuance && matches!(library, "pyjwt" | "authlib") {
        let pos = if library == "authlib" { 1 } else { 0 };
        let Some(arg) = argument(facts, args, "payload", pos) else {
            return Ok(());
        };
        let Some(dict) = facts
            .s(arg, "literal")?
            .and_then(|id| fi.literals_by_id.get(id))
        else {
            return Ok(());
        };
        if facts.s(dict, "literal_type")? != Some("dict") {
            return Ok(());
        }
        let (keys, spread, known) = dict_keys(facts, fi, dict)?;
        if spread
            || !known
            || keys.values().collect::<BTreeSet<_>>().len() != keys.len()
            || keys.values().any(|k| !matches!(k.as_str(), "sub" | "exp"))
        {
            return Ok(());
        }
        for (i, key) in &keys {
            if let Some(value) = dict_literal_value(facts, fi, dict, key)? {
                match key.as_str() {
                    "sub" if facts.s(value, "literal_type")? == Some("str") => (),
                    "exp"
                        if literal_number(facts, value)?
                            .is_some_and(|v| v.is_finite() && v > 0.) =>
                    {
                        ()
                    }
                    _ => return Ok(()),
                }
            } else {
                let Some(reference) = dict_value_ref(facts, fi, dict, *i)? else {
                    return Ok(());
                };
                if key != "sub" || !simple_input(facts, fi, call, reference)? {
                    return Ok(());
                }
            }
        }
    }
    if library == "pyjwt" {
        if issuance {
            if let Some(alg) = argument(facts, args, "algorithm", -1) {
                if literal_text(facts, fi, alg)? != Some("HS256") {
                    return Ok(());
                }
            }
        } else {
            let Some(alg) = argument(facts, args, "algorithms", -1) else {
                return Ok(());
            };
            let Some(lit) = facts
                .s(alg, "literal")?
                .and_then(|id| fi.literals_by_id.get(id))
            else {
                return Ok(());
            };
            if !matches!(facts.s(lit, "literal_type")?, Some("list" | "tuple"))
                || fi_list_strings(facts, fi, &facts.id(lit)?)?.as_deref()
                    != Some(&["HS256".to_string()][..])
            {
                return Ok(());
            }
            if let Some(opt) = argument(facts, args, "options", -1) {
                let Some(dict) = facts
                    .s(opt, "literal")?
                    .and_then(|id| fi.literals_by_id.get(id))
                else {
                    return Ok(());
                };
                let (keys, spread, complete_keys) = dict_keys(facts, fi, dict)?;
                if spread
                    || !complete_keys
                    || keys.values().any(|s| s != "verify_exp")
                    || keys.len() > 1
                {
                    return Ok(());
                }
                if !keys.is_empty() {
                    let Some(val) = dict_literal_value(facts, fi, dict, "verify_exp")? else {
                        return Ok(());
                    };
                    if facts.b(val, "value_bool")?.is_none() {
                        return Ok(());
                    }
                }
            }
        }
    }
    if library == "authlib" && issuance {
        let Some(header) = argument(facts, args, "header", 0) else {
            return Ok(());
        };
        let Some(dict) = facts
            .s(header, "literal")?
            .and_then(|id| fi.literals_by_id.get(id))
        else {
            return Ok(());
        };
        let (keys, spread, complete_keys) = dict_keys(facts, fi, dict)?;
        if spread || !complete_keys || keys.len() != 1 {
            return Ok(());
        }
        let Some(val) = dict_literal_value(facts, fi, dict, "alg")? else {
            return Ok(());
        };
        if facts.s(val, "value_str")? != Some("HS256") {
            return Ok(());
        }
    }
    let key = if let Some(arg) = argument(facts, args, "key", key_pos) {
        if literal_text(facts, fi, arg)?.is_none_or(str::is_empty) {
            return Ok(());
        }
        key_from_arg(facts, fi, arg)?
    } else if library == "django" {
        KeyId::Named("settings:SECRET_KEY".to_string())
    } else {
        return Ok(());
    };
    let partition = if reset {
        {
            let Some(user) = argument(facts, args, "user", 0) else {
                return Ok(());
            };
            if facts.s(user, "form")? != Some("name") {
                return Ok(());
            }
            let Some(name) = facts.s(user, "dotted")? else {
                return Ok(());
            };
            let scope = facts.s(call, "scope")?;
            let bindings: Vec<_> = fi
                .bindings
                .iter()
                .filter(|b| {
                    facts.s(b, "scope").ok().flatten() == scope
                        && facts.s(b, "name").ok().flatten() == Some(name)
                })
                .collect();
            if bindings.len() != 1 || facts.s(bindings[0], "construct")? != Some("parameter") {
                return Ok(());
            }
            Discriminator::Literal(format!("reset-user:{name}"))
        }
    } else if library == "django" {
        salt_from_call(facts, fi, args, None, "django.core.signing")?
    } else {
        Discriminator::None
    };
    if let Some(e) = endpoint(
        facts,
        fi,
        call,
        issuance,
        token_pos,
        token_kw,
        library,
        key.clone(),
        partition.clone(),
    )? {
        if issuance {
            analysis.issuers.push(e);
        } else {
            analysis.verifiers.push(e);
        }
    } else if function == "django.core.signing.loads" {
        if let Some(e) = consuming_function(facts, fi, call, args, key, partition)? {
            analysis.verifiers.push(e);
        }
    }
    Ok(())
}

/// Resolve a separate, undecorated verifier whose sole instruction returns the
/// verification of its only parameter. Bind that parameter at its actual call
/// in the issuing function. Two instructions in one verifier remain one role.
fn consuming_function(
    facts: &Facts,
    fi: &FileIndex,
    call: &Made,
    args: &[&Made],
    key: KeyId,
    partition: Discriminator,
) -> Result<Option<Endpoint>, Stop> {
    let Some(scope) = facts.s(call, "scope")? else {
        return Ok(None);
    };
    let Some(def) = fi
        .defs
        .iter()
        .find(|d| facts.s(d, "opens").ok().flatten() == Some(scope))
    else {
        return Ok(None);
    };
    if facts.i(def, "decorators")? != Some(0)
        || facts.i(def, "statements")? != Some(1)
        || facts.s(def, "definition_kind")? != Some("function")
        || facts.s(def, "written_in")? != fi.module_scope.as_deref()
        || facts.b(def, "is_async")? != Some(false)
        || facts.b(def, "is_generator")? != Some(false)
    {
        return Ok(None);
    }
    let Some(node) = facts.i(call, "node")? else {
        return Ok(None);
    };
    let stmt = facts
        .s(call, "statement")?
        .and_then(|id| fi.statements_by_id.get(id));
    let Some(stmt) = stmt else { return Ok(None) };
    if facts.s(stmt, "statement_class")? != Some("Return")
        || facts.s(stmt, "owner_statement")?.is_some()
        || !direct_value(facts, fi, stmt, node)?
    {
        return Ok(None);
    }
    let id = facts.id(def)?;
    let params: Vec<_> = facts
        .of("syn.parameter")
        .iter()
        .filter(|p| facts.s(p, "definition").ok().flatten() == Some(id.as_str()))
        .collect();
    if params.len() != 1
        || !matches!(
            facts.s(params[0], "parameter_kind")?,
            Some("positional_only" | "positional_or_keyword")
        )
        || facts.b(params[0], "has_default")? != Some(false)
    {
        return Ok(None);
    }
    let Some(param) = facts.s(params[0], "name")? else {
        return Ok(None);
    };
    let Some(arg) = argument(facts, args, "s", 0) else {
        return Ok(None);
    };
    if facts.s(arg, "form")? != Some("name") || facts.s(arg, "dotted")? != Some(param) {
        return Ok(None);
    }
    let Some(function) = facts.s(def, "name")? else {
        return Ok(None);
    };
    let bindings: Vec<_> = fi
        .bindings
        .iter()
        .filter(|b| facts.s(b, "name").ok().flatten() == Some(function))
        .collect();
    if bindings.len() != 1
        || facts.s(bindings[0], "construct")? != Some("function_def")
        || facts.s(bindings[0], "scope")? != fi.module_scope.as_deref()
    {
        return Ok(None);
    }
    let mut calls = fi.calls.iter().filter(|c| {
        facts.s(c, "callee_form").ok().flatten() == Some("name")
            && facts.s(c, "dotted").ok().flatten() == Some(function)
    });
    let Some(invoke) = calls.next() else {
        return Ok(None);
    };
    if calls.next().is_some()
        || facts.i(invoke, "positional")? != Some(1)
        || facts.i(invoke, "keywords")? != Some(0)
    {
        return Ok(None);
    }
    let mut result = endpoint(facts, fi, invoke, false, 0, param, "django", key, partition)?;
    if let Some(e) = &mut result {
        e.role = scope.to_owned();
        e.line = facts.i(call, "line")?.unwrap_or(0);
    }
    Ok(result)
}

#[cfg(test)]
mod tests {
    use super::*;

    fn site(name: &str, scope: &str, branch: Option<&str>) -> Endpoint {
        Endpoint {
            origin: Origin {
                path: "service.py".into(),
                scope: scope.into(),
                name: name.into(),
            },
            library: "django",
            key: KeyId::Literal("internal-fixture-value".into()),
            partition: Discriminator::Literal("salt:signing".into()),
            line: 17,
            role: branch.unwrap_or("default").to_string(),
            declared_kind: None,
            selector: branch.map(|_| "which".to_owned()),
            reached: BTreeSet::from([Vec::new()]),
            branch: branch.map(str::to_owned),
        }
    }

    #[test]
    fn using_the_same_library_and_key_needs_a_value_edge() {
        let issued = [site("issued", "scope", None)];
        assert!(complete(&issued, &[site("issued", "scope", None)], 2));
        assert!(!complete(&issued, &[site("other", "scope", None)], 2));
        assert!(!complete(&issued, &[site("issued", "another", None)], 2));
        assert!(!complete(&issued, &[], 1));
        assert!(!complete(&issued, &[site("issued", "scope", None)], 3));
    }

    #[test]
    fn duplicate_roles_require_the_same_value_on_independent_branches() {
        let a = site("issued", "scope", Some("body"));
        assert!(overlap(&a, &site("issued", "scope", Some("orelse"))));
        assert!(!overlap(&a, &site("issued", "scope", Some("body"))));
        assert!(!overlap(&a, &site("other", "scope", Some("orelse"))));
        let mut not_called = site("issued", "scope", Some("orelse"));
        not_called.reached.clear();
        assert!(!overlap(&a, &not_called));
        let mut same_role = site("issued", "scope", Some("orelse"));
        same_role.role.clone_from(&a.role);
        assert!(!overlap(&a, &same_role));
        assert_eq!(site_note(&a), "service.py:17");
        let mut other_key = site("issued", "scope", Some("orelse"));
        other_key.key = KeyId::Literal("a different fixture key".into());
        assert!(!separate(&a, &other_key));
    }
}
