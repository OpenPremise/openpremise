//! The entry's declaration step: one function (`step`) that takes a Python profile's declaration in the form its
//! customers write and gives back the form the makers are handed (the made form), the handed bytes after a leading
//! byte order mark, the step's notes and, where a declaration listing is handed, the listing's document; or one
//! refusal; or a stop. The facts word's Python line calls it after the declaration is held to its bound and its
//! sha256 and before the made form is held to the profile; the word `declared-form` (kernel/src/main.rs) runs it
//! alone.
//!
//! HANDED: the calling word's name (each line it gives back begins with it), the stack (one of the four Python
//! profiles' words or the JavaScript line's one, typed), the declaration's bytes as the customer wrote them, and, where the caller has them, the
//! bytes of a declaration rows file and of a declaration listing file; and, for the Flask arm alone, the bytes of a
//! table (the data file kernel/declarations/python-flask/DECLARED-FORM-TABLE.json as handed by name, never
//! compiled in) and the snapshot's listed entries. A caller that hands no table or no entries hands none: the facts
//! word's standard library line hands neither. For the three identity-form stacks neither is read.
//!
//! THE MARK, FIRST, FOR EVERY STACK. Where the handed bytes begin with the three bytes EF BB BF (a UTF-8 byte order
//! mark), the step works from there on with the bytes after those three, for each of the four stacks, before the
//! rows, the listing and the stack are looked at. It takes the mark off ONCE: a second mark behind the first is left,
//! and a mark anywhere else in the text is not touched. THE MARK IS TAKEN OFF HERE AND NOWHERE ELSE on the step's
//! road: no caller cuts the bytes or tests them for a mark, and no arm and no maker takes a mark off what the step
//! gives back. Below, "the bytes" are the handed bytes after the mark (the handed bytes whole where none stood).
//!
//! THE ORDER. (i) Where rows are handed: the tree's own declaration checker's entry
//! (kernel/src/declaration_entry.rs, `check_bytes`, the one the check word's rows step calls) over the rows and the
//! bytes; a count above 0 is the refusal, one line,
//! `WORD: declaration: refused: COUNT (first: KEYWORD at POINTER)`: COUNT the checker's count, KEYWORD and POINTER
//! those of the first refusal of the checker's document, read back out of that document's bytes as the check word's
//! refusal document reads them, POINTER one compact JSON list of the pointer's steps, each name cut by the checker's
//! own cut (`crate::declaration::cut`), an index and an every-member step as they stand. The count may be the
//! checker's one refusal of the declaration's text. The checker's entry still takes a leading mark off for its own
//! read, so where two marks stood it reads past the second and refuses nothing for it; (iii) ends such a run.
//! (ii) Where a listing is handed: the same entry over the listing's rows and the bytes; its document's bytes are
//! given back whole, and a count above 0 refuses nothing. A stop of that entry, over the rows file or over the
//! listing file (a file it cannot load as rows), is this function's stop: the entry's line whole after the calling
//! word's name, the same line whichever of the two files it is. Each document names the sha256 of the bytes it was
//! handed, so of the bytes after the mark.
//! (iii) THE HOLD: the bytes are ONE JSON OBJECT by the tree's refusing parse (`json::parse_unique`, the parse
//! `refusal_line` below reads the checker's document by), else the refusal, one line,
//! `WORD: declaration: refused: not_one_object`. It is raised by a text that is no JSON (a second leading mark
//! among them), by a JSON value that is no object, by a name twice in one object and by a nesting past the parse's
//! bound. Where rows are handed the checker has run first, so a text fault it refuses ends on its own finer line and
//! this line is met only by what it lets through. The hold runs for every stack, Flask among them.
//! (iv) The made form, by the stack: for `python/fastapi`, `python/django`, `python/stdlib-http` and the JavaScript
//! line's `typescript/express` the bytes, byte for byte, and no note; with no rows handed the step refuses nothing
//! else for these four. For `python/flask`
//! THE ARM below, after (i), (ii) and (iii), so a Flask declaration that is not one object (a name twice in one
//! object at any depth among them), or that breaks a handed row, ends on that line and the arm writes no made form
//! over it. An arm is handed bytes with no leading mark, and nothing of the mark: the step puts its boolean beside
//! the arm's two lists in the notes it gives back.
//!
//! THE FLASK ARM makes the identity form from the form Flask customers write (`assure.python-auth.declaration/v1`)
//! by WALKING THE ROWS OF A HANDED TABLE. It holds no member's name, constant value or default of that form: each is
//! read from the table. What it holds is its closed vocabulary (`OPERATIONS`, `ABSENT_WORDS`, `SHAPES`,
//! `PATTERN_NAMES`, `NOTE_WORDS`), the table's schema word and its row count, the default list's three closed
//! words, and the identity form's own names of the places the operations write (a guard's `id`, `name`, `form`,
//! `requires` and `aliases`, the guard's own `requires` it reads, the credential's `keys`, a config entry's
//! `kind`, `locator` and `assertion`), which no parameter of the table names. Its order, each a line on standard
//! error for the calling word, exit 2, nothing written:
//! 1. NO TABLE HANDED: `WORD: refused: declaration_table_not_handed: python/flask`.
//! 2. THE TABLE's FORM, held before any row is walked: its schema word; its `stack`, the stack's word; its four
//!    closed lists equal, entry for entry, to the arm's own; its rows numbered 1 to the row count in order; each
//!    row's operation, absence word, shape and pattern name inside the lists, each parameter its operation or
//!    absence word needs present and of its type, each note's word one of the five; no member given a note by two
//!    different rows. Else `WORD: fault: declaration_table_form`, a fault of ours: the table is ours.
//! 3. The arm parses the bytes by the same refusing parse the hold used; where that fails all the same it is
//!    `WORD: fault: declaration_arm_parse`, a fault of ours that no declaration can raise, the hold having passed.
//! 4. THE HANDED FORM's TEST: an object whose members each row's `handed_equals` names hold those values (the
//!    schema, language and idiom), else `WORD: declaration: not a declaration of the profile handed`: raised by an
//!    identity-form document naming `python/flask`, by an object of neither form, and by a declaration that lacks one
//!    of the three or holds another value.
//! 5. WHAT THE ARM REFUSES ITSELF, one walk of the handed object's members in their handed order, the first met
//!    ending `WORD: refused: declaration_member_not_in_table: NAME`, NAME cut by the checker's cut: a top-level
//!    member no row's `handed` names as a top-level member (an entry with a bracket names an item's member), or the
//!    member of a `refused` row; a member whose value's shape is not the one its row's operation takes, reaching into
//!    an item only for what the operation reads to write the made form (an item an object or a text as the operation
//!    takes it; a guard's id and name source a text and its alias source a text where held; a config item's locator
//!    source a text, its value source present and neither a list nor an object, its place source a text where
//!    held); and a guard whose `requires` is none of its row's words, NAME the guards' member: A RECORDED DIFFERENCE,
//!    the arm's own strictness, which stops rather than pass the word through. EVERYTHING ELSE THE FORM ASKS (a
//!    pattern, a count, an enumeration, an item's member no operation reads) IS THE ROWS' TO REFUSE, which the step
//!    runs first where they are handed; where none are handed such a declaration gets a made form from the arm.
//! 6. A REQUIRED MEMBER ABSENT (a row whose absence word is `refused`), the first such row in the table's order: the
//!    same line, NAME the member.
//! 7. THE ENTRIES NOT HANDED, where a default list is to be taken (the row's member absent) and the caller handed no
//!    entries: `WORD: fault: declaration_entries_not_handed`, a fault of the caller's.
//! Then the made form: ONE JSON OBJECT WRITTEN BY THE TREE's SORTING WRITER (`json::canonical`: keys sorted at every
//! depth, no space), one line feed last, each member by its row. RULES THAT LIVE HERE AND NOT IN THE TABLE: the one
//! credential the `credential` row makes is where the rows `credential_key`, `credential_keys` and `issuer` write,
//! though it stands after them; its `keys` are the keys of its `keys_from` members in that order, a text key then
//! each list's entries in their handed order, each key once, always written, a null key none; a stated null key is
//! written null and keeps its row's note; an `issuer` row writes a stated list (empty or not) at both its places,
//! and where absent the credential's place null and the top-level place left out; a guard is written with id, name,
//! form, the `as_written` members it holds, requires through its row's table, and `aliases` (one text) only where it
//! holds the alias source; a `copy_items` item is written with the listed members it holds, never a null; a
//! `config_object` row's entry stands first at its place and a `config_properties` row's items after it in their
//! handed order, no member at that place where neither is handed. A property's assertion is THE TEXT THE TREE's
//! ORDER-KEEPING WRITER (`json::ordered`) WRITES FOR THE ITEM's VALUE, then the row's join and the place where held:
//! NO READER PARSES IT; the one reader of a config surface's assertion in the tree is the Django list's, which tests a
//! fixed prefix no such text begins with. THE DEFAULT LIST (`default_roots`): of the snapshot's listed paths that end
//! with the row's ending, leaving out a path with a part named the row's part, the first part of each, each name
//! once; a name the named pattern (the rows checker's, by the row's name) does not admit left out and counted; the
//! rest sorted by byte order; the first `cap`. Its note carries the two counts (left out by the pattern, by the cap;
//! names, not paths) and one default entry is given for each name taken; where the list comes out empty the made
//! list is empty, the note is still written and no entry is. The row's `leave_out_declaration_path` cannot take
//! effect while the declaration's path is the fixed name it is (it does not end with the row's ending): no path is
//! handed for it. A RECORDED DIFFERENCE: the named pattern admits every text the form's own expression for a root
//! admits but one ending in a line feed; a path part may end in one, and such a name is left out and counted.
//! WHICH NOTES ARE WRITTEN, in the table's row order: a row's `note` where it has one and its handed members are all
//! present (none handed counts as present; an item's member is present where at least one item holds it); a row's
//! `absent_note` where it has one and its member is absent. `other_name` is the row's; the counts only where the
//! row's absent note carries them.
//!
//! WHAT IT GIVES BACK beside the made form: the bytes (`Made.declaration`), which the facts line hands the makers as
//! the input's member `declaration`, so a profile's own makers parse bytes with no leading mark; and, AS A MEMBER OF
//! THE NOTES (`Notes.leading_mark_removed`), whether a mark was taken off, so it travels the road the notes travel to
//! the notes' maker (trunk/decl_notes.rs, which writes one fact of `trunk.decl_mark` where it is true) and to the
//! notes document. The sum the names record gives of the declaration is not made from these bytes: it is the sum of
//! the bytes as handed, the mark among them (trunk/facts.rs, `names`).
//!
//! THE NOTES are two lists and the mark's boolean: one note a member the step took a default for, did not find,
//! added, moved or did not carry; one default entry an entry of a default list the step took. The identity-form
//! stacks write neither; the Flask arm writes both as its table says. It opens no file and writes nothing.

