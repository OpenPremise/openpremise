//! The maker of the definition edge (`syn.definition_edge`): for a known call whose callee is one name, and for a
//! known class base written as one name, that stands inside a definition, the one fact that the call or the base
//! names another definition of the input by one of three closed forms: a name bound once in an enclosing scope to a
//! definition (`call_by_name`), a class's written base (`class_base`), and a `from` import each of whose hops is fixed
//! the same way (`call_by_import`). It is a syntactic reference, never a statement that a call happens at run time.
//! One call or base gives at most one fact, at the call's or the base's own place; `binding_site` names the one
//! binding site read, the callee's or the base's.
//!
//! `from` is never null: it is the nearest definition, a function or a class, that encloses the scope the callee's
//! reference stands in (the scope its binding site was read from), walking the scope chain upward. A scope opened for
//! a definition's own parts (its annotations, its type parameters, a bound or a default of one) is owned by that
//! definition; a lambda and a comprehension are scopes and no definition, so the walk goes on through them; a
//! decorator and a parameter's default stand in the scope around the definition. For a base `from` is the class
//! whose base it is. A call or a base that stands in no definition gives no edge fact. The walk never goes on past a
//! definition that is not known: where the nearest definition around a call, or a base's class, is not known, the
//! edge is written not known with one gap derived from the gap that withholds that definition whole, and never from
//! a farther definition. A call whose callee is one name but at whose own start no name reference stands (a callee
//! written in parentheses) gives no edge fact.
//!
//! The walk from the binding site: where the site has one binding (`sites` one, not falling through), that binding
//! is a definition's, not decorated, and the edge is to that definition; where it is a `from` import, the walk goes
//! to the import's target, and from the target's module and name to that module's own binding of the name, bound
//! once, and on, each hop to a module and name not yet walked on this walk. The link maker makes no chain of more
//! than one link, so every hop after the first is this maker's own walk. No bound on hops is set: a chain that comes
//! back is written not known with a gap of the link maker's row for a cycle; a chain that ends is walked to its end.
//! A name bound more than once, a parameter, an assignment, a decorated definition, a builtin, an unbound name, a
//! module outside the input or a name its module does not bind gives no edge fact; a call on an attribute, a method's
//! first parameter's among them, is no call of these forms and gives none either.
//!
//! Where the walk meets a gap that withholds what it needed (the binding site, a link, a binding, a count, a scope,
//! an import, an import target or a definition it read), the edge is written not known with one gap of extent fact
//! naming it, at the fact's own place, its construct and reason the met gap's and its ground by `links::ground_of`;
//! never a shorter edge and never no fact. A fact it read that is not known and that no gap withholds whole is a
//! fault of ours, and the step's stop. Under a gap of the input's extent of the outcome maker's rows it writes no
//! edge and one gap of that extent for the kind (`links::input_derived`), first. It reads only the facts the steps
//! before it made, in the form `links.rs` states, runs and imports nothing of the input and holds no state. Its
//! facts follow the order of the handed calls and bases; its gaps follow its facts.
//!
//! AN EDGE IS NEVER KNOWN BENEATH A GAP OVER ITS OWN KIND. Before an edge is written known the maker asks `met` for
//! a gap an earlier step wrote that withholds the edge's kind at an extent covering the edge's place (the whole
//! input, its file, the callee's scope, or the edge itself), and where one stands, the first in the document's
//! order, the edge is written not known with one gap of extent fact naming it, its construct and its reason that
//! gap's; the hops into a module ask the same kind among the kinds they read.

use super::links::{
    BINDING, COUNT, DECLARATION, DYNAMIC, Gap, LINK, REFERENCE, Read, Reading, SCOPE, Stop, derived, gap_fact,
    gap_keys, gap_kind, input_derived, kind, made, not_known, own_id, read_handed, stop, text,
};
use super::fact_index::Index;
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status};

/// The edge kind.
const EDGE: &str = "syn.definition_edge";

/// The kinds it reads beside the links' own, each by its id.
const CALL: &str = "syn.call";
const BASE: &str = "syn.class_base";
const DEFINITION: &str = "syn.definition";
const SITE: &str = "syn.binding_site";
const IMPORT: &str = "syn.import";
const TARGET: &str = "syn.import_target";

/// The kinds a gap met at a hop into a module may withhold: what the hop reads, and the edge's own kind.
const HOP_READS: [&str; 10] = [SCOPE, DECLARATION, BINDING, COUNT, DEFINITION, DYNAMIC, IMPORT, TARGET, LINK, EDGE];

/// The kind asked of the gaps before an edge is written known: its own.
const OWN: [&str; 1] = [EDGE];

