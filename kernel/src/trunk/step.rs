//! The two shared types of fact-making: what a step is handed and what it returns, and the entry of a language's or a
//! profile's list of steps. A step is one function from the first to the second and holds no state between calls. It
//! is handed shared references only, so by the types it reads what it is handed and changes none of it: not the input,
//! not the checked list, not the caps and not a fact an earlier step made.
//!
//! A made fact is its kind, its status and its operands' values in the kind's declared order. It carries no id and no
//! producer, and a gap carries no index: the gap kind's `index` operand is not among its values. The driver gives the
//! ids, numbers the gaps and names the producer once, over the finished document (driver.rs).

use std::cell::OnceCell;
use std::collections::BTreeMap;

use crate::eval::kinds::{KindDecl, KindList, OperandType, Sort};
use crate::eval::types::Reason;
use crate::json::{self, Value};
use crate::k2::Loaded;
use crate::sha256;

/// A file of the input that is not required: handed with its bytes, or not handed. A file not handed is this value,
/// never an empty file.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Optional {
    Handed(Vec<u8>),
    NotHanded,
}

/// The declared PostgreSQL profile's input, one member a file, each as the entry hands it (the entry is another
/// unit's). The members are the files the eight kinds of the profile's first requirement read (the steps of pd/mod.rs,
/// `STEPS`); the files of a later kind are later members of this type.
#[derive(Clone, Debug)]
pub struct PdInput {
    /// The collector's snapshot of the server's catalogue (required).
    pub snapshot: Vec<u8>,
    /// The customer's declaration (required).
    pub declaration: Vec<u8>,
    /// Our pinned roster of the built-in role names by major, the file pd.b67p_m7_roster is made from (required). The
    /// entry hands it by a flag with its sha256 and holds the bytes to that sha256; the maker does not.
    pub roster: Vec<u8>,
    /// The collection's sidecar file.
    pub sidecar: Optional,
    /// The raw access file, `raw/pg_hba.conf`.
    pub pg_hba_conf: Optional,
    /// The raw settings file, `raw/postgresql.conf`.
    pub postgresql_conf: Optional,
    /// The raw settings file the server writes itself, `raw/postgresql.auto.conf`.
    pub postgresql_auto_conf: Optional,
    /// The server's command line, `raw/command_line.json` (the owner-rights group's pd.function reads it).
    pub command_line: Optional,
    /// The customer's client channels, `raw/clients.json` (the TLS group's pd.tls_channel reads it).
    pub clients: Optional,
    /// Our pinned table of the row-command letters by major, a file of ours that the entry hands at its sum, never a
    /// file of the bundle (the row security group's pd.rls_doc and pd.rls_pin_letter read it).
    pub pins: Optional,
}

/// The declared MySQL profile's input, as the entry hands it (the entry is another unit's): the one file the
/// profile's six kinds read (the steps of my/mod.rs, `STEPS`), and the typed word the entry hands with it. The files
/// of a later kind are later members of this type.
#[derive(Clone, Debug)]
pub struct MyInput {
    /// The listing document, `raw/submission.json` (required).
    pub submission: Vec<u8>,
    /// The shared filter's word on the submission, as the entry hands it (required).
    pub word: HandedWord,
}

/// The shared filter's word on the submission: a scan at a step before any maker. The entry holds the word to the
/// submission's bytes: it is handed the sum the filter's word file records for the submission it judged
/// (`--filter-submission-sha256`) and refuses the word where that sum is not the sha256 of the submission's bytes
/// (kernel/src/facts_lines.rs). The filter file's own sum (`--filter-sha256`) is held to its form only and handed
/// through: the intake fact copies it (my/intake.rs), the claim shows it as stated (the claims table's `stated` item
/// for the subject host.filter, which turns no claim), and nothing holds it to a file yet. The work owed is an `under`
/// item for host.filter naming the filter premise, once the folder tool judges a line's releases per subject. The
/// entry hands the word typed; the maker parses no word file and reads no flag. The submission's sum is the entry's
/// to hold and is no member here.
#[derive(Clone, Debug)]
pub struct HandedWord {
    /// What the filter said of the submission.
    pub word: FilterWord,
    /// The sha256 of the filter file that judged, as the entry is handed it: held to its form, and to no file.
    pub filter_sha256: String,
    /// That file's own revision, the text of its digits.
    pub filter_revision: String,
}

