//! The reading the group's three entry operands share (`body_entry_form` on F5, `passed_entry_form` on F5c,
//! `own_level_entry_form` on F-GREACH): each written-shape condition of the entry the operand is held to, tested from
//! the facts the Python step writes, in the paper's order. A condition the facts tell and that fails gives the second
//! word (the shape was read, and it is not the entry's). A condition the facts do not tell, and that no narrower
//! test shuts out whole, is noted by its label in the profile's table of entry conditions, and the walk goes on, so that a
//! later told failure still reads; where one or more stay noted and no told condition fails, the operand is WITHHELD
//! under `stdhttp.dispatch_entry_condition_not_told` and no word is written: never the second word there. Each
//! condition that the trunk's facts do not tell is ONE NAMED PLACE below (a function whose doc sentence says which
//! fact the trunk lacks), so that the mend, when the trunk gains the fact, is that one place. No fact of its own.
//! Stops: those of the folder (mod.rs).

use super::dispatch_branch::{Disp, span_of};
use super::Facts;
use crate::trunk::step::{Made, Stop};

pub const NOT_TOLD: &str = "stdhttp.dispatch_entry_condition_not_told";

/// What an entry's conditions give for one fact.
#[derive(Clone, Debug, PartialEq, Eq)]
pub(super) enum Entry {
    /// Every condition told and met: the first word.
    Met,
    /// A told condition fails (the first that fails, by the paper's sentence).
    Failed(&'static str),
    /// No told condition fails, and these are not told: the operand withheld.
    NotTold(Vec<&'static str>),
}

impl Entry {
    /// The word written, None where the operand is withheld.
    pub fn word(&self) -> Option<&'static str> {
        match self {
            Entry::Met => Some("shape_the_entry_speaks_of"),
            Entry::Failed(_) => Some("another_shape"),
            Entry::NotTold(_) => None,
        }
    }
}

/// Which entry: the branch's (F5), the try's and the if's (F5c), the own-level order's (F-GREACH).
#[derive(Clone, Copy, PartialEq, Eq)]
pub(super) enum Which {
    Body,
    Try,
    If,
    Own,
}

impl Which {
    fn annotation_label(self) -> &'static str {
        match self {
            Which::Body => "b4",
            Which::Try => "t3",
            Which::If => "i4",
            Which::Own => "o10",
        }
    }
    fn sign_label(self) -> &'static str {
        match self {
            Which::Body => "b13",
            Which::Try => "t15",
            Which::If => "i13",
            Which::Own => "o5",
        }
    }
}

/// THE ONE NAMED PLACE OF THE RETURN ANNOTATION'S ABSENCE (b4, t3, i4, o10): that D has no annotation of its return.
/// Told by the def's own fact, `returns_annotated` of `syn.definition` (true where the def carries a return
/// annotation of any form, false where it carries none). Some(true): told absent; Some(false): told present (the
/// condition fails); None where the operand is null: not told.
fn return_annotation_absent(facts: &Facts, def: &Made) -> Result<Option<bool>, Stop> {
    Ok(facts.b(def, "returns_annotated")?.map(|a| !a))
}

/// THE ONE NAMED PLACE OF A CONSTANT ARGUMENT's SIGN (b13, t15, i13, i16, o5, o6, o15): that an int argument is the
/// constant node the entry asks for. Told by the number's literal fact, `sign_written` (`none`, `plus` or `minus`,
/// the sign the literal maker folds into the one fact): `none` is the bare constant, Some(true); a sign written
/// before the number, `+1` or `-0` (whose value reads 0, the sign said), is a unary operation and not the constant
/// node, Some(false); so is a negative value. None where the operand is null: not told.
fn int_argument_is_constant(facts: &Facts, lit: &Made) -> Result<Option<bool>, Stop> {
    Ok(match (facts.s(lit, "sign_written")?, facts.i(lit, "value_int")?) {
        (_, Some(v)) if v < 0 => Some(false),
        (Some("plus" | "minus"), _) => Some(false),
        (Some("none"), Some(_)) => Some(true),
        _ => None,
    })
}

/// THE ONE NAMED PLACE OF THE CONDITIONAL EXPRESSION IN A TEST (b15, and the if's tests through it): that no
/// operand reached from the test through a not, an and or an or is a conditional expression. Told by the Python
/// kind `pysyn.conditional_expression`, one fact at every conditional expression's node: Some(false) where one
/// stands at a leaf's node. NO ABSENCE IS READ where the kind's maker withheld. Its maker meets no cap and writes
/// no gap of its own; it writes nothing for a file in three forms, and each is read here as not told, None: (1) a
/// gap naming this kind, for D's file or for the input (the outcome maker's, one for each kind of its list, at a
/// file with no tree to read or at a gap of the input's extent); (2) a gap of extent file for D's file, or of extent
/// input, naming ANY kind of the outcome maker's list (the conditional maker skips such a file whatever kind the gap
/// names, so one gap withholds more than the kind it names); (3) no outcome fact standing for D's file. Otherwise no
/// fact at any leaf is told, Some(true).
fn no_conditional_in_test(facts: &Facts, d: &Disp, leaves: &[i64]) -> Result<Option<bool>, Stop> {
    for f in facts.of("pysyn.conditional_expression") {
        if facts.s(f, "path")? == Some(d.path.as_str()) && facts.i(f, "node")?.is_some_and(|n| leaves.contains(&n)) {
            return Ok(Some(false));
        }
    }
    for g in facts.of("syn.gap") {
        let path = facts.s(g, "path")?;
        let kind = facts.s(g, "withholds_kind")?;
        if kind == Some("pysyn.conditional_expression") && (path.is_none() || path == Some(d.path.as_str())) {
            return Ok(None);
        }
        let wpath = facts.s(g, "withholds_path")?;
        let of_file = match facts.s(g, "extent")? {
            Some("input") => true,
            Some("file") => wpath == Some(d.path.as_str()),
            _ => false,
        };
        if of_file && kind.is_some_and(|k| OUTCOME_WITHHELD.contains(&k)) {
            return Ok(None);
        }
    }
    if !facts.of("syn.file_outcome").iter().any(|o| facts.s(o, "path").ok().flatten() == Some(d.path.as_str())) {
        return Ok(None);
    }
    Ok(Some(true))
}

/// The kinds the Python half's outcome maker withholds for a file with no tree to read (its list `WITHHELD`, in
/// kernel/src/pysyn/outcome.rs, which is not visible from this module): a gap of extent file or input naming any of
/// them makes the conditional expression's maker write nothing for that file.
pub(super) const OUTCOME_WITHHELD: [&str; 19] = [
    "syn.scope",
    "pysyn.scope_declaration",
    "syn.binding",
    "syn.import",
    "syn.reference",
    "syn.literal",
    "syn.definition",
    "syn.parameter",
    "syn.decorator",
    "syn.class_base",
    "syn.call",
    "syn.call_argument",
    "syn.statement",
    "syn.enclosure",
    "syn.exit",
    "pysyn.comparison",
    "pysyn.conditional_expression",
    "syn.dynamic_site",
    "syn.node",
];

/// THE ONE NAMED PLACE OF A CONSTANT BARE IN A TEST's BOOLEAN STRUCTURE (i23): that a constant standing as an
/// operand of an and, an or or a not is so placed. Told by the kind for a boolean operation's operands: the leaves
/// past an and or an or are the nodes the operation's `pysyn.boolean_operand` facts name (a nested operation one
/// operand of the outer, with operand facts of its own), so a constant leaf there is the literal fact at a named
/// operand's node; under a not, told as before. THE TELLING IS AT THE CALLER (`if_test`): it calls this only for a
/// leaf taken from those operand facts (`leaves`), where more than one leaf stands and the literal fact at that
/// leaf's node is the constant; this function takes no fact of its own and answers that the condition fails,
/// Some(false).
fn constant_bare_in_boolean(_facts: &Facts, _lit: &Made) -> Option<bool> {
    Some(false)
}

