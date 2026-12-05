//! The kind pd.server_release of the declared PostgreSQL profile: one fact a document, the server's release as the
//! document holds it. One function of plain arguments makes the kind's seventeen operand values in the kind's
//! declared order; it decides nothing, reads no file, no clock, no table, no rule set and no facts document, calls
//! no function of the evaluator, holds no state and stops on nothing the customer wrote.
//!
//! The order of the values (the kind's line): doc, major, release_num, release_text, side_major, snap_release_num,
//! release_int, hba_buffer_items, snap_release_int, release_held, side_major_held, snap_release_held,
//! hba_file_held, release_state, side_major_state, snap_release_state, sync_list.
//!
//! The choices made where the maker's block leaves a place open, each its item's number there:
//! - 17: a decimal text is one or more of the digits 0 to 9 and nothing else (a leading zero allowed);
//! - 18: `release_text` is null where `server.server_version` is no text;
//! - 19: `snap_release_num` is written as `release_num` is: a text as sent where it is a decimal text, an integer as
//!   its decimal text, null for any other value;
//! - 20: `hba_buffer_items` counts the items of `raw/pg_hba.conf` alone, failing closed (`null`) on withheld markers or uncommented includes;
//! - 21: `sync_list` reads `raw/postgresql.auto.conf`, then `raw/postgresql.conf`, then the snapshot's `pg_settings`,
//!   the first that gives the setting;
//! - a number past the bound of a fact's integer (a magnitude above 9223372036854775807) is written as a value that
//!   is no number: null, its holder false and its state `unreadable`, so that no fact is refused for it.

use crate::json::{ParseError, Value};

/// The greatest magnitude of a fact's integer.
const INT_MAX_MAGNITUDE: &str = "9223372036854775807";

/// The server's buffer for one item of an access file at 14 and 15, its end mark included.
const ITEM_BUFFER: usize = 10240;

/// The setting `sync_list` reads.
const SYNC_SETTING: &str = "synchronous_standby_names";

/// The view whose name in `collection.unreadable_views` makes `pg_settings` not whole.
const SETTINGS_VIEW: &str = "pg_settings";

