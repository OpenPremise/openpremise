//! The declared PostgreSQL profile's fact-makers, the folder named by its kinds file's prefix `pd`: the list of steps
//! (`STEPS`), in the order of making, and one module a maker. Each maker reads the profile's input as the driver hands
//! it (trunk/step.rs, `Input::Pd`) and the checked vocabulary list, and nothing else: no table, no rule set, no facts
//! document, no file and no clock; it calls no function of the evaluator, holds no state between calls, gives no fact
//! an id and no gap an index, and changes no fact an earlier step made. Nothing the customer wrote stops a maker. A
//! maker stops only on a fault of ours: the checked list holds its kind with operands its code does not know, the
//! driver hands it another stage's input, or a maker that reads the declaration is handed one that is not one JSON
//! object with no key twice (the entry refuses such a declaration before any maker runs).

use crate::eval::kinds::KindList;
use crate::json::{self, Value};
use crate::trunk::step::{Entry, Input, Optional, PdInput, Stop};

mod b67p_m7_decl;
mod b67p_m7_dname;
mod b67p_m7_role;
mod b67p_m7_roster;
mod collector;
mod decl_admin;
mod decl_app;
mod function;
mod function_acl;
pub mod hba;
mod lr_doc;
mod membership;
mod path_entry;
mod privileges;
pub mod rep;
pub mod rls;
mod role;
mod role_reach;
mod schema;
mod schema_acl_item;
mod sd_database;
mod sd_db_create;
mod sd_role;
mod server_release;
mod su_case;
pub mod tls;
mod untrusted_role;
#[cfg(test)]
mod withheld_cases;

/// The steps' names: a closed list in code, never taken from an input. A later step's name is a later member.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Name {
    DeclAdmin,
    DeclApp,
    ServerRelease,
    Role,
    B67pM7Roster,
    B67pM7Role,
    B67pM7Dname,
    B67pM7Decl,
    UntrustedRole,
    SdRole,
    Membership,
    Function,
    FunctionAcl,
    Schema,
    SchemaAclItem,
    PathEntry,
    SdDatabase,
    SdDbCreate,
    Collector,
    SuCase,
    LrDoc,
    Priv1Case,
    Priv2Case,
    Priv3Case,
    Priv4Case,
    Priv5Case,
    Priv6Case,
    GopCase,
}

impl Name {
    /// The step's name as the driver's lines write it.
    pub const fn word(self) -> &'static str {
        match self {
            Name::DeclAdmin => "decl_admin",
            Name::DeclApp => "decl_app",
            Name::ServerRelease => "server_release",
            Name::Role => "role",
            Name::B67pM7Roster => "b67p_m7_roster",
            Name::B67pM7Role => "b67p_m7_role",
            Name::B67pM7Dname => "b67p_m7_dname",
            Name::B67pM7Decl => "b67p_m7_decl",
            Name::UntrustedRole => "untrusted_role",
            Name::SdRole => "sd_role",
            Name::Membership => "membership",
            Name::Function => "function",
            Name::FunctionAcl => "function_acl",
            Name::Schema => "schema",
            Name::SchemaAclItem => "schema_acl_item",
            Name::PathEntry => "path_entry",
            Name::SdDatabase => "sd_database",
            Name::SdDbCreate => "sd_db_create",
            Name::Collector => "collector",
            Name::SuCase => "su_case",
            Name::LrDoc => "lr_doc",
            Name::Priv1Case => "priv1_case",
            Name::Priv2Case => "priv2_case",
            Name::Priv3Case => "priv3_case",
            Name::Priv4Case => "priv4_case",
            Name::Priv5Case => "priv5_case",
            Name::Priv6Case => "priv6_case",
            Name::GopCase => "gop_case",
        }
    }
}

/// The list of steps, in the ruled order of making: one entry a step, its name, its maker's module, its function and
/// the earlier steps whose facts it reads.
pub const STEPS: &[Entry] = &[
    Entry { name: Name::DeclAdmin.word(), module: "pd/decl_admin.rs", step: decl_admin::make, reads: &[] },
    Entry { name: Name::DeclApp.word(), module: "pd/decl_app.rs", step: decl_app::make, reads: &[] },
    Entry { name: Name::ServerRelease.word(), module: "pd/server_release.rs", step: server_release_step, reads: &[] },
    Entry { name: Name::Role.word(), module: "pd/role.rs", step: role::make, reads: &[] },
    Entry { name: Name::B67pM7Roster.word(), module: "pd/b67p_m7_roster.rs", step: b67p_m7_roster::make, reads: &[] },
    Entry { name: Name::B67pM7Role.word(), module: "pd/b67p_m7_role.rs", step: b67p_m7_role::make, reads: &[] },
    Entry { name: Name::B67pM7Dname.word(), module: "pd/b67p_m7_dname.rs", step: b67p_m7_dname::make, reads: &[] },
    Entry { name: Name::B67pM7Decl.word(), module: "pd/b67p_m7_decl.rs", step: b67p_m7_decl::make, reads: &[] },
    Entry { name: Name::UntrustedRole.word(), module: "pd/untrusted_role.rs", step: untrusted_role::make, reads: &[] },
    Entry { name: Name::SdRole.word(), module: "pd/sd_role.rs", step: sd_role::make, reads: &[] },
    Entry { name: Name::Membership.word(), module: "pd/membership.rs", step: membership::make, reads: &[] },
    Entry { name: Name::Function.word(), module: "pd/function.rs", step: function::make, reads: &[] },
    Entry { name: Name::FunctionAcl.word(), module: "pd/function_acl.rs", step: function_acl::make, reads: &[] },
    Entry { name: Name::Schema.word(), module: "pd/schema.rs", step: schema::make, reads: &[] },
    Entry { name: Name::SchemaAclItem.word(), module: "pd/schema_acl_item.rs", step: schema_acl_item::make, reads: &[] },
    Entry { name: Name::PathEntry.word(), module: "pd/path_entry.rs", step: path_entry::make, reads: &[] },
    Entry { name: Name::SdDatabase.word(), module: "pd/sd_database.rs", step: sd_database::make, reads: &[] },
    Entry { name: Name::SdDbCreate.word(), module: "pd/sd_db_create.rs", step: sd_db_create::make, reads: &[] },
    Entry { name: Name::Collector.word(), module: "pd/collector.rs", step: collector::make, reads: &[] },
    Entry { name: Name::SuCase.word(), module: "pd/su_case.rs", step: su_case::make, reads: &[] },
    Entry { name: Name::LrDoc.word(), module: "pd/lr_doc.rs", step: lr_doc::make, reads: &[] },
    Entry { name: Name::Priv1Case.word(), module: "pd/privileges/priv1.rs", step: privileges::priv1::make, reads: &[] },
    Entry { name: Name::Priv2Case.word(), module: "pd/privileges/priv2.rs", step: privileges::priv2::make, reads: &[] },
    Entry { name: Name::Priv3Case.word(), module: "pd/privileges/priv3.rs", step: privileges::priv3::make, reads: &[] },
    Entry { name: Name::Priv4Case.word(), module: "pd/privileges/priv4.rs", step: privileges::priv4::make, reads: &[] },
    Entry { name: Name::Priv5Case.word(), module: "pd/privileges/priv5.rs", step: privileges::priv5::make, reads: &[] },
    Entry { name: Name::Priv6Case.word(), module: "pd/privileges/priv6.rs", step: privileges::priv6::make, reads: &[] },
    Entry { name: Name::GopCase.word(), module: "pd/privileges/gop.rs", step: privileges::gop::make, reads: &[] },
];

/// The profile's input, or a stop where the driver hands another stage's.
fn input(given: &Input) -> Result<&PdInput, Stop> {
    match given {
        Input::Pd(p) => Ok(p),
        Input::My(_) => Err(Stop),
        Input::Po(_) => Err(Stop),
        Input::Ho(_) => Err(Stop),
        Input::Py(_) => Err(Stop),
        Input::Js(_) | Input::Express { .. } => Err(Stop),
    }
}

/// A stop where the checked list does not hold the kind with exactly these operands in this order: the step's code
/// knows no other form of its kind.
fn known(kinds: &KindList, kind: &str, operands: &[&str]) -> Result<(), Stop> {
    let decl = kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == kind).ok_or(Stop)?;
    let names: Vec<&str> = decl.operands.iter().map(|o| o.name.as_str()).collect();
    if names == operands { Ok(()) } else { Err(Stop) }
}

/// The declaration's members, where its bytes are one JSON object with no key twice; the plain stop otherwise (the
/// entry refuses such a declaration before any maker runs, so a maker handed one is handed a fault of ours).
fn declaration(p: &PdInput) -> Result<Vec<(String, Value)>, Stop> {
    match json::parse_unique(&p.declaration) {
        Ok(Value::Obj(m)) => Ok(m),
        _ => Err(Stop),
    }
}

