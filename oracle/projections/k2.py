"""P0-7: the K2 projection. K2 (RUST-KERNEL-001's second kernel unit) is the old core's binding facts for the FastAPI
reader: import roots and module names, the extraction view's index, the gap path through bounded re-exports, and the
four binding query modes kept distinct. This module reduces either side's K2 artifact to one canonical,
key-order-preserving JSON document per input, so the comparator (oracle/compare.py) judges the kernel byte for byte
against the old core. Design record: P0-7 K2 r2 (read and ruled before code).

    old:    env PYTHONPATH=OLD_CHECKOUT:GATE/oracle/projections python3.14 -s -B HOST/k2_capture.py --fixture DIR --out k2.json
    kernel: python3.14 -E -s -B -m oracle.projections.k2 --fixture DIR --artifact KERNEL.json --out k2.json

Both sides go through project_artifact() here. The old side's artifact is made in process by the host file
k2_capture.py (it imports the closed old core, which nothing in the open package may import), with this module's
refs() and domains(), so both sides name nodes and draw domains the same way.

The facts, at assure/checkers/identity/adapters/python_fastapi/extract.py (668d7a3e line numbers; identical by
function, and by every module-level statement they read, at the comparator's old sha 343cd51a): _import_roots
149-160, _module_of 163-170, _body_statements 173-177, _View.__init__ 187-220 (the index block), _View.module_of
226-227, _View.gap_path 229-244, _names_bound_in 424-447, _module_scope_nodes 531-545, _bindings 674-679,
_scope_bindings 771-782 (with _bound_targets 744-752 and _binds_name 755-768 inside the counts), _bindings_of
1158-1180, _param_names 1540-1542, _body_index 1869-1887, _imports 3075-3094, _absolute_imports 3097-3113, _walk_own
3258-3267, _module_bindings 3404-3443, _parents_in 4239-4244 with _owner 4312-4319, _module_scope 7567-7578, _own_nodes
8158-8171 (the later def; 2336-2344 is shadowed) and _all_aliases 8646-8668.

**A node is never a process id.** A node with positions is [path, _type, lineno, col_offset, end_lineno,
end_col_offset, k], where k is its ordinal among that path's nodes in ast.walk order with the same first six fields. A
positionless node (arguments, comprehension, withitem, match_case, type_ignore) is [parent ref, field, index], and a
module is [path, "Module"]. CPython shares one instance per class for expr_context and operator nodes (Load, Store,
Add, Eq, ...). Those are not program nodes, so they have no ref and are dropped from every node list.

**Domains** are computed here from the input, so both sides see the same ones:
- N(path): every identifier the tree binds or reads, plus the declaration's name heads, plus ABSENT (which occurs
  nowhere; an input that binds it is refused);
- S(path): every def, class and lambda in ast.walk order;
- D_gap: the declaration's names, the view's defs, its import targets, module.ABSENT and module.local for each
  module's imports, and every Name-rooted Attribute chain with its import-resolved form.
`trees.<path>.bound_targets` gives _bound_targets' answer at every site of the argument class its callers pass
(extract.py:847-850: For, AsyncFor and comprehension targets, with-item optional_vars). It is its own leaf because
_bound_targets feeds no count. An artifact whose keys are not exactly a domain is refused (exit 3), as is a ref that
names no node of the input.
Derived values are checked, not projected: `module_paths` and the last-wins `modules` are recomputed from
`modules`. Each artifact records `python`, which must be PYTHON exactly (positions are CPython's), and the projected document
records `projection_sha256`, this file's own sha256, so a pair of K2 documents names its yardstick. Any malformed
artifact is a typed refusal (exit 3), a deeply nested or oddly shaped one included. Stdlib only.
Pinned by the sha of this file."""
from __future__ import annotations

import argparse
import ast
import hashlib
import json
import platform
import sys
from pathlib import Path

