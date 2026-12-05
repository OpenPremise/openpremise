//! The maker of pd.b67p_m7_roster, step 5: one fact a name of our pinned roster at the declared major (PG-M7-<major>),
//! the roster file the profile's input hands (trunk/step.rs, `roster`; the entry holds its bytes to their sha256).
//! The major is the major's word by the one rule (mod.rs, `major_word`: the declaration's `major`, or the server's
//! reported major where the declaration holds none) where it is one of the five majors 14 to 18;
//! where its major's word is any other of the ten, no fact is made (no roster is read for `outside`, `not_a_major`,
//! `not_integer` or `absent`). After the roster file is tested, a declaration that is not one JSON object with no key
//! twice is the plain stop (mod.rs, `declaration`). The file is ours: one
//! object whose `majors` is an object holding, for the declared major, a list of distinct texts. A file of another form
//! is a fault of ours, and the maker stops on it.

use crate::json::{self, Value};
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

/// The kind this maker makes.
const KIND: &str = "pd.b67p_m7_roster";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["name"])?;
    let p = super::input(given.input)?;
    let roster = match json::parse_unique(&p.roster) {
        Ok(Value::Obj(m)) => m,
        _ => return Err(Stop),
    };
    let majors = match json::get(&roster, "majors") {
        Some(Value::Obj(m)) => m,
        _ => return Err(Stop),
    };
    let major = match super::declared_major(&super::declaration(p)?, super::server_major(p)) {
        Some(m) => m,
        None => return Ok(Vec::new()),
    };
    let names = json::get(majors, major).and_then(super::texts).ok_or(Stop)?;
    let mut made: Vec<Made> = Vec::new();
    for (i, n) in names.iter().enumerate() {
        if names[..i].contains(n) {
            return Err(Stop);
        }
        made.push(Made { kind: KIND.to_string(), status: Status::Known, values: vec![Value::Str(n.to_string())] });
    }
    Ok(made)
}
