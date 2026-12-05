//! Aggregate only an explicitly complete submitted inventory on a source-footed framework release.
//! Never load repository JavaScript. A repository locator is emitted only for a reachable
//! literal success return, under the bounded App Router registration and interceptor grammar.
use super::handler::{self, Handler};
use crate::json::{Value, parse_unique};
use crate::trunk::step::{Handed, Input, Made, Returned, Status, Stop, fact_id};
use std::collections::{BTreeMap, BTreeSet};

type Files<'a> = BTreeMap<&'a str, &'a str>;
type Mark = (&'static str, String, usize);
type Witness = (String, String, String, usize);

fn text<'a>(v: &'a Value, key: &str) -> Option<&'a str> {
    v.get(key)?.as_str()
}
fn arr<'a>(v: &'a Value, key: &str) -> Option<&'a [Value]> {
    match v.get(key)? {
        Value::Arr(a) => Some(a),
        _ => None,
    }
}
fn valid_path(p: &str) -> bool {
    !p.is_empty()
        && p.len() <= 512
        && !p.contains('\\')
        && p.is_ascii()
        && !p.bytes().any(|c| c.is_ascii_control())
        && !p.split('/').any(|s| matches!(s, "" | "." | ".."))
}

fn archive_integrity(version: &str) -> Option<&'static str> {
    match version {
        "16.4.3" => Some(
            "sha512-OqxKTGi9u80FydydsMNYNjnuje9Au+kvHlt2GZ//ftdpDHm1dxKqAaENoOOTX5wKzn+9vaKUNIfZeyZUuLhCnA==",
        ),
        "16.4.6" => Some(
            "sha512-QZJiYhaZLJMo2KpkQGQIwvmd79WVsAWeYIU554a8d7zArS3si/IRy3lBNV/rtYhE70oLwdLYhPAXLPx8HwcwtA==",
        ),
        _ => None,
    }
}

// These are stock production invocation forms. A lifecycle hook can change the
// app or terminate before dispatch, even with perfectly matching package bytes.
fn stock_package(package: &Value) -> bool {
    if [
        "workspaces",
        "overrides",
        "resolutions",
        "imports",
        "exports",
    ]
    .iter()
    .any(|k| package.get(k).is_some())
        || [
            "devDependencies",
            "optionalDependencies",
            "peerDependencies",
        ]
        .iter()
        .any(|k| package.get(k).and_then(|v| v.get("next")).is_some())
        || text(package, "name") == Some("next")
    {
        return false;
    }
    match package.get("scripts") {
        None => true,
        Some(Value::Obj(scripts)) => scripts.iter().all(|(name, value)| match name.as_str() {
            "start" => value.as_str() == Some("next start"),
            "build" => value.as_str() == Some("next build"),
            "prestart" | "poststart" | "prebuild" | "postbuild" | "preinstall" | "install"
            | "postinstall" | "prepublish" | "preprepare" | "prepare" | "postprepare" => false,
            _ => true,
        }),
        _ => false,
    }
}

fn archive_matches(item: &Value, version: &str, sri: &str, url: &str) -> bool {
    text(item, "version") == Some(version)
        && text(item, "integrity") == Some(sri)
        && text(item, "resolved") == Some(url)
        && item.get("name").is_none_or(|n| n.as_str() == Some("next"))
        && item.get("link").is_none()
}

