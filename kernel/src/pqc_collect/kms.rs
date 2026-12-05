//! PQC-KMS-1 candidate reader. Each input is a complete source file, or its
//! locally parsed Module tree. Unsupported grammar cannot yield Safe.
use super::Observation;
use super::Observation::{Prohibited, Safe, Unknown};
use crate::json::{Value, parse_unique};
use std::collections::{BTreeMap, BTreeSet};

fn key_spec(value: Option<&str>, usage: Option<&str>) -> Observation {
    match value {
        Some("SYMMETRIC_DEFAULT") if matches!(usage, None | Some("ENCRYPT_DECRYPT")) => Safe,
        Some("HMAC_224" | "HMAC_256" | "HMAC_384" | "HMAC_512")
            if usage == Some("GENERATE_VERIFY_MAC") =>
        {
            Safe
        }
        Some("ML_DSA_44" | "ML_DSA_65" | "ML_DSA_87") if usage == Some("SIGN_VERIFY") => Safe,
        Some(
            "RSA_2048"
            | "RSA_3072"
            | "RSA_4096"
            | "SM2"
            | "ECC_NIST_P256"
            | "ECC_NIST_P384"
            | "ECC_NIST_P521"
            | "ECC_SECG_P256K1"
            | "ECC_NIST_EDWARDS25519",
        ) => Prohibited,
        _ => Unknown,
    }
}

fn aggregate(verdicts: impl IntoIterator<Item = Observation>) -> Observation {
    let mut seen = false;
    let mut incomplete = false;
    for verdict in verdicts {
        seen = true;
        match verdict {
            Prohibited => return Prohibited,
            Unknown => incomplete = true,
            Safe => {}
        }
    }
    if seen && !incomplete { Safe } else { Unknown }
}

fn string<'a>(v: &'a Value, field: &str) -> Option<&'a str> {
    v.get(field)?.as_str()
}

fn items<'a>(v: &'a Value, field: &str) -> Option<&'a [Value]> {
    match v.get(field)? {
        Value::Arr(items) => Some(items),
        _ => None,
    }
}

fn node(v: &Value, kind: &str) -> bool {
    string(v, "_type") == Some(kind)
}

fn name(v: &Value) -> Option<&str> {
    if node(v, "Name") {
        string(v, "id")
    } else {
        None
    }
}

fn literal(v: &Value) -> Option<&str> {
    if node(v, "Constant") {
        string(v, "value")
    } else {
        None
    }
}

fn method(call: &Value, receiver: &str, method: &str) -> Option<()> {
    let f = call.get("func")?;
    (node(call, "Call")
        && node(f, "Attribute")
        && string(f, "attr") == Some(method)
        && name(f.get("value")?) == Some(receiver))
    .then_some(())
}

fn assignment_target(stmt: &Value) -> Option<&str> {
    let [target] = items(stmt, "targets")? else {
        return None;
    };
    if node(stmt, "Assign") {
        name(target)
    } else {
        None
    }
}

fn sdk(tree: &Value) -> Option<Observation> {
    let [import, binding, calls @ ..] = items(tree, "body")? else {
        return None;
    };
    let [alias] = items(import, "names")? else {
        return None;
    };
    if !node(tree, "Module")
        || !node(import, "Import")
        || !node(alias, "alias")
        || string(alias, "name") != Some("boto3")
    {
        return None;
    }
    let (module, aliased) = match alias.get("asname")? {
        Value::Null => ("boto3", false),
        Value::Str(name) => (name.as_str(), true),
        _ => return None,
    };
    let receiver = assignment_target(binding)?;
    if receiver == module || receiver == "__debug__" {
        return None;
    }
    let client = binding.get("value")?;
    method(client, module, "client")?;
    let [service] = items(client, "args")? else {
        return None;
    };
    if literal(service) != Some("kms") || !items(client, "keywords")?.is_empty() {
        return None;
    }
    let mut results = Vec::new();
    if aliased {
        results.push(Unknown);
    }
    for statement in calls {
        match sdk_call(statement, module, receiver) {
            Some(verdict) => results.push(verdict),
            None => {
                results.push(Unknown);
                // An unsupported statement can invalidate subsequent bindings.
                break;
            }
        }
    }
    Some(aggregate(results))
}

