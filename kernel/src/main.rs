//! The assure-kernel binary. `assure-kernel k1 --snapshot S --declaration D --out A` is the K1 entry of
//! kernel/K1-CLI.md: exit 0 after writing A, exit 2 with one stderr line and no output file written on a usage or setup
//! error, any other exit a crash. It reads only S and D, and R and P when they are given (no other path, no
//! environment variable, no network) and prints no input byte. `assure-kernel k2` with --snapshot, --declaration and
//! --out is K2's (kernel/src/k2/mod.rs), `assure-kernel k3` with the same three is K3's (kernel/src/k3/mod.rs), and
//! `assure-kernel rfa-ctl` with the same three is the rfa_ctl module's (kernel/src/rfa_ctl/mod.rs), on the same terms;
//! each reads only S and D. `assure-kernel sentences` with --sentences F (one or more), --vocabulary V with
//! --vocabulary-sha256 H (in pairs) and --out A is the sentences module's load (kernel/src/sentences/mod.rs), on the
//! same terms: it reads only each F and each V, and of its inputs it prints only an id that passed its form or a key's
//! name shown as that module shows a file's own text. Where the list of vocabulary files is refused, the line carries
//! the vocabulary reader's own refusal text, which shows what that reader shows: text of a vocabulary file and of a
//! handed digest, and the sha256 of a vocabulary file's bytes. It takes --declaration-rows R with
//! --declaration-rows-sha256 H, required where a handed v2 file holds a parameter held to the declaration and refused
//! where none does; R is held to H, then loaded as the declaration checker loads rows.
//! `assure-kernel kind-print` and `assure-kernel kind-parse` take the sentences files and the vocabulary as the
//! sentences word does, --obligation ID and --out A, and --values J (kind-print) or --text T (kind-parse): the kinds'
//! words of kernel/src/sentences/words.rs. They read only each F, each V and J or T; kind-print writes the one sentence
//! of the filling J to A, kind-parse the values of the text T's bytes (or `null`), exit 0 either way.
//! `assure-kernel requirements-parse` takes --requirements F once, the sentences files and the vocabulary as the
//! kinds' words do, and --out A: the requirements parse module's (kernel/src/requirements_parse.rs), every line of F
//! offered to every obligation of the handed files and every reading kept, none chosen; it reads only F, each
//! sentences file and each V, and writes A as kind-parse writes its document.
//! `assure-kernel sequence` with --parts, --caps, --pins and --out is the sequence module's
//! (kernel/src/sequence/mod.rs); it reads only the caps file, the pins file and the names of the sequence in the folder.
//! `assure-kernel eval` with --served, --rules, --facts, --out and the vocabulary files is kernel/src/entries/eval.rs.
//! `assure-kernel claims` with --answer A, --table T, --footings P and --out C is the claims module's
//! (kernel/src/claims.rs); it reads only A, T and P, each model-word record handed by --model-word R (zero or more),
//! and the reading grades document G handed by --reading-grades G (optional), each before any work; --reading-floor
//! GRADE (optional) names the least grade asked; and writes C as `run` writes K1's.
//! `assure-kernel facts` with --profile pg-declared, --snapshot S, --declaration D, each --vocabulary V with its
//! --vocabulary-sha256 H and, optionally, its --vocabulary-open yes|no, --rules R, --table T, --served yes|no, --out A,
//! --names-out N and --roster P with --roster-sha256 H next after it is the trunk's facts entry
//! (kernel/src/trunk/facts.rs), on the same terms: it reads only S, D, P, each V, R and T, and the optional files
//! below, and writes A, the driver's print, and beside it N, the record of the sha256 of A, of S, of D, of each rule
//! set and of each vocabulary file. N records nothing of T, of the roster, of a words file or of an optional file,
//! though A is made from each one handed.
//! Of its inputs it prints only what the evaluator's, the table's and the driver's lines show. Optionally it takes,
//! once for each words file (none or more, handed on in the order given), --words W with --words-sha256 H next after
//! it, and --pins L (our pinned letters file, never a file of the bundle) with
//! --pins-sha256 H next after it and, each optional, --side-file, --access-file, --postgresql-conf,
//! --postgresql-auto-conf, --command-line and --clients-file, and parses none of the bundle's files but the
//! declaration's schema word.
//! On either profile's line, where the driver stopped a handed list, the word writes, once A and N are renamed into
//! place and only where it ends 0, one line on standard error for each stopped list, in the order handed,
//! `facts: a list stopped on a fault of ours: list N, step NAME, WAY` (kernel/src/trunk/facts.rs); the exit stays 0.
//! `assure-kernel facts` with --profile http-observed (kernel/src/facts_lines.rs) takes the optional files of an
//! observed HTTP bundle, --facts-file F, --sidecar F and --intake F (the entry's own word on the bundle), each held to
//! its bound by its length before any is read, a file not given handed as not handed, and the vocabulary, rules,
//! table, words, --served, --out and --names-out flags of the declared PostgreSQL line; a file nested past the
//! reader's bound is the word's one line and no out file. It reads no snapshot and no declaration.
//! `assure-kernel facts` with --profile pg-observed (the same file) takes --roster P with --roster-sha256 H next after
//! it, required, the pinned folder's roster held to H as the declared line's is (a usage stop without it, before any
//! file is read), and the nine optional files of an observed PostgreSQL bundle, --snapshot, --sidecar (or
//! --side-file), --timing, --command-line, --declaration, --clients-file, --access-file, --postgresql-conf and
//! --postgresql-auto-conf, on the same terms.
//! `assure-kernel facts` with --profile mysql-declared (the same file) takes --submission F, required, and the shared
//! filter's word on it handed typed, --filter-word finds|passes|unread with --filter-sha256 H, --filter-revision N and
//! --filter-submission-sha256 H, all four required; the word is refused where that last sum is not the sha256 of the
//! submission's bytes, and the kernel does not run the filter.
//! `assure-kernel facts` with a built Python profile's word, --profile python/fastapi, --profile python/django,
//! --profile python/flask or --profile python/stdlib-http, takes, each file with its sha256 next after it: --snapshot S
//! --snapshot-sha256 H, --declaration D --declaration-sha256 H, each --vocabulary V with its --vocabulary-sha256 H
//! and optional --vocabulary-open, --table T --table-sha256 H, --served yes|no, --out A and --names-out N; and,
//! optionally, --rules R --rules-sha256 H, each words file as --words W --words-sha256 H (none or more, handed on in
//! the order given), --record F --record-sha256 H, each caps file
//! as --caps F --caps-sha256 H (its caps handed the makers by id), and for each
//! pinned table --pinned-table NAME --pinned-table-file F --pinned-table-sha256 H, the table handed the makers by
//! NAME; and --declaration-rows R with --declaration-rows-sha256 H next after it and --declaration-listing L with
//! --declaration-listing-sha256 H next after it, each held to the figure of the bounds' row `rules`, the stop line
//! of its bound, its read or its sha256 naming the file by its own word (a file that does not load as rows ends on
//! the checker's own line, `declaration-check: rows: REASON`, the same line for either file); it takes no flag of
//! the declared PostgreSQL line, nor that line any of these.
//! Every file is held to its bound by its length before any is read, then to its sha256 once read; the declaration,
//! the rows file and the listing file are read, then the entry's declaration step (kernel/src/trunk/declared_form.rs)
//! runs, handed the stack of the word handed, its refusal or stop the word's one line; for `python/flask` alone the
//! snapshot is read before the step and the step is handed, as the word `declared-form` hands them, the pinned table
//! handed under the name `declared-form-table.json` (none where none is) and the snapshot's file map listed entry by
//! entry; the made form is held to the
//! word handed (its `stack` that word) before the snapshot is read for the other words; the load is handed the made
//! form, and the
//! driver the syntax half's steps and then the steps of the profile the word names (kernel/src/trunk/facts.rs,
//! `PYTHON_LINES`). The step takes one leading byte order mark off and, with rows handed or none,
//! refuses bytes that are not one JSON object (`facts: declaration: refused: not_one_object`); no Python profile
//! is bound whose pinned folder names no declaration rows. The word has no out file for the listing's document: it is
//! made, a stop of its making is the word's stop, and it is written nowhere. It reads only those files and writes A
//! and N as the first line does, N with the made form's sha256 and the two files' (or null) beside the declaration's
//! (kernel/src/trunk/facts.rs). It takes no pinned folder, so the interpreter's release of the Python half's input
//! (`pinned_interpreter_release`) is handed as not handed. Each other Python profile's word is a
//! typed stop: its unit is not built.
//! `assure-kernel profile-words --out FILE`, `assure-kernel check-lists --out FILE` and `assure-kernel answer-words
//! --out FILE` are the lists module's (kernel/src/lists.rs): each reads no file and writes FILE only where what it
//! renders is the build's copy of its file.
//! `assure-kernel listing --snapshot S --out F` writes the listing sum of the snapshot S to F (`run_listing` below):
//! it reads only S, and writes F through the name F with `.tmp` after it, renamed over F, the `.tmp` name removed
//! where the write or the rename fails.
//! `assure-kernel declared-form --profile W --snapshot S --declaration D [--declaration-rows R
//! --declaration-rows-sha256 H] [--declaration-listing L --declaration-listing-sha256 H --listing-out G] --out M
//! --notes-out N` [--pinned-table NAME --pinned-table-file F --pinned-table-sha256 H]... runs the entry's
//! declaration step alone (`run_declared_form` below): W one of the four Python profiles' words; it reads only S, D,
//! R, L and, for `python/flask` alone, the table handed under the name `declared-form-table.json` (for the three
//! other stacks S is read and no more done with it; for `python/flask` its file map is listed) and writes M, N and,
//! where a listing is handed, G, all or none where the run itself meets a failure (`write_all_or_none` below says of
//! what).
#![forbid(unsafe_code)]

mod base64;
mod check;
mod collected;
mod pqc_collect;
#[cfg(test)]
mod collected_tests;
mod entries {
    pub mod eval;
}
mod claims;
mod declaration;
mod declaration_entry;
mod django;
mod eval;
mod express;
mod nextjs;
mod facts_lines;
#[cfg(test)]
mod facts_entry_tests;
mod fastapi;
mod flask;
pub mod guard_dominance;
mod ho;
mod json;
mod jsread;
mod k1;
mod k2;
mod k3;
mod lists;
mod my;
mod pd;
mod po;
mod pysyn;
mod reading_grades;
mod requirements_parse;
mod rfa_ctl;
mod sentences;
mod sequence;
mod sha256;
mod stdhttp;
mod trunk;

use std::ffi::OsString;
use std::path::PathBuf;
use std::process::ExitCode;

/// The worker's stack: the snapshot's trees are read and walked recursively.
const STACK_BYTES: usize = 256 << 20;

fn usage(cmd: &str, reason: &str) -> k1::Fail {
    k1::Fail(match cmd {
        "k1" => format!(
            "k1: usage: {reason} (assure-kernel k1 --snapshot S --declaration D --out A [--repository R] [--parser-pins P])"
        ),
        "k2" | "k3" | "rfa-ctl" => format!("{cmd}: usage: {reason} (assure-kernel {cmd} --snapshot S --declaration D --out A)"),
        "sequence" => format!("{cmd}: usage: {reason} (assure-kernel sequence --parts DIR --caps FILE --pins FILE --out FILE)"),
        "claims" => format!("{cmd}: usage: {reason} (assure-kernel claims --answer A --table T --footings P --out C [--kinds SHA256=PATH]... [--model-word R]... [--reading-grades G] [--reading-floor GRADE])"),
        _ => format!(
            "{cmd}: usage: {reason} (assure-kernel k1|k2|k3|rfa-ctl --snapshot S --declaration D --out A; assure-kernel sequence --parts DIR --caps FILE --pins FILE --out FILE; assure-kernel listing --snapshot S --out F; {DECLARED_FORM_USE})"
        ),
    })
}

/// A setup error naming the document and the reason only, prefixed by the subcommand.
fn setup(cmd: &str, doc: &str, reason: &str) -> k1::Fail {
    match cmd {
        "k1" => k1::Fail::setup(doc, reason),
        _ => k1::Fail(format!("{cmd}: {doc}: {reason}")),
    }
}

/// `assure-kernel declaration-check --declaration D --rows R --out A`: the entry of the declaration checker. At load,
/// before the module's function is called, it stops on a rows file it cannot read as a list of rows of the row form,
/// on a row that `rowOf` gives no row for, on a row whose name is given by a line of a source, and on rows that fail a
/// condition of `wellFormed`, naming the condition; and it takes a leading byte order mark off D.
/// Then the module's `check` over D and the rows, its document written to A; exit 2 with one stderr line and no A on a
/// usage or setup error or a stop.
fn declaration_check(mut it: std::vec::IntoIter<OsString>) -> Result<(), k1::Fail> {
    let cmd = "declaration-check";
    let use_line = |reason: &str| {
        k1::Fail(format!("{cmd}: usage: {reason} (assure-kernel {cmd} --declaration D --rows R --out A)"))
    };
    let (mut d, mut r, mut o): (Option<PathBuf>, Option<PathBuf>, Option<PathBuf>) = (None, None, None);
    while let Some(flag) = it.next() {
        let slot = match flag.to_str() {
            Some("--declaration") => &mut d,
            Some("--rows") => &mut r,
            Some("--out") => &mut o,
            _ => return Err(use_line("an unknown flag")),
        };
        if slot.is_some() {
            return Err(use_line("a flag given twice"));
        }
        match it.next() {
            Some(v) => *slot = Some(PathBuf::from(v)),
            None => return Err(use_line("a flag without its value")),
        }
    }
    let (Some(d), Some(r), Some(o)) = (d, r, o) else {
        return Err(use_line("--declaration, --rows and --out are required"));
    };
    let db = std::fs::read(&d).map_err(|_| setup(cmd, "declaration", "unreadable"))?;
    let rb = std::fs::read(&r).map_err(|_| setup(cmd, "rows", "unreadable"))?;
    let (doc, _count) = declaration_entry::check_bytes(&rb, &db).map_err(k1::Fail)?;
    let mut tmp = o.as_os_str().to_os_string();
    tmp.push(".tmp");
    let tmp = PathBuf::from(tmp);
    if std::fs::write(&tmp, doc).and_then(|_| std::fs::rename(&tmp, &o)).is_err() {
        let _ = std::fs::remove_file(&tmp);
        return Err(setup(cmd, "out", "cannot be written"));
    }
    Ok(())
}

