use std::collections::{BTreeMap, BTreeSet};

fn ident(s: &str) -> bool {
    !s.is_empty()
        && s.bytes().next().is_some_and(|b| b.is_ascii_alphabetic() || b == b'_')
        && s.bytes().all(|b| b.is_ascii_alphanumeric() || b == b'_')
        && !"break default func interface select case defer go map struct chan else goto package switch const fallthrough if range type continue for import return var _".split_ascii_whitespace().any(|word| word == s)
}

fn keygen(lines: &[&str]) -> Option<()> {
    let [imports, rest @ ..] = lines else {
        return None;
    };
    if imports.split_ascii_whitespace().collect::<Vec<_>>() != ["import", "("]
        && *imports != "import("
    {
        return None;
    }
    let end = rest.iter().position(|&line| line == ")")?;
    let imports = &rest[..end];
    let statement = rest.get(end + 1..)?.join("\n");
    let (lhs, call) = statement.split_once('=')?;
    let vars = lhs.strip_prefix("var")?;
    if !vars.starts_with([' ', '\t']) {
        return None;
    }
    let vars: Vec<_> = vars.split(',').map(str::trim).collect();
    let call = call.trim_start_matches([' ', '\t']);
    let (name, valid) = if let Some(bits) = call
        .strip_prefix("rsa.GenerateKey(rand.Reader,")
        .and_then(|s| s.strip_suffix(')'))
    {
        ("rsa", matches!(bits.trim_start(), "2048" | "3072" | "4096"))
    } else if let Some(curve) = call
        .strip_prefix("ecdsa.GenerateKey(elliptic.")
        .and_then(|s| s.strip_suffix("rand.Reader)"))
    {
        let (curve, whitespace) = curve.split_once("(),")?;
        (
            "ecdsa",
            matches!(curve, "P224" | "P256" | "P384" | "P521") && whitespace.trim().is_empty(),
        )
    } else if let Some(curve) = call
        .strip_prefix("ecdh.")
        .and_then(|s| s.strip_suffix("().GenerateKey(rand.Reader)"))
    {
        ("ecdh", matches!(curve, "X25519" | "P256" | "P384" | "P521"))
    } else {
        ("ed25519", call == "ed25519.GenerateKey(rand.Reader)")
    };
    let import = format!("\"crypto/{name}\"");
    let expected = match name {
        "ecdsa" => vec![import.as_str(), "\"crypto/elliptic\"", "\"crypto/rand\""],
        "rsa" => vec!["\"crypto/rand\"", import.as_str()],
        _ => vec![import.as_str(), "\"crypto/rand\""],
    };
    (valid && imports == expected && vars == vec!["_"; if name == "ed25519" { 3 } else { 2 }])
        .then_some(())
}

fn fields(mut body: &str) -> Option<BTreeMap<&str, &str>> {
    let mut fields = BTreeMap::new();
    while !body.trim().is_empty() {
        let (key, input) = body.trim_start().split_once(':')?;
        let key = key.trim_end_matches([' ', '\t']);
        if !matches!(
            key,
            "MinVersion" | "MaxVersion" | "CurvePreferences" | "InsecureSkipVerify"
        ) {
            return None;
        }
        let input = input.trim_start_matches([' ', '\t']);
        let head = input.find([',', '{', '}', '\n']).unwrap_or(input.len());
        let len = if input.as_bytes().get(head) == Some(&b'{') {
            let end = input[head + 1..].find('}')? + head + 2;
            if input[head + 1..end - 1].contains('{') {
                return None;
            }
            end
        } else {
            head
        };
        let value = input[..len].trim();
        if value.is_empty() || fields.insert(key, value).is_some() {
            return None;
        }
        let tail = input[len..].trim_start_matches([' ', '\t']);
        body = if tail.is_empty() {
            tail
        } else {
            tail.strip_prefix(',')?
        };
    }
    Some(fields)
}

