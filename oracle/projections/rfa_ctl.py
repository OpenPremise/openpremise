"""P0-7: the rfa_ctl projection, the rfa-ctl entry's landing condition. It is the old core's FastAPI direct-denial reading at the
leaves CTL's tables rest on: the import identity a module's own imports give, the decode sites and their verifying
reading, each def's direct-denial reading (the fail-closed dispatch extract reads and the raw rule), the always-runs and
inner-runs readings, and the absence tests. This module reduces either side's rfa_ctl artifact to one canonical JSON
document per input, so the comparator (oracle/compare.py) judges the kernel byte for byte against the old core. Design
record: the rfa_ctl projection design r1 (read and ruled before code; R-FA-CTL design r2 section 7 is its leaf list).

    old:    env PYTHONPATH=OLD_CHECKOUT:GATE/oracle/projections python3.14 -s -B HOST/rfa_ctl_capture.py --fixture DIR --out rfa_ctl.json
    kernel: python3.14 -E -s -B -m oracle.projections.rfa_ctl --fixture DIR --artifact KERNEL.json --out rfa_ctl.json
    rows:   python3.14 -E -s -B -m oracle.projections.rfa_ctl --fixture DIR --old OLD.json --new NEW.json --out REPORT.json

Both sides go through project_artifact() here. The old side's artifact is made in process by the host file
rfa_ctl_capture.py (it imports the closed old core, which nothing in the open package may import), with k2.refs() for
node identity and this module's domain_sites(), so both sides name nodes and draw domains the same way. The rows form
projects both artifacts and compares the two documents with oracle/compare.py (a refused side is absent there, so it
fails the input); its report names each refused side with its refusal kind, and the leaf families the diffs fall in.

The facts, at 343cd51a: adapters/python_fastapi/guard_denial.py (4831954a; the shim adapters/guard_denial.py 108053b9
re-exports it) _decode_key 45, _module_literal 56, _verifying_decode 81, _module_imports 174, _dotted 188, _bound_once
198, _dynamic_reach 215, _authlib_decode 243, _module_bindings 263, _last_binding_instance 285, _stored_elsewhere 307,
denies_directly 401; adapters/python_fastapi/extract.py (85f1031b) _View.repo_paths 221, _denies_directly 1711 with its
module context 1719-1722, _swallow_capable 1835, _parents_in 4257, _always_runs 4283 (#7216, #7233, #7410), _inner_runs
4645, _is_absence_test 4971, _absence_condition_values 4982.

The artifact (schema rebuild.rfa-ctl-projection/v1; every object's keys sorted, k2's canonical form):
- `schema`, `python` (PYTHON exactly: positions are CPython's); a `projection_sha256` beside them is allowed and not
  read: the projected document records `projection_sha256`, this file's own sha256, so a document names its yardstick;
- `repo_paths`: the sorted paths of the input's K1 ingest `source_files`, skipped rows included. It is recomputed here
  from the input (k1_listing, ingest's listing rules restated) and must be equal;
- `complete`: recomputed from `repo_paths` and the parsed paths, exactly as extract 1720
  ({p in repo_paths ending .py} <= parsed): a cold-cache capture, whose repo_paths read empty, cannot pass it;
- `paths`: {path: leaves} for every `.py` path of `repo_paths` that the old parse parses (in a declared root, and
  ast.parse takes it). Paths with shared bytes are projected under each path (k3's rule).
Per path, five leaf families, each over a domain drawn here from the parsed tree, in ast.walk order:
- import.identity: `module_imports` ([local, target] pairs in the old dict's order), `dynamic_reach` (a bool), and
  `dotted`, [ref, _dotted(node, module_imports)] for every Name and Attribute;
- decode sites, `decode`: every Call whose func is an Attribute named decode (design r2's "last segment is decode"
  reduces to this domain, OQ-A), {call, recv, dotted_recv, decode_key, verifying, authlib}, and for a Name receiver
  only, last_binding_instance and stored_elsewhere. `recv` is checked to be the call's func.value;
- `denies`: every def at any depth, {fn, swallow_capable, dispatch, raw}: dispatch is extract's fail-closed
  _denies_directly (a bool), raw the rule itself, so FA-055's dispatch and FA-056's lexical reading stay separable;
- `runs`: every pair (def f at any depth, node x a Call or Assign in ast.walk(f)), in f's walk order then x's, {fn,
  node, always, always_ncr, inner} (always_ncr is _always_runs with no_claims_returns). The full domain, never capped
  (OQ-D: a capture's timing is in its receipt);
- `absence`: the test of every If, While, IfExp and Assert, {node, is_absence, values}, values the sorted possible
  truth values or null. This domain is wider than production's on purpose: the old core asks these two functions only
  of If tests (and the absence-denial walk's own); the leaf asks them of every test of the four forms, so a kernel
  that agrees only where production happens to call them does not pass.
An answer is true, false, null or a string as its leaf allows, or the sentinel "AttributeError" where the old function
raised it (OQ-10: the only exception the old functions can raise here); `dispatch` never raises and never carries it.
Nodes are k2.refs() refs, never a process id.
Not established: that the yardstick a document names is the one that drew its capture; an artifact's own `projection_sha256` is not read.

Refusals are typed (exit 3) and never a diff: a malformed artifact (its schema or python, a missing
or extra key, a value outside its leaf's set); repo_paths not the input's K1 listing; complete not the recomputation; a
path not in repo_paths, or a parsed .py path missing; for any family, a row whose site the domain lacks, a domain site
with no row, or rows out of domain order. Stdlib only. Pinned by the sha of this file."""
from __future__ import annotations

