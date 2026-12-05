"""P0-7: the K1 projection. K1 (RUST-KERNEL-001's first kernel unit) is the old core's ingest + parse for the FastAPI
reader: the ingest inventory with its path, mode, size and encoding refusals, the parser pins, the parsed trees with
positions, and source-span hashes. This module reduces either side to one canonical, key-order-preserving JSON
document per input, so the comparator (oracle/compare.py) judges the Rust kernel byte for byte against the old core.

    old:    env PYTHONPATH=OLD_CHECKOUT:GATE/oracle/projections python3.14 -s -B HOST/k1_capture.py --fixture DIR --out k1.json
    kernel: python3.14 -E -s -B -m oracle.projections.k1 --fixture DIR --artifact KERNEL.json --out k1.json
Both sides go through the same function here: k1_capture.py writes the old core's K1 artifact (the same keys the kernel
emits) and projects it with project_artifact(), as the kernel side does. k1_capture.py is a host file beside ORACLE-PIN,
not part of this tree: it imports the closed old core, which nothing in the open package may import.

The INPUT of one reading is a fixture directory turned into the triple the old core's ingest takes, exactly as the
identity tests build it: files = every regular file under DIR except declaration.json and anything under __pycache__
(requirements.md included, so ingest takes its digest); declaration = DIR/declaration.json parsed; repository =
{"files": [{"path", "mode": "100644"}...], "declaration_sha256": sha256 of the declaration's stored bytes}.

The OLD side (the host file k1_capture.py) runs the old core in process from a checkout at the pinned old sha, imported statically
through PYTHONPATH: assure/checkers/identity/adapters/python_fastapi ingest() and parse(), the trees parse() caches,
and assure/checkers/identity/readset.py span() over every span the projection names.
The KERNEL side reads the kernel's K1 artifact, which carries the same facts under the same keys (`ingest`, `parse`,
`trees`, `spans`, and the derived digests below).

The projection (schema rebuild.k1-projection/v1) holds each fact once, with no derived value as a leaf, so a one-byte
source change moves exactly the leaves that byte reaches:
  ingest.roots                      the declared roots, as ingest normalises them
  ingest.source_files[]             {path, bytes, sha256, mode, in_root[, skipped]}, in ingest's order
  ingest.refusals[]                 ingest's refusals, in ingest's order, each {class, rule, expected, actual, stage,
                                    path | pointer}
  parse.parser_pins[]               as parse() returns them
  parse.refusals[] / parse.gaps[]   as parse() returns them (gaps only when present)
  trees.<path>                      the parsed tree of every file parse() parsed: each node {"_type", then its _fields in
                                    the class's _fields order, then lineno, col_offset, end_lineno, end_col_offset when
                                    the node has them}; constants by kind (see _const)
  spans.<path>[]                    {kind, name, line, end_line, sha256}: every function and class definition at any
                                    depth (kind def | class) and every other module-level statement (kind stmt), in
                                    source order, sha256 by the old core's span() over lines [line, end_line]
Derived digests are CHECKED, not projected: ingest_sha256 (sha256 of the canonical _hashed record), requirements_sha256
and parse.trees ({path: file sha256}) are recomputed here from the projected facts and the input, by the old core's
own definitions, and an artifact whose value differs is refused with exit 3. So the kernel must still compute them
right; a wrong one fails the reading instead of being one more leaf.

Left out on purpose (each named, so nothing is invisible by accident):
  run_id, repository.commit, repository.tree   snapshot names the harness supplies, not computed facts (_hashed drops
                                               them from ingest_sha256 for the same reason)
  the fixture's name                           the comparator's input id, carried by the set manifest; a renamed copy of
                                               the same bytes projects identically
  declaration body                             passthrough of the input; covered by the checked ingest_sha256, which
                                               hashes it
  schema, stack, charged and the FLAGS         constants of the old core; no input moves them
  SOURCE_CACHE / TREE_CACHE / INGEST_CACHE / DECLARATION_DIGEST   process caches; their content is projected as
                                               source_files, trees and the checked digests
  comments and whitespace                      not in the ast; covered by the file's sha256 and by the spans over
                                               their lines
  bundle reading (_read_bundle)                the served path's file_absent, file_unlisted, file_sha256 and link
                                               refusals belong to the Python frontend that builds the triple, not to K1
  type_ignores of Module                       always empty for these inputs; kept as a field (an empty list) so a
                                               non-empty one would show
Stdlib only. Pinned by the sha of this file."""
from __future__ import annotations

