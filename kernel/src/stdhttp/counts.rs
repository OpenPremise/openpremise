//! F-CNT, the counts the rows read as closures of this group. `stdhttp.command_binding_count`: one fact for each
//! stdhttp.handler_class fact, `n` the number of stdhttp.command_method facts whose `class` is its id; null where a
//! `base_unread`, `class_made_by_code`, `attribute_lookup_overridden` or `attribute_store_overridden` gap withholds that handler_class fact or the
//! handler_class fact of a read base, where any `command_method_set_on_instance` gap stands in the document, or where
//! a dynamic site names the class (its name literal, or its receiver written as the class's name) or a `do_`
//! literal. `stdhttp.construction_count`: one fact where the declaration
//! holds an app object of kind `app`, owner `app`, `n` the number of stdhttp.server_construction facts; null where a
//! file of the read set is not read (a gap of extent file, or an outcome other than the passing word), or where a
//! binding site the inventory reads is not known (a call's callee, a server class's base, the handler argument's).
//! A server class loaded as a value (F10's sentence: a reference of load context whose binding site resolves to a
//! T-SERVERS class or to a module-level class of the read set whose written bases reach one, and which is neither the
//! callee of a call nor a written base of a class) withholds the construction_count fact: one gap
//! `handler_class_not_read`, reason unread, at each such load's node, no field; the fact is then not known.
//! So does a load whose binding site is not known (a site the trunk writes not known, or none where one is owed),
//! neither a call's callee nor a class's written base: a site not known is not read as "no server class".
//! Stops: those
//! of the folder (mod.rs).

use super::{Draft, Facts, GapOn, Place, Release, finish, gap, gaps_of, handler_class_id, int, not_known, str_v, text};
use crate::json::Value;
use crate::trunk::step::{Handed, Made, PyInput, Returned, Status, Stop};
use std::collections::BTreeMap;