use crate::declaration_entry;
use crate::json::{self, Value};
use crate::trunk::step::Listed;

/// The stacks the step takes, typed: the four Python profiles' words (the three identity-form stacks and Flask), and
/// the JavaScript line's one, of the identity form.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Stack {
    FastApi,
    Django,
    StdlibHttp,
    Flask,
    TsExpress,
    TsNextJs,
}

/// The words of the four, in the order the word `declared-form` lists them.
pub const WORDS: [(&str, Stack); 4] = [
    ("python/fastapi", Stack::FastApi),
    ("python/django", Stack::Django),
    ("python/stdlib-http", Stack::StdlibHttp),
    ("python/flask", Stack::Flask),
];

/// The JavaScript line's words, a list of their own beside the four: `Stack::of` never reads it.
pub const JS_WORDS: [(&str, Stack); 2] = [("typescript/express", Stack::TsExpress), ("typescript/nextjs", Stack::TsNextJs)];

impl Stack {
    /// A built source profile and the identity declaration it accepts.
    pub fn for_profile(word: &str) -> Option<Stack> {
        match word { super::facts::EXPRESS => Some(Stack::TsExpress), super::facts::NEXTJS => Some(Stack::TsNextJs), _ => Self::of(word) }
    }

    /// The stack of a word of the four, or none.
    pub fn of(word: &str) -> Option<Stack> {
        WORDS.iter().find(|(w, _)| *w == word).map(|(_, s)| *s)
    }