import argparse
import ast
import hashlib
import json
import sys
from pathlib import Path

SCHEMA = "rebuild.k1-projection/v1"
POSITIONS = ("lineno", "col_offset", "end_lineno", "end_col_offset")
INT_EXACT = 2 ** 53


class Inconsistent(Exception):
    """A derived digest in an artifact that its own facts contradict."""


def sha(b: bytes) -> str:
    return hashlib.sha256(b).hexdigest()


def fixture_triple(d: Path):
    """(files, declaration, repository, declaration bytes) from a fixture directory, as the identity tests build it."""
    files = {p.relative_to(d).as_posix(): p.read_bytes() for p in sorted(d.rglob("*"))
             if p.is_file() and not p.is_symlink() and "__pycache__" not in p.relative_to(d).parts
             and p.relative_to(d).as_posix() != "declaration.json"}
    raw = (d / "declaration.json").read_bytes()
    repository = {"files": [{"path": p, "mode": "100644"} for p in sorted(files)], "declaration_sha256": sha(raw)}
    return files, json.loads(raw), repository, raw


def _const(v):
    """A Constant's value as JSON that keeps its kind: str, bool, None and exact ints as themselves; others tagged."""
    if v is None or isinstance(v, (bool, str)):
        return v
    if isinstance(v, int):
        return v if -INT_EXACT < v < INT_EXACT else {"_int": str(v)}
    if isinstance(v, float):
        return {"_float": repr(v)}
    if isinstance(v, complex):
        return {"_complex": repr(v)}
    if isinstance(v, bytes):
        return {"_bytes": v.hex()}
    if v is Ellipsis:
        return {"_ellipsis": True}
    raise TypeError("unprojected constant kind %s" % type(v).__name__)


def tree_node(n):
    """One ast node as an ordered JSON object (S-6: key order is the node class's _fields order)."""
    if isinstance(n, ast.AST):
        out = {"_type": type(n).__name__}
        for f in n._fields:
            v = getattr(n, f, None)
            out[f] = _const(v) if (isinstance(n, ast.Constant) and f == "value") else tree_node(v)
        for p in POSITIONS:
            if hasattr(n, p):
                out[p] = getattr(n, p)
        return out
    if isinstance(n, list):
        return [tree_node(x) for x in n]
    return n if (n is None or isinstance(n, (str, int, bool))) else _const(n)


def span_targets(tree):
    """(kind, name, first, last) for every def/class at any depth and every other module-level statement, in source order."""
    out = []
    for stmt in tree.body:
        if not isinstance(stmt, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
            out.append(("stmt", type(stmt).__name__, stmt.lineno, stmt.end_lineno))
    for n in ast.walk(tree):
        if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef)):
            out.append(("def", n.name, n.lineno, n.end_lineno))
        elif isinstance(n, ast.ClassDef):
            out.append(("class", n.name, n.lineno, n.end_lineno))
    return sorted(out, key=lambda t: (t[2], t[3], t[0], t[1]))


