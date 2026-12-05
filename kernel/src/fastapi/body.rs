//! The reading of a guard's body against the two closed lists of statement forms (the profile's operand table, "The
//! closed lists of a guard's body"). Every top-level statement of the callee's own body is held to a form of list G
//! (the guard-form row's) or list R (the first rung's); a statement of neither, a statement under one that the form
//! does not allow, a top-level return or raise that is not the last statement, or statements of both lists read
//! `outside_list`. Each expression a form names is found by a fact: the statement's class by syn.statement, a test
//! by the pysyn.comparison tied to the `if` (`test_of`: by the enclosure at the comparison's node, and by nothing
//! else), a call by syn.call at the node under its statement at role `value` or
//! `exc` or at the comparison's `left` node, an argument by syn.call_argument and its syn.literal, a name by
//! syn.binding_site. Where a form asks a thing no fact of this tree tells (the sign an integer is written with;
//! which literal an assignment's value is), the body reads `unread` and `absent` is set: the maker writes the gap.
//! FORM 2's TEST is read by the absence reading's one closed list (absence.rs `first_test`, its v the header read):
//! credited where it is true for a missing header and for one sent empty alone; a test that misses one of the two
//! (`none_only`, `absent_false`) is of list G and credits nothing (`raises_test_misses_a_value`).

use std::collections::BTreeSet;

use super::{Facts, Q_ERROR, Taken, absence, tried};
use crate::json::Value;
use crate::trunk::step::{Made, Status, Stop};

/// What a body reads: its list word, its raise word, how its header reads name the header, the count of its raise
/// statements, whether a form asked a fact the Python half does not write at this tree, and, of a body of list G,
/// whether the errors it raises and the header names it reads are those the guard-form row's module was run with
/// (tried.rs); `unread` at both where the body is not of list G.
pub(super) struct Body {
    /// The body is not read because a name its reading follows outside the definition's lines is not told (the
    /// count of a module-level name; the callee of the call a module-level name is assigned).
    pub untold: bool,
    pub form: &'static str,
    pub raise: &'static str,
    pub header: &'static str,
    pub raises: i64,
    pub absent: bool,
    pub error_values: &'static str,
    pub header_values: &'static str,
    /// The header name of each header read of form 2, as written (a body of list G; none else).
    pub keys: Vec<String>,
}

/// What the statements read so far have told.
#[derive(Default)]
struct Seen {
    /// How the header reads name their header.
    headers: BTreeSet<&'static str>,
    /// The locals bound by form 5.
    locals: BTreeSet<String>,
    /// The status and the detail text of each error of form 2; a text is none where no fact tells it.
    errors: Vec<(i64, Option<String>)>,
    /// The header name of each header read of form 2.
    keys: Vec<String>,
}

/// One statement's reading. `RRaise` is a raise of list R that tests what the request carries (a local bound by a
/// header read); `RSetting` one that tests a module-level name bound to the environment's read, which asks nothing
/// of the request.
enum Form {
    G,
    GRaise,
    /// Form 2 whose test misses a value: true where the header is missing and not where it is sent empty, or the
    /// other way round (absence.rs `first_test`: `none_only`, `absent_false`). Of list G, and credits nothing.
    GMiss,
    R,
    RRaise,
    RSetting,
    Outside,
    Absent,
    /// A name the form follows to the module's top level is not told (its count, or the callee of the call it
    /// is assigned): the body reads `unread`, and the caller writes the gap of a name not told.
    Untold,
    /// A fact the form reads over the whole input is not known (a binding site, an import, an import's target):
    /// not told. The body reads `unread`; no fact of the Python half is absent, so no gap of that construct.
    Unread,
}

/// A fact of a kind whose syn.node id is `id`, in a path.
pub(super) fn with_node_id<'a>(facts: &Facts<'a>, kind: &str, path: &str, id: &str) -> Result<Option<&'a Made>, Stop> {
    for f in facts.of(kind) {
        if !matches!(f.status, Status::Known) || facts.s(f, "path")? != Some(path) {
            continue;
        }
        if let Some(n) = facts.i(f, "node")? {
            if super::node_id(facts, path, n)? == id {
                return Ok(Some(f));
            }
        }
    }
    Ok(None)
}

/// A plain integer literal's value: none where the fact that tells how its sign is written is not of this tree
/// (`Err(())` in the inner result), or where it is written with a sign.
fn plain_int(facts: &Facts, literal: &Made) -> Result<Result<Option<i64>, ()>, Stop> {
    if facts.s(literal, "literal_type")? != Some("int") {
        return Ok(Ok(None));
    }
    if !facts.declares("syn.literal", "sign_written") {
        return Ok(Err(()));
    }
    if facts.s(literal, "sign_written")? != Some("none") {
        return Ok(Ok(None));
    }
    Ok(Ok(facts.i(literal, "value_int")?))
}

/// Whether a call is the error of a list: `HTTPException(status_code=I, detail=S)` (list G, `detail` true) or
/// `HTTPException(status_code=I)` alone (list R). Its status and its detail text where it is one (the text none
/// where the list's error has none, or no fact tells it), none where it is not, or not told at this tree.
fn error(facts: &Facts, call: &Made, detail: bool) -> Result<Result<Option<(i64, Option<String>)>, Why>, Stop> {
    if !super::calls(facts, call, &Q_ERROR)?
        || facts.i(call, "positional")? != Some(0)
        || facts.b(call, "has_star")? != Some(false)
        || facts.b(call, "has_double_star")? != Some(false)
        || facts.i(call, "keywords")? != Some(if detail { 2 } else { 1 })
    {
        return Ok(Ok(None));
    }
    let mut status = None;
    let mut text = false;
    let mut said = None;
    // the arguments read whole (mod.rs `arguments_whole`): a list short by a gap is not told
    let Some(args) = super::arguments_whole(facts, call)? else { return Ok(Err(Why::NotWhole)) };
    for a in args {
        let Some(l) = (if facts.s(a, "form")? == Some("literal") { super::literal_of(facts, a)? } else { None }) else {
            return Ok(Ok(None));
        };
        match facts.s(a, "keyword")? {
            Some("status_code") => match plain_int(facts, l)? {
                Err(()) => return Ok(Err(Why::Absent)),
                Ok(v) => status = v,
            },
            Some("detail") if detail => {
                text = facts.s(l, "literal_type")? == Some("str");
                said = if text { facts.s(l, "value_str")?.map(str::to_string) } else { None };
            }
            _ => return Ok(Ok(None)),
        }
    }
    Ok(Ok(match status {
        Some(s) if (400..=499).contains(&s) && (text || !detail) => Some((s, said)),
        _ => None,
    }))
}

/// The statements a statement owns, each with its body field.
fn owned<'a>(facts: &Facts<'a>, owner: &Made) -> Result<Vec<(&'a Made, &'a str)>, Stop> {
    let id = facts.id(owner)?;
    let mut out = Vec::new();
    for s in facts.of("syn.statement") {
        if facts.s(s, "owner_statement")? == Some(id.as_str()) {
            out.push((*s, facts.s(s, "body_field")?.ok_or(Stop)?));
        }
    }
    Ok(out)
}

/// The call a raise statement raises, where it raises one call and has no cause.
fn raised<'a>(facts: &Facts<'a>, st: &'a Made) -> Result<Option<&'a Made>, Stop> {
    let (path, node) = facts.place(st)?;
    let Some(exit) = facts.at("syn.exit", path, node)? else { return Ok(None) };
    if facts.s(exit, "exit_kind")? != Some("raise") || facts.s(exit, "value_form")? != Some("call") {
        return Ok(None);
    }
    match super::one_under(facts, path, node, "exc")? {
        Some(n) => facts.at("syn.call", path, n),
        None => Ok(None),
    }
}

