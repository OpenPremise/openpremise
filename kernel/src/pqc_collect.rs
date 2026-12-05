// PQC declaration collector. sha256 module from the pinned assure-core kernel.
mod tls {
    // Read complete literal units only. Any unconsumed text invalidates the reading.
    use std::collections::{BTreeMap, BTreeSet};

    type Fields<'a> = BTreeMap<&'a str, &'a str>;

    fn lines(text: &str) -> Option<Vec<&str>> {
        if text.len() > 65536
            || !text
                .bytes()
                .all(|b| matches!(b, b'\n' | b'\r' | b'\t' | 32..=126))
            || text.contains('\\')
            || text.replace("\r\n", "").contains('\r')
        {
            return None;
        }
        Some(
            text.lines()
                .filter(|l| !l.trim().is_empty() && !l.trim_start().starts_with('#'))
                .collect(),
        )
    }

    fn has_duplicates(values: &[&str]) -> bool {
        values.iter().copied().collect::<BTreeSet<_>>().len() != values.len()
    }

    fn group_word(groups: &[&str], caddy: bool) -> Option<&'static str> {
        if groups.is_empty() || has_duplicates(groups) {
            return None;
        }
        let (mut pq, mut classical) = (false, false);
        for group in groups {
            match (caddy, *group) {
                (
                    false,
                    "X25519MLKEM768" | "SecP256r1MLKEM768" | "SecP384r1MLKEM1024" | "MLKEM768"
                    | "MLKEM1024",
                )
                | (true, "x25519mlkem768") => pq = true,
                (
                    false,
                    "X25519" | "prime256v1" | "secp256r1" | "P-256" | "P-384" | "secp384r1"
                    | "X448" | "P-521" | "secp521r1",
                )
                | (true, "x25519" | "secp256r1" | "secp384r1" | "secp521r1") => classical = true,
                _ => return None,
            }
        }
        Some(if !pq {
            "unsafe"
        } else if classical {
            "transition"
        } else {
            "strict"
        })
    }

    fn version(value: &str) -> Option<u8> {
        match value {
            "TLSv1" => Some(10),
            "TLSv1.1" => Some(11),
            "TLSv1.2" => Some(12),
            "TLSv1.3" => Some(13),
            _ => None,
        }
    }

    fn policy(min: Option<u8>, groups: Option<&str>) -> &'static str {
        match (min, groups) {
            (Some(10..=12), _) | (_, Some("unsafe")) => "unsafe",
            (Some(13), Some("strict")) => "strict",
            (Some(13), Some("transition")) => "transition",
            _ => "unknown",
        }
    }

    fn enter<'a>(map: &mut Fields<'a>, key: &'a str, val: &'a str, keys: &[&str]) -> Option<()> {
        if !keys.contains(&key) || val.is_empty() || map.insert(key, val).is_some() {
            None
        } else {
            Some(())
        }
    }

    fn openssl(text: &str) -> Option<(Option<u8>, Option<&'static str>)> {
        let all = lines(text)?;
        let mut sections = BTreeMap::new();
        let mut section = "";
        sections.insert(section, Fields::new());
        for line in all {
            let line = line.trim();
            if let Some(name) = line.strip_prefix('[').and_then(|s| s.strip_suffix(']')) {
                let name = name.trim();
                if name.is_empty()
                    || name.eq_ignore_ascii_case("default")
                    || !name.bytes().all(|b| b.is_ascii_alphanumeric() || b == b'_')
                    || sections.insert(name, Fields::new()).is_some()
                {
                    return None;
                }
                section = name;
            } else {
                let (key, val) = line.split_once('=')?;
                let fields = sections.get_mut(section)?;
                if fields.insert(key.trim(), val.trim()).is_some() {
                    return None;
                }
            }
        }
        let mut root = sections.remove("")?;
        if let Some(d) = root.remove("config_diagnostics") {
            if d != "1" {
                return None;
            }
        }
        let mut init = sections.remove(root.remove("openssl_conf")?)?;
        let mut ssl_conf = sections.remove(init.remove("ssl_conf")?)?;
        let mut ssl = sections.remove(ssl_conf.remove("system_default")?)?;
        if !(root.is_empty() && init.is_empty() && ssl_conf.is_empty() && sections.is_empty()) {
            return None;
        }
        let min = match ssl.remove("MinProtocol") {
            Some(v) => Some(version(v)?),
            None => None,
        };
        if let Some(max) = ssl.remove("MaxProtocol") {
            if min.is_some_and(|m| version(max).is_none_or(|x| x < m)) {
                return None;
            }
            version(max)?;
        }
        let groups = match ssl.remove("Groups") {
            Some(s) => Some(group_word(&s.split(':').collect::<Vec<_>>(), false)?),
            None => None,
        };
        if !ssl.is_empty() {
            return None;
        }
        Some((min, groups))
    }

    fn nginx(text: &str) -> Option<&'static str> {
        let all = lines(text)?;
        let rows: Vec<_> = all.iter().map(|l| l.trim()).collect();
        let ["events {}", "http {", "server {", body @ .., "}", "}"] = &rows[..] else {
            return None;
        };
        let mut conf = Fields::new();
        for line in body {
            let decl = line.strip_suffix(';')?;
            let idx = decl.find(char::is_whitespace)?;
            let (key, value) = decl.split_at(idx);
            enter(
                &mut conf,
                key,
                value.trim(),
                &[
                    "listen",
                    "ssl_protocols",
                    "ssl_ecdh_curve",
                    "ssl_certificate",
                    "ssl_certificate_key",
                ],
            )?;
        }
        let listener: Vec<_> = conf.get("listen")?.split_whitespace().collect();
        let [port, "ssl"] = &listener[..] else {
            return None;
        };
        if !port.bytes().all(|b| b.is_ascii_digit()) || port.parse::<u16>().ok()? == 0 {
            return None;
        }
        for key in ["ssl_certificate", "ssl_certificate_key"] {
            let p = conf.get(key)?;
            if !p.starts_with('/')
                || !p.ends_with(".pem")
                || !p
                    .bytes()
                    .all(|b| b.is_ascii_alphanumeric() || b"/._-".contains(&b))
            {
                return None;
            }
        }
        let min = if let Some(s) = conf.get("ssl_protocols") {
            let vs: Vec<_> = s.split_whitespace().collect();
            if has_duplicates(&vs) {
                return None;
            }
            vs.into_iter()
                .map(version)
                .collect::<Option<Vec<_>>>()?
                .into_iter()
                .min()
        } else {
            None
        };
        let groups = match conf.get("ssl_ecdh_curve") {
            Some(s) => Some(group_word(&s.split(':').collect::<Vec<_>>(), false)?),
            None => None,
        };
        Some(policy(min, groups))
    }

    fn caddy_version(s: &str) -> Option<u8> {
        match s {
            "tls1.2" => Some(12),
            "tls1.3" => Some(13),
            _ => None,
        }
    }

    fn caddy(text: &str) -> Option<&'static str> {
        let all = lines(text)?;
        let rows: Vec<_> = all.iter().map(|l| l.trim()).collect();
        let [site, "tls {", body @ .., "}", "respond ok", "}"] = &rows[..] else {
            return None;
        };
        let name = site.strip_prefix("https://")?.strip_suffix(" {")?;
        if !name.contains('.')
            || name.len() > 253
            || !name.split('.').all(|part| {
                !part.is_empty()
                    && part.len() <= 63
                    && !part.starts_with('-')
                    && !part.ends_with('-')
                    && part
                        .bytes()
                        .all(|b| b.is_ascii_lowercase() || b.is_ascii_digit() || b == b'-')
            })
        {
            return None;
        }
        let mut fields = Fields::new();
        for line in body {
            let idx = line.find(char::is_whitespace)?;
            enter(
                &mut fields,
                &line[..idx],
                line[idx..].trim(),
                &["protocols", "curves"],
            )?;
        }
        let min = if let Some(s) = fields.get("protocols") {
            let v: Vec<_> = s.split_whitespace().collect();
            match &v[..] {
                [lo, hi] if caddy_version(lo)? <= caddy_version(hi)? => Some(caddy_version(lo)?),
                [lo] => Some(caddy_version(lo)?),
                _ => return None,
            }
        } else {
            None
        };
        let groups = match fields.get("curves") {
            Some(s) => Some(group_word(&s.split_whitespace().collect::<Vec<_>>(), true)?),
            None => None,
        };
        Some(policy(min, groups))
    }

    fn python(text: &str, openssl_text: Option<&str>) -> Option<&'static str> {
        // Python encoding declarations can change the semantics of ASCII bytes.
        if text
            .lines()
            .take(2)
            .any(|l| l.trim_start().starts_with('#') && l.contains("coding"))
        {
            return None;
        }
        let rows = lines(text)?;
        let [
            "import ssl",
            "ctx = ssl.create_default_context()",
            body @ ..,
        ] = &rows[..]
        else {
            return None;
        };
        let mut conf = Fields::new();
        let mut hostname = true; // PROTOCOL_TLS_CLIENT defaults
        let mut verify = true;
        for line in body {
            let (key, val) = line.split_once(" = ")?;
            enter(
                &mut conf,
                key,
                val,
                &[
                    "ctx.check_hostname",
                    "ctx.verify_mode",
                    "ctx.minimum_version",
                ],
            )?;
            match (key, val) {
                ("ctx.check_hostname", "False") => hostname = false,
                ("ctx.check_hostname", "True") if verify => hostname = true,
                ("ctx.verify_mode", "ssl.CERT_NONE") if !hostname => verify = false,
                ("ctx.verify_mode", "ssl.CERT_REQUIRED") => verify = true,
                ("ctx.minimum_version", _) => {}
                _ => return None,
            }
        }
        let minimum = match conf.get("ctx.minimum_version").copied() {
            Some("ssl.TLSVersion.TLSv1_3") => Some(13),
            Some("ssl.TLSVersion.TLSv1_2") => Some(12),
            Some("ssl.TLSVersion.TLSv1_1") => Some(11),
            Some("ssl.TLSVersion.TLSv1") => Some(10),
            Some(_) => return None,
            None => None,
        };
        if !hostname || !verify || minimum.is_some_and(|n| n < 13) {
            return Some("unsafe");
        }
        // CPython can set its own default minimum. Require an explicit minimum in both units.
        let (base_min, groups) = openssl(openssl_text?)?;
        if base_min != Some(13) || minimum != Some(13) {
            return Some("unknown");
        }
        Some(policy(minimum, groups))
    }

    pub fn classify(kind: &str, files: &[(&str, &str)]) -> &'static str {
        let get = |name: &str| files.iter().find_map(|(p, s)| (*p == name).then_some(*s));
        let answer = match (kind, files.len()) {
            ("openssl", 1) => get("openssl.cnf")
                .and_then(openssl)
                .map(|(v, g)| policy(v, g)),
            ("nginx", 1) => get("nginx.conf").and_then(nginx),
            ("caddy", 1) => get("Caddyfile").and_then(caddy),
            ("python", 1) => get("client.py").and_then(|s| python(s, None)),
            ("python", 2) => get("client.py").and_then(|s| python(s, Some(get("openssl.cnf")?))),
            _ => None,
        };
        answer.unwrap_or("unknown")
    }

    #[cfg(test)]
    mod tests {
        use super::*;
        const CFG: &str = "openssl_conf = init\n[init]\nssl_conf = tls\n[tls]\nsystem_default = policy\n[policy]\nMinProtocol = TLSv1.3\nGroups = X25519MLKEM768\n";
        #[test]
        fn exact_group_and_section_binding() {
            for (old, new, expected) in [
                (
                    "Groups = X25519MLKEM768",
                    "# Groups = X25519MLKEM768",
                    "unknown",
                ),
                ("X25519MLKEM768", "X25519MLKEM768:X25519", "transition"),
                ("X25519MLKEM768", "P-384", "unsafe"),
                ("X25519MLKEM768", "X25519MLKEM768suffix", "unknown"),
                ("system_default = policy", "unused = policy", "unknown"),
                ("TLSv1.3", "TLSv1.2", "unsafe"),
                ("Groups =", "Groups = X25519\nGroups =", "unknown"),
            ] {
                let text = CFG.replace(old, new);
                assert_eq!(classify("openssl", &[("openssl.cnf", &text)]), expected);
            }
            assert_eq!(classify("openssl", &[("openssl.cnf", CFG)]), "strict");
        }

        #[test]
        fn client_needs_both_units() {
            let py = "import ssl\nctx = ssl.create_default_context()\nctx.minimum_version = ssl.TLSVersion.TLSv1_3\n";
            assert_eq!(classify("python", &[("client.py", py)]), "unknown");
            assert_eq!(
                classify("python", &[("client.py", py), ("openssl.cnf", CFG)]),
                "strict"
            );
            assert_eq!(
                classify(
                    "python",
                    &[("client.py", &format!("{py}ctx.check_hostname = False"))]
                ),
                "unsafe"
            );
        }
    }
}
mod db {
    //! Reader of complete, literal, declared TCP connection policies in the packet's DB dialects.