    /// The stack of a word of the JavaScript line's list, or none: never one of the four.
    pub fn of_js(word: &str) -> Option<Stack> {
        JS_WORDS.iter().find(|(w, _)| *w == word).map(|(_, s)| *s)
    }

    /// The stack's word, from the four's list or the JavaScript line's.
    pub fn word(self) -> &'static str {
        WORDS.iter().chain(JS_WORDS.iter()).find(|(_, s)| *s == self).map(|(w, _)| *w).unwrap_or("")
    }
}

/// One note of the step: the member, the note's word, and the three operands a word may use. A null operand means
/// the note's word does not use it, never "not known".
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Note {
    pub member: String,
    /// One of `default_taken`, `not_given`, `added`, `moved`, `not_carried`.
    pub note: &'static str,
    pub other_name: Option<String>,
    pub left_out_by_pattern: Option<u64>,
    pub left_out_by_cap: Option<u64>,
}

/// One entry of a default list the step took: the member, its place in the list from 0, and the entry.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct DefaultEntry {
    pub member: String,
    pub place: u64,
    pub entry: String,
}

/// The step's notes: the two lists, each in the step's order, and whether the step took a leading mark off.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct Notes {
    pub notes: Vec<Note>,
    pub default_entries: Vec<DefaultEntry>,
    /// The handed bytes began with EF BB BF and the step took those three off.
    pub leading_mark_removed: bool,
}

/// What the step gives back where it neither refuses nor stops.
pub struct Made {
    /// The made form's bytes.
    pub form: Vec<u8>,
    /// The handed bytes after one leading mark is taken off (the handed bytes whole where none stood): what a
    /// profile's own makers parse.
    pub declaration: Vec<u8>,
    pub notes: Notes,
    /// The listing's document (the checker's document over the listing's rows), where a listing was handed.
    pub listing: Option<Vec<u8>>,
}

/// The step's one line where it gives back no made form: the refusal of the rows, or a stop. Each is one line on
/// standard error and exit 2 for the word that called it.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Ended {
    Refused(String),
    Stop(String),
}

impl Ended {
    pub fn line(self) -> String {
        match self {
            Ended::Refused(l) | Ended::Stop(l) => l,
        }
    }
}

/// The leading mark: the three bytes of a UTF-8 byte order mark.
const MARK: &[u8] = b"\xef\xbb\xbf";

/// The step.
pub fn step(
    word: &str,
    stack: Stack,
    handed: &[u8],
    rows: Option<&[u8]>,
    listing: Option<&[u8]>,
    table: Option<&[u8]>,
    entries: Option<&[Listed]>,
) -> Result<Made, Ended> {
    // the mark, first, once, for every stack
    let (declaration, leading_mark_removed) = match handed.strip_prefix(MARK) {
        Some(rest) => (rest, true),
        None => (handed, false),
    };
    // (i) the rows: a count above 0 is the refusal
    if let Some(rows) = rows {
        let (doc, count) =
            declaration_entry::check_bytes(rows, declaration).map_err(|line| Ended::Stop(format!("{word}: {line}")))?;
        if count > 0 {
            return Err(Ended::Refused(refusal_line(word, &doc, count)?));
        }
    }
    // (ii) the listing: its document given back whole; a count above 0 refuses nothing
    let listing = match listing {
        Some(l) => Some(
            declaration_entry::check_bytes(l, declaration).map_err(|line| Ended::Stop(format!("{word}: {line}")))?.0,
        ),
        None => None,
    };
    // (iii) the hold: one JSON object by the tree's refusing parse
    if !matches!(json::parse_unique(declaration), Ok(Value::Obj(_))) {
        return Err(Ended::Refused(format!("{word}: declaration: refused: not_one_object")));
    }
    // (iv) the made form, by the stack
    let (form, notes, default_entries) = match stack {
        Stack::FastApi | Stack::Django | Stack::StdlibHttp | Stack::TsExpress | Stack::TsNextJs => {
            (declaration.to_vec(), Vec::new(), Vec::new())
        }
        Stack::Flask => table_arm(word, stack, declaration, table, entries)?,
    };
    let notes = Notes { notes, default_entries, leading_mark_removed };
    Ok(Made { form, declaration: declaration.to_vec(), notes, listing })
}

/// The refusal's one line, its keyword and pointer read back out of the checker's document's bytes: the first
/// refusal's `keyword` and `pointer`, each name of the pointer cut by the checker's own cut. A document this function
/// cannot read so is a fault of ours, one fixed line.
fn refusal_line(word: &str, doc: &[u8], count: usize) -> Result<String, Ended> {
    let fault = || Ended::Stop(format!("{word}: fault: declaration_document"));
    let parsed = json::parse_unique(doc).map_err(|_| fault())?;
    let Some(Value::Arr(refusals)) = parsed.get("refusals") else { return Err(fault()) };
    let first = refusals.first().ok_or_else(fault)?;
    let keyword = first.get("keyword").and_then(Value::as_str).ok_or_else(fault)?;
    let Some(Value::Arr(segs)) = first.get("pointer") else { return Err(fault()) };
    let pointer: Vec<Value> = segs
        .iter()
        .map(|s| match s {
            Value::Str(name) => Value::Str(crate::declaration::cut(name).0),
            other => other.clone(),
        })
        .collect();
    let pointer = String::from_utf8(json::ordered(&Value::Arr(pointer))).map_err(|_| fault())?;
    Ok(format!("{word}: declaration: refused: {count} (first: {keyword} at {pointer})"))
}

/// The schema word of the notes document the word `declared-form` writes.
pub const NOTES_SCHEMA: &str = "assure-core.trunk.declared-form-notes/v2";