/// Whether every call a callee's own body raises that resolves to the framework's HTTPException is written as that
/// bare name, as the cited rows' statements give it.
pub(super) fn errors_bare(facts: &Facts, callee: &Made) -> Result<Option<bool>, Stop> {
    let scope = facts.s(callee, "opens")?.ok_or(Stop)?;
    for e in facts.of("syn.exit") {
        let Some(st) = facts.s(e, "statement")? else { continue };
        let Some(s) = facts.by_id("syn.statement", st)? else { continue };
        if facts.s(s, "scope")? != Some(scope) {
            continue;
        }
        if let Some(call) = raised(facts, s)? {
            if super::calls(facts, call, &Q_ERROR)? {
                match super::callee(facts, call)? {
                    Some(r) => match super::bare(facts, r, "HTTPException")? {
                        Some(true) => {}
                        Some(false) => return Ok(Some(false)),
                        None => return Ok(None),
                    },
                    None => return Ok(Some(false)),
                }
            }
        }
    }
    Ok(Some(true))
}

/// How a header read names its header: the call is `P.headers.get(K)` with one positional argument and nothing else,
/// P the guard's parameter; K a str literal (`str_literal`) or a name (`name`, with the argument). None where the
/// call is no such read.
fn header<'a>(facts: &Facts<'a>, call: &'a Made, param: Option<&str>) -> Result<Option<(&'static str, &'a Made)>, Stop> {
    let Some(p) = param else { return Ok(None) };
    if facts.s(call, "dotted")? != Some(format!("{p}.headers.get").as_str())
        || facts.i(call, "positional")? != Some(1)
        || facts.i(call, "keywords")? != Some(0)
        || facts.b(call, "has_star")? != Some(false)
        || facts.b(call, "has_double_star")? != Some(false)
    {
        return Ok(None);
    }
    // the receiver's root is the parameter itself, not a name that shadows it
    let Some(r) = super::callee(facts, call)? else { return Ok(None) };
    let b = match binding_any(facts, r)? {
        Taken::Told(b) => b,
        // what the receiver's root is bound to is not told: the caller reads the statement not told
        Taken::NotTold(_) => return Ok(Some(("not_told", call))),
        Taken::None => return Ok(None),
    };
    if facts.s(b, "construct")? != Some("parameter") {
        return Ok(None);
    }
    // the arguments read whole (mod.rs `arguments_whole`): a list short by a gap is not told
    let Some(args) = super::arguments_whole(facts, call)? else { return Ok(Some(("not_whole", call))) };
    let [a] = args.as_slice() else { return Ok(None) };
    if super::str_literal(facts, a)?.is_some() {
        return Ok(Some(("str_literal", a)));
    }
    if facts.s(a, "form")? == Some("name") {
        return Ok(Some(("name", a)));
    }
    Ok(None)
}

/// Whether a call is FORM 2's HEADER READ of the header `key` (`header` above, with the one str literal `key`): the
/// absence reading's v for form 2 (absence.rs `V::Read`). None where its receiver's binding or its arguments are
/// not told.
pub(super) fn reads_header(facts: &Facts, call: &Made, param: Option<&str>, key: &str) -> Result<Option<bool>, Stop> {
    Ok(match header(facts, call, param)? {
        Some(("str_literal", a)) => Some(super::str_literal(facts, a)? == Some(key)),
        Some(("not_told", _)) | Some(("not_whole", _)) => None,
        _ => Some(false),
    })
}

/// The call that LEADS an `if`'s test, the one Q-ABSENT reaches first at every value: the operand of `not`, the
/// left side of a comparison, the first operand of `or` / `and` (by its written index), followed down; None where
/// the leading operand is no call, or the comparison fact at a node is not told.
fn lead_call<'a>(facts: &Facts<'a>, path: &str, node: i64) -> Result<Option<&'a Made>, Stop> {
    if let Some(call) = facts.at("syn.call", path, node)? {
        return Ok(Some(call));
    }
    let Some(c) = facts.at("pysyn.comparison", path, node)? else { return Ok(None) };
    match facts.s(c, "test_form")? {
        Some("not") => match super::one_under(facts, path, node, "operand")? {
            Some(n) => facts.at("syn.call", path, n),
            None => Ok(None),
        },
        Some("compare") => match facts.s(c, "left")? {
            Some(l) => with_node_id(facts, "syn.call", path, l),
            None => Ok(None),
        },
        Some("bool_or" | "bool_and") => {
            let values = super::under(facts, path, node, "values")?;
            if values.iter().any(|(_, i)| i.is_none()) {
                return Ok(None);
            }
            match values.iter().min_by_key(|(_, i)| i.unwrap_or(0)) {
                Some((n, _)) => lead_call(facts, path, *n),
                None => Ok(None),
            }
        }
        _ => Ok(None),
    }
}

/// Why the module-level follow of a name gives no answer: no fact of this tree tells the assignment's value; or
/// a name it asks is not told.
enum Why {
    Absent,
    NotTold,
    /// A call's arguments are not whole (mod.rs `arguments_whole`): the statement reads `unread`, and no gap of a
    /// name not told is written, for no name is.
    NotWhole,
}

/// The one binding a reference's root resolves to in the input.
fn binding_any<'a>(facts: &Facts<'a>, reference: &'a Made) -> Result<Taken<'a>, Stop> {
    let bs = match super::told(facts, reference)? {
        super::Told::Site(bs) => bs,
        // the site is not known, or a gap names it: what the name is bound to is not told
        super::Told::NotTold(bs) => return Ok(Taken::NotTold(Some(bs))),
        super::Told::None => return Ok(Taken::None),
    };
    if facts.s(bs, "target")? != Some("binding_in_input") || facts.i(bs, "sites")? != Some(1) {
        return Ok(Taken::None);
    }
    match facts.s(bs, "site")? {
        Some(id) => facts.binding_by_id(id),
        None => Ok(Taken::None),
    }
}

/// What a module-level name is bound to, by an assignment at the module's top level, for the two shapes the lists
/// name: an empty list display, or
/// `os.environ.get(S)`. `Err(())` where no fact of this tree tells the assignment's value.
fn module_name_shape(facts: &Facts, reference: &Made, want_list: bool) -> Result<Result<bool, Why>, Stop> {
    let b = match binding_any(facts, reference)? {
        Taken::Told(b) => b,
        Taken::NotTold(_) => return Ok(Err(Why::NotTold)),
        Taken::None => return Ok(Ok(false)),
    };
    let (path, _) = facts.place(b)?;
    let (Some(scope), Some(name)) = (facts.s(b, "scope")?, facts.s(b, "name")?) else { return Ok(Ok(false)) };
    if facts.s(b, "construct")? != Some("assign") || super::module_scope(facts, path)?.as_deref() != Some(scope) {
        return Ok(Ok(false));
    }
    if super::count_not_told(facts, scope, name)? {
        return Ok(Err(Why::NotTold));
    }
    if super::binding_count(facts, scope, name)? != Some(1) {
        return Ok(Ok(false));
    }
    let Some(st) = facts.s(b, "statement")? else { return Ok(Ok(false)) };
    let Some(s) = facts.by_id("syn.statement", st)? else { return Ok(Ok(false)) };
    // the assignment is a statement of the module's own body: a name assigned under an `if`, a `try` or a `with`
    // of the module is bound in the module's scope and not at its top level
    if !super::own_body(facts, s)? {
        return Ok(Ok(false));
    }
    let (_, snode) = facts.place(s)?;
    if super::under(facts, path, snode, "targets")?.len() != 1 {
        return Ok(Ok(false));
    }
    let Some(value) = super::one_under(facts, path, snode, "value")? else {
        // no fact stands at the value: a literal there has none at this tree
        return Ok(Err(Why::Absent));
    };
    if want_list {
        // a name that begins and ends with two underscores is the module's own or the interpreter's: no list of
        // the form stands under one
        if name.starts_with("__") && name.ends_with("__") {
            return Ok(Ok(false));
        }
        return Ok(Ok(match facts.at("syn.literal", path, value)? {
            Some(l) => facts.s(l, "literal_type")? == Some("list") && facts.i(l, "items")? == Some(0),
            None => false,
        }));
    }
    let Some(call) = facts.at("syn.call", path, value)? else { return Ok(Ok(false)) };
    let Some(r) = super::callee(facts, call)? else { return Ok(Ok(false)) };
    if matches!(super::told(facts, r)?, super::Told::NotTold(_)) {
        return Ok(Err(Why::NotTold));
    }
    if super::qualified(facts, r)?.as_deref() != Some("os.environ.get")
        || facts.i(call, "positional")? != Some(1)
        || facts.i(call, "keywords")? != Some(0)
    {
        return Ok(Ok(false));
    }
    // the arguments read whole (mod.rs `arguments_whole`): a list short by a gap is not told
    let Some(args) = super::arguments_whole(facts, call)? else { return Ok(Err(Why::NotWhole)) };
    Ok(Ok(matches!(args.as_slice(), [a] if super::str_literal(facts, a)?.is_some())))
}

