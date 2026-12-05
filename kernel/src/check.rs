//! The `check` word: `assure-kernel check --profile WORD --snapshot S --declaration D --out C [--pinned DIR]
//! [--say-pinned] [--footings P] [--side-file F] [--access-file F] [--postgresql-conf F] [--postgresql-auto-conf F]
//! [--command-line F] [--clients-file F] [--record F]`,
//! `assure-kernel check --profile http-observed|pg-observed|mysql-declared --out C [--pinned DIR] [--say-pinned]
//! [--footings P]` with
//! the line's own flags (THE LINES OF THE FACTS WORD's FLAG LOOP, below),
//! `assure-kernel check --only declaration --profile WORD --declaration D --out C [--pinned DIR] [--say-pinned]`,
//! and
//! `assure-kernel check --closed-lists --out FILE`. One word for a check. FIRST the bundle's files are read under
//! their bounds and the pinned folder is read and held. Then, where the pinned folder's manifest names declaration
//! rows, the declaration is held to them by the function the word `declaration-check` uses, so that a fault of the
//! declaration's text that the checker refuses ends as the declaration's refusal, an integer of more than 4300 digits
//! among them. Only then is the declaration held by the facts word's own function: the reader that
//! refuses a repeated key, then the profile's schema word (on the Python line the identity declaration's, and `stack`
//! the profile's word); where that function refuses, the word ends with the facts
//! word's own line. Then `facts`, `eval` and `claims` run in one process, in that
//! order, each by the functions its own word calls and each handed the bytes its own word would read from its flags.
//! Every file of ours but one comes from ONE pinned folder: --pinned where given, else the folder `pinned` beside the
//! running binary (std::env::current_exe, links resolved). The one is the footings where --footings P is given: P is
//! read from its own path, is held to no sha256, and is taken in place of the footings the manifest names.
//! --profile is
//! required and names one of the facts word's profiles, asked of that word's code, which the manifest's `profile`
//! must be. The line a word takes is the facts word's closed list in code, never the manifest's: `pg-declared` the
//! declared PostgreSQL line, each built Python profile's word (`python/fastapi`, `python/django`, `python/flask`,
//! `python/stdlib-http`) the Python
//! line; the facts stage runs that line, handed the line's
//! own members from the pinned folder and the caller's files, held to the facts word's bounds for the line by its code
//! (BOUNDS on the first line, PY_BOUNDS on the Python line): the snapshot, the declaration and each file of a flag by
//! length before any is read and again by their bytes once read. A profile's word whose unit is not built
//! ends the word with the facts word's own stop line, whole, before any file is
//! read. A flag of a file of the caller's that the
//! line does not take is a usage stop before any file is read: on the Python line a flag of the declared line's
//! bundle, on the declared line --record.
//! THE PINNED FOLDER's MANIFEST.json is read in the laid manifest's second form alone (tools/profile_folder.py
//! writes it): schema `assure-core.check.pinned/v2` and exactly the nineteen keys schema, profile, groups, joined,
//! vocabulary, rules, table, answer_table, words, roster, pins, declaration_rows, declaration_listing,
//! interpreter_release, tables, takes_record, caps, footings and served; a manifest of any other set of keys, of the
//! first form's twelve or of its schema word, is `manifest_malformed`. Each member is held to its shape only: groups
//! a list of one or more names of a-z, 0-9 and the hyphen, none twice; joined, takes_record and served true or false;
//! each file `{file, sha256}` (one path part, 64 lower-case hex digits), and words, roster, pins, the two declaration
//! members and footings each that or null; interpreter_release null or three parts of the digits 0-9 joined by full
//! stops; tables a list of `{name, file, sha256}`, the name 1 to 128 of the ASCII letters, digits, `.`, `_` and `-`
//! and neither `.` nor `..`, and the file that name; caps a list of `{file, sha256}`; groups and joined are read no
//! further. Every entry of the folder is a regular file, and every file but the manifest is named by it exactly once:
//! the vocabulary, the rules, the cut, the claims table, the words, the roster, the pins, the declaration rows and
//! listing, each table, each caps file and the footings, in that order; each is read whole and held to its sha256
//! before anything is handed on, and a file whose bytes differ is `pinned_file_differs` with that file named. Then
//! the manifest's profile is the word's (`profile_not_the_pinned`); then a manifest that names a member of the other
//! line's own is refused, before any stage runs and with nothing written, as `pinned_member_not_taken` with the first
//! such member named by its key: on the declared PostgreSQL line, which takes no release, record or caps file,
//! in the order interpreter_release, takes_record (true), caps; on the Python line, which takes no roster or
//! pins, in the order roster, pins. The lists document's member `lines` gives, for each line's word, the flags of the
//! caller's files it takes beyond the pair and the manifest's members it alone takes.
//! THE TWO CASES OF A LAID KINDS FILE, against the manifest's joined (the lists document's member `joined_cases`):
//! where joined is false, the two laid kinds files, KINDS.maker.json and KINDS.answers.json, and the laid rule file
//! RULES.json are one group's own bytes (`own_bytes_of_one_group`); where it is true, they are made by the folder tool
//! from two or more groups (`made_from_two_or_more_groups`). This word holds joined for its form only and does not
//! test which case a folder is. The kernel's load of a kinds file (kernel/src/eval/kinds.rs) reads the form of a laid
//! kinds file's name and lean, each held to its pattern, and, once the file is read, words its own refusals of it
//! with the name. A made kinds file's lean, the fixed text `Laid`, names no inductive, and it must be present: lean
//! is a key the load requires of every file of the form its schema word names, and a made kinds file without it is
//! refused whole at the load, for the absent key (kernel/src/eval/kinds.rs). No word of the kernel takes a Lean
//! name, a list or a
//! member of an answer from the name or the lean of a laid kinds file.
//! THE DECLARED PostgreSQL LINE is handed the facts word's whole bundle: the roster from the pinned folder
//! (`roster_absent` where the manifest's roster is null); the pins from the pinned folder, not handed where the
//! manifest's pins is null, held to the facts word's bound for `pins`; and the six files that are not required, each
//! handed only where its flag is given: --side-file, --access-file, --postgresql-conf, --postgresql-auto-conf,
//! --command-line (the server's command line) and --clients-file, each the facts word's flag of the same name, each
//! held by its length and again by its bytes to the facts word's bound for its word (kernel/src/trunk/facts.rs,
//! BOUNDS). It decides nothing: every refusal of a stage is that stage's own line, whole; its own stops are
//! `check: usage: ...`, `check: WORD: unreadable`, `check: out: cannot be written` and `check: refused: CODE[: TAIL]`.
//! It writes C and, beside it, facts.json, names.json and answer.json, the evaluating word's document with one member
//! more, `declaration_sha256`, the sha256 of the declaration's bytes as handed, taken before any parse. The claims word
//! binds a reading grades document to it. Where the manifest names a listing the command also writes
//! declaration-listing.json. It writes each file through a name with `.tmp` after it and renames the claims document last.
//! On a stop none of them and no `.tmp` file is left. Where the checker refuses the declaration, no stage runs: one refusal document,
//! held to its bound, is written at C, nothing beside it, and `run` gives back that ending; main.rs alone turns it
//! into the exit and the line. The steps above and the files written are those of a run without --only.
//! THE PYTHON LINE (`python/fastapi`, `python/django`, `python/flask`, `python/stdlib-http`: one line, handed the
//! word) runs the same steps in the same order (the files read under their bounds;
//! the pinned folder read and held; the declaration held to its rows where the manifest names rows; the facts word's
//! own function for a Python declaration; facts, eval and claims in one process; the same four documents, and the
//! listing where the manifest names one). The facts stage is handed the word, and hands the driver the syntax half's
//! steps and then THE STEPS OF THE PROFILE THE WORD NAMES, by the facts word's one table (`PYTHON_LINES`), and no
//! other profile's. A built word's rule set runs only as far as its makers' lines reach: a rule set one of whose rows
//! has as its input kind, or binds, a kind with no line of the pinned makers' table ends at the facts stage, with
//! that stage's line, before any step runs; a kind a row reads only through a lookup is held by no such check. The
//! line is handed, from the pinned folder alone, the facts word's bundle of the
//! line (kernel/src/trunk/facts.rs, PyBundle): each table the manifest names, under its name, held to its sum and
//! then to the facts word's bound for `pinned-table`, and no other: where the manifest names no table of a name, no
//! table of that name is handed (the map has no entry of it); this word never makes a table and never hands an empty
//! one in a table's place, so what a maker does without its table is the maker's rule. Each caps file the manifest
//! names, held to its sum and then to the bound for `caps`, in the manifest's order. The record of pinned packages:
//! where takes_record is true, the bytes of --record F, the facts word's flag of that name and its bound for `record`,
//! handed unparsed, or not handed where --record is not given; where takes_record is false and --record is given, a
//! usage stop once the pinned folder is held and before any stage runs. The manifest's interpreter_release, the
//! text's bytes, or not handed where it is null, which the facts stage moves into the Python half's input as
//! `pinned_interpreter_release`; this word holds it to no fact and to no member of the declaration, and NO STEP READS
//! IT (the lists document's member `unread_input_members`). The rule set is the manifest's, handed as the facts word
//! is handed --rules. The declaration is the file of --declaration and no other; this word makes no read of the
//! snapshot's entry at the path declaration.json. THE PYTHON LINE's DECLARATION is held at the first line's place,
//! after the rows step, by the facts word's own functions as its Python line runs them, each handed the word handed:
//! the entry's declaration step (kernel/src/trunk/declared_form.rs, `step`, handed the word's stack), whose refusal
//! or stop is the facts word's own line (it takes one
//! leading byte order mark off, and refuses bytes that are not one JSON object, `facts: declaration: refused:
//! not_one_object`), then the made form held to the word handed (its `stack` that word). The step is handed the
//! manifest's listing where it
//! names one, and its listing document is the declaration-listing.json written beside C (made over the bytes after
//! the mark); it is handed no rows, for the rows step has just held the declaration to the manifest's rows by the
//! one checker the step itself calls, so the rows are held once. That checker takes one leading mark off for its own
//! read, so with one mark or none it reads the bytes the step would hand it; where two marks stand it reads past the
//! first alone and the refusal is the rows step's document, where the facts word run by hand with the rows reads
//! past both and ends on the step's line. The load is handed the made form, the makers the bytes after the mark and
//! the step's notes, and the names record carries the made form's sum and the sums of the pinned rows and listing
//! files, null where the manifest names none. On either line each vocabulary file, the rules, the cut and each words
//! file are read from the pinned folder whole and held to their sums and to NO BOUND of the facts word's: for such a
//! file over the facts word's figure the facts word run by hand stops and this word does not.
//! `--only declaration` decides the declaration's form alone: it takes --profile, --declaration and --out, and
//! --pinned as the word takes it; --snapshot, --footings, --record or a flag of the bundle's other files given with it
//! is a usage stop, and `--only` with any other value is one. It runs the word's own steps on the declaration, each by the
//! function `run` calls for it and in `run`'s order, the steps that read another file left out: the profile's word;
//! the name of C; the declaration's length held to its bound, the declaration read and its bytes held to the bound;
//! the pinned folder read and held, and its profile the word's; it does not ask that the manifest names a roster or
//! footings. Then, where the manifest names declaration rows and the checker refuses the declaration, the refusal
//! document is written at C, nothing beside it, and the word ends `declaration_refused`; then the facts word's own
//! function, whose refusal is its own line. The stop `pinned_member_not_taken` is that step's, as in `run`. Else the
//! ending is `declaration_passed`: exit 0, no line, and nothing written. Under `--say-pinned` its one line says the
//! footings are not used: the mode refuses --footings and hands no step the footings the manifest names; the load still reads the folder's own footings file and holds it by its sum. `--closed-lists` writes the word's closed lists, from its own constants, as one JSON
//! document; kernel/lists/CHECK-LISTS.json is that document as the word writes it. The vocabulary gate does not
//! read that folder. In the document's member `endings` a null `stderr` has two meanings: for `stop`, that the line
//! is the stop's own and no one fixed text; for `declaration_passed`, that nothing is written.
//! Five members of the document are the claims word's, each read from the claims word's own public constant
//! (kernel/src/claims.rs) and said nowhere in this word: `claims_sentence_bound`, the most bytes of a sentence of a
//! claims table (`SENTENCE_MAX_BYTES`); `claims_copied_text_bound`, the most bytes of a text the claims word copies
//! from a fact (`COPIED_TEXT_MAX_BYTES`); `claims_counterexample_cap`, the most deciding facts a disproven claim's
//! counterexample writes (`COUNTEREXAMPLE_MAX_FACTS`); `claims_walk_bound`, the most steps of the walk to them for
//! one claim (`WALK_MAX_STEPS`); and `claims_counterexample_absent`, the three closed words of a disproven claim
//! whose deciding facts cannot be named (`COUNTEREXAMPLE_ABSENT_WORDS`: `no_deciders_written`, `walk_bound`,
//! `no_fact_reached`, in that order). The claims word holds each; this word states them and holds none.
//!
//! THE LINES OF THE FACTS WORD's FLAG LOOP (`http-observed`, `pg-observed`, `mysql-declared`; kernel/src/facts_lines.rs)
//! run in the declared PostgreSQL line's form, each by `loop_line`, and take the caller's files by THE SAME FLAGS the
//! facts word's line takes: on `http-observed` --facts-file, --sidecar and --intake; on `pg-observed` --snapshot,
//! --sidecar (or --side-file, taken as it; the two together are a flag given twice), --timing, --command-line,
//! --declaration, --clients-file, --access-file, --postgresql-conf and --postgresql-auto-conf; each optional and none
//! parsed here; on `mysql-declared` --submission, required, with --filter-word, --filter-sha256, --filter-revision and
//! --filter-submission-sha256, the four together, held to their form by the facts word's own function
//! (`facts_lines::filter_word`), whose reason is this word's usage line. --out is required and --snapshot and
//! --declaration are not. A flag of a file of the caller's that the line does not take (--record and a flag of
//! another line's among them) is a usage stop that names it, before any file is read; so on the declared PostgreSQL
//! line and the Python line is a flag of these lines'. Each file is held to the facts line's bound by its length,
//! in the line's table's order, before any is read, and again by its bytes, read with the bound (at most one byte past
//! it is taken); the refusal is the facts word's own line. Then the pinned folder is read and held as on the other
//! lines, its profile the word's; a manifest that names a member the line does not take stops
//! `pinned_member_not_taken` with the first named, in the manifest's order: no line of the loop takes the pins, a
//! release, the record (takes_record true), a caps file or a declaration's rows or listing, and of the
//! roster and tables only `pg-observed` takes them, as the facts word's line takes `--roster` with `--roster-sha256`: the
//! manifest's roster, held to its sum with the folder and then to the facts word's bound for `roster`, is handed to
//! the line's makers, which read the rosters from those bytes alone, and a manifest whose roster is null stops
//! `roster_absent`, before the footings and nothing written, as on the declared line. Then the footings, as on the
//! other lines; then the line's input,
//! built by the facts word's own functions, whose two refusals before any step are this word's stops, nothing
//! written: `nested_past_bound` with the file's name as the reader names it, for a file of the observed HTTP bundle
//! nested past the reader's bound, and `filter_submission_mismatch` for a filter's word whose submission sum is not the
//! sha256 of the --submission bytes. Then the facts stage, the facts word's `run_line` handed the line's steps, the
//! manifest's vocabulary (each file's `open` handed as open_to_served), its rules, its table and its words; then eval
//! and claims as on the other lines; and the four documents written as on the declared line, no listing among them.
//! `--only declaration` is a usage stop on these lines: no declaration of a profile is held there. The lists
//! document's member `lines` gives each line's flags of the caller's files, every one, and its members.
//!
//! THE COLLECTED LINE (kernel/src/collected.rs; `collected_line`) is taken where --profile names a word of the laid
//! form that is none of the facts word's closed list and --facts-file is given: a laid profile whose every maker is
//! collected, its facts made outside the kernel and handed as one facts document. It takes --facts-file, --out,
//! --pinned, --footings, --say-pinned, --premise-floor and --looked; the facts file is held to the observed HTTP line's
//! bound for it, the pinned folder read and held as on every line, the cut held to the collected form and the facts
//! to its kinds, and eval and claims run by `finish` as on the loop's lines; names.json records each collected kind's
//! collector by name and sha256, and the facts document's sum. The facts word's closed list and every line above are
//! unchanged by it: a word of the list never reaches this line, and a word outside it with no --facts-file stops as
//! before. Owed: the lists document (`--closed-lists`) does not yet name this line.
//!
//! A LIMIT OF A LOAD THAT IS NOT SERVED. The word passes the pinned manifest's `served` to the evaluating word as it
//! is (to `crate::eval::document::run`, and as each words file's `open_to_served`); a load that is not served takes a
//! words file of the bare form (kernel/src/eval/mod.rs `load` refuses that form for a served load alone), and under a
//! words file of the bare form a row over answers is held to no fold table (kernel/src/eval/admit.rs's fold rule is
//! asked only of a words file that carries an order); so the rule that keeps a part at the no-case word from deciding
//! a fold of another word is asked of every load whose words file carries an order (every served load, and a load
//! that is not served unless its words file is of the bare form); under a words file of the bare form a disproven
//! claim's walk may pass every decider at the no-case word and reach no fact (the claims word's `no_fact_reached`).
//!
//! On either line, where the facts stage's driver stopped a handed list, `run` gives back, beside the answer ending, the driver's
//! record of each stopped list, in the order handed, and main.rs writes, after every file is written and renamed and
//! only where the word ends 0, one line on standard error for each: `check: a list stopped on a fault of ours: list N,
//! step NAME, WAY`, N the list's place counted from 0 in decimal, NAME the step's name as its step list gives it (a
//! lower-case letter, then lower-case letters, digits and the underscore, 64 characters at most; the driver refuses a
//! handing with any other before any step runs), WAY one of the five words of the lists document's member
//! `stopped_list`. The exit stays 0 and every file is the same bytes; with no list stopped nothing is written. On any
//! other ending only that ending's own line is written, so the first line of standard error at a stop stays the
//! stop's line. The line is written; who reads it is not this word's. The line is for an operator, and where any
//! surface shows it to a customer it is wording for the owner's line first. The line says which step and which way;
//! it does not say why. A stop is a fault of ours by the driver's rule; where a stop is in truth a file the caller did
//! not hand, the entry that owns that handing is to refuse it before any step runs, in a unit of its own. The claims a
//! stopped list turns read not established with the reason gap and the construct `trunk.maker_stopped` among their
//! causes, as before the line; what a customer is shown for that cause is not this word's. Owed: a run that ends other
//! than 0 after a list stopped says nothing of the stopped list; the lines after the stop's own line are built when
//! the product's starter is said to read the first line alone and keep the rest.

