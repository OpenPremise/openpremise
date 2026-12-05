//! The maker of the import link (`pysyn.import_link`): a fact of a name at a scope, saying what the name's binding
//! there is and, where its one binding is an import, where it leads: the import's target as the import target maker
//! wrote it. A link names a next link only for a from-import whose target is known, is a module of the input and is
//! written with a word other than `attribute_or_submodule`; that maker writes that word on every from-import's
//! target, and the target of any other form is no from-import's, so no link names a next. No chain of more than one
//! link is made: a from-import's link ends at its import's target, the module and the name it names, and the
//! imported name's own binding in that module is not read through it. SELECTING: a link is written where a binding
//! site or another link reads it, and for no other name. With it go its own gaps of extent fact (the store from
//! outside, the module's own lookup hook, the computed export list; the import cycle's, for a chain of next links
//! that comes back, which with no next is never written) and the over-bound gap for its two texts. Under a gap of
//! the input's extent of the outcome maker's rows it writes no link and one gap for the kind (`input_derived`). It reads only
//! the facts the steps before it made; it reads no tree, no file and no clock, holds no state, gives no fact an id
//! and no gap an index.
//!
//! A LINK IS NEVER KNOWN WHERE ITS IMPORT's TARGET WAS NOT READ. The word for outside the input is written only where
//! a known import target says the import is outside the input. Where the name's one binding is an import and no
//! known target stands for it (none, or one not known, as where the module's text is over the bound on a text) and
//! the lookup meets no gap, the link is not known under one gap of its own extent with no field, its construct and
//! its reason those of the first gap that names the target or the import, whatever field that gap names; with no
//! such gap it is not known as a fact whose ground is missing. Such a link carries no gap that names a field.
//!
//! A LINK IS NEVER KNOWN WHERE ITS IMPORT's OWN FACT WAS NOT READ. The import of the name's one binding is found by
//! the identity the two share (its path and its node) whether that import's fact is known or not, not by an operand
//! that a fact not known holds null. Where that import's fact is not known, the link is not known: under the gap
//! that names the import's fact where one stands, as one gap of the link's extent with no field; with no such gap,
//! as a fact whose ground is missing. Its import is then read no further, and no next link is read through it.
//!
//! A made fact here is the shared type's (trunk/step.rs, `Made`): its kind, its status (known, or not known with its
//! reason, the reason of the gap written for it) and its operands' values in its kind's declared order, a gap's
//! `index` left out; on a fact that is not known every operand of sort value is null. A reference operand holds the
//! id of the fact it names, in the paper's id form, made from that fact's kind and identity operands (`id_of`); a gap
//! has no id a maker can form, since the driver gives it its index, so a reference to a gap is written null with its
//! kind. Every figure of a bound is the handed caps', named by its id.
//! The order of the facts returned follows the order of the handed references that read them, then the links those
//! links read, in the order they were first read.

use super::fact_index::Index;
use std::borrow::Cow;
use std::collections::{HashMap, HashSet};
use super::outcome;
use crate::eval::kinds::{KindDecl, KindList, Sort};
use crate::eval::types::Reason;
use crate::json::Value;
use crate::trunk::step::{self, Caps, Handed, Made, Returned, Status};

/// The link kind.
pub(super) const LINK: &str = "pysyn.import_link";

/// The kinds the two makers read, each by its id.
pub(super) const SCOPE: &str = "syn.scope";
pub(super) const DECLARATION: &str = "pysyn.scope_declaration";
pub(super) const BINDING: &str = "syn.binding";
pub(super) const COUNT: &str = "syn.binding_count";
pub(super) const REFERENCE: &str = "syn.reference";
const IMPORT: &str = "syn.import";
const TARGET: &str = "syn.import_target";
pub(super) const DYNAMIC: &str = "syn.dynamic_site";

/// The constructs of the rows these makers write, each spelled as the gap rows' data names it, under the prefix of
/// the file that declares it.
const ROW_8: &str = "pysyn.attribute_write_dynamic";
const ROW_9: &str = "pysyn.module_getattr";
const ROW_10: &str = "pysyn.dunder_all_computed";
const ROW_23: &str = "pysyn.import_cycle";
pub(super) const ROW_21: &str = "pysyn.value_over_bound";

/// The cap of a text, by its id.
pub(super) const TEXT_CAP: &str = "value.string_bytes";

/// The two reason words these rows carry.
const UNSUPPORTED: &str = "unsupported";
pub(super) const BOUND_EXHAUSTED: &str = "bound_exhausted";

/// The binding constructs that bind a name by an import.
const IMPORT_CONSTRUCTS: [&str; 3] = ["import", "import_from", "import_dotted_head"];

/// The dynamic sites' forms by the row each grounds: row 9 and row 10 on a module's own sites, and the residue,
/// walked, for row 8.
const ROW_9_FORMS: [&str; 1] = ["module_getattr_binding"];
const ROW_10_FORMS: [&str; 2] = ["dunder_all_binding", "dunder_all_use"];
const RESIDUE_FORMS: [&str; 5] = ["setattr_call", "delattr_call", "dict_use", "builtin_name_load", "attr_method_use"];

/// The kinds a gap met by the link's maker may withhold.
const LINK_READS: [&str; 6] = [BINDING, COUNT, IMPORT, TARGET, DYNAMIC, LINK];

/// The scope kinds that look in a class block first: a read whose every scope, from its own up to that block, is
/// one of these kinds.
const CLASS_FIRST: [&str; 5] =
    ["annotation", "type_parameters", "type_alias", "type_parameter_bound", "type_parameter_default"];

/// The place group's operands, in the order the place kinds declare them; a kind of a site names its path
/// `site_path`.
pub(super) const PLACE: [&str; 6] = ["path", "node", "line", "col", "end_line", "end_col"];

/// The closed list of stops: each a fault of ours that cannot be.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Stop {
    /// A kind of the vocabulary list that the maker's own code does not know.
    UnknownKind,
    /// An operand its kind does not declare.
    UndeclaredOperand,
    /// A count that does not fit its type.
    CountOverflow,
    /// Values the one id function does not hold to the kind's identity operands, or a key with no id to give.
    IdNotHeld,
    /// A fact to be made for which the maker has neither what it reads nor a gap that withholds it.
    NothingRead,
}