fn sdk_call(stmt: &Value, module: &str, receiver: &str) -> Option<Observation> {
    if !node(stmt, "Expr") {
        let target = assignment_target(stmt)?;
        if [module, "__debug__", receiver].contains(&target) {
            return None;
        }
    }
    let call = stmt.get("value")?;
    method(call, receiver, "create_key")?;
    if !items(call, "args")?.is_empty() {
        return None;
    }
    let mut args = BTreeMap::new();
    for kw in items(call, "keywords")? {
        if !node(kw, "keyword") {
            return None;
        }
        let field = string(kw, "arg")?;
        if ![
            "KeySpec",
            "CustomerMasterKeySpec",
            "Description",
            "KeyUsage",
        ]
        .contains(&field)
            || args.insert(field, literal(kw.get("value")?)?).is_some()
        {
            return None;
        }
    }
    let verdict = match (args.get("KeySpec"), args.get("CustomerMasterKeySpec")) {
        (Some(value), None) => key_spec(Some(value), args.get("KeyUsage").copied()),
        (None, Some(value)) if !value.starts_with("ML_DSA_") => {
            key_spec(Some(value), args.get("KeyUsage").copied())
        }
        _ => Unknown,
    };
    Some(verdict)
}

fn logical_id(text: &str) -> bool {
    text.starts_with(|c: char| c.is_ascii_alphabetic())
        && text.bytes().all(|c| c.is_ascii_alphanumeric())
}

fn cloudformation(doc: &Value) -> Option<Observation> {
    let Value::Obj(root) = doc else { return None };
    if root
        .iter()
        .any(|(k, _)| k != "Resources" && k != "AWSTemplateFormatVersion")
    {
        return None;
    }
    if let Some(version) = doc.get("AWSTemplateFormatVersion") {
        if version.as_str() != Some("2010-09-09") {
            return None;
        }
    }
    let Value::Obj(resources) = doc.get("Resources")? else {
        return None;
    };
    Some(aggregate(resources.iter().map(|(id, r)| {
        if !logical_id(id) {
            return Unknown;
        }
        cfn_resource(r).unwrap_or(Unknown)
    })))
}

fn cfn_resource(r: &Value) -> Option<Observation> {
    let Value::Obj(body) = r else { return None };
    if body.len() != 2 || string(r, "Type") != Some("AWS::KMS::Key") {
        return None;
    }
    let props = r.get("Properties")?;
    let Value::Obj(pairs) = props else {
        return None;
    };
    if pairs.iter().any(|(k, v)| {
        !["KeySpec", "KeyUsage", "Description"].contains(&k.as_str()) || v.as_str().is_none()
    }) {
        return None;
    }
    let observed = key_spec(string(props, "KeySpec"), string(props, "KeyUsage"));
    if observed == Safe
        && pairs
            .iter()
            .any(|(_, v)| v.as_str().is_some_and(|s| s.contains("{{")))
    {
        return Some(Unknown);
    }
    Some(observed)
}

fn simple_literal(s: &str) -> bool {
    !s.is_empty()
        && s.bytes()
            .all(|c| c.is_ascii_alphanumeric() || b" _.-:".contains(&c))
}

fn quoted(text: &str, quote: char) -> Option<&str> {
    let value = text.strip_prefix(quote)?.strip_suffix(quote)?;
    simple_literal(value).then_some(value)
}

fn yaml_string(text: &str) -> Option<&str> {
    if text.starts_with('"') {
        return quoted(text, '"');
    }
    if text.starts_with('\'') {
        return quoted(text, '\'');
    }
    if !text.starts_with(|c: char| c.is_ascii_alphabetic())
        || !text
            .bytes()
            .all(|c| c.is_ascii_alphanumeric() || b"_:".contains(&c))
        || ["y", "n", "yes", "no", "on", "off", "true", "false", "null"]
            .contains(&text.to_ascii_lowercase().as_str())
    {
        return None;
    }
    Some(text)
}

