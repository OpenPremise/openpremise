//! Closed JavaScript handler grammar. Unknown statements, bindings, or branches stop the read.
use crate::express::syntax::{identifier, literal, statements};
use std::collections::{BTreeMap, BTreeSet};

#[derive(Clone)]
pub(super) struct Handler {
    pub method: String,
    pub line: usize,
    pub premise: Option<&'static str>,
}

#[derive(Default)]
pub(super) struct Module {
    pub handlers: Vec<Handler>,
    pub exports: Vec<(String, String, String)>,
    pub matcher: Option<Vec<String>>,
    pub external_import: bool,
}

type Imports<'a> = BTreeMap<&'a str, (&'a str, &'a str)>;

pub(super) fn method(m: &str) -> bool {
    matches!(m, "GET" | "POST" | "PUT" | "PATCH" | "DELETE")
}

fn safe_id(s: &str) -> bool {
    identifier(s) && !matches!(s, "Response" | "URL" | "undefined" | "async")
}

fn import<'a>(t: &[&'a str], bindings: &mut Imports<'a>) -> Option<()> {
    let [names @ .., "from", source] = t else {
        return None;
    };
    let module = literal(source)?;
    let (name, local) = match names {
        ["{", name, "}"] => (*name, *name),
        ["{", name, "as", local, "}"] => (*name, *local),
        [local] => ("default", *local),
        _ => return None,
    };
    if matches!(module, "next/server" | "next/headers")
        && !matches!(
            (module, name),
            ("next/server", "NextResponse" | "NextRequest") | ("next/headers", "cookies")
        )
    {
        return None;
    }
    if !safe_id(local) || !identifier(name) && name != "default" {
        return None;
    }
    bindings
        .insert(local, (module, name))
        .is_none()
        .then_some(())
}

fn source_line(source: &str, token: &str) -> Option<usize> {
    let index = (token.as_ptr() as usize).checked_sub(source.as_ptr() as usize)?;
    let bytes = source.as_bytes().get(..index)?;
    let mut i = 0;
    let mut line = 1;
    while i < bytes.len() {
        let n = crate::jsread::text::line_terminator_len(&bytes[i..]);
        if n == 0 {
            i += 1;
        } else {
            i += n;
            line += 1;
        }
    }
    Some(line)
}

fn local_spec(module: &str) -> bool {
    module.starts_with("@/") || super::relative_specifier(module)
}

fn is_wrapper(module: &str, name: &str, resolves: &impl Fn(&str) -> bool) -> bool {
    matches!(
        (module, name),
        ("next-auth/middleware", "default" | "withAuth")
    ) || local_spec(module) && matches!(name, "auth" | "withAuth") && resolves(module)
}

fn identity(
    t: &[&str],
    req: &str,
    b: &Imports<'_>,
    destructured: Option<&str>,
) -> Option<&'static str> {
    match t {
        ["await", f, "(", ")"] => {
            let &(module, name) = b.get(f)?;
            match (module, name, destructured) {
                ("@clerk/nextjs/server", "auth", Some("userId"))
                | ("@clerk/nextjs/server", "currentUser", None)
                | ("next-auth", "getServerSession", None) => Some("external_session"),
                (_, "auth" | "getSession", None) if local_spec(module) => Some("external_session"),
                _ => None,
            }
        }
        ["await", client, ".", "auth", ".", "getUser", "(", ")"]
            if destructured == Some("user")
                && b.get(client) == Some(&("@supabase/supabase-js", "<client>")) =>
        {
            Some("external_session")
        }
        [
            "await",
            f,
            "(",
            r,
            ".",
            "headers",
            ".",
            "get",
            "(",
            key,
            ")",
            ")",
        ] if *r == req
            && literal(key)?.eq_ignore_ascii_case("authorization")
            && destructured.is_none() =>
        {
            let &(module, name) = b.get(f)?;
            ((module == "@clerk/backend" || local_spec(module)) && name == "verifyToken")
                .then_some("external_session")
        }
        [r, ".", "headers", ".", "get", "(", key, ")"]
            if *r == req
                && literal(key)?.eq_ignore_ascii_case("authorization")
                && destructured.is_none() =>
        {
            Some("header_identity")
        }
        ["(", "await", f, "(", ")", ")", ".", "get", "(", name, ")"]
            if b.get(f) == Some(&("next/headers", "cookies"))
                && destructured.is_none()
                && literal(name)?
                    .bytes()
                    .all(|c| c.is_ascii_alphanumeric() || c == b'_')
                && !literal(name)?.is_empty() =>
        {
            Some("header_identity")
        }
        _ => None,
    }
}

