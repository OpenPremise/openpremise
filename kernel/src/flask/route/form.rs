//! THE APPLICATION's OWN MODULE as the census reads it: the module's statements at its top level, by the facts the
//! Python half made of it and nothing else (no tree is walked, no source is opened, no reference decider is called),
//! and THE SIGNING STATEMENT (correction 5 of the kinds list, (s1) to (s5)): which of its five conditions a reference
//! to the application fails, or that it is the root of that statement's target. The census (route.rs) asks it of each
//! reference to the application that is none of the read uses before it; the decorator reading (decorator.rs) is
//! handed the module and reads a statement's value literal through it.
//!
//! The two form words of the second group (`premise_form`, `premise2_form`) are no operand of the route's kind
//! (correction 14): nothing here decides either, and the file keeps its name.

use super::*;

/// The signing entry's key, as the framework spells it, and the application's attribute that stands for it.
const ENTRY: &str = "SECRET_KEY";
const ATTR: &str = "secret_key";

/// One statement at the module's top level: its id and its fact.
type St<'a> = (&'a str, &'a Made);

/// The facts of one module, as the signing statement and the decorator reading read them.
pub(super) struct Module<'a> {
    cx: &'a Ctx<'a>,
    path: String,
    body: Vec<St<'a>>,
    app: String,
}

impl<'a> Module<'a> {
    /// The application's module, by its scope's path, with its statements in their order.
    pub(super) fn new(cx: &'a Ctx<'a>) -> Option<Module<'a>> {
        let app = cx.app.as_ref()?;
        let x = &cx.x;
        let scope = x.by_id(&app.module_scope)?;
        let path = x.s(scope, "path")?.to_string();
        let mut body: Vec<St<'a>> = x
            .of("syn.statement")
            .iter()
            .filter(|(_, s)| x.s(s, "path") == Some(path.as_str()) && cx.top_level(s) && x.s(s, "body_field") == Some("module"))
            .map(|(i, s)| (i.as_str(), *s))
            .collect();
        body.sort_by_key(|(_, s)| x.i(s, "index").unwrap_or(0));
        let name = x.by_id(&app.binding).and_then(|b| x.s(b, "name"))?.to_string();
        Some(Module { cx, path, body, app: name })
    }

    fn class(&self, s: &'a Made) -> &'a str {
        self.cx.x.s(s, "statement_class").unwrap_or("")
    }

    /// The facts of a kind in this module whose place lies within a fact's place.
    fn within(&self, kind: &str, outer: &'a Made) -> Vec<(&'a str, &'a Made)> {
        let Some(pl) = self.cx.place(outer) else { return Vec::new() };
        let mut v: Vec<(&'a str, &'a Made)> =
            self.cx.x.of(kind).iter().filter(|(_, f)| self.cx.inside(f, &pl)).map(|(i, f)| (i.as_str(), *f)).collect();
        v.sort_by_key(|(_, f)| (self.cx.x.i(f, "line").unwrap_or(0), self.cx.x.i(f, "col").unwrap_or(0)));
        v
    }

    /// A fact of a kind at a node of this module.
    fn at_node(&self, kind: &str, node: i64) -> Option<(&'a str, &'a Made)> {
        let x = &self.cx.x;
        x.of(kind)
            .iter()
            .find(|(_, f)| x.s(f, "path") == Some(self.path.as_str()) && x.i(f, "node") == Some(node))
            .map(|(i, f)| (i.as_str(), *f))
    }


    /// The literal whose place ends where a statement ends and which no other literal holds: the statement's value.
    pub(super) fn value_literal(&self, s: &'a Made) -> Option<&'a Made> {
        let x = &self.cx.x;
        let end = (x.i(s, "end_line")?, x.i(s, "end_col")?);
        self.within("syn.literal", s)
            .into_iter()
            .map(|(_, l)| l)
            .find(|l| matches!(x.v(l, "parent"), Value::Null) && (x.i(l, "end_line"), x.i(l, "end_col")) == (Some(end.0), Some(end.1)))
    }


    /// Whether the literal `v` is the statement `s`'s value node itself: the one `syn.enclosure` at `v`'s node of
    /// distance 1 names as its ancestor the node of `s`, of class `Assign`, in the role `value`.
    fn value_node_is(&self, v: &'a Made, s: &'a Made) -> bool {
        let x = &self.cx.x;
        let (Some(path), Some(node), Some(snode)) = (x.s(v, "path"), x.i(v, "node"), x.i(s, "node")) else { return false };
        let up: Vec<&Made> = x
            .of("syn.enclosure")
            .iter()
            .filter(|(_, e)| x.s(e, "path") == Some(path) && x.i(e, "node") == Some(node) && x.i(e, "distance") == Some(1))
            .map(|(_, e)| *e)
            .collect();
        let [e] = up.as_slice() else { return false };
        x.s(e, "ancestor_class") == Some("Assign")
            && x.s(e, "role") == Some("value")
            && x.s(e, "ancestor").and_then(|a| x.by_id(a)).is_some_and(|a| x.s(a, "path") == Some(path) && x.i(a, "node") == Some(snode))
    }

    /// The bindings a statement makes.
    fn bindings(&self, sid: &str) -> Vec<&'a Made> {
        let x = &self.cx.x;
        x.of("syn.binding").iter().filter(|(_, b)| x.s(b, "statement") == Some(sid)).map(|(_, b)| *b).collect()
    }

    /// The references of a statement that are not loads.
    fn stores(&self, s: &'a Made) -> Vec<&'a Made> {
        let x = &self.cx.x;
        self.within("syn.reference", s).into_iter().map(|(_, r)| r).filter(|r| x.s(r, "context") != Some("load")).collect()
    }






    fn definition(&self, s: &'a Made) -> Option<(&'a str, &'a Made)> {
        self.at_node("syn.definition", self.cx.x.i(s, "node")?)
    }















}






/// The signing entry's slot: `<application>.secret_key = ...` or `<application>.config["SECRET_KEY"] = ...`.
fn entry_slot(m: &Module, (sid, s): St) -> Option<&'static str> {
    let x = &m.cx.x;
    if m.class(s) != "Assign" || !m.bindings(sid).is_empty() {
        return None;
    }
    let st = m.stores(s);
    let [r] = st.as_slice() else { return None };
    let dotted = x.s(r, "dotted")?;
    if x.s(r, "form") == Some("attribute_chain") && dotted == format!("{}.{ATTR}", m.app) && x.i(r, "parts") == Some(2) {
        return Some("attribute");
    }
    if x.s(r, "form") == Some("subscript_on_chain") && dotted == format!("{}.config", m.app) && x.s(r, "key_str") == Some(ENTRY) {
        return Some("item");
    }
    None
}