fn yaml_resources(input: &str) -> Option<Observation> {
    // Keep indentation and separators significant. Consume every nonblank line.
    let mut lines = input
        .lines()
        .filter(|l| !l.trim_matches(' ').is_empty())
        .peekable();
    if lines.next()? != "Resources:" {
        return None;
    }
    let mut ids = BTreeSet::new();
    let mut results = Vec::new();
    while let Some(line) = lines.next() {
        let id = line.strip_prefix("  ")?.strip_suffix(':')?;
        if !logical_id(id) || yaml_string(id).is_none() || !ids.insert(id) {
            return None;
        }
        let typ = lines.next()?.strip_prefix("    Type: ")?;
        if yaml_string(typ) != Some("AWS::KMS::Key") || lines.next()? != "    Properties:" {
            return None;
        }
        let mut properties = BTreeMap::new();
        while lines.peek().is_some_and(|l| l.starts_with("      ")) {
            let (field, value) = lines.next()?.strip_prefix("      ")?.split_once(": ")?;
            if !["KeySpec", "KeyUsage", "Description"].contains(&field)
                || properties.insert(field, yaml_string(value)?).is_some()
            {
                return None;
            }
        }
        results.push(key_spec(
            properties.get("KeySpec").copied(),
            properties.get("KeyUsage").copied(),
        ));
    }
    Some(aggregate(results))
}

fn hcl_name(value: &str) -> bool {
    value.starts_with(|c: char| c == '_' || c.is_ascii_alphabetic())
        && value
            .bytes()
            .all(|c| c.is_ascii_alphanumeric() || b"_-".contains(&c))
}

fn terraform(input: &str) -> Option<Observation> {
    let mut lines = input
        .lines()
        .map(str::trim)
        .filter(|l| !l.is_empty() && !l.starts_with('#') && !l.starts_with("//"));
    let mut names = BTreeSet::new();
    let mut results = Vec::new();
    while let Some(header) = lines.next() {
        let header = header.strip_suffix('{')?.trim_end();
        let words: Vec<_> = header.split_ascii_whitespace().collect();
        let ["resource", "\"aws_kms_key\"", label] = words.as_slice() else {
            return None;
        };
        let id = label.strip_prefix('"')?.strip_suffix('"')?;
        if !hcl_name(id) || !names.insert(id) {
            return None;
        }
        let mut props = BTreeMap::new();
        let mut dynamic = false;
        loop {
            let line = lines.next()?;
            if line == "}" {
                break;
            }
            let (field, raw) = line.split_once('=')?;
            let (field, raw) = (field.trim(), raw.trim());
            if !["customer_master_key_spec", "description", "key_usage"].contains(&field) {
                return None;
            }
            let value = match quoted(raw, '"') {
                Some(value) => Some(value),
                None if raw.strip_prefix("var.").is_some_and(hcl_name) => {
                    dynamic = true;
                    None
                }
                None => return None,
            };
            if props.insert(field, value).is_some() {
                return None;
            }
        }
        let spec = props.get("customer_master_key_spec").copied().flatten();
        results.push(
            match key_spec(spec, props.get("key_usage").copied().flatten()) {
                Safe if dynamic => Unknown,
                verdict => verdict,
            },
        );
    }
    Some(aggregate(results))
}

