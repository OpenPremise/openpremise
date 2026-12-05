//! The reader's closed sets, set up from its pinned folder at run time: ZERO-WIDTH-KINDS (the kinds a node of valid
//! text has with no width), ERROR-FLAG (the flag whose bit makes a node an error mark), DOUBLE-HELD (the member names
//! under which the compiler holds a node an earlier key of the same parent holds, T26 c, as pairs of the parent's
//! kind, by name, and the member) and MEMBERS-UNREAD (the closed
//! set H6 holds a record's `members_unread` names to). Each is a tracked data file beside the pinned copy, read by the
//! road the pinned copy is read (a file of the folder the caller names, `std::fs::read`), never at build time. Every
//! entry is a NAME with its why, never a bare number (numbers move between releases): each kind and the flag is
//! turned into its number through the pinned copy's own `kinds` and `node_flags` tables. A setup fault is an error,
//! one line of text, before any document: a file not readable or not of its form, a name twice, a name those tables
//! do not hold, a flag that is not one bit, a `dropped_members` cache mask that covers the flag's bit (T15), a
//! DOUBLE-HELD member MEMBERS-UNREAD does not hold, a DOUBLE-HELD kind the kinds table does not hold.

use super::load::PINNED_FILE;
use crate::json::{self, Value};
use std::path::Path;

/// The four data files in the pinned folder.
pub const ZERO_WIDTH_FILE: &str = "ZERO-WIDTH-KINDS.json";
pub const ERROR_FLAG_FILE: &str = "ERROR-FLAG.json";
pub const DOUBLE_HELD_FILE: &str = "DOUBLE-HELD.json";
pub const MEMBERS_UNREAD_FILE: &str = "MEMBERS-UNREAD.json";

/// The closed sets as set up: each kind by name and number, the flag by name and bit, the two name sets.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Sets {
    zero_width: Vec<(String, usize)>,
    error_flag: (String, usize),
    double_held: Vec<(String, usize, String)>,
    members_unread: Vec<String>,
}

impl Sets {
    /// ZERO-WIDTH-KINDS, each name with its number by the pinned kinds table, in the file's order.
    pub fn zero_width_kinds(&self) -> &[(String, usize)] {
        &self.zero_width
    }
    /// ERROR-FLAG's name and its bit by the pinned node_flags table.
    pub fn error_flag(&self) -> (&str, usize) {
        (&self.error_flag.0, self.error_flag.1)
    }
    /// DOUBLE-HELD's pairs, each (the parent's kind name, its number by the pinned kinds table, the member), in the
    /// file's order.
    pub fn double_held(&self) -> &[(String, usize, String)] {
        &self.double_held
    }
    /// MEMBERS-UNREAD's names, in the file's order.
    pub fn members_unread(&self) -> &[String] {
        &self.members_unread
    }
}

/// The closed sets from the pinned folder `dir`: the pinned copy (its `kinds`, `node_flags` and `dropped_members`)
/// and the four data files beside it.
pub fn read_sets(dir: &Path) -> Result<Sets, String> {
    let head = std::fs::read(dir.join(PINNED_FILE)).map_err(|e| format!("the pinned copy {PINNED_FILE} is not readable ({e})"))?;
    let mut files = Vec::new();
    for f in [ZERO_WIDTH_FILE, ERROR_FLAG_FILE, DOUBLE_HELD_FILE, MEMBERS_UNREAD_FILE] {
        files.push(std::fs::read(dir.join(f)).map_err(|e| format!("the closed set {f} is not readable ({e})"))?);
    }
    sets_from_bytes(&head, &files[0], &files[1], &files[2], &files[3])
}