/// The filter's three words.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum FilterWord {
    /// The file was read and the scan found something.
    Finds,
    /// The file was read and the scan found nothing.
    Passes,
    /// The product's own read refused the bytes, so no scan ran.
    Unread,
}

/// The observed PostgreSQL profile's input: the pinned rosters, and one member a file of the collector's bundle, each
/// as the entry hands it (the entry is another unit's). No file of the bundle is required: where the snapshot is not
/// handed its kinds still write their facts, and po.raw_file says which file stands. A file not handed is one whose
/// flag the entry was not given; a flag that names a path the entry cannot read is the entry's `unreadable` stop, as
/// on the declared line, and is never handed as not handed (kernel/src/facts_lines.rs).
#[derive(Clone, Debug)]
pub struct PoInput {
    /// The pinned rosters of the predefined roles, the pinned folder's ROSTER.json, as bytes, none parsed: required,
    /// held by the entry to the sha256 it was handed with, as the declared line's roster is; the makers of the major
    /// read it (po/mod.rs, `rosters`).
    pub roster: Vec<u8>,
    /// The collector's snapshot of the server's catalogue, `raw/catalog_snapshot.json`.
    pub snapshot: Optional,
    /// The collection's side file, `COLLECTION-SIDECAR.json` at the bundle's top.
    pub sidecar: Optional,
    /// The collection's times, `TIMING.json` at the bundle's top.
    pub timing: Optional,
    /// The server's command line, `raw/command_line.json`.
    pub command_line: Optional,
    /// The customer's declaration, `raw/declaration.json`.
    pub declaration: Optional,
    /// The server's clients, `raw/clients.json`.
    pub clients: Optional,
    /// The raw access file, `raw/pg_hba.conf`.
    pub pg_hba_conf: Optional,
    /// The raw settings file, `raw/postgresql.conf`.
    pub postgresql_conf: Optional,
    /// The raw settings file the server writes itself, `raw/postgresql.auto.conf`.
    pub postgresql_auto_conf: Optional,
}

/// The observed HTTP profile's input, one member a file of the collector's bundle, each as the entry hands it (the
/// entry is another unit's). No file is required: where the facts file is not handed its kinds still write their
/// facts, and ho.raw_file says which file stands. Nothing under `raw/response-heads/` is read, by any kind.
#[derive(Clone, Debug)]
pub struct HoInput {
    /// The collector's facts file, `raw/HTTP-FACTS.json`.
    pub facts: Optional,
    /// The collection's side file, `raw/COLLECTION-SIDECAR.json`.
    pub sidecar: Optional,
    /// The entry's own word on the bundle, its typed member's bytes as the entry hands them: no file of the bundle.
    pub intake: Optional,
}

/// The input as its stage hands it: one member a language's or a profile's input. Another stage's input is a later
/// member.
pub enum Input {
    /// The declared PostgreSQL profile's files.
    Pd(PdInput),
    /// The declared MySQL profile's files.
    My(MyInput),
    /// The observed PostgreSQL profile's files.
    Po(PoInput),
    /// The observed HTTP profile's files.
    Ho(HoInput),
    /// The Python half's input.
    Py(PyInput),
    /// The JavaScript line's input.
    Js(JsInput),
    /// Bounded UTF-8 source listing and the submitted identity declaration.
    Express { sources: Value, declaration: Value },
}

