//! The facts entry's work after its reads, on the declared PostgreSQL profile's line, the one line this word holds:
//! the bundle's files, the snapshot, the declaration, the roster, the four files that are not required, the server's
//! command line, the clients file and our pinned letters file, are moved as bytes into the declared PostgreSQL
//! profile's input, none of them parsed and no first stage run, a member not handed as not handed; the language word
//! handed is `no_language`, and the step lists the profile's own and then the groups' lists named in `run`. The driver
//! is called with the vocabulary list, the served value unchanged, the one rule set, the words files handed (none or
//! more, in the order handed), the table's bytes, that word, the step lists, that input and no caps; and its print is written as the
//! document, with the names record
//! beside it. Each of the two is written to its name with `.tmp` and renamed over it, both `.tmp` files before either
//! rename; on any refusal neither output and no `.tmp` file is left. Like the landed write helper, a name with `.tmp`
//! that already stands as a link to another file is written through.
//!
//! THE PYTHON LINE, one line for each built Python profile's word: `python/fastapi`, `python/django`, `python/flask` and
//! `python/stdlib-http` (the table `PYTHON_LINES`, below). The line is handed the word. The declaration, held to its bound and its sha256,
//! goes through the entry's declaration step (trunk/declared_form.rs), handed the stack of the word handed and the
//! rows file and the listing file where the word was handed them; the step's
//! refusal or stop is the word's, one line, exit 2, no out file written. The step takes one leading byte order mark
//! off and refuses, with no rows handed as with rows, bytes that are not one JSON object
//! (`facts: declaration: refused: not_one_object`); no Python profile is bound whose pinned folder names no
//! declaration rows. The listing's document
//! is made, a stop of its making is the word's stop, and it is written nowhere: the word has no out file for it. The
//! made form (for this stack the handed bytes after one leading mark) is read once by the refusing reader and must be one object whose
//! `schema` is the identity declaration's and whose `stack` is the word handed (`declared_python`, which the facts
//! word and the check word each call with the word they were handed); then the snapshot and the made
//! form go through the second stage's load (`k2::load_held`, which runs the first stage, and where the pinned table
//! `PY-AST-SNAPSHOT.json` is handed holds its form and walks every tree against it, kernel/src/k2/schema.rs; with
//! none handed it is `k2::load`), and the Python half's input is
//! built from it as
//! the makers' callers build it: one entry a `.py` path of the load's sorted paths, each with the outcome word the
//! snapshot gives that file where it gives one (with that outcome's line, column and warnings, except that the
//! passing word is drawn with none), else the word of the first stage's gap of that path (a `snapshot_outcome`
//! gap's word, `syntax_error` for a `parse_error` gap, with the gap's line), else the passing word, with no line,
//! column or warning; a gap of another class, a gap that disagrees with the snapshot's word, or a word outside the
//! closed list is the entry's own refusal, and no file is drawn (a run whose first stage refused a file is refused,
//! never drawn), the
//! declaration's bytes as the step gave them back (after one leading mark), its made form and the step's notes (the
//! mark's boolean among them), each pinned table handed by its name (a table not handed is absent from the map), the
//! record of pinned packages where one is handed, the interpreter's release a pinned folder names where one is
//! handed (the member `pinned_interpreter_release`, of the record's handed-or-not form, read by no step; the facts
//! word hands it as not handed, and the check word hands its pinned folder's), and the entries of the snapshot as
//! the load read them, each by its path, sha256 and byte count as the snapshot tool wrote them and none of its bytes
//! (the listing sum's and the pair's), and the snapshot's top-level member `walk_left_out` as the same reader read
//! it, or not handed where there is none (what the walk left out). The driver is called with the vocabulary list, the
//! served value,
//! the rule set where one is handed (else none), the words files handed (none or more, in the order handed), the
//! table's bytes, the language word `python`, two step lists, that input and the caps of the caps files handed,
//! each figure by its id (no caps file handed, no caps); the document and the names record are written as on the first line,
//! the names record with three members more: the made form's sha256 and the sha256 of the rows file and of the
//! listing file handed, each null where none was. The first list of steps is the syntax half's (`pysyn::STEPS`);
//! the SECOND IS THE PROFILE's OWN, the one the table gives the word handed: `fastapi::STEPS` for `python/fastapi`,
//! `django::STEPS` for `python/django`, `flask::STEPS` for `python/flask`, `stdhttp::STEPS` for `python/stdlib-http`,
//! and no other profile's. Each other Python profile's word is a typed stop: its unit is not built. A built word's
//! rule set runs only as far as its makers' lines reach: the driver refuses, before any step runs, a rule set one of
//! whose rows has as its
//! input kind, or binds, a kind with no line of the makers' table handed (kernel/src/trunk/table.rs), and a kind a row
//! reads only through a lookup is held by no such check. Nothing is kept between calls.
//!
//! On both lines the driver gives back, beside the document, one record for each handed list that stopped, and both
//! functions give the records back to the word once both files are renamed into place; main.rs writes, for each, one
//! line on standard error, `facts: a list stopped on a fault of ours: list N, step NAME, WAY` (`driver::line`), only
//! where the word ends 0 and after its files are written, and the exit stays 0. With no list stopped nothing is
//! written. The line says which step and which way; it does not say why. A stop is a fault of ours by the driver's
//! rule; where a stop is in truth a file the caller did not hand, the entry that owns that handing is to refuse it
//! before any step runs, in a unit of its own. The claims a stopped list turns read not established with the reason
//! gap and the construct `trunk.maker_stopped` among their causes, as before the line; what a customer is shown for
//! that cause is not this word's. Owed: a run that ends other than 0 after a list stopped writes only that ending's
//! own line and says nothing of the stopped list; the lines after the stop's own line are built when the product's
//! starter is said to read the first line alone and keep the rest.

use std::collections::{BTreeMap, BTreeSet};
use std::ffi::OsString;
use std::path::PathBuf;

use crate::eval::kinds::Entry;
use crate::json::Value;
use crate::k1::Fail;
use crate::trunk::driver::{FactOrder, Stopped};
use crate::trunk::step::{self, Caps, Entries, Input, Listed, Member, Optional, PdInput, PyFile, PyInput};

/// The schema word of the names record.
const NAMES_SCHEMA: &str = "assure-core.trunk.facts-names/v1";

/// The stages a snapshot can be taken by: the declared PostgreSQL profile's collector.
enum Stage {
    Declared,
    /// The Python half's first stage, the snapshot tool's.
    Python,
}

/// The language word of a profile that reads no programming language: the last word of the gap kind's `language`
/// list, and the one word such a profile's gaps carry.
const NO_LANGUAGE: &str = "no_language";

/// The language word of the stage that took the snapshot, as the driver is handed it: one line a stage, and no
/// other. The declared stage reads no programming language, so its word is `no_language` (the profile's own word
/// `pg-declared` is another thing); the Python half's stage reads Python, and its word is `python`.
fn language(stage: Stage) -> &'static str {
    match stage {
        Stage::Declared => NO_LANGUAGE,
        Stage::Python => "python",
    }
}

/// The profile's words the entry takes: a closed list in code. `pg-declared` is built, and so is each Python word of
/// the table `PYTHON_LINES` (`python/fastapi`, `python/django`, `python/flask`, `python/stdlib-http`): the check word
/// hands each its line whole;
/// `http-observed`, `pg-observed` and `mysql-declared` are built too, lines the facts word reads by its own flag loop
/// (kernel/src/facts_lines.rs), and the check word runs each such line whole by its own flags (kernel/src/check.rs). Each other
/// Python profile's word is a word of the list whose unit is not built, and the entry stops on it.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Profile {
    PgDeclared,
    Express,
    NextJs,
    /// A built Python profile's word, one of the table's.
    Python(&'static str),
    HttpObserved,
    PgObserved,
    MysqlDeclared,
    NotBuilt(&'static str),
}

/// The word of the observed HTTP profile.
pub const HTTP_OBSERVED: &str = "http-observed";

/// The word of the observed PostgreSQL profile.
pub const PG_OBSERVED: &str = "pg-observed";

/// The word of the declared MySQL profile.
pub const MYSQL_DECLARED: &str = "mysql-declared";

/// The served Express profile accepts the existing TypeScript identity declaration.
pub const NEXTJS: &str = "javascript/nextjs";
pub const EXPRESS: &str = "javascript/express";

/// The word of the standard library HTTP server's profile.
pub const STDLIB_HTTP: &str = "python/stdlib-http";

/// The word of the FastAPI profile.
pub const FASTAPI: &str = "python/fastapi";

/// The word of the Flask profile.
pub const FLASK: &str = "python/flask";

/// The Python profiles' words, in the list's order. A word is built where the table below gives it its steps; each
/// other is a word whose unit is not built.
const PYTHON_WORDS: [&str; 4] = [FASTAPI, "python/django", FLASK, STDLIB_HTTP];

/// THE ONE TABLE of the Python line: each built Python profile's word with its profile's own list of steps, the
/// list the line hands the driver after the syntax half's. A word is built by one line here and its words in the
/// lists; no other place of the line names a profile's steps.
const PYTHON_LINES: [(&str, &[step::Entry]); 4] = [
    (FASTAPI, crate::fastapi::STEPS),
    ("python/django", crate::django::STEPS),
    (FLASK, crate::flask::STEPS),
    (STDLIB_HTTP, crate::stdhttp::STEPS),
];

/// The profile's own list of steps the table gives a Python word; none for a word the table does not hold.
fn python_steps(word: &str) -> Option<&'static [step::Entry]> {
    PYTHON_LINES.iter().find(|(w, _)| *w == word).map(|(_, steps)| *steps)
}

