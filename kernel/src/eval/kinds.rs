//! The fact-kind vocabulary the evaluator is handed: a list of vocabulary files, each a file's bytes with the sha256
//! its caller pins and whether the caller opens its kinds to a row of a served claim. No file of the list is compiled
//! in: a caller passes the files it holds, and the evaluator's functions take the checked list as an argument. The
//! form's own file, kernel/vocab/KIND-FILE.json, is compiled in, and of it the load reads only its work words, its
//! fixed word and the prefix whose file may hold that word.
//!
//! Two forms. The frozen file kernel/vocab/FACT-KINDS.json keeps its own form (schema assure-core.vocab.fact-kinds/v1):
//! its eight families are its prefixes, reserved to it by name, and its sha256 is a constant here, so that a file in its
//! form is that file or is refused. Every other file is of the vocabulary file form (schema
//! assure-core.vocab.kind-file/v1, kernel/vocab/KIND-FILE.json): a name, its one prefix, the Lean inductive's name, the
//! greatest id length of a fact of its kinds, and its kinds; each kind its id, its Lean name, who writes it and its
//! operands; each operand a name, a type, nullable or not, an optional closed list of words, its sort, and optionally
//! the count kind it copies, the kind whose fact id its value holds, or, for a reference by operand, the operand of the
//! same kind whose value gives the kind of the fact its value names. Every key is closed: an unknown key refuses the list.
//!
//! KIND, the type of an operand whose value is a kind id, is no bytes in any file: it is the ids of the files of the
//! list, made when the list is checked (`KindList::ids`).
//!
//! Migration-only is a property of a file that no caller chooses: a file whose kinds carry a reserved prefix is
//! migration-only by that fact, whatever its entry says; an entry's mark may make any other file migration-only, never
//! the reverse; and an entry for a file under a reserved prefix that opens it to served claims is refused.
//!
//! A list is well formed only where each file parses in its form, each digest is the sha256 of the bytes, no kind's id
//! stands in two files, no two files share a prefix, no file of the new form takes one of the reserved eight, and every
//! kind of a file begins with its file's prefix. An entry whose bytes and mark equal an earlier entry's stands once.
//!
//! A file may also declare the gap constructs its makers may write (`gap_constructs`, optional; a file without it
//! declares none): each construct its id under the file's prefix, its work (a non-empty list of the form file's work
//! words, no word twice: every kind of work that lifts some gap of the construct), its kinds (a list of kind ids, each
//! a kind of some file of the list, or, in the file whose prefix the form file names
//! alone, the form file's fixed word, every kind of every handed file) and its extents; no construct's id stands twice
//! in the list. A file that declares a construct may declare no kind. An operand of a kind names a gap construct where
//! it carries the two operand keys `construct_kind_operand` and `construct_extent_operand`: the operands of the same
//! kind that hold the withheld kind and the extent. A third key, `construct_ground_operand`, optional and only beside
//! the two, names the reference operand that holds the gap's ground. The load holds each key to the operands of its
//! kind.
//!
//! A kind may also say how its list is read (`listing`, with `omit` on a declared list) and declare the memberships
//! the read fills on its facts (`lookups`), and what makes its list whole when it holds no fact (`empty`); each is
//! optional and is read and held by kernel/src/eval/lookup.rs.

use super::lookup::{parse_empty, parse_listing, parse_lookups, Empty, Listing, Member};
use super::pattern::Pattern;
use super::Refusal;
use crate::json::{self, Value};
use crate::sha256;

