//! The closed lists' words: `assure-kernel profile-words --out FILE` renders the profile words that the function
//! `words` of kernel/src/trunk/facts.rs gives, `assure-kernel check-lists --out FILE` renders the check word's
//! closed lists as `check --closed-lists` does, and `assure-kernel answer-words --out FILE` renders the answer
//! vocabulary: the reading words the evaluating word parses (kernel/src/eval/words.rs `READING_WORDS`) and the
//! reasons the claims writer writes (kernel/src/claims.rs `REASONS`), from those constants; each word holds its
//! rendered bytes to the build's copy of its file, taken in below at build time, and gives them back to be written
//! only where the two are equal. The three included constants are read by this module's three word functions alone,
//! to compare, and by no function that the facts, check, evaluating or claims word calls. The module's stop lines,
//! each with nothing written: `profile-words: refused: word_inside_word: A: B`, `profile-words: refused:
//! file_not_the_list`, `check-lists: refused: file_not_the_lists` and `answer-words: refused: file_not_the_list`.

use crate::eval::words::{READING_WORDS, Reading};
use crate::json::{self, Value};
use crate::k1::Fail;

/// The build's copy of kernel/lists/PROFILE-WORDS.json.
const PROFILE_WORDS_FILE: &[u8] = include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/lists/PROFILE-WORDS.json"));
/// The build's copy of kernel/lists/CHECK-LISTS.json.
const CHECK_LISTS_FILE: &[u8] = include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/lists/CHECK-LISTS.json"));
/// The build's copy of kernel/lists/ANSWER-WORDS.json.
const ANSWER_WORDS_FILE: &[u8] = include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/lists/ANSWER-WORDS.json"));

/// The schema word of the profile words' document.
const PROFILE_WORDS_SCHEMA: &str = "assure-core.facts.profile-words/v1";
/// The schema word of the answer words' document.
const ANSWER_WORDS_SCHEMA: &str = "assure-core.claims.answer-words/v1";

/// The members the claims writer sets to a value that is not null on every claim that carries a reason, at every
/// line that writes one and on every input (kernel/src/claims.rs `claim`): such a claim's word is not established.
const BESIDE_EVERY: [&str; 12] = [
    "claim_id",
    "fact_ids",
    "gap_causes",
    "gaps",
    "held_at",
    "obligation_id",
    "premise_ids",
    "reader_ids",
    "stated",
    "unproved",
    "word",
    "work",
];

/// What the claims writer writes with one reason: the reading of the claim's word, the members it sets beside the
/// reason at every line and on every input beyond `BESIDE_EVERY`, those it sets at some lines or for some inputs
/// only, and whether it also writes the reason as the member `reason` of a gap cause object.
struct Written {
    reading: Reading,
    beside: &'static [&'static str],
    beside_at_some: &'static [&'static str],
    gap_cause: bool,
}

