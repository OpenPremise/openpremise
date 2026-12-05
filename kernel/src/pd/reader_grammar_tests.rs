//! Contract tests holding `kernel/tables/pg/pg-reader-grammar.json` equal to the eight PostgreSQL raw-file readers.

use super::{
    conf_path, hba, lr_doc, rep, server_release, tls, EARLIER_MARKER, MAJORS, WITHHELD_LINE, WITHHELD_LINE_REASONS,
    WITHHELD_VALUE,
};
use crate::json::{self, Value};
use crate::trunk::step::Optional;

const GRAMMAR_JSON: &str = include_str!(concat!(env!("CARGO_MANIFEST_DIR"), "/tables/pg/pg-reader-grammar.json"));

fn str_list(v: &Value) -> Vec<&str> {
    match v {
        Value::Arr(a) => a.iter().map(|x| x.as_str().expect("string element")).collect(),
        other => panic!("expected array, got {other:?}"),
    }
}

fn obj_keys(v: &Value) -> Vec<&str> {
    match v {
        Value::Obj(m) => m.iter().map(|(k, _)| k.as_str()).collect(),
        other => panic!("expected object, got {other:?}"),
    }
}

#[test]
fn reader_grammar_table_matches_constants_and_schema() {
    let root = json::parse_unique(GRAMMAR_JSON.as_bytes()).expect("valid unique JSON");
    assert_eq!(root.get("schema").and_then(Value::as_str), Some("openpremise.reader-grammar/v1"));

    let mut top = obj_keys(&root);
    top.sort_unstable();
    assert_eq!(top, ["handed", "major", "markers", "not_read", "notes", "readers", "schema"]);

    let major = root.get("major").expect("major");
    assert_eq!(str_list(major.get("words").expect("major.words")), MAJORS);

    let markers = root.get("markers").expect("markers");
    let wl = markers.get("withheld_line").expect("markers.withheld_line");
    assert_eq!(wl.get("prefix").and_then(Value::as_str), Some(WITHHELD_LINE));
    assert_eq!(str_list(wl.get("codes").expect("codes")), WITHHELD_LINE_REASONS);
    assert_eq!(markers.get("withheld_value").and_then(Value::as_str), Some(WITHHELD_VALUE));

    let cm = markers.get("comment_marker").expect("markers.comment_marker");
    assert_eq!(cm.get("text").and_then(Value::as_str), Some(EARLIER_MARKER));
    assert!(matches!(cm.get("known"), Some(Value::Bool(true))));

    let readers = root.get("readers").expect("readers");
    let mut rnames = obj_keys(readers);
    rnames.sort_unstable();
    assert_eq!(
        rnames,
        ["conf_path", "hba", "lr_doc", "rep_settings", "server_release", "ssl_on", "tls_access", "tls_settings"]
    );

    let fail_closed = ["unread", "not_read", "parse_error"];
    for name in rnames {
        let r = readers.get(name).expect("reader");
        let mut rkeys = obj_keys(r);
        rkeys.sort_unstable();
        assert_eq!(
            rkeys,
            [
                "blank",
                "comment",
                "comment_marker",
                "continuation",
                "decode",
                "files",
                "includes",
                "line_end",
                "major",
                "major_mismatch",
                "outcome_words",
                "profiles",
                "rules_read",
                "sidecar_gate",
                "source",
                "withheld_line",
                "withheld_value",
            ],
            "reader {name} key set"
        );
        let wl_word = r.get("withheld_line").and_then(Value::as_str).expect("withheld_line");
        assert!(fail_closed.contains(&wl_word), "reader {name} withheld_line={wl_word}");
        match r.get("withheld_value") {
            Some(Value::Null) => {}
            Some(Value::Str(w)) => assert!(fail_closed.contains(&w.as_str()), "reader {name} withheld_value={w}"),
            other => panic!("reader {name} withheld_value={other:?}"),
        }
        let cm_word = r.get("comment_marker").and_then(Value::as_str).expect("comment_marker");
        assert!(["sidecar_count", "unread", "not_read"].contains(&cm_word), "reader {name} comment_marker={cm_word}");
        let inc_case = r.get("includes").and_then(|i| i.get("case")).and_then(Value::as_str).expect("includes.case");
        assert_eq!(inc_case, "any", "reader {name} includes.case");
    }

    let hba_cont = readers.get("hba").and_then(|r| r.get("continuation")).expect("hba.continuation");
    assert_eq!(str_list(hba_cont.get("joins_at").expect("joins_at")), hba::JOINS);
    assert_eq!(hba_cont.get("comment_line_at_joins").and_then(Value::as_str), Some("join"));
    assert_eq!(hba_cont.get("comment_line_at_other").and_then(Value::as_str), Some("unread"));

    let tls_cont = readers.get("tls_access").and_then(|r| r.get("continuation")).expect("tls_access.continuation");
    assert_eq!(tls_cont.get("comment_line_at_joins").and_then(Value::as_str), Some("unread"));
    assert_eq!(tls_cont.get("comment_line_at_other").and_then(Value::as_str), Some("unread"));
}