/// The frozen file's schema.
pub const OLD_SCHEMA: &str = "assure-core.vocab.fact-kinds/v1";
/// The vocabulary file form's schema.
pub const FILE_SCHEMA: &str = "assure-core.vocab.kind-file/v1";
/// The frozen file's sha256. Its bytes do not change, so a file in its form is that file or is refused.
pub const FROZEN_SHA256: &str = "d1201484adf3828c2025d8532092892d94d4ba6bf81705410541128f4ef06534";
/// The frozen file's eight prefixes, reserved to it by name.
pub const RESERVED: [&str; 8] = ["f1", "f2", "f3", "f4", "f5", "f6", "f7", "f8"];
/// A kind's id: a prefix, a full stop, a name.
pub const KIND: &str = "^[a-z][a-z0-9]{0,7}\\.[a-z][a-z0-9_]{0,63}$";
/// A prefix.
pub const PREFIX: &str = "^[a-z][a-z0-9]{0,7}$";
/// A file's name, an operand's name.
const IDENT: &str = "^[a-z][a-z0-9_]{0,63}$";
/// A Lean name (an inductive, a constructor).
const LEAN: &str = "^[A-Za-z][A-Za-z0-9]{0,63}$";
/// A word of a closed list: letters of both cases, digits, `_`, `.` and `-`, the first a letter or a digit, at most 64.
const WORD: &str = "^[A-Za-z0-9][A-Za-z0-9_.-]{0,63}$";
/// The names a value never takes: the fixed fields of a fact.
pub const FIXED: [&str; 7] = ["id", "kind", "status", "reason", "certificate", "producer", "evidence"];
/// The frozen file's top-level keys, in its order.
const OLD_KEYS: [&str; 7] = ["schema", "spec", "naming", "families", "families_note", "types", "kinds"];
const FILE_KEYS: [&str; 7] = ["schema", "name", "prefix", "lean", "max_id_length", "kinds", "gap_constructs"];
/// A file's required keys: every key but gap_constructs.
const FILE_REQUIRED: [&str; 6] = ["schema", "name", "prefix", "lean", "max_id_length", "kinds"];
const KIND_KEYS: [&str; 8] = ["id", "lean", "writer", "operands", "listing", "omit", "lookups", "empty"];
/// A kind's required keys: every key but listing, omit, lookups and empty.
const KIND_REQUIRED: [&str; 4] = ["id", "lean", "writer", "operands"];
const OPERAND_KEYS: [&str; 12] = [
    "name",
    "type",
    "nullable",
    "words",
    "sort",
    "copy_of",
    "names",
    "kind_operand",
    "construct_kind_operand",
    "construct_extent_operand",
    "construct_ground_operand",
    "work",
];
const CONSTRUCT_KEYS: [&str; 4] = ["id", "work", "kinds", "extents"];
/// The form's own file, compiled in: the load reads its work words, its fixed word and the one prefix whose file may
/// hold that word, and nothing else of it.
const FORM: &str = include_str!(concat!(env!("CARGO_MANIFEST_DIR"), "/vocab/KIND-FILE.json"));
const FORM_PATH: &str = "kernel/vocab/KIND-FILE.json";
const OPERAND_REQUIRED: [&str; 4] = ["name", "type", "nullable", "sort"];

/// One entry of the list a caller hands in.
#[derive(Clone, Debug)]
pub struct Entry {
    pub bytes: Vec<u8>,
    pub sha256: String,
    /// The caller opens the file's kinds to a row of a served claim. False marks the file migration-only; true never
    /// unmarks a file under a reserved prefix (such an entry is refused).
    pub open_to_served: bool,
}

/// Who writes a kind.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Writer {
    FactMaker,
    Evaluator,
}

/// An operand's type.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum OperandType {
    String,
    Integer,
    Boolean,
    /// KIND: a kind id of a file of the list handed to the run.
    Kind,
    /// A reference by operand: a fact id whose kind is the value of the operand `kind_operand` of the same fact.
    Reference,
}

/// An operand's sort.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Sort {
    Identity,
    Value,
    Note,
}

#[derive(Clone, Debug)]
pub struct Operand {
    pub name: String,
    pub ty: OperandType,
    pub nullable: bool,
    pub words: Option<Vec<String>>,
    pub sort: Sort,
    pub copy_of: Option<String>,
    pub names: Option<String>,
    pub kind_operand: Option<String>,
    /// On an operand that names a gap construct: the operand of the same kind that holds the withheld kind.
    pub construct_kind_operand: Option<String>,
    /// On an operand that names a gap construct: the operand of the same kind that holds the extent.
    pub construct_extent_operand: Option<String>,
    /// Optional, beside the two: the reference operand of the same kind that holds the gap's ground.
    pub construct_ground_operand: Option<String>,
    /// Optional, on a string operand with a closed list (`work`): beside words of that list, each once, one text
    /// each, the id of the form's work_kinds whose work it is where the word stands on the operand of the fact a
    /// kind's `empty` names and that kind's list is withheld; held by the load (kernel/src/eval/lookup.rs,
    /// `check_empty`). Empty where the operand says none.
    pub work: Vec<(String, String)>,
}

/// The kinds a construct may withhold: a list of kind ids, or every kind of every handed file.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum ConstructKinds {
    List(Vec<String>),
    Every,
}

/// A gap construct a file declares.
#[derive(Clone, Debug)]
pub struct Construct {
    pub id: String,
    /// Its work: words of the form file's work_kinds, in the declaring file's order, no word twice.
    pub work: Vec<String>,
    pub kinds: ConstructKinds,
    pub extents: Vec<String>,
}

#[derive(Clone, Debug)]
pub struct KindDecl {
    pub id: String,
    pub lean: String,
    pub writer: Writer,
    pub operands: Vec<Operand>,
    /// How the kind's list is read (`listing`, `omit`); read from source where the kind says no listing word.
    pub listing: Listing,
    /// The memberships the kind declares (`lookups`), in its order; none where it has no lookups.
    pub lookups: Vec<Member>,
    /// What the kind says makes its list whole when it holds no fact (`empty`); none where it says nothing, and such
    /// a kind is never empty.
    pub empty: Option<Empty>,
}