/// The comparison that is the whole test of an `if`: the node that stands under the `if` at role `test` at
/// distance 1 (an enclosure whose inner is the comparison's own node) and the pysyn.comparison that is known at that
/// node. Where the tree writes no such enclosure, or no comparison is known at that node, there is none: the
/// statement is not told and the body reads unread under the gap. No place operand and no node's number enters it.
fn test_of<'a>(facts: &Facts<'a>, path: &str, s: &Made) -> Result<Option<&'a Made>, Stop> {
    let (_, node) = facts.place(s)?;
    match super::one_under(facts, path, node, "test")? {
        Some(n) => facts.at("pysyn.comparison", path, n),
        None => Ok(None),
    }
}

/// Whether a module-level list a guard hands its request to is WRITTEN AND NEVER READ, so that no code of the input
/// takes the request back out of it: every syn.binding_site of the input that names the list's binding is the
/// receiver of an `append` call that is a statement of its own (or stands at the binding's own place), and no
/// from-import of the input takes the list's name from its module. A plain import of the module needs no test
/// here: it makes the application's surface read other. None where a binding site, an import or an import's
/// target of the input is not known, or an import is of a form this code does not know: not told.
fn written_only(facts: &Facts, reference: &Made) -> Result<Option<bool>, Stop> {
    // a file not told keeps its uses of the name out of view, and a list of binding sites or of import targets
    // that is not whole may lack the use that reads the list back: not told
    if facts.listed("syn.binding_site", None) != super::Listed::Whole
        || facts.listed("syn.import_target", None) != super::Listed::Whole
    {
        return Ok(None);
    }
    let b = match binding_any(facts, reference)? {
        Taken::Told(b) => b,
        Taken::NotTold(_) => return Ok(None),
        Taken::None => return Ok(Some(false)),
    };
    let id = facts.id(b)?;
    let own = facts.place(b)?;
    let Some(name) = facts.s(b, "name")? else { return Ok(Some(false)) };
    let module = match super::module_of(facts, own.0)? {
        Some(m) => facts.s(m, "module")?,
        None => None,
    };
    // the receivers of an append call that is a statement of its own
    let mut receivers: BTreeSet<(&str, i64)> = BTreeSet::new();
    for call in facts.known("syn.call") {
        if facts.s(call, "attr")? != Some("append") || facts.i(call, "parts")? != Some(2) {
            continue;
        }
        let (cpath, cnode) = facts.place(call)?;
        let Some(st) = facts.s(call, "statement")? else { continue };
        let Some(s) = facts.by_id("syn.statement", st)? else { continue };
        let (_, snode) = facts.place(s)?;
        if facts.s(s, "statement_class")? != Some("Expr") || super::one_under(facts, cpath, snode, "value")? != Some(cnode) {
            continue;
        }
        if let Some(r) = super::callee(facts, call)? {
            receivers.insert(facts.place(r)?);
        }
    }
    let mut only = true;
    for bs in facts.of("syn.binding_site") {
        if !super::site_is_told(facts, bs)? {
            return Ok(None);
        }
        if facts.s(bs, "site")? != Some(id.as_str()) {
            continue;
        }
        let place = facts.place(bs)?;
        if place != own && !receivers.contains(&place) {
            only = false;
        }
    }
    // a from-import that takes the list's name from its module hands the list to another file
    let mut targeted: BTreeSet<&str> = BTreeSet::new();
    for t in facts.of("syn.import_target") {
        if !matches!(t.status, Status::Known) {
            return Ok(None);
        }
        let Some(import) = facts.s(t, "import")? else { return Ok(None) };
        targeted.insert(import);
        match facts.b(t, "outside_input")? {
            Some(true) => continue,
            Some(false) => {}
            None => return Ok(None),
        }
        let Some(i) = facts.by_id("syn.import", import)? else { return Ok(None) };
        match facts.s(i, "form")? {
            Some("import") | Some("import_as") => {}
            Some("from_import") | Some("from_import_as") => {
                let its_module = facts.s(t, "path")? == Some(own.0) || (module.is_some() && facts.s(t, "module")? == module);
                if its_module && facts.s(i, "imported")? == Some(name) {
                    only = false;
                }
            }
            _ => return Ok(None),
        }
    }
    for i in facts.of("syn.import") {
        if !matches!(i.status, Status::Known) || !targeted.contains(facts.id(i)?.as_str()) {
            return Ok(None);
        }
    }
    Ok(Some(only))
}

/// The reading of a callee's body. `param` is the name of its one `request` parameter, where it has one.
pub(super) fn read(facts: &Facts, callee: &Made, param: Option<&str>) -> Result<Body, Stop> {
    let id = facts.id(callee)?;
    let (path, _) = facts.place(callee)?;
    let scope = facts.s(callee, "opens")?.ok_or(Stop)?;
    let mut raises = 0;
    for e in facts.of("syn.exit") {
        if !matches!(facts.s(e, "exit_kind")?, Some("raise") | Some("raise_from") | Some("bare_raise")) {
            continue;
        }
        if let Some(st) = facts.s(e, "statement")? {
            if let Some(s) = facts.by_id("syn.statement", st)? {
                if facts.s(s, "scope")? == Some(scope) {
                    raises += 1;
                }
            }
        }
    }
    // A GAP OF THE CLOSED LIST COVERS THE BINDINGS OF THIS FUNCTION's OWN SCOPE, in whole or in one name: what a
    // name of the body holds is not told. The body's forms take a local by its statement's place and read a name
    // by its spelling; none of that is read beneath such a gap, whether the bindings stand or were dropped
    if facts.bindings_covered(scope, None) {
        return Ok(Body {
            untold: true,
            form: "unread",
            raise: "unread",
            header: "none",
            raises,
            absent: false,
            error_values: "unread",
            header_values: "unread",
            keys: Vec::new(),
        });
    }
    let outside = |raises: i64| Body {
        form: "outside_list",
        raise: if raises > 0 { "raises_outside_form" } else { "unread" },
        header: "none",
        raises,
        absent: false,
        untold: false,
        error_values: "unread",
        header_values: "unread",
        keys: Vec::new(),
    };
    let mut top: Vec<&Made> = Vec::new();
    for s in facts.of("syn.statement") {
        if facts.s(s, "owner_definition")? == Some(id.as_str()) && matches!(facts.v(s, "owner_statement")?, Value::Null) {
            if !matches!(s.status, Status::Known) || facts.s(s, "body_field")? != Some("body") {
                return Ok(outside(raises));
            }
            top.push(s);
        }
    }
    if top.is_empty() || facts.i(callee, "statements")? != Some(top.len() as i64) {
        return Ok(outside(raises));
    }
    let mut forms = Vec::new();
    let mut seen = Seen::default();
    for s in &top {
        let last = facts.b(s, "is_last")? == Some(true);
        forms.push(statement(facts, path, s, last, param, &mut seen)?);
    }
    // a name not told comes first: a statement after it may read outside the list only because of it
    if forms.iter().any(|f| matches!(f, Form::Untold)) {
        return Ok(Body {
            untold: true,
            form: "unread",
            raise: "unread",
            header: "none",
            raises,
            absent: false,
            error_values: "unread",
            header_values: "unread",
            keys: Vec::new(),
        });
    }
    if forms.iter().any(|f| matches!(f, Form::Outside)) {
        return Ok(outside(raises));
    }
    if forms.iter().any(|f| matches!(f, Form::Absent)) {
        return Ok(Body {
            form: "unread",
            raise: "unread",
            header: "none",
            raises,
            absent: true,
            untold: false,
            error_values: "unread",
            header_values: "unread",
            keys: Vec::new(),
        });
    }
    if forms.iter().any(|f| matches!(f, Form::Unread)) {
        return Ok(Body {
            form: "unread",
            raise: "unread",
            header: "none",
            raises,
            absent: false,
            untold: false,
            error_values: "unread",
            header_values: "unread",
            keys: Vec::new(),
        });
    }
    let g = forms.iter().all(|f| matches!(f, Form::G | Form::GRaise | Form::GMiss));
    let r = forms.iter().all(|f| matches!(f, Form::R | Form::RRaise | Form::RSetting));
    if !g && !r {
        return Ok(outside(raises));
    }
    // a raise that asks something of the request; one that tests the process's own setting alone
    let raised = forms.iter().any(|f| matches!(f, Form::GRaise | Form::GMiss | Form::RRaise));
    // a test of form 2 that misses a value: the body's raise word says so, and credits nothing
    let misses = forms.iter().any(|f| matches!(f, Form::GMiss));
    let setting = forms.iter().any(|f| matches!(f, Form::RSetting));
    let header = match seen.headers.len() {
        0 => "none",
        1 => seen.headers.iter().next().copied().unwrap_or("none"),
        _ => "other",
    };
    Ok(Body {
        form: if g { "guard_row_list" } else { "rung_row_list" },
        raise: match (raised, g) {
            (true, true) if misses => "raises_test_misses_a_value",
            (true, true) => "raises_guard_row_form",
            (true, false) => "raises_rung_row_form",
            (false, _) if setting => "raises_setting_only",
            (false, _) => "no_raise",
        },
        header,
        raises,
        absent: false,
        untold: false,
        error_values: if g { tried::errors(&seen.errors) } else { "unread" },
        header_values: if g { tried::headers(&seen.keys) } else { "unread" },
        keys: if g { seen.keys.clone() } else { Vec::new() },
    })
}