/// One entry for each reason of kernel/src/claims.rs `REASONS`, in that list's order; the length is the list's, so a
/// reason added to the list without its entry here, or an entry without its reason, does not build.
/// `reading` is set beside a reason at some lines: on every claim of an obligation that a reading grades item names,
/// whatever its reason (kernel/src/claims.rs `claim`), and beside `reading_below_asked` at every line. Where the
/// table binds the answer fact's word to an authority (its `authority_words`), the claim carries that word as
/// `answer_word` and the line's `authority`, whatever its reason; of the reasons, only `premise_unfooted`,
/// `answer_word` and `reading_below_asked` are written from a known answer fact whose word a table may list, so
/// `authority` stands at some lines beside those three, and `answer_word` beside `premise_unfooted` too. Where the
/// table asks every claim of a known answer to carry its word (its `answer_words_carried`), no entry here moves: of
/// the reasons written from a known answer fact, `answer_word`, `no_case` and `reading_below_asked` carry the word at
/// every line already and `premise_unfooted` at some; the judged claim's entry is `JUDGED_BESIDE_AT_SOME`. Where the
/// table keys an item to the row of a line's answer rule that writes the known answer fact's word (its
/// `answer_items`), the claim carries `answer_item`, that item, whatever its reason: so `answer_item` stands at some
/// lines beside the three reasons `authority` stands beside, beside each interpreter reason, written in the place of
/// `premise_unfooted` on the same claim and so beside its item (`INTERPRETER_WRITTEN`), and on the judged claim.
const REASONS_WRITTEN: [Written; crate::claims::REASONS.len()] = [
    Written {
        reading: Reading::NotEstablished,
        beside: &[],
        beside_at_some: &["answer_ref", "reading"],
        gap_cause: true,
    },
    Written {
        reading: Reading::NotEstablished,
        beside: &[],
        beside_at_some: &["answer_ref", "reading"],
        gap_cause: true,
    },
    Written {
        reading: Reading::NotEstablished,
        beside: &["answer_ref"],
        beside_at_some: &["answer_item", "answer_word", "authority", "premise_id", "reading", "turned_by"],
        gap_cause: false,
    },
    Written {
        reading: Reading::NotEstablished,
        beside: &["answer_ref", "answer_word"],
        beside_at_some: &["answer_item", "authority", "reading"],
        gap_cause: false,
    },
    Written {
        reading: Reading::NotEstablished,
        beside: &["answer_ref"],
        beside_at_some: &["answer_reason", "reading"],
        gap_cause: false,
    },
    Written { reading: Reading::NotEstablished, beside: &[], beside_at_some: &["reading"], gap_cause: false },
    Written {
        reading: Reading::NotEstablished,
        beside: &["answer_ref", "answer_word"],
        beside_at_some: &["reading"],
        gap_cause: false,
    },
    // reading_below_asked: the answer fact's word kept; its reason where the fact gives one; the reading copied; the
    // line's authority where the table binds the word to one
    Written {
        reading: Reading::NotEstablished,
        beside: &["answer_ref", "answer_word", "reading"],
        beside_at_some: &["answer_item", "answer_reason", "authority"],
        gap_cause: false,
    },
    // read_back_unchecked: written as reading_below_asked is, its work the one text of the read-back's mark
    Written {
        reading: Reading::NotEstablished,
        beside: &["answer_ref", "answer_word", "reading"],
        beside_at_some: &["answer_item", "answer_reason", "authority"],
        gap_cause: false,
    },
    // the five interpreter reasons (kernel/src/claims.rs `interpreter_reading`): each written on a claim of a known
    // answer that the interpreter item turned, with the item as `turned_by` and the member `assumed`; the fifth,
    // `interpreter_not_stated`, with the assumed code's member beside it where a shape bears too
    INTERPRETER_WRITTEN,
    INTERPRETER_WRITTEN,
    INTERPRETER_WRITTEN,
    INTERPRETER_WRITTEN,
    INTERPRETER_NOT_STATED_WRITTEN,
    // assumed_code_not_read (kernel/src/claims.rs `shape_assumed`): written on a claim of a known answer that would
    // hold or read disproven, with the member `assumed_code`; its work the closers
    ASSUMED_CODE_WRITTEN,
];

/// What the claims writer writes with each interpreter reason.
const INTERPRETER_WRITTEN: Written = Written {
    reading: Reading::NotEstablished,
    beside: &["answer_ref", "assumed", "turned_by"],
    beside_at_some: &["answer_item", "answer_word", "authority", "reading"],
    gap_cause: false,
};

/// What the claims writer writes with `interpreter_not_stated`: the interpreter reasons' members, and the assumed
/// code's member at some lines (where a shape of the code bears on the claim too, the interpreter's word stands).
const INTERPRETER_NOT_STATED_WRITTEN: Written = Written {
    reading: Reading::NotEstablished,
    beside: &["answer_ref", "assumed", "turned_by"],
    beside_at_some: &["answer_item", "answer_word", "assumed_code", "authority", "reading"],
    gap_cause: false,
};

/// What the claims writer writes with `assumed_code_not_read`: the answer's id and the member `assumed_code` at every
/// line, and at some lines what any claim of a known answer may carry.
const ASSUMED_CODE_WRITTEN: Written = Written {
    reading: Reading::NotEstablished,
    beside: &["answer_ref", "assumed_code"],
    beside_at_some: &["answer_item", "answer_word", "authority", "reading"],
    gap_cause: false,
};

/// A claim of an assumed word (kernel/src/claims.rs `ASSUMED_WORDS`), whose reason is null: the members it carries at
/// every line beyond its word (the member `assumed`) and at some lines only (as the judged claim's, and the assumed
/// code's member where a shape of the code bears on the claim too).
const ASSUMED_BESIDE: [&str; 1] = ["assumed"];
const ASSUMED_BESIDE_AT_SOME_MORE: [&str; 1] = ["assumed_code"];
/// A claim of an assumed-code word (kernel/src/claims.rs `ASSUMED_CODE_WORDS`), whose reason is null: the member
/// `assumed_code` at every line, and at some lines the judged claim's.
const ASSUMED_CODE_BESIDE: [&str; 1] = ["assumed_code"];

