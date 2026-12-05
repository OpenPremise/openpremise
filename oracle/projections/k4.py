"""P0-7: the K4 projection. K4 (RUST-KERNEL-001's fourth kernel unit) is the old core's refusal schedule and census-gate
facts for the FastAPI reader: the ordered refusal stream of extract() (25 stages S00-S24, S10 in six sub-segments), the
guard fields _read_guards settles (optional, requires, role, conditional_on, the used-guard key refusal), the closed
absence reading (_denies_absent and its memo, _local_absence_denial, the absence tests, _reach), the test-source policy,
the settings-flag scope, the in-body tail appended to K3's registration listing and the re-taken guards_effective, the
parse-gap route relevance, the StaticFiles premise and the composed outcome (suppression, de-dup, scope, reasons,
premises, routes_complete). This module reduces either side's K4 artifact to one canonical, key-order-preserving JSON
document per input, so the comparator (oracle/compare.py) judges the kernel byte for byte against the old core. Design
record: P0-7 K4 r3 (2ce9ba66: r2 with rulings 13-18 applied), read and ruled before code.

    old:    env PYTHONPATH=OLD_CHECKOUT:GATE/oracle/projections python3.14 -s -B HOST/k4_capture.py --fixture DIR --out k4.json
    kernel: python3.14 -E -s -B -m oracle.projections.k4 --fixture DIR --artifact KERNEL.json [--k3 K3.json] --out k4.json

Both sides go through project_artifact() here. The old side's artifact is made in process by the host file k4_capture.py
(it imports the closed old core, which nothing in the open package may import), with k2.refs() for node identity and
this module's domains, so both sides name nodes and draw domains the same way. K3's projection document for the same
input is the third input (design (b)): the in-body tail is appended to K3's registration listing, keyed by K3's row;
it is read from --k3 or, absent that, from the artifact's own `k3` key (the capture embeds it).

The facts, at assure/checkers/identity/adapters/python_fastapi/extract.py (668d7a3e line numbers; the K4 definitions
are byte-identical at the comparator's old sha 343cd51a, design (a) C1): extract 7384-7556 (the schedule, with
_scoped_refusal 7377-7381), _read_guards 5696-5746 and _guard_used 5887-5899, find_inbody_guards 2579-2608 and the
_routes tail 3635-3643 with guards_effective 44-59 and _ids 3725-3732, _denies_absent 5263-5267 / _denies_absent_uncached
5300-5381 / _local_absence_denial 5057-5106 / _is_absence_test 4943-4951 / _absence_condition_values 4954-5006 / _reach
5956-5988, _test_guard_effect 279-284 with pipeline.py 180-337 and _attachment_assessment 354-845 (ruling 6),
_settings_ref 93-98 / _settings_test 105-119 / _settings_flag_scope 126-144, _route_registering_gaps 4848-4887, the
StaticFiles premise 813-815 / 931-935 / 7507-7514, and the census gates G01-G24 of design (b)'s table.

**Domains** (drawn here from the input, so both sides see the same ones; an artifact off a domain is refused, exit 3):
STAGES, the fixed 30-segment vocabulary; G, every declared guard index; D_abs, the functions the artifact's memo holds
(a subset of S's defs that must hold every guard's definition function); T(fn), the tests of If/While/IfExp/Assert in
fn's own nodes; IF(path) and ATTR(path); and SITES(gate), each gate's syntactic superset keyed by its attribution key
(ruling 9: a K4-stage refusal attributes to exactly one site of exactly one gate, else exit 3; ruling 16: one site per
key). Stream entries are full in K4's own stages (S01, S05-S11, S13-S15, S21, S24) and foreign elsewhere (ruling 3:
{class, path | pointer, _scoped, key_sha256}; ruling 14: S00, S12, S23 foreign). Ruling 18: a foreign entry carrying a
resolved StaticFiles mount refusal's class and path is refused. `outcome` and `order` are checked as well as projected
(ruling 4): kept, duplicates, scoped, reasons, premises and routes_complete are recomputed by facts 3-10, and
guards_effective, bypass_witnesses, guard_order and protected from K3's listing, the tail and guards[].optional. The
settings marks map is recomputed from `scope`. Each artifact records `python`, which must be PYTHON exactly, and the
projected document records `projection_sha256`, this file's own sha256. Any malformed artifact is a typed refusal (exit
3), AttributeError and RecursionError included (K2's standard). Stdlib only. Pinned by the sha of this
file."""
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

SCHEMA = "rebuild.k4-projection/v1"
PYTHON = "3.14.8"
PROJECTION_SHA256 = hashlib.sha256(Path(__file__).read_bytes()).hexdigest()   # the yardstick names itself (C2)
STAGES = ("S00", "S01", "S02", "S03", "S04", "S05", "S06", "S07", "S08", "S09", "S10a", "S10b", "S10c", "S10d", "S10e",
          "S10f", "S11", "S12", "S13", "S14", "S15", "S16", "S17", "S18", "S19", "S20", "S21", "S22", "S23", "S24")
