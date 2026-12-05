//! Input is the trusted front-end's complete CPython Module tree for one file.
//! Reading a site says nothing about package provenance or runtime success.
use super::Observation::{self, Prohibited, Safe, Unknown};
use crate::json::{Value, parse_unique};
use std::collections::{BTreeMap, BTreeSet};

const PRIM: &str = "cryptography.hazmat.primitives.";
const ASYM: &str = "cryptography.hazmat.primitives.asymmetric.";
const BAD_CALLS: &[&str] = &[
    "rsa.generate_private_key",
    "ec.generate_private_key",
    "ec.SECP256R1",
    "ec.SECP384R1",
    "ec.SECP521R1",
    "ec.SECP256K1",
    "ec.ECDSA",
    "ec.ECDH",
    "padding.PKCS1v15",
    "padding.PSS",
    "ed25519.Ed25519PrivateKey.generate",
    "ed448.Ed448PrivateKey.generate",
    "x25519.X25519PrivateKey.generate",
    "x448.X448PrivateKey.generate",
    "dh.generate_parameters",
    "dh.DHParameterNumbers",
];

const CONSTRUCTORS: &[(&str, &[&str])] = &[
    (
        "cryptography.hazmat.primitives.ciphers.aead.AESGCM",
        &["key"],
    ),
    (
        "cryptography.hazmat.primitives.ciphers.aead.ChaCha20Poly1305",
        &["key"],
    ),
    ("cryptography.fernet.Fernet", &["key"]),
    (
        "cryptography.hazmat.primitives.hmac.HMAC",
        &["key", "algorithm"],
    ),
    (
        "cryptography.hazmat.primitives.kdf.hkdf.HKDF",
        &["algorithm", "length", "salt", "info"],
    ),
    (
        "cryptography.hazmat.primitives.kdf.pbkdf2.PBKDF2HMAC",
        &["algorithm", "length", "salt", "iterations"],
    ),
    (
        "cryptography.hazmat.primitives.kdf.scrypt.Scrypt",
        &["salt", "length", "n", "r", "p"],
    ),
    (
        "cryptography.hazmat.primitives.kdf.argon2.Argon2id",
        &["salt", "length", "iterations", "lanes", "memory_cost"],
    ),
];

fn bad_alg(s: &str) -> bool {
    matches!(
        s,
        "RS256"
            | "RS384"
            | "RS512"
            | "PS256"
            | "PS384"
            | "PS512"
            | "ES256"
            | "ES256K"
            | "ES384"
            | "ES512"
            | "EdDSA"
    )
}

fn symmetric_alg(s: &str) -> bool {
    matches!(s, "HS256" | "HS384" | "HS512")
}

fn text<'a>(v: &'a Value, k: &str) -> Option<&'a str> {
    v.get(k)?.as_str()
}
fn tag(v: &Value) -> &str {
    text(v, "_type").unwrap_or("")
}
fn array<'a>(v: &'a Value, k: &str) -> Option<&'a [Value]> {
    if let Value::Arr(xs) = v.get(k)? {
        Some(xs)
    } else {
        None
    }
}
fn literal(v: &Value) -> Option<&Value> {
    (tag(v) == "Constant").then(|| v.get("value")).flatten()
}
fn word(v: &Value) -> Option<&str> {
    literal(v)?.as_str()
}
fn flag(v: Option<&&Value>, b: bool) -> bool {
    matches!(v.and_then(|n| literal(n)), Some(Value::Bool(value)) if *value == b)
}

type Fields<'a> = BTreeMap<&'a str, &'a Value>;
fn dictionary(v: &Value) -> Option<Fields<'_>> {
    if tag(v) != "Dict" {
        return None;
    }
    let keys = array(v, "keys")?;
    let values = array(v, "values")?;
    if keys.len() != values.len() {
        return None;
    }
    let mut result = Fields::new();
    for (key, value) in keys.iter().zip(values) {
        if result.insert(word(key)?, value).is_some() {
            return None;
        }
    }
    Some(result)
}