/// The snapshot's members, where its bytes are one JSON object with no key twice (the parse that refuses a key
/// written twice, at any depth); none otherwise.
fn snapshot(p: &PdInput) -> Option<Vec<(String, Value)>> {
    match json::parse_unique(&p.snapshot) {
        Ok(Value::Obj(m)) => Some(m),
        _ => None,
    }
}

/// A list every member of which is a text: its texts in their order; none for any other value.
fn texts(v: &Value) -> Option<Vec<&str>> {
    match v {
        Value::Arr(a) => a.iter().map(Value::as_str).collect(),
        _ => None,
    }
}

/// The greatest length, in bytes, of a declared name a fact of pd.decl_admin or pd.decl_app is made from: the
/// kinds' `idlen`.
const DECLARED_NAME_IDLEN: usize = 128;

/// A declared list's state word and, where it is `declared`, its distinct names in the order first written: one test,
/// which the declared names' makers and the role maker's two words both read. `absent` where the key is left out;
/// `not_of_type` where its value is no list or a list one of whose members is no text; `item_over_length` where it is
/// a list of texts one of which is longer than the kinds' id allows; `declared` otherwise, every item of the list
/// then a fact. No name is given in any state but `declared`.
fn declared_list<'a>(decl: &'a [(String, Value)], key: &str) -> (&'static str, Vec<&'a str>) {
    let v = match json::get(decl, key) {
        None => return ("absent", Vec::new()),
        Some(v) => v,
    };
    let names = match texts(v) {
        None => return ("not_of_type", Vec::new()),
        Some(n) => n,
    };
    if names.iter().any(|n| n.len() > DECLARED_NAME_IDLEN) {
        return ("item_over_length", Vec::new());
    }
    let mut seen: Vec<&str> = Vec::new();
    for n in names {
        if !seen.contains(&n) {
            seen.push(n);
        }
    }
    ("declared", seen)
}

/// A declared list of names (`listing declared omit may`): one fact a distinct name, in the order first written, where
/// the list's state is `declared`; no fact in any other state. A declaration that is not one JSON object with no key
/// twice is the plain stop (`declaration`).
fn declared_names(given: &crate::trunk::step::Handed, kind: &str, key: &str) -> crate::trunk::step::Returned {
    known(given.kinds, kind, &["name"])?;
    let p = input(given.input)?;
    let decl = declaration(p)?;
    let (_, names) = declared_list(&decl, key);
    Ok(names
        .into_iter()
        .map(|n| crate::trunk::step::Made {
            kind: kind.to_string(),
            status: crate::trunk::step::Status::Known,
            values: vec![Value::Str(n.to_string())],
        })
        .collect())
}

/// A file of the input that is not required: its bytes where handed.
fn handed(o: &Optional) -> Option<&[u8]> {
    match o {
        Optional::Handed(b) => Some(b),
        Optional::NotHanded => None,
    }
}

/// The side file as every maker of the profile reads it: the file's bytes where the input hands it, parsed by
/// `json::parse_unique`; none where it is not handed. A side file that writes a key twice in one object, or is nested
/// deeper than the parse's bound, is not read: it is given as the parse's error, as a file that is no JSON is.
fn sidecar(p: &PdInput) -> Option<Result<Value, json::ParseError>> {
    handed(&p.sidecar).map(json::parse_unique)
}

/// The operands of pd.server_release, in the kind's declared order.
const SERVER_RELEASE_OPERANDS: [&str; 12] = [
    "doc",
    "major",
    "side_major",
    "release_int",
    "snap_release_int",
    "release_held",
    "side_major_held",
    "snap_release_held",
    "release_state",
    "side_major_state",
    "snap_release_state",
    "release_pair",
];

/// Where each of them but the last stands among the seventeen values `server_release::server_release` returns; the
/// last, `release_pair`, is made from four of them (`release_pair`).
const SERVER_RELEASE_PLACES: [usize; 11] = [0, 1, 4, 6, 8, 9, 10, 11, 13, 14, 15];

/// The word pd.server_release's step writes as `snap_release_state` and as `release_pair` where the snapshot was not
/// read (`snapshot`).
const SNAPSHOT_NOT_READ: &str = "snapshot_not_read";

/// Step 3, pd.server_release: one fact a document. It reads the declaration, the sidecar file, the snapshot and the
/// three raw files from the profile's input and calls the function of server_release.rs. The declaration is read
/// first, by `declaration`: one that is not one JSON object with no key twice is the plain stop, whatever the snapshot
/// is, and its members are handed as an object. The snapshot is read where it is one JSON object with no key twice
/// (`snapshot`) and NOT READ otherwise (it does not parse, or parses as another value); it is handed as the refusing
/// parse gives it, a null where it does not parse. Where it was not read, `snap_release_state` and `release_pair` are
/// both `snapshot_not_read`, written here; `snap_release_held` is false also there and `snap_release_int` a null, so a
/// rule reads `snap_release_state` first. Where it was read, `absent` is a snapshot read that holds no release, and the
/// last operand, `release_pair`, is the two numbers' word (`release_pair`). The sidecar file is read by `sidecar` (the
/// refusing parse) and handed as its parse came out.
fn server_release_step(given: &crate::trunk::step::Handed) -> crate::trunk::step::Returned {
    known(given.kinds, "pd.server_release", &SERVER_RELEASE_OPERANDS)?;
    let p = input(given.input)?;
    let decl = Value::Obj(declaration(p)?);
    let snap_read = snapshot(p).is_some();
    let snap = json::parse_unique(&p.snapshot).unwrap_or(Value::Null);
    let side = sidecar(p);
    let all = server_release::server_release(
        &decl,
        side.as_ref().map(|r| r.as_ref().map_err(|e| *e)),
        &snap,
        handed(&p.pg_hba_conf),
        handed(&p.postgresql_auto_conf),
        handed(&p.postgresql_conf),
    );
    let mut values: Vec<Value> = SERVER_RELEASE_PLACES.iter().map(|&i| all[i].clone()).collect();
    if snap_read {
        values.push(Value::Str(release_pair(&all[9], &all[6], &all[11], &all[8]).to_string()));
    } else {
        // `snap_release_state`, the eleventh operand (values index 10), and the pair
        values[10] = Value::Str(SNAPSHOT_NOT_READ.to_string());
        values.push(Value::Str(SNAPSHOT_NOT_READ.to_string()));
    }
    Ok(vec![crate::trunk::step::Made {
        kind: "pd.server_release".to_string(),
        status: crate::trunk::step::Status::Known,
        values,
    }])
}

/// `release_pair`, what the document holds of its server's release in its two numbers, the sidecar's and the
/// snapshot's, by equality alone and no arithmetic, from their holders as the maker writes them: `none_held` where
/// neither holder is true, `one_held` where exactly one is; where both are, `same` where the two numbers are one
/// (both are written with no leading zero, so one text is one number) and `differ` where they are two.
fn release_pair(release_held: &Value, release_int: &Value, snap_held: &Value, snap_int: &Value) -> &'static str {
    match (release_held, snap_held) {
        (Value::Bool(true), Value::Bool(true)) => match (release_int, snap_int) {
            (Value::Int(a), Value::Int(b)) if a == b => "same",
            _ => "differ",
        },
        (Value::Bool(true), _) | (_, Value::Bool(true)) => "one_held",
        _ => "none_held",
    }
}

/// The five majors written as their word.
pub(crate) const MAJORS: [&str; 5] = ["14", "15", "16", "17", "18"];

/// The server's major, the one integer its own reports give: from the sidecar's `server.server_version_num` and the
/// snapshot's `collection.server_version_num`, each as its state as the maker writes it (`held`; `absent` where it is
/// not sent; `unreadable` where it is sent and is no release number we read) with its integer. Where both are held
/// and are one number, or one is held and the other is not sent, that number divided by 10000 (the quotient, its
/// fraction dropped); none where neither is held, where the two are two numbers, or where one is held and the other
/// is sent but not held (a report present and unusable, which may hide another release): the server's major is then
/// not read. A snapshot that is not read (not one JSON object with no key twice), or one whose `collection` member
/// is sent and is no object, is a report sent and not held (`snapshot_report`).
fn release_major(release_state: &str, release_int: &Value, snap_state: &str, snap_int: &Value) -> Option<i128> {
    let n = match (release_state, snap_state) {
        ("held", "held") => match (release_int, snap_int) {
            (Value::Int(a), Value::Int(b)) if a == b => a,
            _ => return None,
        },
        ("held", "absent") => match release_int {
            Value::Int(a) => a,
            _ => return None,
        },
        ("absent", "held") => match snap_int {
            Value::Int(b) => b,
            _ => return None,
        },
        _ => return None,
    };
    n.parse::<i128>().ok().map(|n| n / 10000)
}

/// The state of the snapshot's report of its release as `release_major` reads it: the state the maker writes
/// (`state`) where the snapshot is one JSON object whose `collection` member is an object or is not sent;
/// `unreadable` where the snapshot is one object whose `collection` member is sent and is no object (the block of the
/// report was sent and is not read, so it may hide another release), and where the snapshot is any other value (it
/// was sent and is not read). pd.server_release's own state operand is not this: it stays as the maker writes it.
fn snapshot_report<'a>(snapshot: &Value, state: &'a str) -> &'a str {
    match snapshot {
        Value::Obj(_) => match snapshot.get("collection") {
            None | Some(Value::Obj(_)) => state,
            Some(_) => "unreadable",
        },
        _ => "unreadable",
    }
}