fn resolved_release(files: &Files<'_>) -> Option<String> {
    let manifest = parse_unique(files.get("package.json")?.as_bytes()).ok()?;
    if !stock_package(&manifest) {
        return None;
    }
    let requirement = text(manifest.get("dependencies")?, "next")?;
    let lock = parse_unique(files.get("package-lock.json")?.as_bytes()).ok()?;
    if !matches!(lock.get("lockfileVersion"),Some(Value::Int(v)) if matches!(v.as_str(),"2"|"3")) {
        return None;
    }
    let pkgs = lock.get("packages")?;
    let Value::Obj(entries) = pkgs else {
        return None;
    };
    if entries
        .iter()
        .any(|(path, _)| path.ends_with("/node_modules/next"))
    {
        return None;
    }
    let root = pkgs.get("")?;
    if !stock_package(root) || text(root.get("dependencies")?, "next")? != requirement {
        return None;
    }
    let item = pkgs.get("node_modules/next")?;
    let version = text(item, "version")?;
    let sri = archive_integrity(version)?;
    let url = format!("https://registry.npmjs.org/next/-/next-{version}.tgz");
    if !archive_matches(item, version, sri, &url) {
        return None;
    }
    if let Some(deps) = lock.get("dependencies")
        && !archive_matches(deps.get("next")?, version, sri, &url)
    {
        return None;
    }
    let base = requirement
        .strip_prefix('^')
        .or_else(|| requirement.strip_prefix('~'))
        .unwrap_or(requirement);
    if base != version {
        return None;
    }
    if let Some(raw) = files.get("node_modules/next/package.json") {
        let installed = parse_unique(raw.as_bytes()).ok()?;
        if text(&installed, "name") != Some("next") || text(&installed, "version") != Some(version)
        {
            return None;
        }
    }
    Some(version.to_owned())
}

fn route_root(path: &str) -> Option<(&str, &str)> {
    path.strip_prefix("app/")
        .map(|p| ("app", p))
        .or_else(|| path.strip_prefix("src/app/").map(|p| ("src/app", p)))
}
fn allowed_segment(s: &str) -> bool {
    !s.is_empty()
        && s.bytes()
            .all(|c| c.is_ascii_alphanumeric() || matches!(c, b'-' | b'_'))
        && !s.starts_with('_')
}
fn route_path(rel: &str) -> Option<String> {
    let (dir, name) = rel.rsplit_once('/').unwrap_or(("", rel));
    if !matches!(name, "route.ts" | "route.js" | "route.tsx" | "route.jsx") {
        return None;
    }
    if !dir.is_empty() && !dir.split('/').all(allowed_segment) {
        return None;
    }
    Some(format!("/{dir}"))
}

#[derive(Default)]
struct ImportPaths {
    alias: Option<String>,
}

impl ImportPaths {
    fn read(source: &str, path: &str, files: &Files<'_>) -> Option<Self> {
        let config = parse_unique(source.as_bytes()).ok()?;
        let Value::Obj(config_entries) = &config else {
            return None;
        };
        if config_entries
            .iter()
            .any(|(key, _)| key != "compilerOptions")
        {
            return None;
        }
        let Some(options) = config.get("compilerOptions") else {
            return Some(Self::default());
        };
        let Value::Obj(option_entries) = options else {
            return None;
        };
        if option_entries
            .iter()
            .any(|(key, _)| !matches!(key.as_str(), "baseUrl" | "paths"))
        {
            return None;
        }
        let parent = path.rsplit_once('/').map_or("", |(parent, _)| parent);
        let base = match options.get("baseUrl") {
            Some(value) => {
                let base = joined_path(parent, value.as_str()?)?;
                // A base URL may shadow a library import our source grammar treats as external.
                let package_names = [
                    "next",
                    "next-auth",
                    "@clerk/nextjs",
                    "@clerk/backend",
                    "@supabase/supabase-js",
                ];
                if package_names.iter().any(|name| {
                    let stem = joined_path(&base, name).unwrap_or_default();
                    files.keys().any(|p| {
                        p.strip_prefix(&stem).is_some_and(|suffix| {
                            suffix.is_empty() || suffix.starts_with('/') || suffix.starts_with('.')
                        })
                    })
                }) {
                    return None;
                }
                base
            }
            None => parent.to_owned(),
        };
        let Some(paths) = options.get("paths") else {
            return Some(Self::default());
        };
        let Value::Obj(paths) = paths else {
            return None;
        };
        let mut alias = None;
        for (name, values) in paths {
            if name == "@/*" {
                let Value::Arr(values) = values else {
                    return None;
                };
                let [value] = values.as_slice() else {
                    return None;
                };
                let mapped = value.as_str()?.strip_suffix('*')?;
                if !mapped.is_empty() && !mapped.ends_with('/') {
                    return None;
                }
                alias = Some(joined_path(&base, mapped)?);
            } else {
                // Only disjoint literal prefix patterns can be ignored.
                let prefix = name.strip_suffix("/*")?;
                if !valid_path(prefix)
                    || prefix.contains('*')
                    || ["@", "next", "next-auth", "@clerk", "@supabase"]
                        .iter()
                        .any(|reserved| {
                            prefix == *reserved
                                || prefix
                                    .strip_prefix(reserved)
                                    .is_some_and(|s| s.starts_with('/'))
                        })
                {
                    return None;
                }
            }
        }
        Some(Self { alias })
    }
}

