"""P0-7: the K3 projection. K3 (RUST-KERNEL-001's third kernel unit) is the old core's ordered-composition facts for the
FastAPI reader: declared app objects and factories, the include/mount graph and its prefix chains, dependency lists and
their DFS order, bound and parameter registration, and each registration's path, method and guard listing up to the
in-body guards. This module reduces either side's K3 artifact to one canonical, key-order-preserving JSON document per
input, so the comparator (oracle/compare.py) judges the kernel byte for byte against the old core. Design record: P0-7
K3 r1 with its r2 and r3 deltas (read and ruled before code).

    old:    env PYTHONPATH=OLD_CHECKOUT:GATE/oracle/projections python3.14 -s -B HOST/k3_capture.py --fixture DIR --out k3.json
    kernel: python3.14 -E -s -B -m oracle.projections.k3 --fixture DIR --artifact KERNEL.json --out k3.json

Both sides go through project_artifact() here. The old side's artifact is made in process by the host file
k3_capture.py (it imports the closed old core, which nothing in the open package may import), with k2.refs() for node
identity and this module's domains(), so both sides name nodes and draw domains the same way.

The facts, at assure/checkers/identity/adapters/python_fastapi/extract.py (668d7a3e line numbers; identical by
function, by their 90-definition call closure and by every module-level name they read, at the comparator's old sha
343cd51a): guards_effective 44-59; _app_objects 287-368 with _factory_returns_name 371-375 and _direct_return_ctor
385-421; _dependency_guards 461-482, _named_dependency_list 488-514, _copying_call 517-528, _plain_dependency 548-573,
_depends_guard 576-589; _depends_chain 682-700; _composer_loop 1200-1213; _is_bound_registration 1477-1483,
_is_parameter_registration 1486-1506, bound_route_decorators 1509-1537; _is_factory 1625-1627, _is_registration
1630-1644, find_unknown_registration_forms 1651-1670; constructor_middlewares 2796-2806, find_middleware_bindings
2809-2831, find_filter_chain_entries 2834-2836; _decorator_key 3158-3169, _mount_child 3172-3174, _mount_prefix
3177-3179, include_calls 3182-3186, mount_calls 3189-3194, _composition_calls 3197-3255; _registration_decorator
3332-3339, _call_through 3342-3360; _routes 3446-3660 (its K3 part); _r3124_local 8174-8206, _ends_in_return 8209-8220,
_r3124_factory 8223-8292, _declared_library_imports 8320-8325, _norm_getattr 8328-8337, _dotted_name 8340-8346,
_returns_framework_ctor 8349-8361; and ruling 1's helpers _call_bindings 1590-1622 (with _call_sites 1558-1587 inside
it), _param_defaults 4916-4929 and _local_apps 1545-1552.

Nodes are k2.refs() refs: never a process id. **Domains** are computed here from the input trees, so both sides see the
same ones and an artifact missing a site is refused (exit 3) rather than shrinking a table (ruling 3):
- F(path): module-level defs (is_factory, call_bindings, r3124);
- FD(path): every def at any depth (param_defaults, local_apps: K3's callers pass a def at any depth, r3 F1);
- DEC(path): every decorator of every def at any depth, in walk order (decorator_keys, registration_decorator,
  call_through);
- L(path): every For/AsyncFor whose body holds an include_router or mount call (composer_loop);
- RC(path): every Call whose func is an Attribute naming a registration attribute (is_registration);
- DEP(path): every Call named Depends or Security (depends_guard);
- DK(path): every `dependencies=` keyword value on a Call (dependency_guards);
- DKN(path): the DK values that are a bare Name (named_dependency_list);
- A(path): every module-level `NAME = <call>` (one Name target, a Call value): the binding class _app_objects reads
  (direct_return_ctor, r3124_factory, both answered over the binding's call and the def it resolves to);
- C(path): every Call (copying_call);
- DEP(path) again for plain_dependency;
- BC(path): [def, call] for every def at any depth (FD order) and every Call under its body whose func is an Attribute
  (is_bound_registration, answered with the def's first U29 binding and with its R-3124 local; is_parameter_registration).
Object keys are [module, name]; the chain root (a factory's local application, _ROOT) is null. A guard is its declared
id. Derived values are checked, not projected: each registration's full path against its chain's prefixes and raw path,
its id as method + " " + the normalised full path, the sort, and its registration slot (route_index names the one null
entry of its K3 listing). Each registration also carries request_params (form 119: the handler's parameters annotated
`...Request`, as _routes 3628-3629 records them), a sorted list of distinct names (r3 F2). guards_effective_k3 is guards_effective over the K3 listing (ruling 2); K4's projection appends
the in-body guards and re-takes it. Each artifact records `python`, which must be PYTHON exactly (positions are
CPython's), and the projected document records `projection_sha256`, this file's own sha256, so a pair of K3 documents
names its yardstick. Any malformed artifact is a typed refusal (exit 3), a deeply nested or oddly shaped one included.
Stdlib only. Pinned by the sha of this file."""
from __future__ import annotations