/// The closed sets from the pinned copy's bytes and the four files' bytes, in that order.
pub fn sets_from_bytes(
    head: &[u8],
    zero_width: &[u8],
    error_flag: &[u8],
    double_held: &[u8],
    members_unread: &[u8],
) -> Result<Sets, String> {
    let pin_bad = |what: &str| format!("the pinned copy is not of its form ({what})");
    let h = json::parse_unique(head).map_err(|e| pin_bad(e.reason()))?;
    let Value::Obj(hm) = &h else {
        return Err(pin_bad("not an object"));
    };
    let kinds = table(json::get(hm, "kinds")).ok_or_else(|| pin_bad("kinds"))?;
    let flags = table(json::get(hm, "node_flags")).ok_or_else(|| pin_bad("node_flags"))?;
    let masks = masks(json::get(hm, "dropped_members")).ok_or_else(|| pin_bad("dropped_members"))?;

    let mut zw = Vec::new();
    for (name, _) in entries(zero_width, "ZERO-WIDTH-KINDS", false)? {
        let k = resolve(&kinds, &name, "ZERO-WIDTH-KINDS", "kinds")?;
        zw.push((name, k));
    }

    let ef = entries(error_flag, "ERROR-FLAG", false)?;
    let [(name, _)] = ef.as_slice() else {
        return Err("the closed set ERROR-FLAG is not of its form (not one entry)".to_string());
    };
    let bit = resolve(&flags, name, "ERROR-FLAG", "node_flags")?;
    if !bit.is_power_of_two() {
        return Err(format!(
            "the closed set ERROR-FLAG names {name:?}, which is {bit} in the pinned copy's node_flags table, not one bit"
        ));
    }
    if let Some(m) = masks.iter().find(|&&m| m & bit != 0) {
        return Err(format!("the pinned copy's dropped_members mask {m} covers ERROR-FLAG's bit {name:?} ({bit})"));
    }

    let mu: Vec<String> = entries(members_unread, "MEMBERS-UNREAD", false)?.into_iter().map(|(n, _)| n).collect();
    let mut dh: Vec<(String, usize, String)> = Vec::new();
    for (kind, member) in pairs(double_held)? {
        let k = resolve(&kinds, &kind, "DOUBLE-HELD", "kinds")?;
        if !mu.contains(&member) {
            return Err(format!("the closed set DOUBLE-HELD names {member:?}, which MEMBERS-UNREAD does not hold"));
        }
        dh.push((kind, k, member));
    }
    Ok(Sets { zero_width: zw, error_flag: (name.clone(), bit), double_held: dh, members_unread: mu })
}

/// A pinned table [[number, name], ...].
fn table(v: Option<&Value>) -> Option<Vec<(usize, String)>> {
    let Some(Value::Arr(rows)) = v else {
        return None;
    };
    let mut out = Vec::new();
    for r in rows {
        let Value::Arr(p) = r else {
            return None;
        };
        let [Value::Int(n), Value::Str(s)] = p.as_slice() else {
            return None;
        };
        if n.starts_with('-') {
            return None;
        }
        out.push((n.parse().ok()?, s.clone()));
    }
    Some(out)
}

/// Every `flags_mask` of `dropped_members` (T15), each a whole number; the entries of other shapes are passed over
/// here (their form is the load's, T19).
fn masks(v: Option<&Value>) -> Option<Vec<usize>> {
    let Some(Value::Arr(es)) = v else {
        return None;
    };
    let mut out = Vec::new();
    for e in es {
        if let Value::Obj(m) = e {
            if let Some(x) = json::get(m, "flags_mask") {
                match x {
                    Value::Int(n) if !n.starts_with('-') => out.push(n.parse().ok()?),
                    _ => return None,
                }
            }
        }
    }
    Some(out)
}

/// A name to its number through a pinned table; a name the table does not hold, or holds for two numbers, is a
/// setup fault.
fn resolve(t: &[(usize, String)], name: &str, set: &str, table: &str) -> Result<usize, String> {
    let mut found: Option<usize> = None;
    for (n, s) in t {
        if s == name {
            match found {
                Some(k) if k != *n => {
                    return Err(format!("the pinned copy's {table} table holds {name:?} for two numbers"));
                }
                _ => found = Some(*n),
            }
        }
    }
    found.ok_or_else(|| format!("the closed set {set} names {name:?}, which the pinned copy's {table} table does not hold"))
}