/// Every stop of the closed list ends the entry on the step's one fixed line (trunk/step.rs, `Stop`).
pub(super) fn stop(_: Stop) -> step::Stop {
    step::Stop
}

/// One handed fact, read: its id (none for a gap), its kind, whether it is known, and its operands by name.
pub(super) struct Read<'a> {
    pub at: Option<Cow<'a, str>>,
    pub kind: &'a str,
    pub known: bool,
    pub(super) values: ReadValues<'a>,
}

pub(super) enum ReadValues<'a> {
    Placed(&'a [&'a str], &'a [Value]),
    Named(Vec<(&'a str, &'a Value)>),
}

impl<'a> Read<'a> {
    pub(super) fn val(&self, name: &str) -> Option<&'a Value> {
        match &self.values {
            ReadValues::Placed(names, values) => names.iter().position(|n| *n == name).and_then(|i| values.get(i)),
            ReadValues::Named(values) => values.iter().find(|(n, _)| *n == name).map(|(_, v)| *v),
        }
    }
    pub(super) fn text(&self, name: &str) -> Option<&'a str> {
        match self.val(name) {
            Some(Value::Str(s)) => Some(s.as_str()),
            _ => None,
        }
    }
    pub(super) fn at_ref(&self, name: &str) -> Option<&'a str> {
        self.text(name)
    }
    /// The fact's id, where it has one.
    pub(super) fn id(&self) -> Option<&str> {
        self.at.as_deref()
    }
    pub(super) fn owned_id(&self) -> Option<String> {
        self.id().map(str::to_owned)
    }

    /// A number operand: none where the fact holds no number there; a number that does not parse is the step's
    /// stop (the maker has not what it reads, and no gap withholds it), never no number.
    pub(super) fn int(&self, name: &str) -> Result<Option<u64>, Stop> {
        match self.val(name) {
            Some(Value::Int(s)) => s.parse::<u64>().map(Some).map_err(|_| Stop::NothingRead),
            _ => Ok(None),
        }
    }
    /// The fact's place: its place group, the path of a site's kind taken from `site_path`.
    pub(super) fn place(&self) -> Vec<(&'static str, Value)> {
        let mut out = Vec::new();
        for n in PLACE {
            let v = if n == "path" { self.val("path").or(self.val("site_path")) } else { self.val(n) };
            out.push((n, v.cloned().unwrap_or(Value::Null)));
        }
        out
    }
}

/// Read driver-provided identities and operand names without rebuilding them for this maker.
pub(super) fn read_handed<'a>(given: &Handed<'a>) -> Result<Vec<Read<'a>>, Stop> {
    if given.prepared.len() != given.made.len() {
        return read_all(given.kinds, given.made);
    }
    given.made.iter().zip(given.prepared).map(|(f, metadata)| {
        let id = metadata.id(f).map_err(|_| Stop::IdNotHeld)?;
        Ok(Read {
            at: id.map(Cow::Borrowed),
            kind: f.kind.as_str(),
            known: f.status == Status::Known,
            values: ReadValues::Placed(&metadata.kind.names, &f.values),
        })
    }).collect()
}

/// The handed facts, read in their order, each its operands named by its kind's declaration (a gap's `index` apart)
/// and its id formed by `id_of`.
fn read_all<'a>(kinds: &'a KindList, facts: &'a [Made]) -> Result<Vec<Read<'a>>, Stop> {
    let mut out = Vec::with_capacity(facts.len());
    for f in facts {
        let kind = f.kind.as_str();
        let known = f.status == Status::Known;
        let mut values: Vec<(&str, &Value)> = Vec::new();
        let mut at = None;
        if let Some(decl) = kinds.files.iter().flat_map(|x| x.kinds.iter()).find(|k| k.id == f.kind) {
            for (o, v) in returned_operands(decl).zip(&f.values) {
                values.push((o.name.as_str(), v));
            }
            at = id_of(kinds, decl, &values)?;
        }
        out.push(Read { at: at.map(Cow::Owned), kind, known, values: ReadValues::Named(values) });
    }
    Ok(out)
}

/// Whether a kind is the gap kind, by data: it carries a construct operand.
fn is_gap(decl: &KindDecl) -> bool {
    decl.operands.iter().any(|o| o.construct_kind_operand.is_some())
}

/// A kind's operands as a made fact returns them: every one, but the gap kind's `index`.
fn returned_operands(decl: &KindDecl) -> impl Iterator<Item = &crate::eval::kinds::Operand> {
    let gap = is_gap(decl);
    decl.operands.iter().filter(move |o| !(gap && o.name == INDEX))
}

/// The gap kind's operand the driver numbers.
const INDEX: &str = "index";

/// A fact's id, the one the driver gives it: its kind's id and the sha256 of its identity operands' values in
/// declared order, an operand not given as null, by the one id function, whose stop is this step's. A gap has none
/// here: its index is the driver's.
pub(super) fn id_of(kinds: &KindList, decl: &KindDecl, values: &[(&str, &Value)]) -> Result<Option<String>, Stop> {
    if is_gap(decl) {
        return Ok(None);
    }
    let identity: Vec<Value> = decl
        .operands
        .iter()
        .filter(|o| o.sort == Sort::Identity)
        .map(|o| values.iter().find(|(n, _)| *n == o.name).map_or(Value::Null, |(_, v)| (*v).clone()))
        .collect();
    step::fact_id(kinds, &decl.id, &identity).map(Some).map_err(|_| Stop::IdNotHeld)
}

/// The id of a fact this step makes, by its kind and its given operands.
pub(super) fn own_id(kinds: &KindList, decl: &KindDecl, given: &[(&str, Value)]) -> Result<Option<String>, Stop> {
    let values: Vec<(&str, &Value)> = given.iter().map(|(n, v)| (*n, v)).collect();
    id_of(kinds, decl, &values)
}

