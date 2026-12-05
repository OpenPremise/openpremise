"""Replay the bounded bearer dispatch forms over the production profile on both floors."""
import argparse
import ast
import json
from pathlib import Path
import subprocess
import sys
import tempfile


HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
IMPORTS = """from fastapi import FastAPI, APIRouter, Depends, Security, HTTPException
from fastapi.security import HTTPBearer, OAuth2PasswordBearer
from os import environ
"""
APP = "app = FastAPI(openapi_url=None)\n"
STOCK = "scheme = HTTPBearer()\n"
OAUTH = 'scheme = OAuth2PasswordBearer(tokenUrl="/token", auto_error=False)\n'
PREDICATE = '''def valid(value):
    return value == "fixture-only-nonempty-key"
'''
CONFIGURED = '''def valid(value):
    return value == environ.get("APP_BEARER_KEY")
'''
GUARD = '''async def custom_guard(token=Depends(scheme)):
    if not valid(token):
        raise HTTPException(status_code=401)
    return token
'''
EXTERNAL_GUARD = '''async def custom_guard(token=Depends(scheme)):
    if not token:
        from identity_policy import allows_missing
        if not allows_missing(token):
            raise HTTPException(status_code=401)
    return token
'''


def endpoint(owner="app", marker="", dependency=""):
    options = f", dependencies=[{marker}]" if marker else ""
    return f'@{owner}.get("/private"{options})\nasync def private({dependency}):\n    return "private"\n'


