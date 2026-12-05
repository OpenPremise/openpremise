//! The start finder's unit tests: the Dockerfile reader, the shell grammar and the finder over planted trees. Every
//! expected value was written by hand from the start rule (Docker's own rule through the stages; the shell's one
//! form; the base image's four spellings and footed majors; the environment words) before the module's code.

use super::listing::{self, Answer, StartEntry, StartSeen};
use super::load::{Bounds, Entry, FileMode, Input, Records};
use super::start::{dockerfile, shell_words, Cmd, StartData};
use std::path::PathBuf;

fn folder() -> PathBuf {
    std::env::current_dir().unwrap().parent().unwrap().join("ci/spec/kernel_js_read/BASES/js-computed-pinned/pinned")
}

fn data() -> StartData {
    let r = |n: &str| std::fs::read(folder().join(n)).unwrap();
    StartData::from_bytes(
        &r("STARTS.json"),
        &r("NODE-ITSELF.json"),
        &r("SHELL.json"),
        &r("BASE-IMAGES.json"),
        &r("ENV-NAMES.json"),
        &r("START-FORMS.json"),
        &r("MANAGER-SETTINGS.json"),
    )
    .unwrap()
}

fn ex(ws: &[&str]) -> Option<Cmd> {
    Some(Cmd::Exec(ws.iter().map(|w| w.to_string()).collect()))
}

fn sh(t: &str) -> Option<Cmd> {
    Some(Cmd::Shell(t.to_string()))
}

// ---- the Dockerfile reader ----

#[test]
fn d01_exec_and_shell_forms() {
    let s = dockerfile("FROM node:20\nCMD [\"node\", \"a.js\"]\nENTRYPOINT node b.js\n");
    assert_eq!(s.len(), 1);
    assert_eq!(s[0].from, "node:20");
    assert_eq!(s[0].cmd, ex(&["node", "a.js"]));
    assert_eq!(s[0].entrypoint, sh("node b.js"));
    // a text that is not a JSON array of strings is the shell form, as Docker reads it
    let s = dockerfile("FROM node:20\nCMD [node, a.js]\n");
    assert_eq!(s[0].cmd, sh("[node, a.js]"));
    // the last CMD of a stage stands
    let s = dockerfile("FROM node:20\nCMD [\"node\", \"a.js\"]\nCMD [\"node\", \"b.js\"]\n");
    assert_eq!(s[0].cmd, ex(&["node", "b.js"]));
}

#[test]
fn d02_stages_comments_and_continued_lines() {
    let s = dockerfile("# a comment\nARG V=20\nFROM node:${V} AS build\nRUN npm ci \\\n  && npm run build\nfrom build as run\ncmd [\"node\", \\\n \"a.js\"]\n");
    assert_eq!(s.len(), 2);
    assert_eq!(s[0].from, "node:${V}");
    assert_eq!(s[0].name.as_deref(), Some("build"));
    assert_eq!(s[0].runs, vec!["npm ci    && npm run build".to_string()]);
    assert_eq!(s[1].from, "build");
    assert_eq!(s[1].name.as_deref(), Some("run"));
    assert_eq!(s[1].cmd, ex(&["node", "a.js"]));
    // a FROM with a platform flag
    let s = dockerfile("FROM --platform=linux/amd64 node:22\n");
    assert_eq!(s[0].from, "node:22");
    // lines before the first FROM belong to no stage
    let s = dockerfile("CMD [\"node\", \"a.js\"]\n");
    assert!(s.is_empty());
}

#[test]
fn d03_env_both_forms_and_arg() {
    let s = dockerfile("FROM node:20\nARG PORT=3000\nENV A=1 B=2\nENV C 3 4\n");
    assert_eq!(
        s[0].env,
        vec![("A".to_string(), "1".to_string()), ("B".to_string(), "2".to_string()), ("C".to_string(), "3 4".to_string())]
    );
}

#[test]
fn d04_copy_destinations() {
    let lines = [
        "FROM node:20",
        "COPY --chown=1:1 a b /usr/local/bin/",
        "COPY . .",
        "WORKDIR /app",
        "COPY . .",
        "ADD [\"x\", \"/x/\"]",
        "WORKDIR sub",
        "COPY y ./z/",
        "COPY --from=build /out /",
    ];
    let s = dockerfile(&(lines.join("\n") + "\n"));
    assert_eq!(s[0].dests, vec!["/usr/local/bin", "/", "/app", "/x", "/app/sub/z", "/"]);
}

#[test]
fn d05_run_texts() {
    let s = dockerfile("FROM node:20\nRUN chmod +x /usr/local/bin/docker-entrypoint.sh\nRUN [\"sh\", \"-c\", \"echo\"]\n");
    assert_eq!(s[0].runs, vec!["chmod +x /usr/local/bin/docker-entrypoint.sh".to_string(), "[\"sh\", \"-c\", \"echo\"]".to_string()]);
}

// ---- the shell grammar ----

#[test]
fn g01_the_shell_grammar() {
    let w = |t: &str| shell_words(t).map(|v| v.join("|"));
    assert_eq!(w("node a.js"), Some("node|a.js".into()));
    assert_eq!(w("exec node a.js"), Some("node|a.js".into()));
    assert_eq!(w("node --require=./h.js a.js"), Some("node|--require=./h.js|a.js".into()));
    assert_eq!(w("NODE_ENV=production node a.js"), Some("NODE_ENV=production|node|a.js".into()));
    assert_eq!(w("node user@host:a,b+c"), Some("node|user@host:a,b+c".into()));
    for t in ["", "exec", "node  a.js", " node a.js", "node a.js ", "node\ta.js", "node $X", "a && b", "a; b", "node 'a'",
              "node \"a\"", "a | b", "node a.js > log", "node a*.js", "node a?.js", "node ~a.js", "node a.js &", "node (a)"] {
        assert_eq!(w(t), None, "{t:?}");
    }
}

// ---- the finder ----

fn bounds() -> Bounds {
    Bounds { path_bytes: 64, file_bytes: 1024, tree_depth: 64, json_depth: 64, file_count: 64, total_bytes: 1 << 20 }
}