K4_STAGES = frozenset({"S01", "S05", "S06", "S07", "S08", "S09", "S10a", "S10b", "S10c", "S10d", "S10e", "S10f", "S11",
                       "S13", "S14", "S15", "S21", "S24"})
FULL_KEYS = ("class", "rule", "expected", "actual", "stage")   # pipeline.refusal's five, plus exactly one of path | pointer
SUPPRESSED = frozenset({("unknown_guard_form", "store_not_allowed"), ("reflection_primitive", "dependency_overrides")})
SCOPED_POINTER = re.compile(r"^/credentials/\d+/(read_site|key_source|expiry_source)$")
AT_RE = re.compile(r"\bat (\S+?):(\d+)\b")
GUARD_KEYS = ("in_gap", "has_body", "definition", "fn", "locator", "denies_absent", "beyond_reach", "optional", "recognised",
              "refusal", "requires", "role", "conditional_on", "key_pending", "used")
ORDER_KEYS = ("row", "id", "guards_effective", "bypass_witnesses", "guard_order", "protected", "protected_by")
FUNCS = (ast.FunctionDef, ast.AsyncFunctionDef)
TESTS = (ast.If, ast.While, ast.IfExp, ast.Assert)
COMPOSERS = ("include_router", "mount")
# gate -> (segments, [(class, rule | None for any, location: "pointer" | "path")], key kind)
# key kinds: pointer; fileline (path is <file>:<line>); fileline+at (and actual's trailing `at <p>:<l>` must agree);
# file+at (path is a file, actual's `at` names the site); repo (path is a repository path); path_rule; rule_name;
# census (path is a census path, actual's trailing `at <path>:1`)
GATES = {
    "G01": ({"S01"}, [("definition_absent", "locator", "pointer"), ("guard_shape", "optional", "pointer"),
                      ("guard_shape", "requires", "pointer")], "pointer"),
    "G02": ({"S01"}, [("definition_mismatch", "role", "path"), ("guard_shape", "requires", "path")], "fileline"),
    "G03": ({"S01"}, [("unknown_guard_form", "wrapper_not_allowed", "path")], "fileline"),
    "G04": ({"S05"}, [("unknown_guard_form", "form", "path"), ("definition_absent", "definition", "path"),
                      ("guard_shape", "denial", "path")], "path_rule"),
    "G05": ({"S06"}, [("definition_absent", None, "path"), ("ambiguous_definition", None, "path")], "rule_name"),
    "G06": ({"S07"}, [("unknown_guard_form", "wrapper_not_allowed", "path")], "fileline"),
    "G07": ({"S07"}, [("unknown_guard_form", "store_not_allowed", "path"), ("reflection_primitive", "call", "path")], "fileline"),
    "G08": ({"S08"}, [("unknown_guard_form", "refusal_path_code", "path")], "fileline"),
    "G09": ({"S08"}, [("unknown_registration_form", "router_subclass", "path")], "fileline"),
    "G10": ({"S08"}, [("shadowed_import", "import", "path")], "repo"),
    "G11": ({"S09"}, [("unknown_registration_form", "router_construction", "path")], "fileline"),
    "G12": ({"S10a"}, [("dynamic_registration", "registration", "path")], "file+at"),
    "G13": ({"S10b"}, [("undeclared_app_object", "app_objects", "path")], "fileline"),
    "G14": ({"S10c"}, [("dynamic_registration", "composition_unfollowed", "path")], "fileline"),
    "G15": ({"S10d"}, [("reflection_primitive", "module_attribute_write", "path"),
                       ("reflection_primitive", "module_value_use", "path")], "fileline+at"),
    "G16": ({"S10e"}, [("dynamic_registration", "composition_unfollowed", "path")], "fileline+at"),
    "G17": ({"S10f"}, [("reflection_primitive", "reflection_gate", "path")], "fileline+at"),
    "G18": ({"S11"}, [("conditional_registration", "registration", "path")], "file+at"),
    "G19": ({"S13"}, [("shadowed_name", "name", "path")], "file+at"),
    "G20": ({"S14"}, [("shadowed_import", "import", "path")], "repo"),
    "G21": ({"S15"}, [("reflection_primitive", "dependency_overrides", "path"), ("reflection_primitive", "call", "path")], "file+at"),
    "G22": ({"S21"}, [("guard_shape", "key", "pointer")], "pointer"),
    "G23": ({"S24"}, [("unknown_registration_form", "registration", "pointer")], "pointer"),
    "G24": ({"S24"}, [("unknown_registration_form", "registration", "path")], "census"),
}

Inconsistent = k2.Inconsistent   # one refusal class for every projection


def key_sha256(r: dict) -> str:
    """Fact 4's de-dup key, digested as compare.canon would write it (compact JSON, ensure_ascii False), UTF-8."""
    key = [r["class"], r["rule"], r.get("path"), r.get("pointer"), r["expected"], r["actual"]]
    return hashlib.sha256(json.dumps(key, sort_keys=False, separators=(",", ":"), ensure_ascii=False).encode("utf-8")).hexdigest()


