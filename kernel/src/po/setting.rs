//! The maker of po.setting, step 10: one fact a setting of the closed list `NAMES`, always written, in the list's
//! order. It reads a setting as the served reader reads it (its `read_setting`): the snapshot's `pg_settings` row
//! first, where the section is read whole; then the server's command line; then the two settings files. Each fact
//! says which of these gave the value, or why none did.
//!
//! `name`: the setting, a word of `NAMES`. `value`: the value's text as sent (a JSON number by its written text, a
//! JSON boolean as `true` or `false`), or null where none was read. `source`: `pg_settings_row`, `command_line`,
//! `conf_line` or `not_read`. `not_read`, the first that applies: `read` where a value was read; `row_withheld`
//! where the row's `setting` is the collector's withheld-value marker (a text that begins `<withheld` or
//! `[collect_pg:`, blanks at its start aside); `value_not_text` where the value is null, a list or an object;
//! `conf_withheld` where a settings file's line gives that marker; `conf_not_read_whole` where a settings file is
//! handed and is not read whole by the tree's reading of the files (the side file saw it whole and every
//! `include_dir` folder empty, no `include` line, every line of the name read: pd/rep/mod.rs, `seen_whole`,
//! `conf_values`, `dirs_cleared`); `command_line_not_read` where the command line does not set it and a place it is
//! read from was not read (the file not handed or no JSON object, `settings_from_command_line` or
//! `postmaster_opts.argv` absent, null, the empty text or no list); `conf_not_handed` where `raw/postgresql.conf` is
//! not handed; `no_value` otherwise.
//!
//! `section`, the same on every fact: the state of the snapshot's `pg_settings` section, as the served reader's
//! section gate tells it (`gate`): `snapshot_unread`, `views_unknown`, `view_unreadable`, `absent`, `not_list`,
//! `row_not_object`, `column_absent`, `name_twice`; then, the snapshot read, the collector's word for the section where
//! it is not whole, read from the side file's entries item keyed `pg_settings` against the list (listed.rs):
//! `entries_unread`, `not_listed`, `twice`, `declared_absent`, `unreadable`, `missing`, `unsupported`, `other`,
//! `empty_beside_rows`, `observed_beside_none`, `rows_differ`; else `complete`. Only a `complete` section gives a row.
//!
//! `truth`: `on` or `off` where a value was read, by the served reader's reading of a boolean setting (`truthy`: the
//! text, blanks and single quotes at both ends taken off, in lower case, is one of `on`, `true`, `yes`, `1`, `t`, `y`);
//! `not_read` where none was. It is written for every setting; a rule reads it of a boolean setting alone.
//!
//! The row's own columns, where `source` is `pg_settings_row` (each `no_row` or null otherwise): `row_source`,
//! the row's `source`: `configuration_file`, `command_line`, `default`, or `other` for any other value (the served
//! reader folds `other` into `default`: this kind keeps them apart). `row_file`, the last name of the row's
//! `sourcefile` path: `postgresql_conf`, `postgresql_auto_conf`; `not_applicable` where it is null or the empty text
//! (or the name `none`) and `row_source` is not `configuration_file`; `unavailable` otherwise. `row_line`, the row's
//! `sourceline` where it is an integer as written from 0 to 100000, null otherwise (the served reader writes 0 there).
//! `pending_restart`: `true` or `false` where the row's `pending_restart` is a JSON boolean, `not_boolean` otherwise.