fn file(p: &str, b: &[u8]) -> (Vec<u8>, Entry) {
    (p.as_bytes().to_vec(), Entry::File { mode: FileMode::Regular, bytes: b.to_vec(), records: Records::Zero })
}

fn found(entries: Vec<(Vec<u8>, Entry)>) -> StartSeen {
    found_below(entries).0
}

/// The start read and the count of start files below the root passed over.
fn found_below(entries: Vec<(Vec<u8>, Entry)>) -> (StartSeen, usize) {
    let mut entries = entries;
    entries.sort_by(|a, b| a.0.cmp(&b.0));
    let i = Input { entries, bounds: bounds() };
    let answers: Vec<(Vec<u8>, Answer)> = match listing::reading(&|_: &Input, _: &[u8]| None, &i) {
        listing::Reading::Paths(p) => p,
        listing::Reading::Stop(_) => panic!("a stop"),
    };
    data().starts(&i, &answers)
}

/// A shown start; a start by node itself hands up its entry word, `a.js` in every test that does not say otherwise.
fn e(file: &str, place: &str, program: &str, node: bool, by: &str) -> StartEntry {
    let entry = node.then(|| "a.js".to_string());
    StartEntry { file: file.as_bytes().to_vec(), place: place.into(), program: program.into(), node, by: by.into(), entry }
}

/// A start by node itself with the entry word given (none: no entry word stands).
fn en(file: &str, place: &str, entry: Option<&str>) -> StartEntry {
    StartEntry { entry: entry.map(str::to_string), ..e(file, place, "node", true, "node") }
}

fn shown(shows: &str, by: Option<(&str, &str, &str)>, starts: Vec<StartEntry>) -> StartSeen {
    StartSeen::Shown {
        shows: shows.into(),
        by: by.map(|(f, n, c)| (f.as_bytes().to_vec(), n.to_string(), c.to_string())),
        starts,
    }
}

const DF: &str = "dockerfile";

#[test]
fn s01_none_and_the_closed_list() {
    assert_eq!(found(vec![file("a.js", b"x;\n")]), StartSeen::None);
    // a script of another name, a Procfile line of another type, a Dockerfile of another name: no start
    assert_eq!(found(vec![file("package.json", b"{\"scripts\": {\"test\": \"node -r x a.js\"}}\n")]), StartSeen::None);
    assert_eq!(found(vec![file("Procfile", b"worker: node -r x a.js\n")]), StartSeen::None);
    assert_eq!(found(vec![file("Dockerfile.dev", b"FROM node:20\nCMD node -r x a.js\n")]), StartSeen::None);
    // a Dockerfile RUN line is no start; a Dockerfile with no CMD under the base is the base's own CMD, node with no
    // entry word: every goal withheld (A3), class unread, the program word its form
    assert_eq!(
        found(vec![file("Dockerfile", b"FROM node:20\nRUN node -r x build.js\n")]),
        shown("hook", Some(("Dockerfile", "node", "unread")), vec![en("Dockerfile", DF, None)])
    );
    // NODE_ENV alone: no start
    assert_eq!(found(vec![file("package.json", b"{\"scripts\": {\"start\": \"NODE_ENV=production\"}}\n")]), StartSeen::None);
}

#[test]
fn s02_forms_and_the_stricter() {
    assert_eq!(
        found(vec![file("Dockerfile", b"FROM node:24.11.1\nCMD [\"node\", \"--no-experimental-detect-module\", \"a.js\"]\n")]),
        shown("flag", Some(("Dockerfile", "--no-experimental-detect-module", "flag")), vec![e("Dockerfile", DF, "node", true, "node")])
    );
    assert_eq!(
        found(vec![file("Procfile", b"web: NODE_OPTIONS=--import=./hook.mjs node a.js\n")]),
        shown("hook", Some(("Procfile", "NODE_OPTIONS", "environment")), vec![e("Procfile", "procfileWeb", "node", true, "node")])
    );
    // RESTATED BACK (the engine's old-space size footed one by one on passes, joined): NODE_OPTIONS holding it is
    // decided; holding only an option on passes; holding a flag; a value not read whole
    assert_eq!(
        found(vec![file("Dockerfile", b"FROM node:20\nENV NODE_OPTIONS=--max-old-space-size=4096\nCMD [\"node\", \"a.js\"]\n")]),
        shown("none", None, vec![e("Dockerfile", DF, "node", true, "node")])
    );
    assert_eq!(
        found(vec![file("Dockerfile", b"FROM node:20\nENV NODE_OPTIONS=--title=app\nCMD [\"node\", \"a.js\"]\n")]),
        shown("none", None, vec![e("Dockerfile", DF, "node", true, "node")])
    );
    assert_eq!(
        found(vec![file("Dockerfile", b"FROM node:20\nENV NODE_OPTIONS=--no-experimental-detect-module\nCMD [\"node\", \"a.js\"]\n")]),
        shown("flag", Some(("Dockerfile", "NODE_OPTIONS", "environment")), vec![e("Dockerfile", DF, "node", true, "node")])
    );
    assert_eq!(
        found(vec![file("Dockerfile", b"FROM node:20\nENV NODE_OPTIONS=\"$X\"\nCMD [\"node\", \"a.js\"]\n")]),
        shown("hook", Some(("Dockerfile", "NODE_OPTIONS", "environment")), vec![e("Dockerfile", DF, "node", true, "node")])
    );
    // THE STRICTER: a preload in a later start file wins over an earlier flag
    assert_eq!(
        found(vec![
            file("Dockerfile", b"FROM node:20\nCMD node --no-experimental-detect-module a.js\n"),
            file("Procfile", b"web: node --import=./h.mjs a.js\n"),
        ]),
        shown(
            "hook",
            Some(("Procfile", "--import", "preload")),
            vec![e("Dockerfile", DF, "node", true, "node"), e("Procfile", "procfileWeb", "node", true, "node")]
        )
    );
}

