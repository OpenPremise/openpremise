//! THE ONE INDEX over the facts made so far, built once from the read slice a step is handed (`links::read_all`)
//! with secondary indexes built only for the kinds and fields actually queried. It is asked in place of a scan over every fact: by id, by kind, by kind and an
//! operand's text, by kind with the scope and the name, and the gaps by the kind they withhold and by extent.
//!
//! EVERY ANSWER IS THE SCAN's OWN. Each question first takes a list of positions in the made slice that holds
//! every fact the scan could take (a superset, in made order) and then runs the scan's own test on that list
//! alone. A FIRST-MATCH question (the scan's `find`) returns the fact of the least position that passes: the first
//! in made order, as `find` does. A FILTER returns every position that passes, in made order, as `filter` does.
//! Where the key a question is asked by is not a text (none), the list is the kind's whole list, never a narrower
//! one; nothing is bounded, capped or cut short.
//!
//! It holds positions and borrowed texts only, of the shared `Read` (a kind, a status, the named operands and the
//! id): nothing in it is Python's. It lives beside `links::Read`, whose type is this half's; an HTTP maker could
//! ask it once `Read` is opened to the crate.

use super::links::{GapKeys, Read, Reading};
use crate::json::Value;
use std::cell::OnceCell;
use std::collections::HashMap;

/// The operands a fact is keyed by, with its kind, where the operand is a text: every one a maker asks by.
const FIELDS: [&str; 6] = ["scope", "opens", "path", "site_path", "withholds_fact", "owner"];

const NONE: &[usize] = &[];

pub(super) struct Index<'a> {
    pub all: &'a [Read<'a>],
    gap_id: &'a str,
    by_id: OnceCell<HashMap<&'a str, Rows>>,
    by_kind: HashMap<&'a str, KindRows<'a>>,
    /// the gaps by the kind they withhold: of the input's or the global extent
    gaps_always: HashMap<&'a str, Vec<usize>>,
    /// of a file's, a module's, a surface's or a surface name's extent, by `withholds_path`
    gaps_path: Map2<'a>,
    /// of a scope's or a name in a scope's extent, by `withholds_scope`
    gaps_scope: Map2<'a>,
    /// of extent fact, by `withholds_fact`
    gaps_fact: Map2<'a>,
    /// every gap by `withholds_fact`, whatever its extent and withheld kind
    gaps_of_fact: HashMap<&'a str, Vec<usize>>,
}

#[derive(Default)]
struct KindRows<'a> {
    all: Vec<usize>,
    unknown: Vec<usize>,
    by_scope_name: OnceCell<Map2<'a>>,
    by_field: [OnceCell<Map1<'a>>; FIELDS.len()],
    by_place: OnceCell<PlaceRows<'a>>,
}

/// Most IDs and places have one row. Store that position without a heap allocation.
enum Rows {
    One([usize; 1]),
    Many(Vec<usize>),
}

impl Rows {
    fn push(&mut self, row: usize) {
        match self {
            Self::One([first]) => *self = Self::Many(vec![*first, row]),
            Self::Many(rows) => rows.push(row),
        }
    }

    fn as_slice(&self) -> &[usize] {
        match self {
            Self::One(row) => row,
            Self::Many(rows) => rows,
        }
    }
}

#[derive(Default)]
struct PlaceRows<'a> {
    by_key: HashMap<Place<'a>, usize>,
    rows: Vec<Rows>,
}

impl<'a> PlaceRows<'a> {
    fn record(&mut self, place: Place<'a>, row: usize) {
        let next = self.rows.len();
        let slot = *self.by_key.entry(place).or_insert(next);
        if let Some(rows) = self.rows.get_mut(slot) {
            rows.push(row);
        } else {
            self.rows.push(Rows::One([row]));
        }
    }
}