/// The step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let rel = super::release(p)?;
    let facts = Facts::new(given);
    let mut out = Vec::new();
    let mut covering: Vec<String> = Vec::new();
    for c in [
        "stdhttp.base_unread",
        "stdhttp.class_made_by_code",
        "stdhttp.attribute_lookup_overridden",
        "stdhttp.attribute_store_overridden",
    ] {
        for g in gaps_of(&facts, c)? {
            if let Some(w) = facts.s(g, "withholds_fact")? {
                covering.push(w.to_string());
            }
        }
    }
    let on_instance = !gaps_of(&facts, "stdhttp.command_method_set_on_instance")?.is_empty();
    let mut dynamic_names: Vec<String> = Vec::new();
    // the receivers dynamic sites are called on, as written (F2's sentence: a dynamic site naming the class)
    let mut dynamic_targets: Vec<String> = Vec::new();
    for d in facts.of("syn.dynamic_site") {
        if let Some(n) = facts.s(d, "name_literal")? {
            dynamic_names.push(n.to_string());
        }
        if let Some(t) = facts.s(d, "target")?
            && let Some(r) = facts.by_id("syn.reference", t)?
            && let Some(x) = facts.s(r, "dotted")?
        {
            dynamic_targets.push(x.to_string());
        }
    }
    for (d, w) in super::written_handler_classes(&facts, p, &rel)? {
        let id = handler_class_id(&facts, d)?;
        let mut n: i64 = 0;
        for m in facts.of(super::command_method::KIND) {
            if facts.s(m, "class")? == Some(id.as_str()) {
                n += 1;
            }
        }
        let mut ids = vec![id.clone()];
        for b in &w.read_bases {
            ids.push(handler_class_id(&facts, b)?);
        }
        let name = facts.s(d, "name")?.unwrap_or("");
        let dynamic = dynamic_names.iter().any(|x| x == name || x.starts_with(super::command_method::PREFIX))
            || dynamic_targets.iter().any(|x| x == name);
        let unknown = on_instance || dynamic || ids.iter().any(|i| covering.contains(i));
        out.push(Draft::known(
            "stdhttp.command_binding_count",
            vec![("class", str_v(&id)), ("n", if unknown { Value::Null } else { int(n) })],
        ));
    }
    let decl = super::declaration(p)?;
    if super::entries(&decl, "app_objects").iter().any(|(_, e)| text(e, "kind") == Some("app")) {
        let n = facts.of(super::server_construction::KIND).len() as i64;
        // a binding site the inventory reads not known (a call's callee, a server class's base, the handler
        // argument's): a construction there may not be seen, so the count is null, never 0 for it
        let mut unread = super::inventory_site_not_known(&facts)?;
        // a callee written as a call's result or as a subscript that may be a server class: not seen either
        if callee_not_seen(&facts)? {
            unread = true;
        }
        // the handler argument's: a `handler_class_computed` gap on a construction whose handler is written as a
        // name or a dotted name is written only where that name's binding site is not known
        for g in gaps_of(&facts, "stdhttp.handler_class_computed")? {
            let Some(w) = facts.s(g, "withholds_fact")? else { continue };
            if let Some(c) = facts.by_id(super::server_construction::KIND, w)?
                && matches!(facts.s(c, "handler_arg_form")?, Some("name") | Some("attribute_chain"))
            {
                unread = true;
            }
        }
        let gk = super::gap_kind(facts.kinds)?;
        for g in facts.of(gk) {
            if facts.s(g, "extent")? == Some("file") {
                unread = true;
            }
        }
        for o in facts.of("syn.file_outcome") {
            if facts.s(o, "outcome")? != Some("accepted") {
                unread = true;
            }
        }
        let mut count = Draft::known("stdhttp.construction_count", vec![("owner", str_v("app")), ("n", if unread { Value::Null } else { int(n) })]);
        // a server class loaded as a value: a construction through it is not seen, so the count is withheld by one
        // gap at each load's node (F10's and F-CNT's sentences)
        // a load of a server class, or of a site that cannot be told of none (a site not known, none where one is
        // owed, no single binding, no qualified name): a construction through it is not seen, so the count is
        // withheld by one gap at each load's node (F10's and F-CNT's sentences)
        let lib = library(p)?;
        let loads = loads(&facts, &rel, &lib)?;
        if !loads.is_empty() {
            let id = super::draft_id(facts.kinds, &count)?;
            for at in loads {
                out.push(gap(
                    facts.kinds,
                    GapOn {
                        construct: "stdhttp.handler_class_not_read",
                        at,
                        withholds_kind: "stdhttp.construction_count",
                        withholds_path: Value::Null,
                        withholds_fact: id.clone(),
                        withholds_field: None,
                        met_by: None,
                        reason: "unread",
                    },
                )?);
            }
            not_known(facts.kinds, &mut count, "unread")?;
        }
        out.push(count);
    }
    finish(given.kinds, out)
}

