//! Verify initialization of a local module used only as an ordinary binding.
//! Every edge uses the import maker's exact site and unique known file outcome.
use super::{Ctx, PyInput};
use crate::k2::{NodeId, Tree};
use crate::trunk::step::Status;
use std::collections::{BTreeMap, BTreeSet};

#[derive(Default)]
pub(super) struct Checked {
    files: BTreeMap<String, Option<BTreeSet<String>>>,
}

impl Checked {
    fn target<'a>(cx: &Ctx<'a>, site: &str, at: i64, module: &str) -> Option<&'a str> {
        // A dotted module or package may execute one or more parent initializers.
        if module.contains('.') {
            return None;
        }
        let x = &cx.x;
        let mut rows = x
            .of("syn.import_target")
            .iter()
            .filter(|(_, r)| x.s(r, "site_path") == Some(site) && x.i(r, "node") == Some(at));
        let (_, r) = rows.next()?;
        if rows.next().is_some()
            || r.status != Status::Known
            || x.s(r, "module") != Some(module)
            || x.b(r, "outside_input") != Some(false)
        {
            return None;
        }
        let path = x.s(r, "path")?;
        (path.rsplit('/').next()? == format!("{module}.py")).then_some(path)
    }

    pub(super) fn imported(
        &mut self,
        cx: &Ctx,
        p: &PyInput,
        site: &str,
        at: i64,
        module: &str,
        member: Option<&str>,
    ) -> Option<()> {
        let path = Self::target(cx, site, at, module)?;
        if !self.files.contains_key(path) {
            if self.files.len() >= 64 {
                return None;
            }
            self.files.insert(path.to_string(), None); // visible to recursive imports
            let exports = self.exports(cx, p, path)?;
            self.files.insert(path.to_string(), Some(exports));
        }
        let names = self.files.get(path)?.as_ref()?;
        member.is_none_or(|s| names.contains(s)).then_some(())
    }

    fn exports(&mut self, cx: &Ctx, p: &PyInput, path: &str) -> Option<BTreeSet<String>> {
        let t = p
            .loaded
            .arenas
            .get(p.loaded.view.trees.get(&path.to_owned())?)?;
        let index = crate::pysyn::node_index::number(t)?;
        let mut names = BTreeSet::new();
        for st in t.list(NodeId(0), "body") {
            match t.ty(st) {
                "Pass" => continue,
                "Expr" if t.node(st, "value").is_some_and(|v| t.ty(v) == "Constant") => continue,
                "FunctionDef" if plain_definition(t, st) => {
                    names.insert(t.str_of(st, "name")?.to_owned());
                }
                "Assign" => {
                    let targets = t.list(st, "targets");
                    let &[target] = targets.as_slice() else {
                        return None;
                    };
                    let name = t.str_of(target, "id")?;
                    let value = t.node(st, "value")?;
                    if t.ty(target) != "Name" || name.starts_with("__") || !literal(t, value) {
                        return None;
                    }
                    names.insert(name.to_owned());
                }
                "Import" | "ImportFrom" => {
                    let from = t.ty(st) == "ImportFrom";
                    if from
                        && !matches!(t.scalar(st,"level"),Some(crate::json::Value::Int(i)) if i == "0")
                    {
                        return None;
                    }
                    for alias in t.list(st, "names") {
                        let name = t.str_of(alias, "name")?;
                        let module = if from { t.str_of(st, "module")? } else { name };
                        if name == "*" {
                            return None;
                        }
                        self.imported(
                            cx,
                            p,
                            path,
                            i64::from(*index.get(&alias.0)?),
                            module,
                            from.then_some(name),
                        )?;
                        names.insert(t.str_of(alias, "asname").unwrap_or(name).to_owned());
                    }
                }
                _ => return None,
            }
        }
        Some(names)
    }
}

fn plain_definition(t: &Tree, st: NodeId) -> bool {
    t.list(st, "decorator_list").is_empty()
        && t.list(st, "type_params").is_empty()
        && t.node(st, "args").is_some_and(|a| {
            t.list(a, "defaults")
                .into_iter()
                .chain(t.list(a, "kw_defaults"))
                .all(|v| literal(t, v))
        })
}

fn literal(t: &Tree, v: NodeId) -> bool {
    match t.ty(v) {
        "Constant" => true,
        "Tuple" | "List" => t.list(v, "elts").iter().all(|&n| t.ty(n) == "Constant"),
        "Dict" => {
            t.list_holes(v, "keys")
                .iter()
                .all(|k| k.is_some_and(|n| t.ty(n) == "Constant" && t.str_of(n, "value").is_some()))
                && t.list(v, "values").iter().all(|&n| t.ty(n) == "Constant")
        }
        _ => false,
    }
}