/// The definition kinds an edge's `from` and `to` may be: a lambda is a scope and no definition of these.
const DEFINITIONS: [&str; 2] = ["function", "class"];

/// The binding constructs of a definition, and of a `from` import.
const DEFINES: [&str; 2] = ["function_def", "class_def"];
const IMPORT_FROM: &str = "import_from";

/// The link maker's row for a chain of imports that comes back, and its reason.
const CYCLE: &str = "pysyn.import_cycle";
const UNSUPPORTED: &str = "unsupported";

/// Where one walk ends.
enum End<'a> {
    /// A definition, and whether a hop through an import was walked.
    To(&'a Read<'a>, bool),
    /// No edge of the three forms.
    None,
    /// A gap met, or the walk's own cycle gap.
    NotKnown(Gap),
}

/// Whether two operands hold one text or one number; a null, or any other value, is equal to nothing.
fn equal(a: Option<&Value>, b: Option<&Value>) -> bool {
    match (a, b) {
        (Some(Value::Str(x)), Some(Value::Str(y))) | (Some(Value::Int(x)), Some(Value::Int(y))) => x == y,
        _ => false,
    }
}

/// Two facts at one operand of the place group.
fn same(a: &Read<'_>, b: &Read<'_>, operand: &str) -> bool {
    equal(a.val(operand), b.val(operand))
}

/// Whether a fact's operand is the boolean true.
fn yes(f: &Read<'_>, operand: &str) -> bool {
    matches!(f.val(operand), Some(Value::Bool(true)))
}

/// The nearest definition, a function or a class, that owns a scope of the chain from `start` upward, or the nearest
/// owner that is a definition not known, past which the walk does not go; none where the walk reaches a module or
/// the scope outside every file. Each step goes to a parent, and no walk passes more scopes than the facts hold.
fn enclosing<'a>(ix: &Index<'a>, start: Option<&'a str>) -> Option<&'a Read<'a>> {
    let mut at = start.and_then(|s| ix.scope_at(s));
    for _ in 0..=ix.all.len() {
        let sc = at?;
        // the scan of the owner's definition by its id (base edges.rs:116), on the facts of that id
        if let Some(d) =
            sc.at_ref("owner").and_then(|o| ix.first(&[ix.id(o)], |d| d.kind == DEFINITION && d.id() == Some(o)))
            && (!d.known || DEFINITIONS.contains(&d.text("definition_kind").unwrap_or_default()))
        {
            return Some(d);
        }
        at = sc.at_ref("parent").and_then(|p| ix.scope_at(p));
    }
    None
}