/// A borrowed component keeps text and integer spellings distinct, including integers outside machine range.
#[derive(Clone, Copy, PartialEq, Eq, Hash)]
enum PlacePart<'a> {
    Text(&'a str),
    Integer(&'a str),
}

type Place<'a> = (PlacePart<'a>, PlacePart<'a>, PlacePart<'a>);

fn place_part(value: Option<&Value>) -> Option<PlacePart<'_>> {
    match value? {
        Value::Str(text) => Some(PlacePart::Text(text)),
        Value::Int(number) => Some(PlacePart::Integer(number)),
        _ => None,
    }
}

fn place_of<'a>(first: Option<PlacePart<'a>>, second: Option<&'a Value>, third: Option<&'a Value>) -> Option<Place<'a>> {
    Some((first?, place_part(second)?, place_part(third)?))
}

type Map1<'a> = HashMap<&'a str, Vec<usize>>;
type Map2<'a> = HashMap<&'a str, Map1<'a>>;

fn get1<'m>(m: &'m Map1<'_>, a: &str) -> &'m [usize] {
    m.get(a).map_or(NONE, Vec::as_slice)
}
fn get2<'m>(m: &'m Map2<'_>, a: &str, b: &str) -> &'m [usize] {
    m.get(a).map_or(NONE, |m| get1(m, b))
}
fn put2<'a>(m: &mut Map2<'a>, a: &'a str, b: &'a str, i: usize) {
    m.entry(a).or_default().entry(b).or_default().push(i);
}

