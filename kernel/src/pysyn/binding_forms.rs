//! THE ONE FUNCTION of what binds a name in a scope, over the source: every binding the binding kind states, and
//! nothing wider. It states that this construct binds this name in that scope (Execution model 4.2.1-4.2.2): formal
//! parameters, class and function definitions, assignment expressions, identifier targets of an assignment, a `for`
//! header, after `as` in a `with`, `except` and `except*` clauses and the as-pattern, capture patterns, import
//! statements, `type` statements and type parameter lists, and the targets of `del`. A binding of name n at scope S
//! is one such construct, written in S or in a block nested in S without its own namespace for n, such that, after
//! the block's `global` and `nonlocal` declarations are applied, the language's rule assigns n to S's namespace.
//!
//! The binding kind's maker writes one fact for each form this gives, and the binding count reads it for the part a
//! construct can skip. This module alone names the node classes of the binding forms. It reads the tree through its
//! accessors and gives back only node numbers the tree gave it.

use crate::json::Value;
use crate::k2::{NodeId, Tree};

/// A scope as the scope kind names it: its node and its kind word.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct ScopeAt {
    pub node: NodeId,
    pub kind: &'static str,
}

/// One binding form: its node, the name it binds (rewritten as the compiler rewrites a private name inside a class)
/// and the name as written, its construct, the scope it binds in and the scope whose text holds it, the rule by which
/// the two differ, the statement that holds it, whether a decorator is written on it, and whether it sits, inside its
/// scope, under a part of a construct that the construct can complete normally without having run.
#[derive(Clone, Debug)]
pub struct Form {
    pub node: NodeId,
    pub name: String,
    pub written: String,
    pub construct: &'static str,
    pub scope: ScopeAt,
    pub written_in: ScopeAt,
    pub via: &'static str,
    pub statement: Option<NodeId>,
    pub decorated: bool,
    pub in_conditional: bool,
}

/// The module scope, at the tree's root.
const MODULE: ScopeAt = ScopeAt { node: NodeId(0), kind: "module" };

const FUNCS: [&str; 2] = ["FunctionDef", "AsyncFunctionDef"];
const COMPS: [&str; 3] = ["ListComp", "SetComp", "DictComp"];
const TYPE_PARAMS: [&str; 3] = ["TypeVar", "ParamSpec", "TypeVarTuple"];

/// The statement classes of the pinned release.
const STMTS: [&str; 28] = [
    "FunctionDef", "AsyncFunctionDef", "ClassDef", "Return", "Delete", "Assign", "TypeAlias", "AugAssign", "AnnAssign",
    "For", "AsyncFor", "While", "If", "With", "AsyncWith", "Match", "Raise", "Try", "TryStar", "Assert", "Import",
    "ImportFrom", "Global", "Nonlocal", "Expr", "Pass", "Break", "Continue",
];

/// Whether `c` is a child of `p` at the field `f`, as a node or as an item of a list.
fn at(tree: &Tree, p: NodeId, f: &str, c: NodeId) -> bool {
    tree.node(p, f) == Some(c) || tree.list(p, f).contains(&c)
}

/// The position of `c` among the items of the list field `f` of `p`.
fn position(tree: &Tree, p: NodeId, f: &str, c: NodeId) -> Option<usize> {
    tree.list(p, f).iter().position(|x| *x == c)
}

/// Every node of the tree, its root first, each node before its children (children in field order).
fn nodes(tree: &Tree) -> Vec<NodeId> {
    let mut out = Vec::new();
    let mut stack = vec![NodeId(0)];
    while let Some(n) = stack.pop() {
        out.push(n);
        stack.extend(tree.kids(n).iter().rev().copied());
    }
    out
}

