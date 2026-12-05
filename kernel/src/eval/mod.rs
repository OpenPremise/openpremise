//! E1, the rule-table evaluator: a profile's rows read and validated against kernel/vocab/ROW-SCHEMA.json before
//! anything else runs (rows.rs), then ordered by stratum with the dependency and closure placement refusals
//! (schedule.rs), the vocabulary compiled in (vocab.rs) over the fact-kind vocabulary handed in as an argument, a list of
//! vocabulary files checked before anything else (kinds.rs). This round also evaluates O01-O14 over the schedule (run.rs):
//! the four closure operators at the row's closure gate (gate.rs), the operators transcribing grammar/Ops.lean
//! (ops.rs) over its contract types (types.rs). A load, and a run, are pure functions of the vocabulary list handed
//! in, the list of words files handed in (none or more), whether the caller says the rows are a served claim's, the profile's bytes and the facts' bytes (no other input, no clock, no environment). The `eval` subcommand calls it through document.rs
//! (`document::run`); items no caller reaches yet are allowed to be unused.
#![allow(dead_code)]

pub mod admit;
pub mod document;
pub mod each;
pub mod fold;
pub mod gate;
pub mod kinds;
pub mod lookup;
pub mod ops;
pub mod pattern;
pub mod rows;
pub mod run;
pub mod schedule;
pub mod types;
pub mod values;
pub mod vocab;
pub mod words;

/// A seeded sequence for the index tests (splitmix64): the same numbers on every run and every host, so each test that
/// holds an indexed read to the scan it replaced meets the same inputs every time.
#[cfg(test)]
mod seq {
    pub(super) struct Seq(pub(super) u64);

    impl Seq {
        pub(super) fn next(&mut self) -> u64 {
            self.0 = self.0.wrapping_add(0x9E37_79B9_7F4A_7C15);
            let mut z = self.0;
            z = (z ^ (z >> 30)).wrapping_mul(0xBF58_476D_1CE4_E5B9);
            z = (z ^ (z >> 27)).wrapping_mul(0x94D0_49BB_1331_11EB);
            z ^ (z >> 31)
        }

        /// A number below `n` (at least 1).
        pub(super) fn below(&mut self, n: usize) -> usize {
            (self.next() % n as u64) as usize
        }

        /// One of the items.
        pub(super) fn pick<'a, T>(&mut self, items: &'a [T]) -> &'a T {
            &items[self.below(items.len())]
        }
    }
}

/// A row a refusal names: its 0-based place in the profile document, and its rule_id once that column is valid.
pub struct Named {
    pub position: usize,
    pub rule_id: Option<String>,
}

/// A refused load. Its disposition kind is `refused` (kernel/vocab/STATUS.json `disposition.kinds`); it names the rows
/// (none when the profile document itself is refused) and the column, with one sentence. It carries no refusal class
/// and no reason: neither STATUS.json nor REASONS.json has one for a load refusal.
pub struct Refusal {
    pub rows: Vec<Named>,
    pub column: Option<String>,
    pub why: String,
}

impl Refusal {
    pub fn document(why: String) -> Refusal {
        Refusal { rows: Vec::new(), column: None, why }
    }

    pub fn row(position: usize, rule_id: Option<String>, column: Option<&str>, why: String) -> Refusal {
        Refusal { rows: vec![Named { position, rule_id }], column: column.map(str::to_string), why }
    }

    /// One line: `eval: refused: row 3 (rule-id), column phase: why`.
    pub fn line(&self) -> String {
        let mut place: Vec<String> = self
            .rows
            .iter()
            .map(|r| match &r.rule_id {
                Some(id) => format!("row {} ({id})", r.position),
                None => format!("row {}", r.position),
            })
            .collect();
        if let Some(c) = &self.column {
            place.push(format!("column {c}"));
        }
        if place.is_empty() {
            format!("eval: {}: {}", vocab::REFUSED, self.why)
        } else {
            format!("eval: {}: {}: {}", vocab::REFUSED, place.join(", "), self.why)
        }
    }
}

/// A profile's rows in run order, or the refusal of the whole load: the vocabulary list is checked first, then every
/// row is read and validated before any is scheduled, and an invalid row, a misplaced row or a cycle refuses the load.
/// Where `served` is true (the caller says the rows are a served claim's), a row that reads or emits a kind of a
/// migration-only file refuses the load. The words files (words.rs), a list of none or more handed in, are read one
/// by one in the order handed after the list's count kinds, the first fault of the first file that has one refusing
/// the load; any of the bare form refuses a load the caller says is a served claim's; then an answer kind that two
/// handed files list refuses it, before any row is held. After the rows are read and who writes and who reads a kind
/// is held (admit.rs `who_writes`, a rule of the rows of every operator), where words files are handed, a row of the
/// decision for each group whose emit kind no handed file lists refuses the load, before any test the admission
/// makes of any row against a words file (admit.rs `listed`); the rows' rules of the decision for each group, each row held to its own file, run
/// after that and before the values code's check of the rows, and the order across the rule set after the schedule is made.
fn load_made(list: &[kinds::Entry], words: &[kinds::Entry], served: bool, profile: &[u8]) -> Result<(kinds::KindList, schedule::Schedule), Refusal> {
    let kinds = kinds::check(list)?;
    values::check_list(&kinds)?;
    let mut files: Vec<words::Words> = Vec::new();
    for e in words {
        files.push(words::read(e, &kinds)?);
    }
    if served && files.iter().any(|w| w.readings.is_none()) {
        return Err(words::refuse_bare_served());
    }
    words::two_files(&files)?;
    let vocab = vocab::Vocab::load(&kinds);
    let rows = rows::read(&vocab, profile)?;
    admit::who_writes(&kinds, &rows)?;
    admit::listed(&files, &rows)?;
    admit::check_form(&kinds, &files, &rows)?;
    values::check_rows(&kinds, &rows)?;
    if served {
        for row in &rows {
            if let Some((column, file)) = migration_only_read(&kinds, row) {
                return Err(Refusal::row(
                    row.position,
                    Some(row.rule_id.clone()),
                    Some(column),
                    format!("a served claim's row names a kind of the migration-only file {file}"),
                ));
            }
        }
    }
    let schedule = schedule::schedule(&vocab, rows)?;
    admit::order(&kinds, &files, &schedule)?;
    Ok((kinds, schedule))
}