/// The one kind of the list that carries a construct operand: the gap kind, by data.
pub(super) fn gap_kind(kinds: &KindList) -> Result<&KindDecl, Stop> {
    let mut found = kinds.files.iter().flat_map(|f| f.kinds.iter()).filter(|k| {
        k.operands.iter().any(|o| o.construct_kind_operand.is_some() && o.construct_extent_operand.is_some())
    });
    match (found.next(), found.next()) {
        (Some(one), None) => Ok(one),
        _ => Err(Stop::UnknownKind),
    }
}

/// A kind of the list by its id.
pub(super) fn kind<'a>(kinds: &'a KindList, id: &str) -> Result<&'a KindDecl, Stop> {
    kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == id).ok_or(Stop::UnknownKind)
}

/// A made fact: its kind, its status and its operands' values in the kind's declared order (a gap's `index` left
/// out), an operand not given null, and on a fact that is not known every operand of sort value null. A given operand
/// the kind does not declare is a stop.
pub(super) fn made(decl: &KindDecl, status: Status, given: Vec<(&str, Value)>) -> Result<Made, Stop> {
    let known = status == Status::Known;
    for (n, _) in &given {
        if !decl.operands.iter().any(|o| o.name == *n) {
            return Err(Stop::UndeclaredOperand);
        }
    }
    let mut values = Vec::new();
    for o in returned_operands(decl) {
        let v = if known || o.sort == Sort::Identity {
            given.iter().find(|(n, _)| *n == o.name).map(|(_, v)| v.clone()).unwrap_or(Value::Null)
        } else {
            Value::Null
        };
        values.push(v);
    }
    Ok(Made { kind: decl.id.clone(), status, values })
}

/// The status of a fact written not known with a gap: its reason the gap's. A reason that is no word of the list is
/// an operand its kind does not declare.
pub(super) fn not_known(g: &Gap) -> Result<Status, Stop> {
    Reason::parse(&g.reason).map(Status::Uncertain).ok_or(Stop::UndeclaredOperand)
}

/// The gap kind's operands that hold its construct, its withheld kind, its extent and its ground, by data.
pub(super) struct GapKeys<'a> {
    pub construct: &'a str,
    pub kind: &'a str,
    pub extent: &'a str,
    pub ground: &'a str,
}

pub(super) fn gap_keys(gap: &KindDecl) -> Result<GapKeys<'_>, Stop> {
    for o in &gap.operands {
        if let (Some(k), Some(e), Some(g)) =
            (&o.construct_kind_operand, &o.construct_extent_operand, &o.construct_ground_operand)
        {
            return Ok(GapKeys { construct: o.name.as_str(), kind: k.as_str(), extent: e.as_str(), ground: g.as_str() });
        }
    }
    Err(Stop::UnknownKind)
}

