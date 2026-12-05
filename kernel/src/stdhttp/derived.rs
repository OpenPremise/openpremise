//! The four rules every derived kind's join uses (the derived kinds list's paper, KINDS-ON-PAPER.txt, "THE FOUR
//! RULES EVERY JOIN USES"), over the facts the steps before made, read by kind and by operand name through the
//! checked list: COPY k.o by key, MEMBERSHIP k by key, a kind no unit makes (its operand null, written by the
//! callers), and the state fact. A derived maker reads no source, walks no tree and writes no gap: a derived operand
//! a gap covers is null, and the gap is the base group's. Every id joined on is the one id function's, so a base
//! fact's reference and a fact's id are compared by what they name.
//!
//! A group "not handed" (the paper's null) does not arise inside the kernel: a derived step is called only where
//! every step it reads is called (the driver's rule (iii) refuses the table otherwise), so every base group's facts
//! stand in `made` as its makers wrote them. Stops: those of the folder (mod.rs).

use std::collections::{BTreeMap, BTreeSet};

use super::{Draft, Facts, kind_decl};
use crate::eval::kinds::Sort;
use crate::json::{self, Value};
use crate::trunk::step::{Handed, Made, Status, Stop};

pub const DA: &str = "stdhttp.declared_app";
pub const HC: &str = "stdhttp.handler_class";
pub const DB: &str = "stdhttp.dispatch_branch";
pub const BAP: &str = "stdhttp.branch_answer_path";
pub const MCJ: &str = "stdhttp.method_call_join";

/// The facts made before a derived step, with each fact's id (but a gap's) by the one id function, and the gap
/// facts of the one gap kind.
pub(super) struct Doc<'a> {
    pub facts: Facts<'a>,
    whole_withheld: BTreeSet<&'a str>,
    field_withheld: BTreeMap<&'a str, BTreeSet<&'a str>>,
    kind_withheld_whole: BTreeSet<&'a str>,
    kind_withheld_any: BTreeSet<&'a str>,
    constructs: BTreeSet<&'a str>,
    construct_on_fact: BTreeMap<&'a str, BTreeSet<&'a str>>,
    input_withheld_da: bool,
}

/// Two values equal as JSON values.
pub(super) fn same(a: &Value, b: &Value) -> bool {
    json::ordered(a) == json::ordered(b)
}

pub(super) fn text(s: &str) -> Value {
    Value::Str(s.to_string())
}

pub(super) fn int(n: i64) -> Value {
    Value::Int(n.to_string())
}

fn is_null(v: &Value) -> bool {
    matches!(v, Value::Null)
}