/// The kind pd.server_release's seventeen operand values in its declared order, from:
/// `declaration`, the customer's declaration, parsed; `sidecar`, the collection's sidecar file where the bundle holds
/// one, as its parse came out (an `Err` is a file held that cannot be parsed); `snapshot`, the collector's snapshot,
/// parsed; `pg_hba`, the bytes of `raw/pg_hba.conf` where the bundle holds it; `auto_conf` and `conf`, the bytes of
/// `raw/postgresql.auto.conf` and `raw/postgresql.conf` where the bundle holds them.
pub fn server_release(
    declaration: &Value,
    sidecar: Option<Result<&Value, ParseError>>,
    snapshot: &Value,
    pg_hba: Option<&[u8]>,
    auto_conf: Option<&[u8]>,
    conf: Option<&[u8]>,
) -> [Value; 17] {
    // The sidecar's `server` object, or why there is none.
    enum Server<'a> {
        NoFile,
        Unreadable,
        Held(&'a Value),
    }
    let server = match sidecar {
        None => Server::NoFile,
        Some(Err(_)) => Server::Unreadable,
        Some(Ok(file)) => match file.get("server") {
            Some(s @ Value::Obj(_)) => Server::Held(s),
            _ => Server::Unreadable,
        },
    };
    let member = |key: &str| -> Read {
        match &server {
            Server::NoFile => Read::Absent,
            Server::Unreadable => Read::Unreadable,
            Server::Held(s) => match s.get(key) {
                None => Read::Absent,
                Some(v) => Read::Sent(v),
            },
        }
    };

    // `server.server_version_num`: release_num, release_int, release_held, release_state.
    let (release_num, release_int, release_state) = number_of(member("server_version_num"));
    // `server.server_version`: release_text.
    let release_text = match member("server_version") {
        Read::Sent(Value::Str(s)) => Value::Str(s.clone()),
        _ => Value::Null,
    };
    // `server.major`: side_major, side_major_held, side_major_state.
    let (side_major, side_major_state) = match member("major") {
        Read::Absent => (Value::Null, "absent"),
        Read::Unreadable => (Value::Null, "unreadable"),
        Read::Sent(Value::Int(n)) if int_in_bounds(n) => (Value::Int(n.clone()), "held"),
        Read::Sent(_) => (Value::Null, "unreadable"),
    };

    // The snapshot's `collection.server_version_num`: snap_release_num, snap_release_int, its holder and state.
    let snap_read = match snapshot.get("collection") {
        Some(c @ Value::Obj(_)) => match c.get("server_version_num") {
            Some(v) => Read::Sent(v),
            None => Read::Absent,
        },
        _ => Read::Absent,
    };
    let (snap_release_num, snap_release_int, snap_release_state) = number_of(snap_read);

    // `raw/pg_hba.conf`: hba_buffer_items and hba_file_held.
    let (hba_buffer_items, hba_file_held) = match pg_hba {
        Some(bytes) => (long_items(bytes).map(|n| Value::Int(n.to_string())).unwrap_or(Value::Null), true),
        None => (Value::Null, false),
    };

    // The settings sources in their order, the first that gives the setting; a file with a marker, include directive,
    // or withheld value fails closed immediately (`not_read`) without falling through.
    let sync_val = match auto_conf.map(conf_setting) {
        Some(SettingRead::Unread) => None,
        Some(SettingRead::Value(v)) => Some(v),
        Some(SettingRead::Absent) | None => match conf.map(conf_setting) {
            Some(SettingRead::Unread) => None,
            Some(SettingRead::Value(v)) => Some(v),
            Some(SettingRead::Absent) | None => settings_view(snapshot),
        },
    };
    let sync_list = sync_val
        .map(|v| if v.iter().all(|&b| is_blank(b) || b == b'\n' || b == b'\x0c') { "none" } else { "some" })
        .unwrap_or("not_read");

    let held = |state: &str| Value::Bool(state == "held");
    // The major, one of the ten words, by the one rule (mod.rs, `major_word`), handed the declaration and the
    // server's major from this document's two release numbers and their states (mod.rs, `release_major`, the
    // snapshot's state by `snapshot_report`): a value that is not one object is `unread`. Every caller hands the declaration's members as an object (a declaration the refusing parse
    // does not read is the caller's plain stop), so no input reaches that word at run time.
    let snap_report = super::snapshot_report(snapshot, snap_release_state);
    let server = super::release_major(release_state, &release_int, snap_report, &snap_release_int);
    let major = super::major_word(
        match declaration {
            Value::Obj(m) => Some(m),
            _ => None,
        },
        server,
    )
    .to_string();
    [
        Value::Str("server".to_string()),
        Value::Str(major),
        release_num,
        release_text,
        side_major,
        snap_release_num,
        release_int,
        hba_buffer_items,
        snap_release_int,
        held(release_state),
        held(side_major_state),
        held(snap_release_state),
        Value::Bool(hba_file_held),
        Value::Str(release_state.to_string()),
        Value::Str(side_major_state.to_string()),
        Value::Str(snap_release_state.to_string()),
        Value::Str(sync_list.to_string()),
    ]
}

/// What a member of a document came to.
enum Read<'a> {
    Absent,
    Unreadable,
    Sent(&'a Value),
}

/// A release number as sent: its decimal text, its number and its state, written by one test.
fn number_of(read: Read) -> (Value, Value, &'static str) {
    let digits = match read {
        Read::Absent => return (Value::Null, Value::Null, "absent"),
        Read::Unreadable => return (Value::Null, Value::Null, "unreadable"),
        Read::Sent(Value::Str(s)) if !s.is_empty() && s.bytes().all(|b| b.is_ascii_digit()) => s.clone(),
        Read::Sent(Value::Int(n)) => n.clone(),
        Read::Sent(_) => return (Value::Null, Value::Null, "unreadable"),
    };
    let number = canonical(&digits);
    if !int_in_bounds(&number) {
        return (Value::Null, Value::Null, "unreadable");
    }
    (Value::Str(digits), Value::Int(number), "held")
}

/// An integer's text with no leading zero ("-0" as "0").
fn canonical(text: &str) -> String {
    let (sign, digits) = match text.strip_prefix('-') {
        Some(d) => ("-", d),
        None => ("", text),
    };
    let digits = digits.trim_start_matches('0');
    if digits.is_empty() { "0".to_string() } else { format!("{sign}{digits}") }
}