ROUTER = "router = APIRouter(dependencies=[Security(custom_guard)])\n"
INCLUDE = "app.include_router(router)\n"
WITH_POLICY = IMPORTS + APP + OAUTH + PREDICATE + GUARD
WITH_CONFIG = IMPORTS + APP + OAUTH + CONFIGURED + GUARD
PLAIN = IMPORTS + APP
WITH_EXTERNAL = IMPORTS + APP + OAUTH + EXTERNAL_GUARD
EXTERNAL_ROUTE = endpoint(dependency="value=Depends(custom_guard)")
DIRECT_HOOK = IMPORTS + "from identity_policy import custom_guard\n" + APP + STOCK
HOOK_ROUTE = endpoint(marker="Depends(custom_guard), Depends(scheme)")
RENAMED_EXTERNAL = (WITH_EXTERNAL + EXTERNAL_ROUTE).replace("custom_guard", "require_access").replace(
    "from identity_policy import allows_missing", "from orbit_access import evaluate as policy_test"
).replace("not allows_missing(token)", "not policy_test(token)")
RENAMED_HOOK = (DIRECT_HOOK + HOOK_ROUTE).replace(
    "from identity_policy import custom_guard", "from orbit_access import preflight as on_request"
).replace("Depends(custom_guard)", "Depends(on_request)")
LEGACY = '''from fastapi import Depends, FastAPI, HTTPException, Request
app = FastAPI()
async def guard(request: Request):
    if not request.headers.get("x-key"):
        raise HTTPException(status_code=401, detail="no key")
    return 1
@app.get("/items")
async def items(user=Depends(guard)):
    return {}
'''
# A missing or empty bearer cannot reach the handler. No conclusion about an
# arbitrary nonempty token's holder is implicit in a successful presence check.
CASES = {
    "bare": (PLAIN + endpoint(), "disproven"),
    "stock-depends": (PLAIN + STOCK + endpoint(dependency="token=Depends(scheme)"), "holds"),
    "stock-security": (PLAIN + STOCK + endpoint(marker="Security(scheme)"), "holds"),
    "local-key": (WITH_POLICY + endpoint(dependency="value=Depends(custom_guard)"), "holds"),
    "deployment-key": (WITH_CONFIG + endpoint(marker="Security(custom_guard)"), "holds_on_assumed_code"),
    "router-before-include": (WITH_POLICY + ROUTER + endpoint(owner="router") + INCLUDE, "holds"),
    "include-dependency": (WITH_CONFIG + "router = APIRouter()\n" + endpoint(owner="router")
                           + "app.include_router(router, dependencies=[Security(custom_guard)])\n", "holds_on_assumed_code"),
    "earlier-conditional-later-denial": (WITH_CONFIG + "stock = HTTPBearer()\n" + ROUTER
                                         + endpoint(owner="router", marker="Security(stock)") + INCLUDE, "holds"),
    "router-included-before-registration": (WITH_POLICY + ROUTER + INCLUDE + endpoint(owner="router"), "not_established"),
    "header-scheme-without-token": (PLAIN + OAUTH.replace(", auto_error=False", "") + endpoint(marker="Security(scheme)"), "not_established"),
    # An optional bearer forwards a missing credential to this unconditional handler.
    "optional-bearer": (PLAIN + STOCK.replace("HTTPBearer()", "HTTPBearer(auto_error=False)") + endpoint(marker="Security(scheme)"), "disproven"),
    "dead-refusal": (WITH_POLICY.replace("if not valid(token):", "if False and not valid(token):")
                     + endpoint(marker="Security(custom_guard)"), "not_established"),
    "opaque-dependency": (PLAIN + "async def custom_guard():\n    return lookup()\n"
                          + endpoint(marker="Depends(custom_guard)"), "not_established"),
    "rebound-security": (WITH_POLICY + "Security = Depends\n" + endpoint(marker="Security(custom_guard)"), "not_established"),
    "over-denial": (PLAIN + '@app.get("/private")\nasync def private():\n    raise HTTPException(status_code=403)\n', "not_established"),
    "startup-interrupted": (PLAIN + STOCK + "raise RuntimeError()\n" + endpoint(marker="Security(scheme)"), "not_established"),
    "legacy-handler-denies": ('from fastapi import FastAPI, HTTPException\napp = FastAPI()\n'
                              '@app.get("/items")\nasync def private():\n    raise HTTPException(status_code=403)\n', "not_established"),
    "dependency-module-shadows-release": (PLAIN + endpoint(), "not_established"),
    "native-library-in-entry-folder": (PLAIN + endpoint(), "not_established"),
    "omitted-directory": (PLAIN + endpoint(), "not_established"),
    "empty-key": (WITH_POLICY.replace('"fixture-only-nonempty-key"', '""') + endpoint(marker="Security(custom_guard)"), "not_established"),
    "legacy-guard-productive": (LEGACY, "holds"),
    "legacy-guard-over-denial": (LEGACY.replace("return {}", "raise HTTPException(status_code=403)"), "not_established"),
    "legacy-guard-interrupted": (LEGACY.replace("@app.get", "\n".join(("raise RuntimeError()", "@app.get"))), "not_established"),
    "legacy-guard-middleware": (LEGACY + "app.add_middleware(block_all)\n", "not_established"),
    "legacy-header-with-scheme": (LEGACY.replace("x-key", "Authorization"), "not_established"),
    "legacy-other-selected-app": (LEGACY, "not_established"),
    "new-extra-middleware": (PLAIN + STOCK + endpoint(marker="Security(scheme)")
                             + "app.add_middleware(block_all)\n", "not_established"),
    "external-policy-depends": (WITH_EXTERNAL + EXTERNAL_ROUTE, "holds_on_assumed_code"),
    "external-policy-security": (WITH_EXTERNAL + endpoint(dependency="value=Security(custom_guard)"), "holds_on_assumed_code"),
    "external-policy-unpinned": (WITH_EXTERNAL + EXTERNAL_ROUTE, "not_established"),
    "external-policy-wrong-pin": (WITH_EXTERNAL + EXTERNAL_ROUTE, "not_established"),
    "external-policy-wrong-argument": (WITH_EXTERNAL.replace("allows_missing(token)", "allows_missing('x')")
                                       + EXTERNAL_ROUTE, "not_established"),
    "external-policy-allows-through": (WITH_EXTERNAL.replace("raise HTTPException(status_code=401)", "return token")
                                      + EXTERNAL_ROUTE, "not_established"),
    "external-policy-import-at-startup": (WITH_EXTERNAL.replace("        from identity_policy import allows_missing\n", "")
                                        .replace("app = FastAPI", "from identity_policy import allows_missing\napp = FastAPI")
                                        + EXTERNAL_ROUTE, "not_established"),
    "direct-hook-before-stock": (DIRECT_HOOK + HOOK_ROUTE, "holds_on_assumed_code"),
    "direct-hook-alone": (DIRECT_HOOK + endpoint(marker="Depends(custom_guard)"), "not_established"),
    "direct-hook-after-stock": (DIRECT_HOOK + endpoint(marker="Depends(scheme), Depends(custom_guard)"), "not_established"),
    "direct-hook-stock-optional": (DIRECT_HOOK.replace("HTTPBearer()", "HTTPBearer(auto_error=False)")
                                  + HOOK_ROUTE, "not_established"),
    "direct-hook-unpinned": (DIRECT_HOOK + HOOK_ROUTE, "not_established"),
    "direct-hook-replaces-request": (DIRECT_HOOK + "app.dependency_overrides[scheme] = custom_guard\n"
                                    + HOOK_ROUTE, "not_established"),
    "external-policy-renamed": (RENAMED_EXTERNAL, "holds_on_assumed_code"),
    "direct-hook-renamed": (RENAMED_HOOK, "holds_on_assumed_code"),
    "direct-hook-wrong-distribution": (RENAMED_HOOK, "not_established"),
    "external-policy-stdlib-collision": (RENAMED_EXTERNAL.replace("from orbit_access", "from typing"), "not_established"),
}
PATH = "app/main.py"