impl<'a> Doc<'a> {
    pub fn new(given: &'a Handed) -> Result<Doc<'a>, Stop> {
        let facts = Facts::new(given);
        let gap_kind = super::gap_kind(given.kinds)?;
        let mut whole_withheld: BTreeSet<&'a str> = BTreeSet::new();
        let mut field_withheld: BTreeMap<&'a str, BTreeSet<&'a str>> = BTreeMap::new();
        let mut kind_withheld_whole: BTreeSet<&'a str> = BTreeSet::new();
        let mut kind_withheld_any: BTreeSet<&'a str> = BTreeSet::new();
        let mut constructs: BTreeSet<&'a str> = BTreeSet::new();
        let mut construct_on_fact: BTreeMap<&'a str, BTreeSet<&'a str>> = BTreeMap::new();
        let mut input_withheld_da = false;
        for g in facts.of(gap_kind) {
            let wf = facts.s(g, "withholds_fact")?;
            let wfield = facts.s(g, "withholds_field")?;
            let wk = facts.s(g, "withholds_kind")?;
            let c = facts.s(g, "construct")?;
            let ext = facts.s(g, "extent")?;
            if let Some(id) = wf {
                match wfield {
                    None => {
                        whole_withheld.insert(id);
                    }
                    Some(field) => {
                        field_withheld.entry(id).or_default().insert(field);
                    }
                }
            }
            if let Some(k) = wk {
                kind_withheld_any.insert(k);
                if wfield.is_none() {
                    kind_withheld_whole.insert(k);
                }
                if ext == Some("input") && k == DA {
                    input_withheld_da = true;
                }
            }
            if let Some(c) = c {
                constructs.insert(c);
                if let Some(id) = wf {
                    construct_on_fact.entry(c).or_default().insert(id);
                }
            }
        }
        Ok(Doc {
            facts,
            whole_withheld,
            field_withheld,
            kind_withheld_whole,
            kind_withheld_any,
            constructs,
            construct_on_fact,
            input_withheld_da,
        })
    }

    pub fn of(&self, kind: &str) -> &[&'a Made] {
        self.facts.of(kind)
    }

    /// A fact's id (a gap has none here).
    pub fn id(&self, f: &Made) -> Result<String, Stop> {
        self.facts.id(f)
    }

    /// A fact's operand by name, `id` its id.
    pub fn get(&self, f: &'a Made, o: &str) -> Result<Value, Stop> {
        if o == "id" {
            return Ok(Value::Str(self.id(f)?));
        }
        Ok(self.facts.v(f, o)?.clone())
    }

    pub fn get_s(&self, f: &'a Made, o: &str) -> Result<Option<String>, Stop> {
        Ok(self.get(f, o)?.as_str().map(str::to_string))
    }

    /// A fact withheld whole: not known; or every value operand null; or a gap withholds it with no field.
    pub fn withheld_whole(&self, f: &'a Made) -> Result<bool, Stop> {
        if f.status != Status::Known {
            return Ok(true);
        }
        let decl = kind_decl(self.facts.kinds, &f.kind).ok_or(Stop)?;
        let values: Vec<&Value> = decl
            .operands
            .iter()
            .zip(f.values.iter())
            .filter(|(o, _)| o.sort != Sort::Identity)
            .map(|(_, v)| v)
            .collect();
        if !values.is_empty() && values.iter().all(|v| is_null(v)) {
            return Ok(true);
        }
        let id = self.id(f)?;
        Ok(self.whole_withheld.contains(id.as_str()))
    }

    /// A gap withholds this fact's field.
    pub fn field_withheld(&self, f: &'a Made, field: &str) -> Result<bool, Stop> {
        let id = self.id(f)?;
        Ok(self.field_withheld.get(id.as_str()).is_some_and(|fs| fs.contains(field)))
    }

    /// The facts of a kind agreeing on every key; none where a key value is null.
    fn hits(&self, kind: &str, key: &[(&str, Value)]) -> Result<Option<Vec<&'a Made>>, Stop> {
        if key.iter().any(|(_, v)| is_null(v)) {
            return Ok(None);
        }
        let mut out = Vec::new();
        for f in self.of(kind) {
            let mut all = true;
            for (k, v) in key {
                if !same(&self.get(f, k)?, v) {
                    all = false;
                    break;
                }
            }
            if all {
                out.push(*f);
            }
        }
        Ok(Some(out))
    }

    /// COPY k.o by key: exactly one fact agreeing on every key, its operand o, null where that fact is not known (a
    /// gap withholds it whole, or withholds that field); none or two or more: null; a key value null: null.
    pub fn copy(&self, kind: &str, o: &str, key: &[(&str, Value)]) -> Result<Value, Stop> {
        let Some(hits) = self.hits(kind, key)? else { return Ok(Value::Null) };
        match hits.as_slice() {
            [one] => {
                if self.withheld_whole(one)? || self.field_withheld(one, o)? {
                    Ok(Value::Null)
                } else {
                    self.get(one, o)
                }
            }
            _ => Ok(Value::Null),
        }
    }

    /// The first rule's list short: a fact of the kind withheld whole, or a gap withholding a fact of the kind whole.
    pub fn short_old(&self, kind: &str) -> Result<bool, Stop> {
        for f in self.of(kind) {
            if self.withheld_whole(f)? {
                return Ok(true);
            }
        }
        Ok(self.kind_withheld_whole.contains(kind))
    }