/// The server's major of the profile's input, by `release_major`, from the very values pd.server_release's step
/// hands its two release numbers from: the sidecar by `sidecar`, the snapshot as the refusing parse gives it (a null
/// where it does not parse, so that its number is not held). Every maker that reads the major hands this to the one
/// rule, `major_word`.
fn server_major(p: &PdInput) -> Option<i128> {
    let snap = json::parse_unique(&p.snapshot).unwrap_or(Value::Null);
    let side = sidecar(p);
    let all = server_release::server_release(
        &Value::Null,
        side.as_ref().map(|r| r.as_ref().map_err(|e| *e)),
        &snap,
        None,
        None,
        None,
    );
    let state = |v: &Value| match v {
        Value::Str(t) => t.clone(),
        _ => String::new(),
    };
    release_major(&state(&all[13]), &all[6], snapshot_report(&snap, &state(&all[15])), &all[8])
}

/// A major as its word: one of the five majors 14 to 18, `outside` for any other integer.
fn server_major_word(n: i128) -> &'static str {
    let t = n.to_string();
    MAJORS.iter().copied().find(|m| *m == t.as_str()).unwrap_or("outside")
}

/// The major's word, one of a closed list of ten, by the ONE RULE that pd.server_release's `major`, pd.role's
/// `su1_major`, pd.b67p_m7_role's `b67p_major`, pd.su_case's `major` and the roster's major all read: `decl` is the
/// declaration's members where the refusing parse reads it as one JSON object (mod.rs, `declaration`), none
/// otherwise; `server` is the server's major (`server_major`, `release_major`), none where it is not read. `unread`
/// where `decl` is none: no input reaches that arm at run time, since a declaration not read is the plain stop before
/// this is called (server_release.rs still hands none for a value that is no object, and none such arrives). Where
/// the declaration is read and holds no key `major`, the major is the server's own reported release: its word where it
/// is one of the five majors 14 to 18, `outside` where it is any other integer (a major we do not read: a limit of
/// ours), and `absent` where the server's major is not read. Where the key holds an integer, the declared major: its
/// word where it is one of the five majors, `outside` where it is another integer from 10 to 99, `not_a_major` where
/// it is any other integer (below 10 or above 99, a release number among them); `not_integer` where the key holds any
/// other value (a text, a truth value, a null, a list, an object; a number with a fraction is refused by the parse).
/// A declared major is not set beside the server's here: one that differs from the server's release is read by the
/// rules, which hold the release apart. One run has one major: every maker hands the same two things.
fn major_word(decl: Option<&[(String, Value)]>, server: Option<i128>) -> &'static str {
    let decl = match decl {
        Some(d) => d,
        None => return "unread",
    };
    match json::get(decl, "major") {
        None => server.map_or("absent", server_major_word),
        Some(Value::Int(s)) => match MAJORS.iter().copied().find(|m| *m == s.as_str()) {
            Some(m) => m,
            // the parse writes an integer with no leading zero and no plus sign: two digits, the first
            // not 0, is 10 to 99
            None if s.len() == 2 && s.bytes().all(|c| c.is_ascii_digit()) && !s.starts_with('0') => "outside",
            None => "not_a_major",
        },
        Some(_) => "not_integer",
    }
}

/// The major in force as its word, by the one rule (`major_word`), where the word is one of the five majors; none
/// for any other of the ten.
fn declared_major(decl: &[(String, Value)], server: Option<i128>) -> Option<&'static str> {
    Some(major_word(Some(decl), server)).filter(|w| MAJORS.contains(w))
}

/// The snapshot's role list, from the snapshot alone, by the ONE TEST pd.role's maker and the three makers that copy
/// its word all read (role.rs and `role_list` both call it): its whole word and the rows a pd.role fact is written
/// for, each with its name, in the list's order. The list is shown only where the snapshot (read by the refusing
/// parse) holds `roles` as a list, `collection.unreadable_views` is a list of texts and does not name `pg_roles`; a
/// row is read where it is an object whose name is a text (`rolname` where the row holds that key, else `name`) other
/// than `WITHHELD_VALUE`; a row named by that text names no role, as a row with no name; a name on more than one read
/// row gives no row. The word takes the first that applies of `unread` (no snapshot, or
/// the list not shown), `row_no_name`, `name_twice`, `no_role` (shown, no row); `complete` otherwise.
/// The text the collecting program writes in place of a value it withholds whole: a role's name among them.
pub(crate) const WITHHELD_VALUE: &str = "<withheld: structured value>";

/// A value the snapshot sends where a name stands, as a maker reads it: the value itself, except that the
/// withheld-value text is read as a key not sent. That text is never a name; a rule that needs the name then reads it
/// not known (the read is not whole), never as a name that matches or misses another.
fn named(v: Option<&Value>) -> Option<&Value> {
    v.filter(|x| x.as_str() != Some(WITHHELD_VALUE))
}

/// Whether a text is the withheld-value text, which is never a name.
fn withheld(t: &str) -> bool {
    t == WITHHELD_VALUE
}

/// The first word of the line the collecting program writes in place of a line it withholds whole (a rule of the
/// access file, a setting, another line of a file it parses): `!collect_pg-withheld line N reason CODE`, with
/// ` setting NAME` after it or not. No record type, setting name or comment begins with `!`.
pub(crate) const WITHHELD_LINE: &str = "!collect_pg-withheld";

/// The marker's reasons: the closed list of the marker contract ("`<CODE>` must be in `MARKER_REASONS`"), the same
/// sixteen codes, in the same order, as the collecting program's `MARKER_REASONS` and the serving layer's copy of it.
/// A code of the marker's form that is not one of these makes no marker.
pub(crate) const WITHHELD_LINE_REASONS: [&str; 16] = [
    "HBA-UNTERMINATED-QUOTE",
    "HBA-POSITIONAL",
    "HBA-OVER-LENGTH",
    "HBA-SECRET-LEFT",
    "HBA-CONTROL-CHARACTER",
    "HBA-CONTINUATION",
    "CONF-UNPARSED-LINE",
    "CONF-UNTERMINATED-VALUE",
    "CONF-TRAILING-TEXT",
    "CONF-SECRET-LEFT",
    "CONF-CONTROL-CHARACTER",
    "PLAIN-SECRET-PATTERN",
    "PLAIN-CONTROL-CHARACTER",
    "MARKER-COLLISION",
    "HBA-TRAILING-BACKSLASH",
    "PLAIN-TRAILING-BACKSLASH",
];

/// The earlier collecting program's whole-line comment marker text.
pub(crate) const EARLIER_MARKER: &str =
    "\x23 [collect_pg: line withheld, an authentication secret pattern could not be stripped field by field]";

/// The sidecar `redaction_withheld` label for a comment line withheld whole in `raw/pg_hba.conf`.
const EARLIER_HBA_COMMENT_LABEL: &str = "line:comment:withheld_whole";

/// The reason a line gives where it is exactly the collecting program's marker for its own physical line `n`
/// (`WITHHELD_LINE`): one blank between the words and none before or after them; N the line's number as written
/// with no leading 0 (nine digits at most); CODE a capital letter, then one or more capital letters, digits and `-`,
/// and one of the contract's reasons (`WITHHELD_LINE_REASONS`); NAME a small letter or `_`, then at most 62 small
/// letters, digits, `_` and `.`. None for any other line, also one that only begins like the marker, names another
/// line's number or gives a reason outside the contract's list. The ` setting NAME` part is read wherever it stands,
/// as the contract's grammar allows it on every marker, though the program writes it only for a setting.
fn withheld_line(line: &str, n: usize) -> Option<&str> {
    let w: Vec<&str> = line.split(' ').collect();
    let number = |t: &str| t.len() <= 9 && t == n.to_string();
    let code = |t: &str| {
        let b = t.as_bytes();
        b.len() >= 2
            && b[0].is_ascii_uppercase()
            && b.iter().all(|c| c.is_ascii_uppercase() || c.is_ascii_digit() || *c == b'-')
    };
    let name = |t: &str| {
        let b = t.as_bytes();
        (1..=63).contains(&b.len())
            && (b[0].is_ascii_lowercase() || b[0] == b'_')
            && b.iter().all(|c| c.is_ascii_lowercase() || c.is_ascii_digit() || *c == b'_' || *c == b'.')
    };
    let marker = (w.len() == 5 || (w.len() == 7 && w[5] == "setting" && name(w[6])))
        && w[0] == WITHHELD_LINE
        && w[1] == "line"
        && number(w[2])
        && w[3] == "reason"
        && code(w[4])
        && WITHHELD_LINE_REASONS.contains(&w[4]);
    marker.then(|| w[4])
}