    use std::collections::{BTreeMap, BTreeSet};

    type Fields<'a> = BTreeMap<&'a str, &'a str>;
    type State = &'static str;

    // Reject unhandled line continuation, non-ASCII whitespace, and control bytes everywhere,
    // even in apparent comments. The database and this reader must agree on line boundaries.
    fn valid_source(s: &str) -> bool {
        s.len() <= 64 * 1024
            && s.bytes()
                .all(|b| b == b'\n' || b == b'\t' || ((32..=126).contains(&b) && b != b'\\'))
    }

    fn lines(s: &str) -> impl Iterator<Item = &str> {
        s.lines()
            .map(str::trim)
            .filter(|v| !v.is_empty() && !v.starts_with('#'))
    }

    fn value(s: &str, pg: bool) -> Option<&str> {
        let s = s.trim();
        // PostgreSQL's unquoted atoms are narrower than its single-quoted strings.
        if pg && !s.starts_with('\'') && s.bytes().any(|b| b":,".contains(&b)) {
            return None;
        }
        let s = if pg && s.starts_with('\'') {
            s.strip_prefix('\'')?.strip_suffix('\'')?
        } else {
            s
        };
        (!s.is_empty()
            && s.bytes()
                .all(|b| b.is_ascii_alphanumeric() || b".:_,-".contains(&b)))
        .then_some(s)
    }