/// The walk from one binding: to the definition it is, or through `from` imports, each hop to a module and name not
/// yet walked, to the definition their last binding is.
fn hops<'a>(
    ix: &Index<'a>,
    gap_id: &str,
    keys: &super::links::GapKeys<'_>,
    first: &'a Read<'a>,
    place: &[(&'static str, Value)],
    me: &Option<String>,
) -> Result<End<'a>, Stop> {
    let derive = |g: &Read<'_>| End::NotKnown(derived(gap_id, keys, g, EDGE, place.to_vec(), me.clone(), None));
    let mut b = first;
    let mut walked: Vec<(&str, &str)> = Vec::new();
    let mut through = false;
    loop {
        if !b.known {
            return ix.gap_of(keys, b.id()).map(derive).ok_or(Stop::NothingRead);
        }
        match b.text("construct") {
            Some(c) if DEFINES.contains(&c) => {
                if yes(b, "decorated") {
                    return Ok(End::None);
                }
                // the scan of base edges.rs:149: the definitions at the binding's place (path and node), every one
                // `same` takes, the scan's own test
                let Some(d) = ix.first(&[ix.at_node(DEFINITION, "path", b.val("path"), b.val("node"))], |d| {
                    d.kind == DEFINITION && same(d, b, "path") && same(d, b, "node")
                }) else {
                    return Err(Stop::NothingRead);
                };
                if !d.known {
                    return ix.gap_of(keys, d.id()).map(derive).ok_or(Stop::NothingRead);
                }
                if d.int("decorators")?.is_some_and(|n| n > 0) {
                    return Ok(End::None);
                }
                return Ok(End::To(d, through));
            }
            Some(IMPORT_FROM) => {}
            _ => return Ok(End::None),
        }
        // the import at the binding's place, and its target
        // the scans of base edges.rs:165 and 171, on the imports at the binding's place and the targets whose
        // site path and node are the import's
        let Some(imp) =
            ix.first(&[ix.at_node(IMPORT, "path", b.val("path"), b.val("node"))], |i| i.kind == IMPORT && same(i, b, "path") && same(i, b, "node"))
        else {
            return Err(Stop::NothingRead);
        };
        if !imp.known {
            return ix.gap_of(keys, imp.id()).map(derive).ok_or(Stop::NothingRead);
        }
        let Some(t) = ix.first(&[ix.at_node(TARGET, "site_path", imp.val("path"), imp.val("node"))], |t| {
            t.kind == TARGET && equal(t.val("site_path"), imp.val("path")) && same(t, imp, "node")
        }) else {
            return Err(Stop::NothingRead);
        };
        if !t.known {
            return ix.gap_of(keys, t.id()).map(derive).ok_or(Stop::NothingRead);
        }
        let (Some(path), Some(name)) = (t.text("path"), imp.text("imported")) else { return Ok(End::None) };
        if yes(t, "outside_input") {
            return Ok(End::None);
        }
        // a module and name walked before on this walk: the chain comes back
        if walked.contains(&(path, name)) {
            return Ok(End::NotKnown(Gap {
                construct: CYCLE.to_string(),
                withheld: EDGE,
                place: place.to_vec(),
                fact: me.clone(),
                field: None,
                cap: None,
                met_by: None,
                reason: UNSUPPORTED.to_string(),
            }));
        }
        walked.push((path, name));
        through = true;
        // the named module's own scope, its count of the name and its one binding of it
        // the scans of base edges.rs:199-207: the scopes of the path, and the bindings of the scope and the name
        let module = ix.first(&[ix.keyed(SCOPE, "path", Some(path))], |s| {
            s.kind == SCOPE && s.known && s.text("path") == Some(path) && s.text("scope_kind") == Some("module")
        });
        let count = module.and_then(|m| ix.count_at(m.id(), name));
        let bound: Vec<&Read<'_>> = module.map_or(Vec::new(), |m| {
            ix.every(&[ix.scoped(BINDING, m.id(), Some(name))], |x| {
                x.kind == BINDING && x.at_ref("scope") == m.id() && x.text("name") == Some(name)
            })
        });
        let mut read: Vec<&str> = [imp.id(), t.id()].into_iter().flatten().collect();
        read.extend(module.and_then(Read::id));
        read.extend(count.and_then(Read::id));
        for x in &bound {
            read.extend(x.id());
        }
        let reading = Reading { scope: module.and_then(Read::id), path: Some(path), name: Some(name), facts: read };
        if let Some(g) = ix.met(keys, &HOP_READS, &reading) {
            return Ok(derive(g));
        }
        let Some(_) = module else { return Err(Stop::NothingRead) };
        // a name the module does not bind, or binds more than once: no edge
        if count.map_or(Ok(None), |c| c.int("count"))? != Some(1) {
            return Ok(End::None);
        }
        let Some(next) = bound.first() else { return Err(Stop::NothingRead) };
        b = next;
    }
}