fn joined_path(parent: &str, child: &str) -> Option<String> {
    if child.starts_with('/') || child.contains('\\') {
        return None;
    }
    let mut parts: Vec<_> = parent.split('/').filter(|p| !p.is_empty()).collect();
    for part in child.split('/') {
        match part {
            "" | "." => {}
            ".." => {
                parts.pop()?;
            }
            _ if part
                .bytes()
                .all(|b| b.is_ascii_alphanumeric() || b"@._-".contains(&b)) =>
            {
                parts.push(part)
            }
            _ => return None,
        }
    }
    Some(parts.join("/"))
}

fn target<'a>(
    files: &Files<'a>,
    paths: &ImportPaths,
    owner: &str,
    spec: &str,
) -> Option<(&'a str, &'a str)> {
    let stem = if let Some(spec) = spec.strip_prefix("@/") {
        if !valid_path(spec) {
            return None;
        }
        joined_path(paths.alias.as_deref()?, spec)?
    } else if super::relative_specifier(spec) {
        joined_path(owner.rsplit_once('/').map_or("", |(dir, _)| dir), spec)?
    } else {
        return None;
    };
    // The stock loader treats data, CommonJS and ESM/TypeScript modules differently.
    let supported = |path: &str| {
        [".js", ".ts", ".jsx", ".tsx"]
            .iter()
            .any(|ext| path.ends_with(ext))
    };
    if !valid_path(&stem) || stem.rsplit('/').next()?.contains('.') && !supported(&stem) {
        return None;
    }
    if let Some(js) = stem.strip_suffix(".js")
        && [".ts", ".tsx", ".jsx"]
            .iter()
            .any(|ext| files.contains_key(format!("{js}{ext}").as_str()))
    {
        return None;
    }
    let mut found = None;
    for ext in ["", ".js", ".ts", ".jsx", ".tsx"] {
        let key = format!("{stem}{ext}");
        if let Some((&p, &s)) = files.get_key_value(key.as_str()) {
            if found.is_some() || !supported(p) {
                return None;
            }
            found = Some((p, s));
        }
    }
    found
}

fn matcher(m: &str, route: &str) -> Option<bool> {
    if let Some(head) = m.strip_suffix("/:path*") {
        if !head.starts_with('/') || !head[1..].split('/').all(allowed_segment) {
            return None;
        }
        return Some(route == head || route.strip_prefix(head).is_some_and(|s| s.starts_with('/')));
    }
    if m != "/" && (!m.starts_with('/') || !m[1..].split('/').all(allowed_segment)) {
        return None;
    }
    Some(m == route)
}

struct Report {
    release: String,
    state: &'static str,
    witness: Option<Witness>,
    marks: BTreeSet<Mark>,
}