/// The scope whose text holds `n`: walk up from `n`, each step knowing the child it came from and that child's own
/// child on the way.
fn scope_of(tree: &Tree, n: NodeId) -> ScopeAt {
    let mut gc: Option<NodeId> = None;
    let mut c = n;
    while let Some(p) = tree.parent(c) {
        let ty = tree.ty(p);
        if FUNCS.contains(&ty) || ty == "Lambda" {
            let own = if ty == "Lambda" { "lambda" } else { "function" };
            if at(tree, p, "body", c) {
                return ScopeAt { node: p, kind: own };
            }
            if at(tree, p, "type_params", c) {
                return ScopeAt { node: p, kind: "type_parameters" };
            }
            if at(tree, p, "args", c) {
                // a parameter is the function's; a default is evaluated where the definition stands
                if let Some(g) = gc {
                    if tree.ty(g) == "arg" {
                        return ScopeAt { node: p, kind: own };
                    }
                }
            }
        } else if ty == "ClassDef" {
            if at(tree, p, "body", c) {
                return ScopeAt { node: p, kind: "class" };
            }
            if at(tree, p, "type_params", c) {
                return ScopeAt { node: p, kind: "type_parameters" };
            }
            let generic = !tree.list(p, "type_params").is_empty();
            if generic && (at(tree, p, "bases", c) || at(tree, p, "keywords", c)) {
                return ScopeAt { node: p, kind: "type_parameters" };
            }
        } else if COMPS.contains(&ty) || ty == "GeneratorExp" {
            let own = if ty == "GeneratorExp" { "generator_expression" } else { "comprehension" };
            let first_iter = position(tree, p, "generators", c) == Some(0)
                && gc.is_some_and(|g| tree.node(c, "iter") == Some(g));
            if !first_iter {
                return ScopeAt { node: p, kind: own };
            }
        } else if ty == "TypeAlias" {
            if at(tree, p, "value", c) {
                return ScopeAt { node: p, kind: "type_alias" };
            }
            if at(tree, p, "type_params", c) {
                return ScopeAt { node: p, kind: "type_parameters" };
            }
        } else if TYPE_PARAMS.contains(&ty) {
            if at(tree, p, "bound", c) {
                return ScopeAt { node: p, kind: "type_parameter_bound" };
            }
            if at(tree, p, "default_value", c) {
                return ScopeAt { node: p, kind: "type_parameter_default" };
            }
        }
        gc = Some(c);
        c = p;
    }
    MODULE
}

/// The scope that holds `s`'s own node, the next scope out.
fn outer(tree: &Tree, s: ScopeAt) -> Option<ScopeAt> {
    if s.node == NodeId(0) {
        return None;
    }
    // a definition's type parameter scope holds its function or class scope
    let generic = !tree.list(s.node, "type_params").is_empty();
    if generic && s.kind != "type_parameters" && s.kind != "type_alias" {
        return Some(ScopeAt { node: s.node, kind: "type_parameters" });
    }
    if s.kind == "type_alias" && generic {
        return Some(ScopeAt { node: s.node, kind: "type_parameters" });
    }
    Some(scope_of(tree, s.node))
}

/// The nearest scope at or outside `s` that is no comprehension.
fn no_comprehension(tree: &Tree, s: ScopeAt) -> ScopeAt {
    let mut at_s = s;
    while at_s.kind == "comprehension" || at_s.kind == "generator_expression" {
        match outer(tree, at_s) {
            Some(o) => at_s = o,
            None => return MODULE,
        }
    }
    at_s
}

/// The class whose body holds `n`'s text, for the private-name rewrite: the nearest class `n` is inside the body of.
fn mangling_class(tree: &Tree, n: NodeId) -> Option<String> {
    let mut c = n;
    while let Some(p) = tree.parent(c) {
        if tree.ty(p) == "ClassDef" && at(tree, p, "body", c) {
            return tree.str_of(p, "name").map(str::to_string);
        }
        c = p;
    }
    None
}

/// Whether a name's text is of the private form the language rewrites inside a class: two leading underscores,
/// not two trailing, and no point. THE ONE TEST OF THE FORM: the rewrite below (`mangled`), the binding site's step
/// (resolve.rs) and the import target's maker (imports.rs) each call it, so the two sides cannot part over the form.
pub(super) fn private_form(name: &str) -> bool {
    name.starts_with("__") && !name.ends_with("__") && !name.contains('.')
}

/// The name a private name is rewritten to inside a class (`__x` in class `C` binds `_C__x`).
fn mangled(tree: &Tree, n: NodeId, name: &str) -> String {
    if !private_form(name) {
        return name.to_string();
    }
    match mangling_class(tree, n) {
        Some(cls) => {
            let stripped = cls.trim_start_matches('_');
            if stripped.is_empty() { name.to_string() } else { format!("_{stripped}{name}") }
        }
        None => name.to_string(),
    }
}

/// Whether a pattern matches every subject.
fn irrefutable(tree: &Tree, p: NodeId) -> bool {
    match tree.ty(p) {
        "MatchAs" => match tree.node(p, "pattern") {
            None => true,
            Some(sub) => irrefutable(tree, sub),
        },
        "MatchOr" => tree.list(p, "patterns").iter().any(|a| irrefutable(tree, *a)),
        _ => false,
    }
}