/// The step: one edge fact for each known call by one name and each known base of one name that stands in a
/// definition and whose walk ends at a definition of the input or meets a gap, or whose nearest definition is not
/// known, then their gaps; under a gap of the input's extent of the outcome maker's rows, no edge and one gap for the
/// kind (links.rs, `input_derived`).
pub fn edges(given: &Handed) -> Returned {
    let kinds = given.kinds;
    let edge = kind(kinds, EDGE).map_err(stop)?;
    let gap = gap_kind(kinds).map_err(stop)?;
    let keys = gap_keys(gap).map_err(stop)?;
    if let Some(g) = input_derived(kinds, given.made, EDGE).map_err(stop)? {
        return Ok(vec![g]);
    }
    let all = read_handed(given).map_err(stop)?;
    // the one index over the facts read, built once for the step (fact_index.rs)
    let ix = Index::new(&all, &gap.id, &keys);
    let mut out: Vec<Made> = Vec::new();
    let mut gaps: Vec<Gap> = Vec::new();
    let sources = all.iter().filter(|f| {
        f.known
            && ((f.kind == CALL && f.text("callee_form") == Some("name"))
                || (f.kind == BASE && f.text("form") == Some("name") && !yes(f, "is_keyword")))
    });
    for f in sources {
        let is_base = f.kind == BASE;
        // the callee's or the base's reference, at the place where the call or the base starts; a call whose callee
        // starts after it (a name in parentheses) gives no fact, and a base, whose place is its name's, has one
        // the scan of base edges.rs:252: the references at the source's path, line and col
        let Some(r) = ix.first(&[ix.at_line_col(REFERENCE, f.val("path"), f.val("line"), f.val("col"))], |r| {
            r.kind == REFERENCE
                && r.known
                && r.text("form") == Some("name")
                && same(r, f, "path")
                && same(r, f, "line")
                && same(r, f, "col")
        }) else {
            if is_base {
                return Err(stop(Stop::NothingRead));
            }
            continue;
        };
        // `from`: for a base the class whose base it is; for a call the nearest definition around its read; either
        // may be a definition not known
        let from = if is_base {
            f.at_ref("class").and_then(|c| ix.first(&[ix.id(c)], |d| d.kind == DEFINITION && d.id() == Some(c)))
        } else {
            enclosing(&ix, r.at_ref("scope"))
        };
        let Some(from) = from else { continue };
        let place = f.place();
        let me = own_id(kinds, edge, &place).map_err(stop)?;
        // a `from` not known: the edge not known, its gap derived from the one that withholds that definition
        if !from.known {
            let Some(g) = ix.gap_of(&keys, from.id()) else {
                return Err(stop(Stop::NothingRead));
            };
            let mut values = place.clone();
            values.push(("language", text("python")));
            let g = derived(&gap.id, &keys, g, EDGE, place, me, None);
            out.push(made(edge, not_known(&g).map_err(stop)?, values).map_err(stop)?);
            gaps.push(g);
            continue;
        }
        // the one binding site read: the reference's own
        // the scan of base edges.rs:288: the binding sites at the reference's place
        let Some(site) =
            ix.first(&[ix.at_node(SITE, "path", r.val("path"), r.val("node"))], |s| s.kind == SITE && same(s, r, "path") && same(s, r, "node"))
        else {
            return Err(stop(Stop::NothingRead));
        };
        let end = if !site.known {
            match ix.gap_of(&keys, site.id()) {
                Some(g) => End::NotKnown(derived(&gap.id, &keys, g, EDGE, place.clone(), me.clone(), None)),
                None => return Err(stop(Stop::NothingRead)),
            }
        } else if site.int("sites").map_err(stop)? != Some(1)
            || yes(site, "falls_through")
            || !matches!(site.text("target"), Some("binding_in_input" | "attribute_or_submodule"))
        {
            End::None
        } else {
            // the site's link, where it names one: a link not known is its gap met
            let link = site.at_ref("link").and_then(|l| ix.first(&[ix.id(l)], |x| x.kind == LINK && x.id() == Some(l)));
            match link {
                Some(l) if !l.known => match ix.gap_of(&keys, l.id()) {
                    Some(g) => End::NotKnown(derived(&gap.id, &keys, g, EDGE, place.clone(), me.clone(), None)),
                    None => return Err(stop(Stop::NothingRead)),
                },
                _ => match site.at_ref("site").and_then(|b| ix.first(&[ix.id(b)], |x| x.kind == BINDING && x.id() == Some(b))) {
                    Some(b) => hops(&ix, &gap.id, &keys, b, &place, &me).map_err(stop)?,
                    None => return Err(stop(Stop::NothingRead)),
                },
            }
        };
        let mut values = place;
        match end {
            End::None => continue,
            End::NotKnown(g) => {
                values.push(("language", text("python")));
                out.push(made(edge, not_known(&g).map_err(stop)?, values).map_err(stop)?);
                gaps.push(g);
            }
            End::To(to, through) => {
                // a gap over the edge's own kind that covers its place: the edge not known, before it is written known
                let reading = Reading {
                    scope: r.at_ref("scope"),
                    path: f.text("path"),
                    name: r.text("root"),
                    facts: me.as_deref().into_iter().collect(),
                };
                if let Some(g) = ix.met(&keys, &OWN, &reading) {
                    let g = derived(&gap.id, &keys, g, EDGE, values.clone(), me.clone(), None);
                    values.push(("language", text("python")));
                    out.push(made(edge, not_known(&g).map_err(stop)?, values).map_err(stop)?);
                    gaps.push(g);
                    continue;
                }
                let edge_kind = if is_base {
                    "class_base"
                } else if through {
                    "call_by_import"
                } else {
                    "call_by_name"
                };
                let id = |x: &Read<'_>| x.owned_id().map_or(Value::Null, Value::Str);
                values.push(("from", id(from)));
                values.push(("to", id(to)));
                values.push(("edge_kind", text(edge_kind)));
                values.push(("via_call", if is_base { Value::Null } else { id(f) }));
                values.push(("via_base", if is_base { id(f) } else { Value::Null }));
                values.push(("binding_site", id(site)));
                values.push(("language", text("python")));
                out.push(made(edge, Status::Known, values).map_err(stop)?);
            }
        }
    }
    for g in &gaps {
        out.push(gap_fact(gap, &keys, g).map_err(stop)?);
    }
    Ok(out)
}
