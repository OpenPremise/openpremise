"""Red-first tests for per-profile identity declaration rows (#232)."""
import hashlib
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

REPO = Path(__file__).resolve().parents[2]
KERNEL_ENV = os.environ.get("ASSURE_KERNEL_BIN")
DEFAULT_KERNEL = REPO / "kernel" / "target" / "release" / "assure-kernel"

PROFILES = (
    ("python/django", "kernel/declaration-rows/python-django.json", "python/django"),
    ("python/fastapi", "kernel/declaration-rows/python-fastapi.json", "python/fastapi"),
    ("python/stdlib-http", "kernel/declaration-rows/python-stdlib-http.json", "python/stdlib-http"),
    ("javascript/express", "kernel/declaration-rows/javascript-express.json", "typescript/express"),
    ("javascript/nextjs", "kernel/declaration-rows/javascript-nextjs.json", "typescript/nextjs"),
)


def find_kernel():
    if KERNEL_ENV and Path(KERNEL_ENV).is_file():
        return Path(KERNEL_ENV)
    if DEFAULT_KERNEL.is_file():
        return DEFAULT_KERNEL
    return None


class IdentityDeclarationRowsTest(unittest.TestCase):
    def test_heads_and_manifests_pin_declaration_rows(self):
        for profile, rows_rel, _stack in PROFILES:
            rows_path = REPO / rows_rel
            self.assertTrue(rows_path.is_file(), f"missing rows file: {rows_rel}")
            rows_sha = hashlib.sha256(rows_path.read_bytes()).hexdigest()

            head_path = REPO / "kernel" / "profiles" / profile / "HEAD.json"
            head = json.loads(head_path.read_bytes())
            self.assertEqual(head.get("declaration_rows"), rows_rel, profile)

            manifest_path = REPO / "kernel" / "profiles" / profile / "PROFILE.json"
            manifest = json.loads(manifest_path.read_bytes())
            self.assertEqual(manifest.get("head_sha256"), hashlib.sha256(head_path.read_bytes()).hexdigest(), profile)
            tree_map = {e["path"]: e["sha256"] for e in manifest.get("tree_files", [])}
            self.assertEqual(tree_map.get(rows_rel), rows_sha, profile)

    def test_kernel_declaration_check_and_only_declaration(self):
        kernel = find_kernel()
        if kernel is None:
            self.skipTest("assure-kernel release binary not present")

        valid_cases = {
            "python/django": [
                {"schema": "assure.identity.declaration/v1", "stack": "python/django", "app_roots": ["app"], "credentials": "none", "unknown_extra": 1},
                {"schema": "assure.identity.declaration/v1", "stack": "python/django", "app_roots": ["app"], "credentials": []},
            ],
            "python/fastapi": [
                {"schema": "assure.identity.declaration/v1", "stack": "python/fastapi", "app_roots": ["app"], "credentials": "none", "public_routes": {"method": "GET", "path": "/health"}},
                {"schema": "assure.identity.declaration/v1", "stack": "python/fastapi", "app_roots": ["app"], "credentials": []},
            ],
            "python/stdlib-http": [
                {"schema": "assure.identity.declaration/v1", "stack": "python/stdlib-http", "app_roots": ["app"], "credentials": [], "import_roots": "app"},
            ],
            "javascript/express": [
                {"schema": "assure.identity.declaration/v1", "stack": "typescript/express", "app_objects": []},
                {"schema": "assure.identity.declaration/v1", "stack": "typescript/express", "app_objects": [], "guards": [], "public_routes": []},
            ],
            "javascript/nextjs": [
                {"schema": "assure.identity.declaration/v1", "stack": "typescript/nextjs", "public_routes": []},
            ],
        }

        invalid_cases = {
            "python/django": [
                ({"schema": "assure.identity.declaration/v1", "stack": "python/django"}, [["app_roots"], ["credentials"]]),
                ({"schema": "assure.identity.declaration/v1", "stack": "python/django", "app_roots": ["app"], "credentials": "none", "requirements_file": 123}, [["requirements_file"]]),
                ({"schema": "assure.identity.declaration/v1", "stack": "python/django", "app_roots": ["app"], "credentials": "none", "libraries": [{"name": "django", "lock_locator": 123}]}, [["libraries", 0, "lock_locator"]]),
                ({"schema": "assure.identity.declaration/v1", "stack": "python/django", "app_roots": ["app"], "credentials": "none", "signout_views": True}, [["signout_views"]]),
            ],
            "python/fastapi": [
                ({"schema": "assure.identity.declaration/v1", "stack": "python/fastapi", "app_roots": ["app"]}, [["credentials"]]),
            ],
            "python/stdlib-http": [
                ({"schema": "assure.identity.declaration/v1", "stack": "python/stdlib-http", "app_roots": ["app"], "credentials": "none"}, [["credentials"]]),
            ],
            "javascript/express": [
                ({"schema": "assure.identity.declaration/v1", "stack": "typescript/express", "public_routes": []}, [["app_objects"]]),
                ({"schema": "assure.identity.declaration/v1", "stack": "typescript/express", "app_objects": [], "guards": "not-a-list"}, [["guards"]]),
            ],
            "javascript/nextjs": [
                ({"schema": "assure.identity.declaration/v1", "stack": "typescript/nextjs"}, [["public_routes"]]),
            ],
        }

        with tempfile.TemporaryDirectory() as tmpdir:
            tmp = Path(tmpdir)
            for profile, rows_rel, _stack in PROFILES:
                laid = tmp / ("laid-" + profile.replace("/", "-"))
                subprocess.run(
                    ["python3", "-I", "-B", str(REPO / "tools" / "profile_folder.py"), "lay",
                     "--repo", str(REPO), "--profile", profile, "--served", "yes", "--out", str(laid)],
                    check=True, capture_output=True, text=True,
                )
                for idx, decl in enumerate(valid_cases[profile]):
                    dpath = tmp / f"valid-{profile.replace('/', '-')}-{idx}.json"
                    out = tmp / f"valid-out-{profile.replace('/', '-')}-{idx}.json"
                    dpath.write_text(json.dumps(decl) + "\n", encoding="utf-8")
                    r = subprocess.run(
                        [str(kernel), "check", "--only", "declaration", "--profile", profile,
                         "--declaration", str(dpath), "--pinned", str(laid), "--out", str(out)],
                        capture_output=True, text=True,
                    )
                    self.assertEqual(r.returncode, 0, f"{profile} valid #{idx}: {r.stderr}")

                for idx, (decl, want_ptrs) in enumerate(invalid_cases[profile]):
                    dpath = tmp / f"bad-{profile.replace('/', '-')}-{idx}.json"
                    out = tmp / f"bad-out-{profile.replace('/', '-')}-{idx}.json"
                    dpath.write_text(json.dumps(decl) + "\n", encoding="utf-8")
                    r = subprocess.run(
                        [str(kernel), "check", "--only", "declaration", "--profile", profile,
                         "--declaration", str(dpath), "--pinned", str(laid), "--out", str(out)],
                        capture_output=True, text=True,
                    )
                    self.assertEqual(r.returncode, 3, f"{profile} bad #{idx}: rc={r.returncode} stderr={r.stderr}")
                    doc = json.loads(out.read_bytes())
                    got_ptrs = [ref["pointer"] for ref in doc["refusals"]]
                    self.assertEqual(got_ptrs, want_ptrs, f"{profile} bad #{idx}: {doc}")



    def test_express_allows_absent_public_routes_and_guards(self):
        doc = json.loads((REPO / "kernel/declaration-rows/javascript-express.json").read_text(encoding="utf-8"))
        has_keys = {r["literal"] for r in doc["rows"] if r.get("keyword") == "has_key" and r.get("at") == []}
        self.assertIn("app_objects", has_keys)
        self.assertNotIn("public_routes", has_keys)
        self.assertNotIn("guards", has_keys)
        typed_at = {tuple(r["at"]) for r in doc["rows"] if r.get("keyword") == "json_type"}
        self.assertIn(("public_routes",), typed_at)
        self.assertIn(("guards",), typed_at)


if __name__ == "__main__":
    unittest.main()