use super::{Node, get};
use crate::json::Value;
use crate::pd::rep;
use crate::trunk::step::{Handed, Made, PoInput, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "po.setting";

/// The kind's operands, in order.
pub(super) const OPERANDS: [&str; 10] =
    ["name", "value", "source", "not_read", "section", "truth", "row_source", "row_file", "row_line", "pending_restart"];

/// The settings read, a closed list in code: the five the served reader's TLS machine reads (M3), and those its CVE
/// preconditions and the listener read.
pub(super) const NAMES: [&str; 9] = [
    "ssl",
    "ssl_cert_file",
    "ssl_key_file",
    "ssl_ca_file",
    "ssl_min_protocol_version",
    "wal_level",
    "shared_preload_libraries",
    "scram_iterations",
    "listen_addresses",
];

/// The columns of `pg_settings` the served reader's section gate holds every row to, each with whether it may be null.
const SETTINGS_COLUMNS: [(&str, bool); 9] = [
    ("name", false),
    ("setting", false),
    ("unit", true),
    ("source", false),
    ("sourcefile", true),
    ("sourceline", true),
    ("boot_val", true),
    ("reset_val", true),
    ("pending_restart", false),
];

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &OPERANDS)?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let sidecar = super::object(&p.sidecar);
    let command = super::object(&p.command_line);
    let rows = settings_rows(snapshot.as_deref(), sidecar.as_deref());
    let section = match rows {
        Ok(_) => "complete",
        Err(word) => word,
    };
    let word = |w: &str| Value::Str(w.to_string());
    Ok(NAMES
        .iter()
        .map(|name| {
            let r = read(p, sidecar.as_deref(), command.as_deref(), rows, name);
            let row = r.row.as_ref();
            Made {
                kind: KIND.to_string(),
                status: Status::Known,
                values: vec![
                    word(name),
                    r.value.clone().map_or(Value::Null, Value::Str),
                    word(r.source),
                    word(r.not_read),
                    word(section),
                    word(truth(r.value.as_deref(), r.source == "pg_settings_row")),
                    word(row.map_or("no_row", |w| w.source)),
                    word(row.map_or("no_row", |w| w.file)),
                    row.and_then(|w| w.line.clone()).map_or(Value::Null, Value::Int),
                    word(row.map_or("no_row", |w| w.pending)),
                ],
            }
        })
        .collect())
}

/// The snapshot's `pg_settings` rows where the section gate reads the section whole and the collector's word reads
/// it whole beside them (`whole_gate`); its word otherwise.
pub(super) fn settings_rows<'a>(
    snapshot: Option<&'a [(String, Node)]>,
    sidecar: Option<&[(String, Node)]>,
) -> Result<&'a [Node], &'static str> {
    whole_gate(snapshot, sidecar, "pg_settings", "pg_settings", &SETTINGS_COLUMNS, Some("name"))
}

/// THE SECTION GATE (`gate`) and then THE WHOLE-LIST READING (listed.rs) of the side file's entries item keyed by the
/// section, against the rows the gate gave: the rows where both read the list whole; else the gate's word where the
/// snapshot is not read, and the collector's word where it is and that word is not `whole`.
pub(super) fn whole_gate<'a>(
    snapshot: Option<&'a [(String, Node)]>,
    sidecar: Option<&[(String, Node)]>,
    view: &str,
    key: &str,
    columns: &[(&str, bool)],
    unique: Option<&str>,
) -> Result<&'a [Node], &'static str> {
    let rows = gate(snapshot, view, key, columns, unique)?;
    match super::listed::word(sidecar, key, rows.len()) {
        super::listed::WHOLE => Ok(rows),
        word => Err(word),
    }
}

/// THE SECTION GATE of the served reader (its `_section_check` and `unique_gap`), for one section of the snapshot:
/// the section's rows where it is read whole; else the first word that applies: `snapshot_unread` where the snapshot
/// is not handed or does not read as a JSON object; `views_unknown` where its `collection` is no object or
/// `collection.unreadable_views` is absent or not a list of texts (the tree's ruling: only a list of texts names the
/// views not read; mod.rs, `schemas_word`); `view_unreadable` where that list holds the section's view; `absent`
/// where the snapshot has no member of the section's name; `not_list` where it is no list; then, row by row in the
/// list's order, `row_not_object` where a row is no object and `column_absent` where a row lacks a column of
/// `columns` or holds null in one that may not be null; then `name_twice` where two rows hold one value (one text,
/// or one number as written) at `unique`.
pub(super) fn gate<'a>(
    snapshot: Option<&'a [(String, Node)]>,
    view: &str,
    key: &str,
    columns: &[(&str, bool)],
    unique: Option<&str>,
) -> Result<&'a [Node], &'static str> {
    let Some(s) = snapshot else { return Err("snapshot_unread") };
    let views = match get(s, "collection") {
        Some(Node::Obj(c)) => match get(c, "unreadable_views") {
            Some(Node::Arr(a)) if a.iter().all(|v| v.as_str().is_some()) => a,
            _ => return Err("views_unknown"),
        },
        _ => return Err("views_unknown"),
    };
    if views.iter().any(|v| v.as_str() == Some(view)) {
        return Err("view_unreadable");
    }
    let rows = match get(s, key) {
        None => return Err("absent"),
        Some(Node::Arr(a)) => a.as_slice(),
        Some(_) => return Err("not_list"),
    };
    for row in rows {
        let Node::Obj(m) = row else { return Err("row_not_object") };
        for (column, nullable) in columns {
            match get(m, column) {
                None => return Err("column_absent"),
                Some(Node::Null) if !nullable => return Err("column_absent"),
                Some(_) => {}
            }
        }
    }
    if let Some(u) = unique {
        let keys: Vec<Option<String>> = rows
            .iter()
            .map(|r| match r.get(u) {
                Some(Node::Str(t)) => Some(format!("s{t}")),
                Some(Node::Num(t)) => Some(format!("n{t}")),
                _ => None,
            })
            .collect();
        if keys.iter().enumerate().any(|(i, k)| k.is_some() && keys[..i].contains(k)) {
            return Err("name_twice");
        }
    }
    Ok(rows)
}