/// THE ONE NAMED PLACE OF A TUPLE OF CONSTANTS AS A COMPARISON's OPERAND (i25): the table of conditions told at this
/// save tells it only for a tuple on the RIGHT of the one comparison, no item of it a tuple and no spread in it (the
/// literal fact of type tuple at the operand's node, `has_spread` false, no item's literal fact, by `parent`, of type
/// tuple): Some(true). A tuple on the left, an item that is a tuple, a spread: None, not told.
fn tuple_operand_told(facts: &Facts, lit: &Made, side: &str) -> Result<Option<bool>, Stop> {
    if side != "right" || facts.b(lit, "has_spread")? != Some(false) {
        return Ok(None);
    }
    let id = facts.id(lit)?;
    for f in facts.of("syn.literal") {
        if facts.s(f, "parent")? == Some(id.as_str()) && facts.s(f, "literal_type")? == Some("tuple") {
            return Ok(None);
        }
    }
    Ok(Some(true))
}

/// THE ONE NAMED PLACE OF A GLOBAL OR NONLOCAL STATEMENT NAMING self (the if's sentence 2), and of N, E, t or w
/// named in one (the try's sentence 4). Told by the Python kind `pysyn.scope_declaration`: one fact for each name
/// such a statement names, its `node` the statement's own node and its `form` `global` or `nonlocal`. Some(false)
/// where a fact of the statement's path and node names one of `names`; Some(true) where the statement's facts stand,
/// each known, and name none. None, not told: where no such fact stands for the statement (every such statement
/// names a name), where one is not known, or where a gap withholds that kind for the file or the input.
fn global_names_told(facts: &Facts, stmt: &Made, names: &[&str]) -> Result<Option<bool>, Stop> {
    let (path, node) = (facts.s(stmt, "path")?, facts.i(stmt, "node")?);
    for g in facts.of("syn.gap") {
        let gp = facts.s(g, "path")?;
        if facts.s(g, "withholds_kind")? == Some("pysyn.scope_declaration") && (gp.is_none() || gp == path) {
            return Ok(None);
        }
    }
    let mut seen = false;
    let mut named = false;
    for f in facts.of("pysyn.scope_declaration") {
        if facts.s(f, "path")? != path || facts.i(f, "node")? != node || !matches!(facts.s(f, "form")?, Some("global" | "nonlocal")) {
            continue;
        }
        if f.status != crate::trunk::step::Status::Known {
            return Ok(None);
        }
        seen = true;
        if facts.s(f, "name")?.is_some_and(|n| names.contains(&n)) {
            named = true;
        }
    }
    Ok(if !seen { None } else { Some(!named) })
}

fn mangled(n: &str) -> bool {
    n.starts_with("__") && !n.ends_with("__")
}

const CLASS_CELLS: [&str; 3] = ["__class__", "__classdict__", "__conditional_annotations__"];

/// One condition-walk: the noted labels, and the first failure.
struct Walk {
    untold: Vec<&'static str>,
}

impl Walk {
    fn note(&mut self, l: &'static str) {
        if !self.untold.contains(&l) {
            self.untold.push(l);
        }
    }
    fn end(self) -> Entry {
        if self.untold.is_empty() { Entry::Met } else { Entry::NotTold(self.untold) }
    }
}

/// The statements of D's own level, in order.
pub(super) fn own_level(facts: &Facts, d: &Disp) -> Result<Vec<usize>, Stop> {
    let mut out = Vec::new();
    for (k, s) in d.stmts.iter().enumerate() {
        if facts.s(s.f, "owner_definition")? == Some(d.d_id.as_str()) && facts.s(s.f, "owner_statement")?.is_none() {
            out.push(k);
        }
    }
    Ok(out)
}

/// Whether a node of the path lies inside D's written span.
fn in_d(facts: &Facts, d: &Disp, f: &Made) -> Result<bool, Stop> {
    let (Some(ds), Some(fs)) = (span_of(facts, d.d)?, span_of(facts, f)?) else { return Ok(false) };
    Ok(facts.s(f, "path")? == Some(d.path.as_str()) && ds.holds(&fs) && facts.i(f, "node")? != facts.i(d.d, "node")?)
}

/// The def's conditions the entries share, from D's syn.definition, syn.parameter, syn.statement, syn.binding,
/// syn.import and syn.enclosure facts and C's syn.definition.
fn def_conditions(facts: &Facts, d: &Disp, w: Which, walk: &mut Walk) -> Result<Option<&'static str>, Stop> {
    let def = d.d;
    // a def statement standing in the body of the declared class, a class statement of the module's own body
    let Some(class) = d.c else { return Ok(Some("def-in-class")) };
    let path = d.path.as_str();
    let ds = facts.at("syn.statement", path, facts.i(def, "node")?.ok_or(Stop)?)?;
    let cs = facts.at("syn.statement", path, facts.i(class, "node")?.ok_or(Stop)?)?;
    let (Some(ds), Some(cs)) = (ds, cs) else { return Ok(Some("def-in-class")) };
    if facts.s(def, "definition_kind")? != Some("function") || facts.s(ds, "owner_statement")?.is_some()
        || facts.s(ds, "scope")? != facts.s(class, "opens")? || facts.s(cs, "owner_statement")?.is_some()
        || facts.s(cs, "body_field")? != Some("module")
    {
        return Ok(Some("def-in-class"));
    }
    // the class statement has no type parameters (the try's, the if's and the order's entries)
    if w != Which::Body && facts.i(class, "type_params")? != Some(0) {
        return Ok(Some("class-type-params"));
    }
    // not async; no decorator
    if facts.b(def, "is_async")? != Some(false) {
        return Ok(Some("async"));
    }
    if facts.i(def, "decorators")? != Some(0) {
        return Ok(Some("decorator"));
    }
    if matches!(w, Which::If | Which::Own) && facts.i(def, "type_params")? != Some(0) {
        return Ok(Some("def-type-params"));
    }
    // the one positional parameter self: no default, no annotation
    let mut params = Vec::new();
    for p in facts.of("syn.parameter") {
        if facts.s(p, "definition")? == Some(d.d_id.as_str()) {
            params.push(*p);
        }
    }
    match params.as_slice() {
        [p] if facts.i(p, "index")? == Some(0) && facts.s(p, "name")? == Some("self")
            && facts.s(p, "parameter_kind")? == Some("positional_or_keyword") => {}
        _ => return Ok(Some("params")),
    }
    for p in &params {
        if facts.b(p, "has_default")? != Some(false) {
            return Ok(Some("default"));
        }
        if facts.b(p, "has_annotation")? != Some(false) {
            return Ok(Some("annotation"));
        }
    }
    match return_annotation_absent(facts, def)? {
        Some(true) => {}
        Some(false) => return Ok(Some("return-annotation")),
        None => walk.note(w.annotation_label()),
    }
    // no yield, no await
    if facts.b(def, "is_generator")? != Some(false) {
        return Ok(Some("yield"));
    }
    if facts.b(def, "has_await")? != Some(false) {
        return Ok(Some("await"));
    }
    // no nested def or lambda (any depth), and no class statement where the entry names one
    for f in facts.of("syn.definition") {
        if !in_d(facts, d, f)? {
            continue;
        }
        match facts.s(f, "definition_kind")? {
            Some("function") | Some("lambda") => return Ok(Some("nested-def-or-lambda")),
            Some("class") if w != Which::Try => return Ok(Some("class-statement")),
            _ => {}
        }
    }
    // no comprehension (any depth)
    for e in facts.of("syn.enclosure") {
        if matches!(facts.s(e, "ancestor_class")?, Some("ListComp" | "SetComp" | "DictComp" | "GeneratorExp" | "Await" | "Yield" | "YieldFrom" | "Lambda"))
            && in_d(facts, d, e)?
        {
            return Ok(Some("comprehension"));
        }
    }
    // statements of D by class
    for s in &d.stmts {
        match s.class.as_str() {
            "TypeAlias" if matches!(w, Which::Body | Which::If) => return Ok(Some("type-alias")),
            "ClassDef" if w != Which::Try => return Ok(Some("class-statement")),
            "For" | "AsyncFor" | "While" | "With" | "AsyncWith" | "Match" | "Delete" | "Global" | "Nonlocal" if w == Which::Own => {
                return Ok(Some("own-statement-class"));
            }
            // the if's sentence 2: no global or nonlocal statement of D names self (the try's names are read in
            // `try_entry`, once its shape gives them)
            "Global" | "Nonlocal" if w == Which::If => match global_names_told(facts, s.f, &["self"])? {
                Some(false) => return Ok(Some("global-self")),
                Some(true) => {}
                None => walk.note("i-global"),
            },
            _ => {}
        }
    }
    // no del of self; no except clause binding self (the branch's sentence 18)
    let scope = facts.s(def, "opens")?;
    for b in facts.of("syn.binding") {
        if scope.is_none() || facts.s(b, "scope")? != scope || facts.s(b, "name")? != Some("self") {
            continue;
        }
        match facts.s(b, "construct")? {
            Some("delete") => return Ok(Some("del-self")),
            Some("except_name") if w == Which::Body => return Ok(Some("except-self")),
            _ => {}
        }
    }
    // the module binds no name self by an import of its own scope; a star import there turned away (narrower)
    if w != Which::Own {
        let module = facts.s(class, "bound_in")?;
        for i in facts.of("syn.import") {
            if facts.s(i, "path")? == Some(path) && facts.s(i, "scope")? == module && facts.s(i, "form")? == Some("star") {
                return Ok(Some("module-star-import"));
            }
        }
        for b in facts.of("syn.binding") {
            if facts.s(b, "scope")? == module && facts.s(b, "name")? == Some("self")
                && matches!(facts.s(b, "construct")?, Some("import" | "import_dotted_head" | "import_from"))
            {
                return Ok(Some("module-import-self"));
            }
        }
    }
    Ok(None)
}

