//! Source forms whose evaluation cannot load an unlisted module in the route census.

use std::collections::{BTreeMap, BTreeSet};

use super::super::{modules, node_index};
use super::mentions;
use crate::json::Value;
use crate::k2::{NodeId, Tree};
use crate::trunk::step::{self, Handed, Status};

struct Binding<'a> {
    path: &'a str,
    node: u32,
    construct: &'a str,
}

struct Site<'a> {
    binding: &'a str,
    target: &'a str,
    qualified: Option<&'a str>,
}

pub(super) struct Forms<'a> {
    bindings: BTreeMap<String, Binding<'a>>,
    sites: BTreeMap<(&'a str, u32), Site<'a>>,
    modules: BTreeMap<&'a str, &'a str>,
    explicit_module_names: BTreeSet<&'a str>,
}

impl<'a> Forms<'a> {
    pub(super) fn new(given: &Handed<'a>) -> Option<Self> {
        let binding_fields = modules::operands(given.kinds, "syn.binding")?;
        let site_fields = modules::operands(given.kinds, "syn.binding_site")?;
        let module_fields = modules::operands(given.kinds, "pysyn.module_name")?;
        let mut bindings = BTreeMap::new();
        let mut sites = BTreeMap::new();
        let mut modules = BTreeMap::new();
        let mut explicit_module_names = BTreeSet::new();
        for row in given.made.iter().filter(|f| f.status == Status::Known) {
            let fields = match row.kind.as_str() {
                "syn.binding" => &binding_fields,
                "syn.binding_site" => &site_fields,
                "pysyn.module_name" => &module_fields,
                _ => continue,
            };
            let read = |name| {
                row.values
                    .get(fields.iter().position(|field| *field == name)?)
            };
            let text = |name| read(name).and_then(Value::as_str);
            if row.kind == "pysyn.module_name" {
                if modules.insert(text("module")?, text("path")?).is_some() {
                    return None;
                }
            } else if row.kind == "syn.binding" {
                let path = text("path")?;
                let node = number(read("node")?)?;
                let construct = text("construct")?;
                let id = step::fact_id(
                    given.kinds,
                    &row.kind,
                    &[read("path")?.clone(), read("node")?.clone()],
                )
                .ok()?;
                if bindings
                    .insert(
                        id,
                        Binding {
                            path,
                            node,
                            construct,
                        },
                    )
                    .is_some()
                {
                    return None;
                }
                if text("name") == Some("__name__") {
                    explicit_module_names.insert(path);
                }
            } else if let (Some(binding), Some(target), Some(Value::Bool(false)), Some(1)) = (
                text("site"),
                text("target"),
                read("falls_through"),
                read("sites").and_then(number),
            ) {
                let key = (text("path")?, number(read("node")?)?);
                if sites
                    .insert(
                        key,
                        Site {
                            binding,
                            target,
                            qualified: text("qualified"),
                        },
                    )
                    .is_some()
                {
                    return None;
                }
            }
        }
        Some(Self {
            bindings,
            sites,
            modules,
            explicit_module_names,
        })
    }