/// The places of the loads that withhold the construction count (F10's and F-CNT's sentences), each once, in the
/// order made: a reference whose root is written as a name, a leading part of whose written chain is loaded, where
/// that load is of a server class (its binding site resolves to a T-SERVERS class, or to a module-level class of the
/// read set whose written bases reach one), or where it cannot be told of no server class: the reference's binding
/// site not known, none written where one is owed, or a site that names no single binding or no qualified name. A
/// leading part is loaded where it is the receiver of an attribute (read, store, update or delete) or the value of a
/// subscript; the whole where the reference is of context load or update and is neither the callee of a call nor a
/// written base of a class; a subscript that is a class's written base is that base, and its root name no load; a
/// subscript that is a call's callee withholds where its root's site is known and its leading parts name a server
/// class or cannot be told to name none (F10's narrower sentence: the gap at the callee subscript's node), while a
/// site not known or none there nulls `n` alone (callee_not_seen). A reference the trunk writes not known withholds too. The gap stands at the
/// reference's own node, where the trunk's binding-site fact for it stands. An import binds and writes no
/// reference: it is no load. A reference in a file not read (a gap of extent file on it) is no load here.
fn loads(facts: &Facts, rel: &Release, lib: &Library) -> Result<Vec<Place>, Stop> {
    let mut out: Vec<Place> = Vec::new();
    let mut seen: Vec<(String, i64)> = Vec::new();
    for r in facts.of("syn.reference") {
        let (Some(path), Some(n)) = (facts.s(r, "path")?, facts.i(r, "node")?) else { return Err(Stop) };
        // a file under a gap at its extent is not read: no gap of this group at its nodes (the count is null by the
        // file sentence in make)
        if super::server_construction::file_not_read(facts, path)? {
            continue;
        }
        let withhold = if !matches!(r.status, Status::Known) {
            true
        } else {
            if facts.s(r, "root_form")? != Some("name") {
                continue;
            }
            let parts = facts.i(r, "parts")?.unwrap_or(1).max(1);
            let context = facts.s(r, "context")?;
            let (callee, base) = callee_or_base(facts, r)?;
            // the leading parts of the written chain that are loaded, by their count of parts from the root
            let subscript = facts.s(r, "form")? == Some("subscript_on_chain");
            let loaded: Vec<i64> = match facts.s(r, "form")? {
                Some("subscript_on_chain") if !callee && !base => (1..=parts).collect(),
                // a subscript that is a call's callee: its root's site known and of a server class (or not told of
                // none) withholds by a gap at the subscript's node; a site not known, or none, nulls n alone
                // (callee_not_seen, the inventory's sentence)
                Some("subscript_on_chain") if callee => (1..=parts).collect(),
                Some("name") | Some("attribute_chain") => {
                    let whole = matches!(context, Some("load") | Some("update")) && !callee && !base;
                    (1..=parts).filter(|k| *k < parts || whole).collect()
                }
                _ => Vec::new(),
            };
            // a call's callee of one part has no loaded part; it is read only for a name of another file
            let plain_callee = callee && !subscript;
            if loaded.is_empty() && !plain_callee {
                continue;
            }
            match own_site(facts, r, path, n)? {
                // none where one is owed: the half writes one for each known reference whose root is a name
                None => !(subscript && callee) && !loaded.is_empty(),
                Some(bs) if !matches!(bs.status, Status::Known) => !(subscript && callee) && !loaded.is_empty(),
                Some(bs) => {
                    let mut w = false;
                    for k in loaded {
                        if may_be_server(facts, rel, r, bs, k)? {
                            w = true;
                            break;
                        }
                    }
                    // a call whose callee is a name taken from another file of the read set, or a chain rooted at
                    // one: withheld at the callee's node
                    if !w && plain_callee && callee_taken_from_file(facts, bs)? {
                        w = true;
                    }
                    // a callee taken through a release module's name where the read set holds a module named like
                    // it: no name of the release, and no construction is written for it; withheld at its node
                    if !w && callee && !subscript
                        && let Some(q) = facts.s(bs, "qualified")?
                        && super::server_construction::taken_from_named_like(facts, rel, q)?
                    {
                        w = true;
                    }
                    // a chain that is a call's callee and that the sentence for a dotted callee cannot place
                    if !w && callee && !subscript && parts >= 2 && callee_chain_not_placed(facts, rel, lib, r, bs)? {
                        w = true;
                    }
                    // a callee named outside the input that is no T-SERVERS row, of a module the table does not list
                    if !w && callee && !subscript && callee_off_table(facts, rel, r, bs)? {
                        w = true;
                    }
                    w
                }
            }
        };
        if !withhold || seen.iter().any(|(p, x)| p == path && *x == n) {
            continue;
        }
        let Some(node) = facts.at_indexed("syn.node", path, n)? else { return Err(Stop) };
        seen.push((path.to_string(), n));
        out.push(Place::of(facts, node)?);
    }
    Ok(out)
}

