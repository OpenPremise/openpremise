//! THE EQUALITY TEST OF THE LOOKUPS' INDEXES. Every lookup of mod.rs that an index answers (index.rs) asks, in a
//! test build, its walk too: the base's own body, kept in mod.rs renamed only (`at_walked`, `by_id_walked`,
//! `under_walked`, `told_walked`, ...; `id_computed` for `id`, `v_walked` for `v`), on the same key, and counts the
//! pair here, equal or not. The test runs the kernel's own word, in this process, over every row of the FastAPI
//! profile that the kernel_pysyn and kernel_facts_python groups of ci/spec hand (each row's fixture laid as the
//! spec runner lays it: its base folder, then its overlay), and over each case folder (`snapshot.json`,
//! `declaration.json`, `pinned/`) under the folder FASTAPI_INDEX_CASES names, where that is set; so every key the
//! makers ask is asked of both. EQUAL on every pair; the count of pairs per lookup is printed.

use std::cell::RefCell;
use std::collections::BTreeMap;
use std::ffi::OsString;
use std::path::{Path, PathBuf};

use crate::json::{self, Value};
use crate::trunk::step::{Made, Stop};

use super::Told;

thread_local! {
    static PAIRS: RefCell<BTreeMap<&'static str, (u64, u64)>> = const { RefCell::new(BTreeMap::new()) };
}

/// One pair of a lookup: the index's answer beside the walk's.
pub(super) fn pair(lookup: &'static str, equal: bool) {
    PAIRS.with(|p| {
        let mut p = p.borrow_mut();
        let e = p.entry(lookup).or_insert((0, 0));
        e.0 += 1;
        if !equal {
            e.1 += 1;
        }
    });
}

fn taken() -> BTreeMap<&'static str, (u64, u64)> {
    PAIRS.with(|p| std::mem::take(&mut *p.borrow_mut()))
}

pub(super) fn same_eq<T: PartialEq>(a: &Result<T, Stop>, b: &Result<T, Stop>) -> bool {
    a == b
}

fn one(a: Option<&Made>, b: Option<&Made>) -> bool {
    match (a, b) {
        (Some(x), Some(y)) => std::ptr::eq(x, y),
        (None, None) => true,
        _ => false,
    }
}

fn many(a: &[&Made], b: &[&Made]) -> bool {
    a.len() == b.len() && a.iter().zip(b).all(|(x, y)| std::ptr::eq(*x, *y))
}

pub(super) fn same_one(a: &Result<Option<&Made>, Stop>, b: &Result<Option<&Made>, Stop>) -> bool {
    match (a, b) {
        (Ok(x), Ok(y)) => one(*x, *y),
        (Err(x), Err(y)) => x == y,
        _ => false,
    }
}

pub(super) fn same_value(a: &Result<&Value, Stop>, b: &Result<&Value, Stop>) -> bool {
    match (a, b) {
        (Ok(x), Ok(y)) => std::ptr::eq(*x, *y),
        (Err(x), Err(y)) => x == y,
        _ => false,
    }
}

pub(super) fn same_told(a: &Result<Told, Stop>, b: &Result<Told, Stop>) -> bool {
    match (a, b) {
        (Ok(Told::Site(x)), Ok(Told::Site(y))) | (Ok(Told::NotTold(x)), Ok(Told::NotTold(y))) => std::ptr::eq(*x, *y),
        (Ok(Told::None), Ok(Told::None)) => true,
        (Err(x), Err(y)) => x == y,
        _ => false,
    }
}

pub(super) fn same_count(a: &Result<Option<Option<&Made>>, Stop>, b: &Result<Option<Option<&Made>>, Stop>) -> bool {
    match (a, b) {
        (Ok(Some(x)), Ok(Some(y))) => one(*x, *y),
        (Ok(None), Ok(None)) => true,
        (Err(x), Err(y)) => x == y,
        _ => false,
    }
}

pub(super) fn same_list(a: &Result<Option<Vec<&Made>>, Stop>, b: &Result<Option<Vec<&Made>>, Stop>) -> bool {
    match (a, b) {
        (Ok(Some(x)), Ok(Some(y))) => many(x, y),
        (Ok(None), Ok(None)) => true,
        (Err(x), Err(y)) => x == y,
        _ => false,
    }
}

pub(super) fn same_vec(a: &Result<Vec<&Made>, Stop>, b: &Result<Vec<&Made>, Stop>) -> bool {
    match (a, b) {
        (Ok(x), Ok(y)) => many(x, y),
        (Err(x), Err(y)) => x == y,
        _ => false,
    }
}

fn head() -> PathBuf {
    PathBuf::from(std::env::var_os("CARGO_MANIFEST_DIR").expect("run the tests under cargo")).join("..")
}

/// The kernel's word over one argument list, in a thread of the word's own stack, as main.rs runs it; the pairs it
/// asked.
fn run_word(args: Vec<String>) -> BTreeMap<&'static str, (u64, u64)> {
    let worker = std::thread::Builder::new()
        .stack_size(crate::STACK_BYTES)
        .spawn(move || {
            let _ = crate::work(args.into_iter().map(OsString::from).collect());
            taken()
        })
        .expect("a thread for the word");
    worker.join().expect("the word's thread")
}

fn text(v: &Value) -> &str {
    v.as_str().expect("a text")
}

