//! fastapi.declared_carrier: one fact per entry of the declaration's `credentials`, placed by its JSON pointer, in
//! the form of stdhttp.declared_carrier (kernel/src/stdhttp/declared_carrier.rs): the entry's `id`, its `carrier`
//! (a word of the product's closed list CARRIERS, all six: cookie, header, query, body, path, basic_password) and
//! its `carrier_name`, a header's name case-folded (a header's name is no case's) and every other carrier's name AS
//! WRITTEN (a cookie's or a query's name is compared by its bytes). The member is READ ENTRY BY ENTRY: an entry not
//! of the form (no object, its `id` or `carrier_name` absent or no text, its `carrier` absent or not a word of the
//! list) is passed over with ONE GAP at its place (`fastapi.declaration_entry_not_read`, at the input's extent, its
//! field operand the entry's pointer, reason `unread`), and every other entry is read; a place that matches no read
//! entry then reads `unread`, never `undeclared`, wherever any entry was not read. Where the member is no list and
//! not the text `none`, or the declaration's bytes are no one object, no fact of the kind and ONE GAP at the
//! input's extent that withholds the kind (`fastapi.declaration_member_not_read`, reason `unread`); where the member
//! is absent, the same under
//! `fastapi.declaration_member_not_given` (reason `missing_input`). These are stdhttp's two gaps, under this
//! folder's prefix. THE TEXT `none` (the form the FastAPI cases hand) is read as a list of no entries: the customer
//! states no credential; no fact and no gap. stdhttp's maker reads that text as no list: its gap
//! `stdhttp.declaration_member_not_read`. A dependency's `header_declared` and `carrier_declared` (dependency.rs)
//! are read against these facts, and read `unread` where the kind is withheld by its gap.
//! Stops: those of the folder (mod.rs).

use super::{Draft, GapOn, finish, str_v};
use crate::json::{self, Value};
use crate::trunk::step::{Handed, PyInput, Returned};

pub const KIND: &str = "fastapi.declared_carrier";
/// The product's closed list of a credential's carriers (Assure assure/checkers/identity/records.py, CARRIERS).
pub(super) const CARRIERS: [&str; 6] = ["cookie", "header", "query", "body", "path", "basic_password"];
/// The construct of the kind withheld whole because its list member is present and not read.
pub(super) const MEMBER_NOT_READ: &str = "fastapi.declaration_member_not_read";
/// The construct of the kind withheld whole because its list member is absent.
pub(super) const MEMBER_NOT_GIVEN: &str = "fastapi.declaration_member_not_given";
/// The construct of one entry of the list passed over because it is not of the form.
pub(super) const ENTRY_NOT_READ: &str = "fastapi.declaration_entry_not_read";

/// One declared credential: its id, its carrier word and its name as the kind writes it.
pub(super) struct Declared {
    pub id: String,
    pub carrier: String,
    pub name: String,
}

/// What the declaration says of its credentials.
pub(super) enum Credentials {
    /// Read entry by entry: every entry of the form with its place in the list, in the list's order (the text
    /// `none` reads as none), and the places of the entries passed over.
    Read(Vec<(usize, Declared)>, Vec<usize>),
    /// Present and not read whole, or the declaration's bytes are no one object.
    NotRead,
    /// The member absent.
    NotGiven,
}

/// The declaration's credentials, read entry by entry; the member not read where it is no list.
pub(super) fn read(p: &PyInput) -> Credentials {
    let Some(decl) = super::declaration(p) else { return Credentials::NotRead };
    let Some(member) = json::get(&decl, "credentials") else { return Credentials::NotGiven };
    let entries = match member {
        Value::Arr(a) => a,
        Value::Str(s) if s == "none" => return Credentials::Read(Vec::new(), Vec::new()),
        _ => return Credentials::NotRead,
    };
    let mut out = Vec::with_capacity(entries.len());
    let mut passed = Vec::new();
    for (i, e) in entries.iter().enumerate() {
        let Value::Obj(m) = e else {
            passed.push(i);
            continue;
        };
        let text = |k: &str| json::get(m, k).and_then(Value::as_str);
        let (Some(id), Some(carrier), Some(name)) = (text("id"), text("carrier"), text("carrier_name")) else {
            passed.push(i);
            continue;
        };
        if !CARRIERS.contains(&carrier) {
            passed.push(i);
            continue;
        }
        out.push((i, Declared { id: id.to_string(), carrier: carrier.to_string(), name: name_of(carrier, name) }));
    }
    Credentials::Read(out, passed)
}