/// Which of THE SIGNING STATEMENT's five conditions (correction 5 of the kinds list, (s1) to (s5)) a reference to the
/// application fails, or that it is the root of that statement's target (`Admitted`). The census (route.rs) asks it
/// of each reference to the application that is none of the three read uses before it; only `Admitted` leaves the
/// census as it was.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(super) enum Signing {
    Admitted,
    /// (s1) not the one target of one assignment at the module's level of the application's own module
    S1,
    /// (s2) the target is neither the attribute nor the item of the entry's key
    S2,
    /// (s3) the value is not one text literal of one or more characters, and nothing else
    S3,
    /// (s4) not after the application's binding statement and before every read registration's and hook's def
    S4,
    /// (s5) not the only place that names the attribute on the application or that key on its configuration
    S5,
}

/// Whether a reference names the signing entry: the attribute of that name on its root (two parts), or the item of
/// its root's `config` (two parts) whose one text subscript is the entry's key; in any context. The census counts
/// these over the references to the application in every file ((s5)).
pub(super) fn names_signing_entry(x: &Facts, r: &Made) -> bool {
    x.i(r, "parts") == Some(2)
        && (x.s(r, "last") == Some(ATTR)
            || (x.s(r, "form") == Some("subscript_on_chain")
                && x.s(r, "last") == Some("config")
                && x.s(r, "key_str") == Some(ENTRY)))
}

