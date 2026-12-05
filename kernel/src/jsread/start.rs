//! THE START FINDER: from the files sent, the start of the process the answer is of, read only where a shown start
//! stands (STARTS: a package.json's `start` script, a Procfile's `web` line, a counted Dockerfile, each at the tree's
//! root or any folder, a `node_modules` folder never), and each start's program, whether it is Node itself
//! (NODE-ITSELF), and the texts the start forms are read from. A Dockerfile is read by Docker's own rule through its
//! stages (the final stage's last ENTRYPOINT with the last CMD; else up the FROM chain within the file; else the
//! base, read as the official node image only by BASE-IMAGES, under which only `/bin/sh -c TEXT` takes the shell
//! road); a shell `-c` text only by SHELL's grammar; leading assignments and a Dockerfile's ENV by ENV-NAMES. A start
//! file the listing did not read as data, or a Dockerfile holding one of four forms (a parser directive, a
//! here-document, a SHELL instruction, a `$` in a WORKDIR or a COPY or ADD destination), withholds as an unread
//! start. The start files are read at the tree's ROOT ALONE; those below it are counted, not read. A script-run start
//! where a package gives a program named node (NODE-ITSELF's dependency_node) withholds every goal. This module
//! refuses no line: a start that is not Node itself is handed up with its file and program.

use super::listing::{Answer, StartEntry, StartSeen};
use super::load::{Entry, FileMode, Input};
use crate::json::{self, Value};

/// A CMD or ENTRYPOINT: the exec form (a JSON array of strings) or the shell form (any other text).
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Cmd {
    Exec(Vec<String>),
    Shell(String),
}

