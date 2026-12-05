//! F7, stdhttp.response_write: one fact for each write to the client in D's own nodes: a syn.call whose callee is
//! `self.<w>` with `<w>` a T-WRITERS name of via `method`; a call of any method on `self.wfile`; or a call of any
//! method on a name D binds once, by a plain assignment `<n> = self.wfile`, before the call. `index` is the index of
//! the innermost statement of D holding the call; `write_status` the integer constant of the first positional
//! argument or keyword `code` where the writer takes a status. An F9 of the class list (owner handler) for the
//! writer's name on C or a read base withholds the whole fact (`release-method-overridden`, met_by the F9). The
//! writes one call deep in a known, plain pre-guard helper's own nodes are written at the index of D's statement
//! holding the helper's call. Stops: those of the folder (mod.rs).

use super::dispatch_branch::{self, Disp, OVERRIDDEN};
use super::{Draft, Facts, GapOn, Place, finish, gap, int, not_known, str_v};
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Stop};

pub const KIND: &str = "stdhttp.response_write";
const F9: &str = "stdhttp.release_name_override";

/// One write of D.
pub(super) struct Write<'a> {
    pub call: &'a Made,
    pub node: i64,
    pub index: i64,
    pub writer: String,
    pub status: Option<i64>,
    pub via: String,
    /// The F9 that makes the writer's meaning the class's own.
    pub f9: Option<&'a Made>,
    /// The owner search for the writer not told: whose the writer's meaning is, is not read.
    pub owner_not_told: bool,
}

/// The F9 (owner handler) of a name on C or a class C's written bases reach in the read set, where the owner search
/// finds it (`owner_of`); none where it finds none or the owner is not told.
pub(super) fn f9_of<'a>(facts: &Facts<'a>, d: &Disp, name: &str) -> Result<Option<&'a Made>, Stop> {
    Ok(match super::owner_of(facts, d, name)? {
        super::Owner::Found(f) => Some(f),
        _ => None,
    })
}

/// Whether the owner search for a name on C is not told: an unread base, or a fact it reads not known, on the way.
pub(super) fn owner_not_told(facts: &Facts, d: &Disp, name: &str) -> Result<bool, Stop> {
    Ok(matches!(super::owner_of(facts, d, name)?, super::Owner::NotTold))
}

/// The integer constant of a call's first positional argument or keyword `code`: the literal fact of type int at the
/// argument's node with no sign written before it (`sign_written` `none`); a number written with a sign (`+200`,
/// `-0`) is a unary operation and no constant, and a literal whose sign is not told (null) is not read: none.
pub(super) fn status_of(facts: &Facts, d: &Disp, call: &Made) -> Result<Option<i64>, Stop> {
    let cid = facts.id(call)?;
    for a in facts.of("syn.call_argument") {
        if facts.s(a, "call")? != Some(cid.as_str()) {
            continue;
        }
        let at = (facts.i(a, "position")? == Some(0) && facts.s(a, "keyword")?.is_none()) || facts.s(a, "keyword")? == Some("code");
        if !at {
            continue;
        }
        let n = facts.i(a, "node")?.unwrap_or(-1);
        if let Some(l) = d.ix.of(n, "syn.literal") {
            if facts.s(l, "literal_type")? == Some("int") && facts.s(l, "sign_written")? == Some("none") {
                return facts.i(l, "value_int");
            }
        }
        return Ok(None);
    }
    Ok(None)
}

/// The names a definition binds once by a plain assignment `<n> = self.wfile`, each with its binding's node.
fn wfile_aliases(facts: &Facts, d: &Disp, def: &Made) -> Result<Vec<(String, i64)>, Stop> {
    let scope = facts.s(def, "opens")?;
    let mut out = Vec::new();
    let mut counts: std::collections::BTreeMap<String, i64> = std::collections::BTreeMap::new();
    for b in facts.of("syn.binding") {
        if scope.is_some() && facts.s(b, "scope")? == scope {
            *counts.entry(facts.s(b, "name")?.unwrap_or("").to_string()).or_default() += 1;
        }
    }
    for b in facts.of("syn.binding") {
        if scope.is_none() || facts.s(b, "scope")? != scope || facts.s(b, "construct")? != Some("assign") {
            continue;
        }
        let name = facts.s(b, "name")?.unwrap_or("").to_string();
        if counts.get(&name) != Some(&1) {
            continue;
        }
        let Some(st) = facts.by_id("syn.statement", facts.s(b, "statement")?.unwrap_or(""))? else { continue };
        if facts.s(st, "statement_class")? != Some("Assign") {
            continue;
        }
        let st_node = facts.i(st, "node")?.unwrap_or(-1);
        let Some(ssp) = dispatch_branch::span_of(facts, st)? else { continue };
        let bn = facts.i(b, "node")?.unwrap_or(-1);
        // the value: a load of `self.wfile` that ends where the statement ends, after the one target
        let mut plain = false;
        for r in facts.of("syn.reference") {
            if facts.s(r, "path")? != Some(d.path.as_str()) {
                continue;
            }
            let rn = facts.i(r, "node")?.unwrap_or(-1);
            if rn <= bn || rn <= st_node {
                continue;
            }
            let Some(rs) = dispatch_branch::span_of(facts, r)? else { continue };
            if ssp.holds(&rs) && (rs.2, rs.3) == (ssp.2, ssp.3) && facts.s(r, "dotted")? == Some("self.wfile") && facts.s(r, "context")? == Some("load") {
                plain = true;
            }
        }
        // one target only: no other binding by the statement
        let mut targets = 0;
        for b2 in facts.of("syn.binding") {
            if facts.s(b2, "statement")? == facts.s(b, "statement")? {
                targets += 1;
            }
        }
        if plain && targets == 1 {
            out.push((name, bn));
        }
    }
    Ok(out)
}