def source_checks():
    rules = json.loads((ROOT / "kernel/profiles/python/fastapi/identity/RULES.json").read_text())
    for row in rules[0]["parameters"]["table"]["rows"]:
        if row["reason_ref"] == "fails":
            tests = {test["field"]["name"]: test.get("value") for test in row["when"]}
            assert (tests.get("dispatch_guard") == "reaches"
                    or (tests.get("handler_return") == "constants" and "module_closed" in tests)), row
    for case, (source, expected) in CASES.items():
        ast.parse(source, PATH)
        if expected == "holds_on_assumed_code":
            _, lines = expected_shape(source)
            assert lines and len(set(lines)) == len(lines), case
    # Bind the truth table to the specific expression and reached denial in these fixtures.
    guard, = ast.parse(GUARD).body
    branch, forwarded = guard.body
    assert isinstance(branch, ast.If) and not branch.orelse
    assert ast.unparse(branch.test) == "not valid(token)"
    action, = branch.body
    assert isinstance(action, ast.Raise) and ast.unparse(action.exc) == "HTTPException(status_code=401)"
    assert isinstance(forwarded, ast.Return) and ast.unparse(forwarded.value) == "token"
    for policy in (PREDICATE, CONFIGURED):
        definition, = ast.parse(policy).body
        result, = definition.body
        comparison = result.value
        assert isinstance(result, ast.Return) and isinstance(comparison, ast.Compare)
        assert [type(op) for op in comparison.ops] == [ast.Eq] and ast.unparse(comparison.left) == "value"
        rhs, = comparison.comparators
        if isinstance(rhs, ast.Constant):
            assert isinstance(rhs.value, str) and rhs.value and all(value != rhs.value for value in (None, ""))
        else:
            assert ast.unparse(rhs) == "environ.get('APP_BEARER_KEY')"
            for value in (None, ""):
                assert value != {"APP_BEARER_KEY": "example"}.get("APP_BEARER_KEY")
                assert value == ({} if value is None else {"APP_BEARER_KEY": ""}).get("APP_BEARER_KEY")


