//! The grade word `reading-grades`: each claim's reading graded a line at a time from the lines' bytes, the kind's
//! sentences and the members' values, written as the reading grades document (schema assure-core.reading-grades/v2)
//! that the claims word reads. Pure over what it is handed: the requirements file F (bytes), the declaration's bytes
//! as the customer wrote them, untouched (its members), the readings (bytes: the one JSON list of the readings, each
//! item of the form the `readings` member of a made declaration held, handed beside the declaration and never in it;
//! a `readings` member of the declaration is no reading and is read by nothing), the loaded sentences files (version 2, through the load of sentences/mod.rs and
//! its words `print` and `parse`, called, not copied) and the two word lists the build carries,
//! kernel/lists/READING-WORDS.json and kernel/lists/READING-EQUIVALENTS.json. It opens no file, and reads or writes
//! no rule file; it decides no holds or disproven.
//!
//! THE DECLARATION's SUM. The document carries `declaration_sha256`: the sha256 of the declaration's bytes as handed,
//! taken before any parse, never a flag or a caller's value. The check word writes the same sum of the declaration it
//! holds in its answer (kernel/src/check.rs), and the claims word, handed both, stops where the two differ
//! (`grades_declaration_differs`), so the grades it copies onto a claim are of the declaration that claim was made
//! from.
//!
//! F's LINES are the bytes from the start or a line feed to the next line feed or the end, the line feed excluded, a
//! carriage return kept, no line after a final line feed (`lines`, the one line function). Each reading is held to
//! D1's form (else `reading_grades_input_malformed`, the reading named by its place), then its `line_sha256` to the
//! sum of a line of F (else `reading_unbound`); where two lines have one sum the reading names the first. A
//! reading's `tool_premise_id` is null or 64 lower-case hex and its `second_premise_id`, where present, 64 lower-case
//! hex, another tool's row: a second equal to the reading's own tool, or beside a null tool, is off the form. Each
//! member a reading fills holds, in the declaration, a text, an integer or a list of those, or nothing; any other
//! value (an object, a list holding one, a boolean, null) is `reading_grades_input_malformed`, naming the reading
//! and the member, never dropped.
//!
//! A LINE's TEXT is its bytes as UTF-8 with set aside, in this order, a final carriage return, its leading spaces, a
//! list marker (a hyphen and a space), a LABEL (a first piece, to its first space, ending in a colon, at most 64
//! bytes), a first bracketed TAG (a `[` to the first `]`, no space inside, at most 64 bytes); but neither where a
//! word of it stands in a turning class or where it holds a value of the kind whole. A WORD is a maximal run of
//! Unicode letters, digits or underscores, lower-cased. A VALUE is in a line WHOLE where its text occurs with no name
//! character (a word character, a hyphen, an at sign, or a full stop followed by one of those) just before or after
//! it, compared exactly. The words a line is judged by are taken with the values' own whole occurrences set aside.
//!
//! Each line is graded against ITS OWN sentence: the kind's first sentence whose places are exactly the members its
//! reading fills (a scalar as a list is); a member it does not fill is no place of it and its declared value is
//! never put in; a `many` member it fills with the empty list is left out too, as the printer leaves it out; and
//! where no sentence has those places the line has none of its own. Every line's text is parsed by `kind-parse`,
//! whoever read it. A line whose reading names no tool is a PARSED line where it has no ground and the parse gives,
//! as sets, the values its reading fills; else it is `against`, ground (g). A line whose reading names a tool and is
//! the one reading of its kind on that line is judged by the parse too where the parse gives a filling: a PARSED
//! line where it has no ground and the filling's sets are the reading's; where they differ, `against`, by the ground
//! that the line parses to other values than its reading fills where no other ground stands. Where the parse gives
//! none, or the line holds more than one reading of the kind, a tool's line is graded as follows. Any other line is
//! `against` with every ground that applies, in the
//! order (a) to (g), each a fixed text (and, where a text with a value's or a word's bytes would pass the claims
//! word's bound on a copied text, its second fixed text naming the value or the word by place); else `held`,
//! `agreed`, `read`, the first that applies; a line with no sentence of its own no higher than `read`, or `agreed`
//! with a second. For `held` a word of the line is carried only by its own sentence's template or a sentence of the
//! same places, or an equivalent of one; ground (b) holds a line with no sentence of its own to the printed sentence
//! with its values' whole occurrences set aside. The claim is the weakest of its lines' grades, a parsed line
//! counting as `parsed`, so a claim every line of which is parsed is `parsed`; its `tool_premise_ids` are the
//! tool-read lines' ids, so no item `held`, `agreed` or `read` is written without one, and a `parsed` claim, which
//! rests on the parse and not on a tool, names none. Its `grounds` are the lines'
//! grounds in F's order, none twice; its `not_carried` the lines' words that no word its line is held to, an
//! equivalent, or (for a turning word) a class of the sentence it is held against carries, each once, in the order
//! met in F. Ground (f) takes a comma, a joining word, or a comma then a joining word as one join, and asks of the
//! whole run beside the value whether it is a value of the kind. A LIMIT of (f): a name joined to a value by any
//! other mark is not seen by it; it stands in `not_carried`, and the line is `read` at most.
//!
//! `printed` is the kind's first sentence whose places are exactly the filled parameters; where a line parsed as another sentence of the kind, `printed` differs from the line in words and not in what it claims.
//! Where the printer refuses the item's values, `printed` is the empty text and the claim holds ground (d).
//! A READING OF A KIND WITH NO MEMBER (a kind none of whose parameters is held to the declaration) is refused whole
//! at the form's gate where its kind stands under neither `--tool-read` nor `--tool-read-seen`: its `fills` can name
//! no member, so the whole call stops. Two handed profiles that hold one id of a kind with no member stop every call
//! with `--tool-read`.
//!
//! THE READ-BACK (`--reading-record R`, `--lift ID`...). The record is the proved reader's: one JSON object of exactly
//! `schema` (`RECORD_SCHEMA`), `sentences_sha256` (one 64 lower-case hex or more), `declaration_rows_sha256` (64
//! lower-case hex; its form alone is held here, its value is the starter's to hold) and `items`, each item exactly
//! `obligation` (a text, none twice), `text_sha256` (64 lower-case hex) and `claim` (null, or an object of lists of
//! texts, each member a parameter of the obligation's kind where the kind is one of the handed files). It is read to
//! `RECORD_MAX_BYTES` and one byte more, parsed by the kernel's own reader, and held after the word's standing holds
//! (the load, the declaration and the readings bound to lines) and before any line is graded, by three refusals in
//! this order, each one line naming a place by number and no text of the record: `reader_record_over_bound`,
//! `reader_record_malformed: <place>`, `reader_record_unbound` (its sentences sums are not the loaded files' sums in
//! their order). A tool-read line of obligation k, V k's values and P its `printed`, is LIFTED to `read_back`, one
//! arm of the grade chain between `held` and `agreed`, where all ten hold: (1) k is on the `--lift` list; (2) the
//! reading names a tool; (3) the reading's filling and V hold the same values; (4) no ground stands on the line; (5)
//! the kind's own matcher finds NO filling of the line's text (its count, kept beside `parse`'s value: one or more, or
//! the bound of tries reached, and the line is not lifted); (6) the line's turning classes are exactly the classes of
//! the sentence it is held against (the class half of `held`'s test, and nothing more of it); (7) the record holds an
//! item of k, its claim not null, its `text_sha256` the sha256 of P's bytes; (8) the item's claim gives every
//! parameter V's values, a list's compared as a sorted list (so order does not count and a value twice never equals
//! it once), where a parameter the claim leaves absent, or gives as an explicit empty list, is taken as the empty list ONLY where the kind's frame holds a
//! slot for it whose class is `none` (any other class, or no slot: not lifted); (9) P is a sentence (the printer did
//! not refuse V); (10) V holds one value or more. Conditions (2) and (9) are GUARDS, each held so: no input makes
//! this the one failing condition; it is held by reading and by a test at the function
//! (`UnrecordedTruths::conjunction`). The lift rests on no rule of the sentences' load. THE MARK: where
//! `--lift` is handed, a tool-read line graded `agreed` or `read` that meets (1) to (6), (9) and (10) and is not lifted
//! is marked (a `held` or `parsed` line carries none), and an item
//! carries the one member `lift`, the text `unchecked`, written last, where one line of it or more is marked and
//! every line of it graded below `read_back` is marked; with no `--lift` the member is never written. Everything else
//! is the run with neither flag: the arm changes a line's grade and nothing else, and adds no ground and no string.
//!
//! A LIMIT: a grade below `parsed` says the line's words and names are all accounted for, not that each name
//! stands in its right place. A line a sentence of the kind parses that gives two lists with their members exchanged
//! reads `against` by its parse; a line no sentence of the kind parses, read by a tool, still can read `held` with
//! its lists exchanged.

use crate::claims::COPIED_TEXT_MAX_BYTES;
use crate::json::{self, Value};
use crate::k1::Fail;
use crate::sentences::{self, words, Obligation, Part, Profile};
use crate::sha256;

/// The build's copy of kernel/lists/READING-WORDS.json.
const WORDS_FILE: &[u8] = include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/lists/READING-WORDS.json"));
/// The build's copy of kernel/lists/READING-EQUIVALENTS.json.
const EQUIVALENTS_FILE: &[u8] = include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/lists/READING-EQUIVALENTS.json"));
/// The document's schema word.
pub const SCHEMA: &str = "assure-core.reading-grades/v2";
const WORDS_SCHEMA: &str = "assure-core.reading-words/v1";
const EQUIVALENTS_SCHEMA: &str = "assure-core.reading-equivalents/v1";
const READING_KEYS: [&str; 6] = ["line_sha256", "obligation_id", "fills", "tool_premise_id", "second_premise_id", "sources_differ"];
const READING_REQUIRED: [&str; 4] = ["line_sha256", "obligation_id", "fills", "tool_premise_id"];
const MALFORMED: &str = "reading-grades: reading_grades_input_malformed";