/// What one gap these makers write says, beside its keys: of extent fact, but for the one gap of the input's extent
/// that `input_derived` writes from it.
#[derive(Clone)]
pub(super) struct Gap {
    pub construct: String,
    pub withheld: &'static str,
    pub place: Vec<(&'static str, Value)>,
    pub fact: Option<String>,
    pub field: Option<&'static str>,
    pub cap: Option<String>,
    pub met_by: Option<(String, Option<String>)>,
    pub reason: String,
}

/// One gap of extent fact, withholding the fact at `fact`.
pub(super) fn gap_fact(gap: &KindDecl, keys: &GapKeys<'_>, g: &Gap) -> Result<Made, Stop> {
    let mut given: Vec<(&str, Value)> = g.place.clone();
    given.push((keys.construct, Value::Str(g.construct.clone())));
    given.push((keys.kind, Value::Str(g.withheld.to_string())));
    given.push((keys.extent, Value::Str("fact".to_string())));
    given.push(("withholds_fact", g.fact.clone().map_or(Value::Null, Value::Str)));
    if let Some(f) = g.field {
        given.push(("withholds_field", Value::Str(f.to_string())));
    }
    if let Some(c) = &g.cap {
        given.push(("cap", Value::Str(c.clone())));
    }
    // a ground with no id a maker can form (a gap) is written null with its kind
    if let Some((k, Some(at))) = &g.met_by {
        given.push(("met_by_kind", Value::Str(k.clone())));
        given.push((keys.ground, Value::Str(at.clone())));
    }
    given.push(("gap_reason", Value::Str(g.reason.clone())));
    given.push(("language", Value::Str("python".to_string())));
    made(gap, Status::Known, given)
}

/// A derived gap: one fact withheld, its construct and its reason the met gap's, its ground the met gap's own where
/// that is a file's outcome fact (`ground_of`), else the met gap.
pub(super) fn derived(
    gap_id: &str,
    keys: &GapKeys<'_>,
    met: &Read<'_>,
    withheld: &'static str,
    place: Vec<(&'static str, Value)>,
    fact: Option<String>,
    field: Option<&'static str>,
) -> Gap {
    Gap {
        construct: met.text(keys.construct).unwrap_or_default().to_string(),
        withheld,
        place,
        fact,
        field,
        cap: met.text("cap").map(str::to_string),
        met_by: Some(ground_of(gap_id, keys, met)),
        reason: met.text("gap_reason").unwrap_or_default().to_string(),
    }
}

/// The ground a gap derived from the met gap names: where the met gap's own ground is a file's outcome fact (a gap
/// of a file not read, not decoded or refused, or one derived from such a gap), that same fact, its id copied as the
/// met gap holds it, so that a reading resting on the derived gap can say whose the cause is; else the met gap.
pub(super) fn ground_of(gap_id: &str, keys: &GapKeys<'_>, met: &Read<'_>) -> (String, Option<String>) {
    match (met.text("met_by_kind"), met.at_ref(keys.ground)) {
        (Some(OUTCOME), Some(at)) => (OUTCOME.to_string(), Some(at.to_string())),
        _ => (gap_id.to_string(), met.owned_id()),
    }
}

/// THE RULE FOR A GAP OF THE INPUT'S EXTENT, for a maker of a kind derived from a kind of the outcome maker's list:
/// where that maker's gap of a row of the input's extent stands among the handed facts (outcome.rs, `input_gap`),
/// the one gap the maker writes for its kind, and it writes nothing else: of the input's extent, under the met gap's
/// construct, its reason the met gap's, its ground the met gap's outcome fact (`ground_of`), its kind and its id
/// copied as the met gap holds them, and no ground where the met gap's is no file's outcome fact (the walk's row's
/// is the walk's fact, which `ground_of` does not pass on, or none where the walk is not told). None where no such
/// gap stands. The import target's, the link's, the binding site's, the count's and the definition edge's makers
/// each call it first.
pub(super) fn input_derived(kinds: &KindList, handed: &[Made], withheld: &'static str) -> Result<Option<Made>, Stop> {
    let Some(m) = outcome::input_gap(kinds, handed) else { return Ok(None) };
    let gap = gap_kind(kinds)?;
    let keys = gap_keys(gap)?;
    let read = read_all(kinds, std::slice::from_ref(m))?;
    let met = read.first().ok_or(Stop::NothingRead)?;
    let g = derived(&gap.id, &keys, met, withheld, Vec::new(), None, None);
    let mut given: Vec<(&str, Value)> = vec![
        (keys.construct, Value::Str(g.construct.clone())),
        (keys.kind, Value::Str(g.withheld.to_string())),
        (keys.extent, Value::Str("input".to_string())),
    ];
    if let Some(c) = &g.cap {
        given.push(("cap", Value::Str(c.clone())));
    }
    if let Some((k, Some(at))) = &g.met_by {
        given.push(("met_by_kind", Value::Str(k.clone())));
        given.push((keys.ground, Value::Str(at.clone())));
    }
    given.push(("gap_reason", Value::Str(g.reason.clone())));
    given.push(("language", Value::Str("python".to_string())));
    made(gap, Status::Known, given).map(Some)
}

/// The kind of a file's outcome fact, which a file's own gaps name as their ground.
pub(super) const OUTCOME: &str = "syn.file_outcome";

/// Whether a gap's ground is a file's outcome fact.
fn names_outcome(g: &Gap) -> bool {
    matches!(&g.met_by, Some((k, Some(_))) if k == OUTCOME)
}

/// Whether a text passes the bound on a text; a cap not handed is a bound not known, and the text is held to pass.
pub(super) fn over(caps: &Caps, s: &str) -> bool {
    match caps.get(TEXT_CAP) {
        Some(b) => u64::try_from(s.len()).map_or(true, |n| n > *b),
        None => true,
    }
}

/// Where a read stands, for the gaps that may cover it: its scope, its file, its name and the facts it read.
pub(super) struct Reading<'a> {
    pub scope: Option<&'a str>,
    pub path: Option<&'a str>,
    pub name: Option<&'a str>,
    pub facts: Vec<&'a str>,
}

/// The first gap among the handed facts that withholds what a read needs, of a kind it reads, where one does.
pub(super) fn met<'a>(
    all: &'a [Read<'a>],
    gap_id: &str,
    keys: &GapKeys<'_>,
    kinds: &[&str],
    r: &Reading<'_>,
) -> Option<&'a Read<'a>> {
    all.iter().find(|g| {
        if g.kind != gap_id || !kinds.contains(&g.text(keys.kind).unwrap_or_default()) {
            return false;
        }
        let path = r.path.is_some() && g.text("withholds_path") == r.path;
        let name = g.text("withholds_name").is_none_or(|n| Some(n) == r.name);
        match g.text(keys.extent).unwrap_or_default() {
            "input" | "global" => true,
            "file" | "module" | "surface" => path,
            "surface_name" => path && name,
            "scope" => r.scope.is_some() && g.at_ref("withholds_scope") == r.scope,
            "name_in_scope" => r.scope.is_some() && g.at_ref("withholds_scope") == r.scope && name,
            // a gap of one field leaves its fact known: it is read where that field is copied
            "fact" => {
                g.text("withholds_field").is_none() && g.at_ref("withholds_fact").is_some_and(|f| r.facts.contains(&f))
            }
            _ => false,
        }
    })
}

/// The gap that withholds one fact whole, where the handed facts hold one.
pub(super) fn gap_of<'a>(
    all: &'a [Read<'a>],
    gap_id: &str,
    keys: &GapKeys<'_>,
    fact: Option<&str>,
) -> Option<&'a Read<'a>> {
    let fact = fact?;
    all.iter().find(|g| {
        g.kind == gap_id
            && g.text(keys.extent) == Some("fact")
            && g.at_ref("withholds_fact") == Some(fact)
            && g.text("withholds_field").is_none()
    })
}

/// The gap that withholds one field of a known fact, where the handed facts hold one.
pub(super) fn field_gap<'a>(
    all: &'a [Read<'a>],
    gap_id: &str,
    fact: Option<&str>,
    field: &str,
) -> Option<&'a Read<'a>> {
    let fact = fact?;
    all.iter().find(|g| {
        g.kind == gap_id && g.at_ref("withholds_fact") == Some(fact) && g.text("withholds_field") == Some(field)
    })
}

/// A fact of a kind read that is not known and may be an entry at a scope for a name: its scope that scope or not
/// known, and its name the name or not known. A fact not known writes its operands of sort value null and keeps its
/// identity operands, so where it has a `path` of its own, the file it is of, that is the scope's file.
pub(super) fn unknown_entry<'a>(
    all: &'a [Read<'a>],
    kinds: &[&str],
    scope: Option<&str>,
    path: Option<&str>,
    name: &str,
) -> Option<&'a Read<'a>> {
    all.iter().find(|f| {
        !f.known
            && kinds.contains(&f.kind)
            && f.at_ref("scope").is_none_or(|s| Some(s) == scope)
            && f.text("path").is_none_or(|p| Some(p) == path)
            && f.text("name").is_none_or(|n| n == name)
    })
}

/// The scope fact of an id among the handed facts.
pub(super) fn scope_at<'a>(all: &'a [Read<'a>], at: &str) -> Option<&'a Read<'a>> {
    all.iter().find(|f| f.id() == Some(at)).filter(|f| f.kind == SCOPE && f.known)
}