/// A scratch folder of this run, empty.
fn scratch(name: &str) -> PathBuf {
    let dir = std::env::temp_dir().join(format!("assure-fastapi-index-{}-{name}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    dir
}

fn copy_tree(from: &Path, to: &Path) {
    for e in std::fs::read_dir(from).unwrap() {
        let e = e.unwrap();
        let dst = to.join(e.file_name());
        if e.file_type().unwrap().is_dir() {
            std::fs::create_dir_all(&dst).unwrap();
            copy_tree(&e.path(), &dst);
        } else {
            std::fs::copy(e.path(), &dst).unwrap();
        }
    }
}

/// The rows of a group of ci/spec whose tool is the kernel and whose arguments name the FastAPI profile.
fn fastapi_rows(group: &str) -> Vec<Value> {
    let spec = head().join("ci/spec");
    let mut ledgers = vec![spec.join(group).join("ROWS.json")];
    let legacy = spec.join("shards/legacy");
    if legacy.is_dir() {
        let prefix = format!("{group}--");
        for entry in std::fs::read_dir(legacy).unwrap() {
            let entry = entry.unwrap();
            let name = entry.file_name();
            if let Some(suffix) = name.to_str().and_then(|name| name.strip_prefix(prefix.as_str())) {
                if suffix.len() >= 4 && suffix.bytes().all(|b| b.is_ascii_digit()) {
                    ledgers.push(entry.path().join("ROWS.json"));
                }
            }
        }
    }
    ledgers.sort();
    let mut rows = Vec::new();
    for path in ledgers {
        let doc = json::parse(&std::fs::read(path).unwrap()).unwrap();
        match &doc {
            Value::Arr(a) => rows.extend(a.iter().cloned()),
            Value::Obj(_) => {
                if let Some(Value::Arr(a)) = doc.get("rows") {
                    rows.extend(a.iter().cloned());
                }
            }
            _ => {}
        }
    }
    rows.into_iter()
        .filter(|r| r.get("tool").and_then(Value::as_str) == Some("kernel"))
        .filter(|r| match r.get("args") {
            Some(Value::Arr(a)) => a.iter().any(|x| x.as_str() == Some("python/fastapi")),
            _ => false,
        })
        .collect()
}

fn add(total: &mut BTreeMap<&'static str, (u64, u64)>, got: BTreeMap<&'static str, (u64, u64)>) {
    for (k, (n, d)) in got {
        let e = total.entry(k).or_insert((0, 0));
        e.0 += n;
        e.1 += d;
    }
}

#[test]
fn every_index_answers_as_its_walk() {
    let head = head().canonicalize().unwrap();
    let mut total: BTreeMap<&'static str, (u64, u64)> = BTreeMap::new();
    let mut runs = 0;
    for group in ["kernel_pysyn", "kernel_facts_python"] {
        for (n, row) in fastapi_rows(group).iter().enumerate() {
            let work = scratch(&format!("{group}-{n}"));
            let (tree, state) = (work.join("tree"), work.join("state"));
            std::fs::create_dir_all(&tree).unwrap();
            std::fs::create_dir_all(&state).unwrap();
            let fixture = row.get("fixture").unwrap();
            if let Some(base) = fixture.get("base").and_then(Value::as_str) {
                copy_tree(&head.join("ci/spec").join(group).join("BASES").join(base), &tree);
            }
            if let Some(Value::Obj(files)) = fixture.get("overlay") {
                for (p, t) in files {
                    let dst = tree.join(p);
                    std::fs::create_dir_all(dst.parent().unwrap()).unwrap();
                    std::fs::write(dst, text(t)).unwrap();
                }
            }
            let Some(Value::Arr(args)) = row.get("args") else { panic!("a row with no arguments") };
            let args: Vec<String> = args
                .iter()
                .map(|a| {
                    text(a)
                        .replace("{{tree}}", tree.to_str().unwrap())
                        .replace("{{state}}", state.to_str().unwrap())
                        .replace("{{head}}", head.to_str().unwrap())
                })
                .collect();
            add(&mut total, run_word(args));
            runs += 1;
            let _ = std::fs::remove_dir_all(&work);
        }
    }
    // the case folders the caller laid (each a snapshot, a declaration and a pinned folder), where it names some
    let mut cases = 0;
    if let Some(dir) = std::env::var_os("FASTAPI_INDEX_CASES") {
        let mut names: Vec<PathBuf> = std::fs::read_dir(&dir).unwrap().map(|e| e.unwrap().path()).collect();
        names.sort();
        for case in names {
            let out = scratch("case");
            let args: Vec<String> = vec![
                "check".into(),
                "--profile".into(),
                "python/fastapi".into(),
                "--pinned".into(),
                case.join("pinned").to_str().unwrap().into(),
                "--snapshot".into(),
                case.join("snapshot.json").to_str().unwrap().into(),
                "--declaration".into(),
                case.join("declaration.json").to_str().unwrap().into(),
                "--out".into(),
                out.join("claims.json").to_str().unwrap().into(),
            ];
            add(&mut total, run_word(args));
            cases += 1;
            let _ = std::fs::remove_dir_all(&out);
        }
    }
    println!("fastapi index equality: rows {runs}, cases {cases}");
    for (k, (n, d)) in &total {
        println!("fastapi index equality: {k} pairs {n} differ {d}");
    }
    assert!(runs > 0, "no row of the FastAPI profile was run");
    assert!(total.values().all(|(_, d)| *d == 0), "an index answered other than its walk: {total:?}");
}