/// The word lists: the turning classes, the function words, the joining words, and each profile's obligations' sets
/// of equivalents.
pub(crate) struct Lists {
    turning: Vec<Vec<String>>,
    function: Vec<String>,
    joining: Vec<String>,
    equivalents: Vec<(String, Vec<(String, Vec<Vec<String>>)>)>,
}

fn word_list(v: Option<&Value>, what: &str) -> Result<Vec<String>, String> {
    match v {
        Some(Value::Arr(a)) => a
            .iter()
            .map(|x| match x {
                Value::Str(s) => Ok(s.to_lowercase()),
                _ => Err(format!("{what}: an entry that is not a text")),
            })
            .collect(),
        _ => Err(format!("{what}: not a list")),
    }
}

fn exactly(m: &[(String, Value)], form: &[&str], what: &str) -> Result<(), String> {
    if m.len() != form.len() || form.iter().any(|k| json::get(m, k).is_none()) {
        return Err(format!("{what}: not exactly the keys {}", form.join(", ")));
    }
    Ok(())
}

/// The two list files, held to their forms.
pub(crate) fn lists() -> Result<Lists, Fail> {
    let fail = |w: String| Fail(format!("reading-grades: word lists: {w}"));
    let w = json::parse_unique(WORDS_FILE).map_err(|_| fail("READING-WORDS.json: not one JSON document".to_string()))?;
    let Value::Obj(m) = &w else { return Err(fail("READING-WORDS.json: not an object".to_string())) };
    exactly(m, &["schema", "turning", "function", "joining"], "READING-WORDS.json").map_err(fail)?;
    if json::get(m, "schema").and_then(Value::as_str) != Some(WORDS_SCHEMA) {
        return Err(fail("READING-WORDS.json: key schema: not the form's schema".to_string()));
    }
    let turning = match json::get(m, "turning") {
        Some(Value::Arr(a)) => a.iter().map(|c| word_list(Some(c), "READING-WORDS.json: turning")).collect::<Result<Vec<_>, _>>().map_err(fail)?,
        _ => return Err(fail("READING-WORDS.json: turning: not a list".to_string())),
    };
    let function = word_list(json::get(m, "function"), "READING-WORDS.json: function").map_err(fail)?;
    let joining = word_list(json::get(m, "joining"), "READING-WORDS.json: joining").map_err(fail)?;
    let e = json::parse_unique(EQUIVALENTS_FILE).map_err(|_| fail("READING-EQUIVALENTS.json: not one JSON document".to_string()))?;
    let Value::Obj(m) = &e else { return Err(fail("READING-EQUIVALENTS.json: not an object".to_string())) };
    exactly(m, &["schema", "profiles"], "READING-EQUIVALENTS.json").map_err(fail)?;
    if json::get(m, "schema").and_then(Value::as_str) != Some(EQUIVALENTS_SCHEMA) {
        return Err(fail("READING-EQUIVALENTS.json: key schema: not the form's schema".to_string()));
    }
    let Some(Value::Obj(ps)) = json::get(m, "profiles") else {
        return Err(fail("READING-EQUIVALENTS.json: profiles: not an object".to_string()));
    };
    let mut equivalents = Vec::new();
    for (p, obs) in ps {
        let Value::Obj(obs) = obs else { return Err(fail(format!("READING-EQUIVALENTS.json: profile {p}: not an object"))) };
        let mut out = Vec::new();
        for (o, sets) in obs {
            let Value::Arr(sets) = sets else { return Err(fail(format!("READING-EQUIVALENTS.json: {p}: {o}: not a list"))) };
            let sets = sets.iter().map(|s| word_list(Some(s), "READING-EQUIVALENTS.json: a set")).collect::<Result<Vec<_>, _>>().map_err(fail)?;
            out.push((o.clone(), sets));
        }
        equivalents.push((p.clone(), out));
    }
    Ok(Lists { turning, function, joining, equivalents })
}

/// F's lines: from the start or a line feed to the next line feed or the end, the line feed excluded; no line after a
/// final line feed (so an empty F has none).
pub fn lines(f: &[u8]) -> Vec<&[u8]> {
    let mut out: Vec<&[u8]> = f.split(|b| *b == b'\n').collect();
    if out.last().is_some_and(|l| l.is_empty()) {
        out.pop();
    }
    out
}

fn is_word_char(c: char) -> bool {
    c.is_alphanumeric() || c == '_'
}

fn is_base_name(c: char) -> bool {
    is_word_char(c) || c == '-' || c == '@'
}

/// Whether the character ending at byte `i` of `t` (the one before `i`) is a name character.
fn name_before(t: &str, i: usize) -> bool {
    match t[..i].chars().next_back() {
        Some('.') => t[i..].chars().next().is_some_and(is_base_name),
        Some(c) => is_base_name(c),
        None => false,
    }
}

/// Whether the character at byte `i` of `t` is a name character.
fn name_at(t: &str, i: usize) -> bool {
    let mut cs = t[i..].chars();
    match cs.next() {
        Some('.') => cs.next().is_some_and(is_base_name),
        Some(c) => is_base_name(c),
        None => false,
    }
}

/// The whole occurrences of `v` in `t`, as byte spans.
fn spans(t: &str, v: &str) -> Vec<(usize, usize)> {
    let mut out = Vec::new();
    if v.is_empty() {
        return out;
    }
    let mut from = 0;
    while let Some(i) = t[from..].find(v) {
        let s = from + i;
        let e = s + v.len();
        if !name_before(t, s) && !name_at(t, e) {
            out.push((s, e));
        }
        from = s + t[s..].chars().next().map_or(1, char::len_utf8);
    }
    out
}

/// The words of a text: (start, end, the word lower-cased).
fn words_of(t: &str) -> Vec<(usize, usize, String)> {
    let mut out = Vec::new();
    let mut start: Option<usize> = None;
    for (i, c) in t.char_indices().chain([(t.len(), ' ')]) {
        match (is_word_char(c) && i < t.len(), start) {
            (true, None) => start = Some(i),
            (false, Some(s)) => {
                out.push((s, i, t[s..i].to_lowercase()));
                start = None;
            }
            _ => {}
        }
    }
    out
}

/// The most bytes of a label or a tag (W1).
const PIECE_MAX_BYTES: usize = 64;

/// Whether a label or tag `piece` may be set aside: at most 64 bytes, no word of it in a turning class, and no value
/// of the kind whole in it.
fn may_set_aside(piece: &str, l: &Lists, values: &[String]) -> bool {
    piece.len() <= PIECE_MAX_BYTES
        && !words_of(piece).iter().any(|(_, _, w)| l.turning.iter().any(|c| c.contains(w)))
        && !values.iter().any(|v| !spans(piece, v).is_empty())
}

/// A line's text (W1) and whether any leading label or tag was set aside, or none where it is not UTF-8;
/// `values` the kind's values, which a label or tag set aside never holds whole.
fn line_text_with_aside(bytes: &[u8], l: &Lists, values: &[String]) -> Option<(String, bool)> {
    let s = std::str::from_utf8(bytes).ok()?;
    let s = s.strip_suffix('\r').unwrap_or(s);
    let mut s = s.trim_start_matches(' ');
    if let Some(r) = s.strip_prefix("- ") {
        s = r.trim_start_matches(' ');
    }
    let mut set_aside = false;
    if let Some(sp) = s.find(' ') {
        let piece = &s[..sp];
        if piece.len() > 1 && piece.ends_with(':') && may_set_aside(piece, l, values) {
            s = s[sp..].trim_start_matches(' ');
            set_aside = true;
        }
    }
    if s.starts_with('[') {
        if let Some(e) = s.find(']') {
            let piece = &s[..=e];
            let after = &s[e + 1..];
            if !piece.contains(' ') && (after.is_empty() || after.starts_with(' ')) && may_set_aside(piece, l, values) {
                s = after.trim_start_matches(' ');
                set_aside = true;
            }
        }
    }
    Some((s.to_string(), set_aside))
}

/// A line's text (W1), or none where it is not UTF-8; `values` the kind's values, which a label or tag set aside never
/// holds whole.
pub(crate) fn line_text(bytes: &[u8], l: &Lists, values: &[String]) -> Option<String> {
    line_text_with_aside(bytes, l, values).map(|(s, _)| s)
}

/// A list item (D4): after any spaces, a hyphen and a space.
pub(crate) fn is_item(bytes: &[u8]) -> bool {
    let i = bytes.iter().position(|b| *b != b' ').unwrap_or(bytes.len());
    bytes[i..].starts_with(b"- ")
}

/// A value's text: integers as written, booleans true and false, texts as they are.
fn scalar_text(v: &Value) -> Option<String> {
    match v {
        Value::Str(s) => Some(s.clone()),
        Value::Int(s) => Some(s.clone()),
        Value::Bool(b) => Some(if *b { "true" } else { "false" }.to_string()),
        _ => None,
    }
}

/// The texts of a member's value: a list's items, or the one scalar.
fn value_texts(v: Option<&Value>) -> Vec<String> {
    match v {
        Some(Value::Arr(a)) => a.iter().filter_map(scalar_text).collect(),
        Some(v) => scalar_text(v).into_iter().collect(),
        None => Vec::new(),
    }
}