/// One top-level statement of a guard's body, held to the forms of the two lists.
fn statement(
    facts: &Facts,
    path: &str,
    s: &Made,
    last: bool,
    param: Option<&str>,
    seen: &mut Seen,
) -> Result<Form, Stop> {
    let (_, node) = facts.place(s)?;
    match facts.s(s, "statement_class")? {
        // form 1: M.append(X)
        Some("Expr") => {
            let Some(call) = (match super::one_under(facts, path, node, "value")? {
                Some(n) => facts.at("syn.call", path, n)?,
                None => None,
            }) else {
                return Ok(Form::Outside);
            };
            if facts.s(call, "attr")? != Some("append")
                || facts.i(call, "parts")? != Some(2)
                || facts.i(call, "positional")? != Some(1)
                || facts.i(call, "keywords")? != Some(0)
                || facts.b(call, "has_star")? != Some(false)
                || facts.b(call, "awaited")? != Some(false)
            {
                return Ok(Form::Outside);
            }
            // the arguments read whole (mod.rs `arguments_whole`): a list short by a gap is not told
            let Some(args) = super::arguments_whole(facts, call)? else { return Ok(Form::Unread) };
            let [a] = args.as_slice() else { return Ok(Form::Outside) };
            let text = super::str_literal(facts, a)?.is_some();
            let handed = !text && facts.s(a, "form")? == Some("name") && param.is_some() && facts.s(a, "dotted")? == param;
            if !text && !handed {
                return Ok(Form::Outside);
            }
            let Some(r) = super::callee(facts, call)? else { return Ok(Form::Outside) };
            Ok(match module_name_shape(facts, r, true)? {
                Err(Why::Absent) => Form::Absent,
                Err(Why::NotTold) => Form::Untold,
                Err(Why::NotWhole) => Form::Unread,
                Ok(false) => Form::Outside,
                // the request handed to a list: of the list only where nothing reads the list back
                Ok(true) if handed => match written_only(facts, r)? {
                    Some(true) => Form::G,
                    Some(false) => Form::Outside,
                    None => Form::Unread,
                },
                Ok(true) => Form::G,
            })
        }
        // forms 2 and 4: if T: raise E
        Some("If") => {
            let inner = owned(facts, s)?;
            let [(one, "body")] = inner.as_slice() else { return Ok(Form::Outside) };
            if facts.s(one, "statement_class")? != Some("Raise") || !owned(facts, one)?.is_empty() {
                return Ok(Form::Outside);
            }
            let Some(call) = raised(facts, one)? else { return Ok(Form::Outside) };
            // an `if` whose body is one raise of a call and whose test is tied to it by nothing: not told
            let Some(cmp) = test_of(facts, path, s)? else { return Ok(Form::Absent) };
            let Some(t) = super::one_under(facts, path, node, "test")? else { return Ok(Form::Absent) };
            // FORM 2: the header read with a str literal leads the test, and the list G's error. The test is read
            // by the absence reading's closed list with the read as v (absence.rs `first_test`, `V::Read`):
            // credited where it is true for the two absent values alone; a test that misses one of them is of the
            // list and credits nothing; any other test is outside
            if let Some(read) = lead_call(facts, path, t)? {
                return Ok(match header(facts, read, param)? {
                    Some(("not_told", _)) => Form::Untold,
                    Some(("not_whole", _)) => Form::Unread,
                    Some(("str_literal", key)) => match (error(facts, call, true)?, super::str_literal(facts, key)?) {
                        (Err(Why::NotWhole), _) => Form::Unread,
                        (Err(_), _) => Form::Absent,
                        (Ok(Some(raised)), Some(name)) => {
                            let form = match absence::first_test(facts, path, t, absence::V::Read { key: name, param })? {
                                "absent_true" => Form::GRaise,
                                "none_only" | "absent_false" => Form::GMiss,
                                "unread" => return Ok(Form::Unread),
                                _ => return Ok(Form::Outside),
                            };
                            seen.headers.insert("str_literal");
                            seen.errors.push(raised);
                            seen.keys.push(name.to_string());
                            form
                        }
                        _ => Form::Outside,
                    },
                    _ => Form::Outside,
                });
            }
            // form 4 is read as it was: `T is None`, T a name
            if facts.s(cmp, "test_form")? != Some("compare")
                || facts.i(cmp, "operators")? != Some(1)
                || facts.s(cmp, "first_operator")? != Some("Is")
            {
                return Ok(Form::Outside);
            }
            let (Some(left), Some(right)) = (facts.s(cmp, "left")?, facts.s(cmp, "right")?) else {
                return Ok(Form::Outside);
            };
            match with_node_id(facts, "syn.literal", path, right)? {
                Some(l) if facts.s(l, "literal_type")? == Some("none") => {}
                _ => return Ok(Form::Outside),
            }
            // form 4: a module-level name bound to os.environ.get, or a local bound by form 5
            let Some(name) = with_node_id(facts, "syn.reference", path, left)? else { return Ok(Form::Outside) };
            if facts.s(name, "form")? != Some("name") {
                return Ok(Form::Outside);
            }
            let local = facts.s(name, "dotted")?.is_some_and(|n| seen.locals.contains(n));
            let known = if local { Ok(true) } else { module_name_shape(facts, name, false)? };
            Ok(match (known, error(facts, call, false)?) {
                (Err(Why::NotTold), _) => Form::Untold,
                (Err(Why::Absent), _) | (_, Err(Why::Absent)) => Form::Absent,
                (Err(Why::NotWhole), _) | (_, Err(_)) => Form::Unread,
                (Ok(true), Ok(Some(_))) if local => Form::RRaise,
                (Ok(true), Ok(Some(_))) => Form::RSetting,
                _ => Form::Outside,
            })
        }
        // form 5: X = request.headers.get(N)
        Some("Assign") => {
            let targets = super::under(facts, path, node, "targets")?;
            let [(target, _)] = targets.as_slice() else { return Ok(Form::Outside) };
            let b = match facts.binding_at(path, *target)? {
                Taken::Told(b) => b,
                Taken::NotTold(_) => return Ok(Form::Untold),
                Taken::None => return Ok(Form::Outside),
            };
            let Some(name) = facts.s(b, "name")? else { return Ok(Form::Outside) };
            if facts.s(b, "construct")? != Some("assign") || param == Some(name) || seen.locals.contains(name) {
                return Ok(Form::Outside);
            }
            let Some(read) = (match super::one_under(facts, path, node, "value")? {
                Some(n) => facts.at("syn.call", path, n)?,
                None => None,
            }) else {
                return Ok(Form::Outside);
            };
            let arg = match header(facts, read, param)? {
                Some(("name", arg)) => arg,
                Some(("not_told", _)) => return Ok(Form::Untold),
                Some(("not_whole", _)) => return Ok(Form::Unread),
                _ => return Ok(Form::Outside),
            };
            let (apath, anode) = facts.place(arg)?;
            let Some(r) = facts.at("syn.reference", apath, anode)? else { return Ok(Form::Outside) };
            Ok(match module_name_shape(facts, r, false)? {
                Err(Why::Absent) => Form::Absent,
                Err(Why::NotTold) => Form::Untold,
                Err(Why::NotWhole) => Form::Unread,
                Ok(true) => {
                    seen.locals.insert(name.to_string());
                    seen.headers.insert("environ_name");
                    Form::R
                }
                Ok(false) => Form::Outside,
            })
        }
        // forms 3 and 6: return V, the last statement
        Some("Return") if last => {
            let Some(exit) = facts.at("syn.exit", path, node)? else { return Ok(Form::Outside) };
            match facts.s(exit, "value_form")? {
                Some("literal") => {
                    // which literal the value is: told only by the fact at the node under the return at role value
                    let Some(n) = super::one_under(facts, path, node, "value")? else { return Ok(Form::Absent) };
                    let Some(l) = facts.at("syn.literal", path, n)? else { return Ok(Form::Outside) };
                    Ok(match facts.s(l, "literal_type")? {
                        Some("str") => Form::G,
                        Some("int") => match plain_int(facts, l)? {
                            Err(()) => Form::Absent,
                            Ok(Some(_)) => Form::G,
                            Ok(None) => Form::Outside,
                        },
                        _ => Form::Outside,
                    })
                }
                Some("container_literal") => dict_of_locals(facts, path, node, &seen.locals),
                _ => Ok(Form::Outside),
            }
        }
        _ => Ok(Form::Outside),
    }
}

