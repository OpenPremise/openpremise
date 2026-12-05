use crate::json::{self, Value};
use std::collections::{BTreeMap, BTreeSet};

const CLIENT: &str = "jdk.tls.client.protocols";
const SERVER: &str = "jdk.tls.server.protocols";
const GROUPS: &str = "jdk.tls.namedGroups";
const ENABLED: &str = "server.ssl.enabled";
const PROTOCOL: &str = "server.ssl.protocol";
const PROTOCOLS: &str = "server.ssl.enabled-protocols";

fn prepare(source: &str) -> Option<String> {
    if source.len() > 16384 {
        return None;
    }
    let s = source.replace("\r\n", "\n");
    if s.bytes().any(|b| !matches!(b, b'\t' | b'\n' | 0x20..=0x7e)) {
        return None;
    }
    Some(s.trim_matches('\n').to_owned())
}

fn alnum_dot(s: &str) -> bool {
    !s.is_empty() && s.bytes().all(|b| b.is_ascii_alphanumeric() || b == b'.')
}

fn protocol(protocols: &[&str]) -> &'static str {
    if protocols.iter().any(|s| {
        matches!(
            *s,
            "TLSv1" | "TLSv1.0" | "TLSv1.1" | "TLSv1.2" | "SSLv2" | "SSLv2Hello" | "SSLv3"
        )
    }) {
        "unsafe"
    } else if protocols == ["TLSv1.3"] {
        "strict"
    } else {
        "unknown"
    }
}

fn group(groups: &[&str]) -> &'static str {
    let set: BTreeSet<_> = groups.iter().collect();
    let hybrid = groups
        .iter()
        .filter(|s| matches!(**s, "X25519MLKEM768" | "SecP256r1MLKEM768"))
        .count();
    let classical = groups
        .iter()
        .filter(|s| {
            matches!(
                **s,
                "x25519"
                    | "x448"
                    | "secp256r1"
                    | "secp384r1"
                    | "secp521r1"
                    | "ffdhe2048"
                    | "ffdhe3072"
                    | "ffdhe4096"
                    | "ffdhe6144"
                    | "ffdhe8192"
            )
        })
        .count();
    if set.len() != groups.len() || groups.is_empty() || hybrid + classical != groups.len() {
        "unknown"
    } else if hybrid == 0 {
        "unsafe"
    } else if classical > 0 {
        "transition"
    } else {
        "strict"
    }
}

fn combine(p: &'static str, g: &'static str) -> &'static str {
    if p == "unsafe" || g == "unsafe" {
        "unsafe"
    } else if p == "strict" {
        g
    } else {
        "unknown"
    }
}

fn option(row: &str) -> Option<(&str, Vec<&str>)> {
    let (key, values) = row.strip_prefix("-D")?.split_once('=')?;
    if !matches!(key, CLIENT | SERVER | GROUPS)
        || values.is_empty()
        || !values
            .bytes()
            .all(|b| b.is_ascii_alphanumeric() || matches!(b, b'.' | b','))
    {
        return None;
    }
    Some((key, values.split(',').collect()))
}

fn jvm(source: &str) -> Option<&'static str> {
    let mut props = BTreeMap::new();
    for line in source.lines() {
        let (key, values) = option(line)?;
        if props.insert(key, values).is_some() {
            return None;
        }
    }
    let get = |key| props.get(key).map(Vec::as_slice).unwrap_or_default();
    let statuses = [protocol(get(CLIENT)), protocol(get(SERVER))];
    let status = if statuses.contains(&"unsafe") {
        "unsafe"
    } else if statuses == ["strict"; 2] {
        "strict"
    } else {
        "unknown"
    };
    Some(combine(status, group(get(GROUPS))))
}