/// One reading, held to D1's form.
struct Reading {
    place: usize,
    sum: String,
    obligation: usize,
    /// the parameters it fills, by index, in the kind's order
    fills: Vec<usize>,
    tool: Option<String>,
    second: Option<String>,
    sources_differ: bool,
    /// its line's number in F, from 1, and the line's index
    line: usize,
}

/// A kind with what the word reads beside it: its profile, each parameter's member, the words of its sentences and its
/// equivalents.
struct Kind<'a> {
    o: &'a Obligation,
    schema_version: u8,
    members: Vec<Option<String>>,
    fixed: Vec<Vec<String>>,
    all_fixed: Vec<String>,
    equivalents: Vec<Vec<String>>,
}

fn fixed_words(parts: &[Part]) -> Vec<String> {
    let mut out = Vec::new();
    for p in parts {
        if let Part::Text(t) = p {
            out.extend(words_of(t).into_iter().map(|(_, _, w)| w));
        }
    }
    out
}

fn kind<'a>(p: &'a Profile, o: &'a Obligation, l: &Lists) -> Kind<'a> {
    let members = o
        .parameters
        .iter()
        .map(|q| {
            if !q.held_to.iter().any(|h| h == "declaration") {
                return None;
            }
            p.parameter_documents.iter().find(|d| d.obligation == o.id && d.parameter == q.name).map(|d| d.document.clone())
        })
        .collect();
    let fixed: Vec<Vec<String>> = o.sentences.iter().map(|s| fixed_words(&s.parts)).collect();
    let all_fixed = fixed.iter().flatten().cloned().collect();
    let equivalents = l
        .equivalents
        .iter()
        .find(|(pid, _)| *pid == p.profile_id)
        .and_then(|(_, obs)| obs.iter().find(|(oid, _)| *oid == o.id))
        .map(|(_, sets)| sets.clone())
        .unwrap_or_default();
    Kind { o, schema_version: p.schema_version, members, fixed, all_fixed, equivalents }
}

impl Kind<'_> {
    /// Whether this kind holds any parameter held to the declaration.
    fn has_member(&self) -> bool {
        self.members.iter().any(Option::is_some)
    }

    /// Whether this kind meets W1 to W4: empty parameters, one sentence, at least one non-function word in that
    /// sentence's text, and sentences file schema v2 or v3.
    fn is_kind_of_w(&self, l: &Lists) -> bool {
        self.o.parameters.is_empty()
            && self.o.sentences.len() == 1
            && (self.schema_version == 2 || self.schema_version == 3)
            && words_of(&self.o.sentences[0].text).iter().any(|(_, _, w)| !l.function.contains(w))
    }
    /// A word of a sentence of the kind, or an equivalent of one.
    fn carried(&self, w: &str) -> bool {
        self.carried_by(w, &self.all_fixed)
    }

    /// A word of `fixed` (some sentences' template words), or an equivalent of one.
    fn carried_by(&self, w: &str, fixed: &[String]) -> bool {
        fixed.iter().any(|x| x == w) || self.equivalents.iter().any(|s| s.iter().any(|x| x == w) && s.iter().any(|x| fixed.contains(x)))
    }

    /// The template words of sentence `s` and of every sentence of the kind with the same places.
    fn same_place_words(&self, s: usize) -> Vec<String> {
        let mut want = self.o.sentences[s].places();
        want.sort_unstable();
        let mut out = Vec::new();
        for (j, x) in self.o.sentences.iter().enumerate() {
            let mut here = x.places();
            here.sort_unstable();
            if here == want {
                out.extend(self.fixed[j].iter().cloned());
            }
        }
        out
    }
}

fn malformed(place: usize, w: &str) -> Fail {
    Fail(format!("{MALFORMED}: reading {place}: {w}"))
}

fn is_hex64(s: &str) -> bool {
    s.len() == 64 && s.bytes().all(|b| b.is_ascii_digit() || (b'a'..=b'f').contains(&b))
}

fn shown(s: &str) -> String {
    if s.chars().any(char::is_control) {
        "(a text holding a control character)".to_string()
    } else {
        s.to_string()
    }
}

/// One tool-read CLI flag, kept in the order handed on the command line.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum ToolReadFlag {
    /// `--tool-read ID --tool-read-sum SUM`
    Serve(String, String),
    /// `--tool-read-seen ID`
    Seen(String),
}

impl ToolReadFlag {
    fn id(&self) -> &str {
        match self {
            Self::Serve(id, _) | Self::Seen(id) => id.as_str(),
        }
    }
}

/// Reading `place`, held to D1's form against the handed kinds.
fn reading(
    v: &Value,
    place: usize,
    kinds: &[Kind],
    l: &Lists,
    tool_read_flags: &[ToolReadFlag],
) -> Result<Reading, Fail> {
    let bad = |w: &str| malformed(place, w);
    let Value::Obj(m) = v else { return Err(bad("not an object")) };
    if let Some((k, _)) = m.iter().find(|(k, _)| !READING_KEYS.contains(&k.as_str())) {
        return Err(bad(&format!("key {}: a key outside the form", shown(k))));
    }
    if let Some(k) = READING_REQUIRED.iter().find(|k| json::get(m, k).is_none()) {
        return Err(bad(&format!("key {k}: a required key missing")));
    }
    let sum = match json::get(m, "line_sha256") {
        Some(Value::Str(s)) if is_hex64(s) => s.clone(),
        _ => return Err(bad("key line_sha256: not 64 lower-case hex")),
    };
    let oid = match json::get(m, "obligation_id") {
        Some(Value::Str(s)) if crate::sentences::is_name(s) => s.clone(),
        _ => return Err(bad("key obligation_id: not an id of the form")),
    };
    let found: Vec<usize> = (0..kinds.len()).filter(|i| kinds[*i].o.id == oid).collect();
    let obligation = match found.as_slice() {
        [i] => *i,
        [] => return Err(bad("key obligation_id: no obligation of the handed sentences files")),
        _ => return Err(bad("key obligation_id: an obligation of more than one handed profile")),
    };
    let k = &kinds[obligation];
    let given = match json::get(m, "fills") {
        Some(Value::Arr(a)) => a,
        _ => return Err(bad("key fills: not a list")),
    };
    if given.is_empty() {
        let served = tool_read_flags.iter().any(|f| matches!(f, ToolReadFlag::Serve(id, _) if *id == k.o.id));
        let seen_flag = tool_read_flags.iter().any(|f| matches!(f, ToolReadFlag::Seen(id) if *id == k.o.id));
        let g2 = served || seen_flag;
        let g1 = (served && k.is_kind_of_w(l)) || (seen_flag && !k.has_member());
        if !(g1 && g2) {
            return Err(bad("key fills: no member"));
        }
    }
    let mut fills: Vec<usize> = Vec::new();
    let mut seen: Vec<&str> = Vec::new();
    for (x, f) in given.iter().enumerate() {
        let j = x + 1;
        let Value::Str(f) = f else { return Err(bad(&format!("key fills: entry {j}: not a text"))) };
        if seen.contains(&f.as_str()) {
            return Err(bad(&format!("key fills: entry {j}: a member twice in the list")));
        }
        seen.push(f);
        match k.members.iter().position(|d| d.as_deref() == Some(f.as_str())) {
            Some(i) => fills.push(i),
            None => return Err(bad(&format!("key fills: entry {j}: no parameter of the kind held to the declaration has this member"))),
        }
    }
    fills.sort_unstable();
    let tool = match json::get(m, "tool_premise_id") {
        Some(Value::Null) => None,
        Some(Value::Str(s)) if is_hex64(s) => Some(s.clone()),
        _ => return Err(bad("key tool_premise_id: not null or 64 lower-case hex")),
    };
    let second = match json::get(m, "second_premise_id") {
        None => None,
        Some(Value::Str(s)) if is_hex64(s) => Some(s.clone()),
        _ => return Err(bad("key second_premise_id: not 64 lower-case hex")),
    };
    // a second reading is another tool's row: never the reading's own tool, never beside no tool
    match (&tool, &second) {
        (None, Some(_)) => return Err(bad("key second_premise_id: a second beside no tool")),
        (Some(a), Some(b)) if a == b => return Err(bad("key second_premise_id: the tool's own id, not a second")),
        _ => {}
    }
    let sources_differ = match json::get(m, "sources_differ") {
        None => false,
        Some(Value::Bool(true)) => true,
        _ => return Err(bad("key sources_differ: not true")),
    };
    if fills.is_empty() {
        if tool.is_none() {
            return Err(bad("key tool_premise_id: required when fills is empty"));
        }
        if sources_differ {
            return Err(bad("key sources_differ: not allowed when fills is empty"));
        }
    }
    Ok(Reading { place, sum, obligation, fills, tool, second, sources_differ, line: 0 })
}

/// The grades in order, strongest first: `read_back` third, `tool_read` fourth directly below `read_back` and above
/// `agreed`, as in kernel/lists/READING-GRADES.json (a test holds the two orders to each other).
pub(crate) const ORDER: [&str; 7] = ["parsed", "held", "read_back", "tool_read", "agreed", "read", "against"];
/// The grade of a line the proved reader's record lifts.
const READ_BACK: &str = "read_back";
/// The grade of a line of a zero-parameter kind lifted by the tool-read arm.
const TOOL_READ: &str = "tool_read";
/// The record's bound in bytes, the proved program's own (`maxDoc` of grammar/ReaderRecord.lean): it is read to this
/// bound and one byte more.
pub const RECORD_MAX_BYTES: usize = 4194304;
/// The record's schema word.
const RECORD_SCHEMA: &str = "assure-core.reader-record/v1";
const RECORD_KEYS: [&str; 4] = ["declaration_rows_sha256", "items", "schema", "sentences_sha256"];
const RECORD_ITEM_KEYS: [&str; 3] = ["claim", "obligation", "text_sha256"];
/// The one value of an item's member `lift`.
const UNCHECKED: &str = "unchecked";