impl<'a> Index<'a> {
    /// Built once, in one pass over the slice in its order, so every list is in made order.
    pub(super) fn new(all: &'a [Read<'a>], gap_id: &'a str, keys: &GapKeys<'_>) -> Index<'a> {
        let mut ix = Index {
            all,
            gap_id,
            by_id: OnceCell::new(),
            by_kind: HashMap::new(),
            gaps_always: HashMap::new(),
            gaps_path: HashMap::new(),
            gaps_scope: HashMap::new(),
            gaps_fact: HashMap::new(),
            gaps_of_fact: HashMap::new(),
        };
        for (i, f) in all.iter().enumerate() {
            let rows = ix.by_kind.entry(f.kind).or_default();
            rows.all.push(i);
            if !f.known {
                rows.unknown.push(i);
            }
            if f.kind == gap_id {
                let wk = f.text(keys.kind).unwrap_or_default();
                match f.text(keys.extent).unwrap_or_default() {
                    "input" | "global" => ix.gaps_always.entry(wk).or_default().push(i),
                    "file" | "module" | "surface" | "surface_name" => {
                        if let Some(p) = f.text("withholds_path") {
                            put2(&mut ix.gaps_path, wk, p, i);
                        }
                    }
                    "scope" | "name_in_scope" => {
                        if let Some(s) = f.text("withholds_scope") {
                            put2(&mut ix.gaps_scope, wk, s, i);
                        }
                    }
                    "fact" => {
                        if let Some(x) = f.text("withholds_fact") {
                            put2(&mut ix.gaps_fact, wk, x, i);
                        }
                    }
                    _ => {}
                }
                if let Some(x) = f.text("withholds_fact") {
                    ix.gaps_of_fact.entry(x).or_default().push(i);
                }
            }
        }
        ix
    }

    fn rows_at_place(&self, kind: &str, place: Option<Place<'_>>) -> &[usize] {
        let Some((rows, place)) = self.by_kind.get(kind).zip(place) else { return NONE };
        let places = rows.by_place.get_or_init(|| {
            let mut places = PlaceRows::default();
            for &i in &rows.all {
                let f = &self.all[i];
                for p in ["path", "site_path"] {
                    if let Some(key) = place_of(Some(PlacePart::Text(p)), f.val(p), f.val("node")) {
                        places.record(key, i);
                    }
                }
                if let Some(key) = place_of(place_part(f.val("path")), f.val("line"), f.val("col")) {
                    places.record(key, i);
                }
            }
            places
        });
        places.by_key.get(&place).copied().map_or(NONE, |slot| places.rows[slot].as_slice())
    }

    /// Every fact of a kind, in made order.
    pub(super) fn kind(&self, kind: &str) -> &[usize] {
        self.by_kind.get(kind).map_or(NONE, |rows| rows.all.as_slice())
    }

    /// Every fact of a kind that is not known, in made order.
    pub(super) fn unknown(&self, kind: &str) -> &[usize] {
        self.by_kind.get(kind).map_or(NONE, |rows| rows.unknown.as_slice())
    }

    /// Every fact whose id is `at`, in made order.
    pub(super) fn id(&self, at: &str) -> &[usize] {
        let ids = self.by_id.get_or_init(|| {
            let mut ids = HashMap::with_capacity(self.all.len());
            for (i, fact) in self.all.iter().enumerate() {
                if let Some(id) = fact.id() {
                    ids.entry(id).and_modify(|rows: &mut Rows| rows.push(i)).or_insert(Rows::One([i]));
                }
            }
            ids
        });
        ids.get(at).map_or(NONE, Rows::as_slice)
    }

    /// The facts of a kind whose operand `field` is the text `value`: where `value` is none, or `field` is no
    /// operand keyed, the kind's whole list.
    pub(super) fn keyed(&self, kind: &str, field: &str, value: Option<&str>) -> &[usize] {
        let Some(rows) = self.by_kind.get(kind) else { return NONE };
        let Some((index, value)) = FIELDS.iter().position(|f| *f == field).zip(value) else { return &rows.all };
        let keyed = rows.by_field[index].get_or_init(|| {
            let mut keyed: Map1<'_> = HashMap::new();
            for &i in &rows.all {
                if let Some(text) = self.all[i].text(FIELDS[index]) {
                    keyed.entry(text).or_default().push(i);
                }
            }
            keyed
        });
        get1(keyed, value)
    }

    /// The facts of a kind whose operand `field` (`path` or `site_path`) and `node` are, as texts or numbers, the
    /// values given: every fact the edge maker's `same` (or `equal`) on those two takes. Where a value given is
    /// neither, `same` takes no fact, and none is given.
    pub(super) fn at_node(&self, kind: &str, field: &str, path: Option<&Value>, node: Option<&Value>) -> &[usize] {
        self.rows_at_place(kind, place_of(Some(PlacePart::Text(field)), path, node))
    }

    /// The facts of a kind whose `path`, `line` and `col` are, as texts or numbers, the values given, as `at_node`.
    pub(super) fn at_line_col(
        &self,
        kind: &str,
        path: Option<&Value>,
        line: Option<&Value>,
        col: Option<&Value>,
    ) -> &[usize] {
        self.rows_at_place(kind, place_of(place_part(path), line, col))
    }

    /// The facts of a kind whose `scope` and `name` are these texts: where either is none, the kind's list keyed by
    /// the other, or its whole list.
    pub(super) fn scoped(&self, kind: &str, scope: Option<&str>, name: Option<&str>) -> &[usize] {
        let Some((scope, name)) = scope.zip(name) else { return self.keyed(kind, "scope", scope) };
        let Some(rows) = self.by_kind.get(kind) else { return NONE };
        let keyed = rows.by_scope_name.get_or_init(|| {
            let mut keyed = HashMap::new();
            for &i in &rows.all {
                let f = &self.all[i];
                if let (Some(s), Some(n)) = (f.text("scope"), f.text("name")) {
                    put2(&mut keyed, s, n, i);
                }
            }
            keyed
        });
        get2(keyed, scope, name)
    }

    /// The first fact, in made order, of the lists given that passes the test: each list in made order, the least
    /// position among each one's first that passes.
    pub(super) fn first(&self, lists: &[&[usize]], test: impl Fn(&Read<'a>) -> bool) -> Option<&'a Read<'a>> {
        let mut best: Option<usize> = None;
        for l in lists {
            for &i in l.iter() {
                if best.is_some_and(|b| i >= b) {
                    break;
                }
                if self.all.get(i).is_some_and(&test) {
                    best = Some(i);
                    break;
                }
            }
        }
        best.and_then(|i| self.all.get(i))
    }

    /// Every fact, in made order and once, of the lists given that passes the test.
    pub(super) fn every(&self, lists: &[&[usize]], test: impl Fn(&Read<'a>) -> bool) -> Vec<&'a Read<'a>> {
        if let [one] = lists {
            return one.iter().filter_map(|&i| self.all.get(i)).filter(|f| test(f)).collect();
        }
        let mut at: Vec<usize> = lists.iter().flat_map(|l| l.iter().copied()).collect();
        at.sort_unstable();
        at.dedup();
        at.into_iter().filter_map(|i| self.all.get(i)).filter(|f| test(f)).collect()
    }

    // ---- the questions the makers ask, each above the scan it replaces (at the base, 2d05dc56) ----

    /// Replaces links.rs:478-481 `scope_at`, `all.iter().find(|f| f.id() == Some(at))` then the kind and status
    /// test. The first fact of the id is the first of `id(at)`, the list of every fact of that id in made order.
    pub(super) fn scope_at(&self, at: &str) -> Option<&'a Read<'a>> {
        self.first(&[self.id(at)], |f| f.id() == Some(at)).filter(|f| f.kind == super::links::SCOPE && f.known)
    }

    /// Replaces links.rs:483-487 `count_at`, `all.iter().find` of a count of the scope and the name. Every count of
    /// that scope and name text is in `scoped`, in made order; the test is the scan's own.
    pub(super) fn count_at(&self, scope: Option<&str>, name: &str) -> Option<&'a Read<'a>> {
        let scope = scope?;
        let c = super::links::COUNT;
        self.first(&[self.scoped(c, Some(scope), Some(name))], |x| {
            x.kind == c && x.at_ref("scope") == Some(scope) && x.text("name") == Some(name)
        })
    }

    /// Replaces links.rs:401-428 `met`, `all.iter().find` of the first gap of a kind read that covers the read.
    /// A gap the scan takes is of the gap kind, withholds one of `kinds`, and by its extent: of the input or global
    /// (in `gaps_always`), of a path equal to the read's (`gaps_path`), of a scope equal to the read's
    /// (`gaps_scope`), or of a fact the read read (`gaps_fact`); every such gap is on one of the lists asked, and
    /// the scan's own test is run on them.
    pub(super) fn met(&self, keys: &GapKeys<'_>, kinds: &[&str], r: &Reading<'_>) -> Option<&'a Read<'a>> {
        let mut lists: Vec<&[usize]> = Vec::new();
        for k in kinds {
            lists.push(get1(&self.gaps_always, k));
            if let Some(p) = r.path {
                lists.push(get2(&self.gaps_path, k, p));
            }
            if let Some(s) = r.scope {
                lists.push(get2(&self.gaps_scope, k, s));
            }
            for f in &r.facts {
                lists.push(get2(&self.gaps_fact, k, f));
            }
        }
        let gap_id = self.gap_id;
        self.first(&lists, |g| {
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
                "fact" => {
                    g.text("withholds_field").is_none()
                        && g.at_ref("withholds_fact").is_some_and(|f| r.facts.contains(&f))
                }
                _ => false,
            }
        })
    }

    /// Replaces links.rs:430-444 `gap_of`: every gap that names the fact is in `gaps_of_fact`, in made order.
    pub(super) fn gap_of(&self, keys: &GapKeys<'_>, fact: Option<&str>) -> Option<&'a Read<'a>> {
        let fact = fact?;
        let gap_id = self.gap_id;
        self.first(&[get1(&self.gaps_of_fact, fact)], |g| {
            g.kind == gap_id
                && g.text(keys.extent) == Some("fact")
                && g.at_ref("withholds_fact") == Some(fact)
                && g.text("withholds_field").is_none()
        })
    }

    /// Replaces links.rs:446-456 `field_gap`: every gap that names the fact is in `gaps_of_fact`, in made order.
    pub(super) fn field_gap(&self, fact: Option<&str>, field: &str) -> Option<&'a Read<'a>> {
        let fact = fact?;
        let gap_id = self.gap_id;
        self.first(&[get1(&self.gaps_of_fact, fact)], |g| {
            g.kind == gap_id && g.at_ref("withholds_fact") == Some(fact) && g.text("withholds_field") == Some(field)
        })
    }

    /// Replaces the scan `all.iter().find(|g| g.kind == gap_id && g.at_ref("withholds_fact") == Some(f))`
    /// (links.rs:959-963 `unread`): every gap that names the fact is in `gaps_of_fact`, in made order.
    pub(super) fn any_gap_of(&self, fact: &str) -> Option<&'a Read<'a>> {
        let gap_id = self.gap_id;
        self.first(&[get1(&self.gaps_of_fact, fact)], |g| g.kind == gap_id && g.at_ref("withholds_fact") == Some(fact))
    }

    /// Replaces links.rs:461-476 `unknown_entry`: a fact it takes is not known and of one of `kinds`, so it is on
    /// `unknown(k)` of one of them; the least position that passes the scan's own test is the scan's first.
    pub(super) fn unknown_entry(
        &self,
        kinds: &[&str],
        scope: Option<&str>,
        path: Option<&str>,
        name: &str,
    ) -> Option<&'a Read<'a>> {
        let lists: Vec<&[usize]> = kinds.iter().map(|k| self.unknown(k)).collect();
        self.first(&lists, |f| {
            !f.known
                && kinds.contains(&f.kind)
                && f.at_ref("scope").is_none_or(|s| Some(s) == scope)
                && f.text("path").is_none_or(|p| Some(p) == path)
                && f.text("name").is_none_or(|n| n == name)
        })
    }

    /// Replaces links.rs:518-523 (in `walk`), `all.iter().find` of a known declaration of the scope and the name,
    /// and its form.
    pub(super) fn declared(&self, scope: Option<&str>, name: &str) -> Option<&'a str> {
        let d = super::links::DECLARATION;
        self.first(&[self.scoped(d, scope, Some(name))], |x| {
            x.kind == d && x.known && x.at_ref("scope") == scope && x.text("name") == Some(name)
        })
        .and_then(|x| x.text("form"))
    }
}