use std::ffi::OsString;
use std::path::{Path, PathBuf};

use crate::eval::kinds::Entry;
use crate::json::{self, Value};
use crate::k1::Fail;
use crate::trunk::driver::{self, Stopped};
use crate::trunk::facts::{self as facts_word, Profile};
use crate::facts_lines::{self, FileFlag};
use crate::collected;
use crate::trunk::step::Optional;

const CMD: &str = "check";
const SYNOPSIS: &str = "(assure-kernel check --profile WORD --snapshot S --declaration D --out C [--pinned DIR] [--say-pinned] [--footings P] [--side-file F] [--access-file F] [--postgresql-conf F] [--postgresql-auto-conf F] [--command-line F] [--clients-file F] [--record F]; assure-kernel check --profile http-observed --out C [--pinned DIR] [--say-pinned] [--footings P] [--facts-file F] [--sidecar F] [--intake F] [--declaration F]; assure-kernel check --profile pg-observed --out C [--pinned DIR] [--say-pinned] [--footings P] [--snapshot F] [--sidecar F] [--timing F] [--command-line F] [--declaration F] [--clients-file F] [--access-file F] [--postgresql-conf F] [--postgresql-auto-conf F]; assure-kernel check --profile mysql-declared --out C [--pinned DIR] [--say-pinned] [--footings P] --submission F [--declaration F] --filter-word finds|passes|unread --filter-sha256 H --filter-revision N --filter-submission-sha256 H; assure-kernel check --only declaration --profile WORD --declaration D --out C [--pinned DIR] [--say-pinned]; assure-kernel check --closed-lists --out FILE)";
const MANIFEST: &str = "MANIFEST.json";
const MANIFEST_SCHEMA: &str = "assure-core.check.pinned/v2";
const REFUSAL_SCHEMA: &str = "assure-core.check.declaration-refusal/v1";
const LISTS_SCHEMA: &str = "assure-core.check.closed-lists/v11";
/// The values `--only` takes, a closed list.
const ONLY: [&str; 1] = ["declaration"];
/// The exit of the refusal ending: neither 0 nor a stop's 2.
const REFUSAL_EXIT: u8 = 3;
const ENDED: &str = "check: ended: declaration_refused";
/// The exit of a stop, as main.rs gives every stop of every word.
const STOP_EXIT: u8 = 2;
/// The bound of the refusal document as written, its last line feed counted.
pub const REFUSAL_DOCUMENT_BOUND: usize = 1_048_576;
/// The manifest's keys, in this order: the laid manifest's second form, the one form this word reads.
const MANIFEST_KEYS: [&str; 19] = [
    "schema",
    "profile",
    "groups",
    "joined",
    "vocabulary",
    "rules",
    "table",
    "answer_table",
    "words",
    "roster",
    "pins",
    "declaration_rows",
    "declaration_listing",
    "interpreter_release",
    "tables",
    "takes_record",
    "caps",
    "footings",
    "served",
];
/// The two cases of a laid kinds file against the manifest's `joined`, a closed list, each its value of `joined` and
/// its word: false, the two laid kinds files and the laid rule file are one group's own bytes; true, they are made by
/// the folder tool from two or more groups. The lists document's `joined_cases` is written from it; this word holds
/// `joined` for its form only and does not test which case a folder is.
const JOINED_CASES: [(bool, &str); 2] = [(false, "own_bytes_of_one_group"), (true, "made_from_two_or_more_groups")];
/// The bound of a table's name, in characters: the facts word's for the name a table is handed by.
const TABLE_NAME_BOUND: usize = 128;
/// The members of a refusal in the refusal document: the checker's seven and `pointer_cut`.
const REFUSAL_MEMBERS: [&str; 8] =
    ["actual_type", "expected", "keyword", "member", "member_cut", "pointer", "pointer_cut", "rank"];
/// The kinds of text a stop's tail is, a closed list, in this order: a name the tree or a pinned folder gives, never
/// the caller's text; an id of the profile's; text of the caller's.
#[derive(Clone, Copy)]
enum Tail {
    NameOfOurs,
    IdOfTheProfile,
    TextOfTheCaller,
}
const TAILS: [Tail; 3] = [Tail::NameOfOurs, Tail::IdOfTheProfile, Tail::TextOfTheCaller];
impl Tail {
    const fn word(self) -> &'static str {
        match self {
            Tail::NameOfOurs => "name_of_ours",
            Tail::IdOfTheProfile => "id_of_the_profile",
            Tail::TextOfTheCaller => "text_of_the_caller",
        }
    }
}
/// A stop written `check: refused: CODE`, never with a tail: `refused` alone takes it.
#[derive(Clone, Copy)]
struct Bare(&'static str);
/// A stop written `check: refused: CODE: TAIL`, the tail of its one kind: `refused_at` alone takes it.
#[derive(Clone, Copy)]
struct Tailed(&'static str, Tail);
impl Bare {
    const fn row(self) -> (&'static str, Option<Tail>) {
        (self.0, None)
    }
}
impl Tailed {
    const fn row(self) -> (&'static str, Option<Tail>) {
        (self.0, Some(self.1))
    }
}
/// The codes of `check: refused: CODE[: TAIL]`, a closed list, each with the kind of its tail or none.
const PINNED_ABSENT: Bare = Bare("pinned_absent");
const PINNED_ENTRY_NOT_A_FILE: Tailed = Tailed("pinned_entry_not_a_file", Tail::NameOfOurs);
const MANIFEST_MALFORMED: Bare = Bare("manifest_malformed");
const PINNED_FILE_DIFFERS: Tailed = Tailed("pinned_file_differs", Tail::NameOfOurs);
const FOOTINGS_ABSENT: Bare = Bare("footings_absent");
const PROFILE_NOT_THE_PINNED: Bare = Bare("profile_not_the_pinned");
const ROSTER_ABSENT: Bare = Bare("roster_absent");
const REFUSAL_PAST_BOUND: Bare = Bare("refusal_past_bound");
const PINNED_MEMBER_NOT_TAKEN: Tailed = Tailed("pinned_member_not_taken", Tail::NameOfOurs);
/// The observed HTTP line's stop for a file of its bundle nested past the reader's bound, the tail the file's name as
/// the reader names it (`raw/HTTP-FACTS.json` or `raw/COLLECTION-SIDECAR.json`), before any stage runs.
const NESTED_PAST_BOUND: Tailed = Tailed("nested_past_bound", Tail::NameOfOurs);
/// The declared MySQL line's stop for a filter's word whose submission sum is not the sha256 of the --submission
/// bytes, before any stage runs.
const FILTER_SUBMISSION_MISMATCH: Bare = Bare("filter_submission_mismatch");
/// The stops' one table: the lists document's `stops` are written from it, and each line from the same constant.
const STOPS: [(&str, Option<Tail>); 11] = [
    PINNED_ABSENT.row(),
    PINNED_ENTRY_NOT_A_FILE.row(),
    MANIFEST_MALFORMED.row(),
    PINNED_FILE_DIFFERS.row(),
    FOOTINGS_ABSENT.row(),
    PROFILE_NOT_THE_PINNED.row(),
    ROSTER_ABSENT.row(),
    REFUSAL_PAST_BOUND.row(),
    PINNED_MEMBER_NOT_TAKEN.row(),
    NESTED_PAST_BOUND.row(),
    FILTER_SUBMISSION_MISMATCH.row(),
];
/// The bundle's six files that are not required: this word's flag, the facts word's flag of the same name, and the
/// place of its bound in the facts word's BOUNDS. The lists document's `bundle_flags` is written from it.
const BUNDLE_FLAGS: [(&str, usize); 6] = [
    ("--side-file", 3),
    ("--access-file", 4),
    ("--postgresql-conf", 5),
    ("--postgresql-auto-conf", 6),
    ("--command-line", 7),
    ("--clients-file", 8),
];
/// THE ROSTER's BOUND, taken by its word: the place in the facts word's BOUNDS of the row whose word is `roster`,
/// found when the crate is built, so that a row moved, added or taken away in that list cannot hand the roster another
/// file's bound unseen; a BOUNDS with no row of that word, or with two, does not build.
const ROSTER_AT: usize = bound_at("roster");

/// The place of the one row of BOUNDS whose word is `word`, compared byte for byte, found when the crate is built; no
/// such row, or two, stops the build.
const fn bound_at(word: &str) -> usize {
    let w = word.as_bytes();
    let mut found: Option<usize> = None;
    let mut i = 0;
    while i < facts_word::BOUNDS.len() {
        let r = facts_word::BOUNDS[i].0.as_bytes();
        let mut same = r.len() == w.len();
        let mut j = 0;
        while same && j < w.len() {
            same = r[j] == w[j];
            j += 1;
        }
        if same {
            assert!(found.is_none(), "a word of the facts word's BOUNDS stands twice");
            found = Some(i);
        }
        i += 1;
    }
    match found {
        Some(at) => at,
        None => panic!("no row of the facts word's BOUNDS has the word asked"),
    }
}
/// The place of the pins' bound in the facts word's BOUNDS: the pins are the pinned folder's, never a flag's.
const PINS_AT: usize = 9;
/// The one flag of a file of the caller's that the Python line takes beyond the pair: the record of pinned packages,
/// the facts word's flag of the same name, held to the facts word's bound for `record` (PY_BOUNDS).
const RECORD_FLAG: &str = "--record";
/// The Python line's flags beyond the pair, a closed list; the lists document's `lines` is written from it.
const PYTHON_FLAGS: [&str; 1] = [RECORD_FLAG];
/// The manifest's members the declared PostgreSQL line takes, in the manifest's order: a manifest of a profile
/// of another line that names a member it does not take stops `pinned_member_not_taken` with the first such member named.
const DECLARED_TAKES: [&str; 3] = ["roster", "pins", "tables"];
/// The manifest's members the Python line alone takes, in the manifest's order, `takes_record` named where it is true:
/// a manifest of a profile of the other line that names one stops `pinned_member_not_taken` with the first named.
const PYTHON_TAKES: [&str; 4] = ["interpreter_release", "tables", "takes_record", "caps"];
/// The manifest's members the observed PostgreSQL line takes: the roster (held to its sum with the folder and handed to
/// the line's makers as the facts word's `--roster` is; `roster_absent` where the manifest's roster is null) and
/// pinned profile tables (`pg-reader-grammar.json`).
const PG_OBSERVED_TAKES: [&str; 2] = ["roster", "tables"];
/// The manifest's members a line may take or not, in the manifest's order: a line refuses each it does not take. The
/// two declaration members are taken by the declared PostgreSQL line and the Python line alone, which hold the
/// declaration to its rows; the three lines of the facts word's flag loop hold no declaration to rows.
const LINE_MEMBERS: [&str; 8] = [
    "roster",
    "pins",
    "declaration_rows",
    "declaration_listing",
    "interpreter_release",
    "tables",
    "takes_record",
    "caps",
];
const DECLARATION_MEMBERS: [&str; 2] = ["declaration_rows", "declaration_listing"];
/// The flags of a file of the caller's that only a line of the facts word's flag loop takes, a closed list: each is
/// the facts word's flag of the same name (kernel/src/facts_lines.rs). The other files those lines take are the
/// word's flags of the same name: --snapshot, --declaration and the bundle's six (BUNDLE_FLAGS).
const LINE_FILE_FLAGS: [&str; 5] = ["--facts-file", "--sidecar", "--intake", "--timing", "--submission"];
/// The observed PostgreSQL line's other name for its side file, as the facts word takes it: `--side-file`, the
/// declared line's flag, is `--sidecar`.
const PG_ALIASES: [(&str, &str); 1] = [("--side-file", "--sidecar")];

/// The Python half's input's members that this word hands and that no step reads, a closed list; the lists
/// document's `unread_input_members` is written from it.
const UNREAD_INPUT_MEMBERS: [&str; 1] = ["pinned_interpreter_release"];

/// The two lines this word hands whole, each for a built profile's word of the facts word's: the declared PostgreSQL
/// line and the Python line, which every built Python word takes. Which line a word takes is the facts word's closed
/// list in code; the manifest does not choose it.
#[derive(Clone, Copy, PartialEq, Eq)]
enum Line {
    Declared,
    Express,
    Python,
    /// The observed HTTP line of the facts word's flag loop.
    Http,
    /// The observed PostgreSQL line of the facts word's flag loop.
    PgObserved,
    /// The declared MySQL line of the facts word's flag loop.
    Mysql,
}

impl Line {
    /// The manifest's members of LINE_MEMBERS this line takes beyond the declaration's two.
    fn takes(self) -> &'static [&'static str] {
        match self {
            Line::Declared => &DECLARED_TAKES,
            Line::Python => &PYTHON_TAKES,
            Line::PgObserved => &PG_OBSERVED_TAKES,
            Line::Http | Line::Mysql | Line::Express => &[],
        }
    }
    /// Whether the line is one of the facts word's flag loop, whose files are each a flag of its own.
    fn of_the_loop(self) -> bool {
        matches!(self, Line::Http | Line::PgObserved | Line::Mysql)
    }
    /// The manifest's members this line does not take, in the manifest's order: on the declared PostgreSQL line the
    /// Python line's, on the Python line the declared line's, and on a line of the facts word's flag loop every
    /// member of LINE_MEMBERS but its own.
    fn not_taken(self) -> Vec<&'static str> {
        LINE_MEMBERS
            .iter()
            .copied()
            .filter(|k| !self.takes().contains(k))
            .filter(|k| self.of_the_loop() || !DECLARATION_MEMBERS.contains(k))
            .collect()
    }
    /// A line of the facts word's flag loop: its files by flag with their bounds, its other names for a flag, and its
    /// flags of a text, each the facts word's own (kernel/src/facts_lines.rs).
    fn loop_files(self) -> (&'static [FileFlag], &'static [(&'static str, &'static str)], &'static [&'static str]) {
        match self {
            Line::Http => (&facts_lines::HTTP_FILES, &[], &[]),
            Line::PgObserved => (&facts_lines::PG_FILES, &PG_ALIASES, &[]),
            Line::Mysql => (&facts_lines::MYSQL_FILES, &[], &facts_lines::FILTER_FLAGS),
            Line::Declared | Line::Python | Line::Express => (&[], &[], &[]),
        }
    }
    /// The flags of the caller's that a line of the facts word's flag loop takes, in its table's order, each other
    /// name after the flag it names, then its flags of a text: the lists document's `lines` writes them.
    fn loop_flags(self) -> Vec<&'static str> {
        let (files, aliases, texts) = self.loop_files();
        let mut out = Vec::new();
        for (f, _, _) in files {
            out.push(*f);
            out.extend(aliases.iter().filter(|(_, to)| to == f).map(|(a, _)| *a));
        }
        out.extend(texts.iter().copied());
        out
    }
    /// The bound of a file of this line, by its word: the facts word's BOUNDS for the declared line and its PY_BOUNDS
    /// for the Python line, each by the facts word's code.
    fn bound(self, word: &str) -> (&'static str, u64) {
        let table: &[(&'static str, u64)] = match self {
            Line::Declared => &facts_word::BOUNDS,
            Line::Python | Line::Express => &facts_word::PY_BOUNDS,
            Line::Http | Line::PgObserved | Line::Mysql => &[],
        };
        table.iter().copied().find(|(w, _)| *w == word).unwrap_or(("", 0))
    }
}

/// Which ending `run` reached; a stop is its `Fail`.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Ending {
    /// The claims document and the files beside it written (or, under --closed-lists, the lists).
    Answer,
    /// The declaration refused: the refusal document written at --out and nothing beside it.
    DeclarationRefused,
    /// Under `--only declaration`, the declaration passed every step of the mode: nothing written.
    DeclarationPassed,
}