/// One item of the record: its text's sum and its claim (null: none), each member a parameter's name and its texts.
struct RecordItem {
    obligation: String,
    text_sha256: String,
    claim: Option<Vec<(String, Vec<String>)>>,
}

/// The record held to its bound, its form and the loaded files' sums (the three refusals, in this order).
fn record(bytes: &[u8], sums: &[String], kinds: &[Kind]) -> Result<Vec<RecordItem>, Fail> {
    if bytes.len() > RECORD_MAX_BYTES {
        return Err(Fail("reading-grades: reader_record_over_bound".to_string()));
    }
    let bad = |w: &str| Fail(format!("reading-grades: reader_record_malformed: {w}"));
    let doc = json::parse_unique(bytes).map_err(|_| bad("not one JSON document"))?;
    let Value::Obj(m) = &doc else { return Err(bad(&format!("top: not exactly the keys {}", RECORD_KEYS.join(", ")))) };
    exactly(m, &RECORD_KEYS, "top").map_err(|w| bad(&w))?;
    if json::get(m, "schema").and_then(Value::as_str) != Some(RECORD_SCHEMA) {
        return Err(bad("key schema: not the form's schema"));
    }
    let listed: Vec<String> = match json::get(m, "sentences_sha256") {
        Some(Value::Arr(a)) if !a.is_empty() && a.iter().all(|x| x.as_str().is_some_and(is_hex64)) => {
            a.iter().filter_map(Value::as_str).map(str::to_string).collect()
        }
        _ => return Err(bad("key sentences_sha256: not a list of one or more 64 lower-case hex")),
    };
    if !json::get(m, "declaration_rows_sha256").and_then(Value::as_str).is_some_and(is_hex64) {
        return Err(bad("key declaration_rows_sha256: not 64 lower-case hex"));
    }
    let Some(Value::Arr(given)) = json::get(m, "items") else { return Err(bad("key items: not a list")) };
    let mut items: Vec<RecordItem> = Vec::new();
    for (x, it) in given.iter().enumerate() {
        let n = x + 1;
        let Value::Obj(i) = it else { return Err(bad(&format!("item {n}: not exactly the keys {}", RECORD_ITEM_KEYS.join(", ")))) };
        exactly(i, &RECORD_ITEM_KEYS, &format!("item {n}")).map_err(|w| bad(&w))?;
        let Some(Value::Str(obligation)) = json::get(i, "obligation") else {
            return Err(bad(&format!("item {n}: key obligation: not a text")));
        };
        if items.iter().any(|y| y.obligation == *obligation) {
            return Err(bad(&format!("item {n}: key obligation: an obligation twice")));
        }
        let text_sha256 = match json::get(i, "text_sha256") {
            Some(Value::Str(t)) if is_hex64(t) => t.clone(),
            _ => return Err(bad(&format!("item {n}: key text_sha256: not 64 lower-case hex"))),
        };
        let kind = kinds.iter().find(|k| k.o.id == *obligation);
        let claim = match json::get(i, "claim") {
            Some(Value::Null) => None,
            Some(Value::Obj(c)) => {
                let mut out: Vec<(String, Vec<String>)> = Vec::new();
                for (y, (name, v)) in c.iter().enumerate() {
                    let j = y + 1;
                    let texts = match v {
                        Value::Arr(a) => a.iter().map(|t| t.as_str().map(str::to_string)).collect::<Option<Vec<String>>>(),
                        _ => None,
                    };
                    let Some(texts) = texts else {
                        return Err(bad(&format!("item {n}: key claim: member {j}: not a list of texts")));
                    };
                    if kind.is_some_and(|k| !k.o.parameters.iter().any(|p| p.name == *name)) {
                        return Err(bad(&format!("item {n}: key claim: member {j}: no parameter of the kind")));
                    }
                    out.push((name.clone(), texts));
                }
                Some(out)
            }
            _ => return Err(bad(&format!("item {n}: key claim: not null or an object"))),
        };
        items.push(RecordItem { obligation: obligation.clone(), text_sha256, claim });
    }
    if listed != sums {
        return Err(Fail("reading-grades: reader_record_unbound".to_string()));
    }
    Ok(items)
}

/// Conditions 7 and 8 of the lift, for obligation k with values `v` and printed sentence `p`: the record's item of k
/// stands, its claim is not null and its text's sum is P's; and its claim gives every parameter v's values, a list's
/// as a sorted list, a parameter it leaves absent or gives as an explicit empty list taken as the empty list only where k's frame holds a slot for it
/// of the class `none`.
fn item_matches(k: &Kind, v: &Value, p: &str, it: Option<&RecordItem>) -> bool {
    let Some(it) = it else { return false };
    let Some(claim) = &it.claim else { return false };
    if it.text_sha256 != sha256::hex(p.as_bytes()) {
        return false;
    }
    k.o.parameters.iter().enumerate().all(|(i, q)| {
        // an explicit empty list is held as an absent parameter is (R6a extended)
        let got: Vec<String> = match claim.iter().find(|(n, _)| *n == q.name).filter(|(_, t)| !t.is_empty()) {
            Some((_, t)) => t.clone(),
            None => {
                let none_slot = k.o.frame.as_ref().is_some_and(|f| f.slots.iter().any(|s| s.parameter == i && s.polarity == "none"));
                if !none_slot {
                    return false;
                }
                Vec::new()
            }
        };
        let mut got = got;
        if q.many {
            let mut want = value_texts(v.get(&q.name));
            if !matches!(v.get(&q.name), Some(Value::Arr(_))) {
                return false;
            }
            got.sort();
            want.sort();
            got == want
        } else {
            v.get(&q.name).and_then(scalar_text).is_some_and(|t| got == vec![t])
        }
    })
}

/// What the lift asks of one line beyond its own grade: whether its obligation is on the list (1), whether the
/// obligation's printed sentence stands and its values hold one value or more (9, 10), whether the record's item
/// matches (7, 8), and the obligation's values V (for 3).
struct LiftAsk<'a> {
    listed: bool,
    /// (9): the obligation's printed sentence stands (the printer took V)
    printed: bool,
    /// (10): V holds one value or more
    one_value: bool,
    item_ok: bool,
    values: &'a Value,
}

/// The read-back's conditions that need no record, one named truth each, for one tool-read line of obligation k:
/// (1) `listed`, k is on the `--lift` list; (2) `names_tool`, the reading names a tool (a guard); (3) `same_values`,
/// the reading's filling and V hold the same values; (4) `no_ground`, no ground stands on the line; (5)
/// `no_filling`, the kind's own matcher finds no filling of the line's text; (6) `classes_same`, the line's turning
/// classes are exactly the classes of the sentence it is held against; (9) `printed`, P is a sentence (a guard);
/// (10) `one_value`, V holds one value or more; (B3) `no_no_member_on_line`, no reading of a kind with no member, seen
/// or graded, is bound to the same line (tested on binding, whatever its grade); (11) `attribute_present`, where k's
/// v3 frame lists attribute phrases, at least one phrase stands unmasked in the line text with ASCII-space separators
/// and word boundaries on original text (vacuously true when k has no frame).
struct UnrecordedTruths {
    listed: bool,
    names_tool: bool,
    same_values: bool,
    no_ground: bool,
    no_filling: bool,
    classes_same: bool,
    printed: bool,
    one_value: bool,
    no_no_member_on_line: bool,
    attribute_present: bool,
}

impl UnrecordedTruths {
    /// The conjunction of the ten: (1), (2), (3), (4), (5), (6), (9), (10), B3 and (11), in that order.
    fn conjunction(&self) -> bool {
        self.listed
            && self.names_tool
            && self.same_values
            && self.no_ground
            && self.no_filling
            && self.classes_same
            && self.printed
            && self.one_value
            && self.no_no_member_on_line
            && self.attribute_present
    }
}

/// Characters that continue a word or compound token adjacent to a frame attribute phrase.
fn is_attr_boundary_char(c: char) -> bool {
    c.is_alphanumeric() || c == '_' || c == '-' || c == '\''
}

/// Condition 11 of `read_back`: whether any phrase in `phrases` matches an unmasked byte span `start..end` of `t`
/// with ASCII case-insensitivity, strictly ASCII-space (`0x20`) separators between multi-word parts, and non-token
/// unmasked boundaries at both ends on original `t`.
fn attribute_present(t: &str, mask: &[bool], phrases: &[String]) -> bool {
    let bytes = t.as_bytes();
    for phrase in phrases {
        let parts: Vec<&str> = phrase.split(' ').filter(|p| !p.is_empty()).collect();
        if parts.is_empty() {
            continue;
        }
        for (start, _) in t.char_indices() {
            if start > 0 {
                if mask[start - 1] {
                    continue;
                }
                if t[..start].chars().next_back().is_some_and(is_attr_boundary_char) {
                    continue;
                }
            }
            let mut pos = start;
            let mut matched = true;
            for (pi, part) in parts.iter().enumerate() {
                if pi > 0 {
                    let sp_start = pos;
                    while pos < bytes.len() && bytes[pos] == b' ' && !mask[pos] {
                        pos += 1;
                    }
                    if pos == sp_start {
                        matched = false;
                        break;
                    }
                }
                let next = pos + part.len();
                if next > bytes.len()
                    || !t.is_char_boundary(next)
                    || !t[pos..next].eq_ignore_ascii_case(part)
                    || mask[pos..next].iter().any(|&m| m)
                {
                    matched = false;
                    break;
                }
                pos = next;
            }
            if !matched {
                continue;
            }
            if pos < bytes.len() {
                if mask[pos] {
                    continue;
                }
                if t[pos..].chars().next().is_some_and(is_attr_boundary_char) {
                    continue;
                }
            }
            return true;
        }
    }
    false
}