/// `assure-kernel profile-words --out FILE`, `assure-kernel check-lists --out FILE` and `assure-kernel answer-words
/// --out FILE`: the lists module's three words (kernel/src/lists.rs), --out and no other flag; the word's bytes
/// written to FILE as `run` writes K1's, exit 2 with one stderr line and FILE not written on a usage error or a stop.
fn list_word(cmd: &str, mut it: std::vec::IntoIter<OsString>) -> Result<(), k1::Fail> {
    let use_line = |reason: &str| k1::Fail(format!("{cmd}: usage: {reason} (assure-kernel {cmd} --out FILE)"));
    let mut out: Option<PathBuf> = None;
    while let Some(flag) = it.next() {
        if flag.to_str() != Some("--out") {
            return Err(use_line("an unknown flag"));
        }
        if out.is_some() {
            return Err(use_line("a flag given twice"));
        }
        match it.next() {
            Some(v) => out = Some(PathBuf::from(v)),
            None => return Err(use_line("a flag without its value")),
        }
    }
    let Some(out) = out else {
        return Err(use_line("--out is required"));
    };
    let bytes = match cmd {
        "profile-words" => lists::profile_words()?,
        "answer-words" => lists::answer_words()?,
        _ => lists::check_lists()?,
    };
    write_out(cmd, &out, &bytes)
}

/// `assure-kernel quantity-classes [--words F] --out A`: the closed list of quantity classes (kernel/src/sentences/
/// classes.rs) checked, F's bytes where F is given and the build's copy of kernel/lists/QUANTITY-CLASSES.json where
/// it is not, and the load's document written to A as `run` writes K1's. Each flag at most once, --out required; any
/// other argument is the usage stop, exit 2, one line `quantity-classes: usage: REASON (assure-kernel quantity-classes
/// [--words F] --out A)`. A refused list is the module's one refusal line, exit 2, and no A.
fn run_quantity_classes(mut it: std::vec::IntoIter<OsString>) -> Result<(), k1::Fail> {
    let cmd = "quantity-classes";
    let usage = |reason: &str| k1::Fail(format!("{cmd}: usage: {reason} (assure-kernel {cmd} [--words F] --out A)"));
    let mut words: Option<PathBuf> = None;
    let mut out: Option<PathBuf> = None;
    while let Some(flag) = it.next() {
        let slot = match flag.to_str() {
            Some("--words") => &mut words,
            Some("--out") => &mut out,
            _ => return Err(usage("an unknown flag")),
        };
        if slot.is_some() {
            return Err(usage("a flag given twice"));
        }
        match it.next() {
            Some(v) => *slot = Some(PathBuf::from(v)),
            None => return Err(usage("a flag without its value")),
        }
    }
    let Some(out) = out else {
        return Err(usage("--out is required"));
    };
    let handed = match &words {
        Some(w) => Some(std::fs::read(w).map_err(|_| setup(cmd, "words", "unreadable"))?),
        None => None,
    };
    let artifact = sentences::classes::run(handed.as_deref())?;
    write_out(cmd, &out, &artifact)
}

/// `assure-kernel listing --snapshot S --out F`: the listing sum of the snapshot S, written to F. Both flags are
/// required, each once; any other argument is the word's usage stop, exit 2, one line
/// `listing: usage: REASON (assure-kernel listing --snapshot S --out F)`: a flag the word does not take, a flag given
/// twice, a flag last with no value after it, or either flag missing. A flag's value is never looked at: the argument
/// after a flag is its value whatever it is, a flag's name among them, and a value that names no file to read or
/// write meets the stop of S or of F below, not the usage stop.
///
/// It reads S under the Python line's bound for a snapshot (`trunk::facts::PY_BOUNDS`, 25165824 bytes): where the
/// system gives S a length above the bound, S is refused before a byte of it is read; and the read itself takes at
/// most the bound and one byte more, so that where the byte past the bound is there, S is refused by the same line,
/// whatever its length said (a named pipe or a device, whose length says nothing of a read, or a file grown since).
/// The line is `listing: snapshot: over its bound of 25165824 bytes`, exit 2. Where S cannot be opened or read, the
/// line is `listing: snapshot: unreadable`, exit 2. It reads no declaration, no profile's word, no vocabulary, no
/// rule set and no table; it makes no fact and runs no step.
///
/// It makes the entries by the function the facts word calls (`trunk::facts::listed_entries`) and the list by the
/// listing maker's own function (`trunk::input_listing::canonical_list`); it has no list-making line of its own.
/// Where the list is made it writes F: the sha256 of the list's bytes as 64 lower-case hex characters and one line
/// feed, written at the name F with `.tmp` after it and renamed over F, as the kernel's other words write; exit 0,
/// and nothing on standard output or standard error. Where that write or that rename fails, the `.tmp` name is
/// removed and the line is `listing: out: cannot be written`, exit 2.
///
/// Where the maker's function gives no list, nothing is written, and the one line on standard error is
/// `listing: not summed: REASON`, REASON the maker's own reason word; exit 2. Where the snapshot's file map cannot be
/// listed, the line is the facts word's line for it with this word's name in place of that word's,
/// `listing: snapshot: its file map cannot be listed entry by entry`, exit 2: for bytes that are no JSON, are not
/// UTF-8, hold a float or nest too deep, and for a document with no object `files`. An entry of the map that is no
/// object is not that stop: its members read as absent, and the maker's reason for it is `bound_exhausted`.
///
/// Each stop above is the word's: one line on standard error and exit 2, F not written, and an F that stood before
/// the run stays as it stood. The binary's own endings are not the word's stops: exit 70 where its worker thread
/// cannot start and exit 101 where the worker ends by a panic, with no line of the word's.
///
/// The sum is of the file map as S holds it: each entry's path, its key in `files`, and its `sha256` and `bytes`
/// members as written, and it says nothing of what the files mean. The word holds nothing of S to the snapshot
/// tool's form: not its schema word, its Python, its contents, nor that an entry's `sha256` and `bytes` are those
/// of any content. Where the facts word reaches the listing maker for the same snapshot, the maker's sum is this
/// sum, by the same two functions; a sum the word writes for a snapshot is no statement that the facts word would
/// take that snapshot.
fn run_listing(mut it: std::vec::IntoIter<OsString>) -> Result<(), k1::Fail> {
    let cmd = "listing";
    let use_line = |reason: &str| k1::Fail(format!("{cmd}: usage: {reason} (assure-kernel listing --snapshot S --out F)"));
    let mut snapshot: Option<PathBuf> = None;
    let mut out: Option<PathBuf> = None;
    while let Some(flag) = it.next() {
        let slot = match flag.to_str() {
            Some("--snapshot") => &mut snapshot,
            Some("--out") => &mut out,
            _ => return Err(use_line("an unknown flag")),
        };
        if slot.is_some() {
            return Err(use_line("a flag given twice"));
        }
        match it.next() {
            Some(v) => *slot = Some(PathBuf::from(v)),
            None => return Err(use_line("a flag without its value")),
        }
    }
    let (Some(snapshot), Some(out)) = (snapshot, out) else {
        return Err(use_line("--snapshot and --out are required"));
    };
    // the facts word's own line, with this word's name in place of that word's
    let renamed = |k1::Fail(line): k1::Fail| match line.strip_prefix("facts:") {
        Some(rest) => k1::Fail(format!("{cmd}:{rest}")),
        None => k1::Fail(line),
    };
    let bound = trunk::facts::PY_BOUNDS.iter().find(|(w, _)| *w == "snapshot").map(|(_, b)| *b).unwrap_or(0);
    // a length the system gives above the bound: refused before any byte is read
    if let Ok(m) = std::fs::metadata(&snapshot)
        && m.len() > bound
    {
        return Err(renamed(trunk::facts::over("snapshot", bound)));
    }
    // the read takes at most the bound and one byte more, whatever the length said; that one byte more is the refusal
    let mut bytes = Vec::new();
    std::fs::File::open(&snapshot)
        .and_then(|f| std::io::Read::read_to_end(&mut std::io::Read::take(f, bound + 1), &mut bytes))
        .map_err(|_| setup(cmd, "snapshot", "unreadable"))?;
    if bytes.len() as u64 > bound {
        return Err(renamed(trunk::facts::over("snapshot", bound)));
    }
    let entries = trunk::facts::listed_entries(&bytes).map_err(renamed)?;
    let list = trunk::input_listing::canonical_list(&entries)
        .map_err(|reason| k1::Fail(format!("{cmd}: not summed: {reason}")))?;
    let mut sum = sha256::hex(&list).into_bytes();
    sum.push(b'\n');
    write_out(cmd, &out, &sum)
}

/// The word `declared-form`'s usage line, its reason first.
const DECLARED_FORM_USE: &str = "assure-kernel declared-form --profile W --snapshot S --declaration D [--declaration-rows R --declaration-rows-sha256 H] [--declaration-listing L --declaration-listing-sha256 H --listing-out G] [--pinned-table NAME --pinned-table-file F --pinned-table-sha256 H]... --out M --notes-out N";

