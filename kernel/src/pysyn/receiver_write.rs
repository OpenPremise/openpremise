//! The maker of the receiver write (`pysyn.receiver_write`): a fact wherever a write is WRITTEN on a receiver that
//! the file's own imports or module-level statements place. A write is an attribute stored, deleted or stored in
//! place (`attribute_store`, `attribute_delete`, `attribute_update`), or a set or a delete by the built-in call
//! (`set_by_call`, `delete_by_call`). The fact says that the write is written in the source, never that it runs.
//! Its identity is the path and the node: the written reference's node for an attribute write, the call's node for a
//! write by call; its places are that node's.
//!
//! WHAT IT TELLS. `receiver_of`: what the receiver's root is, of four words: `outside_input` (a name the imports give
//! outside the read set; the built-ins module and every module of the interpreter's own library are of this word like
//! any other), `module_in_input`, `class_in_input` or `function_in_input`. `receiver_qualified`: the root's qualified
//! name joined with the written parts between the root and the written name, as far as the imports give it.
//! `receiver_told`: `root_alone` where the write is on the root itself, `whole` where the receiver has more parts and
//! every one of them is in the name. `written_name`: the attribute's name, or the text constant handed to the call;
//! null where a write by call spells none.
//!
//! THE FIVE ROOTS IT PLACES, each read from the root's binding site, its one binding (`sites` one, not falling
//! through): (1) `outside_input`, the binding an import (plain, a dotted import's head, under another name, or a
//! from-import), its qualified name given; (2) `attribute_or_submodule` (a from-import from a module of the input):
//! `module_in_input` where the name is a module of the read set, `class_in_input` or `function_in_input` where its one
//! binding at that module's level is a class or a def statement written there, and no fact where the two lookups do
//! not give one answer; (3) `module_in_input`, the binding a plain import; (4) and (5) `binding_in_input`, the one
//! binding a class or a def statement at the level of this file's module: `class_in_input` or `function_in_input`, its
//! qualified name the file's module name and the bound name. A decorated def or class is a root like any other: the
//! fact says a write is written on the name the statement binds, and nothing of what object that is.
//! The two built-in calls are read only where the callee is the plain name `setattr` (three positional arguments) or
//! `delattr` (two), its binding site the built-in name's and the name bound nowhere in the file, with no star and no
//! keyword; the first argument is read as a receiver by the same five roots.
//!
//! WHAT IT CANNOT TELL, AND THE ABSENCE OF THE FACT IS NO WORD. Where the root is a parameter (`self` among them), a
//! name bound by an assignment, a loop or a `with` (an alias of a library's module among them), a name bound more
//! than once, a call's result, a subscript, a def or a class nested in a function or a class body, or where a middle
//! part of the receiver is itself written in the file, it writes NO fact and NO gap. Its silence does not say that
//! nothing in the file writes on a library's names: a profile whose rows lean on a name reads such a write by the
//! name from the reference and call facts. The one exception: a write by call on a placed receiver whose name is no
//! text constant is written, its `written_name` null. A class of the input that binds in its own body a name of a
//! class it derives from is an override and not this kind: this kind is a write THROUGH a receiver.
//!
//! GAPS. The kind is on the outcome maker's list (outcome.rs, `WITHHELD`): under a gap of the input's extent of that
//! maker's rows (`outcome::input_gap`, read first) it writes nothing, and that maker's gap for the kind stands; a file
//! with no tree gives no reference and no call, and that maker's gap of the file's extent stands. Where a fact it
//! reads at a write (the written reference, the call, its argument's reference, a binding site read) is not known,
//! the fact is written not known with one gap of extent fact derived from the gap that withholds the read fact whole
//! (links.rs, `derived`), at the fact's own place; a read fact not known that no gap withholds is the step's stop.
//!
//! It reads only the facts the steps before it made, in the form links.rs states: no tree, no source text, no file,
//! no table and no clock; it holds no state, gives no fact an id and no gap an index. Its facts follow the order of
//! the handed references and calls; its gaps follow its facts.