import argparse
import ast
import hashlib
import json
import platform
import sys
import tempfile
from pathlib import Path

try:
    from . import k1, k2
except ImportError:   # run from a PYTHONPATH that holds oracle/projections itself (the host capture's layout)
    import k1
    import k2

SCHEMA = "rebuild.rfa-ctl-projection/v1"
PYTHON = "3.14.8"
PROJECTION_SHA256 = hashlib.sha256(Path(__file__).read_bytes()).hexdigest()   # the yardstick names itself (C2)
SENTINEL = "AttributeError"
FILE_BYTES_BOUND = 512 * 1024   # pipeline.py's: a larger non-source file is listed as skipped, a larger .py refused
FUNCS = (ast.FunctionDef, ast.AsyncFunctionDef)
TESTED = (ast.If, ast.While, ast.IfExp, ast.Assert)
TOP_KEYS = ("complete", "paths", "python", "repo_paths", "schema")
PATH_KEYS = ("absence", "decode", "denies", "dotted", "dynamic_reach", "module_imports", "runs")
FAMILIES = ("dotted", "decode", "denies", "runs", "absence")
DECODE_KEYS = ("authlib", "call", "decode_key", "dotted_recv", "recv", "verifying")
NAME_RECV_KEYS = ("last_binding_instance", "stored_elsewhere")
DENIES_KEYS = ("dispatch", "fn", "raw", "swallow_capable")
RUNS_KEYS = ("always", "always_ncr", "fn", "inner", "node")
ABSENCE_KEYS = ("is_absence", "node", "values")


class Refused(Exception):
    """An artifact that its input, its own facts or the pinned interpreter contradicts; `kind` names the refusal."""

    def __init__(self, kind, why):
        super().__init__("%s: %s" % (kind, why))
        self.kind = kind


def _bad_path(path: str) -> bool:
    """pipeline.py's _bad_path, restated: ingest refuses such a path and lists no row for it."""
    return path == "" or path.startswith("/") or "\x00" in path or "\\" in path or ".." in path.split("/")


def k1_listing(fixture_dir: Path):
    """(the sorted paths of K1's ingest source_files, the declared roots, the file bytes) for the input, by ingest's own
    listing rules: every file of the triple k1.fixture_triple builds (mode 100644), but a refused path, an oversized .py
    or a .py that is not UTF-8; an oversized other file is listed (skipped: size)."""
    files, decl, _repository, _raw = k1.fixture_triple(fixture_dir)
    decl = {k: v for k, v in decl.items() if not str(k).startswith("_accept_")} if isinstance(decl, dict) else {}
    roots = [str(r).strip("/") for r in (decl.get("app_roots") or []) if isinstance(r, str)]
    out = []
    for path in sorted(files):
        data = files[path]
        if _bad_path(path) or (len(data) > FILE_BYTES_BOUND and path.endswith(".py")):
            continue
        if path.endswith(".py") and len(data) <= FILE_BYTES_BOUND:
            try:
                data.decode("utf-8")
            except UnicodeDecodeError:
                continue
        out.append(path)
    return out, roots, files