/// The count of the bindings of a name at a scope, where one is written.
pub(super) fn count_at<'a>(all: &'a [Read<'a>], scope: Option<&str>, name: &str) -> Option<&'a Read<'a>> {
    let scope = scope?;
    all.iter().find(|c| c.kind == COUNT && c.at_ref("scope") == Some(scope) && c.text("name") == Some(name))
}

/// The lookup up the scope chain: the scopes passed, both ends included, the class blocks skipped among them, and
/// the scope found, where a scope of the chain binds the name.
pub(super) struct Walk<'a> {
    pub chain: Vec<&'a Read<'a>>,
    pub found: Option<&'a Read<'a>>,
}

pub(super) fn walk<'a>(ix: &Index<'a>, start: &'a Read<'a>, name: &str) -> Result<Walk<'a>, Stop> {
    let mut chain: Vec<&Read<'_>> = Vec::new();
    let mut at = Some(start);
    let mut prev: Option<&Read<'_>> = None;
    let mut jumped = false;
    while let Some(sc) = at {
        // a chain that does not end: no scope is passed twice
        if chain.iter().any(|c| c.at == sc.at) {
            break;
        }
        chain.push(sc);
        let parent = sc.at_ref("parent").and_then(|p| ix.scope_at(p));
        // a class block is looked in only where every scope passed before it, the read's own among them, is one of
        // the kinds the language opens there; a read that starts in a body beneath them passes the class
        let class_first = prev.is_some_and(|p| p.at_ref("parent") == sc.id())
            && chain.split_last().is_some_and(|(_, before)| {
                before.iter().all(|c| CLASS_FIRST.contains(&c.text("scope_kind").unwrap_or_default()))
            });
        if prev.is_some() && sc.text("scope_kind") == Some("class") && !class_first {
            prev = Some(sc);
            at = parent;
            continue;
        }
        // the first known declaration of the scope and the name, by the index (fact_index.rs, `declared`)
        let declared = ix.declared(sc.id(), name);
        if declared == Some("global") && !jumped && sc.text("scope_kind") != Some("module") {
            jumped = true;
            let mut up = parent;
            while let Some(u) = up {
                if u.text("scope_kind") == Some("module") || chain.iter().any(|c| c.at == u.at) {
                    break;
                }
                chain.push(u);
                up = u.at_ref("parent").and_then(|p| ix.scope_at(p));
            }
            prev = Some(sc);
            at = up;
            continue;
        }
        let bound = ix.count_at(sc.id(), name).map_or(Ok(None), |c| c.int("count"))?.is_some_and(|k| k > 0);
        if declared != Some("nonlocal") && bound {
            return Ok(Walk { chain, found: Some(sc) });
        }
        prev = Some(sc);
        at = parent;
    }
    Ok(Walk { chain, found: None })
}

/// One link before it is written: its key and the facts it reads.
struct Draft<'a> {
    scope: &'a Read<'a>,
    name: &'a str,
    count: Option<&'a Read<'a>>,
    one: Option<&'a Read<'a>>,
    import: Option<&'a Read<'a>>,
    via: Option<&'a Read<'a>>,
    /// the one binding's own import, by the identity the two share, where that import's fact is not known
    lost: Option<&'a Read<'a>>,
    next: Option<usize>,
}