/// The notes document: one JSON object in the tree's ordered form (keys sorted, no space), one line feed last: the
/// list `default_entries`, each `{"entry","member","place"}`; the list `notes`, each
/// `{"left_out_by_cap","left_out_by_pattern","member","note","other_name"}`, a null where the word does not use the
/// operand; `leading_mark_removed`, true where the step took a leading mark off and false where it did not; and the
/// schema word.
pub fn notes_document(notes: &Notes) -> Vec<u8> {
    let int_or_null = |n: Option<u64>| n.map_or(Value::Null, |n| Value::Int(n.to_string()));
    let defaults = notes
        .default_entries
        .iter()
        .map(|d| {
            Value::Obj(vec![
                ("entry".to_string(), Value::Str(d.entry.clone())),
                ("member".to_string(), Value::Str(d.member.clone())),
                ("place".to_string(), Value::Int(d.place.to_string())),
            ])
        })
        .collect();
    let listed = notes
        .notes
        .iter()
        .map(|n| {
            Value::Obj(vec![
                ("left_out_by_cap".to_string(), int_or_null(n.left_out_by_cap)),
                ("left_out_by_pattern".to_string(), int_or_null(n.left_out_by_pattern)),
                ("member".to_string(), Value::Str(n.member.clone())),
                ("note".to_string(), Value::Str(n.note.to_string())),
                ("other_name".to_string(), n.other_name.clone().map_or(Value::Null, Value::Str)),
            ])
        })
        .collect();
    let doc = Value::Obj(vec![
        ("default_entries".to_string(), Value::Arr(defaults)),
        ("leading_mark_removed".to_string(), Value::Bool(notes.leading_mark_removed)),
        ("notes".to_string(), Value::Arr(listed)),
        ("schema".to_string(), Value::Str(NOTES_SCHEMA.to_string())),
    ]);
    let mut out = json::ordered(&doc);
    out.push(b'\n');
    out
}

// ---------------------------------------------------------------------------------------------------------------
// THE TABLE-DRIVEN ARM (`python/flask`). Its opening text stands at the head of this file; what follows is its
// closed vocabulary, the hold of a handed table to its form, and the walk of the table's rows.

/// The schema word a handed table names.
pub const TABLE_SCHEMA: &str = "assure-core.declared-form-table/v1";
/// The name under which a table is handed the arm.
pub const TABLE_NAME: &str = "declared-form-table.json";
/// The operations the arm can run, in the order a table lists them.
pub const OPERATIONS: [&str; 16] = [
    "constant",
    "copy",
    "copy_items",
    "credential",
    "credential_key",
    "credential_keys",
    "issuer",
    "guards",
    "names_to_items",
    "config_object",
    "config_properties",
    "not_carried",
    "not_read",
    "refused",
    "refused_any_other",
    "nothing",
];
/// The absence words the arm knows, in the order a table lists them.
pub const ABSENT_WORDS: [&str; 7] = ["refused", "left_out", "default", "default_roots", "null", "always", "nothing"];
/// The shapes a copy row may name, in the order a table lists them.
pub const SHAPES: [&str; 4] = ["text", "boolean", "texts", "objects"];
/// The names of the tree's named patterns a default list may name (the patterns themselves are the rows checker's,
/// kernel/src/declaration/mod.rs, read by name; the arm holds none).
pub const PATTERN_NAMES: [&str; 1] = ["relative_path_256"];
/// The five closed words of a note's kind (`trunk.decl_note`'s `note`).
pub const NOTE_WORDS: [&str; 5] = ["default_taken", "not_given", "added", "moved", "not_carried"];
/// THE IDENTITY FORM's NAMES the arm writes, one closed list: the places of a made guard (`id`, `name`, `form`,
/// `requires`, `aliases`), of the made credential (`keys`) and of a made config entry (`kind`, `locator`,
/// `assertion`). No parameter of the table names any of them, and the arm writes no other name of its own: every
/// other name of the made form is read from the table. Each place below takes its name from this list.
pub const IDENTITY_NAMES: [&str; 9] =
    ["id", "name", "form", "requires", "aliases", "keys", "kind", "locator", "assertion"];
const GUARD_ID: &str = IDENTITY_NAMES[0];
const GUARD_NAME: &str = IDENTITY_NAMES[1];
const GUARD_FORM: &str = IDENTITY_NAMES[2];
const GUARD_REQUIRES: &str = IDENTITY_NAMES[3];
const GUARD_ALIASES: &str = IDENTITY_NAMES[4];
const CREDENTIAL_KEYS: &str = IDENTITY_NAMES[5];
const CONFIG_KIND: &str = IDENTITY_NAMES[6];
const CONFIG_LOCATOR: &str = IDENTITY_NAMES[7];
const CONFIG_ASSERTION: &str = IDENTITY_NAMES[8];
/// The one name of the HANDED form the arm reads that no parameter of the table names: a handed guard's own
/// `requires`, the word its row's table turns into the made guard's.
const HANDED_GUARD_REQUIRES: &str = "requires";
/// The number of rows a table holds, numbered 1 to this in order.
const TABLE_ROWS: usize = 31;
/// The closed words of a default list's own parameters: what it is made of, what it takes of a path, its order.
const ROOTS_OF: &str = "snapshot_paths";
const ROOTS_TAKE: &str = "first_part";
const ROOTS_ORDER: &str = "sorted";

#[derive(Clone, Copy, PartialEq, Eq)]
enum Shape {
    Text,
    Boolean,
    Texts,
    Objects,
}

/// A row's operation with the parameters it needs, read from the table.
enum Op {
    Constant { made: String, value: Value, equals: Vec<(String, Value)> },
    Copy { made: String, shape: Shape },
    CopyItems { made: String, item_members: Vec<String> },
    Credential { made: String, constants: Vec<(String, Value)>, keys_from: Vec<String> },
    CredentialKey { made: String },
    CredentialKeys { made: String },
    Issuer { made: String, also_made: String },
    Guards {
        made: String,
        id_from: String,
        name_from: String,
        form: String,
        as_written: Vec<String>,
        requires: Vec<(String, String)>,
        alias_from: String,
    },
    NamesToItems { made: String, name_member: String, constants: Vec<(String, Value)> },
    ConfigObject { made: String, kind: String, locator: String },
    ConfigProperties {
        made: String,
        kind: String,
        locator_from: String,
        value_from: String,
        where_from: String,
        where_join: String,
    },
    NotCarried,
    NotRead,
    Refused,
    RefusedAnyOther,
    Nothing,
}

/// A default list's parameters (the absence word `default_roots`).
struct Roots {
    ending: String,
    leave_out_part: String,
    cap: usize,
    pattern: crate::declaration::Pattern,
}

/// A row's absence word with its parameter.
enum Absent {
    Refused,
    LeftOut,
    Default(Value),
    DefaultRoots(Roots),
    Null,
    Always,
    Nothing,
}