def strict_stops(pinned):
    table = json.loads((pinned / "CLAIMS-TABLE.json").read_text())
    line, = (row for row in table["lines"] if row["obligation_id"] == "IDENT-1")
    entries = {row["id"]: row for row in json.loads((pinned / "FOOTINGS.json").read_text())["premises"]}
    stops = {}
    for expected in ("holds", "holds_on_assumed_code", "disproven"):
        ids = line["disproven_premise_ids" if expected == "disproven" else "premise_ids"]
        assert all(entries[pid]["meets_floor"] for pid in ids), ids
        stops[expected] = next((pid for pid in ids if entries[pid]["why"] == "meets-genesis"), None)
    return stops


def expected_shape(source):
    lines = source.splitlines()
    tree = ast.parse(source)
    imported = [n for n in ast.walk(tree) if isinstance(n, ast.ImportFrom)
                and n.module not in {"fastapi", "fastapi.security", "os"}]
    if imported:
        outside, = imported
        symbol, = outside.names
        binding = symbol.asname or symbol.name
        direct = outside in tree.body
        if direct:
            site, dependency = outside, binding
        else:
            wrapper, = (f for f in tree.body if isinstance(f, ast.AsyncFunctionDef) and outside in ast.walk(f))
            site, = (n for n in ast.walk(wrapper) if isinstance(n, ast.Call) and isinstance(n.func, ast.Name)
                     and n.func.id == binding)
            dependency = wrapper.name
        marker, = (n for n in ast.walk(tree) if isinstance(n, ast.Call) and isinstance(n.func, ast.Name)
                   and n.func.id in {"Depends", "Security"} and len(n.args) == 1
                   and isinstance(n.args[0], ast.Name) and n.args[0].id == dependency)
        cls = "external_bearer_hook_preserves_dispatch" if direct else "external_missing_bearer_policy"
        return cls, sorted([site.lineno, marker.lineno])
    sites = [n for n, line in enumerate(lines, 1) if "environ.get" in line]
    assert len(sites) == 1
    return "deployment_bearer_value", sites


def verify_claim(claim, expected, source, floor, stops):
    if floor == "strict" and stops.get(expected):
        assert claim["word"] == "not_established" and claim["reason"] == "premise_unfooted", claim
        assert claim["premise_id"] == stops[expected] and claim["held_at"] == [], claim
        assert not claim.get("assumed_code"), claim
        return
    if floor == "strict" and expected == "holds_on_assumed_code":
        assert claim["word"] == "not_established" and claim["reason"] == "assumed_code_not_read", claim
    else:
        assert claim["word"] == expected, claim
    if expected == "holds_on_assumed_code":
        cls, lines = expected_shape(source)
        shape, = claim["assumed_code"]
        assert shape["class"] == cls and shape["bearing"] == "decider", shape
        assert shape["places"] == [{"path": PATH, "line": line} for line in lines], shape
        assert shape["closer"].startswith("On Enterprise: "), shape
    else:
        assert not claim.get("assumed_code"), claim