/// The JavaScript line's input: the files as the upload gave them, the reader's listing of them, the goals the goal
/// function decided and the record a maker reads for each, the reading's `goals` member, and the declaration as the
/// entry's declaration step (trunk/declared_form.rs) gave it back, in the two forms `PyInput` carries it. No step
/// reads it yet: the JavaScript line's makers are another unit's, and every maker of another stage's input stops on
/// it.
#[allow(dead_code)] // no step reads it yet (above)
pub struct JsInput {
    /// One entry a file, in the upload's order: the path's bytes, the mode and the bytes, as the upload gave them.
    pub files: Vec<JsFile>,
    /// The reader's listing of the files (jsread/listing.rs, `reading`): its stop, or every path with its answer.
    pub reading: crate::jsread::listing::Reading,
    /// The goal function's outcome for each source path, as `decided_goals` (jsread/goal.rs) gives them.
    pub decided_goals: Vec<(Vec<u8>, crate::jsread::goal::GoalOutcome)>,
    /// For each path of `decided_goals`, in its order, the record a maker reads, as `maker_record` (jsread/goal.rs)
    /// gives it: none where the outcome is no decided goal or the path has no such record.
    pub maker_record: Vec<(Vec<u8>, Option<crate::jsread::listing::Place>)>,
    /// The reading's `goals` member: the start read, `root_none`, `hook_met` and the rest, as the goal function's
    /// computed road gives them (jsread/listing.rs, `GoalsMember`).
    pub goals: crate::jsread::listing::GoalsMember,
    /// The declaration's bytes as the entry's declaration step gave them back: the handed bytes after one leading
    /// byte order mark is taken off, the handed bytes whole where none stood (as `PyInput.declaration`).
    pub declaration: Vec<u8>,
    /// The made form's bytes, as the entry's declaration step gave them back (as `PyInput.declaration_made`).
    pub declaration_made: Vec<u8>,
}

/// One file of the JavaScript line's input, as the upload gave it.
#[allow(dead_code)] // no step reads it yet (`JsInput`)
#[derive(Clone, Debug)]
pub struct JsFile {
    /// The path's bytes.
    pub path: Vec<u8>,
    /// The file's mode.
    pub mode: crate::jsread::load::FileMode,
    /// The file's bytes.
    pub bytes: Vec<u8>,
}