#[test]
fn s03_dockerfile_by_docker_rule() {
    let one = |t: &str| found(vec![file("Dockerfile", t.as_bytes())]);
    let other = |p: &str, by: &str| shown("none", None, vec![e("Dockerfile", DF, p, false, by)]);
    let node = shown("none", None, vec![e("Dockerfile", DF, "node", true, "node")]);
    assert_eq!(one("FROM node:20\nCMD [\"node\", \"a.js\"]\n"), node);
    assert_eq!(one("FROM docker.io/library/node:22.3.0-alpine@sha256:abc\nCMD [\"node\", \"a.js\"]\n"), node);
    assert_eq!(one("FROM node\nCMD [\"node\", \"a.js\"]\n"), other("node", "base"));
    assert_eq!(one("FROM node:latest\nCMD [\"node\", \"a.js\"]\n"), other("node:latest", "base"));
    assert_eq!(one("FROM node:14\nCMD [\"node\", \"a.js\"]\n"), other("node:14", "base"));
    assert_eq!(one("FROM ghcr.io/x/node:20\nCMD [\"node\", \"a.js\"]\n"), other("ghcr.io/x/node:20", "base"));
    assert_eq!(one("FROM node:$V\nCMD [\"node\", \"a.js\"]\n"), other("node:$V", "variable"));
    assert_eq!(one("FROM node:20\nCMD [\"npm\", \"start\"]\n"), other("npm", "program"));
    assert_eq!(one("FROM node:20\nCMD npm start\n"), other("npm", "program"));
    // an ENTRYPOINT in the file is the program; the base is not asked
    assert_eq!(one("FROM mybase\nENTRYPOINT [\"node\"]\nCMD [\"a.js\"]\n"), node);
    assert_eq!(one("FROM node:20\nENTRYPOINT [\"tini\", \"--\"]\nCMD [\"node\", \"a.js\"]\n"), other("tini", "program"));
    // up the FROM chain within the file
    assert_eq!(one("FROM node:20 AS b\nENTRYPOINT [\"./run.sh\"]\nFROM b\nCMD [\"node\", \"a.js\"]\n"), other("./run.sh", "program"));
    assert_eq!(one("FROM node:20 AS b\nCMD [\"node\", \"a.js\"]\nFROM b\n"), node);
    assert_eq!(one("FROM node:19 AS b\nFROM b\nCMD [\"node\", \"a.js\"]\n"), other("node:19", "base"));
    // the entry script replaced, in any stage the final one descends from; not in a stage it does not
    assert_eq!(one("FROM node:20\nCOPY e.sh /usr/local/bin/docker-entrypoint.sh\nCMD [\"node\", \"a.js\"]\n"), other("docker-entrypoint.sh", "entry"));
    assert_eq!(one("FROM node:20\nCOPY x /usr/local\nCMD [\"node\", \"a.js\"]\n"), other("docker-entrypoint.sh", "entry"));
    assert_eq!(one("FROM node:20 AS b\nRUN sed -i x docker-entrypoint.sh\nFROM b\nCMD [\"node\", \"a.js\"]\n"), other("docker-entrypoint.sh", "entry"));
    assert_eq!(one("FROM node:20 AS b\nCOPY x /\nFROM node:20\nCMD [\"node\", \"a.js\"]\n"), node);
    // a file named node anywhere
    assert_eq!(
        found(vec![file("Dockerfile", b"FROM node:20\nCMD [\"node\", \"a.js\"]\n"), file("x/node", b"x\n")]),
        other("node", "nodeFile")
    );
    // a Dockerfile not UTF-8: unread
    assert_eq!(one_bytes(b"FROM node:20\nCMD [\"\xff\"]\n"), other("Dockerfile", "unread"));
}

fn one_bytes(b: &[u8]) -> StartSeen {
    found(vec![file("Dockerfile", b)])
}

#[test]
fn s04_shell_runs_and_environment() {
    let pj = |s: &str| found(vec![file("package.json", format!("{{\"scripts\": {{\"start\": \"{s}\"}}}}\n").as_bytes())]);
    let p = |prog: &str, node: bool, by: &str| shown("none", None, vec![e("package.json", "scriptStart", prog, node, by)]);
    assert_eq!(pj("node a.js"), p("node", true, "node"));
    assert_eq!(pj("nodejs a.js"), p("nodejs", true, "node"));
    assert_eq!(pj("sh -c 'node a.js'"), p("sh", false, "shell"));
    assert_eq!(pj("node a.js && x"), p("sh", false, "shell"));
    assert_eq!(pj("PORT=1 NODE_ENV=production node a.js"), p("node", true, "node"));
    assert_eq!(pj("NODE_PATH=lib node a.js"), p("NODE_PATH", false, "environment"));
    assert_eq!(pj("DYLD_INSERT_LIBRARIES=x node a.js"), p("DYLD_INSERT_LIBRARIES", false, "environment"));
    assert_eq!(pj("OPENSSL_CONF=/x node a.js"), p("OPENSSL_CONF", false, "environment"));
    assert_eq!(pj("node a.js PATH=/x"), p("node", true, "node"));
    assert_eq!(pj("env NODE_ENV=x node a.js"), p("env", false, "program"));
    assert_eq!(pj("cross-env NODE_ENV=x node a.js"), p("cross-env", false, "program"));
    // a package-manager run resolved through the package.json read; one that does not resolve
    assert_eq!(
        found(vec![file("package.json", b"{\"scripts\": {\"start\": \"npm run serve\", \"serve\": \"node a.js\"}}\n")]),
        p("node", true, "node")
    );
    assert_eq!(found(vec![file("package.json", b"{\"scripts\": {\"start\": \"npm run serve\"}}\n")]), p("npm", false, "unresolved"));
    assert_eq!(found(vec![file("package.json", b"{\"scripts\": {\"start\": \"npm start\"}}\n")]), p("npm", false, "unresolved"));
    // RESTATED: a run spelled yarn with no yarn file is a sign of yarn, and point 1 fails at the Procfile
    assert_eq!(
        found(vec![file("Procfile", b"web: yarn start\n"), file("package.json", b"{\"scripts\": {\"start\": \"node a.js\"}}\n")]),
        shown(
            "hook",
            Some(("Procfile", "lockNotV1", "unread")),
            vec![e("Procfile", "procfileWeb", "node", true, "node"), e("package.json", "scriptStart", "node", true, "node")]
        )
    );
    // a Dockerfile's ENV by name; RESTATED: an exec-form sh -c under the base is another program (only /bin/sh, -c
    // and one text take the shell road there)
    assert_eq!(
        found(vec![file("Dockerfile", b"FROM node:20\nENV LD_LIBRARY_PATH /x\nCMD [\"node\", \"a.js\"]\n")]),
        shown("none", None, vec![e("Dockerfile", DF, "LD_LIBRARY_PATH", false, "environment")])
    );
    assert_eq!(
        found(vec![file("Dockerfile", b"FROM node:20\nCMD [\"sh\", \"-c\", \"exec node a.js\"]\n")]),
        shown("none", None, vec![e("Dockerfile", DF, "sh", false, "program")])
    );
    assert_eq!(
        found(vec![file("Dockerfile", b"FROM node:20\nCMD [\"/bin/sh\", \"-c\", \"exec node a.js\"]\n")]),
        shown("none", None, vec![e("Dockerfile", DF, "node", true, "node")])
    );
    // RESTATED (the root alone): a start file at a folder is not shown; it is counted
    assert_eq!(found_below(vec![file("svc/Procfile", b"web: python app.py\n")]), (StartSeen::None, 1));
}