/// Whether raw file bytes contain any valid later withheld-line marker on its own 1-based physical LF line.
pub(crate) fn has_withheld_line(bytes: &[u8]) -> bool {
    for (i, raw) in bytes.split(|&b| b == b'\n').enumerate() {
        let Ok(line) = std::str::from_utf8(raw) else { continue };
        let body = line.strip_suffix('\r').unwrap_or(line);
        if withheld_line(body, i + 1).is_some() {
            return true;
        }
    }
    false
}

/// Count exact occurrences of `EARLIER_MARKER`: split at LF (dropping a final empty piece), cut each piece's trailing
/// CR run, and split again on every Python `str.splitlines` boundary.
fn earlier_marker_count(bytes: &[u8]) -> usize {
    let needle = EARLIER_MARKER.as_bytes();
    if bytes.len() < needle.len() || !bytes.windows(needle.len()).any(|w| w == needle) {
        return 0;
    }
    let trimmed = bytes.strip_suffix(b"\n").unwrap_or(bytes);
    let mut count = 0usize;
    for raw in trimmed.split(|&b| b == b'\n') {
        let text = String::from_utf8_lossy(raw);
        let body = text.trim_end_matches('\r');
        for part in body.split(|c: char| {
            matches!(c, '\r' | '\x0b' | '\x0c' | '\x1c' | '\x1d' | '\x1e' | '\u{0085}' | '\u{2028}' | '\u{2029}')
        }) {
            if part == EARLIER_MARKER {
                count += 1;
            }
        }
    }
    count
}

/// Whether `raw/pg_hba.conf` passes the earlier-marker sidecar accounting (server mode): with zero markers, no
/// sidecar is read; with one or more markers, the sidecar must parse as a JSON object (duplicate keys keep their last
/// value), must not mix generations (holding both `connection` and `session` objects), must carry surviving
/// `redaction_withheld` rows for `"raw/pg_hba.conf"` with no `line:` label other than `line:comment:withheld_whole`,
/// and the summed comment count must cover every marker.
pub(crate) fn earlier_hba_markers_ok(hba_bytes: &[u8], sidecar_bytes: Option<&[u8]>) -> bool {
    let k = earlier_marker_count(hba_bytes);
    if k == 0 {
        return true;
    }
    let Some(side_bytes) = sidecar_bytes else { return false };
    let Ok(Value::Obj(obj)) = json::parse(side_bytes) else { return false };
    if matches!(json::get(&obj, "connection"), Some(Value::Obj(_)))
        && matches!(json::get(&obj, "session"), Some(Value::Obj(_)))
    {
        return false;
    }
    let Some(Value::Arr(rows)) = json::get(&obj, "redaction_withheld") else { return false };
    let mut saw_file_row = false;
    let mut budget: u128 = 0;
    for row in rows {
        let Value::Obj(m) = row else { continue };
        let Some(Value::Str(file)) = json::get(m, "file") else { continue };
        let Some(Value::Str(field)) = json::get(m, "field") else { continue };
        let Some(Value::Int(t)) = json::get(m, "count") else { continue };
        if t.starts_with('-') {
            continue;
        }
        let Ok(c) = t.parse::<u128>() else { continue };
        if c == 0 {
            continue;
        }
        if file != "raw/pg_hba.conf" {
            continue;
        }
        saw_file_row = true;
        if field.starts_with("line:") && field != EARLIER_HBA_COMMENT_LABEL {
            return false;
        }
        if field == EARLIER_HBA_COMMENT_LABEL {
            budget = budget.saturating_add(c);
        }
    }
    saw_file_row && (k as u128) <= budget
}

/// Whether raw file bytes contain any earlier whole-line comment marker.
pub(crate) fn has_earlier_marker(bytes: &[u8]) -> bool {
    earlier_marker_count(bytes) > 0
}

/// Whether a PostgreSQL settings file (`postgresql.conf` or `postgresql.auto.conf`) carries any withheld-line marker
/// (later or earlier form), in which case settings readers fail closed.
pub(crate) fn settings_file_has_marker(bytes: &[u8]) -> bool {
    has_withheld_line(bytes) || has_earlier_marker(bytes)
}

fn role_rows(snap: Option<&[(String, Value)]>) -> (&'static str, Vec<(&Value, &str)>) {
    let (word, read, _) = role_read(snap);
    (word, read)
}

/// The role list as `role_rows` reads it (its word and its rows, the same), with WHAT LEFT IT NOT WHOLE kept apart
/// (`Causes`): a row named by the withheld-value text is the withheld cause; a row with no name of any other form, a
/// plain name on two read rows, a list shown with no row, and the list not shown are each another fault. Every row is
/// looked at, so a row named by the withheld text never hides a plain name written twice. The word is not moved by
/// the causes: its first that applies stands as before.
fn role_read(snap: Option<&[(String, Value)]>) -> (&'static str, Vec<(&Value, &str)>, Causes) {
    let snap = match snap {
        Some(s) => s,
        None => return ("unread", Vec::new(), Causes::OTHER),
    };
    let unreadable = json::get(snap, "collection").and_then(|c| c.get("unreadable_views")).and_then(texts);
    let rows: &[Value] = match (json::get(snap, "roles"), unreadable) {
        (Some(Value::Arr(a)), Some(u)) if !u.contains(&"pg_roles") => a,
        _ => return ("unread", Vec::new(), Causes::OTHER),
    };
    let written: Vec<Option<&str>> = rows
        .iter()
        .map(|row| match row {
            Value::Obj(m) => match json::get(m, "rolname") {
                Some(v) => v.as_str(),
                None => json::get(m, "name").and_then(Value::as_str),
            },
            _ => None,
        })
        .collect();
    // a row named by the withheld-value text names no role
    let names: Vec<Option<&str>> = written.iter().copied().map(|n| n.filter(|n| *n != WITHHELD_VALUE)).collect();
    let twice = |n: &str| names.iter().filter(|m| **m == Some(n)).count() > 1;
    let mut causes = Causes::default();
    for (w, n) in written.iter().zip(names.iter()) {
        if n.is_none() {
            causes.add(*w == Some(WITHHELD_VALUE));
        }
    }
    if names.iter().flatten().any(|n| twice(n)) || rows.is_empty() {
        causes.add(false);
    }
    let word = if names.iter().any(Option::is_none) {
        "row_no_name"
    } else if names.iter().flatten().any(|n| twice(n)) {
        "name_twice"
    } else if rows.is_empty() {
        "no_role"
    } else {
        "complete"
    };
    let read = rows.iter().zip(names.iter()).filter_map(|(r, n)| n.filter(|n| !twice(n)).map(|n| (r, n))).collect();
    (word, read, causes)
}

/// WHAT LEFT A READ NOT WHOLE, kept apart: the withheld-value text read where a name stands (`withheld`), and any other
/// fault (`other`). A read is whole where neither stands. The readers that keep them apart (`role_read`,
/// `membership_read` and the row security group's walk and policies) look at every check of their input, none
/// skipped because an earlier one failed, so that a read the withheld text alone stopped is told from one that
/// another fault stopped too.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
struct Causes {
    withheld: bool,
    other: bool,
}

impl Causes {
    /// Another fault alone.
    const OTHER: Causes = Causes { withheld: false, other: true };

    /// One more cause: the withheld text where `withheld`, another fault otherwise.
    fn add(&mut self, withheld: bool) {
        if withheld {
            self.withheld = true;
        } else {
            self.other = true;
        }
    }

    /// The causes of another read joined to these.
    fn join(&mut self, c: Causes) {
        self.withheld |= c.withheld;
        self.other |= c.other;
    }

    /// No cause stands: the read is whole.
    fn whole(self) -> bool {
        !self.withheld && !self.other
    }

    /// The withheld text is the only cause that stands.
    fn withheld_only(self) -> bool {
        self.withheld && !self.other
    }
}

/// The role list's whole word and the names a pd.role fact is written for, in the list's order (`role_rows`).
fn role_list(snap: Option<&[(String, Value)]>) -> (&'static str, Vec<&str>) {
    let (word, rows) = role_rows(snap);
    (word, rows.into_iter().map(|(_, n)| n).collect())
}

/// A row's member as a truth value, null where it is left out or is no truth value.
fn truth(row: &Value, member: &str) -> Value {
    match row.get(member) {
        Some(Value::Bool(b)) => Value::Bool(*b),
        _ => Value::Null,
    }
}

/// Whether the snapshot does NOT SHOW a member a maker reads: its `collection.not_observed_fields` names the member
/// itself or one of the fields read from its rows (written `member[].field`), or its `collection.unreadable_views`
/// names the catalog view the member comes from. A name is a text of the value where it is a list, or a key of it
/// where it is an object (the collector writes `not_observed_fields` as an object, each key a field it did not read).
fn hidden(snap: &[(String, Value)], member: &str, view: &str, fields: &[&str]) -> bool {
    let coll = json::get(snap, "collection");
    let named = |key: &str| -> Vec<&str> {
        match coll.and_then(|c| c.get(key)) {
            Some(Value::Arr(a)) => a.iter().filter_map(Value::as_str).collect(),
            Some(Value::Obj(m)) => m.iter().map(|(k, _)| k.as_str()).collect(),
            _ => Vec::new(),
        }
    };
    let not_observed = named("not_observed_fields");
    named("unreadable_views").contains(&view)
        || not_observed.contains(&member)
        || fields.iter().any(|f| not_observed.iter().any(|n| n.strip_prefix(member).and_then(|r| r.strip_prefix("[].")) == Some(*f)))
}