/// One file of a list, read in its form.
#[derive(Clone, Debug)]
pub struct KindFile {
    pub name: String,
    pub prefixes: Vec<String>,
    pub lean: Option<String>,
    pub max_id_length: Option<u64>,
    pub kinds: Vec<KindDecl>,
    /// The gap constructs the file declares, in its order; none where the file has no gap_constructs.
    pub constructs: Vec<Construct>,
    pub sha256: String,
    /// Decided at load: a reserved prefix, or an entry not open to served claims.
    pub migration_only: bool,
}

/// A checked list.
#[derive(Clone, Debug)]
pub struct KindList {
    pub files: Vec<KindFile>,
}

impl KindList {
    /// Every kind's id, file by file in the list's order: KIND, made at load.
    pub fn ids(&self) -> Vec<String> {
        self.files.iter().flat_map(|f| f.kinds.iter().map(|k| k.id.clone())).collect()
    }

    /// The file that holds a kind.
    pub fn file_of(&self, id: &str) -> Option<&KindFile> {
        self.files.iter().find(|f| f.kinds.iter().any(|k| k.id == id))
    }
}

fn fault(i: usize, name: &str, why: String) -> Refusal {
    Refusal::document(format!("the vocabulary list: entry {i} ({name}): {why}"))
}

fn matches(pattern: &str, s: &str) -> bool {
    Pattern::compile(pattern).matches(s)
}

/// A text as a refusal shows it, so that the refusal stays one line.
pub(super) fn shown(s: &str) -> String {
    if s.chars().any(char::is_control) {
        "(a text holding a control character)".to_string()
    } else {
        s.to_string()
    }
}

/// An entry's label in a refusal, from the digest text handed in: where the text is 64 bytes, each one of `0` to `9`
/// or `a` to `f`, `sha256 ` and its first twelve; otherwise the fixed phrase `sha256 (not 64 lower-case hex digits)`.
fn entry_label(digest: &str) -> String {
    if digest.len() == 64 && digest.bytes().all(|b| b.is_ascii_digit() || (b'a'..=b'f').contains(&b)) {
        format!("sha256 {}", &digest[..12])
    } else {
        // never at the another-mark line of `check`: that line is reached only where an earlier entry carries the
        // same handed text and passed `file`, so the text is a digest
        "sha256 (not 64 lower-case hex digits)".to_string()
    }
}

fn keys_closed(m: &[(String, Value)], allowed: &[&str], required: &[&str], what: &str) -> Result<(), String> {
    for (k, _) in m {
        if !allowed.contains(&k.as_str()) {
            return Err(format!("{what}: unknown key {}", shown(k)));
        }
    }
    for k in required {
        if json::get(m, k).is_none() {
            return Err(format!("{what}: no key {k}"));
        }
    }
    Ok(())
}

fn obj<'a>(v: &'a Value, what: &str) -> Result<&'a [(String, Value)], String> {
    match v {
        Value::Obj(m) => Ok(m.as_slice()),
        _ => Err(format!("{what} is not an object")),
    }
}

fn text(m: &[(String, Value)], key: &str, pattern: &str, what: &str) -> Result<String, String> {
    match json::get(m, key) {
        Some(Value::Str(s)) if matches(pattern, s) => Ok(s.clone()),
        Some(Value::Str(s)) => Err(format!("{what}: {key} {} does not match {pattern}", shown(s))),
        _ => Err(format!("{what}: {key} is not a string")),
    }
}

fn opt_text(m: &[(String, Value)], key: &str, pattern: &str, what: &str) -> Result<Option<String>, String> {
    match json::get(m, key) {
        None => Ok(None),
        Some(_) => text(m, key, pattern, what).map(Some),
    }
}

