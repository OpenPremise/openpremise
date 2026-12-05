//! The maker of the row security group's pd.server_release: one fact a document. Every value but `major` is the value
//! the profile's one release function gives (pd/server_release.rs, `server_release`), called with the declaration's
//! members as an object and the snapshot as this file's refusing parse gives it (a null where it does not parse); the
//! built pd.server_release's word for a snapshot not read is that step's own and is not made here; `major` is the major's word by the profile's one rule
//! (pd/mod.rs, `major_word`; the server's reported major where the declaration holds none) where it is one of 14 to 18, and `outside` for any other of that rule's words. The kind's
//! operands are not those of the built pd.server_release, so this group's kind takes its own id from the one
//! constant below and has its line of the table of what is built.

use crate::json::{self, Value};
use crate::trunk::step::{Handed, PdInput, Returned};

/// The kind this maker makes: THE ONE CONSTANT to change when the paper gives the group's kind its own id.
pub const KIND: &str = "pd.rls_server_release";

/// The operands, in the kind's declared order, each with its place among the seventeen values the release function
/// returns (`major` is not taken from there).
const PLACES: [(&str, usize); 10] = [
    ("doc", 0),
    ("side_major", 4),
    ("release_int", 6),
    ("snap_release_int", 8),
    ("release_held", 9),
    ("side_major_held", 10),
    ("snap_release_held", 11),
    ("release_state", 13),
    ("side_major_state", 14),
    ("snap_release_state", 15),
];

/// The fact's values by name, from the profile's input and its declaration's members.
pub(super) fn values(p: &PdInput, decl: &[(String, Value)]) -> Vec<(&'static str, Value)> {
    let decl_v = Value::Obj(decl.to_vec());
    let snap = json::parse_unique(&p.snapshot).unwrap_or(Value::Null);
    let side = super::super::sidecar(p);
    let all = super::super::server_release::server_release(
        &decl_v,
        side.as_ref().map(|r| r.as_ref().map_err(|e| *e)),
        &snap,
        super::handed(&p.pg_hba_conf),
        super::handed(&p.postgresql_auto_conf),
        super::handed(&p.postgresql_conf),
    );
    let server = super::super::server_major(p);
    let word = super::super::major_word(Some(decl), server);
    let major = if super::super::declared_major(decl, server).is_some() { word } else { "outside" };
    let mut out: Vec<(&'static str, Value)> = vec![("major", Value::Str(major.to_string()))];
    for (name, i) in PLACES {
        out.push((name, all[i].clone()));
    }
    out
}

pub fn make(given: &Handed) -> Returned {
    super::of_kind(given, KIND)
}