#[test]
fn hba_earlier_marker_and_soundness_probes() {
    let m = EARLIER_MARKER;
    let two_markers = format!("{m}\nlocal all all peer\n{m}\nhost all all 198.51.100.0/24 scram-sha-256\n");

    // em1: k = 2, B = 2 -> complete
    let sc_ok = br#"{"redaction_withheld":[{"file":"raw/pg_hba.conf","field":"line:comment:withheld_whole","count":2}]}"#;
    assert_eq!(hba::probe_hba(two_markers.as_bytes(), "16", Some(sc_ok)), ("complete", 2));

    // em2: k = 2, B = 1 -> unread
    let sc_short = br#"{"redaction_withheld":[{"file":"raw/pg_hba.conf","field":"line:comment:withheld_whole","count":1}]}"#;
    assert_eq!(hba::probe_hba(two_markers.as_bytes(), "16", Some(sc_short)).0, "unread");

    // em3: rule label present -> unread
    let sc_rule = br#"{"redaction_withheld":[{"file":"raw/pg_hba.conf","field":"line:comment:withheld_whole","count":2},{"file":"raw/pg_hba.conf","field":"line:record:withheld_whole (positional fields not retainable)","count":1}]}"#;
    assert_eq!(hba::probe_hba(two_markers.as_bytes(), "16", Some(sc_rule)).0, "unread");

    // em4: two split rows of count 1 sum to 2 -> complete
    let sc_split = br#"{"redaction_withheld":[{"file":"raw/pg_hba.conf","field":"line:comment:withheld_whole","count":1},{"file":"raw/pg_hba.conf","field":"line:comment:withheld_whole","count":1}]}"#;
    assert_eq!(hba::probe_hba(two_markers.as_bytes(), "16", Some(sc_split)), ("complete", 2));

    // em5: bare file name -> unread
    let sc_bare = br#"{"redaction_withheld":[{"file":"pg_hba.conf","field":"line:comment:withheld_whole","count":2}]}"#;
    assert_eq!(hba::probe_hba(two_markers.as_bytes(), "16", Some(sc_bare)).0, "unread");

    // em6: boolean count skipped -> unread
    let sc_bool = br#"{"redaction_withheld":[{"file":"raw/pg_hba.conf","field":"line:comment:withheld_whole","count":true}]}"#;
    assert_eq!(hba::probe_hba(two_markers.as_bytes(), "16", Some(sc_bool)).0, "unread");

    // em8: VT split counts twice (k = 2 vs B = 1) -> unread
    let vt = format!("{m}\x0b{m}\nhost all all 198.51.100.0/24 scram-sha-256\n");
    assert_eq!(hba::probe_hba(vt.as_bytes(), "16", Some(sc_short)).0, "unread");

    // em9: trailing blank is not a marker -> no sidecar required
    let trail = format!("{m} \nhost all all 198.51.100.0/24 scram-sha-256\n");
    assert_eq!(hba::probe_hba(trail.as_bytes(), "16", None), ("complete", 1));

    // em10: CR run before LF still counts as marker
    let crlf = format!("{m}\r\r\nhost all all 198.51.100.0/24 scram-sha-256\n");
    assert_eq!(hba::probe_hba(crlf.as_bytes(), "16", Some(sc_short)), ("complete", 1));
    assert_eq!(hba::probe_hba(crlf.as_bytes(), "16", None).0, "unread");

    // mixed generation (connection + session objects) -> unread
    let sc_mix = br#"{"connection":{},"session":{},"redaction_withheld":[{"file":"raw/pg_hba.conf","field":"line:comment:withheld_whole","count":2}]}"#;
    assert_eq!(hba::probe_hba(two_markers.as_bytes(), "16", Some(sc_mix)).0, "unread");

    // duplicate JSON key keeps last value
    let sc_dup = br#"{"redaction_withheld":[],"redaction_withheld":[{"file":"raw/pg_hba.conf","field":"line:comment:withheld_whole","count":2}]}"#;
    assert_eq!(hba::probe_hba(two_markers.as_bytes(), "16", Some(sc_dup)), ("complete", 2));

    // trailing CR run directly after backslash -> unread (both on line 1 and inside a continuation chain)
    let cr_bs = b"host all all 198.51.100.0/24 \\\r\r\n  scram-sha-256\n";
    assert_eq!(hba::probe_hba(cr_bs, "16", None).0, "unread");
    let cr_bs_cont = b"# comment \\\nstill comment \\\r\r\nhost all all 198.51.100.0/24 trust\n";
    assert_eq!(hba::probe_hba(cr_bs_cont, "16", None), ("unread", 0));

    // withheld_line marker on a continued line is never swallowed into a comment
    let wl_cont = b"# comment \\\n!collect_pg-withheld line 2 reason HBA-POSITIONAL\n";
    assert_eq!(hba::probe_hba(wl_cont, "16", None).0, "unread");

    // comment-only backslash: joins at 14..18 (swallowing next line), unread at outside
    let c_bs = b"# comment \\\nhost all all 198.51.100.0/24 scram-sha-256\n";
    assert_eq!(hba::probe_hba(c_bs, "16", None), ("complete", 0));
    assert_eq!(hba::probe_hba(c_bs, "outside", None).0, "unread");

    // uppercase INCLUDE directive -> beyond_reader
    let inc = b"INCLUDE 'other.conf'\nhost all all 198.51.100.0/24 scram-sha-256\n";
    assert_eq!(hba::probe_hba(inc, "16", None).0, "beyond_reader");
}