fn operand(v: &Value, kind: &str) -> Result<Operand, String> {
    let m = obj(v, &format!("kind {kind}: an operand"))?;
    let what = format!("kind {kind}: an operand");
    keys_closed(m, &OPERAND_KEYS, &OPERAND_REQUIRED, &what)?;
    let name = text(m, "name", IDENT, &what)?;
    let what = format!("kind {kind}: operand {name}");
    if FIXED.contains(&name.as_str()) {
        return Err(format!("{what}: the name of a fixed field"));
    }
    let ty = match json::get(m, "type") {
        Some(Value::Str(s)) if s == "string" => OperandType::String,
        Some(Value::Str(s)) if s == "integer" => OperandType::Integer,
        Some(Value::Str(s)) if s == "boolean" => OperandType::Boolean,
        Some(Value::Str(s)) if s == "kind" => OperandType::Kind,
        Some(Value::Str(s)) if s == "reference" => OperandType::Reference,
        _ => return Err(format!("{what}: type is not string, integer, boolean, kind or reference")),
    };
    let nullable = match json::get(m, "nullable") {
        Some(Value::Bool(b)) => *b,
        _ => return Err(format!("{what}: nullable is not a boolean")),
    };
    let sort = match json::get(m, "sort") {
        Some(Value::Str(s)) if s == "identity" => Sort::Identity,
        Some(Value::Str(s)) if s == "value" => Sort::Value,
        Some(Value::Str(s)) if s == "note" => Sort::Note,
        _ => return Err(format!("{what}: sort is not identity, value or note")),
    };
    let words = match json::get(m, "words") {
        None => None,
        Some(Value::Arr(ws)) if !ws.is_empty() && ty == OperandType::String => {
            let mut out: Vec<String> = Vec::new();
            for w in ws {
                let s = match w {
                    Value::Str(s) if matches(WORD, s) => s,
                    _ => return Err(format!("{what}: words holds an item that is not a word of {WORD}")),
                };
                if out.contains(s) {
                    return Err(format!("{what}: word {s} twice"));
                }
                if let Some(o) = out.iter().find(|o| o.to_lowercase() == s.to_lowercase()) {
                    return Err(format!("{what}: words {o} and {s} are equal once lower-cased"));
                }
                out.push(s.clone());
            }
            Some(out)
        }
        Some(_) => return Err(format!("{what}: words is not a non-empty list on a string operand")),
    };
    let copy_of = opt_text(m, "copy_of", KIND, &what)?;
    let names = opt_text(m, "names", KIND, &what)?;
    if copy_of.is_some() && ty != OperandType::Integer {
        return Err(format!("{what}: copy_of on an operand that is not an integer"));
    }
    if names.is_some() && ty != OperandType::String {
        return Err(format!("{what}: names on an operand that is not a string"));
    }
    let kind_operand = opt_text(m, "kind_operand", IDENT, &what)?;
    if kind_operand.is_some() != (ty == OperandType::Reference) {
        return Err(format!("{what}: kind_operand is on a reference and on no other operand"));
    }
    let construct_kind_operand = opt_text(m, "construct_kind_operand", IDENT, &what)?;
    let construct_extent_operand = opt_text(m, "construct_extent_operand", IDENT, &what)?;
    let construct_ground_operand = opt_text(m, "construct_ground_operand", IDENT, &what)?;
    let names_construct = construct_kind_operand.is_some() && construct_extent_operand.is_some();
    if construct_kind_operand.is_some() != construct_extent_operand.is_some() {
        return Err(format!(
            "{what}: one of construct_kind_operand and construct_extent_operand without the other"
        ));
    }
    if names_construct && ty != OperandType::String {
        return Err(format!("{what}: the construct keys on an operand that is not a string"));
    }
    if names_construct && (words.is_some() || names.is_some()) {
        return Err(format!("{what}: words or names on an operand that names a gap construct"));
    }
    if names_construct && nullable {
        return Err(format!("{what}: an operand that names a gap construct is nullable"));
    }
    if construct_ground_operand.is_some() && !names_construct {
        return Err(format!("{what}: construct_ground_operand on an operand that names no gap construct"));
    }
    let mut work: Vec<(String, String)> = Vec::new();
    match (json::get(m, "work"), &words) {
        (None, _) => {}
        (Some(Value::Obj(t)), Some(ws)) => {
            for (w, id) in t {
                if !ws.contains(w) {
                    return Err(format!("{what}: work names {}, which is no word of its closed list", shown(w)));
                }
                match id {
                    Value::Str(s) if matches(IDENT, s) => work.push((w.clone(), s.clone())),
                    _ => return Err(format!("{what}: work beside the word {w} is not a text of {IDENT}")),
                }
            }
        }
        _ => return Err(format!("{what}: work is not an object from words of the operand's closed list")),
    }
    Ok(Operand {
        name,
        ty,
        nullable,
        words,
        sort,
        copy_of,
        names,
        kind_operand,
        construct_kind_operand,
        construct_extent_operand,
        construct_ground_operand,
        work,
    })
}