fn tls(lines: &[&str]) -> Option<&'static str> {
    let [import, decl @ ..] = lines else {
        return None;
    };
    let import = import.strip_prefix("import")?;
    if !import.starts_with([' ', '\t']) {
        return None;
    }
    let alias = import.strip_suffix("\"crypto/tls\"")?;
    if !alias.ends_with([' ', '\t']) {
        return None;
    }
    let alias = alias.trim();
    let alias = if alias.is_empty() { "tls" } else { alias };
    let banned = ["init", "true", "false", "nil"];
    if !ident(alias) || banned.contains(&alias) {
        return None;
    }
    let decl = decl.join("\n");
    let (name, rhs) = decl.strip_prefix("var")?.split_once('=')?;
    if !name.starts_with([' ', '\t']) || name.contains('\n') {
        return None;
    }
    let name = name.trim();
    if !ident(name) || banned.contains(&name) || name == alias {
        return None;
    }
    let rhs = rhs.trim_start_matches([' ', '\t']);
    let rhs = rhs
        .strip_prefix('&')
        .unwrap_or(rhs)
        .trim_start_matches([' ', '\t']);
    let rhs = rhs
        .strip_prefix(alias)?
        .trim_start_matches([' ', '\t'])
        .strip_prefix('.')?;
    let body = rhs
        .trim_start_matches([' ', '\t'])
        .strip_prefix("Config")?
        .trim_start_matches([' ', '\t'])
        .strip_prefix('{')?
        .strip_suffix('}')?;
    let fields = fields(body)?;
    let qual = format!("{alias}.");
    let version = |key| match fields.get(key).and_then(|val| val.strip_prefix(&qual)) {
        Some("VersionTLS13") => Some(4),
        Some("VersionSSL30" | "VersionTLS10" | "VersionTLS11" | "VersionTLS12") => Some(0),
        _ => None,
    };
    let min = version("MinVersion");
    let max = version("MaxVersion");
    let skip = fields.get("InsecureSkipVerify").copied().unwrap_or("false");
    if !matches!(skip, "true" | "false") {
        return None;
    }
    let mut groups = BTreeSet::new();
    let group_head = format!("[]{alias}.CurveID{{");
    if let Some(body) = fields
        .get("CurvePreferences")
        .and_then(|s| s.strip_prefix(&group_head))
        .and_then(|s| s.strip_suffix('}'))
    {
        let mut values: Vec<_> = body.split(',').collect();
        if values.last().is_some_and(|s| s.trim().is_empty()) {
            values.pop();
        }
        for group in values {
            let name = group.trim().strip_prefix(&qual);
            if group.trim_end_matches([' ', '\t']).ends_with('\n')
                || !name.is_some_and(|n| {
                    matches!(
                        n,
                        "X25519MLKEM768" | "CurveP256" | "CurveP384" | "CurveP521" | "X25519"
                    ) && groups.insert(n)
                })
            {
                groups.clear();
                break;
            }
        }
    }
    let hybrid = groups.contains("X25519MLKEM768");
    if skip == "true" || min == Some(0) || max == Some(0) || (!hybrid && !groups.is_empty()) {
        Some("unsafe")
    } else if min != Some(4)
        || (fields.contains_key("MaxVersion") && max != Some(4))
        || groups.is_empty()
    {
        None
    } else if groups.len() > 1 {
        Some("transition")
    } else {
        Some("strict")
    }
}

pub(super) fn classify(kind: &str, source: &str) -> &'static str {
    evaluate(kind, source).unwrap_or("unknown")
}

fn evaluate(kind: &str, source: &str) -> Option<&'static str> {
    if !matches!(kind, "go" | "go-keygen" | "go-tls") || source.len() > 16384 {
        return None;
    }
    let source = source.replace("\r\n", "\n");
    if source
        .bytes()
        .any(|b| !matches!(b, b'\t' | b'\n' | 0x20..=0x7e))
    {
        return None;
    }
    let source = source.trim_matches([' ', '\t', '\n']);
    let (package, body) = source.split_once('\n')?;
    let package = package.strip_prefix("package")?;
    if !package.starts_with([' ', '\t']) || !ident(package.trim()) {
        return None;
    }
    let lines: Vec<_> = body
        .lines()
        .map(str::trim)
        .filter(|line| !line.is_empty())
        .collect();
    if kind != "go-tls" && keygen(&lines).is_some() {
        Some("unsafe")
    } else if kind != "go-keygen" {
        tls(&lines)
    } else {
        None
    }
}

#[cfg(test)]
mod tests {
    use super::classify;

    #[test]
    fn a_line_break_cannot_replace_a_curve_list_comma() {
        let good = "package p\nimport \"crypto/tls\"\nvar c = tls.Config{MinVersion:tls.VersionTLS13,CurvePreferences:[]tls.CurveID{tls.X25519MLKEM768}}";
        assert_eq!(classify("go", good), "strict");
        let split = good.replace("X25519MLKEM768}", "X25519MLKEM768\n}");
        assert_eq!(classify("go", &split), "unknown");
        let split = good.replace("X25519MLKEM768}", "X25519MLKEM768\n,}");
        assert_eq!(classify("go", &split), "unknown");
    }
}