fn code_tokens(mut source: &str) -> Option<Vec<&str>> {
    let mut tokens = Vec::new();
    while !source.trim_start().is_empty() {
        source = source.trim_start();
        let len = match source.as_bytes()[0] {
            b'"' => 2 + source[1..].find('"')?,
            b'a'..=b'z' | b'A'..=b'Z' => source
                .find(|ch: char| !(ch.is_ascii_alphanumeric() || ch == '.'))
                .unwrap_or(source.len()),
            b'{' | b'}' | b'(' | b')' | b'[' | b']' | b'=' | b',' | b';' => 1,
            _ => return None,
        };
        tokens.push(&source[..len]);
        source = &source[len..];
    }
    Some(tokens)
}

fn take<'a>(tokens: &mut &'a [&'a str], prefix: &[&'a str]) -> Option<()> {
    *tokens = tokens.strip_prefix(prefix)?;
    Some(())
}

fn literals<'a>(tokens: &mut &'a [&'a str]) -> Option<Vec<&'a str>> {
    let mut output = Vec::new();
    loop {
        let (token, rest) = tokens.split_first()?;
        let value = token.strip_prefix('"')?.strip_suffix('"')?;
        if !alnum_dot(value) {
            return None;
        }
        output.push(value);
        if let Some(rest) = rest.strip_prefix(&[","]) {
            *tokens = rest;
        } else {
            *tokens = rest;
            return Some(output);
        }
    }
}

fn code(source: &str) -> Option<&'static str> {
    let tokens = code_tokens(source)?;
    let mut tail = tokens.strip_prefix(&["final"]).unwrap_or(&tokens);
    take(&mut tail, &["class", "TlsPolicy", "{", "static"])?;
    if let Some(mut body) = tail.strip_prefix(&["void", "configure", "("]) {
        let (endpoint, rest) = body.split_first()?;
        if !matches!(
            *endpoint,
            "javax.net.ssl.SSLEngine" | "javax.net.ssl.SSLSocket"
        ) {
            return None;
        }
        body = rest;
        take(
            &mut body,
            &[
                "endpoint",
                ")",
                "{",
                "javax.net.ssl.SSLParameters",
                "params",
                "=",
                "endpoint.getSSLParameters",
                "(",
                ")",
                ";",
                "params.setProtocols",
                "(",
                "new",
                "String",
                "[",
                "]",
                "{",
            ],
        )?;
        let protocols = literals(&mut body)?;
        take(
            &mut body,
            &[
                "}",
                ")",
                ";",
                "params.setNamedGroups",
                "(",
                "new",
                "String",
                "[",
                "]",
                "{",
            ],
        )?;
        let groups = literals(&mut body)?;
        if body
            != [
                "}",
                ")",
                ";",
                "endpoint.setSSLParameters",
                "(",
                "params",
                ")",
                ";",
                "}",
                "}",
            ]
        {
            return None;
        }
        return Some(combine(protocol(&protocols), group(&groups)));
    }
    let (typ, mut body) = tail.split_first()?;
    take(
        &mut body,
        &[
            "algorithm",
            "(",
            ")",
            "throws",
            "java.security.NoSuchAlgorithmException",
            "{",
            "return",
        ],
    )?;
    let [method, "(", name, ")", ";", "}", "}"] = body else {
        return None;
    };
    if method.strip_suffix(".getInstance") != Some(*typ) {
        return None;
    }
    let name = name.strip_prefix('"')?.strip_suffix('"')?;
    let unsafe_alg = match *typ {
        "java.security.KeyPairGenerator" => matches!(
            name.to_ascii_uppercase().as_str(),
            "RSA"
                | "RSASSA-PSS"
                | "EC"
                | "ED25519"
                | "ED448"
                | "EDDSA"
                | "DSA"
                | "DH"
                | "DIFFIEHELLMAN"
                | "XDH"
                | "X25519"
                | "X448"
        ),
        "javax.net.ssl.SSLContext" => protocol(&[name]) == "unsafe",
        _ => false,
    };
    unsafe_alg.then_some("unsafe")
}