/// What an ending writes on standard error, as the lists document gives it: its one fixed line; nothing, or a stop's
/// own line, both written null; or none or more lines of the member `stopped_list`'s form and nothing else, written
/// `{"lines_of":"stopped_list"}`.
#[derive(Clone, Copy)]
enum Said {
    Line(&'static str),
    Null,
    StoppedLines,
}

/// The lists document's member that gives the stopped list's line.
const STOPPED_MEMBER: &str = "stopped_list";

/// The endings, in this order: the word, the exit, what it writes on standard error. A stop's line is its own.
const ENDINGS: [(&str, u8, Said); 4] = [
    ("answer", 0, Said::StoppedLines),
    ("declaration_refused", REFUSAL_EXIT, Said::Line(ENDED)),
    ("stop", STOP_EXIT, Said::Null),
    ("declaration_passed", 0, Said::Null),
];

impl Ending {
    fn word(self) -> &'static str {
        match self {
            Ending::Answer => ENDINGS[0].0,
            Ending::DeclarationRefused => ENDINGS[1].0,
            Ending::DeclarationPassed => ENDINGS[3].0,
        }
    }
    fn row(self) -> (&'static str, u8, Said) {
        ENDINGS.iter().copied().find(|e| e.0 == self.word()).unwrap_or(ENDINGS[2])
    }
    /// The process's exit for this ending.
    pub fn exit(self) -> u8 {
        self.row().1
    }
    /// The one fixed standard-error line of this ending, or none; the stopped lists' lines are main.rs's.
    pub fn line(self) -> Option<&'static str> {
        match self.row().2 {
            Said::Line(l) => Some(l),
            Said::Null | Said::StoppedLines => None,
        }
    }
}

/// The bound of one key name in a refusal's place: the length the checker's own cut gives a long name of one-byte
/// characters.
fn place_name_bound() -> usize {
    crate::declaration::cut(&"a".repeat(1 << 12)).0.len()
}
/// The names written beside --out; --out is none of them.
const BESIDE: [&str; 4] = ["facts.json", "names.json", "answer.json", "declaration-listing.json"];

fn usage(reason: &str) -> Fail {
    Fail(format!("{CMD}: usage: {reason} {SYNOPSIS}"))
}

fn unreadable(word: &str) -> Fail {
    Fail(format!("{CMD}: {word}: unreadable"))
}

/// `check: refused: CODE`, CODE one lowercase word of the closed list.
fn refused(stop: Bare) -> Fail {
    Fail(format!("{CMD}: refused: {}", stop.0))
}

/// `check: refused: CODE: TAIL`, the tail one line.
fn refused_at(stop: Tailed, tail: &str) -> Fail {
    Fail(format!("{CMD}: refused: {}: {}", stop.0, one_line(tail)))
}

/// A name as one line: each control character written as `\u{..}`, every other character as it stands.
fn one_line(s: &str) -> String {
    s.chars().map(|c| if c.is_control() { c.escape_unicode().to_string() } else { c.to_string() }).collect()
}

/// `--say-pinned`'s one line on standard error, on the lines that take footings in one of four forms:
///
/// `check: pinned: manifest sha256 H; footings: the manifest's own; folder as typed: ARG`,
/// `check: pinned: manifest sha256 H; footings: the manifest's own; folder: beside the program, no --pinned given`,
/// `check: pinned: manifest sha256 H; footings: given by --footings, sha256 F; folder as typed: ARG`,
/// `check: pinned: manifest sha256 H; footings: given by --footings, sha256 F; folder: beside the program, no --pinned
/// given`;
///
/// and under `--only declaration`, which refuses --footings and takes no footings, in one of two forms more
/// (`pinned_line_of`, `Footings::NotUsed`):
///
/// `check: pinned: manifest sha256 H; footings: not used under --only declaration; folder as typed: ARG`,
/// `check: pinned: manifest sha256 H; footings: not used under --only declaration; folder: beside the program, no
/// --pinned given`.
///
/// H is the sha256 of the manifest's bytes as `read_pinned` read them to load the folder; F that of the bytes of
/// `--footings P` as taken, held to no sum anywhere else. The fields before `folder` are the word's own and of fixed
/// form: a reader takes them from the FRONT. Everything after `folder as typed: ` to the line's end is the --pinned
/// argument as typed, written by the one-line rule (`typed_one_line`); with no --pinned, fixed words stand for the
/// folder beside the program and its resolved path is never written. The line is written once, after the folder is
/// accepted and before any stage's own line; a refusal of the folder, or a usage stop, writes no such line.
fn pinned_line(manifest_sha256: &str, footings_sha256: Option<&str>, typed: Option<&std::ffi::OsStr>) -> String {
    let footings = match footings_sha256 {
        Some(f) => Footings::Given(f),
        None => Footings::Own,
    };
    pinned_line_of(manifest_sha256, footings, typed)
}

/// What the line says of the footings: the manifest's own, those given by --footings with their sum, or, under
/// `--only declaration` alone, that they are not used.
enum Footings<'a> {
    Own,
    Given(&'a str),
    NotUsed,
}

/// The line of `pinned_line` in each of its six forms: the three fields in their order, the argument last, by the
/// same one-line rule.
fn pinned_line_of(manifest_sha256: &str, footings: Footings<'_>, typed: Option<&std::ffi::OsStr>) -> String {
    let footings = match footings {
        Footings::Given(f) => format!("given by --footings, sha256 {f}"),
        Footings::Own => "the manifest's own".to_string(),
        Footings::NotUsed => "not used under --only declaration".to_string(),
    };
    let folder = match typed {
        Some(a) => format!("folder as typed: {}", typed_one_line(a.as_encoded_bytes())),
        None => "folder: beside the program, no --pinned given".to_string(),
    };
    format!("{CMD}: pinned: manifest sha256 {manifest_sha256}; footings: {footings}; {folder}")
}

/// The one-line rule of the --pinned argument as typed, byte by byte: a byte from 0x20 to 0x7E other than the
/// backslash stands as itself; the backslash is written `\\`; every other byte (a line break, and each byte of an
/// argument that is not UTF-8, among them) is written `\xHH`, two lower-case hex digits.
fn typed_one_line(bytes: &[u8]) -> String {
    let mut s = String::with_capacity(bytes.len());
    for &b in bytes {
        match b {
            b'\\' => s.push_str("\\\\"),
            0x20..=0x7e => s.push(b as char),
            _ => s.push_str(&format!("\\x{b:02x}")),
        }
    }
    s
}

/// Under --say-pinned, the line of `pinned_line` written on standard error; with the flag absent, nothing.
fn say_pinned(say: bool, manifest_sha256: &str, footings: Option<&[u8]>, typed: Option<&Path>) {
    if say {
        let footings_sha256 = footings.map(crate::sha256::hex);
        eprintln!("{}", pinned_line(manifest_sha256, footings_sha256.as_deref(), typed.map(Path::as_os_str)));
    }
}

/// Under --say-pinned on `--only declaration`, the line saying the footings are not used; with the flag absent, nothing.
fn say_pinned_not_used(say: bool, manifest_sha256: &str, typed: Option<&Path>) {
    if say {
        eprintln!("{}", pinned_line_of(manifest_sha256, Footings::NotUsed, typed.map(Path::as_os_str)));
    }
}

/// A file of the folder as the manifest names it.
struct Named {
    file: String,
    sha256: String,
}

/// The manifest's members, read for their shape only. `groups` and `joined` are held to their shape and read no
/// further.
struct Manifest {
    profile: String,
    vocabulary: Vec<(Named, bool)>,
    rules: Named,
    table: Named,
    answer_table: Named,
    words: Option<Named>,
    roster: Option<Named>,
    pins: Option<Named>,
    declaration_rows: Option<Named>,
    declaration_listing: Option<Named>,
    interpreter_release: Option<String>,
    tables: Vec<Named>,
    takes_record: bool,
    caps: Vec<Named>,
    footings: Option<Named>,
    served: bool,
}

impl Manifest {
    /// Every named file in the manifest's order: the pins, each table and each caps file among them.
    fn files(&self) -> Vec<&Named> {
        let mut out: Vec<&Named> = self.vocabulary.iter().map(|(n, _)| n).collect();
        out.extend([&self.rules, &self.table, &self.answer_table]);
        for n in [&self.words, &self.roster, &self.pins, &self.declaration_rows, &self.declaration_listing]
            .into_iter()
            .flatten()
        {
            out.push(n);
        }
        out.extend(self.tables.iter());
        out.extend(self.caps.iter());
        out.extend(self.footings.iter());
        out
    }

    /// Whether the manifest names a member of a line's own: a roster, pins, a release, a table, the record
    /// (takes_record true) or a caps file.
    fn names(&self, member: &str) -> bool {
        match member {
            "roster" => self.roster.is_some(),
            "pins" => self.pins.is_some(),
            "declaration_rows" => self.declaration_rows.is_some(),
            "declaration_listing" => self.declaration_listing.is_some(),
            "interpreter_release" => self.interpreter_release.is_some(),
            "tables" => !self.tables.is_empty(),
            "takes_record" => self.takes_record,
            "caps" => !self.caps.is_empty(),
            _ => false,
        }
    }

    /// The first member, in the manifest's order, that names what the profile's line does not take (the other
    /// line's members); none where it names none.
    fn first_not_taken(&self, line: Line) -> Option<&'static str> {
        line.not_taken().into_iter().find(|k| self.names(k))
    }
}

fn is_hex64(s: &str) -> bool {
    s.len() == 64 && s.bytes().all(|b| b.is_ascii_digit() || (b'a'..=b'f').contains(&b))
}

/// An object of exactly these keys.
fn keys_exactly<'a>(v: &'a Value, keys: &[&str]) -> Option<&'a [(String, Value)]> {
    match v {
        Value::Obj(m) if m.len() == keys.len() && keys.iter().all(|k| m.iter().any(|(n, _)| n == k)) => Some(m),
        _ => None,
    }
}

/// `{file, sha256}`, the file one path part.
fn named(v: &Value) -> Option<Named> {
    let m = keys_exactly(v, &["file", "sha256"])?;
    let file = json::get(m, "file")?.as_str()?;
    let sha256 = json::get(m, "sha256")?.as_str()?;
    (one_part(file) && is_hex64(sha256)).then(|| Named { file: file.to_string(), sha256: sha256.to_string() })
}

fn named_or_null(v: &Value) -> Option<Option<Named>> {
    match v {
        Value::Null => Some(None),
        _ => named(v).map(Some),
    }
}

/// One path part: not empty, not `.` or `..`, no `/` and no NUL.
fn one_part(s: &str) -> bool {
    !s.is_empty() && s != "." && s != ".." && !s.contains('/') && !s.contains('\0')
}

/// A table's name: 1 to 128 of the ASCII letters, digits, `.`, `_` and `-`, and neither `.` nor `..`.
fn table_name(s: &str) -> bool {
    (1..=TABLE_NAME_BOUND).contains(&s.len())
        && s.bytes().all(|b| b.is_ascii_alphanumeric() || matches!(b, b'.' | b'_' | b'-'))
        && s != "."
        && s != ".."
}

/// A release: exactly three parts joined by full stops, each one or more of the digits 0-9.
fn release(s: &str) -> bool {
    let parts: Vec<&str> = s.split('.').collect();
    parts.len() == 3 && parts.iter().all(|p| !p.is_empty() && p.bytes().all(|b| b.is_ascii_digit()))
}

/// A group's name: one or more of a-z, 0-9 and the hyphen.
fn group_name(s: &str) -> bool {
    !s.is_empty() && s.bytes().all(|b| b.is_ascii_lowercase() || b.is_ascii_digit() || b == b'-')
}

/// A list of `{file, sha256}`, which may be empty.
fn named_list(v: &Value) -> Option<Vec<Named>> {
    let Value::Arr(list) = v else { return None };
    list.iter().map(named).collect()
}

/// A list of `{name, file, sha256}`, which may be empty: the name a table's name and the file that name.
fn table_list(v: &Value) -> Option<Vec<Named>> {
    let Value::Arr(list) = v else { return None };
    list.iter()
        .map(|e| {
            let m = keys_exactly(e, &["name", "file", "sha256"])?;
            let name = json::get(m, "name")?.as_str()?;
            let file = json::get(m, "file")?.as_str()?;
            let sha256 = json::get(m, "sha256")?.as_str()?;
            (table_name(name) && file == name && is_hex64(sha256))
                .then(|| Named { file: file.to_string(), sha256: sha256.to_string() })
        })
        .collect()
}

/// The manifest of C5 in its second form, or None for any other shape: exactly the nineteen keys under the second
/// schema word; a manifest of the first form's twelve keys, or of its schema word, is None.
fn manifest(bytes: &[u8]) -> Option<Manifest> {
    let v = json::parse_unique(bytes).ok()?;
    let m = keys_exactly(&v, &MANIFEST_KEYS)?;
    if json::get(m, "schema")?.as_str()? != MANIFEST_SCHEMA {
        return None;
    }
    let profile = json::get(m, "profile")?.as_str()?.to_string();
    let Value::Arr(list) = json::get(m, "vocabulary")? else { return None };
    let mut vocabulary = Vec::new();
    for e in list {
        let em = keys_exactly(e, &["file", "sha256", "open"])?;
        let file = json::get(em, "file")?.as_str()?;
        let sha256 = json::get(em, "sha256")?.as_str()?;
        let Value::Bool(open) = json::get(em, "open")? else { return None };
        if !(one_part(file) && is_hex64(sha256)) {
            return None;
        }
        vocabulary.push((Named { file: file.to_string(), sha256: sha256.to_string() }, *open));
    }
    // the facts word takes at least one --vocabulary: a list it could not be handed is not this shape
    if vocabulary.is_empty() {
        return None;
    }
    // the groups laid, one or more, none twice; joined true or false
    let Value::Arr(groups) = json::get(m, "groups")? else { return None };
    let groups: Vec<&str> = groups.iter().map(Value::as_str).collect::<Option<Vec<&str>>>()?;
    if groups.is_empty() || !groups.iter().all(|g| group_name(g)) {
        return None;
    }
    if groups.iter().enumerate().any(|(i, g)| groups[..i].contains(g)) {
        return None;
    }
    let Value::Bool(_joined) = json::get(m, "joined")? else { return None };
    let interpreter_release = match json::get(m, "interpreter_release")? {
        Value::Null => None,
        Value::Str(r) if release(r) => Some(r.clone()),
        _ => return None,
    };
    let Value::Bool(takes_record) = json::get(m, "takes_record")? else { return None };
    let Value::Bool(served) = json::get(m, "served")? else { return None };
    Some(Manifest {
        profile,
        vocabulary,
        rules: named(json::get(m, "rules")?)?,
        table: named(json::get(m, "table")?)?,
        answer_table: named(json::get(m, "answer_table")?)?,
        words: named_or_null(json::get(m, "words")?)?,
        roster: named_or_null(json::get(m, "roster")?)?,
        pins: named_or_null(json::get(m, "pins")?)?,
        declaration_rows: named_or_null(json::get(m, "declaration_rows")?)?,
        declaration_listing: named_or_null(json::get(m, "declaration_listing")?)?,
        interpreter_release,
        tables: table_list(json::get(m, "tables")?)?,
        takes_record: *takes_record,
        caps: named_list(json::get(m, "caps")?)?,
        footings: named_or_null(json::get(m, "footings")?)?,
        served: *served,
    })
}

/// C3: --pinned where given, else `pinned` beside the running binary, links resolved.
fn pinned_dir(given: Option<PathBuf>) -> Result<PathBuf, Fail> {
    let dir = match given {
        Some(d) => d,
        None => {
            let exe = std::env::current_exe().and_then(|p| p.canonicalize()).map_err(|_| refused(PINNED_ABSENT))?;
            match exe.parent() {
                Some(p) => p.join("pinned"),
                None => return Err(refused(PINNED_ABSENT)),
            }
        }
    };
    match std::fs::symlink_metadata(&dir) {
        Err(e) if e.kind() == std::io::ErrorKind::NotFound => Err(refused(PINNED_ABSENT)),
        Err(_) => Err(unreadable("pinned")),
        Ok(_) => Ok(dir),
    }
}

/// C4 and C6: the folder flat, the manifest of C5, every named file read whole and held to its sha256, all before any
/// stage. The bytes are given back by name, and beside them the sha256 of the manifest's bytes as read here (no file
/// is opened again for it).
fn read_pinned(dir: &Path) -> Result<(Manifest, Vec<(String, Vec<u8>)>, String), Fail> {
    let entries = std::fs::read_dir(dir).map_err(|_| unreadable("pinned"))?;
    let mut names: Vec<(String, std::fs::FileType)> = Vec::new();
    for e in entries {
        let e = e.map_err(|_| unreadable("pinned"))?;
        let t = e.file_type().map_err(|_| unreadable("pinned"))?;
        names.push((e.file_name().to_string_lossy().into_owned(), t));
    }
    names.sort_by(|a, b| a.0.cmp(&b.0));
    if let Some((n, _)) = names.iter().find(|(_, t)| !t.is_file()) {
        return Err(refused_at(PINNED_ENTRY_NOT_A_FILE, n));
    }
    let names: Vec<String> = names.into_iter().map(|(n, _)| n).collect();
    if !names.iter().any(|n| n == MANIFEST) {
        return Err(refused(MANIFEST_MALFORMED));
    }
    let mbytes = std::fs::read(dir.join(MANIFEST)).map_err(|_| unreadable("pinned"))?;
    let m = manifest(&mbytes).ok_or_else(|| refused(MANIFEST_MALFORMED))?;
    // every file a name inside the folder, and every file but the manifest named exactly once
    let files = m.files();
    for n in &names {
        let times = files.iter().filter(|f| &f.file == n).count();
        if (n == MANIFEST && times != 0) || (n != MANIFEST && times != 1) {
            return Err(refused(MANIFEST_MALFORMED));
        }
    }
    if files.iter().any(|f| !names.contains(&f.file)) {
        return Err(refused(MANIFEST_MALFORMED));
    }
    let mut held = Vec::new();
    for f in &files {
        let bytes = std::fs::read(dir.join(&f.file)).map_err(|_| unreadable("pinned"))?;
        held.push((f.file.clone(), bytes));
    }
    for (f, (_, bytes)) in files.iter().zip(&held) {
        if crate::sha256::hex(bytes) != f.sha256 {
            return Err(refused_at(PINNED_FILE_DIFFERS, &f.file));
        }
    }
    Ok((m, held, crate::sha256::hex(&mbytes)))
}