/// Whether the leading `k` parts of a reference's written chain, its root's binding site known, name a server class
/// or cannot be told to name none. The root alone, by the site's target word: `outside_input` by the root's
/// qualified name (mod.rs `qualified`; none given: not told); `binding_in_input` by the module-level class it binds
/// and its bases' walk (no single binding named: not told where a binding found may bind a server class; a binding
/// that is no such class: none); `attribute_or_submodule` (a name taken by a from-import from a module of the input):
/// not told, but a submodule taken by name, which is none (taken_from_input); `module_in_input`, `builtin_name`,
/// `implicit_name` and `unbound`: none; no target: not told. More parts: `outside_input` by the qualified name of
/// those parts (none given: not told); `module_in_input`, `attribute_or_submodule` or no target: not told (a class of
/// that module may be named); an attribute of any other value (`binding_in_input`, `builtin_name`, `implicit_name`,
/// `unbound`): none (the value is reached only through loads of its own, each read here).
fn may_be_server(facts: &Facts, rel: &Release, r: &Made, bs: &Made, k: i64) -> Result<bool, Stop> {
    let root = facts.s(r, "root")?;
    let target = facts.s(bs, "target")?;
    if k == 1 {
        return Ok(match target {
            Some("outside_input") => match root {
                Some(root) => match super::qualified(facts, bs, root, root)? {
                    Some(q) if rel.servers.contains(&q) => true,
                    // a name the read set holds (the package's own file is no module of it, so the trunk writes the
                    // name outside the input): the submodule only where the package's own file leaves it in hand;
                    // a name inside a module of the read set, or of a package of it: not told
                    Some(q) => match in_input(facts, &q)? {
                        InInput::Module(m) => !submodule_in_hand(facts, m, last_part(&q))?,
                        InInput::Inside | InInput::OfPackage => true,
                        InInput::No => false,
                    },
                    None => true,
                },
                None => true,
            },
            Some("binding_in_input") => match facts.s(bs, "site")? {
                // no single binding named: not told where one of the name's bindings in the scope found may bind a
                // server class (an import or a class statement); a binding of any other construct binds a value,
                // and that value is reached only through loads of its own, each read here
                None => many_may_be_server(facts, bs, root)?,
                Some(_) => match super::class_of_site(facts, bs)? {
                    Some(d) => super::walk(facts, rel, d, &rel.servers)?.reached.is_some(),
                    None => false,
                },
            },
            Some("attribute_or_submodule") => taken_from_input(facts, bs)?,
            Some("module_in_input") | Some("builtin_name") | Some("implicit_name") | Some("unbound") => false,
            Some(_) | None => true,
        });
    }
    let (Some(root), Some(dotted)) = (root, facts.s(r, "dotted")?) else { return Ok(true) };
    let written: Vec<&str> = dotted.split('.').collect();
    if written.len() < k as usize {
        return Ok(true);
    }
    let prefix = written[..k as usize].join(".");
    Ok(match target {
        Some("outside_input") => match super::qualified(facts, bs, &prefix, root)? {
            Some(q) => rel.servers.contains(&q),
            None => true,
        },
        Some("binding_in_input") | Some("builtin_name") | Some("implicit_name") | Some("unbound") => false,
        Some(_) | None => true,
    })
}

/// A chain that is a call's callee, its root's binding site known, that the sentence for a dotted callee cannot
/// place, so that the count is withheld by a gap at the chain's node: the root a module of the read set; the root
/// bound more than once (its site names no single binding); or, THE ROOT BOUND BY AN IMPORT OF A MODULE (a plain
/// import, a dotted import's head, an import under another name), the written name's qualified name not given, or
/// reaching MORE THAN ONE PART beyond a module the release's server classes live in (a name reached through a name
/// of that module, which may be a server class under another module's name). A chain of one part more is read by
/// its name: a server class of the tables is a construction (server_construction.rs), any other name none. A ROOT
/// TAKEN BY A FROM-IMPORT (level 0) OF A NAME X FROM A MODULE T-SERVERS's ROWS LIVE IN (read from the table) is
/// read as the same chain written through the module (the module, X, the further parts): X a T-SERVERS class: the
/// root is a server class loaded as a receiver, withheld (may_be_server reads it, and so does this); X one of the
/// classes the table of the library's handler names is made from with EXACTLY ONE further part that is a name of
/// that table defined in X or in a class above X in its chain: a def of the release, no construction and no gap;
/// EVERY OTHER X AND EVERY OTHER COUNT OF PARTS: withheld at the chain's node. The import's module and level are
/// read from its syn.import fact at the binding's place; not found or not known: withheld. A root taken by a
/// from-import from any other module outside the input is not withheld here; callee_off_table withholds it. The modules are read from
/// the tables' own names, each less its last part.
fn callee_chain_not_placed(facts: &Facts, rel: &Release, lib: &Library, r: &Made, bs: &Made) -> Result<bool, Stop> {
    let (Some(root), Some(dotted)) = (facts.s(r, "root")?, facts.s(r, "dotted")?) else { return Ok(true) };
    match facts.s(bs, "target")? {
        Some("module_in_input") => Ok(true),
        Some("outside_input") => {
            let Some(site) = facts.s(bs, "site")? else { return Ok(true) };
            // the sentence is of a chain THROUGH A MODULE's NAME: its root bound by an import of a module. A root
            // taken by a from-import (a class or a function of that module) is no such chain: the call is of an
            // attribute of that name, read as before
            match facts.by_id("syn.binding", site)? {
                Some(b) => match facts.s(b, "construct")? {
                    Some("import") | Some("import_dotted_head") => {
                        // THE ALIAS (`import m as n`, m a release module): read as m only where its three tests
                        // hold (server_construction.rs alias_read); otherwise withheld at the chain's node
                        if super::server_construction::alias_read(facts, rel, bs)? == Some(false) {
                            return Ok(true);
                        }
                    }
                    Some("import_from") => return from_server_module(facts, rel, lib, bs, b, dotted),
                    Some(_) => return Ok(false),
                    None => return Ok(true),
                },
                None => return Ok(true),
            }
            let Some(q) = super::qualified(facts, bs, dotted, root)? else { return Ok(true) };
            let beyond = |m: &str| q.strip_prefix(m).and_then(|x| x.strip_prefix('.')).is_some_and(|x| x.contains('.'));
            Ok(rel.servers.iter().any(|s| s.rsplit_once('.').is_some_and(|(m, _)| beyond(m))))
        }
        _ => Ok(false),
    }
}