def parsed_trees(listing, roots, files) -> dict:
    """The trees the old parse makes: every listed .py path in a declared root that ast.parse takes (pipeline.py parse:
    a SyntaxError, a null byte or a too-deep tree is a gap or a refusal there, and no tree)."""
    out = {}
    for p in listing:
        if not p.endswith(".py") or not any(p == r or p.startswith(r + "/") for r in roots):
            continue
        try:
            out[p] = ast.parse(files[p].decode("utf-8"), filename=p)
        except (SyntaxError, ValueError, RecursionError):
            continue
    return out


def domain_sites(tree: ast.Module) -> dict:
    """Each family's sites, as nodes (runs: (def, node) pairs; absence: the tests), in ast.walk order."""
    out = {f: [] for f in FAMILIES}
    for n in ast.walk(tree):
        if isinstance(n, (ast.Name, ast.Attribute)):
            out["dotted"].append(n)
        if isinstance(n, ast.Call) and isinstance(n.func, ast.Attribute) and n.func.attr == "decode":
            out["decode"].append(n)
        if isinstance(n, FUNCS):
            out["denies"].append(n)
            out["runs"] += [(n, x) for x in ast.walk(n) if isinstance(x, (ast.Call, ast.Assign))]
        if isinstance(n, TESTED):
            out["absence"].append(n.test)
    return out


def _key(row, family):
    """The site a row names: its ref, or [fn ref, node ref] for a runs row."""
    if family == "dotted":
        return row[0]
    if family == "decode":
        return row["call"]
    if family == "denies":
        return row["fn"]
    if family == "runs":
        return [row["fn"], row["node"]]
    return row["node"]


def _site_ref(site, rm):
    return [rm[id(site[0])], rm[id(site[1])]] if isinstance(site, tuple) else rm[id(site)]


def _check_domain(rows, want, where, family):
    if not isinstance(rows, list):
        raise Refused("keys", "%s is not a list of rows" % where)
    got = [json.dumps(_key(r, family)) for r in rows]
    want = [json.dumps(w) for w in want]
    if set(got) - set(want):
        raise Refused("domain-extra", "%s names a site its domain lacks" % where)
    if set(want) - set(got):
        raise Refused("domain-missing", "%s has no row for a site of its domain" % where)
    if got != want:
        raise Refused("domain-order", "%s rows are not exactly its domain in domain order" % where)


def _is_bool(v, sentinel=True):
    return isinstance(v, bool) or (sentinel and v == SENTINEL)


def _is_str_or_null(v):
    return v is None or isinstance(v, str)


def _row_keys(row, keys, where):
    if not isinstance(row, dict) or sorted(row) != sorted(keys):
        raise Refused("keys", "%s does not carry exactly its leaf keys" % where)


def _ref_or_null(v, valid, where):
    if v is not None and json.dumps(v) not in valid:
        raise Refused("value", "%s is neither null nor a ref of the input" % where)