/// A note as a row gives it.
struct RowNote {
    word: &'static str,
    member: String,
    other_name: Option<String>,
    counts: bool,
}

struct Row {
    handed: Vec<String>,
    op: Op,
    note: Option<RowNote>,
    absent: Absent,
    absent_note: Option<RowNote>,
}

/// A handed member's place: a top-level member, or a member of the items of a top-level list (`NAME[].MEMBER`).
fn place_of(handed: &str) -> (&str, Option<&str>) {
    match handed.split_once("[].") {
        Some((top, item)) => (top, Some(item)),
        None => (handed, None),
    }
}

/// The hold of a handed table to the data file's form (V1), the rows read into their typed form; else the fault.
fn held_table(stack: Stack, bytes: &[u8]) -> Option<Vec<Row>> {
    let t = json::parse_unique(bytes).ok()?;
    let Value::Obj(_) = &t else { return None };
    if t.get("schema")?.as_str()? != TABLE_SCHEMA || t.get("stack")?.as_str()? != stack.word() {
        return None;
    }
    let list_is = |name: &str, own: &[&str]| -> bool {
        matches!(t.get(name), Some(Value::Arr(a)) if a.len() == own.len()
            && a.iter().zip(own).all(|(x, w)| x.as_str() == Some(*w)))
    };
    if !list_is("operations", &OPERATIONS)
        || !list_is("absent_words", &ABSENT_WORDS)
        || !list_is("shapes", &SHAPES)
        || !list_is("pattern_names", &PATTERN_NAMES)
    {
        return None;
    }
    let Some(Value::Arr(rows)) = t.get("rows") else { return None };
    // The published 30-row Flask table predates the factory condition. Its
    // catch-all still refuses that member. Accept only its exact pinned bytes.
    const PRE_FACTORY_TABLE: &str = "ab8ed03c80ad6a53a18cf9fc82c78e0140834b64c09035804a1a11e02e823302";
    if rows.len() != TABLE_ROWS && !(rows.len() == 30 && crate::sha256::hex(bytes) == PRE_FACTORY_TABLE) {
        return None;
    }
    let mut out = Vec::new();
    let mut noted: Vec<(usize, String)> = Vec::new();
    for (i, r) in rows.iter().enumerate() {
        let Value::Obj(_) = r else { return None };
        if !matches!(r.get("row"), Some(Value::Int(n)) if *n == (i + 1).to_string()) {
            return None;
        }
        let row = held_row(r)?;
        for n in row.note.iter().chain(row.absent_note.iter()) {
            // one row's own note and absent note may name one member; two different rows may not
            if noted.iter().any(|(j, m)| *j != i && *m == n.member) {
                return None;
            }
            noted.push((i, n.member.clone()));
        }
        out.push(row);
    }
    // a row that writes into the credential needs the one row that makes it
    let writes_credential =
        out.iter().any(|r| matches!(r.op, Op::CredentialKey { .. } | Op::CredentialKeys { .. } | Op::Issuer { .. }));
    let credentials = out.iter().filter(|r| matches!(r.op, Op::Credential { .. })).count();
    if credentials > 1 || (writes_credential && credentials != 1) {
        return None;
    }
    Some(out)
}

fn text_of(v: Option<&Value>) -> Option<String> {
    v.and_then(Value::as_str).map(str::to_string)
}

fn texts_of(v: Option<&Value>) -> Option<Vec<String>> {
    match v {
        Some(Value::Arr(a)) => a.iter().map(|x| x.as_str().map(str::to_string)).collect(),
        _ => None,
    }
}

fn object_of(v: Option<&Value>) -> Option<Vec<(String, Value)>> {
    match v {
        Some(Value::Obj(m)) => Some(m.clone()),
        _ => None,
    }
}

/// A note of a row (null, or an object of a word of the five, a member, an other name that is a text or null, and
/// where present the booleans `counts` and `entries`).
fn held_note(v: Option<&Value>) -> Option<Option<RowNote>> {
    match v {
        Some(Value::Null) => Some(None),
        Some(n @ Value::Obj(_)) => {
            let word = n.get("word")?.as_str()?;
            let word = *NOTE_WORDS.iter().find(|w| **w == word)?;
            let member = text_of(n.get("member"))?;
            let other_name = match n.get("other_name") {
                Some(Value::Null) => None,
                Some(Value::Str(s)) => Some(s.clone()),
                _ => return None,
            };
            let flag = |name: &str| -> Option<bool> {
                match n.get(name) {
                    None => Some(false),
                    Some(Value::Bool(b)) => Some(*b),
                    _ => None,
                }
            };
            let counts = flag("counts")?;
            flag("entries")?;
            Some(Some(RowNote { word, member, other_name, counts }))
        }
        _ => None,
    }
}