/// One stage of a Dockerfile, as its lines give it.
#[derive(Clone, Debug, PartialEq, Eq, Default)]
pub struct Stage {
    /// the FROM's image or stage, as written
    pub from: String,
    /// the stage's name (AS), lower-cased as Docker compares it
    pub name: Option<String>,
    pub entrypoint: Option<Cmd>,
    pub cmd: Option<Cmd>,
    /// ENV, each name with its value as written
    pub env: Vec<(String, String)>,
    /// each COPY or ADD destination, resolved against the stage's WORKDIR (default /)
    pub dests: Vec<String>,
    /// each RUN's text
    pub runs: Vec<String>,
    /// the first SHELL instruction, or `$` in a WORKDIR or a COPY or ADD destination: (the instruction, its word)
    pub unread: Option<(String, &'static str)>,
}

/// The lines of a Dockerfile: comment lines dropped, a line ending in a backslash joined to the next with a space.
fn logical_lines(t: &str) -> Vec<String> {
    let mut out = Vec::new();
    let mut line = String::new();
    for l in t.lines() {
        if l.trim_start().starts_with('#') {
            continue;
        }
        if let Some(head) = l.trim_end().strip_suffix('\\') {
            line.push_str(head);
            line.push(' ');
            continue;
        }
        line.push_str(l);
        if !line.trim().is_empty() {
            out.push(line.trim_end().to_string());
        }
        line.clear();
    }
    if !line.trim().is_empty() {
        out.push(line.trim_end().to_string());
    }
    out
}

/// A JSON array of strings, or none.
fn exec_form(t: &str) -> Option<Vec<String>> {
    let Ok(Value::Arr(xs)) = json::parse_unique(t.as_bytes()) else {
        return None;
    };
    xs.iter().map(|x| x.as_str().map(str::to_string)).collect()
}

fn cmd_of(t: &str) -> Cmd {
    exec_form(t).map(Cmd::Exec).unwrap_or_else(|| Cmd::Shell(t.to_string()))
}

/// Words split at white space outside double quotes (the quotes kept in the word).
fn quoted_words(t: &str) -> Vec<String> {
    let (mut out, mut w, mut q) = (Vec::new(), String::new(), false);
    for c in t.chars() {
        if c == '"' {
            q = !q;
        }
        if c.is_whitespace() && !q {
            if !w.is_empty() {
                out.push(std::mem::take(&mut w));
            }
        } else {
            w.push(c);
        }
    }
    if !w.is_empty() {
        out.push(w);
    }
    out
}

/// A path made absolute against `dir` and normalised (no `.`, no empty segment, `..` taken, no closing slash).
fn absolute(dir: &str, p: &str) -> String {
    let joined = if p.starts_with('/') { p.to_string() } else { format!("{dir}/{p}") };
    let mut segs: Vec<&str> = Vec::new();
    for s in joined.split('/') {
        match s {
            "" | "." => {}
            ".." => {
                segs.pop();
            }
            s => segs.push(s),
        }
    }
    format!("/{}", segs.join("/"))
}

/// A Dockerfile's stages, by Docker's reading of its instructions (lines before the first FROM belong to none).
pub fn dockerfile(t: &str) -> Vec<Stage> {
    let mut stages: Vec<Stage> = Vec::new();
    let mut workdirs: Vec<String> = Vec::new();
    for l in logical_lines(t) {
        let l = l.trim_start();
        let (ins, rest) = l.split_once(char::is_whitespace).unwrap_or((l, ""));
        let ins = ins.to_ascii_uppercase();
        let rest = rest.trim();
        if ins == "FROM" {
            let ws: Vec<&str> = rest.split_whitespace().filter(|w| !w.starts_with("--")).collect();
            let from = ws.first().copied().unwrap_or("").to_string();
            let name = match ws.get(1) {
                Some(a) if a.eq_ignore_ascii_case("as") => ws.get(2).map(|n| n.to_ascii_lowercase()),
                _ => None,
            };
            // a stage FROM an earlier one starts in that one's working directory
            let wd = stages
                .iter()
                .zip(&workdirs)
                .rev()
                .find(|(s, _)| s.name.as_deref() == Some(from.to_ascii_lowercase().as_str()))
                .map(|(_, w)| w.clone())
                .unwrap_or_else(|| "/".to_string());
            stages.push(Stage { from, name, ..Stage::default() });
            workdirs.push(wd);
            continue;
        }
        let (Some(s), Some(wd)) = (stages.last_mut(), workdirs.last_mut()) else {
            continue;
        };
        match ins.as_str() {
            "SHELL" if s.unread.is_none() => s.unread = Some(("SHELL".into(), "shellInstruction")),
            "WORKDIR" if rest.contains('$') && s.unread.is_none() => s.unread = Some(("WORKDIR".into(), "variablePath")),
            "CMD" => s.cmd = Some(cmd_of(rest)),
            "ENTRYPOINT" => s.entrypoint = Some(cmd_of(rest)),
            "RUN" => s.runs.push(rest.to_string()),
            "WORKDIR" => *wd = absolute(wd, rest),
            "ENV" => {
                let ws = quoted_words(rest);
                if ws.first().is_some_and(|w| w.contains('=')) {
                    for w in ws {
                        let (n, v) = w.split_once('=').unwrap_or((w.as_str(), ""));
                        s.env.push((n.to_string(), v.to_string()));
                    }
                } else if let Some((n, v)) = rest.split_once(char::is_whitespace) {
                    s.env.push((n.to_string(), v.trim().to_string()));
                }
            }
            "COPY" | "ADD" => {
                let ws: Vec<String> = match exec_form(rest) {
                    Some(v) => v,
                    None => rest.split_whitespace().filter(|w| !w.starts_with("--")).map(str::to_string).collect(),
                };
                if ws.len() >= 2 {
                    if ws.last().unwrap().contains('$') && s.unread.is_none() {
                        s.unread = Some((ins.clone(), "variablePath"));
                    }
                    s.dests.push(absolute(wd, ws.last().unwrap()));
                }
            }
            _ => {}
        }
    }
    stages
}

/// The two Dockerfile forms read over the whole file before its stages: a parser directive line (a `#` line of the form
/// `# name=value` before the first instruction), by its name, but where it is one STARTS's parser_directives pass
/// (`syntax` naming exactly one of its frontends at tag `1` or `1.<digits>`, or `check`); a here-document (`<<`) in
/// a RUN, COPY or ADD, by the instruction.
fn head_unread(t: &str, syntax: &[String]) -> Option<(String, &'static str)> {
    for l in t.lines() {
        let l = l.trim();
        if l.is_empty() {
            continue;
        }
        let Some(c) = l.strip_prefix('#') else {
            break;
        };
        if let Some((n, _)) = c.split_once('=') {
            let n = n.trim();
            if !n.is_empty() && n.chars().all(|c| c.is_ascii_alphanumeric() || c == '_' || c == '-') {
                if directive_passes(n, c.split_once('=').map_or("", |(_, v)| v.trim()), syntax) {
                    continue;
                }
                return Some((n.to_string(), "parserDirective"));
            }
        }
    }
    for l in logical_lines(t) {
        let l = l.trim_start();
        let (ins, rest) = l.split_once(char::is_whitespace).unwrap_or((l, ""));
        let ins = ins.to_ascii_uppercase();
        if matches!(ins.as_str(), "RUN" | "COPY" | "ADD") && rest.contains("<<") {
            return Some((ins, "hereDocument"));
        }
    }
    None
}

/// A parser directive that passes (STARTS's parser_directives): `check`, or `syntax` naming exactly one of the
/// frontends at tag `1` or `1.<digits>`; every other name or value, none.
fn directive_passes(name: &str, value: &str, syntax: &[String]) -> bool {
    if name == "check" {
        return true;
    }
    if name != "syntax" {
        return false;
    }
    let Some((image, tag)) = value.rsplit_once(':') else {
        return false;
    };
    let tag_ok = tag == "1" || tag.strip_prefix("1.").is_some_and(|d| !d.is_empty() && d.bytes().all(|c| c.is_ascii_digit()));
    tag_ok && syntax.iter().any(|x| x == image)
}

/// THE SHELL GRAMMAR (SHELL): plain words separated by single spaces, each of the word characters alone, after an
/// optional leading `exec`; anything else, none.
pub fn shell_words(t: &str) -> Option<Vec<String>> {
    if t.is_empty() || !t.chars().all(|c| c == ' ' || word_char(c)) {
        return None;
    }
    let ws: Vec<&str> = t.split(' ').collect();
    if ws.iter().any(|w| w.is_empty()) {
        return None;
    }
    let ws = if ws[0] == "exec" { &ws[1..] } else { &ws[..] };
    (!ws.is_empty()).then(|| ws.iter().map(|w| w.to_string()).collect())
}

/// One of the shell grammar's word characters (SHELL's word_characters): a letter, a digit, or one of `-_./=:@,+`.
pub fn word_char(c: char) -> bool {
    c.is_ascii_alphanumeric() || "-_./=:@,+".contains(c)
}

/// A leading assignment's name: a letter or `_`, then letters, digits or `_`.
fn assignment(w: &str) -> Option<(&str, &str)> {
    let (n, v) = w.split_once('=')?;
    let mut cs = n.chars();
    let first = cs.next()?;
    ((first.is_ascii_alphabetic() || first == '_') && cs.all(|c| c.is_ascii_alphanumeric() || c == '_')).then_some((n, v))
}

/// The six start files' tables, closed to what this module reads.
#[derive(Clone, Debug)]
pub struct StartData {
    starts: Vec<(String, String)>,
    node: Vec<String>,
    runs: Vec<Vec<String>>,
    shells: Vec<String>,
    repos: Vec<String>,
    majors: Vec<u64>,
    entry_path: String,
    entry_folders: Vec<String>,
    withhold: Vec<(String, bool, Vec<String>)>,
    env_programs: Vec<String>,
    forms: Vec<(String, String)>,
    /// NODE-ITSELF's dependency_node: the class and the alias prefix (its tables are DEP_TABLES)
    dep_alias: String,
    /// node's options by arity, START-FORMS's forms and its `passes` (the allow list): (name, arity, class or none)
    opts: Vec<(String, String, Option<String>)>,
    /// STARTS's parser_directives: the syntax frontends that pass
    syntax: Vec<String>,
    /// MANAGER-SETTINGS's list: (manager, form, spelling) of every listed setting
    listed: Vec<(String, String, String)>,
}

/// MANAGER-SETTINGS's closed lists: the yarn points' words in order, the signs, the class words, the variable prefixes
/// and the places' forms.
const YARN_POINTS: [&str; 6] = ["lockNotV1", "yarnrcYml", "plugNPlayFile", "packageManagerNotYarn1", "yarnPath", "plugNPlayOptIn"];
const YARN_SIGNS: [&str; 7] = ["yarn.lock", ".yarnrc", ".yarnrc.yml", ".pnp.cjs", ".pnp.js", ".pnp.loader.mjs", "packageManager"];
const PNP_FILES: [&str; 3] = [".pnp.cjs", ".pnp.js", ".pnp.loader.mjs"];
const CLASS_WORDS: [&str; 3] = ["bare line", "registry key", "other key"];
const VAR_PREFIXES: [&str; 3] = ["npm_config_", "pnpm_config_", "YARN_"];
const PLACES: [(&str, &str); 4] = [(".npmrc", "npmrc"), (".yarnrc", "yarnrc"), ("pnpm-workspace.yaml", "workspace"), ("package.json#pnpm", "member")];
/// The root locks whose not being read the goals member names.
const LOCK_FILES: [&str; 3] = ["package-lock.json", "yarn.lock", "pnpm-lock.yaml"];

/// How an option of node takes its value: the name alone; the name, `=` and a value; or the name and the next word
/// (or the name, `=` and a value).
const ARITIES: [&str; 3] = ["none", "joined", "next"];

/// What node's own words before the entry show: the entry word, and each form or unread word met, in order.
struct NodeWords {
    entry: Option<String>,
    seen: Vec<(String, String)>,
}

/// The dependency tables of a package.json read for a package named node.
const DEP_TABLES: [&str; 4] = ["dependencies", "devDependencies", "optionalDependencies", "peerDependencies"];
const STARTS_NAMES: [&str; 5] = ["package.json", "Procfile", "Dockerfile", "Dockerfile.prod", "Dockerfile.production"];
const NODE_OPTIONS: &str = "NODE_OPTIONS";
/// At most this many package-manager runs are resolved one through another.
const RUN_DEPTH: usize = 8;

fn obj<'a>(b: &'a Value, table: &str, file: &str) -> Result<&'a [(String, Value)], String> {
    match b {
        Value::Obj(m) if json::get(m, "table").and_then(Value::as_str) == Some(table) => Ok(m),
        _ => Err(format!("the data file {file} is not of its form (table)")),
    }
}

fn arr<'a>(m: &'a [(String, Value)], k: &str, file: &str) -> Result<&'a [Value], String> {
    match json::get(m, k) {
        Some(Value::Arr(xs)) => Ok(xs),
        _ => Err(format!("the data file {file} is not of its form ({k})")),
    }
}

fn text<'a>(m: &'a Value, k: &str, file: &str) -> Result<&'a str, String> {
    m.get(k).and_then(Value::as_str).ok_or_else(|| format!("the data file {file} is not of its form ({k})"))
}

fn parse(b: &[u8], file: &str) -> Result<Value, String> {
    json::parse_unique(b).map_err(|e| format!("the data file {file} is not of its form ({})", e.reason()))
}

/// One shown start as the finder reads it, with the texts its forms are read from.
struct Read {
    entry: StartEntry,
    words: Vec<String>,
    options: Vec<String>,
    /// for a start by node itself, what its words before the entry show (read by the allow list, not by `words`)
    node: Option<NodeWords>,
    /// the start is a script run: a package.json start, or a package manager's script resolved through one
    script_run: bool,
    /// the names of the settings variables among the start's assignments and the Dockerfile's ENV chain, as written
    vars: Vec<String>,
    /// each script of the root package.json the start runs through, in order
    scripts: Vec<String>,
    /// the start runs a script by one of NODE-ITSELF's script_runs that begins `yarn` (a sign of yarn)
    yarn: bool,
}