fn data(v: &Value, bound: &BTreeSet<String>) -> bool {
    match tag(v) {
        "Constant" => match literal(v) {
            Some(Value::Null | Value::Bool(_) | Value::Str(_) | Value::Int(_)) => true,
            Some(Value::Obj(m)) if m.len() == 1 && m[0].0 == "bytes_hex" => m[0]
                .1
                .as_str()
                .is_some_and(|s| s.len() % 2 == 0 && s.bytes().all(|b| b.is_ascii_hexdigit())),
            _ => false,
        },
        "Name" => text(v, "id").is_some_and(|s| bound.contains(s)),
        "List" | "Tuple" => array(v, "elts").is_some_and(|a| a.iter().all(|n| data(n, bound))),
        "Dict" => dictionary(v).is_some_and(|d| d.values().all(|n| data(n, bound))),
        _ => false,
    }
}

fn dotted(v: &Value) -> Option<String> {
    match tag(v) {
        "Name" => Some(text(v, "id")?.to_owned()),
        "Attribute" => Some(format!("{}.{}", dotted(v.get("value")?)?, text(v, "attr")?)),
        _ => None,
    }
}

fn resolve(call: &Value, imports: &BTreeMap<String, String>) -> Option<String> {
    let spelling = dotted(call.get("func")?)?;
    let mut head = spelling.as_str();
    loop {
        if let Some(binding) = imports.get(head) {
            return Some(format!("{}{}", binding, &spelling[head.len()..]));
        }
        head = head.rsplit_once('.')?.0;
    }
}

fn hash_call(target: &str) -> bool {
    matches!(
        target.strip_prefix(PRIM),
        Some("hashes.SHA256" | "hashes.SHA384" | "hashes.SHA512")
    )
}
fn bad_call(target: &str) -> bool {
    target
        .strip_prefix(ASYM)
        .is_some_and(|s| BAD_CALLS.contains(&s))
}

#[derive(Default)]
struct Scope {
    used: BTreeSet<String>,
    bound: BTreeSet<String>,
    imports: BTreeMap<String, String>,
}

fn add_import(root: &str, stmt: &Value, scope: &mut Scope) -> Option<bool> {
    let from = tag(stmt) == "ImportFrom";
    if from && !matches!(stmt.get("level"),Some(Value::Int(n)) if n == "0") {
        return None;
    }
    let names = array(stmt, "names")?;
    if names.is_empty() {
        return None;
    }
    let mut canonical = true;
    for item in names {
        let name = text(item, "name")?;
        if tag(item) != "alias" || name == "*" {
            return None;
        }
        let full = if from {
            format!("{}.{}", text(stmt, "module")?, name)
        } else {
            name.to_owned()
        };
        let local = match item.get("asname")? {
            Value::Null => name,
            Value::Str(alias) => {
                canonical = false;
                alias
            }
            _ => return None,
        };
        if !scope.used.insert(local.split('.').next()?.to_owned()) {
            return None;
        }
        match root {
            "pyjwt" => {
                if !matches!(full.as_str(), "jwt" | "jwt.encode" | "jwt.decode") {
                    return None;
                }
                canonical &= full == "jwt";
            }
            "pycrypto" => {
                let known_positive = hash_call(&full)
                    || full == format!("{PRIM}hashes")
                    || CONSTRUCTORS.iter().any(|(c, _)| {
                        *c == full || c.rsplit_once('.').map(|t| t.0) == Some(full.as_str())
                    });
                if !known_positive {
                    let prefix = full.clone() + ".";
                    let known_prefix = CONSTRUCTORS.iter().any(|(c, _)| c.starts_with(&prefix))
                        || BAD_CALLS.iter().any(|c| {
                            let bad = format!("{ASYM}{c}");
                            bad == full || bad.starts_with(&prefix)
                        });
                    if !known_prefix {
                        return None;
                    }
                    canonical = false;
                }
            }
            _ => return None,
        }
        scope.imports.insert(local.to_owned(), full);
    }
    Some(canonical)
}

