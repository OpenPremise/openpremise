//! The maker of po.tls_doc, step 11: one fact, always written, its `doc` the word `snapshot`: what the TLS server
//! settings need beside po.setting, as the served reader's TLS machine (M3) reads them.
//!
//! `presence`, the served reader's certificate and key presence (it writes one value for `cert_present`,
//! `key_present` and `ssl_supported`), the first that applies: `ssl_not_read` where po.setting reads no value of
//! `ssl`; `ssl_off` where its `truth` is `off`; then of `TIMING.json`'s `server_times`: `started_not_reloaded` where
//! `pg_conf_load_time` and `pg_postmaster_start_time` both read as instants and the first is not later than the second
//! (the server read its files once, at its start, with ssl on: the certificate and key were present then);
//! `reloaded_after_start` where the first is later; `time_no_offset` where either is a time with no offset from UTC;
//! `times_not_read` otherwise (the file not handed or no JSON object, `server_times` no object, a key absent, null,
//! the empty text or not a time). An instant is `YYYY-MM-DD HH:MM:SS` (or `T` between), an optional fraction of 1 to
//! 6 digits, optional blanks, then `Z` or a sign, two digits of hours and optionally (a colon between or not) two of
//! minutes; blanks at both ends of the text taken off.
//!
//! `role_setting`, the snapshot's `pg_db_role_setting` under the section gate and the whole-list reading of the side
//! file's entries item keyed `pg_db_role_setting` (setting.rs, `whole_gate`; their words where the section is not
//! read whole, `setdatabase` and `setrole` may be null, `setconfig` may not): `setconfig_not_list` where a row's
//! `setconfig` is no list; `applying` where an item of a row's `setconfig`, the text before its first `=` with blanks
//! at both ends taken off and in lower case, names one of M3's five settings (`ssl`, `ssl_cert_file`, `ssl_key_file`,
//! `ssl_ca_file`, `ssl_min_protocol_version`); `item_not_text` where an item of a row's `setconfig` is no text (a
//! skipped item never reads as none applying); `empty` where the list has no row; `none_applying` otherwise.
//!
//! `file_settings`, the snapshot's `pg_file_settings` under the section gate and the whole-list reading of the side
//! file's entries item keyed `pg_file_settings` (`sourcefile`, `sourceline`, `seqno` and `applied` may not be null;
//! `name`, `setting` and `error` may): `error_row` where a row's `error` is not null;
//! `empty` where the list has no row; `no_error_row` otherwise. The served reader reads no row of it (it writes the
//! error count as not observed); the fact is made for the rule that will.

use super::{Node, get};
use super::setting;
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "po.tls_doc";

/// The kind's operands, in order.
pub(super) const OPERANDS: [&str; 4] = ["doc", "presence", "role_setting", "file_settings"];

/// The five settings of the served reader's TLS machine.
const M3_SETTINGS: [&str; 5] = ["ssl", "ssl_cert_file", "ssl_key_file", "ssl_ca_file", "ssl_min_protocol_version"];

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &OPERANDS)?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let sidecar = super::object(&p.sidecar);
    let command = super::object(&p.command_line);
    let timing = super::object(&p.timing);
    let rows = setting::settings_rows(snapshot.as_deref(), sidecar.as_deref());
    let ssl = setting::read(p, sidecar.as_deref(), command.as_deref(), rows, "ssl");
    let presence = match setting::truth(ssl.value.as_deref(), ssl.source == "pg_settings_row") {
        "not_read" => "ssl_not_read",
        "off" => "ssl_off",
        // a text written in a file or on the command line that is no boolean: never read as on or off
        "not_boolean" => "ssl_not_boolean",
        _ => presence(timing.as_deref()),
    };
    let role = role_setting(snapshot.as_deref(), sidecar.as_deref());
    let file = file_settings(snapshot.as_deref(), sidecar.as_deref());
    Ok(vec![Made {
        kind: KIND.to_string(),
        status: Status::Known,
        values: ["snapshot", presence, role, file].iter().map(|w| Value::Str(w.to_string())).collect(),
    }])
}

/// The word of `presence` where ssl is on (module doc).
fn presence(timing: Option<&[(String, Node)]>) -> &'static str {
    let times = timing.and_then(|t| get(t, "server_times"));
    let time = |key: &str| match times.and_then(|s| s.get(key)) {
        Some(Node::Str(t) | Node::Num(t)) if !t.is_empty() => Some(t.trim().to_string()),
        _ => None,
    };
    let (load, start) = (time("pg_conf_load_time"), time("pg_postmaster_start_time"));
    match (load.as_deref().and_then(instant), start.as_deref().and_then(instant)) {
        (Some(l), Some(s)) if l > s => "reloaded_after_start",
        (Some(_), Some(_)) => "started_not_reloaded",
        _ if [&load, &start].iter().any(|t| t.as_deref().is_some_and(offset_missing)) => "time_no_offset",
        _ => "times_not_read",
    }
}