def is_test_module(path: str, paths) -> bool:
    """pipeline.py:196-198 over the effective paths (`()` when the census is not cached)."""
    return any(root == "." or path == root or path.startswith(root + "/") for root in paths)


def normalised(path) -> str:
    """extract 7480-7482: the suppression's path, one trailing :<digits> removed."""
    path = str(path or "")
    if path.rpartition(":")[2].isdigit():
        path = path.rpartition(":")[0]
    return path


def guards_effective(listing, route_index) -> list:
    """extract.py:44-59, restated (K3 restates the same 16 lines)."""
    out = []
    for i, e in enumerate(listing):
        if i == route_index:
            continue
        gid, bypassed, inbody = (tuple(e) + (False, False))[:3]
        if gid is None or bypassed or inbody:
            continue
        if gid not in out:
            out.append(gid)
    return out


def fileline(path: str, node) -> str:
    return "%s:%d" % (path, node.lineno)


def site_members(tree: ast.Module, path: str) -> dict:
    """{gate: set of attribution keys} for one tree: each gate's syntactic superset, one site per key (ruling 16)."""
    s = {g: set() for g in GATES}
    s["G08"].add("%s:1" % path)
    for n in tree.body:
        s["G06"].add(fileline(path, n))
        if isinstance(n, ast.Assign):
            s["G11"].add(fileline(path, n))
        if isinstance(n, FUNCS + (ast.ClassDef, ast.Assign)):
            s["G19"].add(fileline(path, n))
        if isinstance(n, (ast.If, ast.Try, ast.With)) or (hasattr(ast, "TryStar") and isinstance(n, ast.TryStar)):
            s["G18"] |= {fileline(path, c) for c in ast.walk(n) if isinstance(c, ast.Call)}
        if isinstance(n, FUNCS):
            for st in n.body:
                if isinstance(st, (ast.If, ast.Try, ast.With)) or (hasattr(ast, "TryStar") and isinstance(st, ast.TryStar)):
                    s["G18"] |= {fileline(path, c) for c in ast.walk(st) if isinstance(c, ast.Call)}
    for n in ast.walk(tree):
        if isinstance(n, FUNCS + (ast.ClassDef,)):
            for d in n.decorator_list:
                s["G03"].add(fileline(path, d)); s["G08"].add(fileline(path, d)); s["G16"].add(fileline(path, d))
            if isinstance(n, ast.ClassDef):
                s["G08"].add(fileline(path, n))
                if n.bases:
                    s["G09"].add(fileline(path, n))
        if isinstance(n, (ast.For, ast.While) + FUNCS):
            for st in n.body:
                s["G12"] |= {fileline(path, c) for c in ast.walk(st) if isinstance(c, ast.Call)}
        if isinstance(n, ast.Compare):
            s["G02"].add(fileline(path, n))
        if isinstance(n, (ast.Attribute, ast.Subscript)) and isinstance(n.ctx, (ast.Store, ast.Del)):
            s["G07"].add(fileline(path, n))
        if isinstance(n, (ast.Attribute, ast.Name, ast.Global, ast.Call)):
            s["G07"].add(fileline(path, n))
        if isinstance(n, (ast.Attribute, ast.Call)):
            s["G08"].add(fileline(path, n))
        if isinstance(n, ast.Call):
            s["G14"].add(fileline(path, n)); s["G15"].add(fileline(path, n)); s["G17"].add(fileline(path, n)); s["G21"].add(fileline(path, n))
            if isinstance(n.func, ast.Attribute) and n.func.attr in COMPOSERS:
                s["G13"].add(fileline(path, n))
        if isinstance(n, ast.AugAssign):
            s["G14"].add(fileline(path, n)); s["G15"].add(fileline(path, n)); s["G21"].add(fileline(path, n))
        if isinstance(n, ast.Attribute) and n.attr in COMPOSERS + ("add_api_route", "routes"):
            s["G14"].add(fileline(path, n))
        if isinstance(n, (ast.Assign, ast.AnnAssign, ast.Delete, ast.Name, ast.Attribute)):
            s["G15"].add(fileline(path, n))
        if isinstance(n, ast.Assign):
            s["G21"].add(fileline(path, n))
        if isinstance(n, (ast.Name, ast.Attribute)) and isinstance(n.ctx, ast.Load):
            s["G16"].add(fileline(path, n))
        if isinstance(n, (ast.Import, ast.ImportFrom, ast.Name, ast.Attribute, ast.Call)):
            s["G17"].add(fileline(path, n))
    return s


def declared_names(decl: dict) -> list:
    """extract.py:2535-2555 _declared_names, restated for G05's sites: (field, dotted name) for every qualified name the
    declaration carries, with the old core's field labels (`guard.definition`, `credential.issuer` / `.issuers` /
    `.verifier`, and the seven declaration lists by their own names); a str, a list of them or a dict's name /
    definition / module."""
    out = []

    def add(field, v):
        if isinstance(v, str) and v:
            out.append((field, v))
        elif isinstance(v, (list, tuple)):
            for x in v:
                add(field, x)
        elif isinstance(v, dict):
            add(field, v.get("name") or v.get("definition") or v.get("module"))
    for g in decl.get("guards") or []:
        if isinstance(g, dict):
            add("guard.definition", g.get("definition"))
    for c in decl.get("credentials") or []:
        if isinstance(c, dict):
            for k in ("issuer", "issuers", "verifier"):
                add("credential." + k, c.get(k))
    for k in ("issuers", "credential_checks", "registration_helpers", "registration_routes", "revokers", "signout_views",
              "elevation_writers"):
        add(k, decl.get(k))
    return out