/// A list of the snapshot that is SHOWN: the member's value where it is a list and the snapshot does not name it as
/// not shown (`hidden`); none otherwise.
fn shown<'a>(snap: &'a [(String, Value)], member: &str, view: &str, fields: &[&str]) -> Option<&'a [Value]> {
    if hidden(snap, member, view, fields) {
        return None;
    }
    match json::get(snap, member) {
        Some(Value::Arr(a)) => Some(a),
        _ => None,
    }
}

/// The greatest length, in code points, of a declared untrusted role's name: the kind's id length.
const UNTRUSTED_NAME_IDLEN: usize = 64;

/// The declaration's `untrusted_roles`, by the ONE TEST pd.untrusted_role's maker and every kind that carries its word
/// `untr_state` read: the word and, where it is `declared`, the names in their order. The first that applies of
/// `absent` (no such key); `not_of_type` (no list, or a member that is no text); `item_empty` (an empty text);
/// `item_over_length` (a text over 64 code points); `name_twice` (one text on two items); `declared` otherwise, an empty
/// list among them. No name is given in any state but `declared`.
fn untrusted(decl: &[(String, Value)]) -> (&'static str, Vec<&str>) {
    let v = match json::get(decl, "untrusted_roles") {
        None => return ("absent", Vec::new()),
        Some(v) => v,
    };
    let names = match texts(v) {
        None => return ("not_of_type", Vec::new()),
        Some(n) => n,
    };
    if names.iter().any(|n| n.is_empty()) {
        return ("item_empty", Vec::new());
    }
    if names.iter().any(|n| n.chars().count() > UNTRUSTED_NAME_IDLEN) {
        return ("item_over_length", Vec::new());
    }
    if names.iter().enumerate().any(|(i, n)| names[..i].contains(n)) {
        return ("name_twice", Vec::new());
    }
    ("declared", names)
}

/// The membership list of the snapshot, by the ONE TEST pd.sd_membership's maker and every kind that carries its word
/// `edges_read` read: the word and the rows a fact is written for, each its place in the list (0 first) and the role
/// it GRANTS (`roleid`). The list is read where it is SHOWN (`shown`: `memberships`, the view `pg_auth_members`); a row
/// is read where it is an object whose `member` and `roleid` are texts. `unread` where there is no snapshot or the list
/// is not shown; `row_unreadable` where a row is not read, or where a read row's `member` or `roleid` is the
/// withheld-value text (no name: the row is read and its fact written, but whom it joins to what is not known, so the
/// list is not read whole); `complete` otherwise, an empty list among them.
fn memberships(snap: Option<&[(String, Value)]>) -> (&'static str, Vec<(usize, &str)>) {
    let (word, read, _) = membership_read(snap);
    (word, read)
}

/// The membership list as `memberships` reads it (its word and its rows, the same), with WHAT LEFT IT NOT WHOLE kept
/// apart (`Causes`): a read row whose `member` or `roleid` is the withheld-value text is the withheld cause; a row not
/// read (no object, or a `member` or `roleid` that is no text) and the list not shown are each another fault. Every
/// row is looked at.
fn membership_read(snap: Option<&[(String, Value)]>) -> (&'static str, Vec<(usize, &str)>, Causes) {
    let rows = match snap.and_then(|s| shown(s, "memberships", "pg_auth_members", &["member", "roleid"])) {
        Some(r) => r,
        None => return ("unread", Vec::new(), Causes::OTHER),
    };
    let mut causes = Causes::default();
    let read: Vec<(usize, &str)> = rows
        .iter()
        .enumerate()
        .filter_map(|(i, r)| match r {
            Value::Obj(m) => match (json::get(m, "member").and_then(Value::as_str), json::get(m, "roleid").and_then(Value::as_str)) {
                (Some(member), Some(role)) => {
                    // the withheld-value text names no role: the row is read, the list not read whole
                    if withheld(member) || withheld(role) {
                        causes.add(true);
                    }
                    Some((i, role))
                }
                _ => None,
            },
            _ => None,
        })
        .collect();
    if read.len() != rows.len() {
        causes.add(false);
    }
    (if causes.whole() { "complete" } else { "row_unreadable" }, read, causes)
}

/// The snapshot's functions as the declared function's ONE TEST reads them: `fn_state` and, where it is `one_definer`,
/// the definer's row. The list is read where it is SHOWN (`functions`, the view `pg_proc`). The first that applies of
/// `list_absent` (no snapshot, no list, or not shown); `row_unreadable` (a row that is no object, or whose `prosecdef`
/// is absent or no truth value, or the one definer's `proowner` absent or no text); `several_definers`; `no_definer`;
/// `one_definer`. A row of any kind counts, a procedure or an aggregate among them.
fn function(snap: Option<&[(String, Value)]>) -> (&'static str, Option<&[(String, Value)]>) {
    let rows = match snap.and_then(|s| shown(s, "functions", "pg_proc", &["prosecdef", "proowner", "proconfig", "proacl"])) {
        Some(r) => r,
        None => return ("list_absent", None),
    };
    let mut definers = Vec::new();
    for r in rows {
        match r {
            Value::Obj(m) => match json::get(m, "prosecdef") {
                Some(Value::Bool(true)) => definers.push(m.as_slice()),
                Some(Value::Bool(false)) => {}
                _ => return ("row_unreadable", None),
            },
            _ => return ("row_unreadable", None),
        }
    }
    match definers.as_slice() {
        [] => ("no_definer", None),
        [one] => match json::get(one, "proowner") {
            Some(Value::Str(_)) => ("one_definer", Some(*one)),
            _ => ("row_unreadable", None),
        },
        _ => ("several_definers", None),
    }
}

/// The definer's owner, `fn_owner`: its `proowner` where `fn_state` is `one_definer`; none otherwise.
fn function_owner(definer: Option<&[(String, Value)]>) -> Option<&str> {
    definer.and_then(|d| json::get(d, "proowner")).and_then(Value::as_str)
}

/// An access item as THE ACCESS ITEM's GRAMMAR reads it: its grantee (a quoted name its inside; the empty text where
/// the item has no grantee), whether the grantee was quoted, its privilege letters, and whether it is for every
/// account (no grantee, unquoted).
struct AccessItem {
    grantee: String,
    quoted: bool,
    letters: String,
    to_all: bool,
}

/// Whether privilege letters are letters each perhaps followed by one `*`.
fn privileges(p: &str) -> bool {
    let b = p.as_bytes();
    let mut i = 0;
    while i < b.len() {
        if !b[i].is_ascii_alphabetic() {
            return false;
        }
        i += 1;
        if i < b.len() && b[i] == b'*' {
            i += 1;
        }
    }
    true
}

/// One item by THE ACCESS ITEM's GRAMMAR, `GRANTEE=PRIVILEGES/GRANTOR`: a GRANTEE in double quotes is the role of
/// that name, its inside up to the next double quote, and `""` is not read; an unquoted GRANTEE holds no `=`, `/` or
/// double quote and is empty only for the item for every account; PRIVILEGES are letters each perhaps followed by
/// `*`, up to the `/`; the GRANTOR is not empty (unquoted items: with no `=` or `/`). A GRANTEE that is the
/// withheld-value text, quoted or not, is no name: the item is not read, never a grant to that text. None where the
/// item is not read.
fn access_item(it: &str) -> Option<AccessItem> {
    let (grantee, quoted, rest) = if let Some(r) = it.strip_prefix('"') {
        let j = r.find('"')?;
        let inside = &r[..j];
        if inside.is_empty() {
            return None;
        }
        (inside, true, r[j + 1..].strip_prefix('=')?)
    } else {
        let j = it.find('=')?;
        let g = &it[..j];
        if g.contains(['/', '"']) {
            return None;
        }
        (g, false, &it[j + 1..])
    };
    if withheld(grantee) {
        return None;
    }
    let k = rest.find(|c: char| !(c.is_ascii_alphabetic() || c == '*')).unwrap_or(rest.len());
    let (letters, tail) = rest.split_at(k);
    let grantor = tail.strip_prefix('/')?;
    if grantor.is_empty() || (!quoted && grantor.contains(['=', '/'])) || !privileges(letters) {
        return None;
    }
    Some(AccessItem { grantee: grantee.to_string(), quoted, letters: letters.replace('*', ""), to_all: !quoted && grantee.is_empty() })
}

