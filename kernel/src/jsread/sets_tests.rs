//! The closed sets' unit tests. Every expected value below was written by hand, before the code of sets.rs and
//! marks.rs, from the snapshot document's form (T7, T10, T15, T25, T26 and D6), the reader's page (P0, M1, M2 and
//! its closed sets) and grammar/TsIngest.lean (ParseRecord's missingNodes and errorMarks; reasons 8, 9 and 10). The
//! pinned head below is planted by hand: the four zero-width kinds, Identifier and Unknown by the numbers the
//! release's kinds table gives them, and the error flag and the three cache bits by the numbers of its node_flags
//! table; the data files are planted small, each of the form of the tracked ones.

use super::load::Stop;
use super::marks::{double_held_member, error_marks, missing_nodes, unread_name, NodeRow};
use super::sets::{sets_from_bytes, Sets};

const HEAD: &str = r#"{"kinds": [[0, "Unknown"], [1, "EndOfFileToken"], [80, "Identifier"], [233, "OmittedExpression"], [273, "ImportDeclaration"], [279, "ExportDeclaration"], [293, "JsxAttributes"], [308, "SourceFile"]], "node_flags": [[0, "None"], [7, "BlockScoped"], [262144, "ThisNodeHasError"], [1048576, "ThisNodeOrAnySubNodesHasError"], [2097152, "HasAggregatedChildData"], [268435456, "TypeCached"]], "dropped_members": [{"member": "kind", "reason": "r"}, {"flags_mask": 1048576, "reason": "r"}, {"flags_mask": 2097152, "reason": "r"}, {"flags_mask": 268435456, "reason": "r"}, {"rule": "no_taken_form", "reason": "r"}]}"#;

const ZW: &str = r#"{"set": "ZERO-WIDTH-KINDS", "about": "a", "entries": [{"name": "JsxAttributes", "why": "w"}, {"name": "OmittedExpression", "why": "w"}, {"name": "SourceFile", "why": "w"}, {"name": "EndOfFileToken", "why": "w"}]}"#;

const EF: &str = r#"{"set": "ERROR-FLAG", "about": "a", "entries": [{"name": "ThisNodeHasError", "why": "w"}]}"#;

const DH: &str = r#"{"set": "DOUBLE-HELD", "about": "a", "entries": [{"kind": "SourceFile", "member": "externalModuleIndicator", "first_key": "statements", "why": "w"}, {"kind": "ImportDeclaration", "member": "attributes", "first_key": "assertClause", "why": "w"}, {"kind": "ExportDeclaration", "member": "attributes", "first_key": "assertClause", "why": "w"}]}"#;

const MU: &str = r#"{"set": "MEMBERS-UNREAD", "about": "a", "entries": [{"name": "jsDoc", "why": "w"}, {"name": "externalModuleIndicator", "why": "w"}, {"name": "attributes", "why": "w"}, {"name": "planted_unread_member", "why": "w"}]}"#;

fn sets(head: &str, zw: &str, ef: &str, dh: &str, mu: &str) -> Result<Sets, String> {
    sets_from_bytes(head.as_bytes(), zw.as_bytes(), ef.as_bytes(), dh.as_bytes(), mu.as_bytes())
}

fn good() -> Sets {
    sets(HEAD, ZW, EF, DH, MU).expect("the planted good copy sets up")
}

fn n(kind: usize, flags: usize, pos: usize, start: usize, end: usize) -> NodeRow {
    NodeRow { kind, flags, pos, start, end }
}

fn names(v: &[String]) -> Vec<&str> {
    v.iter().map(|s| s.as_str()).collect()
}

// ---- D2: the setup of each set ----

#[test]
fn setup_good_copy() {
    let s = good();
    let zw: Vec<(&str, usize)> = s.zero_width_kinds().iter().map(|(n, k)| (n.as_str(), *k)).collect();
    assert_eq!(zw, vec![("JsxAttributes", 293), ("OmittedExpression", 233), ("SourceFile", 308), ("EndOfFileToken", 1)]);
    assert_eq!(s.error_flag(), ("ThisNodeHasError", 262144));
    let dh: Vec<(&str, usize, &str)> = s.double_held().iter().map(|(k, n, m)| (k.as_str(), *n, m.as_str())).collect();
    assert_eq!(
        dh,
        vec![
            ("SourceFile", 308, "externalModuleIndicator"),
            ("ImportDeclaration", 273, "attributes"),
            ("ExportDeclaration", 279, "attributes")
        ]
    );
    assert_eq!(names(s.members_unread()), vec!["jsDoc", "externalModuleIndicator", "attributes", "planted_unread_member"]);
}

#[test]
fn setup_zero_width_name_absent() {
    let zw = ZW.replace("\"SourceFile\"", "\"NoSuchKind\"");
    assert_eq!(
        sets(HEAD, &zw, EF, DH, MU).unwrap_err(),
        "the closed set ZERO-WIDTH-KINDS names \"NoSuchKind\", which the pinned copy's kinds table does not hold"
    );
}