SCHEMA = "rebuild.k2-projection/v1"
PYTHON = "3.14.8"
ABSENT = "__k2_absent__"
POSITIONS = ("lineno", "col_offset", "end_lineno", "end_col_offset")
SINGLETONS = (ast.expr_context, ast.boolop, ast.operator, ast.unaryop, ast.cmpop)
PROJECTION_SHA256 = hashlib.sha256(Path(__file__).read_bytes()).hexdigest()   # the yardstick names itself (C2)
SCOPES = (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef, ast.Lambda)
FUNCS = (ast.FunctionDef, ast.AsyncFunctionDef)


class Inconsistent(Exception):
    """An artifact that its input, its own facts or the pinned interpreter contradicts."""


def parse_trees(fixture_dir: Path, paths) -> dict:
    """The trees K2 reads: each listed path parsed as the old core's parse() does (pipeline.py: ast.parse of the UTF-8
    text with filename=path)."""
    out = {}
    for p in sorted(paths):
        out[p] = ast.parse((fixture_dir / p).read_bytes().decode("utf-8"), filename=p)
    return out


def refs(path: str, tree: ast.Module) -> dict:
    """{id(node): ref} for every node of one tree (singletons excluded)."""
    out = {id(tree): [path, "Module"]}
    count = {}
    for n in ast.walk(tree):
        if isinstance(n, SINGLETONS) or n is tree:
            continue
        if all(hasattr(n, p) for p in POSITIONS):
            k6 = (type(n).__name__,) + tuple(getattr(n, p) for p in POSITIONS)
            count[k6] = count.get(k6, -1) + 1
            out[id(n)] = [path, *k6, count[k6]]

    def positionless(parent):
        for f in parent._fields:
            v = getattr(parent, f, None)
            items = v if isinstance(v, list) else [v]
            for i, c in enumerate(items):
                if isinstance(c, ast.AST) and not isinstance(c, SINGLETONS):
                    if id(c) not in out:
                        out[id(c)] = [out[id(parent)], f, i if isinstance(v, list) else 0]
                    positionless(c)
    positionless(tree)
    return out


def node_list(nodes, rmap) -> list:
    """Refs of a node sequence, in order, singletons dropped."""
    return [rmap[id(n)] for n in nodes if not isinstance(n, SINGLETONS)]


def bound_target_sites(tree: ast.Module) -> list:
    """The argument class _bound_targets is called on (extract.py:847-850, _unfollowed_compositions): every For,
    AsyncFor and comprehension target and every with-item's optional_vars, in ast.walk order. _bound_targets feeds no
    count, so it has its own leaf."""
    out = []
    for n in ast.walk(tree):
        if isinstance(n, (ast.For, ast.AsyncFor, ast.comprehension)):
            out.append(n.target)
        elif isinstance(n, (ast.With, ast.AsyncWith)):
            out += [i.optional_vars for i in n.items if i.optional_vars is not None]
    return out


def identifiers(tree: ast.Module) -> set:
    out = set()
    for n in ast.walk(tree):
        if isinstance(n, ast.Name):
            out.add(n.id)
        elif isinstance(n, ast.arg):
            out.add(n.arg)
        elif isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
            out.add(n.name)
        elif isinstance(n, ast.alias):
            out.add(n.asname or n.name.split(".")[0])
        elif isinstance(n, (ast.Global, ast.Nonlocal)):
            out |= set(n.names)
        elif isinstance(n, (ast.ExceptHandler, ast.MatchAs, ast.MatchStar)) and n.name:
            out.add(n.name)
        elif isinstance(n, ast.MatchMapping) and n.rest:
            out.add(n.rest)
    return out


def declared_names(declaration: dict) -> list:
    """The declaration's dotted names gap_path is called on (guards[].definition, credentials[].verifier, issuers)."""
    out = []
    d = declaration if isinstance(declaration, dict) else {}
    for g in d.get("guards") or []:
        if isinstance(g, dict) and isinstance(g.get("definition"), str):
            out.append(g["definition"])
    for c in d.get("credentials") or []:
        if isinstance(c, dict):
            if isinstance(c.get("verifier"), str):
                out.append(c["verifier"])
            out += [n for n in c.get("issuers") or [] if isinstance(n, str)]
    return out