fn prop_values<'a>(key: &str, value: &'a str) -> Vec<&'a str> {
    let values: Vec<_> = value
        .split(',')
        .map(|s| s.trim_matches([' ', '\t']))
        .collect();
    if (key != PROTOCOLS && values.len() != 1) || values.iter().any(|s| !alnum_dot(s)) {
        Vec::new()
    } else {
        values
    }
}

fn spring(kind: &str, source: &str) -> Option<&'static str> {
    let mut props = BTreeMap::new();
    match kind {
        "java-properties" => {
            for line in source
                .lines()
                .map(str::trim)
                .filter(|s| !s.is_empty() && !s.starts_with(['#', '!']))
            {
                let (key, value) = line.split_once('=')?;
                let key = key.trim_end();
                if !matches!(key, ENABLED | PROTOCOL | PROTOCOLS)
                    || props.insert(key, prop_values(key, value)).is_some()
                {
                    return None;
                }
            }
        }
        "java-yaml" | "java-yml" => {
            let lines: Vec<_> = source
                .lines()
                .map(|s| s.trim_end_matches(' '))
                .filter(|s| !s.is_empty() && !s.trim_start_matches(' ').starts_with('#'))
                .collect();
            let mut block = false;
            for line in lines.strip_prefix(&["server:", "  ssl:"])? {
                if let Some(value) = line
                    .strip_prefix("      - ")
                    .filter(|s| block && alnum_dot(s))
                {
                    props.get_mut(PROTOCOLS)?.push(value);
                    continue;
                }
                let (key, value) = line.strip_prefix("    ")?.split_once(':')?;
                let key = match key {
                    "enabled" => ENABLED,
                    "protocol" => PROTOCOL,
                    "enabled-protocols" => PROTOCOLS,
                    _ => return None,
                };
                block = key == PROTOCOLS && value.is_empty();
                let value = if value.is_empty() {
                    value
                } else {
                    value.strip_prefix(' ')?
                };
                let value = if key == PROTOCOLS {
                    value
                        .strip_prefix('[')
                        .and_then(|s| s.strip_suffix(']'))
                        .unwrap_or(value)
                } else {
                    value
                };
                if props.insert(key, prop_values(key, value)).is_some() {
                    return None;
                }
            }
        }
        _ => return None,
    }
    if props.values().any(Vec::is_empty) || props.get(ENABLED).is_some_and(|v| v != &["true"]) {
        return None;
    }
    let get = |key| props.get(key).map(Vec::as_slice).unwrap_or_default();
    if [PROTOCOL, PROTOCOLS]
        .iter()
        .any(|key| protocol(get(*key)) == "unsafe")
    {
        Some("unsafe")
    } else if get(ENABLED) == ["true"]
        && get(PROTOCOLS) == ["TLSv1.3"]
        && matches!(get(PROTOCOL), [] | ["TLS"] | ["TLSv1.3"])
    {
        Some("strict")
    } else {
        None
    }
}

fn bundle(source: &str) -> Option<&'static str> {
    let obj = json::parse_unique(source.as_bytes()).ok()?;
    let Value::Obj(entries) = &obj else {
        return None;
    };
    if entries.len() != 3 {
        return None;
    }
    let kind = obj.get("spring_kind")?.as_str()?;
    let source = prepare(obj.get("spring_source")?.as_str()?)?;
    let Value::Arr(argv) = obj.get("jvm_argv")? else {
        return None;
    };
    let [argv] = argv.as_slice() else { return None };
    let (GROUPS, groups) = option(argv.as_str()?)? else {
        return None;
    };
    Some(combine(
        spring(kind, &source).unwrap_or("unknown"),
        group(&groups),
    ))
}

pub(super) fn classify(kind: &str, source: &str) -> &'static str {
    let Some(source) = prepare(source) else {
        return "unknown";
    };
    match kind {
        "java" | "java-code" => code(&source),
        "java-jvm" => jvm(&source),
        "java-spring-bundle" => bundle(&source),
        _ => spring(kind, &source).filter(|&state| state == "unsafe"),
    }
    .unwrap_or("unknown")
}