#[test]
fn setup_error_flag_name_absent() {
    let ef = EF.replace("ThisNodeHasError", "NoSuchFlag");
    assert_eq!(
        sets(HEAD, ZW, &ef, DH, MU).unwrap_err(),
        "the closed set ERROR-FLAG names \"NoSuchFlag\", which the pinned copy's node_flags table does not hold"
    );
}

#[test]
fn setup_mask_covers_error_bit() {
    // The error bit alone as a fourth mask, and a mask of the error bit with the bit above it (262144 + 524288).
    let head = HEAD.replace("{\"rule\"", "{\"flags_mask\": 262144, \"reason\": \"r\"}, {\"rule\"");
    assert_eq!(
        sets(&head, ZW, EF, DH, MU).unwrap_err(),
        "the pinned copy's dropped_members mask 262144 covers ERROR-FLAG's bit \"ThisNodeHasError\" (262144)"
    );
    let head = HEAD.replace("{\"rule\"", "{\"flags_mask\": 786432, \"reason\": \"r\"}, {\"rule\"");
    assert_eq!(
        sets(&head, ZW, EF, DH, MU).unwrap_err(),
        "the pinned copy's dropped_members mask 786432 covers ERROR-FLAG's bit \"ThisNodeHasError\" (262144)"
    );
}

#[test]
fn setup_error_flag_not_one_bit() {
    let ef = EF.replace("ThisNodeHasError", "BlockScoped");
    assert_eq!(
        sets(HEAD, ZW, &ef, DH, MU).unwrap_err(),
        "the closed set ERROR-FLAG names \"BlockScoped\", which is 7 in the pinned copy's node_flags table, not one bit"
    );
    let two = EF.replace("}]}", "}, {\"name\": \"TypeCached\", \"why\": \"w\"}]}");
    assert_eq!(sets(HEAD, ZW, &two, DH, MU).unwrap_err(), "the closed set ERROR-FLAG is not of its form (not one entry)");
}

#[test]
fn setup_bare_number_refused() {
    // P0: an entry is a name with its why, never a bare number.
    let zw = ZW.replace("\"JsxAttributes\"", "293");
    assert_eq!(
        sets(HEAD, &zw, EF, DH, MU).unwrap_err(),
        "the closed set ZERO-WIDTH-KINDS is not of its form (an entry not a name with its why)"
    );
    let ef = EF.replace("{\"name\": \"ThisNodeHasError\", \"why\": \"w\"}", "262144");
    assert_eq!(
        sets(HEAD, ZW, &ef, DH, MU).unwrap_err(),
        "the closed set ERROR-FLAG is not of its form (an entry not a name with its why)"
    );
}

#[test]
fn setup_name_twice_and_other_set() {
    let zw = ZW.replace("\"SourceFile\"", "\"JsxAttributes\"");
    assert_eq!(sets(HEAD, &zw, EF, DH, MU).unwrap_err(), "the closed set ZERO-WIDTH-KINDS names \"JsxAttributes\" twice");
    assert_eq!(
        sets(HEAD, EF, EF, DH, MU).unwrap_err(),
        "the closed set ZERO-WIDTH-KINDS is not of its form (its set is not ZERO-WIDTH-KINDS)"
    );
}

#[test]
fn setup_double_held_outside_members_unread() {
    let mu = MU.replace("{\"name\": \"attributes\", \"why\": \"w\"}, ", "");
    assert_eq!(
        sets(HEAD, ZW, EF, DH, &mu).unwrap_err(),
        "the closed set DOUBLE-HELD names \"attributes\", which MEMBERS-UNREAD does not hold"
    );
    let dh = DH.replace("\"first_key\": \"statements\", ", "");
    assert_eq!(
        sets(HEAD, ZW, EF, &dh, MU).unwrap_err(),
        "the closed set DOUBLE-HELD is not of its form (an entry not a kind and a member with its first key and its why)"
    );
}

#[test]
fn setup_double_held_pairs() {
    // a bare name (the earlier form) is not a pair
    let bare = DH.replace("\"kind\": \"SourceFile\", \"member\": \"externalModuleIndicator\"", "\"name\": \"externalModuleIndicator\"");
    assert_eq!(
        sets(HEAD, ZW, EF, &bare, MU).unwrap_err(),
        "the closed set DOUBLE-HELD is not of its form (an entry not a kind and a member with its first key and its why)"
    );
    // a kind the pinned kinds table does not hold is a setup fault
    let other = DH.replace("\"kind\": \"ExportDeclaration\"", "\"kind\": \"NoSuchKind\"");
    assert_eq!(
        sets(HEAD, ZW, EF, &other, MU).unwrap_err(),
        "the closed set DOUBLE-HELD names \"NoSuchKind\", which the pinned copy's kinds table does not hold"
    );
    // a pair twice
    let twice = DH.replace("\"kind\": \"ExportDeclaration\"", "\"kind\": \"ImportDeclaration\"");
    assert_eq!(
        sets(HEAD, ZW, EF, &twice, MU).unwrap_err(),
        "the closed set DOUBLE-HELD names the pair (\"ImportDeclaration\", \"attributes\") twice"
    );
}

