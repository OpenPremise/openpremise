//! The kernel word `js-read --snapshot PATH --pinned DIR [--goals FILE] --bounds FILE --out PATH`: the document
//! loaded against the pinned copy in DIR, the reading taken with a goal function and the six bounds the bounds file
//! gives, and the reading written to PATH in form 0. TWO ROADS: with `--goals`, the PLANTED road, the goal function
//! the goals file plants (whatever data files stand in DIR), and the reading is exactly as before; with no
//! `--goals`, the COMPUTED road, the goal function computed (goal.rs) from the data files DIR's MANIFEST.json holds
//! by sha256 (a file named there absent, or of another sum, is a setup fault of its own line), and the reading carries
//! one member more, `goals` {road: "computed", files: {name: sha256}}, built from that one loaded manifest here. A load refusal, the document's own stop line
//! and the reading's own stop are the reading's stop, WRITTEN, exit 0. Exit 2, one stderr line and no PATH, only
//! for the word's own usage and setup faults: a flag unknown, given twice, without its value or missing; a file
//! absent or unreadable; the pinned copy, the goals file or the bounds file not of its form; PATH already there; PATH
//! not writable.
//!
//! The goals file: one JSON object, `cases` [{"path": B64, "case": "outsideText" | "twoTrees", "c": TEXT}, ...] (no
//! path twice) and an optional text `planted`; the goal function gives each path named its case, every other path
//! none. The bounds file: one JSON object of exactly the six bounds by TsIngest's names, each a whole number.

use super::goal::{self, GoalOutcome};
use super::listing::{self, CaseArg, GoalCase};
use super::load::{self, Bounds, Input, Loaded};
use crate::base64;
use crate::json::{self, Value};
use crate::k1::Fail;
use std::ffi::OsString;
use std::path::PathBuf;

const CMD: &str = "js-read";

fn usage(reason: &str) -> Fail {
    Fail(format!(
        "{CMD}: usage: {reason} (assure-kernel {CMD} --snapshot PATH --pinned DIR [--goals FILE] --bounds FILE --out PATH)"
    ))
}

fn setup(doc: &str, reason: &str) -> Fail {
    Fail(format!("{CMD}: {doc}: {reason}"))
}

/// The bounds file's six bounds.
fn bounds_of(b: &[u8]) -> Option<Bounds> {
    let v = json::parse_unique(b).ok()?;
    let Value::Obj(m) = &v else {
        return None;
    };
    const NAMES: [&str; 6] = ["pathBytes", "fileBytes", "treeDepth", "jsonDepth", "fileCount", "totalBytes"];
    if m.len() != NAMES.len() {
        return None;
    }
    let n = |k: &str| match json::get(m, k)? {
        Value::Int(s) if !s.starts_with('-') => s.parse::<usize>().ok(),
        _ => None,
    };
    Some(Bounds {
        path_bytes: n("pathBytes")?,
        file_bytes: n("fileBytes")?,
        tree_depth: n("treeDepth")?,
        json_depth: n("jsonDepth")?,
        file_count: n("fileCount")?,
        total_bytes: n("totalBytes")?,
    })
}

/// The goals file's cases, by path bytes.
fn goals_of(b: &[u8]) -> Option<Vec<(Vec<u8>, GoalCase)>> {
    let v = json::parse_unique(b).ok()?;
    let Value::Obj(m) = &v else {
        return None;
    };
    if !m.iter().all(|(k, x)| k == "cases" || (k == "planted" && x.as_str().is_some())) {
        return None;
    }
    let Some(Value::Arr(cs)) = json::get(m, "cases") else {
        return None;
    };
    let mut out: Vec<(Vec<u8>, GoalCase)> = Vec::new();
    for c in cs {
        let Value::Obj(cm) = c else {
            return None;
        };
        if cm.len() != 3 {
            return None;
        }
        let path = base64::decode(json::get(cm, "path")?.as_str()?)?;
        let arg = CaseArg::Text(json::get(cm, "c")?.as_str()?.to_string());
        let case = match json::get(cm, "case")?.as_str()? {
            "outsideText" => GoalCase::OutsideText(arg),
            "twoTrees" => GoalCase::TwoTrees(arg),
            _ => return None,
        };
        if out.iter().any(|(p, _)| *p == path) {
            return None;
        }
        out.push((path, case));
    }
    Some(out)
}

/// The two roads.
enum Road {
    Planted(Vec<(Vec<u8>, GoalCase)>),
    Computed(goal::Tables),
}

/// The computed road's reading in form 0 with its `goals` member, from the load by lines: the goal function over the
/// finder facts the load handed over (one per entry, in the input's order), each path's case found by a binary search
/// of the decided goals (in the input's path order), never by a pass over all of them.
pub fn computed_bytes(loaded: Loaded, facts: &[load::FirstFacts], t: &goal::Tables) -> Vec<u8> {
    let mut member = listing::GoalsMember::new(t.files.clone());
    let reading = match loaded {
        Loaded::Stop(s) => listing::Reading::Stop(s),
        Loaded::Input(i) => {
            let (decided, m) = goal::computed_from_facts(&i, facts, t);
            member = m;
            let goal = |_: &Input, p: &[u8]| match decided.binary_search_by(|(q, _)| q.as_slice().cmp(p)) {
                Ok(k) => match &decided[k].1 {
                    GoalOutcome::Case(c) => Some(c.clone()),
                    _ => None,
                },
                Err(_) => None,
            };
            listing::reading(&goal, &i)
        }
    };
    listing::form0_with(&reading, Some(&member))
}