/// One row read into its typed form: its operation inside the list with each parameter it needs, present and of
/// its type; its absence word inside the list with its parameter; its two notes.
fn held_row(r: &Value) -> Option<Row> {
    let handed = texts_of(r.get("handed"))?;
    let op_word = r.get("operation")?.as_str()?;
    if !OPERATIONS.contains(&op_word) {
        return None;
    }
    let made = || text_of(r.get("made"));
    let text = |name: &str| text_of(r.get(name));
    // an operation that reads one handed top-level member
    let one = handed.len() == 1 && !handed[0].contains('[');
    let op = match op_word {
        "constant" => {
            let equals = match r.get("handed_equals") {
                None => Vec::new(),
                v => object_of(v)?,
            };
            Op::Constant { made: made()?, value: r.get("value")?.clone(), equals }
        }
        "copy" if one => {
            let shape = match r.get("shape")?.as_str()? {
                "text" => Shape::Text,
                "boolean" => Shape::Boolean,
                "texts" => Shape::Texts,
                "objects" => Shape::Objects,
                _ => return None,
            };
            Op::Copy { made: made()?, shape }
        }
        "copy_items" if one => Op::CopyItems { made: made()?, item_members: texts_of(r.get("item_members"))? },
        "credential" => Op::Credential {
            made: made()?,
            constants: object_of(r.get("constants"))?,
            keys_from: texts_of(r.get("keys_from"))?,
        },
        "credential_key" if one => Op::CredentialKey { made: made()? },
        "credential_keys" if one => Op::CredentialKeys { made: made()? },
        "issuer" if one => Op::Issuer { made: made()?, also_made: text("also_made")? },
        "guards" if one => {
            let requires = object_of(r.get("requires"))?
                .into_iter()
                .map(|(k, v)| v.as_str().map(|s| (k.clone(), s.to_string())))
                .collect::<Option<Vec<_>>>()?;
            Op::Guards {
                made: made()?,
                id_from: text("id_from")?,
                name_from: text("name_from")?,
                form: text("form")?,
                as_written: texts_of(r.get("as_written"))?,
                requires,
                alias_from: text("alias_from")?,
            }
        }
        "names_to_items" if one => Op::NamesToItems {
            made: made()?,
            name_member: text("name_member")?,
            constants: object_of(r.get("constants"))?,
        },
        "config_object" if one => Op::ConfigObject { made: made()?, kind: text("kind")?, locator: text("locator")? },
        "config_properties" if one => Op::ConfigProperties {
            made: made()?,
            kind: text("kind")?,
            locator_from: text("locator_from")?,
            value_from: text("value_from")?,
            where_from: text("where_from")?,
            where_join: text("where_join")?,
        },
        "not_carried" if handed.len() == 1 => Op::NotCarried,
        "not_read" if !handed.is_empty() => Op::NotRead,
        "refused" if !handed.is_empty() => Op::Refused,
        "refused_any_other" => Op::RefusedAnyOther,
        "nothing" => Op::Nothing,
        _ => return None,
    };
    let absent = match r.get("absent")?.as_str()? {
        "refused" => Absent::Refused,
        "left_out" => Absent::LeftOut,
        "default" => Absent::Default(r.get("default")?.clone()),
        "default_roots" => {
            let d = r.get("default_roots")?;
            if d.get("of")?.as_str()? != ROOTS_OF
                || d.get("take")?.as_str()? != ROOTS_TAKE
                || d.get("order")?.as_str()? != ROOTS_ORDER
                || !matches!(d.get("leave_out_declaration_path"), Some(Value::Bool(_)))
            {
                return None;
            }
            let cap = match d.get("cap")? {
                Value::Int(n) => n.parse::<usize>().ok()?,
                _ => return None,
            };
            let name = d.get("pattern_name")?.as_str()?;
            if !PATTERN_NAMES.contains(&name) {
                return None;
            }
            Absent::DefaultRoots(Roots {
                ending: text_of(d.get("ending"))?,
                leave_out_part: text_of(d.get("leave_out_part"))?,
                cap,
                pattern: crate::declaration::pattern_of(name)?,
            })
        }
        "null" => Absent::Null,
        "always" => Absent::Always,
        "nothing" => Absent::Nothing,
        _ => return None,
    };
    let note = held_note(r.get("note"))?;
    let absent_note = held_note(r.get("absent_note"))?;
    // the two counts are a default list's alone
    if note.as_ref().is_some_and(|n| n.counts)
        || absent_note.as_ref().is_some_and(|n| n.counts && !matches!(absent, Absent::DefaultRoots(_)))
    {
        return None;
    }
    Some(Row { handed, op, note, absent, absent_note })
}

fn is_texts(v: &Value) -> bool {
    matches!(v, Value::Arr(a) if a.iter().all(|x| matches!(x, Value::Str(_))))
}

/// An item written whole in the made item's form: an object of exactly the name's member and the constants'
/// members, no member twice, each a text (the form the Python half's `pinned_package` reads).
fn is_written_item(x: &Value, name_member: &str, constants: &[(String, Value)]) -> bool {
    let Value::Obj(m) = x else { return false };
    let mut want: Vec<&str> = std::iter::once(name_member).chain(constants.iter().map(|(k, _)| k.as_str())).collect();
    want.sort_unstable();
    let mut got: Vec<&str> = m.iter().map(|(k, _)| k.as_str()).collect();
    got.sort_unstable();
    got == want && m.iter().all(|(_, v)| matches!(v, Value::Str(_)))
}

fn is_objects(v: &Value) -> bool {
    matches!(v, Value::Arr(a) if a.iter().all(|x| matches!(x, Value::Obj(_))))
}

fn items(v: &Value) -> &[Value] {
    match v {
        Value::Arr(a) => a,
        _ => &[],
    }
}

/// V5 (ii): the value's shape is not the one the row's operation takes, reaching into an item only for what the
/// operation itself reads to write the made form.
fn shape_fault(op: &Op, v: &Value) -> bool {
    match op {
        Op::Copy { shape, .. } => !match shape {
            Shape::Text => matches!(v, Value::Str(_)),
            Shape::Boolean => matches!(v, Value::Bool(_)),
            Shape::Texts => is_texts(v),
            Shape::Objects => is_objects(v),
        },
        Op::CopyItems { .. } => !is_objects(v),
        Op::CredentialKey { .. } => !matches!(v, Value::Str(_) | Value::Null),
        Op::CredentialKeys { .. } | Op::Issuer { .. } => !is_texts(v),
        // a name, or an item of exactly the made item's members (the name's and the constants'), each a text
        Op::NamesToItems { name_member, constants, .. } => !matches!(v, Value::Arr(a) if a.iter().all(|x| match x {
            Value::Str(_) => true,
            Value::Obj(_) => is_written_item(x, name_member, constants),
            _ => false,
        })),
        Op::ConfigObject { .. } => !matches!(v, Value::Str(_)),
        Op::Guards { id_from, name_from, alias_from, .. } => {
            !is_objects(v)
                || items(v).iter().any(|g| {
                    !matches!(g.get(id_from), Some(Value::Str(_)))
                        || !matches!(g.get(name_from), Some(Value::Str(_)))
                        || g.get(alias_from).is_some_and(|a| !matches!(a, Value::Str(_)))
                })
        }
        Op::ConfigProperties { locator_from, value_from, where_from, .. } => {
            !is_objects(v)
                || items(v).iter().any(|it| {
                    !matches!(it.get(locator_from), Some(Value::Str(_)))
                        || !matches!(it.get(value_from), Some(x) if !matches!(x, Value::Arr(_) | Value::Obj(_)))
                        || it.get(where_from).is_some_and(|w| !matches!(w, Value::Str(_)))
                })
        }
        _ => false,
    }
}