fn summary(snapshot: &Value, decl: &Value) -> Option<Report> {
    if text(snapshot, "schema")? != "assure.nextjs.sources/v1"
        || !matches!(snapshot.get("complete"), Some(Value::Bool(true)))
        || !matches!(decl.get("registrations_complete"), Some(Value::Bool(true)))
        || text(decl, "schema")? != "assure.identity.declaration/v1"
        || text(decl, "stack")? != "typescript/nextjs"
    {
        return None;
    }
    let rows = arr(snapshot, "files")?;
    if rows.len() > 4096 {
        return None;
    }
    let mut files = Files::new();
    for row in rows {
        let (p, s) = (text(row, "path")?, text(row, "text")?);
        if !valid_path(p) || files.insert(p, s).is_some() {
            return None;
        }
    }
    let release = resolved_release(&files)?;
    if files
        .keys()
        .any(|p| p.starts_with("pages/api/") || p.starts_with("src/pages/api/"))
    {
        return None;
    }
    let mut public = BTreeSet::new();
    for row in arr(decl, "public_routes")? {
        let (m, p) = (text(row, "method")?, text(row, "path")?);
        if !handler::method(m) || !p.starts_with('/') || !public.insert((m, p)) {
            return None;
        }
    }
    let mut routes = BTreeMap::new();
    let mut roots = BTreeSet::new();
    let mut interceptor = None;
    let mut config = None;
    for (&p, &source) in &files {
        let name = p.strip_prefix("src/").unwrap_or(p);
        if matches!(name, "tsconfig.json" | "jsconfig.json") {
            if config.is_some() || p.starts_with("src/") {
                return None;
            }
            config = Some(ImportPaths::read(source, p, &files)?);
        }
    }
    let paths = config.unwrap_or_default();
    let read = |path: &str, source: &str, interceptor| {
        handler::read(source, interceptor, path, |spec| {
            target(&files, &paths, path, spec).is_some()
        })
    };
    for (&p, &source) in &files {
        let root_file = p.strip_prefix("src/").unwrap_or(p);
        if !root_file.contains('/')
            && [
                "next.config.",
                "instrumentation.",
                "server.",
                "vercel.json",
                "tsconfig.",
                "jsconfig.",
            ]
            .iter()
            .any(|pre| root_file.starts_with(pre))
        {
            if matches!(p, "tsconfig.json" | "jsconfig.json") {
                continue;
            }
            return None;
        }
        if !root_file.contains('/')
            && matches!(root_file.split('.').next(), Some("middleware" | "proxy"))
        {
            let (name, ext) = root_file.split_once('.')?;
            if !matches!(ext, "ts" | "js") || interceptor.is_some() {
                return None;
            }
            let parsed = read(p, source, Some(name))?;
            if parsed.handlers.len() != 1 || !parsed.exports.is_empty() {
                return None;
            }
            interceptor = Some((p, parsed));
        }
        if let Some((root, rel)) = route_root(p) {
            roots.insert(root);
            let name = rel.rsplit('/').next()?;
            if name.starts_with("route.") {
                let path = route_path(rel)?;
                if routes.insert(path, (p, source)).is_some() {
                    return None;
                }
            }
        }
    }
    if roots.len() != 1 {
        return None;
    }
    // Next resolves the root app directory first, even when it contains no retained source.
    // Source files can prove their parent exists, but cannot prove a higher-priority directory absent.
    let observed = snapshot.get("route_roots");
    if observed.is_some_and(|r| text(r, "schema") != Some("assure.nextjs.roots/v2")) {
        return None;
    }
    let state = |dir: &str| -> Option<&str> {
        let recorded = match observed {
            Some(r) => text(r, dir)?,
            None => "not_looked_for",
        };
        if !matches!(
            recorded,
            "present" | "absent" | "assumed_absent" | "unconfirmed_present" | "not_looked_for"
        ) || files.contains_key(dir)
        {
            return None;
        }
        let prefix = format!("{dir}/");
        if files.keys().any(|p| p.starts_with(&prefix)) {
            if matches!(recorded, "absent" | "assumed_absent") {
                None
            } else {
                Some("present")
            }
        } else {
            Some(recorded)
        }
    };
    let app = state("app")?;
    let src_app = state("src/app")?;
    let pages = state("pages")?;
    let src_pages = state("src/pages")?;
    // findPagesDir resolves app and pages independently, then requires matching parents.
    let absent = |s| matches!(s, "absent" | "assumed_absent");
    let selected = if roots.contains("src/app") {
        absent(app)
            && src_app == "present"
            && absent(pages)
            && (src_pages == "present" || absent(src_pages))
    } else {
        app == "present" && (pages == "present" || (absent(pages) && absent(src_pages)))
    };
    if !selected {
        return None;
    }
    let assumed_layout = if roots.contains("src/app") {
        [app, pages, src_pages].contains(&"assumed_absent")
    } else {
        pages != "present" && [pages, src_pages].contains(&"assumed_absent")
    };
    if let Some((p, _)) = &interceptor
        && p.starts_with("src/") != roots.contains("src/app")
    {
        return None;
    }
    let mut marks = BTreeSet::new();
    let mut witness = None;
    let mut protected_site = None;
    let mut unread = false;
    for (route, &(path, source)) in &routes {
        let (dir, _) = path.rsplit_once('/')?;
        if ["js", "ts", "jsx", "tsx"]
            .iter()
            .any(|ext| files.contains_key(format!("{dir}/page.{ext}").as_str()))
        {
            return None;
        }
        let module = read(path, source, None)?;
        let mut handlers: Vec<(String, &str, Handler, bool)> = vec![];
        for h in module.handlers {
            if !handler::method(&h.method) {
                return None;
            }
            handlers.push((h.method.clone(), path, h, module.external_import));
        }
        for (name, symbol, spec) in module.exports {
            let (file, bytes) = target(&files, &paths, path, &spec)?;
            let m = read(file, bytes, None)?;
            if !m.exports.is_empty() {
                return None;
            }
            let h = m.handlers.into_iter().find(|h| h.method == symbol)?;
            handlers.push((name, file, h, module.external_import || m.external_import));
        }
        if handlers.is_empty() {
            unread = true;
        }
        for (method, file, h, external) in handlers {
            if public.contains(&(method.as_str(), route.as_str())) {
                continue;
            }
            protected_site.get_or_insert_with(|| (file.to_owned(), h.line));
            let mut intercepted = false;
            if let Some((p, m)) = &interceptor {
                let covered = match &m.matcher {
                    None => true,
                    Some(ms) => {
                        let mut yes = false;
                        for s in ms {
                            yes |= matcher(s, route)?;
                        }
                        yes
                    }
                };
                if covered && m.handlers[0].premise.is_some() {
                    let premise = m.handlers[0].premise?;
                    let class = premise;
                    marks.insert((class, (*p).to_string(), m.handlers[0].line));
                    intercepted = true;
                } else if m.external_import {
                    unread = true;
                    continue;
                }
            }
            if intercepted {
                continue;
            }
            if let Some(p) = h.premise {
                marks.insert((p, file.to_owned(), h.line));
            } else if external {
                unread = true;
            } else if witness.is_none() {
                witness = Some((method, route.clone(), file.into(), h.line));
            }
        }
    }
    let state = if unread || (assumed_layout && witness.is_some()) {
        "unread"
    } else if witness.is_some() {
        "exposed"
    } else if protected_site.is_some() {
        "guarded"
    } else {
        "no_case"
    };
    if state == "guarded" && assumed_layout {
        let (path, line) = protected_site?;
        marks.insert(("root_layout", path, line));
    } else if state != "guarded" {
        marks.clear();
    }
    if state != "exposed" {
        witness = None;
    }
    Some(Report {
        release,
        state,
        witness,
        marks,
    })
}

