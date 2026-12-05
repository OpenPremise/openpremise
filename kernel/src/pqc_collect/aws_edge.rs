use super::k8s;
use crate::json::{self, Value};

fn ident(s: &str) -> bool {
    s.bytes()
        .next()
        .is_some_and(|b| b.is_ascii_alphabetic() || b == b'_')
        && s.bytes()
            .all(|b| b.is_ascii_alphanumeric() || matches!(b, b'_' | b'-'))
}

fn tokens(mut source: &str) -> Option<Vec<&str>> {
    let mut tokens = Vec::new();
    while !source.is_empty() {
        source = source.trim_start_matches([' ', '\t']);
        if source.is_empty() {
            break;
        }
        if source.starts_with(['#']) || source.starts_with("//") {
            source = &source[source.find(['\r', '\n']).unwrap_or(source.len())..];
            continue;
        }
        if let Some(comment) = source.strip_prefix("/*") {
            source = comment.split_once("*/")?.1;
            continue;
        }
        let len = match source.as_bytes()[0] {
            b'\r' if source.starts_with("\r\n") => {
                tokens.push("\n");
                source = &source[2..];
                continue;
            }
            b'\n' | b'{' | b'}' | b'=' => 1,
            b'"' => {
                let end = 1 + source[1..].find(['"', '\\', '\r', '\n'])?;
                if source.as_bytes()[end] != b'"' {
                    return None;
                }
                end + 1
            }
            b'0'..=b'9' => source
                .find(|c: char| !c.is_ascii_digit())
                .unwrap_or(source.len()),
            b'a'..=b'z' | b'A'..=b'Z' | b'_' => source
                .find(|c: char| !(c.is_ascii_alphanumeric() || matches!(c, '_' | '-')))
                .unwrap_or(source.len()),
            _ => return None,
        };
        tokens.push(&source[..len]);
        source = &source[len..];
    }
    Some(tokens)
}

fn scalar(token: &str) -> Option<Value> {
    if token.starts_with('"') && token.contains(['$', '%']) {
        return None;
    }
    json::parse_unique(token.as_bytes()).ok()
}

fn take<'a>(tokens: &mut &'a [&'a str]) -> Option<&'a str> {
    let (item, rest) = tokens.split_first()?;
    *tokens = rest;
    Some(item)
}

fn body<'a>(input: &mut &'a [&'a str], depth: usize) -> Option<Value> {
    if depth > 16 || take(input)? != "{" {
        return None;
    }
    if let Some(rest) = input.strip_prefix(&["}"]) {
        *input = rest;
        return Some(Value::Obj(Vec::new()));
    }
    let multiline = input.first() == Some(&"\n");
    let mut fields = Vec::new();
    loop {
        let key = take(input)?;
        if multiline {
            if key == "}" {
                return Some(Value::Obj(fields));
            }
            if key == "\n" {
                continue;
            }
        }
        if !ident(key) || fields.iter().any(|(k, _)| k == key) {
            return None;
        }
        let value = if let Some(rest) = input.strip_prefix(&["="]) {
            *input = rest;
            scalar(take(input)?)?
        } else if multiline {
            body(input, depth + 1)?
        } else {
            return None;
        };
        fields.push((key.to_owned(), value));
        match (multiline, take(input)?) {
            (true, "\n") => {}
            (false, "}") => return Some(Value::Obj(fields)),
            _ => return None,
        }
    }
}

fn terraform(source: &str) -> Option<&'static str> {
    let tokens = tokens(source)?;
    let mut input = tokens.as_slice();
    while input.first() == Some(&"\n") {
        take(&mut input)?;
    }
    if take(&mut input)? != "resource" {
        return None;
    }
    let name = scalar(take(&mut input)?)?;
    let label = scalar(take(&mut input)?)?;
    if !ident(label.as_str()?) {
        return None;
    }
    let body = body(&mut input, 0)?;
    if input.iter().any(|&s| s != "\n")
        || ["count", "for_each", "provider"]
            .iter()
            .any(|key| body.get(key).is_some())
    {
        return None;
    }
    Some(resource(name.as_str()?, &body, false))
}

fn cloudformation(source: &str, json: bool) -> Option<&'static str> {
    let template = k8s::load(source, json)?;
    if template.get("Transform").is_some() || template.get("Fn::Transform").is_some() {
        return None;
    }
    let Value::Obj(rows) = template.get("Resources")? else {
        return None;
    };
    let mut result = "unknown";
    for (_, node) in rows {
        let Value::Obj(_) = node else { return None };
        if ["Condition", "Fn::ForEach", "Fn::Transform"]
            .iter()
            .any(|key| node.get(key).is_some())
        {
            return None;
        }
        let name = match node.get("Type").and_then(Value::as_str) {
            Some("AWS::ElasticLoadBalancingV2::Listener") => "aws_lb_listener",
            Some("AWS::CloudFront::Distribution") => "aws_cloudfront_distribution",
            Some("AWS::CertificateManager::Certificate") => "aws_acm_certificate",
            _ => continue,
        };
        let empty = Value::Obj(Vec::new());
        let props = node.get("Properties").unwrap_or(&empty);
        if !matches!(props, Value::Obj(_)) {
            continue;
        }
        let state = resource(name, props, true);
        if state == "unsafe" || (result == "unknown" && state == "transition") {
            result = state;
        }
    }
    Some(result)
}