impl<'a> Module<'a> {
    /// THE SIGNING STATEMENT, by the facts alone, asked of one reference `r` to the application: `naming` is the
    /// number of references to the application, in every file, that name the signing entry (`names_signing_entry`),
    /// and `read_defs` the definitions of every read registration and every read hook.
    /// (s1) `r` is the one place a non-load reference stands in a statement of the module's top level of the
    /// application's own module (`body_field` module, no owner), of class `Assign`, that binds no name.
    /// (s2) that target is the attribute or the item, as the signing entry's slot reads it
    /// (`entry_slot`): a `syn.reference` in store context, `attribute_chain` `<application>.secret_key` of two parts,
    /// or `subscript_on_chain` `<application>.config` whose `key_str` is the entry's key.
    /// (s3) the statement's value literal (`value_literal`: no parent, its place ending where the statement's ends)
    /// is of `literal_type` str, its text is not empty and it is the assignment's value node itself (`value_node_is`:
/// a string constant alone, under no operator); and the statement's place holds nothing else: no call, no
    /// comparison, no definition and no scope (a lambda whose body is the literal is a function, not a text), no
    /// reference but the target, no literal but the value and, for the item, its key. Of the value's
    /// text only whether it is empty is asked; it enters nothing.
    /// (s4) by the statements' own `index` at that level: greater than the application's binding statement's, less
    /// than the def statement's of each of `read_defs`; a def whose statement is not of that level fails it.
    /// (s5) `naming` is one.
    /// Every other writing is no read use, and the census stays not closed.
    pub(super) fn signing(&self, r: &'a Made, naming: usize, read_defs: &[&str]) -> Signing {
        let x = &self.cx.x;
        // (s1)
        let holding: Vec<St<'a>> = if x.s(r, "path") == Some(self.path.as_str()) {
            self.body.iter().copied().filter(|(_, s)| self.stores(s).iter().any(|t| std::ptr::eq(*t, r))).collect()
        } else {
            Vec::new()
        };
        let [(sid, s)] = holding.as_slice() else { return Signing::S1 };
        let (sid, s) = (*sid, *s);
        if self.class(s) != "Assign" || !self.bindings(sid).is_empty() || self.stores(s).len() != 1 {
            return Signing::S1;
        }
        // (s2)
        let Some(slot) = entry_slot(self, (sid, s)) else { return Signing::S2 };
        // (s3)
        let Some(v) = self.value_literal(s) else { return Signing::S3 };
        if x.s(v, "literal_type") != Some("str") || x.s(v, "value_str").is_none_or(str::is_empty) {
            return Signing::S3;
        }
        // the value BY ITS NODE KIND: the literal is itself the assignment's value, a string constant alone, its one
        // enclosure of distance 1 the statement's own node, of class Assign, role value; a literal under an
        // operator (`not "x"`, `-"x"`), a conditional or any other node is not
        if !self.value_node_is(v, s) {
            return Signing::S3;
        }
        if !self.within("syn.call", s).is_empty() || !self.within("pysyn.comparison", s).is_empty() {
            return Signing::S3;
        }
        // a function written as the value (a lambda whose body is the literal) or any other scope opened there
        if !self.within("syn.definition", s).is_empty() || !self.within("syn.scope", s).is_empty() {
            return Signing::S3;
        }
        let refs = self.within("syn.reference", s);
        if !matches!(refs.as_slice(), [(_, t)] if std::ptr::eq(*t, r)) {
            return Signing::S3;
        }
        let others: Vec<&Made> = self.within("syn.literal", s).into_iter().map(|(_, l)| l).filter(|l| !std::ptr::eq(*l, v)).collect();
        let key_only = match (slot, others.as_slice()) {
            (_, []) => true,
            ("item", [k]) => x.s(k, "literal_type") == Some("str") && x.s(k, "value_str") == Some(ENTRY),
            _ => false,
        };
        if !key_only {
            return Signing::S3;
        }
        // (s4)
        let Some(at) = x.i(s, "index") else { return Signing::S4 };
        let index_of = |id: &str| self.body.iter().find(|(i, _)| *i == id).and_then(|(_, b)| x.i(b, "index"));
        let app_stmt = self.cx.app.as_ref().and_then(|a| x.by_id(&a.binding)).and_then(|b| x.s(b, "statement"));
        if !app_stmt.and_then(index_of).is_some_and(|b| b < at) {
            return Signing::S4;
        }
        for d in read_defs {
            let def_at = self
                .body
                .iter()
                .find(|(_, b)| self.definition(b).is_some_and(|(i, _)| i == *d))
                .and_then(|(_, b)| x.i(b, "index"));
            if !def_at.is_some_and(|e| at < e) {
                return Signing::S4;
            }
        }
        // (s5)
        if naming != 1 {
            return Signing::S5;
        }
        Signing::Admitted
    }
}