    /// An entry of the list (not withheld whole; `only` where given) whose key field is null or withheld by a gap.
    pub fn short_fields(&self, kind: &str, fields: &[&str], only: &dyn Fn(&'a Made) -> Result<bool, Stop>) -> Result<bool, Stop> {
        for f in self.of(kind) {
            if !only(f)? || self.withheld_whole(f)? {
                continue;
            }
            for fl in fields {
                if is_null(&self.get(f, fl)?) || self.field_withheld(f, fl)? {
                    return Ok(true);
                }
            }
        }
        Ok(false)
    }

    /// MEMBERSHIP k by key: null where a key value is null; `some` where a fact agrees on every key; else `none` only
    /// where the list is whole (no cause of `short_old`, and not `short`, the further causes the caller computes).
    pub fn member(&self, kind: &str, key: &[(&str, Value)], short: bool) -> Result<Value, Stop> {
        let Some(hits) = self.hits(kind, key)? else { return Ok(Value::Null) };
        if !hits.is_empty() {
            return Ok(text("some"));
        }
        if short || self.short_old(kind)? {
            return Ok(Value::Null);
        }
        Ok(text("none"))
    }

    /// Whether the member kind's list may be short for one owner: a gap withholds the kind (read as `gap_on_kind`
    /// reads it, for the whole document), or a fact of the kind not known has its `operand` null or the owner's id.
    /// The state word `empty` is written only where this is false and the count it rests on is a read zero.
    pub fn member_unread(&self, kind: &str, operand: &str, owner: &str) -> Result<bool, Stop> {
        if self.gap_on_kind(kind)? {
            return Ok(true);
        }
        for f in self.of(kind) {
            if f.status != Status::Known {
                let v = self.get(f, operand)?;
                if matches!(v, Value::Null) || v.as_str() == Some(owner) {
                    return Ok(true);
                }
            }
        }
        Ok(false)
    }

    /// A gap withholding any fact of the kind (whole or a field).
    pub fn gap_on_kind(&self, kind: &str) -> Result<bool, Stop> {
        Ok(self.kind_withheld_any.contains(kind))
    }

    /// A gap of this construct anywhere in the document.
    pub fn gap_of_construct(&self, construct: &str) -> Result<bool, Stop> {
        Ok(self.constructs.contains(construct))
    }

    /// A gap of this construct withholding this fact.
    pub fn gap_of_construct_on(&self, construct: &str, id: &str) -> Result<bool, Stop> {
        Ok(self.construct_on_fact.get(construct).is_some_and(|ids| ids.contains(id)))
    }

    /// The declaration's lists short (isd, isc): an app object (kind_word `app`) not withheld whole whose field is
    /// null or withheld by a gap of that field.
    pub fn decl_short(&self, field: &str) -> Result<bool, Stop> {
        let only = |f: &'a Made| -> Result<bool, Stop> { Ok(self.get_s(f, "kind_word")?.as_deref() == Some("app")) };
        self.short_fields(DA, &[field], &only)
    }

    /// The declared app objects (kind_word `app`).
    pub fn apps(&self) -> Result<Vec<&'a Made>, Stop> {
        let mut out = Vec::new();
        for f in self.of(DA) {
            if self.get_s(f, "kind_word")?.as_deref() == Some("app") {
                out.push(*f);
            }
        }
        Ok(out)
    }

    /// The declared apps' dispatcher definitions, sorted and each once.
    pub fn dispatchers(&self) -> Result<Vec<String>, Stop> {
        let mut out = Vec::new();
        for a in self.apps()? {
            if let Some(d) = self.get_s(a, "dispatcher_definition")?
                && !out.contains(&d)
            {
                out.push(d);
            }
        }
        out.sort();
        Ok(out)
    }