// ---- D3: M1, missing nodes ----

#[test]
fn m1_listed_kinds_not_missing() {
    let s = good();
    // An empty file: the source file node and the end-of-file mark, both at 0.
    assert_eq!(missing_nodes(&[n(308, 0, 0, 0, 0), n(1, 0, 0, 0, 0)], &s), Vec::<usize>::new());
    // <a/>-like: a zero-width attributes node at 2; [1,,2]-like: a zero-width omitted expression at 3; the
    // end-of-file mark zero-width at the file's end, 5.
    let t = [n(308, 0, 0, 0, 5), n(293, 0, 2, 2, 2), n(233, 0, 3, 3, 3), n(1, 0, 5, 5, 5)];
    assert_eq!(missing_nodes(&t, &s), Vec::<usize>::new());
}

#[test]
fn m1_unlisted_zero_width_missing() {
    let s = good();
    // A zero-width Identifier (kind 80) at 1: missing, at its position 1.
    assert_eq!(missing_nodes(&[n(308, 0, 0, 0, 3), n(80, 0, 1, 1, 1)], &s), vec![1]);
    // An Identifier with width is not missing; two zero-width nodes of unlisted kinds (Identifier at 5, kind 59 at 2)
    // are both missing, in the node table's order; the listed kinds beside them are not.
    let t = [n(308, 0, 0, 0, 9), n(80, 0, 0, 0, 3), n(80, 0, 5, 5, 5), n(293, 0, 6, 6, 6), n(59, 0, 2, 2, 2), n(1, 0, 9, 9, 9)];
    assert_eq!(missing_nodes(&t, &s), vec![5, 2]);
    // An empty source file's kind is listed; the same node of an unlisted kind (Unknown, 0) is missing at 0.
    assert_eq!(missing_nodes(&[n(0, 0, 0, 0, 0)], &s), vec![0]);
}

// ---- D4: M2, error marks ----

#[test]
fn m2_flagged_and_unflagged() {
    let s = good();
    // A flagged node is a mark at its START (3), not its pos (2); with another bit beside it, the same.
    assert_eq!(error_marks(&[n(308, 0, 0, 0, 9), n(245, 262144, 2, 3, 5)], &s), vec![3]);
    assert_eq!(error_marks(&[n(308, 0, 0, 0, 9), n(245, 262144 + 1, 2, 3, 5)], &s), vec![3]);
    // Unflagged: no bit, or only a cache bit.
    assert_eq!(error_marks(&[n(308, 0, 0, 0, 9), n(245, 0, 2, 3, 5)], &s), Vec::<usize>::new());
    assert_eq!(error_marks(&[n(308, 1048576, 0, 0, 9), n(245, 2097152, 2, 3, 5)], &s), Vec::<usize>::new());
    // Two marks, in the node table's order.
    assert_eq!(error_marks(&[n(308, 262144, 0, 1, 9), n(80, 262144, 4, 4, 4)], &s), vec![1, 4]);
}

// ---- D5: T26 (c), a member of DOUBLE-HELD ----

#[test]
fn t26c_double_held_both_ways() {
    let s = good();
    assert_eq!(double_held_member(308, "externalModuleIndicator", &s), Err(Stop::FrameUnreadable));
    assert_eq!(double_held_member(273, "attributes", &s), Err(Stop::FrameUnreadable));
    assert_eq!(double_held_member(279, "attributes", &s), Err(Stop::FrameUnreadable));
    assert_eq!(double_held_member(308, "statements", &s), Ok(()));
    assert_eq!(double_held_member(273, "assertClause", &s), Ok(()));
    // the same member under a parent of another kind is read: a JSX element's attributes (JsxSelfClosingElement,
    // kind 286 at 6.0.3) and an import type's (ImportType, 206)
    assert_eq!(double_held_member(286, "attributes", &s), Ok(()));
    assert_eq!(double_held_member(206, "attributes", &s), Ok(()));
    assert_eq!(double_held_member(273, "externalModuleIndicator", &s), Ok(()));
}

#[test]
fn h6_members_unread() {
    let s = good();
    assert_eq!(unread_name("jsDoc", &s), Ok(()));
    assert_eq!(unread_name("attributes", &s), Ok(()));
    assert_eq!(unread_name("noSuchMember", &s), Err(Stop::OtherRelease));
}