/// The words of a `pg_settings` row's own columns.
pub(super) struct RowWords {
    pub(super) source: &'static str,
    pub(super) file: &'static str,
    pub(super) line: Option<String>,
    pub(super) pending: &'static str,
}

/// One setting as read: its value's text, its source's word, the word of why none was read, and, where a row gave
/// it, the row's words.
pub(super) struct Read {
    pub(super) value: Option<String>,
    pub(super) source: &'static str,
    pub(super) not_read: &'static str,
    pub(super) row: Option<RowWords>,
}

impl Read {
    fn of(value: Option<String>, source: &'static str, not_read: &'static str) -> Read {
        Read { value, source, not_read, row: None }
    }
    fn none(not_read: &'static str) -> Read {
        Read::of(None, "not_read", not_read)
    }
}

/// A value's text as sent: a text as written, a number by its written text, a boolean as `true` or `false`; none for
/// null, a list or an object.
fn text_of(v: &Node) -> Option<String> {
    match v {
        Node::Str(t) | Node::Num(t) => Some(t.clone()),
        Node::Bool(b) => Some(if *b { "true" } else { "false" }.to_string()),
        _ => None,
    }
}

/// The collector's withheld-value marker (the served reader's `withheld_value`).
fn withheld(t: &str) -> bool {
    let t = t.trim();
    t.starts_with("<withheld") || t.starts_with("[collect_pg:")
}

/// THE READ of one setting, in the served reader's order (module doc).
pub(super) fn read(
    p: &PoInput,
    sidecar: Option<&[(String, Node)]>,
    command: Option<&[(String, Node)]>,
    rows: Result<&[Node], &'static str>,
    name: &str,
) -> Read {
    if let Ok(rows) = rows
        && let Some(Node::Obj(m)) = rows.iter().rfind(|r| r.get("name").and_then(Node::as_str) == Some(name))
    {
        return match get(m, "setting").and_then(text_of) {
            Some(t) if withheld(&t) => Read::none("row_withheld"),
            Some(t) => Read { value: Some(t), source: "pg_settings_row", not_read: "read", row: Some(row_words(m)) },
            None => Read::none("value_not_text"),
        };
    }
    let from_command = command_value(command, name);
    if let Ok(Some(found)) = from_command {
        return match found {
            Some(t) => Read::of(Some(t), "command_line", "read"),
            None => Read::of(None, "command_line", "value_not_text"),
        };
    }
    match conf_read(p, sidecar, name) {
        Conf::Value(v) if withheld(&v) => Read::none("conf_withheld"),
        Conf::Value(v) => Read::of(Some(v), "conf_line", "read"),
        Conf::NotWhole => Read::none("conf_not_read_whole"),
        Conf::NoLine if from_command.is_err() => Read::none("command_line_not_read"),
        Conf::NoLine if super::handed(&p.postgresql_conf).is_none() => Read::none("conf_not_handed"),
        Conf::NoLine => Read::none("no_value"),
    }
}