/// A CALLEE TAKEN FROM ANOTHER FILE OF THE READ SET: whether a call's callee (a name, or a chain's root), its site
/// known, is a name bound by a from-import from another file of the read set: the site's target
/// `attribute_or_submodule` (a name taken from a module of the input, at level 0 or relative), or `outside_input`
/// where the site's qualified name lies in the read set (a module of it, a name inside one, or a name of a package
/// one of them lies in: the package's own file is no module of the read set). No sentence says what a name of
/// another file is, so the count is withheld at the callee's node; server_construction.rs writes no construction
/// there (mod.rs `qualified` gives no name for such a site, and none of the read set is a T-SERVERS name).
fn callee_taken_from_file(facts: &Facts, bs: &Made) -> Result<bool, Stop> {
    match facts.s(bs, "target")? {
        Some("attribute_or_submodule") => Ok(true),
        Some("outside_input") => match facts.s(bs, "qualified")? {
            Some(q) => Ok(!matches!(in_input(facts, q)?, InInput::No)),
            None => Ok(false),
        },
        _ => Ok(false),
    }
}

/// A chain callee whose root's one binding `b` is a from-import (callee_chain_not_placed): where it is of level 0 from
/// a module T-SERVERS's rows live in, whether the chain, read through the module, withholds the count. Any other
/// module: not withheld here (false; callee_off_table reads it).
fn from_server_module(facts: &Facts, rel: &Release, lib: &Library, bs: &Made, b: &Made, dotted: &str) -> Result<bool, Stop> {
    let (Some(path), Some(n)) = (facts.s(b, "path")?, facts.i(b, "node")?) else { return Ok(true) };
    let Some(imp) = facts.at("syn.import", path, n)? else { return Ok(true) };
    if !matches!(imp.status, Status::Known) {
        return Ok(true);
    }
    let Some(module) = facts.s(imp, "module")? else { return Ok(true) };
    if !rel.server_modules.contains(module) {
        return Ok(false);
    }
    if facts.i(imp, "level")? != Some(0) {
        return Ok(true);
    }
    let Some(x) = facts.s(bs, "qualified")? else { return Ok(true) };
    if x.rsplit_once('.').map(|(m, _)| m) != Some(module) {
        return Ok(true);
    }
    // (a) a server class of the tables: the load that withholds
    if rel.servers.contains(x) {
        return Ok(true);
    }
    // (b) one of the handler classes and exactly one part more, a def of the table in X or above it
    let parts: Vec<&str> = dotted.split('.').collect();
    if parts.len() == 2
        && let Some(chain) = lib.chains.get(x)
        && let Some(by) = lib.defined.get(parts[1])
        && by.iter().any(|c| chain.contains(c))
    {
        return Ok(false);
    }
    // (c) every other
    Ok(true)
}

