//! The maker of pd.b67p_m7_decl, step 8: the kind of ONE FACT A DOCUMENT, made for every document. `b67p_at` the one
//! literal `declaration`; `b67p_roles_read` the role list's whole word on the document, the value pd.role's maker
//! writes for `roles_read` (mod.rs, `role_list`, read from the snapshot alone), written here also where the document
//! has no fact of pd.role at all: `unread` where the snapshot is not one JSON object with no key twice or its list is
//! not shown, `no_role` where the list is shown and holds no row, `name_twice` where every role of it stands twice,
//! `row_no_name` where no row of the list has a name. It reads no declaration: where the declaration is not one JSON
//! object with no key twice (which stops pd.role's maker) this maker still writes the word the snapshot gives.

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

/// The kind this maker makes.
const KIND: &str = "pd.b67p_m7_decl";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 2] = ["b67p_at", "b67p_roles_read"];

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &OPERANDS)?;
    let p = super::input(given.input)?;
    let snap = super::snapshot(p);
    let (roles_read, _) = super::role_list(snap.as_deref());
    Ok(vec![Made {
        kind: KIND.to_string(),
        status: Status::Known,
        values: vec![Value::Str("declaration".to_string()), Value::Str(roles_read.to_string())],
    }])
}
