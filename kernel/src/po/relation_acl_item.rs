//! The maker of po.relation_acl_item, step 11: one fact for each item of the access list of each relation row read
//! whole, the rows in the list's order and each row's items in theirs, cut as po.schema_acl_item cuts a schema's
//! list. A row is read whole where the snapshot reads as a JSON object and holds `objects` as a list, the row is an
//! object, its `schema` and `relname` are texts whose pair no other row holds, and its `relacl` is a list of one or
//! more texts every one of which the access item's grammar reads (mod.rs, `access_item`). From any other row, and
//! from every item of a list one of whose items is not read (an item cut at its equals sign, fixed text in an
//! item's place), no fact: po.relation's `acl_word` says which (`key_twice` and `name_not_text` for the rows skipped
//! by their names, so that no skipped row's list reads whole). `relation` is the row's place in `objects`, from 0,
//! the `index` of its po.relation fact; `index` the item's place in `relacl`, from 0; `select` whether the item's
//! PRIVILEGES hold the letter `r`; `to_all` whether its GRANTEE is the empty text; `objects_word` the document's word
//! (relation.rs, `objects_word`), the same on every fact.

use super::Node;
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

/// The kind this maker makes.
const KIND: &str = "po.relation_acl_item";

/// The kind's operands, in their order.
pub(super) const OPERANDS: [&str; 5] = ["relation", "index", "select", "to_all", "objects_word"];

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &OPERANDS)?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let sidecar = super::object(&p.sidecar);
    let word = super::relation::objects_word(snapshot.as_deref(), sidecar.as_deref());
    let rows = super::relation::objects(snapshot.as_deref()).unwrap_or(&[]);
    let key = |row: &Node| -> Option<(String, String)> {
        let schema = row.get("schema")?.as_str()?;
        let relname = row.get("relname")?.as_str()?;
        Some((schema.to_string(), relname.to_string()))
    };
    let keys: Vec<Option<(String, String)>> = rows.iter().map(key).collect();
    let mut made: Vec<Made> = Vec::new();
    for (place, (row, k)) in rows.iter().zip(&keys).enumerate() {
        match k {
            Some(k) if keys.iter().filter(|o| o.as_ref() == Some(k)).count() == 1 => {}
            _ => continue,
        }
        let items = match row.get("relacl") {
            Some(acl) if super::acl_read(acl).is_some_and(|i| !i.is_empty()) => match acl {
                Node::Arr(a) => a,
                _ => continue,
            },
            _ => continue,
        };
        // a place that does not fit the operand's integer is a count of ours that cannot be
        let relation = i64::try_from(place).map_err(|_| Stop)?;
        for (index, item) in items.iter().enumerate() {
            let index = i64::try_from(index).map_err(|_| Stop)?;
            let (select, to_all) = item.as_str().and_then(select_item).ok_or(Stop)?;
            made.push(Made {
                kind: KIND.to_string(),
                status: Status::Known,
                values: vec![
                    Value::Int(relation.to_string()),
                    Value::Int(index.to_string()),
                    Value::Bool(select),
                    Value::Bool(to_all),
                    Value::Str(word.to_string()),
                ],
            });
        }
    }
    Ok(made)
}

/// An item the access item's grammar reads: (whether its PRIVILEGES hold the letter `r`, whether its GRANTEE is the
/// empty text); none where the grammar does not read it. The grammar holds exactly one `=` before exactly one `/`,
/// so PRIVILEGES is the text between them.
fn select_item(item: &str) -> Option<(bool, bool)> {
    let (_, to_all) = super::access_item(item)?;
    let (_, rest) = item.split_once('=')?;
    let (privileges, _) = rest.split_once('/')?;
    Some((privileges.contains('r'), to_all))
}