/// A carrier's name as the kind writes it and as a guard's name is compared to it: a header's case-folded, any
/// other carrier's as written.
pub(super) fn name_of(carrier: &str, name: &str) -> String {
    if carrier == "header" { casefold(name) } else { name.to_string() }
}

/// The word of one place that reads a carrier's name: `declared` where a declared credential has the same carrier
/// word and the same name (a header's compared case-folded), `undeclared` where none has, `unread` where the kind
/// is withheld by its gap, and `unread` too where none has and an entry of the list was passed over.
pub(super) fn word(c: &Credentials, carrier: &str, name: &str) -> &'static str {
    match c {
        Credentials::Read(list, passed) => {
            let n = name_of(carrier, name);
            if list.iter().any(|(_, d)| d.carrier == carrier && d.name == n) {
                "declared"
            } else if passed.is_empty() {
                "undeclared"
            } else {
                "unread"
            }
        }
        Credentials::NotRead | Credentials::NotGiven => "unread",
    }
}

/// The step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let (mut out, construct, reason) = match read(p) {
        Credentials::Read(list, passed) => {
            let mut out = Vec::with_capacity(list.len() + passed.len());
            for (i, d) in list.iter() {
                out.push(Draft::known(
                    KIND,
                    vec![
                        ("pointer", str_v(&format!("/credentials/{i}"))),
                        ("credential", str_v(&d.id)),
                        ("carrier", str_v(&d.carrier)),
                        ("carrier_name", str_v(&d.name)),
                    ],
                ));
            }
            for i in passed {
                let at = format!("/credentials/{i}");
                out.push(super::gap(
                    given.kinds,
                    GapOn {
                        construct: ENTRY_NOT_READ,
                        place: super::no_place(),
                        withholds_kind: KIND,
                        extent: "input",
                        withholds_path: Value::Null,
                        withholds_fact: None,
                        withholds_field: Some(&at),
                        met_by: None,
                        reason: "unread",
                    },
                )?);
            }
            return finish(given.kinds, out);
        }
        Credentials::NotRead => (Vec::new(), MEMBER_NOT_READ, "unread"),
        Credentials::NotGiven => (Vec::new(), MEMBER_NOT_GIVEN, "missing_input"),
    };
    out.push(super::gap(
        given.kinds,
        GapOn {
            construct,
            place: super::no_place(),
            withholds_kind: KIND,
            extent: "input",
            withholds_path: Value::Null,
            withholds_fact: None,
            withholds_field: None,
            met_by: None,
            reason,
        },
    )?);
    finish(given.kinds, out)
}

/// The text case-folded, as stdhttp.declared_carrier folds it: each character's lower case, with the full folds of
/// the characters whose fold is not their lower case among the Latin ones (`ß` and its capital to `ss`, the long
/// `s` to `s`).
pub(super) fn casefold(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    for c in s.chars() {
        match c {
            'ß' | 'ẞ' => out.push_str("ss"),
            'ſ' => out.push('s'),
            _ => out.extend(c.to_lowercase()),
        }
    }
    out
}

/// The credentials as the facts this maker made tell them, for a maker after it: not read where a gap of the
/// handed facts withholds this kind, but for an entry's own gap, which marks an entry passed over; else every
/// fact of the kind, by its operands.
pub(super) fn from_facts(facts: &super::Facts) -> Result<Credentials, crate::trunk::step::Stop> {
    let gap = super::gap_kind(facts.kinds)?;
    let mut passed = Vec::new();
    for g in facts.of(gap) {
        if facts.s(g, "withholds_kind")? == Some(KIND) {
            if facts.s(g, "construct")? == Some(ENTRY_NOT_READ) {
                passed.push(passed.len());
                continue;
            }
            return Ok(Credentials::NotRead);
        }
    }
    let mut out = Vec::new();
    for f in facts.of(KIND) {
        let (Some(id), Some(carrier), Some(name)) =
            (facts.s(f, "credential")?, facts.s(f, "carrier")?, facts.s(f, "carrier_name")?)
        else {
            return Ok(Credentials::NotRead);
        };
        out.push((out.len(), Declared { id: id.to_string(), carrier: carrier.to_string(), name: name.to_string() }));
    }
    Ok(Credentials::Read(out, passed))
}

/// The word of a place that reads no name, or several: over each name's word, `none` where there is none,
/// `unread` where one is unread, `undeclared` where one is undeclared, else `declared`.
pub(super) fn fold(words: &[&'static str]) -> &'static str {
    if words.is_empty() {
        "none"
    } else if words.contains(&"unread") {
        "unread"
    } else if words.contains(&"undeclared") {
        "undeclared"
    } else {
        "declared"
    }
}