    fn settings<'a>(
        input: impl Iterator<Item = &'a str>,
        allowed: &[&str],
        pg: bool,
    ) -> Option<Fields<'a>> {
        let mut opts = Fields::new();
        for line in input {
            let (name, raw) = line.split_once('=')?;
            let name = name.trim();
            if !allowed.contains(&name) || opts.insert(name, value(raw, pg)?).is_some() {
                return None;
            }
        }
        Some(opts)
    }

    fn groups(list: &str) -> State {
        let mut pq = false;
        let mut classical = false;
        let mut seen = BTreeSet::new();
        for name in list.split(':') {
            if !seen.insert(name) {
                return "unknown";
            }
            match name {
                "X25519MLKEM768" | "SecP256r1MLKEM768" | "SecP384r1MLKEM1024" | "MLKEM768"
                | "MLKEM1024" => pq = true,
                "X25519" | "prime256v1" | "P-256" | "P-384" | "secp384r1" | "secp256r1"
                | "X448" | "P-521" => classical = true,
                _ => return "unknown",
            }
        }
        match (pq, classical) {
            (true, true) => "transition",
            (true, false) => "strict",
            (false, true) => "unsafe",
            _ => "unknown",
        }
    }

    fn combine(states: &[State]) -> State {
        if states.contains(&"unsafe") {
            "unsafe"
        } else if states.contains(&"unknown") {
            "unknown"
        } else if states.contains(&"transition") {
            "transition"
        } else {
            "strict"
        }
    }

    fn mysql_versions(s: &str) -> State {
        let mut old = false;
        let mut seen = BTreeSet::new();
        for token in s.split(',') {
            if !seen.insert(token) {
                return "unknown";
            }
            match token {
                "TLSv1.3" => (),
                "TLSv1.2" => old = true,
                _ => return "unknown",
            }
        }
        if old { "unsafe" } else { "strict" }
    }

    fn hostname(name: &str) -> bool {
        name.contains('.')
            && name.len() <= 253
            && name.split('.').all(|label| {
                !label.is_empty()
                    && label.len() <= 63
                    && !label.starts_with('-')
                    && !label.ends_with('-')
                    && label
                        .bytes()
                        .all(|b| b.is_ascii_alphanumeric() || b == b'-')
            })
    }

    fn identifier(s: &str) -> bool {
        !s.is_empty() && s.bytes().all(|b| b.is_ascii_alphanumeric() || b == b'_')
    }

    fn client(uri: &str, pg: bool) -> State {
        let input = uri.trim();
        let (scheme, port, mode) = if pg {
            ("postgresql://", "5432", "sslmode")
        } else {
            ("jdbc:mysql://", "3306", "sslMode")
        };
        let Some((endpoint, query)) = input.strip_prefix(scheme).and_then(|s| s.split_once('?'))
        else {
            return "unknown";
        };
        let Some((authority, db)) = endpoint.split_once('/') else {
            return "unknown";
        };
        let host = authority
            .strip_suffix(port)
            .and_then(|s| s.strip_suffix(':'))
            .unwrap_or(authority);
        if !hostname(host) || !identifier(db) {
            return "unknown";
        }
        let allowed: &[&str] = if pg { &[mode, "gssencmode"] } else { &[mode] };
        let mut opts = Fields::new();
        for pair in query.split('&') {
            let Some((k, v)) = pair.split_once('=') else {
                return "unknown";
            };
            if !allowed.contains(&k)
                || v.is_empty()
                || !v
                    .bytes()
                    .all(|b| b.is_ascii_alphanumeric() || b"_-".contains(&b))
                || opts.insert(k, v).is_some()
            {
                return "unknown";
            }
        }
        match (pg, opts.get(mode).copied()) {
            (true, Some("verify-full")) if opts.get("gssencmode") == Some(&"disable") => "strict",
            (true, Some("disable" | "allow" | "prefer" | "require" | "verify-ca")) => "unsafe",
            (false, Some("VERIFY_IDENTITY")) => "strict",
            (false, Some("DISABLED" | "PREFERRED" | "REQUIRED" | "VERIFY_CA")) => "unsafe",
            _ => "unknown",
        }
    }

    fn hba(records: &str) -> State {
        let mut protected = false;
        let mut plaintext = false;
        for line in lines(records) {
            let fields: Vec<_> = line.split_ascii_whitespace().collect();
            match fields.as_slice() {
                [
                    "hostssl",
                    "all",
                    "all",
                    "0.0.0.0/0" | "::/0",
                    "scram-sha-256",
                ] => protected = true,
                [
                    "host" | "hostnossl",
                    "all",
                    "all",
                    "0.0.0.0/0" | "::/0",
                    "scram-sha-256",
                ] => plaintext = true,
                _ => return "unknown",
            }
        }
        if plaintext {
            "unsafe"
        } else if protected {
            "strict"
        } else {
            "unknown"
        }
    }

    fn postgres(f: &Fields<'_>) -> Option<State> {
        if f.len() != 4 || lines(f.get("postgresql.auto.conf")?).next().is_some() {
            return None;
        }
        let config = settings(
            lines(f.get("postgresql.conf")?),
            &[
                "ssl",
                "ssl_min_protocol_version",
                "ssl_groups",
                "ssl_ecdh_curve",
            ],
            true,
        )?;
        let server = match config.get("ssl").copied() {
            Some("on") => "strict",
            Some("off") => "unsafe",
            _ => "unknown",
        };
        // Only classify a legacy PG spelling as an unsafe declaration. Never assume its
        // applicability to the PG18 group-list grammar or select a winner between aliases.
        let suite = match (config.get("ssl_groups"), config.get("ssl_ecdh_curve")) {
            (Some(v), None) => groups(v),
            (None, Some(v)) if groups(v) == "unsafe" => "unsafe",
            _ => "unknown",
        };
        let proto = match config.get("ssl_min_protocol_version").copied() {
            Some("TLSv1.3") => "strict",
            Some("TLSv1" | "TLSv1.1" | "TLSv1.2") => "unsafe",
            _ => "unknown",
        };
        Some(combine(&[
            server,
            proto,
            suite,
            hba(f.get("pg_hba.conf")?),
            client(f.get("client.dsn")?, true),
        ]))
    }

    // Only the explicitly wired OpenSSL system_default configuration is recognized.
    fn openssl_groups(s: &str) -> State {
        let mut input = lines(s);
        for expected in [
            "openssl_conf=init",
            "[init]",
            "ssl_conf=tls",
            "[tls]",
            "system_default=server",
            "[server]",
        ] {
            let Some(line) = input.next() else {
                return "unknown";
            };
            let matches = if let Some((k, v)) = expected.split_once('=') {
                line.split_once('=').map(|(a, b)| (a.trim(), b.trim())) == Some((k, v))
            } else {
                line == expected
            };
            if !matches {
                return "unknown";
            }
        }
        let Some(fields) = settings(input, &["Groups"], false) else {
            return "unknown";
        };
        fields.get("Groups").map_or("unknown", |v| groups(v))
    }

    fn mysql(f: &Fields<'_>) -> Option<State> {
        if f.len() != 3 {
            return None;
        }
        let mut input = lines(f.get("my.cnf")?);
        if input.next() != Some("[mysqld]") {
            return None;
        }
        let cfg = settings(input, &["require_secure_transport", "tls_version"], false)?;
        let server = match cfg.get("require_secure_transport").copied() {
            Some("ON") => "strict",
            Some("OFF") => "unsafe",
            _ => "unknown",
        };
        let proto = cfg
            .get("tls_version")
            .map_or("unknown", |v| mysql_versions(v));
        Some(combine(&[
            server,
            proto,
            openssl_groups(f.get("openssl.cnf")?),
            client(f.get("client.dsn")?, false),
        ]))
    }

    /// Group filenames are roles supplied by the caller within one closed, version-bound bundle.
    pub fn classify(kind: &str, files: &[(&str, &str)]) -> &'static str {
        if files.len() > 4 || files.iter().any(|(_, s)| !valid_source(s)) {
            return "unknown";
        }
        let fields: Fields<'_> = files.iter().copied().collect();
        if fields.len() != files.len() {
            return "unknown";
        }
        match kind {
            "pg" => postgres(&fields),
            "mysql" => mysql(&fields),
            _ => None,
        }
        .unwrap_or("unknown")
    }

    #[cfg(test)]
    mod tests {
        use super::*;

        #[test]
        fn group_members_are_exact_and_weakest_controls_win() {
            assert_eq!(groups("SecP256r1MLKEM768:MLKEM1024"), "strict");
            assert_eq!(groups("X25519MLKEM768:X25519"), "transition");
            assert_eq!(groups("P-256:secp384r1"), "unsafe");
            assert_eq!(groups("X25519MLKEM768:?X25519"), "unknown");
            assert_eq!(combine(&["transition", "unknown"]), "unknown");
            assert_eq!(combine(&["transition", "unsafe"]), "unsafe");
        }

        #[test]
        fn client_profiles_do_not_share_driver_parameter_names() {
            assert_eq!(
                client("jdbc:mysql://db.example/app?sslmode=verify-full", false),
                "unknown"
            );
            assert_eq!(
                client("postgresql://db.example/app?sslmode=verify-full", true),
                "unknown"
            );
            assert_eq!(
                client("jdbc:mysql://db.example/app?sslMode=VERIFY_IDENTITY", false),
                "strict"
            );
            assert_eq!(
                client(
                    "postgresql://db.example/app?sslmode=verify-full&gssencmode=disable",
                    true
                ),
                "strict"
            );
        }

        #[test]
        fn comments_and_includes_cannot_add_policy_evidence() {
            assert_eq!(hba("# hostssl all all 0.0.0.0/0 scram-sha-256"), "unknown");
            assert_eq!(
                hba("hostssl all all 0.0.0.0/0 scram-sha-256\ninclude other"),
                "unknown"
            );
            assert!(!valid_source("# harmless-looking\\\nssl=on"));
            assert!(
                settings(
                    lines("tls_version=TLSv1.3\ntls_version=TLSv1.2"),
                    &["tls_version"],
                    false
                )
                .is_none()
            );
        }
    }
}
mod node {
    //! Closed declarations for a single CommonJS client or crypto operation.
    use std::collections::BTreeMap;