import argparse
import ast
import hashlib
import json
import platform
import re
import sys
from pathlib import Path

try:
    from . import k2
except ImportError:   # run from a PYTHONPATH that holds oracle/projections itself (the host capture's layout)
    import k2

SCHEMA = "rebuild.k3-projection/v1"
PYTHON = "3.14.8"
PROJECTION_SHA256 = hashlib.sha256(Path(__file__).read_bytes()).hexdigest()   # the yardstick names itself (C2)
HTTP_METHODS = ("get", "post", "put", "delete", "patch", "options", "head", "trace")
REGISTRATION_ATTRS = set(HTTP_METHODS) | {"api_route", "add_api_route", "include_router", "mount"}
FUNCS = (ast.FunctionDef, ast.AsyncFunctionDef)
LOOPS = (ast.For, ast.AsyncFor)   # the old _composer_loop reads loop.target, which a While has not
REGISTRATION_KEYS = ("handler", "decorator", "slot", "obj", "attr", "chain_key", "chain", "raw_path", "full_path",
                     "method", "registration", "prefix_source", "registration_condition", "request_params", "listing_k3", "route_index",
                     "guards_effective_k3", "id", "sort_key")
LEAVES = ("objects", "factory_keys", "object_refusals", "edges", "includes", "chains", "registrations",
          "route_refusals", "decorator_keys", "registration_decorator", "call_through", "composer_loop", "is_factory",
          "local_apps", "call_bindings", "call_bindings_every", "param_defaults", "is_registration", "depends_guard",
          "dependency_guards", "depends_chain", "r3124", "unknown_registration_forms", "constructor_middlewares",
          "middleware_bindings", "direct_return_ctor", "r3124_factory", "named_dependency_list", "copying_call",
          "plain_dependency", "is_bound_registration", "is_parameter_registration")
DOMAINS = ("F", "FD", "DEC", "L", "RC", "DEP", "DK", "DKN", "A", "C", "BC")


Inconsistent = k2.Inconsistent   # one refusal class for both projections (k2's ref check raises it here too)


def call_name(node):
    """The dotted name of a call's func or a decorator (extract.py's _call_name, restated for the domains only)."""
    cur = node.func if isinstance(node, ast.Call) else node
    parts = []
    while isinstance(cur, ast.Attribute):
        parts.append(cur.attr)
        cur = cur.value
    if isinstance(cur, ast.Name):
        return ".".join([cur.id] + parts[::-1])
    return None


def domain_sites(tree: ast.Module) -> dict:
    """The sites of each helper's argument class, as nodes, in ast.walk order."""
    out = {d: [] for d in DOMAINS}
    out["F"] = [n for n in tree.body if isinstance(n, FUNCS)]
    out["A"] = [n for n in tree.body if isinstance(n, ast.Assign) and len(n.targets) == 1
                and isinstance(n.targets[0], ast.Name) and isinstance(n.value, ast.Call)]
    for n in ast.walk(tree):
        if isinstance(n, FUNCS):
            out["FD"].append(n)
            out["DEC"] += list(n.decorator_list)
            out["BC"] += [(n, c) for st in n.body for c in ast.walk(st)
                          if isinstance(c, ast.Call) and isinstance(c.func, ast.Attribute)]
        elif isinstance(n, LOOPS):
            if any(isinstance(c, ast.Call) and isinstance(c.func, ast.Attribute) and c.func.attr in ("include_router", "mount")
                   for st in n.body for c in ast.walk(st)):
                out["L"].append(n)
        elif isinstance(n, ast.Call):
            out["C"].append(n)
            if isinstance(n.func, ast.Attribute) and n.func.attr in REGISTRATION_ATTRS:
                out["RC"].append(n)
            if (call_name(n) or "").split(".")[-1] in ("Depends", "Security"):
                out["DEP"].append(n)
            out["DK"] += [k.value for k in n.keywords if k.arg == "dependencies"]
            out["DKN"] += [k.value for k in n.keywords if k.arg == "dependencies" and isinstance(k.value, ast.Name)]
    return out