/// Whether the part of `p` that holds `c` (reached from `c`'s child `gc`) is one `p` can complete normally without
/// having run: the classification of every class, the classes not named here having none.
fn skippable(tree: &Tree, p: NodeId, c: NodeId, gc: Option<NodeId>) -> bool {
    match tree.ty(p) {
        "If" | "While" | "IfExp" => at(tree, p, "body", c) || at(tree, p, "orelse", c),
        "For" | "AsyncFor" => at(tree, p, "target", c) || at(tree, p, "body", c) || at(tree, p, "orelse", c),
        "Try" | "TryStar" => at(tree, p, "body", c) || at(tree, p, "handlers", c) || at(tree, p, "orelse", c),
        "With" | "AsyncWith" => {
            at(tree, p, "body", c) || position(tree, p, "items", c).is_some_and(|i| i > 0)
        }
        "Match" => match position(tree, p, "cases", c) {
            Some(i) => {
                let through_pattern = gc.is_some_and(|g| tree.node(c, "pattern") == Some(g));
                let first_irrefutable = i == 0 && tree.node(c, "pattern").is_some_and(|pat| irrefutable(tree, pat));
                !(through_pattern && first_irrefutable)
            }
            None => false,
        },
        "MatchAs" => tree.node(p, "pattern") == Some(c) && !irrefutable(tree, c),
        "MatchClass" => at(tree, p, "patterns", c) || at(tree, p, "kwd_patterns", c),
        "MatchMapping" | "MatchOr" | "MatchSequence" => at(tree, p, "patterns", c),
        "Assert" => at(tree, p, "msg", c),
        "BoolOp" => position(tree, p, "values", c).is_some_and(|i| i > 0),
        "Compare" => position(tree, p, "comparators", c).is_some_and(|i| i > 0),
        "ListComp" | "SetComp" | "GeneratorExp" | "DictComp" => {
            if at(tree, p, "elt", c) || at(tree, p, "key", c) || at(tree, p, "value", c) {
                return true;
            }
            match position(tree, p, "generators", c) {
                Some(0) => !gc.is_some_and(|g| tree.node(c, "iter") == Some(g)),
                Some(_) => true,
                None => false,
            }
        }
        _ => false,
    }
}

/// Whether `n` sits, inside the scope `s`, under a part a construct can complete normally without having run.
fn conditional(tree: &Tree, n: NodeId, s: ScopeAt) -> bool {
    let mut gc: Option<NodeId> = None;
    let mut c = n;
    while c != s.node {
        let p = match tree.parent(c) {
            Some(p) => p,
            None => return false,
        };
        if skippable(tree, p, c, gc) {
            return true;
        }
        gc = Some(c);
        c = p;
    }
    false
}

/// The statement that holds `n`, itself where it is one.
fn statement(tree: &Tree, n: NodeId) -> Option<NodeId> {
    let mut c = Some(n);
    while let Some(x) = c {
        if tree.is(x, &STMTS) {
            return Some(x);
        }
        c = tree.parent(x);
    }
    None
}

/// The construct of a stored or deleted name, by the node that holds it once tuples, lists and starred targets are
/// passed: none where it is no binding form of its own (an annotation without a value, the target of an assignment
/// expression or of a `type` statement, which those forms bind).
fn name_construct(tree: &Tree, n: NodeId) -> Option<&'static str> {
    let mut c = n;
    let mut h = tree.parent(c)?;
    while tree.is(h, &["Tuple", "List", "Starred"]) {
        c = h;
        h = tree.parent(c)?;
    }
    match tree.ty(h) {
        "Assign" if at(tree, h, "targets", c) => Some("assign"),
        "AugAssign" if at(tree, h, "target", c) => Some("augmented_assign"),
        "AnnAssign" if at(tree, h, "target", c) => tree.node(h, "value").map(|_| "annotated_assign"),
        "For" | "AsyncFor" if at(tree, h, "target", c) => Some("for_target"),
        "withitem" if at(tree, h, "optional_vars", c) => Some("with_target"),
        "Delete" if at(tree, h, "targets", c) => Some("delete"),
        "comprehension" if at(tree, h, "target", c) => Some("comprehension_target"),
        "NamedExpr" | "TypeAlias" => None,
        _ => Some("assign"),
    }
}

/// A form before its declarations are applied: node, name as bound and as written, construct, the scope whose text
/// holds it, the scope it binds in before `global` and `nonlocal`, and whether it moved out of a comprehension.
struct Raw {
    node: NodeId,
    name: String,
    written: String,
    construct: &'static str,
    written_in: ScopeAt,
    target: ScopeAt,
    moved: bool,
    decorated: bool,
}