use super::links::{
    BINDING, Gap, REFERENCE, Read, SCOPE, Stop, count_at, derived, gap_fact, gap_keys, gap_kind, gap_of, kind,
    made, not_known, own_id, read_handed, stop, text,
};
use super::census;
use super::outcome;
use crate::eval::kinds::KindList;
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

/// The kind made, with its operands in the declared order.
const KIND: &str = "pysyn.receiver_write";
const OPERANDS: [&str; 11] = [
    "path",
    "node",
    "line",
    "col",
    "end_line",
    "end_col",
    "write_form",
    "receiver_of",
    "receiver_qualified",
    "receiver_told",
    "written_name",
];

/// The kinds it reads beside the links' own, each by its id.
const SITE: &str = "syn.binding_site";
const CALL: &str = "syn.call";
const ARGUMENT: &str = "syn.call_argument";
const LITERAL: &str = "syn.literal";
const MODULE_NAME: &str = "pysyn.module_name";

/// The binding constructs of an import, the plain import's two, and a statement's two.
const IMPORTS: [&str; 3] = ["import", "import_dotted_head", "import_from"];
const PLAIN_IMPORTS: [&str; 2] = ["import", "import_dotted_head"];
const DOTTED_HEAD: &str = "import_dotted_head";
const CLASS_DEF: &str = "class_def";
const FUNCTION_DEF: &str = "function_def";

/// The two built-in calls, each with its count of positional arguments, and its form word.
const CALLS: [(&str, u64, &str); 2] = [("setattr", 3, "set_by_call"), ("delattr", 2, "delete_by_call")];

/// A reference's context and the form word of an attribute write in it.
const CONTEXTS: [(&str, &str); 3] =
    [("store", "attribute_store"), ("delete", "attribute_delete"), ("update", "attribute_update")];