    #[derive(Clone, Copy, Debug, PartialEq, Eq)]
    enum Tok<'a> {
        Word(&'a str),
        Lit(&'a str),
        Op(&'a str),
    }

    fn lex(src: &str) -> Option<Vec<Tok<'_>>> {
        if src.len() > 16384 || !src.is_ascii() {
            return None;
        }
        let mut s = src;
        let mut tokens = Vec::new();
        let mut line_break = false;
        while let Some(&c) = s.as_bytes().first() {
            let (token, n) = match c {
                b' ' | b'\t' | b'\r' | b'\n' => {
                    line_break |= matches!(c, b'\r' | b'\n');
                    s = &s[1..];
                    continue;
                }
                b'\'' | b'"' => {
                    let end = 1 + s.as_bytes()[1..].iter().position(|&x| x == c)?;
                    let value = &s[1..end];
                    if !value.bytes().all(|x| (32..=126).contains(&x) && x != b'\\') {
                        return None;
                    }
                    (Tok::Lit(value), end + 1)
                }
                b'a'..=b'z' | b'A'..=b'Z' | b'0'..=b'9' | b'_' => {
                    let end = s
                        .bytes()
                        .take_while(|x| x.is_ascii_alphanumeric() || *x == b'_')
                        .count();
                    (Tok::Word(&s[..end]), end)
                }
                b'=' if s.starts_with("=>") => {
                    if line_break {
                        return None;
                    }
                    (Tok::Op("=>"), 2)
                }
                b'=' | b'.' | b',' | b'{' | b'}' | b'(' | b')' | b':' | b';' => {
                    (Tok::Op(&s[..1]), 1)
                }
                _ => return None,
            };
            line_break = false;
            tokens.push(token);
            s = &s[n..];
        }
        Some(tokens)
    }

    fn groups(value: &str) -> &'static str {
        let mut kem = false;
        let mut classical = false;
        for name in value.split(':') {
            match name {
                "X25519MLKEM768" | "SecP256r1MLKEM768" | "SecP384r1MLKEM1024" | "MLKEM768"
                | "MLKEM1024" => kem = true,
                "X25519" | "prime256v1" | "P-256" | "secp384r1" | "P-384" => classical = true,
                _ => return "unknown",
            }
        }
        match (kem, classical) {
            (true, false) => "strict",
            (true, true) => "transition",
            (false, true) => "unsafe",
            _ => "unknown",
        }
    }