/// A CALLEE OFF THE TABLE: a call's callee (a name, or a chain whose root is a name), its root's site `outside_input`,
/// whose qualified name (mod.rs `qualified`: the import's module, the imported name, the written parts) is no
/// T-SERVERS class and lies in a module the table does not list (the name less its last part is no module T-SERVERS's
/// rows live in), or has no qualified name. T-SERVERS lists each class under the module that defines it; another
/// module may bind a server class, or a server module, under a name of its own (`from xmlrpc.server import
/// socketserver`, then `socketserver.TCPServer(...)`; `wsgiref.simple_server.HTTPServer`), and the table does not say
/// which. So such a callee is not told to be no server class: the count is withheld at its node. A callee in a module
/// the table lists that is no row of it is read as no server class, as before.
fn callee_off_table(facts: &Facts, rel: &Release, r: &Made, bs: &Made) -> Result<bool, Stop> {
    if facts.s(bs, "target")? != Some("outside_input") {
        return Ok(false);
    }
    let (Some(root), Some(dotted)) = (facts.s(r, "root")?, facts.s(r, "dotted")?) else { return Ok(true) };
    let Some(q) = super::qualified(facts, bs, dotted, root)? else { return Ok(true) };
    if rel.servers.contains(&q) {
        return Ok(false);
    }
    Ok(match q.rsplit_once('.') {
        Some((m, _)) => !rel.server_modules.contains(m),
        None => true,
    })
}

/// The release's table of the library's handler names (T-LIBRARY-HANDLER-NAMES: each def of the class bodies of the
/// handler classes it is made from, with the classes that define it), and, for each of those classes, its chain as
/// T-CLASSES writes it (the class and every class above it). A class with no T-CLASSES row has no chain here, so a
/// chain through it is withheld. Read from the one pinned table; not of its form: a stop.
struct Library {
    defined: BTreeMap<String, Vec<String>>,
    chains: BTreeMap<String, Vec<String>>,
}

fn library(p: &PyInput) -> Result<Library, Stop> {
    let bytes = p.tables.get(super::RELEASE_TABLES).ok_or(Stop)?;
    let doc = crate::json::parse_unique(bytes).map_err(|_| Stop)?;
    let tables = doc.get("tables").ok_or(Stop)?;
    let rows = |name: &str| -> Result<Vec<&Value>, Stop> {
        match tables.get(name).and_then(|t| t.get("rows")) {
            Some(Value::Arr(a)) => Ok(a.iter().collect()),
            _ => Err(Stop),
        }
    };
    let mut defined: BTreeMap<String, Vec<String>> = BTreeMap::new();
    let mut made_from: Vec<String> = Vec::new();
    for r in rows("T-LIBRARY-HANDLER-NAMES")? {
        let name = r.get("name").and_then(Value::as_str).ok_or(Stop)?.to_string();
        let Some(Value::Arr(by)) = r.get("defined") else { return Err(Stop) };
        let mut classes = Vec::new();
        for d in by {
            let c = d.get("class_").and_then(Value::as_str).ok_or(Stop)?.to_string();
            if !made_from.contains(&c) {
                made_from.push(c.clone());
            }
            classes.push(c);
        }
        defined.insert(name, classes);
    }
    let mut chains: BTreeMap<String, Vec<String>> = BTreeMap::new();
    for r in rows("T-CLASSES")? {
        let Some(c) = r.get("class_").and_then(Value::as_str) else { return Err(Stop) };
        if !made_from.iter().any(|m| m == c) {
            continue;
        }
        let Some(Value::Arr(steps)) = r.get("chain") else { return Err(Stop) };
        let mut chain = Vec::new();
        for st in steps {
            chain.push(st.get("class_").and_then(Value::as_str).ok_or(Stop)?.to_string());
        }
        chains.insert(c.to_string(), chain);
    }
    Ok(Library { defined, chains })
}

/// A name taken by a from-import from a module of the input (its site's target `attribute_or_submodule`, its
/// `qualified` that module's name, a point, the name): whether it may name a server class. The site's qualified name
/// itself the pysyn.module_name of a file of the read set (a submodule taken by name): a module, none, ONLY WHERE THE
/// PACKAGE's OWN FILE LEAVES IT IN HAND (submodule_in_hand); else it is read as a name of another file: not told.
/// EVERY OTHER SUCH NAME MAY: the count is withheld at its load, whatever binds the name in that module. The name's
/// bindings there are not asked: the module's name can be bound again from outside its own file (a store to an
/// attribute of the module object by any file that holds it), and no fact tells that such a store is absent.
fn taken_from_input(facts: &Facts, bs: &Made) -> Result<bool, Stop> {
    let Some(q) = facts.s(bs, "qualified")? else { return Ok(true) };
    match in_input(facts, q)? {
        InInput::Module(m) => Ok(!submodule_in_hand(facts, m, last_part(q))?),
        _ => Ok(true),
    }
}