def replay(kernel, pinned, workspace, prepare_only=False):
    template = json.loads((HERE / "apps/untried-application-holds/declaration.json").read_text())
    stops = {} if prepare_only else strict_stops(pinned)
    for case, (source, expected) in CASES.items():
        folder = workspace / case
        relative = "app/pydantic.py" if case == "dependency-module-shadows-release" else PATH
        app = folder / "source" / relative
        app.parent.mkdir(parents=True)
        app.write_text(source, encoding="utf-8")
        if case == "native-library-in-entry-folder":
            (app.parent / "pydantic.so").write_bytes(b"")
        if case == "omitted-directory":
            (app.parent / "candidate_package").mkdir()
        requirements = "fastapi==0.162.0\nstarlette==1.10.0\n"
        (folder / "source" / ".python-version").write_text("3.14.8\n", encoding="ascii")
        manifest = dict(template)
        manifest["id"] = f"case-fastapi-dispatch-{case}"
        manifest["credentials"] = [dict(template["credentials"][0], id="access_token", kind="api_key",
                                        carrier="header", carrier_name="Authorization", scheme_prefix="Bearer")]
        if case.startswith("legacy-guard-") or case == "legacy-other-selected-app":
            manifest["credentials"] = template["credentials"]
        if case == "legacy-other-selected-app":
            manifest["app_objects"] = [{"kind": "app", "module": "main", "name": "other"}]
        if case.startswith(("external-policy-", "direct-hook-")) and not case.endswith("-unpinned"):
            name, lock = ("Orbit.Access", "ORBIT_access") if case.endswith("-renamed") else ("identity-policy", "identity-policy")
            if case.endswith("-wrong-distribution"):
                name = lock = "another-distribution"
            if case.endswith("-stdlib-collision"):
                name = lock = "typing"
            requirements += f"{lock}==1.2.3\n"
            manifest["libraries"] = [*manifest["libraries"],
                                     {"name": name, "version": "1.2.3",
                                      "lock_locator": "requirements.txt:2" if case == "external-policy-wrong-pin" else "requirements.txt:3"}]
        (folder / "source" / "requirements.txt").write_text(requirements, encoding="ascii")
        declaration = folder / "declaration.json"
        declaration.write_text(json.dumps(manifest), encoding="utf-8")
        if prepare_only:
            continue
        snap = folder / "snapshot.json"
        subprocess.run([sys.executable, "-I", "-B", ROOT / "tools/py_ast_snapshot.py", "--input", folder / "source",
                        "--out", snap], check=True, timeout=120)
        looked = folder / "LOOKED.json"
        subprocess.run([sys.executable, "-I", "-B", ROOT / "tools/looked_record.py", "--repo", folder / "source",
                        "--declaration", declaration, "--snapshot", snap, "--out", looked], check=True, timeout=120)
        for floor in ("general", "strict", "default"):
            result = folder / floor
            result.mkdir()
            out = result / "claims.json"
            floor_args = [] if floor == "default" else ["--premise-floor", floor]
            subprocess.run([kernel, "check", "--profile", "python/fastapi", "--pinned", pinned, "--snapshot", snap,
                            "--declaration", declaration, "--looked", looked, *floor_args, "--out", out], check=True, timeout=120)
            claim, = (row for row in json.loads(out.read_text())["claims"] if row["obligation_id"] == "IDENT-1")
            if floor == "default":
                if out.read_bytes() != (folder / "general" / "claims.json").read_bytes():
                    raise ValueError(f"{case}: omitted floor differs from general")
            else:
                verify_claim(claim, expected, source, floor, stops)
        print(f"{case}: general and strict matched")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--kernel", type=Path)
    parser.add_argument("--pinned", type=Path)
    parser.add_argument("--out", type=Path, help="retain each fixture and both floors' native outputs here")
    parser.add_argument("--prepare-only", action="store_true", help="write just the fixture repositories and declarations")
    parser.add_argument("--self-check", action="store_true")
    args = parser.parse_args()
    source_checks()
    if args.self_check:
        print(f"{len(CASES)} source fixtures and customer predicate controls passed")
    else:
        if args.prepare_only and not args.out:
            parser.error("--prepare-only requires --out")
        if not args.prepare_only and (not args.kernel or not args.pinned):
            parser.error("--kernel and --pinned are required for a native replay")
        kernel = args.kernel.resolve() if args.kernel else None
        pinned = args.pinned.resolve() if args.pinned else None
        if args.out:
            args.out.mkdir(parents=True, exist_ok=True)
            if any(args.out.iterdir()):
                parser.error("--out must be empty")
            replay(kernel, pinned, args.out.resolve(), args.prepare_only)
        else:
            with tempfile.TemporaryDirectory() as work:
                replay(kernel, pinned, Path(work))
