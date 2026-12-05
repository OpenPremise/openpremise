//! The maker of pd.priv5_case (PRIV-5): the document's case for the declared `default_acl_expectations`, each an
//! object of `creator` (a role of the list), `schema` (a text), `kind` (`table`) and `expected_acl` (a list of pairs
//! of a grantee, a role of the list or `PUBLIC`, and a privilege word the vendor's table, letters.rs, holds for a
//! table at the declared major; a word outside it is refused as a form, `refused`). The default lists read for one are
//! the rows of the snapshot's `default_acl` whose `defaclrole` is the creator and whose `defaclobjtype` is `r` or
//! `table`: a row whose `defaclnamespace` is null, empty, 0 or `-` holds for every schema, a row of the expectation's
//! schema for that schema alone; the pairs of their grants, EVERY letter (mod.rs, `grants`), are the list in force.
//! `witness` where that set of pairs is not the expected set, compared whole. `premise_gap` where the major is below 16 and an
//! expectation is declared. `subjects` is `absent` where the key is left out and `none` where the list is empty;
//! `decl_not_whole` where it is no list or a row is not of that form; `defaults_not_whole` where an expectation is
//! declared and the snapshot's `default_acl` is not shown, or a row of it is no object, does not send its
//! `defaclrole`, `defaclobjtype` and `defaclnamespace`, or sends a `defaclacl` not read whole.

use super::{Case, Doc};
use crate::json::Value;
use crate::trunk::step::{Handed, Returned};

const KIND: &str = "pd.priv5_case";

pub fn make(given: &Handed) -> Returned {
    super::fact(given, KIND, case)
}

fn case(d: &Doc) -> Case {
    let rows = match d.list("default_acl_expectations") {
        Err(()) => return Case::not_whole("decl_not_whole"),
        Ok(None) => return Case::whole("absent"),
        Ok(Some(r)) => r,
    };
    if rows.is_empty() {
        return Case::whole("none");
    }
    let names: Vec<&str> = d.roles.iter().map(|r| r.name.as_str()).collect();
    let snap = match &d.snap {
        Some(s) => s,
        None => return Case::not_whole("snapshot_unread"),
    };
    let dacl = match crate::pd::shown(snap, "default_acl", "pg_default_acl", &["defaclrole", "defaclnamespace", "defaclobjtype", "defaclacl"]) {
        Some(a) => a,
        None => return Case::not_whole("defaults_not_whole"),
    };
    let at = match d.letters() {
        Some(m) => m,
        None => return Case::not_whole("defaults_not_whole"),
    };
    let mut c = Case::whole("some");
    for r in rows {
        let creator = r.get("creator").and_then(Value::as_str).filter(|n| d.role(n).is_some());
        let schema = r.get("schema").and_then(Value::as_str);
        let kind = r.get("kind").and_then(Value::as_str);
        let expected = match r.get("expected_acl") {
            Some(Value::Arr(a)) => a,
            _ => return Case::not_whole("decl_not_whole"),
        };
        let (creator, schema) = match (creator, schema, kind) {
            (Some(c), Some(s), Some("table")) => (c, s),
            _ => return Case::not_whole("decl_not_whole"),
        };
        let mut want: Vec<(String, String)> = Vec::new();
        for pair in expected {
            let pair = match pair {
                Value::Arr(p) if p.len() == 2 => p,
                _ => return Case::not_whole("decl_not_whole"),
            };
            let (g, p) = match (pair[0].as_str(), pair[1].as_str()) {
                (Some(_), Some(p)) if at.table_letter(p).is_none() => return Case::not_whole("refused"),
                (Some(g), Some(p)) if g == "PUBLIC" || names.contains(&g) => (g, p),
                _ => return Case::not_whole("decl_not_whole"),
            };
            let e = (g.to_string(), p.to_string());
            if !want.contains(&e) {
                want.push(e);
            }
        }
        let mut have: Vec<(String, String)> = Vec::new();
        for row in dacl {
            let role = row.get("defaclrole").and_then(Value::as_str);
            let objtype = row.get("defaclobjtype").and_then(Value::as_str);
            let nsp = match row.get("defaclnamespace") {
                Some(v) => v,
                None => return Case::not_whole("defaults_not_whole"),
            };
            let (role, objtype) = match (role, objtype) {
                (Some(r), Some(o)) => (r, o),
                _ => return Case::not_whole("defaults_not_whole"),
            };
            if role != creator || !(objtype == "r" || objtype == "table") {
                continue;
            }
            // a row for every schema, or one of the expectation's schema; a row of another schema is not read here
            let applies = match nsp {
                Value::Null => true,
                Value::Str(s) => s.is_empty() || s == "-" || s == schema,
                Value::Int(i) => i == "0",
                _ => return Case::not_whole("defaults_not_whole"),
            };
            if !applies {
                continue;
            }
            let items = match row.get("defaclacl") {
                Some(Value::Arr(a)) => a,
                _ => return Case::not_whole("defaults_not_whole"),
            };
            match super::grants(items, &names, at) {
                Some(gs) => {
                    for g in gs {
                        let e = (g.grantee.clone(), g.privilege.to_string());
                        if !have.contains(&e) {
                            have.push(e);
                        }
                    }
                }
                None => return Case::not_whole("defaults_not_whole"),
            }
        }
        want.sort();
        have.sort();
        if want != have {
            c.witness = true;
        }
    }
    if d.major < 16 {
        c.premise_gap = true;
    }
    c
}