/// What a link says once its chain is read.
#[derive(Clone)]
enum State {
    Open,
    Known(&'static str),
    NotKnown(Gap),
    /// not known with no gap: a link whose import has no known target and no gap of its own to say why, written as
    /// the half writes a fact whose ground is missing (shape.rs, `not_known`)
    Missing,
}

/// The step: the links the binding sites and the links read, then their gaps, after the facts handed.
pub fn links(given: &Handed) -> Returned {
    let (kinds, caps) = (given.kinds, given.caps);
    let link = kind(kinds, LINK).map_err(stop)?;
    let gap = gap_kind(kinds).map_err(stop)?;
    let keys = gap_keys(gap).map_err(stop)?;
    if let Some(g) = input_derived(kinds, given.made, LINK).map_err(stop)? {
        return Ok(vec![g]);
    }
    let all = read_handed(given).map_err(stop)?;
    let ix = Index::new(&all, &gap.id, &keys);
    // the keys read: each known reference's name at the scope its walk finds, a scope of the input
    let mut keyed: Vec<(&Read<'_>, &str)> = Vec::new();
    // each key's place among the keys, by its scope's id and its name: the first place, as `keyed.iter().any` and
    // `keyed.iter().position` (base links.rs:591, 655, 667) find it, since a key is pushed only where none stands
    let mut key_at: HashMap<(Option<&str>, &str), usize> = HashMap::new();
    for r in ix.every(&[ix.kind(REFERENCE)], |f| f.kind == REFERENCE && f.known && f.text("root_form") == Some("name")) {
        let (start, name) = match (r.at_ref("scope").and_then(|s| ix.scope_at(s)), r.text("root")) {
            (Some(s), Some(n)) => (s, n),
            _ => continue,
        };
        if let Some(found) = walk(&ix, start, name).map_err(stop)?.found
            && found.text("scope_kind") != Some("global")
            && !key_at.contains_key(&(found.at.as_deref(), name))
        {
            key_at.insert((found.at.as_deref(), name), keyed.len());
            keyed.push((found, name));
        }
    }
    // each key's draft, and the keys its next link adds, in the order first read; a name past the bound on a text
    // gives no link
    let mut drafts: Vec<Draft<'_>> = Vec::new();
    let mut i = 0usize;
    while let Some((scope, name)) = keyed.get(i).copied() {
        i = i.checked_add(1).ok_or(Stop::CountOverflow).map_err(stop)?;
        if over(caps, name) {
            continue;
        }
        let count = ix.count_at(scope.id(), name);
        // the scan of the known bindings of the scope and the name (base links.rs:606-612)
        let ones: Vec<&Read<'_>> = ix.every(&[ix.scoped(BINDING, scope.id(), Some(name))], |b| {
            b.kind == BINDING && b.known && b.at_ref("scope") == scope.id() && b.text("name") == Some(name)
        });
        let n = count.map_or(Ok(None), |c| c.int("count")).map_err(stop)?;
        let one = if n == Some(1) { ones.first().copied() } else { None };
        // the one binding's own import, by the identity the two share (its path and its node), whether its fact is
        // known or not: a fact not known holds its scope and its names null, so no operand of those finds it
        // the scan of base links.rs:617: an import not known is on `unknown(IMPORT)`
        let lost = one.filter(|b| IMPORT_CONSTRUCTS.contains(&b.text("construct").unwrap_or_default())).and_then(|b| {
            ix.first(&[ix.unknown(IMPORT)], |x| {
                x.kind == IMPORT
                    && !x.known
                    && x.text("path").is_some_and(|p| b.text("path") == Some(p))
                    && matches!((x.val("node"), b.val("node")), (Some(Value::Int(a)), Some(Value::Int(c))) if a == c)
            })
        });
        // the scan of base links.rs:625: the imports of the scope
        let import = one.filter(|b| IMPORT_CONSTRUCTS.contains(&b.text("construct").unwrap_or_default())).and_then(|_| {
            ix.first(&[ix.keyed(IMPORT, "scope", scope.id())], |x| {
                x.kind == IMPORT
                    && x.at_ref("scope") == scope.id()
                    && (x.text("local") == Some(name) || (x.text("local").is_none() && x.text("root") == Some(name)))
            })
        });
        // where the binding's own import is not known, no import of another statement stands for it
        let import = import.filter(|_| lost.is_none());
        // the import's target, by the identity the two share (the site's path and node): a target not known names
        // no import, its operands of sort value null
        // the scan of base links.rs:636: the targets whose site path is the import's path
        let via = import.and_then(|x| {
            ix.first(&[ix.keyed(TARGET, "site_path", x.text("path"))], |t| {
                t.kind == TARGET
                    && t.text("site_path").is_some_and(|p| x.text("path") == Some(p))
                    && matches!((t.val("node"), x.val("node")), (Some(Value::Int(a)), Some(Value::Int(b))) if a == b)
            })
        });
        // the next link: for a from-import whose target is a module of the input, the imported name at that
        // module's top scope, where the target's word is not `attribute_or_submodule`; every from-import's target
        // carries that word (imports.rs), so none is found
        let from = import.and_then(|x| x.text("form")).is_some_and(|f| f == "from_import" || f == "from_import_as");
        let to = via
            .filter(|t| from && t.known && t.text("attribute_or_submodule") != Some("attribute_or_submodule"))
            .and_then(|t| t.text("path"))
            .and_then(|p| {
                // the scan of base links.rs:650: the scopes of the path
                ix.first(&[ix.keyed(SCOPE, "path", Some(p))], |s| {
                    s.kind == SCOPE && s.known && s.text("path") == Some(p) && s.text("scope_kind") == Some("module")
                })
            });
        let next = match (to, import.and_then(|x| x.text("imported"))) {
            (Some(s), Some(nm)) => match key_at.get(&(s.at.as_deref(), nm)).copied() {
                Some(j) => Some(j),
                None => {
                    key_at.insert((s.at.as_deref(), nm), keyed.len());
                    keyed.push((s, nm));
                    Some(keyed.len().checked_sub(1).ok_or(Stop::CountOverflow).map_err(stop)?)
                }
            },
            _ => None,
        };
        drafts.push(Draft { scope, name, count, one, import, via, lost, next });
    }
    // the next link of a draft, by the key's place among the keys, to its place among the drafts
    // a position inside a position at the base (668-672): each key's first draft, by a map built once in the
    // drafts' order, the first insert kept, as `position` keeps the first
    let key_of = |d: &Draft<'_>| key_at.get(&(d.scope.at.as_deref(), d.name)).copied();
    let mut draft_of: HashMap<usize, usize> = HashMap::new();
    for (j, e) in drafts.iter().enumerate() {
        if let Some(k) = key_of(e) {
            draft_of.entry(k).or_insert(j);
        }
    }
    let next_of: Vec<Option<usize>> = drafts.iter().map(|d| d.next.and_then(|k| draft_of.get(&k).copied())).collect();
    // each link's own id, by its key
    let mut place_of: Vec<Option<String>> = Vec::new();
    for d in &drafts {
        let scope = d.scope.id().ok_or(Stop::IdNotHeld).map_err(stop)?;
        place_of.push(own_id(kinds, link, &[("scope", Value::Str(scope.to_string())), ("name", text(d.name))]).map_err(stop)?);
    }
    // each link's own state, before its next link is read
    let mut state: Vec<State> = Vec::new();
    for (j, d) in drafts.iter().enumerate() {
        let me = place_of.get(j).cloned().flatten();
        let mut read: Vec<&str> = Vec::new();
        for f in [d.count, d.one, d.import, d.via, d.lost].into_iter().flatten() {
            read.extend(f.id());
        }
        let reading = Reading { scope: d.scope.id(), path: d.scope.text("path"), name: Some(d.name), facts: read };
        let module_scope = d.scope.text("scope_kind") == Some("module");
        // the scans of base links.rs:689, 696 and 703: the dynamic sites of the scope, every dynamic site, and
        // the dynamic sites not known
        let own_sites = |forms: &[&str]| {
            ix.first(&[ix.keyed(DYNAMIC, "scope", d.scope.id())], |x| {
                x.kind == DYNAMIC
                    && x.known
                    && x.at_ref("scope") == d.scope.id()
                    && forms.contains(&x.text("form").unwrap_or_default())
            })
        };
        let residue = ix.first(&[ix.kind(DYNAMIC)], |x| {
            x.kind == DYNAMIC
                && x.known
                && RESIDUE_FORMS.contains(&x.text("form").unwrap_or_default())
                && x.text("name_literal").is_none_or(|n| n == d.name)
        });
        // a dynamic site not known, its form null: it may meet every conditioned pair
        let null_site = ix.first(&[ix.unknown(DYNAMIC)], |x| {
            x.kind == DYNAMIC && !x.known && (x.at_ref("scope").is_none_or(|s| Some(s) == d.scope.id()) || module_scope)
        });
        let s = if let Some(g) = ix
            .met(&keys, &LINK_READS, &reading)
            .or_else(|| {
                ix.unknown_entry(&[BINDING, COUNT], d.scope.id(), d.scope.text("path"), d.name)
                    .and_then(|f| ix.gap_of(&keys, f.id()))
            })
            .or_else(|| null_site.and_then(|f| ix.gap_of(&keys, f.id())))
        {
            State::NotKnown(derived(&gap.id, &keys, g, LINK, d.scope.place(), me, None))
        } else if let Some(x) = own_sites(&ROW_9_FORMS).filter(|_| module_scope) {
            State::NotKnown(own(ROW_9, x, me))
        } else if let Some(x) = own_sites(&ROW_10_FORMS).filter(|_| module_scope) {
            State::NotKnown(own(ROW_10, x, me))
        } else if let Some(x) = residue.filter(|_| module_scope) {
            State::NotKnown(own(ROW_8, x, me))
        } else if d.lost.is_some() {
            // the one binding's import not known and no gap met that names its fact: the link not known as a fact
            // whose ground is missing
            State::Missing
        } else {
            State::Open
        };
        state.push(s);
    }
    // the cycle: a chain of `next` that comes back to the link it left; each link on it is not known, its ground
    // the import target of the link on the cycle whose next is that link
    for start in 0..drafts.len() {
        // `seen` keeps its order for the closer's find; the test of a place seen is by a set (base links.rs:746)
        let mut seen: Vec<usize> = vec![start];
        let mut seen_set: HashSet<usize> = HashSet::from([start]);
        let mut at = next_of.get(start).copied().flatten();
        while let Some(j) = at {
            if j == start {
                let closer = seen.iter().copied().find(|k| next_of.get(*k).copied().flatten() == Some(start));
                let ground = closer.and_then(|k| drafts.get(k)).and_then(|k| k.via);
                if let (Some(t), Some(State::Open), Some(me)) = (ground, state.get(start), place_of.get(start)) {
                    let g = own(ROW_23, t, me.clone());
                    if let Some(s) = state.get_mut(start) {
                        *s = State::NotKnown(g);
                    }
                }
                break;
            }
            if seen_set.contains(&j) {
                break;
            }
            seen.push(j);
            seen_set.insert(j);
            at = next_of.get(j).copied().flatten();
        }
    }
    // the rest, read along the chain from its end: a link whose next is not known is not known, its gap grounded
    // in the next link's gap (or in the file's outcome fact that gap names) and standing at the place of the link's
    // scope
    let mut via_next: Vec<Option<usize>> = vec![None; drafts.len()];
    let mut changed = true;
    let mut rounds = 0usize;
    while changed && rounds <= drafts.len() {
        changed = false;
        rounds = rounds.checked_add(1).ok_or(Stop::CountOverflow).map_err(stop)?;
        for j in 0..drafts.len() {
            if !matches!(state.get(j), Some(State::Open)) {
                continue;
            }
            let d = match drafts.get(j) {
                Some(d) => d,
                None => continue,
            };
            let me = place_of.get(j).cloned().flatten();
            let new = match next_of.get(j).copied().flatten() {
                None => Some(match own_target(d).map_err(stop)? {
                    Some(t) => State::Known(t),
                    // no known import target says where the import leads: the link not known, under the gap the
                    // import or its target carries, as one gap of the link's extent with no field
                    None => match unread(&ix, d) {
                        Some(g) => State::NotKnown(derived(&gap.id, &keys, g, LINK, d.scope.place(), me, None)),
                        None => State::Missing,
                    },
                }),
                Some(k) => match state.get(k) {
                    Some(State::Known(t)) => Some(State::Known(t)),
                    Some(State::Missing) => Some(State::Missing),
                    Some(State::NotKnown(_)) => {
                        // the next link's gap is the one this step writes for it, placed once every state is read
                        if let Some(v) = via_next.get_mut(j) {
                            *v = Some(k);
                        }
                        Some(State::NotKnown(Gap {
                            construct: match state.get(k) {
                                Some(State::NotKnown(n)) => n.construct.clone(),
                                _ => String::new(),
                            },
                            withheld: LINK,
                            place: d.scope.place(),
                            fact: me,
                            field: None,
                            // the next link's cap goes with its construct and its reason: a bound passed is named
                            // on every link of the chain that rests on it
                            cap: match state.get(k) {
                                Some(State::NotKnown(n)) => n.cap.clone(),
                                _ => None,
                            },
                            // where the next link's gap names a file's outcome fact, that same fact
                            met_by: match state.get(k) {
                                Some(State::NotKnown(n)) if names_outcome(n) => n.met_by.clone(),
                                _ => None,
                            },
                            reason: match state.get(k) {
                                Some(State::NotKnown(n)) => n.reason.clone(),
                                _ => String::new(),
                            },
                        }))
                    }
                    _ => None,
                },
            };
            if let (Some(n), Some(s)) = (new, state.get_mut(j)) {
                *s = n;
                changed = true;
            }
        }
    }
    // the links in their order, then their gaps: first each link's own or derived gap, in the links' order, then
    // the field gaps of the known links' texts; a gap grounded in the next link's gap names it by no id, since the
    // driver gives a gap its index, unless that gap names a file's outcome fact, which it then names too
    let mut out: Vec<Made> = Vec::new();
    let mut gaps: Vec<Made> = Vec::new();
    let mut fields: Vec<Made> = Vec::new();
    for (j, d) in drafts.iter().enumerate() {
        let me = place_of.get(j).cloned().flatten();
        let key = vec![("scope", Value::Str(d.scope.id().unwrap_or_default().to_string())), ("name", text(d.name))];
        match state.get(j) {
            Some(State::NotKnown(g)) => {
                out.push(made(link, not_known(g).map_err(stop)?, key).map_err(stop)?);
                let mut g = g.clone();
                if via_next.get(j).copied().flatten().is_some() && !names_outcome(&g) {
                    g.met_by = Some((gap.id.clone(), None));
                }
                gaps.push(gap_fact(gap, &keys, &g).map_err(stop)?);
            }
            Some(State::Known(target)) => {
                let mut given = key;
                given.push(("target", text(target)));
                given.push(("site", d.one.and_then(|b| b.owned_id()).map_or(Value::Null, Value::Str)));
                let sites = d.count.map_or(Ok(None), |c| c.int("count")).map_err(stop)?;
                given.push(("sites", sites.map_or(Value::Null, |c| Value::Int(c.to_string()))));
                given.push(("import", d.import.and_then(|x| x.owned_id()).map_or(Value::Null, Value::Str)));
                given.push(("via_import", d.via.and_then(|x| x.owned_id()).map_or(Value::Null, Value::Str)));
                let next = next_of.get(j).copied().flatten().and_then(|k| place_of.get(k).cloned().flatten());
                given.push(("next", next.map_or(Value::Null, Value::Str)));
                let form = d.import.and_then(|x| x.text("form"));
                let from = form.is_some_and(|f| f == "from_import" || f == "from_import_as");
                let module = d.via.and_then(|t| t.text("module")).or(d.import.and_then(|x| x.text("module")));
                let qualified = match (module, d.import.and_then(|x| x.text("imported")), from) {
                    (Some(m), Some(nm), true) => Some(format!("{m}.{nm}")),
                    (Some(m), _, false) => Some(m.to_string()),
                    _ => None,
                };
                // a text the link copies that its import or its import target holds null with a gap of that
                // field: the link's field null, with a gap grounded in it
                let copied = |f: &str| {
                    [d.via, d.import].into_iter().flatten().find_map(|x| ix.field_gap(x.id(), f))
                };
                let module_gap = if module.is_none() { copied("module") } else { None };
                let imported_gap = if from && d.import.and_then(|x| x.text("imported")).is_none() {
                    d.import.and_then(|x| ix.field_gap(x.id(), "imported"))
                } else {
                    None
                };
                for (field, value) in [("module", module.map(str::to_string)), ("qualified", qualified)] {
                    let met_field = if field == "module" { module_gap } else { module_gap.or(imported_gap) };
                    if let (None, Some(g)) = (&value, met_field) {
                        given.push((field, Value::Null));
                        let copy = derived(&gap.id, &keys, g, LINK, d.scope.place(), me.clone(), Some(field));
                        fields.push(gap_fact(gap, &keys, &copy).map_err(stop)?);
                        continue;
                    }
                    match value {
                        Some(x) if over(caps, &x) => {
                            given.push((field, Value::Null));
                            fields.push(gap_fact(gap, &keys, &Gap {
                                construct: ROW_21.to_string(),
                                withheld: LINK,
                                place: d.scope.place(),
                                fact: me.clone(),
                                field: Some(field),
                                cap: Some(TEXT_CAP.to_string()),
                                met_by: None,
                                reason: BOUND_EXHAUSTED.to_string(),
                            }).map_err(stop)?);
                        }
                        Some(x) => given.push((field, Value::Str(x))),
                        None => given.push((field, Value::Null)),
                    }
                }
                out.push(made(link, Status::Known, given).map_err(stop)?);
            }
            Some(State::Missing) => {
                out.push(made(link, Status::Uncertain(Reason::MissingInput), key).map_err(stop)?);
            }
            // a link left open is one whose chain does not end and is no cycle through it: it reads a link on a
            // cycle, whose gap it meets
            _ => {
                let g = Gap {
                    construct: ROW_23.to_string(),
                    withheld: LINK,
                    place: d.scope.place(),
                    fact: me,
                    field: None,
                    cap: None,
                    met_by: None,
                    reason: UNSUPPORTED.to_string(),
                };
                out.push(made(link, not_known(&g).map_err(stop)?, key).map_err(stop)?);
                gaps.push(gap_fact(gap, &keys, &g).map_err(stop)?);
            }
        }
    }
    out.extend(gaps);
    out.extend(fields);
    Ok(out)
}