/// Form 6: the returned value is a dict display with no spread whose every value is a local name of form 5 and
/// whose every key is a str literal. The display is found by the fact at the node under the return at role value;
/// where this tree writes none there, the form is not told. A key is a literal whose parent is the display and
/// whose index is null; a value that is a name stands under the display at role `values`.
fn dict_of_locals(facts: &Facts, path: &str, ret: i64, locals: &BTreeSet<String>) -> Result<Form, Stop> {
    let Some(value) = super::one_under(facts, path, ret, "value")? else { return Ok(Form::Absent) };
    let Some(d) = facts.at("syn.literal", path, value)? else { return Ok(Form::Outside) };
    if facts.s(d, "literal_type")? != Some("dict") || facts.b(d, "has_spread")? != Some(false) {
        return Ok(Form::Outside);
    }
    let Some(items) = facts.i(d, "items")? else { return Ok(Form::Outside) };
    let mut values = 0;
    for (n, _) in super::under(facts, path, value, "values")? {
        match facts.at("syn.reference", path, n)? {
            Some(r) if facts.s(r, "form")? == Some("name") && facts.s(r, "dotted")?.is_some_and(|x| locals.contains(x)) => {
                values += 1
            }
            _ => return Ok(Form::Outside),
        }
    }
    let did = facts.id(d)?;
    let mut keys = 0;
    for l in facts.of("syn.literal") {
        if facts.s(l, "parent")? == Some(did.as_str()) {
            // a key's index is null where an item's is a number: a literal value is not of the form
            if facts.s(l, "literal_type")? != Some("str") || facts.i(l, "index")?.is_some() {
                return Ok(Form::Outside);
            }
            keys += 1;
        }
    }
    Ok(if items > 0 && values == items && keys == items { Form::R } else { Form::Outside })
}

/// The decode's callee, by its qualified name outside the input (`qualified`: the binding site's target is
/// `outside_input`, so a module of that import name among the input's own files is not this name): PyJWT's
/// `jwt.decode` and python-jose's `jose.jwt.decode`. Which distribution an import name is taken from is the claims
/// line's pinned release, never read from the input. Authlib's decode is not in this list: its own conditions are
/// not read by these makers.
const Q_DECODE: [&str; 2] = ["jwt.decode", "jose.jwt.decode"];

/// THE TWO CLOSED FAMILIES of `algorithms` (test a): every name the list holds is of ONE of them. A list that mixes
/// the two, or holds a name of neither, is no list D decode; with one family admitted, a value signed in the other
/// is refused by the list itself. Each name with its source; the release rows hold each library's own names later.
const HMAC_NAMES: [&str; 3] = [
    "HS256", // RFC 7518 section 3.1
    "HS384", // RFC 7518 section 3.1
    "HS512", // RFC 7518 section 3.1
];
const ASYMMETRIC_NAMES: [&str; 10] = [
    "RS256", // RFC 7518 section 3.1
    "RS384", // RFC 7518 section 3.1
    "RS512", // RFC 7518 section 3.1
    "PS256", // RFC 7518 section 3.1
    "PS384", // RFC 7518 section 3.1
    "PS512", // RFC 7518 section 3.1
    "ES256", // RFC 7518 section 3.1
    "ES384", // RFC 7518 section 3.1
    "ES512", // RFC 7518 section 3.1
    "EdDSA", // RFC 8037 section 3.1
];

/// Whether every name of a list is of one family: all of `HMAC_NAMES`, or all of `ASYMMETRIC_NAMES`. An empty list
/// is of neither.
fn one_family(names: &[&str]) -> bool {
    !names.is_empty()
        && (names.iter().all(|n| HMAC_NAMES.contains(n)) || names.iter().all(|n| ASYMMETRIC_NAMES.contains(n)))
}

/// Whether a name of a module's scope is declared `global` in any function of the input (test c): a `global`
/// statement naming it binds it from that function, a binding the module's own count may not hold. `Err(())` where
/// the list of the input's scope declarations is not whole, or one of them is not known or is named by a gap: a
/// binding site not known.
fn declared_global(facts: &Facts, name: &str) -> Result<Result<bool, ()>, Stop> {
    if facts.listed("pysyn.scope_declaration", None) != super::Listed::Whole {
        return Ok(Err(()));
    }
    let mut found = false;
    for g in facts.of("pysyn.scope_declaration") {
        if !matches!(g.status, Status::Known) || super::named_by_a_gap(facts, g)? {
            return Ok(Err(()));
        }
        match (facts.s(g, "form")?, facts.s(g, "name")?) {
            (Some("global"), Some(n)) if n == name => found = true,
            (Some(_), Some(_)) => {}
            _ => return Ok(Err(())),
        }
    }
    Ok(Ok(found))
}

/// Whether the library's import name, bound at the decode's callee, is used ONCE in the read set (test b2): the
/// callee `r` of the one decode call resolves to a binding of an import statement of the module's own body, bound
/// once in the module's scope, declared global in no function; and every binding site of the input that names that
/// binding is the callee's own place (`dependency::callee_uses`, the test the scheme's name is held to): no
/// attribute is set on it, it is read nowhere else and bound to nothing else. `Err(())` where a site, a count, a
/// declaration, an import or an import's target is not told.
fn library_once(facts: &Facts, r: &Made) -> Result<Result<bool, ()>, Stop> {
    let bs = match super::told(facts, r)? {
        super::Told::Site(bs) => bs,
        super::Told::NotTold(_) => return Ok(Err(())),
        super::Told::None => return Ok(Ok(false)),
    };
    let Some(site) = facts.s(bs, "site")? else { return Ok(Ok(false)) };
    let b = match facts.binding_by_id(site)? {
        Taken::Told(b) => b,
        Taken::NotTold(_) => return Ok(Err(())),
        Taken::None => return Ok(Ok(false)),
    };
    let (bpath, _) = facts.place(b)?;
    let (Some(scope), Some(name)) = (facts.s(b, "scope")?, facts.s(b, "name")?) else { return Ok(Ok(false)) };
    // `import jwt` binds by construct import; `from jose import jwt` by import_from
    if !matches!(facts.s(b, "construct")?, Some("import") | Some("import_from"))
        || super::module_scope(facts, bpath)?.as_deref() != Some(scope)
    {
        return Ok(Ok(false));
    }
    if super::count_not_told(facts, scope, name)? {
        return Ok(Err(()));
    }
    if super::binding_count(facts, scope, name)? != Some(1) {
        return Ok(Ok(false));
    }
    let Some(st) = facts.s(b, "statement")? else { return Ok(Ok(false)) };
    let Some(s) = facts.by_id("syn.statement", st)? else { return Ok(Ok(false)) };
    if !super::own_body(facts, s)? {
        return Ok(Ok(false));
    }
    match declared_global(facts, name)? {
        Err(()) => return Ok(Err(())),
        Ok(true) => return Ok(Ok(false)),
        Ok(false) => {}
    }
    let (rpath, rnode) = facts.place(r)?;
    let mut places = super::dependency::Places::new();
    places.insert((rpath.to_string(), rnode));
    Ok(match super::dependency::callee_uses(facts, b, &places)? {
        "depends_only" => Ok(true),
        "unread" => Err(()),
        _ => Ok(false),
    })
}