#[test]
fn s05_the_allow_list_and_the_entry() {
    let pj = |s: &str| found(vec![file("package.json", format!("{{\"scripts\": {{\"start\": \"{s}\"}}}}\n").as_bytes())]);
    let none = |entry: &str| shown("none", None, vec![en("package.json", "scriptStart", Some(entry))]);
    let held = |form: &str, class: &str, entry: Option<&str>| {
        shown("hook", Some(("package.json", form, class)), vec![en("package.json", "scriptStart", entry)])
    };
    // an option on no list before the entry: withheld, the word as written; the same option after it: an argument
    assert_eq!(pj("node --frozen-intrinsics a.js"), held("--frozen-intrinsics", "unread", None));
    assert_eq!(pj("node a.js --frozen-intrinsics"), none("a.js"));
    // options on passes, by their arities, then the entry handed up
    assert_eq!(pj("node --watch server.js"), none("server.js"));
    assert_eq!(pj("node --title=app --watch server.js"), none("server.js"));
    // a passing option of arity joined given its value as the next word: the bare name is on no list
    assert_eq!(pj("node --title app server.js"), held("--title", "unread", None));
    // a preload with its value as the next word, then the entry: withheld, the entry handed up
    assert_eq!(pj("node --require ./h.js server.js"), held("--require", "preload", Some("server.js")));
    assert_eq!(pj("node --require=./h.js server.js"), held("--require", "preload", Some("server.js")));
    // a flag with its value as the next word, then the entry
    assert_eq!(pj("node --experimental-default-type module server.js"), flag(held("--experimental-default-type", "flag", Some("server.js"))));
    // node alone; an option that evaluates a text; one that runs a package.json script; standard input
    assert_eq!(pj("node"), held("node", "unread", None));
    assert_eq!(pj("node -e x"), held("-e", "unread", None));
    assert_eq!(pj("node --run serve"), held("--run", "unread", None));
    assert_eq!(pj("node -"), held("-", "unread", None));
    // after --, the next word is the entry
    assert_eq!(pj("node --watch -- server.js"), none("server.js"));
    // an underscore spelling of a listed form is on no list: unread
    assert_eq!(pj("node --no_experimental_detect_module a.js"), held("--no_experimental_detect_module", "unread", None));
    // NODE_OPTIONS: one passing option (decided) and one on no list (withheld)
    assert_eq!(pj("NODE_OPTIONS=--watch node server.js"), none("server.js"));
    assert_eq!(pj("NODE_OPTIONS=--frozen-intrinsics node server.js"), held("--frozen-intrinsics", "unread", Some("server.js")));
    // a short preload with its value joined on: no form spells it so, so it is unread
    assert_eq!(pj("node -r./h.js server.js"), held("-r./h.js", "unread", None));
}

/// The same start, shown as a flag rather than a hook.
fn flag(s: StartSeen) -> StartSeen {
    match s {
        StartSeen::Shown { by, starts, .. } => StartSeen::Shown { shows: "flag".into(), by, starts },
        x => x,
    }
}