/// The Python half's input: the snapshot's per-file entries as the first stage holds them, one a file, in the
/// snapshot's order, and what the second stage's load returns for the snapshot and the declaration (the entry fills
/// both from one call of that load; the entry is another unit's). It owns the load's value, so the shared types carry
/// no lifetime; a step reads it through `handed.input`, as it reads everything it is handed, by a shared reference.
pub struct PyInput {
    /// One entry a file: every `.py` entry, every entry a cap's word applies to, and every entry of the snapshot's
    /// list of names that are not UTF-8.
    pub files: Vec<PyFile>,
    /// What `k2::load(snapshot, made form)` returns (the made form, `declaration_made`): the view, the trees (`arenas`), the declaration as parsed and
    /// the source rows joined to the snapshot's entries. A step reaches a file's tree through `arenas` and `view`.
    pub loaded: Loaded,
    /// The declaration's bytes as the entry's declaration step (trunk/declared_form.rs) gave them back: the handed
    /// bytes after one leading byte order mark is taken off, the handed bytes whole where none stood. A framework
    /// profile's makers read members of it that the load does not keep, and parse the bytes themselves by the tree's
    /// refusing parse, so they parse bytes that begin with no mark. The entry holds the MADE form to the profile and
    /// to the first two stages; these bytes are held by the step to be one JSON object, and by the declaration
    /// checker's read where rows are handed. The names record's sum of the declaration is not made from them.
    pub declaration: Vec<u8>,
    /// The made form's bytes: what the entry's declaration step (trunk/declared_form.rs) gave back for the handed
    /// bytes, the bytes the second stage's load was given. For the three identity-form stacks they are the handed
    /// bytes after one leading mark is taken off, the same bytes as `declaration`. Read by the pinned packages'
    /// reader of the declaration's library items, by the declared release's reader and by the maker of the input's
    /// pair. The load's parse of them (`loaded`) is what the roots' reader
    /// and the first two stages read. A profile's own makers read `declaration`.
    pub declaration_made: Vec<u8>,
    /// The step's notes, its two lists (notes; default entries) and whether it took a leading mark off, as the step
    /// gave them back. Read by the notes' maker (trunk/decl_notes.rs), which writes one fact for each entry of the
    /// two lists and one of `trunk.decl_mark` where a mark was taken off.
    pub declaration_notes: crate::trunk::declared_form::Notes,
    /// The pinned tables a framework profile's makers read (a release's own routes; a release's classes and hooks),
    /// each by its file's name, as handed. A table that is not handed is absent from the map. The entry hands each by
    /// a flag with its sha256, and holding the bytes to it is the entry's, not a maker's.
    pub tables: BTreeMap<String, Vec<u8>>,
    /// The record of package versions handed BESIDE the input's folder, as handed, or not handed where none is: its
    /// bytes are never a file of the folder and are never looked for there. The maker of `pysyn.pinned_package` reads
    /// it by the tree's refusing parse; who hands it is the entry's.
    pub record: Optional,
    /// The interpreter's release the pinned folder names, as handed: the text's bytes, or not handed where the
    /// pinned folder names none or the caller is a word that takes no pinned folder. It is of the form `record` has,
    /// and it is held to no fact and to no member of the declaration by the entry. NO STEP READS IT: the maker that
    /// states it as a fact, and its kind, are another unit's.
    #[allow(dead_code)] // no step reads it yet (above)
    pub pinned_interpreter_release: Optional,
    /// The entries of the snapshot as the load read them, one a file it holds, in the snapshot's order: the files of
    /// `files` and every other, the entry at the path `declaration.json` among them, which the first stage leaves out
    /// of its file map; where a snapshot's map repeats a path, the value the load reads.
    /// Each entry's path, sha256 and byte count, and none of its bytes. Read by the input's listing sum alone
    /// (trunk/input_listing.rs). Not handed is its own value, never a list of no entry: a snapshot of no entry is
    /// handed as an empty list.
    pub entries: Entries,
    /// The snapshot's one top-level member `walk_left_out` (the snapshot tool's four counts of what its walk passed
    /// over), as the reader the load itself uses read it, or not handed where the snapshot has no such member. Read
    /// by the maker of what the walk left out alone (trunk/walk_left_out.rs). Not handed is its own value, never an
    /// object of no count.
    pub walk_left_out: Member,
}

/// A top-level member of the snapshot: handed with its value as the load's reader read it, or not handed where the
/// snapshot has no member of that name. A member not handed is this value, never an empty object.
#[derive(Clone, Debug)]
pub enum Member {
    Handed(Value),
    NotHanded,
}

/// The snapshot's entries for the input's listing sum: handed, a list that may be empty, or not handed. Entries not
/// handed are never a folder of no entry; the listing sum's maker stops on them as a fault of ours.
#[derive(Clone, Debug)]
pub enum Entries {
    Handed(Vec<Listed>),
    #[allow(dead_code)] // the facts entry always hands them; a caller that does not meets the maker's stop
    NotHanded,
}

/// One entry of the snapshot for the input's listing sum: its path, its sha256 and its byte count, each as the
/// snapshot tool wrote them, and none of its bytes.
#[derive(Clone, Debug)]
pub struct Listed {
    /// The relative path, `/` between its parts; none where the name is not UTF-8.
    pub path: Option<String>,
    /// The sha256 of the entry's bytes; none where the snapshot holds the entry under a cap's word and no digest.
    pub sha256: Option<String>,
    /// The count of the entry's bytes; none where the snapshot holds the entry under a cap's word and no count.
    pub byte_count: Option<u64>,
}