/// The word of the declared PostgreSQL profile, whose unit is built. The list below and the lookup `Profile::of` both
/// read it here.
const BUILT: &str = PG_DECLARED;

/// The word of the declared PostgreSQL profile.
pub const PG_DECLARED: &str = "pg-declared";

/// The list's words with their states, in the list's order: the declared PostgreSQL profile's word (true), then each
/// Python profile's word, true where the table `PYTHON_LINES` gives it its steps (`python/fastapi`, `python/django`,
/// `python/flask`, `python/stdlib-http`: the facts word builds its document and the check word hands it its line
/// whole, so the list says it is built) and false where it does not; then the observed HTTP, the
/// observed PostgreSQL and the declared MySQL profiles' words (true): the facts word builds each one's document, and
/// the check word runs each one's line. Built speaks of the word's line, not of how far its rule set runs: a word reads
/// built where the facts word builds its document, whether or not the check word runs it. The list and its pinned file
/// under `kernel/lists` move together: a word's state moves in the unit that has the facts word build that profile's
/// document, and the order of the words does not move.
pub fn words() -> Vec<(&'static str, bool)> {
    std::iter::once((BUILT, true))
        .chain(PYTHON_WORDS.iter().map(|w| (*w, python_steps(w).is_some())))
        .chain(std::iter::once((HTTP_OBSERVED, true)))
        .chain(std::iter::once((PG_OBSERVED, true)))
        .chain(std::iter::once((MYSQL_DECLARED, true)))
        .chain([(EXPRESS, true), (NEXTJS, true)])
        .collect()
}

impl Profile {
    /// The word as given, or none where it is not of the list.
    pub fn of(word: &str) -> Option<Profile> {
        match word {
            w if w == BUILT => Some(Profile::PgDeclared),
            EXPRESS => Some(Profile::Express),
            "python/stdlib" => Some(Profile::Python(STDLIB_HTTP)),
            NEXTJS => Some(Profile::NextJs),
            HTTP_OBSERVED => Some(Profile::HttpObserved),
            PG_OBSERVED => Some(Profile::PgObserved),
            MYSQL_DECLARED => Some(Profile::MysqlDeclared),
            w => PYTHON_WORDS.iter().find(|n| **n == w).map(|n| match python_steps(n) {
                Some(_) => Profile::Python(n),
                None => Profile::NotBuilt(n),
            }),
        }
    }

    /// The word as the list writes it.
    pub fn word(self) -> &'static str {
        match self {
            Profile::PgDeclared => PG_DECLARED,
            Profile::Express => EXPRESS,
            Profile::NextJs => NEXTJS,
            Profile::Python(w) => w,
            Profile::HttpObserved => HTTP_OBSERVED,
            Profile::PgObserved => PG_OBSERVED,
            Profile::MysqlDeclared => MYSQL_DECLARED,
            Profile::NotBuilt(w) => w,
        }
    }

    /// The entry's stop for a word whose unit is not built; none for a built profile.
    pub fn stop(self) -> Option<Fail> {
        match self {
            Profile::PgDeclared | Profile::Express | Profile::NextJs
            | Profile::Python(_)
            | Profile::HttpObserved
            | Profile::PgObserved
            | Profile::MysqlDeclared => None,
            Profile::NotBuilt(w) => Some(not_built(w)),
        }
    }
}

/// The entry's stop line for a word whose unit is not built.
pub(crate) fn not_built(word: &str) -> Fail {
    Fail(format!("facts: refused: profile_unit_not_built: {word}"))
}

/// The schema word a declaration of the declared PostgreSQL profile carries.
const PD_DECLARATION_SCHEMA: &str = "assure.postgresql.declaration/v1";

/// The declaration held against the profile handed: its bytes read once by the reader that refuses a repeated key,
/// and one object whose member `schema` is the profile's text; else the one line. Nothing else of it is read.
pub fn declared(declaration: &[u8]) -> Result<(), Fail> {
    let schema = match crate::json::parse_unique(declaration) {
        Ok(crate::json::Value::Obj(m)) => {
            crate::json::get(&m, "schema").and_then(|v| v.as_str()).map(str::to_string)
        }
        _ => None,
    };
    if schema.as_deref() == Some(PD_DECLARATION_SCHEMA) {
        Ok(())
    } else {
        Err(Fail("facts: declaration: not a declaration of the profile handed".to_string()))
    }
}

/// The bound of each of the bundle's files, in bytes, by its word, in the order they are tested: a file is refused
/// only above its figure.
pub const BOUNDS: [(&str, u64); 10] = [
    ("snapshot", 4_194_304),
    ("declaration", 1_048_576),
    ("roster", 1_048_576),
    ("side-file", 4_194_304),
    ("access-file", 1_048_576),
    ("postgresql-conf", 1_048_576),
    ("postgresql-auto-conf", 1_048_576),
    ("command-line", 1_048_576),
    ("clients-file", 1_048_576),
    ("pins", 1_048_576),
];

/// A file's refusal above its bound.
pub fn over(word: &str, bound: u64) -> Fail {
    Fail(format!("facts: {word}: over its bound of {bound} bytes"))
}

/// The bundle's files beside the snapshot and the declaration, as bytes, none parsed: the roster, held by the entry
/// to its sha256, the four that are not required, the server's command line and the clients file, and our pinned
/// letters file, held by the entry to its sha256 and never a file of the bundle, in the input type's order.
pub struct Bundle {
    pub roster: Vec<u8>,
    pub sidecar: Optional,
    pub pg_hba_conf: Optional,
    pub postgresql_conf: Optional,
    pub postgresql_auto_conf: Optional,
    pub command_line: Optional,
    pub clients: Optional,
    pub pins: Optional,
}

/// The paths of the two outputs, as given.
pub struct Outputs {
    pub out: OsString,
    pub names_out: OsString,
}

/// The facts entry's work: the driver's records of the stopped lists, in the order handed, once both files are
/// renamed into place. Each refusal is one line: the driver's, the table's and the evaluator's after the entry's
/// word; or the entry's own for an output that cannot be written.
#[allow(clippy::too_many_arguments)]
pub fn run(
    snapshot: &[u8],
    declaration: &[u8],
    bundle: Bundle,
    list: &[Entry],
    served: bool,
    rules: Vec<u8>,
    table: &[u8],
    words: &[Entry],
    outputs: &Outputs,
) -> Result<Vec<Stopped>, Fail> {
    let input = Input::Pd(PdInput {
        snapshot: snapshot.to_vec(),
        declaration: declaration.to_vec(),
        roster: bundle.roster,
        sidecar: bundle.sidecar,
        pg_hba_conf: bundle.pg_hba_conf,
        postgresql_conf: bundle.postgresql_conf,
        postgresql_auto_conf: bundle.postgresql_auto_conf,
        command_line: bundle.command_line,
        clients: bundle.clients,
        pins: bundle.pins,
    });
    // The profile's own list, then the groups' lists, the order written once here; each later group is one more name
    // here.
    let steps: &[&[step::Entry]] =
        &[crate::pd::STEPS, crate::pd::rls::STEPS, crate::pd::tls::STEPS, crate::pd::rep::STEPS, crate::pd::hba::STEPS];
    let rule_sets = vec![rules];
    let caps = Caps::new();
    let (document, stopped) = crate::trunk::driver::drive(
        list,
        served,
        &rule_sets,
        words,
        table,
        language(Stage::Declared),
        FactOrder::Maker,
        steps,
        &input,
        &caps,
    )
    .map_err(|line| Fail(format!("facts: {line}")))?;
    let names = names(&crate::sha256::hex(&document), list, &rule_sets, snapshot, declaration, None);
    write_both(outputs, &document, &names)?;
    Ok(stopped)
}

/// The schema word of the names record of the observed and declared-submission lines.
const LINE_NAMES_SCHEMA: &str = "assure-core.trunk.facts-names-line/v1";

/// The facts entry's work on a line of kernel/src/facts_lines.rs (the observed HTTP profile's, the
/// observed PostgreSQL profile's and the declared MySQL profile's): the driver is called with the vocabulary list,
/// the served value, the one rule set, the words files handed, the table's bytes, the language word `no_language`,
/// the profile's one list of steps, the input the caller built and no caps; its print is written as the document,
/// with a names record beside it, written as on the first line (`write_both`). The names record holds the sha256 of
/// the document, of the rule set and of each vocabulary file, the profile's word and, under `inputs`, each member the
/// caller names: the sha256 of the file handed (null where none was), or the text handed (the MySQL line's filter
/// word, its file's sha256 and its revision).
#[allow(clippy::too_many_arguments)]
pub fn run_line(
    profile: &str,
    input: Input,
    steps: &[&[step::Entry]],
    inputs: &[(&str, Option<String>)],
    list: &[Entry],
    served: bool,
    rules: Vec<u8>,
    table: &[u8],
    words: &[Entry],
    outputs: &Outputs,
) -> Result<Vec<Stopped>, Fail> {
    let rule_sets = vec![rules];
    let caps = Caps::new();
    let (document, stopped) = crate::trunk::driver::drive(
        list,
        served,
        &rule_sets,
        words,
        table,
        language(Stage::Declared),
        FactOrder::Maker,
        steps,
        &input,
        &caps,
    )
    .map_err(|line| Fail(format!("facts: {line}")))?;
    let names = names_line(&document, list, &rule_sets, profile, inputs);
    write_both(outputs, &document, &names)?;
    Ok(stopped)
}