def site_ref(site, rm):
    """A site's ref: a node's, or [def ref, call ref] for a BC pair."""
    return [rm[id(site[0])], rm[id(site[1])]] if isinstance(site, tuple) else rm[id(site)]


def domains(trees: dict) -> dict:
    """{domain: {path: [ref...]}} for every tree."""
    out = {d: {} for d in DOMAINS}
    for p, t in trees.items():
        rm = k2.refs(p, t)
        for d, nodes in domain_sites(t).items():
            out[d][p] = [site_ref(n, rm) for n in nodes]
    return out


def normalise(path: str) -> str:
    """extract.py:3736 _normalise, restated to check each registration's id (K6 owns it; K3 checks through it)."""
    return re.sub(r"\{([A-Za-z_][A-Za-z0-9_]*)(?::[^}]*)?\}", r"{\1}", path)


def _table_sites(table, name) -> list:
    if not isinstance(table, list) or not all(isinstance(x, list) and len(x) == 2 for x in table):
        raise Inconsistent("%s is not a table of [site, answer] pairs" % name)
    return [json.dumps(s) for s, _ in table]


def _check_table(artifact, name, path, want, by_path=True):
    table = artifact.get(name)
    if by_path:
        if not isinstance(table, dict) or sorted(table) != sorted(want):
            raise Inconsistent("%s is not keyed by exactly the basis trees" % name)
        table = table[path]
        want = want[path]
    if _table_sites(table, name) != [json.dumps(r) for r in want]:
        raise Inconsistent("%s.%s is not exactly its domain (an artifact may not drop or add a site)" % (name, path))