/// The operand keys of a gap construct, held to the operands of their kind: the withheld kind's operand a never-null
/// operand of type kind; the extent's another never-null string operand that names no construct; the ground's, where
/// it stands, a reference; one operand of a kind at most names a construct; and where the ground stands, exactly one
/// other reference has the withheld kind's operand as its kind operand.
fn constructs_closed(id: &str, operands: &[Operand]) -> Result<(), String> {
    let mut first: Option<&Operand> = None;
    for o in operands {
        let (ko, eo) = match (&o.construct_kind_operand, &o.construct_extent_operand) {
            (Some(ko), Some(eo)) => (ko, eo),
            _ => continue,
        };
        let what = format!("kind {id}: operand {}", o.name);
        if !operands.iter().any(|p| &p.name == ko && p.ty == OperandType::Kind && !p.nullable) {
            return Err(format!(
                "{what}: construct_kind_operand {ko} is not a never-null operand of type kind of this kind"
            ));
        }
        if !operands.iter().any(|p| {
            &p.name == eo
                && p.name != o.name
                && p.ty == OperandType::String
                && !p.nullable
                && p.construct_kind_operand.is_none()
                && p.construct_extent_operand.is_none()
        }) {
            return Err(format!(
                "{what}: construct_extent_operand {eo} is not another never-null string operand of this kind that names no gap construct"
            ));
        }
        if let Some(go) = &o.construct_ground_operand {
            if !operands.iter().any(|p| &p.name == go && p.ty == OperandType::Reference) {
                return Err(format!("{what}: construct_ground_operand {go} is not a reference operand of this kind"));
            }
        }
        if let Some(f) = first {
            return Err(format!("{what}: a second operand that names a gap construct (the first is {})", f.name));
        }
        first = Some(o);
    }
    if let Some(o) = first {
        if let (Some(ko), Some(go)) = (&o.construct_kind_operand, &o.construct_ground_operand) {
            let found = operands
                .iter()
                .filter(|p| p.ty == OperandType::Reference && &p.name != go && p.kind_operand.as_ref() == Some(ko))
                .count();
            if found != 1 {
                return Err(format!(
                    "kind {id}: operand {}: not exactly one reference operand of this kind, other than {go}, has the kind operand {ko} (found {found})",
                    o.name
                ));
            }
        }
    }
    Ok(())
}

/// A reference by operand names an operand of type KIND of the same kind, and where that operand is nullable the
/// reference is nullable too.
fn references_closed(id: &str, operands: &[Operand]) -> Result<(), String> {
    for o in operands {
        if let Some(k) = &o.kind_operand {
            match operands.iter().find(|p| &p.name == k && p.ty == OperandType::Kind) {
                None => {
                    return Err(format!(
                        "kind {id}: operand {}: kind_operand {k} is not an operand of type kind of this kind",
                        o.name
                    ))
                }
                Some(p) if p.nullable && !o.nullable => {
                    return Err(format!(
                        "kind {id}: operand {}: kind_operand {k} is nullable and the reference is not",
                        o.name
                    ))
                }
                Some(_) => {}
            }
        }
    }
    Ok(())
}

fn kind(v: &Value, prefix: &str) -> Result<KindDecl, String> {
    let m = obj(v, "a kind")?;
    let id = text(m, "id", KIND, "a kind")?;
    let what = format!("kind {id}");
    keys_closed(m, &KIND_KEYS, &KIND_REQUIRED, &what)?;
    if id.split('.').next() != Some(prefix) {
        return Err(format!("{what} does not begin with the file's prefix {prefix}"));
    }
    let lean = text(m, "lean", LEAN, &what)?;
    let writer = match json::get(m, "writer") {
        Some(Value::Str(s)) if s == "fact_maker" => Writer::FactMaker,
        Some(Value::Str(s)) if s == "evaluator" => Writer::Evaluator,
        _ => return Err(format!("{what}: writer is not fact_maker or evaluator")),
    };
    let mut operands: Vec<Operand> = Vec::new();
    match json::get(m, "operands") {
        Some(Value::Arr(os)) => {
            for o in os {
                let op = operand(o, &id)?;
                if operands.iter().any(|p| p.name == op.name) {
                    return Err(format!("{what}: operand {} twice", op.name));
                }
                operands.push(op);
            }
        }
        _ => return Err(format!("{what}: operands is not a list")),
    }
    references_closed(&id, &operands)?;
    constructs_closed(&id, &operands)?;
    let listing = parse_listing(m, &what)?;
    let names: Vec<String> = operands.iter().map(|o| o.name.clone()).collect();
    let lookups = parse_lookups(m, &what, &names)?;
    let empty = parse_empty(m, &what)?;
    Ok(KindDecl { id, lean, writer, operands, listing, lookups, empty })
}

/// What the load reads of the form's own file: its work words, its fixed word and the one prefix whose file may hold
/// that word.
struct FormWords {
    work: Vec<String>,
    word: String,
    prefix: String,
}