/// `assure-kernel declared-form --profile W --snapshot S --declaration D [--declaration-rows R
/// --declaration-rows-sha256 H] [--declaration-listing L --declaration-listing-sha256 H --listing-out G]
/// [--pinned-table NAME --pinned-table-file F --pinned-table-sha256 H]... --out M --notes-out N`: the entry's declaration step (kernel/src/trunk/declared_form.rs, `step`) run alone, by hand, as
/// the tree's other stage words run one stage alone. W is one of the four Python profiles' words, by the word's own
/// list (`trunk::declared_form::WORDS`); any other word is the usage stop. Each flag once, each sha256 flag next after
/// its file's flag; `--listing-out` is given exactly where `--declaration-listing` is; two out paths spelled alike,
/// or one that is another's name with `.tmp` after it, are the usage stop. Two other spellings of one name (`a` and
/// `./a`) are not told apart: such a run ends `cannot be written`, and a file that stood at that name is removed.
/// Every usage stop is one line,
/// `declared-form: usage: REASON (assure-kernel declared-form ...)`, exit 2, nothing written.
///
/// Each of S, D, R and L is held to its bound by its length before any is read, then again by the bytes read: S and
/// D to the Python line's bounds for a snapshot and a declaration (`trunk::facts::PY_BOUNDS`), R and L to that table's
/// row `rules`, each stop line naming the file by its own word (`declared-form: declaration-rows: over its bound of N
/// bytes`); R and L are then held to their sha256s (`declared-form: declaration-rows: not the bytes its sha256
/// names`); a file that cannot be read is `declared-form: WORD: unreadable`. A file of R or L that does not load as
/// rows ends on the checker's own line after the word's name (`declared-form: declaration-check: rows: REASON`), the
/// same line for either file. D carries no sha256 flag: it is the file handed.
///
/// A PINNED TABLE is handed as the facts word hands one: `--pinned-table NAME`, then `--pinned-table-file F` and then
/// `--pinned-table-sha256 H` next after it (else the usage stop
/// `each --pinned-table takes --pinned-table-file and then --pinned-table-sha256 next after it`), NAME 1 to 128 of
/// ASCII letters, digits, `.`, `_` and `-`, once in the run; a group may be given again under another name. It is
/// read for `python/flask` alone and under the one name `declared-form-table.json` (`TABLE_NAME`); a table handed
/// under another name is no table handed and is not read, and for the three other stacks none is read. It is held
/// as R is, after L, to the bound of the row `pinned-table` and to its sha256, each line naming it
/// `pinned-table declared-form-table.json` (`declared-form: pinned-table declared-form-table.json: unreadable`,
/// `...: over its bound of 4194304 bytes`, `...: not the bytes its sha256 names`). With no table handed the Flask arm
/// ends `declared-form: refused: declaration_table_not_handed: python/flask`.
///
/// For the three identity-form stacks S is read and no more is done with it. For `python/flask` the snapshot's file
/// map is listed entry by entry, after every file is held and before the step, by the function the facts line has
/// for its listing (`trunk::facts::listed_entries`), whether the declaration states its roots or not; a map that
/// cannot be so listed ends on that function's line under this word's name,
/// `declared-form: snapshot: its file map cannot be listed entry by entry`; the entries are handed the step.
///
/// It runs the step alone, its refusal or stop the word's one line, exit 2, nothing written; else it writes M (the
/// made form's bytes), N (the notes document, `trunk::declared_form::notes_document`) and, where a listing is handed,
/// G (the listing's document, the checker's, whole). ALL OR NONE, OF THE FAILURES THE RUN ITSELF MEETS: each is
/// written under its name with `.tmp` after it, all before any rename; then each is renamed over its name; on a
/// failure every `.tmp` name and every name this run already renamed is removed, and the line is
/// `declared-form: WORD: cannot be written`. So after a failure nothing of this run is left; a file that stood before
/// the run at a `.tmp` name, or at an out path this run had already renamed over, is gone and is not put back.
/// Nothing is flushed to the disk, and a run ended from outside between two renames may leave one or two of the
/// three. A file that stood at an out path before the run is not removed by a stop that comes before any write.
/// Exit 0 with nothing on standard output or standard error.
fn run_declared_form(mut it: std::vec::IntoIter<OsString>) -> Result<(), k1::Fail> {
    let cmd = "declared-form";
    let use_line = |reason: &str| k1::Fail(format!("{cmd}: usage: {reason} ({DECLARED_FORM_USE})"));
    #[derive(Clone, Copy, PartialEq, Eq)]
    enum At {
        Elsewhere,
        AfterRows,
        AfterListing,
        AfterPinnedName,
        AfterPinnedFile,
    }
    let rows_reason = "--declaration-rows takes --declaration-rows-sha256 next after it";
    let listing_reason = "--declaration-listing takes --declaration-listing-sha256 next after it";
    let profile_reason = "--profile is python/fastapi, python/django, python/stdlib-http, python/flask, javascript/express or javascript/nextjs";
    let mut stack: Option<trunk::declared_form::Stack> = None;
    let (mut snapshot, mut declaration): (Option<PathBuf>, Option<PathBuf>) = (None, None);
    let (mut rows, mut rows_digest): (Option<PathBuf>, Option<String>) = (None, None);
    let (mut listing, mut listing_digest): (Option<PathBuf>, Option<String>) = (None, None);
    let (mut out, mut notes_out, mut listing_out): (Option<PathBuf>, Option<PathBuf>, Option<PathBuf>) = (None, None, None);
    let mut pinned: Vec<(String, Option<PathBuf>, Option<String>)> = Vec::new();
    let mut at = At::Elsewhere;
    while let Some(flag) = it.next() {
        let name = match flag.to_str() {
            Some(
                n @ ("--profile" | "--snapshot" | "--declaration" | "--declaration-rows" | "--declaration-rows-sha256"
                | "--declaration-listing" | "--declaration-listing-sha256" | "--listing-out" | "--out"
                | "--notes-out" | "--pinned-table" | "--pinned-table-file" | "--pinned-table-sha256"),
            ) => n,
            _ => return Err(use_line("an unknown flag")),
        };
        let given = match name {
            "--profile" => stack.is_some(),
            "--snapshot" => snapshot.is_some(),
            "--declaration" => declaration.is_some(),
            "--declaration-rows" => rows.is_some(),
            "--declaration-rows-sha256" => rows_digest.is_some(),
            "--declaration-listing" => listing.is_some(),
            "--declaration-listing-sha256" => listing_digest.is_some(),
            "--listing-out" => listing_out.is_some(),
            "--out" => out.is_some(),
            "--notes-out" => notes_out.is_some(),
            // a pinned table's group may be given again, each under its own name
            _ => false,
        };
        if given {
            return Err(use_line("a flag given twice"));
        }
        let Some(value) = it.next() else { return Err(use_line("a flag without its value")) };
        let in_place = match name {
            "--declaration-rows-sha256" => at == At::AfterRows,
            "--declaration-listing-sha256" => at == At::AfterListing,
            "--pinned-table-file" => at == At::AfterPinnedName,
            "--pinned-table-sha256" => at == At::AfterPinnedFile,
            _ => at == At::Elsewhere,
        };
        if !in_place {
            return Err(use_line(match (at, name) {
                (At::AfterRows, _) | (_, "--declaration-rows-sha256") => rows_reason,
                (At::AfterPinnedName | At::AfterPinnedFile, _) | (_, "--pinned-table-file" | "--pinned-table-sha256") => {
                    PINNED_REASON
                }
                _ => listing_reason,
            }));
        }
        match name {
            "--profile" => match value.to_str().and_then(trunk::declared_form::Stack::for_profile) {
                Some(s) => stack = Some(s),
                None => return Err(use_line(profile_reason)),
            },
            "--snapshot" => snapshot = Some(PathBuf::from(value)),
            "--declaration" => declaration = Some(PathBuf::from(value)),
            "--declaration-rows" => rows = Some(PathBuf::from(value)),
            // a value that is no text is no sha256's hex, and is refused as not naming the file's bytes
            "--declaration-rows-sha256" => rows_digest = Some(value.to_string_lossy().into_owned()),
            "--declaration-listing" => listing = Some(PathBuf::from(value)),
            "--declaration-listing-sha256" => listing_digest = Some(value.to_string_lossy().into_owned()),
            "--listing-out" => listing_out = Some(PathBuf::from(value)),
            "--out" => out = Some(PathBuf::from(value)),
            "--notes-out" => notes_out = Some(PathBuf::from(value)),
            "--pinned-table" => {
                // a table's name as the facts word takes it: 1 to 128 of ASCII letters, digits, `.`, `_` and `-`,
                // once in the run
                let n = match value.to_str() {
                    Some(n)
                        if !n.is_empty()
                            && n.len() <= 128
                            && n.bytes().all(|b| b.is_ascii_alphanumeric() || b"._-".contains(&b)) =>
                    {
                        n.to_string()
                    }
                    _ => {
                        return Err(use_line(
                            "a --pinned-table name is 1 to 128 of ASCII letters, digits, '.', '_' and '-'",
                        ));
                    }
                };
                if pinned.iter().any(|t| t.0 == n) {
                    return Err(use_line("a pinned table named twice"));
                }
                pinned.push((n, None, None));
            }
            "--pinned-table-file" => {
                if let Some(t) = pinned.last_mut() {
                    t.1 = Some(PathBuf::from(value))
                }
            }
            // a value that is no text is no sha256's hex, and is refused as not naming the file's bytes
            _ => {
                if let Some(t) = pinned.last_mut() {
                    t.2 = Some(value.to_string_lossy().into_owned())
                }
            }
        }
        at = match name {
            "--declaration-rows" => At::AfterRows,
            "--declaration-listing" => At::AfterListing,
            "--pinned-table" => At::AfterPinnedName,
            "--pinned-table-file" => At::AfterPinnedFile,
            _ => At::Elsewhere,
        };
    }
    match at {
        At::AfterRows => return Err(use_line(rows_reason)),
        At::AfterListing => return Err(use_line(listing_reason)),
        At::AfterPinnedName | At::AfterPinnedFile => return Err(use_line(PINNED_REASON)),
        At::Elsewhere => {}
    }
    let (Some(stack), Some(snapshot), Some(declaration), Some(out), Some(notes_out)) =
        (stack, snapshot, declaration, out, notes_out)
    else {
        return Err(use_line("--profile, --snapshot, --declaration, --out and --notes-out are required"));
    };
    if listing.is_some() != listing_out.is_some() {
        return Err(use_line("--listing-out is given exactly where --declaration-listing is"));
    }
    let outs: Vec<&PathBuf> = [Some(&out), Some(&notes_out), listing_out.as_ref()].into_iter().flatten().collect();
    if (0..outs.len()).any(|i| (i + 1..outs.len()).any(|j| outs[i] == outs[j])) {
        return Err(use_line("two out paths are one path"));
    }
    if outs.iter().any(|p| outs.iter().any(|q| tmp_name(p) == **q)) {
        return Err(use_line("an out path is another out path's temporary name"));
    }
    let bound_of = |row: &str| -> u64 {
        trunk::facts::PY_BOUNDS.iter().find(|(w, _)| *w == row).map(|(_, b)| *b).unwrap_or(0)
    };
    // each file's word, the row of its bound, its path and the sha256 its flag named
    let mut files: Vec<(&str, &str, &PathBuf, Option<&str>)> =
        vec![("snapshot", "snapshot", &snapshot, None), ("declaration", "declaration", &declaration, None)];
    if let Some(r) = &rows {
        files.push(("declaration-rows", "rules", r, Some(rows_digest.as_deref().unwrap_or_default())));
    }
    if let Some(l) = &listing {
        files.push(("declaration-listing", "rules", l, Some(listing_digest.as_deref().unwrap_or_default())));
    }
    // the table, for `python/flask` alone and under its one name: a table handed under another name is not read,
    // and for the three identity-form stacks none handed is read
    let table_word = format!("pinned-table {}", trunk::declared_form::TABLE_NAME);
    let table = match stack {
        trunk::declared_form::Stack::Flask => {
            pinned.iter().find(|t| t.0 == trunk::declared_form::TABLE_NAME).and_then(|t| t.1.clone().zip(t.2.clone()))
        }
        _ => None,
    };
    if let Some((p, h)) = &table {
        files.push((table_word.as_str(), "pinned-table", p, Some(h.as_str())));
    }
    let over = |word: &str, bound: u64| k1::Fail(format!("{cmd}: {word}: over its bound of {bound} bytes"));
    // each file's length to its bound, before any is read
    for (word, row, path, _) in &files {
        if let Ok(m) = std::fs::metadata(path)
            && m.len() > bound_of(row)
        {
            return Err(over(word, bound_of(row)));
        }
    }
    let mut read: Vec<Vec<u8>> = Vec::new();
    for (word, row, path, digest) in &files {
        let bytes = std::fs::read(path).map_err(|_| setup(cmd, word, "unreadable"))?;
        if bytes.len() as u64 > bound_of(row) {
            return Err(over(word, bound_of(row)));
        }
        if let Some(h) = digest
            && sha256::hex(&bytes) != *h
        {
            return Err(setup(cmd, word, "not the bytes its sha256 names"));
        }
        read.push(bytes);
    }
    let mut read = read.into_iter();
    let snapshot_bytes = read.next().unwrap_or_default();
    let declaration_bytes = read.next().unwrap_or_default();
    let rows_bytes = rows.as_ref().and_then(|_| read.next());
    let listing_bytes = listing.as_ref().and_then(|_| read.next());
    let table_bytes = table.as_ref().and_then(|_| read.next());
    // for `python/flask` the snapshot's file map is listed entry by entry, by the function the facts line has for
    // its listing, its stop line under this word's name; for the three other stacks S is read and no more is done
    let entries = match stack {
        trunk::declared_form::Stack::Flask => Some(trunk::facts::listed_entries(&snapshot_bytes).map_err(
            |k1::Fail(line): k1::Fail| match line.strip_prefix("facts:") {
                Some(rest) => k1::Fail(format!("{cmd}:{rest}")),
                None => k1::Fail(line),
            },
        )?),
        _ => None,
    };
    let made = trunk::declared_form::step(
        cmd,
        stack,
        &declaration_bytes,
        rows_bytes.as_deref(),
        listing_bytes.as_deref(),
        table_bytes.as_deref(),
        entries.as_deref(),
    )
    .map_err(|e| k1::Fail(e.line()))?;
    let notes = trunk::declared_form::notes_document(&made.notes);
    let mut writes: Vec<(&str, &PathBuf, &[u8])> = vec![("out", &out, &made.form), ("notes-out", &notes_out, &notes)];
    if let (Some(g), Some(doc)) = (&listing_out, &made.listing) {
        writes.push(("listing-out", g, doc));
    }
    write_all_or_none(cmd, &writes)
}

/// The temporary name of an out path: the path's text with `.tmp` after it. The word's usage test and its writer
/// both take it from here.
fn tmp_name(p: &std::path::Path) -> PathBuf {
    let mut t = p.as_os_str().to_os_string();
    t.push(".tmp");
    PathBuf::from(t)
}

/// Each file to its name with `.tmp` after it, all before any rename; then each renamed over its name, in the order
/// given. On a failure every `.tmp` name and every name already renamed in this run is removed, and the line names
/// the out file that failed. The caller has refused an out path that is another's temporary name.
fn write_all_or_none(cmd: &str, writes: &[(&str, &PathBuf, &[u8])]) -> Result<(), k1::Fail> {
    let tmps: Vec<PathBuf> = writes.iter().map(|(_, p, _)| tmp_name(p)).collect();
    for (i, (word, _, bytes)) in writes.iter().enumerate() {
        if std::fs::write(&tmps[i], bytes).is_err() {
            for t in &tmps[..=i] {
                let _ = std::fs::remove_file(t);
            }
            return Err(setup(cmd, word, "cannot be written"));
        }
    }
    for (i, (word, path, _)) in writes.iter().enumerate() {
        if std::fs::rename(&tmps[i], path).is_err() {
            for t in &tmps[i..] {
                let _ = std::fs::remove_file(t);
            }
            for (_, p, _) in &writes[..i] {
                let _ = std::fs::remove_file(p);
            }
            return Err(setup(cmd, word, "cannot be written"));
        }
    }
    Ok(())
}

fn run(args: Vec<OsString>) -> Result<(), k1::Fail> {
    let mut it = args.into_iter();
    if it.as_slice().first().and_then(|c| c.to_str()) == Some("declaration-check") {
        it.next();
        return declaration_check(it);
    }
    let cmd = match it.next().as_ref().and_then(|c| c.to_str()) {
        Some("k1") => "k1",
        Some("k2") => "k2",
        Some("k3") => "k3",
        Some("rfa-ctl") => "rfa-ctl",
        Some("sentences") => return run_sentences(it),
        Some("kind-print") => return run_kind("kind-print", it),
        Some("kind-parse") => return run_kind("kind-parse", it),
        Some("reading-grades") => return run_reading_grades(it),
        Some("requirements-parse") => return run_requirements_parse(it),
        Some("sequence") => return run_sequence(it),
        Some("eval") => return entries::eval::run(it),
        Some("claims") => return run_claims(it),
        Some("profile-words") => return list_word("profile-words", it),
        Some("check-lists") => return list_word("check-lists", it),
        Some("answer-words") => return list_word("answer-words", it),
        Some("quantity-classes") => return run_quantity_classes(it),
        Some("listing") => return run_listing(it),
        Some("declared-form") => return run_declared_form(it),
        Some("js-read") => return jsread::word::run(it),
        _ => return Err(usage("assure-kernel", "the subcommand is k1, k2, k3, rfa-ctl, sentences, kind-print, kind-parse, reading-grades, requirements-parse, sequence, eval, claims, facts, check, listing or declared-form")),
    };
    let mut snapshot: Option<PathBuf> = None;
    let mut declaration: Option<PathBuf> = None;
    let mut out: Option<PathBuf> = None;
    // K1's two optional read paths (K1-DESIGN-r2 section 3), threaded through with defaults; K2, K3 and rfa-ctl take neither
    let mut repository: Option<PathBuf> = None;
    let mut parser_pins: Option<PathBuf> = None;
    while let Some(flag) = it.next() {
        let slot = match (cmd, flag.to_str()) {
            (_, Some("--snapshot")) => &mut snapshot,
            (_, Some("--declaration")) => &mut declaration,
            (_, Some("--out")) => &mut out,
            ("k1", Some("--repository")) => &mut repository,
            ("k1", Some("--parser-pins")) => &mut parser_pins,
            _ => return Err(usage(cmd, "an unknown flag")),
        };
        if slot.is_some() {
            return Err(usage(cmd, "a flag given twice"));
        }
        match it.next() {
            Some(v) => *slot = Some(PathBuf::from(v)),
            None => return Err(usage(cmd, "a flag without its value")),
        }
    }
    let (snapshot, declaration, out) = match (snapshot, declaration, out) {
        (Some(s), Some(d), Some(o)) => (s, d, o),
        _ => return Err(usage(cmd, "--snapshot, --declaration and --out are required")),
    };
    let snapshot_bytes = std::fs::read(&snapshot).map_err(|_| setup(cmd, "snapshot", "unreadable"))?;
    let declaration_bytes = std::fs::read(&declaration).map_err(|_| setup(cmd, "declaration", "unreadable"))?;
    let repository_bytes = match repository {
        Some(p) => Some(std::fs::read(&p).map_err(|_| setup(cmd, "repository", "unreadable"))?),
        None => None,
    };
    let parser_pins_bytes = match parser_pins {
        Some(p) => Some(std::fs::read(&p).map_err(|_| setup(cmd, "parser-pins", "unreadable"))?),
        None => None,
    };
    let snapshot_bytes = trunk::facts::semantic_snapshot(&snapshot_bytes, Some(&declaration_bytes))?;
    let artifact = match cmd {
        "k2" => k2::run(&snapshot_bytes, &declaration_bytes)?,
        "k3" => k3::run(&snapshot_bytes, &declaration_bytes)?,
        "rfa-ctl" => rfa_ctl::run(&snapshot_bytes, &declaration_bytes)?,
        _ => k1::run(
            &snapshot_bytes,
            &declaration_bytes,
            repository_bytes.as_deref(),
            parser_pins_bytes.as_deref(),
        )?,
    };
    write_out(cmd, &out, &artifact)
}