/// The names record of a line of kernel/src/facts_lines.rs: one JSON object, keys sorted, no space, ASCII, one
/// trailing newline; the members of `inputs` sorted by name, each a text or null.
fn names_line(
    document: &[u8],
    list: &[Entry],
    rule_sets: &[Vec<u8>],
    profile: &str,
    inputs: &[(&str, Option<String>)],
) -> Vec<u8> {
    let vocabulary: Vec<String> = list.iter().map(|e| ascii(&e.sha256)).collect();
    let rules: Vec<String> = rule_sets.iter().map(|r| ascii(&crate::sha256::hex(r))).collect();
    let mut members: Vec<&(&str, Option<String>)> = inputs.iter().collect();
    members.sort_by(|a, b| a.0.cmp(b.0));
    let inputs_text: Vec<String> = members
        .iter()
        .map(|(k, v)| format!("{}:{}", ascii(k), v.as_deref().map_or("null".to_string(), ascii)))
        .collect();
    let mut out = String::new();
    out.push_str("{\"document_sha256\":");
    out.push_str(&ascii(&crate::sha256::hex(document)));
    out.push_str(",\"inputs\":{");
    out.push_str(&inputs_text.join(","));
    out.push_str("},\"profile\":");
    out.push_str(&ascii(profile));
    out.push_str(",\"rules\":[");
    out.push_str(&rules.join(","));
    out.push_str("],\"schema\":");
    out.push_str(&ascii(LINE_NAMES_SCHEMA));
    out.push_str(",\"vocabulary\":[");
    out.push_str(&vocabulary.join(","));
    out.push_str("]}\n");
    out.into_bytes()
}

/// The schema word a declaration of a Python profile carries.
const PY_DECLARATION_SCHEMA: &str = "assure.identity.declaration/v1";

/// A Python profile's declaration held against the profile handed. The Python line hands it THE MADE FORM (what the
/// entry's declaration step gave back), so its line, which speaks of the declaration, is of the made form: its bytes
/// read once by the reader that refuses a repeated key, and one object whose member `schema` is the identity
/// declaration's text and whose member `stack` is the profile's word; else the one line. Nothing else of it is read.
pub fn declared_python(declaration: &[u8], word: &str) -> Result<(), Fail> {
    let held = match crate::json::parse_unique(declaration) {
        Ok(crate::json::Value::Obj(m)) => {
            crate::json::get(&m, "schema").and_then(|v| v.as_str()) == Some(PY_DECLARATION_SCHEMA)
                && crate::json::get(&m, "stack").and_then(|v| v.as_str()) == Some(word)
        }
        _ => false,
    };
    if held {
        Ok(())
    } else {
        Err(Fail("facts: declaration: not a declaration of the profile handed".to_string()))
    }
}

/// The bound of each file of the Python line, in bytes, by its word, in the order they are tested: a file is refused
/// only above its figure. Each vocabulary file, each pinned table and each caps file is held to its word's figure.
/// The declaration's rows file and its listing file have no row of their own here: each is held to the figure of
/// the row `rules`.
pub const PY_BOUNDS: [(&str, u64); 9] = [
    ("snapshot", 25_165_824),
    ("declaration", 1_048_576),
    ("vocabulary", 4_194_304),
    ("rules", 4_194_304),
    ("table", 1_048_576),
    ("words", 1_048_576),
    ("pinned-table", 4_194_304),
    ("record", 1_048_576),
    ("caps", 1_048_576),
];

/// The caps of the caps files handed, in the order handed: each cap's id with its figure, from `value` where it is
/// an integer, else from `value_text`; a cap whose figure is no integer of 64 bits is passed over. One id given twice
/// in the caps files handed is refused by its name, so no figure depends on the order of the flags. A file that is
/// not one object with a list `caps` of objects each with a text `id`, read by the reader that refuses a repeated
/// key, is the one line.
fn python_caps(files: &[Vec<u8>]) -> Result<Caps, Fail> {
    let fault = || Fail("facts: caps: a caps file is not of its form".to_string());
    let mut caps = Caps::new();
    let mut ids: std::collections::BTreeSet<String> = std::collections::BTreeSet::new();
    for bytes in files {
        let doc = crate::json::parse_unique(bytes).map_err(|_| fault())?;
        let items = match doc.get("caps") {
            Some(crate::json::Value::Arr(items)) => items,
            _ => return Err(fault()),
        };
        for item in items {
            let id = item.get("id").and_then(crate::json::Value::as_str).ok_or_else(fault)?;
            if !ids.insert(id.to_string()) {
                return Err(Fail(format!("facts: caps: the cap {id} is given twice in the caps files handed")));
            }
            let figure = match (item.get("value"), item.get("value_text")) {
                (Some(crate::json::Value::Int(t)), _) => t.parse::<u64>().ok(),
                (_, Some(crate::json::Value::Str(t))) => t.parse::<u64>().ok(),
                _ => None,
            };
            if let Some(f) = figure {
                caps.insert(id.to_string(), f);
            }
        }
    }
    Ok(caps)
}

/// The Python line's stop for a snapshot whose file map cannot be listed entry by entry: not one object, read by
/// the reader the load itself uses, with an object `files`.
const SNAPSHOT_NOT_LISTED: &str = "facts: snapshot: its file map cannot be listed entry by entry";

/// The entries of the snapshot as the load read them, for the input's listing sum (trunk/input_listing.rs): one
/// `Listed` a key of the snapshot's file map `files`, in the map's order, a `.py` file or not, the entry at the path
/// `declaration.json` among them, and an entry the first stage leaves out of its own maps still listed. Its path is
/// the key, its sha256 the entry's member `sha256` and its byte count the member `bytes`, each as the snapshot tool
/// wrote them; a member absent or not of its form (not a text; not a decimal of 64 bits) is handed absent, and the
/// listing sum's maker writes its gap; the entry is never dropped. The bytes are read again by `crate::json::parse`,
/// the reader the load itself uses, so the list and the load read one map: where a snapshot's map repeats a path,
/// this word reads the value the load reads. No member `content_b64`, `tree` or `error` is read, no file's bytes are
/// kept and no file is hashed. The snapshot's form has no list of names that are not UTF-8 (the tool refuses such a
/// name), so every entry is handed with its path.
pub fn listed_entries(snapshot: &[u8]) -> Result<Vec<Listed>, Fail> {
    let unpacked = semantic_snapshot(snapshot, None)?;
    listed_for_declaration(&unpacked, None)
}

const AST_POS_ENCODING: &str = "ast_position_encoding";
const AST_POS_VERSION: &str = "four-positions-v1";
const AST_POS_FIELDS: [&str; 4] = ["lineno", "col_offset", "end_lineno", "end_col_offset"];
const EXPANDED_SNAPSHOT_LIMIT: usize = 64 * 1024 * 1024;

fn position_refusal() -> Fail {
    Fail("facts: snapshot: invalid or oversized AST position encoding".to_string())
}

/// Locate the top-level key without recursively parsing an untrusted wire. Existing unmarked
/// documents keep their own parser and duplicate-key behavior. Escaped JSON keys are equivalent.
fn has_position_marker(bytes: &[u8]) -> bool {
    let mut depth = 0usize;
    let mut i = 0;
    while i < bytes.len() {
        match bytes[i] {
            b'{' | b'[' => depth += 1,
            b'}' | b']' => depth = depth.saturating_sub(1),
            b'"' => {
                let start = i;
                i += 1;
                let mut escaped = false;
                while i < bytes.len() && bytes[i] != b'"' {
                    if bytes[i] == b'\\' {
                        escaped = true;
                        i += 1;
                    }
                    i += 1;
                }
                if i >= bytes.len() { return false }
                if depth == 1 {
                    let key = &bytes[start + 1..i];
                    if key == AST_POS_ENCODING.as_bytes() || (escaped && key.len() <= AST_POS_ENCODING.len() * 6
                        && crate::json::parse_unique(&bytes[start..=i]).ok().as_ref().and_then(crate::json::Value::as_str) == Some(AST_POS_ENCODING)) {
                        if bytes[i + 1..].iter().find(|c| !c.is_ascii_whitespace()) == Some(&b':') { return true }
                    }
                }
            }
            _ => {}
        }
        i += 1;
    }
    false
}

fn no_position_keys(v: &crate::json::Value) -> bool {
    use crate::json::Value;
    match v {
        Value::Obj(fields) => fields.iter().all(|(k, v)| k != "@pos" && no_position_keys(v)),
        Value::Arr(items) => items.iter().all(no_position_keys),
        _ => true,
    }
}