/// The form's own file, read for the members the load takes from it; a fault here refuses the file that needed them.
fn form_words() -> Result<FormWords, String> {
    let what = format!("the form file {FORM_PATH}");
    let doc = json::parse_unique(FORM.as_bytes()).map_err(|x| format!("{what} is not one JSON document: {}", x.reason()))?;
    let m = obj(&doc, &what)?;
    let mut work: Vec<String> = Vec::new();
    match json::get(m, "work_kinds") {
        Some(Value::Arr(ws)) if !ws.is_empty() => {
            for w in ws {
                match w {
                    Value::Obj(e) => match json::get(e, "id") {
                        Some(Value::Str(s)) => work.push(s.clone()),
                        _ => return Err(format!("{what}: work_kinds holds an item whose id is not a string")),
                    },
                    _ => return Err(format!("{what}: work_kinds holds an item that is not an object")),
                }
            }
        }
        _ => return Err(format!("{what}: work_kinds is not a non-empty list")),
    }
    let word = match json::get(m, "every_kind_word") {
        Some(Value::Str(s)) => s.clone(),
        _ => return Err(format!("{what}: every_kind_word is not a string")),
    };
    let prefix = match json::get(m, "every_kind_prefix") {
        Some(Value::Str(s)) => s.clone(),
        _ => return Err(format!("{what}: every_kind_prefix is not a string")),
    };
    Ok(FormWords { work, word, prefix })
}

/// The form's work_kinds ids, in the form file's order; none where the form file does not read.
pub(super) fn work_kinds() -> Vec<String> {
    form_words().map(|f| f.work).unwrap_or_default()
}

/// One entry of a file's gap_constructs, entry `n` counted from 1, in a file of prefix `prefix`.
fn construct(n: usize, v: &Value, prefix: &str, form: &FormWords) -> Result<Construct, String> {
    let at = format!("construct {n}");
    let m = obj(v, &at)?;
    let id = text(m, "id", KIND, &at)?;
    let what = format!("construct {id}");
    keys_closed(m, &CONSTRUCT_KEYS, &CONSTRUCT_KEYS, &what)?;
    if id.split('.').next() != Some(prefix) {
        return Err(format!("{what} does not begin with the file's prefix {prefix}"));
    }
    let mut work: Vec<String> = Vec::new();
    match json::get(m, "work") {
        Some(Value::Arr(ws)) if ws.is_empty() => return Err(format!("{what}: work is an empty list")),
        Some(Value::Arr(ws)) => {
            for w in ws {
                let s = match w {
                    Value::Str(s) => s,
                    _ => return Err(format!("{what}: work holds an item that is not a string")),
                };
                if !form.work.contains(s) {
                    return Err(format!("{what}: work {} is no word of the form's work_kinds", shown(s)));
                }
                if work.contains(s) {
                    return Err(format!("{what}: work word {} twice", shown(s)));
                }
                work.push(s.clone());
            }
        }
        _ => return Err(format!("{what}: work is not a list")),
    }
    let kinds = match json::get(m, "kinds") {
        Some(Value::Arr(ks)) if ks.is_empty() => return Err(format!("{what}: kinds is an empty list")),
        Some(Value::Arr(ks)) => {
            let mut out: Vec<String> = Vec::new();
            for k in ks {
                let s = match k {
                    Value::Str(s) if matches(KIND, s) => s,
                    _ => return Err(format!("{what}: kinds holds an item that is not a kind id of {KIND}")),
                };
                if out.contains(s) {
                    return Err(format!("{what}: kind {s} twice in kinds"));
                }
                out.push(s.clone());
            }
            ConstructKinds::List(out)
        }
        Some(Value::Str(s)) if *s == form.word => {
            if prefix != form.prefix {
                return Err(format!(
                    "{what}: kinds is the word {}, which only the file of prefix {} may hold",
                    shown(&form.word),
                    shown(&form.prefix)
                ));
            }
            ConstructKinds::Every
        }
        _ => {
            return Err(format!(
                "{what}: kinds is neither a non-empty list of kind ids nor the word {}",
                shown(&form.word)
            ))
        }
    };
    let mut extents: Vec<String> = Vec::new();
    match json::get(m, "extents") {
        Some(Value::Arr(xs)) if xs.is_empty() => return Err(format!("{what}: extents is an empty list")),
        Some(Value::Arr(xs)) => {
            for x in xs {
                let s = match x {
                    Value::Str(s) if matches(IDENT, s) => s,
                    _ => return Err(format!("{what}: extents holds an item that is not a word of {IDENT}")),
                };
                if extents.contains(s) {
                    return Err(format!("{what}: extent {s} twice"));
                }
                extents.push(s.clone());
            }
        }
        _ => return Err(format!("{what}: extents is not a list")),
    }
    Ok(Construct { id, work, kinds, extents })
}

/// What a file of the vocabulary file form declares.
type NewForm = (String, String, String, u64, Vec<KindDecl>, Vec<Construct>);