    fn hostname(name: &str) -> bool {
        name.len() <= 253
            && name.contains('.')
            && name.bytes().any(|b| b.is_ascii_alphabetic())
            && name.split('.').all(|label| {
                !label.is_empty()
                    && label.len() <= 63
                    && !label.starts_with('-')
                    && !label.ends_with('-')
                    && label
                        .bytes()
                        .all(|b| b.is_ascii_alphanumeric() || b == b'-')
            })
    }

    fn transport(module: &str, method: &str, args: &[Tok<'_>]) -> Option<&'static str> {
        use self::Tok::*;
        let https = match (module, method) {
            ("tls", "connect") => false,
            ("https", "request" | "get") => true,
            _ => return None,
        };
        let [Op("{"), fields @ .., Op("}")] = args else {
            return None;
        };
        let mut rest = fields;
        let mut opts = BTreeMap::new();
        while !rest.is_empty() {
            let [Word(key), Op(":"), value, rem @ ..] = rest else {
                return None;
            };
            if opts.insert(*key, *value).is_some() {
                return None;
            }
            match (*key, *value) {
                ("host", Lit(s)) if hostname(s) => (),
                ("port", Word(s))
                    if !s.starts_with('0') && s.parse::<u16>().ok().is_some_and(|n| n > 0) =>
                {
                    ()
                }
                ("rejectUnauthorized", Word("true" | "false")) => (),
                ("agent", Word("false")) if https => (),
                ("minVersion", Lit("TLSv1" | "TLSv1.1" | "TLSv1.2" | "TLSv1.3")) => (),
                ("ecdhCurve", Lit(_)) => (),
                _ => return None,
            }
            rest = match rem {
                [] => &[],
                [Op(","), tail @ ..] => tail,
                _ => return None,
            };
        }
        if !opts.contains_key("host")
            || !opts.contains_key("port")
            || (https && !opts.contains_key("agent"))
        {
            return None;
        }
        if opts.get("rejectUnauthorized") == Some(&Word("false"))
            || matches!(
                opts.get("minVersion"),
                Some(Lit("TLSv1" | "TLSv1.1" | "TLSv1.2"))
            )
        {
            return Some("unsafe");
        }
        let Lit(curves) = opts.get("ecdhCurve")? else {
            return None;
        };
        let observed = groups(curves);
        if observed == "unsafe" {
            return Some(observed);
        }
        if opts.get("minVersion") != Some(&Lit("TLSv1.3"))
            || opts.get("rejectUnauthorized") != Some(&Word("true"))
        {
            return None;
        }
        Some(observed)
    }

    fn matches_args(args: &[Tok<'_>], pattern: &str) -> bool {
        lex(pattern).is_some_and(|p| p == args)
    }

    fn crypto_op(method: &str, args: &[Tok<'_>]) -> Option<&'static str> {
        if matches!(method, "generateKeyPairSync" | "generateKeyPair") {
            let [Tok::Lit(ty), Tok::Op(","), opts @ ..] = args else {
                return None;
            };
            let options = match *ty {
                "rsa" | "rsa-pss" => "{modulusLength:2048}",
                "ec" => "{namedCurve:'prime256v1'}",
                "ed25519" | "ed448" | "x25519" | "x448" => "{}",
                "dh" => "{group:'modp14'}",
                _ => return None,
            };
            let suffix = if method == "generateKeyPair" {
                ",()=>{}"
            } else {
                ""
            };
            return matches_args(opts, &format!("{options}{suffix}")).then_some("unsafe");
        }
        let supported: &[&str] = match method {
            "createCipheriv" => &[
                "'aes-256-gcm',crypto.randomBytes(32),crypto.randomBytes(12)",
                "'chacha20-poly1305',crypto.randomBytes(32),crypto.randomBytes(12),{authTagLength:16}",
            ],
            "createHmac" => &["'sha256',crypto.randomBytes(32)"],
            "scryptSync" => &["crypto.randomBytes(32),crypto.randomBytes(16),32"],
            "hkdfSync" => &["'sha256',crypto.randomBytes(32),crypto.randomBytes(16),'context',32"],
            "scrypt" => &["crypto.randomBytes(32),crypto.randomBytes(16),32,()=>{}"],
            "hkdf" => {
                &["'sha256',crypto.randomBytes(32),crypto.randomBytes(16),'context',32,()=>{}"]
            }
            _ => return None,
        };
        supported
            .iter()
            .any(|pat| matches_args(args, pat))
            .then_some("symmetric")
    }

    pub fn classify(kind: &str, files: &[(&str, &str)]) -> &'static str {
        use self::Tok::*;
        let [(name, source)] = files else {
            return "unknown";
        };
        let Some(tokens) = lex(source) else {
            return "unknown";
        };
        let [
            Word("const"),
            Word(binding),
            Op("="),
            Word("require"),
            Op("("),
            Lit(specifier),
            Op(")"),
            Op(";"),
            Word(receiver),
            Op("."),
            Word(method),
            Op("("),
            args @ ..,
            Op(")"),
            Op(";"),
        ] = tokens.as_slice()
        else {
            return "unknown";
        };
        if binding != receiver || specifier.strip_prefix("node:") != Some(*binding) {
            return "unknown";
        }
        match (kind, *name, *binding) {
            ("node-tls", "client.cjs", "tls") | ("node-https", "client.cjs", "https") => {
                transport(binding, method, args)
            }
            ("node-crypto", "crypto.cjs", "crypto") => crypto_op(method, args),
            _ => None,
        }
        .unwrap_or("unknown")
    }

    #[cfg(test)]
    mod tests {
        use super::*;
        fn check(options: &str) -> &'static str {
            let src = format!(
                "const tls=require('node:tls'); tls.connect({{host:'db.example',port:443,{options}}});"
            );
            classify("node-tls", &[("client.cjs", &src)])
        }

        #[test]
        fn negotiated_group_boundary() {
            for (curve, result) in [
                ("X25519MLKEM768", "strict"),
                ("X25519MLKEM768:X25519", "transition"),
                ("P-256", "unsafe"),
                ("X25519MLKEM768:vendor", "unknown"),
            ] {
                assert_eq!(
                    check(&format!(
                        "minVersion:'TLSv1.3',rejectUnauthorized:true,ecdhCurve:'{curve}'"
                    )),
                    result
                );
            }
        }

        #[test]
        fn omissions_and_overrides() {
            assert_eq!(
                check("rejectUnauthorized:true,ecdhCurve:'MLKEM768'"),
                "unknown"
            );
            assert_eq!(
                check("minVersion:'TLSv1.3',rejectUnauthorized:true"),
                "unknown"
            );
            assert_eq!(
                check("minVersion:'TLSv1.3',rejectUnauthorized:false,ecdhCurve:'MLKEM768'"),
                "unsafe"
            );
            assert_eq!(
                check("minVersion:'TLSv1.3',rejectUnauthorized:true,ecdhCurve:process.env.GROUP"),
                "unknown"
            );
            assert_eq!(
                check(
                    "minVersion:'TLSv1.3',rejectUnauthorized:true,ecdhCurve:'MLKEM768',ecdhCurve:'X25519'"
                ),
                "unknown"
            );
        }

        #[test]
        fn arrow_rejects_intervening_line_terminator() {
            assert!(lex("()\n => {}").is_none());
            assert!(lex("()\r => {}").is_none());
            assert!(lex("() \t => {}").is_some());
        }

        #[test]
        fn crypto_boundaries() {
            let eval = |s| classify("node-crypto", &[("crypto.cjs", s)]);
            assert_eq!(
                eval(
                    "const crypto=require('node:crypto');crypto.generateKeyPairSync('ec',{namedCurve:'prime256v1'});"
                ),
                "unsafe"
            );
            assert_eq!(
                eval(
                    "const crypto=require('node:crypto');crypto.createHmac('sha256',crypto.randomBytes(32));"
                ),
                "symmetric"
            );
            assert_eq!(
                eval(
                    "const crypto=require('node:crypto');crypto.createHmac('sha256',crypto.randomBytes(32));other();"
                ),
                "unknown"
            );
        }
    }
}
fn field<'a>(bytes: &mut &'a [u8]) -> Option<&'a str> {
    let (head, rest) = bytes.split_at_checked(4)?;
    let n = u32::from_be_bytes(head.try_into().ok()?) as usize;
    let (value, rest) = rest.split_at_checked(n)?;
    *bytes = rest;
    std::str::from_utf8(value).ok()
}

mod aws_edge;
mod go;
mod java;
mod k8s;
mod kms;
mod python;

use crate::{json, sha256};
use std::io::{self, Read, Write};
use std::path::Path;
use std::process::{Command, Stdio};

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum Observation {
    Prohibited,
    Safe,
    Unknown,
}

pub fn binding(kind: &str) -> Option<(&'static str, &'static str)> {
    Some(match kind {
        "pyjwt" => ("pqc-pyjwt", "pqc.pyjwt_summary"),
        "pycrypto" => ("pqc-pycrypto", "pqc.pycrypto_summary"),
        "kms-python" | "kms-cfn" | "kms-terraform" => ("pqc-awskms", "pqc.awskms_summary"),
        "openssl" | "python" | "caddy" | "nginx" => ("pqc/tls", "pqt.bundle"),
        "pg" => ("pqc/pg", "pqp.bundle"),
        "mysql" => ("pqc/mysql", "pqm.bundle"),
        "node-tls" | "node-https" | "node-crypto" => ("pqc/nodetls", "pqn.bundle"),
        "go" | "go-tls" | "go-keygen" => ("pqc/go", "pqgo.bundle"),
        "java" | "java-code" | "java-jvm" | "java-spring-bundle" | "java-yaml" | "java-yml"
        | "java-properties" => ("pqc/java", "pqjava.bundle"),
        "k8s" | "k8s-yaml" | "k8s-json" | "k8s-envoy" | "k8s-ingress-nginx-configmap" => {
            ("pqc/k8s", "pqk8s.bundle")
        }
        "aws-edge-tf" | "aws-edge-cfn" | "aws-edge-cfn-json" | "aws-edge-cfn-yaml" => {
            ("pqc/aws-edge", "pqaws.bundle")
        }
        _ => return None,
    })
}

pub fn collector_sha256() -> String {
    let sources: [&[u8]; 7] = [
        include_bytes!("pqc_collect.rs"),
        include_bytes!("pqc_collect/aws_edge.rs"),
        include_bytes!("pqc_collect/go.rs"),
        include_bytes!("pqc_collect/java.rs"),
        include_bytes!("pqc_collect/k8s.rs"),
        include_bytes!("pqc_collect/kms.rs"),
        include_bytes!("pqc_collect/python.rs"),
    ];
    // Each fixed-size digest binds one file without an ambiguous concatenation boundary.
    let digest: Vec<u8> = sources.into_iter().flat_map(sha256::digest).collect();
    sha256::hex(&digest)
}

pub fn uses_python(kind: &str) -> bool {
    matches!(kind, "pyjwt" | "pycrypto" | "kms-python")
}

pub fn framed(kind: &str) -> bool {
    matches!(
        kind,
        "openssl"
            | "python"
            | "caddy"
            | "nginx"
            | "pg"
            | "mysql"
            | "node-tls"
            | "node-https"
            | "node-crypto"
    )
}

const AST_SHA256: &str = "0dbc4235097a594bd79be97a33b03eb8a107ae7ec26ea4bd0f94b6017fd9a1af";

fn snapshot(executable: &Path, script: &Path, source: &[u8]) -> io::Result<String> {
    if !executable.is_absolute() || !script.is_absolute() {
        return Err(io::Error::other("syntax adapter paths must be absolute"));
    }
    let code = std::fs::File::open(script)?;
    let mut held = Vec::new();
    code.take(16385).read_to_end(&mut held)?;
    if sha256::hex(&held) != AST_SHA256 {
        return Err(io::Error::other(
            "syntax adapter identity differs from kernel pin",
        ));
    }
    let mut child = Command::new(executable)
        .args(["-I", "-S", "-B"])
        .arg("-c")
        .arg(String::from_utf8(held).map_err(io::Error::other)?)
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::null())
        .spawn()?;
    let write_result = child.stdin.take().expect("piped stdin").write_all(source);
    let output = child.wait_with_output()?;
    write_result?;
    if !output.status.success() {
        return Err(io::Error::other("syntax adapter failed"));
    }
    String::from_utf8(output.stdout).map_err(io::Error::other)
}