fn bytes_of<'a>(held: &'a [(String, Vec<u8>)], n: &Named) -> &'a [u8] {
    held.iter().find(|(f, _)| *f == n.file).map(|(_, b)| b.as_slice()).unwrap_or(&[])
}

/// The rows file's load and the check by the one function the word `declaration-check` uses
/// (kernel/src/declaration_entry.rs, `check_bytes`): the document and its count, a fault of the declaration's text
/// that function makes a refusal among them; a stop of that function is this step's stop, its line whole. `run`
/// calls this before it holds the declaration to its profile (`facts_word::declared`), so a fault of the text that
/// this function refuses ends as the declaration's refusal.
fn declaration_document(declaration: &[u8], rows_bytes: &[u8]) -> Result<(Vec<u8>, usize), Fail> {
    crate::declaration_entry::check_bytes(rows_bytes, declaration).map_err(Fail)
}

/// A refusal of the checker's document with its place held to the bound: each key name longer than the bound written
/// as the checker's own cut gives it, an index and an every-member step as they stand; and `pointer_cut`, true where a
/// name of its place was cut, after `pointer`.
fn bounded_refusal(r: &Value) -> Result<Value, Fail> {
    let Value::Obj(members) = r else { return Err(cannot()) };
    let mut out = Vec::new();
    for (k, v) in members {
        if k != "pointer" {
            out.push((k.clone(), v.clone()));
            continue;
        }
        let Value::Arr(segs) = v else { return Err(cannot()) };
        let mut any = false;
        let place = segs
            .iter()
            .map(|s| match s {
                Value::Str(name) => {
                    let (written, was_cut) = crate::declaration::cut(name);
                    any |= was_cut;
                    Value::Str(written)
                }
                other => other.clone(),
            })
            .collect();
        out.push((k.clone(), Value::Arr(place)));
        out.push(("pointer_cut".to_string(), Value::Bool(any)));
    }
    Ok(Value::Obj(out))
}

/// C17's document: keys sorted, one line feed last; count and rows lifted whole from the checker's own document, each
/// refusal bounded in its place. The refusals are listed in the checker's order while the whole document as written
/// stays within REFUSAL_DOCUMENT_BOUND; `refusals_cut` is true where the checker cut its list or this bound did. A
/// first refusal that does not fit alone is a stop.
fn refusal_document(profile: &str, checker_doc: &[u8]) -> Result<Vec<u8>, Fail> {
    let doc = json::parse_unique(checker_doc).map_err(|_| cannot())?;
    let take = |k: &str| doc.get(k).cloned().ok_or_else(cannot);
    let Value::Arr(listed) = take("refusals")? else { return Err(cannot()) };
    let Value::Bool(checker_cut) = take("refusals_cut")? else { return Err(cannot()) };
    let refusals = listed.iter().map(bounded_refusal).collect::<Result<Vec<Value>, Fail>>()?;
    let lengths: Vec<usize> = refusals.iter().map(|r| json::ordered(r).len()).collect();
    let build = |k: usize, cut: bool| -> Value {
        Value::Obj(vec![
            ("count".to_string(), doc.get("count").cloned().unwrap_or(Value::Null)),
            ("declaration_sha256".to_string(), doc.get("declaration_sha256").cloned().unwrap_or(Value::Null)),
            ("profile".to_string(), Value::Str(profile.to_string())),
            ("refusals".to_string(), Value::Arr(refusals[..k].to_vec())),
            ("refusals_cut".to_string(), Value::Bool(cut)),
            ("rows_sha256".to_string(), doc.get("rows_sha256").cloned().unwrap_or(Value::Null)),
            ("schema".to_string(), Value::Str(REFUSAL_SCHEMA.to_string())),
        ])
    };
    take("count")?;
    take("declaration_sha256")?;
    take("rows_sha256")?;
    // the document's length with k refusals: the empty list's, each refusal's, a comma between two; the line feed
    let size = |k: usize, cut: bool| -> usize {
        json::ordered(&build(0, cut)).len() + lengths[..k].iter().sum::<usize>() + k.saturating_sub(1) + 1
    };
    let all = refusals.len();
    let (k, cut) = if size(all, checker_cut) <= REFUSAL_DOCUMENT_BOUND {
        (all, checker_cut)
    } else {
        // a list this bound cuts lists fewer than all: the one byte `true` saves over `false` lists no more
        let mut k = 0;
        while k + 1 < all && size(k + 1, true) <= REFUSAL_DOCUMENT_BOUND {
            k += 1;
        }
        (k, true)
    };
    if k == 0 && all > 0 {
        return Err(refused(REFUSAL_PAST_BOUND));
    }
    let mut bytes = json::ordered(&build(k, cut));
    bytes.push(b'\n');
    Ok(bytes)
}

/// The word's closed lists as one JSON object, from its own constants, keys in this order, one line feed last. The
/// member `stopped_list` gives the stopped list's line with its three places marked N, NAME and WAY (its fixed text has
/// no upper-case letter) and the five ways in the driver's order. The member `text_keywords` gives the seven keywords
/// of a refusal of the declaration's text, from the entry's own constants in their order
/// (kernel/src/declaration_entry.rs, `TEXT_KEYWORDS`).
pub(crate) fn closed_lists() -> Vec<u8> {
    let text = |s: &str| Value::Str(s.to_string());
    let int = |n: usize| Value::Int(n.to_string());
    let endings = ENDINGS
        .iter()
        .map(|(w, exit, said)| {
            let stderr = match said {
                Said::Line(l) => text(l),
                Said::Null => Value::Null,
                Said::StoppedLines => Value::Obj(vec![("lines_of".to_string(), text(STOPPED_MEMBER))]),
            };
            (w.to_string(), Value::Obj(vec![("exit".to_string(), int(*exit as usize)), ("stderr".to_string(), stderr)]))
        })
        .collect();
    let list = |xs: &[&str]| Value::Arr(xs.iter().map(|x| text(x)).collect());
    let stop = |(code, tail): &(&str, Option<Tail>)| {
        Value::Obj(vec![
            ("code".to_string(), text(code)),
            ("tail".to_string(), tail.map_or(Value::Null, |t| text(t.word()))),
        ])
    };
    // each built word of the facts word's list, in the list's order, with its line's flags and members
    let lines: Vec<(&str, Vec<&str>, Line)> = facts_word::words()
        .into_iter()
        .filter(|(_, built)| *built)
        .filter_map(|(w, _)| match Profile::of(w)? {
            Profile::PgDeclared => Some((w, BUNDLE_FLAGS.map(|(f, _)| f).to_vec(), Line::Declared)),
            Profile::Express | Profile::NextJs => Some((w, Vec::new(), Line::Express)),
            Profile::Python(_) => Some((w, PYTHON_FLAGS.to_vec(), Line::Python)),
            // a line of the facts word's own flag loop: every flag of a file of the caller's it takes, none required
            // but the declared MySQL line's submission and its four flags of the filter's word
            Profile::HttpObserved => Some((w, Line::Http.loop_flags(), Line::Http)),
            Profile::PgObserved => Some((w, Line::PgObserved.loop_flags(), Line::PgObserved)),
            Profile::MysqlDeclared => Some((w, Line::Mysql.loop_flags(), Line::Mysql)),
            Profile::NotBuilt(_) => None,
        })
        .collect();
    let doc = Value::Obj(vec![
        ("schema".to_string(), text(LISTS_SCHEMA)),
        ("endings".to_string(), Value::Obj(endings)),
        ("only".to_string(), list(&ONLY)),
        ("bundle_flags".to_string(), list(&BUNDLE_FLAGS.map(|(f, _)| f))),
        (
            "lines".to_string(),
            Value::Obj(
                lines
                    .iter()
                    .map(|(w, flags, line)| {
                        (
                            w.to_string(),
                            Value::Obj(vec![
                                ("flags".to_string(), list(flags)),
                                ("members".to_string(), list(line.takes())),
                            ]),
                        )
                    })
                    .collect(),
            ),
        ),
        ("unread_input_members".to_string(), list(&UNREAD_INPUT_MEMBERS)),
        ("refusal_document_bound".to_string(), int(REFUSAL_DOCUMENT_BOUND)),
        ("place_name_bound".to_string(), int(place_name_bound())),
        ("claims_sentence_bound".to_string(), int(crate::claims::SENTENCE_MAX_BYTES)),
        ("claims_copied_text_bound".to_string(), int(crate::claims::COPIED_TEXT_MAX_BYTES)),
        ("claims_counterexample_cap".to_string(), int(crate::claims::COUNTEREXAMPLE_MAX_FACTS)),
        ("claims_walk_bound".to_string(), int(crate::claims::WALK_MAX_STEPS)),
        ("claims_counterexample_absent".to_string(), list(&crate::claims::COUNTEREXAMPLE_ABSENT_WORDS)),
        ("beside".to_string(), list(&BESIDE)),
        ("refusal_members".to_string(), list(&REFUSAL_MEMBERS)),
        ("text_keywords".to_string(), list(&crate::declaration_entry::TEXT_KEYWORDS)),
        ("manifest_keys".to_string(), list(&MANIFEST_KEYS)),
        (
            "joined_cases".to_string(),
            Value::Obj(JOINED_CASES.iter().map(|(j, w)| (j.to_string(), text(w))).collect()),
        ),
        ("stops".to_string(), Value::Arr(STOPS.iter().map(stop).collect())),
        ("tail_words".to_string(), list(&TAILS.map(Tail::word))),
        (
            STOPPED_MEMBER.to_string(),
            Value::Obj(vec![
                ("line".to_string(), text(&driver::line_form(CMD, "N", "NAME", "WAY"))),
                ("ways".to_string(), list(&driver::WAYS.map(driver::Way::word))),
            ]),
        ),
    ]);
    let mut bytes = json::ordered(&doc);
    bytes.push(b'\n');
    bytes
}

fn with_tmp(p: &Path) -> PathBuf {
    let mut t = p.as_os_str().to_os_string();
    t.push(".tmp");
    PathBuf::from(t)
}

fn cannot() -> Fail {
    Fail(format!("{CMD}: out: cannot be written"))
}

/// The facts word's own line for a file it cannot write is this word's: the two files are written beside --out.
fn facts_write(e: Fail) -> Fail {
    match e.0.as_str() {
        "facts: out: cannot be written" | "facts: names-out: cannot be written" => cannot(),
        _ => e,
    }
}

fn remove_all(paths: &[PathBuf]) {
    for p in paths {
        let _ = std::fs::remove_file(p);
    }
}

/// The files already written under a `.tmp` name (`staged`, each with its name), then every other file to its
/// `.tmp` name; then each renamed over its name, the staged first and the rest in the order given, the last given
/// last. On a failure every `.tmp` file and every name already renamed in this run is removed.
fn write_all(staged: &[(PathBuf, PathBuf)], files: &[(PathBuf, &[u8])]) -> Result<(), Fail> {
    let mut moves: Vec<(PathBuf, PathBuf)> = staged.to_vec();
    moves.extend(files.iter().map(|(p, _)| (with_tmp(p), p.clone())));
    let undo = |renamed: usize| {
        for (t, _) in &moves[renamed..] {
            let _ = std::fs::remove_file(t);
        }
        for (_, p) in &moves[..renamed] {
            let _ = std::fs::remove_file(p);
        }
    };
    for (i, (_, b)) in files.iter().enumerate() {
        if std::fs::write(&moves[staged.len() + i].0, b).is_err() {
            undo(0);
            return Err(cannot());
        }
    }
    for (i, (t, p)) in moves.iter().enumerate() {
        if std::fs::rename(t, p).is_err() {
            undo(i);
            return Err(cannot());
        }
    }
    Ok(())
}

/// A file of the bundle read under the facts word's bound for its word, by the facts word's code: refused above it.
fn read_bounded(path: &Path, at: usize) -> Result<Vec<u8>, Fail> {
    let (word, bound) = facts_word::BOUNDS[at];
    let bytes = std::fs::read(path).map_err(|_| unreadable(word))?;
    if bytes.len() as u64 > bound {
        return Err(facts_word::over(word, bound));
    }
    Ok(bytes)
}

/// The facts word's metadata hold: a file's length to its bound before any file is read.
fn length_within(path: &Path, at: usize) -> Result<(), Fail> {
    let (word, bound) = facts_word::BOUNDS[at];
    match std::fs::metadata(path) {
        Ok(m) if m.len() > bound => Err(facts_word::over(word, bound)),
        _ => Ok(()),
    }
}