/// Where a qualified name lies against the modules of the read set (their pysyn.module_name facts): the module of a
/// file itself; a name inside such a module; a name of a package one of them lies in (`p.x` where some module is
/// `p.y`, the package's own file no module of the read set); none of these.
enum InInput<'a> {
    Module(&'a Made),
    Inside,
    OfPackage,
    No,
}

fn in_input<'a>(facts: &Facts<'a>, q: &str) -> Result<InInput<'a>, Stop> {
    let package = q.rsplit_once('.').map(|(a, _)| a);
    let mut out = InInput::No;
    for x in facts.of("pysyn.module_name") {
        let Some(m) = facts.s(x, "module")? else { continue };
        if m == q {
            return Ok(InInput::Module(*x));
        }
        if q.strip_prefix(m).is_some_and(|r| r.starts_with('.')) {
            out = InInput::Inside;
        } else if matches!(out, InInput::No) && package.is_some_and(|p| m.strip_prefix(p).is_some_and(|r| r.starts_with('.'))) {
            out = InInput::OfPackage;
        }
    }
    Ok(out)
}

/// The last part of a dotted name.
fn last_part(q: &str) -> &str {
    q.rsplit_once('.').map_or(q, |(_, b)| b)
}

/// THE SUBMODULE IN HAND: whether the package's own file leaves the submodule `m` (a pysyn.module_name fact) in hand
/// under the name `name`. The package's own file is the `__init__.py` of the folder of m's file (of the folder above,
/// where m's file is itself a package's own file). It leaves it in hand only where that file is in the read set (a
/// syn.file_outcome of the passing word), binds the name by no construct at its level and holds no star import, each
/// told by facts: no syn.binding or syn.definition of that file of that name; no syn.binding, syn.definition or
/// syn.import of that file not known; no gap withholding those kinds (or every kind) at the input, the file or a
/// scope of the file (a star import is such a gap, `pysyn.star_import`), save the gap that the submodule binds the
/// package's name from outside the file (`pysyn.submodule_bound_from_outside`) for this name alone, which is the
/// submodule's own binding the sentence reads. Anything not told: not in hand.
fn submodule_in_hand(facts: &Facts, m: &Made, name: &str) -> Result<bool, Stop> {
    let Some(path) = facts.s(m, "path")? else { return Ok(false) };
    let Some((mut folder, _)) = path.rsplit_once('/') else { return Ok(false) };
    if facts.b(m, "is_package_init")? != Some(false) {
        if facts.b(m, "is_package_init")?.is_none() {
            return Ok(false);
        }
        let Some((up, _)) = folder.rsplit_once('/') else { return Ok(false) };
        folder = up;
    }
    let own = format!("{folder}/__init__.py");
    let own = own.as_str();
    let mut read = false;
    for o in facts.of("syn.file_outcome") {
        if facts.s(o, "path")? == Some(own) {
            if !matches!(o.status, Status::Known) || facts.s(o, "outcome")? != Some("accepted") {
                return Ok(false);
            }
            read = true;
        }
    }
    if !read {
        return Ok(false);
    }
    for kind in ["syn.binding", "syn.definition", "syn.import"] {
        for b in facts.of(kind) {
            let p = facts.s(b, "path")?;
            if p.is_none() || (p == Some(own) && !matches!(b.status, Status::Known)) {
                return Ok(false);
            }
            if p == Some(own) && kind != "syn.import" && facts.s(b, "name")? == Some(name) {
                return Ok(false);
            }
        }
    }
    let mut scopes: Vec<String> = Vec::new();
    for sc in facts.of("syn.scope") {
        if facts.s(sc, "path")? == Some(own) {
            scopes.push(facts.id(sc)?);
        }
    }
    let gk = super::gap_kind(facts.kinds)?;
    for g in facts.of(gk) {
        let wk = facts.s(g, "withholds_kind")?;
        if !matches!(wk, None | Some("syn.binding") | Some("syn.definition") | Some("syn.import")) {
            continue;
        }
        if facts.s(g, "construct")? == Some("pysyn.submodule_bound_from_outside") && facts.s(g, "withholds_name")? == Some(name) {
            continue;
        }
        let on_file = facts.s(g, "extent")? == Some("input")
            || facts.s(g, "path")? == Some(own)
            || facts.s(g, "withholds_path")? == Some(own)
            || facts.s(g, "withholds_scope")?.is_some_and(|x| scopes.iter().any(|s| s == x));
        if on_file {
            return Ok(false);
        }
    }
    Ok(true)
}