def sites(trees: dict, decl: dict, guards: list, repo_paths: list) -> dict:
    """{gate: set of keys} over every tree, the declaration and the repository listing."""
    out = {g: set() for g in GATES}
    for p, t in trees.items():
        for g, keys in site_members(t, p).items():
            out[g] |= keys
    n = len([g for g in decl.get("guards") or [] if isinstance(g, dict)])
    for i in range(n):
        out["G01"] |= {"/guards/%d/%s" % (i, f) for f in ("locator", "optional", "requires")}
        out["G22"].add("/guards/%d/key" % i)
    # find_guard_shape_faults 2500-2513 reads view.guards, which extract 7430 rebinds to _read_guards' rows: the file of
    # each guard's settled `locator`, or "" when it has none
    files = {str(g["locator"] or "").rsplit(":", 1)[0] if ":" in str(g["locator"] or "") else str(g["locator"] or "") for _i, g in guards}
    out["G04"] = {json.dumps([f, rule]) for f in files for rule in ("form", "definition", "denial")}
    out["G05"] = {json.dumps([f, name]) for f, name in declared_names(decl)}
    out["G10"] = out["G20"] = set(repo_paths) | set(trees)
    out["G23"] = {"/ingest_sha256"}
    out["G24"] = set(repo_paths)
    return out


def gate_of(segment: str, r: dict) -> str:
    """The one gate a K4-stage refusal belongs to by (segment, class, rule, location field), else refused."""
    loc = "pointer" if "pointer" in r else "path"
    hits = [g for g, (segs, rows, _k) in GATES.items() if segment in segs
            and any(c == r["class"] and (rule is None or rule == r["rule"]) and l == loc for c, rule, l in rows)]
    if len(hits) != 1:
        raise Inconsistent("a K4-stage refusal in %s (%s/%s at %s) is in %s gate(s), not one" % (
            segment, r["class"], r["rule"], loc, len(hits)))
    return hits[0]


def attribute(gate: str, r: dict, site_keys: set, where: str) -> str:
    """Ruling 9: every key field the gate lists names one site, the same one; zero or more than one is exit 3."""
    kind = GATES[gate][2]
    named = []
    if kind == "pointer":
        named = [r.get("pointer")]
    elif kind in ("fileline", "fileline+at", "file+at", "census"):
        path = r.get("path")
        if kind == "fileline":
            named = [path]
        elif kind == "fileline+at":
            named = [path] + ["%s:%s" % m for m in AT_RE.findall(r.get("actual", ""))]
        elif kind == "file+at":
            ats = ["%s:%s" % m for m in AT_RE.findall(r.get("actual", ""))]
            if not ats or any(a.rpartition(":")[0] != path for a in ats):
                raise Inconsistent("%s: a %s refusal's actual names no `at <path>:<line>` of its path %r" % (where, gate, path))
            named = ats
        else:   # census: the actual's trailing `at <path>:1` is the one key field (design (b) G24)
            m = AT_RE.findall(r.get("actual", ""))
            tail = "%s:%s" % m[-1] if m else None
            if tail != "%s:1" % path:
                raise Inconsistent("%s: a G24 refusal's trailing `at` %r does not name its path %r" % (where, tail, path))
            named = [path]
    elif kind == "repo":
        named = [r.get("path")]
    elif kind == "path_rule":
        named = [json.dumps([r.get("path"), r["rule"]])]
    elif kind == "rule_name":
        named = [json.dumps([r["rule"], str(r.get("expected", "")).split(" under one import root")[0]])]
    distinct = set(named)
    if len(distinct) != 1 or next(iter(distinct)) not in site_keys:
        raise Inconsistent("%s: a %s refusal names %d site(s) of its gate (%s), not exactly one" % (
            where, gate, len(distinct & site_keys), sorted(distinct)[:3]))
    return next(iter(distinct))


