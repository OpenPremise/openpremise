use crate::json::{self, Value};
use std::collections::BTreeSet;

fn key_value(line: &str) -> Option<(&str, Option<&str>)> {
    let (key, rest) = line.split_once(':')?;
    if key != "\"@type\""
        && (!lead(key)
            || !key
                .bytes()
                .all(|b| b.is_ascii_alphanumeric() || b"_.@/-".contains(&b)))
    {
        return None;
    }
    let key = if key == "\"@type\"" { "@type" } else { key };
    Some((
        key,
        if rest.is_empty() {
            None
        } else {
            Some(rest.strip_prefix(' ').filter(|s| !s.is_empty())?)
        },
    ))
}

fn lead(value: &str) -> bool {
    value
        .bytes()
        .next()
        .is_some_and(|b| b.is_ascii_alphabetic() || b == b'_')
}

fn scalar(value: &str) -> Option<Value> {
    if value.starts_with(['"', '[', '{']) || matches!(value, "true" | "false" | "null") {
        json::parse_unique(value.as_bytes()).ok()
    } else if value.bytes().all(|b| b.is_ascii_digit()) {
        Some(Value::Int(value.to_owned()))
    } else if lead(value)
        && value
            .bytes()
            .all(|b| b.is_ascii_alphanumeric() || b"_.@/: +-".contains(&b))
        && value == value.trim()
        && !value.contains(": ")
        && !value.ends_with(':')
        && !matches!(
            value.to_ascii_lowercase().as_str(),
            "true" | "false" | "null" | "yes" | "no" | "on" | "off" | "y" | "n"
        )
    {
        Some(Value::Str(value.to_owned()))
    } else {
        None
    }
}

fn yaml_node(lines: &mut &[(usize, &str)], depth: usize) -> Option<Value> {
    let (indent, first) = *lines.first()?;
    if depth > 32 || indent != depth * 2 {
        return None;
    }
    let sequence = first == "-" || first.starts_with("- ");
    let mut values = Vec::new();
    let mut fields = Vec::new();
    while let Some((&(_, line), tail)) = lines.split_first().filter(|(row, _)| row.0 == indent) {
        *lines = tail;
        if sequence {
            values.push(if line == "-" {
                yaml_node(lines, depth + 1)?
            } else {
                scalar(line.strip_prefix("- ")?)?
            });
        } else {
            let (key, value) = key_value(line)?;
            if fields.iter().any(|(seen, _)| seen == key) {
                return None;
            }
            let value = match value {
                Some(text) => scalar(text)?,
                None => yaml_node(lines, depth + 1)?,
            };
            fields.push((key.to_owned(), value));
        }
    }
    Some(if sequence {
        Value::Arr(values)
    } else {
        Value::Obj(fields)
    })
}

pub(super) fn load(source: &str, json_only: bool) -> Option<Value> {
    if source.len() > 131072
        || source.contains(['\r', '\u{85}', '\u{2028}', '\u{2029}', '\u{feff}'])
    {
        return None;
    }
    if json_only
        || source
            .trim_start_matches([' ', '\n', '\t'])
            .starts_with(['{', '['])
    {
        return json::parse_unique(source.as_bytes()).ok();
    }
    if source.chars().any(|ch| ch < ' ' && ch != '\n') {
        return None;
    }
    let mut lines = Vec::new();
    for line in source.lines().filter(|s| !s.trim_matches(' ').is_empty()) {
        let text = line.trim_start_matches(' ');
        let indent = line.len() - text.len();
        if let Some(value) = text.strip_prefix("- ").filter(|s| key_value(s).is_some()) {
            lines.extend([(indent, "-"), (indent + 2, value)]);
        } else {
            lines.push((indent, text));
        }
    }
    let mut input = lines.as_slice();
    let node = yaml_node(&mut input, 0)?;
    input.is_empty().then_some(node)
}

pub(super) fn fields<'a>(
    v: &'a Value,
    keys: &[&str],
    exact: bool,
) -> Option<&'a [(String, Value)]> {
    let Value::Obj(fields) = v else { return None };
    ((!exact || fields.len() == keys.len())
        && fields.iter().all(|(k, _)| keys.contains(&k.as_str())))
    .then_some(fields)
}

fn string<'a>(v: &'a Value, key: &str) -> Option<&'a str> {
    v.get(key)?.as_str()
}

fn single(value: &Value) -> Option<&Value> {
    let Value::Arr(items) = value else {
        return None;
    };
    let [item] = items.as_slice() else {
        return None;
    };
    Some(item)
}

fn curves(curves: &[&str]) -> &'static str {
    let classical = |s| {
        matches!(
            s,
            "X25519"
                | "P-256"
                | "P-384"
                | "P-521"
                | "prime256v1"
                | "secp256r1"
                | "secp384r1"
                | "secp521r1"
        )
    };
    if curves.is_empty()
        || curves
            .iter()
            .any(|s| *s != "X25519MLKEM768" && !classical(s))
    {
        "unknown"
    } else if !curves.contains(&"X25519MLKEM768") {
        "unsafe"
    } else if curves.iter().any(|s| classical(s)) {
        "transition"
    } else if curves == ["X25519MLKEM768"] {
        "strict"
    } else {
        "unknown"
    }
}

fn groups(value: Option<&Value>) -> &'static str {
    let Some(Value::Arr(items)) = value else {
        return "unknown";
    };
    let Some(items) = items.iter().map(Value::as_str).collect::<Option<Vec<_>>>() else {
        return "unknown";
    };
    curves(&items)
}