enum Resolved {
    NoStart,
    Node(String),
    Other(String, &'static str),
}

impl StartData {
    pub fn from_bytes(
        starts: &[u8],
        node: &[u8],
        shell: &[u8],
        base: &[u8],
        env: &[u8],
        forms: &[u8],
        settings: &[u8],
    ) -> Result<StartData, String> {
        let (fs, fn_, fsh, fb, fe) = ("STARTS.json", "NODE-ITSELF.json", "SHELL.json", "BASE-IMAGES.json", "ENV-NAMES.json");
        let v = parse(starts, fs)?;
        let m = obj(&v, "STARTS", fs)?;
        let mut st = Vec::new();
        for x in arr(m, "starts", fs)? {
            text(x, "why", fs)?;
            st.push((text(x, "name", fs)?.to_string(), text(x, "place", fs)?.to_string()));
        }
        if st.iter().map(|(n, _)| n.as_str()).collect::<Vec<_>>() != STARTS_NAMES {
            return Err(format!("the data file {fs} is not of its form (its starts are not the starts this reader reads)"));
        }
        let pd = json::get(m, "parser_directives").ok_or_else(|| format!("the data file {fs} is not of its form (parser_directives)"))?;
        text(pd, "why", fs)?;
        text(pd, "owed", fs)?;
        let strs = |k: &str| -> Option<Vec<String>> {
            match pd.get(k) {
                Some(Value::Arr(xs)) => xs.iter().map(|x| x.as_str().map(str::to_string)).collect(),
                _ => None,
            }
        };
        let syntax = strs("syntax").ok_or_else(|| format!("the data file {fs} is not of its form (syntax)"))?;
        if strs("pass").as_deref() != Some(&["syntax".to_string(), "check".to_string()][..]) || syntax.is_empty() {
            return Err(format!("the data file {fs} is not of its form (pass)"));
        }
        let listed = settings_list(settings)?;
        let v = parse(node, fn_)?;
        let m = obj(&v, "NODE-ITSELF", fn_)?;
        let mut nodes = Vec::new();
        for x in arr(m, "programs", fn_)? {
            text(x, "why", fn_)?;
            nodes.push(text(x, "name", fn_)?.to_string());
        }
        let mut runs = Vec::new();
        for x in arr(m, "script_runs", fn_)? {
            text(x, "why", fn_)?;
            let Some(Value::Arr(ws)) = x.get("words") else {
                return Err(format!("the data file {fn_} is not of its form (words)"));
            };
            runs.push(ws.iter().filter_map(Value::as_str).map(str::to_string).collect());
        }
        let dn = json::get(m, "dependency_node").ok_or_else(|| format!("the data file {fn_} is not of its form (dependency_node)"))?;
        let tables: Option<Vec<&str>> = match dn.get("tables") {
            Some(Value::Arr(xs)) => xs.iter().map(Value::as_str).collect(),
            _ => None,
        };
        if text(dn, "class", fn_)? != "dependency_node" || text(dn, "word", fn_)? != "our_limit" || tables.as_deref() != Some(&DEP_TABLES[..]) {
            return Err(format!("the data file {fn_} is not of its form (dependency_node)"));
        }
        text(dn, "why", fn_)?;
        let dep_alias = text(dn, "alias", fn_)?.to_string();
        let v = parse(shell, fsh)?;
        let m = obj(&v, "SHELL", fsh)?;
        let mut shells = Vec::new();
        for x in arr(m, "shells", fsh)? {
            text(x, "why", fsh)?;
            shells.push(text(x, "name", fsh)?.to_string());
        }
        let ok = json::get(m, "option").is_some_and(|o| o.get("name").and_then(Value::as_str) == Some("-c"))
            && json::get(m, "word_characters").is_some_and(|o| o.get("characters").and_then(Value::as_str) == Some("-_./=:@,+"));
        if !ok {
            return Err(format!("the data file {fsh} is not of its form (its grammar is not this reader's)"));
        }
        let v = parse(base, fb)?;
        let m = obj(&v, "BASE-IMAGES", fb)?;
        let mut repos = Vec::new();
        for x in arr(m, "repositories", fb)? {
            text(x, "why", fb)?;
            repos.push(text(x, "name", fb)?.to_string());
        }
        let mut majors = Vec::new();
        for x in arr(m, "majors", fb)? {
            text(x, "commit", fb)?;
            text(x, "sha256", fb)?;
            match x.get("major") {
                Some(Value::Int(s)) => majors.push(s.parse().map_err(|_| format!("the data file {fb} is not of its form (major)"))?),
                _ => return Err(format!("the data file {fb} is not of its form (major)")),
            }
        }
        let e = json::get(m, "entry_script").ok_or_else(|| format!("the data file {fb} is not of its form (entry_script)"))?;
        let entry_path = text(e, "path", fb)?.to_string();
        let Some(Value::Arr(fo)) = e.get("folders") else {
            return Err(format!("the data file {fb} is not of its form (folders)"));
        };
        let entry_folders = fo.iter().filter_map(Value::as_str).map(str::to_string).collect();
        let pr = json::get(m, "premise").ok_or_else(|| format!("the data file {fb} is not of its form (premise)"))?;
        text(pr, "id", fb)?;
        text(pr, "words", fb)?;
        let v = parse(env, fe)?;
        let m = obj(&v, "ENV-NAMES", fe)?;
        let mut withhold = Vec::new();
        for x in arr(m, "withhold", fe)? {
            text(x, "why", fe)?;
            let prefix = match text(x, "class", fe)? {
                "name" => false,
                "prefix" => true,
                _ => return Err(format!("the data file {fe} is not of its form (class)")),
            };
            let except = match x.get("except") {
                Some(Value::Arr(xs)) => xs.iter().filter_map(Value::as_str).map(str::to_string).collect(),
                _ => Vec::new(),
            };
            withhold.push((text(x, "name", fe)?.to_string(), prefix, except));
        }
        let own: Vec<&str> = arr(m, "own_rule", fe)?.iter().filter_map(|x| x.get("name").and_then(Value::as_str)).collect();
        if own != [NODE_OPTIONS] {
            return Err(format!("the data file {fe} is not of its form (own_rule)"));
        }
        let mut env_programs = Vec::new();
        for x in arr(m, "programs", fe)? {
            env_programs.push(text(x, "name", fe)?.to_string());
        }
        let pr = json::get(m, "premise").ok_or_else(|| format!("the data file {fe} is not of its form (premise)"))?;
        text(pr, "id", fe)?;
        text(pr, "words", fe)?;
        // the start forms: START-FORMS's flags and preloads, by name and class
        let v = parse(forms, "START-FORMS.json")?;
        let m = obj(&v, "START-FORMS", "START-FORMS.json")?;
        let mut fm = Vec::new();
        let mut opts = Vec::new();
        let sf = "START-FORMS.json";
        for x in arr(m, "forms", sf)? {
            let n = text(x, "name", sf)?;
            let c = text(x, "class", sf)?;
            let a = text(x, "arity", sf)?;
            if n != NODE_OPTIONS {
                if !ARITIES.contains(&a) {
                    return Err(format!("the data file {sf} is not of its form (arity)"));
                }
                fm.push((n.to_string(), c.to_string()));
                opts.push((n.to_string(), a.to_string(), Some(c.to_string())));
            }
        }
        for x in arr(m, "passes", sf)? {
            let n = text(x, "name", sf)?;
            let a = text(x, "arity", sf)?;
            text(x, "why", sf)?;
            if !n.starts_with('-') || !ARITIES.contains(&a) || opts.iter().any(|(o, _, _)| o == n) || x.get("source").is_none() {
                return Err(format!("the data file {sf} is not of its form (passes)"));
            }
            opts.push((n.to_string(), a.to_string(), None));
        }
        Ok(StartData {
            starts: st,
            node: nodes,
            runs,
            shells,
            repos,
            majors,
            entry_path,
            entry_folders,
            withhold,
            env_programs,
            forms: fm,
            dep_alias,
            opts,
            syntax,
            listed,
        })
    }