/// Every replacement increases the byte count by the same constant. The four values and their
/// three separating commas are identical in both forms.
fn expand_positions(node: &mut crate::json::Value, size: &mut usize) -> Result<usize, Fail> {
    use crate::json::Value;
    let mut count = 0;
    match node {
        Value::Arr(items) => {
            for child in items { count += expand_positions(child, size)? }
        }
        Value::Obj(fields) => {
            if fields.iter().any(|(k, _)| k == "@pos") {
                let tagged = fields.iter().any(|(k, v)| k == "_type" && v.as_str().is_some_and(|n| !n.is_empty()));
                if !tagged || fields.last().map(|(k, _)| k.as_str()) != Some("@pos")
                    || fields.iter().any(|(k, _)| AST_POS_FIELDS.contains(&k.as_str())) {
                    return Err(position_refusal());
                }
                let Some((_, Value::Arr(values))) = fields.pop() else { return Err(position_refusal()) };
                if values.len() != 4 || !values.iter().all(|v| matches!(v, Value::Null)
                    || matches!(v, Value::Int(n) if n.parse::<u64>().is_ok_and(|val| val <= i64::MAX as u64))) {
                    return Err(position_refusal());
                }
                let delta = AST_POS_FIELDS.iter().map(|k| k.len() + 3).sum::<usize>() - (r#""@pos":["#.len() + 1);
                *size = size.checked_add(delta).filter(|n| *n <= EXPANDED_SNAPSHOT_LIMIT).ok_or_else(position_refusal)?;
                fields.extend(AST_POS_FIELDS.into_iter().zip(values).map(|(k, v)| (k.to_string(), v)));
                count += 1;
            }
            for (_, child) in fields { count += expand_positions(child, size)? }
        }
        _ => {}
    }
    Ok(count)
}

fn position_declaration(raw: &[u8], files: &[(String, crate::json::Value)]) -> bool {
    use crate::json::Value;
    if raw.len() as u64 > PY_BOUNDS[1].1 { return false }
    let mark: &[u8] = &[0xef, 0xbb, 0xbf];
    let Ok(decl) = crate::json::parse_unique(raw.strip_prefix(mark).unwrap_or(raw)) else { return false };
    if decl.get("schema").and_then(Value::as_str) != Some(PY_DECLARATION_SCHEMA)
        || decl.get("stack").and_then(Value::as_str) != Some("python/django") { return false }
    let Some(Value::Arr(roots)) = decl.get("app_roots") else { return false };
    if roots.is_empty() { return false }
    for v in roots {
        let Some(r) = v.as_str() else { return false };
        if r == "." { continue }
        let present = files.iter().any(|(p, _)| (r.ends_with(".py") && p == r)
            || p.strip_prefix(r).is_some_and(|tail| tail.starts_with('/')));
        if !present || r.contains('\\') || r.chars().any(|c| c.is_control())
            || r.split('/').any(|s| matches!(s, "" | "." | "..")) { return false }
    }
    let Some((_, embedded)) = files.iter().find(|(name, _)| name == "declaration.json") else { return true };
    embedded.get("sha256").and_then(Value::as_str) == Some(crate::sha256::hex(raw).as_str())
        && matches!(embedded.get("bytes"), Some(Value::Int(n)) if n.parse::<usize>().ok() == Some(raw.len()))
        && embedded.get("content_b64").and_then(Value::as_str).and_then(crate::base64::decode).as_deref() == Some(raw)
}

/// The wire digest stays outside this function. Only the semantic readers see the restored v2 bytes.
/// A declaration-less listing reads the same inventory, with no authority to run a Django check.
pub(crate) fn semantic_snapshot<'a>(wire: &'a [u8], declaration: Option<&[u8]>) -> Result<std::borrow::Cow<'a, [u8]>, Fail> {
    use crate::json::{self, Value};
    use std::borrow::Cow;
    if !has_position_marker(wire) { return Ok(Cow::Borrowed(wire)) }
    if wire.len() as u64 > PY_BOUNDS[0].1 { return Err(position_refusal()) }
    let mut doc = json::parse_unique(wire).map_err(|_| position_refusal())?;
    let Value::Obj(head) = &mut doc else { return Err(position_refusal()) };
    let index = head.iter().position(|(k, _)| k == AST_POS_ENCODING).ok_or_else(position_refusal)?;
    if head.remove(index).1.as_str() != Some(AST_POS_VERSION) || json::get(head, "schema").and_then(Value::as_str) != Some(crate::k1::NEXT_SCHEMA) {
        return Err(position_refusal());
    }
    // Calculate the compact canonical length once, after removing the transport-only member.
    let mut size = json::ordered(&doc).len() + 1;
    let Value::Obj(head) = &mut doc else { return Err(position_refusal()) };
    let mut count = 0;
    for (key, value) in head {
        if key != "files" {
            if key == "@pos" || !no_position_keys(value) { return Err(position_refusal()) }
            continue;
        }
        let Value::Obj(files) = value else { return Err(position_refusal()) };
        if declaration.is_some_and(|d| !position_declaration(d, files)) { return Err(position_refusal()) }
        for (path, entry) in files {
            let Value::Obj(members) = entry else { return Err(position_refusal()) };
            for (name, v) in members {
                if name == "tree" && path.ends_with(".py") && v.is_node() {
                    count += expand_positions(v, &mut size)?;
                } else if name == "@pos" || !no_position_keys(v) {
                    return Err(position_refusal());
                }
            }
        }
    }
    if count == 0 || size > EXPANDED_SNAPSHOT_LIMIT { return Err(position_refusal()) }
    let mut ordinary = json::ordered(&doc);
    ordinary.push(b'\n');
    if ordinary.len() != size { return Err(position_refusal()) }
    Ok(Cow::Owned(ordinary))
}

#[cfg(test)]
mod compact_position_tests {
    use super::*;

    const DECL: &[u8] = br#"{"schema":"assure.identity.declaration/v1","stack":"python/django","app_roots":["."]}"#;
    const WIRE: &str = r#"{"schema":"assure.py-ast-snapshot/v2","files":{"site.py":{"tree":{"_type":"Module","body":[{"_type":"Name","id":"x","@pos":[1,0,1,1]}]}}},"ast_position_encoding":"four-positions-v1"}"#;

    #[test]
    fn restores_normal_node_positions_and_keeps_plain_input_borrowed() {
        let expected = "{\"schema\":\"assure.py-ast-snapshot/v2\",\"files\":{\"site.py\":{\"tree\":{\"_type\":\"Module\",\"body\":[{\"_type\":\"Name\",\"id\":\"x\",\"lineno\":1,\"col_offset\":0,\"end_lineno\":1,\"end_col_offset\":1}]}}}}\n";
        let restored = semantic_snapshot(WIRE.as_bytes(), Some(DECL)).map_err(|e| e.0).expect("compact tree");
        assert_eq!(restored.as_ref(), expected.as_bytes());
        assert!(matches!(semantic_snapshot(expected.as_bytes(), Some(DECL)), Ok(std::borrow::Cow::Borrowed(_))));
        assert_eq!(listed_entries(WIRE.as_bytes()).map_err(|e| e.0).unwrap()[0].path.as_deref(), Some("site.py"));
        let escaped = WIRE.replace("ast_position_encoding", r"ast_position_enco\u0064ing");
        assert_eq!(semantic_snapshot(escaped.as_bytes(), Some(DECL)).map_err(|e| e.0).unwrap().as_ref(), expected.as_bytes());
    }