/// Whether an integer's canonical text lies within the bound of a fact's integer.
fn int_in_bounds(text: &str) -> bool {
    let magnitude = text.strip_prefix('-').unwrap_or(text);
    magnitude.len() < INT_MAX_MAGNITUDE.len()
        || (magnitude.len() == INT_MAX_MAGNITUDE.len() && magnitude <= INT_MAX_MAGNITUDE)
}

/// The server's blank in an access file and in a settings file's line.
fn is_blank(b: u8) -> bool {
    b == b' ' || b == b'\t' || b == b'\r'
}

/// How many items of the access file hold ITEM_BUFFER - 1 kept bytes or more, read as the server reads a record at
/// 14 and 15: lines end at a newline, each line is read up to its first zero byte, a line whose last byte is then a
/// backslash goes on into the next; items are parted by blanks and unquoted commas; an unquoted `#` ends the line; a double quote
/// opens or closes a quoted part and is not kept, but one that stands directly after a mark that closed a quoted
/// part is kept. The item is read whole, past the buffer, so that an item at the edge is counted on the closed side,
/// and every item of the line is read.
fn long_items(file: &[u8]) -> Option<u64> {
    if super::settings_file_has_marker(file) {
        return None;
    }
    let mut count = 0;
    let mut rest = file;
    while !rest.is_empty() {
        // One record: physical lines joined where one ends in a backslash.
        let mut record: Vec<u8> = Vec::new();
        loop {
            let (line, next) = match rest.iter().position(|&b| b == b'\n') {
                Some(i) => (&rest[..i], &rest[i + 1..]),
                None => (rest, &rest[rest.len()..]),
            };
            rest = next;
            // The server takes a line up to its first zero byte, then drops its last newlines and returns.
            let mut line = match line.iter().position(|&b| b == 0) {
                Some(i) => &line[..i],
                None => line,
            };
            while let Some((&last, head)) = line.split_last() {
                if last == b'\r' || last == b'\n' { line = head } else { break }
            }
            match line.split_last() {
                Some((b'\\', head)) => {
                    record.extend_from_slice(head);
                    if rest.is_empty() {
                        break;
                    }
                }
                _ => {
                    record.extend_from_slice(line);
                    break;
                }
            }
        }
        if hba_record_has_include(&record) {
            return None;
        }
        count += long_items_of_record(&record);
    }
    Some(count)
}

/// The items of one record that hold ITEM_BUFFER - 1 kept bytes or more.
fn long_items_of_record(line: &[u8]) -> u64 {
    let mut count = 0;
    let mut i = 0;
    let n = line.len();
    loop {
        // Blanks and commas before the item.
        while i < n && (is_blank(line[i]) || line[i] == b',') {
            i += 1;
        }
        if i >= n {
            return count;
        }
        let mut kept: usize = 0;
        let mut in_quote = false;
        let mut was_quote = false;
        while i < n && (!is_blank(line[i]) || in_quote) {
            let c = line[i];
            if c == b'#' && !in_quote {
                if kept >= ITEM_BUFFER - 1 {
                    count += 1;
                }
                return count;
            }
            if c == b',' && !in_quote {
                break;
            }
            if c != b'"' || was_quote {
                kept += 1;
            }
            was_quote = if in_quote && c == b'"' { !was_quote } else { false };
            if c == b'"' {
                in_quote = !in_quote;
            }
            i += 1;
        }
        if kept >= ITEM_BUFFER - 1 {
            count += 1;
        }
        // An unquoted comma ends the item and is passed over.
        if i < n && line[i] == b',' {
            i += 1;
        }
    }
}