    fn withholds(&self, name: &str) -> bool {
        self.withhold.iter().any(|(n, prefix, except)| {
            (if *prefix { name.starts_with(n.as_str()) } else { name == n }) && !except.iter().any(|x| x == name)
        })
    }

    fn is_shell(&self, w: &str) -> bool {
        self.shells.iter().any(|s| w == s || w == format!("/bin/{s}") || w == format!("/usr/bin/{s}"))
    }

    /// The script a package-manager run names, where the words are one of NODE-ITSELF's runs exactly, with whether
    /// that run begins `yarn`.
    fn run_script(&self, ws: &[String]) -> Option<(String, bool)> {
        self.runs.iter().find_map(|r| {
            (r.len() == ws.len() && r.iter().zip(ws).all(|(a, b)| a == "*" || a == b)).then(|| {
                let script = if r.last().is_some_and(|x| x == "*") { ws.last().unwrap().clone() } else { "start".to_string() };
                (script, r.first().is_some_and(|x| x == "yarn"))
            })
        })
    }

    /// A command's words resolved to its program. `shell`: the words came from a shell text, so leading
    /// assignments are the command's environment; `base`: the official image's entry script runs it, so only node
    /// is Node itself.
    #[allow(clippy::too_many_arguments)]
    fn resolve(
        &self,
        ws: Vec<String>,
        shell: bool,
        base: bool,
        dir: &[u8],
        answers: &[(Vec<u8>, Answer)],
        depth: usize,
        r: &mut Read,
    ) -> Resolved {
        let mut ws = &ws[..];
        if shell {
            while let Some((n, v)) = ws.first().and_then(|w| assignment(w)) {
                if n == NODE_OPTIONS {
                    r.options.push(v.to_string());
                } else if self.withholds(n) {
                    // THE NAME ALONE: the word's value is never handed up
                    return Resolved::Other(n.to_string(), "environment");
                } else if settings_var(n) {
                    r.vars.push(n.to_string());
                }
                ws = &ws[1..];
            }
        }
        r.words.extend(ws.iter().cloned());
        let Some(p) = ws.first() else {
            return Resolved::NoStart;
        };
        if self.node.iter().any(|n| n == p) {
            r.node = Some(self.node_words(p, &ws[1..]));
            return Resolved::Node(p.clone());
        }
        if self.is_shell(p) {
            if ws.len() == 3 && ws[1] == "-c" {
                return match shell_words(&ws[2]) {
                    Some(inner) => self.resolve(inner, true, base, dir, answers, depth, r),
                    None => {
                        r.words.extend(ws[2].split_whitespace().map(str::to_string));
                        Resolved::Other(short(p), "shell")
                    }
                };
            }
            return Resolved::Other(short(p), "shell");
        }
        if self.env_programs.iter().any(|e| e == p) {
            return Resolved::Other(p.clone(), "program");
        }
        if !base {
            if let Some((script, yarn)) = self.run_script(ws) {
                r.script_run = true;
                r.yarn |= yarn;
                if dir.is_empty() {
                    r.scripts.push(script.clone());
                }
                let mut pj = dir.to_vec();
                pj.extend_from_slice(b"package.json");
                let t = (depth < RUN_DEPTH).then(|| script_text(answers, &pj, &script)).flatten();
                return match t {
                    Some(t) => self.text(&t, base, dir, answers, depth + 1, r),
                    None => Resolved::Other(p.clone(), "unresolved"),
                };
            }
        }
        Resolved::Other(p.clone(), "program")
    }

    /// A shell text (a start script, a Procfile line, a Dockerfile's shell form) read as `sh -c` that text.
    fn text(&self, t: &str, base: bool, dir: &[u8], answers: &[(Vec<u8>, Answer)], depth: usize, r: &mut Read) -> Resolved {
        self.resolve(vec!["sh".into(), "-c".into(), t.to_string()], false, base, dir, answers, depth, r)
    }

    /// The official image's FROM: one of the four spellings with a literal tag of a footed major (a digest beside
    /// the tag ignored).
    fn official(&self, from: &str) -> bool {
        let image = from.split('@').next().unwrap_or("");
        let Some((repo, tag)) = image.rsplit_once(':') else {
            return false;
        };
        if repo.contains(':') && !repo.contains('/') {
            return false;
        }
        let digits: String = tag.chars().take_while(|c| c.is_ascii_digit()).collect();
        let rest = &tag[digits.len()..];
        self.repos.iter().any(|r| r == repo)
            && !digits.is_empty()
            && (rest.is_empty() || rest.starts_with('.') || rest.starts_with('-'))
            && digits.parse::<u64>().is_ok_and(|m| self.majors.contains(&m))
    }

    /// One counted Dockerfile's start, by Docker's rule through its stages.
    fn docker(&self, t: &str, i: &Input, dir: &[u8], answers: &[(Vec<u8>, Answer)], r: &mut Read) -> Resolved {
        if let Some((w, by)) = head_unread(t, &self.syntax) {
            return Resolved::Other(w, by);
        }
        let stages = dockerfile(t);
        let Some(last) = stages.len().checked_sub(1) else {
            return Resolved::NoStart;
        };
        // the chain: the final stage, then each earlier stage it is FROM
        let mut chain = vec![last];
        loop {
            let s = &stages[*chain.last().unwrap()];
            if s.from.contains('$') {
                return Resolved::Other(s.from.clone(), "variable");
            }
            let at = *chain.last().unwrap();
            let f = s.from.to_ascii_lowercase();
            match stages[..at].iter().rposition(|x| x.name.as_deref() == Some(f.as_str())) {
                Some(p) => chain.push(p),
                None => break,
            }
        }
        if let Some((w, by)) = chain.iter().find_map(|&c| stages[c].unread.clone()) {
            return Resolved::Other(w, by);
        }
        let (mut ep, mut cmd) = (None, None);
        for &c in &chain {
            if cmd.is_none() {
                cmd = stages[c].cmd.clone();
            }
            if stages[c].entrypoint.is_some() {
                ep = stages[c].entrypoint.clone();
                break;
            }
        }
        // ENV in any stage the final one descends from, read by name
        for &c in chain.iter().rev() {
            for (n, v) in &stages[c].env {
                if n == NODE_OPTIONS {
                    r.options.push(v.clone());
                } else if self.withholds(n) {
                    // THE NAME ALONE: the word's value is never handed up
                    return Resolved::Other(n.clone(), "environment");
                } else if settings_var(n) {
                    r.vars.push(n.clone());
                }
            }
        }
        let words = |c: &Cmd| match c {
            Cmd::Exec(v) => v.clone(),
            Cmd::Shell(t) => vec!["sh".to_string(), "-c".to_string(), t.clone()],
        };
        if let Some(ep) = ep {
            let mut ws = words(&ep);
            if let (Cmd::Exec(_), Some(c)) = (&ep, &cmd) {
                ws.extend(words(c));
            }
            return self.resolve(ws, false, false, dir, answers, 0, r);
        }
        // no ENTRYPOINT in the file: the base decides
        let base = &stages[*chain.last().unwrap()].from;
        if !self.official(base) {
            return Resolved::Other(base.clone(), "base");
        }
        let node_file = i.entries.iter().any(|(p, e)| {
            p.rsplit(|&c| c == b'/').next() == Some(b"node") && matches!(e, Entry::File { mode, .. } if *mode != FileMode::Other)
        });
        if node_file {
            return Resolved::Other("node".into(), "nodeFile");
        }
        let entry_name = self.entry_path.rsplit('/').next().unwrap_or("").to_string();
        let replaced = chain.iter().any(|&c| {
            stages[c].dests.iter().any(|d| *d == self.entry_path || self.entry_folders.contains(d))
                || stages[c].runs.iter().any(|x| x.contains(entry_name.trim_end_matches(".sh")))
        });
        if replaced {
            return Resolved::Other(entry_name, "entry");
        }
        // under the base the shell form is handed to the entry script as /bin/sh, -c and the text; the shell road is
        // taken only for exactly those three words, and any other shell word is another program
        let ws = match &cmd {
            Some(Cmd::Shell(t)) => vec!["/bin/sh".to_string(), "-c".to_string(), t.clone()],
            Some(c) => words(c),
            None => vec!["node".to_string()],
        };
        if self.is_shell(&ws[0]) && !(ws.len() == 3 && ws[0] == "/bin/sh" && ws[1] == "-c") {
            return Resolved::Other(ws[0].clone(), "program");
        }
        match self.resolve(ws, false, true, dir, answers, 0, r) {
            Resolved::Node(p) if p == "node" => Resolved::Node(p),
            Resolved::Node(p) => Resolved::Other(p, "program"),
            o => o,
        }
    }