def check_stream(stream, dom_sites, static_mounts) -> tuple:
    """Fact 5's copies, by stage; returns (positions: [(segment, entry)], digests, full-ness) after the form checks."""
    if not isinstance(stream, list) or [s for s, _ in stream] != list(STAGES):
        raise Inconsistent("stream is not exactly the %d stages in order" % len(STAGES))
    mounts = {(r["class"], r.get("path")) for _at, _p, r, _o in static_mounts}
    positions, digests = [], []
    for seg, entries in stream:
        if not isinstance(entries, list):
            raise Inconsistent("stream %s is not a list" % seg)
        for r in entries:
            if not isinstance(r, dict):
                raise Inconsistent("stream %s holds a non-dict entry" % seg)
            if ("path" in r) == ("pointer" in r):   # exactly one location field: this check alone owns that discipline
                raise Inconsistent("stream %s: an entry has both or neither of path | pointer" % seg)
            rest = [k for k in r if k not in ("path", "pointer")]   # the keys beside the location field(s)
            if seg in K4_STAGES:
                if list(r) != sorted(r) or rest != sorted(FULL_KEYS + ("_scoped",)) or not isinstance(r["_scoped"], bool):
                    raise Inconsistent("stream %s (a K4 stage) holds an entry that is not exactly the full sorted refusal with its _scoped mark" % seg)
                gate = gate_of(seg, r)
                attribute(gate, r, dom_sites[gate], "stream %s" % seg)
                digests.append(key_sha256(r))
            else:
                if rest != ["class", "_scoped", "key_sha256"] or list(r)[0] != "class" or list(r)[-2:] != rest[1:] \
                        or not isinstance(r["_scoped"], bool) or not (isinstance(r["key_sha256"], str) and len(r["key_sha256"]) == 64):
                    raise Inconsistent("stream %s (foreign) holds an entry that is not {class, path | pointer, _scoped, key_sha256}" % seg)
                if (r["class"], r.get("path")) in mounts:   # ruling 18: the one dict-equality test the foreign form cannot recompute
                    raise Inconsistent("stream %s: a foreign entry carries a StaticFiles mount refusal's class and path" % seg)
                digests.append(r["key_sha256"])
            positions.append((seg, r))
    return positions, digests


def recompute_outcome(positions, digests, tp, gaps, static_mounts, decl, art_outcome) -> dict:
    """Facts 3-10 over the stream, the test policy, the gaps and the mounts; refuses on any disagreement."""
    eff = tuple(tp["effective_paths"])
    suppressed, kept, seen, dups, first = [], [], {}, [], {}
    for pos, (seg, r) in enumerate(positions):
        full = seg in K4_STAGES
        if full and (r["class"], r["rule"]) in SUPPRESSED and r["stage"] == "extract" and is_test_module(normalised(r.get("path")), eff):
            suppressed.append([pos, normalised(r.get("path"))])
            continue
        d = digests[pos]
        if d in seen:
            dups.append([pos, seen[d]])
        else:
            seen[d] = pos
            kept.append(pos)
    for pos, _p in tp["suppressed"]:
        if positions[pos][0] not in K4_STAGES:
            raise Inconsistent("test_policy.suppressed names a foreign entry (position %d), which carries no rule or stage" % pos)
    if [list(x) for x in tp["suppressed"] if positions[x[0]][0] in K4_STAGES] != suppressed:
        raise Inconsistent("test_policy.suppressed is not the suppression of fact 3 over the stream")
    scoped = []
    for pos in kept:
        r = positions[pos][1]
        if r["_scoped"]:
            scoped.append([pos, "mark"])
        elif SCOPED_POINTER.match(r.get("pointer") or ""):
            scoped.append([pos, "pointer"])
    scoped_set = {p for p, _ in scoped}
    reasons = {}
    for pos in kept:
        if pos in scoped_set:
            continue
        r = positions[pos][1]
        loc = r.get("path") or r.get("pointer")   # 7502: an empty path falls through to an absent pointer, `None`
        reasons.setdefault("%s:%s" % (r["class"], loc), []).append(pos)
    for path, registering in gaps:
        if registering:
            reasons.setdefault("parse_error:%s" % path, []).append(path)
    kept_full = {pos: positions[pos][1] for pos in kept if positions[pos][0] in K4_STAGES}
    kept_digests = {digests[pos] for pos in kept}
    kept_out = list(kept)
    premises_sf, outcomes, seen_premises = [], {}, []
    order = sorted(static_mounts, key=lambda row: (row[0].rsplit(":", 1)[0], int(row[0].rsplit(":", 1)[1])))
    present = set()
    for at, premise, refusal, _o in order:
        label = "static:%s" % at
        if reasons:
            stripped = dict(refusal)
            stripped["_scoped"] = False
            if any(f == stripped for f in kept_full.values()) or label in present:
                outcomes[at] = "refusal_present"
            else:
                kept_out.append(label)
                present.add(label)
                outcomes[at] = "refusal_appended"
        else:
            if premise in seen_premises:
                raise Inconsistent("static_mounts: the premise of %s occurs twice (fact 7's membership test would hide it)" % at)
            seen_premises.append(premise)
            premises_sf.append(["staticfiles:%s" % at, premise])
            outcomes[at] = "premise"
    for at, _p, refusal, _o in static_mounts:
        label = "static:%s" % at
        stripped = dict(refusal); stripped["_scoped"] = False
        if label in present or any(f == stripped for f in kept_full.values()):
            reasons.setdefault("%s:%s" % (refusal["class"], refusal["path"]), []).append(label)
    if [[at, o] for at, _p, _r, o in static_mounts] != [[at, outcomes[at]] for at, _p, _r, _o in static_mounts]:
        raise Inconsistent("static_mounts outcomes are not fact 7's over the reasons")
    declared = decl.get("registrations_complete") is False
    if declared:
        reasons.setdefault("registrations_incomplete_declared:/registrations_complete", []).append("declared")
    premises = []
    if not reasons:
        comp = [p for o, p in art_outcome["premises"] if o == "composition"]
        if len(comp) != 1 or art_outcome["premises"][0][0] != "composition":
            raise Inconsistent("outcome.premises does not open with the composition premise when reasons are empty")
        premises.append(["composition", comp[0]])
        if tp["test_premise"] is not None:
            premises.append(["test-module", tp["test_premise"]])
        premises += premises_sf
    want = {"kept": kept_out, "duplicates": dups, "scoped": scoped,
            "reasons": [[k, sorted(reasons[k], key=json.dumps)] for k in sorted(reasons)],
            "registrations_incomplete_declared": declared, "premises": premises, "routes_complete": not reasons}
    for k, v in want.items():
        got = art_outcome.get(k)
        if k == "reasons":
            got = [[r, sorted(src, key=json.dumps)] for r, src in got] if isinstance(got, list) else got
        if got != v:
            raise Inconsistent("outcome.%s is not fact %s's recomputation: %s vs %s" % (
                k, {"kept": 4, "duplicates": 4, "scoped": 5, "reasons": 6, "premises": 9, "routes_complete": 10}.get(k, 8),
                json.dumps(got)[:160], json.dumps(v)[:160]))
    return want