/// Written to <out>.tmp beside <out> and renamed over it, so a failed write leaves no partial --out.
fn write_out(cmd: &str, out: &PathBuf, artifact: &[u8]) -> Result<(), k1::Fail> {
    let mut tmp = out.as_os_str().to_os_string();
    tmp.push(".tmp");
    let tmp = PathBuf::from(tmp);
    if std::fs::write(&tmp, artifact).and_then(|_| std::fs::rename(&tmp, out)).is_err() {
        let _ = std::fs::remove_file(&tmp);
        return Err(setup(cmd, "out", "cannot be written"));
    }
    Ok(())
}

/// The sentences entry: each --sentences F in the order given, each --vocabulary V with the --vocabulary-sha256 H of
/// the same place, and --out A once; each file read as `run` reads S and D, and A written as `run` writes K1's.
fn run_sentences(mut it: std::vec::IntoIter<OsString>) -> Result<(), k1::Fail> {
    let cmd = "sentences";
    let usage = |reason: &str| {
        k1::Fail(format!(
            "{cmd}: usage: {reason} (assure-kernel sentences --sentences F... --vocabulary V --vocabulary-sha256 H... [--declaration-rows R --declaration-rows-sha256 H] --out A)"
        ))
    };
    let mut files: Vec<PathBuf> = Vec::new();
    let mut vocabularies: Vec<PathBuf> = Vec::new();
    let mut digests: Vec<String> = Vec::new();
    let mut out: Option<PathBuf> = None;
    let mut rows: Option<PathBuf> = None;
    let mut rows_digest: Option<String> = None;
    while let Some(flag) = it.next() {
        let value = match flag.to_str() {
            Some(
                "--sentences" | "--vocabulary" | "--vocabulary-sha256" | "--out" | "--declaration-rows"
                | "--declaration-rows-sha256",
            ) => match it.next() {
                Some(v) => v,
                None => return Err(usage("a flag without its value")),
            },
            _ => return Err(usage("an unknown flag")),
        };
        match flag.to_str() {
            Some("--sentences") => files.push(PathBuf::from(value)),
            Some("--declaration-rows") if rows.is_some() => return Err(usage("--declaration-rows given twice")),
            Some("--declaration-rows") => rows = Some(PathBuf::from(value)),
            Some("--declaration-rows-sha256") if rows_digest.is_some() => {
                return Err(usage("--declaration-rows-sha256 given twice"))
            }
            Some("--declaration-rows-sha256") => rows_digest = Some(value.to_string_lossy().into_owned()),
            Some("--vocabulary") => vocabularies.push(PathBuf::from(value)),
            Some("--vocabulary-sha256") => match value.into_string() {
                Ok(h) => digests.push(h),
                Err(_) => return Err(usage("a --vocabulary-sha256 that is not UTF-8")),
            },
            _ if out.is_some() => return Err(usage("--out given twice")),
            _ => out = Some(PathBuf::from(value)),
        }
    }
    if files.is_empty() {
        return Err(usage("no --sentences"));
    }
    if vocabularies.len() != digests.len() {
        return Err(usage("each --vocabulary takes one --vocabulary-sha256"));
    }
    if rows.is_some() != rows_digest.is_some() {
        return Err(usage("--declaration-rows takes --declaration-rows-sha256"));
    }
    let out = match out {
        Some(o) => o,
        None => return Err(usage("no --out")),
    };
    let mut list: Vec<eval::kinds::Entry> = Vec::new();
    for (v, h) in vocabularies.iter().zip(digests) {
        let bytes = std::fs::read(v).map_err(|_| setup(cmd, "vocabulary", "unreadable"))?;
        list.push(eval::kinds::Entry { bytes, sha256: h, open_to_served: false });
    }
    let mut texts: Vec<Vec<u8>> = Vec::new();
    for (n, f) in files.iter().enumerate() {
        let bytes = std::fs::read(f).map_err(|_| setup(cmd, &format!("sentences file {}", n + 1), "unreadable"))?;
        texts.push(bytes);
    }
    let members = match (rows, rows_digest) {
        (Some(r), Some(h)) => {
            let bytes = std::fs::read(&r).map_err(|_| setup(cmd, "declaration-rows", "unreadable"))?;
            if sha256::hex(&bytes) != h {
                return Err(setup(cmd, "declaration-rows", "not the bytes its sha256 names"));
            }
            let loaded = declaration_entry::load_rows(&bytes)
                .map_err(|e| k1::Fail(format!("{cmd}: declaration-check: rows: {}", e.reason())))?;
            Some(sentences::root_members(&loaded))
        }
        _ => None,
    };
    let artifact = sentences::run(&texts, &list, members)?;
    // written to <out>.tmp beside <out> and renamed over it, as `run` writes K1's
    let mut tmp = out.as_os_str().to_os_string();
    tmp.push(".tmp");
    let tmp = PathBuf::from(tmp);
    if std::fs::write(&tmp, artifact).and_then(|_| std::fs::rename(&tmp, &out)).is_err() {
        let _ = std::fs::remove_file(&tmp);
        return Err(setup(cmd, "out", "cannot be written"));
    }
    Ok(())
}

/// The kinds' two words: kind-print (--values J) and kind-parse (--text T), each with the sentences files and the
/// vocabulary as the sentences word takes them, --obligation ID once and --out A once. The files are loaded as the
/// sentences word loads them, no parameter held to the declaration's rows (those words take no rows); the obligation
/// is the one of that id among the handed profiles. A is written as `run` writes K1's.
fn run_kind(cmd: &str, mut it: std::vec::IntoIter<OsString>) -> Result<(), k1::Fail> {
    let input = if cmd == "kind-print" { "--values" } else { "--text" };
    let usage = |reason: &str| {
        let what = if cmd == "kind-print" { "--values J" } else { "--text T" };
        k1::Fail(format!(
            "{cmd}: usage: {reason} (assure-kernel {cmd} --sentences F... [--vocabulary V --vocabulary-sha256 H]... --obligation ID {what} --out A)"
        ))
    };
    let mut files: Vec<PathBuf> = Vec::new();
    let mut vocabularies: Vec<PathBuf> = Vec::new();
    let mut digests: Vec<String> = Vec::new();
    let mut obligation: Option<String> = None;
    let mut given: Option<PathBuf> = None;
    let mut out: Option<PathBuf> = None;
    while let Some(flag) = it.next() {
        let name = match flag.to_str() {
            Some(f @ ("--sentences" | "--vocabulary" | "--vocabulary-sha256" | "--obligation" | "--out")) => f,
            Some(f) if f == input => f,
            _ => return Err(usage("an unknown flag")),
        };
        let value = match it.next() {
            Some(v) => v,
            None => return Err(usage("a flag without its value")),
        };
        match name {
            "--sentences" => files.push(PathBuf::from(value)),
            "--vocabulary" => vocabularies.push(PathBuf::from(value)),
            "--vocabulary-sha256" => match value.into_string() {
                Ok(h) => digests.push(h),
                Err(_) => return Err(usage("a --vocabulary-sha256 that is not UTF-8")),
            },
            "--obligation" if obligation.is_some() => return Err(usage("--obligation given twice")),
            "--obligation" => match value.into_string() {
                Ok(o) => obligation = Some(o),
                Err(_) => return Err(usage("an --obligation that is not UTF-8")),
            },
            "--out" if out.is_some() => return Err(usage("--out given twice")),
            "--out" => out = Some(PathBuf::from(value)),
            _ if given.is_some() => return Err(usage(&format!("{input} given twice"))),
            _ => given = Some(PathBuf::from(value)),
        }
    }
    if files.is_empty() {
        return Err(usage("no --sentences"));
    }
    if vocabularies.len() != digests.len() {
        return Err(usage("each --vocabulary takes one --vocabulary-sha256"));
    }
    let (Some(oid), Some(given), Some(out)) = (obligation, given, out) else {
        return Err(usage(&format!("--obligation, {input} and --out are required")));
    };
    if !sentences::is_name(&oid) {
        return Err(usage("an --obligation that is not an id of the form"));
    }
    let mut list: Vec<eval::kinds::Entry> = Vec::new();
    for (v, h) in vocabularies.iter().zip(digests) {
        let bytes = std::fs::read(v).map_err(|_| setup(cmd, "vocabulary", "unreadable"))?;
        list.push(eval::kinds::Entry { bytes, sha256: h, open_to_served: false });
    }
    let mut texts: Vec<Vec<u8>> = Vec::new();
    for (n, f) in files.iter().enumerate() {
        let bytes = std::fs::read(f).map_err(|_| setup(cmd, &format!("sentences file {}", n + 1), "unreadable"))?;
        texts.push(bytes);
    }
    let given_bytes = std::fs::read(&given).map_err(|_| setup(cmd, &input[2..], "unreadable"))?;
    let profiles = sentences::load(&texts, &list, &sentences::Members::NotAsked)?;
    let mut found = profiles.iter().flat_map(|p| p.obligations.iter()).filter(|o| o.id == oid);
    let o = match (found.next(), found.next()) {
        (Some(o), None) => o,
        (None, _) => return Err(k1::Fail(format!("{cmd}: obligation {oid}: no obligation of the handed files"))),
        (Some(_), Some(_)) => {
            return Err(k1::Fail(format!("{cmd}: obligation {oid}: an obligation of more than one handed profile")))
        }
    };
    let artifact = if cmd == "kind-print" {
        sentences::words::print_bytes(o, &given_bytes).map_err(|w| k1::Fail(format!("{cmd}: {w}")))?.into_bytes()
    } else {
        json::ordered(&sentences::words::parse(o, &given_bytes))
    };
    write_out(cmd, &out, &artifact)
}

/// The word `requirements-parse`: --requirements F once, the sentences files and the vocabulary as the kinds' words
/// take them (--sentences S..., [--vocabulary V --vocabulary-sha256 H]...), and --out A once. The files are loaded as
/// kind-parse loads them, no parameter held to the declaration's rows; it writes the requirements parse document
/// (kernel/src/requirements_parse.rs) to A as kind-parse writes its document, and opens no other file.
fn run_requirements_parse(mut it: std::vec::IntoIter<OsString>) -> Result<(), k1::Fail> {
    let cmd = "requirements-parse";
    let usage = |reason: &str| {
        k1::Fail(format!(
            "{cmd}: usage: {reason} (assure-kernel requirements-parse --requirements F --sentences S... [--vocabulary V --vocabulary-sha256 H]... --out A)"
        ))
    };
    let mut requirements: Option<PathBuf> = None;
    let mut files: Vec<PathBuf> = Vec::new();
    let mut vocabularies: Vec<PathBuf> = Vec::new();
    let mut digests: Vec<String> = Vec::new();
    let mut out: Option<PathBuf> = None;
    while let Some(flag) = it.next() {
        let name = match flag.to_str() {
            Some(f @ ("--requirements" | "--sentences" | "--vocabulary" | "--vocabulary-sha256" | "--out")) => f,
            _ => return Err(usage("an unknown flag")),
        };
        let value = match it.next() {
            Some(v) => v,
            None => return Err(usage("a flag without its value")),
        };
        match name {
            "--requirements" if requirements.is_some() => return Err(usage("--requirements given twice")),
            "--requirements" => requirements = Some(PathBuf::from(value)),
            "--sentences" => files.push(PathBuf::from(value)),
            "--vocabulary" => vocabularies.push(PathBuf::from(value)),
            "--vocabulary-sha256" => match value.into_string() {
                Ok(h) => digests.push(h),
                Err(_) => return Err(usage("a --vocabulary-sha256 that is not UTF-8")),
            },
            _ if out.is_some() => return Err(usage("--out given twice")),
            _ => out = Some(PathBuf::from(value)),
        }
    }
    if files.is_empty() {
        return Err(usage("no --sentences"));
    }
    if vocabularies.len() != digests.len() {
        return Err(usage("each --vocabulary takes one --vocabulary-sha256"));
    }
    let (Some(requirements), Some(out)) = (requirements, out) else {
        return Err(usage("--requirements and --out are required"));
    };
    let mut list: Vec<eval::kinds::Entry> = Vec::new();
    for (v, h) in vocabularies.iter().zip(digests) {
        let bytes = std::fs::read(v).map_err(|_| setup(cmd, "vocabulary", "unreadable"))?;
        list.push(eval::kinds::Entry { bytes, sha256: h, open_to_served: false });
    }
    let mut texts: Vec<Vec<u8>> = Vec::new();
    for (n, f) in files.iter().enumerate() {
        let bytes = std::fs::read(f).map_err(|_| setup(cmd, &format!("sentences file {}", n + 1), "unreadable"))?;
        texts.push(bytes);
    }
    let f = std::fs::read(&requirements).map_err(|_| setup(cmd, "requirements", "unreadable"))?;
    let profiles = sentences::load(&texts, &list, &sentences::Members::NotAsked)?;
    let artifact = requirements_parse::run(&f, &profiles)?;
    write_out(cmd, &out, &artifact)
}