    #[test]
    fn refuses_ambiguous_forms_foreign_stack_and_expansion_past_the_bound() {
        let other = br#"{"schema":"assure.identity.declaration/v1","stack":"python/flask","app_roots":["."]}"#;
        assert!(semantic_snapshot(WIRE.as_bytes(), Some(other)).is_err());
        for wire in [
            WIRE.replace("four-positions-v1", "unknown"),
            WIRE.replace("1,0,1,1", "1,0,true,1"),
            WIRE.replace("1,0,1,1", "1,0,-1,1"),
            WIRE.replace("1,0,1,1", "1,0,1"),
            WIRE.replace(r#""@pos""#, r#""lineno":1,"@pos""#),
            WIRE.replace(r#""@pos""#, r#""@pos":[1,0,1,1],"@pos""#),
            WIRE.replace(r#""_type":"Name","#, ""),
            WIRE.replace("site.py", "site.txt"),
            WIRE.replace(r#""files":"#, r#""metadata":{"@pos":[1,0,1,1]},"files":"#),
            WIRE.replace(r#""id":"x""#, &format!(r#""field":{}null{}"#, "[".repeat(260), "]".repeat(260))),
        ] {
            assert!(semantic_snapshot(wire.as_bytes(), Some(DECL)).is_err());
        }
        let mut node = crate::json::parse_unique(br#"{"_type":"Name","@pos":[1,0,null,null]}"#).unwrap();
        let mut size = EXPANDED_SNAPSHOT_LIMIT;
        assert!(expand_positions(&mut node, &mut size).is_err());
    }
}

/// Mirror the producer's declaration references, which can be paths, path components or
/// tokens inside a locator. Normalize redundant separators and leading current-directory parts.
fn scope_declared_names(value: &crate::json::Value, names: &mut BTreeSet<String>) {
    use crate::json::Value;
    fn add(text: &str, names: &mut BTreeSet<String>) {
        for token in std::iter::once(text).chain(text.split(|c: char| {
            !(c.is_alphanumeric() || matches!(c, '/' | '_' | '-' | '.'))
        })) {
            if !token.is_empty() {
                let normalized: PathBuf = std::path::Path::new(token).components().collect();
                if let Some(key) = normalized.to_str() {
                    names.insert(key.trim_start_matches("./").to_owned());
                }
            }
        }
    }
    match value {
        Value::Str(s) => add(s, names),
        Value::Arr(items) => items.iter().for_each(|v| scope_declared_names(v, names)),
        Value::Obj(fields) => {
            for (k, v) in fields {
                add(k, names);
                scope_declared_names(v, names);
            }
        }
        _ => {}
    }
}

/// The producer retains a matching media basename wherever a Python string literal names it.
fn scope_source_media<'a>(tree: &'a crate::json::Value, names: &mut BTreeSet<&'a str>) {
    use crate::json::Value;
    match tree {
        Value::Arr(items) => items.iter().for_each(|n| scope_source_media(n, names)),
        Value::Obj(fields) => {
            if tree.get("_type").and_then(Value::as_str) == Some("Constant")
                && let Some(s) = tree.get("value").and_then(Value::as_str)
                && let Some(name) = std::path::Path::new(s).file_name().and_then(|n| n.to_str())
                && scope_media_name(name)
            {
                names.insert(name);
            }
            for (_, v) in fields {
                scope_source_media(v, names);
            }
        }
        _ => {}
    }
}

fn scope_media_name(name: &str) -> bool {
    name.rsplit_once('.').is_some_and(|(base, ext)| !base.trim_matches('.').is_empty()
        && ["png", "jpg", "jpeg", "gif", "woff", "woff2"].iter().any(|word| ext.eq_ignore_ascii_case(word)))
}

/// The optional receipt never supplies source bytes. Bind it to the original
/// declaration and require every stated omission to have its own capped row.
fn scope_agrees(
    doc: &crate::json::Value,
    scope: &crate::json::Value,
    declaration: &[u8],
    files: &[(String, crate::json::Value)],
) -> bool {
    use crate::json::{self, Value};
    let uint = |v: Option<&Value>| match v {
        Some(Value::Int(n)) => n.parse::<u64>().ok(),
        _ => None,
    };
    // Declaration intake removes one leading UTF-8 mark. The receipt and any
    // embedded declaration still bind the original bytes, including that mark.
    let mark: &[u8] = b"\xef\xbb\xbf";
    let Ok(declared) = json::parse_unique(declaration.strip_prefix(mark).unwrap_or(declaration)) else {
        return false;
    };
    let (Some(Value::Arr(roots)), Some(Value::Obj(omitted))) =
        (scope.get("app_roots"), scope.get("unread_media_bytes"))
    else {
        return false;
    };
    let walk = doc.get(WALK_LEFT_OUT);
    let digest = crate::sha256::hex(declaration);
    let word = |entry: &Value| {
        entry
            .get("outcome")
            .and_then(|v| v.get("word"))
            .and_then(Value::as_str)
            == Some("over_size_cap")
    };
    let field = |name: &str| declared.get(name).and_then(Value::as_str);
    let identity = field("schema") == Some(PY_DECLARATION_SCHEMA)
        && matches!(field("stack"), Some("python/flask" | "python/django"));
    let flask = field("schema") == Some("assure.python-auth.declaration/v1")
        && field("language") == Some("python")
        && field("idiom") == Some("flask-session-decorator");
    if !matches!(scope, Value::Obj(fields) if fields.len() == 7)
        || scope.get("schema").and_then(Value::as_str)
        != Some("assure.py-ast-snapshot.app-root-scope/v1")
        || !(identity || flask)
        || scope.get("declaration_sha256").and_then(Value::as_str) != Some(digest.as_str())
        || !matches!(declared.get("app_roots"), Some(Value::Arr(r)) if r.len() == roots.len()
            && !r.is_empty() && r.iter().zip(roots).all(|(a,b)| a.as_str().is_some() && a.as_str() == b.as_str()))
        || uint(scope.get("snapshot_bytes_limit")) != Some(PY_BOUNDS[0].1)
        || !uint(scope.get("whole_snapshot_bytes")).is_some_and(|n| n > PY_BOUNDS[0].1)
        || uint(scope.get("media_file_bytes_limit")) != Some(65_536)
        || omitted.is_empty()
        || !matches!(doc.get("files_path_form"), Some(Value::Arr(names)) if names.is_empty())
        || !["symlinks", "not_regular"]
            .iter()
            .all(|name| uint(walk.and_then(|v| v.get(name))) == Some(0))
        || files.iter().filter(|(_, entry)| word(entry)).count() != omitted.len()
    {
        return false;
    }
    let listed: BTreeMap<_, _> = files.iter().map(|(p, entry)| (p.as_str(), entry)).collect();
    if let Some(embedded) = listed.get("declaration.json")
        && (embedded.get("sha256").and_then(Value::as_str) != Some(digest.as_str())
            || uint(embedded.get("bytes")) != Some(declaration.len() as u64)
            || embedded
                .get("content_b64")
                .and_then(Value::as_str)
                .and_then(crate::base64::decode)
                .as_deref()
                != Some(declaration))
    {
        return false;
    }
    if !roots.iter().filter_map(Value::as_str).all(|r| {
        r == "."
            || (!r.contains('\\')
                && r.split('/').all(|part| !matches!(part, "" | "." | ".."))
                && ((r.ends_with(".py") && listed.contains_key(r))
                    || files
                        .iter()
                        .any(|(p, _)| p.strip_prefix(r).is_some_and(|s| s.starts_with('/')))))
    }) {
        return false;
    }
    let mut declared_names = BTreeSet::new();
    scope_declared_names(&declared, &mut declared_names);
    let mut referenced_media = BTreeSet::new();
    for (path, entry) in files {
        if path.ends_with(".py") && let Some(tree) = entry.get("tree") {
            scope_source_media(tree, &mut referenced_media);
        }
    }
    // The budget receipt adds one top-level field. Account for its comma and
    // key, the snapshot's newline, and the exact base64 width of each omitted
    // payload. No allocation depends on an untrusted omitted byte count.
    let mut whole = (json::ordered(doc).len() + 1
        - br#","app_root_scope":"#.len()
        - json::ordered(scope).len()) as u64;
    for (path, size) in omitted {
        let Some(entry) = listed.get(path.as_str()) else {
            return false;
        };
        let name = path.rsplit('/').next().unwrap_or("");
        let protected = referenced_media.contains(name) || path.split('/').any(|part| {
            matches!(part, "" | "." | "..") || declared_names.contains(part)
        }) || std::path::Path::new(path).ancestors().filter_map(|p| p.to_str()).any(|p| declared_names.contains(p));
        let outside = roots.iter().filter_map(Value::as_str).all(|root| {
            if root == "." {
                path.rsplit_once('/').is_some_and(|(dir, _)| {
                    dir.split('/').any(|part| {
                        matches!(part, "docs" | "tests" | "examples")
                            || (declared.get("stack").and_then(Value::as_str) == Some("python/django")
                                && matches!(part, "static" | "staticfiles" | "vendor"))
                    })
                })
            } else {
                path != root && !path.strip_prefix(root).is_some_and(|s| s.starts_with('/'))
            }
        });
        let Some(count) = uint(Some(size)) else {
            return false;
        };
        if !scope_media_name(name) || protected
            || !outside
            || name.starts_with("Dockerfile.")
            || name.starts_with("Containerfile.")
            || count <= 65_536
            || !matches!(entry, Value::Obj(fields) if fields.len() == 1)
            || !word(entry)
            || !matches!(entry.get("outcome"), Some(Value::Obj(fields)) if fields.len() == 4)
            || !matches!(entry.get("outcome").and_then(|v| v.get("line")), Some(Value::Null))
            || !matches!(entry.get("outcome").and_then(|v| v.get("col")), Some(Value::Null))
            || uint(entry.get("outcome").and_then(|v| v.get("warnings"))) != Some(0)
        {
            return false;
        }
        let empty_entry = format!(
            r#"{{"bytes":{count},"sha256":"{:064}","content_b64":""}}"#,
            0
        );
        let Some(next) = count
            .div_ceil(3)
            .checked_mul(4)
            .and_then(|n| n.checked_add(empty_entry.len() as u64))
            .and_then(|n| n.checked_sub(json::ordered(entry).len() as u64))
            .and_then(|n| whole.checked_add(n))
        else {
            return false;
        };
        whole = next;
    }
    uint(scope.get("whole_snapshot_bytes")) == Some(whole)
}

fn listed_for_declaration(
    snapshot: &[u8],
    declaration: Option<&[u8]>,
) -> Result<Vec<Listed>, Fail> {
    use crate::json::Value;
    let not_listed = || Fail(SNAPSHOT_NOT_LISTED.to_string());
    let doc = crate::json::parse(snapshot).map_err(|_| not_listed())?;
    let Some(Value::Obj(map)) = doc.get("files") else {
        return Err(not_listed());
    };
    if let (Some(scope), Some(bytes)) = (doc.get("app_root_scope"), declaration)
        && (crate::json::parse_unique(snapshot).is_err() || !scope_agrees(&doc, scope, bytes, map))
    {
        return Err(Fail(
            "facts: snapshot: scoped intake receipt disagrees with the declaration or inventory"
                .to_string(),
        ));
    }
    Ok(map
        .iter()
        .map(|(path, entry)| Listed {
            path: Some(path.clone()),
            sha256: entry
                .get("sha256")
                .and_then(Value::as_str)
                .map(str::to_string),
            byte_count: match entry.get("bytes") {
                Some(Value::Int(n)) => n.parse::<u64>().ok(),
                _ => None,
            },
        })
        .collect())
}

#[test]
fn scoped_listing_binds_the_declaration_and_all_omissions() {
    let declaration =
        br#"{"schema":"assure.identity.declaration/v1","stack":"python/flask","app_roots":["."]}"#;
    let base = r#"{"files":{"docs/café\nfont.woff2":ENTRY},"files_path_form":[],"walk_left_out":{"symlinks":0,"not_regular":0}}"#;
    let bytes = 19_922_944_u64;
    let full_entry = format!(
        r#"{{"bytes":{bytes},"sha256":"{:064}","content_b64":""}}"#,
        0
    );
    let whole = base.replace("ENTRY", &full_entry).len() as u64 + 4 * bytes.div_ceil(3) + 1;
    let held = base.replace(
        "ENTRY",
        r#"{"outcome":{"word":"over_size_cap","line":null,"col":null,"warnings":0}}"#,
    );
    let receipt = format!(
        r#","app_root_scope":{{"schema":"assure.py-ast-snapshot.app-root-scope/v1","declaration_sha256":"{}","app_roots":["."],"snapshot_bytes_limit":25165824,"whole_snapshot_bytes":{whole},"media_file_bytes_limit":65536,"unread_media_bytes":{{"docs/café\nfont.woff2":{bytes}}}}}}}"#,
        crate::sha256::hex(declaration)
    );
    let snapshot = format!("{}{receipt}\n", held.strip_suffix('}').unwrap());
    let bind = |s: &str, d: &[u8]| listed_for_declaration(s.as_bytes(), Some(d));
    assert!(bind(&snapshot, declaration).is_ok());
    assert!(bind(&snapshot, br#"{ "app_roots":["."]}"#).is_err());
    let digest = crate::sha256::hex(declaration);
    let legacy = br#"{"schema":"assure.python-auth.declaration/v1","language":"python","idiom":"flask-session-decorator","app_roots":["."]}"#;
    assert!(bind(&snapshot.replace(&digest, &crate::sha256::hex(legacy)), legacy).is_ok());
    let mark: &[u8] = b"\xef\xbb\xbf";
    let marked = [mark, &declaration[..]].concat();
    let twice = [mark, marked.as_slice()].concat();
    let marked_snapshot = snapshot.replace(&digest, &crate::sha256::hex(&marked));
    assert!(bind(&marked_snapshot, &marked).is_ok());
    assert!(bind(&marked_snapshot, declaration).is_err());
    assert!(bind(&snapshot, &marked).is_err());
    assert!(bind(&snapshot.replace(&digest, &crate::sha256::hex(&twice)), &twice).is_err());
    for wrong in [
        r#"{"app_roots":["."]}"#,
        r#"{"schema":"assure.identity.declaration/v1","stack":"python/fastapi","app_roots":["."]}"#,
        r#"{"schema":"other","stack":"python/flask","app_roots":["."]}"#,
    ] {
        let rebound = snapshot.replace(&digest, &crate::sha256::hex(wrong.as_bytes()));
        assert!(bind(&rebound, wrong.as_bytes()).is_err());
    }
    let django = br#"{"schema":"assure.identity.declaration/v1","stack":"python/django","app_roots":["."]}"#;
    for directory in ["static", "site/staticfiles", "static/vendor"] {
        // Each path occurs once in the full file inventory. The receipt is absent from the full encoding.
        let bytes_changed = (directory.len() - "docs".len()) as u64;
        let in_assets = snapshot.replace("docs/", &format!("{directory}/"))
            .replace(&whole.to_string(), &(whole + bytes_changed).to_string());
        assert!(bind(&in_assets, declaration).is_err());
        assert!(bind(&in_assets.replace(&digest, &crate::sha256::hex(django)), django).is_ok());
    }
    let declared_font = br#"{"schema":"assure.identity.declaration/v1","stack":"python/flask","app_roots":["."],"locator":"docs:4"}"#;
    assert!(bind(&snapshot.replace(&digest, &crate::sha256::hex(declared_font)), declared_font).is_err());
    let tree_for = |name: &str| format!(
        r#""app.py":{{"tree":{{"_type":"Module","body":[{{"_type":"Constant","value":"{name}"}}]}}}},"#,
    );
    let with_tree = |entry: &str| {
        snapshot.replacen(r#""files":{"#, &format!(r#""files":{{{entry}"#), 1)
            .replace(&whole.to_string(), &(whole + entry.len() as u64).to_string())
    };
    assert!(bind(&with_tree(&tree_for("another.woff2")), declaration).is_ok());
    assert!(bind(&with_tree(&tree_for(r"logo/café\nfont.woff2")), declaration).is_err());
    let encoded = "eyJzY2hlbWEiOiJhc3N1cmUuaWRlbnRpdHkuZGVjbGFyYXRpb24vdjEiLCJzdGFjayI6InB5dGhvbi9mbGFzayIsImFwcF9yb290cyI6WyIuIl19";
    let extra = format!(
        r#""declaration.json":{{"bytes":{},"sha256":"{digest}","content_b64":"{encoded}"}},"#,
        declaration.len()
    );
    let with_file = snapshot
        .replacen(r#""files":{"#, &format!(r#""files":{{{extra}"#), 1)
        .replace(
            &whole.to_string(),
            &(whole + extra.len() as u64).to_string(),
        );
    assert!(bind(&with_file, declaration).is_ok());
    assert!(
        bind(
            &with_file.replace(encoded, &"A".repeat(encoded.len())),
            declaration
        )
        .is_err()
    );
    for invalid in [
        snapshot.replace("over_size_cap", "accepted"),
        snapshot.replacen(r#"docs/café\nfont.woff2"#, "app.py", 1),
        snapshot.replace(&whole.to_string(), &(whole + 1).to_string()),
        snapshot.replace(r#""not_regular":0"#, r#""not_regular":0,"not_regular":0"#),
        snapshot.replace(r#""not_regular":0"#, r#""not_regular":1"#),
        snapshot.replace(r#""app_roots":["."]"#, r#""app_roots":["docs"]"#),
    ] {
        assert!(bind(&invalid, declaration).is_err());
    }
}

/// The snapshot's one top-level member `walk_left_out`, for the maker of what the walk left out
/// (trunk/walk_left_out.rs): read again by `crate::json::parse`, the reader the load itself uses, so the maker and the
/// load read one document; where the snapshot writes the member twice, the value that reader keeps. Handed with its
/// value whatever that value is (the maker holds it to its form), or not handed where the snapshot has no member of
/// that name. Nothing else of the snapshot is read here; a snapshot that is not one object is the listing's stop.
pub fn walk_left_out(snapshot: &[u8]) -> Result<Member, Fail> {
    let doc = crate::json::parse(snapshot).map_err(|_| Fail(SNAPSHOT_NOT_LISTED.to_string()))?;
    let crate::json::Value::Obj(top) = &doc else { return Err(Fail(SNAPSHOT_NOT_LISTED.to_string())) };
    Ok(match crate::json::get(top, WALK_LEFT_OUT) {
        Some(value) => Member::Handed(value.clone()),
        None => Member::NotHanded,
    })
}

/// The name of the snapshot's top-level member of the walk's four counts.
const WALK_LEFT_OUT: &str = "walk_left_out";

/// The Python line's stop for a run whose first stage refused a file: it draws no outcome for a refused file.
const FIRST_STAGE_REFUSED: &str = "facts: snapshot: the first stage refused a file, and this line draws no outcome for it";

/// Format the first-stage parse refusal stop line with the first refused file's relative path, line, and message
/// (single-line, control-character scrubbed, bounded), keeping `FIRST_STAGE_REFUSED` as its exact prefix.
fn first_stage_refused_line(first: &Value, total: usize) -> String {
    let scrub = |s: &str| -> String {
        s.chars()
            .map(|c| if c.is_control() { ' ' } else { c })
            .take(240)
            .collect::<String>()
            .trim()
            .to_string()
    };
    let path = first.get("path").and_then(Value::as_str).map(scrub).filter(|s| !s.is_empty());
    let actual = first.get("actual").and_then(Value::as_str).map(scrub).filter(|s| !s.is_empty());
    let detail = match (path, actual) {
        (Some(p), Some(a)) if a.contains(&format!(" at {p}:")) => Some(a),
        (Some(p), Some(a)) => Some(format!("{p}: {a}")),
        (Some(p), None) => Some(p),
        (None, Some(a)) => Some(a),
        (None, None) => None,
    };
    let mut line = match detail {
        Some(d) => format!("{FIRST_STAGE_REFUSED}: {d}"),
        None => FIRST_STAGE_REFUSED.to_string(),
    };
    if total > 1 {
        line.push_str(&format!(" (+{} more)", total - 1));
    }
    line
}

/// The Python line's stop for a `.py` file whose outcome it cannot draw: a gap of the first stage of a class this
/// entry does not know, two readings of the file that disagree (the snapshot's word and a gap's, or two gaps'), or a
/// word outside the closed list. A fault of ours that cannot be; no file is ever drawn with the passing word for it.
const OUTCOME_NOT_DRAWN: &str = "facts: snapshot: a .py file's outcome cannot be drawn, a fault of ours";

/// Each `.py` path of the load's sorted paths with its outcome. The word is the one the snapshot itself gives the
/// file (its entry's `outcome`, read under the next schema word only, as the first stage reads it), with that
/// outcome's line, column and warnings, the passing word with none as before; else the word of the first stage's gap
/// of that path (`loaded.parse_gaps`): a `snapshot_outcome` gap's `word`, `syntax_error` for a `parse_error` gap,
/// with the gap's line and no column or warning; else the passing word with none. The first stage writes a gap, not a
/// refusal, for a file it did not read (k1/parse.rs), and no maker walks a file with no tree: such a file is never
/// drawn with the passing word. The snapshot is read again by `crate::json::parse`, the reader the load uses, and
/// each entry by `crate::json::get`, as the load's join does. Refused: a gap of another class; a gap where the
/// snapshot gives the passing word; a `snapshot_outcome` gap whose word is not the snapshot's; two gaps of one path
/// whose words differ; a word outside the closed list (kernel/vocab/SYNTAX-DATA.json, which the vocabulary gate
/// holds to the outcome kind's list). Under the next schema word a `parse_error` gap is written for a file whose
/// snapshot error is of a parse error's kind whatever its word (k1/parse.rs, `outcome_failure_or_error`), so the
/// snapshot's word stands over that gap's.
fn py_files(snapshot: &[u8], loaded: &crate::k2::Loaded) -> Result<Vec<PyFile>, Fail> {
    let not_drawn = || Fail(OUTCOME_NOT_DRAWN.to_string());
    let passing = "accepted";
    let lists = crate::k1::outcomes::Lists::load();
    let doc = crate::json::parse(snapshot).map_err(|_| Fail(SNAPSHOT_NOT_LISTED.to_string()))?;
    let next = doc.get("schema").and_then(Value::as_str) == Some(crate::k1::NEXT_SCHEMA);
    let entries = match doc.get("files") {
        Some(Value::Obj(m)) => Some(m),
        _ => None,
    };
    // a number of the snapshot's outcome or a gap: null or absent is none; anything but an integer is ours
    let number = |v: Option<&Value>| -> Result<Option<i64>, Fail> {
        match v {
            None | Some(Value::Null) => Ok(None),
            Some(Value::Int(n)) => n.parse::<i64>().map(Some).map_err(|_| not_drawn()),
            Some(_) => Err(not_drawn()),
        }
    };
    let mut files = Vec::new();
    for p in loaded.repo_paths.iter().filter(|p| p.ends_with(".py")) {
        // the first stage's gaps of this path, each with the word it reads as and its line
        let mut gap: Option<(String, Option<i64>, bool)> = None;
        for g in loaded.parse_gaps.iter().filter(|g| g.get("path").and_then(Value::as_str) == Some(p.as_str())) {
            let (word, of_outcome) = match g.get("class").and_then(Value::as_str) {
                Some("snapshot_outcome") => {
                    (g.get("word").and_then(Value::as_str).ok_or_else(not_drawn)?.to_string(), true)
                }
                Some("parse_error") => ("syntax_error".to_string(), false),
                _ => return Err(not_drawn()),
            };
            let line = number(g.get("line"))?;
            match &gap {
                Some((w, _, _)) if *w != word => return Err(not_drawn()),
                Some(_) => {}
                None => gap = Some((word, line, of_outcome)),
            }
        }
        let own = if next { entries.and_then(|m| crate::json::get(m, p)).and_then(|e| e.get("outcome")) } else { None };
        let (word, line, col, warnings) = match own {
            Some(o) => {
                let word = o.get("word").and_then(Value::as_str).ok_or_else(not_drawn)?.to_string();
                if word == passing {
                    if gap.is_some() {
                        return Err(not_drawn());
                    }
                    (word, None, None, 0)
                } else {
                    if let Some((w, _, true)) = &gap
                        && *w != word
                    {
                        return Err(not_drawn());
                    }
                    let warnings = match number(o.get("warnings"))? {
                        Some(n) if n >= 0 => n as u64,
                        _ => return Err(not_drawn()),
                    };
                    (word, number(o.get("line"))?, number(o.get("col"))?, warnings)
                }
            }
            None => match gap {
                Some((w, line, _)) => (w, line, None, 0),
                None => (passing.to_string(), None, None, 0),
            },
        };
        if !lists.admits(&word) {
            return Err(not_drawn());
        }
        files.push(PyFile {
            path: Some(p.clone()),
            path_byte_count: p.len() as u64,
            path_sha256: crate::sha256::hex(p.as_bytes()),
            word,
            line,
            col,
            warnings,
        });
    }
    Ok(files)
}

/// The Python line's files beside the snapshot and the declaration, as bytes, none parsed: each pinned table by its
/// name, held by the entry to its sha256 (a table not handed is absent), the record of pinned packages, the caps
/// files in the order handed, and the interpreter's release a pinned folder names, the text's bytes or not handed,
/// moved into the input's member of that name and read by no step.
pub struct PyBundle {
    pub tables: BTreeMap<String, Vec<u8>>,
    pub record: Optional,
    pub caps: Vec<Vec<u8>>,
    pub pinned_interpreter_release: Optional,
}

/// What the entry's declaration step gave back on the Python line, with the sums of the two files handed to it: the
/// made form, the handed bytes after a leading mark (the handed bytes whole where none stood: the input's member
/// `declaration`), the step's notes (whether a mark was taken off among them), the sha256 of the rows file and of
/// the listing file where each was handed. The listing's document is made and a stop of its making is the word's
/// stop; the facts word writes it nowhere, so it is not here. The check word builds this from its pinned folder's
/// rows and listing (kernel/src/check.rs, python_declared) and writes the step's listing document itself.
pub struct PyDeclared {
    pub made: Vec<u8>,
    pub declaration: Vec<u8>,
    pub notes: crate::trunk::declared_form::Notes,
    pub rows_sha256: Option<String>,
    pub listing_sha256: Option<String>,
}

/// The facts entry's work on the Python line of the word handed, after its reads and holds: the driver's records of
/// the stopped lists, as on the first line. The word's own list of steps is the table's; a word the table does not
/// hold is the entry's stop for a word whose unit is not built, before any file is parsed. Each refusal is one line:
/// the load's, the driver's, the table's and the evaluator's after the entry's word; the entry's own for a run whose
/// first stage refused a file; the entry's own for a `.py` file whose outcome it cannot draw (`py_files`); or the
/// entry's own for an output that cannot be written.
#[allow(clippy::too_many_arguments)]
pub fn run_source(
    word: &str,
    snapshot: &[u8],
    declaration: &[u8],
    declared: PyDeclared,
    bundle: PyBundle,
    list: &[Entry],
    served: bool,
    rules: Option<Vec<u8>>,
    table: &[u8],
    words: &[Entry],
    outputs: &Outputs,
) -> Result<Vec<Stopped>, Fail> {
    let (stopped, _) = run_source_with_outputs(
        word, snapshot, declaration, declared, bundle, list, served, rules, table, words, outputs, false,
    )?;
    Ok(stopped)
}

/// A document paired with the exact bytes and digest written by the facts stage.
pub(crate) struct StagedFacts {
    pub(crate) bytes: Vec<u8>,
    pub(crate) items: Vec<crate::json::Value>,
    pub(crate) sha256: String,
}

#[allow(clippy::too_many_arguments)]
pub(crate) fn run_source_with_outputs(
    word: &str,
    snapshot: &[u8],
    declaration: &[u8],
    declared: PyDeclared,
    bundle: PyBundle,
    list: &[Entry],
    served: bool,
    rules: Option<Vec<u8>>,
    table: &[u8],
    words: &[Entry],
    outputs: &Outputs,
    keep_document: bool,
) -> Result<(Vec<Stopped>, Option<StagedFacts>), Fail> {
    if matches!(word, EXPRESS | NEXTJS) {
        let steps = if word == NEXTJS { crate::nextjs::STEPS } else { crate::express::STEPS };
        let input = Input::Express {
            sources: crate::json::parse_unique(snapshot)
                .map_err(|_| Fail("facts: snapshot: invalid JavaScript sources document".into()))?,
            declaration: crate::json::parse_unique(&declared.made)
                .map_err(|_| Fail("facts: declaration: invalid JavaScript declaration".into()))?,
        };
        let rule_sets: Vec<Vec<u8>> = rules.into_iter().collect();
        let (document, stopped, items) = crate::trunk::driver::drive_with_document(
            list, served, &rule_sets, words, table, "javascript", FactOrder::Maker, &[steps], &input, &Caps::new(),
        ).map_err(|line| Fail(format!("facts: {line}")))?;
        drop(input);
        let sums = PyNames {
            made_sha256: crate::sha256::hex(&declared.made),
            rows_sha256: declared.rows_sha256, listing_sha256: declared.listing_sha256,
        };
        let items = keep_document.then_some(items);
        let sha256 = crate::sha256::hex(&document);
        write_both(outputs, &document, &names(&sha256, list, &rule_sets, snapshot, declaration, Some(&sums)))?;
        return Ok((stopped, items.map(|items| StagedFacts { bytes: document, items, sha256 })));
    }
    let own = python_steps(word).ok_or_else(|| not_built(word))?;
    let caps = python_caps(&bundle.caps)?;
    // the load is handed the made form, and the snapshot schema table where one is handed under its own name
    let wire = snapshot;
    let unpacked = semantic_snapshot(wire, Some(declaration))?;
    let snapshot = unpacked.as_ref();
    let schema_table = bundle.tables.get(crate::k2::schema::TABLE_NAME).map(Vec::as_slice);
    let loaded = crate::k2::load_held(snapshot, &declared.made, schema_table)
        .map_err(|Fail(line)| Fail(format!("facts: {line}")))?;
    // no file is drawn where the first stage refused a file
    if let Some(first) = loaded.parse_refusals.first() {
        return Err(Fail(first_stage_refused_line(first, loaded.parse_refusals.len())));
    }
    // each file's word from the snapshot or the first stage's gap, never the passing word for a file not read
    let files = py_files(snapshot, &loaded)?;
    let input = Input::Py(PyInput {
        files,
        loaded,
        declaration: declared.declaration,
        declaration_made: declared.made.clone(),
        declaration_notes: declared.notes,
        tables: bundle.tables,
        record: bundle.record,
        pinned_interpreter_release: bundle.pinned_interpreter_release,
        entries: Entries::Handed(listed_for_declaration(snapshot, Some(declaration))?),
        walk_left_out: walk_left_out(snapshot)?,
    });
    drop(unpacked);
    // the syntax half's steps, then the word's own profile's from the table, and no other profile's
    let steps: &[&[step::Entry]] = &[crate::pysyn::STEPS, own];
    let rule_sets: Vec<Vec<u8>> = rules.into_iter().collect();
    let (document, stopped, items) = crate::trunk::driver::drive_with_document(
        list,
        served,
        &rule_sets,
        words,
        table,
        language(Stage::Python),
        if word == FLASK { FactOrder::KindThenId } else { FactOrder::Maker },
        steps,
        &input,
        &caps,
    )
    .map_err(|line| Fail(format!("facts: {line}")))?;
    drop(input);
    let sums = PyNames {
        made_sha256: crate::sha256::hex(&declared.made),
        rows_sha256: declared.rows_sha256,
        listing_sha256: declared.listing_sha256,
    };
    // the names record's `declaration_sha256` is made from the bytes as handed, a leading mark among them, and not
    // from the input's member `declaration`
    let items = keep_document.then_some(items);
    let sha256 = crate::sha256::hex(&document);
    let names = names(&sha256, list, &rule_sets, wire, declaration, Some(&sums));
    write_both(outputs, &document, &names)?;
    Ok((stopped, items.map(|items| StagedFacts { bytes: document, items, sha256 })))
}

/// The Python line's three members of the names record more than the first line's: the made form's sha256, and the
/// sha256 of the declaration rows file and of the declaration listing file handed, each null where none was handed.
struct PyNames {
    made_sha256: String,
    rows_sha256: Option<String>,
    listing_sha256: Option<String>,
}

/// The names record: one JSON object, keys sorted, no space, ASCII, one trailing newline. On the Python line it
/// carries, at their places in the order of keys, `declaration_listing_sha256`, `declaration_made_sha256` and
/// `declaration_rows_sha256`; on the first line (`py` none) it has none of the three, and its bytes are as before.
fn names(
    document_sha256: &str,
    list: &[Entry],
    rule_sets: &[Vec<u8>],
    snapshot: &[u8],
    declaration: &[u8],
    py: Option<&PyNames>,
) -> Vec<u8> {
    let vocabulary: Vec<String> = list.iter().map(|e| ascii(&e.sha256)).collect();
    let rules: Vec<String> = rule_sets.iter().map(|r| ascii(&crate::sha256::hex(r))).collect();
    let or_null = |s: &Option<String>| s.as_deref().map_or("null".to_string(), ascii);
    let mut out = String::new();
    out.push('{');
    if let Some(py) = py {
        out.push_str("\"declaration_listing_sha256\":");
        out.push_str(&or_null(&py.listing_sha256));
        out.push_str(",\"declaration_made_sha256\":");
        out.push_str(&ascii(&py.made_sha256));
        out.push_str(",\"declaration_rows_sha256\":");
        out.push_str(&or_null(&py.rows_sha256));
        out.push(',');
    }
    out.push_str("\"declaration_sha256\":");
    out.push_str(&ascii(&crate::sha256::hex(declaration)));
    out.push_str(",\"document_sha256\":");
    out.push_str(&ascii(document_sha256));
    out.push_str(",\"rules\":[");
    out.push_str(&rules.join(","));
    out.push_str("],\"schema\":");
    out.push_str(&ascii(NAMES_SCHEMA));
    out.push_str(",\"snapshot_sha256\":");
    out.push_str(&ascii(&crate::sha256::hex(snapshot)));
    out.push_str(",\"vocabulary\":[");
    out.push_str(&vocabulary.join(","));
    out.push_str("]}\n");
    out.into_bytes()
}

/// A string as a JSON string of ASCII only: the short escapes, and every other character outside 0x20..=0x7e as
/// `\uXXXX` lowercase, a character above U+FFFF as its surrogate pair.
fn ascii(s: &str) -> String {
    let mut out = String::from("\"");
    for c in s.chars() {
        match c {
            '"' => out.push_str("\\\""),
            '\\' => out.push_str("\\\\"),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            '\t' => out.push_str("\\t"),
            '\u{08}' => out.push_str("\\b"),
            '\u{0c}' => out.push_str("\\f"),
            c if ('\u{20}'..='\u{7e}').contains(&c) => out.push(c),
            c => {
                let mut units = [0u16; 2];
                for u in c.encode_utf16(&mut units).iter() {
                    out.push_str(&format!("\\u{u:04x}"));
                }
            }
        }
    }
    out.push('"');
    out
}

/// A path with `.tmp` after it.
fn tmp(path: &OsString) -> PathBuf {
    let mut t = path.clone();
    t.push(".tmp");
    PathBuf::from(t)
}

/// Both `.tmp` files written, then each renamed over its output; on a failure every `.tmp` file and every output
/// already renamed in this run is removed, and the line names the output that failed.
fn write_both(outputs: &Outputs, document: &[u8], names: &[u8]) -> Result<(), Fail> {
    let out = PathBuf::from(&outputs.out);
    let names_out = PathBuf::from(&outputs.names_out);
    let out_tmp = tmp(&outputs.out);
    let names_tmp = tmp(&outputs.names_out);
    let cannot = |word: &str| Fail(format!("facts: {word}: cannot be written"));
    if std::fs::write(&out_tmp, document).is_err() {
        let _ = std::fs::remove_file(&out_tmp);
        return Err(cannot("out"));
    }
    if std::fs::write(&names_tmp, names).is_err() {
        let _ = std::fs::remove_file(&out_tmp);
        let _ = std::fs::remove_file(&names_tmp);
        return Err(cannot("names-out"));
    }
    if std::fs::rename(&out_tmp, &out).is_err() {
        let _ = std::fs::remove_file(&out_tmp);
        let _ = std::fs::remove_file(&names_tmp);
        return Err(cannot("out"));
    }
    if std::fs::rename(&names_tmp, &names_out).is_err() {
        let _ = std::fs::remove_file(&names_tmp);
        let _ = std::fs::remove_file(&out);
        return Err(cannot("names-out"));
    }
    Ok(())
}

#[cfg(test)]
mod first_stage_refused_tests {
    use super::*;

    fn obj(pairs: &[(&str, &str)]) -> Value {
        Value::Obj(pairs.iter().map(|(k, v)| ((*k).to_string(), Value::Str((*v).to_string()))).collect())
    }

    #[test]
    fn syntax_error_keeps_prefix_and_avoids_duplicate_path() {
        let r = obj(&[("path", "app/views.py"), ("actual", "invalid syntax at app/views.py:42")]);
        let line = first_stage_refused_line(&r, 1);
        assert_eq!(line, format!("{FIRST_STAGE_REFUSED}: invalid syntax at app/views.py:42"));
    }

    #[test]
    fn value_error_includes_path_msg_and_extra_count() {
        let r = obj(&[("path", "pkg/mod.py"), ("actual", "bad\nvalue\tchar")]);
        let line = first_stage_refused_line(&r, 3);
        assert_eq!(line, format!("{FIRST_STAGE_REFUSED}: pkg/mod.py: bad value char (+2 more)"));
    }

    #[test]
    fn empty_refusal_falls_back_to_plain_prefix() {
        let r = obj(&[]);
        assert_eq!(first_stage_refused_line(&r, 1), FIRST_STAGE_REFUSED);
    }
}