/// The start rows, each written by hand (the expectations) before the code: the root alone,
/// four Dockerfile forms unread, the shell road under the base, a package giving a program named node, two engine
/// options footed one by one.
#[test]
fn s06_the_root_alone_the_four_forms_the_base_and_dependency_node() {
    let pj = |s: &str| file("package.json", format!("{{\"scripts\": {{\"start\": \"{s}\"}}}}\n").as_bytes());
    let none = |st: Vec<StartEntry>| shown("none", None, st);
    // the root alone, the client's start passed over and counted; a Dockerfile only below the root
    assert_eq!(
        found_below(vec![pj("node server.js"), file("client/package.json", b"{\"scripts\": {\"start\": \"vite\"}}\n")]),
        (none(vec![en("package.json", "scriptStart", Some("server.js"))]), 1)
    );
    assert_eq!(found_below(vec![file("deploy/Dockerfile", b"FROM node:20\nCMD [\"node\", \"a.js\"]\n")]), (StartSeen::None, 1));
    assert_eq!(found_below(vec![file("node_modules/x/package.json", b"{\"scripts\": {\"start\": \"x\"}}\n")]), (StartSeen::None, 0));
    // each form makes the Dockerfile's start unread, by its closed word
    let df = |t: &str| found(vec![file("Dockerfile", t.as_bytes())]);
    let un = |program: &str, by: &str| none(vec![e("Dockerfile", DF, program, false, by)]);
    // RESTATED (the parser directive refined): syntax at docker/dockerfile:1 passes, the start read through
    assert_eq!(df("# syntax=docker/dockerfile:1\nFROM node:20\nCMD [\"node\", \"a.js\"]\n"), none(vec![e("Dockerfile", DF, "node", true, "node")]));
    assert_eq!(df("# escape=`\nFROM node:20\nCMD [\"node\", \"a.js\"]\n"), un("escape", "parserDirective"));
    // a directive-shaped line after the first instruction is a comment
    assert_eq!(df("FROM node:20\n# syntax=x\nCMD [\"node\", \"a.js\"]\n"), none(vec![e("Dockerfile", DF, "node", true, "node")]));
    assert_eq!(df("FROM node:20\nRUN <<EOF\necho hi\nEOF\nCMD [\"node\", \"a.js\"]\n"), un("RUN", "hereDocument"));
    assert_eq!(df("FROM node:20\nCOPY <<EOF /x\nhi\nEOF\nCMD [\"node\", \"a.js\"]\n"), un("COPY", "hereDocument"));
    assert_eq!(df("FROM node:20\nSHELL [\"/bin/bash\", \"-c\"]\nCMD node a.js\n"), un("SHELL", "shellInstruction"));
    assert_eq!(df("FROM node:20\nARG D=/usr/local\nWORKDIR $D\nCOPY . bin\nCMD [\"node\", \"a.js\"]\n"), un("WORKDIR", "variablePath"));
    assert_eq!(df("FROM node:20 AS b\nARG D=/usr/local/bin\nCOPY x.sh $D/\nFROM b\nCMD [\"node\", \"a.js\"]\n"), un("COPY", "variablePath"));
    assert_eq!(df("FROM node:20\nADD x.sh ${D}\nCMD [\"node\", \"a.js\"]\n"), un("ADD", "variablePath"));
    // a stage the final one does not read through is not read for (c) and (d)
    assert_eq!(
        df("FROM node:20 AS other\nSHELL [\"/bin/bash\", \"-c\"]\nFROM node:20\nCMD [\"node\", \"a.js\"]\n"),
        none(vec![e("Dockerfile", DF, "node", true, "node")])
    );
    // under the base only /bin/sh, -c and one text take the shell road
    let srv = |c: &str| df(&format!("FROM node:20\n{c}\n"));
    let node_srv = none(vec![en("Dockerfile", DF, Some("server.js"))]);
    assert_eq!(srv("CMD node server.js"), node_srv);
    assert_eq!(srv("CMD [\"/bin/sh\", \"-c\", \"node server.js\"]"), node_srv);
    assert_eq!(srv("CMD [\"sh\", \"-c\", \"node server.js\"]"), un("sh", "program"));
    assert_eq!(srv("CMD [\"bash\", \"-c\", \"node server.js\"]"), un("bash", "program"));
    assert_eq!(srv("CMD [\"/bin/bash\", \"-c\", \"node server.js\"]"), un("/bin/bash", "program"));
    assert_eq!(srv("CMD [\"tini\", \"--\", \"node\", \"server.js\"]"), un("tini", "program"));
    assert_eq!(srv("CMD [\"/bin/sh\", \"-c\", \"node server.js\", \"x\"]"), un("/bin/sh", "program"));
    // outside the base SHELL's list stands
    assert_eq!(
        srv("ENTRYPOINT [\"bash\", \"-c\", \"node server.js\"]"),
        none(vec![en("Dockerfile", DF, Some("server.js"))])
    );
    // the two engine options, joined only; one with no heading of its own
    let n = |s: &str| found(vec![pj(s)]);
    let dec = none(vec![en("package.json", "scriptStart", Some("a.js"))]);
    let unread = |w: &str| shown("hook", Some(("package.json", w, "unread")), vec![en("package.json", "scriptStart", None)]);
    assert_eq!(n("NODE_OPTIONS=--max-old-space-size=4096 node a.js"), dec);
    assert_eq!(n("node --max-old-space-size=4096 a.js"), dec);
    assert_eq!(n("node --max-semi-space-size=64 a.js"), dec);
    assert_eq!(n("node --max-old-space-size 4096 a.js"), unread("--max-old-space-size"));
    assert_eq!(n("node --stack-size=2000 a.js"), unread("--stack-size=2000"));
    // a package giving a program named node withholds a script-run start
    let script = file("package.json", b"{\"scripts\": {\"start\": \"node a.js\"}}\n");
    let dep = |f: &str| shown("hook", Some((f, "node", "dependency_node")), vec![en("package.json", "scriptStart", Some("a.js"))]);
    let with = |p: &str, b: &str| found(vec![script.clone(), file(p, b.as_bytes())]);
    let npm = |pk: &str| format!("{{\"name\": \"app\", \"lockfileVersion\": 3, \"requires\": true, \"packages\": {{\"\": {{\"name\": \"app\"}}, {pk}}}}}\n");
    assert_eq!(with("package-lock.json", &npm("\"node_modules/node\": {\"version\": \"20.0.0\", \"bin\": {\"node\": \"bin/node\"}}")), dep("package-lock.json"));
    assert_eq!(
        with("package-lock.json", &npm("\"node_modules/runtime\": {\"name\": \"node\", \"version\": \"20.0.0\", \"bin\": {\"node\": \"bin/node\"}}")),
        dep("package-lock.json")
    );
    assert_eq!(with("package-lock.json", &npm("\"node_modules/mime\": {\"version\": \"1.6.0\", \"bin\": {\"mime\": \"cli.js\"}}")), dec);
    // RESTATED: version 2's packages table is read exactly as version 3's; version 1, the tables alone (here none)
    assert_eq!(with("package-lock.json", &npm("\"node_modules/node\": {\"bin\": {\"node\": \"x\"}}").replace("\"lockfileVersion\": 3", "\"lockfileVersion\": 2")), dep("package-lock.json"));
    assert_eq!(with("package-lock.json", &npm("\"node_modules/node\": {\"bin\": {\"node\": \"x\"}}").replace("\"lockfileVersion\": 3", "\"lockfileVersion\": 1")), dec);
    let y = |b: &str| format!("# THIS IS AN AUTOGENERATED FILE. DO NOT EDIT THIS FILE DIRECTLY.\n# yarn lockfile v1\n\n\n{b}");
    assert_eq!(with("yarn.lock", &y("node@^20.0.0:\n  version \"20.0.0\"\n")), dep("yarn.lock"));
    assert_eq!(with("yarn.lock", &y("\"runtime@npm:node@^20.0.0\":\n  version \"20.0.0\"\n")), dep("yarn.lock"));
    assert_eq!(with("yarn.lock", &y("\"node@^18\", \"node@^20\":\n  version \"20.0.0\"\n")), dep("yarn.lock"));
    assert_eq!(with("yarn.lock", &y("express@^4.21.0:\n  version \"4.21.0\"\n\nnode-gyp@^9:\n  version \"9.0.0\"\n")), dec);
    let pn = |b: &str| format!("lockfileVersion: '9.0'\n\nsettings:\n  autoInstallPeers: true\n\n{b}");
    assert_eq!(with("pnpm-lock.yaml", &pn("packages:\n\n  node@20.0.0:\n    resolution: {integrity: sha512-x}\n")), dep("pnpm-lock.yaml"));
    assert_eq!(
        with(
            "pnpm-lock.yaml",
            &pn("importers:\n\n  .:\n    dependencies:\n      runtime:\n        specifier: npm:node@^20.0.0\n        version: node@20.0.0\n\npackages:\n\n  node@20.0.0:\n    resolution: {integrity: sha512-x}\n")
        ),
        dep("pnpm-lock.yaml")
    );
    assert_eq!(with("pnpm-lock.yaml", &pn("packages:\n\n  express@4.21.0:\n    resolution: {integrity: sha512-x}\n")), dec);
    assert_eq!(with("pnpm-lock.yaml", &pn("packages:\n\n  mime@1.6.0:\n    resolution: {integrity: sha512-x}\n    hasBin: true\n")), dec);
    // the importer's key node under packages of another name is not the package's own name
    assert_eq!(
        with("pnpm-lock.yaml", &pn("importers:\n\n  .:\n    dependencies:\n      node:\n        specifier: npm:x@1\n        version: x@1.0.0\n\npackages:\n\n  x@1.0.0:\n    resolution: {integrity: sha512-x}\n")),
        dec
    );
    // no lock: the four tables, by name and through the alias
    let tab = |t: &str| found(vec![file("package.json", format!("{{\"scripts\": {{\"start\": \"node a.js\"}}, {t}}}\n").as_bytes())]);
    for t in ["dependencies", "devDependencies", "optionalDependencies", "peerDependencies"] {
        assert_eq!(tab(&format!("\"{t}\": {{\"node\": \"^20.0.0\"}}")), dep("package.json"));
    }
    assert_eq!(tab("\"dependencies\": {\"runtime\": \"npm:node@^20.0.0\"}"), dep("package.json"));
    assert_eq!(tab("\"dependencies\": {\"node-fetch\": \"^3\"}"), dec);
    assert_eq!(tab("\"scriptsx\": {\"node\": \"^3\"}"), dec);
    // a start by node written directly is not a script run; a package manager's run through the package.json is
    let direct = vec![file("package.json", b"{\"dependencies\": {\"node\": \"^20.0.0\"}}\n"), file("Procfile", b"web: node a.js\n")];
    assert_eq!(found(direct), none(vec![e("Procfile", "procfileWeb", "node", true, "node")]));
    assert_eq!(
        found(vec![
            file("package.json", b"{\"scripts\": {\"serve\": \"node a.js\"}, \"dependencies\": {\"node\": \"^20.0.0\"}}\n"),
            file("Procfile", b"web: npm run serve\n")
        ]),
        shown("hook", Some(("package.json", "node", "dependency_node")), vec![e("Procfile", "procfileWeb", "node", true, "node")])
    );
}