/// Whether a zero-parameter obligation matches a non-empty normalized line text against any of its canonical
/// sentences under `sentences::normal_form` (preserving WS-EMPTY empty-normal-form safety).
fn zero_param_normal_form_matches(o: &sentences::Obligation, nf_t: &str) -> bool {
    o.parameters.is_empty()
        && !nf_t.is_empty()
        && o.sentences.iter().any(|s| sentences::normal_form(&s.text) == nf_t)
}

/// The ten conditions of the `tool_read` arm (B2) for a reading r of kind k on line n:
/// (1) `listed`: k stands under `--tool-read`; (2) `in_w`: k meets W1 to W4; (3) `tool_empty_fills`: r names a tool
/// and fills nothing; (4) `alone`: one reading of k on line n; (5) `no_other_kind`: every reading bound to line n,
/// graded or seen, is of kind k; (6) `no_ground`: no ground stands on line n; (7) `classes_same`: line n's turning
/// classes equal the sentence's; (8) `counts_le`: no turning class stands more times in line n than in the sentence;
/// (9a) `has_content_word`: line n's text holds a non-function word; (9b) `no_other_match`: no other handed kind's
/// matcher finds any filling (or hits the tries bound) on line n's text, and no other zero-parameter handed kind
/// matches line n's non-empty normal form against any of its sentences; (10) `printed_exact`: `printed` is k's one
/// sentence text byte for byte and not empty.
struct ToolReadTruths {
    listed: bool,
    in_w: bool,
    tool_empty_fills: bool,
    alone: bool,
    no_other_kind: bool,
    no_ground: bool,
    classes_same: bool,
    counts_le: bool,
    has_content_word: bool,
    no_other_match: bool,
    printed_exact: bool,
}

impl ToolReadTruths {
    fn conjunction(&self) -> bool {
        self.listed
            && self.in_w
            && self.tool_empty_fills
            && self.alone
            && self.no_other_kind
            && self.no_ground
            && self.classes_same
            && self.counts_le
            && self.has_content_word
            && self.no_other_match
            && self.printed_exact
    }
}

fn rank(g: &str) -> usize {
    ORDER.iter().position(|x| *x == g).unwrap_or(ORDER.len() - 1)
}

fn push_once(v: &mut Vec<String>, s: String) {
    if !v.contains(&s) {
        v.push(s);
    }
}

/// The item's values (each parameter from its member; a `many` parameter's absent member the empty list), and the
/// values of one line (the members it fills; every other `many` list empty; a parameter not `many` it does not fill
/// left out, so that it is no place of the line's own sentence).
fn values_of(k: &Kind, decl: &[(String, Value)], only: Option<&[usize]>) -> Value {
    let mut out: Vec<(String, Value)> = Vec::new();
    for (i, p) in k.o.parameters.iter().enumerate() {
        let given = k.members[i].as_deref().and_then(|d| json::get(decl, d));
        let filled = only.is_none_or(|f| f.contains(&i));
        match (filled, given, p.many) {
            (true, Some(v), _) => out.push((p.name.clone(), v.clone())),
            (true, None, true) | (false, _, true) => out.push((p.name.clone(), Value::Arr(Vec::new()))),
            _ => {}
        }
    }
    Value::Obj(out)
}

/// Whether a values object holds a value for parameter i (a `many` list holding one or more).
fn holds(v: &Value, name: &str) -> bool {
    match v.get(name) {
        Some(Value::Arr(a)) => !a.is_empty(),
        Some(_) => true,
        None => false,
    }
}

/// The index of the kind's first sentence whose places are exactly the parameters holding a value.
fn own_sentence(k: &Kind, v: &Value) -> Option<usize> {
    let holding: Vec<usize> = (0..k.o.parameters.len()).filter(|i| holds(v, &k.o.parameters[*i].name)).collect();
    k.o.sentences.iter().position(|s| {
        let mut here = s.places();
        here.sort_unstable();
        here == holding
    })
}

/// Whether two values objects give each parameter the same values, a list's as a set.
fn same_values(k: &Kind, a: &Value, b: &Value) -> bool {
    k.o.parameters.iter().all(|p| {
        let (x, y) = (a.get(&p.name), b.get(&p.name));
        if p.many {
            let mut x = value_texts(x);
            let mut y = value_texts(y);
            x.sort();
            y.sort();
            x == y && matches!(a.get(&p.name), Some(Value::Arr(_))) && matches!(b.get(&p.name), Some(Value::Arr(_)))
        } else {
            x.and_then(scalar_text).is_some() && x.and_then(scalar_text) == y.and_then(scalar_text)
        }
    })
}

/// One line's grade, its grounds and its words not carried.
struct LineGrade {
    grade: &'static str,
    grounds: Vec<String>,
    not_carried: Vec<String>,
    /// the read-back's mark: on the list, every condition that needs no record met, and not lifted
    marked: bool,
}

/// The classes of the turning words among `ws`, each once, in the order met, with the first word met of each.
fn classes(ws: &[String], l: &Lists) -> Vec<(usize, String)> {
    let mut out: Vec<(usize, String)> = Vec::new();
    for w in ws {
        if let Some(c) = l.turning.iter().position(|c| c.contains(w)) {
            if !out.iter().any(|(x, _)| *x == c) {
                out.push((c, w.clone()));
            }
        }
    }
    out
}

/// The occurrence count of each turning class among `ws`, indexed by class in `l.turning`.
fn class_counts(ws: &[String], l: &Lists) -> Vec<usize> {
    let mut counts = vec![0usize; l.turning.len()];
    for w in ws {
        if let Some(c) = l.turning.iter().position(|c| c.contains(w)) {
            counts[c] += 1;
        }
    }
    counts
}

/// The name run (W3's name characters) starting at byte `i` of `t`.
fn run_from(t: &str, i: usize) -> usize {
    let mut e = i;
    while e < t.len() && name_at(t, e) {
        e += t[e..].chars().next().map_or(1, char::len_utf8);
    }
    e
}

/// The name run ending at byte `e` of `t`: its start.
fn run_to(t: &str, e: usize) -> usize {
    let mut s = e;
    while s > 0 && name_before(t, s) {
        s -= t[..s].chars().next_back().map_or(1, char::len_utf8);
    }
    s
}

fn past_spaces(t: &str, i: usize) -> usize {
    i + (t[i..].len() - t[i..].trim_start_matches(' ').len())
}

/// The start of what is joined to the end `e` of a value: past spaces, a comma, a joining word, or a comma then a
/// joining word (one join), and spaces.
fn joined_after(t: &str, e: usize, l: &Lists) -> Option<usize> {
    let mut i = past_spaces(t, e);
    let comma = t[i..].starts_with(',');
    if comma {
        i = past_spaces(t, i + 1);
    } else if i == e {
        return None;
    }
    let w = t[i..].chars().take_while(|c| is_word_char(*c)).collect::<String>();
    if !w.is_empty() && l.joining.contains(&w.to_lowercase()) && t[i + w.len()..].starts_with(' ') {
        return Some(past_spaces(t, i + w.len()));
    }
    comma.then_some(i)
}

/// The end of what is joined to the start `s` of a value, from before it: the same joins read backwards.
fn joined_before(t: &str, s: usize, l: &Lists) -> Option<usize> {
    let mut i = t[..s].trim_end_matches(' ').len();
    let mut joined = false;
    let w: String = t[..i].chars().rev().take_while(|c| is_word_char(*c)).collect::<Vec<char>>().into_iter().rev().collect();
    if i < s && !w.is_empty() && l.joining.contains(&w.to_lowercase()) && (t[..i - w.len()].ends_with(' ') || t[..i - w.len()].ends_with(',')) {
        i = t[..i - w.len()].trim_end_matches(' ').len();
        joined = true;
    }
    if t[..i].ends_with(',') {
        i = t[..i - 1].trim_end_matches(' ').len();
        joined = true;
    }
    joined.then_some(i)
}

fn too_long(s: &str) -> bool {
    s.len() > COPIED_TEXT_MAX_BYTES
}