def _hashed(ing: dict) -> dict:
    """The old core's _hashed (pipeline.py), restated: the ingest record without run_id and repository, its source_files
    limited to in-root rows, named lock files and every .py file (attachment_sources)."""
    decl = ing.get("declaration") or {}
    locks = {str(l.get("lock_locator")).rpartition(":")[0] for l in decl.get("libraries") or []
             if isinstance(l, dict) and l.get("lock_locator")}
    probes = {f["path"] for f in ing.get("source_files") or [] if f["path"].endswith(".py")}
    rows = [f for f in ing.get("source_files") or [] if f.get("in_root") or f.get("path") in locks | probes]
    return {k: (rows if k == "source_files" else v) for k, v in ing.items() if k not in ("repository", "run_id")}


def canonical(value) -> bytes:
    """The old core's canonical() (pipeline.py): sorted keys, no spaces, UTF-8, no NaN."""
    return json.dumps(value, ensure_ascii=False, sort_keys=True, separators=(",", ":"), allow_nan=False).encode("utf-8")


def check_derived(ing: dict, prs: dict, files: dict):
    """Recompute the derived digests from the facts and refuse an artifact that contradicts them."""
    problems = []
    if prs.get("ingest_sha256") != sha(canonical(_hashed(ing))):
        problems.append("ingest_sha256 is not the sha256 of the canonical _hashed ingest record")
    req = str((ing.get("declaration") or {}).get("requirements_file") or "requirements.md")
    want_req = sha(files[req]) if req in files else None
    if ing.get("requirements_sha256") != want_req:
        problems.append("requirements_sha256 is not the digest of the requirements file's bytes")
    by_path = {f["path"]: f["sha256"] for f in ing.get("source_files") or []}
    for p, s in (prs.get("trees") or {}).items():
        if by_path.get(p) != s:
            problems.append("parse.trees[%s] is not that file's sha256" % p)
    if problems:
        raise Inconsistent("; ".join(problems))


def project(ing: dict, prs: dict, trees: dict, spans: dict) -> dict:
    out = {"schema": SCHEMA, "input": {"declaration_sha256": ing.get("declaration_sha256")},
           "ingest": {"roots": list(ing.get("roots") or []),
                      "source_files": [dict(f) for f in ing.get("source_files") or []],
                      "refusals": [dict(r) for r in ing.get("refusals") or []]},
           "parse": {"parser_pins": list(prs.get("parser_pins") or []), "refusals": [dict(r) for r in prs.get("refusals") or []]}}
    if prs.get("gaps"):
        out["parse"]["gaps"] = [dict(g) for g in prs["gaps"]]
    out["trees"] = {p: trees[p] for p in sorted(trees)}
    out["spans"] = {p: spans[p] for p in sorted(spans)}
    return out


def project_artifact(fixture_dir: Path, artifact: dict) -> dict:
    """Project a K1 artifact, the old core's (from k1_capture.py) or the kernel's: its derived digests are checked
    against its own facts and the fixture's bytes first."""
    files, _decl, _repository, _raw = fixture_triple(fixture_dir)
    ing = dict(artifact["ingest"])
    prs = dict(artifact["parse"])
    check_derived(ing, prs, files)
    return project(ing, prs, artifact.get("trees") or {}, artifact.get("spans") or {})


def dump(doc) -> bytes:
    """Canonical with key order preserved (S-6): compact separators, UTF-8, no NaN, newline-terminated."""
    return (json.dumps(doc, ensure_ascii=False, separators=(",", ":"), allow_nan=False) + "\n").encode("utf-8")


def main(argv=None):
    ap = argparse.ArgumentParser(description="P0-7 K1 projection of a K1 artifact")
    ap.add_argument("--fixture", required=True)
    ap.add_argument("--artifact", required=True)
    ap.add_argument("--out", required=True)
    a = ap.parse_args(argv)
    try:
        doc = project_artifact(Path(a.fixture), json.loads(Path(a.artifact).read_text(encoding="utf-8")))
    except Inconsistent as e:
        print("k1 projection: refused, %s" % e)
        return 3
    Path(a.out).write_bytes(dump(doc))
    return 0


if __name__ == "__main__":
    sys.exit(main())