fn framed_state(kind: &str, raw: &[u8]) -> Option<&'static str> {
    let mut rest = raw;
    let mut files = Vec::new();
    while !rest.is_empty() {
        if files.len() >= 16 {
            return None;
        }
        files.push((field(&mut rest)?, field(&mut rest)?));
    }
    Some(match kind {
        "openssl" | "python" | "caddy" | "nginx" => tls::classify(kind, &files),
        "pg" | "mysql" => db::classify(kind, &files),
        _ => node::classify(kind, &files),
    })
}

fn wire_state(state: &str) -> &str {
    if state == "unsafe" {
        "disallowed"
    } else {
        state
    }
}

fn facts(kind: &str, raw: &[u8], adapter: Option<(&Path, &Path)>) -> Result<Vec<u8>, String> {
    let (_, fact) = binding(kind).ok_or("unknown source kind")?;
    if framed(kind) {
        let state = framed_state(kind, raw).ok_or("collector refused the source frame")?;
        let state = wire_state(state);
        let mut stamp = kind.as_bytes().to_vec();
        stamp.push(0);
        stamp.extend_from_slice(raw);
        let digest = sha256::hex(&stamp);
        return Ok(format!(r#"[{{"kind":"{fact}","id":"{fact}:{digest}","status":"known","reason":null,"certificate":null,"producer":"pqc_collector","evidence":[],"values":{{"site":"{digest}","state":"{state}"}}}}]"#).into_bytes());
    }

    let site = sha256::hex(raw);
    if fact.starts_with("pqc.") {
        let text = std::str::from_utf8(raw).map_err(|_| "invalid UTF-8 input")?;
        let observed = if uses_python(kind) {
            let (python, script) = adapter.ok_or("Python sources require a syntax adapter")?;
            let tree = snapshot(python, script, raw).map_err(|e| e.to_string())?;
            if kind == "kms-python" {
                kms::observe(kind, &tree)
            } else {
                python::observe(kind, &tree)
            }
        } else {
            kms::observe(kind, text)
        };
        let identity = sha256::hex(format!("[\"{site}\"]").as_bytes());
        let prohibited = observed == Observation::Prohibited;
        let complete = observed == Observation::Safe;
        let nonempty = observed != Observation::Unknown;
        return Ok(format!(r#"[{{"kind":"{fact}","id":"{fact}:{identity}","status":"known","reason":null,"evidence":[],"certificate":null,"producer":"pqc_rust_maker","values":{{"site":"{site}","prohibited":{prohibited},"complete":{complete},"nonempty":{nonempty}}}}}]"#).into_bytes());
    }
    let state = std::str::from_utf8(raw).map_or("unknown", |text| match fact {
        "pqgo.bundle" => go::classify(kind, text),
        "pqjava.bundle" => java::classify(kind, text),
        "pqk8s.bundle" => k8s::classify(kind, text),
        _ => aws_edge::classify(kind, text),
    });
    let state = wire_state(state);
    let identity = sha256::hex(&json::ordered(&json::Value::Arr(vec![
        json::Value::Str(kind.to_owned()),
        json::Value::Str(site.clone()),
    ])));
    Ok(format!(r#"[{{"kind":"{fact}","id":"{fact}:{identity}","status":"known","reason":null,"certificate":null,"producer":"pqc_collector","evidence":[],"values":{{"site":"{site}","state":"{state}"}}}}]"#).into_bytes())
}

pub fn bound_facts(
    kind: &str,
    table: &[crate::collected::Collector],
    adapter: Option<(&Path, &Path)>,
) -> Result<Vec<u8>, String> {
    let (_, expected) = binding(kind).ok_or("unknown source kind")?;
    let [row] = table else {
        return Err("source mode requires exactly one collected kind".into());
    };
    if row.kind != expected || row.name != "pqc-native-reader" || row.sha256 != collector_sha256() {
        return Err("collector identity differs from the native PQC reader".into());
    }
    let limit = if framed(kind) {
        1_048_576
    } else if expected.starts_with("pqc.") {
        524_288
    } else {
        131_072
    };
    let mut raw = Vec::new();
    io::stdin()
        .take(limit + 1)
        .read_to_end(&mut raw)
        .map_err(|e| e.to_string())?;
    if raw.len() as u64 > limit {
        return Err("source exceeds the input limit".into());
    }
    facts(kind, &raw, adapter)
}