def _check_path(p, leaves, tree, rm, valid):
    where = "paths.%s" % p
    if not isinstance(leaves, dict) or sorted(leaves) != sorted(PATH_KEYS):
        raise Refused("keys", "%s does not carry exactly the leaf families" % where)
    mi = leaves["module_imports"]
    if not (isinstance(mi, list) and all(isinstance(x, list) and len(x) == 2 and all(isinstance(s, str) for s in x)
                                         for x in mi) and len({x[0] for x in mi}) == len(mi)):
        raise Refused("value", "%s.module_imports is not a list of distinct [local, target] pairs" % where)
    if not _is_bool(leaves["dynamic_reach"]):
        raise Refused("value", "%s.dynamic_reach is not a bool" % where)
    sites = domain_sites(tree)
    for fam in FAMILIES:
        _check_domain(leaves[fam], [_site_ref(s, rm) for s in sites[fam]], "%s.%s" % (where, fam), fam)
    for r in leaves["dotted"]:
        if not (isinstance(r, list) and len(r) == 2 and (_is_str_or_null(r[1]) or r[1] == SENTINEL)):
            raise Refused("value", "%s.dotted holds a row that is not [ref, a string or null]" % where)
    for call, r in zip(sites["decode"], leaves["decode"]):
        name_recv = isinstance(call.func.value, ast.Name)
        _row_keys(r, DECODE_KEYS + (NAME_RECV_KEYS if name_recv else ()), "%s.decode row" % where)
        if r["recv"] != rm[id(call.func.value)]:
            raise Refused("value", "%s.decode names a recv that is not its call's receiver" % where)
        _ref_or_null(r["decode_key"], valid, "%s.decode decode_key" % where)
        if not (_is_str_or_null(r["dotted_recv"]) or r["dotted_recv"] == SENTINEL):
            raise Refused("value", "%s.decode dotted_recv is not a string or null" % where)
        if not all(_is_bool(r[k]) for k in ("verifying", "authlib") + (NAME_RECV_KEYS if name_recv else ())):
            raise Refused("value", "%s.decode holds an answer that is not true, false or the sentinel" % where)
    for r in leaves["denies"]:
        _row_keys(r, DENIES_KEYS, "%s.denies row" % where)
        if not (_is_bool(r["swallow_capable"]) and _is_bool(r["dispatch"], sentinel=False) and _is_bool(r["raw"])):
            raise Refused("value", "%s.denies holds an answer outside its set (dispatch is a bool)" % where)
    for r in leaves["runs"]:
        _row_keys(r, RUNS_KEYS, "%s.runs row" % where)
        if not all(_is_bool(r[k]) for k in ("always", "always_ncr", "inner")):
            raise Refused("value", "%s.runs holds an answer that is not true, false or the sentinel" % where)
    for r in leaves["absence"]:
        _row_keys(r, ABSENCE_KEYS, "%s.absence row" % where)
        v = r["values"]
        if not _is_bool(r["is_absence"]) or not (v is None or v == SENTINEL or (
                isinstance(v, list) and all(isinstance(x, bool) for x in v) and v == sorted(set(v)))):
            raise Refused("value", "%s.absence holds values that are not null or sorted distinct bools" % where)


def _sorted_keys(v):
    """The document with every object's keys sorted (the record's canonical form, then k2.dump's bytes)."""
    if isinstance(v, dict):
        return {k: _sorted_keys(v[k]) for k in sorted(v)}
    if isinstance(v, list):
        return [_sorted_keys(x) for x in v]
    return v


def project_artifact(fixture_dir: Path, artifact: dict) -> dict:
    """Project an rfa_ctl artifact, the old core's (from rfa_ctl_capture.py) or the kernel's, after checking it against
    the pinned interpreter, the input and its own domains."""
    if not isinstance(artifact, dict) or sorted(set(artifact) - {"projection_sha256"}) != sorted(TOP_KEYS):
        raise Refused("keys", "the artifact does not carry exactly the top-level keys %s, with or without a "
                      "projection_sha256 beside them (not read)" % (TOP_KEYS,))
    if artifact["schema"] != SCHEMA:
        raise Refused("schema", "the artifact's schema is %r, not %s" % (artifact["schema"], SCHEMA))
    if artifact["python"] != PYTHON or platform.python_version() != PYTHON:
        raise Refused("python", "positions are CPython %s's: the artifact says %r and this projection runs %s" % (
            PYTHON, artifact["python"], platform.python_version()))
    listing, roots, files = k1_listing(fixture_dir)
    if artifact["repo_paths"] != listing:
        raise Refused("repo_paths", "repo_paths is not the input's K1 listing, sorted, skipped rows included")
    trees = parsed_trees(listing, roots, files)
    complete = {p for p in listing if p.endswith(".py")} <= set(trees)
    if artifact["complete"] is not complete:
        raise Refused("complete", "complete is %r and the recomputation (extract 1720) is %r" % (
            artifact["complete"], complete))
    paths = artifact["paths"]
    if not isinstance(paths, dict) or set(paths) - set(listing):
        raise Refused("paths", "paths names a path that is not in repo_paths")
    if set(paths) != set(trees):
        raise Refused("paths", "paths is not exactly the parsed .py paths (one is missing or unparsed)")
    for p in sorted(trees):
        rm = k2.refs(p, trees[p])
        _check_path(p, paths[p], trees[p], rm, {json.dumps(r) for r in rm.values()})
    return _sorted_keys({"schema": SCHEMA, "python": PYTHON, "projection_sha256": PROJECTION_SHA256,
                         "repo_paths": list(listing), "complete": complete,
                         "paths": {p: paths[p] for p in sorted(trees)}})