/// The bearer scheme whose call hands its dependant the bearer value of the request, by import identity.
pub(super) const Q_BEARER: [&str; 2] = ["fastapi.security.OAuth2PasswordBearer", "fastapi.security.oauth2.OAuth2PasswordBearer"];

/// What a guard's one parameter is handed, where its default is `Depends(S)` with one positional name S and nothing
/// else, and its annotation none or the builtin name `str`: `proof_from_bearer_scheme` where S is bound once, by
/// an assignment of the module's own body with one target, to the bearer scheme's construction of the form
/// (`scheme_construction` `form`); `bearer_auto_error_not_true` where that construction sets `auto_error` to the literal False; `other` where S is
/// not so bound, where the construction is of no form of the list, where a use of S's name is anything but the one
/// argument of a Depends call with one positional name (`dependency::callee_uses`), or the default is not so
/// written (a `Security(S)` marker among them: its scopes are no premise of this reading); `unread` where a name it
/// follows is not told, or the assignment's value is not told.
pub(super) fn bearer_parameter(facts: &Facts, p: &Made) -> Result<&'static str, Stop> {
    let (path, _) = facts.place(p)?;
    if facts.s(p, "parameter_kind")? != Some("positional_or_keyword")
        || facts.b(p, "has_default")? != Some(true)
        || facts.s(p, "default_form")? != Some("call")
    {
        return Ok("other");
    }
    // the parameter's annotation, an expression the definition evaluates: none, or the one builtin name str
    match super::dependency::annotation_form(facts, p)? {
        "none" => {}
        "one_name" => {
            let (pp, pn) = facts.place(p)?;
            let Some(n) = super::one_under(facts, pp, pn, "annotation")? else { return Ok("unread") };
            let Some(ar) = facts.at("syn.reference", pp, n)? else { return Ok("unread") };
            match super::told(facts, ar)? {
                super::Told::Site(bs) => {
                    if facts.s(bs, "target")? != Some("builtin_name") || facts.s(ar, "dotted")? != Some("str") {
                        return Ok("other");
                    }
                }
                super::Told::NotTold(_) => return Ok("unread"),
                super::Told::None => return Ok("other"),
            }
        }
        _ => return Ok("other"),
    }
    let Some(id) = facts.s(p, "default")? else { return Ok("other") };
    let Some(marker) = with_node_id(facts, "syn.call", path, id)? else { return Ok("other") };
    let Some(r) = super::callee(facts, marker)? else { return Ok("other") };
    if matches!(super::told(facts, r)?, super::Told::NotTold(_)) {
        return Ok("unread");
    }
    if !super::names(facts, r, &super::Q_DEPENDS)?
        || facts.i(marker, "positional")? != Some(1)
        || facts.i(marker, "keywords")? != Some(0)
        || facts.b(marker, "has_star")? != Some(false)
        || facts.b(marker, "has_double_star")? != Some(false)
    {
        return Ok("other");
    }
    // the arguments read whole (mod.rs `arguments_whole`): a list short by a gap is not read
    let Some(args) = super::arguments_whole(facts, marker)? else { return Ok("unread") };
    let [a] = args.as_slice() else { return Ok("other") };
    if facts.s(a, "form")? != Some("name") {
        return Ok("other");
    }
    let (apath, anode) = facts.place(a)?;
    let Some(sref) = facts.at("syn.reference", apath, anode)? else { return Ok("other") };
    let b = match binding_any(facts, sref)? {
        Taken::Told(b) => b,
        Taken::NotTold(_) => return Ok("unread"),
        Taken::None => return Ok("other"),
    };
    // every use of the scheme's name is the one argument of a Depends call with one positional name, or this
    // marker's own argument: a use anywhere else may set an attribute of the instance (its auto_error among them),
    // bind it to another name or hand it on, and none of that is followed
    let mut places = super::dependency::depends_arguments(facts)?;
    places.insert((apath.to_string(), anode));
    match super::dependency::callee_uses(facts, b, &places)? {
        "depends_only" => {}
        "unread" => return Ok("unread"),
        _ => return Ok("other"),
    }
    let (bpath, _) = facts.place(b)?;
    let (Some(scope), Some(name)) = (facts.s(b, "scope")?, facts.s(b, "name")?) else { return Ok("other") };
    if facts.s(b, "construct")? != Some("assign") || super::module_scope(facts, bpath)?.as_deref() != Some(scope) {
        return Ok("other");
    }
    if super::count_not_told(facts, scope, name)? {
        return Ok("unread");
    }
    if super::binding_count(facts, scope, name)? != Some(1) {
        return Ok("other");
    }
    let Some(st) = facts.s(b, "statement")? else { return Ok("other") };
    let Some(s) = facts.by_id("syn.statement", st)? else { return Ok("other") };
    if !super::own_body(facts, s)? {
        return Ok("other");
    }
    let (_, snode) = facts.place(s)?;
    if super::under(facts, bpath, snode, "targets")?.len() != 1 {
        return Ok("other");
    }
    let Some(value) = super::one_under(facts, bpath, snode, "value")? else { return Ok("unread") };
    let Some(call) = facts.at("syn.call", bpath, value)? else { return Ok("other") };
    Ok(match scheme_construction(facts, call)? {
        "form" => "proof_from_bearer_scheme",
        "auto_error_false" => "bearer_auto_error_not_true",
        "unread" => "unread",
        _ => "other",
    })
}

/// THE SCHEME's CONSTRUCTION, READ WHOLE: what a call of the framework's bearer scheme is, by its callee's import
/// identity and EVERY argument it is written with. `form` where the callee is `Q_BEARER`, the call has no star
/// argument, its URL is written ONCE (the one positional, or the scheme's own keyword `tokenUrl`) and is a str
/// literal, and its only other argument, if any, is `auto_error` with the literal True; `auto_error_false` where
/// all of that holds but `auto_error` is the literal False (the scheme then hands its dependant None for a caller
/// with no bearer value); `other` for any other callee, a star argument, a second positional, a URL written twice
/// or of any other form (a name, an attribute, a call, an f-string), any other keyword, or an `auto_error` that is
/// not a bool literal; `unread` where the callee's binding site is not told or an argument's literal is not known.
/// The one place a construction is admitted, in the module's closed statement list (application.rs) and where the
/// guard's parameter reads its scheme (`bearer_parameter`), calls this and nothing else.
pub(super) fn scheme_construction(facts: &Facts, call: &Made) -> Result<&'static str, Stop> {
    let Some(cr) = super::callee(facts, call)? else { return Ok("other") };
    if matches!(super::told(facts, cr)?, super::Told::NotTold(_)) {
        return Ok("unread");
    }
    if !super::names(facts, cr, &Q_BEARER)?
        || facts.b(call, "has_star")? != Some(false)
        || facts.b(call, "has_double_star")? != Some(false)
    {
        return Ok("other");
    }
    let mut urls = 0;
    let mut auto_error = None;
    // the arguments read whole (mod.rs `arguments_whole`): a list short by a gap is not read
    let Some(args) = super::arguments_whole(facts, call)? else { return Ok("unread") };
    for arg in args {
        match (facts.i(arg, "position")?, facts.s(arg, "keyword")?) {
            // the URL, by the one positional or by the keyword the framework's parameter list names: its FORM is
            // read, a str literal and nothing else
            (Some(0), None) | (None, Some("tokenUrl")) => {
                urls += 1;
                if facts.s(arg, "form")? != Some("literal") {
                    return Ok("other");
                }
                let Some(l) = super::literal_of(facts, arg)? else { return Ok("unread") };
                if !matches!(l.status, Status::Known) {
                    return Ok("unread");
                }
                if facts.s(l, "literal_type")? != Some("str") {
                    return Ok("other");
                }
            }
            (None, Some("auto_error")) => {
                let lit = if facts.s(arg, "form")? == Some("literal") { super::literal_of(facts, arg)? } else { None };
                auto_error = match lit {
                    Some(l) if !matches!(l.status, Status::Known) => return Ok("unread"),
                    Some(l) if facts.s(l, "literal_type")? == Some("bool") => match facts.b(l, "value_bool")? {
                        Some(v) => Some(v),
                        None => return Ok("unread"),
                    },
                    _ => return Ok("other"),
                };
            }
            _ => return Ok("other"),
        }
    }
    if urls != 1 {
        return Ok("other");
    }
    Ok(if auto_error == Some(false) { "auto_error_false" } else { "form" })
}