/// An access list: its state word and, where `listed`, its items in order. `null` where the value is absent or null;
/// `unreadable` where it is no list, a member is no text, or an item is not read by the grammar (then no item);
/// `listed` otherwise.
fn access_list(v: Option<&Value>) -> (&'static str, Vec<AccessItem>) {
    let a = match v {
        None | Some(Value::Null) => return ("null", Vec::new()),
        Some(Value::Arr(a)) => a,
        Some(_) => return ("unreadable", Vec::new()),
    };
    let mut items = Vec::new();
    for x in a {
        match x.as_str().and_then(access_item) {
            Some(i) => items.push(i),
            None => return ("unreadable", Vec::new()),
        }
    }
    ("listed", items)
}

/// THE PATH's GRAMMAR: split at commas; strip blanks at both ends of each item; drop an empty item. An item wholly
/// inside one pair of double quotes with no other double quote is its inside; an item with no double quote and no
/// upper-case letter is itself; any other item makes the path not read (none).
fn path_items(text: &str) -> Option<Vec<String>> {
    let mut out = Vec::new();
    for raw in text.split(',') {
        let it = raw.trim_matches(|c: char| c == ' ' || c == '\t');
        if it.is_empty() {
            continue;
        }
        if it.len() >= 2 && it.starts_with('"') && it.ends_with('"') && !it[1..it.len() - 1].contains('"') {
            out.push(it[1..it.len() - 1].to_string());
        } else if !it.contains('"') && !it.chars().any(|c| c.is_ascii_uppercase()) {
            out.push(it.to_string());
        } else {
            return None;
        }
    }
    Some(out)
}

/// A settings file's last `search_path` line and whether the file is read: not read where it is no UTF-8, holds a
/// withheld-line marker (later or earlier form), holds an `include`, `include_dir` or `include_if_exists` line not
/// commented out (any ASCII case), or holds a `search_path` line (any ASCII case) not of the form `search_path = '...'`
/// (perhaps followed by a comment) or whose value is `WITHHELD_VALUE`.
fn conf_path(bytes: &[u8]) -> (Option<String>, bool) {
    let text = match std::str::from_utf8(bytes) {
        Ok(t) => t,
        Err(_) => return (None, false),
    };
    if settings_file_has_marker(bytes) {
        return (None, false);
    }
    let word_at = |s: &str, w: &str| {
        s.len() >= w.len()
            && s.is_char_boundary(w.len())
            && s[..w.len()].eq_ignore_ascii_case(w)
            && !s[w.len()..].starts_with(|c: char| c.is_ascii_alphanumeric() || c == '_')
    };
    let (mut val, mut ok) = (None, true);
    for line in text.split('\n') {
        let t = line.trim_start();
        let quoted_form = word_at(t, "search_path")
            && t["search_path".len()..]
                .trim_start()
                .strip_prefix('=')
                .is_some_and(|r| r.trim_start().starts_with('\''));
        let s = if quoted_form { line.trim() } else { line.split('#').next().unwrap_or("").trim() };
        if word_at(s, "include") || word_at(s, "include_dir") || word_at(s, "include_if_exists") {
            ok = false;
        }
        if word_at(s, "search_path") {
            let v = s["search_path".len()..]
                .trim_start()
                .strip_prefix('=')
                .map(str::trim_start)
                .and_then(|r| r.strip_prefix('\''));
            let parsed = v.and_then(|r| r.find('\'').map(|j| (&r[..j], r[j + 1..].trim_start())));
            match parsed {
                Some((inside, after)) if after.is_empty() || after.starts_with('#') => {
                    if inside == WITHHELD_VALUE {
                        ok = false;
                    } else {
                        val = Some(inside.to_string());
                    }
                }
                _ => ok = false,
            }
        }
    }
    (val, ok)
}

/// The words of the whole document that the owner-rights group's kinds carry, each by its one test, read once a call
/// from the profile's input (no state is kept between calls).
struct Doc<'a> {
    roles_read: &'static str,
    role_names: Vec<&'a str>,
    edges_read: &'static str,
    schemas_read: &'static str,
    schemas: Vec<(&'a str, &'a [(String, Value)])>,
    fn_state: &'static str,
    fn_owner: Option<&'a str>,
    fn_path_state: &'static str,
    fn_path: Option<Vec<String>>,
    fn_acl_state: &'static str,
    untr_state: &'static str,
    untr_listed: &'static str,
    auth_given: &'static str,
    ool_given: &'static str,
    caller: Option<&'a str>,
    sp_state: &'static str,
    spath: Option<Vec<String>>,
    pubacl_state: &'static str,
    fpath_read: &'static str,
    spath_read: &'static str,
}

/// A declared truth value's word: `absent`, `true`, `false`, or `not_bool` for any value that is no JSON truth value.
fn given_word(decl: &[(String, Value)], key: &str) -> &'static str {
    match json::get(decl, key) {
        None => "absent",
        Some(Value::Bool(true)) => "true",
        Some(Value::Bool(false)) => "false",
        Some(_) => "not_bool",
    }
}

/// The schema list: its word and the rows a fact is written for, each with its name. Read where SHOWN (`schemas`, the
/// view `pg_namespace`); `unread` (no snapshot, no list, not shown); `row_unreadable` (a row no object, or its
/// `nspname` absent or no text); `name_twice`; `complete` otherwise. A name on two rows gives no row.
fn schema_rows(snap: Option<&[(String, Value)]>) -> (&'static str, Vec<(&str, &[(String, Value)])>) {
    let rows = match snap.and_then(|s| shown(s, "schemas", "pg_namespace", &["nspname", "nspowner", "nspacl"])) {
        Some(r) => r,
        None => return ("unread", Vec::new()),
    };
    let named: Vec<Option<(&str, &[(String, Value)])>> = rows
        .iter()
        .map(|r| match r {
            Value::Obj(m) => json::get(m, "nspname").and_then(Value::as_str).map(|n| (n, m.as_slice())),
            _ => None,
        })
        .collect();
    let names: Vec<&str> = named.iter().flatten().map(|(n, _)| *n).collect();
    let twice = |n: &str| names.iter().filter(|m| **m == n).count() > 1;
    let word = if named.iter().any(Option::is_none) {
        "row_unreadable"
    } else if names.iter().any(|n| twice(n)) {
        "name_twice"
    } else {
        "complete"
    };
    (word, named.iter().flatten().filter(|(n, _)| !twice(n)).copied().collect())
}