    /// EVERY SHOWN START, in the start files' path order, each with its file, place, program and whether it is Node
    /// itself, and what the start forms read in each (THE STRICTER over all of them: a preload or a NODE_OPTIONS
    /// value holding one or not read whole, first; else a flag, first).
    #[allow(dead_code)]
    pub fn starts(&self, i: &Input, answers: &[(Vec<u8>, Answer)]) -> (StartSeen, usize) {
        let (seen, below, _, _) = self.starts_all(i, answers);
        (seen, below)
    }

    /// `starts`, with the pre and post scripts' names beside the scripts the starts run and each root lock sent
    /// and not read, with its closed word.
    pub fn starts_all(&self, i: &Input, answers: &[(Vec<u8>, Answer)]) -> (StartSeen, usize, Vec<String>, Vec<(Vec<u8>, String)>) {
        let mut reads: Vec<Read> = Vec::new();
        let mut below = 0;
        let locks: Vec<(Vec<u8>, String)> = answers
            .iter()
            .filter(|(p, _)| LOCK_FILES.iter().any(|l| l.as_bytes() == p.as_slice()))
            .filter_map(|(p, a)| match a {
                Answer::Data(_) => None,
                Answer::Listed(super::listing::Reason::OverSizeBound { .. }) => Some((p.clone(), "overSizeBound".to_string())),
                _ => Some((p.clone(), "notRead".to_string())),
            })
            .collect();
        for (p, a) in answers {
            if p.split(|&c| c == b'/').any(|s| s == b"node_modules") {
                continue;
            }
            let cut = p.iter().rposition(|&c| c == b'/').map_or(0, |x| x + 1);
            let (dir, name) = (&p[..cut], &p[cut..]);
            let Some((_, place)) = self.starts.iter().find(|(n, _)| n.as_bytes() == name) else {
                continue;
            };
            // THE ROOT ALONE: a start file below the root is not shown; it is counted where it would show a start at
            // the root by the same reading (a package.json with a start script, a Procfile with a web line, a counted
            // Dockerfile; one not read whole counts)
            if cut > 0 {
                below += usize::from(shows_a_start(name, a));
                continue;
            }
            let entry = StartEntry { file: p.clone(), place: place.clone(), program: String::new(), node: false, by: String::new(), entry: None };
            let unread = String::from_utf8_lossy(name).to_string();
            let texts: Vec<Option<String>> = match a {
                Answer::Data(b) => match std::str::from_utf8(b) {
                    Err(_) => vec![None],
                    Ok(_) if name == b"package.json" => match json::parse_unique(b) {
                        Ok(Value::Obj(m)) => match json::get(&m, "scripts") {
                            Some(Value::Obj(s)) => match json::get(s, "start") {
                                Some(Value::Str(x)) => vec![Some(x.clone())],
                                Some(_) => vec![None],
                                None => vec![],
                            },
                            Some(_) => vec![None],
                            None => vec![],
                        },
                        _ => vec![None],
                    },
                    Ok(t) if name == b"Procfile" => t
                        .lines()
                        .filter_map(|l| l.split_once(':').filter(|(k, _)| k.trim() == "web").map(|(_, v)| Some(v.trim().to_string())))
                        .collect(),
                    Ok(t) => vec![Some(t.to_string())],
                },
                _ => vec![None],
            };
            for t in texts {
                let mut rr = Read {
                    entry: entry.clone(),
                    words: Vec::new(),
                    options: Vec::new(),
                    node: None,
                    script_run: place == "scriptStart",
                    vars: Vec::new(),
                    scripts: if place == "scriptStart" { vec!["start".to_string()] } else { Vec::new() },
                    yarn: false,
                };
                let res = match &t {
                    None => Resolved::Other(unread.clone(), "unread"),
                    Some(t) if place == "dockerfile" => self.docker(t, i, dir, answers, &mut rr),
                    Some(t) => self.text(t, false, dir, answers, 0, &mut rr),
                };
                let (program, node, by) = match res {
                    Resolved::NoStart => continue,
                    Resolved::Node(p) => (p, true, "node"),
                    Resolved::Other(p, by) => (p, false, by),
                };
                rr.entry.program = program;
                rr.entry.node = node;
                rr.entry.by = by.to_string();
                if !node {
                    rr.node = None;
                }
                rr.entry.entry = rr.node.as_ref().and_then(|n| n.entry.clone());
                reads.push(rr);
            }
        }
        if reads.is_empty() {
            return (StartSeen::None, below, Vec::new(), locks);
        }
        let dep = self.dependency_node(answers);
        // A RUN SPELLED yarn: the first start that runs a script by yarn is a sign of yarn, the first, at its own file
        let run_sign = reads.iter().find(|r| r.yarn).map(|r| r.entry.file.clone());
        let yarn = self.yarn_point(answers, run_sign.as_deref());
        let yarn_run = self.yarn_signs(answers, run_sign.as_deref()).is_some();
        let pkg_scripts: Vec<String> = match answers.iter().find(|(p, _)| p == b"package.json") {
            Some((_, Answer::Data(b))) => match json::parse_unique(b) {
                Ok(Value::Obj(m)) => match json::get(&m, "scripts") {
                    Some(Value::Obj(sc)) => sc.iter().map(|(k, _)| k.clone()).collect(),
                    _ => Vec::new(),
                },
                _ => Vec::new(),
            },
            _ => Vec::new(),
        };
        let mut beside: Vec<String> = Vec::new();
        for r in &reads {
            for sc in &r.scripts {
                for w in [format!("pre{sc}"), format!("post{sc}")] {
                    if pkg_scripts.contains(&w) && !beside.contains(&w) {
                        beside.push(w);
                    }
                }
            }
        }
        // the forms each start shows, in order: (file, form, class, withholds every goal)
        let mut seen: Vec<(Vec<u8>, String, String, bool)> = Vec::new();
        for r in &reads {
            let f = &r.entry.file;
            // a start by node itself: its own words before the entry, by the allow list; a word after it is an argument
            if let Some(nw) = &r.node {
                for (w, c) in &nw.seen {
                    seen.push((f.clone(), w.clone(), c.clone(), c != "flag"));
                }
                for v in &r.options {
                    self.options(f, v, &mut seen);
                }
                self.script_run_seen(r, &dep, &yarn, yarn_run, answers, &mut seen);
                continue;
            }
            for w in &r.words {
                if let Some(v) = w.strip_prefix("NODE_OPTIONS=") {
                    self.options(f, v, &mut seen);
                    continue;
                }
                if let Some((n, c)) = self.form(w) {
                    seen.push((f.clone(), n, c.clone(), c != "flag"));
                }
            }
            for v in &r.options {
                self.options(f, v, &mut seen);
            }
            self.script_run_seen(r, &dep, &yarn, yarn_run, answers, &mut seen);
        }
        let pick = seen.iter().find(|x| x.3).or_else(|| seen.first());
        let (shows, by) = match pick {
            None => ("none", None),
            Some((f, n, c, hook)) => (if *hook { "hook" } else { "flag" }, Some((f.clone(), n.clone(), c.clone()))),
        };
        (StartSeen::Shown { shows: shows.to_string(), by, starts: reads.into_iter().map(|r| r.entry).collect() }, below, beside, locks)
    }