def check_order(order, inbody, k3regs, guards_by_id):
    """Fact 11 and 12 over K3's listing followed by the tail, per K3 row (ruling 1: equal to guards_effective_k3)."""
    if not isinstance(order, list) or len(order) != len(k3regs):
        raise Inconsistent("order is not one row per K3 registration")
    tails = {json.dumps(k): v for k, v in inbody}
    if len(tails) != len(inbody):
        raise Inconsistent("inbody holds a handler key twice")
    want_keys = []
    for r in k3regs:   # find_inbody_guards reads (handler, its bound params) only, so one answer per K3 handler
        k = json.dumps(r["handler"])
        if k not in want_keys:
            want_keys.append(k)
    if list(tails) != want_keys:
        raise Inconsistent("inbody is not keyed by exactly K3's handlers in K3 row order (a tail on a listing that is not K3's)")
    for i, (row, r) in enumerate(zip(order, k3regs)):
        if list(row) != list(ORDER_KEYS) or row["row"] != i or row["id"] != r["id"]:
            raise Inconsistent("order[%d] does not carry exactly the K4 fields for K3 row %d" % (i, i))
        ib = tails[json.dumps(r["handler"])]
        tail = [(gid, byp, True) for gid, byp, _t in ib["tail"]]
        if any(t is not True for _g, _b, t in ib["tail"]):
            raise Inconsistent("inbody tail entries must be (gid, bypassed, true)")
        listing = [(gid, byp, False) for gid, byp in r["listing_k3"]] + tail
        eff = guards_effective(listing, r["route_index"])
        if eff != r["guards_effective_k3"]:
            raise Inconsistent("order[%d].guards_effective re-taken differs from K3's guards_effective_k3 (fact 11)" % i)
        if row["guards_effective"] != eff:
            raise Inconsistent("order[%d].guards_effective is not guards_effective over K3's listing + the tail" % i)
        witnesses = [j for j, (gid, byp, _ib) in enumerate(listing) if gid is not None and byp and gid not in eff]
        if row["bypass_witnesses"] != witnesses:
            raise Inconsistent("order[%d].bypass_witnesses is not the bypassed positions off guards_effective" % i)
        if row["guard_order"] != ("bypassed" if witnesses else "effective"):
            raise Inconsistent("order[%d].guard_order disagrees with its bypass witnesses" % i)
        first = next((gid for gid in eff if not guards_by_id.get(gid, {}).get("optional", False)), None)
        protected = first is not None or ib["guard"] is not None
        by = first if first is not None else ("inbody" if ib["guard"] is not None else None)
        if row["protected"] != protected or row["protected_by"] != by:
            raise Inconsistent("order[%d].protected / protected_by is not fact 12's" % i)


def _refs_index(trees: dict) -> tuple:
    """(valid ref set, {json ref: node}, {path: rmap})."""
    valid, by_ref, rmaps = set(), {}, {}
    for p, t in trees.items():
        rm = k2.refs(p, t)
        rmaps[p] = rm
        nodes = {id(n): n for n in ast.walk(t)}
        for nid, ref in rm.items():
            j = json.dumps(ref)
            valid.add(j)
            if nid in nodes:
                by_ref[j] = nodes[nid]
    return valid, by_ref, rmaps


def own_tests(fn) -> list:
    """T(fn): the test of every If, While, IfExp and Assert among fn's own nodes (extract.py:8158-8171 _own_nodes)."""
    out, todo = [], list(fn.body)
    while todo:
        n = todo.pop()
        if isinstance(n, TESTS):
            out.append(n.test)
        if isinstance(n, FUNCS + (ast.ClassDef,)):
            todo.extend(n.decorator_list + (list(n.args.defaults) if not isinstance(n, ast.ClassDef) else list(n.bases)))
            continue
        if isinstance(n, ast.Lambda):
            continue
        todo.extend(ast.iter_child_nodes(n))
    return out