    pub(super) fn closed_module(
        &self,
        tree: &Tree,
        path: &str,
        used: &mut BTreeSet<&'static str>,
        edge_count: usize,
    ) -> bool {
        let Some(index) = node_index::number(tree) else {
            return false;
        };
        let reverse = index
            .iter()
            .map(|(raw, pre)| (*pre, NodeId(*raw)))
            .collect();
        let frame = Frame {
            tree,
            path,
            index,
            reverse,
            facts: self,
        };
        let mut imports = 0;
        for n in tree.walk(NodeId(0)) {
            match tree.ty(n) {
                "Import" | "ImportFrom" => {
                    if let Some(module) = tree.str_of(n, "module") {
                        mentions(module, used);
                    }
                    let names = tree.list(n, "names");
                    imports += names.len();
                    for alias in names {
                        let Some(name) = tree.str_of(alias, "name") else {
                            return false;
                        };
                        // ImportFrom can execute a package's lazy attribute or
                        // submodule loader even when the resulting name is unused.
                        let stock_export = match tree.str_of(n, "module") {
                            Some("flask") => matches!(name, "Flask" | "Blueprint"),
                            Some("django.urls") => matches!(name, "path" | "re_path" | "include"),
                            Some("django.http") => name == "HttpResponse",
                            _ => true,
                        };
                        if name == "*" || !stock_export {
                            return false;
                        }
                        mentions(name, used);
                    }
                }
                "Constant" => {
                    if let Some(s) = tree.str_of(n, "value") {
                        mentions(s, used);
                    }
                }
                "FunctionDef" if !frame.plain_definition(n) => return false,
                "Call" => {
                    if !frame.call(n) {
                        return false;
                    }
                    if let Some(path) = frame.included_module(n) {
                        mentions(path, used);
                    }
                }
                "Attribute" if !frame.callee_attribute(n) => return false,
                "Assign"
                    if !tree.list(n, "targets").iter().all(|&target| {
                        tree.ty(target) == "Name" && ordinary_name(tree, target)
                    }) =>
                {
                    return false;
                }
                "If" if !tree
                    .node(n, "test")
                    .is_some_and(|test| frame.inert(test, 0)) =>
                {
                    return false;
                }
                "Compare"
                    if !tree.node(n, "left").is_some_and(|x| frame.inert(x, 0))
                        || !tree
                            .list(n, "comparators")
                            .iter()
                            .all(|&x| frame.inert(x, 0)) =>
                {
                    return false;
                }
                "Dict"
                    if !tree
                        .list_holes(n, "keys")
                        .iter()
                        .all(|key| key.is_some_and(|key| frame.scalar(key, 0))) =>
                {
                    return false;
                }
                "Name" if !ordinary_name(tree, n) => return false,
                "Module" | "alias" | "Assign" | "Load" | "Store" | "Return" | "Expr"
                | "Attribute" | "FunctionDef" | "arguments" | "arg" | "keyword" | "Pass"
                | "List" | "Tuple" | "Dict" | "If" | "Compare" | "Eq" | "NotEq" | "Is"
                | "IsNot" | "Not" | "UnaryOp" | "type_ignore" | "TypeIgnore" => {
                    if tree.ty(n) == "UnaryOp" && !frame.inert(n, 0) {
                        return false;
                    }
                }
                _ => return false,
            }
        }
        imports == edge_count
    }
}

fn number(value: &Value) -> Option<u32> {
    match value {
        Value::Int(n) => n.parse().ok(),
        _ => None,
    }
}

fn ordinary_name(tree: &Tree, n: NodeId) -> bool {
    tree.str_of(n, "id").is_some_and(|name| {
        !name.starts_with("__") || (name == "__name__" && tree.ctx(n) == "Load")
    })
}

struct Frame<'a, 'f> {
    tree: &'a Tree,
    path: &'a str,
    index: BTreeMap<u32, u32>,
    reverse: BTreeMap<u32, NodeId>,
    facts: &'f Forms<'f>,
}