/// The words of a row's own columns (module doc).
fn row_words(m: &[(String, Node)]) -> RowWords {
    let source = match get(m, "source").and_then(Node::as_str) {
        Some("configuration file") => "configuration_file",
        Some("command line") => "command_line",
        Some("default") => "default",
        _ => "other",
    };
    // the served reader's base_name: null or the empty text is `none`; else the last name of the path
    let base = match get(m, "sourcefile") {
        None | Some(Node::Null) => Some("none".to_string()),
        Some(Node::Str(t)) if t.is_empty() => Some("none".to_string()),
        Some(Node::Str(t)) => t.rsplit(['/', '\\']).next().map(str::to_string),
        Some(Node::Num(t)) => Some(t.clone()),
        Some(_) => None,
    };
    let file = match base.as_deref() {
        Some("postgresql.conf") => "postgresql_conf",
        Some("postgresql.auto.conf") => "postgresql_auto_conf",
        Some("none") if source != "configuration_file" => "not_applicable",
        _ => "unavailable",
    };
    let line = match get(m, "sourceline") {
        Some(Node::Num(t)) if !t.is_empty() && t.len() <= 6 && t.bytes().all(|b| b.is_ascii_digit()) => {
            let c = super::canonical(t);
            if c.len() < 6 || c == "100000" { Some(c) } else { None }
        }
        _ => None,
    };
    let pending = match get(m, "pending_restart") {
        Some(Node::Bool(true)) => "true",
        Some(Node::Bool(false)) => "false",
        _ => "not_boolean",
    };
    RowWords { source, file, line, pending }
}

/// The word of `truth` (module doc). A value from a pg_settings row (`from_row`) is the server's own `on` or `off`
/// and is read as the served reader reads it. Any other value (a settings file's line, the command line) is the text
/// as written, read as the server's parse_bool reads it (src/backend/utils/adt/bool.c at REL_17_0): blanks and then
/// single quotes at both ends taken off, in any case, a prefix of `true` or `yes` (one sign or more) or `on` or `1`
/// reads `on`; a prefix of `false` or `no`, or `of`, `off`, or `0` reads `off`; any other text `not_boolean`, never
/// `off`.
pub(super) fn truth(value: Option<&str>, from_row: bool) -> &'static str {
    let Some(t) = value else { return "not_read" };
    let t = t.trim().trim_matches('\'').to_ascii_lowercase();
    if from_row {
        return if ["on", "true", "yes", "1", "t", "y"].contains(&t.as_str()) { "on" } else { "off" };
    }
    let prefix = |of: &str| !t.is_empty() && of.starts_with(t.as_str());
    match t.as_str() {
        "on" | "1" => "on",
        "of" | "off" | "0" => "off",
        _ if t.starts_with('t') && prefix("true") => "on",
        _ if t.starts_with('y') && prefix("yes") => "on",
        _ if t.starts_with('f') && prefix("false") => "off",
        _ if t.starts_with('n') && prefix("no") => "off",
        _ => "not_boolean",
    }
}

/// THE COMMAND LINE's value of a setting, as the served reader reads it (its `command_line_setting`): the last row of
/// `settings_from_command_line` that is an object whose `name` is the setting's and that has a `setting` (its text,
/// or none within where it is no text); else the last of `postmaster_opts.argv` (from its second item) that sets it:
/// `-c name=value`, `-cname=value`, `--name=value` (the name, blanks at both ends taken off, in lower case and `-`
/// read as `_`; the value, blanks and then single quotes at both ends taken off), `-h ADDR` (listen_addresses),
/// `-i` (listen_addresses `*`) or `-l` (ssl `on`). `Ok(None)` where the command line is read and does not set it;
/// `Err` where it does not set it and a place it is read from was not read: the file not handed or no JSON object,
/// or either key absent, null, the empty text or no list.
fn command_value(command: Option<&[(String, Node)]>, name: &str) -> Result<Option<Option<String>>, ()> {
    let Some(c) = command else { return Err(()) };
    fn list<'a>(v: Option<&'a Node>, gap: &mut bool) -> &'a [Node] {
        match v {
            Some(Node::Arr(a)) => a.as_slice(),
            _ => {
                *gap = true;
                &[]
            }
        }
    }
    let mut gap = false;
    let entries = list(get(c, "settings_from_command_line"), &mut gap);
    let mut found: Option<Option<String>> = None;
    for e in entries {
        if let Node::Obj(m) = e
            && get(m, "name").and_then(Node::as_str) == Some(name)
            && let Some(s) = get(m, "setting")
        {
            found = Some(text_of(s));
        }
    }
    if found.is_some() {
        return Ok(found);
    }
    let argv = list(get(c, "postmaster_opts").and_then(|o| o.get("argv")), &mut gap);
    let text = |i: usize| argv.get(i).and_then(text_of).unwrap_or_default();
    let mut index = 1;
    while index < argv.len() {
        let item = text(index);
        let mut pair = None;
        if item == "-c" && index + 1 < argv.len() {
            pair = Some(text(index + 1));
            index += 1;
        } else if (item.starts_with("-c") && item.chars().count() > 2) || (item.starts_with("--") && item.contains('=')) {
            pair = Some(item[2..].to_string());
        } else if item == "-h" {
            if index + 1 < argv.len() {
                if name == "listen_addresses" {
                    found = Some(Some(text(index + 1)));
                }
                index += 1;
            }
        } else if item == "-i" && name == "listen_addresses" {
            found = Some(Some("*".to_string()));
        } else if item == "-l" && name == "ssl" {
            found = Some(Some("on".to_string()));
        }
        if let Some((key, value)) = pair.as_deref().and_then(|p| p.split_once('='))
            && key.trim().to_lowercase().replace('-', "_") == name
        {
            found = Some(Some(value.trim().trim_matches('\'').to_string()));
        }
        index += 1;
    }
    if found.is_none() && gap { Err(()) } else { Ok(found) }
}