def project_artifact(fixture_dir: Path, artifact: dict, k3doc: dict | None = None) -> dict:
    """Project a K4 artifact, the old core's (from k4_capture.py) or the kernel's, after checking it against the pinned
    interpreter, the input, K3's document and its own facts."""
    if artifact.get("python") != PYTHON or platform.python_version() != PYTHON:
        raise Inconsistent("positions are CPython %s's: the artifact says %r and this projection runs %s" % (
            PYTHON, artifact.get("python"), platform.python_version()))
    k3doc = k3doc if k3doc is not None else artifact["k3"]
    if k3doc.get("schema") != "rebuild.k3-projection/v1":
        raise Inconsistent("the K3 document is not a rebuild.k3-projection/v1 document")
    basis = artifact["basis"]
    trees = k2.parse_trees(fixture_dir, basis["trees"])
    if sorted(basis["trees"]) != list(k3doc["basis"]["trees"]):
        raise Inconsistent("K3's document is not over the same trees")
    decl = json.loads((fixture_dir / "declaration.json").read_bytes())
    repo_paths = sorted(p.relative_to(fixture_dir).as_posix() for p in fixture_dir.rglob("*")
                        if p.is_file() and not p.is_symlink() and "__pycache__" not in p.relative_to(fixture_dir).parts
                        and p.relative_to(fixture_dir).as_posix() != "declaration.json")
    valid, by_ref, rmaps = _refs_index(trees)
    # G: every declared guard index, in declaration order
    guards = artifact["guards"]
    n_guards = len([g for g in decl.get("guards") or [] if isinstance(g, dict)])
    if [i for i, _g in guards] != list(range(n_guards)) or any(list(g) != list(GUARD_KEYS) for _i, g in guards):
        raise Inconsistent("guards is not exactly G (every declared guard index) with the K4 fields")
    for i, g in guards:
        if g["denies_absent"] not in (True, False, None) or (g["has_body"] is False and g["denies_absent"] is not None):
            raise Inconsistent("guards[%d].denies_absent is not true/false/null (null when there is no body)" % i)
        if ("used" in g and g["used"] is not None) != bool(g["key_pending"]):
            raise Inconsistent("guards[%d].used is present exactly when key_pending" % i)
    guards_by_id = {}
    for (i, g), gd in zip(guards, [x for x in decl.get("guards") or [] if isinstance(x, dict)]):
        guards_by_id[gd.get("id")] = g   # last wins on a duplicate id (fact 12)
    # D_abs: the memo's functions, a subset of S's defs holding every guard's definition function
    absence = artifact["absence"]
    memo_refs = [json.dumps(fn) for fn, _v in absence["denies_absent"]]
    if len(set(memo_refs)) != len(memo_refs):
        raise Inconsistent("absence.denies_absent holds a function twice")
    for j in memo_refs:
        if j not in by_ref or not isinstance(by_ref[j], FUNCS):
            raise Inconsistent("absence.denies_absent names a function outside S: %s" % j[:120])
    for i, g in guards:
        if g["fn"] is not None and json.dumps(g["fn"]) not in memo_refs:
            raise Inconsistent("guards[%d]'s definition function is missing from D_abs" % i)
    d_abs = sorted(memo_refs)
    if sorted(json.dumps(fn) for fn, _v in absence["local"]) != d_abs or sorted(json.dumps(fn) for fn, _v in absence["reach"]) != d_abs:
        raise Inconsistent("absence.local / absence.reach are not exactly over D_abs")
    if [json.dumps(x) for x in absence["beyond_reach"]] != sorted(json.dumps(x) for x in absence["beyond_reach"]):
        raise Inconsistent("absence.beyond_reach is not sorted")
    want_tests = []
    for j in sorted(memo_refs, key=lambda j: json.loads(j)):
        fn = by_ref[j]
        p = json.loads(j)[0]
        want_tests += [json.dumps(rmaps[p][id(t)]) for t in own_tests(fn)]
    if sorted(json.dumps(t) for t, _v in absence["tests"]) != sorted(want_tests):
        raise Inconsistent("absence.tests is not exactly T over D_abs")
    # settings: refs over ATTR, tests over IF, marks recomputed from scope
    settings = artifact["settings"]
    if sorted(settings) != sorted(trees):
        raise Inconsistent("settings is not keyed by exactly the basis trees")
    for p, t in trees.items():
        rm = rmaps[p]
        s = settings[p]
        if [json.dumps(r) for r, _v in s["refs"]] != [json.dumps(rm[id(n)]) for n in ast.walk(t) if isinstance(n, ast.Attribute)]:
            raise Inconsistent("settings.%s.refs is not exactly ATTR(%s)" % (p, p))
        if [json.dumps(r) for r, _v in s["tests"]] != [json.dumps(rm[id(n)]) for n in ast.walk(t) if isinstance(n, ast.If)]:
            raise Inconsistent("settings.%s.tests is not exactly IF(%s)" % (p, p))
        marks = {}
        for st_ref, conds in s["scope"]:
            st = by_ref.get(json.dumps(st_ref))
            if st is None:
                raise Inconsistent("settings.%s.scope names a node the input does not have" % p)
            for n in ast.walk(st):
                if id(n) in rm:
                    marks[json.dumps(rm[id(n)])] = conds
        got = {json.dumps(r): c for r, c in s["marks"]}
        if got != marks:
            raise Inconsistent("settings.%s.marks is not recomputed from scope" % p)
    # the stream, its gates and the outcome
    static_mounts = artifact["static_mounts"]
    for row in static_mounts:
        if not (isinstance(row, list) and len(row) == 4 and isinstance(row[2], dict) and row[2].get("path") == row[0]):
            raise Inconsistent("static_mounts rows are [at, premise, refusal, outcome] with the refusal at its mount")
    dom_sites = sites(trees, decl, guards, repo_paths)
    positions, digests = check_stream(artifact["stream"], dom_sites, static_mounts)
    tp = artifact["test_policy"]
    for row in tp["guard_effect"]:   # [site, call ref, path, ids in, ids out]: the call is a Call node of the input
        if not (isinstance(row, list) and len(row) == 5 and row[0] in ("objects", "middleware", "include")
                and isinstance(by_ref.get(json.dumps(row[1])), ast.Call)):
            raise Inconsistent("test_policy.guard_effect rows are [site, call ref, path, ids in, ids out], the call a Call node of the input")
    gaps = artifact["gaps"]
    if sorted(p for p, _r in gaps) != sorted(basis.get("gaps") or []):
        raise Inconsistent("gaps is not exactly over the parse record's gaps")
    if tp["census_cached"] is False and tp["effective_paths"] != []:
        raise Inconsistent("effective_paths must be [] when the census is not cached")
    ignored_is_test = any(is_test_module(p, tuple(tp["effective_paths"])) for p in tp["ignored"])
    if (tp["test_premise"] is not None) != ignored_is_test:
        raise Inconsistent("test_policy.test_premise exists exactly when an ignored path is a test module under the effective paths")
    recompute_outcome(positions, digests, tp, gaps, static_mounts, decl, artifact["outcome"])
    check_order(artifact["order"], artifact["inbody"], k3doc["registrations"], guards_by_id)
    for key in ("guards", "absence", "settings", "inbody", "static_mounts"):
        k2._check_refs(artifact[key], {"paths": set(trees), "refs": valid}, key)
    doc = {"schema": SCHEMA, "python": PYTHON, "projection_sha256": PROJECTION_SHA256,
           "basis": {"trees": sorted(basis["trees"]), "gaps": list(basis.get("gaps") or [])},
           "stream": [[s, list(e)] for s, e in artifact["stream"]],
           "guards": [[i, {k: g[k] for k in GUARD_KEYS}] for i, g in guards],
           "absence": {k: absence[k] for k in ("denies_absent", "beyond_reach", "local", "tests", "reach")},
           "test_policy": {k: tp[k] for k in ("declared_paths", "census_cached", "effective_paths", "guard_effect",
                                               "attachment_ignored", "suppressed", "ignored", "test_premise")},
           "settings": {p: {k: settings[p][k] for k in ("refs", "tests", "scope", "marks")} for p in sorted(trees)},
           "inbody": [[k, {"guard": v["guard"], "tail": v["tail"]}] for k, v in artifact["inbody"]],
           "order": [{k: r[k] for k in ORDER_KEYS} for r in artifact["order"]],
           "gaps": {"registering": [list(x) for x in gaps], "gap_walk_start": list(artifact["gap_walk_start"])},
           "static_mounts": [list(x) for x in static_mounts],
           "outcome": {k: artifact["outcome"][k] for k in ("kept", "duplicates", "scoped", "reasons",
                                                            "registrations_incomplete_declared", "premises", "routes_complete")}}
    return doc


def main(argv=None):
    ap = argparse.ArgumentParser(description="P0-7 K4 projection of a K4 artifact")
    ap.add_argument("--fixture", required=True)
    ap.add_argument("--artifact", required=True)
    ap.add_argument("--k3", help="K3's projection document for the same input (else the artifact's `k3` key)")
    ap.add_argument("--out", required=True)
    a = ap.parse_args(argv)
    try:
        k3doc = json.loads(Path(a.k3).read_text(encoding="utf-8")) if a.k3 else None
        doc = project_artifact(Path(a.fixture), json.loads(Path(a.artifact).read_text(encoding="utf-8")), k3doc)
    except (Inconsistent, KeyError, TypeError, ValueError, SyntaxError, IndexError, AttributeError, RecursionError) as e:
        print("k4 projection: refused, %s: %s" % (type(e).__name__, str(e)[:300]))
        return 3
    Path(a.out).write_bytes(k2.dump(doc))
    return 0


if __name__ == "__main__":
    sys.exit(main())