/// A gap of the link's own rows, grounded in a written fact that is no gap, at that fact's place.
fn own(construct: &str, ground: &Read<'_>, fact: Option<String>) -> Gap {
    Gap {
        construct: construct.to_string(),
        withheld: LINK,
        place: ground.place(),
        fact,
        field: None,
        cap: None,
        met_by: Some((ground.kind.to_string(), ground.owned_id())),
        reason: UNSUPPORTED.to_string(),
    }
}

/// The target of a link whose chain ends at it: the name's binding at its scope. None where the binding is an import
/// and no known import target names where it leads (no target, or one not known): the word for outside the input is
/// written only where a known target says the import is outside the input, never from the absence of one.
fn own_target(d: &Draft<'_>) -> Result<Option<&'static str>, Stop> {
    Ok(Some(match (d.one, d.import, d.via) {
        (None, _, _) if d.count.map_or(Ok(None), |c| c.int("count"))?.is_some_and(|k| k > 0) => "binding_in_input",
        (None, _, _) => "unbound",
        (Some(_), None, _) => "binding_in_input",
        (Some(_), Some(_), Some(t)) if matches!(t.val("outside_input"), Some(Value::Bool(true))) => "outside_input",
        (Some(_), Some(_), Some(t)) if t.text("attribute_or_submodule") == Some("attribute_or_submodule") => {
            "attribute_or_submodule"
        }
        (Some(_), Some(_), Some(t)) if t.text("path").is_some() => "module_in_input",
        _ => return Ok(None),
    }))
}

/// The gap that says why an import's target is not known where the link's lookup meets none: the first gap that
/// names the import target's fact, then the first that names the import's own fact, whatever field it names (the
/// target's gap on its module where the module's text is over the bound; the import's own gap on its module text).
fn unread<'a>(ix: &Index<'a>, d: &Draft<'_>) -> Option<&'a Read<'a>> {
    [d.via, d.import].into_iter().flatten().filter_map(|x| x.id()).find_map(|f| ix.any_gap_of(f))
}

pub(super) fn text(x: &str) -> Value {
    Value::Str(x.to_string())
}