fn keywords(call: &Value) -> Option<Fields<'_>> {
    let mut map = Fields::new();
    for k in array(call, "keywords")? {
        if tag(k) != "keyword" {
            return None;
        }
        let name = match k.get("arg")? {
            Value::Null => "**",
            Value::Str(s) => s,
            _ => return None,
        };
        if map.insert(name, k.get("value")?).is_some() {
            return None;
        }
    }
    Some(map)
}

fn jwt(target: &str, args: &[Value], kw: &Fields<'_>, bound: &BTreeSet<String>) -> Observation {
    let decode = target == "jwt.decode";
    let selection = kw.get(if decode { "algorithms" } else { "algorithm" });
    let list = selection
        .filter(|s| decode && matches!(tag(s), "List" | "Tuple"))
        .and_then(|s| array(s, "elts"));
    let mut words = Vec::new();
    if let Some(values) = list {
        words.extend(values.iter().map(word));
    } else {
        words.push(selection.and_then(|s| word(s)));
    }
    let opts = kw.get("options").and_then(|o| dictionary(o));
    let headers = kw.get("headers").and_then(|o| dictionary(o));
    if words.iter().flatten().any(|w| bad_alg(w))
        || (!decode
            && headers
                .as_ref()
                .and_then(|h| h.get("alg"))
                .and_then(|v| word(v))
                .is_some_and(bad_alg))
        || flag(kw.get("verify"), false)
        || flag(opts.as_ref().and_then(|h| h.get("verify_signature")), false)
    {
        return Prohibited;
    }
    if words.is_empty()
        || !words.iter().all(|w| w.is_some_and(symmetric_alg))
        || args.len() != 2
        || !args.iter().all(|a| data(a, bound))
    {
        return Unknown;
    }
    if decode {
        if list.is_none()
            || !kw
                .keys()
                .all(|k| matches!(*k, "algorithms" | "options" | "verify"))
            || !opts.is_some_and(|h| h.len() == 1 && flag(h.get("verify_signature"), true))
            || (kw.contains_key("verify") && !flag(kw.get("verify"), true))
        {
            return Unknown;
        }
    } else {
        if !kw.keys().all(|k| matches!(*k, "algorithm" | "headers")) {
            return Unknown;
        }
        if kw.contains_key("headers")
            && !headers.is_some_and(|h| {
                h.iter().all(|(k, v)| match *k {
                    "alg" => word(v).is_some_and(symmetric_alg),
                    "typ" | "kid" => word(v).is_some(),
                    _ => false,
                })
            })
        {
            return Unknown;
        }
    }
    Safe
}

fn crypto(target: &str, args: &[Value], kw: &Fields<'_>, scope: &Scope) -> Observation {
    if bad_call(target) {
        return Prohibited;
    }
    let Some((_, params)) = CONSTRUCTORS.iter().find(|(c, _)| *c == target) else {
        return Unknown;
    };
    if args.len() > params.len()
        || kw.len() + args.len() != params.len()
        || !params[args.len()..].iter().all(|p| kw.contains_key(p))
    {
        return Unknown;
    }
    for v in args.iter().chain(kw.values().copied()) {
        if tag(v) == "Call" {
            let inner = resolve(v, &scope.imports);
            if inner.as_deref().is_some_and(bad_call) {
                return Prohibited;
            }
            if inner.as_deref().is_some_and(hash_call)
                && array(v, "args").is_some_and(|a| a.is_empty())
                && array(v, "keywords").is_some_and(|a| a.is_empty())
            {
                continue;
            }
        }
        if !data(v, &scope.bound) {
            return Unknown;
        }
    }
    Safe
}

fn may_dispatch(v: &Value) -> bool {
    match v {
        Value::Obj(o) => {
            matches!(
                tag(v),
                "Call" | "NamedExpr" | "Attribute" | "Subscript" | "Starred"
            ) || o.iter().any(|(_, v)| may_dispatch(v))
        }
        Value::Arr(a) => a.iter().any(may_dispatch),
        _ => false,
    }
}