/// A handed member's place is present: a top-level member; an item's member where at least one item holds it.
fn present(decl: &Value, handed: &str) -> bool {
    match place_of(handed) {
        (top, None) => decl.get(top).is_some(),
        (top, Some(member)) => decl.get(top).is_some_and(|v| items(v).iter().any(|it| it.get(member).is_some())),
    }
}

/// Set a member of an object's entries (replacing one of that name), or append to the list at it.
fn set(into: &mut Vec<(String, Value)>, name: &str, v: Value) {
    match into.iter_mut().find(|(k, _)| k == name) {
        Some(slot) => slot.1 = v,
        None => into.push((name.to_string(), v)),
    }
}

fn append(into: &mut Vec<(String, Value)>, name: &str, v: Value) {
    match into.iter_mut().find(|(k, _)| k == name) {
        Some((_, Value::Arr(a))) => a.push(v),
        _ => set(into, name, Value::Arr(vec![v])),
    }
}

/// V8: the default list of roots from the snapshot's listed paths, with the counts the pattern and the cap left out.
fn default_roots(p: &Roots, entries: &[Listed]) -> (Vec<String>, u64, u64) {
    let mut names: Vec<&str> = Vec::new();
    for path in entries.iter().filter_map(|e| e.path.as_deref()) {
        if !path.ends_with(p.ending.as_str()) || path.split('/').any(|part| part == p.leave_out_part) {
            continue;
        }
        let first = path.split('/').next().unwrap_or(path);
        if !names.contains(&first) {
            names.push(first);
        }
    }
    let mut admitted: Vec<String> =
        names.iter().filter(|n| crate::declaration::admits(p.pattern, n)).map(|n| n.to_string()).collect();
    let by_pattern = (names.len() - admitted.len()) as u64;
    admitted.sort();
    let by_cap = admitted.len().saturating_sub(p.cap) as u64;
    admitted.truncate(p.cap);
    (admitted, by_pattern, by_cap)
}

fn note_of(n: &RowNote, counts: Option<(u64, u64)>) -> Note {
    let counts = if n.counts { counts } else { None };
    Note {
        member: n.member.clone(),
        note: n.word,
        other_name: n.other_name.clone(),
        left_out_by_pattern: counts.map(|c| c.0),
        left_out_by_cap: counts.map(|c| c.1),
    }
}