/// A setting as the two settings files give it.
enum Conf {
    /// The last line that sets it, the auto file read last.
    Value(String),
    /// Each handed file is read whole and no line sets it.
    NoLine,
    /// A handed file is not read whole.
    NotWhole,
}

/// The side file's entries, each its target, status, kind and via (the empty text where not a text), as the tree's
/// reading of the settings files takes them (pd/rep/mod.rs, `sidecar_entries`).
fn sidecar_entries(sidecar: Option<&[(String, Node)]>) -> Vec<[String; 4]> {
    let Some(Node::Arr(list)) = sidecar.and_then(|s| get(s, "entries")) else { return Vec::new() };
    list.iter()
        .filter_map(|e| match e {
            Node::Obj(m) => {
                let t = |k: &str| get(m, k).and_then(Node::as_str).unwrap_or_default().to_string();
                Some([t("target"), t("status"), t("kind"), t("via")])
            }
            _ => None,
        })
        .collect()
}

/// The settings files' value of a setting: each handed file read whole by the tree's reading (pd/rep/mod.rs,
/// `seen_whole`, `conf_values`, `dirs_cleared`), `postgresql.conf` then `postgresql.auto.conf`, the last line winning.
fn conf_read(p: &PoInput, sidecar: Option<&[(String, Node)]>, name: &str) -> Conf {
    let entries = sidecar_entries(sidecar);
    let mut last = None;
    for (file, path) in [(&p.postgresql_conf, "raw/postgresql.conf"), (&p.postgresql_auto_conf, "raw/postgresql.auto.conf")] {
        let Some(bytes) = super::handed(file) else { continue };
        let mut dirs = Vec::new();
        if !rep::seen_whole(&entries, path)
            || !rep::conf_values(bytes, name, &mut last, &mut dirs)
            || !rep::dirs_cleared(&entries, path, &dirs)
        {
            return Conf::NotWhole;
        }
    }
    last.map_or(Conf::NoLine, Conf::Value)
}

#[cfg(test)]
pub(super) mod tests {
    use crate::eval::kinds::KindList;
    use crate::json::Value;
    use crate::trunk::step::{Input, Optional, PoInput};

    /// The checked list of the two kinds of this family, with their operands' names alone: `known` reads no more.
    pub(in crate::po) fn kinds() -> KindList {
        use crate::eval::kinds::{KindDecl, KindFile, Operand, OperandType, Sort, Writer};
        let operand = |name: &str| Operand {
            name: name.to_string(),
            ty: OperandType::String,
            nullable: true,
            words: None,
            sort: Sort::Value,
            copy_of: None,
            names: None,
            kind_operand: None,
            construct_kind_operand: None,
            construct_extent_operand: None,
            construct_ground_operand: None,
            work: Vec::new(),
        };
        let kinds: [(&str, &[&str]); 2] =
            [("po.setting", &super::OPERANDS), ("po.tls_doc", &super::super::tls_doc::OPERANDS)];
        let decl = |(id, names): &(&str, &[&str])| KindDecl {
            id: id.to_string(),
            lean: String::new(),
            writer: Writer::FactMaker,
            operands: names.iter().map(|n| operand(n)).collect(),
            listing: crate::eval::lookup::Listing::Source,
            lookups: Vec::new(),
            empty: None,
        };
        KindList {
            files: vec![KindFile {
                name: "po".to_string(),
                prefixes: vec!["po".to_string()],
                lean: None,
                max_id_length: None,
                kinds: kinds.iter().map(decl).collect(),
                constructs: Vec::new(),
                sha256: String::new(),
                migration_only: false,
            }],
        }
    }

