//! The JavaScript line's input beside the Python line's: a `Js` input built from a planted reading and a planted
//! declaration stops at the match of every step of the Python and the data profiles' lists; the step's fifth stack
//! is reached by its own resolver over its own list and never by `Stack::of`; no stack's word is empty; and the
//! identity form has one body for the fifth stack as for the three Python ones.

use std::collections::BTreeMap;

use crate::eval::kinds::KindList;
use crate::jsread::goal::{Goal, GoalOutcome};
use crate::jsread::listing::{self, GoalsMember};
use crate::jsread::load::{self, Bounds, Entry, FileMode, Records};
use crate::trunk::declared_form::{self, Stack};
use crate::trunk::step::{self, Caps, Handed, Input, JsFile, JsInput, Stop};

/// The JavaScript word of the fifth stack.
const JS_WORD: &str = "typescript/express";

/// A planted declaration of the identity form, a leading byte order mark before it.
fn planted_declaration() -> Vec<u8> {
    let mut b = b"\xef\xbb\xbf".to_vec();
    b.extend_from_slice(br#"{"schema":"assure.identity.declaration/v1","stack":"typescript/express"}"#);
    b
}

/// The reader's bounds, wide enough for the planted files.
fn bounds() -> Bounds {
    Bounds { path_bytes: 256, file_bytes: 4096, tree_depth: 64, json_depth: 64, file_count: 16, total_bytes: 65536 }
}

/// A `Js` input: two planted files, the reader's listing of them by a planted goal function that decides no case,
/// planted decided goals and records, the goals member where nothing is read, and the declaration as the step gives
/// it back for the fifth stack.
fn planted_js() -> Input {
    let files = vec![
        JsFile { path: b"package.json".to_vec(), mode: FileMode::Regular, bytes: br#"{"type":"commonjs"}"#.to_vec() },
        JsFile { path: b"src/app.js".to_vec(), mode: FileMode::Regular, bytes: b"module.exports = 1;\n".to_vec() },
    ];
    let entries = files
        .iter()
        .map(|f| (f.path.clone(), Entry::File { mode: f.mode, bytes: f.bytes.clone(), records: Records::Zero }))
        .collect();
    let read = load::Input { entries, bounds: bounds() };
    let reading = listing::reading(&|_, _| None, &read);
    let decided = vec![(b"src/app.js".to_vec(), GoalOutcome::Decided(Goal::Script))];
    let stack = Stack::of_js(JS_WORD).expect("the fifth stack by its own resolver");
    let made = declared_form::step("facts", stack, &planted_declaration(), None, None, None, None)
        .unwrap_or_else(|e| panic!("the step refused: {}", e.line()));
    Input::Js(JsInput {
        files,
        reading,
        decided_goals: decided,
        maker_record: vec![(b"src/app.js".to_vec(), None)],
        goals: GoalsMember::new(Vec::new()),
        declaration: made.declaration,
        declaration_made: made.form,
    })
}

/// Every step of a list, handed the input with nothing made before it: none makes a fact; each that stops gives the
/// plain stop; the count that stop is given back. A step that reads an earlier step's facts first finds none and
/// makes none, before it reaches its profile's match.
fn no_step_makes_a_fact(list: &str, steps: &[step::Entry], input: &Input) -> usize {
    let kinds = KindList { files: Vec::new() };
    let caps: Caps = BTreeMap::new();
    let handed = Handed { input, kinds: &kinds, caps: &caps, made: &[], prepared: &[] };
    assert!(!steps.is_empty(), "{list}: no step");
    let mut stopped = 0;
    for e in steps {
        match (e.step)(&handed) {
            Err(s) => {
                assert_eq!(s, Stop, "{list}: {} stopped with a cause", e.name);
                stopped += 1;
            }
            Ok(m) => assert!(m.is_empty(), "{list}: {} made {} facts of a Js input", e.name, m.len()),
        }
    }
    stopped
}

#[test]
fn a_js_input_stops_at_each_python_and_data_profile_match() {
    let input = planted_js();
    let kinds = KindList { files: Vec::new() };
    let caps: Caps = BTreeMap::new();
    let handed = Handed { input: &input, kinds: &kinds, caps: &caps, made: &[], prepared: &[] };
    // the three Python profiles' matches, called by name
    assert!(matches!(crate::django::input(&handed), Err(s) if s == Stop));
    assert!(matches!(crate::flask::input(handed.input), Err(s) if s == Stop));
    assert!(matches!(crate::stdhttp::input(&handed), Err(s) if s == Stop));
    // every list, step by step: each list's steps that reach its match stop there, and no step makes a fact
    for (list, steps) in [
        ("django", crate::django::STEPS),
        ("flask", crate::flask::STEPS),
        ("stdhttp", crate::stdhttp::STEPS),
        ("ho", crate::ho::STEPS),
        ("my", crate::my::STEPS),
        ("pd", crate::pd::STEPS),
        ("po", crate::po::STEPS),
    ] {
        let stopped = no_step_makes_a_fact(list, steps, &input);
        assert!(stopped > 0, "{list}: no step reached the match and stopped");
    }
}

#[test]
fn the_planted_js_input_carries_the_declaration_as_the_step_gives_it() {
    let Input::Js(j) = planted_js() else { panic!("not a Js input") };
    let handed = planted_declaration();
    assert_eq!(j.declaration, handed[3..].to_vec());
    assert_eq!(j.declaration_made, handed[3..].to_vec());
    assert!(matches!(j.reading, listing::Reading::Paths(ref p) if p.len() == 2));
    assert_eq!(j.decided_goals.len(), j.maker_record.len());
}

/// Every stack, by a match that names each: a stack added later is a line here.
fn every_stack() -> Vec<Stack> {
    let all = vec![Stack::FastApi, Stack::Django, Stack::StdlibHttp, Stack::Flask, Stack::TsExpress, Stack::TsNextJs];
    for s in &all {
        match s {
            Stack::FastApi | Stack::Django | Stack::StdlibHttp | Stack::Flask | Stack::TsExpress | Stack::TsNextJs => {}
        }
    }
    all
}

#[test]
fn no_stack_word_is_empty() {
    for s in every_stack() {
        assert!(!s.word().is_empty(), "{s:?} has the empty word");
    }
    assert_eq!(Stack::TsExpress.word(), JS_WORD);
}

#[test]
fn each_stack_word_resolves_back_to_its_stack_by_its_own_resolver() {
    for s in every_stack() {
        let back = match s {
            Stack::TsExpress | Stack::TsNextJs => Stack::of_js(s.word()),
            _ => Stack::of(s.word()),
        };
        assert_eq!(back, Some(s), "{s:?}");
    }
}

#[test]
fn the_fifth_stack_is_reached_by_its_own_resolver_and_never_by_of() {
    assert_eq!(Stack::of_js(JS_WORD), Some(Stack::TsExpress));
    assert_eq!(Stack::of(JS_WORD), None);
    assert_eq!(declared_form::WORDS.len(), 4);
    for (w, s) in declared_form::WORDS {
        assert_ne!(s, Stack::TsExpress, "{w}");
        assert_eq!(Stack::of_js(w), None, "{w}");
    }
    for (w, s) in declared_form::JS_WORDS {
        assert_eq!(Stack::of(w), None, "{w}");
        assert_eq!(Stack::of_js(w), Some(s), "{w}");
    }
}

#[test]
fn the_fifth_stack_takes_the_identity_form_of_the_three() {
    let handed = planted_declaration();
    let js = declared_form::step("facts", Stack::TsExpress, &handed, None, None, None, None).ok().expect("made");
    let py = declared_form::step("facts", Stack::FastApi, &handed, None, None, None, None).ok().expect("made");
    assert_eq!(js.form, handed[3..].to_vec());
    assert_eq!(js.form, py.form);
    assert_eq!(js.declaration, py.declaration);
    assert_eq!(js.notes, py.notes);
    assert!(js.notes.leading_mark_removed);
    assert!(js.notes.notes.is_empty() && js.notes.default_entries.is_empty());
    let not_object = declared_form::step("facts", Stack::TsExpress, b"[]", None, None, None, None).err();
    assert_eq!(not_object.map(|e| e.line()), Some("facts: declaration: refused: not_one_object".to_string()));
}

#[test]
fn express_profile_uses_the_existing_typescript_declaration() {
    let profile = crate::trunk::facts::Profile::of("javascript/express").expect("built profile");
    assert!(profile.stop().is_none());
    assert_eq!(Stack::for_profile(profile.word()), Some(Stack::TsExpress));
    assert_eq!(Stack::TsExpress.word(), JS_WORD);
}