/// What one write gives: a fact of the kind, a fact not known with its gap, or nothing.
enum End {
    Fact(Vec<(&'static str, Value)>),
    NotKnown(Gap),
    None,
}

fn equal(a: Option<&Value>, b: Option<&Value>) -> bool {
    match (a, b) {
        (Some(Value::Str(x)), Some(Value::Str(y))) | (Some(Value::Int(x)), Some(Value::Int(y))) => x == y,
        _ => false,
    }
}

fn same(a: &Read<'_>, b: &Read<'_>, operand: &str) -> bool {
    equal(a.val(operand), b.val(operand))
}

fn yes(f: &Read<'_>, operand: &str) -> bool {
    matches!(f.val(operand), Some(Value::Bool(true)))
}

/// The step.
pub fn make(given: &Handed) -> Returned {
    let kinds = given.kinds;
    // under a gap of the input's extent of the outcome maker's rows, which withholds this kind for every file:
    // nothing, the outcome maker's gap for the kind carrying it
    if outcome::input_gap(kinds, given.made).is_some() {
        return Ok(Vec::new());
    }
    let decl = kind(kinds, KIND).map_err(stop)?;
    if !decl.operands.iter().map(|o| o.name.as_str()).eq(OPERANDS.iter().copied()) {
        return Err(stop(Stop::UnknownKind));
    }
    let gap = gap_kind(kinds).map_err(stop)?;
    let keys = gap_keys(gap).map_err(stop)?;
    let all = read_handed(given).map_err(stop)?;
    let binding_gaps = census::binding_gaps(kinds, given.made)?;
    let w = Walk { all: &all, gap_id: &gap.id, keys: &keys, kinds, binding_gaps: &binding_gaps };
    let mut out: Vec<Made> = Vec::new();
    let mut gaps: Vec<Gap> = Vec::new();
    for f in all.iter() {
        let (place, end) = if f.kind == REFERENCE {
            if !f.known {
                // a reference not known: what it is cannot be read, and the gap that withholds it withholds the kind
                // at its node
                let Some(g) = gap_of(&all, &gap.id, &keys, f.id()) else { return Err(stop(Stop::NothingRead)) };
                let mut place = g.place();
                place[0] = ("path", f.val("path").cloned().unwrap_or(Value::Null));
                place[1] = ("node", f.val("node").cloned().unwrap_or(Value::Null));
                let me = own_id(kinds, decl, &place).map_err(stop)?;
                (place.clone(), End::NotKnown(derived(&gap.id, &keys, g, KIND, place, me, None)))
            } else {
                let Some(form) = CONTEXTS.iter().find(|(c, _)| f.text("context") == Some(*c)).map(|(_, w)| *w) else {
                    continue;
                };
                if f.text("form") != Some("attribute_chain") || f.text("root_form") != Some("name") {
                    continue;
                }
                let place = f.place();
                let me = own_id(kinds, decl, &place).map_err(stop)?;
                let Some(dotted) = f.text("dotted") else { continue };
                let mut parts: Vec<&str> = dotted.split('.').collect();
                let Some(written) = parts.pop() else { continue };
                let end = w.receiver(f, &parts, &place, &me)?;
                (place, w.with(end, form, Some(written)))
            }
        } else if f.kind == CALL && f.known {
            let Some((name, positional, form)) = CALLS.iter().find(|(n, _, _)| f.text("dotted") == Some(*n)).copied()
            else {
                continue;
            };
            if f.text("callee_form") != Some("name")
                || f.int("parts").map_err(stop)? != Some(1)
                || f.int("positional").map_err(stop)? != Some(positional)
                || f.int("keywords").map_err(stop)? != Some(0)
                || yes(f, "has_star")
                || yes(f, "has_double_star")
            {
                continue;
            }
            let place = f.place();
            let me = own_id(kinds, decl, &place).map_err(stop)?;
            let end = w.by_call(f, name, form, &place, &me)?;
            (place, end)
        } else {
            continue;
        };
        match end {
            End::None => {}
            End::NotKnown(g) => {
                out.push(made(decl, not_known(&g).map_err(stop)?, place).map_err(stop)?);
                gaps.push(g);
            }
            End::Fact(values) => {
                let mut given = place;
                given.extend(values);
                out.push(made(decl, Status::Known, given).map_err(stop)?);
            }
        }
    }
    for g in &gaps {
        out.push(gap_fact(gap, &keys, g).map_err(stop)?);
    }
    Ok(out)
}

/// The handed facts, read, and the gap kind's id and keys.
struct Walk<'a> {
    all: &'a [Read<'a>],
    gap_id: &'a str,
    keys: &'a super::links::GapKeys<'a>,
    kinds: &'a KindList,
    /// The known gaps that withhold the binding kind, each with its extent, as the count maker reads them.
    binding_gaps: &'a [(String, &'a Made)],
}

/// What placing a receiver gives: its root's word and the receiver's qualified name and how far it is told.
enum Placed {
    At(&'static str, String, &'static str),
    NotKnown(Gap),
    None,
}

impl<'a> Walk<'a> {
    /// The fact's values for a placed receiver, its form and its written name.
    fn with(&self, p: Placed, form: &'static str, written: Option<&str>) -> End {
        match p {
            Placed::None => End::None,
            Placed::NotKnown(g) => End::NotKnown(g),
            Placed::At(of, qualified, told) => End::Fact(vec![
                ("write_form", text(form)),
                ("receiver_of", text(of)),
                ("receiver_qualified", Value::Str(qualified)),
                ("receiver_told", text(told)),
                ("written_name", written.map_or(Value::Null, text)),
            ]),
        }
    }