/// A call's constant positional arguments: told failure, or noted sign; Ok(Some(count)) where every argument is an
/// int, str or bytes constant with no keyword and no star.
fn constant_args(facts: &Facts, call: &Made, w: Which, walk: &mut Walk) -> Result<Option<i64>, Stop> {
    if facts.i(call, "keywords")? != Some(0) || facts.b(call, "has_star")? != Some(false) || facts.b(call, "has_double_star")? != Some(false) {
        return Ok(None);
    }
    let cid = facts.id(call)?;
    let mut n = 0;
    for a in facts.of("syn.call_argument") {
        if facts.s(a, "call")? != Some(cid.as_str()) {
            continue;
        }
        n += 1;
        if facts.s(a, "keyword")?.is_some() || facts.b(a, "is_star")? == Some(true) || facts.s(a, "form")? != Some("literal") {
            return Ok(None);
        }
        let Some(lid) = facts.s(a, "literal")? else { return Ok(None) };
        let Some(lit) = facts.by_id("syn.literal", lid)? else { return Ok(None) };
        match facts.s(lit, "literal_type")? {
            Some("str" | "bytes") => {}
            Some("int") => match int_argument_is_constant(facts, lit)? {
                Some(true) => {}
                Some(false) => return Ok(None),
                None => walk.note(w.sign_label()),
            },
            _ => return Ok(None),
        }
    }
    if Some(n) != facts.i(call, "positional")? {
        return Ok(None);
    }
    Ok(Some(n))
}

/// The call that is a statement's whole value (an Expr's or a Return's), at the node after the statement's.
fn value_call<'a>(facts: &Facts<'a>, d: &Disp<'a>, i: usize) -> Result<Option<&'a Made>, Stop> {
    let s = &d.stmts[i];
    let Some(c) = d.ix.of(s.node + 1, "syn.call") else { return Ok(None) };
    let (Some(ss), Some(cs)) = (span_of(facts, s.f)?, span_of(facts, c)?) else { return Ok(None) };
    if (cs.2, cs.3) != (ss.2, ss.3) || facts.s(c, "statement")? != Some(s.id.as_str()) {
        return Ok(None);
    }
    Ok(Some(c))
}

/// A call of an attribute of self (parts 2), or of an attribute of an attribute of self where `deep` (parts 3),
/// each attribute a plain name.
fn self_attr_call(facts: &Facts, c: &Made, deep: bool) -> Result<bool, Stop> {
    let parts = facts.i(c, "parts")?.unwrap_or(0);
    let dotted = facts.s(c, "dotted")?.unwrap_or("");
    let names: Vec<&str> = dotted.split('.').collect();
    Ok(facts.s(c, "callee_form")? == Some("attribute_chain") && facts.s(c, "root")? == Some("self")
        && (parts == 2 || (deep && parts == 3)) && names.len() as i64 == parts && names[0] == "self"
        && names[1..].iter().all(|n| !mangled(n)))
}

/// A bare `return` at position i.
fn bare_return(facts: &Facts, d: &Disp, i: usize) -> Result<bool, Stop> {
    if d.stmts[i].class != "Return" {
        return Ok(false);
    }
    let e = facts.at("syn.exit", &d.path, d.stmts[i].node)?;
    Ok(e.is_some_and(|e| facts.s(e, "value_form").ok().flatten().is_none()))
}

/// A `return self.p(C)` at position i: told failure or the call.
fn return_of_self_call<'a>(facts: &Facts<'a>, d: &Disp<'a>, i: usize) -> Result<Option<&'a Made>, Stop> {
    if d.stmts[i].class != "Return" {
        return Ok(None);
    }
    match value_call(facts, d, i)? {
        Some(c) if self_attr_call(facts, c, false)? => Ok(Some(c)),
        _ => Ok(None),
    }
}

/// The operands of a test reached through not, and, or: each leaf node, and whether the walk read the structure.
fn leaves(facts: &Facts, d: &Disp, t: i64, out: &mut Vec<i64>, depth: usize) -> Result<bool, Stop> {
    if depth > 64 {
        return Ok(false);
    }
    match d.ix.of(t, "pysyn.comparison") {
        Some(c) => match facts.s(c, "test_form")? {
            Some("bool_and" | "bool_or") => {
                let Some(ops) = d.ix.bool_operands(facts, t)? else { return Ok(false) };
                for o in ops {
                    if !leaves(facts, d, o, out, depth + 1)? {
                        return Ok(false);
                    }
                }
                Ok(true)
            }
            Some("not") => leaves(facts, d, t + 2, out, depth + 1),
            _ => {
                out.push(t);
                Ok(true)
            }
        },
        None => {
            out.push(t);
            Ok(true)
        }
    }
}

/// THE ONE NAMED PLACE OF A LEAF OF A TEST's BOOLEAN STRUCTURE: that a node `leaves` found is itself an operand of
/// the If's test, a BoolOp or a not. The operands past an and or an or are found by place (the first node after the
/// one before ends), and a node with no fact (a binary operation, a formatted text) is not seen, so a node found so
/// may stand inside such an operand. Told where the node's own enclosure fact of distance 1 names an If (role test),
/// a BoolOp (role values) or a UnaryOp (role operand) as its parent: Some(true); Some(false) where it names another;
/// None where no such fact stands.
fn operand_of_structure(facts: &Facts, d: &Disp, n: i64) -> Result<Option<bool>, Stop> {
    for e in facts.of("syn.enclosure") {
        if facts.s(e, "path")? == Some(d.path.as_str()) && facts.i(e, "node")? == Some(n) && facts.i(e, "distance")? == Some(1) {
            return Ok(Some(matches!(
                (facts.s(e, "ancestor_class")?, facts.s(e, "role")?),
                (Some("If"), Some("test")) | (Some("BoolOp"), Some("values")) | (Some("UnaryOp"), Some("operand"))
            )));
        }
    }
    Ok(None)
}