    /// A planted bundle: each file as a text, or not handed where none.
    #[derive(Default, Clone)]
    pub(in crate::po) struct Bundle {
        pub snapshot: Option<String>,
        pub sidecar: Option<String>,
        pub timing: Option<String>,
        pub command_line: Option<String>,
        pub conf: Option<String>,
        pub auto: Option<String>,
    }

    /// Each fact the step makes of a planted bundle, its values as texts (`null` for null), space between. Where the
    /// bundle plants no side file, the collector's whole word for each section the snapshot lists is planted
    /// (listed.rs, `whole_side`), so that these tests read the snapshot; the side file's cases are planted in
    /// whole_list_tests.rs.
    pub(in crate::po) fn made(step: crate::trunk::step::Step, b: &Bundle) -> Vec<String> {
        let o = |t: &Option<String>| match t {
            Some(t) => Optional::Handed(t.as_bytes().to_vec()),
            None => Optional::NotHanded,
        };
        let keys = ["pg_settings", "pg_db_role_setting", "pg_file_settings"];
        let sidecar = b.sidecar.clone().or_else(|| super::super::listed::whole_side(b.snapshot.as_deref(), &keys));
        let input = Input::Po(PoInput {
            roster: Vec::new(),
            snapshot: o(&b.snapshot),
            sidecar: o(&sidecar),
            timing: o(&b.timing),
            command_line: o(&b.command_line),
            declaration: Optional::NotHanded,
            clients: Optional::NotHanded,
            pg_hba_conf: Optional::NotHanded,
            postgresql_conf: o(&b.conf),
            postgresql_auto_conf: o(&b.auto),
        });
        let kinds = kinds();
        let caps = std::collections::BTreeMap::new();
        let given = crate::trunk::step::Handed { input: &input, kinds: &kinds, caps: &caps, made: &[], prepared: &[] };
        step(&given)
            .ok()
            .expect("the maker does not stop")
            .iter()
            .map(|m| {
                let v: Vec<String> = m
                    .values
                    .iter()
                    .map(|v| match v {
                        Value::Str(t) | Value::Int(t) => t.clone(),
                        Value::Null => "null".to_string(),
                        _ => panic!("a value of another type"),
                    })
                    .collect();
                v.join(" ")
            })
            .collect()
    }