def project_file(fixture_dir: Path, artifact_path: Path) -> dict:
    """project_artifact over an artifact file; anything unreadable or oddly shaped is a typed refusal too."""
    try:
        art = json.loads(Path(artifact_path).read_text(encoding="utf-8"))
        return project_artifact(fixture_dir, art)
    except Refused:
        raise
    except (OSError, KeyError, TypeError, ValueError, SyntaxError, IndexError, AttributeError, RecursionError) as e:
        raise Refused("malformed", "%s: %s" % (type(e).__name__, str(e)[:300]))


def family_of(pointer: str) -> str:
    """The leaf family a compare diff path falls in: /paths/<path>/<family>/... or a top-level key."""
    parts = pointer.split("/")
    if len(parts) > 3 and parts[1] == "paths":
        return parts[3]
    return parts[1] if len(parts) > 1 else pointer


def compare_pair(fixture_dir: Path, old: Path, new: Path) -> tuple:
    """(report, exit) for the rows form: both sides projected, then oracle/compare.py over the one input."""
    from oracle import compare   # the gate copy's comparator (this form runs with -m from the gate root)
    refused, docs = [], {}
    for side, art in (("old", old), ("new", new)):
        try:
            docs[side] = project_file(fixture_dir, art)
        except Refused as e:
            refused.append({"side": side, "kind": e.kind, "why": str(e)[:300]})
    prov = json.loads((Path(compare.__file__).resolve().parent / "PROVENANCE-FIELDS.json").read_text(encoding="utf-8"))
    manifest = {"set": "rfa-ctl", "class": "pinned", "held_out": False, "inputs": [{"id": "input"}]}
    with tempfile.TemporaryDirectory(prefix="rfa-ctl-") as w:
        for side, doc in docs.items():
            (Path(w) / side).mkdir()
            (Path(w) / side / "input.json").write_bytes(k2.dump(doc))
        res, detail = compare.compare(manifest, Path(w) / "old", Path(w) / "new", prov["fields"])
    report = {"schema": "rebuild.rfa-ctl-compare/v1", "projection_sha256": PROJECTION_SHA256, "refused": refused,
              "c1": res["c1"], "identical": res["identical"], "differing_inputs": res["differing_inputs"],
              "diff_ids": res["diff_ids"], "families": sorted({family_of(d["path"]) for d in detail})}
    return report, (3 if refused else 0 if res["identical"] == res["inputs"] else 1)


def main(argv=None):
    ap = argparse.ArgumentParser(description="P0-7 rfa_ctl projection of an rfa_ctl artifact")
    ap.add_argument("--fixture", required=True)
    ap.add_argument("--artifact", help="one artifact, projected to --out (k3.py's form)")
    ap.add_argument("--old", help="with --new: the rows form, both projected and compared, the report to --out")
    ap.add_argument("--new")
    ap.add_argument("--out", required=True)
    a = ap.parse_args(argv)
    if (a.artifact is None) == (a.old is None or a.new is None) or (a.old is None) != (a.new is None):
        ap.error("give --artifact, or --old and --new")
    if a.artifact is not None:
        try:
            doc = project_file(Path(a.fixture), Path(a.artifact))
        except Refused as e:
            print("rfa_ctl projection: refused, %s" % e)
            return 3
        Path(a.out).write_bytes(k2.dump(doc))
        return 0
    report, rc = compare_pair(Path(a.fixture), Path(a.old), Path(a.new))
    Path(a.out).write_text(json.dumps(report, indent=1, sort_keys=True) + "\n", encoding="utf-8")
    for r in report["refused"]:
        print("rfa_ctl projection: %s refused, %s" % (r["side"], r["why"]))
    print("rfa_ctl compare: C1 %s, %d diff ids in %s" % (report["c1"], len(report["diff_ids"]),
                                                      ", ".join(report["families"]) or "no family"))
    return rc


if __name__ == "__main__":
    sys.exit(main())