/// A file of the vocabulary file form.
fn new_form(m: &[(String, Value)]) -> Result<NewForm, String> {
    keys_closed(m, &FILE_KEYS, &FILE_REQUIRED, "the file")?;
    let name = text(m, "name", IDENT, "the file")?;
    let prefix = text(m, "prefix", PREFIX, "the file")?;
    if RESERVED.contains(&prefix.as_str()) {
        return Err(format!("prefix {prefix} is reserved to the frozen file"));
    }
    let lean = text(m, "lean", LEAN, "the file")?;
    let max_id_length = match json::get(m, "max_id_length") {
        Some(Value::Int(n)) => match n.parse::<u64>() {
            Ok(k) if (1..=256).contains(&k) => k,
            _ => return Err("max_id_length is not an integer from 1 to 256".to_string()),
        },
        _ => return Err("max_id_length is not an integer from 1 to 256".to_string()),
    };
    // a file that declares a construct may declare no kind
    let declares_constructs = matches!(json::get(m, "gap_constructs"), Some(Value::Arr(cs)) if !cs.is_empty());
    let mut kinds: Vec<KindDecl> = Vec::new();
    match json::get(m, "kinds") {
        Some(Value::Arr(ks)) if !ks.is_empty() || declares_constructs => {
            for k in ks {
                let d = kind(k, &prefix)?;
                if kinds.iter().any(|e| e.id == d.id) {
                    return Err(format!("kind {} twice", d.id));
                }
                kinds.push(d);
            }
        }
        _ => return Err("kinds is not a non-empty list".to_string()),
    }
    let mut constructs: Vec<Construct> = Vec::new();
    match json::get(m, "gap_constructs") {
        None => {}
        Some(Value::Arr(cs)) if cs.is_empty() => {}
        Some(Value::Arr(cs)) => {
            let form = form_words()?;
            for (n, c) in cs.iter().enumerate() {
                let c = construct(n + 1, c, &prefix, &form)?;
                if constructs.iter().any(|e| e.id == c.id) {
                    return Err(format!("construct {} twice", c.id));
                }
                constructs.push(c);
            }
        }
        Some(_) => return Err("gap_constructs is not a list".to_string()),
    }
    Ok((name, prefix, lean, max_id_length, kinds, constructs))
}

/// The frozen file, in its own form: its families are its prefixes, and of each kind only its id, its Lean name and its
/// family are read.
fn old_form(m: &[(String, Value)]) -> Result<(Vec<String>, Vec<KindDecl>), String> {
    keys_closed(m, &OLD_KEYS, &OLD_KEYS, "the frozen file")?;
    let fams: Vec<String> = match json::get(m, "families") {
        Some(Value::Obj(f)) => f.iter().map(|(k, _)| k.clone()).collect(),
        _ => return Err("the frozen file: families is not an object".to_string()),
    };
    if fams.len() != RESERVED.len() || !RESERVED.iter().all(|r| fams.iter().any(|f| f == r)) {
        return Err("the frozen file: its families are not the reserved eight".to_string());
    }
    let mut kinds: Vec<KindDecl> = Vec::new();
    match json::get(m, "kinds") {
        Some(Value::Arr(ks)) => {
            for k in ks {
                let km = obj(k, "the frozen file: a kind")?;
                let id = text(km, "id", KIND, "the frozen file: a kind")?;
                let lean = text(km, "lean", LEAN, &format!("kind {id}"))?;
                let fam = text(km, "family", PREFIX, &format!("kind {id}"))?;
                if id.split('.').next() != Some(fam.as_str()) || !fams.contains(&fam) {
                    return Err(format!("kind {id} does not begin with its family"));
                }
                if kinds.iter().any(|e| e.id == id) {
                    return Err(format!("kind {id} twice"));
                }
                kinds.push(KindDecl {
                    id,
                    lean,
                    writer: Writer::FactMaker,
                    operands: Vec::new(),
                    listing: Listing::Source,
                    lookups: Vec::new(),
                    empty: None,
                });
            }
        }
        _ => return Err("the frozen file: kinds is not a list".to_string()),
    }
    Ok((fams, kinds))
}