#[test]
fn lr_doc_and_tls_access_probes() {
    let m = EARLIER_MARKER;
    let one = format!("{m}\nhost all all 198.51.100.0/24 scram-sha-256\n");
    let sc_ok = br#"{"redaction_withheld":[{"file":"raw/pg_hba.conf","field":"line:comment:withheld_whole","count":1}]}"#;

    // lr_doc earlier marker, later marker, uppercase INCLUDE
    assert_eq!(lr_doc::probe_access(one.as_bytes(), Some(sc_ok)), Some(1));
    assert_eq!(lr_doc::probe_access(one.as_bytes(), None), None);
    assert_eq!(lr_doc::probe_access(b"!collect_pg-withheld line 1 reason HBA-POSITIONAL\n", None), None);
    assert_eq!(lr_doc::probe_access(b"INCLUDE 'extra.conf'\n", None), None);

    // tls_access earlier marker, comment-only backslash, uppercase INCLUDE, later marker
    let entries = vec![["file:raw/pg_hba.conf".into(), "observed".into(), "file".into(), String::new()]];
    assert_eq!(tls::records(Some(one.as_bytes()), &entries, Some(sc_ok)).0, "complete");
    assert_eq!(tls::records(Some(one.as_bytes()), &entries, None).0, "unread");
    let c_bs = b"# comment \\\nhost all all 198.51.100.0/24 scram-sha-256\n";
    assert_eq!(tls::records(Some(c_bs), &entries, None).0, "unread");
    assert_eq!(tls::records(Some(b"INCLUDE 'extra.conf'\n"), &entries, None).0, "unread");
    assert_eq!(tls::records(Some(b"!collect_pg-withheld line 1 reason HBA-POSITIONAL\n"), &entries, None).0, "unread");
}