/// The session's path: `sp_state` and, where it is one of the four sources found and read by the path's grammar, its
/// items. None where a file it reads is not handed (each kind that carries its words then writes one gap instead,
/// `not_handed_gap`, never an empty list).
///
/// The stored settings (`pg_db_role_setting`) apply in one order, the narrower first: rank 1, a row whose `setrole` is
/// the caller and whose `setdatabase` is the current database's name; rank 2, the caller's row with `setdatabase`
/// null; rank 3, a row whose `setrole` is null and whose `setdatabase` is the current database's name; rank 4, the row
/// whose `setrole` and `setdatabase` are both null. The first rank that holds a row whose `setconfig` carries a
/// `search_path` item decides (`caller_setting` for ranks 1 and 2, `all_roles_setting` for ranks 3 and 4); then the
/// starting value from the two settings files. The rows' order in the table decides nothing; two distinct paths in
/// one rank leave the path `not_known`. A row for another role, whatever its database, and a row whose `setdatabase`
/// names a database that is not the current one give nothing. The current database is the `datname` of the row
/// pd.sd_database's one test marks current (`current_database`); where its `db_current` is not `one` (or that row's
/// `datname` is no text, or is the withheld-value text) and a row whose `setdatabase` is a name carries a path for the caller or for all roles, the
/// path is `not_known`. One form for a row not read, at `setdatabase` and `setrole` alike (`stored_key`): a row is
/// NOT READ where either key is left out, is neither null nor a text, or is the withheld-value text, which names no role
/// and no database (a member not sent is never read as a value:
/// a row with no `setrole` key is not a row for every role). A row not read whose `setconfig` carries a `search_path`
/// item leaves the path `not_known`; a row not read whose `setconfig` is a list read whole with no such item is
/// passed over, whatever database or role it is for. ANY row whose `setconfig` is no list read whole (no list, null
/// or left out among them; or a list holding an item that is no text) leaves the path `not_known`, whether or not
/// its keys are read. A row not read never applies.
///
/// What the order rests on: the scope reader's clean-host return, its RESULT.txt of sha256
/// `a0d41aaad398666965d80add1eeb120206dda32a5922992a42d321daf888639e`, for the releases 14.24, 15.19 and 16.15, the
/// vendor's own build, the search path and no other setting. So where a row carries a path for the caller or for all
/// roles, the release is taken from the profile's one release function (`stored_release_shown`) and, unless it is
/// one of those three, the path is `not_known`; where no row carries such a path the release is not asked. A hosted
/// or repackaged build, a path set on the command line or in a settings file's include, and any other setting are
/// not shown by that return. The two release numbers cannot tell a build's kind: a claim that rests on this fact
/// carries that the server is the vendor's own build; the maker does not read it.
fn session_path<'a>(
    p: &PdInput,
    decl: &'a [(String, Value)],
    snap: Option<&[(String, Value)]>,
) -> Option<(&'static str, Option<Vec<String>>, Option<&'a str>)> {
    let (cl, auto, conf) = (handed(&p.command_line)?, handed(&p.postgresql_auto_conf)?, handed(&p.postgresql_conf)?);
    let caller = match json::get(decl, "caller").and_then(Value::as_str) {
        Some(c) => c,
        None => return Some(("no_caller", None, None)),
    };
    let not_known = Some(("not_known", None, Some(caller)));
    // the command line: a file not read as one object is not known to leave the path alone
    let cl = match json::parse_unique(cl) {
        Ok(Value::Obj(m)) => m,
        _ => return not_known,
    };
    let names_path = |v: &Value| String::from_utf8_lossy(&json::canonical(v)).contains("search_path");
    let from_cl = match json::get(&cl, "settings_from_command_line") {
        None | Some(Value::Null) => false,
        Some(Value::Arr(a)) => a.iter().any(names_path),
        Some(v) => names_path(v),
    };
    let argv = json::get(&cl, "postmaster_opts").and_then(|o| o.get("argv"));
    let from_argv = match argv {
        None | Some(Value::Null) => false,
        Some(Value::Arr(a)) => a.iter().any(|x| match x {
            Value::Str(t) => t.contains("search_path"),
            other => names_path(other),
        }),
        Some(v) => names_path(v),
    };
    if from_cl || from_argv {
        return not_known;
    }
    // the role settings: present and no list, a row no object, or not shown: not known
    let rs: &[Value] = match snap {
        None => &[],
        Some(s) => {
            if hidden(s, "pg_db_role_setting", "pg_db_role_setting", &["setrole", "setconfig"]) {
                return not_known;
            }
            match json::get(s, "pg_db_role_setting") {
                None | Some(Value::Null) => &[],
                Some(Value::Arr(a)) if a.iter().all(|r| matches!(r, Value::Obj(_))) => a,
                Some(_) => return not_known,
            }
        }
    };
    // the current database by pd.sd_database's one test (`current_database`): the `datname` of its row marked
    // current where `db_current` is `one` and that name is a text; none otherwise
    let current: Option<&str> = match current_database(snap) {
        ("one", Some(row)) => json::get(row, "datname").and_then(Value::as_str).filter(|d| !withheld(d)),
        _ => None,
    };
    let has_path = |a: &[Value]| a.iter().any(|it| it.as_str().is_some_and(|t| t.starts_with("search_path=")));
    // the four ranks' distinct paths, rank 1 first
    let mut ranks: [Vec<&str>; 4] = Default::default();
    let mut path_row = false;
    for r in rs {
        // any row whose `setconfig` is no list read whole (no list, null or left out; or an item that is no text):
        // not known, whether or not its keys are read
        let items: &[Value] = match r.get("setconfig") {
            Some(Value::Arr(a)) if a.iter().all(|it| it.as_str().is_some()) => a,
            _ => return not_known,
        };
        let carries = has_path(items);
        // the one test of a row not read, the same at both keys: a row not read never applies; carrying a path it
        // leaves the path not known, and with no path it is passed over, whatever database or role it is for
        let (named, role) = match (stored_key(r, "setdatabase"), stored_key(r, "setrole")) {
            (Some(d), Some(s)) => (d, s),
            _ if carries => return not_known,
            _ => continue,
        };
        if !carries {
            continue;
        }
        let caller_row = match role {
            None => false,
            Some(t) if t == caller => true,
            Some(_) => continue,
        };
        path_row = true;
        let rank = match (named, current) {
            (None, _) => 1,
            (Some(_), None) => return not_known,
            (Some(d), Some(c)) if d == c => 0,
            (Some(_), Some(_)) => continue,
        } + if caller_row { 0 } else { 2 };
        for it in items {
            if let Some(v) = it.as_str().and_then(|t| t.strip_prefix("search_path=")) {
                if !ranks[rank].contains(&v) {
                    ranks[rank].push(v);
                }
            }
        }
    }
    if path_row && !stored_release_shown(p, decl) {
        return not_known;
    }
    let (av, a_ok) = conf_path(auto);
    let (fv, f_ok) = conf_path(conf);
    if ranks.iter().any(|k| k.len() > 1) || !a_ok || !f_ok {
        return not_known;
    }
    let decided = ranks.iter().position(|k| !k.is_empty());
    let (state, raw) = if let Some(i) = decided {
        (if i < 2 { "caller_setting" } else { "all_roles_setting" }, ranks[i][0].to_string())
    } else if let Some(v) = av {
        ("auto_file", v)
    } else if let Some(v) = fv {
        ("conf_file", v)
    } else {
        return Some(("not_found", None, Some(caller)));
    };
    match path_items(&raw) {
        Some(items) => Some((state, Some(items), Some(caller))),
        None => not_known,
    }
}

/// The snapshot's current database, by the ONE TEST pd.sd_database's `db_current` and the session path's stored rows
/// both read: the word and, where it is `one`, the row marked current. The section is read where it is SHOWN
/// (`shown`: `databases`, the view `pg_database`, the members `datname`, `owner`, `datacl` and `is_current`). The first
/// that applies of `unread` (no snapshot, no list, not shown, or a row that is no object or whose `is_current` is no
/// truth value); then by how many rows are marked current (`is_current` true): `one`, `none`, `several`.
fn current_database(snap: Option<&[(String, Value)]>) -> (&'static str, Option<&[(String, Value)]>) {
    let rows = match snap.and_then(|s| shown(s, "databases", "pg_database", &["datname", "owner", "datacl", "is_current"])) {
        Some(r) => r,
        None => return ("unread", None),
    };
    let mut marked = Vec::new();
    for r in rows {
        match r {
            Value::Obj(m) => match json::get(m, "is_current") {
                Some(Value::Bool(true)) => marked.push(m.as_slice()),
                Some(Value::Bool(false)) => {}
                _ => return ("unread", None),
            },
            _ => return ("unread", None),
        }
    }
    match marked.as_slice() {
        [] => ("none", None),
        [one] => ("one", Some(*one)),
        _ => ("several", None),
    }
}

/// The current database's access list, `datacl` of the row `current_database` marks current, as pd.sd_database's
/// `db_acl_state` reads it: the word and, where `given`, its items in order. The first that applies of `no_database`
/// (no row marked current, `row` none); `null` (null or left out); `not_of_type` (no list, or an item that is no text);
/// `unreadable` (a text THE ACCESS ITEM's GRAMMAR does not read, `access_item`: then no item); `given`.
fn database_acl(row: Option<&[(String, Value)]>) -> (&'static str, Vec<AccessItem>) {
    let row = match row {
        Some(r) => r,
        None => return ("no_database", Vec::new()),
    };
    let a = match json::get(row, "datacl") {
        None | Some(Value::Null) => return ("null", Vec::new()),
        Some(Value::Arr(a)) => a,
        Some(_) => return ("not_of_type", Vec::new()),
    };
    let texts: Vec<&str> = match a.iter().map(Value::as_str).collect::<Option<Vec<&str>>>() {
        Some(t) => t,
        None => return ("not_of_type", Vec::new()),
    };
    match texts.into_iter().map(access_item).collect::<Option<Vec<AccessItem>>>() {
        Some(items) => ("given", items),
        None => ("unreadable", Vec::new()),
    }
}

/// `sd1_vacuous`, the document's one value pd.sd_role and pd.sd_database both carry: true where the snapshot's
/// functions read `no_definer` (`function`), or `one_definer` with a row of the role list read (`role_rows`) under the
/// definer's owner whose `rolsuper`, `rolbypassrls` and `rolcreaterole` are each sent as false; false otherwise.
fn sd1_vacuous(snap: Option<&[(String, Value)]>) -> bool {
    let (_, rows) = role_rows(snap);
    let (fn_state, definer) = function(snap);
    let owner = function_owner(definer);
    let sent_false = |row: &Value| {
        ["rolsuper", "rolcreaterole", "rolbypassrls"].iter().all(|m| matches!(truth(row, m), Value::Bool(false)))
    };
    match fn_state {
        "no_definer" => true,
        "one_definer" => rows.iter().any(|(row, name)| Some(*name) == owner && sent_false(row)),
        _ => false,
    }
}

/// A key of a stored settings row (`setdatabase` or `setrole`) as read, ONE test for both keys: `Some(None)` where it
/// is null (every database, or every role), `Some(Some(t))` where it is a text other than the withheld-value text, and
/// `None`, the row NOT READ, where the key is left out, is neither null nor a text (a member not sent is never read as
/// a value), or is the withheld-value text (no name: the row's role or database is not known).
fn stored_key<'v>(r: &'v Value, key: &str) -> Option<Option<&'v str>> {
    match r.get(key) {
        Some(Value::Null) => Some(None),
        // the withheld-value text names no role and no database: the row is not read
        Some(Value::Str(t)) if withheld(t) => None,
        Some(Value::Str(t)) => Some(Some(t.as_str())),
        _ => None,
    }
}