/// The flags as given, each once.
struct Flags {
    snapshot: Option<PathBuf>,
    declaration: Option<PathBuf>,
    pinned: Option<PathBuf>,
    footings: Option<PathBuf>,
    out: Option<PathBuf>,
    profile: Option<OsString>,
    bundle: [Option<PathBuf>; 6],
    record: Option<PathBuf>,
    /// The flags of LINE_FILE_FLAGS given, each once, in the order given.
    line_files: Vec<(&'static str, PathBuf)>,
    /// The flags of the filter's word given (the facts word's FILTER_FLAGS), each once, in the order given.
    texts: Vec<(&'static str, OsString)>,
    lists: bool,
    only: Option<OsString>,
    /// `--say-pinned`, a flag of no value.
    say_pinned: bool,
    /// `--premise-floor`, `general` or `strict` (`claims::premise_floor_ok`), passed to the claims word; none where
    /// it is not given, and then the claims word runs at its default `general` floor.
    premise_floor: Option<String>,
    /// `--looked`, the looked-at record's path, read where the claims word runs (`looked_record`), passed to it.
    looked: Option<PathBuf>,
}

impl Flags {
    /// Whether a flag of a file of the caller's, or of the filter's word, is given beyond the pair and --footings.
    fn any_line_flag(&self) -> bool {
        self.bundle.iter().any(Option::is_some) || self.record.is_some() || !self.line_files.is_empty() || !self.texts.is_empty()
    }
}

/// The `--looked` record where one is given: its kinds not looked for at their places, its form exact
/// (`claims::looked_read`); a record that cannot be read or is off its form is a usage refusal naming the flag, and
/// where the cause is the reserved place `**`, its reason after the flag's words.
fn looked_record(p: Option<&PathBuf>) -> Result<Option<Vec<(String, String)>>, Fail> {
    match p {
        None => Ok(None),
        Some(p) => {
            let b = std::fs::read(p).map_err(|_| usage("--looked is not a looked-at record"))?;
            crate::claims::looked_read(&b).map(Some).map_err(|why| match why {
                None => usage("--looked is not a looked-at record"),
                Some(r) => usage(&format!("--looked is not a looked-at record: {r}")),
            })
        }
    }
}

/// With no `--looked` record handed, the kinds not looked for at every place of the declaration
/// (`claims::not_looked_with_no_record`): the top, each text member of its `app_roots` as the files' maker reads it
/// (trimmed of its slashes), each by its own name, and `**`; an app root whose text is a reserved place
/// (`claims::RESERVED_PLACES`) is a usage refusal with its reason. With a record handed, the record as read: the
/// declaration is not looked at for it.
fn looked_or_every_place(
    looked: Option<Vec<(String, String)>>,
    declaration: &[u8],
) -> Result<Option<Vec<(String, String)>>, Fail> {
    if looked.is_some() {
        return Ok(looked);
    }
    let roots: Vec<String> = match crate::json::parse_unique(declaration).ok().as_ref().and_then(|d| d.get("app_roots")) {
        Some(crate::json::Value::Arr(a)) => a.iter().filter_map(|r| r.as_str().map(str::to_string)).collect(),
        _ => Vec::new(),
    };
    crate::claims::not_looked_with_no_record(Some(&roots))
        .map(Some)
        .map_err(|r| usage(&format!("--premise-floor: {r}")))
}

/// The flags read: each flag known and given once, each with its value.
fn flags(mut it: std::vec::IntoIter<OsString>) -> Result<Flags, Fail> {
    let mut snapshot: Option<PathBuf> = None;
    let mut declaration: Option<PathBuf> = None;
    let mut pinned: Option<PathBuf> = None;
    let mut footings: Option<PathBuf> = None;
    let mut out: Option<PathBuf> = None;
    let mut profile: Option<OsString> = None;
    let mut bundle: [Option<PathBuf>; 6] = std::array::from_fn(|_| None);
    let mut record: Option<PathBuf> = None;
    let mut line_files: Vec<(&'static str, PathBuf)> = Vec::new();
    let mut texts: Vec<(&'static str, OsString)> = Vec::new();
    let mut lists = false;
    let mut only: Option<OsString> = None;
    let mut say_pinned = false;
    let mut premise_floor: Option<String> = None;
    let mut looked: Option<PathBuf> = None;
    while let Some(flag) = it.next() {
        if flag.to_str() == Some("--looked") {
            if looked.is_some() {
                return Err(usage("a flag given twice"));
            }
            let Some(v) = it.next() else { return Err(usage("a flag without its value")) };
            looked = Some(PathBuf::from(v));
            continue;
        }
        if flag.to_str() == Some("--premise-floor") {
            if premise_floor.is_some() {
                return Err(usage("a flag given twice"));
            }
            let v = it.next().and_then(|v| v.into_string().ok()).ok_or_else(|| usage("a flag without its value"))?;
            if !crate::claims::premise_floor_ok(&v) {
                return Err(usage("--premise-floor is not general or strict"));
            }
            premise_floor = Some(v);
            continue;
        }
        // a flag of a file of a line of the facts word's flag loop, or of the filter's word: each once, with its value
        let loop_flag = flag.to_str().and_then(|f| {
            LINE_FILE_FLAGS.iter().find(|n| **n == f).map(|n| (*n, true)).or_else(|| {
                facts_lines::FILTER_FLAGS.iter().find(|n| **n == f).map(|n| (*n, false))
            })
        });
        if let Some((name, file)) = loop_flag {
            if line_files.iter().any(|(g, _)| *g == name) || texts.iter().any(|(g, _)| *g == name) {
                return Err(usage("a flag given twice"));
            }
            let Some(v) = it.next() else { return Err(usage("a flag without its value")) };
            if file {
                line_files.push((name, PathBuf::from(v)));
            } else {
                texts.push((name, v));
            }
            continue;
        }
        if flag.to_str() == Some("--closed-lists") {
            if lists {
                return Err(usage("a flag given twice"));
            }
            lists = true;
            continue;
        }
        if flag.to_str() == Some("--say-pinned") {
            if say_pinned {
                return Err(usage("a flag given twice"));
            }
            say_pinned = true;
            continue;
        }
        let at = BUNDLE_FLAGS.iter().position(|(f, _)| flag.to_str() == Some(*f));
        let mut word: Option<PathBuf> = None;
        let slot = match (flag.to_str(), at) {
            (_, Some(i)) => &mut bundle[i],
            (Some("--snapshot"), _) => &mut snapshot,
            (Some("--declaration"), _) => &mut declaration,
            (Some("--pinned"), _) => &mut pinned,
            (Some("--footings"), _) => &mut footings,
            (Some("--out"), _) => &mut out,
            (Some(RECORD_FLAG), _) => &mut record,
            (Some(f @ ("--profile" | "--only")), _) => {
                let value = if f == "--profile" { &mut profile } else { &mut only };
                if value.is_some() {
                    return Err(usage("a flag given twice"));
                }
                match it.next() {
                    Some(v) => *value = Some(v),
                    None => return Err(usage("a flag without its value")),
                }
                continue;
            }
            _ => &mut word,
        };
        if flag.to_str().is_none() || (at.is_none() && !matches!(flag.to_str(), Some("--snapshot" | "--declaration" | "--pinned" | "--footings" | "--out" | RECORD_FLAG))) {
            return Err(usage("an unknown flag"));
        }
        if slot.is_some() {
            return Err(usage("a flag given twice"));
        }
        match it.next() {
            Some(v) => *slot = Some(PathBuf::from(v)),
            None => return Err(usage("a flag without its value")),
        }
    }
    Ok(Flags { snapshot, declaration, pinned, footings, out, profile, bundle, record, line_files, texts, lists, only, say_pinned, premise_floor, looked })
}

/// Step (1): the profile's word, required, one of the facts word's own; a word whose unit is not built is that word's
/// stop; else the line the word takes, by the facts word's closed list: `pg-declared` the declared PostgreSQL line,
/// each built Python profile's word the Python line; `http-observed`, `pg-observed` and `mysql-declared` each its line
/// of the facts word's own flag loop (kernel/src/facts_lines.rs).
fn profile_step(profile: Option<&OsString>) -> Result<(String, Line), Fail> {
    let (word, p) = match profile.map(|w| (w, w.to_str().and_then(Profile::of))) {
        None => return Err(usage("--profile is required")),
        Some((_, Some(p))) => (p.word().to_owned(), p),
        Some((_, None)) => return Err(usage("--profile names no profile of the facts word")),
    };
    if let Some(stop) = p.stop() {
        return Err(stop);
    }
    let line = match p {
        Profile::PgDeclared => Line::Declared,
        Profile::Python(_) => Line::Python,
        Profile::Express | Profile::NextJs => Line::Express,
        Profile::HttpObserved => Line::Http,
        Profile::PgObserved => Line::PgObserved,
        Profile::MysqlDeclared => Line::Mysql,
        Profile::NotBuilt(_) => return Err(usage("--profile names no profile of the facts word")),
    };
    Ok((word, line))
}

/// Step (1a): a flag of the caller's files that the profile's line does not take is a usage stop, before any file is
/// read: on the Python line a flag of the declared PostgreSQL line's bundle, the line naming the word handed; on that
/// line --record.
fn line_flags_step(
    line: Line,
    word: &str,
    bundle: &[Option<PathBuf>; 6],
    record: &Option<PathBuf>,
    loop_flags: Option<&str>,
) -> Result<(), Fail> {
    if let Some(flag) = loop_flags {
        return Err(other_line(flag, word));
    }
    match line {
        Line::Python | Line::Express if bundle.iter().any(Option::is_some) => {
            Err(usage(&format!("a flag of the declared PostgreSQL line, not taken by --profile {word}")))
        }
        Line::Express if record.is_some() => Err(other_line("--record", word)),
        Line::Declared if record.is_some() => Err(usage("--record is not taken by --profile pg-declared")),
        _ => Ok(()),
    }
}

/// The usage stop for a flag of a file of the caller's, or of the filter's word, that the profile's line does not take.
fn other_line(flag: &str, word: &str) -> Fail {
    usage(&format!("{flag} is a flag of another line, not taken by --profile {word}"))
}

/// The declaration held by the facts word's own function for the line, at the place the first line holds it (after
/// the rows step): on the declared PostgreSQL line the profile's schema word (`facts_word::declared`); on the Python
/// line `python_declared`. Nothing of it is given back here; `--only declaration` calls this.
fn declared_step(line: Line, word: &str, m: &Manifest, held: &[(String, Vec<u8>)], declaration: &[u8]) -> Result<(), Fail> {
    match line {
        Line::Declared => facts_word::declared(declaration),
        Line::Python | Line::Express => python_declared(word, m, held, declaration, None).map(|_| ()),
        // `only_declaration` stops a line of the facts word's flag loop before this step
        Line::Http | Line::PgObserved | Line::Mysql => Err(usage("--only declaration takes a line that holds a declaration")),
    }
}

/// The Python line's declaration, by the facts word's own functions as its Python line runs them
/// (kernel/src/main.rs, run_facts_python): the entry's declaration step (trunk/declared_form.rs, `step`), its lines
/// the facts word's, then the made form held to the profile (`facts_word::declared_python`). The step is handed the
/// manifest's listing where it names one, and its listing document is the one this word writes; it is handed NO ROWS:
/// the rows the manifest names were held by `rows_step` just before, by the one checker the step would call over the
/// same rows, so they are held once. The sums of the rows file and of the listing file are those of the pinned
/// folder's files (each already held to the manifest's sha256), as the facts word gives the sums of its two files.
/// For `python/flask` alone the step is also handed, as the facts word hands it, the pinned table the manifest names
/// under the name `declared-form-table.json` (none where it names none) and the snapshot's file map listed entry by
/// entry where the caller has it (`--only declaration` has no snapshot and hands none).
fn python_declared(
    word: &str,
    m: &Manifest,
    held: &[(String, Vec<u8>)],
    declaration: &[u8],
    entries: Option<&[crate::trunk::step::Listed]>,
) -> Result<(facts_word::PyDeclared, Option<Vec<u8>>), Fail> {
    use crate::trunk::declared_form::{self, Stack};
    let stack = Stack::for_profile(word).ok_or_else(|| usage("--profile names no profile of the facts word"))?;
    let listing = m.declaration_listing.as_ref().map(|n| bytes_of(held, n));
    let (table, entries) = match stack {
        Stack::Flask => (
            m.tables.iter().find(|n| n.file == declared_form::TABLE_NAME).map(|n| bytes_of(held, n)),
            entries,
        ),
        _ => (None, None),
    };
    let made =
        declared_form::step("facts", stack, declaration, None, listing, table, entries).map_err(|e| Fail(e.line()))?;
    facts_word::declared_python(&made.form, stack.word())?;
    let sum = |n: &Option<Named>| n.as_ref().map(|n| crate::sha256::hex(bytes_of(held, n)));
    let declared = facts_word::PyDeclared {
        made: made.form,
        declaration: made.declaration,
        notes: made.notes,
        rows_sha256: sum(&m.declaration_rows),
        listing_sha256: sum(&m.declaration_listing),
    };
    Ok((declared, made.listing))
}

/// The line's own members once the declaration is held: the declared PostgreSQL line's roster and pins, or the
/// Python line's declaration as the step gave it back and its bundle.
enum Ready {
    Declared((Vec<u8>, Optional)),
    Python(facts_word::PyDeclared, facts_word::PyBundle),
}

/// Step (2): --out is none of the names written beside it.
fn out_step(out: &Path) -> Result<(), Fail> {
    if out.file_name().and_then(|n| n.to_str()).is_some_and(|n| BESIDE.contains(&n)) {
        return Err(usage("--out is one of the names written beside it"));
    }
    Ok(())
}

/// The declaration read whole.
fn read_declaration(path: &Path) -> Result<Vec<u8>, Fail> {
    std::fs::read(path).map_err(|_| unreadable("declaration"))
}

/// Bytes read held to the facts word's bound for their word.
fn within_bound(b: &[u8], at: usize) -> Result<(), Fail> {
    let (word, bound) = facts_word::BOUNDS[at];
    if b.len() as u64 > bound {
        return Err(facts_word::over(word, bound));
    }
    Ok(())
}

/// Step (4): the pinned folder found, read and held (every named file to its sum), its manifest's profile the word's,
/// and no member of the other line's named (on the declared PostgreSQL line no release, table, record or caps file;
/// on the Python line no roster or pins): else the stop names the first such member of the manifest.
fn pinned_step(
    pinned: Option<PathBuf>,
    profile: &(String, Line),
) -> Result<(Manifest, Vec<(String, Vec<u8>)>, String), Fail> {
    let dir = pinned_dir(pinned)?;
    let (m, held, manifest_sha256) = read_pinned(&dir)?;
    if profile.0 != m.profile {
        return Err(refused(PROFILE_NOT_THE_PINNED));
    }
    if let Some(member) = m.first_not_taken(profile.1) {
        return Err(refused_at(PINNED_MEMBER_NOT_TAKEN, member));
    }
    Ok((m, held, manifest_sha256))
}

/// Step (6), C16 and C17: where the manifest names declaration rows, the declaration held to them; where the checker
/// lists a refusal, the refusal document written at --out, nothing beside it, and the refused ending given back.
fn rows_step(
    m: &Manifest,
    held: &[(String, Vec<u8>)],
    declaration_bytes: &[u8],
    out: &Path,
) -> Result<Option<Ending>, Fail> {
    if let Some(rows) = &m.declaration_rows {
        let (doc, count) = declaration_document(declaration_bytes, bytes_of(held, rows))?;
        if count > 0 {
            let refusal = refusal_document(&m.profile, &doc)?;
            write_all(&[], &[(out.to_path_buf(), refusal.as_slice())])?;
            return Ok(Some(Ending::DeclarationRefused));
        }
    }
    Ok(None)
}

/// The members of a line's own, from the pinned folder: the declared PostgreSQL line's roster and pins, or the
/// Python line's bundle.
enum Own {
    Declared((Vec<u8>, Optional)),
    Python(facts_word::PyBundle),
}

/// The declared PostgreSQL line's own: the roster the line takes is the pin's, with the manifest's sha256, under the
/// facts word's bound (`roster_absent` where the manifest names none); the pins the pin's, under the facts word's
/// bound, not handed where the manifest's pins is null.
fn declared_own(m: &Manifest, held: &[(String, Vec<u8>)]) -> Result<(Vec<u8>, Optional), Fail> {
    let roster = match &m.roster {
        None => return Err(refused(ROSTER_ABSENT)),
        Some(n) => {
            let (word, bound) = facts_word::BOUNDS[ROSTER_AT];
            let r = bytes_of(held, n).to_vec();
            if r.len() as u64 > bound {
                return Err(facts_word::over(word, bound));
            }
            r
        }
    };
    let pins = match &m.pins {
        None => Optional::NotHanded,
        Some(n) => {
            within_bound(bytes_of(held, n), PINS_AT)?;
            Optional::Handed(bytes_of(held, n).to_vec())
        }
    };
    Ok((roster, pins))
}

/// The Python line's own, each already held to its sum: each table the manifest names, by its name, under the facts
/// word's bound for `pinned-table` (a table the manifest does not name is not handed: the map has no entry of its
/// name, and no table is made); each caps file in the manifest's order, under the bound for `caps`; the record, where
/// takes_record is true, the bytes of --record handed unparsed, or not handed where --record is not given, and where
/// takes_record is false and --record is given, the usage stop; the release, the text's bytes, or not handed where
/// the manifest's is null.
fn python_own(
    m: &Manifest,
    held: &[(String, Vec<u8>)],
    record: Option<Vec<u8>>,
) -> Result<facts_word::PyBundle, Fail> {
    let line = Line::Python;
    let record = match (m.takes_record, record) {
        (true, Some(b)) => Optional::Handed(b),
        (true, None) => Optional::NotHanded,
        (false, Some(_)) => return Err(usage("--record is given and the pinned profile takes no record")),
        (false, None) => Optional::NotHanded,
    };
    let held_to = |b: &[u8], (word, bound): (&str, u64)| {
        if b.len() as u64 > bound { Err(facts_word::over(word, bound)) } else { Ok(()) }
    };
    let mut tables = std::collections::BTreeMap::new();
    for n in &m.tables {
        let b = bytes_of(held, n);
        held_to(b, line.bound("pinned-table"))?;
        // the name is the file (the manifest's form)
        tables.insert(n.file.clone(), b.to_vec());
    }
    let mut caps = Vec::new();
    for n in &m.caps {
        let b = bytes_of(held, n);
        held_to(b, line.bound("caps"))?;
        caps.push(b.to_vec());
    }
    let pinned_interpreter_release = match &m.interpreter_release {
        Some(r) => Optional::Handed(r.as_bytes().to_vec()),
        None => Optional::NotHanded,
    };
    Ok(facts_word::PyBundle { tables, record, caps, pinned_interpreter_release })
}

/// `--only declaration`: steps (1) to (8) of the mode, each by the function `run` calls for it, in `run`'s order.
fn only_declaration(f: Flags) -> Result<Ending, Fail> {
    let caller = f.snapshot.is_some() || f.footings.is_some() || f.any_line_flag();
    if caller {
        return Err(usage("--only declaration is handed no file of the caller's but the declaration"));
    }
    let profile = profile_step(f.profile.as_ref())?;
    // a line of the facts word's flag loop holds no declaration of a profile: its --declaration, where it takes one,
    // is a file of the collector's bundle
    if profile.1.of_the_loop() {
        return Err(usage(&format!("--only declaration is not taken by --profile {}", profile.0)));
    }
    let (declaration, out) = match (f.declaration, f.out) {
        (Some(d), Some(o)) => (d, o),
        _ => return Err(usage("--only declaration takes --declaration and --out")),
    };
    out_step(&out)?;
    length_within(&declaration, 1)?;
    let declaration_bytes = read_declaration(&declaration)?;
    within_bound(&declaration_bytes, 1)?;
    let typed = f.pinned.clone();
    let (m, held, manifest_sha256) = pinned_step(f.pinned, &profile)?;
    say_pinned_not_used(f.say_pinned, &manifest_sha256, typed.as_deref());
    if let Some(ending) = rows_step(&m, &held, &declaration_bytes, &out)? {
        return Ok(ending);
    }
    declared_step(profile.1, &profile.0, &m, &held, &declaration_bytes)?;
    Ok(Ending::DeclarationPassed)
}

/// The word's work: the ending it reached and, beside the answer ending of a run, the driver's record of each stopped
/// list, in the order handed (none on any other ending); on a stop, its `Fail` alone.
pub fn run(it: std::vec::IntoIter<OsString>) -> Result<(Ending, Vec<Stopped>), Fail> {
    let mut stopped = Vec::new();
    let ending = crate::eval::admit_once(|| ending(it, &mut stopped))?;
    Ok((ending, stopped))
}

/// The steps of the word, in their order, each refusal its one line; the facts stage's records are put in `stopped`
/// and are read by `run` only where this ends with an ending.
fn ending(it: std::vec::IntoIter<OsString>, stopped: &mut Vec<Stopped>) -> Result<Ending, Fail> {
    let f = flags(it)?;
    if f.lists {
        let others = f.snapshot.is_some()
            || f.declaration.is_some()
            || f.pinned.is_some()
            || f.footings.is_some()
            || f.profile.is_some()
            || f.only.is_some()
            || f.say_pinned
            || f.premise_floor.is_some()
            || f.looked.is_some()
            || f.any_line_flag();
        let out = match (others, f.out) {
            (false, Some(o)) => o,
            _ => return Err(usage("--closed-lists takes --out and no other flag")),
        };
        let bytes = closed_lists();
        write_all(&[], &[(out, bytes.as_slice())])?;
        return Ok(Ending::Answer);
    }
    match f.only.as_ref().map(|v| v.to_str()) {
        None => {}
        Some(Some(v)) if ONLY.contains(&v) => return only_declaration(f),
        Some(_) => return Err(usage("--only takes the one value declaration")),
    }
    // a word outside the facts word's closed list, handed a facts file: the collected line (kernel/src/collected.rs)
    if f.profile.as_ref().and_then(|w| w.to_str()).is_some_and(|w| Profile::of(w).is_none() && collected::profile_word(w))
        && f.line_files.iter().any(|(n, _)| *n == collected::FACTS_FILE)
    {
        return collected_line(f, None);
    }
    let profile = profile_step(f.profile.as_ref())?;
    if profile.1.of_the_loop() {
        return loop_line(f, profile, stopped);
    }
    let loop_flag = f.line_files.first().map(|(n, _)| *n).or(f.texts.first().map(|(n, _)| *n));
    let Flags { snapshot, declaration, pinned, footings, out, bundle, record, say_pinned: say, premise_floor, looked, .. } = f;
    let looked = looked_record(looked.as_ref())?;
    let line = profile.1;
    let (snapshot, declaration, out) = match (snapshot, declaration, out) {
        (Some(s), Some(d), Some(o)) => (s, d, o),
        _ => return Err(usage("--snapshot, --declaration and --out are required")),
    };
    out_step(&out)?;
    line_flags_step(line, &profile.0, &bundle, &record, loop_flag)?;
    // each file's length held to the facts word's bound for the line before any is read, in its order
    let (snapshot_word, snapshot_bound) = line.bound("snapshot");
    let (declaration_word, declaration_bound) = line.bound("declaration");
    let (record_word, record_bound) = Line::Python.bound("record");
    let length = |p: &Path, word: &str, bound: u64| match std::fs::metadata(p) {
        Ok(m) if m.len() > bound => Err(facts_word::over(word, bound)),
        _ => Ok(()),
    };
    length(&snapshot, snapshot_word, snapshot_bound)?;
    length(&declaration, declaration_word, declaration_bound)?;
    for (p, (_, at)) in bundle.iter().zip(BUNDLE_FLAGS) {
        if let Some(p) = p {
            length_within(p, at)?;
        }
    }
    if let Some(p) = &record {
        length(p, record_word, record_bound)?;
    }
    let snapshot_bytes = std::fs::read(&snapshot).map_err(|_| unreadable("snapshot"))?;
    let declaration_bytes = read_declaration(&declaration)?;
    // the declaration's sum, of its bytes as handed, before any parse: bound by the evaluator's document writer
    let declaration_sha256 = crate::sha256::hex(&declaration_bytes);
    let looked = looked_or_every_place(looked, &declaration_bytes)?;
    let mut handed: [Optional; 6] = std::array::from_fn(|_| Optional::NotHanded);
    let held_to = |b: &[u8], (word, bound): (&str, u64)| {
        if b.len() as u64 > bound { Err(facts_word::over(word, bound)) } else { Ok(()) }
    };
    held_to(&declaration_bytes, (declaration_word, declaration_bound))?;
    held_to(&snapshot_bytes, (snapshot_word, snapshot_bound))?;
    for (i, (p, (_, at))) in bundle.iter().zip(BUNDLE_FLAGS).enumerate() {
        if let Some(p) = p {
            handed[i] = Optional::Handed(read_bounded(p, at)?);
        }
    }
    let record_bytes = match &record {
        Some(p) => {
            let b = std::fs::read(p).map_err(|_| unreadable(record_word))?;
            held_to(&b, (record_word, record_bound))?;
            Some(b)
        }
        None => None,
    };
    let typed = pinned.clone();
    let (m, held, manifest_sha256) = pinned_step(pinned, &profile)?;
    // the members of the line's own, from the pinned folder, each held to the facts word's bound for its word
    let own = match line {
        Line::Declared => Own::Declared(declared_own(&m, &held)?),
        Line::Python | Line::Express => Own::Python(python_own(&m, &held, record_bytes)?),
        // `ending` hands a line of the facts word's flag loop to `loop_line` before this step
        Line::Http | Line::PgObserved | Line::Mysql => return Err(usage("--profile names no profile of the facts word")),
    };
    let footings_bytes: Vec<u8> = match (&footings, &m.footings) {
        (Some(p), _) => std::fs::read(p).map_err(|_| unreadable("footings"))?,
        (None, Some(n)) => bytes_of(&held, n).to_vec(),
        (None, None) => return Err(refused(FOOTINGS_ABSENT)),
    };
    say_pinned(say, &manifest_sha256, footings.as_ref().map(|_| footings_bytes.as_slice()), typed.as_deref());
    let beside = |name: &str| match out.parent() {
        Some(p) if !p.as_os_str().is_empty() => p.join(name),
        _ => PathBuf::from(name),
    };

    // C16 and C17: the declaration held to its rows before any stage
    if let Some(ending) = rows_step(&m, &held, &declaration_bytes, &out)? {
        return Ok(ending);
    }
    // the facts word's own function for the line's declaration; C18: the listing's refusals are written, not an
    // ending (on the Python line the listing document is the declaration step's)
    let (ready, listing) = match own {
        Own::Declared(own) => {
            facts_word::declared(&declaration_bytes)?;
            let listing = match &m.declaration_listing {
                Some(rows) => Some(declaration_document(&declaration_bytes, bytes_of(&held, rows))?.0),
                None => None,
            };
            (Ready::Declared(own), listing)
        }
        Own::Python(bundle) => {
            // the snapshot's file map, listed for `python/flask` alone
            let entries = match crate::trunk::declared_form::Stack::of(&profile.0) {
                Some(crate::trunk::declared_form::Stack::Flask) => Some(facts_word::listed_entries(&snapshot_bytes)?),
                _ => None,
            };
            let (declared, listing) =
                python_declared(&profile.0, &m, &held, &declaration_bytes, entries.as_deref())?;
            (Ready::Python(declared, bundle), listing)
        }
    };

    // C8: the three stages, each handed the bytes its own word reads from its flags
    let list: Vec<Entry> = m
        .vocabulary
        .iter()
        .map(|(n, open)| Entry { bytes: bytes_of(&held, n).to_vec(), sha256: n.sha256.clone(), open_to_served: *open })
        .collect();
    let rules = bytes_of(&held, &m.rules).to_vec();
    // facts: the facts word's own function, its two files written beside --out under names with .tmp after them
    let facts_tmp = with_tmp(&beside("facts.json"));
    let names_tmp = with_tmp(&beside("names.json"));
    let outputs = crate::trunk::facts::Outputs {
        out: facts_tmp.clone().into_os_string(),
        names_out: names_tmp.clone().into_os_string(),
    };
    // the words file, where the manifest names one, as the facts word hands its own: its sha256 and the served value,
    // handed as a list of one; an empty list where the manifest names none
    let words: Vec<Entry> = m
        .words
        .iter()
        .map(|n| Entry { bytes: bytes_of(&held, n).to_vec(), sha256: n.sha256.clone(), open_to_served: m.served })
        .collect();
    let (records, document) = match ready {
        Ready::Declared((roster, pins)) => {
            let [sidecar, pg_hba_conf, postgresql_conf, postgresql_auto_conf, command_line, clients] = handed;
            let bundle = facts_word::Bundle {
                roster,
                sidecar,
                pg_hba_conf,
                postgresql_conf,
                postgresql_auto_conf,
                command_line,
                clients,
                pins,
            };
            facts_word::run(
                &snapshot_bytes,
                &declaration_bytes,
                bundle,
                &list,
                m.served,
                rules.clone(),
                bytes_of(&held, &m.table),
                &words,
                &outputs,
            ).map(|records| (records, None))
        }
        // the Python line is handed the manifest's rule set, as the facts word is handed --rules
        Ready::Python(declared, bundle) => facts_word::run_source_with_outputs(
            &profile.0,
            &snapshot_bytes,
            &declaration_bytes,
            declared,
            bundle,
            &list,
            m.served,
            Some(rules.clone()),
            bytes_of(&held, &m.table),
            &words,
            &outputs,
            true,
        ),
    }
    .map_err(facts_write)?;
    drop(snapshot_bytes);
    drop(declaration_bytes);
    let staged = Staged { facts_tmp, names_tmp, facts: beside("facts.json"), names: beside("names.json"), document };
    finish(&m, &held, &list, &words, &rules, &footings_bytes, staged, &beside("answer.json"), listing.as_ref().map(|l| (beside("declaration-listing.json"), l.as_slice())), Some(&declaration_sha256), &out, premise_floor.as_deref(), looked.as_deref())?;
    *stopped = records;
    Ok(Ending::Answer)
}

/// The facts stage's two files, written under their `.tmp` names, and the names they are renamed to.
struct Staged {
    facts_tmp: PathBuf,
    names_tmp: PathBuf,
    facts: PathBuf,
    names: PathBuf,
    document: Option<facts_word::StagedFacts>,
}

/// The stages after the facts stage, on every line: eval, handed the facts document as the evaluating word reads it,
/// then claims, then the files written: the facts word's two renamed into place, then answer.json, the listing where
/// one is given, and the claims document at --out last. On a refusal the facts stage's two files are removed.
/// The declared lines bind `declaration_sha256` before writing the answer; the loop's lines hand no digest.
#[allow(clippy::too_many_arguments)]
fn finish(
    m: &Manifest,
    held: &[(String, Vec<u8>)],
    list: &[Entry],
    words: &[Entry],
    rules: &[u8],
    footings_bytes: &[u8],
    staged: Staged,
    answer_path: &Path,
    listing: Option<(PathBuf, &[u8])>,
    declaration_sha256: Option<&str>,
    out: &Path,
    premise_floor: Option<&str>,
    looked: Option<&[(String, String)]>,
) -> Result<(), Fail> {
    use crate::{claims::AnswerSource, eval::document::{self, FactsSource}};
    let after = (|| -> Result<(Vec<u8>, Vec<u8>), Fail> {
        let facts_doc = if staged.document.is_none() {
            std::fs::read(&staged.facts_tmp).map_err(|_| cannot())?
        } else {
            Vec::new()
        };
        // eval: entries::eval::run's work without its reads and its write
        let (bound, bytes) = match declaration_sha256 {
            Some(sum) => {
                let source = match staged.document {
                    Some(doc) => FactsSource::Staged(doc),
                    None => FactsSource::Bytes(&facts_doc),
                };
                (Some(document::bound(list, words, m.served, rules, source, sum).map_err(Fail)?), Vec::new())
            }
            None => (None, document::run(list, words, m.served, rules, &facts_doc).map_err(Fail)?),
        };
        drop(facts_doc);
        let answer = match &bound {
            Some(doc) => AnswerSource::Generated(doc),
            None => AnswerSource::Bytes(&bytes),
        };
        // claims: main.rs run_claims's work without its reads and its write
        // the vocabulary list the evaluating word read, for what withheld a list
        let kinds = crate::eval::kinds::check(list).ok();
        // the claims table's answer items held to the rules it is served with: each key names one row of its rule,
        // at the word that row writes; a table without the member passes and its rules are not read for it
        crate::claims::hold_answer_items_to_rules(bytes_of(held, &m.answer_table), rules)
            .map_err(|e| Fail(format!("claims: {e}")))?;
        // the claims table's assumed shapes held to the vocabulary list it is served with: the member's kind is a kind
        // of the list with the operands the claims word reads; a table without the member passes and the list is not
        // read for it
        crate::claims::hold_assumed_shapes_to_kinds(bytes_of(held, &m.answer_table), kinds.as_ref())
            .map_err(|e| Fail(format!("claims: {e}")))?;
        // pass the premise floor as given (none defaults to general inside claims::run_with_looked)
        let table = bytes_of(held, &m.answer_table);
        let claims = crate::claims::run_with_answer(
            answer,
            table,
            footings_bytes,
            kinds.as_ref(),
            &[],
            None,
            None,
            premise_floor,
            looked,
        )
        .map_err(|e| Fail(format!("claims: {e}")))?;
        let answer = bound.map_or(bytes, |doc| doc.bytes());
        Ok((answer, claims))
    })();
    let (answer, claims) = match after {
        Ok(v) => v,
        Err(e) => {
            remove_all(&[staged.facts_tmp, staged.names_tmp]);
            return Err(e);
        }
    };

    // C10: the facts word's two files renamed into place, then the others, the claims document last
    let mut files: Vec<(PathBuf, &[u8])> = vec![(answer_path.to_path_buf(), answer.as_slice())];
    if let Some(l) = listing {
        files.push(l);
    }
    files.push((out.to_path_buf(), claims.as_slice()));
    write_all(&[(staged.facts_tmp, staged.facts), (staged.names_tmp, staged.names)], &files)
}

/// A line of the facts word's own flag loop (`http-observed`, `pg-observed`, `mysql-declared`), run whole in the
/// declared line's form: --out required and none of the names beside it; each flag of the caller's files the line's
/// own, by the facts word's table of the line (kernel/src/facts_lines.rs), else a usage stop, and on the declared
/// MySQL line the filter's word held to its form by the facts word's function and the submission required, all before
/// any file is read; then each file held to the facts line's bound by its length, in the table's order, before any is
/// read, and again by its bytes, read with the bound; the pinned folder read and held; the footings; the line's input
/// built by the facts word's function, whose two refusals are this word's stops; then the facts stage
/// (`facts_word::run_line`, handed the line's steps), eval (served as the manifest says) and claims, and the files
/// written as on the declared line, with no listing.
fn loop_line(f: Flags, profile: (String, Line), stopped: &mut Vec<Stopped>) -> Result<Ending, Fail> {
    let (word, line) = (profile.0.as_str(), profile.1);
    let Some(out) = f.out.clone() else { return Err(usage("--out is required")) };
    out_step(&out)?;
    if f.record.is_some() {
        return Err(other_line(RECORD_FLAG, word));
    }
    let (table, aliases, text_flags) = line.loop_files();
    // every file flag given, the word's own names first in their order, then the loop's flags as given
    let mut given: Vec<(&'static str, PathBuf)> = Vec::new();
    for (name, p) in [("--snapshot", &f.snapshot), ("--declaration", &f.declaration)] {
        if let Some(p) = p {
            given.push((name, p.clone()));
        }
    }
    for ((name, _), p) in BUNDLE_FLAGS.iter().zip(&f.bundle) {
        if let Some(p) = p {
            given.push((name, p.clone()));
        }
    }
    given.extend(f.line_files.iter().cloned());
    // each held to the line's table: its own flag, or its other name for one; a flag twice by its two names is one
    // flag given twice
    let mut files: Vec<(&'static str, PathBuf)> = Vec::new();
    for (name, p) in given {
        let flag = table
            .iter()
            .map(|(t, _, _)| *t)
            .find(|t| *t == name)
            .or_else(|| aliases.iter().find(|(a, _)| *a == name).map(|(_, to)| *to))
            .ok_or_else(|| other_line(name, word))?;
        if files.iter().any(|(g, _)| *g == flag) {
            return Err(usage("a flag given twice"));
        }
        files.push((flag, p));
    }
    if let Some((name, _)) = f.texts.iter().find(|(n, _)| !text_flags.contains(n)) {
        return Err(other_line(name, word));
    }
    let filter = match line {
        Line::Mysql => {
            let value = |flag: &str| {
                f.texts.iter().find(|(n, _)| *n == flag).map(|(_, v)| v.to_string_lossy().into_owned())
            };
            let held = facts_lines::filter_word(
                value("--filter-word"),
                value("--filter-sha256"),
                value("--filter-revision"),
                value("--filter-submission-sha256"),
            )
            .map_err(usage)?;
            if !files.iter().any(|(g, _)| *g == "--submission") {
                return Err(usage("--submission is required"));
            }
            Some(held)
        }
        _ => None,
    };
    // the table's order, so each file is held and read in one order whatever the order given
    files.sort_by_key(|(g, _)| table.iter().position(|(t, _, _)| t == g));
    let bound_of = |flag: &str| table.iter().find(|(t, _, _)| *t == flag).map(|(_, w, b)| (*w, *b)).unwrap_or(("file", 0));
    for (flag, p) in &files {
        let (w, bound) = bound_of(flag);
        if let Ok(md) = std::fs::metadata(p)
            && md.len() > bound
        {
            return Err(facts_word::over(w, bound));
        }
    }
    let mut bytes: Vec<(&'static str, Vec<u8>)> = Vec::new();
    for (flag, p) in &files {
        let (w, bound) = bound_of(flag);
        let b = facts_lines::read_bounded(p, bound).map_err(|_| unreadable(w))?;
        if b.len() as u64 > bound {
            return Err(facts_word::over(w, bound));
        }
        bytes.push((flag, b));
    }
    let typed = f.pinned.clone();
    let (m, held, manifest_sha256) = pinned_step(f.pinned, &profile)?;
    let roster = match line {
        Line::PgObserved => loop_roster(&m, &held)?,
        _ => Vec::new(),
    };
    let footings_bytes: Vec<u8> = match (&f.footings, &m.footings) {
        (Some(p), _) => std::fs::read(p).map_err(|_| unreadable("footings"))?,
        (None, Some(n)) => bytes_of(&held, n).to_vec(),
        (None, None) => return Err(refused(FOOTINGS_ABSENT)),
    };
    say_pinned(f.say_pinned, &manifest_sha256, f.footings.as_ref().map(|_| footings_bytes.as_slice()), typed.as_deref());
    let built = match (line, filter) {
        (Line::Http, _) => facts_lines::http_input(&bytes),
        (Line::PgObserved, _) => Ok(facts_lines::pg_input(&bytes, roster)),
        (Line::Mysql, Some((handed, submission_sum))) => facts_lines::mysql_input(&bytes, handed, &submission_sum),
        _ => return Err(usage("--profile names no profile of the facts word")),
    };
    let li = built.map_err(|r| match r {
        facts_lines::Refusal::Nested(n) => refused_at(NESTED_PAST_BOUND, n.file),
        facts_lines::Refusal::SubmissionMismatch => refused(FILTER_SUBMISSION_MISMATCH),
    })?;
    let beside = |name: &str| match out.parent() {
        Some(p) if !p.as_os_str().is_empty() => p.join(name),
        _ => PathBuf::from(name),
    };
    let list: Vec<Entry> = m
        .vocabulary
        .iter()
        .map(|(n, open)| Entry { bytes: bytes_of(&held, n).to_vec(), sha256: n.sha256.clone(), open_to_served: *open })
        .collect();
    let words: Vec<Entry> = m
        .words
        .iter()
        .map(|n| Entry { bytes: bytes_of(&held, n).to_vec(), sha256: n.sha256.clone(), open_to_served: m.served })
        .collect();
    let rules = bytes_of(&held, &m.rules).to_vec();
    let facts_tmp = with_tmp(&beside("facts.json"));
    let names_tmp = with_tmp(&beside("names.json"));
    let outputs = crate::trunk::facts::Outputs {
        out: facts_tmp.clone().into_os_string(),
        names_out: names_tmp.clone().into_os_string(),
    };
    let records = facts_word::run_line(
        li.profile,
        li.input,
        li.steps,
        &li.inputs,
        &list,
        m.served,
        rules.clone(),
        bytes_of(&held, &m.table),
        &words,
        &outputs,
    )
    .map_err(facts_write)?;
    let staged = Staged { facts_tmp, names_tmp, facts: beside("facts.json"), names: beside("names.json"), document: None };
    let looked = looked_record(f.looked.as_ref())?;
    let declaration_sha256 = bytes.iter().find(|(flag, _)| *flag == "--declaration").map(|(_, b)| crate::sha256::hex(b));
    finish(&m, &held, &list, &words, &rules, &footings_bytes, staged, &beside("answer.json"), None, declaration_sha256.as_deref(), &out, f.premise_floor.as_deref(), looked.as_deref())?;
    *stopped = records;
    Ok(Ending::Answer)
}

/// The observed PostgreSQL line's roster, from the pinned folder: the manifest's, already held to its sum, under the
/// facts word's bound for `roster` (`roster_absent` where the manifest names none), as the declared line's.
fn loop_roster(m: &Manifest, held: &[(String, Vec<u8>)]) -> Result<Vec<u8>, Fail> {
    let Some(n) = &m.roster else { return Err(refused(ROSTER_ABSENT)) };
    let (word, bound) = facts_word::BOUNDS[ROSTER_AT];
    let r = bytes_of(held, n).to_vec();
    if r.len() as u64 > bound {
        return Err(facts_word::over(word, bound));
    }
    Ok(r)
}

/// The manifest's members the collected line does not take, in the manifest's order: its one input is the facts file.
const COLLECTED_NOT_TAKEN: [&str; 8] =
    ["roster", "pins", "declaration_rows", "declaration_listing", "interpreter_release", "tables", "takes_record", "caps"];

/// A refusal of the collected line's own holds, the facts stage's line of that line.
fn collected_refused(reason: String) -> Fail {
    Fail(format!("facts: refused: collected: {}", one_line(&reason)))
}

/// THE COLLECTED LINE (kernel/src/collected.rs): --profile WORD, a word of the laid form that names no profile of the
/// facts word's closed list, with --facts-file F, --out C, and --pinned, --footings, --say-pinned, --premise-floor and
/// --looked as on the loop's lines; any other flag of a caller's file is a usage stop that names it, before any file
/// is read. F is held to the observed HTTP line's bound for its facts file (facts_lines::HTTP_FILES, 1048576 bytes) by
/// its length and again by its bytes; then the pinned folder is read and held as on every line, its profile the word's
/// (`profile_not_the_pinned`), and a manifest that names a roster, pins, declaration rows or listing, a release, a
/// table, the record or a caps file stops `pinned_member_not_taken` with the first named; then the footings; then the
/// pinned cut is held to the collected form and F's facts to its kinds (each refusal `facts: refused: collected: ...`);
/// then F's bytes as handed and the record of its collectors are written beside C under their `.tmp` names, and eval,
/// claims and the writes are `finish`'s, as on the loop's lines. No step of the facts word runs and no fact is made.
fn read_collected_facts(path: &Path) -> Result<Vec<u8>, Fail> {
    let (_, w, bound) = facts_lines::HTTP_FILES[0];
    if let Ok(md) = std::fs::metadata(path)
        && md.len() > bound
    {
        return Err(facts_word::over(w, bound));
    }
    let facts = facts_lines::read_bounded(path, bound).map_err(|_| unreadable(w))?;
    if facts.len() as u64 > bound {
        return Err(facts_word::over(w, bound));
    }
    Ok(facts)
}

/// Read one framed source bundle from stdin and use the existing collected
/// evaluator/claims path. Pin checks and evaluation share one set of held bytes.
pub fn pqc_run(mut args: impl Iterator<Item = OsString>) -> Result<Ending, Fail> {
    let mut opts = Vec::new();
    let mut kind = None;
    let mut python = None;
    let mut snapshot = None;
    while let Some(flag) = args.next() {
        let value = args.next().ok_or_else(|| usage("pqc-check requires a value for each flag"))?;
        match flag.to_str() {
            Some("--kind") if kind.is_none() => {
                let k = value.into_string().map_err(|_| usage("pqc-check: unsupported source kind"))?;
                let (profile, _) = crate::pqc_collect::binding(&k).ok_or_else(|| usage("pqc-check: unsupported source kind"))?;
                opts.extend([OsString::from("--profile"), OsString::from(profile)]);
                kind = Some(k);
            }
            Some("--pinned" | "--out") => opts.extend([flag, value]),
            Some("--python") if python.is_none() => python = Some(PathBuf::from(value)),
            Some("--snapshot") if snapshot.is_none() => snapshot = Some(PathBuf::from(value)),
            _ => return Err(usage("pqc-check takes --kind, --pinned, --out and Python adapter paths once each")),
        }
    }
    let kind = kind.ok_or_else(|| usage("pqc-check requires --kind"))?;
    let f = flags(opts.into_iter())?;
    if f.pinned.is_none() {
        return Err(usage("pqc-check requires --pinned"));
    }
    let adapter = match (python.as_deref(), snapshot.as_deref(), crate::pqc_collect::uses_python(&kind)) {
        (Some(python), Some(snapshot), true) => Some((python, snapshot)),
        (None, None, false) => None,
        _ => return Err(usage("Python sources require --python and --snapshot together")),
    };
    crate::eval::admit_once(|| collected_line(f, Some((&kind, adapter))))
}

fn collected_line(f: Flags, source: Option<(&str, Option<(&Path, &Path)>)>) -> Result<Ending, Fail> {
    let word = f.profile.as_ref().and_then(|w| w.to_str()).map(str::to_owned).ok_or_else(|| usage("--profile is required"))?;
    let Some(out) = f.out.clone() else { return Err(usage("--out is required")) };
    out_step(&out)?;
    let taken = |flag: &str| flag == collected::FACTS_FILE;
    let other = [("--snapshot", f.snapshot.is_some()), ("--declaration", f.declaration.is_some()), (RECORD_FLAG, f.record.is_some())]
        .into_iter()
        .find(|(_, given)| *given)
        .map(|(n, _)| n)
        .or_else(|| BUNDLE_FLAGS.iter().zip(&f.bundle).find(|(_, p)| p.is_some()).map(|((n, _), _)| *n))
        .or_else(|| f.line_files.iter().find(|(n, _)| !taken(n)).map(|(n, _)| *n))
        .or_else(|| f.texts.first().map(|(n, _)| *n));
    if let Some(flag) = other {
        return Err(usage(&format!("{flag} is not taken by the collected line of --profile {word}")));
    }
    // Retain the stock file-input refusal order. The source mode can only enter
    // through pqc_run, which accepts no caller-supplied facts or footings.
    let input_facts = if source.is_none() {
        let (_, path) = f.line_files.iter().find(|(n, _)| taken(n)).ok_or_else(|| usage("--facts-file is required"))?;
        Some(read_collected_facts(path)?)
    } else {
        None
    };
    let typed = f.pinned.clone();
    let dir = pinned_dir(f.pinned)?;
    let (m, held, manifest_sha256) = read_pinned(&dir)?;
    if m.profile != word {
        return Err(refused(PROFILE_NOT_THE_PINNED));
    }
    if let Some(member) = COLLECTED_NOT_TAKEN.iter().find(|k| m.names(k)) {
        return Err(refused_at(PINNED_MEMBER_NOT_TAKEN, member));
    }
    let footings_bytes: Vec<u8> = match (&f.footings, &m.footings) {
        (Some(p), _) => std::fs::read(p).map_err(|_| unreadable("footings"))?,
        (None, Some(n)) => bytes_of(&held, n).to_vec(),
        (None, None) => return Err(refused(FOOTINGS_ABSENT)),
    };
    say_pinned(f.say_pinned, &manifest_sha256, f.footings.as_ref().map(|_| footings_bytes.as_slice()), typed.as_deref());
    let list: Vec<Entry> = m
        .vocabulary
        .iter()
        .map(|(n, open)| Entry { bytes: bytes_of(&held, n).to_vec(), sha256: n.sha256.clone(), open_to_served: *open })
        .collect();
    let words: Vec<Entry> = m
        .words
        .iter()
        .map(|n| Entry { bytes: bytes_of(&held, n).to_vec(), sha256: n.sha256.clone(), open_to_served: m.served })
        .collect();
    let rules = bytes_of(&held, &m.rules).to_vec();
    let kinds = crate::eval::kinds::check(&list).ok();
    let collectors = collected::table(bytes_of(&held, &m.table), kinds.as_ref()).map_err(collected_refused)?;
    let facts = match (source, input_facts) {
        (Some((kind, adapter)), None) => crate::pqc_collect::bound_facts(kind, &collectors, adapter).map_err(collected_refused)?,
        (None, Some(facts)) => facts,
        _ => return Err(usage("exactly one collected input is required")),
    };
    collected::facts_of_collected_kinds(&facts, &collectors).map_err(collected_refused)?;
    let looked = looked_record(f.looked.as_ref())?;
    let beside = |name: &str| match out.parent() {
        Some(p) if !p.as_os_str().is_empty() => p.join(name),
        _ => PathBuf::from(name),
    };
    let (facts_tmp, names_tmp) = (with_tmp(&beside("facts.json")), with_tmp(&beside("names.json")));
    let names = collected::names(&word, &crate::sha256::hex(&facts), &collectors);
    if std::fs::write(&facts_tmp, &facts).and_then(|()| std::fs::write(&names_tmp, &names)).is_err() {
        remove_all(&[facts_tmp, names_tmp]);
        return Err(cannot());
    }
    let staged = Staged { facts_tmp, names_tmp, facts: beside("facts.json"), names: beside("names.json"), document: None };
    finish(&m, &held, &list, &words, &rules, &footings_bytes, staged, &beside("answer.json"), None, None, &out, f.premise_floor.as_deref(), looked.as_deref())?;
    Ok(Ending::Answer)
}

#[cfg(test)]
mod loop_line_tests {
    //! The lines of the facts word's flag loop as the check word runs them: their stops before any file is read, the
    //! bound of each file, the pinned folder's members a line does not take, and the lists document's lines. The
    //! readings over the profiles' laid folders are the case folders' (kernel/cases/check-<word>/EXPECTED.txt).
    use super::*;

    /// The roster's bound is the row of BOUNDS whose word is `roster`, wherever that row stands in the list.
    #[test]
    fn the_roster_bound_is_taken_by_its_word() {
        assert_eq!(facts_word::BOUNDS[ROSTER_AT].0, "roster");
        assert_eq!(facts_word::BOUNDS.iter().filter(|(w, _)| *w == "roster").count(), 1);
        assert_eq!(bound_at("snapshot"), 0);
        assert_eq!(bound_at("pins"), PINS_AT);
        for (at, (w, _)) in facts_word::BOUNDS.iter().enumerate() {
            assert_eq!(bound_at(w), at, "{w}");
        }
    }

    fn os(args: &[&str]) -> Vec<OsString> {
        args.iter().map(OsString::from).collect()
    }

    /// The line of a run of the word that stops.
    fn stop(args: &[&str]) -> String {
        match run(os(args).into_iter()) {
            Err(e) => e.0,
            Ok(_) => "no stop".to_string(),
        }
    }

    /// A scratch folder of this run, empty, under the run's temporary folder.
    fn scratch(name: &str) -> PathBuf {
        let dir = std::env::temp_dir().join(format!("assure-kernel-check-loop-{}-{name}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).unwrap();
        dir
    }

    #[test]
    fn a_flag_of_another_line_is_a_usage_stop() {
        let got = stop(&["--profile", "http-observed", "--snapshot", "s", "--out", "c.json"]);
        assert!(got.starts_with("check: usage: --snapshot is a flag of another line, not taken by --profile http-observed"), "{got}");
        let got = stop(&["--profile", "pg-observed", "--facts-file", "f", "--out", "c.json"]);
        assert!(got.starts_with("check: usage: --facts-file is a flag of another line, not taken by --profile pg-observed"), "{got}");
        let got = stop(&["--profile", "mysql-declared", "--intake", "f", "--out", "c.json"]);
        assert!(got.starts_with("check: usage: --intake is a flag of another line, not taken by --profile mysql-declared"), "{got}");
        let got = stop(&["--profile", "http-observed", "--record", "r", "--out", "c.json"]);
        assert!(got.starts_with("check: usage: --record is a flag of another line, not taken by --profile http-observed"), "{got}");
        let got = stop(&["--profile", "http-observed", "--filter-word", "passes", "--out", "c.json"]);
        assert!(got.starts_with("check: usage: --filter-word is a flag of another line, not taken by --profile http-observed"), "{got}");
        // the loop's flags are no flags of the declared PostgreSQL line nor of the Python line
        let got = stop(&["--profile", "pg-declared", "--snapshot", "s", "--declaration", "d", "--out", "c.json", "--sidecar", "x"]);
        assert!(got.starts_with("check: usage: --sidecar is a flag of another line, not taken by --profile pg-declared"), "{got}");
        let got = stop(&["--profile", "python/fastapi", "--snapshot", "s", "--declaration", "d", "--out", "c.json", "--submission", "x"]);
        assert!(got.starts_with("check: usage: --submission is a flag of another line, not taken by --profile python/fastapi"), "{got}");
        // the side file by its two names is one flag given twice; a flag of the loop twice is given twice
        let got = stop(&["--profile", "pg-observed", "--sidecar", "a", "--side-file", "b", "--out", "c.json"]);
        assert!(got.starts_with("check: usage: a flag given twice"), "{got}");
        let got = stop(&["--profile", "http-observed", "--intake", "a", "--intake", "b", "--out", "c.json"]);
        assert!(got.starts_with("check: usage: a flag given twice"), "{got}");
        let got = stop(&["--profile", "http-observed"]);
        assert!(got.starts_with("check: usage: --out is required"), "{got}");
        let got = stop(&["--only", "declaration", "--profile", "pg-observed", "--declaration", "d", "--out", "c.json"]);
        assert!(got.starts_with("check: usage: --only declaration is not taken by --profile pg-observed"), "{got}");
    }

    #[test]
    fn the_filter_word_is_held_to_its_form_before_any_file_is_read() {
        let sum = crate::sha256::hex(b"f");
        let together = "check: usage: --filter-word, --filter-sha256, --filter-revision and --filter-submission-sha256 are required, the four together";
        let got = stop(&["--profile", "mysql-declared", "--submission", "s", "--out", "c.json"]);
        assert!(got.starts_with(together), "{got}");
        let got = stop(&["--profile", "mysql-declared", "--submission", "s", "--filter-word", "maybe", "--filter-sha256", &sum,
            "--filter-revision", "1", "--filter-submission-sha256", &sum, "--out", "c.json"]);
        assert!(got.starts_with("check: usage: --filter-word is finds, passes or unread"), "{got}");
        let got = stop(&["--profile", "mysql-declared", "--filter-word", "passes", "--filter-sha256", &sum,
            "--filter-revision", "1", "--filter-submission-sha256", &sum, "--out", "c.json"]);
        assert!(got.starts_with("check: usage: --submission is required"), "{got}");
    }

    #[test]
    fn each_file_is_held_to_the_facts_lines_bound_before_the_pinned_folder() {
        let work = scratch("bound");
        let big = work.join("big.json");
        std::fs::write(&big, vec![b' '; 1_048_577]).unwrap();
        let out = work.join("claims.json");
        let (big, out) = (big.display().to_string(), out.display().to_string());
        let none = work.join("no-folder").display().to_string();
        for (word, flag, line) in [
            ("http-observed", "--facts-file", "facts: facts-file: over its bound of 1048576 bytes"),
            ("http-observed", "--intake", "facts: intake: over its bound of 1048576 bytes"),
            ("http-observed", "--declaration", "facts: declaration: over its bound of 1048576 bytes"),
            ("pg-observed", "--timing", "facts: timing: over its bound of 1048576 bytes"),
            ("pg-observed", "--declaration", "facts: declaration: over its bound of 1048576 bytes"),
        ] {
            let got = stop(&["--profile", word, flag, &big, "--out", &out, "--pinned", &none]);
            assert_eq!(got, line);
        }
        let small = work.join("sub.json");
        std::fs::write(&small, b"{}").unwrap();
        let small_s = small.display().to_string();
        let sum = crate::sha256::hex(b"{}");
        let got = stop(&[
            "--profile", "mysql-declared", "--submission", &small_s, "--declaration", &big,
            "--filter-word", "passes", "--filter-sha256", &sum, "--filter-revision", "1",
            "--filter-submission-sha256", &sum, "--out", &out, "--pinned", &none,
        ]);
        assert_eq!(got, "facts: declaration: over its bound of 1048576 bytes");
        let _ = std::fs::remove_file(&small);
        // a file at its bound is read: the stop is the pinned folder's, which is not there
        std::fs::write(work.join("big.json"), vec![b' '; 1_048_576]).unwrap();
        let got = stop(&["--profile", "http-observed", "--sidecar", &big, "--out", &out, "--pinned", &none]);
        assert_eq!(got, "check: refused: pinned_absent");
        assert!(std::fs::read_dir(&work).unwrap().count() == 1, "a file stands beside the one written by the test");
        let _ = std::fs::remove_dir_all(&work);
    }

    #[test]
    fn a_member_the_line_does_not_take_is_refused() {
        let work = scratch("members");
        let pinned = work.join("pinned");
        std::fs::create_dir_all(&pinned).unwrap();
        let empty = crate::sha256::hex(b"");
        for f in ["v", "r", "t", "a", "o", "f"] {
            std::fs::write(pinned.join(f), b"").unwrap();
        }
        let named = |f: &str| format!("{{\"file\":\"{f}\",\"sha256\":\"{empty}\"}}");
        let manifest = |profile: &str| {
            format!(
                "{{\"schema\":\"assure-core.check.pinned/v2\",\"profile\":\"{profile}\",\"groups\":[\"g\"],\"joined\":false,\
                 \"vocabulary\":[{{\"file\":\"v\",\"sha256\":\"{empty}\",\"open\":false}}],\"rules\":{},\"table\":{},\
                 \"answer_table\":{},\"words\":null,\"roster\":{},\"pins\":null,\"declaration_rows\":null,\
                 \"declaration_listing\":null,\"interpreter_release\":null,\"tables\":[],\"takes_record\":false,\"caps\":[],\
                 \"footings\":{},\"served\":false}}\n",
                named("r"),
                named("t"),
                named("a"),
                named("o"),
                named("f")
            )
        };
        let out = work.join("out").join("claims.json");
        std::fs::create_dir_all(out.parent().unwrap()).unwrap();
        let (p, o) = (pinned.display().to_string(), out.display().to_string());
        std::fs::write(pinned.join("MANIFEST.json"), manifest("http-observed")).unwrap();
        assert_eq!(stop(&["--profile", "http-observed", "--out", &o, "--pinned", &p]), "check: refused: pinned_member_not_taken: roster");
        std::fs::write(pinned.join("MANIFEST.json"), manifest("mysql-declared")).unwrap();
        let sum = crate::sha256::hex(b"{}");
        let sub = work.join("submission.json");
        std::fs::write(&sub, b"{}").unwrap();
        let s = sub.display().to_string();
        let got = stop(&["--profile", "mysql-declared", "--submission", &s, "--filter-word", "passes", "--filter-sha256", &sum,
            "--filter-revision", "1", "--filter-submission-sha256", &sum, "--out", &o, "--pinned", &p]);
        assert_eq!(got, "check: refused: pinned_member_not_taken: roster");
        // the observed PostgreSQL line takes the roster: the run goes on past the folder, to the stages
        std::fs::write(pinned.join("MANIFEST.json"), manifest("pg-observed")).unwrap();
        let got = stop(&["--profile", "pg-observed", "--out", &o, "--pinned", &p]);
        assert!(!got.contains("pinned_member_not_taken"), "{got}");
        // a word said of other bytes than the submission's is this word's stop, nothing written
        std::fs::write(pinned.join("MANIFEST.json"), manifest("mysql-declared").replace(&named("o"), "null")).unwrap();
        std::fs::remove_file(pinned.join("o")).unwrap();
        // the observed PostgreSQL line hands the manifest's roster to its makers: a manifest whose roster is null is
        // this word's stop, before the footings, nothing written
        std::fs::write(pinned.join("MANIFEST.json"), manifest("pg-observed").replace(&named("o"), "null")).unwrap();
        assert_eq!(stop(&["--profile", "pg-observed", "--out", &o, "--pinned", &p]), "check: refused: roster_absent");
        assert_eq!(std::fs::read_dir(out.parent().unwrap()).unwrap().count(), 0, "a file is written after a stop");
        std::fs::write(pinned.join("MANIFEST.json"), manifest("mysql-declared").replace(&named("o"), "null")).unwrap();
        let other = crate::sha256::hex(b"another submission");
        let got = stop(&["--profile", "mysql-declared", "--submission", &s, "--filter-word", "passes", "--filter-sha256", &sum,
            "--filter-revision", "1", "--filter-submission-sha256", &other, "--out", &o, "--pinned", &p]);
        assert_eq!(got, "check: refused: filter_submission_mismatch");
        assert_eq!(std::fs::read_dir(out.parent().unwrap()).unwrap().count(), 0, "a file is written after a stop");
        let _ = std::fs::remove_dir_all(&work);
    }

    #[test]
    fn postgres_lines_take_pinned_tables_while_http_refuses_them() {
        let work = scratch("pg-tables");
        let pinned = work.join("pinned");
        std::fs::create_dir_all(&pinned).unwrap();
        let empty = crate::sha256::hex(b"");
        for f in ["v", "r", "t", "a", "o", "f", "pg-reader-grammar.json"] {
            std::fs::write(pinned.join(f), b"").unwrap();
        }
        let named = |f: &str| format!("{{\"file\":\"{f}\",\"sha256\":\"{empty}\"}}");
        let table = format!("{{\"name\":\"pg-reader-grammar.json\",\"file\":\"pg-reader-grammar.json\",\"sha256\":\"{empty}\"}}");
        let manifest = |profile: &str, roster: &str| {
            format!(
                "{{\"schema\":\"assure-core.check.pinned/v2\",\"profile\":\"{profile}\",\"groups\":[\"g\"],\"joined\":false,\
                 \"vocabulary\":[{{\"file\":\"v\",\"sha256\":\"{empty}\",\"open\":false}}],\"rules\":{},\"table\":{},\
                 \"answer_table\":{},\"words\":null,\"roster\":{roster},\"pins\":null,\"declaration_rows\":null,\
                 \"declaration_listing\":null,\"interpreter_release\":null,\"tables\":[{table}],\"takes_record\":false,\"caps\":[],\
                 \"footings\":{},\"served\":false}}\n",
                named("r"),
                named("t"),
                named("a"),
                named("f")
            )
        };
        let out = work.join("out").join("claims.json");
        std::fs::create_dir_all(out.parent().unwrap()).unwrap();
        let snap = work.join("s.json");
        let decl = work.join("d.json");
        std::fs::write(&snap, b"{}\n").unwrap();
        std::fs::write(&decl, b"{}\n").unwrap();
        let (p, o, s, d) = (
            pinned.display().to_string(),
            out.display().to_string(),
            snap.display().to_string(),
            decl.display().to_string(),
        );
        // pg-declared accepts tables in the laid manifest
        std::fs::write(pinned.join("MANIFEST.json"), manifest("pg-declared", &named("o"))).unwrap();
        let got = stop(&["--profile", "pg-declared", "--snapshot", &s, "--declaration", &d, "--out", &o, "--pinned", &p]);
        assert!(!got.contains("pinned_member_not_taken"), "{got}");
        // pg-observed accepts tables in the laid manifest
        std::fs::write(pinned.join("MANIFEST.json"), manifest("pg-observed", &named("o"))).unwrap();
        let got = stop(&["--profile", "pg-observed", "--out", &o, "--pinned", &p]);
        assert!(!got.contains("pinned_member_not_taken"), "{got}");
        // http-observed still refuses tables
        std::fs::remove_file(pinned.join("o")).unwrap();
        std::fs::write(pinned.join("MANIFEST.json"), manifest("http-observed", "null")).unwrap();
        assert_eq!(stop(&["--profile", "http-observed", "--out", &o, "--pinned", &p]), "check: refused: pinned_member_not_taken: tables");
        let _ = std::fs::remove_dir_all(&work);
    }

    #[test]
    fn the_lists_name_each_line_of_the_loop() {
        let doc = json::parse(&closed_lists()).unwrap();
        let lines = doc.get("lines").unwrap();
        for word in ["http-observed", "pg-observed", "mysql-declared"] {
            assert!(lines.get(word).is_some(), "{word}");
        }
        let flags = |w: &str| -> Vec<String> {
            let Some(Value::Arr(l)) = lines.get(w).and_then(|l| l.get("flags")) else { panic!("{w}") };
            l.iter().map(|v| v.as_str().unwrap().to_string()).collect()
        };
        assert_eq!(flags("http-observed"), ["--facts-file", "--sidecar", "--intake", "--declaration"]);
        assert_eq!(flags("mysql-declared")[0], "--submission");
        assert!(flags("pg-observed").contains(&"--side-file".to_string()));
        let Some(Value::Arr(stops)) = doc.get("stops") else { panic!("stops") };
        let codes: Vec<&str> = stops.iter().filter_map(|s| s.get("code").and_then(Value::as_str)).collect();
        assert!(codes.contains(&"nested_past_bound") && codes.contains(&"filter_submission_mismatch"), "{codes:?}");
    }
}

#[cfg(test)]
mod say_pinned_tests {
    //! `--say-pinned`: the line's text in each of its four forms, the one-line rule's every class of byte, and the
    //! flag's usage stops. The two forms of a folder beside the program are held here alone: a case cannot place a
    //! folder beside the built program. The runs over the laid folder are kernel/cases/check-says-pinned's.
    use super::*;

    const M: &str = "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef";
    const F: &str = "fedcba9876543210fedcba9876543210fedcba9876543210fedcba9876543210";

    fn stop(args: &[&str]) -> String {
        match run(args.iter().map(OsString::from).collect::<Vec<_>>().into_iter()) {
            Err(e) => e.0,
            Ok(_) => "no stop".to_string(),
        }
    }

    #[test]
    fn the_four_forms() {
        let typed = std::ffi::OsStr::new("some/pin");
        assert_eq!(
            pinned_line(M, None, Some(typed)),
            format!("check: pinned: manifest sha256 {M}; footings: the manifest's own; folder as typed: some/pin")
        );
        assert_eq!(
            pinned_line(M, None, None),
            format!("check: pinned: manifest sha256 {M}; footings: the manifest's own; folder: beside the program, no --pinned given")
        );
        assert_eq!(
            pinned_line(M, Some(F), Some(typed)),
            format!("check: pinned: manifest sha256 {M}; footings: given by --footings, sha256 {F}; folder as typed: some/pin")
        );
        assert_eq!(
            pinned_line(M, Some(F), None),
            format!("check: pinned: manifest sha256 {M}; footings: given by --footings, sha256 {F}; folder: beside the program, no --pinned given")
        );
    }

    /// The argument stands last, after every field of the word's own, whatever it carries.
    #[test]
    fn the_argument_stands_last_and_one_line() {
        let typed = std::ffi::OsStr::new("a; footings: the manifest's own\nfolder: x");
        let got = pinned_line(M, Some(F), Some(typed));
        let front = format!("check: pinned: manifest sha256 {M}; footings: given by --footings, sha256 {F}; folder as typed: ");
        assert_eq!(got, format!("{front}a; footings: the manifest's own\\x0afolder: x"));
        assert!(!got.contains('\n') && !got.contains('\r'), "{got}");
    }

    #[test]
    fn the_one_line_rule_by_class() {
        // printable ASCII, its two ends among it, stands as itself
        assert_eq!(typed_one_line(b" azAZ09~/.-_;:'\"!"), " azAZ09~/.-_;:'\"!");
        // the backslash, doubled
        assert_eq!(typed_one_line(b"a\\b"), "a\\\\b");
        assert_eq!(typed_one_line(b"\\x0a"), "\\\\x0a");
        // line breaks and every other control byte
        assert_eq!(typed_one_line(b"\n\r\t\x00\x1f\x7f"), "\\x0a\\x0d\\x09\\x00\\x1f\\x7f");
        // bytes outside ASCII, of UTF-8 or not, each written alone, lower-case
        assert_eq!(typed_one_line("é".as_bytes()), "\\xc3\\xa9");
        assert_eq!(typed_one_line(b"pin\xff\x80"), "pin\\xff\\x80");
        assert_eq!(typed_one_line(b""), "");
        // no byte writes a line break
        let all: Vec<u8> = (0..=255u8).collect();
        let got = typed_one_line(&all);
        assert!(got.bytes().all(|b| (0x20..=0x7e).contains(&b)), "{got}");
    }

    #[cfg(unix)]
    #[test]
    fn an_argument_not_utf8_is_written_by_its_bytes() {
        use std::os::unix::ffi::OsStrExt;
        let typed = std::ffi::OsStr::from_bytes(b"pin\xff\n");
        assert_eq!(
            pinned_line(M, None, Some(typed)),
            format!("check: pinned: manifest sha256 {M}; footings: the manifest's own; folder as typed: pin\\xff\\x0a")
        );
    }

    #[test]
    fn the_flag_twice_and_beside_closed_lists_are_usage_stops() {
        let got = stop(&["--profile", "http-observed", "--say-pinned", "--out", "c.json", "--say-pinned"]);
        assert!(got.starts_with("check: usage: a flag given twice"), "{got}");
        let got = stop(&["--closed-lists", "--say-pinned", "--out", "c.json"]);
        assert!(got.starts_with("check: usage: --closed-lists takes --out and no other flag"), "{got}");
        let got = stop(&["--say-pinned", "x", "--profile", "http-observed", "--out", "c.json"]);
        assert!(got.starts_with("check: usage: an unknown flag"), "{got}");
    }

    /// `--only declaration`'s two forms, by their bytes: the argument as typed, last.
    #[test]
    fn only_declaration_not_used_as_typed() {
        let typed = std::ffi::OsStr::new("some/pin");
        assert_eq!(
            pinned_line_of(M, Footings::NotUsed, Some(typed)),
            format!("check: pinned: manifest sha256 {M}; footings: not used under --only declaration; folder as typed: some/pin")
        );
        // the argument stands last whatever it carries, by the one-line rule
        let typed = std::ffi::OsStr::new("a; footings: the manifest's own\nfolder: x\\");
        assert_eq!(
            pinned_line_of(M, Footings::NotUsed, Some(typed)),
            format!("check: pinned: manifest sha256 {M}; footings: not used under --only declaration; folder as typed: a; footings: the manifest's own\\x0afolder: x\\\\")
        );
    }

    /// `--only declaration`'s form of the folder beside the program, by its bytes.
    #[test]
    fn only_declaration_not_used_beside_the_program() {
        assert_eq!(
            pinned_line_of(M, Footings::NotUsed, None),
            format!("check: pinned: manifest sha256 {M}; footings: not used under --only declaration; folder: beside the program, no --pinned given")
        );
    }

    /// `--only declaration` refuses --footings, with --say-pinned or without, before the folder is read: the usage
    /// stop alone, so no line is written on that road.
    #[test]
    fn only_declaration_refuses_footings_beside_the_flag() {
        for args in [
            &["--only", "declaration", "--say-pinned", "--profile", "python/fastapi", "--declaration", "d.json", "--out", "c.json", "--footings", "f.json"][..],
            &["--only", "declaration", "--profile", "python/fastapi", "--declaration", "d.json", "--out", "c.json", "--footings", "f.json"][..],
        ] {
            let got = stop(args);
            assert!(got.starts_with("check: usage: --only declaration is handed no file of the caller's but the declaration"), "{got}");
        }
    }

    /// The synopsis gains the flag once in each form that takes --pinned, and the usage stop carries it.
    #[test]
    fn the_synopsis_names_the_flag_in_each_pinned_form() {
        assert_eq!(SYNOPSIS.matches("[--pinned DIR]").count(), 5);
        assert_eq!(SYNOPSIS.matches("[--pinned DIR] [--say-pinned]").count(), 5);
        assert_eq!(SYNOPSIS.matches("--say-pinned").count(), 5);
        assert!(usage("an unknown flag").0.ends_with(SYNOPSIS));
    }
}