def attribute_chains(tree: ast.Module) -> set:
    """Every Name-rooted Attribute chain, as a dotted name."""
    out = set()
    for n in ast.walk(tree):
        parts, cur = [], n
        while isinstance(cur, ast.Attribute):
            parts.append(cur.attr)
            cur = cur.value
        if parts and isinstance(cur, ast.Name):
            out.add(".".join([cur.id] + parts[::-1]))
    return out


def domains(trees: dict, declaration: dict, defs: list, module_imports: list, module_of: dict) -> dict:
    """N per path, S per path (as refs), and D_gap, from the trees, the declaration and the artifact's own view index
    (defs keys and import targets; a wrong one already differs as a leaf)."""
    heads = {n.split(".")[0] for n in declared_names(declaration)}
    out = {"N": {}, "S": {}, "D_gap": set()}
    imports = {m: dict(pairs) for m, pairs in module_imports}
    for p, t in trees.items():
        ids = identifiers(t)
        if ABSENT in ids:
            raise Inconsistent("the input binds or reads %s, the projection's absent name" % ABSENT)
        out["N"][p] = sorted(ids | heads | {ABSENT})
        rmap = refs(p, t)
        out["S"][p] = [rmap[id(n)] for n in ast.walk(t) if isinstance(n, SCOPES)]
        mod = module_of[p]
        for chain in attribute_chains(t):
            out["D_gap"].add(chain)
            head, _, rest = chain.partition(".")
            if head in imports.get(mod, {}):
                out["D_gap"].add(imports[mod][head] + ("." + rest if rest else ""))
    out["D_gap"] |= set(declared_names(declaration)) | {q for q, _ in defs}
    for m, pairs in module_imports:
        out["D_gap"] |= {t for _, t in pairs} | {"%s.%s" % (m, ABSENT)} | {"%s.%s" % (m, local) for local, _ in pairs}
    out["D_gap"] = sorted(x for x in out["D_gap"] if x)
    return out


def _is_ref(v, paths) -> bool:
    if not isinstance(v, list) or not v:
        return False
    if len(v) == 3 and isinstance(v[0], list):
        return _is_ref(v[0], paths) and isinstance(v[1], str) and isinstance(v[2], int)
    if not isinstance(v[0], str):
        return False
    if len(v) == 7 and v[0] in paths and isinstance(v[1], str) and all(isinstance(x, int) for x in v[2:]):
        return True
    if len(v) == 2 and v[0] in paths and v[1] == "Module":
        return True
    return False


def _check_refs(value, valid: dict, where: str):
    """Every ref in a fact names a node of the input (refs are compared as JSON text)."""
    if _is_ref(value, valid["paths"]):
        if json.dumps(value) not in valid["refs"]:
            raise Inconsistent("%s names a node the input does not have: %s" % (where, json.dumps(value)[:200]))
        return
    if isinstance(value, list):
        for x in value:
            _check_refs(x, valid, where)
    elif isinstance(value, dict):
        for k, x in value.items():
            _check_refs(x, valid, where + "/" + k)


