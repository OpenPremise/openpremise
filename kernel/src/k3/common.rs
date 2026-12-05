//! Small shared pieces of the port: the old core's constants (x:22-29, x:1648-1649, x:8149-8152, x:8612,
//! x:381-383, x:7588), node-class tests, `pipeline.refusal` (pipeline.py:49-58) and the string idioms the old core
//! leans on (`rsplit(".", 1)`, `rpartition(".")`, `split(".")[-1]`).

use super::py;
use super::view::K3View;
use super::{DeclKey, K3Result, NodeKey, PyAtom, Refusal};
use crate::k2::{NodeId, Tree};

/// `_HTTP_METHODS` x:25.
pub(super) const HTTP_METHODS: [&str; 8] = ["get", "post", "put", "delete", "patch", "options", "head", "trace"];

/// `REGISTRATION_FORMS` x:22 (the registration vocabulary of the 126 K3-owned P0-9 rows).
pub(super) const REGISTRATION_FORMS: [&str; 4] = ["route_decorator", "api_route_decorator", "add_api_route", "include_router"];

/// `_UNKNOWN_REGISTRATION_ATTRS` x:29.
pub(super) const UNKNOWN_REGISTRATION_ATTRS: [&str; 3] = ["add_route", "route", "add_api_websocket_route"];

/// `_FRAMEWORK_CTORS` x:8151-8152.
pub(crate) const FRAMEWORK_CTORS: [&str; 6] = [
    "fastapi.APIRouter",
    "fastapi.FastAPI",
    "fastapi.routing.APIRouter",
    "fastapi.applications.FastAPI",
    "starlette.routing.Router",
    "starlette.applications.Starlette",
];

/// `_FASTAPI_MARKERS` x:8149-8150.
pub(super) const FASTAPI_MARKERS: [&str; 6] = [
    "fastapi.Depends",
    "fastapi.Security",
    "fastapi.params.Depends",
    "fastapi.params.Security",
    "fastapi.param_functions.Depends",
    "fastapi.param_functions.Security",
];

/// `_FACTORY_RETURN_KEYWORDS` x:381-383.
pub(super) const FACTORY_RETURN_KEYWORDS: [&str; 14] = [
    "title",
    "summary",
    "description",
    "version",
    "terms_of_service",
    "contact",
    "license_info",
    "openapi_tags",
    "docs_url",
    "redoc_url",
    "openapi_url",
    "root_path",
    "debug",
    "dependencies",
];

/// `_PURE_FACTORY_DECORATORS` x:8612.
pub(super) const PURE_FACTORY_DECORATORS: [&str; 2] = ["functools.lru_cache", "functools.cache"];

/// `_LIBRARY_IMPORT` x:7588.
pub(super) const LIBRARY_IMPORT: [(&str, &str); 3] =
    [("djangorestframework", "rest_framework"), ("pyjwt", "jwt"), ("python-jose", "jose")];

pub(super) const FUNCS: [&str; 2] = ["FunctionDef", "AsyncFunctionDef"];

/// `attr in set(_HTTP_METHODS) | {"api_route"}`.
pub(super) fn route_attr(attr: &str) -> bool {
    HTTP_METHODS.contains(&attr) || attr == "api_route"
}

/// `_ATTR_FORM` x:1648-1649.
pub(super) fn attr_form(attr: &str) -> Option<&'static str> {
    match attr {
        a if HTTP_METHODS.contains(&a) => Some("route_decorator"),
        "api_route" => Some("api_route_decorator"),
        "add_api_route" => Some("add_api_route"),
        "include_router" => Some("include_router"),
        _ => None,
    }
}

/// `s.split(".")[-1]`.
pub(super) fn last_seg(s: &str) -> &str {
    s.rsplit('.').next().unwrap_or("")
}

/// `s.split(".")[0]` (also `s.partition(".")[0]`).
pub(super) fn head_seg(s: &str) -> &str {
    s.split('.').next().unwrap_or("")
}

/// `s.rsplit(".", 1)` for a string holding a dot (also `s.rpartition(".")` then).
pub(super) fn rsplit1(s: &str) -> (&str, &str) {
    match s.rfind('.') {
        Some(i) => (&s[..i], &s[i + 1..]),
        None => ("", s),
    }
}

/// `s.partition(".")`: (head, rest), rest empty without a dot.
pub(super) fn partition(s: &str) -> (&str, &str) {
    match s.find('.') {
        Some(i) => (&s[..i], &s[i + 1..]),
        None => (s, ""),
    }
}

/// `(_call_name(node) or "").split(".")[-1]`.
pub(super) fn call_last(t: &Tree, n: NodeId) -> K3Result<String> {
    Ok(py::call_name(t, Some(n))?.map(|s| last_seg(&s).to_string()).unwrap_or_default())
}

/// `_pl.refusal(cls, rule, expected, actual, "extract", path=path)` (pipeline.py:49-58).
pub(super) fn refusal(class: &'static str, rule: &'static str, expected: &str, actual: String, path: String) -> Refusal {
    Refusal { class, rule, expected: expected.to_string(), actual, path }
}

/// A node of a tree.
pub(super) fn nk(t: &Tree, n: NodeId) -> NodeKey {
    NodeKey { tree: t.id.clone(), node: n }
}

/// `(mod, name) in view.app_objects` for two strings.
pub(super) fn declared(v: &K3View, module: &str, name: &str) -> bool {
    v.app_objects.contains(&DeclKey(PyAtom::Str(module.to_string()), PyAtom::Str(name.to_string())))
}

/// `next((view.trees[p] for p in view.module_paths.get(m, [])), None)`: the first path's tree of a module.
pub(super) fn first_tree<'v>(v: &'v K3View, module: &str) -> Option<&'v Tree> {
    v.loaded.view.module_paths.get(&module.to_string()).and_then(|ps| ps.first()).and_then(|p| v.tree(p))
}

/// `node in tree.body` by identity.
pub(super) fn in_body(t: &Tree, n: &NodeKey) -> bool {
    n.tree == t.id && t.list(NodeId(0), "body").contains(&n.node)
}