/// The test conditions of the branch's entry (sentence 8): no chained comparison, no conditional expression, not a
/// constant.
fn branch_test(facts: &Facts, d: &Disp, i: usize, walk: &mut Walk) -> Result<Option<&'static str>, Stop> {
    let (t, _) = d.test_range(facts, i)?;
    if test_constant(facts, d, i)? {
        return Ok(Some("test-constant"));
    }
    let mut ls = Vec::new();
    if !leaves(facts, d, t, &mut ls, 0)? {
        return Ok(Some("test-unread"));
    }
    for l in &ls {
        if let Some(c) = d.ix.of(*l, "pysyn.comparison") {
            if facts.s(c, "test_form")? == Some("compare") && facts.i(c, "operators")?.unwrap_or(0) >= 2 {
                // the leaves past an and or an or are found by place; a comparison there is an operand of the
                // boolean structure only where its parent, told by its enclosure fact, is the If, a BoolOp or a not
                match operand_of_structure(facts, d, *l)? {
                    Some(true) => return Ok(Some("chained-comparison")),
                    _ => walk.note("b-operand-by-place"),
                }
            }
        }
    }
    match no_conditional_in_test(facts, d, &ls)? {
        Some(true) => {}
        Some(false) => return Ok(Some("conditional-expression")),
        None => walk.note("b15"),
    }
    Ok(None)
}

/// `body_entry_form` of the F5 at position i, its `body_end_form` the first word (else the caller writes null).
pub(super) fn body_entry(facts: &Facts, d: &Disp, i: usize) -> Result<Entry, Stop> {
    let mut walk = Walk { untold: Vec::new() };
    if let Some(f) = def_conditions(facts, d, Which::Body, &mut walk)? {
        return Ok(Entry::Failed(f));
    }
    let s = &d.stmts[i];
    // (sentence 3) directly in D's body; no else
    if facts.s(s.f, "owner_definition")? != Some(d.d_id.as_str()) || facts.s(s.f, "owner_statement")?.is_some() {
        return Ok(Entry::Failed("if-not-at-d-level"));
    }
    if !d.direct(facts, i, "orelse")?.is_empty() {
        return Ok(Entry::Failed("if-else"));
    }
    // (sentence 4) two statements or more: expression statements of calls, then a bare return
    let body = d.direct(facts, i, "body")?;
    if body.len() < 2 {
        return Ok(Entry::Failed("body-shape"));
    }
    let (last, rest) = body.split_last().ok_or(Stop)?;
    if !bare_return(facts, d, *last)? {
        return Ok(Entry::Failed("body-shape"));
    }
    for k in rest {
        if d.stmts[*k].class != "Expr" {
            return Ok(Entry::Failed("body-shape"));
        }
        let Some(c) = value_call(facts, d, *k)? else { return Ok(Entry::Failed("body-call")) };
        if !self_attr_call(facts, c, true)? {
            return Ok(Entry::Failed("body-call"));
        }
        if constant_args(facts, c, Which::Body, &mut walk)?.is_none() {
            return Ok(Entry::Failed("body-call-arguments"));
        }
    }
    // (sentence 8) the test
    if let Some(f) = branch_test(facts, d, i, &mut walk)? {
        return Ok(Entry::Failed(f));
    }
    // the def's own bars (b), asked only where every other condition is met and told
    if walk.untold.is_empty() {
        match def_bars_told(facts, d)? {
            Some(true) => {}
            Some(false) => return Ok(Entry::Failed("def-bars")),
            None => walk.note("b-def-bars"),
        }
    }
    Ok(walk.end())
}

/// THE ONE NAMED PLACE OF THE DEF's OWN BARS (the paper's (b), for the branch's, the try's and the if's entries): the
/// dispatcher's def holds no class statement, no type alias statement, no global and no nonlocal statement, of any
/// name, anywhere in its own nodes. Told otherwise, Some(false), where a statement fact of D's own scope (every
/// statement of D's body at any depth of its own compound statements is one) has the class ClassDef, TypeAlias,
/// Global or Nonlocal; or a syn.definition of kind class stands inside D's span; or a pysyn.scope_declaration fact of
/// form global or nonlocal stands inside D's span (whatever name it names). Told that none stands, Some(true), only
/// where the half writes those three kinds for D's file (`half_withholds` false for syn.statement,
/// pysyn.scope_declaration and syn.definition) and every statement fact of D's scope is known with its class written.
/// Otherwise None, not told.
fn def_bars_told(facts: &Facts, d: &Disp) -> Result<Option<bool>, Stop> {
    for s in &d.stmts {
        if matches!(s.class.as_str(), "ClassDef" | "TypeAlias" | "Global" | "Nonlocal") {
            return Ok(Some(false));
        }
    }
    for f in facts.of("syn.definition") {
        if facts.s(f, "definition_kind")? == Some("class") && in_d(facts, d, f)? {
            return Ok(Some(false));
        }
    }
    for f in facts.of("pysyn.scope_declaration") {
        if matches!(facts.s(f, "form")?, Some("global" | "nonlocal")) && in_d(facts, d, f)? {
            return Ok(Some(false));
        }
    }
    for k in ["syn.statement", "pysyn.scope_declaration", "syn.definition"] {
        if half_withholds(facts, d, k)? {
            return Ok(None);
        }
    }
    for s in &d.stmts {
        if s.f.status != crate::trunk::step::Status::Known || s.class.is_empty() {
            return Ok(None);
        }
    }
    Ok(Some(true))
}

/// Whether a name is bound in D (a binding of D's scope, or a parameter).
fn bound_in_d(facts: &Facts, d: &Disp, n: &str) -> Result<bool, Stop> {
    let scope = facts.s(d.d, "opens")?;
    for b in facts.of("syn.binding") {
        if scope.is_some() && facts.s(b, "scope")? == scope && facts.s(b, "name")? == Some(n) {
            return Ok(true);
        }
    }
    for p in facts.of("syn.parameter") {
        if facts.s(p, "definition")? == Some(d.d_id.as_str()) && facts.s(p, "name")? == Some(n) {
            return Ok(true);
        }
    }
    Ok(false)
}

/// The names N and E's shared conditions (the try's sentence 4 and 15; the order's sentence 3, 10 and (ii)).
fn n_e_conditions(facts: &Facts, d: &Disp, names: &[&str], w: Which) -> Result<Option<&'static str>, Stop> {
    for n in names {
        if bound_in_d(facts, d, n)? {
            return Ok(Some("n-e-bound"));
        }
        if mangled(n) || CLASS_CELLS.contains(n) {
            return Ok(Some("n-e-name"));
        }
        if *n == "__debug__" {
            return Ok(Some("n-e-debug"));
        }
        if w == Which::Own && *n == "super" {
            return Ok(Some("n-e-super"));
        }
    }
    Ok(None)
}

