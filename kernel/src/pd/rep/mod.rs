//! The physical replication group's maker of the declared PostgreSQL profile: one kind, pd.rep_doc, one fact a
//! document, and the group's own list of steps (`STEPS`, in the form of `pd::STEPS`). The group stands apart: no
//! entry of `pd::STEPS` is its, and its step reads no other step's facts. Every value is read from the profile's
//! input by ONE reading of this file (`Doc::read`), which the maker calls once a call; no state is kept between calls.
//!
//! The declaration, the snapshot and the sidecar file are read by the profile's own readings (`pd::declaration`,
//! `pd::snapshot`, `pd::sidecar`); the declared major by `pd::major_word`; the role list's word by `pd::role_list`.
//! Every operand is a closed word, never a null: a thing the maker could not read, or that the input does not state,
//! is a word of its own (`unread`, `absent`, `not_of_type`), never read as false, as empty or as a default value of
//! the server's. What each word says is the kinds file's and this file's; the rule set decides nothing the words do
//! not carry.

use crate::json::{self, Value};
use crate::trunk::step::{Entry, Handed, Made, PdInput, Stop};

mod rep_doc;

/// The step's name: a closed list in code, never taken from an input.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Name {
    RepDoc,
}

impl Name {
    /// The step's name as the driver's lines write it.
    pub const fn word(self) -> &'static str {
        match self {
            Name::RepDoc => "rep_doc",
        }
    }
}

/// The group's list of steps: one entry, which reads the input alone.
pub const STEPS: &[Entry] =
    &[Entry { name: Name::RepDoc.word(), module: "pd/rep/rep_doc.rs", step: rep_doc::make, reads: &[] }];

/// The four settings the group reads, by their names.
const KEEP: &str = "max_slot_wal_keep_size";
const COMMIT: &str = "synchronous_commit";
const SYNC: &str = "synchronous_standby_names";
const SSL: &str = "ssl";
const SETTINGS: [&str; 4] = [SSL, KEEP, SYNC, COMMIT];

/// A step's start: the kind is the one its code knows, and the input is the profile's.
fn start<'a>(given: &'a Handed, kind: &str, operands: &[&str]) -> Result<&'a PdInput, Stop> {
    super::known(given.kinds, kind, operands)?;
    super::input(given.input)
}

/// A made fact of a known status, every value a closed word.
fn made(kind: &str, words: &[&'static str]) -> Made {
    super::made(kind, words.iter().map(|w| Value::Str((*w).to_string())).collect())
}

/// What the group reads of one document, every member a closed word (the kinds file's words of pd.rep_doc).
pub struct Doc {
    /// The major's word, by the profile's one rule (`pd::major_word`; the server's reported major where the
    /// declaration holds none).
    pub major: &'static str,
    /// `read` where the snapshot is one JSON object with no key twice; `unread` otherwise.
    pub snapshot: &'static str,
    /// Whether each of the nine things a decided word needs is sent: the snapshot's `roles`, the access file, for
    /// each declared standby a channel of kind `primary_conninfo` of its role in the client channels file and its own
    /// key `primary_slot_name`, the snapshot's `replication_slots`, `pg_settings` and `pg_file_settings`, and both
    /// settings files (the last three taken as sent where neither settings file is handed and `pg_settings` gives each
    /// of the four settings `SETTINGS`): `seen`, `not_seen`; `unread` where the snapshot is not read, `standbys` is
    /// not `declared`, or the client channels file is handed and is not of its form.
    pub sources: &'static str,
    /// The declaration's `standbys`: `declared` (the key left out, or a list every member of which is an object);
    /// `not_of_type` (any other value, a null among them, or a member that is no object).
    pub standbys: &'static str,
    /// How many standbys are declared: `none`, `one`, `several`; `unread` where `standbys` is not `declared`.
    pub standby_count: &'static str,
    /// The declaration's `slot_creation_authority_declared` with `slot_creation_actor`.
    pub recreation: &'static str,
    /// The snapshot's role list's word (`pd::role_list`).
    pub roles: &'static str,
    /// The snapshot's `replication_slots`: `complete`, `unread`, `row_unread`.
    pub slots: &'static str,
    /// How many rows of it are physical slots: `none`, `one`, `several`; `unread` where `slots` is not `complete`.
    pub physical: &'static str,
    /// Whether a declared standby names the one physical slot by its `primary_slot_name`.
    pub consumer: &'static str,
    /// The first such standby's `standby_mode`.
    pub consumer_mode: &'static str,
    /// The setting `max_slot_wal_keep_size` in effect: `bounded`, `unbounded`, `unread`. A value read from the
    /// settings files is in effect only where the command line is handed, is one JSON object and does not set the
    /// setting (`names_setting`); `unread` otherwise. The same holds for `commit` and every setting of `SETTINGS`.
    pub keep: &'static str,
    /// The declaration's `unbounded_retention_declared`.
    pub unbounded: &'static str,
    /// The declaration's `no_loss_required`.
    pub no_loss: &'static str,
    /// The setting `synchronous_commit` in effect: `durable`, `not_durable`, `unread`. Where neither settings file is
    /// handed and the value is read from `pg_settings`, the word stands only where the row's `source` speaks for the
    /// server (`default`, `configuration file`, `command line`, `global`); `not_server` where the source is a role's,
    /// a database's, the client's or the session's, or is not sent (the value in effect for the session that took
    /// the snapshot, not the server's); `source_unknown` for any other source text.
    pub commit: &'static str,
}

/// A declared truth value as a word: `true`, `false`; `absent` where the key is left out; `not_of_type` for any other
/// value, a null among them.
fn truth_word(decl: &[(String, Value)], key: &str) -> &'static str {
    match json::get(decl, key) {
        None => "absent",
        Some(Value::Bool(true)) => "true",
        Some(Value::Bool(false)) => "false",
        Some(_) => "not_of_type",
    }
}