/// One file's entry as the first stage holds it: its path, the outcome's word, the refusing stage's line and column
/// and the warnings count over the stages run, each as the snapshot tool wrote it.
#[derive(Clone, Debug)]
pub struct PyFile {
    /// The relative path, `/` between its parts; none where the name is not UTF-8.
    pub path: Option<String>,
    /// The count of the path's bytes.
    pub path_byte_count: u64,
    /// The sha256 of the path's bytes, 64 lowercase hex digits.
    pub path_sha256: String,
    /// The outcome's word.
    pub word: String,
    /// The refusing stage's line, none where none is given.
    pub line: Option<i64>,
    /// The refusing stage's column, none where none is given.
    pub col: Option<i64>,
    /// The warnings count over the stages run.
    pub warnings: u64,
}

/// The caps of the caps files handed with the vocabulary list, each by its id.
pub type Caps = BTreeMap<String, u64>;

/// What a step is handed: one value it can read and cannot change.
pub struct Handed<'a> {
    /// The input as its stage hands it.
    pub input: &'a Input,
    /// The checked vocabulary list.
    pub kinds: &'a KindList,
    /// The caps, each by its id.
    pub caps: &'a Caps,
    /// The facts made by the steps before it, in the order they were made.
    pub made: &'a [Made],
    /// Driver-owned metadata at the same positions as `made`. Empty for direct maker calls.
    pub(crate) prepared: &'a [Prepared<'a>],
}

/// A made fact's status.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Status {
    Known,
    /// Not known, with its reason.
    Uncertain(Reason),
}

/// A made fact: its kind, its status and its operands' values in the kind's declared order (for a gap, every operand
/// but `index`). No id, no producer, no index.
#[derive(Clone, Debug)]
pub struct Made {
    pub kind: String,
    pub status: Status,
    pub values: Vec<Value>,
}

/// The operand names of a checked declaration in the order a maker returns them.
pub(crate) struct FactKind<'a> {
    pub(crate) decl: &'a KindDecl,
    pub(crate) is_gap: bool,
    pub(crate) names: Vec<&'a str>,
}

/// A returnable fact's checked declaration and the identity shared by maker reads and the driver.
pub(crate) struct Prepared<'a> {
    pub(crate) kind: &'a FactKind<'a>,
    identity: OnceCell<Option<Identity>>,
}

struct Identity {
    id: String,
    key: Vec<u8>,
}

impl<'a> Prepared<'a> {
    pub(super) fn new(kind: &'a FactKind<'a>) -> Self {
        Self { kind, identity: OnceCell::new() }
    }

    pub(crate) fn id(&self, f: &Made) -> Result<Option<&str>, Stop> {
        if self.kind.is_gap {
            return Ok(None);
        }
        self.prepare_identity(f)?;
        Ok(self.identity.get().and_then(Option::as_ref).map(|x| x.id.as_str()))
    }

    fn prepare_identity(&self, f: &Made) -> Result<(), Stop> {
        self.identity.get_or_init(|| {
            let identity = self.kind.decl.operands.iter().zip(&f.values)
                .filter_map(|(operand, value)| (operand.sort == Sort::Identity).then_some(value));
            fact_identity(self.kind.decl, identity).ok()
        }).as_ref().map(|_| ()).ok_or(Stop)
    }

    pub(super) fn take_key(&mut self, f: &Made) -> Result<Vec<u8>, Stop> {
        self.prepare_identity(f)?;
        let identity = self.identity.get_mut().and_then(Option::as_mut).ok_or(Stop)?;
        Ok(std::mem::take(&mut identity.key))
    }

    pub(super) fn into_id(self) -> Option<String> {
        self.identity.into_inner().flatten().map(|x| x.id)
    }
}