/// The arm: the made form's bytes, its notes and its default entries; or its one line.
fn table_arm(
    word: &str,
    stack: Stack,
    declaration: &[u8],
    table: Option<&[u8]>,
    entries: Option<&[Listed]>,
) -> Result<(Vec<u8>, Vec<Note>, Vec<DefaultEntry>), Ended> {
    let refused = |name: &str| {
        Ended::Refused(format!("{word}: refused: declaration_member_not_in_table: {}", crate::declaration::cut(name).0))
    };
    // V1: a table handed, and held to its form before any row is walked
    let Some(table) = table else {
        return Err(Ended::Refused(format!("{word}: refused: declaration_table_not_handed: {}", stack.word())));
    };
    let rows = held_table(stack, table).ok_or_else(|| Ended::Stop(format!("{word}: fault: declaration_table_form")))?;
    // the arm's own parse, by the refusing parse the step's hold used
    let decl =
        json::parse_unique(declaration).map_err(|_| Ended::Stop(format!("{word}: fault: declaration_arm_parse")))?;
    // V4: the handed form's test
    let not_profile = || Ended::Refused(format!("{word}: declaration: not a declaration of the profile handed"));
    let Value::Obj(members) = &decl else { return Err(not_profile()) };
    for row in &rows {
        if let Op::Constant { equals, .. } = &row.op {
            for (name, value) in equals {
                if decl.get(name).map(json::canonical) != Some(json::canonical(value)) {
                    return Err(not_profile());
                }
            }
        }
    }
    // V5: one walk of the handed members, in their handed order
    let row_of = |name: &str| rows.iter().find(|r| r.handed.iter().any(|h| h == name && !h.contains('[')));
    for (name, value) in members {
        let Some(row) = row_of(name) else { return Err(refused(name)) };
        if matches!(row.op, Op::Refused) || shape_fault(&row.op, value) {
            return Err(refused(name));
        }
        // (iii) the arm's own strictness: a guard's word outside the row's table
        if let Op::Guards { requires, .. } = &row.op
            && items(value).iter().any(|g| {
                !g.get(HANDED_GUARD_REQUIRES)
                    .and_then(Value::as_str)
                    .is_some_and(|w| requires.iter().any(|(k, _)| k == w))
            })
        {
            return Err(refused(name));
        }
    }
    // V6: a required member absent, the first such row in the table's order
    for row in &rows {
        if let Absent::Refused = row.absent
            && let Some(h) = row.handed.iter().find(|h| !present(&decl, h))
        {
            return Err(refused(h));
        }
    }
    // V7: the snapshot's entries, where a default list is to be taken
    let needs_entries =
        rows.iter().any(|r| matches!(r.absent, Absent::DefaultRoots(_)) && !r.handed.iter().all(|h| present(&decl, h)));
    if needs_entries && entries.is_none() {
        return Err(Ended::Stop(format!("{word}: fault: declaration_entries_not_handed")));
    }
    let listed = entries.unwrap_or(&[]);
    // the walk of the rows
    let mut made: Vec<(String, Value)> = Vec::new();
    let mut credential: Vec<(String, Value)> = Vec::new();
    let mut credential_at: Option<&str> = None;
    let mut notes = Vec::new();
    let mut defaults = Vec::new();
    for row in &rows {
        let is_present = row.handed.iter().all(|h| present(&decl, h));
        let value = row.handed.first().and_then(|h| decl.get(h));
        let mut counts = None;
        if is_present {
            match (&row.op, value) {
                (Op::Constant { made: m, value: v, .. }, _) => set(&mut made, m, v.clone()),
                (Op::Copy { made: m, .. }, Some(v)) => set(&mut made, m, v.clone()),
                (Op::CopyItems { made: m, item_members }, Some(v)) => {
                    let list = items(v)
                        .iter()
                        .map(|it| {
                            Value::Obj(
                                item_members.iter().filter_map(|k| it.get(k).map(|x| (k.clone(), x.clone()))).collect(),
                            )
                        })
                        .collect();
                    set(&mut made, m, Value::Arr(list));
                }
                (Op::Credential { made: m, constants, keys_from }, _) => {
                    let mut keys: Vec<Value> = Vec::new();
                    for k in keys_from {
                        let found: Vec<&str> = match decl.get(k) {
                            Some(Value::Str(s)) => vec![s.as_str()],
                            Some(Value::Arr(a)) => a.iter().filter_map(Value::as_str).collect(),
                            _ => Vec::new(),
                        };
                        for s in found {
                            if !keys.iter().any(|x| x.as_str() == Some(s)) {
                                keys.push(Value::Str(s.to_string()));
                            }
                        }
                    }
                    for (k, v) in constants {
                        set(&mut credential, k, v.clone());
                    }
                    set(&mut credential, CREDENTIAL_KEYS, Value::Arr(keys));
                    credential_at = Some(m);
                }
                (Op::CredentialKey { made: m } | Op::CredentialKeys { made: m }, Some(v)) => {
                    set(&mut credential, m, v.clone())
                }
                (Op::Issuer { made: m, also_made }, Some(v)) => {
                    set(&mut credential, m, v.clone());
                    set(&mut made, also_made, v.clone());
                }
                (Op::Guards { made: m, id_from, name_from, form, as_written, requires, alias_from }, Some(v)) => {
                    let mut list = Vec::new();
                    for g in items(v) {
                        let mut o = vec![
                            (GUARD_ID.to_string(), g.get(id_from).cloned().unwrap_or(Value::Null)),
                            (GUARD_NAME.to_string(), g.get(name_from).cloned().unwrap_or(Value::Null)),
                            (GUARD_FORM.to_string(), Value::Str(form.clone())),
                        ];
                        for k in as_written {
                            if let Some(x) = g.get(k) {
                                o.push((k.clone(), x.clone()));
                            }
                        }
                        let w = g.get(HANDED_GUARD_REQUIRES).and_then(Value::as_str).unwrap_or_default();
                        let to = requires.iter().find(|(k, _)| k == w).map(|(_, t)| t.clone()).unwrap_or_default();
                        o.push((GUARD_REQUIRES.to_string(), Value::Str(to)));
                        if let Some(a) = g.get(alias_from) {
                            o.push((GUARD_ALIASES.to_string(), Value::Arr(vec![a.clone()])));
                        }
                        list.push(Value::Obj(o));
                    }
                    set(&mut made, m, Value::Arr(list));
                }
                (Op::NamesToItems { made: m, name_member, constants }, Some(v)) => {
                    // a name made an item with the constants; an item written whole carried as written
                    let list = items(v)
                        .iter()
                        .map(|x| match x {
                            Value::Obj(_) => x.clone(),
                            _ => {
                                let mut o = vec![(name_member.clone(), x.clone())];
                                o.extend(constants.iter().cloned());
                                Value::Obj(o)
                            }
                        })
                        .collect();
                    set(&mut made, m, Value::Arr(list));
                }
                (Op::ConfigObject { made: m, kind, locator }, Some(v)) => append(
                    &mut made,
                    m,
                    Value::Obj(vec![
                        (CONFIG_KIND.to_string(), Value::Str(kind.clone())),
                        (CONFIG_LOCATOR.to_string(), Value::Str(locator.clone())),
                        (CONFIG_ASSERTION.to_string(), v.clone()),
                    ]),
                ),
                (Op::ConfigProperties { made: m, kind, locator_from, value_from, where_from, where_join }, Some(v)) => {
                    for it in items(v) {
                        // the order-keeping writer's text for the value, then the join and the place where written
                        let written = json::ordered(it.get(value_from).unwrap_or(&Value::Null));
                        let mut assertion = String::from_utf8(written).unwrap_or_default();
                        if let Some(w) = it.get(where_from).and_then(Value::as_str) {
                            assertion.push_str(where_join);
                            assertion.push_str(w);
                        }
                        append(
                            &mut made,
                            m,
                            Value::Obj(vec![
                                (CONFIG_KIND.to_string(), Value::Str(kind.clone())),
                                (CONFIG_LOCATOR.to_string(), it.get(locator_from).cloned().unwrap_or(Value::Null)),
                                (CONFIG_ASSERTION.to_string(), Value::Str(assertion)),
                            ]),
                        );
                    }
                }
                _ => {}
            }
        } else {
            // the made place an absent member's word writes at: the credential's for the credential's rows
            let (into, at) = match &row.op {
                Op::CredentialKey { made: m } | Op::CredentialKeys { made: m } | Op::Issuer { made: m, .. } => {
                    (&mut credential, Some(m))
                }
                Op::Constant { made: m, .. }
                | Op::Copy { made: m, .. }
                | Op::CopyItems { made: m, .. }
                | Op::Credential { made: m, .. }
                | Op::Guards { made: m, .. }
                | Op::NamesToItems { made: m, .. }
                | Op::ConfigObject { made: m, .. }
                | Op::ConfigProperties { made: m, .. } => (&mut made, Some(m)),
                _ => (&mut made, None),
            };
            match (&row.absent, at) {
                (Absent::Default(v), Some(m)) => set(into, m, v.clone()),
                (Absent::Null, Some(m)) => set(into, m, Value::Null),
                (Absent::DefaultRoots(p), Some(m)) => {
                    let (roots, by_pattern, by_cap) = default_roots(p, listed);
                    let member = row.handed.first().cloned().unwrap_or_default();
                    for (i, r) in roots.iter().enumerate() {
                        defaults.push(DefaultEntry { member: member.clone(), place: i as u64, entry: r.clone() });
                    }
                    set(into, m, Value::Arr(roots.into_iter().map(Value::Str).collect()));
                    counts = Some((by_pattern, by_cap));
                }
                _ => {}
            }
        }
        // V9: which notes are written
        match (is_present, &row.note, &row.absent_note) {
            (true, Some(n), _) => notes.push(note_of(n, None)),
            (false, _, Some(n)) => notes.push(note_of(n, counts)),
            _ => {}
        }
    }
    if let Some(at) = credential_at {
        set(&mut made, at, Value::Arr(vec![Value::Obj(credential)]));
    }
    let mut form = json::canonical(&Value::Obj(made));
    form.push(b'\n');
    Ok((form, notes, defaults))
}