fn status_options(t: &[&str]) -> Option<u16> {
    match t {
        [] => Some(200),
        [",", "{", "status", ":", code, "}"] if matches!(*code, "200" | "201" | "401" | "403") => {
            code.parse().ok()
        }
        _ => None,
    }
}

fn return_status(t: &[&str], req: &str, b: &Imports<'_>, interceptor: bool) -> Option<u16> {
    let t = t.strip_suffix(&[";"]).unwrap_or(t);
    let t = t.strip_prefix(&["return"])?;
    let t = t.strip_suffix(&[")"])?;
    match t {
        ["new", "Response", "(", payload, opts @ ..]
            if *payload == "null" || literal(payload).is_some() =>
        {
            status_options(opts)
        }
        [ctor, ".", "json", "(", payload @ ..]
            if *ctor == "Response" || b.get(ctor) == Some(&("next/server", "NextResponse")) =>
        {
            let opts = match payload {
                ["{", "}", rest @ ..] => rest,
                ["{", key, ":", v, "}", rest @ ..]
                    if (identifier(key) || literal(key).is_some())
                        && (matches!(*v, "true" | "false" | "null") || literal(v).is_some()) =>
                {
                    rest
                }
                _ => return None,
            };
            status_options(opts)
        }
        [
            ctor,
            ".",
            "redirect",
            "(",
            "new",
            "URL",
            "(",
            path,
            ",",
            r,
            ".",
            "url",
            ")",
        ] if b.get(ctor) == Some(&("next/server", "NextResponse"))
            && *r == req
            && literal(path)?.starts_with('/')
            && !literal(path)?.starts_with("//") =>
        {
            Some(307)
        }
        [ctor, ".", "next", "("]
            if interceptor && b.get(ctor) == Some(&("next/server", "NextResponse")) =>
        {
            Some(299)
        }
        _ => None,
    }
}

fn body(
    source: &str,
    t: &[&str],
    req: &str,
    imports: &Imports<'_>,
    interceptor: bool,
) -> Option<(Option<&'static str>, usize)> {
    let productive = |ret: &[&str]| {
        let code = return_status(ret, req, imports, interceptor)?;
        (if interceptor {
            code == 299
        } else {
            (200..=201).contains(&code)
        })
        .then_some(())
    };
    if productive(t).is_some() {
        return Some((None, 0));
    }
    let start = t;
    let mut t = t;
    let mut assigned = None;
    if let ["const", rest @ ..] = t {
        let (name, rhs, destructured) = match rest {
            ["{", "userId", "}", "=", rhs @ ..] => ("userId", rhs, Some("userId")),
            ["{", "data", ":", "{", "user", "}", "}", "=", rhs @ ..] => ("user", rhs, Some("user")),
            [name, "=", rhs @ ..] if safe_id(name) => (*name, rhs, None),
            _ => return None,
        };
        if name == req || imports.contains_key(name) {
            return None;
        }
        let ix = rhs.iter().position(|x| *x == "if")?;
        let expr = &rhs[..ix];
        // Assignment followed by "if" without a semicolon needs a real line terminator.
        if expr.last() != Some(&";") && !line_break(source, expr.last()?, rhs[ix]) {
            return None;
        }
        let val = identity(
            expr.strip_suffix(&[";"]).unwrap_or(expr),
            req,
            imports,
            destructured,
        )?;
        assigned = Some((name, val));
        t = &rhs[ix..];
    }
    let cond = t.strip_prefix(&["if", "(", "!"])?;
    let close = matching(t, 1)?;
    let expr = cond.get(..close.checked_sub(3)?)?;
    let premise = match assigned {
        Some((var, p)) if expr == [var] => p,
        None => identity(expr, req, imports, None)?,
        _ => return None,
    };
    let arms = &t[close + 1..];
    let (denied, next) = if arms.first() == Some(&"{") {
        let end = matching(arms, 0)?;
        (&arms[1..end], &arms[end + 1..])
    } else {
        let end = arms.iter().skip(1).position(|x| *x == "return")? + 1;
        let deny = &arms[..end];
        if deny.last() != Some(&";") && !line_break(source, deny.last()?, arms[end]) {
            return None;
        }
        (deny, &arms[end..])
    };
    if !matches!(
        return_status(denied, req, imports, interceptor)?,
        401 | 403 | 307
    ) {
        return None;
    }
    productive(next)?;
    Some((Some(premise), start.len() - t.len()))
}

// Only used on consecutive tokens from the one input slice. Blank/comment contents may
// include newlines; the address distance is not proof of one. Missing separators stay unread.
fn line_break(source: &str, left: &str, right: &str) -> bool {
    matches!((source_line(source,left),source_line(source,right)),(Some(a),Some(b)) if a < b)
}