/// THE REFUSING RAISE, one reading wherever a line credits a raise: what the exception of a `raise` statement at
/// `node` of `path` is. `refusing` where it is a call of the framework's HTTPException, told by the import's own
/// link (`Q_ERROR`), with no star argument, its `status_code` written once (the first positional, or by keyword) as
/// an INTEGER LITERAL with no sign written and of the closed list `REFUSING` (401, 403, 404), and its only other
/// arguments the keywords `detail` (a str literal or None) and `headers` (None, or a dict display every item of
/// which is a literal); `other` for any other exception, callee, argument, status or value; `unread` where the
/// callee's binding site, the exception's node, a literal or the tree's sign operand is not told.
pub(super) fn refusing_raise(facts: &Facts, path: &str, node: i64) -> Result<&'static str, Stop> {
    let Some(exc) = super::one_under(facts, path, node, "exc")? else { return Ok("other") };
    let Some(call) = facts.at("syn.call", path, exc)? else { return Ok("other") };
    if !matches!(call.status, Status::Known) {
        return Ok("unread");
    }
    let Some(r) = super::callee(facts, call)? else { return Ok("other") };
    if matches!(super::told(facts, r)?, super::Told::NotTold(_)) {
        return Ok("unread");
    }
    if !super::names(facts, r, &Q_ERROR)?
        || facts.b(call, "has_star")? != Some(false)
        || facts.b(call, "has_double_star")? != Some(false)
        || facts.i(call, "positional")?.is_none_or(|n| n > 1)
    {
        return Ok("other");
    }
    let mut status = 0;
    // the arguments read whole (mod.rs `arguments_whole`): a list short by a gap is not read
    let Some(args) = super::arguments_whole(facts, call)? else { return Ok("unread") };
    for a in args {
        let place = (facts.i(a, "position")?, facts.s(a, "keyword")?);
        if !matches!(place, (Some(0), None) | (None, Some("status_code" | "detail" | "headers"))) {
            return Ok("other");
        }
        // a literal, or a display (a dict of `headers`) the Python half writes as a container literal
        if !matches!(facts.s(a, "form")?, Some("literal") | Some("container_literal")) {
            return Ok("other");
        }
        let Some(l) = super::literal_of(facts, a)? else { return Ok("unread") };
        if !matches!(l.status, Status::Known) {
            return Ok("unread");
        }
        let ty = facts.s(l, "literal_type")?;
        match place {
            (Some(0), None) | (None, Some("status_code")) => {
                status += 1;
                match plain_int(facts, l)? {
                    Err(()) => return Ok("unread"),
                    Ok(Some(v)) if REFUSING.contains(&v) => {}
                    Ok(_) => return Ok("other"),
                }
            }
            (None, Some("detail")) if matches!(ty, Some("str") | Some("none")) => {}
            (None, Some("headers")) if ty == Some("none") => {}
            (None, Some("headers"))
                if ty == Some("dict")
                    && facts.b(l, "all_items_literal")? == Some(true)
                    && facts.b(l, "has_spread")? == Some(false) => {}
            _ => return Ok("other"),
        }
    }
    Ok(if status == 1 { "refusing" } else { "other" })
}

/// The statuses a refusing raise may carry: the request is refused, unauthenticated, forbidden or not found.
pub(super) const REFUSING: [i64; 3] = [401, 403, 404];

/// Whether a name is bound once, by an assignment of the module's own body with one target, to a non-empty str
/// literal. `Err(())` where a binding, a count or the assignment's value is not told.
fn module_text(facts: &Facts, reference: &Made) -> Result<Result<bool, ()>, Stop> {
    let b = match binding_any(facts, reference)? {
        Taken::Told(b) => b,
        Taken::NotTold(_) => return Ok(Err(())),
        Taken::None => return Ok(Ok(false)),
    };
    let (path, _) = facts.place(b)?;
    let (Some(scope), Some(name)) = (facts.s(b, "scope")?, facts.s(b, "name")?) else { return Ok(Ok(false)) };
    if facts.s(b, "construct")? != Some("assign") || super::module_scope(facts, path)?.as_deref() != Some(scope) {
        return Ok(Ok(false));
    }
    if super::count_not_told(facts, scope, name)? {
        return Ok(Err(()));
    }
    if super::binding_count(facts, scope, name)? != Some(1) {
        return Ok(Ok(false));
    }
    // bound once over the WHOLE module, every function's body counted: a `global` statement naming the key in any
    // function is a second binding (test c)
    match declared_global(facts, name)? {
        Err(()) => return Ok(Err(())),
        Ok(true) => return Ok(Ok(false)),
        Ok(false) => {}
    }
    let Some(st) = facts.s(b, "statement")? else { return Ok(Ok(false)) };
    let Some(s) = facts.by_id("syn.statement", st)? else { return Ok(Ok(false)) };
    if !super::own_body(facts, s)? {
        return Ok(Ok(false));
    }
    let (_, snode) = facts.place(s)?;
    if super::under(facts, path, snode, "targets")?.len() != 1 {
        return Ok(Ok(false));
    }
    let Some(value) = super::one_under(facts, path, snode, "value")? else { return Ok(Err(())) };
    Ok(Ok(match facts.at("syn.literal", path, value)? {
        Some(l) => facts.s(l, "literal_type")? == Some("str") && facts.s(l, "value_str")?.is_some_and(|t| !t.is_empty()),
        None => false,
    }))
}