/// The try's shape at position i: `w = N[t]`, `except E:`, `return self.p(C)`; Ok(Err(fail)) or the names and the
/// handler's return call.
fn try_shape<'a>(facts: &Facts<'a>, d: &Disp<'a>, i: usize) -> Result<Result<(String, String, String, String, &'a Made), &'static str>, Stop> {
    if d.stmts[i].class != "Try" {
        return Ok(Err("try-shape"));
    }
    if !d.direct(facts, i, "orelse")?.is_empty() || !d.direct(facts, i, "finalbody")?.is_empty() {
        return Ok(Err("try-else-or-finally"));
    }
    let body = d.direct(facts, i, "body")?;
    let [a] = body.as_slice() else { return Ok(Err("try-body")) };
    let s = &d.stmts[*a];
    if s.class != "Assign" {
        return Ok(Err("try-body"));
    }
    let Some(ss) = span_of(facts, s.f)? else { return Ok(Err("try-body")) };
    // one Name target
    let mut targets = Vec::new();
    for b in facts.of("syn.binding") {
        if facts.s(b, "statement")? == Some(s.id.as_str()) {
            targets.push(*b);
        }
    }
    let tgt = d.ix.of(s.node + 1, "syn.reference");
    let w_name = match (targets.as_slice(), tgt) {
        ([_], Some(r)) if facts.s(r, "form")? == Some("name") && facts.s(r, "context")? == Some("store") => facts.s(r, "dotted")?.unwrap_or("").to_string(),
        _ => return Ok(Err("try-body")),
    };
    // the value a Subscript of a Name by a Name, ending where the statement ends: exactly two references in it, the
    // subscript AT the Assign's value node (the node after the one Name target and its context node) and the slice
    // AT the subscript's slice node (after the plain Name N and its context node), so that no operator over either
    // passes as the value itself
    let mut refs = Vec::new();
    for (n, fs) in d.ix.at.range(s.node + 2..) {
        let Some(r) = fs.iter().find(|f| f.kind == "syn.reference") else { continue };
        let Some(rs) = span_of(facts, r)? else { continue };
        if !ss.holds(&rs) {
            break;
        }
        refs.push((*n, *r, rs));
    }
    let n_name;
    let t_name;
    match refs.as_slice() {
        [(sn, sub, sp), (ln, sl, _)] if *sn == s.node + 3 && *ln == s.node + 6
            && facts.s(sub, "form")? == Some("subscript_on_chain") && facts.s(sub, "root_form")? == Some("name")
            && facts.i(sub, "parts")? == Some(1) && (sp.2, sp.3) == (ss.2, ss.3) && facts.s(sl, "form")? == Some("name") && facts.s(sl, "context")? == Some("load") =>
        {
            n_name = facts.s(sub, "root")?.unwrap_or("").to_string();
            t_name = facts.s(sl, "dotted")?.unwrap_or("").to_string();
        }
        _ => return Ok(Err("try-body")),
    }
    // one handler: every handler-body statement of branch 0, its body one `return self.p(C)`
    let hb = d.direct(facts, i, "handler_body")?;
    for k in &hb {
        if facts.i(d.stmts[*k].f, "branch")? != Some(0) {
            return Ok(Err("try-handlers"));
        }
    }
    let [r] = hb.as_slice() else { return Ok(Err("try-handler-body")) };
    let Some(call) = return_of_self_call(facts, d, *r)? else { return Ok(Err("try-handler-body")) };
    // the handler's type a Name E, and no as name
    let Some(ts) = span_of(facts, d.stmts[i].f)? else { return Ok(Err("try-shape")) };
    let mut e_name = None;
    for e in facts.of("syn.enclosure") {
        if facts.s(e, "path")? != Some(d.path.as_str()) || facts.s(e, "ancestor_class")? != Some("ExceptHandler") || facts.s(e, "role")? != Some("type") {
            continue;
        }
        let Some(es) = span_of(facts, e)? else { continue };
        if !ts.holds(&es) {
            continue;
        }
        let n = facts.i(e, "node")?.unwrap_or(-1);
        match d.ix.of(n, "syn.reference") {
            Some(r) if facts.s(r, "form")? == Some("name") => e_name = facts.s(r, "dotted")?.map(str::to_string),
            _ => return Ok(Err("try-handler-type")),
        }
    }
    let Some(e_name) = e_name else { return Ok(Err("try-handler-type")) };
    for b in facts.of("syn.binding") {
        if facts.s(b, "construct")? == Some("except_name") && facts.s(b, "path")? == Some(d.path.as_str()) {
            if let Some(bs) = span_of(facts, b)? {
                if ts.holds(&bs) {
                    return Ok(Err("try-handler-name"));
                }
            }
        }
    }
    Ok(Ok((w_name, n_name, t_name, e_name, call)))
}

/// `passed_entry_form` of a `try` at D's own level that p3 passes (the try's entry).
pub(super) fn try_entry(facts: &Facts, d: &Disp, i: usize) -> Result<Entry, Stop> {
    let mut walk = Walk { untold: Vec::new() };
    if let Some(f) = def_conditions(facts, d, Which::Try, &mut walk)? {
        return Ok(Entry::Failed(f));
    }
    let s = &d.stmts[i];
    if facts.s(s.f, "owner_definition")? != Some(d.d_id.as_str()) || facts.s(s.f, "owner_statement")?.is_some() {
        return Ok(Entry::Failed("try-not-at-d-level"));
    }
    let (w_name, n_name, t_name, e_name, call) = match try_shape(facts, d, i)? {
        Ok(x) => x,
        Err(f) => return Ok(Entry::Failed(f)),
    };
    match constant_args(facts, call, Which::Try, &mut walk)? {
        Some(n) if n < 30 => {}
        _ => return Ok(Entry::Failed("try-return-call")),
    }
    // at least one more statement after the try at D's own level
    if facts.b(s.f, "is_last")? != Some(false) {
        return Ok(Entry::Failed("try-last"));
    }
    if let Some(f) = n_e_conditions(facts, d, &[&n_name, &e_name], Which::Try)? {
        return Ok(Entry::Failed(f));
    }
    // the try's sentence 4: neither N nor E, and neither t nor w, is named in a global or nonlocal statement of D
    for k in &d.stmts {
        if matches!(k.class.as_str(), "Global" | "Nonlocal") {
            match global_names_told(facts, k.f, &[&n_name, &e_name, &t_name, &w_name])? {
                Some(false) => return Ok(Entry::Failed("global-n-e-t-w")),
                Some(true) => {}
                None => walk.note("t-global"),
            }
        }
    }
    // t bound before the try by an assignment of D's own level
    let own = own_level(facts, d)?;
    let mut t_before = false;
    for b in facts.of("syn.binding") {
        if facts.s(b, "scope")? != facts.s(d.d, "opens")? || facts.s(b, "name")? != Some(t_name.as_str()) || facts.s(b, "construct")? != Some("assign") {
            continue;
        }
        if let Some(k) = d.stmt_of(facts.s(b, "statement")?) {
            if own.contains(&k) && d.stmts[k].class == "Assign" && d.stmts[k].index < s.index {
                t_before = true;
            }
        }
    }
    if !t_before {
        return Ok(Entry::Failed("t-not-bound-before"));
    }
    // the def's own bars (b), asked only where every other condition is met and told
    if walk.untold.is_empty() {
        match def_bars_told(facts, d)? {
            Some(true) => {}
            Some(false) => return Ok(Entry::Failed("def-bars")),
            None => walk.note("t-def-bars"),
        }
    }
    Ok(walk.end())
}

/// Whether the test of the `if` at position i is a constant: a literal fact whose own enclosure fact (distance 1)
/// names the If as its parent, role `test` (the literal's enclosure, which every literal that is no item of a
/// display carries), in place of the node after the If's by the tree's order.
fn test_constant(facts: &Facts, d: &Disp, i: usize) -> Result<bool, Stop> {
    let Some(node) = facts.at("syn.node", &d.path, d.stmts[i].node)? else { return Ok(false) };
    let id = facts.id(node)?;
    for e in facts.of("syn.enclosure") {
        if facts.s(e, "path")? == Some(d.path.as_str()) && facts.i(e, "distance")? == Some(1) && facts.s(e, "role")? == Some("test")
            && facts.s(e, "ancestor")? == Some(id.as_str())
        {
            if let Some(n) = facts.i(e, "node")? {
                if d.ix.of(n, "syn.literal").is_some() {
                    return Ok(true);
                }
            }
        }
    }
    Ok(false)
}