/// The date and time part of an instant: `YYYY-MM-DD`, a space or `T`, `HH:MM:SS`, an optional fraction; its fields
/// (year, month, day, hour, minute, second, microseconds) and the rest of the text.
fn clock(t: &str) -> Option<([i64; 7], &str)> {
    let b = t.as_bytes();
    let digits = |from: usize, n: usize| -> Option<i64> {
        let s = b.get(from..from + n)?;
        if s.iter().all(u8::is_ascii_digit) { std::str::from_utf8(s).ok()?.parse().ok() } else { None }
    };
    let at = |i: usize, c: u8| b.get(i) == Some(&c);
    if !(at(4, b'-') && at(7, b'-') && (at(10, b' ') || at(10, b'T')) && at(13, b':') && at(16, b':')) {
        return None;
    }
    let mut f = [digits(0, 4)?, digits(5, 2)?, digits(8, 2)?, digits(11, 2)?, digits(14, 2)?, digits(17, 2)?, 0];
    let mut i = 19;
    if at(i, b'.') {
        let n = b[i + 1..].iter().take_while(|c| c.is_ascii_digit()).count();
        if !(1..=6).contains(&n) {
            return None;
        }
        let frac = &t[i + 1..i + 1 + n];
        f[6] = format!("{frac:0<6}").parse().ok()?;
        i += 1 + n;
    }
    Some((f, &t[i..]))
}

/// A time with no offset from UTC: the date and time part alone (the served reader's `_offset_missing`).
fn offset_missing(t: &str) -> bool {
    matches!(clock(t), Some((_, "")))
}

/// An instant as microseconds from 1970-01-01 UTC (the served reader's `_instant`); none where the text is not one.
fn instant(t: &str) -> Option<i64> {
    let (f, rest) = clock(t)?;
    let rest = rest.trim_start();
    let offset = if rest == "Z" {
        0
    } else {
        let sign = match rest.as_bytes().first()? {
            b'+' => 1,
            b'-' => -1,
            _ => return None,
        };
        let r = &rest[1..];
        if !r.is_ascii() {
            return None;
        }
        let two = |s: &str| -> Option<i64> {
            if s.len() == 2 && s.bytes().all(|c| c.is_ascii_digit()) { s.parse().ok() } else { None }
        };
        let (h, m) = match r.len() {
            2 => (two(r)?, 0),
            4 => (two(&r[..2])?, two(&r[2..])?),
            5 if r.as_bytes()[2] == b':' => (two(&r[..2])?, two(&r[3..])?),
            _ => return None,
        };
        (h * 60 + m) * 60 * sign
    };
    let [year, month, day, hour, minute, second, micro] = f;
    let y = year - i64::from(month <= 2);
    let era = y.div_euclid(400);
    let yoe = y - era * 400;
    let doy = (153 * (month + if month > 2 { -3 } else { 9 }) + 2) / 5 + day - 1;
    let days = era * 146097 + yoe * 365 + yoe / 4 - yoe / 100 + doy - 719468;
    Some(((days * 86400 + hour * 3600 + minute * 60 + second) - offset) * 1_000_000 + micro)
}

/// The word of `role_setting` (module doc).
fn role_setting(snapshot: Option<&[(String, Node)]>, sidecar: Option<&[(String, Node)]>) -> &'static str {
    let columns = [("setdatabase", true), ("setrole", true), ("setconfig", false)];
    let rows = match setting::whole_gate(snapshot, sidecar, "pg_db_role_setting", "pg_db_role_setting", &columns, None) {
        Ok(rows) => rows,
        Err(word) => return word,
    };
    let mut applying = false;
    let mut skipped = false;
    for row in rows {
        let Some(Node::Arr(items)) = row.get("setconfig") else { return "setconfig_not_list" };
        skipped |= items.iter().any(|item| item.as_str().is_none());
        applying |= items.iter().filter_map(Node::as_str).any(|item| {
            let key = item.split('=').next().unwrap_or_default().trim().to_lowercase();
            M3_SETTINGS.contains(&key.as_str())
        });
    }
    match (applying, skipped, rows.is_empty()) {
        (true, _, _) => "applying",
        (false, true, _) => "item_not_text",
        (false, false, true) => "empty",
        (false, false, false) => "none_applying",
    }
}

/// The word of `file_settings` (module doc).
fn file_settings(snapshot: Option<&[(String, Node)]>, sidecar: Option<&[(String, Node)]>) -> &'static str {
    let columns = [
        ("sourcefile", false),
        ("sourceline", false),
        ("seqno", false),
        ("name", true),
        ("setting", true),
        ("applied", false),
        ("error", true),
    ];
    match setting::whole_gate(snapshot, sidecar, "pg_file_settings", "pg_file_settings", &columns, None) {
        Err(word) => word,
        Ok([]) => "empty",
        Ok(rows) if rows.iter().any(|r| !matches!(r.get("error"), Some(Node::Null))) => "error_row",
        Ok(_) => "no_error_row",
    }
}

#[cfg(test)]
mod tests {
    use super::super::setting::tests::{Bundle, made, row, snap};

    /// The one fact's three words after `doc`.
    fn words(b: &Bundle) -> String {
        let lines = made(super::make, b);
        assert_eq!(lines.len(), 1);
        lines[0].strip_prefix("snapshot ").expect("the doc word").to_string()
    }