/// Whether a call is a VERIFYING DECODE of the identity proof `param` (list D's decode): the callee one of
/// `Q_DECODE`; not awaited; two positional arguments and one keyword, `algorithms`, and no star argument (so no
/// `options=`, no `verify=` and no `leeway=` is written); the first positional the parameter's own name, bound
/// once in the guard's scope; the second, the key, a non-empty str literal or a name bound once at the module's
/// top level to one (`module_text`); `algorithms` a list display with no spread, one item or more, every item a
/// str literal and none `none` in any letter case. `Err(())` where a fact the reading asks is not told.
fn verifying_decode(facts: &Facts, call: &Made, param: &str, scope: &str) -> Result<Result<bool, ()>, Stop> {
    let Some(r) = super::callee(facts, call)? else { return Ok(Ok(false)) };
    if matches!(super::told(facts, r)?, super::Told::NotTold(_)) {
        return Ok(Err(()));
    }
    if !super::names(facts, r, &Q_DECODE)?
        || facts.b(call, "awaited")? != Some(false)
        || facts.i(call, "positional")? != Some(2)
        || facts.i(call, "keywords")? != Some(1)
        || facts.b(call, "has_star")? != Some(false)
        || facts.b(call, "has_double_star")? != Some(false)
    {
        return Ok(Ok(false));
    }
    // the library's name used once: the callee of this one call and nothing else (test b2)
    match library_once(facts, r)? {
        Err(()) => return Ok(Err(())),
        Ok(false) => return Ok(Ok(false)),
        Ok(true) => {}
    }
    match super::binding_count(facts, scope, param)? {
        Some(1) => {}
        None => return Ok(Err(())),
        Some(_) => return Ok(Ok(false)),
    }
    let mut proof = false;
    let mut key = false;
    let mut algorithms = false;
    // the arguments read whole (mod.rs `arguments_whole`): a list short by a gap is not told
    let Some(args) = super::arguments_whole(facts, call)? else { return Ok(Err(())) };
    for a in args {
        match (facts.i(a, "position")?, facts.s(a, "keyword")?) {
            (Some(0), None) => {
                if facts.s(a, "form")? != Some("name") || facts.s(a, "dotted")? != Some(param) {
                    return Ok(Ok(false));
                }
                let (apath, anode) = facts.place(a)?;
                let Some(pr) = facts.at("syn.reference", apath, anode)? else { return Ok(Ok(false)) };
                match binding_any(facts, pr)? {
                    Taken::Told(b) if facts.s(b, "construct")? == Some("parameter") && facts.s(b, "name")? == Some(param) => {
                        proof = true
                    }
                    Taken::NotTold(_) => return Ok(Err(())),
                    _ => return Ok(Ok(false)),
                }
            }
            // the key: a non-empty str literal, or a name bound once at the module's top level to one; a key whose
            // value no fact tells (another name, an attribute, a call) is not read as present
            (Some(1), None) => match facts.s(a, "form")? {
                Some("literal") => match super::str_literal(facts, a)? {
                    Some(t) if !t.is_empty() => key = true,
                    _ => return Ok(Ok(false)),
                },
                Some("name") => {
                    let (kpath, knode) = facts.place(a)?;
                    let Some(kr) = facts.at("syn.reference", kpath, knode)? else { return Ok(Ok(false)) };
                    match module_text(facts, kr)? {
                        Err(()) => return Ok(Err(())),
                        Ok(true) => key = true,
                        Ok(false) => return Ok(Ok(false)),
                    }
                }
                _ => return Ok(Ok(false)),
            },
            (None, Some("algorithms")) => {
                let Some(list) = super::literal_of(facts, a)? else { return Ok(Ok(false)) };
                if facts.s(list, "literal_type")? != Some("list")
                    || facts.b(list, "all_items_literal")? != Some(true)
                    || facts.b(list, "has_spread")? != Some(false)
                {
                    return Ok(Ok(false));
                }
                let Some(items) = facts.i(list, "items")? else { return Ok(Err(())) };
                let lid = facts.id(list)?;
                let mut names: Vec<&str> = Vec::new();
                for l in facts.of("syn.literal") {
                    if facts.s(l, "parent")? != Some(lid.as_str()) {
                        continue;
                    }
                    if !matches!(l.status, Status::Known) {
                        return Ok(Err(()));
                    }
                    match (facts.s(l, "literal_type")?, facts.s(l, "value_str")?) {
                        (Some("str"), Some(t)) if !t.eq_ignore_ascii_case("none") => names.push(t),
                        _ => return Ok(Ok(false)),
                    }
                }
                if items < 1 || names.len() as i64 != items {
                    return Ok(Ok(false));
                }
                // ONE FAMILY (test a): a list that mixes the families, or holds a name of neither, is no list D
                // decode
                if !one_family(&names) {
                    return Ok(Ok(false));
                }
                algorithms = true;
            }
            _ => return Ok(Ok(false)),
        }
    }
    Ok(Ok(proof && key && algorithms))
}

/// The reading of a guard's body against LIST D, the verifying decode's closed list, where the guard's one
/// parameter `param` is handed the bearer value (`bearer_parameter`). The list is two top-level statements and
/// nothing else, in this order: (D1) `N = DECODE(...)`, an assignment with one target, a local name of an
/// assignment bound once in the scope and not the parameter, its whole value a verifying decode
/// (`verifying_decode`); (D2) `return N`, the last statement, its value that name. On the one path of such a body
/// the return is reached only by the decode completing: no `try`, no `with`, no `finally`, no loop, no
/// conditional, no nested definition and no other statement is in the list, and a generator (whose `yield` would
/// hand the request on) is not. Any other body reads `outside_list`; one where a fact the reading asks is not told
/// reads `unread`.
pub(super) fn read_decode(facts: &Facts, callee: &Made, param: &str) -> Result<Body, Stop> {
    let id = facts.id(callee)?;
    let (path, _) = facts.place(callee)?;
    let scope = facts.s(callee, "opens")?.ok_or(Stop)?;
    let mut raises = 0;
    for e in facts.of("syn.exit") {
        if !matches!(facts.s(e, "exit_kind")?, Some("raise") | Some("raise_from") | Some("bare_raise")) {
            continue;
        }
        if let Some(st) = facts.s(e, "statement")? {
            if let Some(s) = facts.by_id("syn.statement", st)? {
                if facts.s(s, "scope")? == Some(scope) {
                    raises += 1;
                }
            }
        }
    }
    let word = |form: &'static str, raise: &'static str, untold: bool| Body {
        untold,
        form,
        raise,
        header: "none",
        raises,
        absent: false,
        error_values: "unread",
        header_values: "unread",
        keys: Vec::new(),
    };
    if facts.bindings_covered(scope, None) {
        return Ok(word("unread", "unread", true));
    }
    let outside = word("outside_list", if raises > 0 { "raises_outside_form" } else { "unread" }, false);
    if facts.b(callee, "is_generator")? != Some(false) {
        return Ok(outside);
    }
    let mut top: Vec<&Made> = Vec::new();
    for s in facts.of("syn.statement") {
        if facts.s(s, "owner_definition")? == Some(id.as_str()) {
            // a statement owned by another statement (under a try, a with, an if, a loop) is none of list D
            if !matches!(s.status, Status::Known) || !matches!(facts.v(s, "owner_statement")?, Value::Null) {
                return Ok(outside);
            }
            if facts.s(s, "body_field")? != Some("body") {
                return Ok(outside);
            }
            top.push(s);
        }
    }
    if top.len() != 2 || facts.i(callee, "statements")? != Some(2) {
        return Ok(outside);
    }
    // the place order of the two statements is their order in the body
    top.sort_by_key(|s| facts.place(s).map(|(_, n)| n).unwrap_or(i64::MAX));
    let (first, second) = (top[0], top[1]);
    // D1
    if facts.s(first, "statement_class")? != Some("Assign") || facts.b(first, "is_last")? != Some(false) {
        return Ok(outside);
    }
    let (_, node) = facts.place(first)?;
    let targets = super::under(facts, path, node, "targets")?;
    let [(target, _)] = targets.as_slice() else { return Ok(outside) };
    let b = match facts.binding_at(path, *target)? {
        Taken::Told(b) => b,
        Taken::NotTold(_) => return Ok(word("unread", "unread", true)),
        Taken::None => return Ok(outside),
    };
    let Some(local) = facts.s(b, "name")? else { return Ok(outside) };
    if facts.s(b, "construct")? != Some("assign") || local == param {
        return Ok(outside);
    }
    match super::binding_count(facts, scope, local)? {
        Some(1) => {}
        None => return Ok(word("unread", "unread", false)),
        Some(_) => return Ok(outside),
    }
    let Some(call) = (match super::one_under(facts, path, node, "value")? {
        Some(n) => facts.at("syn.call", path, n)?,
        None => None,
    }) else {
        return Ok(outside);
    };
    match verifying_decode(facts, call, param, scope)? {
        Ok(true) => {}
        Ok(false) => return Ok(outside),
        Err(()) => return Ok(word("unread", "unread", false)),
    }
    // D2
    if facts.s(second, "statement_class")? != Some("Return") || facts.b(second, "is_last")? != Some(true) {
        return Ok(outside);
    }
    let (_, rnode) = facts.place(second)?;
    let Some(exit) = facts.at("syn.exit", path, rnode)? else { return Ok(outside) };
    if facts.s(exit, "exit_kind")? != Some("return") || facts.s(exit, "value_form")? != Some("name") {
        return Ok(outside);
    }
    // the returned name: the reference under the return at role value, the decode's own local
    let Some(n) = super::one_under(facts, path, rnode, "value")? else { return Ok(word("unread", "unread", false)) };
    let Some(r) = facts.at("syn.reference", path, n)? else { return Ok(outside) };
    if facts.s(r, "form")? != Some("name") || facts.s(r, "dotted")? != Some(local) {
        return Ok(outside);
    }
    match binding_any(facts, r)? {
        Taken::Told(rb) if facts.id(rb)? == facts.id(b)? => {}
        Taken::NotTold(_) => return Ok(word("unread", "unread", true)),
        _ => return Ok(outside),
    }
    if raises != 0 {
        return Ok(outside);
    }
    Ok(word("decode_row_list", "returns_after_decode", false))
}