/// The binding forms a node is: none, one, or one for each binding an import statement's name makes.
fn raw_forms(tree: &Tree, n: NodeId, package_init: bool) -> Vec<Raw> {
    let mut out = Vec::new();
    let mut push = |name: &str, construct: &'static str, decorated: bool| {
        let written_in = scope_of(tree, n);
        let (target, moved) = if construct == "named_expression" {
            let t = no_comprehension(tree, written_in);
            (t, t != written_in)
        } else {
            (written_in, false)
        };
        out.push(Raw {
            node: n,
            name: mangled(tree, n, name),
            written: name.to_string(),
            construct,
            written_in,
            target,
            moved,
            decorated,
        });
    };
    match tree.ty(n) {
        "Name" => {
            let stored = tree.node(n, "ctx").is_some_and(|c| tree.is(c, &["Store", "Del"]));
            if stored {
                if let (Some(id), Some(construct)) = (tree.str_of(n, "id"), name_construct(tree, n)) {
                    push(id, construct, false);
                }
            }
        }
        "NamedExpr" => {
            if let Some(id) = tree.node(n, "target").and_then(|t| tree.str_of(t, "id")) {
                push(id, "named_expression", false);
            }
        }
        "FunctionDef" | "AsyncFunctionDef" | "ClassDef" => {
            let construct = if tree.ty(n) == "ClassDef" { "class_def" } else { "function_def" };
            let decorated = !tree.list(n, "decorator_list").is_empty();
            if let Some(id) = tree.str_of(n, "name") {
                push(id, construct, decorated);
            }
        }
        "arg" => {
            if tree.parent(n).is_some_and(|p| tree.ty(p) == "arguments") {
                if let Some(id) = tree.str_of(n, "arg") {
                    push(id, "parameter", false);
                }
            }
        }
        "alias" => {
            let holder = tree.parent(n).map(|p| tree.ty(p));
            let name = tree.str_of(n, "name");
            let asname = tree.str_of(n, "asname");
            match (holder, name, asname) {
                (Some("Import"), _, Some(a)) => push(a, "import", false),
                (Some("Import"), Some(m), None) => match m.split_once('.') {
                    Some((head, _)) => push(head, "import_dotted_head", false),
                    None => push(m, "import", false),
                },
                (Some("ImportFrom"), Some("*"), _) => {}
                (Some("ImportFrom"), _, Some(a)) => push(a, "import_from", false),
                (Some("ImportFrom"), Some(m), None) => push(m, "import_from", false),
                _ => {}
            }
        }
        "ImportFrom" => {
            // an import in a package's initialiser of a submodule of that package binds the submodule's first
            // part in the initialiser's module scope; one spelling is written so, the from-form one level up at
            // the module scope, one fact per import statement of its own text; for every other spelling that
            // binds no such name itself, the second run writes the gap of a submodule bound; and where the first
            // part meets no read source file, for this spelling too, the second run writes the gap of a side
            // binding unread, so that no such binding is known (bindings.rs, `own_submodule_imports` below)
            let own_package = matches!(tree.scalar(n, "level"), Some(Value::Int(l)) if l == "1");
            if package_init && own_package && scope_of(tree, n) == MODULE {
                if let Some(first) = tree.str_of(n, "module").and_then(|m| m.split('.').next()) {
                    push(first, "import_submodule_side", false);
                }
            }
        }
        "ExceptHandler" => {
            if let Some(id) = tree.str_of(n, "name") {
                push(id, "except_name", false);
            }
        }
        "MatchAs" => {
            if let Some(id) = tree.str_of(n, "name") {
                push(id, "match_capture", false);
            }
        }
        "MatchStar" => {
            if let Some(id) = tree.str_of(n, "name") {
                push(id, "match_star", false);
            }
        }
        "MatchMapping" => {
            if let Some(id) = tree.str_of(n, "rest") {
                push(id, "match_rest", false);
            }
        }
        "TypeVar" | "ParamSpec" | "TypeVarTuple" => {
            if let Some(id) = tree.str_of(n, "name") {
                push(id, "type_parameter", false);
            }
        }
        "TypeAlias" => {
            if let Some(id) = tree.node(n, "name").and_then(|t| tree.str_of(t, "id")) {
                push(id, "type_alias", false);
            }
        }
        _ => {}
    }
    out
}

/// The names a `global` or `nonlocal` statement declares at each scope, as rewritten there.
fn declared(tree: &Tree, all: &[NodeId], class: &str) -> Vec<(ScopeAt, String)> {
    all.iter()
        .filter(|n| tree.ty(**n) == class)
        .flat_map(|n| {
            let s = scope_of(tree, *n);
            tree.strs(*n, "names").into_iter().map(move |name| (s, mangled(tree, *n, name))).collect::<Vec<_>>()
        })
        .collect()
}