/// The first column of a row, in input_kind, bindings, emit order, that reads or emits a kind of a migration-only
/// file, with that file's name.
fn migration_only_read(kinds: &kinds::KindList, row: &rows::Row) -> Option<(&'static str, String)> {
    let mut named: Vec<(&'static str, &String)> = Vec::new();
    for k in &row.input_kind {
        named.push(("input_kind", k));
    }
    for b in &row.bindings {
        named.push(("bindings", &b.fact_kind));
    }
    named.push(("emit", &row.emit));
    for (column, k) in named {
        if let Some(f) = kinds.file_of(k) {
            if f.migration_only {
                return Some((column, f.name.clone()));
            }
        }
    }
    None
}

/// evaluate: the load, handed the same list of words files, then the run.
pub fn evaluate(list: &[kinds::Entry], words: &[kinds::Entry], served: bool, profile: &[u8], facts: &[u8]) -> Result<run::Run, values::Stop> {
    let (kinds, schedule) = load(list, words, served, profile)?;
    run::evaluate(&vocab::Vocab::load(&kinds), &kinds, &schedule, facts)
}

fn evaluate_document(
    list: &[kinds::Entry],
    words: &[kinds::Entry],
    served: bool,
    profile: &[u8],
    facts: run::FactDocument<'_>,
) -> Result<run::Run, values::Stop> {
    let (kinds, schedule) = load(list, words, served, profile)?;
    run::evaluate_document(&vocab::Vocab::load(&kinds), &kinds, &schedule, facts)
}

/// The load: `load_made`, which the words above it say, but where it runs inside `admit_once` and its bytes are those
/// of a load already admitted there.
pub fn load(list: &[kinds::Entry], words: &[kinds::Entry], served: bool, profile: &[u8]) -> Result<(kinds::KindList, schedule::Schedule), Refusal> {
    if let Some(admitted) = held(list, words, served, profile) {
        return Ok(admitted);
    }
    let made = load_made(list, words, served, profile);
    if let Ok((kinds, schedule)) = &made {
        hold(list, words, served, profile, kinds, schedule);
    }
    made
}

/// ONE ADMISSION PER PROCESS, where both words run in one process (check.rs, the word `check`, which runs the
/// facts stage and the eval stage inside `admit_once`): inside it, a load whose vocabulary list, words files (each
/// entry's bytes, sha256 and open_to_served), served value and profile are, byte for byte, those of a load already
/// made and admitted inside it is handed that load's result and is not made again; a load of any other bytes is
/// made, as is every load outside it, as before. A refused load is held by nothing.
struct Held {
    list: Vec<kinds::Entry>,
    words: Vec<kinds::Entry>,
    served: bool,
    profile: Vec<u8>,
    kinds: kinds::KindList,
    schedule: schedule::Schedule,
}

thread_local! {
    static ADMITTED: std::cell::RefCell<Option<Vec<Held>>> = const { std::cell::RefCell::new(None) };
}

fn same_entries(a: &[kinds::Entry], b: &[kinds::Entry]) -> bool {
    a.len() == b.len() && a.iter().zip(b).all(|(x, y)| x.bytes == y.bytes && x.sha256 == y.sha256 && x.open_to_served == y.open_to_served)
}

fn held(list: &[kinds::Entry], words: &[kinds::Entry], served: bool, profile: &[u8]) -> Option<(kinds::KindList, schedule::Schedule)> {
    ADMITTED.with(|a| {
        a.borrow().as_ref().and_then(|hs| {
            hs.iter()
                .find(|h| h.served == served && h.profile == profile && same_entries(&h.list, list) && same_entries(&h.words, words))
                .map(|h| (h.kinds.clone(), h.schedule.clone()))
        })
    })
}

fn hold(list: &[kinds::Entry], words: &[kinds::Entry], served: bool, profile: &[u8], kinds: &kinds::KindList, schedule: &schedule::Schedule) {
    ADMITTED.with(|a| {
        if let Some(hs) = a.borrow_mut().as_mut() {
            hs.push(Held { list: list.to_vec(), words: words.to_vec(), served, profile: profile.to_vec(), kinds: kinds.clone(), schedule: schedule.clone() });
        }
    })
}

/// Runs `f` with every load inside it admitted once for each set of bytes (`Held`); what was held is dropped when `f`
/// returns. Inside a call already running, it adds nothing.
pub fn admit_once<T>(f: impl FnOnce() -> T) -> T {
    let outer = ADMITTED.with(|a| {
        let mut a = a.borrow_mut();
        let outer = a.is_some();
        if !outer {
            *a = Some(Vec::new());
        }
        outer
    });
    let out = f();
    if !outer {
        ADMITTED.with(|a| *a.borrow_mut() = None);
    }
    out
}