/// DOUBLE-HELD's entries, each (the parent's kind name, the member): exactly {set, about, entries}, `set`
/// DOUBLE-HELD, `about` a text, each entry exactly {kind, member, first_key, why}, each a text not empty, no pair
/// twice.
fn pairs(b: &[u8]) -> Result<Vec<(String, String)>, String> {
    let set = "DOUBLE-HELD";
    let shape = "the closed set DOUBLE-HELD is not of its form (an entry not a kind and a member with its first key and its why)";
    let v = json::parse_unique(b).map_err(|e| format!("the closed set {set} is not of its form ({})", e.reason()))?;
    let Value::Obj(m) = &v else {
        return Err(format!("the closed set {set} is not of its form (not an object)"));
    };
    if m.len() != 3 || !["set", "about", "entries"].iter().all(|k| json::get(m, k).is_some()) {
        return Err(format!("the closed set {set} is not of its form (not exactly set, about and entries)"));
    }
    if json::get(m, "set").and_then(|x| x.as_str()) != Some(set) {
        return Err(format!("the closed set {set} is not of its form (its set is not {set})"));
    }
    if json::get(m, "about").and_then(|x| x.as_str()).is_none() {
        return Err(format!("the closed set {set} is not of its form (about)"));
    }
    let Some(Value::Arr(es)) = json::get(m, "entries") else {
        return Err(format!("the closed set {set} is not of its form (entries)"));
    };
    let want = ["kind", "member", "first_key", "why"];
    let mut out: Vec<(String, String)> = Vec::new();
    for e in es {
        let Value::Obj(em) = e else {
            return Err(shape.to_string());
        };
        let text = |k: &str| json::get(em, k).and_then(|x| x.as_str()).filter(|s| !s.is_empty());
        if em.len() != want.len() || !want.iter().all(|k| text(k).is_some()) {
            return Err(shape.to_string());
        }
        let pair = (text("kind").unwrap_or_default().to_string(), text("member").unwrap_or_default().to_string());
        if out.contains(&pair) {
            return Err(format!("the closed set {set} names the pair ({:?}, {:?}) twice", pair.0, pair.1));
        }
        out.push(pair);
    }
    Ok(out)
}

/// A data file's entries, each (name, first key where `keyed`): exactly {set, about, entries}, `set` the file's own
/// name, `about` a text, each entry exactly {name, why} (or {name, first_key, why} where `keyed`), each a text not
/// empty, no name twice.
fn entries(b: &[u8], set: &str, keyed: bool) -> Result<Vec<(String, String)>, String> {
    let bad = |what: &str| format!("the closed set {set} is not of its form ({what})");
    let v = json::parse_unique(b).map_err(|e| bad(e.reason()))?;
    let Value::Obj(m) = &v else {
        return Err(bad("not an object"));
    };
    if m.len() != 3 || !["set", "about", "entries"].iter().all(|k| json::get(m, k).is_some()) {
        return Err(bad("not exactly set, about and entries"));
    }
    if json::get(m, "set").and_then(|x| x.as_str()) != Some(set) {
        return Err(bad(&format!("its set is not {set}")));
    }
    if json::get(m, "about").and_then(|x| x.as_str()).is_none() {
        return Err(bad("about"));
    }
    let Some(Value::Arr(es)) = json::get(m, "entries") else {
        return Err(bad("entries"));
    };
    let shape = if keyed { "an entry not a name with its first key and its why" } else { "an entry not a name with its why" };
    let want: &[&str] = if keyed { &["name", "first_key", "why"] } else { &["name", "why"] };
    let mut out: Vec<(String, String)> = Vec::new();
    for e in es {
        let text = |k: &str| match e {
            Value::Obj(em) => json::get(em, k).and_then(|x| x.as_str()).filter(|s| !s.is_empty()),
            _ => None,
        };
        let Value::Obj(em) = e else {
            return Err(bad(shape));
        };
        if em.len() != want.len() || !want.iter().all(|k| text(k).is_some()) {
            return Err(bad(shape));
        }
        let name = text("name").unwrap_or_default().to_string();
        if out.iter().any(|(n, _)| *n == name) {
            return Err(format!("the closed set {set} names {name:?} twice"));
        }
        out.push((name, text("first_key").unwrap_or_default().to_string()));
    }
    Ok(out)
}