    /// A snapshot whose `pg_settings` is the given list text, every view read.
    pub(in crate::po) fn snap(rows: &str) -> Option<String> {
        Some(format!(r#"{{"collection":{{"role":"assure","unreadable_views":[]}},"pg_settings":{rows}}}"#))
    }

    /// A whole `pg_settings` row.
    pub(in crate::po) fn row(name: &str, setting: &str, source: &str, file: &str, line: &str, pending: &str) -> String {
        format!(r#"{{"name":"{name}","setting":{setting},"unit":null,"source":{source},"sourcefile":{file},"sourceline":{line},"boot_val":null,"reset_val":null,"pending_restart":{pending}}}"#)
    }

    /// The fact of one setting.
    fn of(b: &Bundle, name: &str) -> String {
        made(super::make, b).into_iter().find(|l| l.split(' ').next() == Some(name)).expect("a fact of the setting")
    }

    /// The command line that sets nothing, every place read.
    const QUIET: &str = r#"{"settings_from_command_line":[],"postmaster_opts":{"argv":["/usr/bin/postgres"]}}"#;

    #[test]
    fn every_setting_of_the_list_has_one_fact_in_order() {
        let b = Bundle::default();
        let names: Vec<String> =
            made(super::make, &b).iter().map(|l| l.split(' ').next().unwrap().to_string()).collect();
        assert_eq!(names, super::NAMES);
        // nothing handed: no section, no command line, no file
        assert_eq!(of(&b, "ssl"), "ssl null not_read command_line_not_read snapshot_unread not_read no_row no_row null no_row");
    }

    #[test]
    fn a_whole_row_gives_the_value_and_its_columns() {
        let rows = format!(
            "[{},{}]",
            row("ssl", r#""on""#, r#""configuration file""#, r#""/etc/postgresql/16/main/postgresql.conf""#, "103", "false"),
            row("wal_level", r#""logical""#, r#""default""#, "null", "null", "true")
        );
        let b = Bundle { snapshot: snap(&rows), ..Default::default() };
        assert_eq!(
            of(&b, "ssl"),
            "ssl on pg_settings_row read complete on configuration_file postgresql_conf 103 false"
        );
        assert_eq!(of(&b, "wal_level"), "wal_level logical pg_settings_row read complete off default not_applicable null true");
        // a setting no row names, and nothing else handed
        assert_eq!(
            of(&b, "scram_iterations"),
            "scram_iterations null not_read command_line_not_read complete not_read no_row no_row null no_row"
        );
    }

    #[test]
    fn the_row_columns_keep_their_odd_forms_apart() {
        let rows = format!(
            "[{},{},{},{}]",
            row("ssl", "true", r#""user""#, r#""postgresql.auto.conf""#, "100001", r#""f""#),
            row("ssl_cert_file", r#""server.crt""#, r#""configuration file""#, "null", "100000", "false"),
            row("ssl_key_file", r#"" <withheld: value>""#, r#""default""#, "null", "0", "false"),
            row("wal_level", "[1]", r#""default""#, "null", "0", "false")
        );
        let b = Bundle { snapshot: snap(&rows), command_line: Some(QUIET.to_string()), ..Default::default() };
        assert_eq!(of(&b, "ssl"), "ssl true pg_settings_row read complete on other postgresql_auto_conf null not_boolean");
        assert_eq!(
            of(&b, "ssl_cert_file"),
            "ssl_cert_file server.crt pg_settings_row read complete off configuration_file unavailable 100000 false"
        );
        assert_eq!(of(&b, "ssl_key_file"), "ssl_key_file null not_read row_withheld complete not_read no_row no_row null no_row");
        assert_eq!(of(&b, "wal_level"), "wal_level null not_read value_not_text complete not_read no_row no_row null no_row");
    }

    #[test]
    fn the_section_gate_tells_each_cause_apart() {
        let good = row("ssl", r#""on""#, r#""default""#, "null", "null", "false");
        let section = |s: Option<String>| {
            let b = Bundle { snapshot: s, command_line: Some(QUIET.to_string()), ..Default::default() };
            of(&b, "ssl").split(' ').nth(4).unwrap().to_string()
        };
        assert_eq!(section(Some("[]".into())), "snapshot_unread");
        assert_eq!(section(Some(format!(r#"{{"pg_settings":[{good}]}}"#))), "views_unknown");
        assert_eq!(section(Some(format!(r#"{{"collection":{{"unreadable_views":[7]}},"pg_settings":[{good}]}}"#))), "views_unknown");
        assert_eq!(
            section(Some(format!(r#"{{"collection":{{"unreadable_views":["pg_settings"]}},"pg_settings":[{good}]}}"#))),
            "view_unreadable"
        );
        assert_eq!(section(Some(r#"{"collection":{"unreadable_views":[]}}"#.into())), "absent");
        assert_eq!(section(snap("{}")), "not_list");
        assert_eq!(section(snap(&format!("[{good},1]"))), "row_not_object");
        assert_eq!(section(snap(r#"[{"name":"ssl","setting":"on"}]"#)), "column_absent");
        assert_eq!(section(snap(&format!("[{}]", row("ssl", r#""on""#, "null", "null", "null", "false")))), "column_absent");
        assert_eq!(section(snap(&format!("[{good},{good}]"))), "name_twice");
        assert_eq!(section(snap("[]")), "complete");
        // a section not read gives no row, and the value is read from the command line
        let b = Bundle {
            snapshot: snap(&format!("[{good},{good}]")),
            command_line: Some(r#"{"settings_from_command_line":[],"postmaster_opts":{"argv":["postgres","-l"]}}"#.into()),
            ..Default::default()
        };
        assert_eq!(of(&b, "ssl"), "ssl on command_line read name_twice on no_row no_row null no_row");
    }

    #[test]
    fn the_command_line_is_read_as_the_served_reader_reads_it() {
        let cl = |t: &str| Bundle { snapshot: snap("[]"), command_line: Some(t.to_string()), ..Default::default() };
        let value = |b: &Bundle, n: &str| {
            let l = of(b, n);
            let v: Vec<&str> = l.split(' ').collect();
            format!("{} {} {}", v[1], v[2], v[3])
        };
        let b = cl(r#"{"settings_from_command_line":[{"name":"wal_level","setting":"replica"},{"name":"wal_level","setting":"logical"}],"postmaster_opts":{"argv":["postgres","-c","wal_level=minimal"]}}"#);
        assert_eq!(value(&b, "wal_level"), "logical command_line read");
        let b = cl(r#"{"settings_from_command_line":[],"postmaster_opts":{"argv":["postgres","-c","Shared-Preload_Libraries = 'pg_stat_statements'","-cssl=off","--ssl_min_protocol_version=TLSv1.3","-h","db.example","-i"]}}"#);
        assert_eq!(value(&b, "shared_preload_libraries"), "pg_stat_statements command_line read");
        assert_eq!(value(&b, "ssl"), "off command_line read");
        assert_eq!(value(&b, "ssl_min_protocol_version"), "TLSv1.3 command_line read");
        // -h then -i: the last wins
        assert_eq!(value(&b, "listen_addresses"), "* command_line read");
        // the first item is the program, never read
        let b = cl(r#"{"settings_from_command_line":[],"postmaster_opts":{"argv":["-l"]}}"#);
        assert_eq!(value(&b, "ssl"), "null not_read conf_not_handed");
        // a place not read, and no value elsewhere
        let b = cl(r#"{"postmaster_opts":{"argv":["postgres"]}}"#);
        assert_eq!(value(&b, "ssl"), "null not_read command_line_not_read");
        let b = cl(r#"{"settings_from_command_line":null,"postmaster_opts":{"argv":["postgres","-l"]}}"#);
        assert_eq!(value(&b, "ssl"), "on command_line read");
        let b = cl(r#"{"settings_from_command_line":[],"postmaster_opts":{}}"#);
        assert_eq!(value(&b, "ssl"), "null not_read command_line_not_read");
        let b = cl(r#"{"settings_from_command_line":[{"name":"ssl","setting":null}],"postmaster_opts":{"argv":["postgres"]}}"#);
        assert_eq!(value(&b, "ssl"), "null command_line value_not_text");
    }

    #[test]
    fn the_settings_files_are_read_whole_or_not_at_all() {
        let side = |entries: &str| Some(format!(r#"{{"entries":[{entries}]}}"#));
        let whole = r#"{"target":"file:raw/postgresql.conf","status":"observed","kind":"file","via":""},{"target":"file:raw/postgresql.auto.conf","status":"observed","kind":"file","via":""}"#;
        let files = |s: Option<String>, conf: &str, auto: Option<&str>| Bundle {
            snapshot: snap("[]"),
            sidecar: s,
            command_line: Some(QUIET.to_string()),
            conf: Some(conf.to_string()),
            auto: auto.map(str::to_string),
            ..Default::default()
        };
        let value = |b: &Bundle, n: &str| {
            let l = of(b, n);
            let v: Vec<&str> = l.split(' ').collect();
            format!("{} {} {} {}", v[1], v[2], v[3], v[5])
        };
        let b = files(side(whole), "ssl = on\nscram_iterations = 4096 # x\n", Some("scram_iterations = '8192'\n"));
        assert_eq!(value(&b, "ssl"), "on conf_line read on");
        assert_eq!(value(&b, "scram_iterations"), "8192 conf_line read not_boolean");
        assert_eq!(value(&b, "wal_level"), "null not_read no_value not_read");
        // the side file did not see the files whole
        let b = files(None, "ssl = on\n", None);
        assert_eq!(value(&b, "ssl"), "null not_read conf_not_read_whole not_read");
        // an include line
        let b = files(side(whole), "include 'other.conf'\nssl = on\n", None);
        assert_eq!(value(&b, "ssl"), "null not_read conf_not_read_whole not_read");
        // an include_dir line whose folder the side file saw empty, and one it did not
        let dir = r#",{"target":"dir:conf.d","status":"observed_empty","kind":"directory","via":"raw/postgresql.conf:1 include_dir"}"#;
        let b = files(side(&format!("{whole}{dir}")), "include_dir 'conf.d'\nssl = on\n", None);
        assert_eq!(value(&b, "ssl"), "on conf_line read on");
        let b = files(side(whole), "include_dir 'conf.d'\nssl = on\n", None);
        assert_eq!(value(&b, "ssl"), "null not_read conf_not_read_whole not_read");
        // the collector's marker as a value
        let b = files(side(whole), "ssl_key_file = '<withheld: path>'\n", None);
        assert_eq!(value(&b, "ssl_key_file"), "null not_read conf_withheld not_read");
        // a row stands above every file
        let listed = r#",{"key":"pg_settings","status":"observed","rows":1}"#;
        let mut b = files(side(&format!("{whole}{listed}")), "ssl = off\n", None);
        b.snapshot = snap(&format!("[{}]", row("ssl", r#""on""#, r#""default""#, "null", "null", "false")));
        assert_eq!(value(&b, "ssl"), "on pg_settings_row read on");
    }
}