fn envoy(source: &Value) -> Option<&'static str> {
    fields(source, &["name", "typed_config"], true)?;
    if string(source, "name")? != "envoy.transport_sockets.tls" {
        return None;
    }
    let config = source.get("typed_config")?;
    fields(config, &["@type", "common_tls_context"], false)?;
    if string(config, "@type")?
        != "type.googleapis.com/envoy.extensions.transport_sockets.tls.v3.DownstreamTlsContext"
    {
        return None;
    }
    let common = config.get("common_tls_context")?;
    fields(common, &["tls_params", "tls_certificates"], false)?;
    let params = common.get("tls_params")?;
    fields(
        params,
        &[
            "tls_minimum_protocol_version",
            "tls_maximum_protocol_version",
            "ecdh_curves",
        ],
        false,
    )?;
    let bounds = [
        string(params, "tls_minimum_protocol_version"),
        string(params, "tls_maximum_protocol_version"),
    ];
    if bounds
        .iter()
        .any(|b| matches!(b, Some("TLSv1_0" | "TLSv1_1" | "TLSv1_2")))
    {
        return Some("unsafe");
    }
    let group = groups(params.get("ecdh_curves"));
    if matches!(group, "unsafe" | "transition") {
        return Some(group);
    }
    if bounds != [Some("TLSv1_3"); 2] {
        return None;
    }
    let cert = single(common.get("tls_certificates")?)?;
    for (_, value) in fields(cert, &["certificate_chain", "private_key"], true)? {
        fields(value, &["filename"], true)?;
        let name = string(value, "filename")?;
        if name.is_empty()
            || !name
                .bytes()
                .all(|b| b.is_ascii_alphanumeric() || b"_./-".contains(&b))
        {
            return None;
        }
    }
    Some(group)
}

fn name(value: Option<&Value>, default: &str) -> bool {
    let value = match value {
        Some(v) => v.as_str().unwrap_or_default(),
        None => default,
    };
    let alnum = |b: u8| b.is_ascii_lowercase() || b.is_ascii_digit();
    value.len() <= 63
        && value.bytes().next().is_some_and(alnum)
        && value.bytes().last().is_some_and(alnum)
        && value.bytes().all(|b| alnum(b) || b == b'-')
}

fn gateway(obj: &Value) -> Option<&'static str> {
    fields(obj, &["apiVersion", "kind", "metadata", "spec"], false)?;
    let metadata = obj.get("metadata")?;
    fields(metadata, &["name", "namespace"], false)?;
    if !name(metadata.get("name"), "") || !name(metadata.get("namespace"), "default") {
        return None;
    }
    let spec = obj.get("spec")?;
    fields(spec, &["targetRefs", "tls"], true)?;
    let target = single(spec.get("targetRefs")?)?;
    fields(target, &["group", "kind", "name", "sectionName"], false)?;
    if string(target, "group")? != "gateway.networking.k8s.io"
        || string(target, "kind")? != "Gateway"
        || !name(target.get("name"), "")
        || !name(target.get("sectionName"), "default")
    {
        return None;
    }
    let tls = spec.get("tls")?;
    fields(tls, &["minVersion", "maxVersion", "ecdhCurves"], false)?;
    let bounds = [string(tls, "minVersion"), string(tls, "maxVersion")];
    if bounds
        .iter()
        .any(|b| matches!(b, Some("1.0" | "1.1" | "1.2")))
    {
        return Some("unsafe");
    }
    let group = groups(tls.get("ecdhCurves"));
    (matches!(group, "unsafe" | "transition") || bounds == [Some("1.3"); 2]).then_some(group)
}

fn ingress(obj: &Value) -> Option<&'static str> {
    if string(obj, "apiVersion")? != "v1" || string(obj, "kind")? != "ConfigMap" {
        return None;
    }
    fields(obj, &["apiVersion", "kind", "metadata", "data"], false)?;
    let metadata = obj.get("metadata")?;
    fields(metadata, &["name", "namespace"], false)?;
    if !name(metadata.get("name"), "") || !name(metadata.get("namespace"), "") {
        return None;
    }
    let data = obj.get("data")?;
    fields(data, &["ssl-protocols", "ssl-ecdh-curve"], true)?;
    let protocols = string(data, "ssl-protocols")?;
    let curves_value = string(data, "ssl-ecdh-curve")?;
    let mut seen = BTreeSet::new();
    for item in protocols.split(' ') {
        if !matches!(item, "TLSv1" | "TLSv1.1" | "TLSv1.2" | "TLSv1.3") || !seen.insert(item) {
            return None;
        }
    }
    if seen.iter().any(|s| *s != "TLSv1.3") {
        return Some("unsafe");
    }
    Some(curves(&curves_value.split(':').collect::<Vec<_>>()))
}

pub(super) fn classify(kind: &str, source: &str) -> &'static str {
    let Some(obj) = load(source, kind == "k8s-json") else {
        return "unknown";
    };
    match kind {
        "k8s-ingress-nginx-configmap" => ingress(&obj),
        "k8s-envoy" => envoy(&obj),
        _ => match (string(&obj, "apiVersion"), string(&obj, "kind")) {
            (Some("gateway.envoyproxy.io/v1alpha1"), Some("ClientTrafficPolicy")) => gateway(&obj),
            (Some("cert-manager.io/v1"), Some("Certificate")) => obj.get("spec").and_then(|spec| {
                let Value::Obj(_) = spec else { return None };
                let alg = match spec.get("privateKey") {
                    Some(Value::Obj(_)) => match spec.get("privateKey")?.get("algorithm") {
                        Some(alg) => alg.as_str()?,
                        None => "RSA",
                    },
                    Some(_) => return None,
                    None => "RSA",
                };
                matches!(alg, "RSA" | "ECDSA" | "Ed25519").then_some("unsafe")
            }),
            _ => None,
        },
    }
    .unwrap_or("unknown")
}