def project_artifact(fixture_dir: Path, artifact: dict) -> dict:
    """Project a K3 artifact, the old core's (from k3_capture.py) or the kernel's, after checking it against the pinned
    interpreter, the input and its own facts."""
    if artifact.get("python") != PYTHON or platform.python_version() != PYTHON:
        raise Inconsistent("positions are CPython %s's: the artifact says %r and this projection runs %s" % (
            PYTHON, artifact.get("python"), platform.python_version()))
    basis = artifact["basis"]
    trees = k2.parse_trees(fixture_dir, basis["trees"])
    dom = domains(trees)
    valid = {"paths": set(trees), "refs": set()}
    for p, t in trees.items():
        valid["refs"] |= {json.dumps(r) for r in k2.refs(p, t).values()}
    for p in trees:
        _check_table(artifact, "is_factory", p, dom["F"])
        _check_table(artifact, "local_apps", p, dom["FD"])
        _check_table(artifact, "call_bindings", p, dom["F"])
        _check_table(artifact, "call_bindings_every", p, dom["F"])
        _check_table(artifact, "r3124", p, dom["F"])
        _check_table(artifact, "param_defaults", p, dom["FD"])
        _check_table(artifact, "decorator_keys", p, dom["DEC"])
        _check_table(artifact, "registration_decorator", p, dom["DEC"])
        _check_table(artifact, "call_through", p, dom["DEC"])
        _check_table(artifact, "composer_loop", p, dom["L"])
        _check_table(artifact, "is_registration", p, dom["RC"])
        _check_table(artifact, "depends_guard", p, dom["DEP"])
        _check_table(artifact, "plain_dependency", p, dom["DEP"])
        _check_table(artifact, "dependency_guards", p, dom["DK"])
        _check_table(artifact, "named_dependency_list", p, dom["DKN"])
        _check_table(artifact, "direct_return_ctor", p, dom["A"])
        _check_table(artifact, "r3124_factory", p, dom["A"])
        _check_table(artifact, "copying_call", p, dom["C"])
        _check_table(artifact, "is_bound_registration", p, dom["BC"])
        _check_table(artifact, "is_parameter_registration", p, dom["BC"])
    objects = artifact["objects"]
    keys = [json.dumps(k) for k, _ in objects]
    if len(set(keys)) != len(keys):
        raise Inconsistent("objects holds a key twice")
    if [json.dumps(k) for k, _ in artifact["chains"]] != keys:
        raise Inconsistent("chains is not exactly one entry per object key, in object order")
    prefix = {json.dumps(k): o["prefix"] for k, o in objects}
    # depends_chain is over exactly the guard ids depends_guard answers (non-null), first seen, in order
    want_chain = []
    for p in sorted(trees):
        for _site, gid in artifact["depends_guard"][p]:
            if gid is not None and gid not in want_chain:
                want_chain.append(gid)
    if [g for g, _ in artifact["depends_chain"]] != want_chain:
        raise Inconsistent("depends_chain is not exactly the guard ids depends_guard answers")
    regs = artifact["registrations"]
    for i, r in enumerate(regs):
        if list(r) != list(REGISTRATION_KEYS):
            raise Inconsistent("registrations[%d] does not carry exactly the K3 fields" % i)
        full_prefix = "".join(extra + prefix[json.dumps(ck)] for ck, extra, _g, _n in r["chain"])
        if ((full_prefix + r["raw_path"]) or "/") != r["full_path"]:
            raise Inconsistent("registrations[%d].full_path is not its chain's prefixes + raw path" % i)
        if r["sort_key"][2:] != [r["method"], r["full_path"]] or len(r["sort_key"]) != 4:
            raise Inconsistent("registrations[%d].sort_key is not (module, line, method, path)" % i)
        rp = r["request_params"]
        if not (isinstance(rp, list) and all(isinstance(x, str) for x in rp) and rp == sorted(set(rp))):
            raise Inconsistent("registrations[%d].request_params is not a sorted list of distinct names" % i)
        if r["id"] != r["method"] + " " + normalise(r["full_path"]):
            raise Inconsistent("registrations[%d].id is not method + normalised full path" % i)
        slots = [j for j, (gid, _b) in enumerate(r["listing_k3"]) if gid is None]
        if slots != [r["route_index"]]:   # the handler's one registration slot: never missing, never doubled
            raise Inconsistent("registrations[%d].route_index does not name the one registration slot of its listing" % i)
        eff = []
        for j, (gid, bypassed) in enumerate(r["listing_k3"]):
            if j != r["route_index"] and gid is not None and not bypassed and gid not in eff:
                eff.append(gid)
        if eff != r["guards_effective_k3"]:
            raise Inconsistent("registrations[%d].guards_effective_k3 is not guards_effective over its K3 listing" % i)
    for key in LEAVES:
        k2._check_refs(artifact[key], valid, key)
    doc = {"schema": SCHEMA, "python": PYTHON, "projection_sha256": PROJECTION_SHA256,
           "basis": {"trees": sorted(basis["trees"]), "gaps": list(basis.get("gaps") or [])}}
    for key in LEAVES:
        v = artifact[key]
        doc[key] = {p: v[p] for p in sorted(trees)} if isinstance(v, dict) else v
    doc["registrations"] = [{k: r[k] for k in REGISTRATION_KEYS} for r in regs]
    return doc


def main(argv=None):
    ap = argparse.ArgumentParser(description="P0-7 K3 projection of a K3 artifact")
    ap.add_argument("--fixture", required=True)
    ap.add_argument("--artifact", required=True)
    ap.add_argument("--out", required=True)
    a = ap.parse_args(argv)
    try:
        doc = project_artifact(Path(a.fixture), json.loads(Path(a.artifact).read_text(encoding="utf-8")))
    except (Inconsistent, KeyError, TypeError, ValueError, SyntaxError, IndexError, AttributeError, RecursionError) as e:
        print("k3 projection: refused, %s" % e)
        return 3
    Path(a.out).write_bytes(k2.dump(doc))
    return 0


if __name__ == "__main__":
    sys.exit(main())
