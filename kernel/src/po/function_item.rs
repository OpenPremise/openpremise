//! The maker of po.function_item: one fact a row of the snapshot's `functions`, by its place in the list from 0,
//! written ONLY WHERE po.function_doc's `functions_read` is `complete` (function_read.rs); for any other word no row
//! fact is written, for any row. `schema`, `proname`, `arguments` and `owner` (the row's `proowner`) are the column's
//! text, or null where it is no text; `schema_word` says of the schema `system` (pg_catalog or information_schema),
//! `user`, `not_text`, or `withheld` where it is the collector's withheld text (mod.rs, `name_withheld`; the schema is
//! then null); `names_word` is `withheld` where any of the other three is that text (each such written null),
//! `not_text` where any is no text, else `texts`.
//! `definer_word` is `prosecdef`'s: `definer`, `invoker` or `not_boolean`. `path_word` is the function's own
//! search_path's (function_read.rs, `own_path`): `not_set`, `set`, `withheld`, `unsplit` or `config_not_list`;
//! `path_last` the last name of a path `set` with one name or more, else null. `acl_word` is `proacl`'s
//! (function_read.rs, `acl`): `null`, `listed`, `empty`, `item_unread` or `not_list`. The names of a set path are
//! po.function_path_item's, the items of a listed access list po.function_acl_item's.

use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

use super::function_read::{Functions, acl, definer_word, functions, own_path, schema_word, text};

/// The kind this maker makes.
const KIND: &str = "po.function_item";

pub fn make(given: &Handed) -> Returned {
    super::known(
        given.kinds,
        KIND,
        &[
            "index",
            "schema",
            "schema_word",
            "proname",
            "arguments",
            "owner",
            "names_word",
            "definer_word",
            "path_word",
            "path_last",
            "acl_word",
        ],
    )?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let Functions::Complete(rows) = functions(snapshot.as_deref(), super::object(&p.sidecar).as_deref()) else { return Ok(Vec::new()) };
    let value = |t: Option<&str>| t.map_or(Value::Null, |t| Value::Str(t.to_string()));
    rows.iter()
        .enumerate()
        .map(|(index, row)| {
            // a place that does not fit the operand's integer is a count of ours that cannot be
            let index = i64::try_from(index).map_err(|_| Stop)?;
            let read = [text(row, "proname"), text(row, "arguments"), text(row, "proowner")];
            // a name that is the collector's withheld text is no name: written null, and the word says withheld
            let names = read.map(|t| t.filter(|t| !super::name_withheld(t)));
            let schema = text(row, "schema");
            let schema_withheld = schema.is_some_and(super::name_withheld);
            let (path_word, path) = own_path(row);
            Ok(Made {
                kind: KIND.to_string(),
                status: Status::Known,
                values: vec![
                    Value::Int(index.to_string()),
                    value(schema.filter(|_| !schema_withheld)),
                    Value::Str(if schema_withheld { "withheld" } else { schema_word(row) }.to_string()),
                    value(names[0]),
                    value(names[1]),
                    value(names[2]),
                    Value::Str(match read {
                        _ if read.iter().flatten().any(|t| super::name_withheld(t)) => "withheld",
                        _ if read.iter().all(Option::is_some) => "texts",
                        _ => "not_text",
                    }
                    .to_string()),
                    Value::Str(definer_word(row).to_string()),
                    Value::Str(path_word.to_string()),
                    value(path.last().map(String::as_str)),
                    Value::Str(acl(row).0.to_string()),
                ],
            })
        })
        .collect()
}