/// The grade word `reading-grades`: --requirements F once, --declaration D once (the customer's declaration, its bytes
/// untouched, the same bytes the check word is handed), --readings R once (the readings, one JSON list, handed beside
/// the declaration and never in it), the sentences files and the vocabulary as the kinds' words take them (--sentences S...,
/// [--vocabulary V --vocabulary-sha256 H]...), and --out O once; it writes the reading grades document
/// (kernel/src/reading_grades.rs), with the sha256 of D's bytes as read, to O as `run` writes K1's, and opens no other
/// file, the proved reader's record (`--reading-record` with no `--lift` is a usage stop,
/// a `--lift` with no record is a call), the lift and the mark of kernel/src/reading_grades.rs. A reading of a kind
/// with no member is refused whole at the form's gate where its kind stands under neither `--tool-read` nor
/// `--tool-read-seen`. Two handed profiles that hold one id of a kind with no member stop every call with `--tool-read`.
/// Its claim: each claim's reading
/// is graded a line at a time from the lines' bytes, the kind's sentences and the members' values; `printed` is the kind's first sentence whose places are exactly the filled parameters; where a line parsed as another sentence of the kind, `printed` differs from the line in words and not in what it claims.
fn run_reading_grades(mut it: std::vec::IntoIter<OsString>) -> Result<(), k1::Fail> {
    let cmd = "reading-grades";
    let usage = |reason: &str| {
        k1::Fail(format!(
            "{cmd}: usage: {reason} (assure-kernel reading-grades --requirements F --declaration D --readings R --sentences S... [--vocabulary V --vocabulary-sha256 H]... [--reading-record R] [--lift ID]... [--tool-read ID --tool-read-sum SUM]... [--tool-read-seen ID]... --out O)"
        ))
    };
    let mut requirements: Option<PathBuf> = None;
    let mut declaration: Option<PathBuf> = None;
    let mut readings: Option<PathBuf> = None;
    let mut files: Vec<PathBuf> = Vec::new();
    let mut vocabularies: Vec<PathBuf> = Vec::new();
    let mut digests: Vec<String> = Vec::new();
    let mut out: Option<PathBuf> = None;
    let mut record: Option<PathBuf> = None;
    let mut lift: Vec<String> = Vec::new();
    let mut tool_read_flags: Vec<reading_grades::ToolReadFlag> = Vec::new();
    let mut pending_tool_read: Option<String> = None;
    while let Some(flag) = it.next() {
        let name = match flag.to_str() {
            Some(
                f @ ("--requirements" | "--declaration" | "--readings" | "--sentences" | "--vocabulary" | "--vocabulary-sha256"
                | "--reading-record" | "--lift" | "--tool-read" | "--tool-read-sum" | "--tool-read-seen" | "--out"),
            ) => f,
            _ => return Err(usage("an unknown flag")),
        };
        if pending_tool_read.is_some() && name != "--tool-read-sum" {
            return Err(usage("--tool-read must be followed directly by --tool-read-sum"));
        }
        if name == "--tool-read-sum" && pending_tool_read.is_none() {
            return Err(usage("--tool-read-sum must directly follow --tool-read"));
        }
        let value = match it.next() {
            Some(v) => v,
            None => return Err(usage("a flag without its value")),
        };
        match name {
            "--requirements" if requirements.is_some() => return Err(usage("--requirements given twice")),
            "--requirements" => requirements = Some(PathBuf::from(value)),
            "--declaration" if declaration.is_some() => return Err(usage("--declaration given twice")),
            "--declaration" => declaration = Some(PathBuf::from(value)),
            "--readings" if readings.is_some() => return Err(usage("--readings given twice")),
            "--readings" => readings = Some(PathBuf::from(value)),
            "--sentences" => files.push(PathBuf::from(value)),
            "--vocabulary" => vocabularies.push(PathBuf::from(value)),
            "--vocabulary-sha256" => match value.into_string() {
                Ok(h) => digests.push(h),
                Err(_) => return Err(usage("a --vocabulary-sha256 that is not UTF-8")),
            },
            "--reading-record" if record.is_some() => return Err(usage("--reading-record given twice")),
            "--reading-record" => record = Some(PathBuf::from(value)),
            "--lift" => match value.into_string() {
                Ok(id) => lift.push(id),
                Err(_) => return Err(usage("a --lift that is not UTF-8")),
            },
            "--tool-read" => match value.into_string() {
                Ok(id) => pending_tool_read = Some(id),
                Err(_) => return Err(usage("a --tool-read that is not UTF-8")),
            },
            "--tool-read-sum" => match value.into_string() {
                Ok(sum) => {
                    if sum.len() != 64 || !sum.bytes().all(|b| b.is_ascii_digit() || (b'a'..=b'f').contains(&b)) {
                        return Err(usage("--tool-read-sum must be 64 lower-case hex"));
                    }
                    let id = pending_tool_read.take().unwrap();
                    tool_read_flags.push(reading_grades::ToolReadFlag::Serve(id, sum));
                }
                Err(_) => return Err(usage("a --tool-read-sum that is not UTF-8")),
            },
            "--tool-read-seen" => match value.into_string() {
                Ok(id) => tool_read_flags.push(reading_grades::ToolReadFlag::Seen(id)),
                Err(_) => return Err(usage("a --tool-read-seen that is not UTF-8")),
            },
            _ if out.is_some() => return Err(usage("--out given twice")),
            _ => out = Some(PathBuf::from(value)),
        }
    }
    if pending_tool_read.is_some() {
        return Err(usage("--tool-read must be followed directly by --tool-read-sum"));
    }
    if files.is_empty() {
        return Err(usage("no --sentences"));
    }
    if vocabularies.len() != digests.len() {
        return Err(usage("each --vocabulary takes one --vocabulary-sha256"));
    }
    let (Some(requirements), Some(declaration), Some(readings), Some(out)) = (requirements, declaration, readings, out) else {
        return Err(usage("--requirements, --declaration, --readings and --out are required"));
    };
    if record.is_some() && lift.is_empty() {
        return Err(usage("--reading-record takes one --lift or more"));
    }
    // c1 (USAGE): no id twice under --tool-read, twice under --tool-read-seen, under both, or under --lift as well
    let mut seen_serve: Vec<&str> = Vec::new();
    let mut seen_seen: Vec<&str> = Vec::new();
    for flag in &tool_read_flags {
        match flag {
            reading_grades::ToolReadFlag::Serve(id, _) => {
                if seen_serve.contains(&id.as_str()) {
                    return Err(usage(&format!("--tool-read {id} given twice")));
                }
                if seen_seen.contains(&id.as_str()) {
                    return Err(usage(&format!("{id} given under both --tool-read and --tool-read-seen")));
                }
                if lift.iter().any(|l| l == id) {
                    return Err(usage(&format!("{id} given under --lift and a --tool-read flag")));
                }
                seen_serve.push(id.as_str());
            }
            reading_grades::ToolReadFlag::Seen(id) => {
                if seen_seen.contains(&id.as_str()) {
                    return Err(usage(&format!("--tool-read-seen {id} given twice")));
                }
                if seen_serve.contains(&id.as_str()) {
                    return Err(usage(&format!("{id} given under both --tool-read and --tool-read-seen")));
                }
                if lift.iter().any(|l| l == id) {
                    return Err(usage(&format!("{id} given under --lift and a --tool-read flag")));
                }
                seen_seen.push(id.as_str());
            }
        }
    }
    let f = std::fs::read(&requirements).map_err(|_| setup(cmd, "requirements", "unreadable"))?;
    let d = std::fs::read(&declaration).map_err(|_| setup(cmd, "declaration", "unreadable"))?;
    let r = std::fs::read(&readings).map_err(|_| setup(cmd, "readings", "unreadable"))?;
    // the record read to its bound and one byte more (reading_grades::RECORD_MAX_BYTES), never further
    let rec = match &record {
        Some(p) => {
            use std::io::Read;
            let mut b: Vec<u8> = Vec::new();
            std::fs::File::open(p)
                .and_then(|f| f.take(reading_grades::RECORD_MAX_BYTES as u64 + 1).read_to_end(&mut b))
                .map_err(|_| setup(cmd, "reading record", "unreadable"))?;
            Some(b)
        }
        None => None,
    };
    let mut list: Vec<eval::kinds::Entry> = Vec::new();
    for (v, h) in vocabularies.iter().zip(digests) {
        let bytes = std::fs::read(v).map_err(|_| setup(cmd, "vocabulary", "unreadable"))?;
        list.push(eval::kinds::Entry { bytes, sha256: h, open_to_served: false });
    }
    let mut texts: Vec<Vec<u8>> = Vec::new();
    for (n, s) in files.iter().enumerate() {
        let bytes = std::fs::read(s).map_err(|_| setup(cmd, &format!("sentences file {}", n + 1), "unreadable"))?;
        texts.push(bytes);
    }
    let profiles = sentences::load(&texts, &list, &sentences::Members::NotAsked).map_err(|e| k1::Fail(format!("{cmd}: {}", e.0)))?;
    let sums: Vec<String> = texts.iter().map(|t| sha256::hex(t)).collect();
    let artifact = reading_grades::run(&f, &d, &r, &profiles, rec.as_deref(), &sums, &lift, &tool_read_flags)?;
    write_out(cmd, &out, &artifact)
}

/// The sequence word's own flag loop.
fn run_sequence(mut it: std::vec::IntoIter<OsString>) -> Result<(), k1::Fail> {
    let cmd = "sequence";
    let mut parts: Option<PathBuf> = None;
    let mut caps: Option<PathBuf> = None;
    let mut pins: Option<PathBuf> = None;
    let mut out: Option<PathBuf> = None;
    while let Some(flag) = it.next() {
        let slot = match flag.to_str() {
            Some("--parts") => &mut parts,
            Some("--caps") => &mut caps,
            Some("--pins") => &mut pins,
            Some("--out") => &mut out,
            _ => return Err(usage(cmd, "an unknown flag")),
        };
        if slot.is_some() {
            return Err(usage(cmd, "a flag given twice"));
        }
        match it.next() {
            Some(v) => *slot = Some(PathBuf::from(v)),
            None => return Err(usage(cmd, "a flag without its value")),
        }
    }
    let (parts, caps, pins, out) = match (parts, caps, pins, out) {
        (Some(d), Some(c), Some(p), Some(o)) => (d, c, p, o),
        _ => return Err(usage(cmd, "--parts, --caps, --pins and --out are required")),
    };
    let caps_bytes = std::fs::read(&caps).map_err(|_| setup(cmd, "caps", "unreadable"))?;
    let caps_read = sequence::caps(&caps_bytes).ok_or_else(|| setup(cmd, "caps", "not the form of a caps file"))?;
    let pins_bytes = std::fs::read(&pins).map_err(|_| setup(cmd, "pins", "unreadable"))?;
    let pins_read = sequence::pins(&pins_bytes).ok_or_else(|| setup(cmd, "pins", "not the form of a pins file"))?;
    if !std::fs::metadata(&parts).is_ok_and(|m| m.is_dir()) {
        return Err(setup(cmd, "parts", "the folder cannot be read"));
    }
    let document = sequence::read(&parts, &caps_read, &pins_read, &sha256::hex(&caps_bytes), &sha256::hex(&pins_bytes))
        .map_err(|reason| setup(cmd, "parts", &reason))?;
    write_out(cmd, &out, &document)
}

/// The claims word's own flag loop: each flag once but `--kinds` and `--model-word`, every file read before any work, in the
/// order answer, table, footings, then each record in the flags' order, then the reading grades document. A record is
/// read whole, at most `claims::RECORD_MAX_BYTES` and one byte more (the word refuses one over the bound,
/// `record_malformed`); the grades document is read whole, held to no figure here (its `printed` is held to none). The
/// value of `--reading-floor` is one grade of the list but `against` (`claims::reading_floor_ok`), else a usage stop;
/// the value of `--premise-floor` is `general` or `strict` (`claims::premise_floor_ok`), else a usage stop naming the
/// flag, nothing written; with no `--premise-floor` the claims word defaults to `general`.
fn run_claims(mut it: std::vec::IntoIter<OsString>) -> Result<(), k1::Fail> {
    let cmd = "claims";
    let mut answer: Option<PathBuf> = None;
    let mut table: Option<PathBuf> = None;
    let mut footings: Option<PathBuf> = None;
    let mut out: Option<PathBuf> = None;
    let mut kinds: Vec<(String, PathBuf)> = Vec::new();
    let mut records: Vec<PathBuf> = Vec::new();
    let mut grades: Option<PathBuf> = None;
    let mut floor: Option<String> = None;
    let mut premise_floor: Option<String> = None;
    let mut looked: Option<PathBuf> = None;
    while let Some(flag) = it.next() {
        if flag.to_str() == Some("--looked") {
            if looked.is_some() {
                return Err(usage(cmd, "a flag given twice"));
            }
            looked = Some(PathBuf::from(it.next().ok_or_else(|| usage(cmd, "a flag without its value"))?));
            continue;
        }
        if flag.to_str() == Some("--premise-floor") {
            if premise_floor.is_some() {
                return Err(usage(cmd, "a flag given twice"));
            }
            let v = it.next().and_then(|v| v.into_string().ok()).ok_or_else(|| usage(cmd, "a flag without its value"))?;
            if !claims::premise_floor_ok(&v) {
                return Err(usage(cmd, "--premise-floor is not general or strict"));
            }
            premise_floor = Some(v);
            continue;
        }
        if flag.to_str() == Some("--reading-floor") {
            if floor.is_some() {
                return Err(usage(cmd, "a flag given twice"));
            }
            let v = it.next().and_then(|v| v.into_string().ok()).ok_or_else(|| usage(cmd, "a flag without its value"))?;
            if !claims::reading_floor_ok(&v) {
                return Err(usage(cmd, "--reading-floor is not a grade a request may ask"));
            }
            floor = Some(v);
            continue;
        }
        if flag.to_str() == Some("--model-word") {
            records.push(PathBuf::from(it.next().ok_or_else(|| usage(cmd, "a flag without its value"))?));
            continue;
        }
        if flag.to_str() == Some("--kinds") {
            let v = it.next().and_then(|v| v.into_string().ok()).ok_or_else(|| usage(cmd, "a flag without its value"))?;
            match v.split_once('=') {
                Some((d, p)) if !p.is_empty() => kinds.push((d.to_string(), PathBuf::from(p))),
                _ => return Err(usage(cmd, "--kinds is not SHA256=PATH")),
            }
            continue;
        }
        let slot = match flag.to_str() {
            Some("--answer") => &mut answer,
            Some("--table") => &mut table,
            Some("--footings") => &mut footings,
            Some("--out") => &mut out,
            Some("--reading-grades") => &mut grades,
            _ => return Err(usage(cmd, "an unknown flag")),
        };
        if slot.is_some() {
            return Err(usage(cmd, "a flag given twice"));
        }
        match it.next() {
            Some(v) => *slot = Some(PathBuf::from(v)),
            None => return Err(usage(cmd, "a flag without its value")),
        }
    }
    let (answer, table, footings, out) = match (answer, table, footings, out) {
        (Some(a), Some(t), Some(p), Some(o)) => (a, t, p, o),
        _ => return Err(usage(cmd, "--answer, --table, --footings and --out are required")),
    };
    // the `--looked` record, its form exact (`claims::looked_read`), else a usage refusal naming the flag (and, where
    // the cause is the reserved place `**`, its reason), nothing written
    let not_looked: Option<Vec<(String, String)>> = match &looked {
        None => None,
        Some(p) => {
            let b = std::fs::read(p).map_err(|_| setup(cmd, "looked", "unreadable"))?;
            Some(claims::looked_read(&b).map_err(|why| match why {
                None => usage(cmd, "--looked is not a looked-at record"),
                Some(r) => usage(cmd, &format!("--looked is not a looked-at record: {r}")),
            })?)
        }
    };
    let answer_bytes = std::fs::read(&answer).map_err(|_| setup(cmd, "answer", "unreadable"))?;
    let table_bytes = std::fs::read(&table).map_err(|_| setup(cmd, "table", "unreadable"))?;
    let footings_bytes = std::fs::read(&footings).map_err(|_| setup(cmd, "footings", "unreadable"))?;
    // each record, at most the bound and one byte more, whatever its length; that one byte more is the word's refusal
    let mut record_bytes: Vec<Vec<u8>> = Vec::new();
    for r in &records {
        let mut bytes = Vec::new();
        std::fs::File::open(r)
            .and_then(|f| {
                std::io::Read::read_to_end(&mut std::io::Read::take(f, claims::RECORD_MAX_BYTES as u64 + 1), &mut bytes)
            })
            .map_err(|_| setup(cmd, "record", "unreadable"))?;
        record_bytes.push(bytes);
    }
    let grades_bytes = match &grades {
        Some(g) => Some(std::fs::read(g).map_err(|_| setup(cmd, "reading grades", "unreadable"))?),
        None => None,
    };
    // the vocabulary list, where one is handed, held by the evaluating word's own check of the list
    let list: Option<crate::eval::kinds::KindList> = if kinds.is_empty() {
        None
    } else {
        let mut entries: Vec<crate::eval::kinds::Entry> = Vec::new();
        for (sha256, path) in kinds {
            let bytes = std::fs::read(&path).map_err(|_| setup(cmd, "kinds", "unreadable"))?;
            entries.push(crate::eval::kinds::Entry { bytes, sha256, open_to_served: true });
        }
        Some(crate::eval::kinds::check(&entries).map_err(|r| k1::Fail(format!("{cmd}: refused: {}", r.line())))?)
    };
    // pass the premise floor (none defaults to general inside claims::run_with_looked) and the looked-at record
    let document = claims::run_with_looked(
        &answer_bytes,
        &table_bytes,
        &footings_bytes,
        list.as_ref(),
        &record_bytes,
        grades_bytes.as_deref(),
        floor.as_deref(),
        premise_floor.as_deref(),
        not_looked.as_deref(),
    )
    .map_err(|e| k1::Fail(format!("{cmd}: {e}")))?;
    write_out(cmd, &out, &document)
}