/// THE ONE NAMED PLACE OF A NODE WITH NO FACT OF ITS OWN (a binary operation, a formatted text): whether any fact
/// tells what stands at a node an operand fact or the place names: a fact of the group's index other than the bare
/// node fact stands at it, or an enclosure fact names it as the ancestor (its `ancestor_class` the node's class).
/// False where only the node fact stands: what it is is not told.
fn class_told(facts: &Facts, d: &Disp, n: i64) -> Result<bool, Stop> {
    let Some(fs) = d.ix.at.get(&n) else { return Ok(false) };
    if fs.iter().any(|f| f.kind != "syn.node") {
        return Ok(true);
    }
    let Some(node) = fs.iter().find(|f| f.kind == "syn.node") else { return Ok(false) };
    let id = facts.id(node)?;
    for e in facts.of("syn.enclosure") {
        if facts.s(e, "path")? == Some(d.path.as_str()) && facts.s(e, "ancestor")? == Some(id.as_str()) {
            return Ok(true);
        }
    }
    Ok(false)
}

/// The test of the if's entry: through and, or and not, a name, one attribute of the instance, or one comparison of
/// one operator whose operands are each a name, such an attribute, a constant or a tuple of constants, not both of
/// the last two kinds; `__debug__` nowhere.
fn if_test(facts: &Facts, d: &Disp, i: usize, walk: &mut Walk) -> Result<Option<&'static str>, Stop> {
    let (t, hi) = d.test_range(facts, i)?;
    if test_constant(facts, d, i)? {
        return Ok(Some("test-constant"));
    }
    for (_, fs) in d.ix.at.range(t..hi) {
        for f in fs {
            if f.kind == "syn.reference" && facts.s(f, "dotted")? == Some("__debug__") {
                return Ok(Some("test-debug"));
            }
        }
    }
    let mut ls = Vec::new();
    if !leaves(facts, d, t, &mut ls, 0)? {
        return Ok(Some("test-unread"));
    }
    // a name or one attribute of the instance; a constant (i23); a comparison of one operator
    let simple = |n: i64| -> Result<Option<&'static str>, Stop> {
        if let Some(r) = d.ix.of(n, "syn.reference") {
            let f = facts.s(r, "form")?;
            if f == Some("name") || (f == Some("attribute_chain") && facts.s(r, "root")? == Some("self") && facts.i(r, "parts")? == Some(2)) {
                if d.ix.of(n, "syn.call").is_none() {
                    return Ok(Some("name"));
                }
            }
        }
        if let Some(l) = d.ix.of(n, "syn.literal") {
            return Ok(Some(match facts.s(l, "literal_type")? {
                Some("tuple") if facts.b(l, "all_items_literal")? == Some(true) => "tuple",
                Some("str" | "bytes" | "int" | "float" | "complex" | "bool" | "none" | "ellipsis") => "constant",
                _ => "other",
            }));
        }
        Ok(None)
    };
    for l in &ls {
        match d.ix.of(*l, "pysyn.comparison") {
            Some(c) if facts.s(c, "test_form")? == Some("compare") => {
                if facts.i(c, "operators")? != Some(1) {
                    return Ok(Some("test-operators"));
                }
                let mut kinds = Vec::new();
                for side in ["left", "right"] {
                    let Some(id) = facts.s(c, side)? else { return Ok(Some("test-operand")) };
                    let Some(n) = super::header_read::node_of_id(facts, &d.path, id)? else { return Ok(Some("test-operand")) };
                    match simple(n)? {
                        Some("name") => kinds.push("name"),
                        Some("constant") => kinds.push("constant"),
                        Some("tuple") => {
                            kinds.push("tuple");
                            let lit = d.ix.of(n, "syn.literal").ok_or(Stop)?;
                            match tuple_operand_told(facts, lit, side)? {
                                Some(true) => {}
                                Some(false) => return Ok(Some("test-tuple")),
                                None => walk.note("i25"),
                            }
                        }
                        _ => return Ok(Some("test-operand")),
                    }
                }
                // not both of the last two kinds: a constant and a tuple of constants are both of them
                if kinds.iter().all(|k| *k == "constant" || *k == "tuple") {
                    return Ok(Some("test-both-constants"));
                }
            }
            _ => match simple(*l)? {
                Some("name") => {}
                Some("constant") if ls.len() > 1 => {
                    let lit = d.ix.of(*l, "syn.literal").ok_or(Stop)?;
                    match constant_bare_in_boolean(facts, lit) {
                        Some(true) => {}
                        Some(false) => return Ok(Some("test-bare-constant")),
                        None => walk.note("i23"),
                    }
                }
                // a leaf no fact tells the class of (a node fact alone, no enclosure naming it): not told
                None if !class_told(facts, d, *l)? => walk.note("i-operand-no-fact"),
                _ => return Ok(Some("test-operand")),
            },
        }
    }
    match no_conditional_in_test(facts, d, &ls)? {
        Some(true) => {}
        Some(false) => return Ok(Some("conditional-expression")),
        // not told whether the test holds a conditional expression: noted, as the branch's own test notes it
        None => walk.note("b15"),
    }
    Ok(None)
}

/// `passed_entry_form` of an `if` with no F5 fact at D's own level that p4 passes (the if's entry).
pub(super) fn if_entry(facts: &Facts, d: &Disp, i: usize) -> Result<Entry, Stop> {
    let mut walk = Walk { untold: Vec::new() };
    if let Some(f) = def_conditions(facts, d, Which::If, &mut walk)? {
        return Ok(Entry::Failed(f));
    }
    let s = &d.stmts[i];
    if facts.s(s.f, "owner_definition")? != Some(d.d_id.as_str()) || facts.s(s.f, "owner_statement")?.is_some() {
        return Ok(Entry::Failed("if-not-at-d-level"));
    }
    if !d.direct(facts, i, "orelse")?.is_empty() {
        return Ok(Entry::Failed("if-else"));
    }
    let body = d.direct(facts, i, "body")?;
    let [r] = body.as_slice() else { return Ok(Entry::Failed("if-body")) };
    let Some(call) = return_of_self_call(facts, d, *r)? else { return Ok(Entry::Failed("if-body")) };
    match constant_args(facts, call, Which::If, &mut walk)? {
        Some(n) if n < 30 => {}
        _ => return Ok(Entry::Failed("if-return-call")),
    }
    if facts.i(call, "line")? != facts.i(d.stmts[*r].f, "line")? {
        return Ok(Entry::Failed("if-call-line"));
    }
    if facts.b(s.f, "is_last")? != Some(false) {
        return Ok(Entry::Failed("if-last"));
    }
    if let Some(f) = if_test(facts, d, i, &mut walk)? {
        return Ok(Entry::Failed(f));
    }
    // the first word held to the form of the row it cites (asked only where every other condition is met and told,
    // so that it moves a word from the first to the second, or to not known, and never the other way)
    if walk.untold.is_empty() {
        match row_form_test(facts, d, i)? {
            Some(true) => {}
            Some(false) => return Ok(Entry::Failed("test-not-the-row-form")),
            None => walk.note("i-row-form"),
        }
    }
    // the def's own bars (b), asked only where every other condition is met and told
    if walk.untold.is_empty() {
        match def_bars_told(facts, d)? {
            Some(true) => {}
            Some(false) => return Ok(Entry::Failed("def-bars")),
            None => walk.note("i-def-bars"),
        }
    }
    Ok(walk.end())
}

/// Whether the facts the Python half writes for D's file may be withheld for `kind`: a gap naming that kind for D's
/// file or for the input; a gap of extent file for D's file, or of extent input, naming any kind of the half's
/// outcome list; or no outcome fact standing for D's file (the forms `no_conditional_in_test` reads, for any kind).
pub(super) fn half_withholds(facts: &Facts, d: &Disp, kind: &str) -> Result<bool, Stop> {
    for g in facts.of("syn.gap") {
        let path = facts.s(g, "path")?;
        let wkind = facts.s(g, "withholds_kind")?;
        if wkind == Some(kind) && (path.is_none() || path == Some(d.path.as_str())) {
            return Ok(true);
        }
        let wpath = facts.s(g, "withholds_path")?;
        let of_file = match facts.s(g, "extent")? {
            Some("input") => true,
            Some("file") => wpath == Some(d.path.as_str()),
            _ => false,
        };
        if of_file && wkind.is_some_and(|k| OUTCOME_WITHHELD.contains(&k)) {
            return Ok(true);
        }
    }
    Ok(!facts.of("syn.file_outcome").iter().any(|o| facts.s(o, "path").ok().flatten() == Some(d.path.as_str())))
}