#[allow(clippy::too_many_arguments)]
fn grade_line(
    oi: usize,
    kinds: &[Kind],
    r: &Reading,
    bytes: &[u8],
    decl: &[(String, Value)],
    all: &[Reading],
    printed: &Result<String, String>,
    l: &Lists,
    ask: &LiftAsk,
    tool_read_served: bool,
) -> LineGrade {
    let k = &kinds[oi];
    let n = r.line;
    let mut grounds: Vec<String> = Vec::new();
    let mut nc: Vec<String> = Vec::new();
    let filling = values_of(k, decl, Some(&r.fills));
    let own = own_sentence(k, &filling);
    let refused = own.is_some() && words::print(k.o, &filling).is_err();
    let member = |i: usize| k.members[i].clone().unwrap_or_default();
    let differ = |grounds: &mut Vec<String>| {
        if r.sources_differ {
            for i in &r.fills {
                let mut ns: Vec<usize> = all.iter().filter(|x| x.fills.contains(i) && x.obligation == r.obligation).map(|x| x.line).collect();
                ns.sort_unstable();
                ns.dedup();
                let ns: Vec<String> = ns.iter().map(usize::to_string).collect();
                push_once(grounds, format!("the sources of {} give different values (lines {})", member(*i), ns.join(", ")));
            }
        }
    };
    // the one reading of its kind on its line: the only case in which the parse grades a reading that names a tool
    let alone = all.iter().filter(|x| x.obligation == r.obligation && x.line == r.line).count() == 1;
    // the line's text parsed, whoever read it; true where it parses to the values the reading fills, as sets.
    // (g): a line whose reading names no tool parses so, or stands against; a line whose reading names a tool and is
    // alone on it, that parses to other values, stands against by that ground where no other ground stands (a line
    // another ground holds is against already); where it parses to none, a tool's path is today's
    let mut count: Option<usize> = None;
    let mut by_parse = |grounds: &mut Vec<String>, text: &[u8]| -> bool {
        let (got, found) = words::parse_counted(k.o, text);
        count = found;
        let parses = !matches!(got, Value::Null);
        let same = parses && same_values(k, &got, &filling);
        if r.tool.is_none() {
            if !same {
                push_once(grounds, "the reading names no tool and its line does not parse to the values it fills".to_string());
            }
        } else if alone && parses && !same && grounds.is_empty() {
            push_once(grounds, format!("the line {n} parses to other values than its reading fills"));
        }
        same
    };
    let kind_values: Vec<String> = (0..k.o.parameters.len())
        .flat_map(|i| value_texts(k.members[i].as_deref().and_then(|d| json::get(decl, d))))
        .collect();
    let Some((text, set_aside)) = line_text_with_aside(bytes, l, &kind_values) else {
        differ(&mut grounds);
        if refused {
            push_once(&mut grounds, "the values of this reading print no sentence of the kind".to_string());
        }
        push_once(&mut grounds, format!("the line {n} is not UTF-8 text"));
        by_parse(&mut grounds, bytes);
        return LineGrade { grade: "against", grounds, not_carried: nc, marked: false };
    };
    let t = text.as_str();
    // the values' own whole occurrences, set aside
    let mut mask = vec![false; t.len()];
    let mut all_spans: Vec<(usize, usize, usize, usize)> = Vec::new(); // (start, end, parameter, value number)
    for i in &r.fills {
        let given = k.members[*i].as_deref().and_then(|d| json::get(decl, d));
        for (x, v) in value_texts(given).iter().enumerate() {
            let sp = spans(t, v);
            if sp.is_empty() {
                let g = format!("the value {v} of {} does not occur in the line {n}", member(*i));
                let g = if too_long(&g) { format!("the value number {} of {} does not occur in the line {n}", x + 1, member(*i)) } else { g };
                push_once(&mut grounds, g);
            }
            for (s, e) in sp {
                mask[s..e].iter_mut().for_each(|b| *b = true);
                all_spans.push((s, e, *i, x));
            }
        }
    }
    // each byte of an occurrence a space, so that the rest keeps the line's byte places
    let mut rest = String::with_capacity(t.len());
    for (i, c) in t.char_indices() {
        if mask[i] {
            (0..c.len_utf8()).for_each(|_| rest.push(' '));
        } else {
            rest.push(c);
        }
    }
    let rest_words = words_of(&rest);
    let ws: Vec<String> = rest_words.iter().map(|(_, _, w)| w.clone()).collect();
    let line_classes = classes(&ws, l);
    let against_classes: Vec<usize> = match own {
        Some(s) => classes(&k.fixed[s], l).into_iter().map(|(c, _)| c).collect(),
        // the printed sentence with its values' whole occurrences set aside
        None => match printed {
            Ok(p) => {
                let mut kept = p.clone().into_bytes();
                for v in &kind_values {
                    for (a, b) in spans(p, v) {
                        kept[a..b].iter_mut().for_each(|x| *x = b' ');
                    }
                }
                let kept = String::from_utf8_lossy(&kept).into_owned();
                classes(&words_of(&kept).into_iter().map(|(_, _, w)| w).collect::<Vec<_>>(), l).into_iter().map(|(c, _)| c).collect()
            }
            Err(_) => classes(&k.all_fixed, l).into_iter().map(|(c, _)| c).collect(),
        },
    };
    // (b)
    for (c, w) in &line_classes {
        if !against_classes.contains(c) {
            push_once(&mut grounds, format!("the line {n} says {w}, which the sentence it is held against does not"));
        }
    }
    // (c), (d)
    differ(&mut grounds);
    if refused {
        push_once(&mut grounds, "the values of this reading print no sentence of the kind".to_string());
    }
    // (f): a name the reading dropped, beside a value of a `many` member
    let text_words = words_of(t);
    for (s, e, i, x) in &all_spans {
        if !k.o.parameters[*i].many {
            continue;
        }
        let v = &t[*s..*e];
        let mut names: Vec<(usize, usize)> = Vec::new();
        if let Some(a) = joined_after(t, *e, l) {
            if a < t.len() && !mask[a] {
                let b = run_from(t, a);
                if b > a {
                    names.push((a, b));
                }
            }
        }
        if let Some(b) = joined_before(t, *s, l) {
            if b > 0 && !mask[b - 1] {
                let a = run_to(t, b);
                if b > a {
                    names.push((a, b));
                }
            }
        }
        for (a, b) in names {
            let name = &t[a..b];
            let nw = words_of(name);
            // the whole run is no value of the kind (W3), and none of its words a function word or carried
            let dropped = !nw.is_empty() && !kind_values.iter().any(|kv| kv == name) && nw.iter().all(|(_, _, w)| !l.function.contains(w) && !k.carried(w));
            if !dropped {
                continue;
            }
            let g = format!("the line {n} lists {name} beside {v}, which no value of {} holds", member(*i));
            let g = if too_long(&g) {
                let j = text_words.iter().position(|(ws, _, _)| *ws >= a).map_or(0, |p| p + 1);
                format!(
                    "the line {n} lists the name at word {j} beside value number {} of {}, which no value of {} holds",
                    x + 1,
                    member(*i),
                    member(*i)
                )
            } else {
                g
            };
            push_once(&mut grounds, g);
        }
    }
    // (g), and the parse of a tool's line
    let parsed = by_parse(&mut grounds, t.as_bytes());
    // the words not carried: by its own sentence's template and its same-place sentences (or, for a line with none,
    // by any sentence of the kind), or an equivalent of one
    let held_to: Vec<String> = match own {
        Some(s) => k.same_place_words(s),
        None => k.all_fixed.clone(),
    };
    for (ws, _, w) in &rest_words {
        if l.function.contains(w) {
            continue;
        }
        let carried = match l.turning.iter().position(|c| c.contains(w)) {
            Some(c) => against_classes.contains(&c),
            None => k.carried_by(w, &held_to),
        };
        if !carried {
            // counted as (f) counts, among all the words of the line's text
            let j = text_words.iter().position(|(x, _, _)| x == ws).map_or(0, |p| p + 1);
            let s = if too_long(w) { format!("word {j} of the line {n}") } else { w.clone() };
            push_once(&mut nc, s);
        }
    }
    let classes_same = line_classes.len() == against_classes.len() && line_classes.iter().all(|(c, _)| against_classes.contains(c));
    if k.is_kind_of_w(l) {
        let line_counts = class_counts(&ws, l);
        let sent_counts = class_counts(&k.fixed[0], l);
        let nf_t = sentences::normal_form(t);
        let tool_lifted = ToolReadTruths {
            listed: tool_read_served,
            in_w: k.is_kind_of_w(l),
            tool_empty_fills: r.tool.is_some() && r.fills.is_empty(),
            alone,
            no_other_kind: all.iter().all(|other| other.line != r.line || other.obligation == r.obligation),
            no_ground: grounds.is_empty(),
            classes_same,
            counts_le: line_counts.iter().zip(&sent_counts).all(|(a, b)| a <= b),
            has_content_word: rest_words.iter().any(|(_, _, w)| !l.function.contains(w)),
            no_other_match: kinds.iter().enumerate().all(|(j, other)| {
                j == oi
                    || (words::parse_counted(other.o, t.as_bytes()).1 == Some(0)
                        && !zero_param_normal_form_matches(other.o, &nf_t))
            }),
            printed_exact: printed.as_ref().is_ok_and(|p| p == &k.o.sentences[0].text && !p.is_empty()),
        }
        .conjunction();
        // B1/A1/A19 chain for a kind of W: s1 against; s3 zero-parameter normal-form sentence alone with nothing set
        // aside -> parsed (canonical sentence still emitted in `printed`); s4 the ten-condition arm -> tool_read;
        // s5 cut -> read (held and agreed are never given to a kind of W).
        let grade = if !grounds.is_empty() {
            "against"
        } else if nf_t == sentences::normal_form(&k.o.sentences[0].text) && alone && !set_aside {
            "parsed"
        } else if tool_lifted {
            TOOL_READ
        } else {
            "read"
        };
        return LineGrade { grade, grounds, not_carried: nc, marked: false };
    }
    // B3 (A7/A7a/K15): no reading of a kind with no member, seen or graded, is bound to the same line (tested on
    // binding, whatever its grade).
    let no_no_member_on_line = !all.iter().any(|other| other.line == r.line && !kinds[other.obligation].has_member());
    // Condition 11 (A18): where k's v3 frame lists attribute phrases, at least one phrase stands unmasked in the line.
    let attr_ok = match &k.o.frame {
        Some(frame) => attribute_present(t, &mask, &frame.attribute),
        None => true,
    };
    // the read-back's conditions that need no record: (1), (2), (3), (4), (5), (6), (9), (10), B3 and (11)
    let unrecorded = UnrecordedTruths {
        listed: ask.listed,
        names_tool: r.tool.is_some(),
        same_values: same_values(k, &filling, ask.values),
        no_ground: grounds.is_empty(),
        no_filling: count == Some(0),
        classes_same,
        printed: ask.printed,
        one_value: ask.one_value,
        no_no_member_on_line,
        attribute_present: attr_ok,
    }
    .conjunction();
    let lifted = unrecorded && ask.item_ok;
    // the chain follows the order: against; parsed; held; the lift; agreed; read (the lift never lowers)
    let grade = if !grounds.is_empty() {
        "against"
    } else if r.tool.is_none() || (alone && parsed) {
        "parsed"
    } else if own.is_some()
        && nc.is_empty()
        && line_classes.len() == against_classes.len()
        && line_classes.iter().all(|(c, _)| against_classes.contains(c))
    {
        "held"
    } else if lifted {
        READ_BACK
    } else if r.second.is_some() {
        "agreed"
    } else {
        "read"
    };
    // the mark stands only on a line whose own grade is agreed or read
    let marked = unrecorded && !lifted && (grade == "agreed" || grade == "read");
    LineGrade { grade, grounds, not_carried: nc, marked }
}