/// The facts word's own flag loop: each once-only flag in a slot of its own, and each vocabulary file as one group,
/// --vocabulary, next its --vocabulary-sha256 and then, optional, one --vocabulary-open; each words file as one
/// pair, --words next its --words-sha256, given once for each file, --roster next its --roster-sha256, --pins next its --pins-sha256,
/// and, the Python line's only, --declaration-rows next its --declaration-rows-sha256 and --declaration-listing next its
/// --declaration-listing-sha256. The profile's word
/// (--profile) is required: `pg-declared` is the one line; a Python profile's word is the word's typed stop, once the
/// flags are read and before any file is read. Each of the bundle's files and the pins file is first held to its
/// bound by its length, then the declaration is read and held against the profile, then the snapshot, the roster,
/// the four files that are not required, the command line, the clients file and the pins file are read, then each
/// vocabulary file, rules, table and each words file, before any work; then the roster, the pins file and each words
/// file are held to their sha256s. An optional file not given is handed as not handed, never as empty.
/// A built Python profile's line (`python/fastapi`, `python/django`, `python/flask`, `python/stdlib-http`) is
/// `run_facts_python`'s, handed the word and what the loop read; a file's sha256 flag stands next after its file's flag
/// (--declaration-rows-sha256 next after --declaration-rows, --declaration-listing-sha256 next after
/// --declaration-listing among them), and each pinned table is one group of its name, its file and its sha256, in
/// that order.
fn run_facts(it: std::vec::IntoIter<OsString>) -> Result<Vec<trunk::driver::Stopped>, k1::Fail> {
    // the lines that take each file of their bundle as a flag of its own (kernel/src/facts_lines.rs) are read by
    // their own flag loop: the profile's word is found first, every flag taking exactly one value
    let args: Vec<OsString> = it.collect();
    let word = args
        .chunks(2)
        .find(|c| c[0].to_str() == Some("--profile"))
        .and_then(|c| c.get(1))
        .and_then(|v| v.to_str())
        .and_then(trunk::facts::Profile::of);
    if let Some(p) = word
        && facts_lines::takes(p.word())
    {
        return facts_lines::run(p, args);
    }
    let mut it = args.into_iter();
    /// Where the loop stands: after a group's --vocabulary, after its --vocabulary-sha256, after --words, after
    /// --roster, after --pins, or elsewhere.
    #[derive(Clone, Copy, PartialEq, Eq)]
    enum Group {
        Elsewhere,
        AfterFile,
        AfterDigest,
        AfterWords,
        AfterRoster,
        AfterPins,
        AfterSnapshot,
        AfterDeclaration,
        AfterRules,
        AfterTable,
        AfterRecord,
        AfterPinnedName,
        AfterPinnedFile,
        AfterCaps,
        AfterDeclarationRows,
        AfterDeclarationListing,
    }
    let cmd = "facts";
    let usage = |reason: &str| {
        k1::Fail(format!(
            "{cmd}: usage: {reason} (assure-kernel facts --profile pg-declared --snapshot S --declaration D --vocabulary V --vocabulary-sha256 H [--vocabulary-open yes|no]... --rules R --table T --served yes|no --out A --names-out N --roster P --roster-sha256 H [--words W --words-sha256 H]... [--pins L --pins-sha256 H] [--side-file F] [--access-file F] [--postgresql-conf F] [--postgresql-auto-conf F] [--command-line F] [--clients-file F]; assure-kernel facts --profile python/fastapi|python/django|python/flask|python/stdlib-http --snapshot S --snapshot-sha256 H --declaration D --declaration-sha256 H --vocabulary V --vocabulary-sha256 H [--vocabulary-open yes|no]... [--rules R --rules-sha256 H] --table T --table-sha256 H --served yes|no --out A --names-out N [--words W --words-sha256 H]... [--caps F --caps-sha256 H]... [--pinned-table NAME --pinned-table-file F --pinned-table-sha256 H]... [--record F --record-sha256 H] [--declaration-rows R --declaration-rows-sha256 H] [--declaration-listing L --declaration-listing-sha256 H]; {lines})",
            lines = facts_lines::USAGE
        ))
    };
    let group_reason = "each --vocabulary takes one --vocabulary-sha256 and then at most one --vocabulary-open";
    let words_reason = "--words takes --words-sha256 next after it";
    let roster_reason = "--roster takes --roster-sha256 next after it";
    let pins_reason = "--pins takes --pins-sha256 next after it";
    let record_reason = "--record takes --record-sha256 next after it";
    let caps_reason = "each --caps takes --caps-sha256 next after it";
    let declaration_rows_reason = "--declaration-rows takes --declaration-rows-sha256 next after it";
    let declaration_listing_reason = "--declaration-listing takes --declaration-listing-sha256 next after it";
    let pinned_reason = PINNED_REASON;
    const PROFILE_REASON: &str = "--profile is pg-declared, python/fastapi, python/django, python/flask, python/stdlib-http, javascript/express, javascript/nextjs, http-observed, pg-observed or mysql-declared";
    let mut profile: Option<trunk::facts::Profile> = None;
    let mut snapshot: Option<PathBuf> = None;
    let mut declaration: Option<PathBuf> = None;
    let mut rules: Option<PathBuf> = None;
    let mut table: Option<PathBuf> = None;
    let mut served: Option<bool> = None;
    let mut out: Option<OsString> = None;
    let mut names_out: Option<OsString> = None;
    let mut words: Vec<(PathBuf, Option<String>)> = Vec::new();
    let mut roster: Option<(PathBuf, Option<String>)> = None;
    let mut side_file: Option<PathBuf> = None;
    let mut access_file: Option<PathBuf> = None;
    let mut postgresql_conf: Option<PathBuf> = None;
    let mut postgresql_auto_conf: Option<PathBuf> = None;
    let mut command_line: Option<PathBuf> = None;
    let mut clients_file: Option<PathBuf> = None;
    let mut pins: Option<(PathBuf, Option<String>)> = None;
    let mut groups: Vec<(PathBuf, String, bool)> = Vec::new();
    let mut snapshot_digest: Option<String> = None;
    let mut declaration_digest: Option<String> = None;
    let mut rules_digest: Option<String> = None;
    let mut table_digest: Option<String> = None;
    let mut record: Option<(PathBuf, Option<String>)> = None;
    let mut pinned: Vec<(String, Option<PathBuf>, Option<String>)> = Vec::new();
    let mut caps: Vec<(PathBuf, String)> = Vec::new();
    let mut declaration_rows: Option<(PathBuf, Option<String>)> = None;
    let mut declaration_listing: Option<(PathBuf, Option<String>)> = None;
    let mut place = Group::Elsewhere;
    while let Some(flag) = it.next() {
        let name = match flag.to_str() {
            Some(
                n @ ("--snapshot" | "--declaration" | "--rules" | "--table" | "--served" | "--out" | "--names-out"
                | "--vocabulary" | "--vocabulary-sha256" | "--vocabulary-open" | "--profile" | "--words"
                | "--words-sha256" | "--roster" | "--roster-sha256" | "--side-file" | "--access-file"
                | "--postgresql-conf" | "--postgresql-auto-conf" | "--command-line" | "--clients-file" | "--pins"
                | "--pins-sha256" | "--snapshot-sha256" | "--declaration-sha256" | "--rules-sha256" | "--table-sha256"
                | "--record" | "--record-sha256" | "--pinned-table" | "--pinned-table-file" | "--pinned-table-sha256"
                | "--caps" | "--caps-sha256" | "--declaration-rows" | "--declaration-rows-sha256"
                | "--declaration-listing" | "--declaration-listing-sha256"),
            ) => n,
            _ => return Err(usage("an unknown flag")),
        };
        let given = match name {
            "--snapshot" => snapshot.is_some(),
            "--declaration" => declaration.is_some(),
            "--rules" => rules.is_some(),
            "--table" => table.is_some(),
            "--served" => served.is_some(),
            "--out" => out.is_some(),
            "--names-out" => names_out.is_some(),
            "--profile" => profile.is_some(),
            "--words" => false,
            "--words-sha256" => words.last().is_some_and(|w| w.1.is_some()),
            "--roster" => roster.is_some(),
            "--roster-sha256" => roster.as_ref().is_some_and(|r| r.1.is_some()),
            "--side-file" => side_file.is_some(),
            "--access-file" => access_file.is_some(),
            "--postgresql-conf" => postgresql_conf.is_some(),
            "--postgresql-auto-conf" => postgresql_auto_conf.is_some(),
            "--command-line" => command_line.is_some(),
            "--clients-file" => clients_file.is_some(),
            "--pins" => pins.is_some(),
            "--pins-sha256" => pins.as_ref().is_some_and(|p| p.1.is_some()),
            "--snapshot-sha256" => snapshot_digest.is_some(),
            "--declaration-sha256" => declaration_digest.is_some(),
            "--rules-sha256" => rules_digest.is_some(),
            "--table-sha256" => table_digest.is_some(),
            "--record" => record.is_some(),
            "--record-sha256" => record.as_ref().is_some_and(|r| r.1.is_some()),
            "--declaration-rows" => declaration_rows.is_some(),
            "--declaration-rows-sha256" => declaration_rows.as_ref().is_some_and(|r| r.1.is_some()),
            "--declaration-listing" => declaration_listing.is_some(),
            "--declaration-listing-sha256" => declaration_listing.as_ref().is_some_and(|r| r.1.is_some()),
            _ => false,
        };
        if given {
            return Err(usage("a flag given twice"));
        }
        let value = match it.next() {
            Some(v) => v,
            None => return Err(usage("a flag without its value")),
        };
        // the value's own word first, then the group's place
        let word = match name {
            "--served" => match value.to_str() {
                Some("yes") => Some(true),
                Some("no") => Some(false),
                _ => return Err(usage("--served is yes or no")),
            },
            "--vocabulary-open" => match value.to_str() {
                Some("yes") => Some(true),
                Some("no") => Some(false),
                _ => return Err(usage("--vocabulary-open is yes or no")),
            },
            _ => None,
        };
        let digest = match name {
            "--vocabulary-sha256" => match value.to_str() {
                Some(h) => h.to_string(),
                None => return Err(usage("a --vocabulary-sha256 that is not UTF-8")),
            },
            // a value that is no text is no sha256's hex, and is refused as not naming the file's bytes
            "--words-sha256" | "--roster-sha256" | "--pins-sha256" | "--snapshot-sha256" | "--declaration-sha256" | "--rules-sha256"
            | "--table-sha256" | "--record-sha256" | "--pinned-table-sha256" | "--caps-sha256"
            | "--declaration-rows-sha256" | "--declaration-listing-sha256" => value.to_string_lossy().into_owned(),
            _ => String::new(),
        };
        if name == "--profile" {
            match value.to_str().and_then(trunk::facts::Profile::of) {
                Some(p) => profile = Some(p),
                None => return Err(usage(PROFILE_REASON)),
            }
        }
        let in_place = match name {
            "--vocabulary-sha256" => place == Group::AfterFile,
            "--vocabulary-open" => place == Group::AfterDigest,
            "--words-sha256" => place == Group::AfterWords,
            "--roster-sha256" => place == Group::AfterRoster,
            "--pins-sha256" => place == Group::AfterPins,
            "--snapshot-sha256" => place == Group::AfterSnapshot,
            "--declaration-sha256" => place == Group::AfterDeclaration,
            "--rules-sha256" => place == Group::AfterRules,
            "--table-sha256" => place == Group::AfterTable,
            "--record-sha256" => place == Group::AfterRecord,
            "--pinned-table-file" => place == Group::AfterPinnedName,
            "--pinned-table-sha256" => place == Group::AfterPinnedFile,
            "--caps-sha256" => place == Group::AfterCaps,
            "--declaration-rows-sha256" => place == Group::AfterDeclarationRows,
            "--declaration-listing-sha256" => place == Group::AfterDeclarationListing,
            _ => !matches!(
                place,
                Group::AfterFile
                    | Group::AfterWords
                    | Group::AfterRoster
                    | Group::AfterPins
                    | Group::AfterRecord
                    | Group::AfterPinnedName
                    | Group::AfterPinnedFile
                    | Group::AfterCaps
                    | Group::AfterDeclarationRows
                    | Group::AfterDeclarationListing
            ),
        };
        if !in_place {
            return Err(usage(match (place, name) {
                (Group::AfterFile, _) => group_reason,
                (Group::AfterRecord, _) | (_, "--record-sha256") => record_reason,
                (Group::AfterCaps, _) | (_, "--caps-sha256") => caps_reason,
                (Group::AfterDeclarationRows, _) | (_, "--declaration-rows-sha256") => declaration_rows_reason,
                (Group::AfterDeclarationListing, _) | (_, "--declaration-listing-sha256") => declaration_listing_reason,
                (Group::AfterPinnedName | Group::AfterPinnedFile, _)
                | (_, "--pinned-table-file" | "--pinned-table-sha256") => pinned_reason,
                (_, "--snapshot-sha256") => "--snapshot-sha256 stands next after --snapshot",
                (_, "--declaration-sha256") => "--declaration-sha256 stands next after --declaration",
                (_, "--rules-sha256") => "--rules-sha256 stands next after --rules",
                (_, "--table-sha256") => "--table-sha256 stands next after --table",
                (Group::AfterWords, _) | (_, "--words-sha256") => words_reason,
                (Group::AfterRoster, _) | (_, "--roster-sha256") => roster_reason,
                (Group::AfterPins, _) | (_, "--pins-sha256") => pins_reason,
                _ => group_reason,
            }));
        }
        match (name, groups.last_mut()) {
            ("--profile", _) => {}
            ("--snapshot", _) => snapshot = Some(PathBuf::from(value)),
            ("--declaration", _) => declaration = Some(PathBuf::from(value)),
            ("--rules", _) => rules = Some(PathBuf::from(value)),
            ("--table", _) => table = Some(PathBuf::from(value)),
            ("--served", _) => served = word,
            ("--out", _) => out = Some(value),
            ("--names-out", _) => names_out = Some(value),
            ("--words", _) => words.push((PathBuf::from(value), None)),
            ("--words-sha256", _) => {
                if let Some(w) = words.last_mut() {
                    w.1 = Some(digest)
                }
            }
            ("--roster", _) => roster = Some((PathBuf::from(value), None)),
            ("--roster-sha256", _) => {
                if let Some(r) = roster.as_mut() {
                    r.1 = Some(digest)
                }
            }
            ("--side-file", _) => side_file = Some(PathBuf::from(value)),
            ("--access-file", _) => access_file = Some(PathBuf::from(value)),
            ("--postgresql-conf", _) => postgresql_conf = Some(PathBuf::from(value)),
            ("--postgresql-auto-conf", _) => postgresql_auto_conf = Some(PathBuf::from(value)),
            ("--command-line", _) => command_line = Some(PathBuf::from(value)),
            ("--clients-file", _) => clients_file = Some(PathBuf::from(value)),
            ("--pins", _) => pins = Some((PathBuf::from(value), None)),
            ("--pins-sha256", _) => {
                if let Some(p) = pins.as_mut() {
                    p.1 = Some(digest)
                }
            }
            ("--snapshot-sha256", _) => snapshot_digest = Some(digest),
            ("--declaration-sha256", _) => declaration_digest = Some(digest),
            ("--rules-sha256", _) => rules_digest = Some(digest),
            ("--table-sha256", _) => table_digest = Some(digest),
            ("--record", _) => record = Some((PathBuf::from(value), None)),
            ("--record-sha256", _) => {
                if let Some(r) = record.as_mut() {
                    r.1 = Some(digest)
                }
            }
            ("--pinned-table", _) => {
                // a table's name: 1 to 128 of ASCII letters, digits, `.`, `_` and `-`, once in the run
                let n = match value.to_str() {
                    Some(n)
                        if !n.is_empty()
                            && n.len() <= 128
                            && n.bytes().all(|b| b.is_ascii_alphanumeric() || b"._-".contains(&b)) =>
                    {
                        n.to_string()
                    }
                    _ => {
                        return Err(usage("a --pinned-table name is 1 to 128 of ASCII letters, digits, '.', '_' and '-'"))
                    }
                };
                if pinned.iter().any(|t| t.0 == n) {
                    return Err(usage("a pinned table named twice"));
                }
                pinned.push((n, None, None));
            }
            ("--caps", _) => caps.push((PathBuf::from(value), String::new())),
            ("--declaration-rows", _) => declaration_rows = Some((PathBuf::from(value), None)),
            ("--declaration-rows-sha256", _) => {
                if let Some(r) = declaration_rows.as_mut() {
                    r.1 = Some(digest)
                }
            }
            ("--declaration-listing", _) => declaration_listing = Some((PathBuf::from(value), None)),
            ("--declaration-listing-sha256", _) => {
                if let Some(l) = declaration_listing.as_mut() {
                    l.1 = Some(digest)
                }
            }
            ("--caps-sha256", _) => {
                if let Some(c) = caps.last_mut() {
                    c.1 = digest
                }
            }
            ("--pinned-table-file", _) => {
                if let Some(t) = pinned.last_mut() {
                    t.1 = Some(PathBuf::from(value))
                }
            }
            ("--pinned-table-sha256", _) => {
                if let Some(t) = pinned.last_mut() {
                    t.2 = Some(digest)
                }
            }
            ("--vocabulary", _) => groups.push((PathBuf::from(value), String::new(), false)),
            ("--vocabulary-sha256", Some(g)) => g.1 = digest,
            (_, Some(g)) => g.2 = word == Some(true),
            (_, None) => return Err(usage(group_reason)),
        }
        place = match name {
            "--vocabulary" => Group::AfterFile,
            "--vocabulary-sha256" => Group::AfterDigest,
            "--words" => Group::AfterWords,
            "--roster" => Group::AfterRoster,
            "--pins" => Group::AfterPins,
            "--snapshot" => Group::AfterSnapshot,
            "--declaration" => Group::AfterDeclaration,
            "--rules" => Group::AfterRules,
            "--table" => Group::AfterTable,
            "--record" => Group::AfterRecord,
            "--pinned-table" => Group::AfterPinnedName,
            "--pinned-table-file" => Group::AfterPinnedFile,
            "--caps" => Group::AfterCaps,
            "--declaration-rows" => Group::AfterDeclarationRows,
            "--declaration-listing" => Group::AfterDeclarationListing,
            _ => Group::Elsewhere,
        };
    }
    // the profile's word is required; a Python profile's word is the word's typed stop, before any file is read
    let profile = match profile {
        Some(p) => p,
        None => return Err(usage(PROFILE_REASON)),
    };
    if let Some(stop) = profile.stop() {
        return Err(stop);
    }
    let python_flags = snapshot_digest.is_some()
        || declaration_digest.is_some()
        || rules_digest.is_some()
        || table_digest.is_some()
        || record.is_some()
        || !pinned.is_empty()
        || !caps.is_empty()
        || declaration_rows.is_some()
        || declaration_listing.is_some();
    if matches!(profile, trunk::facts::Profile::Python(_) | trunk::facts::Profile::Express | trunk::facts::Profile::NextJs) {
        let word = profile.word();
        if matches!(profile, trunk::facts::Profile::Express | trunk::facts::Profile::NextJs) && (record.is_some() || !pinned.is_empty() || !caps.is_empty()) {
            return Err(usage("the JavaScript source line takes no record, pinned tables or caps"));
        }
        // every flag of the declared line is named in this test BY HAND: a flag added to that line is added here
        // in the same change, or this line would take it in silence; no one list is read by both lines yet
        if roster.is_some()
            || side_file.is_some()
            || access_file.is_some()
            || postgresql_conf.is_some()
            || postgresql_auto_conf.is_some()
            || command_line.is_some()
            || clients_file.is_some()
            || pins.is_some()
        {
            return Err(usage(&format!("a flag of the declared PostgreSQL line, not taken by --profile {word}")));
        }
        if place == Group::AfterFile {
            return Err(usage(group_reason));
        }
        if place == Group::AfterWords {
            return Err(usage(words_reason));
        }
        if place == Group::AfterRecord {
            return Err(usage(record_reason));
        }
        if place == Group::AfterCaps {
            return Err(usage(caps_reason));
        }
        if place == Group::AfterDeclarationRows {
            return Err(usage(declaration_rows_reason));
        }
        if place == Group::AfterDeclarationListing {
            return Err(usage(declaration_listing_reason));
        }
        if matches!(place, Group::AfterPinnedName | Group::AfterPinnedFile) {
            return Err(usage(pinned_reason));
        }
        let flags = PyFlags {
            snapshot: snapshot.zip(snapshot_digest),
            declaration: declaration.zip(declaration_digest),
            rules,
            rules_digest,
            table: table.zip(table_digest),
            served,
            out,
            names_out,
            words,
            record,
            pinned,
            caps,
            groups,
            declaration_rows: declaration_rows.map(|(p, h)| (p, h.unwrap_or_default())),
            declaration_listing: declaration_listing.map(|(p, h)| (p, h.unwrap_or_default())),
        };
        return run_facts_python(word, flags, &usage);
    }
    // a word these lines take was read by their own loop above: no other word is a word of this one
    if profile != trunk::facts::Profile::PgDeclared {
        return Err(usage(PROFILE_REASON));
    }
    // the Python line's flags are no flags of this line
    if python_flags {
        return Err(usage("an unknown flag"));
    }
    let (snapshot, declaration, rules, table, served, out, names_out) =
        match (snapshot, declaration, rules, table, served, out, names_out) {
            (Some(s), Some(d), Some(r), Some(t), Some(v), Some(o), Some(n)) => (s, d, r, t, v, o, n),
            _ => {
                return Err(usage(
                    "--snapshot, --declaration, --rules, --table, --served, --out and --names-out are required",
                ))
            }
        };
    if groups.is_empty() {
        return Err(usage("no --vocabulary"));
    }
    if place == Group::AfterFile {
        return Err(usage(group_reason));
    }
    if place == Group::AfterWords {
        return Err(usage(words_reason));
    }
    if place == Group::AfterRoster {
        return Err(usage(roster_reason));
    }
    if place == Group::AfterPins {
        return Err(usage(pins_reason));
    }
    if out == names_out {
        return Err(usage("--out and --names-out are one path"));
    }
    let (roster, roster_digest) = match roster {
        Some(r) => r,
        None => return Err(usage("--profile pg-declared takes --roster")),
    };
    let (pins, pins_digest) = match pins {
        Some((p, d)) => (Some(p), d),
        None => (None, None),
    };
    let paths: [Option<&PathBuf>; 10] = [
        Some(&snapshot),
        Some(&declaration),
        Some(&roster),
        side_file.as_ref(),
        access_file.as_ref(),
        postgresql_conf.as_ref(),
        postgresql_auto_conf.as_ref(),
        command_line.as_ref(),
        clients_file.as_ref(),
        pins.as_ref(),
    ];
    // each file's length to its bound, in the bounds' order, before any is read
    for (path, (word, bound)) in paths.iter().zip(trunk::facts::BOUNDS) {
        if let Some(m) = path.and_then(|p| std::fs::metadata(p).ok())
            && m.len() > bound
        {
            return Err(trunk::facts::over(word, bound));
        }
    }
    // a file read is held to its bound again by the bytes read
    let read = |path: &PathBuf, at: usize| -> Result<Vec<u8>, k1::Fail> {
        let (word, bound) = trunk::facts::BOUNDS[at];
        let bytes = std::fs::read(path).map_err(|_| setup(cmd, word, "unreadable"))?;
        if bytes.len() as u64 > bound {
            return Err(trunk::facts::over(word, bound));
        }
        Ok(bytes)
    };
    let optional = |path: Option<&PathBuf>, at: usize| -> Result<trunk::step::Optional, k1::Fail> {
        match path {
            Some(p) => Ok(trunk::step::Optional::Handed(read(p, at)?)),
            None => Ok(trunk::step::Optional::NotHanded),
        }
    };
    let declaration_bytes = read(&declaration, 1)?;
    trunk::facts::declared(&declaration_bytes)?;
    let snapshot_bytes = read(&snapshot, 0)?;
    let roster_bytes = read(&roster, 2)?;
    let bundle = trunk::facts::Bundle {
        roster: roster_bytes,
        sidecar: optional(side_file.as_ref(), 3)?,
        pg_hba_conf: optional(access_file.as_ref(), 4)?,
        postgresql_conf: optional(postgresql_conf.as_ref(), 5)?,
        postgresql_auto_conf: optional(postgresql_auto_conf.as_ref(), 6)?,
        command_line: optional(command_line.as_ref(), 7)?,
        clients: optional(clients_file.as_ref(), 8)?,
        pins: optional(pins.as_ref(), 9)?,
    };
    let mut list: Vec<eval::kinds::Entry> = Vec::new();
    for (v, h, open) in groups {
        let bytes = std::fs::read(&v).map_err(|_| setup(cmd, "vocabulary", "unreadable"))?;
        list.push(eval::kinds::Entry { bytes, sha256: h, open_to_served: open });
    }
    let rules_bytes = std::fs::read(&rules).map_err(|_| setup(cmd, "rules", "unreadable"))?;
    let table_bytes = std::fs::read(&table).map_err(|_| setup(cmd, "table", "unreadable"))?;
    let mut read_words: Vec<(Vec<u8>, String)> = Vec::new();
    for (path, digest) in words {
        let bytes = std::fs::read(&path).map_err(|_| setup(cmd, "words", "unreadable"))?;
        read_words.push((bytes, digest.unwrap_or_default()));
    }
    // the roster's bytes, the pins file's and each words file's to the sha256 each was handed with
    if sha256::hex(&bundle.roster) != roster_digest.unwrap_or_default() {
        return Err(setup(cmd, "roster", "not the bytes its sha256 names"));
    }
    if let trunk::step::Optional::Handed(bytes) = &bundle.pins
        && sha256::hex(bytes) != pins_digest.unwrap_or_default()
    {
        return Err(setup(cmd, "pins", "not the bytes its sha256 names"));
    }
    let mut files: Vec<eval::kinds::Entry> = Vec::new();
    for (bytes, sha256) in read_words {
        if sha256::hex(&bytes) != sha256 {
            return Err(setup(cmd, "words", "not the bytes its sha256 names"));
        }
        files.push(eval::kinds::Entry { bytes, sha256, open_to_served: served });
    }
    let outputs = trunk::facts::Outputs { out, names_out };
    trunk::facts::run(
        &snapshot_bytes,
        &declaration_bytes,
        bundle,
        &list,
        served,
        rules_bytes,
        &table_bytes,
        &files,
        &outputs,
    )
}