// ---- the settings reader (MANAGER-SETTINGS): each expectation from the file forms and the list, by hand ----

#[test]
fn m01_the_line_form_takes_names_never_values() {
    use super::start::ini_names;
    let n = |t: &str| ini_names(t);
    let s = |x: &str| Some(x.to_string());
    assert_eq!(n("save-exact=true\n"), vec![s("save-exact")]);
    // blank lines and both comment marks are passed over; the name is trimmed; the value is never taken
    assert_eq!(n("\n# a\n; b\n  fund = false  \n"), vec![s("fund")]);
    // the text before the FIRST `=`: a value holding `=` adds nothing to the name
    assert_eq!(n("node-options=--require=./h.js\n"), vec![s("node-options")]);
    // a line with no `=` is the class word, never its text
    assert_eq!(n("zq-planted-0x5e1f-value\n"), vec![None]);
    assert_eq!(n("yarn-path \"./bin/yarn.js\"\n"), vec![None]);
    // an empty name is kept as written (empty), for the name rule to class
    assert_eq!(n("=x\n"), vec![s("")]);
}

#[test]
fn m02_a_name_of_a_host_or_a_scope_is_its_class() {
    use super::start::name_class;
    assert_eq!(name_class("save-exact"), None);
    assert_eq!(name_class("npm_config_save_exact"), None);
    assert_eq!(name_class("a.b"), None);
    assert_eq!(name_class("//registry.example.invalid/:_authToken"), Some("registry key"));
    assert_eq!(name_class("@scope:registry"), Some("registry key"));
    assert_eq!(name_class("name[]"), Some("other key"));
    assert_eq!(name_class(""), Some("other key"));
    assert_eq!(name_class("bare line"), Some("other key"));
}

#[test]
fn m03_the_workspace_file_by_its_strict_line_form() {
    use super::start::workspace_keys;
    let k = |t: &str| workspace_keys(t).map(|v| v.join(","));
    assert_eq!(k("packages:\n  - 'packages/*'\noverrides:\n  mime: 1.6.0\n"), Some("packages,overrides".into()));
    assert_eq!(k("# c\n\nnodeVersion: 20.0.0\n"), Some("nodeVersion".into()));
    // a flow mapping at the top, a tab, a second document, an anchor or alias, an indented first line: unread
    assert_eq!(k("{packages: ['a']}\n"), None);
    assert_eq!(k("packages:\n\t- a\n"), None);
    assert_eq!(k("packages:\n---\nx: 1\n"), None);
    assert_eq!(k("a: &x 1\nb: *x\n"), None);
    assert_eq!(k("a:\n  <<: *x\n"), None);
    assert_eq!(k("  a: 1\n"), None);
    assert_eq!(k("\"a\": 1\n"), None);
    assert_eq!(k("%YAML 1.2\na: 1\n"), None);
}

fn tree(files: &[(&str, &[u8])]) -> StartSeen {
    found(files.iter().map(|(p, b)| file(p, b)).collect())
}