/// The judged claim, whose reason is null and whose word is holds or disproven (kernel/src/claims.rs `claim`): the
/// members it carries at some lines only. Where the table binds the answer fact's word to an authority, the claim
/// carries that word as `answer_word` and the line's `authority`; where the table asks every claim of a known answer
/// to carry its word (its `answer_words_carried`), the claim carries `answer_word`, that fact's word; and on no
/// other judged claim is either member written. Where the table keys an item to the row that decided the answer
/// (its `answer_items`), the claim carries `answer_item`, and on no other judged claim.
const JUDGED_READINGS: [Reading; 2] = [Reading::Holds, Reading::Disproven];
const JUDGED_BESIDE_AT_SOME: [&str; 3] = ["answer_item", "answer_word", "authority"];

/// The parts of a word: what stands between its slashes.
fn parts(w: &str) -> Vec<&str> {
    w.split('/').collect()
}

/// The first pair of the list, in the list's order, of a word equal to another or a leading run of its parts, the
/// shorter first; none where there is no such pair.
fn inside(words: &[(&str, bool)]) -> Option<(String, String)> {
    for (i, (a, _)) in words.iter().enumerate() {
        for (b, _) in &words[i + 1..] {
            let (pa, pb) = (parts(a), parts(b));
            let (short, long) = if pa.len() <= pb.len() { ((a, &pa), (b, &pb)) } else { ((b, &pb), (a, &pa)) };
            if long.1.starts_with(short.1) {
                return Some((short.0.to_string(), long.0.to_string()));
            }
        }
    }
    None
}

/// The profile words' document: the schema word, then each word of the code's list with its state, in its order,
/// by the kernel's own JSON writer and one line feed last.
fn profile_words_document(words: &[(&str, bool)]) -> Vec<u8> {
    let text = |s: &str| Value::Str(s.to_string());
    let list = words
        .iter()
        .map(|(w, built)| {
            Value::Obj(vec![
                ("word".to_string(), text(w)),
                ("state".to_string(), text(if *built { "built" } else { "not_built" })),
            ])
        })
        .collect();
    let doc = Value::Obj(vec![("schema".to_string(), text(PROFILE_WORDS_SCHEMA)), ("words".to_string(), Value::Arr(list))]);
    let mut bytes = json::ordered(&doc);
    bytes.push(b'\n');
    bytes
}

/// The `profile-words` word's bytes: a word inside another is its first stop; rendered bytes that are not the
/// build's copy of the file, its second.
pub fn profile_words() -> Result<Vec<u8>, Fail> {
    let words = crate::trunk::facts::words();
    if let Some((a, b)) = inside(&words) {
        return Err(Fail(format!("profile-words: refused: word_inside_word: {a}: {b}")));
    }
    let bytes = profile_words_document(&words);
    if bytes != PROFILE_WORDS_FILE {
        return Err(Fail("profile-words: refused: file_not_the_list".to_string()));
    }
    Ok(bytes)
}

/// The `check-lists` word's bytes: the check word's closed lists, as that word renders them, where they are the
/// build's copy of the file; else its one stop.
pub fn check_lists() -> Result<Vec<u8>, Fail> {
    let bytes = crate::check::closed_lists();
    if bytes != CHECK_LISTS_FILE {
        return Err(Fail("check-lists: refused: file_not_the_lists".to_string()));
    }
    Ok(bytes)
}