/// The id the driver gives a made fact that is no gap: the id of its kind, of the checked list, a colon, and the
/// sha256, in hex, of the fact's identity operands' values as one JSON list in their declared order. Makers that
/// construct references and the driver's prepared identities use the same definition. It finds the kind's declaration in the checked list and holds the values to that
/// kind's identity operands: as many values as operands, each of its operand's type, and a null only where its
/// operand may be null. Where the kind is not in the list or a value is not so held it returns the step's stop and
/// no id.
pub fn fact_id(kinds: &KindList, kind: &str, identity: &[Value]) -> Result<String, Stop> {
    let decl = kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == kind).ok_or(Stop)?;
    Ok(fact_identity(decl, identity.iter())?.id)
}

fn fact_identity<'a>(decl: &KindDecl, identity: impl Iterator<Item = &'a Value> + Clone) -> Result<Identity, Stop> {
    let mut values = identity.clone();
    for o in decl.operands.iter().filter(|o| o.sort == Sort::Identity) {
        let held = match values.next().ok_or(Stop)? {
            Value::Null => o.nullable,
            Value::Str(_) => matches!(o.ty, OperandType::String | OperandType::Kind | OperandType::Reference),
            Value::Int(_) => o.ty == OperandType::Integer,
            Value::Bool(_) => o.ty == OperandType::Boolean,
            Value::Arr(_) | Value::Obj(_) => false,
        };
        if !held {
            return Err(Stop);
        }
    }
    if values.next().is_some() {
        return Err(Stop);
    }
    let key = json::ordered_array(identity);
    let id = format!("{}:{}", decl.id, sha256::hex(&key));
    Ok(Identity { id, key })
}

/// A step's stop: a fault of ours its block says cannot be. The driver stops the step's list on it; its record
/// names the step. The plain stop, written `Stop` as a value, carries no cause; a folder's finishing function that
/// refuses a fact for its count of values gives `Stop::counted`, which carries the fact's kind as the step wrote it
/// and the two counts, and the driver names them only where that kind is an id of the list the step was handed.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Stop {
    counts: Option<Counts>,
}

/// The plain stop, the value every place writes as `Stop`: no cause carried.
#[allow(non_upper_case_globals)]
pub const Stop: Stop = Stop { counts: None };

/// A stop's one cause: a fact of the kind `kind` held `held` values where its kind declares `declared` operands.
#[derive(Clone, Debug, PartialEq, Eq)]
struct Counts {
    kind: String,
    held: usize,
    declared: usize,
}

impl Stop {
    /// The stop of a finishing function that refused a fact of the kind `kind` for its count of values: it held
    /// `held` values, and its kind declares `declared` operands.
    pub fn counted(kind: &str, held: usize, declared: usize) -> Stop {
        Stop { counts: Some(Counts { kind: kind.to_string(), held, declared }) }
    }

    /// The cause a stop carries, where it carries one: the kind's text as the step wrote it, the count of values
    /// the fact held and the count of operands its kind declares.
    #[allow(dead_code)] // no caller since the driver writes no stop line; the stop keeps its cause
    pub fn counts(&self) -> Option<(&str, usize, usize)> {
        self.counts.as_ref().map(|c| (c.kind.as_str(), c.held, c.declared))
    }
}

/// What a step returns: the facts it made, or a stop.
pub type Returned = Result<Vec<Made>, Stop>;

/// A step: one function from what it is handed to what it returns.
pub type Step = fn(&Handed) -> Returned;

/// One entry of a list of steps: the step's name, a word of the list's closed list in code; the module of its maker, a
/// path relative to kernel/src as the table's `module` form spells it; its function; and the names of the steps whose
/// facts it reads, each a called step of its own list or of a list handed before it (driver.rs, rule (iii)).
#[derive(Clone, Copy, Debug)]
pub struct Entry {
    pub name: &'static str,
    pub module: &'static str,
    pub step: Step,
    pub reads: &'static [&'static str],
}