/// The word.
pub fn run(mut it: std::vec::IntoIter<OsString>) -> Result<(), Fail> {
    let mut slots: [(&str, Option<PathBuf>); 5] =
        [("--snapshot", None), ("--pinned", None), ("--goals", None), ("--bounds", None), ("--out", None)];
    while let Some(flag) = it.next() {
        let Some(slot) = slots.iter_mut().find(|(n, _)| flag.to_str() == Some(*n)) else {
            return Err(usage("an unknown flag"));
        };
        if slot.1.is_some() {
            return Err(usage("a flag given twice"));
        }
        match it.next() {
            Some(v) => slot.1 = Some(PathBuf::from(v)),
            None => return Err(usage("a flag without its value")),
        }
    }
    let [(_, Some(snapshot)), (_, Some(dir)), (_, goals), (_, Some(bounds)), (_, Some(out))] = slots else {
        return Err(usage("--snapshot, --pinned, --bounds and --out are required"));
    };
    if std::fs::symlink_metadata(&out).is_ok() {
        return Err(setup("out", "already exists"));
    }
    // the snapshot: one open file, a regular file (a pipe or a folder is a setup fault before the first pass)
    let mut doc = std::fs::File::open(&snapshot).map_err(|_| setup("snapshot", "unreadable"))?;
    if !doc.metadata().map_err(|_| setup("snapshot", "unreadable"))?.is_file() {
        return Err(setup("snapshot", "not a regular file"));
    }
    let pinned = load::read_pinned(&dir).map_err(|e| setup("pinned", &e))?;
    // the road: the planted goals file, or the tables the manifest holds
    let road = match &goals {
        Some(goals) => {
            let gb = std::fs::read(goals).map_err(|_| setup("goals", "unreadable"))?;
            Road::Planted(goals_of(&gb).ok_or_else(|| setup("goals", "not of its form"))?)
        }
        None => Road::Computed(goal::read_tables(&dir, &pinned).map_err(|e| setup("pinned", &e))?),
    };
    let bb = std::fs::read(&bounds).map_err(|_| setup("bounds", "unreadable"))?;
    let bounds = bounds_of(&bb).ok_or_else(|| setup("bounds", "not of its form"))?;
    let tables = match &road {
        Road::Planted(_) => None,
        Road::Computed(t) => Some(t),
    };
    let (loaded, facts) =
        load::load_lines(&mut doc, &pinned, tables, bounds).map_err(|_| setup("snapshot", "unreadable"))?;
    // the one place the reading is assembled: the member from the one loaded manifest, on the computed road only,
    // and read back before it is written (a computed reading without it, or a planted one with it, is refused)
    let held = match &road {
        Road::Planted(_) => None,
        Road::Computed(t) => Some(t.files.as_slice()),
    };
    let bytes = match &road {
        Road::Planted(cases) => {
            let reading = match loaded {
                Loaded::Stop(s) => listing::Reading::Stop(s),
                Loaded::Input(i) => {
                    let goal = |_: &Input, p: &[u8]| cases.iter().find(|(q, _)| q == p).map(|(_, c)| c.clone());
                    listing::reading(&goal, &i)
                }
            };
            listing::form0(&reading)
        }
        Road::Computed(t) => computed_bytes(loaded, &facts, t),
    };
    goal::read_back(&bytes, held).map_err(|e| setup("out", &e))?;
    let want = if held.is_some() { goal::Road::Computed } else { goal::Road::Planted };
    if goal::read_back(&bytes, held) != Ok(want) {
        return Err(setup("out", "the reading's road is not the road it was made on"));
    }
    let mut tmp = out.as_os_str().to_os_string();
    tmp.push(".tmp");
    let tmp = PathBuf::from(tmp);
    if std::fs::write(&tmp, bytes).and_then(|_| std::fs::rename(&tmp, &out)).is_err() {
        let _ = std::fs::remove_file(&tmp);
        return Err(setup("out", "cannot be written"));
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn bounds_file() {
        let b = br#"{"fileBytes": 1048576, "fileCount": 64, "jsonDepth": 64, "pathBytes": 64, "totalBytes": 268435456, "treeDepth": 64}"#;
        let x = bounds_of(b).unwrap();
        assert_eq!((x.path_bytes, x.file_bytes, x.tree_depth, x.json_depth, x.file_count, x.total_bytes), (64, 1 << 20, 64, 64, 64, 1 << 28));
        assert!(bounds_of(br#"{"fileBytes": 1}"#).is_none());
        assert!(bounds_of(br#"{"fileBytes": -1, "fileCount": 64, "jsonDepth": 64, "pathBytes": 64, "totalBytes": 2, "treeDepth": 64}"#).is_none());
    }

    #[test]
    fn goals_file() {
        let g = br#"{"planted": "p", "cases": [{"path": "YS5qcw==", "case": "twoTrees", "c": "k"}]}"#;
        assert_eq!(goals_of(g).unwrap(), vec![(b"a.js".to_vec(), GoalCase::TwoTrees("k".into()))]);
        assert!(goals_of(br#"{"cases": [{"path": "YS5qcw==", "case": "x", "c": "k"}]}"#).is_none());
        let twice = br#"{"cases": [{"path": "YS5qcw==", "case": "twoTrees", "c": "k"}, {"path": "YS5qcw==", "case": "outsideText", "c": "k"}]}"#;
        assert!(goals_of(twice).is_none());
        assert_eq!(goals_of(br#"{"cases": []}"#).unwrap(), vec![]);
    }
}