/// The reading grades document of F, the declaration's bytes, the readings' bytes and the loaded profiles; with
/// the proved reader's record (`record_bytes`, as read, at most one byte past the bound), the loaded sentences
/// files' sums in their order (`sentence_sums`), the obligations the record may lift (`lift`, the `--lift` list; empty:
/// no mark is written and nothing is lifted), and the tool-read flags in handed order (`tool_read_flags`, holding
/// `--tool-read ID --tool-read-sum SUM` and `--tool-read-seen ID`).
#[allow(clippy::too_many_arguments)]
pub fn run(
    requirements: &[u8],
    declaration: &[u8],
    readings: &[u8],
    profiles: &[Profile],
    record_bytes: Option<&[u8]>,
    sentence_sums: &[String],
    lift: &[String],
    tool_read_flags: &[ToolReadFlag],
) -> Result<Vec<u8>, Fail> {
    // the declaration's sum, of its bytes as handed, before any parse
    let declaration_sha256 = sha256::hex(declaration);
    let l = lists()?;
    let doc = json::parse_unique(declaration).map_err(|_| Fail(format!("{MALFORMED}: declaration: not one JSON object")))?;
    let Value::Obj(decl) = &doc else { return Err(Fail(format!("{MALFORMED}: declaration: not one JSON object"))) };
    let kinds: Vec<Kind> = profiles.iter().flat_map(|p| p.obligations.iter().map(move |o| (p, o))).map(|(p, o)| kind(p, o, &l)).collect();
    let any_tool_read = tool_read_flags.iter().any(|f| matches!(f, ToolReadFlag::Serve(_, _)));
    // c2..c5: tool-read call stops, all before the readings are read
    // c2: handed ids in CLI order name a kind of one profile (no kind before two profiles); with --tool-read, also
    // every no-member kind across the handed profiles so one stop names any no-member kind of two profiles
    for flag in tool_read_flags {
        let id = flag.id();
        let count = kinds.iter().filter(|k| k.o.id == id).count();
        if count == 0 {
            return Err(Fail(format!("reading-grades: tool_read_unknown_kind: {id}: no kind of the handed sentences files")));
        }
        if count > 1 {
            return Err(Fail(format!("reading-grades: tool_read_ambiguous_kind: {id}: a kind of more than one handed profile")));
        }
    }
    if any_tool_read {
        for k in &kinds {
            if !k.has_member() && kinds.iter().filter(|x| x.o.id == k.o.id).count() > 1 {
                return Err(Fail(format!(
                    "reading-grades: tool_read_ambiguous_kind: {}: a kind of more than one handed profile",
                    k.o.id
                )));
            }
        }
    }
    // c3: in handed order, --tool-read requires W1..W4 and --tool-read-seen requires no member
    for flag in tool_read_flags {
        match flag {
            ToolReadFlag::Serve(id, _) => {
                let k = kinds.iter().find(|k| k.o.id == *id).unwrap();
                if !k.is_kind_of_w(&l) {
                    return Err(Fail(format!(
                        "reading-grades: tool_read_not_eligible: {id}: not a zero-parameter single-sentence v2/v3 kind with a content word"
                    )));
                }
            }
            ToolReadFlag::Seen(id) => {
                let k = kinds.iter().find(|k| k.o.id == *id).unwrap();
                if k.has_member() {
                    return Err(Fail(format!(
                        "reading-grades: tool_read_seen_has_member: {id}: kind holds a parameter held to the declaration"
                    )));
                }
            }
        }
    }
    // c4: in handed order, --tool-read-sum matches the loaded sentence's sha256
    for flag in tool_read_flags {
        if let ToolReadFlag::Serve(id, sum) = flag {
            let k = kinds.iter().find(|k| k.o.id == *id).unwrap();
            if k.o.sentences[0].sha256 != *sum {
                return Err(Fail(format!(
                    "reading-grades: tool_read_sum_mismatch: {id}: --tool-read-sum does not match the loaded sentence sha256"
                )));
            }
        }
    }
    // c5 (THE COVER): where one --tool-read or more is given, every kind with no member stands under --tool-read or
    // --tool-read-seen; else the stop names the first left out in the files' order
    if any_tool_read {
        for k in &kinds {
            if !k.has_member() && !tool_read_flags.iter().any(|f| f.id() == k.o.id) {
                return Err(Fail(format!(
                    "reading-grades: tool_read_uncovered_kind: {}: every kind with no member must stand under --tool-read or --tool-read-seen",
                    k.o.id
                )));
            }
        }
    }
    // the readings, handed beside the declaration: one JSON list
    let handed = json::parse_unique(readings).map_err(|_| Fail(format!("{MALFORMED}: readings: not one JSON list")))?;
    let Value::Arr(given) = &handed else { return Err(Fail(format!("{MALFORMED}: readings: not one JSON list"))) };
    let mut readings: Vec<Reading> = Vec::new();
    for (x, v) in given.iter().enumerate() {
        let r = reading(v, x + 1, &kinds, &l, tool_read_flags)?;
        // each member it fills holds a text, an integer or a list of those (or nothing), never another value dropped
        for i in &r.fills {
            let m = kinds[r.obligation].members[*i].as_deref().unwrap_or_default();
            let ok = |v: &Value| matches!(v, Value::Str(_) | Value::Int(_));
            let fine = match json::get(decl, m) {
                None => true,
                Some(Value::Arr(a)) => a.iter().all(ok),
                Some(v) => ok(v),
            };
            if !fine {
                return Err(malformed(r.place, &format!("member {m}: a value neither a text nor an integer nor a list of those")));
            }
        }
        readings.push(r);
    }
    let ls = lines(requirements);
    let sums: Vec<String> = ls.iter().map(|b| sha256::hex(b)).collect();
    for r in &mut readings {
        match sums.iter().position(|s| *s == r.sum) {
            Some(i) => r.line = i + 1,
            None => {
                return Err(Fail(format!(
                    "reading-grades: reading_unbound: reading {}: its line_sha256 is the sum of no line of the requirements file",
                    r.place
                )))
            }
        }
    }
    // the record, after the word's standing holds and before any line is graded
    let held_record = match record_bytes {
        Some(b) => record(b, sentence_sums, &kinds)?,
        None => Vec::new(),
    };
    readings.sort_by_key(|r| (r.line, r.place));
    let is_seen_kind = |oi: usize| tool_read_flags.iter().any(|f| matches!(f, ToolReadFlag::Seen(id) if *id == kinds[oi].o.id));
    let mut order: Vec<usize> = Vec::new();
    for r in &readings {
        if is_seen_kind(r.obligation) {
            continue;
        }
        if !order.contains(&r.obligation) {
            order.push(r.obligation);
        }
    }
    let mut items: Vec<Value> = Vec::new();
    for oi in order {
        let k = &kinds[oi];
        let mine: Vec<&Reading> = readings.iter().filter(|r| r.obligation == oi).collect();
        let values = values_of(k, decl, None);
        let printed = words::print(k.o, &values);
        let mut grade = "parsed";
        let mut grounds: Vec<String> = Vec::new();
        let mut nc: Vec<String> = Vec::new();
        let mut lines_named: Vec<String> = Vec::new();
        let mut tools: Vec<String> = Vec::new();
        let holds_one = k.o.parameters.iter().any(|q| holds(&values, &q.name));
        let ask = LiftAsk {
            listed: lift.iter().any(|x| *x == k.o.id),
            printed: printed.is_ok(),
            one_value: holds_one,
            item_ok: printed.as_ref().is_ok_and(|p| item_matches(k, &values, p, held_record.iter().find(|i| i.obligation == k.o.id))),
            values: &values,
        };
        let tool_read_served = tool_read_flags.iter().any(|f| matches!(f, ToolReadFlag::Serve(id, _) if *id == k.o.id));
        let mut marks: Vec<(bool, &'static str)> = Vec::new();
        for r in &mine {
            let g = grade_line(oi, &kinds, r, ls[r.line - 1], decl, &readings, &printed, &l, &ask, tool_read_served);
            marks.push((g.marked, g.grade));
            if rank(g.grade) > rank(grade) {
                grade = g.grade;
            }
            g.grounds.into_iter().for_each(|x| push_once(&mut grounds, x));
            g.not_carried.into_iter().for_each(|x| push_once(&mut nc, x));
            push_once(&mut lines_named, r.sum.clone());
            r.tool.iter().chain(r.second.iter()).for_each(|t| push_once(&mut tools, t.clone()));
        }
        if printed.is_err() {
            push_once(&mut grounds, "the values of this reading print no sentence of the kind".to_string());
            grade = "against";
        }
        // the weakest line's grade, a parsed line counting as `parsed` (L2, L3): a claim every line of which is parsed
        // is `parsed`, and its tools are the tool-read lines' ids, so it names none
        if grade != "against" {
            grounds.clear();
        }
        // a claim every line of which is parsed rests on the parse, not on a tool: it names none (L2)
        if grade == "parsed" {
            tools.clear();
        }
        // the mark: one marked line or more, and every line graded below `read_back` marked
        let mark = grade != "against"
            && marks.iter().any(|(m, _)| *m)
            && marks.iter().all(|(m, g)| *m || rank(g) <= rank(READ_BACK));
        let mut members = vec![
            ("obligation_id".to_string(), Value::Str(k.o.id.clone())),
            ("grade".to_string(), Value::Str(grade.to_string())),
            ("lines".to_string(), Value::Arr(lines_named.into_iter().map(Value::Str).collect())),
            ("printed".to_string(), Value::Str(printed.unwrap_or_default())),
            ("not_carried".to_string(), Value::Arr(nc.into_iter().map(Value::Str).collect())),
            ("grounds".to_string(), Value::Arr(grounds.into_iter().map(Value::Str).collect())),
            ("tool_premise_ids".to_string(), Value::Arr(tools.into_iter().map(Value::Str).collect())),
        ];
        if mark {
            members.push(("lift".to_string(), Value::Str(UNCHECKED.to_string())));
        }
        items.push(Value::Obj(members));
    }
    let named: Vec<&str> = readings.iter().filter(|r| !is_seen_kind(r.obligation)).map(|r| r.sum.as_str()).collect();
    let mut unread: Vec<String> = Vec::new();
    for (b, s) in ls.iter().zip(&sums) {
        if is_item(b) && !named.contains(&s.as_str()) {
            push_once(&mut unread, s.clone());
        }
    }
    let doc = Value::Obj(vec![
        ("schema".to_string(), Value::Str(SCHEMA.to_string())),
        ("declaration_sha256".to_string(), Value::Str(declaration_sha256)),
        ("grades".to_string(), Value::Arr(items)),
        ("lines_unread".to_string(), Value::Arr(unread.into_iter().map(Value::Str).collect())),
    ]);
    Ok(json::ordered(&doc))
}

#[cfg(test)]
mod tests {
    /// The two orders in one: the grade word's own and kernel/lists/READING-GRADES.json's, which the claims word reads.
    #[test]
    fn grade_orders_are_one() {
        let list = crate::claims::grade_list();
        assert_eq!(list, super::ORDER.iter().map(|g| g.to_string()).collect::<Vec<String>>());
        assert_eq!(list.len(), 7);
        assert_eq!(list.get(2).map(String::as_str), Some(super::READ_BACK));
        assert_eq!(list.get(3).map(String::as_str), Some(super::TOOL_READ));
    }

    /// The ten truths of the read-back's conditions that need no record, all true; `off` set false alone.
    fn truths(off: u8) -> super::UnrecordedTruths {
        super::UnrecordedTruths {
            listed: off != 1,
            names_tool: off != 2,
            same_values: off != 3,
            no_ground: off != 4,
            no_filling: off != 5,
            classes_same: off != 6,
            printed: off != 9,
            one_value: off != 10,
            no_no_member_on_line: off != 11,
            attribute_present: off != 12,
        }
    }

    #[test]
    fn conjunction_all_ten_true() {
        assert!(truths(0).conjunction());
    }

    #[test]
    fn conjunction_condition_1_false_alone() {
        assert!(!truths(1).conjunction());
    }

    /// Condition (2), a guard: handed directly, its truth alone false gives false.
    #[test]
    fn conjunction_condition_2_false_alone() {
        assert!(!truths(2).conjunction());
    }

    #[test]
    fn conjunction_condition_3_false_alone() {
        assert!(!truths(3).conjunction());
    }

    #[test]
    fn conjunction_condition_4_false_alone() {
        assert!(!truths(4).conjunction());
    }

    #[test]
    fn conjunction_condition_5_false_alone() {
        assert!(!truths(5).conjunction());
    }

    #[test]
    fn conjunction_condition_6_false_alone() {
        assert!(!truths(6).conjunction());
    }

    /// Condition (9), a guard: handed directly, its truth alone false gives false.
    #[test]
    fn conjunction_condition_9_false_alone() {
        assert!(!truths(9).conjunction());
    }

    #[test]
    fn conjunction_condition_10_false_alone() {
        assert!(!truths(10).conjunction());
    }

    /// B3: a reading of a kind with no member bound to the same line blocks the read-back lift alone.
    #[test]
    fn conjunction_condition_b3_false_alone() {
        assert!(!truths(11).conjunction());
    }

    /// Condition (11): missing frame attribute phrase blocks the read-back lift alone.
    #[test]
    fn conjunction_condition_11_false_alone() {
        assert!(!truths(12).conjunction());
    }

    #[test]
    fn attribute_present_rules_and_boundaries() {
        let su = vec!["superuser".to_string(), "the superuser attribute".to_string()];
        let mk = vec!["the mark".to_string()];
        let mask_word = |t: &str, w: &str| {
            let mut m = vec![false; t.len()];
            for (s, e) in super::spans(t, w) {
                m[s..e].iter_mut().for_each(|b| *b = true);
            }
            m
        };
        // Positive case-insensitive single and multi-word (including multiple ASCII spaces)
        let t_ok = "Only ops_admin may hold THE  SUPERUSER  ATTRIBUTE.";
        assert!(super::attribute_present(t_ok, &mask_word(t_ok, "ops_admin"), &su));
        // Masked value named "superuser" cannot satisfy condition 11
        let t_val = "Only superuser may hold admin rights.";
        assert!(!super::attribute_present(t_val, &mask_word(t_val, "superuser"), &su));
        // Masked value between phrase words cannot bridge
        let t_bridge = "Only p1 carries the p1 mark.";
        assert!(!super::attribute_present(t_bridge, &mask_word(t_bridge, "p1"), &mk));
        // Punctuation between phrase words cannot match
        let t_punct = "Only p1 carries the. mark.";
        assert!(!super::attribute_present(t_punct, &mask_word(t_punct, "p1"), &mk));
        // Substring and compound boundaries rejected
        for bad in ["Only ops_admin holds superusership.", "Only ops_admin holds ops_superuser.", "Only ops_admin holds non-superuser rights."] {
            assert!(!super::attribute_present(bad, &mask_word(bad, "ops_admin"), &su), "must reject: {bad}");
        }
    }

    fn tool_truths(off: u8) -> super::ToolReadTruths {
        super::ToolReadTruths {
            listed: off != 1,
            in_w: off != 2,
            tool_empty_fills: off != 3,
            alone: off != 4,
            no_other_kind: off != 5,
            no_ground: off != 6,
            classes_same: off != 7,
            counts_le: off != 8,
            has_content_word: off != 9,
            no_other_match: off != 10,
            printed_exact: off != 11,
        }
    }

    #[test]
    fn tool_read_conjunction_all_true_and_each_false_alone() {
        assert!(tool_truths(0).conjunction());
        for off in 1..=11 {
            assert!(!tool_truths(off).conjunction(), "condition {off} false alone must fail");
        }
    }

    #[test]
    fn zero_param_normal_form_matches_single_multi_and_empty_safety() {
        use crate::sentences;
        let mk_sent = |text: &str| sentences::Sentence {
            text: text.to_string(),
            sha256: String::new(),
            parts: vec![sentences::Part::Text(text.to_string())],
        };
        let zero_multi = sentences::Obligation {
            id: "WS-TWO".to_string(),
            sentences: vec![
                mk_sent("Every backup copy is tested once a week."),
                mk_sent("A restore test runs every week."),
            ],
            parameters: vec![],
            scope_kinds: vec![],
            stacks: vec!["planted".to_string()],
            frame: None,
        };
        assert!(super::zero_param_normal_form_matches(&zero_multi, &sentences::normal_form("A  RESTORE  TEST  RUNS  EVERY  WEEK")));
        assert!(!super::zero_param_normal_form_matches(&zero_multi, &sentences::normal_form("Unrelated requirement.")));
        // WS-EMPTY safety: empty normalized text never matches
        let empty_ob = sentences::Obligation {
            id: "WS-EMPTY".to_string(),
            sentences: vec![mk_sent(".")],
            parameters: vec![],
            scope_kinds: vec![],
            stacks: vec!["planted".to_string()],
            frame: None,
        };
        assert!(!super::zero_param_normal_form_matches(&empty_ob, &sentences::normal_form(".")));
        assert!(!super::zero_param_normal_form_matches(&empty_ob, ""));
        // Parameterized kinds are excluded from zero-param normal-form matching
        let param_ob = sentences::Obligation {
            id: "VAL-1".to_string(),
            sentences: vec![mk_sent("The backup operators are exactly {operators}.")],
            parameters: vec![sentences::Parameter {
                name: "operators".to_string(),
                ty: "string".to_string(),
                many: true,
                held_to: vec![],
            }],
            scope_kinds: vec![],
            stacks: vec!["planted".to_string()],
            frame: None,
        };
        assert!(!super::zero_param_normal_form_matches(&param_ob, &sentences::normal_form("The backup operators are exactly {operators}.")));
    }
}