#[test]
fn all_five_settings_readers_fail_closed_on_markers_case_includes_and_withheld_value() {
    let later = "!collect_pg-withheld line 2 reason CONF-UNPARSED-LINE\n";
    let earlier = format!("{EARLIER_MARKER}\n");
    let hand = |s: &str| Optional::Handed(s.as_bytes().to_vec());

    // 1. ssl_on
    assert_eq!(hba::ssl_on(&hand("SSL = on\n"), &Optional::NotHanded, &Optional::NotHanded), Some(true));
    assert_eq!(hba::ssl_on(&hand("ssl = off\nINCLUDE 'extra.conf'\n"), &Optional::NotHanded, &Optional::NotHanded), None);
    assert_eq!(hba::ssl_on(&hand(&format!("ssl = on\n{later}")), &Optional::NotHanded, &Optional::NotHanded), None);
    assert_eq!(hba::ssl_on(&hand(&format!("ssl = on\n{earlier}")), &Optional::NotHanded, &Optional::NotHanded), None);
    assert_eq!(
        hba::ssl_on(&hand(&format!("ssl = on\nssl = '{WITHHELD_VALUE}'\n")), &Optional::NotHanded, &Optional::NotHanded),
        None
    );
    assert_eq!(hba::ssl_on(&hand("ssl = on\nssl off\n"), &Optional::NotHanded, &Optional::NotHanded), Some(false));
    assert_eq!(
        hba::ssl_on(&hand(&format!("ssl = on\nssl '{WITHHELD_VALUE}'\n")), &Optional::NotHanded, &Optional::NotHanded),
        None
    );
    assert_eq!(hba::ssl_on(&hand("ssl = on\nssl = ''\n"), &Optional::NotHanded, &Optional::NotHanded), None);
    assert_eq!(hba::ssl_on(&hand("ssl = on\nssl = \"off\"\n"), &Optional::NotHanded, &Optional::NotHanded), None);
    assert_eq!(hba::ssl_on(&hand("ssl = bogus\n"), &Optional::NotHanded, &Optional::NotHanded), None);
    assert_eq!(hba::ssl_on(&hand("ssl = o\n"), &Optional::NotHanded, &Optional::NotHanded), None);
    assert_eq!(hba::ssl_on(&hand("ssl = t\n"), &Optional::NotHanded, &Optional::NotHanded), Some(true));
    assert_eq!(hba::ssl_on(&hand("ssl = f\n"), &Optional::NotHanded, &Optional::NotHanded), Some(false));

    // 2. tls_settings
    let (mut vals, mut dirs) = (Vec::new(), Vec::new());
    assert!(tls::conf_values(b"ssl = on\n", &mut vals, &mut dirs));
    assert!(!tls::conf_values(format!("ssl = on\n{later}").as_bytes(), &mut vals, &mut dirs));
    assert!(!tls::conf_values(format!("ssl = on\n{earlier}").as_bytes(), &mut vals, &mut dirs));
    assert!(!tls::conf_values(format!("ssl_ca_file = '{WITHHELD_VALUE}'\n").as_bytes(), &mut vals, &mut dirs));
    assert!(!tls::conf_values(b"INCLUDE 'extra.conf'\n", &mut vals, &mut dirs));

    // 3. rep_settings (shared with po/setting.rs)
    let (mut last, mut dirs) = (None, Vec::new());
    assert!(rep::conf_values(b"wal_level = replica\n", "wal_level", &mut last, &mut dirs));
    assert!(!rep::conf_values(format!("wal_level = replica\n{later}").as_bytes(), "wal_level", &mut last, &mut dirs));
    assert!(!rep::conf_values(format!("wal_level = replica\n{earlier}").as_bytes(), "wal_level", &mut last, &mut dirs));
    assert!(!rep::conf_values(
        format!("wal_level = '{WITHHELD_VALUE}'\n").as_bytes(),
        "wal_level",
        &mut last,
        &mut dirs
    ));
    assert!(!rep::conf_values(b"INCLUDE 'extra.conf'\n", "wal_level", &mut last, &mut dirs));

    // 4. conf_path
    assert_eq!(conf_path(b"SEARCH_PATH = 'public'\n"), (Some("public".to_string()), true));
    assert!(!conf_path(b"search_path = 'public'\nINCLUDE 'extra.conf'\n").1);
    assert!(!conf_path(format!("search_path = 'public'\n{later}").as_bytes()).1);
    assert!(!conf_path(format!("search_path = 'public'\n{earlier}").as_bytes()).1);
    assert!(!conf_path(format!("search_path = '{WITHHELD_VALUE}'\n").as_bytes()).1);

    // 5. server_release (sync_list is index 16)
    let decl = Value::Obj(Vec::new());
    let snap = Value::Obj(Vec::new());
    let clean = b"synchronous_standby_names = 's1'\n";
    let ok = server_release::server_release(&decl, None, &snap, None, None, Some(clean));
    assert_eq!(ok[16].as_str(), Some("some"));

    let bad_later = format!("synchronous_standby_names = 's1'\n{later}");
    let r1 = server_release::server_release(&decl, None, &snap, None, Some(bad_later.as_bytes()), Some(clean));
    assert_eq!(r1[16].as_str(), Some("not_read"));

    let bad_earlier = format!("synchronous_standby_names = 's1'\n{earlier}");
    let r2 = server_release::server_release(&decl, None, &snap, None, None, Some(bad_earlier.as_bytes()));
    assert_eq!(r2[16].as_str(), Some("not_read"));

    let r3 = server_release::server_release(&decl, None, &snap, None, None, Some(b"INCLUDE 'extra.conf'\n"));
    assert_eq!(r3[16].as_str(), Some("not_read"));

    let bad_val = format!("synchronous_standby_names = '{WITHHELD_VALUE}'\n");
    let r4 = server_release::server_release(&decl, None, &snap, None, None, Some(bad_val.as_bytes()));
    assert_eq!(r4[16].as_str(), Some("not_read"));

    let bad_unq = format!("synchronous_standby_names = 's1'\nsynchronous_standby_names = {WITHHELD_VALUE}\n");
    let r5 = server_release::server_release(&decl, None, &snap, None, None, Some(bad_unq.as_bytes()));
    assert_eq!(r5[16].as_str(), Some("not_read"));

    let bad_unterm = b"synchronous_standby_names = 's1'\nsynchronous_standby_names = 'unterminated\n";
    let r6 = server_release::server_release(&decl, None, &snap, None, None, Some(bad_unterm));
    assert_eq!(r6[16].as_str(), Some("not_read"));

    let no_sep = b"synchronous_standby_names's2'\n";
    let r7 = server_release::server_release(&decl, None, &snap, None, None, Some(no_sep));
    assert_eq!(r7[16].as_str(), Some("some"));

    let no_sep_wh = format!("synchronous_standby_names = 's1'\nsynchronous_standby_names'{WITHHELD_VALUE}'\n");
    let r8 = server_release::server_release(&decl, None, &snap, None, None, Some(no_sep_wh.as_bytes()));
    assert_eq!(r8[16].as_str(), Some("not_read"));

    // 5b. server_release on pg_hba.conf (hba_buffer_items is index 7)
    let hba_ok = server_release::server_release(
        &decl,
        None,
        &snap,
        Some(b"host all all 198.51.100.0/24 scram-sha-256\n"),
        None,
        None,
    );
    assert!(matches!(&hba_ok[7], Value::Int(s) if s == "0"));

    let hba_later = format!("host all all 198.51.100.0/24 scram-sha-256\n{later}");
    let h1 = server_release::server_release(&decl, None, &snap, Some(hba_later.as_bytes()), None, None);
    assert!(matches!(h1[7], Value::Null));

    let hba_earlier = format!("host all all 198.51.100.0/24 scram-sha-256\n{earlier}");
    let h2 = server_release::server_release(&decl, None, &snap, Some(hba_earlier.as_bytes()), None, None);
    assert!(matches!(h2[7], Value::Null));

    let h3 = server_release::server_release(&decl, None, &snap, Some(b"INCLUDE 'extra.conf'\n"), None, None);
    assert!(matches!(h3[7], Value::Null));

    let h4 = server_release::server_release(&decl, None, &snap, Some(b"include_if_exists extra.conf\n"), None, None);
    assert!(matches!(h4[7], Value::Null));

    let h5 = server_release::server_release(&decl, None, &snap, Some(b"include_dir hba.d\n"), None, None);
    assert!(matches!(h5[7], Value::Null));
}