    /// The handler_class facts whose definition is a declared app's class_definition.
    pub fn classes(&self) -> Result<Vec<&'a Made>, Stop> {
        let mut defs = Vec::new();
        for a in self.apps()? {
            if let Some(c) = self.get_s(a, "class_definition")? {
                defs.push(c);
            }
        }
        let mut out = Vec::new();
        for h in self.of(HC) {
            if let Some(d) = self.get_s(h, "definition")?
                && defs.contains(&d)
            {
                out.push(*h);
            }
        }
        Ok(out)
    }

    /// `isd` by a dispatcher's definition: MEMBERSHIP declared_app by dispatcher_definition.
    pub fn isd(&self, function: &Value) -> Result<Value, Stop> {
        self.member(DA, &[("dispatcher_definition", function.clone())], self.decl_short("dispatcher_definition")?)
    }

    /// `isc` by a handler class fact's id: cdf := COPY handler_class.definition by id; MEMBERSHIP declared_app by
    /// class_definition.
    pub fn isc(&self, class: &Value) -> Result<Value, Stop> {
        let cdf = self.copy(HC, "definition", &[("id", class.clone())])?;
        self.member(DA, &[("class_definition", cdf)], self.decl_short("class_definition")?)
    }

    /// A method_call_join fact not known on a call on the first parameter in this statement (the paper's sentence: a
    /// callee of ours the join leaves not known may be a helper or a writer of the statement): the call's syn.call
    /// stands inside the statement's span and its `receiver` is exactly the name of the function's first parameter
    /// (its syn.parameter of index 0, positional). Where the statement, the call or the parameter cannot be read,
    /// the list is short.
    pub fn join_unread_at(&self, statement: &Value, function: &Value) -> Result<bool, Stop> {
        let Some(sid) = statement.as_str() else { return Ok(false) };
        let mut first: Option<String> = None;
        for p in self.of("syn.parameter") {
            if same(&self.get(p, "definition")?, function)
                && self.facts.i(p, "index")? == Some(0)
                && matches!(self.facts.s(p, "parameter_kind")?, Some("positional_only" | "positional_or_keyword"))
            {
                first = self.facts.s(p, "name")?.map(str::to_string);
            }
        }
        let Some(st) = self.facts.by_id("syn.statement", sid)? else { return Ok(false) };
        let span = |f: &'a Made| -> Result<Option<(String, i64, i64, i64, i64)>, Stop> {
            let (p, l, c, el, ec) = (
                self.facts.s(f, "path")?,
                self.facts.i(f, "line")?,
                self.facts.i(f, "col")?,
                self.facts.i(f, "end_line")?,
                self.facts.i(f, "end_col")?,
            );
            Ok(match (p, l, c, el, ec) {
                (Some(p), Some(l), Some(c), Some(el), Some(ec)) => Some((p.to_string(), l, c, el, ec)),
                _ => None,
            })
        };
        let Some((sp, sl, sc, sel, sec)) = span(st)? else { return Ok(true) };
        for j in self.of(MCJ) {
            if j.status == Status::Known {
                continue;
            }
            let Some(cid) = self.get_s(j, "call")? else { return Ok(true) };
            let Some(call) = self.facts.by_id("syn.call", &cid)? else { return Ok(true) };
            let Some((cp, cl, cc, cel, cec)) = span(call)? else { return Ok(true) };
            if cp == sp && (cl, cc) >= (sl, sc) && (cel, cec) <= (sel, sec) {
                match (&first, self.facts.s(call, "receiver")?) {
                    (Some(f), Some(r)) if f != r => {}
                    (Some(_), Some(_)) => return Ok(true),
                    _ => return Ok(true),
                }
            }
        }
        Ok(false)
    }

    /// THE BINDING COUNT (dbc, gbc), by the trunk's keeper's words: syn.binding_count's `count` where its `scope`
    /// equals the definition's `bound_in` and its `name` equals the definition's `name` (the count kind's whole
    /// identity: one such fact or none). Each step a COPY: null where the definition is not one fact, is not known
    /// or its field is withheld, or the count is not one fact or not known. With `opens` (dbc), THE KEEPER'S ONE
    /// GUARD: D's `bound_in` must equal C's `opens`, else the count is another scope's and is withheld, not read.
    pub fn binding_count(&self, def: &Value, opens: Option<&Value>) -> Result<Value, Stop> {
        let bound_in = self.copy("syn.definition", "bound_in", &[("id", def.clone())])?;
        let name = self.copy("syn.definition", "name", &[("id", def.clone())])?;
        if is_null(&bound_in) || is_null(&name) {
            return Ok(Value::Null);
        }
        if let Some(o) = opens
            && (is_null(o) || !same(o, &bound_in))
        {
            return Ok(Value::Null);
        }
        self.copy("syn.binding_count", "count", &[("scope", bound_in), ("name", name)])
    }

    /// C's `opens` for the keeper's guard: the declared app objects' one class_definition (null where they name none,
    /// or more than one, or one is null), then a COPY of that syn.definition's `opens`.
    pub fn class_opens(&self) -> Result<Value, Stop> {
        let mut cds: Vec<Value> = Vec::new();
        for a in self.apps()? {
            let c = self.get(a, "class_definition")?;
            if !cds.iter().any(|x| same(x, &c)) {
                cds.push(c);
            }
        }
        match cds.as_slice() {
            [one] if !is_null(one) => self.copy("syn.definition", "opens", &[("id", one.clone())]),
            _ => Ok(Value::Null),
        }
    }

    /// The one fact of a kind agreeing on every key, known and not withheld whole; none where none, or two or more,
    /// or a key value is null.
    pub fn one_known(&self, kind: &str, key: &[(&str, Value)]) -> Result<Option<&'a Made>, Stop> {
        let Some(hits) = self.hits(kind, key)? else { return Ok(None) };
        match hits.as_slice() {
            [one] if !self.withheld_whole(one)? => Ok(Some(*one)),
            _ => Ok(None),
        }
    }

    /// THE DEFINITION AT A BINDING SITE (n0.f's `hdf`), by the trunk's keeper's words: the syn.binding_site whose id
    /// is `site_id`, its `site` read only where its `target` is binding_in_input and its `sites` is 1 (none of the
    /// three withheld); the syn.binding whose id is that `site`; the one syn.definition whose `path` and `node` equal
    /// the binding's, held also by `name` equal and the binding's `scope` equal to its `bound_in`. Tied by those
    /// operands only. None where a step is not one known fact, or the binding is no definition's.
    pub fn definition_at_site(&self, site_id: &Value) -> Result<Option<String>, Stop> {
        let Some(s) = self.one_known("syn.binding_site", &[("id", site_id.clone())])? else { return Ok(None) };
        for o in ["site", "target", "sites"] {
            if self.field_withheld(s, o)? {
                return Ok(None);
            }
        }
        let site = self.get(s, "site")?;
        if is_null(&site) || self.facts.s(s, "target")? != Some("binding_in_input") || self.facts.i(s, "sites")? != Some(1) {
            return Ok(None);
        }
        let Some(b) = self.one_known("syn.binding", &[("id", site)])? else { return Ok(None) };
        let (path, node, name, scope) = (self.get(b, "path")?, self.get(b, "node")?, self.get(b, "name")?, self.get(b, "scope")?);
        if [&path, &node, &name, &scope].iter().any(|v| is_null(v)) {
            return Ok(None);
        }
        let key = [("path", path), ("node", node), ("name", name), ("bound_in", scope)];
        let Some(d) = self.one_known("syn.definition", &key)? else { return Ok(None) };
        Ok(Some(self.id(d)?))
    }

    /// A COPY of the trunk's syn.definition `is_async` or `is_generator` (`flag`) by key, the one rule of every such
    /// copy: null where no key is given or a key value is null, where not exactly one definition fact agrees, where
    /// that fact is not known (withheld whole) or a gap withholds the field, and where the value is no boolean.
    /// Never false where the one definition fact was not read.
    pub fn def_flag(&self, flag: &str, key: &[(&str, Value)]) -> Result<Value, Stop> {
        if key.is_empty() {
            return Ok(Value::Null);
        }
        let v = self.copy("syn.definition", flag, key)?;
        Ok(if matches!(v, Value::Bool(_)) { v } else { Value::Null })
    }

    /// The dispatcher's def from the declaration: the ONE declared app of the word `app`, its
    /// `dispatcher_definition`. Null where a declared_app fact is withheld whole (or a gap withholds the kind whole),
    /// where a declared app's `kind_word` is null or withheld, where the apps of the word `app` are not exactly one,
    /// or where that app's `dispatcher_definition` is null or withheld.
    pub fn one_dispatcher(&self) -> Result<Value, Stop> {
        if self.short_old(DA)? {
            return Ok(Value::Null);
        }
        let mut apps = Vec::new();
        for a in self.of(DA) {
            if is_null(&self.get(a, "kind_word")?) || self.field_withheld(a, "kind_word")? {
                return Ok(Value::Null);
            }
            if self.get_s(a, "kind_word")?.as_deref() == Some("app") {
                apps.push(*a);
            }
        }
        match apps.as_slice() {
            [one] if !self.field_withheld(one, "dispatcher_definition")? => self.get(one, "dispatcher_definition"),
            _ => Ok(Value::Null),
        }
    }

    /// The key of a command method's own def: none for a method the release gives (`release_class` not null); for
    /// an alias (`alias_of` not null), the id of the one syn.definition whose `name` is the alias_of and whose
    /// `bound_in` is the `opens` of the definition of the member's handler class (that definition one known fact,
    /// its `opens` not null and not withheld), and only where the count of bindings of that name in that scope is
    /// known and is one (`binding_count`), else none; otherwise the member's own `path` and `node`.
    pub fn method_def_key(&self, m: &'a Made) -> Result<Vec<(&'static str, Value)>, Stop> {
        if !is_null(&self.get(m, "release_class")?) {
            return Ok(Vec::new());
        }
        let alias = self.get(m, "alias_of")?;
        if is_null(&alias) {
            return Ok(vec![("path", self.get(m, "path")?), ("node", self.get(m, "node")?)]);
        }
        let cdf = self.copy(HC, "definition", &[("id", self.get(m, "class")?)])?;
        let Some(c) = self.one_known("syn.definition", &[("id", cdf)])? else { return Ok(Vec::new()) };
        let opens = self.get(c, "opens")?;
        if is_null(&opens) || self.field_withheld(c, "opens")? {
            return Ok(Vec::new());
        }
        let Some(hits) = self.hits("syn.definition", &[("name", alias), ("bound_in", opens.clone())])? else { return Ok(Vec::new()) };
        let [one] = hits.as_slice() else { return Ok(Vec::new()) };
        let id = Value::Str(self.id(one)?);
        match self.binding_count(&id, Some(&opens))? {
            Value::Int(n) if n == "1" => Ok(vec![("id", id)]),
            _ => Ok(Vec::new()),
        }
    }

    /// A pre_guard_helper fact withheld whole anywhere in the document.
    pub fn helper_unread(&self) -> Result<bool, Stop> {
        // a gap on the helper kind says its list is not whole: no lookup into it reads none
        if self.gap_on_kind("stdhttp.pre_guard_helper")? {
            return Ok(true);
        }
        for h in self.of("stdhttp.pre_guard_helper") {
            if self.withheld_whole(h)? {
                return Ok(true);
            }
        }
        Ok(false)
    }
}