/// Every binding form of the tree, in the order of its nodes (each node before its children, children in field
/// order). `package_init` says the file is a package's initialiser by its path's last part.
pub fn binding_forms(tree: &Tree, package_init: bool) -> Vec<Form> {
    let all = nodes(tree);
    let raws: Vec<Raw> = all.iter().flat_map(|n| raw_forms(tree, *n, package_init)).collect();
    let globals = declared(tree, &all, "Global");
    let nonlocals = declared(tree, &all, "Nonlocal");
    let is_global = |s: ScopeAt, name: &str| s != MODULE && globals.iter().any(|(g, n)| *g == s && n == name);
    let is_nonlocal = |s: ScopeAt, name: &str| nonlocals.iter().any(|(g, n)| *g == s && n == name);
    // a function scope binds a name of its own where a form of it stands there undeclared
    let binds_own = |s: ScopeAt, name: &str| {
        raws.iter().any(|r| r.target == s && r.name == name) && !is_global(s, name) && !is_nonlocal(s, name)
    };
    let nonlocal_home = |from: ScopeAt, name: &str| -> ScopeAt {
        let mut at_s = from;
        while let Some(o) = outer(tree, at_s) {
            at_s = o;
            if (at_s.kind == "function" || at_s.kind == "lambda") && binds_own(at_s, name) {
                return at_s;
            }
        }
        from
    };
    raws.iter()
        .map(|r| {
            let (scope, via) = if is_global(r.target, &r.name) {
                (MODULE, "global")
            } else if is_nonlocal(r.target, &r.name) {
                (nonlocal_home(r.target, &r.name), "nonlocal")
            } else if r.moved {
                (r.target, "comprehension_assignment")
            } else {
                (r.target, "direct")
            };
            let in_conditional = r.construct == "match_rest" || conditional(tree, r.node, scope);
            Form {
                node: r.node,
                name: r.name.clone(),
                written: r.written.clone(),
                construct: r.construct,
                scope,
                written_in: r.written_in,
                via,
                statement: statement(tree, r.node),
                decorated: r.decorated,
                in_conditional,
            }
        })
        .collect()
}

/// The star imports of the tree: each import-from whose one name is `*`, with the scope it stands in.
pub fn star_imports(tree: &Tree) -> Vec<(NodeId, ScopeAt)> {
    nodes(tree)
        .into_iter()
        .filter(|n| tree.ty(*n) == "ImportFrom" && tree.list(*n, "names").iter().any(|a| tree.str_of(*a, "name") == Some("*")))
        .map(|n| (n, scope_of(tree, n)))
        .collect()
}

/// The imports of a package's initialiser that name a submodule of that package, in the order of the tree's nodes:
/// each import statement with the first part of the module's name below the package and whether the one spelling
/// that writes that part's side binding (the from-form one level up at the module scope, above) is this statement.
/// The package's own submodule is named by the from-form one level up (any scope of the file), or in the absolute
/// form by the package's module name `package` and a point (either import form). A name of more parts gives its
/// first part alone. The statement's own names are not listed here: they bind as the forms above say.
pub fn own_submodule_imports(tree: &Tree, package: Option<&str>) -> Vec<(NodeId, String, bool)> {
    let below = |m: &str| -> Option<String> {
        let rest = m.strip_prefix(package?)?.strip_prefix('.')?;
        rest.split('.').next().filter(|f| !f.is_empty()).map(str::to_string)
    };
    let mut out = Vec::new();
    for n in nodes(tree) {
        match tree.ty(n) {
            "ImportFrom" => {
                let module = tree.str_of(n, "module");
                let first = match tree.scalar(n, "level") {
                    Some(Value::Int(l)) if l == "1" => module.and_then(|m| m.split('.').next()).map(str::to_string),
                    Some(Value::Int(l)) if l == "0" => module.and_then(below),
                    _ => None,
                };
                if let Some(first) = first {
                    let side = matches!(tree.scalar(n, "level"), Some(Value::Int(l)) if l == "1") && scope_of(tree, n) == MODULE;
                    out.push((n, first, side));
                }
            }
            "Import" => {
                for a in tree.list(n, "names") {
                    if let Some(first) = tree.str_of(a, "name").and_then(below) {
                        if !out.iter().any(|(s, f, _)| *s == n && *f == first) {
                            out.push((n, first, false));
                        }
                    }
                }
            }
            _ => {}
        }
    }
    out
}