/// THE ONE NAMED PLACE OF THE ROW's FORM FOR AN `if`'s TEST (the paper's (a), the first word held to the form of the
/// row it cites): the If's test is ONE comparison of one operator, `not in` or `in` (the `pysyn.comparison` fact at the
/// test's node: test_form compare, operators 1, first_operator NotIn or In), its left side an attribute of self as the
/// walk admits one (a reference of form attribute_chain, root self, parts 2, no call at its node), its right side a
/// plain local name of D (a reference of form name, context load, no call at its node, whose name a syn.binding of D's
/// own scope binds, and that no Global or Nonlocal statement of D names, by the scope declaration facts). Some(true)
/// where each part is told so; Some(false) where one is told otherwise (a test of another form: a boolean operation, a
/// not, a name or attribute alone, another operator, an operand of another form: a tuple, a constant, a binary
/// operation); None, not told: no comparison fact at the test's node where the half may have withheld that kind for
/// D's file, an operand's node not found, or a Global or Nonlocal statement of D whose names are not told.
fn row_form_test(facts: &Facts, d: &Disp, i: usize) -> Result<Option<bool>, Stop> {
    let (t, _) = d.test_range(facts, i)?;
    let Some(c) = d.ix.of(t, "pysyn.comparison") else {
        return Ok(if half_withholds(facts, d, "pysyn.comparison")? { None } else { Some(false) });
    };
    if facts.s(c, "test_form")? != Some("compare") || facts.i(c, "operators")? != Some(1)
        || !matches!(facts.s(c, "first_operator")?, Some("NotIn" | "In"))
    {
        return Ok(Some(false));
    }
    let (Some(l), Some(r)) = (facts.s(c, "left")?, facts.s(c, "right")?) else { return Ok(None) };
    let (Some(ln), Some(rn)) = (super::header_read::node_of_id(facts, &d.path, l)?, super::header_read::node_of_id(facts, &d.path, r)?) else {
        return Ok(None);
    };
    match d.ix.of(ln, "syn.reference") {
        Some(x) if facts.s(x, "form")? == Some("attribute_chain") && facts.s(x, "root")? == Some("self") && facts.i(x, "parts")? == Some(2)
            && d.ix.of(ln, "syn.call").is_none() => {}
        _ => return Ok(Some(false)),
    }
    let name = match d.ix.of(rn, "syn.reference") {
        Some(x) if facts.s(x, "form")? == Some("name") && facts.s(x, "context")? == Some("load") && d.ix.of(rn, "syn.call").is_none() => {
            facts.s(x, "dotted")?.unwrap_or("").to_string()
        }
        _ => return Ok(Some(false)),
    };
    let scope = facts.s(d.d, "opens")?;
    let mut bound = false;
    for b in facts.of("syn.binding") {
        if scope.is_some() && facts.s(b, "scope")? == scope && facts.s(b, "name")? == Some(name.as_str()) {
            bound = true;
        }
    }
    if !bound {
        return Ok(Some(false));
    }
    let mut told = true;
    for k in &d.stmts {
        if matches!(k.class.as_str(), "Global" | "Nonlocal") {
            match global_names_told(facts, k.f, &[name.as_str()])? {
                Some(false) => return Ok(Some(false)),
                Some(true) => {}
                None => told = false,
            }
        }
    }
    Ok(if told { Some(true) } else { None })
}

/// An `if` of the order entry's fourth shape: no else; the test an and of exactly two comparisons of one operator
/// ==, of t against a str constant and of self.b against a str constant; its body calls of self's attributes with
/// constant arguments, then a bare return.
fn fourth_shape(facts: &Facts, d: &Disp, i: usize, t: &str, b: &str, walk: &mut Walk) -> Result<bool, Stop> {
    if d.stmts[i].class != "If" || !d.direct(facts, i, "orelse")?.is_empty() {
        return Ok(false);
    }
    let (tn, _) = d.test_range(facts, i)?;
    let Some(c) = d.ix.of(tn, "pysyn.comparison") else { return Ok(false) };
    if facts.s(c, "test_form")? != Some("bool_and") {
        return Ok(false);
    }
    let Some(ops) = d.ix.bool_operands(facts, tn)? else { return Ok(false) };
    let [a, bb] = ops.as_slice() else { return Ok(false) };
    for (n, want) in [(*a, (t, false)), (*bb, (b, true))] {
        let Some(k) = d.ix.of(n, "pysyn.comparison") else { return Ok(false) };
        if facts.s(k, "test_form")? != Some("compare") || facts.i(k, "operators")? != Some(1) || facts.s(k, "first_operator")? != Some("Eq") {
            return Ok(false);
        }
        let (Some(l), Some(r)) = (facts.s(k, "left")?, facts.s(k, "right")?) else { return Ok(false) };
        let (Some(ln), Some(rn)) = (super::header_read::node_of_id(facts, &d.path, l)?, super::header_read::node_of_id(facts, &d.path, r)?) else {
            return Ok(false);
        };
        let Some(lr) = d.ix.of(ln, "syn.reference") else { return Ok(false) };
        let ok_left = if want.1 {
            facts.s(lr, "form")? == Some("attribute_chain") && facts.s(lr, "dotted")? == Some(format!("self.{}", want.0).as_str())
        } else {
            facts.s(lr, "form")? == Some("name") && facts.s(lr, "dotted")? == Some(want.0)
        };
        let str_right = d.ix.of(rn, "syn.literal").is_some_and(|x| facts.s(x, "literal_type").ok().flatten() == Some("str"));
        if !ok_left || !str_right {
            return Ok(false);
        }
    }
    let body = d.direct(facts, i, "body")?;
    let Some((last, rest)) = body.split_last() else { return Ok(false) };
    if rest.is_empty() || !bare_return(facts, d, *last)? {
        return Ok(false);
    }
    for k in rest {
        if d.stmts[*k].class != "Expr" {
            return Ok(false);
        }
        let Some(c) = value_call(facts, d, *k)? else { return Ok(false) };
        if !self_attr_call(facts, c, true)? || constant_args(facts, c, Which::Own, walk)?.is_none() {
            return Ok(false);
        }
    }
    Ok(true)
}

/// THE ONE NAMED PLACE OF THE ORDER's LINES (o13): that each statement of the shape and each part of it is written on
/// lines of its own as set out. Told by each statement's own fact, `first_on_line` of `syn.statement` (true where
/// the statement's first token begins a logical line), over every statement of D's scope, which is every statement
/// of the shape at every depth (the conditions before this one leave D no nested def, lambda or class): a statement
/// that begins a logical line stands on no line of its holder's header and of no statement before it, so its own
/// lines are its own. A clause header of the try (its handler, `except E:`) begins a logical line by the language's
/// own form; the handler is tied to its lines by the handler type's own fact (`syn.enclosure` of `ExceptHandler`,
/// role `type`, inside the try's span, as the try's shape reads it), which stands after the last line of the try's
/// body and before the first line of the handler's body. Some(true): every statement told first on its line, and
/// the handler's type between the two. Some(false): a statement told not first on its line, or the handler's type
/// on a line of the try's body or of the handler's body. None, not told: a statement of D's scope whose fact is not
/// known or whose `first_on_line` is null, or the handler's type or a body's statements not placed.
fn order_lines_told(facts: &Facts, d: &Disp, try_at: usize) -> Result<Option<bool>, Stop> {
    let mut untold = false;
    for s in &d.stmts {
        if s.f.status != crate::trunk::step::Status::Known {
            untold = true;
            continue;
        }
        match facts.b(s.f, "first_on_line")? {
            Some(true) => {}
            Some(false) => return Ok(Some(false)),
            None => untold = true,
        }
    }
    // the handler's own lines: its type after the try's body, the handler's body after its type
    let (body, hb) = (d.direct(facts, try_at, "body")?, d.direct(facts, try_at, "handler_body")?);
    let (Some(last), Some(first)) = (body.last(), hb.first()) else { return Ok(None) };
    let (Some(bs), Some(hs), Some(ts)) =
        (span_of(facts, d.stmts[*last].f)?, span_of(facts, d.stmts[*first].f)?, span_of(facts, d.stmts[try_at].f)?)
    else {
        return Ok(None);
    };
    let mut placed = None;
    for e in facts.of("syn.enclosure") {
        if facts.s(e, "path")? != Some(d.path.as_str()) || facts.s(e, "ancestor_class")? != Some("ExceptHandler") || facts.s(e, "role")? != Some("type") {
            continue;
        }
        let Some(es) = span_of(facts, e)? else { return Ok(None) };
        if !ts.holds(&es) {
            continue;
        }
        placed = Some(es.0 > bs.2 && es.2 < hs.0);
    }
    Ok(match placed {
        None => None,
        Some(false) => Some(false),
        Some(true) if untold => None,
        Some(true) => Some(true),
    })
}