/// The facts word's usage reason for a pinned table's group out of its order.
const PINNED_REASON: &str = "each --pinned-table takes --pinned-table-file and then --pinned-table-sha256 next after it";

/// What the facts word's flag loop read for a built Python profile's line: each file with the sha256 its
/// flag named, as given.
struct PyFlags {
    snapshot: Option<(PathBuf, String)>,
    declaration: Option<(PathBuf, String)>,
    rules: Option<PathBuf>,
    rules_digest: Option<String>,
    table: Option<(PathBuf, String)>,
    served: Option<bool>,
    out: Option<OsString>,
    names_out: Option<OsString>,
    words: Vec<(PathBuf, Option<String>)>,
    record: Option<(PathBuf, Option<String>)>,
    pinned: Vec<(String, Option<PathBuf>, Option<String>)>,
    caps: Vec<(PathBuf, String)>,
    groups: Vec<(PathBuf, String, bool)>,
    /// The declaration rows file and the declaration listing file, each with the sha256 its flag named, where given.
    declaration_rows: Option<(PathBuf, String)>,
    declaration_listing: Option<(PathBuf, String)>,
}

/// The facts word's Python line for the word handed, a built Python profile's, after its flag loop: the required
/// flags; then each file's
/// length to its bound (trunk::facts::PY_BOUNDS), in the order snapshot, declaration, each vocabulary file, rules,
/// table, each words file, each pinned table, record, each caps file, the declaration rows file and the declaration
/// listing file (each to the figure of the row `rules`), before any is read; then the declaration read, held to its
/// bound again by the bytes read and to its sha256; then the rows file and the listing file, each held so; then the
/// entry's declaration step over them, handed the word's stack, its refusal or stop the word's; then the made form
/// held against the word handed;
/// then each other file in that order, each held to
/// its bound again and to its sha256 as it is read, before any work. A vocabulary file is held to its sha256 by the
/// evaluator's list check, as on the first line.
fn run_facts_python(
    word: &'static str,
    f: PyFlags,
    usage: &dyn Fn(&str) -> k1::Fail,
) -> Result<Vec<trunk::driver::Stopped>, k1::Fail> {
    let cmd = "facts";
    let takes = |what: &str| usage(&format!("--profile {word} takes {what}"));
    let (snapshot, snapshot_digest) = f.snapshot.ok_or_else(|| takes("--snapshot with --snapshot-sha256"))?;
    let (declaration, declaration_digest) =
        f.declaration.ok_or_else(|| takes("--declaration with --declaration-sha256"))?;
    let (table, table_digest) = f.table.ok_or_else(|| takes("--table with --table-sha256"))?;
    let rules = match (f.rules, f.rules_digest) {
        (Some(r), Some(h)) => Some((r, h)),
        (None, None) => None,
        _ => return Err(usage("--rules-sha256 stands next after --rules")),
    };
    let (served, out, names_out) = match (f.served, f.out, f.names_out) {
        (Some(v), Some(o), Some(n)) => (v, o, n),
        _ => return Err(usage("--served, --out and --names-out are required")),
    };
    if f.groups.is_empty() {
        return Err(usage("no --vocabulary"));
    }
    if out == names_out {
        return Err(usage("--out and --names-out are one path"));
    }
    let mut pinned: Vec<(String, PathBuf, String)> = Vec::new();
    for (name, file, digest) in f.pinned {
        match (file, digest) {
            (Some(p), Some(h)) => pinned.push((name, p, h)),
            _ => return Err(usage(PINNED_REASON)),
        }
    }
    let words: Vec<(PathBuf, String)> = f.words.into_iter().map(|(p, h)| (p, h.unwrap_or_default())).collect();
    let record = f.record.map(|(p, h)| (p, h.unwrap_or_default()));
    let bound_of = |word: &str| -> u64 {
        // the two declaration files are held to the row `rules`'s figure: no row of the table is theirs
        let row = match word {
            "declaration-rows" | "declaration-listing" => "rules",
            w => w,
        };
        trunk::facts::PY_BOUNDS.iter().find(|(w, _)| *w == row).map(|(_, b)| *b).unwrap_or(0)
    };
    // each file's length to its bound, in the bounds' order, before any is read
    let mut lengths: Vec<(&str, &PathBuf)> = vec![("snapshot", &snapshot), ("declaration", &declaration)];
    lengths.extend(f.groups.iter().map(|g| ("vocabulary", &g.0)));
    lengths.extend(rules.iter().map(|r| ("rules", &r.0)));
    lengths.push(("table", &table));
    lengths.extend(words.iter().map(|w| ("words", &w.0)));
    lengths.extend(pinned.iter().map(|t| ("pinned-table", &t.1)));
    lengths.extend(record.iter().map(|r| ("record", &r.0)));
    lengths.extend(f.caps.iter().map(|c| ("caps", &c.0)));
    // the declaration rows file and the listing file, each held to the figure of the row `rules`, each stop line
    // naming the file by its own word
    lengths.extend(f.declaration_rows.iter().map(|r| ("declaration-rows", &r.0)));
    lengths.extend(f.declaration_listing.iter().map(|l| ("declaration-listing", &l.0)));
    for (word, path) in &lengths {
        let bound = bound_of(word);
        if let Ok(m) = std::fs::metadata(path)
            && m.len() > bound
        {
            return Err(trunk::facts::over(word, bound));
        }
    }
    // a file read is held to its bound again by the bytes read, then to the sha256 its flag named
    let read = |word: &str, path: &PathBuf, digest: Option<&str>| -> Result<Vec<u8>, k1::Fail> {
        let bound = bound_of(word);
        let bytes = std::fs::read(path).map_err(|_| setup(cmd, word, "unreadable"))?;
        if bytes.len() as u64 > bound {
            return Err(trunk::facts::over(word, bound));
        }
        if let Some(h) = digest
            && sha256::hex(&bytes) != h
        {
            return Err(setup(cmd, word, "not the bytes its sha256 names"));
        }
        Ok(bytes)
    };
    let declaration_bytes = read("declaration", &declaration, Some(&declaration_digest))?;
    // the rows file and the listing file where handed, then the entry's declaration step; the made form, not the
    // handed bytes, is held to the profile
    let rows_bytes = match &f.declaration_rows {
        Some((p, h)) => Some(read("declaration-rows", p, Some(h))?),
        None => None,
    };
    let listing_bytes = match &f.declaration_listing {
        Some((p, h)) => Some(read("declaration-listing", p, Some(h))?),
        None => None,
    };
    // Express consumes the TypeScript identity declaration in its submitted form.
    let stack = match trunk::declared_form::Stack::for_profile(word) {
        Some(s) => s,
        None => return Err(trunk::facts::not_built(word)),
    };
    // for `python/flask` alone: the table handed under its one name, and the snapshot's file map listed entry by
    // entry, as the word `declared-form` hands the arm both; for the three other stacks neither is read here
    let (flask_table, flask_entries) = match stack {
        trunk::declared_form::Stack::Flask => {
            let table = match pinned.iter().find(|t| t.0 == trunk::declared_form::TABLE_NAME) {
                Some((name, p, h)) => {
                    let bytes = read("pinned-table", p, None)?;
                    if sha256::hex(&bytes) != *h {
                        return Err(setup(cmd, &format!("pinned-table {name}"), "not the bytes its sha256 names"));
                    }
                    Some(bytes)
                }
                None => None,
            };
            let snapshot_bytes = read("snapshot", &snapshot, Some(&snapshot_digest))?;
            (table, Some(trunk::facts::listed_entries(&snapshot_bytes)?))
        }
        _ => (None, None),
    };
    let made = trunk::declared_form::step(
        cmd,
        stack,
        &declaration_bytes,
        rows_bytes.as_deref(),
        listing_bytes.as_deref(),
        flask_table.as_deref(),
        flask_entries.as_deref(),
    )
    .map_err(|e| k1::Fail(e.line()))?;
    trunk::facts::declared_python(&made.form, stack.word())?;
    let declared = trunk::facts::PyDeclared {
        made: made.form,
        declaration: made.declaration,
        notes: made.notes,
        rows_sha256: rows_bytes.as_deref().map(sha256::hex),
        listing_sha256: listing_bytes.as_deref().map(sha256::hex),
    };
    let snapshot_bytes = read("snapshot", &snapshot, Some(&snapshot_digest))?;
    let mut list: Vec<eval::kinds::Entry> = Vec::new();
    for (v, h, open) in f.groups {
        let bytes = read("vocabulary", &v, None)?;
        list.push(eval::kinds::Entry { bytes, sha256: h, open_to_served: open });
    }
    let rules_bytes = match &rules {
        Some((p, h)) => Some(read("rules", p, Some(h))?),
        None => None,
    };
    let table_bytes = read("table", &table, Some(&table_digest))?;
    let mut files: Vec<eval::kinds::Entry> = Vec::new();
    for (p, h) in &words {
        let bytes = read("words", p, Some(h))?;
        files.push(eval::kinds::Entry { bytes, sha256: h.clone(), open_to_served: served });
    }
    let mut tables = std::collections::BTreeMap::new();
    for (name, p, h) in &pinned {
        let bytes = read("pinned-table", p, None)?;
        if sha256::hex(&bytes) != *h {
            return Err(setup(cmd, &format!("pinned-table {name}"), "not the bytes its sha256 names"));
        }
        tables.insert(name.clone(), bytes);
    }
    let record = match &record {
        Some((p, h)) => trunk::step::Optional::Handed(read("record", p, Some(h))?),
        None => trunk::step::Optional::NotHanded,
    };
    let mut caps = Vec::new();
    for (p, h) in &f.caps {
        caps.push(read("caps", p, Some(h))?);
    }
    // the facts word takes no pinned folder: the interpreter's release is handed as not handed
    let bundle =
        trunk::facts::PyBundle { tables, record, caps, pinned_interpreter_release: trunk::step::Optional::NotHanded };
    let outputs = trunk::facts::Outputs { out, names_out };
    trunk::facts::run_source(
        word,
        &snapshot_bytes,
        &declaration_bytes,
        declared,
        bundle,
        &list,
        served,
        rules_bytes,
        &table_bytes,
        &files,
        &outputs,
    )
}