/// The answer words' document: the schema word; each reading word in the parse's order, with whether the claims
/// writer writes it as a claim's word (every reading but the no-case word's); each reason in its list's order, with
/// the reading it is written with and the members set beside it, sorted, `beside_at_some` only where it is not
/// empty; the judged claim, of reason null, with its readings in the parse's order and the members set beside it at
/// some lines, sorted (`JUDGED_BESIDE_AT_SOME`); and the reasons written as a gap cause's `reason`, in their order; by
/// the kernel's own JSON writer and one line feed last.
fn answer_words_document() -> Vec<u8> {
    let text = |s: &str| Value::Str(s.to_string());
    let texts = |v: &[&str]| Value::Arr(v.iter().map(|s| text(s)).collect());
    let word_of = |r: Reading| READING_WORDS.iter().find(|(_, x)| *x == r).map(|(w, _)| *w).unwrap_or_default();
    let readings = READING_WORDS
        .iter()
        .map(|(w, r)| {
            Value::Obj(vec![
                ("word".to_string(), text(w)),
                ("written_as_reading".to_string(), Value::Bool(*r != Reading::None)),
            ])
        })
        .collect();
    let reasons = crate::claims::REASONS
        .iter()
        .zip(&REASONS_WRITTEN)
        .map(|(reason, w)| {
            let mut beside: Vec<&str> = BESIDE_EVERY.iter().chain(w.beside).copied().collect();
            beside.sort_unstable();
            let mut at_some: Vec<&str> = w.beside_at_some.to_vec();
            at_some.sort_unstable();
            let mut o = vec![
                ("reason".to_string(), text(reason)),
                ("reading".to_string(), text(word_of(w.reading))),
                ("beside".to_string(), texts(&beside)),
            ];
            if !at_some.is_empty() {
                o.push(("beside_at_some".to_string(), texts(&at_some)));
            }
            Value::Obj(o)
        })
        .collect();
    let gap_cause: Vec<&str> =
        crate::claims::REASONS.iter().zip(&REASONS_WRITTEN).filter(|(_, w)| w.gap_cause).map(|(r, _)| *r).collect();
    let mut judged_at_some: Vec<&str> = JUDGED_BESIDE_AT_SOME.to_vec();
    judged_at_some.sort_unstable();
    let judged_readings: Vec<&str> = READING_WORDS
        .iter()
        .filter(|(_, r)| JUDGED_READINGS.contains(r))
        .map(|(w, _)| *w)
        .collect();
    let judged = Value::Obj(vec![
        ("reason".to_string(), Value::Null),
        ("readings".to_string(), texts(&judged_readings)),
        ("beside_at_some".to_string(), texts(&judged_at_some)),
    ]);
    // the assumed words, a list of their own after every member above: each word, the reading it is written over,
    // and the members set beside it; the interpreter's two, then the assumed code's two
    let mut interpreter_at_some: Vec<&str> = judged_at_some.iter().chain(&ASSUMED_BESIDE_AT_SOME_MORE).copied().collect();
    interpreter_at_some.sort_unstable();
    let mut conditional_hold = judged_at_some.clone();
    conditional_hold.extend(["act", "assumed_code", "premise"]);
    conditional_hold.sort_unstable();
    let assumed = crate::claims::ASSUMED_WORDS
        .iter()
        .map(|(w, r)| (w, r, &ASSUMED_BESIDE[..], &interpreter_at_some))
        .chain(crate::claims::ASSUMED_CODE_WORDS.iter().map(|(w, r)| {
            if matches!(r, Reading::Holds) {
                (w, r, &[][..], &conditional_hold)
            } else {
                (w, r, &ASSUMED_CODE_BESIDE[..], &judged_at_some)
            }
        }))
        .map(|(w, r, beside, at_some)| {
            Value::Obj(vec![
                ("word".to_string(), text(w)),
                ("written_over".to_string(), text(word_of(*r))),
                ("beside".to_string(), texts(beside)),
                ("beside_at_some".to_string(), texts(at_some)),
            ])
        })
        .collect();
    let doc = Value::Obj(vec![
        ("schema".to_string(), text(ANSWER_WORDS_SCHEMA)),
        ("readings".to_string(), Value::Arr(readings)),
        ("reasons".to_string(), Value::Arr(reasons)),
        ("judged".to_string(), judged),
        ("gap_cause_reasons".to_string(), texts(&gap_cause)),
        ("assumed_words".to_string(), Value::Arr(assumed)),
    ]);
    let mut bytes = json::ordered(&doc);
    bytes.push(b'\n');
    bytes
}

/// The `answer-words` word's bytes: the answer vocabulary, rendered from the constants, where it is the build's copy
/// of the file; else its one stop.
pub fn answer_words() -> Result<Vec<u8>, Fail> {
    let bytes = answer_words_document();
    if bytes != ANSWER_WORDS_FILE {
        return Err(Fail("answer-words: refused: file_not_the_list".to_string()));
    }
    Ok(bytes)
}