#[cfg(test)]
mod tests {
    use super::super::links::{COUNT, DECLARATION, GapKeys, Read, ReadValues, Reading, SCOPE};
    use crate::json::Value;

    const GAP: &str = "syn.gap";
    const KEYS: GapKeys<'static> =
        GapKeys { construct: "construct", kind: "withholds_kind", extent: "extent", ground: "met_by" };

    fn s(x: &str) -> Value {
        Value::Str(x.to_string())
    }

    fn read<'a>(at: Option<&'a str>, kind: &'a str, known: bool, values: Vec<(&'a str, &'a Value)>) -> Read<'a> {
        Read { at: at.map(std::borrow::Cow::Borrowed), kind, known, values: ReadValues::Named(values) }
    }

    // the scans of the base, as they stand at links.rs, for the proof by test
    fn scan_count<'a>(all: &'a [Read<'a>], scope: Option<&str>, name: &str) -> Option<&'a Read<'a>> {
        let scope = scope?;
        all.iter().find(|c| c.kind == COUNT && c.at_ref("scope") == Some(scope) && c.text("name") == Some(name))
    }
    fn scan_scope<'a>(all: &'a [Read<'a>], at: &str) -> Option<&'a Read<'a>> {
        all.iter().find(|f| f.id() == Some(at)).filter(|f| f.kind == SCOPE && f.known)
    }
    fn pos(all: &[Read<'_>], f: Option<&Read<'_>>) -> Option<usize> {
        f.and_then(|f| all.iter().position(|g| std::ptr::eq(f, g)))
    }

    #[test]
    fn each_question_answers_as_its_scan_two_facts_of_one_key() {
        let (sa, sb, n1, n2, one, two) = (s("S1"), s("S2"), s("x"), s("y"), Value::Int("1".into()), Value::Int("2".into()));
        let (fact, inp, ext_fact, ext_scope, wk_count, wk_bind) =
            (s("C1"), s("input"), s("fact"), s("scope"), s(COUNT), s("syn.binding"));
        let (glob, modk, dflt) = (s("global"), s("module"), s("nonlocal"));
        let all = vec![
            read(Some("S1"), SCOPE, true, vec![("scope_kind", &glob)]),
            read(Some("C1"), COUNT, true, vec![("scope", &sa), ("name", &n1), ("count", &one)]),
            // two facts of one key: the first in made order is the answer
            read(Some("C2"), COUNT, true, vec![("scope", &sa), ("name", &n1), ("count", &two)]),
            read(Some("S1"), SCOPE, false, vec![("scope_kind", &modk)]),
            read(None, GAP, true, vec![("withholds_kind", &wk_bind), ("extent", &ext_scope), ("withholds_scope", &sb)]),
            read(None, GAP, true, vec![("withholds_kind", &wk_count), ("extent", &ext_fact), ("withholds_fact", &fact)]),
            read(None, GAP, true, vec![("withholds_kind", &wk_count), ("extent", &ext_fact), ("withholds_fact", &fact)]),
            read(None, GAP, true, vec![("withholds_kind", &wk_count), ("extent", &inp)]),
            read(Some("D1"), DECLARATION, true, vec![("scope", &sa), ("name", &n2), ("form", &dflt)]),
            read(Some("D2"), DECLARATION, true, vec![("scope", &sa), ("name", &n2), ("form", &glob)]),
            read(Some("C3"), COUNT, false, vec![("scope", &sb), ("name", &n2)]),
        ];
        let ix = super::Index::new(&all, GAP, &KEYS);
        for (sc, nm) in [(Some("S1"), "x"), (Some("S1"), "y"), (Some("S2"), "y"), (None, "x"), (Some("S9"), "x")] {
            assert_eq!(pos(&all, ix.count_at(sc, nm)), pos(&all, scan_count(&all, sc, nm)));
        }
        assert_eq!(pos(&all, ix.count_at(Some("S1"), "x")), Some(1));
        for at in ["S1", "C1", "S9"] {
            assert_eq!(pos(&all, ix.scope_at(at)), pos(&all, scan_scope(&all, at)));
        }
        assert_eq!(ix.declared(Some("S1"), "y"), Some("nonlocal"));
        for (kinds, r) in [
            (vec![COUNT], Reading { scope: Some("S2"), path: None, name: Some("y"), facts: vec!["C1"] }),
            (vec!["syn.binding"], Reading { scope: Some("S2"), path: None, name: Some("y"), facts: vec![] }),
            (vec!["syn.binding", COUNT], Reading { scope: Some("S3"), path: None, name: None, facts: vec![] }),
        ] {
            let scan = super::super::links::met(&all, GAP, &KEYS, &kinds, &r);
            assert_eq!(pos(&all, ix.met(&KEYS, &kinds, &r)), pos(&all, scan));
        }
        assert_eq!(pos(&all, ix.gap_of(&KEYS, Some("C1"))), pos(&all, super::super::links::gap_of(&all, GAP, &KEYS, Some("C1"))));
        assert_eq!(pos(&all, ix.gap_of(&KEYS, Some("C1"))), Some(5));
        let kinds = [COUNT, DECLARATION];
        assert_eq!(
            pos(&all, ix.unknown_entry(&kinds, Some("S2"), None, "y")),
            pos(&all, super::super::links::unknown_entry(&all, &kinds, Some("S2"), None, "y"))
        );
        let every = ix.every(&[ix.kind(COUNT), ix.kind(DECLARATION)], |f| f.at_ref("scope") == Some("S1"));
        let scan: Vec<&Read<'_>> = all.iter().filter(|f| (f.kind == COUNT || f.kind == DECLARATION) && f.at_ref("scope") == Some("S1")).collect();
        assert_eq!(every.len(), scan.len());
        assert!(every.iter().zip(scan.iter()).all(|(a, b)| std::ptr::eq(*a, *b)));
    }

    #[test]
    fn a_place_answers_as_its_scan_two_facts_at_one_place() {
        // the edge maker's `same`: a text or a number equal to the other's, any other value equal to nothing
        fn same(a: &Read<'_>, b: &Read<'_>, o: &str) -> bool {
            match (a.val(o), b.val(o)) {
                (Some(Value::Str(x)), Some(Value::Str(y))) | (Some(Value::Int(x)), Some(Value::Int(y))) => x == y,
                _ => false,
            }
        }
        let (p, q, n1, n2, ns, l1, c1) = (s("a.py"), s("b.py"), Value::Int("7".into()), Value::Int("8".into()), s("7"), Value::Int("1".into()), Value::Int("0".into()));
        let null = Value::Null;
        let all = vec![
            read(Some("D0"), "syn.definition", true, vec![("path", &q), ("node", &n1)]),
            read(Some("D1"), "syn.definition", true, vec![("path", &p), ("node", &n1)]),
            read(Some("D2"), "syn.definition", false, vec![("path", &p), ("node", &n1)]),
            read(Some("D3"), "syn.definition", true, vec![("path", &p), ("node", &ns)]),
            read(Some("D4"), "syn.definition", true, vec![("path", &p), ("node", &null)]),
            read(Some("R1"), "syn.reference", true, vec![("path", &p), ("line", &l1), ("col", &c1)]),
            read(Some("R2"), "syn.reference", true, vec![("path", &p), ("line", &l1), ("col", &c1)]),
            read(Some("T1"), "syn.import_target", true, vec![("site_path", &p), ("node", &n2)]),
        ];
        let ix = super::Index::new(&all, GAP, &KEYS);
        for b in &all {
            for k in ["syn.definition", "syn.reference"] {
                let scan = all.iter().find(|d| d.kind == k && same(d, b, "path") && same(d, b, "node"));
                let got = ix.first(&[ix.at_node(k, "path", b.val("path"), b.val("node"))], |d| {
                    d.kind == k && same(d, b, "path") && same(d, b, "node")
                });
                assert_eq!(pos(&all, got), pos(&all, scan));
                let scan = all.iter().find(|r| r.kind == k && same(r, b, "path") && same(r, b, "line") && same(r, b, "col"));
                let got = ix.first(&[ix.at_line_col(k, b.val("path"), b.val("line"), b.val("col"))], |r| {
                    r.kind == k && same(r, b, "path") && same(r, b, "line") && same(r, b, "col")
                });
                assert_eq!(pos(&all, got), pos(&all, scan));
            }
        }
        assert_eq!(pos(&all, ix.first(&[ix.at_node("syn.definition", "path", Some(&p), Some(&n1))], |_| true)), Some(1));
        let imp = read(None, "syn.import", true, vec![("path", &p), ("node", &n2)]);
        let scan = all.iter().find(|t| t.kind == "syn.import_target" && matches!((t.val("site_path"), imp.val("path")), (Some(Value::Str(a)), Some(Value::Str(b))) if a == b) && same(t, &imp, "node"));
        let got = ix.first(&[ix.at_node("syn.import_target", "site_path", imp.val("path"), imp.val("node"))], |_| true);
        assert_eq!(pos(&all, got), pos(&all, scan));
    }
}