fn resource(name: &str, body: &Value, cfn: bool) -> &'static str {
    match name {
        "aws_lb_listener" => {
            let protocol = body
                .get(if cfn { "Protocol" } else { "protocol" })
                .and_then(Value::as_str);
            let policy = body
                .get(if cfn { "SslPolicy" } else { "ssl_policy" })
                .and_then(Value::as_str);
            if protocol != Some("HTTPS") {
                return "unknown";
            }
            match policy {
                Some(
                    "ELBSecurityPolicy-TLS13-1-3-PQ-2025-09"
                    | "ELBSecurityPolicy-TLS13-1-3-FIPS-PQ-2025-09",
                ) => "transition",
                Some(
                    "ELBSecurityPolicy-2015-05"
                    | "ELBSecurityPolicy-2016-08"
                    | "ELBSecurityPolicy-FS-2018-06"
                    | "ELBSecurityPolicy-TLS-1-1-2017-01"
                    | "ELBSecurityPolicy-TLS-1-2-2017-01"
                    | "ELBSecurityPolicy-TLS-1-2-Ext-2018-06"
                    | "ELBSecurityPolicy-TLS13-1-3-2021-06"
                    | "ELBSecurityPolicy-TLS13-1-2-2021-06"
                    | "ELBSecurityPolicy-TLS13-1-2-Res-2021-06"
                    | "ELBSecurityPolicy-TLS13-1-2-PQ-2025-09"
                    | "ELBSecurityPolicy-TLS13-1-2-Res-PQ-2025-09"
                    | "ELBSecurityPolicy-TLS13-1-2-Ext1-PQ-2025-09"
                    | "ELBSecurityPolicy-TLS13-1-2-Ext2-PQ-2025-09"
                    | "ELBSecurityPolicy-TLS13-1-0-PQ-2025-09",
                ) => "unsafe",
                _ => "unknown",
            }
        }
        "aws_cloudfront_distribution" => {
            let (viewer, min, default) = if cfn {
                (
                    body.get("DistributionConfig")
                        .and_then(|d| d.get("ViewerCertificate")),
                    "MinimumProtocolVersion",
                    "CloudFrontDefaultCertificate",
                )
            } else {
                (
                    body.get("viewer_certificate"),
                    "minimum_protocol_version",
                    "cloudfront_default_certificate",
                )
            };
            let Some(viewer) = viewer else {
                return "unknown";
            };
            if matches!(viewer.get(default), Some(Value::Bool(true)))
                || matches!(
                    viewer.get(min).and_then(Value::as_str),
                    Some(
                        "SSLv3"
                            | "TLSv1"
                            | "TLSv1_2016"
                            | "TLSv1.1"
                            | "TLSv1.1_2016"
                            | "TLSv1.2"
                            | "TLSv1.2_2018"
                            | "TLSv1.2_2019"
                            | "TLSv1.2_2021"
                            | "TLSv1.2_2025"
                    )
                )
            {
                "unsafe"
            } else {
                "unknown"
            }
        }
        "aws_acm_certificate" => {
            if !cfn
                && ["private_key", "certificate_body", "certificate_chain"]
                    .iter()
                    .any(|key| body.get(key).is_some())
            {
                return "unknown";
            }
            let alg = match body.get(if cfn { "KeyAlgorithm" } else { "key_algorithm" }) {
                Some(v) => v.as_str(),
                None => Some("RSA_2048"),
            };
            if matches!(
                alg,
                Some(
                    "RSA_1024"
                        | "RSA_2048"
                        | "RSA_3072"
                        | "RSA_4096"
                        | "EC_prime256v1"
                        | "EC_secp384r1"
                        | "EC_secp521r1"
                )
            ) {
                "unsafe"
            } else {
                "unknown"
            }
        }
        _ => "unknown",
    }
}

pub(super) fn classify(kind: &str, source: &str) -> &'static str {
    match kind {
        "aws-edge-tf" => terraform(source),
        "aws-edge-cfn" | "aws-edge-cfn-json" | "aws-edge-cfn-yaml" => {
            cloudformation(source, kind == "aws-edge-cfn-json")
        }
        _ => None,
    }
    .unwrap_or("unknown")
}