/// `own_level_entry_form` of a guard call whose statement is at position `g` (the order's entry), `reach` known.
pub(super) fn own_entry(facts: &Facts, d: &Disp, g: usize, guard: &Made) -> Result<Entry, Stop> {
    let mut walk = Walk { untold: Vec::new() };
    if let Some(f) = def_conditions(facts, d, Which::Own, &mut walk)? {
        return Ok(Entry::Failed(f));
    }
    let own = own_level(facts, d)?;
    if own.len() < 5 {
        return Ok(Entry::Failed("order-shape"));
    }
    // first: `t = self.a`
    let s0 = own[0];
    if d.stmts[s0].class != "Assign" {
        return Ok(Entry::Failed("order-first"));
    }
    let Some(tr) = d.ix.of(d.stmts[s0].node + 1, "syn.reference") else { return Ok(Entry::Failed("order-first")) };
    if facts.s(tr, "form")? != Some("name") || facts.s(tr, "context")? != Some("store") {
        return Ok(Entry::Failed("order-first"));
    }
    let t = facts.s(tr, "dotted")?.unwrap_or("").to_string();
    let ss0 = span_of(facts, d.stmts[s0].f)?.ok_or(Stop)?;
    let mut value_ok = false;
    let mut nrefs = 0;
    for (rn, fs) in d.ix.at.range(d.stmts[s0].node + 2..) {
        let Some(r) = fs.iter().find(|f| f.kind == "syn.reference") else { continue };
        let Some(rs) = span_of(facts, r)? else { continue };
        if !ss0.holds(&rs) {
            break;
        }
        nrefs += 1;
        // the attribute read is `path`, by the reference's own last part: with any other attribute of self the word is
        // the second one. The reference stands AT the Assign's value node (the node after the one Name target and its
        // context node), as value_call holds a call to the node after the statement's: an operator over the
        // attribute (a unary, a boolean, a sum, a comparison) carries no reference of its own and is not the value
        value_ok = *rn == d.stmts[s0].node + 3 && (rs.2, rs.3) == (ss0.2, ss0.3) && facts.s(r, "form")? == Some("attribute_chain") && facts.s(r, "root")? == Some("self")
            && facts.i(r, "parts")? == Some(2) && facts.s(r, "context")? == Some("load") && facts.s(r, "last")? == Some("path");
    }
    if nrefs != 1 || !value_ok {
        return Ok(Entry::Failed("order-first"));
    }
    // second: the try
    let (w, n, t2, e, call) = match try_shape(facts, d, own[1])? {
        Ok(x) => x,
        Err(_) => return Ok(Entry::Failed("order-second")),
    };
    if t2 != t || constant_args(facts, call, Which::Own, &mut walk)?.is_none() {
        return Ok(Entry::Failed("order-second"));
    }
    // third: `if self.b not in w:` and one return of a call
    let s2 = own[2];
    if d.stmts[s2].class != "If" || !d.direct(facts, s2, "orelse")?.is_empty() {
        return Ok(Entry::Failed("order-third"));
    }
    let (tn, _) = d.test_range(facts, s2)?;
    let Some(c) = d.ix.of(tn, "pysyn.comparison") else { return Ok(Entry::Failed("order-third")) };
    if facts.s(c, "test_form")? != Some("compare") || facts.i(c, "operators")? != Some(1) || facts.s(c, "first_operator")? != Some("NotIn") {
        return Ok(Entry::Failed("order-third"));
    }
    let (Some(l), Some(r)) = (facts.s(c, "left")?, facts.s(c, "right")?) else { return Ok(Entry::Failed("order-third")) };
    let (Some(ln), Some(rn)) = (super::header_read::node_of_id(facts, &d.path, l)?, super::header_read::node_of_id(facts, &d.path, r)?) else {
        return Ok(Entry::Failed("order-third"))
    };
    let b = match d.ix.of(ln, "syn.reference") {
        Some(x) if facts.s(x, "form")? == Some("attribute_chain") && facts.s(x, "root")? == Some("self") && facts.i(x, "parts")? == Some(2) => {
            facts.s(x, "last")?.unwrap_or("").to_string()
        }
        _ => return Ok(Entry::Failed("order-third")),
    };
    match d.ix.of(rn, "syn.reference") {
        Some(x) if facts.s(x, "form")? == Some("name") && facts.s(x, "dotted")? == Some(w.as_str()) => {}
        _ => return Ok(Entry::Failed("order-third")),
    }
    let body2 = d.direct(facts, s2, "body")?;
    let [r2] = body2.as_slice() else { return Ok(Entry::Failed("order-third")) };
    let Some(c2) = return_of_self_call(facts, d, *r2)? else { return Ok(Entry::Failed("order-third")) };
    if constant_args(facts, c2, Which::Own, &mut walk)?.is_none() {
        return Ok(Entry::Failed("order-third"));
    }
    // fourth: the and of two comparisons
    if !fourth_shape(facts, d, own[3], &t, &b, &mut walk)? {
        return Ok(Entry::Failed("order-fourth"));
    }
    // fifth: `self.g()`, the statement holding the guard call
    let s4 = own[4];
    if s4 != g || d.stmts[s4].class != "Expr" {
        return Ok(Entry::Failed("order-fifth"));
    }
    match value_call(facts, d, s4)? {
        // no arguments: none positional, no keyword, and no starred or double-starred argument (the call fact counts
        // a starred argument in neither count, so its two flags are read here, as constant_args reads them)
        Some(c) if std::ptr::eq(c, guard) && self_attr_call(facts, c, false)? && facts.i(c, "positional")? == Some(0) && facts.i(c, "keywords")? == Some(0)
            && facts.b(c, "has_star")? == Some(false) && facts.b(c, "has_double_star")? == Some(false) => {}
        _ => return Ok(Entry::Failed("order-fifth")),
    }
    // after it: ifs of the fourth's shape, or expression statements of calls of self's attributes
    for k in &own[5..] {
        let ok = if d.stmts[*k].class == "Expr" {
            match value_call(facts, d, *k)? {
                Some(c) => self_attr_call(facts, c, false)? && constant_args(facts, c, Which::Own, &mut walk)?.is_some(),
                None => false,
            }
        } else {
            fourth_shape(facts, d, *k, &t, &b, &mut walk)?
        };
        if !ok {
            return Ok(Entry::Failed("order-after"));
        }
    }
    // no docstring: the first statement is the assignment (told above)
    if let Some(f) = n_e_conditions(facts, d, &[&n, &e], Which::Own)? {
        return Ok(Entry::Failed(f));
    }
    match order_lines_told(facts, d, own[1])? {
        Some(true) => {}
        Some(false) => return Ok(Entry::Failed("order-lines")),
        None => walk.note("o13"),
    }
    Ok(walk.end())
}