fn matching(t: &[&str], i: usize) -> Option<usize> {
    let (open, close) = match *t.get(i)? {
        "(" => ("(", ")"),
        "{" => ("{", "}"),
        "[" => ("[", "]"),
        _ => return None,
    };
    let mut depth = 0usize;
    for (n, token) in t.iter().enumerate().skip(i) {
        if *token == open {
            depth += 1;
        }
        if *token == close {
            depth = depth.checked_sub(1)?;
            if depth == 0 {
                return Some(n);
            }
        }
    }
    None
}

fn function(
    t: &[&str],
    arrow: bool,
    imports: &Imports<'_>,
    intercept: bool,
    source: &str,
) -> Option<(Option<&'static str>, usize)> {
    let is_async = t.first() == Some(&"async");
    if arrow && is_async && line_break(source, t[0], t.get(1)?) {
        return None;
    }
    let t = t.strip_prefix(&["async"]).unwrap_or(t);
    if t.first() != Some(&"(") {
        return None;
    }
    let close = matching(t, 0)?;
    let req = match &t[1..close] {
        [] => "",
        [r] if safe_id(r) => *r,
        [r, ":", "Request" | "NextRequest"] if safe_id(r) => *r,
        _ => return None,
    };
    if imports.contains_key(req) {
        return None;
    }
    let after = &t[close + 1..];
    let after = if arrow {
        after.strip_prefix(&["=>"])?
    } else {
        after
    };
    let ["{", body_tokens @ .., "}"] = after else {
        return None;
    };
    if !is_async && body_tokens.contains(&"await") {
        return None;
    }
    let (p, i) = body(source, body_tokens, req, imports, intercept)?;
    Some((p, source_line(source, body_tokens.get(i)?)?))
}

fn interceptor_wrapper(
    tail: &[&str],
    imports: &Imports<'_>,
    resolves: &impl Fn(&str) -> bool,
    source: &str,
) -> Option<usize> {
    let [wrapper, "(", callback @ .., ")"] = tail else {
        return None;
    };
    let &(module, name) = imports.get(wrapper)?;
    if (module, name) == ("@clerk/nextjs/server", "clerkMiddleware") {
        let [
            "async",
            "(",
            param,
            ")",
            "=>",
            "{",
            "await",
            recv,
            ".",
            "protect",
            "(",
            ")",
            rest @ ..,
        ] = callback
        else {
            return None;
        };
        if !safe_id(param)
            || param != recv
            || !matches!(rest, ["}"] | [";", "}"])
            || line_break(source, callback[0], callback[1])
        {
            return None;
        }
    } else if is_wrapper(module, name, resolves) {
        if !callback.is_empty() {
            function(callback, true, imports, true, source)?;
        } else if module != "next-auth/middleware" {
            return None;
        }
    } else {
        return None;
    }
    source_line(source, wrapper)
}