#[test]
fn m04_a_script_run_reads_settings_by_name_a_direct_start_none() {
    let by = |files: &[(&str, &[u8])]| match tree(files) {
        StartSeen::Shown { by, .. } => by.map(|(f, n, c)| (String::from_utf8(f).unwrap(), n, c)),
        StartSeen::None => None,
    };
    let pj: (&str, &[u8]) = ("package.json", b"{\"scripts\": {\"start\": \"node a.js\"}}");
    let w = |f: &str, n: &str| Some((f.to_string(), n.to_string(), "unread".to_string()));
    assert_eq!(by(&[(".npmrc", b"save-exact=true\n"), pj]), None);
    assert_eq!(by(&[(".npmrc", b"save-exact=true\nnode-options=--x\n"), pj]), w(".npmrc", "node-options"));
    assert_eq!(by(&[(".npmrc", b"//h/:_authToken=v\n"), pj]), w(".npmrc", "registry key"));
    assert_eq!(by(&[(".npmrc", b"v\n"), pj]), w(".npmrc", "bare line"));
    assert_eq!(by(&[(".npmrc", b"\xff\n"), pj]), w(".npmrc", ".npmrc"));
    // a direct node start reads no settings
    let direct: &[(&str, &[u8])] = &[(".npmrc", b"node-options=--x\n"), ("Procfile", b"web: node a.js\n")];
    assert_eq!(by(direct), None);
    // the variables, by their form: npm's in any case, pnpm's, and a yarn prefix beside a yarn run
    let proc = |t: &'static [u8]| [("Procfile", t), pj];
    assert_eq!(by(&proc(b"web: NPM_CONFIG_SAVE_EXACT=true npm start\n")), None);
    assert_eq!(by(&proc(b"web: npm_config_script_shell=/bin/bash npm start\n")), w("Procfile", "npm_config_script_shell"));
    assert_eq!(by(&proc(b"web: PNPM_CONFIG_NODE_OPTIONS=--x pnpm start\n")), w("Procfile", "PNPM_CONFIG_NODE_OPTIONS"));
    assert_eq!(by(&proc(b"web: YARN_X=1 npm start\n")), None);
    let ylock: (&str, &[u8]) = ("yarn.lock", b"# yarn lockfile v1\n");
    assert_eq!(by(&[("Procfile", b"web: YARN_X=1 yarn start\n"), pj, ylock]), w("Procfile", "YARN_X"));
    // pnpm's file and member, by their names
    assert_eq!(by(&[("pnpm-workspace.yaml", b"packages:\n  - a\n"), pj]), None);
    assert_eq!(by(&[("pnpm-workspace.yaml", b"nodeVersion: 20\n"), pj]), w("pnpm-workspace.yaml", "nodeVersion"));
    let member: (&str, &[u8]) = ("package.json", b"{\"scripts\": {\"start\": \"node a.js\"}, \"pnpm\": {\"executionEnv\": {}}}");
    assert_eq!(by(&[member]), w("package.json", "executionEnv"));
}

#[test]
fn m05_yarn_by_its_six_points_the_first_named() {
    let by = |files: &[(&str, &[u8])]| match tree(files) {
        StartSeen::Shown { by, .. } => by.map(|(f, n, _)| (String::from_utf8(f).unwrap(), n)),
        StartSeen::None => None,
    };
    let pj: (&str, &[u8]) = ("package.json", b"{\"scripts\": {\"start\": \"node a.js\"}}");
    let v1: (&str, &[u8]) = ("yarn.lock", b"# yarn lockfile v1\n");
    let w = |f: &str, n: &str| Some((f.to_string(), n.to_string()));
    assert_eq!(by(&[pj, v1]), None);
    assert_eq!(by(&[pj, ("yarn.lock", b"__metadata:\n  version: 8\n")]), w("yarn.lock", "lockNotV1"));
    assert_eq!(by(&[pj, (".yarnrc", b"# c\n")]), w(".yarnrc", "lockNotV1"));
    assert_eq!(by(&[pj, v1, (".yarnrc.yml", b"a: 1\n")]), w(".yarnrc.yml", "yarnrcYml"));
    assert_eq!(by(&[pj, v1, (".pnp.loader.mjs", b"x\n")]), w(".pnp.loader.mjs", "plugNPlayFile"));
    let pm = |v: &'static [u8]| ("package.json", v);
    assert_eq!(by(&[pm(b"{\"scripts\": {\"start\": \"node a.js\"}, \"packageManager\": \"yarn@4.1.0\"}"), v1]), w("package.json", "packageManagerNotYarn1"));
    assert_eq!(by(&[pm(b"{\"scripts\": {\"start\": \"node a.js\"}, \"packageManager\": \"yarn@1.22.22\"}"), v1]), None);
    // packageManager naming yarn 1 and no yarn.lock: a sign, and point 1 fails
    assert_eq!(by(&[pm(b"{\"scripts\": {\"start\": \"node a.js\"}, \"packageManager\": \"yarn@1.22.22\"}")]), w("package.json", "lockNotV1"));
    assert_eq!(by(&[pj, v1, (".yarnrc", b"yarn-path \"./y.js\"\n")]), w(".yarnrc", "yarnPath"));
    assert_eq!(by(&[pm(b"{\"scripts\": {\"start\": \"node a.js\"}, \"installConfig\": {\"pnp\": true}}"), v1]), w("package.json", "plugNPlayOptIn"));
}