/// Whether a name with no single binding named by its site has, in the scope the site found, a binding of an import
/// or a class statement (each may bind a server class); a scope or name not given: not told.
fn many_may_be_server(facts: &Facts, bs: &Made, root: Option<&str>) -> Result<bool, Stop> {
    let (Some(scope), Some(root)) = (facts.s(bs, "scope_found")?, root) else { return Ok(true) };
    for b in facts.of("syn.binding") {
        if facts.s(b, "scope")? == Some(scope)
            && facts.s(b, "name")? == Some(root)
            && matches!(
                facts.s(b, "construct")?,
                Some("import") | Some("import_dotted_head") | Some("import_from") | Some("import_submodule_side") | Some("class_def") | None
            )
        {
            return Ok(true);
        }
    }
    Ok(false)
}

/// A reference's own syn.binding_site: the site whose `reference` operand names it. A site the trunk writes not
/// known carries that operand null; the half writes every site with the reference's own identity operands, its path
/// and node (pysyn/resolve.rs, the step `resolve`: "the binding site's id, by its identity operands: the reference's
/// own place"), so a site not known is the one of the reference's own identity.
fn own_site<'a>(facts: &Facts<'a>, r: &Made, path: &str, n: i64) -> Result<Option<&'a Made>, Stop> {
    let id = facts.id(r)?;
    if let Some(bs) = facts.first_with("syn.binding_site", "reference", &id)? {
        return Ok(Some(bs));
    }
    match facts.at_indexed("syn.binding_site", path, n)? {
        Some(bs) if !matches!(bs.status, Status::Known) => Ok(Some(bs)),
        _ => Ok(None),
    }
}

/// Whether a reference is the callee of a call, and whether it is a written base of a class, by the trunk's
/// syn.enclosure fact its `parent_role` names (the reference's place in its parent node): role `func` of a `Call`,
/// role `bases` of a `ClassDef`. Where that fact is not found, neither: the reference is read as a load, the
/// withheld side.
fn callee_or_base(facts: &Facts, r: &Made) -> Result<(bool, bool), Stop> {
    let Some(e) = facts.s(r, "parent_role")? else { return Ok((false, false)) };
    let Some(enc) = facts.by_id_indexed("syn.enclosure", e)? else { return Ok((false, false)) };
    let (role, class) = (facts.s(enc, "role")?, facts.s(enc, "ancestor_class")?);
    Ok((role == Some("func") && class == Some("Call"), role == Some("bases") && class == Some("ClassDef")))
}

/// Whether a call's callee is written so that the construction it may be is not seen (F-CNT's BINDING SITE NOT KNOWN
/// sentence, the inventory's): a callee that is a call's result, or a subscript whose root name's binding site is not
/// known or none where one is owed. The count's `n` is then null, with no gap of its own. A subscript callee whose
/// root's site is known and may name a server class is no case of this: it withholds the count by a gap (loads()).
fn callee_not_seen(facts: &Facts) -> Result<bool, Stop> {
    for c in facts.of("syn.call") {
        if facts.s(c, "callee_form")? == Some("call") {
            return Ok(true);
        }
    }
    for r in facts.of("syn.reference") {
        if !matches!(r.status, Status::Known)
            || facts.s(r, "form")? != Some("subscript_on_chain")
            || facts.s(r, "root_form")? != Some("name")
            || !callee_or_base(facts, r)?.0
        {
            continue;
        }
        let (Some(path), Some(n)) = (facts.s(r, "path")?, facts.i(r, "node")?) else { return Err(Stop) };
        match own_site(facts, r, path, n)? {
            None => return Ok(true),
            Some(bs) if !matches!(bs.status, Status::Known) => return Ok(true),
            Some(_) => {}
        }
    }
    Ok(false)
}