impl Frame<'_, '_> {
    fn site(&self, n: NodeId) -> Option<&Site<'_>> {
        self.facts.sites.get(&(self.path, *self.index.get(&n.0)?))
    }

    fn direct_module_child(&self, n: NodeId) -> bool {
        self.tree
            .parent(n)
            .is_some_and(|p| self.tree.ty(p) == "Module")
    }

    fn prior_binding(&self, n: NodeId) -> Option<(&Binding<'_>, NodeId)> {
        let site = self.site(n)?;
        let binding = self.facts.bindings.get(site.binding)?;
        if binding.path != self.path {
            return None;
        }
        let at = *self.reverse.get(&binding.node)?;
        (self.tree.pos(at)? < self.tree.pos(n)?).then_some((binding, at))
    }

    fn module_assignment(&self, n: NodeId) -> Option<NodeId> {
        let (binding, target) = self.prior_binding(n)?;
        let stmt = self.tree.parent(target)?;
        if binding.construct != "assign"
            || self.tree.ty(stmt) != "Assign"
            || !self.direct_module_child(stmt)
            || !matches!(self.tree.list(stmt, "targets").as_slice(), [only] if *only == target)
        {
            return None;
        }
        self.tree.node(stmt, "value")
    }

    fn module_name(&self, n: NodeId) -> bool {
        // This implicit loader value is only read from a module whose syntax
        // has no store or explicit binding of that name.
        self.tree.ty(n) == "Name"
            && self.tree.str_of(n, "id") == Some("__name__")
            && !self.facts.explicit_module_names.contains(self.path)
    }

    fn scalar(&self, n: NodeId, depth: usize) -> bool {
        if depth >= 32 {
            return false;
        }
        match self.tree.ty(n) {
            "Constant" => matches!(
                self.tree.scalar(n, "value"),
                Some(Value::Bool(_) | Value::Str(_) | Value::Int(_) | Value::Null)
            ),
            "Name" => {
                self.module_name(n)
                    || self
                        .module_assignment(n)
                        .is_some_and(|v| self.scalar(v, depth + 1))
            }
            _ => false,
        }
    }

    fn inert(&self, n: NodeId, depth: usize) -> bool {
        if depth >= 32 {
            return false;
        }
        let next = depth + 1;
        match self.tree.ty(n) {
            "List" | "Tuple" => self
                .tree
                .list(n, "elts")
                .iter()
                .all(|&v| self.inert(v, next)),
            "Dict" => {
                self.tree
                    .list_holes(n, "keys")
                    .iter()
                    .all(|key| key.is_some_and(|key| self.scalar(key, next)))
                    && self
                        .tree
                        .list(n, "values")
                        .iter()
                        .all(|&v| self.inert(v, next))
            }
            "Compare" => {
                self.tree
                    .node(n, "left")
                    .is_some_and(|v| self.inert(v, next))
                    && self
                        .tree
                        .list(n, "comparators")
                        .iter()
                        .all(|&v| self.inert(v, next))
            }
            "UnaryOp" => {
                self.tree
                    .node(n, "op")
                    .is_some_and(|op| self.tree.ty(op) == "Not")
                    && self
                        .tree
                        .node(n, "operand")
                        .is_some_and(|v| self.inert(v, next))
            }
            "Name" => {
                self.module_name(n)
                    || self
                        .module_assignment(n)
                        .is_some_and(|v| self.inert(v, next))
            }
            _ => self.scalar(n, depth),
        }
    }

    fn plain_definition(&self, n: NodeId) -> bool {
        // Evaluating a default or annotation at definition time is a separate
        // form. The supported local functions bind ordinary parameters.
        let Some(args) = self.tree.node(n, "args") else {
            return false;
        };
        self.tree.node(n, "returns").is_none()
            && self.tree.list(n, "type_params").is_empty()
            && self.tree.list(args, "defaults").is_empty()
            && self
                .tree
                .list_holes(args, "kw_defaults")
                .iter()
                .all(Option::is_none)
            && self
                .tree
                .kids(args)
                .iter()
                .all(|&arg| self.tree.node(arg, "annotation").is_none())
            && self
                .tree
                .list(n, "decorator_list")
                .iter()
                .all(|&d| self.registration(d))
    }

    fn local_function(&self, n: NodeId) -> bool {
        self.tree.ty(n) == "Name"
            && self.prior_binding(n).is_some_and(|(binding, def)| {
                binding.construct == "function_def"
                    && self.tree.ty(def) == "FunctionDef"
                    && self.direct_module_child(def)
                    && self.tree.list(def, "decorator_list").is_empty()
                    && self.plain_definition(def)
            })
    }

    fn stock(&self, n: NodeId) -> Option<String> {
        let site = self.site(n)?;
        let (binding, alias) = self.prior_binding(n)?;
        let import = self.tree.parent(alias)?;
        if site.target != "outside_input"
            || self.tree.ty(alias) != "alias"
            || !self.direct_module_child(import)
        {
            return None;
        }
        let qualified = site.qualified?;
        match (self.tree.ty(n), binding.construct, self.tree.ty(import)) {
            ("Name", "import_from", "ImportFrom") => Some(qualified.to_string()),
            ("Attribute", "import", "Import") => {
                let base = self.tree.node(n, "value")?;
                (self.tree.ty(base) == "Name").then_some(())?;
                Some(format!("{qualified}.{}", self.tree.str_of(n, "attr")?))
            }
            _ => None,
        }
    }

    fn constructor(&self, n: NodeId) -> Option<&'static str> {
        if self.tree.ty(n) != "Call" || !self.tree.list(n, "keywords").is_empty() {
            return None;
        }
        let args = self.tree.list(n, "args");
        match (
            self.stock(self.tree.node(n, "func")?)?.as_str(),
            args.as_slice(),
        ) {
            ("flask.Flask", [module]) if self.module_name(*module) => Some("Flask"),
            ("flask.Blueprint", [name, module])
                if self.tree.ty(*name) == "Constant"
                    && self.tree.str_of(*name, "value").is_some()
                    && self.module_name(*module) =>
            {
                Some("Blueprint")
            }
            _ => None,
        }
    }

    fn registration(&self, n: NodeId) -> bool {
        if self.tree.ty(n) != "Call" {
            return false;
        }
        let Some(def) = self.tree.parent(n) else {
            return false;
        };
        let Some(callee) = self.tree.node(n, "func") else {
            return false;
        };
        self.tree.ty(def) == "FunctionDef"
            && self.direct_module_child(def)
            && self.tree.list(def, "decorator_list").contains(&n)
            && self.tree.ty(callee) == "Attribute"
            && matches!(
                self.tree.str_of(callee, "attr"),
                Some("get" | "post" | "put" | "delete" | "patch" | "route")
            )
            && self
                .tree
                .node(callee, "value")
                .is_some_and(|base| self.tree.ty(base) == "Name")
            && self
                .module_assignment(callee)
                .and_then(|v| self.constructor(v))
                .is_some()
            && matches!(self.tree.list(n, "args").as_slice(), [rule] if self.tree.ty(*rule) == "Constant" && self.tree.str_of(*rule, "value").is_some())
            && self.tree.list(n, "keywords").iter().all(|&keyword| {
                matches!(
                    self.tree.str_of(keyword, "arg"),
                    Some("methods" | "endpoint" | "strict_slashes" | "provide_automatic_options")
                ) && self
                    .tree
                    .node(keyword, "value")
                    .is_some_and(|v| self.inert(v, 0))
            })
    }

    fn callee_attribute(&self, n: NodeId) -> bool {
        self.tree.parent(n).is_some_and(|call| {
            self.tree.ty(call) == "Call"
                && self.tree.node(call, "func") == Some(n)
                && self.call(call)
        })
    }

    fn included_module(&self, n: NodeId) -> Option<&str> {
        let args = self.tree.list(n, "args");
        let [module] = args.as_slice() else {
            return None;
        };
        if self.tree.ty(n) != "Call"
            || !self.tree.list(n, "keywords").is_empty()
            || self.tree.ty(*module) != "Constant"
            || self.stock(self.tree.node(n, "func")?)?.as_str() != "django.urls.include"
        {
            return None;
        }
        let name = self.tree.str_of(*module, "value")?;
        self.facts.modules.get(name).copied()
    }

    fn call(&self, n: NodeId) -> bool {
        if self.constructor(n).is_some() || self.registration(n) {
            return true;
        }
        let Some(callee) = self.tree.node(n, "func") else {
            return false;
        };
        let args = self.tree.list(n, "args");
        let plain_keywords = self.tree.list(n, "keywords").iter().all(|&keyword| {
            self.tree.str_of(keyword, "arg").is_some()
                && self
                    .tree
                    .node(keyword, "value")
                    .is_some_and(|v| self.inert(v, 0))
        });
        if !plain_keywords {
            return false;
        }
        match self.stock(callee).as_deref() {
            Some("django.urls.include") => self.included_module(n).is_some(),
            Some("django.urls.path" | "django.urls.re_path") => {
                let [pattern, handler, rest @ ..] = args.as_slice() else {
                    return false;
                };
                self.tree.ty(*pattern) == "Constant"
                    && self.tree.str_of(*pattern, "value").is_some()
                    && (self.local_function(*handler) || self.included_module(*handler).is_some())
                    && rest.iter().all(|&v| self.inert(v, 0))
            }
            Some("django.http.HttpResponse") => args.iter().all(|&v| self.inert(v, 0)),
            None => self.local_function(callee) && args.iter().all(|&v| self.inert(v, 0)),
            _ => false,
        }
    }
}