pub(super) fn make(handed: &Handed) -> Returned {
    let Input::Express {
        sources,
        declaration,
    } = handed.input
    else {
        return Err(Stop);
    };
    let report = summary(sources, declaration);
    let state = report.as_ref().map_or("unread", |r| r.state);
    let mut operands = vec![Value::Str(state.into())];
    if let Some((m, r, p, n)) = report.as_ref().and_then(|s| s.witness.as_ref()) {
        operands.extend([
            Value::Str(m.clone()),
            Value::Str(r.clone()),
            Value::Str(p.clone()),
            Value::Int(n.to_string()),
        ]);
    } else {
        operands.extend([Value::Null, Value::Null, Value::Null, Value::Null]);
    }
    operands.push(
        report
            .as_ref()
            .map_or(Value::Null, |r| Value::Str(r.release.clone())),
    );
    let key = fact_id(handed.kinds, "nextjs.guard", &operands[..1])?;
    let mut result = vec![Made {
        kind: "nextjs.guard".into(),
        status: Status::Known,
        values: operands,
    }];
    if let Some(r) = report {
        for (class, path, line) in r.marks {
            result.push(Made {
                kind: "nextjs.assumed_shape".into(),
                status: Status::Known,
                values: vec![
                    Value::Str(class.into()),
                    Value::Str(path),
                    Value::Int(line.to_string()),
                    Value::Str("nextjs.guard".into()),
                    Value::Str(key.clone()),
                ],
            });
        }
    }
    Ok(result)
}