/// One entry read in its form, its digest checked.
fn file(i: usize, e: &Entry) -> Result<KindFile, Refusal> {
    let label = entry_label(&e.sha256);
    let got = sha256::hex(&e.bytes);
    if got != e.sha256 {
        return Err(fault(i, &label, format!("the bytes' sha256 is {got}, not the digest handed in")));
    }
    let doc = json::parse_unique(&e.bytes).map_err(|x| fault(i, &label, format!("not one JSON document: {}", x.reason())))?;
    let m = obj(&doc, "the file").map_err(|w| fault(i, &label, w))?;
    match json::get(m, "schema") {
        Some(Value::Str(s)) if s == OLD_SCHEMA => {
            if got != FROZEN_SHA256 {
                return Err(fault(i, &label, "a file in the frozen file's form that is not the frozen file".to_string()));
            }
            if e.open_to_served {
                return Err(fault(
                    i,
                    "fact-kinds",
                    "the frozen file is migration-only: its entry opens it to served claims".to_string(),
                ));
            }
            let (prefixes, kinds) = old_form(m).map_err(|w| fault(i, "fact-kinds", w))?;
            Ok(KindFile {
                name: "fact-kinds".to_string(),
                prefixes,
                lean: None,
                max_id_length: None,
                kinds,
                constructs: Vec::new(),
                sha256: got,
                migration_only: true,
            })
        }
        Some(Value::Str(s)) if s == FILE_SCHEMA => {
            let (name, prefix, lean, max, kinds, constructs) = new_form(m).map_err(|w| fault(i, &label, w))?;
            Ok(KindFile {
                name,
                prefixes: vec![prefix],
                lean: Some(lean),
                max_id_length: Some(max),
                kinds,
                constructs,
                sha256: got,
                migration_only: !e.open_to_served,
            })
        }
        _ => Err(fault(i, &label, format!("schema is neither {OLD_SCHEMA} nor {FILE_SCHEMA}"))),
    }
}

/// The list handed in, checked. Entries count from 1 in the order given.
pub fn check(entries: &[Entry]) -> Result<KindList, Refusal> {
    let mut files: Vec<KindFile> = Vec::new();
    // each kept file's entry number, as the list's check reads it
    let mut numbers: Vec<usize> = Vec::new();
    for (n, e) in entries.iter().enumerate() {
        let i = n + 1;
        if let Some(j) = entries[..n].iter().position(|d| d.sha256 == e.sha256) {
            if entries[j].bytes == e.bytes {
                if entries[j].open_to_served == e.open_to_served {
                    continue; // a file two callers both hand in stands once
                }
                let why = format!("the digest of entry {} with another mark", j + 1);
                return Err(fault(i, &entry_label(&e.sha256), why));
            }
            // other bytes, whatever the mark: the entry goes on to its own digest check in `file`. The first entry
            // that carries the digest passed `file`, so its bytes hash to it; other bytes pass only if two texts have
            // one SHA-256, and then `beside` judges the file as one of its own.
        }
        let mut f = file(i, e)?;
        // migration-only by a reserved prefix, whatever the entry says (the entry may add the mark, never remove it)
        if f.kinds.iter().any(|k| RESERVED.iter().any(|r| k.id.split('.').next() == Some(*r))) {
            f.migration_only = true;
        }
        beside(i, &f, &files)?;
        files.push(f);
        numbers.push(i);
    }
    // a construct's listed kinds, held against the whole list: each a kind of some file of it
    for (f, i) in files.iter().zip(numbers.iter()) {
        for c in &f.constructs {
            if let ConstructKinds::List(ks) = &c.kinds {
                if let Some(k) = ks.iter().find(|k| !files.iter().any(|o| o.kinds.iter().any(|x| &x.id == *k))) {
                    return Err(fault(*i, &f.name, format!("construct {}: kind {k} is declared by no file of the list", c.id)));
                }
            }
        }
    }
    let list = KindList { files };
    // every lookup a kind declares, held against the whole list
    super::lookup::check_list(&list)?;
    // every kind's empty, held against the whole list
    super::lookup::check_empty(&list)?;
    Ok(list)
}

/// The checks of a file against the files that stand before it in the list. The checks over the languages the list's
/// files declare (each language's subset of a shared closed list; a row over a member not every language declares)
/// are later checks and join here; they are not made yet.
fn beside(i: usize, f: &KindFile, files: &[KindFile]) -> Result<(), Refusal> {
    // the id rule first: it follows from the prefix rules, and is checked on its own so that each has its own refusal line
    for k in &f.kinds {
        if let Some(o) = files.iter().find(|o| o.kinds.iter().any(|x| x.id == k.id)) {
            return Err(fault(i, &f.name, format!("kind {} stands also in file {}", k.id, o.name)));
        }
    }
    for c in &f.constructs {
        if let Some(o) = files.iter().find(|o| o.constructs.iter().any(|x| x.id == c.id)) {
            return Err(fault(i, &f.name, format!("construct {} stands also in file {}", c.id, o.name)));
        }
    }
    for p in &f.prefixes {
        if let Some(o) = files.iter().find(|o| o.prefixes.contains(p)) {
            return Err(fault(i, &f.name, format!("prefix {p} is also the prefix of file {}", o.name)));
        }
    }
    Ok(())
}