/// The value a settings file gives SYNC_SETTING, the last line that sets it, where a line sets it. A line read as
/// `name [=] value [# comment]`, the name in any case; the value a quoted text (a doubled quote or a backslash
/// escape taken as the mark it escapes) or the bytes up to a blank or a `#`. Any withheld-line marker (later or
/// earlier form), uncommented include directive (`include`, `include_if_exists`, `include_dir`, any case), or withheld
/// setting value (`WITHHELD_VALUE`) fails closed (`Unread`).
fn conf_setting(file: &[u8]) -> SettingRead {
    if super::settings_file_has_marker(file) {
        return SettingRead::Unread;
    }
    let blank = |b: u8| is_blank(b) || b == b'\x0c';
    let mut found = None;
    for line in file.split(|&b| b == b'\n') {
        let mut i = 0;
        while i < line.len() && blank(line[i]) {
            i += 1;
        }
        let start = i;
        while i < line.len() && !blank(line[i]) && line[i] != b'=' && line[i] != b'#' && line[i] != b'\'' {
            i += 1;
        }
        let kw = &line[start..i];
        if kw.eq_ignore_ascii_case(b"include")
            || kw.eq_ignore_ascii_case(b"include_if_exists")
            || kw.eq_ignore_ascii_case(b"include_dir")
        {
            return SettingRead::Unread;
        }
        match conf_line(line) {
            SettingRead::Absent => {}
            SettingRead::Value(v) => found = Some(v),
            SettingRead::Unread => return SettingRead::Unread,
        }
    }
    match found {
        Some(v) => SettingRead::Value(v),
        None => SettingRead::Absent,
    }
}

enum SettingRead {
    Absent,
    Value(Vec<u8>),
    Unread,
}

fn hba_record_has_include(record: &[u8]) -> bool {
    let mut i = 0;
    while i < record.len() && is_blank(record[i]) {
        i += 1;
    }
    let start = i;
    while i < record.len()
        && !is_blank(record[i])
        && !matches!(record[i], b',' | b'#' | b'=' | b'"' | b'\'')
    {
        i += 1;
    }
    let kw = &record[start..i];
    kw.eq_ignore_ascii_case(b"include")
        || kw.eq_ignore_ascii_case(b"include_if_exists")
        || kw.eq_ignore_ascii_case(b"include_dir")
}

fn conf_line(line: &[u8]) -> SettingRead {
    let blank = |b: u8| is_blank(b) || b == b'\x0c';
    let mut i = 0;
    let n = line.len();
    while i < n && blank(line[i]) {
        i += 1;
    }
    let start = i;
    while i < n && !blank(line[i]) && line[i] != b'=' && line[i] != b'#' && line[i] != b'\'' {
        i += 1;
    }
    if !line[start..i].eq_ignore_ascii_case(SYNC_SETTING.as_bytes()) {
        return SettingRead::Absent;
    }
    while i < n && blank(line[i]) {
        i += 1;
    }
    if i < n && line[i] == b'=' {
        i += 1;
    }
    while i < n && blank(line[i]) {
        i += 1;
    }
    let mut value = Vec::new();
    if i < n && line[i] == b'\'' {
        i += 1;
        loop {
            if i >= n {
                return SettingRead::Unread;
            }
            match line[i] {
                b'\'' if i + 1 < n && line[i + 1] == b'\'' => {
                    value.push(b'\'');
                    i += 2;
                }
                b'\'' => {
                    i += 1;
                    break;
                }
                b'\\' if i + 1 < n => {
                    value.push(line[i + 1]);
                    i += 2;
                }
                b => {
                    value.push(b);
                    i += 1;
                }
            }
        }
    } else {
        while i < n && !blank(line[i]) && line[i] != b'#' {
            value.push(line[i]);
            i += 1;
        }
        if value.is_empty() {
            return SettingRead::Unread;
        }
    }
    while i < n && blank(line[i]) {
        i += 1;
    }
    if i < n && line[i] != b'#' {
        return SettingRead::Unread;
    }
    if value == super::WITHHELD_VALUE.as_bytes() {
        return SettingRead::Unread;
    }
    SettingRead::Value(value)
}

/// The value the snapshot's `pg_settings` gives SYNC_SETTING: the first row of that name whose `setting` is a text,
/// where the list is held as a list and `collection.unreadable_views` does not name its view.
fn settings_view(snapshot: &Value) -> Option<Vec<u8>> {
    let named_unreadable = match snapshot.get("collection").and_then(|c| c.get("unreadable_views")) {
        Some(Value::Arr(views)) => views.iter().any(|v| v.as_str() == Some(SETTINGS_VIEW)),
        _ => false,
    };
    if named_unreadable {
        return None;
    }
    match snapshot.get("pg_settings") {
        Some(Value::Arr(rows)) => rows
            .iter()
            .find(|r| r.get("name").and_then(Value::as_str) == Some(SYNC_SETTING))
            .and_then(|r| r.get("setting"))
            .and_then(Value::as_str)
            .map(|s| s.as_bytes().to_vec()),
        _ => None,
    }
}