pub(super) fn read(
    source: &str,
    interceptor: Option<&str>,
    path: &str,
    resolves: impl Fn(&str) -> bool,
) -> Option<Module> {
    let stmts = statements(source)?;
    if !path.ends_with(".ts")
        && !path.ends_with(".tsx")
        && stmts.iter().any(|(_, t)| {
            t.windows(2)
                .any(|w| matches!(w, [":", "Request" | "NextRequest"]))
        })
    {
        return None;
    }
    let mut out = Module::default();
    let mut b = Imports::new();
    let mut names = BTreeSet::new();
    let mut locals = BTreeSet::new();
    for (_, t) in &stmts {
        if let ["import", rest @ ..] = t.as_slice() {
            import(rest, &mut b)?;
        }
    }
    let mut factory_start = None;
    for (_, tokens) in &stmts {
        if let ["const", client, "=", initialize, "(", url, ",", key, ")"] = tokens.as_slice()
            && b.get(initialize) == Some(&("@supabase/supabase-js", "createClient"))
            && safe_id(client)
            && literal(url).is_some()
            && literal(key).is_some()
        {
            if factory_start.replace(tokens[0].as_ptr()).is_some()
                || !names.insert(*client)
                || b.insert(client, ("@supabase/supabase-js", "<client>"))
                    .is_some()
            {
                return None;
            }
        }
    }
    for (_, t) in &stmts {
        let (name, args, async_fn) = match t.as_slice() {
            ["function", name, args @ ..] => (*name, args, false),
            ["async", "function", name, args @ ..] => (*name, args, true),
            _ => continue,
        };
        if !safe_id(name) || b.contains_key(name) || !names.insert(name) {
            return None;
        }
        let mut params = Vec::new();
        if async_fn {
            params.push("async");
        }
        params.extend_from_slice(args);
        function(&params, false, &b, false, source)?;
        locals.insert(name);
    }
    // A premise about one callable cannot cover unrelated imports or their initialization.
    let mut external = b
        .values()
        .filter(|(m, n)| !matches!(*m, "next/server" | "next/headers") && *n != "<client>");
    if let Some(&(module, name)) = external.next() {
        if external.next().is_some()
            || !(is_wrapper(module, name, &resolves)
                || local_spec(module)
                    && matches!(name, "auth" | "getSession" | "verifyToken")
                    && resolves(module)
                || matches!(
                    (module, name),
                    (
                        "@clerk/nextjs/server",
                        "auth" | "currentUser" | "clerkMiddleware"
                    ) | ("next-auth", "getServerSession")
                        | ("@clerk/backend", "verifyToken")
                        | ("@supabase/supabase-js", "createClient")
                ))
        {
            return None;
        }
        out.external_import = true;
    }
    for (line, t) in &stmts {
        if t.first() == Some(&"import")
            || t.first() == Some(&"function")
            || t.starts_with(&["async", "function"])
            || factory_start.is_some_and(|start| t[0].as_ptr() == start)
        {
            continue;
        }
        let t = t.strip_prefix(&["export"])?;
        if let ["const", "config", "=", "{", "matcher", ":", items @ .., "}"] = t {
            if interceptor.is_none()
                || out.matcher.is_some()
                || b.contains_key("config")
                || !names.insert("config")
            {
                return None;
            }
            let matches = match items {
                [item] => vec![literal(item)?.to_owned()],
                ["[", list @ .., "]"] => crate::express::syntax::arguments(list)?
                    .into_iter()
                    .map(|item| match item {
                        [s] => literal(s).map(str::to_owned),
                        _ => None,
                    })
                    .collect::<Option<Vec<_>>>()?,
                _ => return None,
            };
            out.matcher = Some(matches);
            continue;
        }
        let (name, action) = match t {
            ["default", tail @ ..] => (
                interceptor?,
                (
                    Some("external_middleware"),
                    interceptor_wrapper(tail, &b, &resolves, source)?,
                ),
            ),
            ["{", spec @ .., "}", "from", p] => {
                let (old, new) = match spec {
                    [s] => (*s, *s),
                    [a, "as", b] => (*a, *b),
                    _ => return None,
                };
                let path = literal(p)?;
                if !names.insert(new) || b.contains_key(new) {
                    return None;
                }
                if interceptor == Some(new) && is_wrapper(path, old, &resolves) {
                    if out.external_import {
                        return None;
                    }
                    out.handlers.push(Handler {
                        method: new.to_owned(),
                        line: *line,
                        premise: Some("external_middleware"),
                    });
                    out.external_import = true;
                } else if method(new) && local_spec(path) && identifier(old) {
                    out.exports.push((new.into(), old.into(), path.into()));
                } else {
                    return None;
                }
                continue;
            }
            ["async", "function", name, tail @ ..] => {
                // Keep the original "async" token beside the parameter list without manufacturing source spans.
                let mut args = vec!["async"];
                args.extend_from_slice(tail);
                (
                    *name,
                    function(&args, false, &b, interceptor.is_some(), source)?,
                )
            }
            ["function", name, tail @ ..] => (
                *name,
                function(tail, false, &b, interceptor.is_some(), source)?,
            ),
            ["const", name, "=", tail @ ..] => {
                if interceptor.is_some()
                    && let Some(line) = interceptor_wrapper(tail, &b, &resolves, source)
                {
                    (*name, (Some("external_middleware"), line))
                } else if let [wrapper, "(", callback @ .., ")"] = tail
                    && interceptor.is_none()
                    && b.get(wrapper)
                        .is_some_and(|(m, n)| is_wrapper(m, n, &resolves))
                {
                    match callback {
                        [name] if locals.contains(*name) => {}
                        _ => {
                            function(callback, true, &b, false, source)?;
                        }
                    }
                    (
                        *name,
                        (Some("external_wrapper"), source_line(source, wrapper)?),
                    )
                } else {
                    (
                        *name,
                        function(tail, true, &b, interceptor.is_some(), source)?,
                    )
                }
            }
            _ => return None,
        };
        if !safe_id(name) || b.contains_key(name) || !names.insert(name) {
            return None;
        }
        if interceptor.is_some_and(|n| n != name) {
            return None;
        }
        out.handlers.push(Handler {
            method: name.into(),
            line: action.1,
            premise: action.0,
        });
    }
    if out.external_import
        && out
            .handlers
            .iter()
            .any(|h| h.premise == Some("header_identity"))
    {
        return None;
    }
    Some(out)
}