#[test]
fn m06_the_parser_directives_that_pass() {
    let st = |t: &'static [u8]| match tree(&[("Dockerfile", t)]) {
        StartSeen::Shown { starts, .. } => (starts[0].program.clone(), starts[0].by.clone()),
        StartSeen::None => (String::new(), String::new()),
    };
    let node = ("node".to_string(), "node".to_string());
    assert_eq!(st(b"# syntax=docker/dockerfile:1\nFROM node:20\nCMD [\"node\", \"a.js\"]\n"), node);
    assert_eq!(st(b"# syntax=docker/dockerfile:1.7\nFROM node:20\nCMD [\"node\", \"a.js\"]\n"), node);
    assert_eq!(st(b"# syntax=docker.io/docker/dockerfile:1\n# check=skip=all\nFROM node:20\nCMD [\"node\", \"a.js\"]\n"), node);
    let unread = |n: &str| (n.to_string(), "parserDirective".to_string());
    assert_eq!(st(b"# syntax=docker/dockerfile:1-labs\nFROM node:20\nCMD [\"node\", \"a.js\"]\n"), unread("syntax"));
    assert_eq!(st(b"# syntax=docker/dockerfile:1.\nFROM node:20\nCMD [\"node\", \"a.js\"]\n"), unread("syntax"));
    assert_eq!(st(b"# syntax=other/frontend:1\nFROM node:20\nCMD [\"node\", \"a.js\"]\n"), unread("syntax"));
    assert_eq!(st(b"# escape=`\nFROM node:20\nCMD [\"node\", \"a.js\"]\n"), unread("escape"));
    // a withholding environment word: its name alone
    assert_eq!(st(b"FROM node:20\nENV LD_PRELOAD=/x.so\nCMD [\"node\", \"a.js\"]\n"), ("LD_PRELOAD".to_string(), "environment".to_string()));
}

// ---- the names beside and a run spelled yarn: each expectation by hand, before the code ----

#[test]
fn m07_the_names_beside_are_read_back_as_the_finder_writes_them() {
    use super::goal::{read_back, read_tables, Road};
    use super::listing::GoalsMember;
    let pinned = super::load::read_pinned(&folder()).unwrap();
    let t = read_tables(&folder(), &pinned).unwrap();
    let beside = |files: &[(&str, &[u8])]| -> Vec<String> {
        let mut entries: Vec<(Vec<u8>, Entry)> = files.iter().map(|(p, b)| file(p, b)).collect();
        entries.sort_by(|a, b| a.0.cmp(&b.0));
        let i = Input { entries, bounds: bounds() };
        let answers: Vec<(Vec<u8>, Answer)> = match listing::reading(&|_: &Input, _: &[u8]| None, &i) {
            listing::Reading::Paths(p) => p,
            listing::Reading::Stop(_) => panic!("a stop"),
        };
        data().starts_all(&i, &answers).2
    };
    let back = |names: &[String]| {
        let mut m = GoalsMember::new(t.files.clone());
        m.run_scripts_beside = names.to_vec();
        read_back(&listing::form0_with(&listing::Reading::Paths(vec![]), Some(&m)), Some(t.files.as_slice()))
    };
    // a pre script's name holding a colon: the finder writes it, and the read-back admits it
    let n = beside(&[
        ("Procfile", b"web: npm run start:prod\n"),
        ("package.json", b"{\"scripts\": {\"start:prod\": \"node a.js\", \"prestart:prod\": \"node b.js\"}}"),
    ]);
    assert_eq!(n, vec!["prestart:prod".to_string()]);
    assert_eq!(back(&n), Ok(Road::Computed));
    // every word character of the shell grammar, in a post script's name
    let n = beside(&[
        ("Procfile", b"web: npm run a-_./=:@,+Z9\n"),
        ("package.json", b"{\"scripts\": {\"a-_./=:@,+Z9\": \"node a.js\", \"posta-_./=:@,+Z9\": \"node b.js\"}}"),
    ]);
    assert_eq!(n, vec!["posta-_./=:@,+Z9".to_string()]);
    assert_eq!(back(&n), Ok(Road::Computed));
    assert_eq!(back(&["prestart".to_string(), "poststart".to_string()]), Ok(Road::Computed));
    // the form is pre or post and ONE OR MORE word characters: nothing else
    for bad in ["pre", "post", "start:prod", "prestart prod", "pre\"x", "pre$x", "pre\u{e9}", "prestart\n", "Prestart", ""] {
        assert!(back(&[bad.to_string()]).is_err(), "{bad}");
    }
}

#[test]
fn m08_a_run_spelled_yarn_is_a_sign_of_yarn() {
    let by = |files: &[(&str, &[u8])]| match tree(files) {
        StartSeen::Shown { by, .. } => by.map(|(f, n, c)| (String::from_utf8(f).unwrap(), n, c)),
        StartSeen::None => None,
    };
    let w = |f: &str, n: &str| Some((f.to_string(), n.to_string(), "unread".to_string()));
    let pj: (&str, &[u8]) = ("package.json", b"{\"scripts\": {\"start\": \"node a.js\"}}");
    let v1: (&str, &[u8]) = ("yarn.lock", b"# yarn lockfile v1\n");
    let yarn: (&str, &[u8]) = ("Procfile", b"web: yarn start\n");
    // no yarn file: the run is the sign, point 1 fails at the start's own file
    assert_eq!(by(&[yarn, pj]), w("Procfile", "lockNotV1"));
    assert_eq!(by(&[("Procfile", b"web: yarn run serve\n"), ("package.json", b"{\"scripts\": {\"serve\": \"node a.js\"}}")]), w("Procfile", "lockNotV1"));
    // a v1 lock and no other sign: all six points shown
    assert_eq!(by(&[yarn, pj, v1]), None);
    // a lock not of the v1 form: the lock named, as for any sign
    assert_eq!(by(&[yarn, pj, ("yarn.lock", b"__metadata:\n  version: 8\n")]), w("yarn.lock", "lockNotV1"));
    // the run's sign stands first: before a .yarnrc
    assert_eq!(by(&[yarn, pj, (".yarnrc", b"# c\n")]), w("Procfile", "lockNotV1"));
    // the start script running yarn itself, and a Dockerfile's ENTRYPOINT: each its own file
    assert_eq!(
        by(&[("package.json", b"{\"scripts\": {\"start\": \"yarn run serve\", \"serve\": \"node a.js\"}}")]),
        w("package.json", "lockNotV1")
    );
    assert_eq!(by(&[("Dockerfile", b"FROM node:20\nENTRYPOINT [\"yarn\", \"start\"]\n"), pj]), w("Dockerfile", "lockNotV1"));
    // npm's run with no lock, and a direct start beside a yarn word in no run: as today
    assert_eq!(by(&[("Procfile", b"web: npm start\n"), pj]), None);
    assert_eq!(by(&[("Procfile", b"web: node a.js yarn\n"), pj]), None);
}