/// The worker's work: the `check` word gives back the ending it reached, and the facts word and the check word the
/// line of each stopped list (`trunk::driver::line`, the word's name first), in the order handed; every other word's
/// end is its answer or its stop, with no line.
fn work(args: Vec<OsString>) -> Result<(check::Ending, Vec<String>), k1::Fail> {
    let lines = |word: &str, stopped: Vec<trunk::driver::Stopped>| -> Vec<String> {
        stopped.iter().map(|s| trunk::driver::line(word, s)).collect()
    };
    match args.first().and_then(|c| c.to_str()) {
        Some("pqc-check") => check::pqc_run(args.into_iter().skip(1)).map(|ending| (ending, Vec::new())),
        Some("check") => {
            let mut it = args.into_iter();
            it.next();
            check::run(it).map(|(ending, stopped)| (ending, lines("check", stopped)))
        }
        Some("facts") => {
            let mut it = args.into_iter();
            it.next();
            run_facts(it).map(|stopped| (check::Ending::Answer, lines("facts", stopped)))
        }
        _ => run(args).map(|()| (check::Ending::Answer, Vec::new())),
    }
}

fn main() -> ExitCode {
    let args: Vec<OsString> = std::env::args_os().skip(1).collect();
    let worker = match std::thread::Builder::new().stack_size(STACK_BYTES).spawn(move || work(args)) {
        Ok(h) => h,
        Err(_) => return ExitCode::from(70),
    };
    match worker.join() {
        // the ending's line and exit, after `run` has returned with its files renamed into place; then, where the
        // ending's exit is 0, each stopped list's line, in the order handed (a stop's line alone is written on a stop)
        Ok(Ok((ending, stopped))) => {
            if let Some(line) = ending.line() {
                eprintln!("{line}");
            }
            if ending.exit() == 0 {
                for line in stopped {
                    eprintln!("{line}");
                }
            }
            ExitCode::from(ending.exit())
        }
        Ok(Err(k1::Fail(msg))) => {
            eprintln!("{msg}");
            ExitCode::from(2)
        }
        Err(_) => ExitCode::from(101),
    }
}

#[cfg(test)]
mod premise_floor_usage_tests {
    //! The claims word's usage refusal of an empty `--premise-floor` word. The spec runner holds a kernel row's flag
    //! value to its kind before any row runs, and `--premise-floor` takes a label, which an empty text is not: the
    //! case cannot be a row, so it is held here. The other usage refusals of the flag are the rows of
    //! ci/spec/kernel_claims (`premise-floor-usage-*`).
    use super::*;

    #[test]
    fn an_empty_premise_floor_word_is_a_usage_refusal_and_nothing_is_written() {
        let out = std::path::Path::new("no-such-folder-of-the-claims-word-test/claims.json");
        let args = ["--answer", "a.json", "--table", "t.json", "--footings", "p.json", "--out", "no-such-folder-of-the-claims-word-test/claims.json", "--premise-floor", ""];
        let got = match run_claims(args.iter().map(OsString::from).collect::<Vec<_>>().into_iter()) {
            Err(k1::Fail(line)) => line,
            Ok(_) => "no stop".to_string(),
        };
        assert_eq!(
            got,
            "claims: usage: --premise-floor is not general or strict (assure-kernel claims --answer A --table T --footings P --out C [--kinds SHA256=PATH]... [--model-word R]... [--reading-grades G] [--reading-floor GRADE])"
        );
        assert!(!out.exists() && !out.parent().unwrap().exists());
    }
}