/// The writes of D's own nodes, and one call deep in a known, plain pre-guard helper's own nodes (at the index of
/// D's statement holding the helper's call; a node reached from two helper calls at the first), in source order.
pub(super) fn writes<'a>(facts: &Facts<'a>, given: &Handed, d: &Disp<'a>) -> Result<Vec<Write<'a>>, Stop> {
    let p = dispatch_branch::py(given)?;
    let table = dispatch_branch::writers(p)?;
    let mut out: Vec<Write> = Vec::new();
    let mut lots: Vec<(Vec<&Made>, Vec<(String, i64)>, Option<i64>)> = vec![(d.calls(facts)?, wfile_aliases(facts, d, d.d)?, None)];
    for h in super::pre_guard_helper::helpers(facts, d)? {
        if super::pre_guard_helper::plain(facts, &h)? {
            lots.push((super::pre_guard_helper::calls_of(facts, h.def)?, wfile_aliases(facts, d, h.def)?, Some(h.index)));
        }
    }
    for (calls, aliases, at) in lots {
        for c in calls {
            if facts.s(c, "callee_form")? != Some("attribute_chain") {
                continue;
            }
            let node = facts.i(c, "node")?.unwrap_or(-1);
            if out.iter().any(|w| std::ptr::eq(w.call, c)) {
                continue;
            }
            let receiver = facts.s(c, "receiver")?;
            let last = facts.s(c, "last")?.unwrap_or("");
            let (writer, via) = if receiver == Some("self") && facts.i(c, "parts")? == Some(2) {
                match table.get(last) {
                    Some((_, via)) if via == "method" => (last.to_string(), via.clone()),
                    _ => continue,
                }
            } else if receiver == Some("self.wfile") && facts.i(c, "parts")? == Some(3) {
                ("wfile".to_string(), "wfile".to_string())
            } else if facts.s(c, "receiver_form")? == Some("name")
                && facts.i(c, "parts")? == Some(2)
                && aliases.iter().any(|(n, bn)| Some(n.as_str()) == receiver && *bn < node)
            {
                ("wfile".to_string(), "wfile".to_string())
            } else {
                continue;
            };
            let takes = table.get(&writer).is_some_and(|(t, _)| *t);
            let status = if takes { status_of(facts, d, c)? } else { None };
            let index = match at {
                Some(i) => i,
                None => match d.index_of_call(facts, c)? {
                    Some(i) => i,
                    None => continue,
                },
            };
            let f9 = f9_of(facts, d, &writer)?;
            let owner_not_told = f9.is_none() && owner_not_told(facts, d, &writer)?;
            out.push(Write { call: c, node, index, writer, status, via, f9, owner_not_told });
        }
    }
    Ok(out)
}

pub fn make(given: &Handed) -> Returned {
    let facts = Facts::new(given);
    let mut drafts = Vec::new();
    for d in dispatch_branch::dispatchers(&facts, given)? {
        for w in writes(&facts, given, &d)? {
            let mut values = Place::of(&facts, w.call)?.values();
            values.extend([
                ("function", str_v(&d.d_id)),
                ("index", int(w.index)),
                ("writer", str_v(&w.writer)),
                ("write_status", w.status.map_or(Value::Null, int)),
                ("via", str_v(&w.via)),
            ]);
            let mut draft = Draft::known(KIND, values);
            if let Some(f9) = w.f9 {
                let id = super::draft_id(facts.kinds, &draft)?;
                not_known(facts.kinds, &mut draft, "unsupported")?;
                drafts.push(gap(
                    facts.kinds,
                    GapOn {
                        construct: OVERRIDDEN,
                        at: Place::of(&facts, f9)?,
                        withholds_kind: KIND,
                        withholds_path: str_v(&d.path),
                        withholds_fact: id,
                        withholds_field: None,
                        met_by: Some((F9, facts.id(f9)?)),
                        reason: "unsupported",
                    },
                )?);
            }
            // the writer's owner not told: the write is not known whole, under the construct of a file not read whole
            if w.f9.is_none() && w.owner_not_told {
                let id = super::draft_id(facts.kinds, &draft)?;
                not_known(facts.kinds, &mut draft, "unread")?;
                drafts.push(gap(
                    facts.kinds,
                    GapOn {
                        construct: super::LISTING_NOT_READ,
                        at: Place::of(&facts, w.call)?,
                        withholds_kind: KIND,
                        withholds_path: str_v(&d.path),
                        withholds_fact: id,
                        withholds_field: None,
                        met_by: None,
                        reason: "unread",
                    },
                )?);
            }
            drafts.push(draft);
        }
    }
    finish(facts.kinds, drafts)
}