def project_artifact(fixture_dir: Path, artifact: dict) -> dict:
    """Project a K2 artifact, the old core's (from k2_capture.py) or the kernel's, after checking it against the pinned
    interpreter, the input and its own facts."""
    if artifact.get("python") != PYTHON or platform.python_version() != PYTHON:
        raise Inconsistent("positions are CPython %s's: the artifact says %r and this projection runs %s" % (
            PYTHON, artifact.get("python"), platform.python_version()))
    basis = artifact["basis"]
    trees = parse_trees(fixture_dir, basis["trees"])
    declaration = json.loads((fixture_dir / "declaration.json").read_bytes())
    view = artifact["view"]
    mods = artifact["modules"]
    module_of = {m["path"]: m["module"] for m in mods}
    if sorted(module_of) != sorted(trees):
        raise Inconsistent("modules[] is not exactly the basis trees")
    last = {}
    for m in mods:
        last[m["module"]] = m["path"]
    by_mod = {}
    for p in sorted(module_of):
        by_mod.setdefault(module_of[p], []).append(p)
    if [list(x) for x in view["module_paths"]] != [[k, v] for k, v in by_mod.items()]:
        raise Inconsistent("view.module_paths is not recomputed from modules[]")
    if [list(x) for x in view["modules"]] != [[k, v] for k, v in last.items()]:
        raise Inconsistent("view.modules (last wins) is not recomputed from modules[]")
    dom = domains(trees, declaration, view["defs"], view["module_imports"], module_of)
    valid = {"paths": set(trees), "refs": set()}
    for p, t in trees.items():
        valid["refs"] |= {json.dumps(r) for r in refs(p, t).values()}
    for p in trees:
        names = [n for n, _ in artifact["trees"][p]["names"]]
        if names != dom["N"][p]:
            raise Inconsistent("trees.%s.names is not exactly N(%s)" % (p, p))
        rmap = refs(p, trees[p])
        if [s for s, _ in artifact["trees"][p]["bound_targets"]] != node_list(bound_target_sites(trees[p]), rmap):
            raise Inconsistent("trees.%s.bound_targets is not exactly its target sites" % p)
        scopes = [s for s, _ in artifact["scopes"][p]]
        if scopes != dom["S"][p]:
            raise Inconsistent("scopes.%s is not exactly S(%s)" % (p, p))
    if sorted(artifact["trees"]) != sorted(trees) or sorted(artifact["scopes"]) != sorted(trees):
        raise Inconsistent("trees/scopes are not exactly the basis trees")
    if [d for d, _ in artifact["gap_path"]] != dom["D_gap"]:
        raise Inconsistent("gap_path is not exactly D_gap")
    for key in ("view", "trees", "scopes", "body_index"):
        _check_refs(artifact[key], valid, key)
    return {"schema": SCHEMA, "python": PYTHON, "projection_sha256": PROJECTION_SHA256,
            "basis": {"trees": sorted(basis["trees"]), "gaps": list(basis.get("gaps") or [])},
            "modules": [dict(m) for m in mods], "gap_modules_files": [dict(m) for m in artifact.get("gap_modules_files") or []],
            "view": {k: view[k] for k in ("defs", "assigns", "name_lines", "gap_modules", "module_imports")},
            "gap_path": [list(x) for x in artifact["gap_path"]],
            "trees": {p: artifact["trees"][p] for p in sorted(trees)},
            "scopes": {p: artifact["scopes"][p] for p in sorted(trees)},
            "body_index": artifact["body_index"]}


def dump(doc) -> bytes:
    """Canonical with key order preserved: compact separators, UTF-8, no NaN, newline-terminated."""
    return (json.dumps(doc, ensure_ascii=False, separators=(",", ":"), allow_nan=False) + "\n").encode("utf-8")


def main(argv=None):
    ap = argparse.ArgumentParser(description="P0-7 K2 projection of a K2 artifact")
    ap.add_argument("--fixture", required=True)
    ap.add_argument("--artifact", required=True)
    ap.add_argument("--out", required=True)
    a = ap.parse_args(argv)
    try:
        doc = project_artifact(Path(a.fixture), json.loads(Path(a.artifact).read_text(encoding="utf-8")))
    except (Inconsistent, KeyError, TypeError, ValueError, SyntaxError, AttributeError, RecursionError) as e:
        print("k2 projection: refused, %s" % e)
        return 3
    Path(a.out).write_bytes(dump(doc))
    return 0


if __name__ == "__main__":
    sys.exit(main())