impl Doc {
    /// The one reading of the input. The plain stop where the declaration is not one JSON object with no key twice.
    pub fn read(p: &PdInput) -> Result<Doc, Stop> {
        let decl = super::declaration(p)?;
        let snap = super::snapshot(p);
        let major = super::major_word(Some(&decl), super::server_major(p));
        let snapshot = if snap.is_some() { "read" } else { "unread" };
        let (roles, _) = super::role_list(snap.as_deref());

        // the declaration's standbys, each an object
        let standby_rows: Option<Vec<&[(String, Value)]>> = match json::get(&decl, "standbys") {
            None => Some(Vec::new()),
            Some(Value::Arr(a)) => a
                .iter()
                .map(|v| match v {
                    Value::Obj(m) => Some(m.as_slice()),
                    _ => None,
                })
                .collect(),
            Some(_) => None,
        };
        let (standbys, standby_count) = match &standby_rows {
            None => ("not_of_type", "unread"),
            Some(r) => ("declared", count_word(r.len())),
        };
        let authority = json::get(&decl, "slot_creation_authority_declared");
        let recreation = match (authority, json::get(&decl, "slot_creation_actor")) {
            (_, Some(a)) if !matches!(a, Value::Null | Value::Str(_)) => "not_of_type",
            (None, _) => "absent",
            (Some(Value::Bool(false)), _) => "false",
            (Some(Value::Bool(true)), Some(Value::Str(_))) => "true_with_actor",
            (Some(Value::Bool(true)), _) => "true_without_actor",
            (Some(_), _) => "not_of_type",
        };

        // the snapshot's slots: every row an object whose slot_name and slot_type are texts
        const SLOTS: &str = "replication_slots";
        let slot_rows: Option<Option<Vec<(&str, &str)>>> = snap.as_deref().map(|s| match json::get(s, SLOTS) {
            Some(Value::Arr(a)) => Some(
                a.iter()
                    .map(|r| match r {
                        Value::Obj(m) => match (json::get(m, "slot_name"), json::get(m, "slot_type")) {
                            (Some(Value::Str(n)), Some(Value::Str(t))) if n != super::WITHHELD_VALUE => {
                                Some((n.as_str(), t.as_str()))
                            }
                            _ => None,
                        },
                        _ => None,
                    })
                    .collect::<Option<Vec<_>>>(),
            ),
            _ => None,
        }).flatten();
        let (slots, physical_names): (&'static str, Vec<&str>) = match slot_rows {
            None => ("unread", Vec::new()),
            Some(None) => ("row_unread", Vec::new()),
            Some(Some(rows)) => ("complete", rows.iter().filter(|(_, t)| *t == "physical").map(|(n, _)| *n).collect()),
        };
        let physical = if slots == "complete" { count_word(physical_names.len()) } else { "unread" };

        // the consumer of the one physical slot: the first standby whose primary_slot_name is its name
        let (consumer, consumer_mode) = match (&standby_rows, physical_names.as_slice()) {
            (Some(rows), [slot]) => {
                let mut found: Option<&[(String, Value)]> = None;
                let mut unread = false;
                for r in rows {
                    match json::get(r, "primary_slot_name") {
                        Some(Value::Str(n)) if n == slot => {
                            found = Some(r);
                            break;
                        }
                        Some(Value::Str(_)) | Some(Value::Null) => {}
                        _ => {
                            unread = true;
                            break;
                        }
                    }
                }
                match (found, unread) {
                    (_, true) => ("unread", "no_consumer"),
                    (None, false) => ("none", "no_consumer"),
                    (Some(r), false) => ("named", truth_word(r, "standby_mode")),
                }
            }
            _ => ("no_slot", "no_consumer"),
        };

        // the settings in effect, and whether the nine things are sent
        let side = match super::sidecar(p) {
            Some(Ok(v)) => Some(v),
            _ => None,
        };
        let entries = sidecar_entries(side.as_ref());
        let conf = super::handed(&p.postgresql_conf);
        let auto = super::handed(&p.postgresql_auto_conf);
        let rows = snap.as_deref().and_then(|s| match json::get(s, "pg_settings") {
            Some(Value::Arr(a)) => Some(a.as_slice()),
            _ => None,
        });
        let (setting_of, from_rows): (Vec<(&'static str, Option<String>)>, bool) = match (conf, auto) {
            (None, None) => {
                let vals: Vec<(&'static str, Option<String>)> =
                    SETTINGS.iter().map(|n| (*n, row_value(rows, n))).collect();
                let all = vals.iter().all(|(_, v)| v.is_some());
                (vals, all)
            }
            _ => {
                let line = command_line(p);
                let in_effect = |n: &str| match &line {
                    Some(cl) if !names_setting(cl, n) => file_value(conf, auto, &entries, n),
                    _ => None,
                };
                (SETTINGS.iter().map(|n| (*n, in_effect(n))).collect(), false)
            }
        };
        let value = |n: &str| setting_of.iter().find(|(k, _)| *k == n).and_then(|(_, v)| v.clone());
        let keep = keep_word(value(KEEP).as_deref());
        let commit = match commit_word(value(COMMIT).as_deref()) {
            word if word == "unread" || conf.is_some() || auto.is_some() => word,
            word => match row_source(rows, COMMIT) {
                RowSource::Server => word,
                RowSource::Session => "not_server",
                RowSource::Other => "source_unknown",
            },
        };

        let sources = match (&snap, &standby_rows) {
            (None, _) | (_, None) => "unread",
            (Some(s), Some(rows)) => match clients_channels(p) {
                None => "unread",
                Some(channels) => {
                    let has = |k: &str| json::get(s, k).is_some();
                    let conninfo = rows.iter().all(|r| {
                        let role = json::get(r, "role");
                        channels.iter().any(|c| match c {
                            Value::Obj(m) => {
                                matches!(json::get(m, "kind"), Some(Value::Str(k)) if k == "primary_conninfo")
                                    && same_text(json::get(m, "role"), role)
                            }
                            _ => false,
                        })
                    });
                    let slot_named = rows.iter().all(|r| json::get(r, "primary_slot_name").is_some());
                    let seen = has("roles")
                        && super::handed(&p.pg_hba_conf).is_some()
                        && conninfo
                        && slot_named
                        && has("replication_slots")
                        && has("pg_settings")
                        && (has("pg_file_settings") || from_rows)
                        && (conf.is_some() || from_rows)
                        && (auto.is_some() || from_rows);
                    if seen { "seen" } else { "not_seen" }
                }
            },
        };

        Ok(Doc {
            major,
            snapshot,
            sources,
            standbys,
            standby_count,
            recreation,
            roles,
            slots,
            physical,
            consumer,
            consumer_mode,
            keep,
            unbounded: truth_word(&decl, "unbounded_retention_declared"),
            no_loss: truth_word(&decl, "no_loss_required"),
            commit,
        })
    }
}

/// Whether two members are one: both left out or null, or both the same text; any other value is one with nothing.
fn same_text(a: Option<&Value>, b: Option<&Value>) -> bool {
    match (a, b) {
        (None | Some(Value::Null), None | Some(Value::Null)) => true,
        (Some(Value::Str(x)), Some(Value::Str(y))) => x == y,
        _ => false,
    }
}

/// A count as its word.
fn count_word(n: usize) -> &'static str {
    match n {
        0 => "none",
        1 => "one",
        _ => "several",
    }
}

/// The client channels file's list: `declared_channels` where the file's object holds that key, else `channels`, a
/// key left out or null read as no channel; an empty list where the file is not handed. None where the file is
/// handed and is not one JSON object with no key twice, or the list is another value than a list.
fn clients_channels(p: &PdInput) -> Option<Vec<Value>> {
    let bytes = match super::handed(&p.clients) {
        None => return Some(Vec::new()),
        Some(b) => b,
    };
    let m = match json::parse_unique(bytes) {
        Ok(Value::Obj(m)) => m,
        _ => return None,
    };
    let v = match json::get(&m, "declared_channels") {
        Some(v) => Some(v),
        None => json::get(&m, "channels"),
    };
    match v {
        None | Some(Value::Null) => Some(Vec::new()),
        Some(Value::Arr(a)) => Some(a.clone()),
        Some(_) => None,
    }
}

/// A setting's value from the snapshot's `pg_settings`, where exactly one row of the list names it and that row's
/// `setting` is a text other than the collector's fixed text for a value withheld; none otherwise (no row: the
/// server's value is not sent; two rows: which one the server reports is not known).
fn row_value(rows: Option<&[Value]>, name: &str) -> Option<String> {
    let of: Vec<&[(String, Value)]> = rows?
        .iter()
        .filter_map(|r| match r {
            Value::Obj(m) if matches!(json::get(m, "name"), Some(Value::Str(n)) if n == name) => Some(m.as_slice()),
            _ => None,
        })
        .collect();
    match of.as_slice() {
        [one] => match json::get(one, "setting") {
            Some(Value::Str(s)) if s != super::WITHHELD_VALUE => Some(s.clone()),
            _ => None,
        },
        _ => None,
    }
}

/// Whose value a row of the snapshot's `pg_settings` shows, by its `source`.
enum RowSource {
    /// `default`, `configuration file`, `command line`, `global`: the server's own value.
    Server,
    /// A role's (`user`), a database's (`database`, `database user`), the client's (`client`) or the session's
    /// (`session`): the value in effect for the session that took the snapshot; or no `source` text sent.
    Session,
    /// Any other `source` text.
    Other,
}

/// The `source` of the one row of `pg_settings` that names `name` (called only where `row_value` read that row).
fn row_source(rows: Option<&[Value]>, name: &str) -> RowSource {
    let row = rows.unwrap_or(&[]).iter().find_map(|r| match r {
        Value::Obj(m) if matches!(json::get(m, "name"), Some(Value::Str(n)) if n == name) => Some(m.as_slice()),
        _ => None,
    });
    match row.and_then(|m| json::get(m, "source")) {
        Some(Value::Str(s)) => match s.as_str() {
            "default" | "configuration file" | "command line" | "global" => RowSource::Server,
            "user" | "database" | "database user" | "client" | "session" => RowSource::Session,
            _ => RowSource::Other,
        },
        _ => RowSource::Session,
    }
}

/// A setting's value from the two settings files, where both are handed and read whole (the sidecar file saw each
/// whole, and each `include_dir` line of each is cleared by its own entry; no `include` line) and a line of either
/// sets it, the last line read winning, the auto file read last; none otherwise (a setting no line sets is the
/// server's default or a value given elsewhere, which the files do not state).
fn file_value(conf: Option<&[u8]>, auto: Option<&[u8]>, entries: &[[String; 4]], name: &str) -> Option<String> {
    let (c, a) = (conf?, auto?);
    if !(seen_whole(entries, "raw/postgresql.conf") && seen_whole(entries, "raw/postgresql.auto.conf")) {
        return None;
    }
    let mut last = None;
    for (f, path) in [(c, "raw/postgresql.conf"), (a, "raw/postgresql.auto.conf")] {
        let mut dirs = Vec::new();
        if !conf_values(f, name, &mut last, &mut dirs) {
            return None;
        }
        if !dirs_cleared(entries, path, &dirs) {
            return None;
        }
    }
    last
}

/// Whether each `include_dir` line of a settings file (its numbers counted from 1, as `conf_values` gives them) is
/// cleared by its own entry of the sidecar file: a folder the collector saw empty. The observed line reads its files
/// by it too (po/setting.rs).
pub(crate) fn dirs_cleared(entries: &[[String; 4]], path: &str, dirs: &[usize]) -> bool {
    dirs.iter().all(|n| {
        let via = format!("{path}:{n} include_dir");
        entries.iter().any(|e| e[3] == via && e[2] == "directory" && e[1] == "observed_empty")
    })
}

/// The server's command line, `raw/command_line.json`, where it is handed and is one JSON object with no key twice;
/// none otherwise. The command line stands above both settings files: a value they give is in effect only where the
/// command line is read and does not set that setting (`names_setting`).
fn command_line(p: &PdInput) -> Option<Vec<(String, Value)>> {
    match json::parse_unique(super::handed(&p.command_line)?) {
        Ok(Value::Obj(m)) => Some(m),
        _ => None,
    }
}

/// Whether the command line may set `name`: its `settings_from_command_line` (the view's rows whose source is the
/// command line or the environment) is no list, or a row of it names `name` anywhere; or its `postmaster_opts` is no
/// object, its `argv` no list, or an item of `argv` names `name` anywhere. A key left out or null is a read that
/// failed, so it is not read as a command line that sets nothing. No value is taken from the command line: where it
/// may set the setting, the setting is not read (the narrow reading, as the profile reads the search path).
fn names_setting(cl: &[(String, Value)], name: &str) -> bool {
    let names = |v: &Value| match v {
        Value::Str(t) => t.contains(name),
        other => String::from_utf8_lossy(&json::canonical(other)).contains(name),
    };
    let from_view = match json::get(cl, "settings_from_command_line") {
        Some(Value::Arr(a)) => a.iter().any(names),
        _ => true,
    };
    let from_argv = match json::get(cl, "postmaster_opts").and_then(|o| o.get("argv")) {
        Some(Value::Arr(a)) => a.iter().any(names),
        _ => true,
    };
    from_view || from_argv
}

/// The sidecar file's entries, each its target, status, kind and via (empty where not a text).
fn sidecar_entries(side: Option<&Value>) -> Vec<[String; 4]> {
    let list = match side {
        Some(Value::Obj(m)) => match json::get(m, "entries") {
            Some(Value::Arr(a)) => a.as_slice(),
            _ => &[],
        },
        _ => &[],
    };
    list.iter()
        .filter_map(|e| match e {
            Value::Obj(m) => {
                let t = |k: &str| match json::get(m, k) {
                    Some(Value::Str(s)) => s.clone(),
                    _ => String::new(),
                };
                Some([t("target"), t("status"), t("kind"), t("via")])
            }
            _ => None,
        })
        .collect()
}

/// Whether the sidecar file says the collector saw a raw file whole, and every file or folder it reached by an include
/// is a folder it saw empty. The observed line reads its settings files by it too (po/setting.rs).
pub(crate) fn seen_whole(entries: &[[String; 4]], target: &str) -> bool {
    let includes_empty =
        entries.iter().filter(|e| e[3].contains("include")).all(|e| e[2] == "directory" && e[1] == "observed_empty");
    includes_empty
        && entries.iter().any(|e| e[0] == format!("file:{target}") && (e[1] == "observed" || e[1] == "observed_empty"))
}

/// One settings file's lines that set `name`, the last kept in `last`, and the numbers (counted from 1) of its
/// `include_dir` lines that are not commented out: whether the file is read (no line is an `include` or
/// `include_if_exists`, and every line of the name has a value that is read). The observed line reads its settings
/// files by it too (po/setting.rs).
pub(crate) fn conf_values(file: &[u8], name: &str, last: &mut Option<String>, dirs: &mut Vec<usize>) -> bool {
    if super::settings_file_has_marker(file) {
        return false;
    }
    let text = match std::str::from_utf8(file) {
        Ok(t) => t,
        Err(_) => return false,
    };
    for (i, line) in text.split('\n').enumerate() {
        let s = line.trim_start();
        if !s.starts_with(|c: char| c.is_ascii_alphabetic() || c == '_') {
            continue;
        }
        let n = s.find(|c: char| !(c.is_ascii_alphanumeric() || c == '_' || c == '.')).unwrap_or(s.len());
        let key = s[..n].to_ascii_lowercase();
        if key == "include" || key == "include_if_exists" {
            return false;
        }
        if key == "include_dir" {
            dirs.push(i + 1);
            continue;
        }
        if key != name {
            continue;
        }
        let rest = s[n..].trim_start();
        let rest = rest.strip_prefix('=').unwrap_or(rest).trim_start();
        match conf_value(rest) {
            Some(v) if v == super::WITHHELD_VALUE => return false,
            Some(v) => *last = Some(v),
            None => return false,
        }
    }
    true
}

/// A setting line's value: a quoted text (a doubled quote, or a backslash before a backslash or a quote mark, taken
/// as the mark it escapes; a backslash before any other character is not read), then at most blanks and a comment;
/// or the text up to a `#`, its blanks at both ends taken off. None where not read.
fn conf_value(rest: &str) -> Option<String> {
    let mut chars = rest.chars();
    if rest.starts_with('\'') {
        chars.next();
        let mut v = String::new();
        loop {
            match chars.next()? {
                '\\' => match chars.next()? {
                    e @ ('\\' | '\'') => v.push(e),
                    _ => return None,
                },
                '\'' => {
                    let after: String = chars.clone().collect();
                    if after.starts_with('\'') {
                        chars.next();
                        v.push('\'');
                        continue;
                    }
                    let after = after.trim_start();
                    return if after.is_empty() || after.starts_with('#') { Some(v) } else { None };
                }
                c => v.push(c),
            }
        }
    }
    Some(rest.split('#').next().unwrap_or("").trim().to_string())
}

/// `max_slot_wal_keep_size` as its word: `unbounded` where the value is an integer below 0 (the server's word for no
/// limit), `bounded` where it is an integer of 0 or more, with no unit or one of the server's units of size; `unread`
/// for any other text and where no value is read.
fn keep_word(v: Option<&str>) -> &'static str {
    let t = match v {
        None => return "unread",
        Some(t) => t.trim(),
    };
    let (neg, digits) = match t.strip_prefix('-') {
        Some(r) => (true, r),
        None => (false, t),
    };
    let n = digits.find(|c: char| !c.is_ascii_digit()).unwrap_or(digits.len());
    if n == 0 {
        return "unread";
    }
    let unit = digits[n..].trim();
    if !["", "B", "kB", "MB", "GB", "TB"].contains(&unit) {
        return "unread";
    }
    if neg {
        if unit.is_empty() { "unbounded" } else { "unread" }
    } else {
        "bounded"
    }
}

/// `synchronous_commit` as its word: `durable` for `on` and `remote_apply`, `not_durable` for `off`, `local` and
/// `remote_write`, each as written; `unread` for any other text and where no value is read.
fn commit_word(v: Option<&str>) -> &'static str {
    match v {
        Some("on") | Some("remote_apply") => "durable",
        Some("off") | Some("local") | Some("remote_write") => "not_durable",
        _ => "unread",
    }
}
