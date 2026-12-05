//! The maker of po.schema_doc, the schema access list's document: one fact, always written, its `doc` the word
//! `snapshot`. `schemas_read`, how the snapshot's `schemas` section reads by the served reader's section gate (mod
//! access_lists, `section`): `snapshot_not_read`, `views_unknown`, `view_unreadable` (`pg_namespace` among the views
//! not read), `section_absent`, `not_list`, `row_not_object`, `column_absent` (a row without `nspname`, `nspowner`
//! or `nspacl`), `column_null` (`nspname` or `nspowner` null), `name_not_text`, `name_twice`, `no_catalog_row`, then
//! the collector's word for the side file's `schemas` item where it is not whole (mod access_lists, `LISTED`), else
//! `complete`. `search_path_read`, how the default search path reads from the snapshot's `pg_settings` section (mod
//! access_lists, `search_path`): `snapshot_not_read`, `views_unknown`, `view_unreadable`, `section_not_read`,
//! `row_not_object`, the collector's word for `pg_settings` (`SETTINGS_LISTED`), `no_row`, `twice`, `not_text`,
//! `setting_withheld`, `path_unsplit`, and where the path names `$user` the role list's words (`roles_not_read`,
//! `roles_row_not_object`, `roles_name_not_text`, `roles_name_withheld`, `roles_name_twice`, then the words of the
//! login family's `roles_whole`), else `read`.

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

use super::access_lists::{self as al, SearchPath, Section};

/// The kind this maker makes.
const KIND: &str = "po.schema_doc";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["doc", "schemas_read", "search_path_read"])?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let sidecar = super::object(&p.sidecar);
    let read = match al::section(snapshot.as_deref(), sidecar.as_deref(), &al::SCHEMAS) {
        Section::NotRead(w) => w,
        Section::Complete(_) => "complete",
    };
    let path = match al::search_path(snapshot.as_deref(), sidecar.as_deref()) {
        SearchPath::NotRead(w) => w,
        SearchPath::Read { .. } => "read",
    };
    Ok(vec![Made {
        kind: KIND.to_string(),
        status: Status::Known,
        values: vec![Value::Str("snapshot".to_string()), Value::Str(read.to_string()), Value::Str(path.to_string())],
    }])
}