    /// WHAT A SCRIPT-RUN START SHOWS beyond its own words: a package giving a program named node; at a
    /// sign of yarn, the first of the six points it is not shown on; then every setting of the root settings files
    /// and every settings variable, BY NAME against the list. Each withholds every goal; a direct start shows none.
    fn script_run_seen(
        &self,
        r: &Read,
        dep: &Option<(Vec<u8>, String)>,
        yarn: &Option<(Vec<u8>, &'static str)>,
        yarn_run: bool,
        answers: &[(Vec<u8>, Answer)],
        seen: &mut Vec<(Vec<u8>, String, String, bool)>,
    ) {
        if !r.script_run {
            return;
        }
        if let Some((df, dn)) = dep {
            seen.push((df.clone(), dn.clone(), "dependency_node".to_string(), true));
        }
        if let Some((yf, w)) = yarn {
            seen.push((yf.clone(), w.to_string(), "unread".to_string(), true));
        }
        if let Some((sf, n)) = self.settings_unlisted(answers, &r.vars, &r.entry.file, yarn_run) {
            seen.push((sf, n, "unread".to_string(), true));
        }
    }

    fn is_listed(&self, manager: &str, form: &str, name: &str) -> bool {
        self.listed.iter().any(|(m, f, n)| m == manager && f == form && n == name)
    }

    /// THE SETTINGS READ BY NAME: the first name of a root settings file, or of the start's settings variables, that
    /// is on no list (or the class word of a line or key that is no plain name, or the file's own name where it is
    /// not read as data), with the file it stands in. A value is never read.
    fn settings_unlisted(&self, answers: &[(Vec<u8>, Answer)], vars: &[String], start_file: &[u8], yarn_run: bool) -> Option<(Vec<u8>, String)> {
        let at = |n: &str| answers.iter().find(|(p, _)| p.as_slice() == n.as_bytes()).map(|(_, a)| a);
        for (file, manager, form) in [(".npmrc", "npm", "npmrc"), (".yarnrc", "yarn1", "yarnrc")] {
            let Some(a) = at(file) else { continue };
            let Some(t) = data_text(a) else {
                return Some((file.as_bytes().to_vec(), file.to_string()));
            };
            for name in ini_names(t) {
                let bad = match name.as_deref().map(|n| (n, name_class(n))) {
                    None => Some(CLASS_WORDS[0].to_string()),
                    Some((_, Some(w))) => Some(w.to_string()),
                    Some((n, None)) if self.is_listed(manager, form, n) => None,
                    Some((n, None)) => Some(n.to_string()),
                };
                if let Some(b) = bad {
                    return Some((file.as_bytes().to_vec(), b));
                }
            }
        }
        if let Some(a) = at("pnpm-workspace.yaml") {
            let file = b"pnpm-workspace.yaml".to_vec();
            let Some(keys) = data_text(a).and_then(workspace_keys) else {
                return Some((file, "pnpm-workspace.yaml".to_string()));
            };
            for k in keys {
                if !self.is_listed("pnpm", "workspace", &k) {
                    return Some((file, k));
                }
            }
        }
        if let Some(Answer::Data(b)) = at("package.json") {
            if let Ok(Value::Obj(m)) = json::parse_unique(b) {
                match json::get(&m, "pnpm") {
                    None => {}
                    Some(Value::Obj(pm)) => {
                        for (k, _) in pm {
                            let bad = match name_class(k) {
                                Some(w) => Some(w.to_string()),
                                None if self.is_listed("pnpm", "member", k) => None,
                                None => Some(k.clone()),
                            };
                            if let Some(b) = bad {
                                return Some((b"package.json".to_vec(), b));
                            }
                        }
                    }
                    Some(_) => return Some((b"package.json".to_vec(), "pnpm".to_string())),
                }
            }
        }
        for v in vars {
            let lower = v.to_ascii_lowercase();
            let ok = if let Some(rest) = lower.strip_prefix("npm_config_") {
                self.is_listed("npm", "variable", rest)
            } else if let Some(rest) = lower.strip_prefix("pnpm_config_") {
                self.is_listed("pnpm", "variable", rest)
            } else {
                // a yarn-prefixed variable: no prefix of Yarn 1's own is footed, so beside a yarn run it is on no list
                !yarn_run
            };
            if !ok {
                let n = match name_class(v) {
                    Some(w) => w.to_string(),
                    None => v.clone(),
                };
                return Some((start_file.to_vec(), n));
            }
        }
        None
    }

    /// The tree's first sign of yarn: a start's script run spelled `yarn` (`run_sign`, the start's own file), first;
    /// then MANAGER-SETTINGS's signs, in order: the file that shows it.
    fn yarn_signs(&self, answers: &[(Vec<u8>, Answer)], run_sign: Option<&[u8]>) -> Option<Vec<u8>> {
        if let Some(f) = run_sign {
            return Some(f.to_vec());
        }
        for sgn in YARN_SIGNS {
            if sgn == "packageManager" {
                if package_manager(answers).is_some_and(|pm| pm == "yarn" || pm.starts_with("yarn@")) {
                    return Some(b"package.json".to_vec());
                }
            } else if answers.iter().any(|(p, _)| p.as_slice() == sgn.as_bytes()) {
                return Some(sgn.as_bytes().to_vec());
            }
        }
        None
    }

    /// YARN: where the tree shows a sign of yarn, the first of the six points the run is not shown on, by its
    /// closed word, with the file that shows it; none where there is no sign or every point is shown.
    fn yarn_point(&self, answers: &[(Vec<u8>, Answer)], run_sign: Option<&[u8]>) -> Option<(Vec<u8>, &'static str)> {
        let first = self.yarn_signs(answers, run_sign)?;
        let at = |n: &str| answers.iter().find(|(p, _)| p.as_slice() == n.as_bytes()).map(|(_, a)| a);
        // 1: the lock is yarn's v1
        let v1 = at("yarn.lock").and_then(data_text).is_some_and(|t| t.lines().any(|l| l.trim() == "# yarn lockfile v1"));
        if !v1 {
            let f = if at("yarn.lock").is_some() { b"yarn.lock".to_vec() } else { first };
            return Some((f, YARN_POINTS[0]));
        }
        // 2: no .yarnrc.yml
        if at(".yarnrc.yml").is_some() {
            return Some((b".yarnrc.yml".to_vec(), YARN_POINTS[1]));
        }
        // 3: no Plug'n'Play file
        if let Some(f) = PNP_FILES.iter().find(|f| at(f).is_some()) {
            return Some((f.as_bytes().to_vec(), YARN_POINTS[2]));
        }
        let pkg = match at("package.json") {
            None => None,
            Some(Answer::Data(b)) => match json::parse_unique(b) {
                Ok(Value::Obj(m)) => Some(Some(m)),
                _ => Some(None),
            },
            Some(_) => Some(None),
        };
        // 4: packageManager absent or naming yarn at major 1 (a package.json not read shows neither)
        let pm_ok = match &pkg {
            None => true,
            Some(None) => false,
            Some(Some(m)) => match json::get(m, "packageManager") {
                None => true,
                Some(Value::Str(x)) => x.starts_with("yarn@1."),
                Some(_) => false,
            },
        };
        if !pm_ok {
            return Some((b"package.json".to_vec(), YARN_POINTS[3]));
        }
        // 5: no yarn-path in .yarnrc (a .yarnrc not read as text shows nothing)
        if let Some(a) = at(".yarnrc") {
            let hands_on = match data_text(a) {
                None => true,
                Some(t) => t.lines().any(|l| {
                    let l = l.trim_start().trim_start_matches('"');
                    l.starts_with("yarn-path")
                }),
            };
            if hands_on {
                return Some((b".yarnrc".to_vec(), YARN_POINTS[4]));
            }
        }
        // 6: no Plug'n'Play opt-in (installConfig holding pnp)
        if let Some(Some(m)) = &pkg {
            let opt_in = match json::get(m, "installConfig") {
                None => false,
                Some(Value::Obj(ic)) => json::get(ic, "pnp").is_some(),
                Some(_) => true,
            };
            if opt_in {
                return Some((b"package.json".to_vec(), YARN_POINTS[5]));
            }
        }
        None
    }

    /// A PACKAGE GIVING A PROGRAM NAMED node, for a script-run start: the file that names it and the package's name.
    /// The root package.json's four tables first (a key node, or a value beginning the alias prefix); then a lock at
    /// the root read as data, by its form: npm's lockfileVersion 3 (an entry of packages whose bin holds node), yarn's
    /// lockfile v1 (an entry header naming node, or holding @npm:node@), pnpm's (a key of packages whose package is
    /// node; hasBin is not read). A lock of another form, or none, the tables alone.
    fn dependency_node(&self, answers: &[(Vec<u8>, Answer)]) -> Option<(Vec<u8>, String)> {
        let data = |n: &[u8]| answers.iter().find(|(p, _)| p == n).and_then(|(_, a)| match a {
            Answer::Data(b) => Some(b.as_slice()),
            _ => None,
        });
        if let Some(Ok(Value::Obj(m))) = data(b"package.json").map(json::parse_unique) {
            for t in DEP_TABLES {
                if let Some(Value::Obj(d)) = json::get(&m, t) {
                    if d.iter().any(|(k, v)| k == "node" || v.as_str().is_some_and(|x| x.starts_with(self.dep_alias.as_str()))) {
                        return Some((b"package.json".to_vec(), "node".into()));
                    }
                }
            }
        }
        if let Some(Ok(Value::Obj(m))) = data(b"package-lock.json").map(json::parse_unique) {
            // the packages table of version 3, and of version 2 exactly as of 3 (never the older dependencies table)
            if matches!(json::get(&m, "lockfileVersion"), Some(Value::Int(v)) if v == "3" || v == "2") {
                if let Some(Value::Obj(ps)) = json::get(&m, "packages") {
                    for (k, e) in ps {
                        if matches!(e.get("bin"), Some(Value::Obj(b)) if b.iter().any(|(n, _)| n == "node")) {
                            let n = e.get("name").and_then(Value::as_str).map(str::to_string);
                            let n = n.unwrap_or_else(|| k.rsplit("node_modules/").next().unwrap_or(k).to_string());
                            return Some((b"package-lock.json".to_vec(), n));
                        }
                    }
                }
            }
        }
        let name_of = |sel: &str| -> String {
            let at = if let Some(r) = sel.strip_prefix('@') { r.find('@').map(|x| x + 1) } else { sel.find('@') };
            at.map_or(sel, |x| &sel[..x]).to_string()
        };
        if let Some(Ok(t)) = data(b"yarn.lock").map(std::str::from_utf8) {
            if t.lines().any(|l| l.trim() == "# yarn lockfile v1") {
                for l in t.lines() {
                    if l.starts_with([' ', '\t', '#']) || !l.trim_end().ends_with(':') {
                        continue;
                    }
                    let h = l.trim_end().trim_end_matches(':');
                    for sel in h.split(',').map(|x| x.trim().trim_matches('"')) {
                        if sel.contains("@npm:node@") || name_of(sel) == "node" {
                            return Some((b"yarn.lock".to_vec(), "node".into()));
                        }
                    }
                }
            }
        }
        if let Some(Ok(t)) = data(b"pnpm-lock.yaml").map(std::str::from_utf8) {
            if t.lines().find(|l| !l.trim().is_empty()).is_some_and(|l| l.starts_with("lockfileVersion:")) {
                let mut inside = false;
                for l in t.lines() {
                    if !l.starts_with(' ') && !l.trim().is_empty() {
                        inside = l.trim_end() == "packages:";
                        continue;
                    }
                    if inside && l.starts_with("  ") && !l.starts_with("   ") && l.trim_end().ends_with(':') {
                        let k = l.trim().trim_end_matches(':').trim_matches(|c| c == '\'' || c == '"');
                        let k = k.strip_prefix('/').unwrap_or(k);
                        if name_of(k) == "node" || k.split('/').next() == Some("node") && !k.starts_with('@') && !k.contains('@') {
                            return Some((b"pnpm-lock.yaml".to_vec(), "node".into()));
                        }
                    }
                }
            }
        }
        None
    }

    /// A word that is a start form: the form's name itself, or the name, an equals sign and more.
    fn form(&self, w: &str) -> Option<(String, String)> {
        let w = w.trim_matches(|c| matches!(c, '[' | ']' | ',' | '"' | '\''));
        self.forms
            .iter()
            .find(|(n, _)| w == n || w.strip_prefix(n.as_str()).is_some_and(|r| r.starts_with('=')))
            .cloned()
    }

    /// A NODE_OPTIONS value: not plain words, every goal withheld; else each word by the allow list: a form, by its
    /// class; an option on `passes`, nothing; any other word (an option on no list, or a word no option takes as its
    /// value), every goal withheld, class unread, the word as written its form.
    fn options(&self, f: &[u8], v: &str, seen: &mut Vec<(Vec<u8>, String, String, bool)>) {
        let by = |hook: bool| (f.to_vec(), NODE_OPTIONS.to_string(), "environment".to_string(), hook);
        if v.is_empty() {
            return;
        }
        let Some(ws) = shell_words(v) else {
            seen.push(by(true));
            return;
        };
        let mut k = 0;
        while k < ws.len() {
            match self.option(&ws[k]) {
                Some((class, takes_next)) => {
                    if let Some(c) = class {
                        seen.push(by(c != "flag"));
                    }
                    k += if takes_next { 2 } else { 1 };
                }
                None => {
                    seen.push((f.to_vec(), ws[k].clone(), "unread".to_string(), true));
                    return;
                }
            }
        }
    }

    /// One word of node's by the allow list: where it is a form or an option on `passes` by its arity, its class
    /// (none for a passing option) and whether the next word is its value; else none.
    fn option(&self, w: &str) -> Option<(Option<String>, bool)> {
        self.opts.iter().find_map(|(n, a, c)| {
            let joined = w.strip_prefix(n.as_str()).is_some_and(|r| r.starts_with('='));
            match a.as_str() {
                "none" if w == n => Some((c.clone(), false)),
                "joined" if joined => Some((c.clone(), false)),
                "next" if joined => Some((c.clone(), false)),
                "next" if w == n => Some((c.clone(), true)),
                _ => None,
            }
        })
    }

    /// THE ENTRY (A2, A3): node's words after the program word, read by the arities. A word beginning with `-` that
    /// is a form is shown by its class, one on `passes` shows nothing, any other withholds every goal (class
    /// unread, the word as written); the entry is the first word no option claims (after `--`, the next word); no
    /// entry word withholds every goal (class unread, the program word as written).
    fn node_words(&self, program: &str, ws: &[String]) -> NodeWords {
        let mut seen = Vec::new();
        let mut k = 0;
        while k < ws.len() {
            let w = &ws[k];
            if w == "--" {
                k += 1;
                break;
            }
            if !w.starts_with('-') {
                break;
            }
            match self.option(w) {
                Some((class, takes_next)) => {
                    if let Some(c) = class {
                        seen.push((w.split('=').next().unwrap_or(w).to_string(), c));
                    }
                    k += if takes_next { 2 } else { 1 };
                }
                None => {
                    seen.push((w.clone(), "unread".to_string()));
                    return NodeWords { entry: None, seen };
                }
            }
        }
        match ws.get(k) {
            Some(e) => NodeWords { entry: Some(e.clone()), seen },
            None => {
                seen.push((program.to_string(), "unread".to_string()));
                NodeWords { entry: None, seen }
            }
        }
    }
}

fn short(p: &str) -> String {
    p.rsplit('/').next().unwrap_or(p).to_string()
}

/// The text of the named script of the package.json at `pj`, where it is read as data.
fn script_text(answers: &[(Vec<u8>, Answer)], pj: &[u8], script: &str) -> Option<String> {
    let (_, Answer::Data(b)) = answers.iter().find(|(p, _)| p == pj)? else {
        return None;
    };
    let Ok(Value::Obj(m)) = json::parse_unique(b) else {
        return None;
    };
    let Some(Value::Obj(s)) = json::get(&m, "scripts") else {
        return None;
    };
    json::get(s, script)?.as_str().map(str::to_string)
}

/// A data answer's text, where it is UTF-8.
fn data_text(a: &Answer) -> Option<&str> {
    match a {
        Answer::Data(b) => std::str::from_utf8(b).ok(),
        _ => None,
    }
}

/// A variable that is a manager's setting by its prefix (MANAGER-SETTINGS's variables), compared without case.
fn settings_var(n: &str) -> bool {
    let l = n.to_ascii_lowercase();
    VAR_PREFIXES.iter().any(|p| l.starts_with(&p.to_ascii_lowercase()))
}

/// The root package.json's packageManager, where it is read as a text.
fn package_manager(answers: &[(Vec<u8>, Answer)]) -> Option<String> {
    let (_, Answer::Data(b)) = answers.iter().find(|(p, _)| p == b"package.json")? else {
        return None;
    };
    let Ok(Value::Obj(m)) = json::parse_unique(b) else {
        return None;
    };
    json::get(&m, "packageManager").and_then(Value::as_str).map(str::to_string)
}

/// A name that is not of a setting's plain form, by its class word: one beginning `//` or `@` (a host or a scope)
/// `registry key`, any other `other key`; a plain name, none.
pub fn name_class(n: &str) -> Option<&'static str> {
    if n.starts_with("//") || n.starts_with('@') {
        return Some(CLASS_WORDS[1]);
    }
    let plain = !n.is_empty() && n.chars().all(|c| c.is_ascii_alphanumeric() || matches!(c, '-' | '_' | '.'));
    (!plain).then_some(CLASS_WORDS[2])
}

/// THE .npmrc AND .yarnrc LINE FORM: each line blank, a comment (`#` or `;`), or holding `=`, its NAME the text
/// before the first `=`, trimmed; a line with no `=` is none (handed up as the class word `bare line`). The value
/// is never taken.
pub fn ini_names(t: &str) -> Vec<Option<String>> {
    let mut out = Vec::new();
    for l in t.lines() {
        let l = l.trim();
        if l.is_empty() || l.starts_with('#') || l.starts_with(';') {
            continue;
        }
        match l.split_once('=') {
            Some((n, _)) => out.push(Some(n.trim().to_string())),
            None => out.push(None),
        }
    }
    out
}

/// THE pnpm-workspace.yaml STRICT LINE FORM: top-level `key:` lines (a plain key), comments, blank lines and
/// indented lines under a key; a tab, a line before any key that is indented, a flow mapping or other text at the
/// top, an anchor, an alias or a tag at a value's head, a directive or a document marker: none (the file unread).
/// The keys in order; a value is never taken.
pub fn workspace_keys(t: &str) -> Option<Vec<String>> {
    let mut keys = Vec::new();
    let head_bad = |v: &str| {
        let v = v.trim_start();
        let v = v.trim_start_matches("- ").trim_start();
        v.starts_with('&') || v.starts_with('*') || v.starts_with('!') || v.starts_with("<<")
    };
    for l in t.split('\n') {
        if l.contains('\t') || l.contains('\r') {
            return None;
        }
        let tr = l.trim();
        if tr.is_empty() || tr.starts_with('#') {
            continue;
        }
        if l.starts_with(' ') {
            if keys.is_empty() {
                return None;
            }
            let after = match tr.split_once(':') {
                Some((_, v)) => v,
                None => tr,
            };
            if head_bad(tr) || head_bad(after) {
                return None;
            }
            continue;
        }
        let (k, rest) = l.split_once(':')?;
        if name_class(k).is_some() || !(rest.is_empty() || rest.starts_with(' ')) || head_bad(rest) {
            return None;
        }
        keys.push(k.to_string());
    }
    Some(keys)
}

/// A start file below the root that would show a start at the root by the same reading: a package.json with a
/// start script, a Procfile with a web line, a counted Dockerfile; one not read whole counts.
fn shows_a_start(name: &[u8], a: &Answer) -> bool {
    let Answer::Data(b) = a else {
        return true;
    };
    let Ok(t) = std::str::from_utf8(b) else {
        return true;
    };
    match name {
        b"package.json" => match json::parse_unique(b) {
            Ok(Value::Obj(m)) => match json::get(&m, "scripts") {
                None => false,
                Some(Value::Obj(sc)) => json::get(sc, "start").is_some(),
                Some(_) => true,
            },
            _ => true,
        },
        b"Procfile" => t.lines().any(|l| l.split_once(':').is_some_and(|(k, _)| k.trim() == "web")),
        _ => true,
    }
}

/// MANAGER-SETTINGS read whole: its closed lists held to this reader's, and the list of every listed setting as
/// (manager, form, spelling).
fn settings_list(b: &[u8]) -> Result<Vec<(String, String, String)>, String> {
    let f = "MANAGER-SETTINGS.json";
    let bad = |w: &str| format!("the data file {f} is not of its form ({w})");
    let v = parse(b, f)?;
    let m = obj(&v, "MANAGER-SETTINGS", f)?;
    json::get(m, "about").and_then(Value::as_str).ok_or_else(|| bad("about"))?;
    let names = |xs: &[Value], k: &str| -> Option<Vec<String>> { xs.iter().map(|x| x.get(k).and_then(Value::as_str).map(str::to_string)).collect() };
    let places: Vec<(String, String)> = arr(m, "places", f)?
        .iter()
        .map(|x| Some((x.get("name")?.as_str()?.to_string(), x.get("form")?.as_str()?.to_string())))
        .collect::<Option<_>>()
        .ok_or_else(|| bad("places"))?;
    if places.iter().map(|(a, b)| (a.as_str(), b.as_str())).collect::<Vec<_>>() != PLACES {
        return Err(bad("its places are not the reader's"));
    }
    if names(arr(m, "variables", f)?, "prefix").as_deref().map(|v| v.iter().map(String::as_str).collect::<Vec<_>>()) != Some(VAR_PREFIXES.to_vec()) {
        return Err(bad("its variables are not the reader's"));
    }
    let Some(Value::Obj(y)) = json::get(m, "yarn") else {
        return Err(bad("yarn"));
    };
    let ys = |k: &str, w: &str| -> Option<Vec<String>> {
        match json::get(y, k) {
            Some(Value::Arr(xs)) => names(xs, w),
            _ => None,
        }
    };
    if ys("signs", "name").as_deref().map(|v| v.iter().map(String::as_str).collect::<Vec<_>>()) != Some(YARN_SIGNS.to_vec())
        || ys("points", "word").as_deref().map(|v| v.iter().map(String::as_str).collect::<Vec<_>>()) != Some(YARN_POINTS.to_vec())
    {
        return Err(bad("its yarn signs or points are not the reader's"));
    }
    let cw: Option<Vec<&str>> = match json::get(m, "class_words") {
        Some(Value::Arr(xs)) => xs.iter().map(Value::as_str).collect(),
        _ => None,
    };
    if cw.as_deref() != Some(&CLASS_WORDS[..]) {
        return Err(bad("class_words"));
    }
    let not: Vec<String> = names(arr(m, "not_listed", f)?, "name").ok_or_else(|| bad("not_listed"))?;
    let mut out = Vec::new();
    for x in arr(m, "settings", f)? {
        text(x, "why", f)?;
        let manager = text(x, "manager", f)?;
        if !matches!(x.get("footing"), Some(Value::Arr(fs)) if !fs.is_empty()) {
            return Err(bad("a listed setting with no footing"));
        }
        let Some(Value::Obj(fm)) = x.get("forms") else {
            return Err(bad("forms"));
        };
        for (form, sp) in fm {
            let sp = sp.as_str().ok_or_else(|| bad("forms"))?;
            if !matches!(form.as_str(), "npmrc" | "yarnrc" | "workspace" | "member" | "variable") || name_class(sp).is_some() {
                return Err(bad("forms"));
            }
            if not.iter().any(|n| n == sp) {
                return Err(bad("a setting both listed and named off the list"));
            }
            out.push((manager.to_string(), form.clone(), sp.to_string()));
        }
    }
    Ok(out)
}
