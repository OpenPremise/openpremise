//! The maker of po.relation_base, step 12: one fact for each base of each view's or materialized view's row of the
//! snapshot's `objects` list whose `bases_word` is `listed` (relation.rs, `bases_read`), the rows in the list's
//! order and each row's bases in theirs. A view's bases are read as the served reader takes them
//! (derive_observed.py `base_keys`, `bases_of`): from `base_relations` where the row has that key, each base a
//! schema and a name; from `base_tables` else, each base a bare name. From any other row no fact: po.relation's
//! `bases_word` says why (`relations_not_read`, `item_not_text`, `not_list`, `null`, `absent`, `empty`,
//! `on_relation`, `row_not_object`). `relation` is the row's place in `objects`, from 0, the `index` of its
//! po.relation fact; `index` the base's place in its list, from 0; `schema` the base's schema (null for a bare name
//! of `base_tables`); `relname` its name; `from_word` the member it was read from; `objects_word` the document's word
//! (relation.rs, `objects_word`), the same on every fact. Names are exact: no letter case is folded and nothing is
//! trimmed. A BASE WHOSE SCHEMA OR NAME IS THE COLLECTOR'S WITHHELD TEXT (mod.rs, `name_withheld`) names no relation:
//! its `from_word` is `withheld`, its `schema` null and its `relname` the empty text, so no match rests on it.

use super::Node;
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

/// The kind this maker makes.
const KIND: &str = "po.relation_base";

/// The kind's operands, in their order.
pub(super) const OPERANDS: [&str; 6] = ["relation", "index", "schema", "relname", "from_word", "objects_word"];

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &OPERANDS)?;
    let p = super::input(given.input)?;
    let snapshot = super::object(&p.snapshot);
    let sidecar = super::object(&p.sidecar);
    let word = super::relation::objects_word(snapshot.as_deref(), sidecar.as_deref());
    let rows = super::relation::objects(snapshot.as_deref()).unwrap_or(&[]);
    let mut made: Vec<Made> = Vec::new();
    for (place, row) in rows.iter().enumerate() {
        let Node::Obj(m) = row else { continue };
        let ("listed", bases) = super::relation::bases_read(m) else { continue };
        // a place that does not fit the operand's integer is a count of ours that cannot be
        let relation = i64::try_from(place).map_err(|_| Stop)?;
        for (index, (schema, relname, from)) in bases.iter().enumerate() {
            let index = i64::try_from(index).map_err(|_| Stop)?;
            let withheld = super::name_withheld(relname) || schema.is_some_and(super::name_withheld);
            let (schema, relname, from) = if withheld { (&None, &"", &"withheld") } else { (schema, relname, from) };
            made.push(Made {
                kind: KIND.to_string(),
                status: Status::Known,
                values: vec![
                    Value::Int(relation.to_string()),
                    Value::Int(index.to_string()),
                    schema.map_or(Value::Null, |s| Value::Str(s.to_string())),
                    Value::Str(relname.to_string()),
                    Value::Str(from.to_string()),
                    Value::Str(word.to_string()),
                ],
            });
        }
    }
    Ok(made)
}