/// A member's draft: `member` and the operands given; every operand of the kind not given is null (`finish` puts
/// them in the kind's order and stops where one is not declared).
pub(super) fn row(doc: &Doc, kind: &str, member: String, vals: Vec<(&'static str, Value)>) -> Result<Draft, Stop> {
    let names = super::operands(doc.facts.kinds, kind).ok_or(Stop)?;
    let mut values: Vec<(&'static str, Value)> = vec![("member", Value::Str(member))];
    for (n, v) in vals {
        if !names.contains(&n) {
            return Err(Stop);
        }
        values.push((n, v));
    }
    for n in names {
        if !values.iter().any(|(k, _)| *k == n) {
            // the kind's own operand names are 'static in the checked list's life; the draft holds its own copy
            let leaked: &'static str = static_name(n)?;
            values.push((leaked, Value::Null));
        }
    }
    Ok(Draft::known(kind, values))
}

/// The derived kinds' operand names, a closed list in code: a name of the checked list is mapped to this code's own.
fn static_name(n: &str) -> Result<&'static str, Stop> {
    const NAMES: &[&str] = &[
        "member", "function", "index", "isd", "pre_guard", "bef", "bentf", "bp", "part", "at_d_level", "bbef", "bbentf",
        "bbp", "w", "xr", "xk", "refusing_end", "wst", "hna", "hng", "cnt", "pef", "call", "isg", "gc", "rch", "he", "fe",
        "wm", "dbc", "ddc", "dct", "das", "dgn", "isc", "olef", "ecr", "drc", "test_form", "branch", "command", "template",
        "pub", "public_sent", "ne", "class", "form", "ra", "fsm", "fsc", "decorators", "ct", "body_form", "nb", "hook",
        "sr", "pointer", "key_given", "fb", "cr", "dflt", "rcv", "gbc", "gdc", "gct", "bfr", "vu", "ft", "tpf", "rl",
        "tbf", "btw", "gas", "ggn", "fte", "esf", "gn", "path", "line", "col", "nf", "name", "owner", "used", "outcome",
        "mas", "mgn", "has", "hgn",
    ];
    NAMES.iter().find(|x| **x == n).copied().ok_or(Stop)
}

/// The state facts of a block for the declared applications it has no key for: each app object of the word app (or
/// whose fact is not known, so its word is not read) whose `key` operand (its dispatcher or its class definition) is
/// null holds one state fact `state:` and the application's own fact id, `part` null; it is never left out and never
/// `empty`. Where a gap of extent input withholds the declared application's kind, the block holds one state fact
/// `state:stdhttp.declared_app`, `part` null, in place of nothing.
pub(super) fn unkeyed_states(doc: &Doc, kind: &str, key: &str) -> Result<Vec<Draft>, Stop> {
    let mut out = Vec::new();
    for a in doc.of(DA) {
        let known = matches!(a.status, Status::Known);
        if known && doc.get_s(a, "kind_word")?.as_deref() != Some("app") {
            continue;
        }
        if !known || doc.get_s(a, key)?.is_none() {
            out.push(state(doc, kind, &doc.id(a)?, None)?);
        }
    }
    if doc.input_withheld_da {
        out.push(state(doc, kind, DA, None)?);
    }
    Ok(out)
}

/// The state fact of a block with no member, for one D or C: `state:` and its id; every operand but `part` null.
pub(super) fn state(doc: &Doc, kind: &str, of: &str, part: Option<&str>) -> Result<Draft, Stop> {
    row(doc, kind, format!("state:{of}"), vec![("part", part.map_or(Value::Null, text))])
}