/// The releases the stored settings' order is shown for (`session_path`), as the release function writes its number.
const STORED_ORDER_RELEASES: [&str; 3] = ["140024", "150019", "160015"];

/// Whether the profile's one release function (server_release.rs, `server_release`, and `release_pair`) gives ONE
/// release of the three the stored settings' order is shown for: the two numbers held and the same (`release_pair`
/// `same`), and that number one of the three. It is handed the declaration's members its caller already holds, as an
/// object, and the snapshot as the refusing parse gives it here (a null where it does not parse); pd.server_release's
/// word for a snapshot not read is that step's own and is not made here.
fn stored_release_shown(p: &PdInput, decl: &[(String, Value)]) -> bool {
    let decl = Value::Obj(decl.to_vec());
    let snap = json::parse_unique(&p.snapshot).unwrap_or(Value::Null);
    let side = sidecar(p);
    let all = server_release::server_release(
        &decl,
        side.as_ref().map(|r| r.as_ref().map_err(|e| *e)),
        &snap,
        handed(&p.pg_hba_conf),
        handed(&p.postgresql_auto_conf),
        handed(&p.postgresql_conf),
    );
    release_pair(&all[9], &all[6], &all[11], &all[8]) == "same"
        && matches!(&all[6], Value::Int(n) if STORED_ORDER_RELEASES.contains(&n.as_str()))
}

/// The document's words, from the declaration's members its caller read (a declaration not read is the caller's plain
/// stop, `read_both`), where every file they read is handed; none otherwise, and then no fact of a kind that carries
/// them is made.
fn doc<'a>(p: &PdInput, decl: &'a [(String, Value)], snap: Option<&'a [(String, Value)]>) -> Option<Doc<'a>> {
    let (sp_state, spath, caller) = session_path(p, decl, snap)?;
    let (roles_read, role_names) = role_list(snap);
    let (edges_read, _) = memberships(snap);
    let (schemas_read, schemas) = schema_rows(snap);
    let (fn_state, definer) = function(snap);
    let fn_owner = function_owner(definer);
    let (fn_path_state, fn_path) = match definer {
        None => ("no_function", None),
        Some(d) => match json::get(d, "proconfig") {
            None | Some(Value::Null) => ("not_set", None),
            Some(v) => match texts(v) {
                None => ("not_known", None),
                Some(items) => {
                    let sp: Vec<&str> = items.iter().filter_map(|t| t.strip_prefix("search_path=")).collect();
                    match sp.as_slice() {
                        [] => ("not_set", None),
                        [one] => match path_items(one) {
                            Some(i) => ("set", Some(i)),
                            None => ("not_known", None),
                        },
                        _ => ("not_known", None),
                    }
                }
            },
        },
    };
    let fn_acl_state = match definer {
        None => "no_function",
        Some(d) => access_list(json::get(d, "proacl")).0,
    };
    let (untr_state, untr) = untrusted(decl);
    let untr_listed = match (untr_state, untr.is_empty()) {
        ("declared", true) => "empty",
        ("declared", false) => "nonempty",
        _ => "not_known",
    };
    let pubacl_state = match schemas.iter().find(|(n, _)| *n == "public") {
        Some((_, row)) if schemas_read != "unread" => access_list(json::get(row, "nspacl")).0,
        _ => "no_schema",
    };
    let fpath_read = match (fn_state, fn_path_state) {
        ("no_definer", _) | ("one_definer", "set" | "not_set") => "complete",
        _ => "not_known",
    };
    let spath_read = if spath.is_some() { "complete" } else { "not_known" };
    Some(Doc {
        roles_read,
        role_names,
        edges_read,
        schemas_read,
        schemas,
        fn_state,
        fn_owner,
        fn_path_state,
        fn_path,
        fn_acl_state,
        untr_state,
        untr_listed,
        auth_given: given_word(decl, "authority_complete"),
        ool_given: given_word(decl, "owner_only_login"),
        caller,
        sp_state,
        spath,
        pubacl_state,
        fpath_read,
        spath_read,
    })
}

/// Whether a name stands in a row of the role list, the first that applies: `not_known` where the document's
/// `roles_read` is not `complete`, or the name is the withheld-value text (no name: whether a role of it stands is not
/// known, never absent); `held` where the name is a text and is one of the document's `role_names` (the names
/// `role_list` reads, each of a read row of the role list); `absent` otherwise, and so wherever no name is given. It
/// reads nothing but those two members of the document and the name.
fn held_word(d: &Doc, name: Option<&str>) -> &'static str {
    if d.roles_read != "complete" || name.is_some_and(withheld) {
        "not_known"
    } else if name.is_some_and(|n| d.role_names.contains(&n)) {
        "held"
    } else {
        "absent"
    }
}

/// A text value, or a null where there is none.
fn text_or_null(t: Option<&str>) -> Value {
    t.map_or(Value::Null, |s| Value::Str(s.to_string()))
}

/// A word value.
fn word(s: &str) -> Value {
    Value::Str(s.to_string())
}

/// A made fact of a known status.
fn made(kind: &str, values: Vec<Value>) -> crate::trunk::step::Made {
    crate::trunk::step::Made { kind: kind.to_string(), status: crate::trunk::step::Status::Known, values }
}

/// The profile's input, its declaration (read) and its snapshot (where read), for a maker of the owner-rights group;
/// the plain stop where the declaration is not read (`declaration`).
fn read_both(p: &PdInput) -> Result<(Vec<(String, Value)>, Option<Vec<(String, Value)>>), Stop> {
    Ok((declaration(p)?, snapshot(p)))
}

/// The gap construct a step of the owner-rights group writes where the entry handed it no file its kind is made from:
/// an id PROPOSED to the vocabulary's owner with this folder (no landed kinds file declares it yet). Its work is
/// `unit`, ours: the entry that hands the profile's input is a unit of ours, and nothing the customer sent is the
/// cause.
const NOT_HANDED: &str = "pd.member_not_handed";

/// That gap's reason, the form's word for an absent source, and its extent, the whole input.
const NOT_HANDED_REASON: &str = "missing_input";
const NOT_HANDED_EXTENT: &str = "input";

/// The gap kind's `language` word on that gap. The gap kind's closed list holds no word of this profile, so the gap
/// writes the word the driver's own gaps carry under the scratch callers of this folder; the vocabulary's owner is
/// asked for the profile's word with the construct.
const GAP_LANGUAGE: &str = "python";

/// Whether the entry handed every file the session's path is read from (the command line and both settings files):
/// where one is not handed, the kinds that carry the session path's words cannot be made, and each writes one gap.
fn session_files_handed(p: &PdInput) -> bool {
    handed(&p.command_line).is_some() && handed(&p.postgresql_auto_conf).is_some() && handed(&p.postgresql_conf).is_some()
}

/// ONE GAP that withholds `kind` over the whole input, for a step that cannot make its kind because the entry handed
/// it no file it is made from: the construct `NOT_HANDED`, the reason `missing_input`, every other operand null and
/// the index left to the driver. A stop where the checked list declares no such construct over the kind and the
/// extent, or holds not exactly one gap kind: then the gap could not be written, which is a fault of ours.
fn not_handed_gap(kinds: &KindList, kind: &str) -> crate::trunk::step::Returned {
    use crate::eval::kinds::ConstructKinds;
    let declared = kinds.files.iter().flat_map(|f| f.constructs.iter()).any(|c| {
        c.id == NOT_HANDED
            && c.extents.iter().any(|e| e == NOT_HANDED_EXTENT)
            && match &c.kinds {
                ConstructKinds::List(l) => l.iter().any(|k| k == kind),
                ConstructKinds::Every => true,
            }
    });
    let gaps: Vec<_> =
        kinds.files.iter().flat_map(|f| f.kinds.iter()).filter(|k| crate::trunk::table::carries_construct(k)).collect();
    let gap = match (declared, gaps.as_slice()) {
        (true, [one]) => *one,
        _ => return Err(Stop),
    };
    let construct =
        gap.operands.iter().find(|o| o.construct_kind_operand.is_some() && o.construct_extent_operand.is_some()).ok_or(Stop)?;
    let values = gap
        .operands
        .iter()
        .filter(|o| o.name != "index")
        .map(|o| {
            if o.name == construct.name {
                word(NOT_HANDED)
            } else if construct.construct_kind_operand.as_deref() == Some(o.name.as_str()) {
                word(kind)
            } else if construct.construct_extent_operand.as_deref() == Some(o.name.as_str()) {
                word(NOT_HANDED_EXTENT)
            } else if o.name == "gap_reason" {
                word(NOT_HANDED_REASON)
            } else if o.name == "language" {
                word(GAP_LANGUAGE)
            } else {
                Value::Null
            }
        })
        .collect();
    Ok(vec![crate::trunk::step::Made { kind: gap.id.clone(), status: crate::trunk::step::Status::Known, values }])
}

#[cfg(test)]
mod reader_grammar_tests;
