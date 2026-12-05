//! import.identity, the tree-only part: a module's own top-level import table, a dotted name resolved through it, and
//! LIBRARY-REACH (b)'s dynamic-reach test. Ported from assure/checkers/identity/adapters/python_fastapi/guard_denial.py
//! (blob 4831954a, the same at 668d7a3e and 343cd51a). No K2 projection leaf judges these and the artifact does not
//! carry them; their interface is frozen here for the reader that consumes them.

use super::{NodeId, PyDict, Tree};

/// guard_denial.py:171 `_REACH`.
const REACH: [&str; 6] = ["exec", "eval", "compile", "__import__", "builtins", "__builtins__"];

/// `a.name.split(".")[0]`.
fn head(name: &str) -> &str {
    name.split('.').next().unwrap_or("")
}

/// guard_denial.py:174-185 `_module_imports(tree)`: {local name: dotted target} of the Module's own top-level imports.
/// `import a.b` binds `a` to `a`, `import a.b as x` binds `x` to `a.b`, and an absolute `from a import b as c` binds `c`
/// to `a.b`. A relative `from` import, or one with no module, adds nothing.
pub fn module_imports(t: &Tree) -> PyDict<String, String> {
    let mut out = PyDict::new();
    for st in t.list(NodeId(0), "body") {
        match t.ty(st) {
            "Import" => {
                for a in t.list(st, "names") {
                    let name = t.str_of(a, "name").unwrap_or("");
                    match t.str_of(a, "asname").filter(|x| !x.is_empty()) {
                        Some(asname) => out.insert(asname.to_string(), name.to_string()),
                        None => out.insert(head(name).to_string(), head(name).to_string()),
                    }
                }
            }
            "ImportFrom" => {
                let level = match t.scalar(st, "level") {
                    Some(crate::json::Value::Int(s)) => s != "0",
                    _ => false,
                };
                let module = t.str_of(st, "module").unwrap_or("");
                if level || module.is_empty() {
                    continue;
                }
                for a in t.list(st, "names") {
                    let name = t.str_of(a, "name").unwrap_or("");
                    let local = t.str_of(a, "asname").filter(|x| !x.is_empty()).unwrap_or(name);
                    out.insert(local.to_string(), format!("{module}.{name}"));
                }
            }
            _ => {}
        }
    }
    out
}

/// guard_denial.py:188-195 `_dotted(node, imports)`: a Name, or an Attribute chain rooted at a Name, whose root is a
/// local of `imports`, as its dotted target followed by the attributes; None otherwise.
pub fn dotted(t: &Tree, node: NodeId, imports: &PyDict<String, String>) -> Option<String> {
    let mut attrs: Vec<&str> = Vec::new();
    let mut cur = node;
    while t.ty(cur) == "Attribute" {
        attrs.push(t.str_of(cur, "attr").unwrap_or(""));
        cur = t.node(cur, "value")?;
    }
    if t.ty(cur) != "Name" {
        return None;
    }
    let target = imports.get(&t.str_of(cur, "id").unwrap_or("").to_string())?;
    let mut parts = vec![target.as_str()];
    parts.extend(attrs.iter().rev());
    Some(parts.join("."))
}

/// guard_denial.py:215-236 `_dynamic_reach(tree)`, LIBRARY-REACH (b): the module loads exec, eval, compile,
/// __import__, builtins or __builtins__ by name, imports builtins, reads `sys.modules` through its own imports, or loads
/// anything under `importlib` other than a call `importlib.import_module("<literal str>")` with exactly that one
/// positional argument and no keyword.
pub fn dynamic_reach(t: &Tree) -> bool {
    let imports = module_imports(t);
    let load = |x: NodeId| t.node(x, "ctx").map(|c| t.ty(c)) == Some("Load");
    for x in t.walk(NodeId(0)) {
        let ty = t.ty(x);
        if ty == "Name" && REACH.contains(&t.str_of(x, "id").unwrap_or("")) && load(x) {
            return true;
        }
        if ty == "Import" || ty == "ImportFrom" {
            let from = if ty == "ImportFrom" { Some(t.str_of(x, "module").unwrap_or("")) } else { None };
            if t.list(x, "names").into_iter().any(|a| head(from.unwrap_or_else(|| t.str_of(a, "name").unwrap_or(""))) == "builtins") {
                return true;
            }
        }
        if ty == "Attribute"
            && t.str_of(x, "attr") == Some("modules")
            && t.node(x, "value").and_then(|v| dotted(t, v, &imports)).as_deref() == Some("sys")
        {
            return true;
        }
        if (ty == "Name" || ty == "Attribute") && load(x) {
            let name = dotted(t, x, &imports);
            let parent = t.parent(x);
            if head(name.as_deref().unwrap_or("")) == "importlib" && parent.map(|p| t.ty(p)) != Some("Attribute") {
                let literal_call = name.as_deref() == Some("importlib.import_module")
                    && parent.is_some_and(|call| {
                        let args = t.list(call, "args");
                        t.ty(call) == "Call"
                            && t.node(call, "func") == Some(x)
                            && args.len() == 1
                            && t.list(call, "keywords").is_empty()
                            && t.ty(args[0]) == "Constant"
                            && matches!(t.scalar(args[0], "value"), Some(crate::json::Value::Str(_)))
                    });
                if !literal_call {
                    return true;
                }
            }
        }
    }
    false
}