    fn timing(load: &str, start: &str) -> Option<String> {
        Some(format!(r#"{{"server_times":{{"pg_conf_load_time":{load},"pg_postmaster_start_time":{start}}}}}"#))
    }

    fn ssl(on: &str) -> Option<String> {
        snap(&format!("[{}]", row("ssl", on, r#""configuration file""#, r#""postgresql.conf""#, "1", "false")))
    }

    #[test]
    fn presence_reads_ssl_then_the_two_times() {
        let b = |s: Option<String>, t: Option<String>| Bundle { snapshot: s, timing: t, ..Default::default() };
        let first = |x: &Bundle| words(x).split(' ').next().unwrap().to_string();
        assert_eq!(first(&b(None, None)), "ssl_not_read");
        assert_eq!(first(&b(ssl(r#""off""#), None)), "ssl_off");
        assert_eq!(first(&b(ssl(r#""on""#), None)), "times_not_read");
        let start = r#""2026-10-09 06:37:40.1+00""#;
        assert_eq!(first(&b(ssl(r#""on""#), timing(r#""2026-10-09 06:37:40.1+00""#, start))), "started_not_reloaded");
        assert_eq!(first(&b(ssl(r#""on""#), timing(r#""2026-10-09T06:37:40.100001Z""#, start))), "reloaded_after_start");
        // the same instant in another zone is not later
        assert_eq!(first(&b(ssl(r#""on""#), timing(r#""2026-10-09 08:37:40.1 +02:00""#, start))), "started_not_reloaded");
        assert_eq!(first(&b(ssl(r#""on""#), timing(r#""2026-10-09 08:37:40.1+0201""#, start))), "started_not_reloaded");
        assert_eq!(first(&b(ssl(r#""on""#), timing(r#""2026-10-09 06:37:41""#, start))), "time_no_offset");
        assert_eq!(first(&b(ssl(r#""on""#), timing(r#""yesterday""#, start))), "times_not_read");
        assert_eq!(first(&b(ssl(r#""on""#), timing("null", start))), "times_not_read");
        assert_eq!(first(&b(ssl(r#""on""#), timing(r#""2026-10-09 06:37:41.1234567+00""#, start))), "times_not_read");
        // a dates before the epoch and across a leap day read as instants
        assert_eq!(first(&b(ssl(r#""on""#), timing(r#""1969-12-31 23:59:59Z""#, start))), "started_not_reloaded");
        assert_eq!(
            first(&b(ssl(r#""on""#), timing(r#""2024-03-01 00:00:00+00""#, r#""2024-02-29 23:59:59+00""#))),
            "reloaded_after_start"
        );
    }

    #[test]
    fn the_role_and_file_settings_keep_their_words() {
        let s = |extra: &str| {
            Some(format!(r#"{{"collection":{{"unreadable_views":["pg_file_settings"]}},"pg_settings":[]{extra}}}"#))
        };
        let b = |x: Option<String>| Bundle { snapshot: x, ..Default::default() };
        assert_eq!(words(&b(None)), "ssl_not_read snapshot_unread snapshot_unread");
        assert_eq!(words(&b(s(""))), "ssl_not_read absent view_unreadable");
        assert_eq!(words(&b(s(r#","pg_db_role_setting":[]"#))), "ssl_not_read empty view_unreadable");
        let one = |c: &str| format!(r#","pg_db_role_setting":[{{"setdatabase":null,"setrole":"assure","setconfig":{c}}}]"#);
        assert_eq!(words(&b(s(&one(r#"["default_transaction_read_only=on"]"#)))), "ssl_not_read none_applying view_unreadable");
        assert_eq!(words(&b(s(&one(r#"[" SSL_Min_Protocol_Version = TLSv1.3"]"#)))), "ssl_not_read applying view_unreadable");
        assert_eq!(words(&b(s(&one("null")))), "ssl_not_read column_absent view_unreadable");
        assert_eq!(words(&b(s(&one(r#""ssl=on""#)))), "ssl_not_read setconfig_not_list view_unreadable");
        let f = |rows: &str| {
            Some(format!(r#"{{"collection":{{"unreadable_views":[]}},"pg_db_role_setting":[],"pg_file_settings":{rows}}}"#))
        };
        let fr = |e: &str| {
            format!(r#"{{"sourcefile":"/x/postgresql.conf","sourceline":3,"seqno":1,"name":"ssl","setting":"on","applied":true,"error":{e}}}"#)
        };
        assert_eq!(words(&b(f("[]"))), "ssl_not_read empty empty");
        assert_eq!(words(&b(f(&format!("[{}]", fr("null"))))), "ssl_not_read empty no_error_row");
        assert_eq!(words(&b(f(&format!("[{},{}]", fr("null"), fr(r#""setting could not be applied""#))))), "ssl_not_read empty error_row");
        assert_eq!(words(&b(f(r#"[{"sourcefile":"x"}]"#))), "ssl_not_read empty column_absent");
        assert_eq!(words(&b(f("7"))), "ssl_not_read empty not_list");
    }
}