pub(super) fn observe(root: &str, input: &str) -> Observation {
    if input.len() > 524288 {
        return Unknown;
    }
    let source = input.replace("\r\n", "\n");
    if !source
        .bytes()
        .all(|b| matches!(b, b'\t' | b'\n' | 32..=126))
    {
        return Unknown;
    }
    let result = match root {
        "kms-python" => parse_unique(source.as_bytes()).ok().and_then(|v| sdk(&v)),
        "kms-cfn" if source.trim_start().starts_with('{') => parse_unique(source.as_bytes())
            .ok()
            .and_then(|v| cloudformation(&v)),
        "kms-cfn" => yaml_resources(&source),
        "kms-terraform" => terraform(&source),
        _ => None,
    };
    result.unwrap_or(Unknown)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn key_families() {
        assert!(matches!(
            key_spec(Some("ECC_NIST_EDWARDS25519"), None),
            Prohibited
        ));
        assert!(matches!(
            key_spec(Some("ML_DSA_87"), Some("SIGN_VERIFY")),
            Safe
        ));
        assert!(matches!(key_spec(Some("RSA_future"), None), Unknown));
        assert!(matches!(key_spec(Some("HMAC_224"), None), Unknown));
        assert!(matches!(
            key_spec(Some("ML_DSA_65"), Some("GENERATE_VERIFY_MAC")),
            Unknown
        ));
        assert!(matches!(
            key_spec(Some("SYMMETRIC_DEFAULT"), Some("ENCRYPT_DECRYPT")),
            Safe
        ));
        assert!(matches!(
            key_spec(Some("SYMMETRIC_DEFAULT"), Some("SIGN_VERIFY")),
            Unknown
        ));
    }

    #[test]
    fn yaml_complete_document() {
        let valid = "Resources:\n  Storage:\n    Type: AWS::KMS::Key\n    Properties:\n      KeySpec: SYMMETRIC_DEFAULT\n";
        assert!(matches!(observe("kms-cfn", valid), Safe));
        assert!(matches!(
            observe("kms-cfn", &valid.replace("SYMMETRIC_DEFAULT", "SM2")),
            Prohibited
        ));
        assert!(matches!(
            observe("kms-cfn", &format!("{valid}      KeySpec: RSA_2048\n")),
            Unknown
        ));
        assert!(matches!(
            observe("kms-cfn", &format!("Transform: Unknown\n{valid}")),
            Unknown
        ));
    }

    #[test]
    fn cfn_json_objects() {
        let valid = r#"{"Resources":{"MacKey":{"Type":"AWS::KMS::Key","Properties":{"KeySpec":"HMAC_224","KeyUsage":"GENERATE_VERIFY_MAC"}}}}"#;
        assert!(matches!(observe("kms-cfn", valid), Safe));
        assert!(matches!(
            observe("kms-cfn", &valid.replace("HMAC_224", "RSA_4096")),
            Prohibited
        ));
        assert!(matches!(
            observe(
                "kms-cfn",
                &valid.replace("\"HMAC_224\"", r#"{"Ref":"keySpec"}"#)
            ),
            Unknown
        ));
    }

    #[test]
    fn terraform_all_resources() {
        let first = "resource \"aws_kms_key\" \"first\" {\n  customer_master_key_spec = \"ML_DSA_44\"\n  key_usage = \"SIGN_VERIFY\"\n}\n";
        assert!(matches!(observe("kms-terraform", first), Safe));
        let second = first
            .replace("first", "second")
            .replace("ML_DSA_44", "ECC_NIST_P521");
        assert!(matches!(
            observe("kms-terraform", &format!("{first}{second}")),
            Prohibited
        ));
        assert!(matches!(
            observe("kms-terraform", &first.replace("\"ML_DSA_44\"", "var.spec")),
            Unknown
        ));
        assert!(matches!(
            observe("kms-terraform", &format!("{first}{first}")),
            Unknown
        ));
    }

    #[test]
    fn boto3_bound_sdk_call() {
        let body = r#"{"_type":"Module","body":[
            {"_type":"Import","names":[{"_type":"alias","name":"boto3","asname":null}]},
            {"_type":"Assign","targets":[{"_type":"Name","id":"kms"}],
             "value":{"_type":"Call","func":{"_type":"Attribute","attr":"client","value":{"_type":"Name","id":"boto3"}},
                      "args":[{"_type":"Constant","value":"kms"}],"keywords":[]}},
            {"_type":"Expr","value":{"_type":"Call","func":{"_type":"Attribute","attr":"create_key","value":{"_type":"Name","id":"kms"}},
                                   "args":[],"keywords":[{"_type":"keyword","arg":"KeySpec","value":{"_type":"Constant","value":"ML_DSA_65"}},{"_type":"keyword","arg":"KeyUsage","value":{"_type":"Constant","value":"SIGN_VERIFY"}}]}}]}"#;
        assert!(matches!(observe("kms-python", body), Safe));
        assert!(matches!(
            observe("kms-python", &body.replace("ML_DSA_65", "RSA_3072")),
            Prohibited
        ));
        assert!(matches!(
            observe(
                "kms-python",
                &body.replace("\"asname\":null", "\"asname\":\"client\"")
            ),
            Unknown
        ));
    }
}