fn module(root: &str, tree: &Value) -> Option<Observation> {
    if tag(tree) != "Module" {
        return None;
    }
    let mut scope = Scope::default();
    let mut closed = true;
    let mut saw_site = false;
    for stmt in array(tree, "body")? {
        if matches!(tag(stmt), "Import" | "ImportFrom") {
            closed &= add_import(root, stmt, &mut scope)?;
            continue;
        }
        let name = match tag(stmt) {
            "Assign" => {
                let [target] = array(stmt, "targets")? else {
                    return None;
                };
                if tag(target) != "Name" {
                    return None;
                }
                let name = text(target, "id")?;
                if name.starts_with("__") || !scope.used.insert(name.to_owned()) {
                    return None;
                }
                Some(name)
            }
            "Expr" => None,
            _ => return None,
        };
        let expr = stmt.get("value")?;
        if data(expr, &scope.bound) {
            if let Some(name) = name {
                scope.bound.insert(name.to_owned());
            }
            continue;
        }
        if tag(expr) != "Call" {
            return None;
        }
        let target = resolve(expr, &scope.imports)?;
        let args = array(expr, "args")?;
        let kw = keywords(expr)?;
        let verdict = match root {
            "pyjwt" if matches!(target.as_str(), "jwt.encode" | "jwt.decode") => {
                jwt(&target, args, &kw, &scope.bound)
            }
            "pycrypto"
                if bad_call(&target)
                    || hash_call(&target)
                    || CONSTRUCTORS.iter().any(|(c, _)| *c == target) =>
            {
                crypto(&target, args, &kw, &scope)
            }
            _ => return None,
        };
        saw_site = true;
        match verdict {
            Prohibited => return Some(Prohibited),
            Unknown => {
                if args.iter().chain(kw.values().copied()).any(may_dispatch) {
                    return None;
                }
                closed = false;
            }
            Safe => (),
        }
    }
    Some(if saw_site && closed { Safe } else { Unknown })
}

pub(super) fn observe(root: &str, input: &str) -> Observation {
    parse_unique(input.as_bytes())
        .ok()
        .and_then(|tree| module(root, &tree))
        .unwrap_or(Unknown)
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn import_only_and_malformed_are_unknown() {
        for input in [
            "",
            r#"{"_type":"Module","body":[]}"#,
            r#"{"_type":"Module","body":[{"_type":"Import","names":[{"_type":"alias","name":"jwt","asname":null}]}]}"#,
        ] {
            assert!(matches!(observe("pyjwt", input), Unknown));
        }
    }

    #[test]
    fn jwt_mixed_selection_preserves_negative_witness() {
        let call = parse_unique(br#"{"keywords":[{"_type":"keyword","arg":"algorithms","value":{"_type":"List","elts":[{"_type":"Constant","value":"HS256"},{"_type":"Constant","value":"RS256"}]}}]}"#).unwrap();
        assert!(matches!(
            jwt(
                "jwt.decode",
                &[],
                &keywords(&call).unwrap(),
                &BTreeSet::new()
            ),
            Prohibited
        ));
    }

    #[test]
    fn signed_encode_and_aesgcm() {
        let key = parse_unique(br#"{"_type":"Constant","value":{"bytes_hex":"00"}}"#).unwrap();
        let call = parse_unique(br#"{"keywords":[{"_type":"keyword","arg":"algorithm","value":{"_type":"Constant","value":"HS256"}}]}"#).unwrap();
        let payload = parse_unique(br#"{"_type":"Dict","keys":[],"values":[]}"#).unwrap();
        assert!(matches!(
            jwt(
                "jwt.encode",
                &[payload, key.clone()],
                &keywords(&call).unwrap(),
                &BTreeSet::new()
            ),
            Safe
        ));
        assert!(matches!(
            crypto(CONSTRUCTORS[0].0, &[key], &Fields::new(), &Scope::default()),
            Safe
        ));
        assert!(matches!(
            crypto(
                "cryptography.hazmat.primitives.asymmetric.ec.ECDH",
                &[],
                &Fields::new(),
                &Scope::default()
            ),
            Prohibited
        ));
    }
}