    /// The gap derived from the one that withholds a read fact whole; a read fact not known that no gap withholds is
    /// the step's stop.
    fn met(&self, f: &Read<'_>, place: &[(&'static str, Value)], me: &Option<String>) -> Result<Gap, crate::trunk::step::Stop> {
        let Some(g) = gap_of(self.all, self.gap_id, self.keys, f.id()) else { return Err(stop(Stop::NothingRead)) };
        Ok(derived(self.gap_id, self.keys, g, KIND, place.to_vec(), me.clone(), None))
    }

    /// A write by one of the two built-in calls.
    fn by_call(
        &self,
        call: &Read<'_>,
        name: &str,
        form: &'static str,
        place: &[(&'static str, Value)],
        me: &Option<String>,
    ) -> Result<End, crate::trunk::step::Stop> {
        let all = self.all;
        // the callee: the name reference where the call starts, its binding site the built-in name's, and the name
        // bound nowhere in the file
        let Some(callee) = all.iter().find(|r| {
            r.kind == REFERENCE
                && r.known
                && r.text("form") == Some("name")
                && r.text("dotted") == Some(name)
                && same(r, call, "path")
                && same(r, call, "line")
                && same(r, call, "col")
        }) else {
            return Ok(End::None);
        };
        // its binding site: the one at the reference's own node, as the definition edge's maker reads it
        let Some(site) = all.iter().find(|s| s.kind == SITE && same(s, callee, "path") && same(s, callee, "node")) else {
            return Ok(End::None);
        };
        if !site.known {
            return Ok(End::NotKnown(self.met(site, place, me)?));
        }
        if site.text("target") != Some("builtin_name")
            || all.iter().any(|b| b.kind == BINDING && same(b, call, "path") && b.text("name") == Some(name))
        {
            return Ok(End::None);
        }
        let argument = |position: u64| {
            all.iter().find(|a| {
                a.kind == ARGUMENT
                    && a.at_ref("call").is_some()
                    && a.at_ref("call") == call.id()
                    && matches!(a.val("position"), Some(Value::Int(p)) if p.parse::<u64>().ok() == Some(position))
            })
        };
        // the receiver: the first argument, a name or an attribute chain, read by its own reference
        let Some(first) = argument(0) else { return Ok(End::None) };
        if !first.known {
            return Ok(End::NotKnown(self.met(first, place, me)?));
        }
        if !matches!(first.text("form"), Some("name" | "attribute_chain")) {
            return Ok(End::None);
        }
        let Some(r) = all.iter().find(|r| r.kind == REFERENCE && same(r, first, "path") && same(r, first, "node")) else {
            return Ok(End::None);
        };
        if !r.known {
            return Ok(End::NotKnown(self.met(r, place, me)?));
        }
        if r.text("root_form") != Some("name") || !matches!(r.text("form"), Some("name" | "attribute_chain")) {
            return Ok(End::None);
        }
        let Some(dotted) = r.text("dotted") else { return Ok(End::None) };
        let parts: Vec<&str> = dotted.split('.').collect();
        let placed = self.receiver(r, &parts, place, me)?;
        // the written name: the second argument's text constant, else null
        let written = match argument(1) {
            Some(a) if !a.known => return Ok(End::NotKnown(self.met(a, place, me)?)),
            Some(a) if a.text("form") == Some("literal") => {
                match a.at_ref("literal").and_then(|l| all.iter().find(|x| x.kind == LITERAL && x.id() == Some(l))) {
                    Some(l) if !l.known => return Ok(End::NotKnown(self.met(l, place, me)?)),
                    Some(l) if l.text("literal_type") == Some("str") => l.text("value_str"),
                    _ => None,
                }
            }
            _ => None,
        };
        Ok(self.with(placed, form, written))
    }

    /// The receiver whose written parts are `parts`, read at the reference `r` whose root they start with.
    fn receiver(
        &self,
        r: &Read<'_>,
        parts: &[&str],
        place: &[(&'static str, Value)],
        me: &Option<String>,
    ) -> Result<Placed, crate::trunk::step::Stop> {
        let all = self.all;
        let Some(root) = parts.first().copied() else { return Ok(Placed::None) };
        if r.text("root") != Some(root) {
            return Ok(Placed::None);
        }
        // the root's binding site: the one at the reference's own node, as the definition edge's maker reads it
        let Some(site) = all.iter().find(|s| s.kind == SITE && same(s, r, "path") && same(s, r, "node")) else {
            return Ok(Placed::None);
        };
        if !site.known {
            return Ok(Placed::NotKnown(self.met(site, place, me)?));
        }
        if site.int("sites").map_err(stop)? != Some(1) || yes(site, "falls_through") {
            return Ok(Placed::None);
        }
        let Some(b) = site.at_ref("site").and_then(|b| all.iter().find(|x| x.kind == BINDING && x.id() == Some(b))) else {
            return Ok(Placed::None);
        };
        if !b.known {
            return Ok(Placed::NotKnown(self.met(b, place, me)?));
        }
        let construct = b.text("construct").unwrap_or_default();
        // the qualified name a binding of an import gives: a dotted import's head binds the top name itself
        let import_qualified = || {
            if construct == DOTTED_HEAD { b.text("name").map(str::to_string) } else { site.text("qualified").map(str::to_string) }
        };
        let root_at: Option<(&'static str, String)> = match site.text("target") {
            Some("outside_input") if IMPORTS.contains(&construct) => import_qualified().map(|q| ("outside_input", q)),
            Some("module_in_input") if PLAIN_IMPORTS.contains(&construct) => {
                import_qualified().map(|q| ("module_in_input", q))
            }
            Some("attribute_or_submodule") if construct == "import_from" => self.from_input(site),
            Some("binding_in_input") => self.statement_here(b, r),
            _ => None,
        };
        let Some((of, q)) = root_at else { return Ok(Placed::None) };
        // a middle part of the receiver written in the file: not placed
        for n in 2..=parts.len() {
            let prefix = parts[..n].join(".");
            if all.iter().any(|x| {
                x.kind == REFERENCE
                    && x.known
                    && same(x, r, "path")
                    && x.text("form") == Some("attribute_chain")
                    && x.text("context").is_some_and(|c| c != "load")
                    && x.text("dotted") == Some(prefix.as_str())
            }) {
                return Ok(Placed::None);
            }
        }
        let mut qualified = q;
        for p in &parts[1..] {
            qualified.push('.');
            qualified.push_str(p);
        }
        let told = if parts.len() == 1 { "root_alone" } else { "whole" };
        Ok(Placed::At(of, qualified, told))
    }

    /// The module of the read set by its name, as the module name maker wrote it.
    fn module_path(&self, module: &str) -> Option<&'a str> {
        let mut found = self.all.iter().filter(|m| m.kind == MODULE_NAME && m.known && m.text("module") == Some(module));
        match (found.next(), found.next()) {
            (Some(m), None) => m.text("path"),
            _ => None,
        }
    }

    /// The one binding of a name at a file's module level, written there, where the count gives one.
    fn module_level(&self, path: &str, name: &str) -> Option<&'a Read<'a>> {
        let all = self.all;
        let scope = all.iter().find(|s| {
            s.kind == SCOPE && s.known && s.text("scope_kind") == Some("module") && s.text("path") == Some(path)
        })?;
        let scope_id = scope.id()?;
        let count = count_at(all, Some(scope_id), name)?;
        if !count.known || !matches!(count.val("count"), Some(Value::Int(n)) if n == "1") {
            return None;
        }
        let mut found = all.iter().filter(|b| {
            b.kind == BINDING && b.at_ref("scope") == Some(scope_id) && b.text("name") == Some(name)
        });
        match (found.next(), found.next()) {
            (Some(b), None) if b.known && b.at_ref("written_in") == Some(scope_id) => Some(b),
            _ => None,
        }
    }

    /// The root of a from-import from a module of the input: a module of the read set, or a class or a def statement
    /// at the level of the module it is taken from; none where the two lookups do not give one answer. THE MODULE
    /// ANSWER STANDS ONLY WHERE THE MODULE THE NAME IS TAKEN FROM IS TOLD TO BIND NO SUCH NAME AT ITS OWN LEVEL
    /// (`may_bind_at_module_level`): a package's own file that binds the name, or may (a star import there; any gap
    /// that withholds its bindings), leaves the half unable to choose between the attribute and the submodule, and
    /// this maker does not choose for it (no fact). A package with no file of its own in the read set binds nothing.
    /// THE MAKER NEVER PLACES A ROOT MORE FIRMLY THAN THE HALF's OWN SITE DOES: where the half says nothing either way
    /// of such a site, silence; when the half gains a word for it (a name a package's own file binds, taken by a
    /// from-import), this maker follows that site and writes the fact not known there under its derived gap.
    fn from_input(&self, site: &Read<'_>) -> Option<(&'static str, String)> {
        let q = site.text("qualified")?;
        let module = site.text("module")?;
        let imported = q.strip_prefix(module)?.strip_prefix('.')?;
        let as_statement = self.module_path(module).and_then(|p| self.module_level(p, imported)).and_then(|b| {
            match b.text("construct") {
                Some(CLASS_DEF) => Some("class_in_input"),
                Some(FUNCTION_DEF) => Some("function_in_input"),
                _ => None,
            }
        });
        if self.module_path(q).is_some() {
            let package_binds = self.module_path(module).is_some_and(|p| self.may_bind_at_module_level(p, imported));
            return if package_binds { None } else { Some(("module_in_input", q.to_string())) };
        }
        as_statement.map(|of| (of, q.to_string()))
    }

    /// Whether a read file's module level may bind a name. The count maker writes a count only for a key that has a
    /// binding fact and whose bindings no gap withholds, and never a zero. So: true where the file's module scope is
    /// no known fact (a file with no tree); true where a count fact for the name stands there (the level binds the
    /// name); and where NO count fact stands, true where a known gap withholds the bindings of that key, by the
    /// count maker's own test (`census::withheld`: the whole input, the file, the scope, that name at that scope; a
    /// star import in the file is one), or where a binding fact of the file is written not known (its name is not
    /// written, so it may be an entry of any key there). False, TOLD TO BIND NONE, only where none of these holds.
    fn may_bind_at_module_level(&self, path: &str, name: &str) -> bool {
        let all = self.all;
        let Some(scope_id) = all
            .iter()
            .find(|s| s.kind == SCOPE && s.known && s.text("scope_kind") == Some("module") && s.text("path") == Some(path))
            .and_then(|s| s.id())
        else {
            return true;
        };
        if count_at(all, Some(scope_id), name).is_some() {
            return true;
        }
        let scope_key = crate::json::ordered(&Value::Str(scope_id.to_string()));
        census::withheld(self.kinds, self.binding_gaps, &scope_key, Some(path), name)
            || all.iter().any(|b| b.kind == BINDING && !b.known && b.text("path") == Some(path))
    }

    /// The root bound once by a class or a def statement at the level of this file's module.
    fn statement_here(&self, b: &Read<'_>, r: &Read<'_>) -> Option<(&'static str, String)> {
        let path = r.text("path")?;
        let name = b.text("name")?;
        if b.text("path") != Some(path) {
            return None;
        }
        let one = self.module_level(path, name)?;
        if one.id() != b.id() {
            return None;
        }
        let of = match b.text("construct") {
            Some(CLASS_DEF) => "class_in_input",
            Some(FUNCTION_DEF) => "function_in_input",
            _ => return None,
        };
        let mut found = self.all.iter().filter(|m| m.kind == MODULE_NAME && m.known && m.text("path") == Some(path));
        let module = match (found.next(), found.next()) {
            (Some(m), None) => m.text("module")?,
            _ => return None,
        };
        Some((of, format!("{module}.{name}")))
    }
}
