"""Tests for tools/input_road.py and the roads under kernel/roads.

Run from the repository root, as the sibling tests are run: python3 -B -m unittest tools.tests.test_input_road
(the file imports tools.pqc_check; the boundary guard refuses loading a module by path).
Every count is read from the tree. The fixture stacks must not exist in the tree; a real stack of the same name fails
the tests that add it.
"""
from __future__ import annotations

from collections.abc import Callable
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import time
import unittest

ROOT = Path(__file__).resolve().parents[2]
TOOL = ROOT / "tools" / "input_road.py"
OPPACK = ROOT / "tools" / "oppack.py"
FIXTURES = ROOT / "kernel" / "cases" / "pqc-regression"
COLLECTED = ROOT / "tools" / "tests" / "collected" / "go-nethttp" / "route-guard.oppack"
MINI = ("packs", "kernel/roads", "kernel/src/pqc_collect.rs", "kernel/src/pqc_collect", "tools/pqc_ast_snapshot.py")
# Stack names the fixtures below add to a copy of the tree. A real stack of the same name would collide with them.
FIXTURE_STACK = "site-fixture"
COLLECTED_STACK = "go-nethttp"
NAMED_ONLY = frozenset({"aws-edge-cfn-json", "aws-edge-cfn-yaml", "go-keygen", "go-tls", "java", "java-yml"})


from tools import pqc_check

# Regression fixtures whose file the roads' selectors do not pick for the case's kind. Each is listed, never hidden:
# the aws-edge-tf rows name aws_lb_listener or aws_cloudfront_distribution, which the aws-edge-tf selector does not
# look for; the rest are adversarial inputs written to stay outside a selector (an unrelated import, an import made
# at run time, a re-export).
UNSELECTED = frozenset({
    "alb-commented-policy", "alb-embedded-policy", "alb-fips-hybrid-fallback", "alb-forged-policy",
    "alb-http-unrelated-policy", "alb-legacy", "alb-policy-in-nested-action", "alb-policy-omitted",
    "alb-policy-shadowed", "alb-policy-variable", "alb-resource-disabled", "alb-same-line-assignments",
    "alb-same-line-inner-assignments", "alb-template-policy", "alb-tls12-hybrid", "alb-tls13-classical",
    "alb-tls13-hybrid-fallback", "alb-unknown-resource", "awskms-cfn-outside-scope", "awskms-sdk-unbound-client",
    "cfn-pca-distinct", "cloudfront-default-cert-override", "cloudfront-inline-multiple-arguments",
    "cloudfront-inline-single-argument", "cloudfront-origin-policy-only", "cloudfront-tls12",
    "cloudfront-tls13-protocol-only", "cloudfront-viewer-variable", "configmap-unbound", "go-wrong-import",
    "go-wrong-keygen-package", "ingress-nginx-configmap-unscoped", "node-wrong-import", "pycrypto-importlib",
    "pycrypto-reexport", "regression-nodetls-07/3",
})

# The three selector patterns as transcribed before the matching-work rule, kept here to show the atomic forms in the
# roads select exactly as they do.
TRANSCRIBED = {
    "pqc-tls": r'\b(?:from\s+ssl\b|import\s+.*\bssl\b|(?:__import__|import_module)\s*\(\s*["\x27]ssl["\x27])',
    "pqc-pyjwt": r'\b(?:from\s+jwt\b|import\s+.*\bjwt\b|(?:__import__|import_module)\s*\(\s*["\x27]jwt["\x27])',
    "pqc-pycrypto": r'\b(?:from\s+cryptography\b|import\s+.*\bcryptography\b|(?:__import__|import_module)\s*\(\s*'
                    r'["\x27]cryptography["\x27])',
}


def run(*args: object, timeout: float = 300) -> subprocess.CompletedProcess[str]:
    return subprocess.run([sys.executable, "-I", "-B", str(TOOL), *map(str, args)], capture_output=True, text=True,
                          timeout=timeout)


def tool(script: Path, *args: object, cwd: Path | None = None) -> subprocess.CompletedProcess[str]:
    return subprocess.run([sys.executable, "-I", "-B", str(script), *map(str, args)], capture_output=True, text=True,
                          timeout=1200, cwd=cwd)


def sha(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def write_json(path: Path, doc: object) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(doc, indent=1) + "\n", encoding="ascii")


def read_json(path: Path) -> dict[str, object]:
    doc = json.loads(path.read_bytes())
    assert isinstance(doc, dict)
    return doc


def at(doc: dict[str, object], key: str) -> dict[str, object]:
    value = doc[key]
    assert isinstance(value, dict)
    return value


def rows(doc: dict[str, object], key: str) -> list[dict[str, object]]:
    value = doc[key]
    assert isinstance(value, list)
    return value


def first_all_of(found: list[str]) -> Callable[[dict[str, object]], object]:
    return lambda d: rows(d, "units")[0]["select"][0].update(all_of=found)  # type: ignore[index]


def refuse_if_in_tree(stack: str, root: Path = ROOT) -> None:
    """A fixture stack must not exist in the tree: the fixture would sit beside the real stack and replace its road in
    the copy, and the test would then report on neither."""
    for rel in ("packs/" + stack, "kernel/roads/" + stack + ".json"):
        if (root / rel).exists():
            raise AssertionError("the fixture stack " + stack + " exists in the tree at " + rel
                                 + "; give the fixture a name no real stack takes")


def mini_repo(dest: Path) -> Path:
    """The files tools/input_road.py check reads, copied out of the tree."""
    kit = run("kit-members", "--repo", ROOT)
    if kit.returncode:
        raise AssertionError(kit.stderr)
    for rel in sorted(set(MINI) | set(json.loads(kit.stdout))):
        source = ROOT / rel
        if source.is_dir():
            shutil.copytree(source, dest / rel, dirs_exist_ok=True)
        else:
            (dest / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(source, dest / rel)
    return dest


def stack_folders(repo: Path) -> list[str]:
    return sorted(p.name for p in (repo / "packs").iterdir() if p.is_dir() and any(p.glob("*.oppack")))


def road_names(repo: Path) -> list[str]:
    return sorted(p.stem for p in (repo / "kernel" / "roads").glob("*.json"))


def plural(n: int, word: str) -> str:
    return str(n) + " " + word + ("" if n == 1 else "s")


def expected_check_line(repo: Path) -> str:
    stacks, roads = stack_folders(repo), road_names(repo)
    return ("input_road check: " + plural(len(roads), "road") + " hold, " + plural(len(stacks), "pack stack") + ", "
            + str(len(set(stacks) - set(roads))) + " without a road, 0 faults")


def second_pack(repo: Path, inputs: list[str] | None = None, makers: list[object] | None = None) -> Path:
    """A second pack on pqc-tls: a copy of the first with its own obligation (and, when given, inputs or makers)."""
    second = repo / "packs" / "pqc-tls" / "second.oppack"
    shutil.copytree(repo / "packs" / "pqc-tls" / "strict.oppack", second)
    doc = read_json(second / "OPPACK.json")
    doc["pack_id"] = doc["group"] = "second"
    doc["obligation"] = "PQC-TLS-SECOND"
    if inputs is not None:
        doc["inputs"] = inputs
    write_json(second / "OPPACK.json", doc)
    if makers is not None:
        kinds = read_json(second / "KINDS.json")
        kinds["built_makers"] = makers
        write_json(second / "KINDS.json", kinds)
    return second


def assert_tree_roads(test: unittest.TestCase, repo: Path) -> None:
    """What holds for any tree: the check line follows the tree's own counts; the catalog has one row per stack."""
    r = run("check", "--repo", repo)
    test.assertEqual(r.returncode, 0, r.stderr)
    test.assertEqual(r.stdout.strip(), expected_check_line(repo))
    r = run("catalog", "--repo", repo)
    test.assertEqual(r.returncode, 0, r.stderr)
    rows = {row["stack"]: row for row in json.loads(r.stdout)["stacks"]}
    test.assertEqual(sorted(rows), stack_folders(repo))
    for stack, row in rows.items():
        packs = sorted("packs/" + stack + "/" + p.name for p in (repo / "packs" / stack).glob("*.oppack"))
        test.assertEqual(row["packs"], packs)
        test.assertEqual([p["pack"] for p in row["pack_rows"]], packs)
        if stack.startswith("pqc-"):
            test.assertEqual((row["bindable"], row["reason"]), ("yes", "kernel_collects"), stack)


def file_name(kind: str, source: str) -> str:
    """A repository file name a fixture's single source would carry; the regression rows carry no path."""
    doc = source.lstrip().startswith(("{", "["))
    names = {
        "pyjwt": "source.py", "pycrypto": "source.py", "kms-python": "source.py",
        "kms-cfn": "template.json" if doc else "template.yaml", "kms-terraform": "main.tf", "aws-edge-tf": "main.tf",
        "aws-edge-cfn": "template.json" if doc else "template.yaml", "aws-edge-cfn-json": "template.json",
        "aws-edge-cfn-yaml": "template.yaml", "go": "main.go", "go-tls": "main.go", "go-keygen": "main.go",
        "java": "Main.java", "java-code": "Main.java", "java-jvm": "jvm.options",
        "java-properties": "application.properties", "java-yaml": "application.yaml",
        "java-yml": "application.yml", "java-spring-bundle": "bundle.json", "k8s": "manifest.yaml",
        "k8s-json": "manifest.json", "k8s-yaml": "manifest.yaml", "k8s-envoy": "envoy.json" if doc else "envoy.yaml",
        "k8s-ingress-nginx-configmap": "configmap.json" if doc else "configmap.yaml",
    }
    return names[kind]


def regression_cases() -> list[dict[str, object]]:
    cases: list[dict[str, object]] = json.loads((FIXTURES / "cases.json").read_bytes())
    for family in ("aws-edge", "go", "java", "k8s"):
        for row in json.loads((FIXTURES / "expanded" / (family + ".json")).read_bytes()):
            cases.append({"id": row["id"], "kind": row["kind"], "source": row["source"]})
    return cases


class TreeRoads(unittest.TestCase):
    def test_every_road_holds_and_the_counts_are_the_trees(self) -> None:
        assert_tree_roads(self, ROOT)

    def test_the_same_assertions_hold_on_a_tree_with_a_second_pack(self) -> None:
        with tempfile.TemporaryDirectory(prefix="input-road-grow-") as td:
            repo = mini_repo(Path(td) / "repo")
            second_pack(repo)
            assert_tree_roads(self, repo)

    def test_not_derivable_roads_say_why(self) -> None:
        rows = {row["stack"]: row for row in json.loads(run("catalog", "--repo", ROOT).stdout)["stacks"]}
        self.assertEqual(rows["http-observed"]["reason"], "observed_service_not_repository_files")
        self.assertEqual(rows["pg-declared"]["reason"], "file_roles_not_stated_in_tree")
        self.assertEqual(rows["pqc-tls"]["road"]["selected_kinds"], ["caddy", "nginx", "openssl", "python"])

    def test_pqc_check_tables_agree_with_the_roads(self) -> None:
        """tools/pqc_check.py keeps its own tables; they must say what the roads say."""
        profile: dict[str, str] = {}
        framed: set[str] = set()
        python_roots: set[str] = set()
        caps: dict[str, int] = {}
        obligations: dict[str, set[str]] = {}
        for path in sorted((ROOT / "kernel" / "roads").glob("pqc-*.json")):
            road = read_json(path)
            collector = road["collector"]
            assert isinstance(collector, dict)
            units = road["units"] + road["groups"]  # type: ignore[operator]
            for unit in units:
                profile[unit["kind"]] = str(road["profile"])
                caps[unit["kind"]] = unit["max_bytes"]
                if unit.get("snapshot"):
                    python_roots.add(unit["kind"])
            if collector["stdin"] == "framed-roles":
                framed.add(str(road["profile"]))
            packs = sorted((ROOT / "packs" / str(road["stack"])).glob("*.oppack/OPPACK.json"))
            obligations[str(road["profile"])] = {str(read_json(p)["obligation"]) for p in packs}
        self.assertEqual(profile, pqc_check.PROFILE)
        self.assertEqual(framed, pqc_check.FRAMED)
        self.assertEqual(python_roots, pqc_check.PYTHON_ROOTS)
        table: dict[str, str] = pqc_check.OBLIGATION
        self.assertEqual(set(obligations), set(table))
        for name, obligation in table.items():
            self.assertIn(obligation, obligations[name], name)
        read_source = pqc_check.read_source
        with tempfile.TemporaryDirectory(prefix="input-road-cap-") as td:
            for kind, cap in sorted(caps.items()):
                named = profile[kind] in framed
                at_cap = Path(td) / (kind + "-at")
                over = Path(td) / (kind + "-over")
                body = cap - (len(b"r") + 8 if named else 0)
                at_cap.write_bytes(b"x" * body)
                over.write_bytes(b"x" * (body + 1))
                prefix = "r=" if named else ""
                read_source(kind, [prefix + str(at_cap)])
                with self.assertRaises(ValueError, msg=kind):
                    read_source(kind, [prefix + str(over)])


class Refusals(unittest.TestCase):
    def setUp(self) -> None:
        self._td = tempfile.TemporaryDirectory(prefix="input-road-refuse-")
        self.repo = mini_repo(Path(self._td.name) / "repo")
        r = run("check", "--repo", self.repo)
        self.assertEqual(r.returncode, 0, r.stderr)

    def tearDown(self) -> None:
        self._td.cleanup()

    def road(self, stack: str) -> dict[str, object]:
        return read_json(self.repo / "kernel" / "roads" / (stack + ".json"))

    def put(self, stack: str, doc: object, name: str | None = None) -> None:
        write_json(self.repo / "kernel" / "roads" / ((name or stack) + ".json"), doc)

    def edit(self, stack: str, change: Callable[[dict[str, object]], object]) -> None:
        doc = self.road(stack)
        change(doc)
        self.put(stack, doc)

    def refused(self, word: str) -> str:
        r = run("check", "--repo", self.repo)
        self.assertEqual(r.returncode, 1, r.stdout + r.stderr)
        self.assertIn(": " + word + ": ", r.stderr)
        return r.stderr

    def test_unknown_key(self) -> None:
        self.edit("pqc-go", lambda d: d.update(globs=["*.go"]))
        self.refused("unknown_key")

    def test_the_unread_declaration_key_is_gone(self) -> None:
        self.edit("pqc-go", lambda d: d.update(declaration="none"))
        self.refused("unknown_key")

    def test_missing_key(self) -> None:
        self.edit("pqc-go", lambda d: d.pop("limits"))
        self.refused("missing_key")

    def test_a_stack_without_a_road_is_listed_and_not_a_fault(self) -> None:
        (self.repo / "kernel" / "roads" / "pqc-go.json").unlink()
        r = run("check", "--repo", self.repo)
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("pqc-go: no_road: ", r.stderr)
        self.assertEqual(r.stdout.strip(), expected_check_line(self.repo))
        rows = {s["stack"]: s for s in json.loads(run("catalog", "--repo", self.repo).stdout)["stacks"]}
        self.assertEqual((rows["pqc-go"]["bindable"], rows["pqc-go"]["reason"]), ("no", "no_road"))
        members = json.loads(run("kit-members", "--repo", self.repo).stdout)
        self.assertNotIn("kernel/roads/pqc-go.json", members)

    def test_a_road_that_does_not_parse_is_one_fault_and_not_also_missing(self) -> None:
        self.edit("pqc-go", lambda d: d.update(fact_kinds=[]))
        r = run("check", "--repo", self.repo)
        self.assertEqual(r.returncode, 1)
        self.assertIn("fact_kinds is empty", r.stderr)
        self.assertNotIn("pqc-go: no_road", r.stderr)
        without = len(set(stack_folders(self.repo)) - set(road_names(self.repo)))
        self.assertTrue(r.stdout.strip().endswith(", " + str(without) + " without a road, 1 fault"), r.stdout)

    def test_two_roads(self) -> None:
        self.put("pqc-go", self.road("pqc-go"), name="pqc-go-copy")
        err = self.refused("two_roads")
        self.assertIn("road_file_name_differs", err)

    def test_orphan_road(self) -> None:
        shutil.rmtree(self.repo / "packs" / "pqc-go")
        self.refused("orphan_road")

    def test_collector_sha_mismatch(self) -> None:
        self.edit("pqc-go", lambda d: at(d, "collector").update(sha256="0" * 64))
        self.refused("collector_differs")

    def test_a_pack_pinning_another_collector(self) -> None:
        kinds = self.repo / "packs" / "pqc-go" / "strict.oppack" / "KINDS.json"
        doc = read_json(kinds)
        doc["built_makers"][0]["maker"]["collector"]["sha256"] = "1" * 64  # type: ignore[index]
        write_json(kinds, doc)
        self.refused("collector_differs")

    def test_fact_kind_mismatch(self) -> None:
        self.edit("pqc-go", lambda d: d.update(fact_kinds=["pqgo.other"]))
        self.refused("fact_kinds_differ")

    def test_unknown_kind(self) -> None:
        self.edit("pqc-go", lambda d: rows(d, "units").append(
            {"kind": "go-quantum", "role": None, "select": [{"suffixes": [".go"]}], "max_bytes": 131072,
             "companions": [], "snapshot": False}))
        self.refused("unknown_kind")

    def test_kernel_kind_left_out(self) -> None:
        self.edit("pqc-go", lambda d: d.update(units=[u for u in rows(d, "units") if u["kind"] != "go-tls"]))
        self.refused("kinds_incomplete")

    def test_byte_form_not_the_kernels(self) -> None:
        def framed(d: dict[str, object]) -> None:
            at(d, "collector")["stdin"] = "framed-roles"
            d["limits"] = {"max_roles": 16}
            for u in rows(d, "units"):
                u["role"] = "main.go"

        self.edit("pqc-go", framed)
        self.refused("framing_differs")

    def test_bad_regex(self) -> None:
        self.edit("pqc-go", first_all_of(["(unclosed"]))
        self.refused("bad_regex")

    def test_overlong_regex(self) -> None:
        self.edit("pqc-go", first_all_of(["a" * 513]))
        self.refused("bad_regex")

    def test_a_pattern_whose_matching_work_is_unbounded_is_refused(self) -> None:
        for bad in (TRANSCRIBED["pqc-tls"], "(a+)+b", "a.*b.*c", r"\s*:", "x[^y]*z", "a{0,1000}", "(?s)a.*b",
                    r"(\w)\1", "(?=a)b",
                    # Runs of choices that can match the same text: no repeat crosses a line, yet the ways multiply.
                    "(?:a|aa){1,64}c", "a?" * 30 + "a" * 30, "(?:a|aa)" * 28 + "c",
                    "x" + r"[\s\S]{0,64}" * 3 + "y", "(?:a|aa){1,8}c", "a{0,64}b",
                    # An atomic repeat that crosses lines after the line-scanning repeat rescans from every start.
                    ".*a(?>[^a]*)x"):
            with self.subTest(pattern=bad):
                self.edit("pqc-go", first_all_of([bad]))
                err = run("check", "--repo", self.repo).stderr
                self.assertTrue(": unbounded_pattern: " in err or ": bad_regex: " in err, err)

    def test_the_count_of_ways_is_held_at_64(self) -> None:
        for good in ("a{1,64}b", "(?:ab|cd|ef|gh){1,2}x" + "y?", "(?:a|aa){1,5}c", "a?" * 6 + "b"):
            with self.subTest(pattern=good):
                self.edit("pqc-go", first_all_of([good]))
                r = run("check", "--repo", self.repo)
                self.assertEqual(r.returncode, 0, r.stderr)
        for bad in ("a{0,64}b", "(?:ab|cd|ef|gh){1,2}x" + "y?" * 2, "(?:a|aa){1,6}c", "a?" * 7 + "b"):
            with self.subTest(pattern=bad):
                self.edit("pqc-go", first_all_of([bad]))
                self.assertIn("in more than 64 ways", self.refused("unbounded_pattern"))

    def test_tool_pin_mismatch(self) -> None:
        tool_file = self.repo / "tools" / "pqc_ast_snapshot.py"
        tool_file.write_bytes(tool_file.read_bytes() + b"\n")
        self.refused("tool_pin_differs")

    def test_selector_that_takes_every_file(self) -> None:
        self.edit("pqc-go", lambda d: rows(d, "units")[0].update(select=[{"exclude_names": ["main.go"]}]))
        self.refused("bad_value")

    def test_the_kernel_collector_cannot_be_declared_as_a_facts_file(self) -> None:
        def facts_file(d: dict[str, object]) -> None:
            at(d, "collector").update(facts="facts_file", argv=None, stdin="raw")
            at(d, "limits")["max_roles"] = 1
            d["units"] = [{"kind": "not-a-kernel-kind", "role": None, "select": [{"suffixes": [".txt"]}],
                           "max_bytes": 16777216, "companions": [], "snapshot": False}]

        self.edit("pqc-tls", facts_file)
        self.refused("collector_is_the_kernels")
        rows = {s["stack"]: s for s in json.loads(run("catalog", "--repo", self.repo).stdout)["stacks"]}
        self.assertEqual((rows["pqc-tls"]["bindable"], rows["pqc-tls"]["reason"]), ("no", "collector_is_the_kernels"))

    def test_the_kernel_collector_cannot_be_named_under_another_sha256(self) -> None:
        self.edit("pqc-tls", lambda d: at(d, "collector").update(facts="facts_file", argv=None, sha256="2" * 64))
        self.refused("collector_is_the_kernels")

    def test_a_kernel_road_lists_only_the_fact_kinds_the_kernel_makes(self) -> None:
        collector = self.road("pqc-tls")["collector"]
        assert isinstance(collector, dict)
        pin = {"name": collector["name"], "sha256": collector["sha256"]}
        second_pack(self.repo, inputs=["pqt.bundle", "pqt.other"],
                    makers=[{"kind": k, "state": "collected", "maker": {"collector": pin}}
                            for k in ("pqt.bundle", "pqt.other")])
        self.edit("pqc-tls", lambda d: d.update(fact_kinds=["pqt.bundle", "pqt.other"]))
        err = self.refused("fact_kinds_differ")
        self.assertIn("the kernel makes for pqc/tls: pqt.bundle", err)

    def test_every_pack_pins_the_collector_for_each_of_its_inputs(self) -> None:
        second_pack(self.repo, makers=[{"kind": "pqt.bundle", "state": "not_built"}])
        err = self.refused("collector_differs")
        self.assertIn("packs/pqc-tls/second.oppack for its input pqt.bundle", err)

    def test_role_names_are_the_kernels(self) -> None:
        def rename(d: dict[str, object]) -> None:
            for u in rows(d, "units"):
                u["role"] = "wrong-" + str(u["kind"])
                for c in u["companions"]:
                    c["role"] = "wrong.cnf"

        self.edit("pqc-tls", rename)
        self.refused("role_differs")

    def test_group_roles_are_the_kernels(self) -> None:
        self.edit("pqc-mysql", lambda d: rows(d, "groups")[0].update(roles=["anything.txt", "x.y"],
                                                                  triggers=["anything.txt"]))
        self.refused("role_differs")

    def test_size_caps_are_the_kernels(self) -> None:
        self.edit("pqc-tls", lambda d: rows(d, "units")[0].update(max_bytes=16777216))
        self.refused("cap_differs")

    def test_the_role_limit_is_the_kernels(self) -> None:
        self.edit("pqc-tls", lambda d: at(d, "limits").update(max_roles=64))
        self.refused("limit_differs")

    def test_the_argument_form_is_the_kernels(self) -> None:
        self.edit("pqc-go", lambda d: at(d, "collector").update(argv=[
            "pqc-check", "--kind", "nginx", "--pinned", "{out}", "--out", "{pinned}", "--no-such-flag", "{kind}"]))
        self.refused("argv_differs")

    def test_the_syntax_tool_argument_form_is_the_kernels(self) -> None:
        self.edit("pqc-pyjwt", lambda d: at(at(d, "collector"), "snapshot").update(
            argv=["--python", "{snapshot}", "--snapshot", "{python}"]))
        self.refused("argv_differs")

    def test_a_not_derivable_reason_outside_the_list(self) -> None:
        self.edit("pg-declared", lambda d: d.update(not_derivable="too_hard"))
        self.refused("bad_value")

    def test_a_dot_file_in_the_roads_folder_is_passed_over_and_a_stray_file_is_a_fault(self) -> None:
        (self.repo / "kernel" / "roads" / ".DS_Store").write_bytes(b"\x00\x01")
        r = run("check", "--repo", self.repo)
        self.assertEqual(r.returncode, 0, r.stderr)
        tree = Path(self._td.name) / "tree"
        tree.mkdir()
        self.assertEqual(run("resolve", "--repo", self.repo, "--tree", tree).returncode, 0)
        (self.repo / "kernel" / "roads" / "notes.txt").write_text("x\n", encoding="ascii")
        self.refused("stray_entry")

    def test_a_tree_with_no_packs_folder(self) -> None:
        shutil.rmtree(self.repo / "packs")
        r = run("check", "--repo", self.repo)
        self.assertEqual(r.returncode, 2)
        self.assertIn("need a source checkout", r.stderr)
        shutil.rmtree(self.repo / "kernel" / "roads")
        r = run("check", "--repo", self.repo)
        self.assertEqual((r.returncode, r.stdout.strip()),
                         (0, "input_road check: 0 roads hold, 0 pack stacks, 0 without a road, 0 faults"))

    def test_resolve_refuses_a_road_that_does_not_parse(self) -> None:
        self.edit("pqc-go", lambda d: d.update(schema="openpremise.input-road/v0"))
        tree = Path(self._td.name) / "tree"
        tree.mkdir()
        r = run("resolve", "--repo", self.repo, "--tree", tree)
        self.assertEqual(r.returncode, 2)
        self.assertIn("wrong_schema", r.stderr)


class UnwrittenCollector(unittest.TestCase):
    """A stack whose collector is not written yet: the road that says so."""

    def setUp(self) -> None:
        refuse_if_in_tree(FIXTURE_STACK)
        self._td = tempfile.TemporaryDirectory(prefix="input-road-unwritten-")
        self.repo = mini_repo(Path(self._td.name) / "repo")
        self.pin = {"name": "site-fixture-sites", "sha256": sha(b"a bound document stand-in\n")}
        pack = self.repo / "packs" / "site-fixture" / "one.oppack"
        write_json(pack / "OPPACK.json", {"profile": "site-fixture", "obligation": "SITE-FIXTURE",
                                          "inputs": ["sf.site"]})
        write_json(pack / "KINDS.json", {"built_makers": [{"kind": "sf.site", "state": "collected",
                                                           "maker": {"collector": self.pin}}]})

    def tearDown(self) -> None:
        self._td.cleanup()

    def road(self, collector: object) -> None:
        write_json(self.repo / "kernel" / "roads" / "site-fixture.json", {
            "schema": "openpremise.input-road/v1", "stack": "site-fixture", "profile": "site-fixture",
            "fact_kinds": ["sf.site"], "collector": collector, "units": [], "groups": [],
            "limits": {"max_roles": None}, "not_derivable": "collector_not_written"})

    def test_a_not_derivable_road_naming_the_pinned_collector_holds_and_is_not_bindable(self) -> None:
        self.assertEqual(run("check", "--repo", self.repo).returncode, 0)  # no road yet: listed, not a fault
        self.road({"name": self.pin["name"], "sha256": self.pin["sha256"], "facts": "facts_file", "program": None,
                   "argv": None, "stdin": None, "snapshot": None})
        r = run("check", "--repo", self.repo)
        self.assertEqual(r.returncode, 0, r.stderr)
        rows = {s["stack"]: s for s in json.loads(run("catalog", "--repo", self.repo).stdout)["stacks"]}
        self.assertEqual((rows["site-fixture"]["bindable"], rows["site-fixture"]["reason"]),
                         ("no", "collector_not_written"))
        self.assertIn("kernel/roads/site-fixture.json", json.loads(run("kit-members", "--repo", self.repo).stdout))

    def test_a_not_derivable_road_must_name_the_collector_its_packs_pin(self) -> None:
        self.road(None)
        self.assertIn(": collector_differs: ", run("check", "--repo", self.repo).stderr)
        self.road({"name": self.pin["name"], "sha256": "3" * 64, "facts": "facts_file", "program": None,
                   "argv": None, "stdin": None, "snapshot": None})
        self.assertIn(": collector_differs: ", run("check", "--repo", self.repo).stderr)

    def test_a_fixture_refuses_to_run_when_its_stack_is_in_the_tree(self) -> None:
        for rel in ("packs/" + FIXTURE_STACK + "/one.oppack/OPPACK.json", "kernel/roads/" + FIXTURE_STACK + ".json"):
            with self.subTest(rel=rel), tempfile.TemporaryDirectory(prefix="input-road-collide-") as td:
                refuse_if_in_tree(FIXTURE_STACK, Path(td))
                write_json(Path(td) / rel, {})
                with self.assertRaises(AssertionError) as raised:
                    refuse_if_in_tree(FIXTURE_STACK, Path(td))
                self.assertIn("exists in the tree", str(raised.exception))


GO_ROAD_UNITS = [{"kind": "go-routes", "role": None, "max_bytes": 131072, "companions": [], "snapshot": False,
                  "select": [{"suffixes": [".go"], "all_of": ["\"net/http\""]}]}]
COLLECTOR_PROGRAM = b'"""A stand-in collector program for a test: it writes an empty facts file."""\nprint("[]")\n'


def go_road(maker: dict[str, object], program: str | None) -> dict[str, object]:
    return {
        "schema": "openpremise.input-road/v1", "stack": "go-nethttp", "profile": "go/nethttp",
        "fact_kinds": ["gn.route"],
        "collector": {"name": maker["name"], "sha256": maker["sha256"], "facts": "facts_file", "program": program,
                      "argv": None if program is None else ["python3", "-I", "-B", "{program}", "--out", "{out}"],
                      "stdin": "raw", "snapshot": None},
        "units": GO_ROAD_UNITS, "groups": [], "limits": {"max_roles": 1}, "not_derivable": None,
    }


class ZeroEdit(unittest.TestCase):
    """The tree's own tools, unchanged, run on a copy that gains a stack or a pack as data."""

    def setUp(self) -> None:
        refuse_if_in_tree(COLLECTED_STACK)
        self._td = tempfile.TemporaryDirectory(prefix="input-road-zero-edit-")
        self.base = Path(self._td.name)
        self.repo = mini_repo(self.base / "repo")

    def tearDown(self) -> None:
        self._td.cleanup()

    def catalog_row(self, stack: str) -> dict[str, object]:
        r = run("catalog", "--repo", self.repo)
        self.assertEqual(r.returncode, 0, r.stderr)
        rows = {s["stack"]: s for s in json.loads(r.stdout)["stacks"]}
        return rows[stack]

    def test_a_new_collected_stack_resolves_and_is_bindable_once_its_collector_is_in_the_tree(self) -> None:
        pack = self.repo / "packs" / "go-nethttp" / "route-guard.oppack"
        shutil.copytree(COLLECTED, pack)
        maker = read_json(COLLECTED / "KINDS.json")["built_makers"][0]["maker"]["collector"]  # type: ignore[index]
        assert isinstance(maker, dict)
        row = self.catalog_row("go-nethttp")
        self.assertEqual((row["bindable"], row["reason"]), ("no", "no_road"))
        write_json(self.repo / "kernel" / "roads" / "go-nethttp.json", go_road(maker, None))
        assert_tree_roads(self, self.repo)
        row = self.catalog_row("go-nethttp")
        self.assertEqual((row["bindable"], row["reason"]), ("no", "collector_not_in_tree"))
        self.assertEqual(row["obligations"], ["GO-NETHTTP-ROUTE-GUARD"])
        tree = self.base / "tree"
        (tree / "cmd").mkdir(parents=True)
        main = b'package main\n\nimport "net/http"\n\nfunc main() { http.ListenAndServe(":0", nil) }\n'
        (tree / "cmd" / "main.go").write_bytes(main)
        (tree / "cmd" / "util.go").write_bytes(b"package main\n")
        r = run("resolve", "--repo", self.repo, "--tree", tree)
        self.assertEqual(r.returncode, 0, r.stderr)
        units = json.loads(r.stdout)["units"]
        self.assertEqual([(u["stack"], u["kind"], u["path"], u["input_sha256"]) for u in units],
                         [("go-nethttp", "go-routes", "cmd/main.go", sha(main))])
        # The collector program, placed in the tree with the bytes its packs pin, makes the stack bindable.
        program = self.repo / "collectors" / "go_nethttp_routes.py"
        program.parent.mkdir()
        program.write_bytes(COLLECTOR_PROGRAM)
        pin = {"name": maker["name"], "sha256": sha(COLLECTOR_PROGRAM)}
        kinds = read_json(pack / "KINDS.json")
        kinds["built_makers"][0]["maker"]["collector"] = pin  # type: ignore[index]
        write_json(pack / "KINDS.json", kinds)
        write_json(self.repo / "kernel" / "roads" / "go-nethttp.json", go_road(pin, "collectors/go_nethttp_routes.py"))
        row = self.catalog_row("go-nethttp")
        self.assertEqual((row["bindable"], row["reason"]), ("yes", "collector_in_tree"))
        self.assertEqual(row["pack_rows"][0]["bindable"], "yes")
        self.assertIn("collectors/go_nethttp_routes.py", json.loads(run("kit-members", "--repo", self.repo).stdout))
        program.write_bytes(COLLECTOR_PROGRAM + b"\n")
        r = run("check", "--repo", self.repo)
        self.assertEqual(r.returncode, 1)
        self.assertIn(": collector_program_differs: ", r.stderr)

    def test_a_second_pack_reading_the_same_fact_kinds_needs_no_road_edit(self) -> None:
        road = self.repo / "kernel" / "roads" / "pqc-tls.json"
        before = road.read_bytes()
        second_pack(self.repo)
        assert_tree_roads(self, self.repo)
        row = self.catalog_row("pqc-tls")
        self.assertEqual(row["obligations"], ["PQC-TLS-1", "PQC-TLS-SECOND"])
        self.assertEqual([(p["obligation"], p["bindable"], p["reason"]) for p in row["pack_rows"]],
                         [("PQC-TLS-SECOND", "yes", "kernel_collects"), ("PQC-TLS-1", "yes", "kernel_collects")])
        self.assertEqual(road.read_bytes(), before)

    def test_a_second_pack_reading_a_further_fact_kind_needs_that_kind_in_the_road(self) -> None:
        second_pack(self.repo, inputs=["pqt.bundle", "pqt.other"])
        r = run("check", "--repo", self.repo)
        self.assertEqual(r.returncode, 1)
        self.assertIn(": fact_kinds_differ: ", r.stderr)


def git(repo: Path, *args: str) -> str:
    env = dict(os.environ, GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_NOSYSTEM="1")
    done = subprocess.run(["git", "-C", str(repo), "-c", "user.name=fixture", "-c", "user.email=", "-c",
                           "commit.gpgsign=false", *args], capture_output=True, text=True, env=env, timeout=600)
    if done.returncode != 0:
        raise AssertionError("git " + " ".join(args) + ": " + done.stderr)
    return done.stdout.strip()


def render_proof(pack: Path, work: Path) -> None:
    """Write a pack's Proof.lean with the tree's own term writer, as tools/tests/test_oppack_extensibility.py does."""
    manifest = read_json(pack / "OPPACK.json")
    kinds, claims = read_json(pack / "KINDS.json"), read_json(pack / "CLAIMS.json")
    group = work / "terms" / "kernel/profiles" / str(manifest["profile"]) / str(manifest["group"])
    write_json(group / "KINDS.maker.json", kinds["makers"])
    write_json(group / "KINDS.answers.json", kinds["answers"])
    write_json(group / "RULES.json", claims["rules"])
    write_json(group.parent / "WORDS.json", read_json(pack / "WORDS.json"))
    sub = tool(ROOT / "tools" / "profile_rules_lean.py", group)
    if sub.returncode != 0:
        raise AssertionError(sub.stderr)
    (pack / "Proof.lean").write_text(sub.stdout)
    shutil.rmtree(work / "terms")


class ZeroEditFullTree(unittest.TestCase):
    """A whole copy of the tree meets a new stack's pack as a contributor's change, then its road as a change of its
    own: the pack gates, the contribution gate, the staging check and the release kit agree at each step."""

    def test_a_new_stack_pack_then_its_road(self) -> None:
        refuse_if_in_tree(COLLECTED_STACK)
        with tempfile.TemporaryDirectory(prefix="input-road-full-") as td:
            repo = Path(td) / "repo"
            shutil.copytree(ROOT, repo, symlinks=True,
                            ignore=shutil.ignore_patterns(".git", "__pycache__", "target", ".lake"))
            git(repo, "init", "-q")
            git(repo, "add", "-A")
            git(repo, "commit", "-q", "-m", "base")
            base = git(repo, "rev-parse", "HEAD")
            pack = repo / "packs" / "go-nethttp" / "route-guard.oppack"
            shutil.copytree(COLLECTED, pack)
            render_proof(pack, Path(td))
            for args in (("check", "--repo", repo, "--no-lay"),
                         ("check", "--repo", repo, "--no-lay", "--base", base, "--pack", "go-nethttp/route-guard")):
                r = tool(OPPACK, *args)
                self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
            r = tool(ROOT / "tools" / "stage_oppacks.py", "--repo", repo, "--check")
            self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
            r = run("check", "--repo", repo)
            self.assertEqual(r.returncode, 0, r.stderr)
            self.assertIn("go-nethttp: no_road: ", r.stderr)
            kit = Path(td) / "kit-1"
            r = tool(OPPACK, "kit-build", "--repo", repo, "--out", kit)
            self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
            listed = read_json(kit / "RELEASE-KIT.json")["files"]
            assert isinstance(listed, dict)
            self.assertEqual(sorted(p for p in listed if p.startswith("kernel/roads/")),
                             sorted("kernel/roads/" + n + ".json" for n in road_names(repo)))
            # A road inside the pack's own change is refused by the contribution gate: it is a change of its own.
            maker = read_json(COLLECTED / "KINDS.json")["built_makers"][0]["maker"]["collector"]  # type: ignore[index]
            assert isinstance(maker, dict)
            road = repo / "kernel" / "roads" / "go-nethttp.json"
            write_json(road, go_road(maker, None))
            r = tool(OPPACK, "check", "--repo", repo, "--no-lay", "--base", base, "--pack", "go-nethttp/route-guard")
            self.assertNotEqual(r.returncode, 0)
            self.assertIn("shared or foreign edit: kernel/roads/go-nethttp.json", r.stderr)
            road.unlink()
            git(repo, "add", "-A")
            git(repo, "commit", "-q", "-m", "the pack")
            write_json(road, go_road(maker, None))
            r = run("check", "--repo", repo)
            self.assertEqual((r.returncode, r.stdout.strip()), (0, expected_check_line(repo)), r.stderr)
            r = tool(OPPACK, "check", "--repo", repo, "--no-lay")
            self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
            kit = Path(td) / "kit-2"
            r = tool(OPPACK, "kit-build", "--repo", repo, "--out", kit)
            self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
            self.assertIn("kernel/roads/go-nethttp.json", read_json(kit / "RELEASE-KIT.json")["files"])
            # A road that exists and does not hold refuses the kit.
            broken = go_road(maker, None)
            broken["fact_kinds"] = ["gn.other"]
            write_json(road, broken)
            r = tool(OPPACK, "kit-build", "--repo", repo, "--out", Path(td) / "kit-3")
            self.assertNotEqual(r.returncode, 0)
            self.assertIn("fact_kinds_differ", r.stderr)


class ResolverParity(unittest.TestCase):
    """Each regression fixture, laid out as repository files, resolves to the kind its case uses."""

    @classmethod
    def setUpClass(cls) -> None:
        cls._td = tempfile.TemporaryDirectory(prefix="input-road-fixtures-")
        cls.tree = Path(cls._td.name) / "tree"
        cls.cases: dict[str, dict[str, object]] = {}
        for i, case in enumerate(regression_cases()):
            folder = "c%04d" % i
            (cls.tree / folder).mkdir(parents=True)
            if "source" in case:
                name = file_name(str(case["kind"]), str(case["source"]))
                (cls.tree / folder / name).write_text(str(case["source"]), encoding="utf-8")
            else:
                files = case["files"]
                assert isinstance(files, dict)
                for role, body in files.items():
                    (cls.tree / folder / role).write_text(body, encoding="utf-8")
            cls.cases[folder] = case
        r = run("resolve", "--repo", ROOT, "--tree", cls.tree)
        cls.result = r
        cls.doc = json.loads(r.stdout) if r.returncode == 0 else {}
        cls.units = cls.doc.get("units", [])

    @classmethod
    def tearDownClass(cls) -> None:
        cls._td.cleanup()

    def test_the_corpus_resolves_whole(self) -> None:
        self.assertEqual(self.result.returncode, 0, self.result.stderr)
        self.assertEqual(len(self.cases), len(regression_cases()))
        self.assertEqual((self.doc["skipped"], self.doc["undecided"]), ([], []))
        self.assertEqual([u["path"] for u in self.units if u["incomplete"] or u["over_cap"]], [])

    def test_each_fixture_resolves_to_its_case_kind_or_is_listed(self) -> None:
        kinds: dict[str, set[str]] = {}
        for unit in self.units:
            kinds.setdefault(unit["path"].split("/")[0], set()).add(unit["kind"])
        missed = {str(c["id"]): str(c["kind"]) for f, c in self.cases.items() if c["kind"] not in kinds.get(f, set())}
        named_only = {i for i, k in missed.items() if k in NAMED_ONLY}
        self.assertEqual(set(missed) - named_only, UNSELECTED)
        self.assertEqual(sum(1 for c in self.cases.values() if c["kind"] in NAMED_ONLY), len(named_only))

    def test_framed_units_carry_the_bytes_the_fixture_hands_the_kernel(self) -> None:
        compared = 0
        frame_sources = pqc_check.frame_sources
        for unit in self.units:
            case = self.cases[unit["path"].split("/")[0]]
            files = case.get("files")
            if unit["kind"] != case["kind"] or not isinstance(files, dict):
                continue
            if sorted(role for role, _ in unit["files"]) != sorted(files):
                continue
            payload = frame_sources({k: v.encode("utf-8") for k, v in files.items()})
            self.assertEqual(unit["input_sha256"], sha(payload), case["id"])
            compared += 1
        self.assertGreaterEqual(compared, 150)

    def test_the_atomic_patterns_select_as_the_transcribed_ones(self) -> None:
        import random
        import re
        pieces = ["import", "from", "ssl", "jwt", "cryptography", "__import__", "import_module", "(", ")", "'", '"',
                  " ", "\t", "\n", "\r", "\u2028", "x", "os,", ".", "_", "#", "  \n  "]
        rng = random.Random(20261208)
        texts = ["".join(rng.choice(pieces) for _ in range(rng.randint(0, 14))) for _ in range(20000)]
        for stack, transcribed in TRANSCRIBED.items():
            road = read_json(ROOT / "kernel" / "roads" / (stack + ".json"))
            atomic = road["units"][-1]["select"][0]["all_of"][0]  # type: ignore[index]
            a, b = re.compile(transcribed, re.IGNORECASE), re.compile(atomic, re.IGNORECASE)
            differ = [t for t in texts if (a.search(t) is None) != (b.search(t) is None)]
            self.assertEqual(differ, [], stack)


class ReleaseKit(unittest.TestCase):
    def test_the_kit_carries_the_roads_and_resolves_from_its_own_copy(self) -> None:
        with tempfile.TemporaryDirectory(prefix="input-road-kit-") as td:
            kit = Path(td) / "kit"
            r = tool(OPPACK, "kit-build", "--repo", ROOT, "--out", kit)
            self.assertEqual(r.returncode, 0, r.stderr)
            listed = read_json(kit / "RELEASE-KIT.json")["files"]
            assert isinstance(listed, dict)
            members = json.loads(run("kit-members", "--repo", ROOT).stdout)
            roads = ["kernel/roads/" + n + ".json" for n in road_names(ROOT)]
            programs = {road["collector"]["program"] for rel in roads
                        if (road := read_json(ROOT / rel))["collector"] and road["collector"]["program"]}
            self.assertEqual(members, sorted(roads + ["tools/input_road.py", "tools/pqc_ast_snapshot.py", *programs]))
            for rel in members:
                self.assertEqual(listed[rel]["sha256"], sha((ROOT / rel).read_bytes()), rel)
            tree = Path(td) / "tree"
            (tree / "etc").mkdir(parents=True)
            (tree / "etc" / "my.cnf").write_text("[mysqld]\nrequire_secure_transport=ON\n", encoding="ascii")
            (tree / "etc" / "client.dsn").write_text("ssl-mode=VERIFY_IDENTITY\n", encoding="ascii")
            from_kit = subprocess.run([sys.executable, "-I", "-B", str(kit / "tools" / "input_road.py"), "resolve",
                                       "--repo", str(kit), "--tree", str(tree)], capture_output=True, text=True)
            from_tree = run("resolve", "--repo", ROOT, "--tree", tree)
            self.assertEqual(from_kit.returncode, 0, from_kit.stderr)
            self.assertEqual(from_kit.stdout, from_tree.stdout)
            units = json.loads(from_kit.stdout)["units"]
            self.assertEqual([(u["kind"], u["files"]) for u in units],
                             [("mysql", [["client.dsn", "etc/client.dsn"], ["my.cnf", "etc/my.cnf"]])])
            r = subprocess.run([sys.executable, "-I", "-B", str(kit / "tools" / "input_road.py"), "check", "--repo",
                                str(kit)], capture_output=True, text=True)
            self.assertEqual(r.returncode, 2)
            self.assertIn("need a source checkout", r.stderr)


class Bounds(unittest.TestCase):
    def setUp(self) -> None:
        self._td = tempfile.TemporaryDirectory(prefix="input-road-bounds-")
        self.tree = Path(self._td.name) / "tree"
        self.tree.mkdir()

    def tearDown(self) -> None:
        self._td.cleanup()

    def resolve(self, *flags: object, timeout: float = 300) -> dict[str, object]:
        r = run("resolve", "--repo", ROOT, "--tree", self.tree, *flags, timeout=timeout)
        self.assertEqual(r.returncode, 0, r.stderr)
        doc = json.loads(r.stdout)
        assert isinstance(doc, dict)
        return doc

    def test_bounds_and_links(self) -> None:
        tree = self.tree
        (tree / "a" / "b").mkdir(parents=True)
        (tree / "a" / "b" / "nginx.conf").write_text("ssl_protocols TLSv1.3;\n", encoding="ascii")
        (tree / "link.conf").symlink_to(tree / "a" / "b" / "nginx.conf")
        (tree / "bin.py").write_bytes(b"\xff\xfeimport ssl\n")
        r = run("resolve", "--repo", ROOT, "--tree", tree)
        self.assertEqual(r.returncode, 0, r.stderr)
        doc = json.loads(r.stdout)
        self.assertEqual(doc["skipped"], [["bin.py", "not_utf8"], ["link.conf", "symbolic_link"]])
        # A file left unread whose name a text-reading selector takes is undecided for that kind (java-jvm reads
        # any file name).
        self.assertEqual(sorted((u["kind"], u["path"]) for u in doc["undecided"]),
                         [("argon2id-params-v2", "bin.py"), ("django-drf-perms", "bin.py"),
                          ("flask-blueprint-auth", "bin.py"),
                          ("hmac-timing-safe", "bin.py"), ("java-jvm", "bin.py"), ("java-jvm", "link.conf"),
                          ("jwt-alg-none", "bin.py"), ("kms-python", "bin.py"), ("nginx", "link.conf"),
                          ("nginx-access-order", "link.conf"), ("nginx-path-norm", "link.conf"),
                          ("path-jail", "bin.py"), ("pycrypto", "bin.py"), ("pyjwt", "bin.py"),
                          ("python", "bin.py"), ("sqlalchemy-binds-v2", "bin.py"), ("sqlite-wal", "bin.py"),
                          ("stripe-webhook-hmac", "bin.py"), ("tls-client-verify-v2", "bin.py")])
        self.assertEqual([(u["kind"], u["path"]) for u in doc["units"]], [("nginx", "a/b/nginx.conf")])
        self.assertEqual(run("resolve", "--repo", ROOT, "--tree", tree, "--max-depth", "1").returncode, 2)
        self.assertEqual(run("resolve", "--repo", ROOT, "--tree", tree, "--max-files", "1").returncode, 2)
        self.assertEqual(run("resolve", "--repo", ROOT, "--tree", tree, "--max-total-bytes", "8").returncode, 2)
        self.assertEqual(run("resolve", "--repo", ROOT, "--tree", tree, "--max-formed-bytes", "8").returncode, 2)
        self.assertEqual(run("resolve", "--repo", ROOT, "--tree", tree).stdout, r.stdout)

    def test_every_directory_entry_counts_against_a_bound(self) -> None:
        for i in range(300):
            (self.tree / ("d%03d" % i)).mkdir()
            (self.tree / ("l%03d.conf" % i)).symlink_to(self.tree / "missing")
        r = run("resolve", "--repo", ROOT, "--tree", self.tree, "--max-files", "1", "--max-entries", "100")
        self.assertEqual(r.returncode, 2)
        self.assertIn("more than 100 directory entries", r.stderr)
        doc = self.resolve("--max-files", "1")
        self.assertEqual((doc["tree_entries"], len(doc["skipped"])), (600, 300))

    def test_hostile_python_text_resolves_within_a_stated_time(self) -> None:
        """Five files of 1 MiB each, shaped to make the transcribed import patterns backtrack, within 60 seconds."""
        size = 1 << 20

        def fill(line: str) -> str:
            return (line * (size // len(line) + 1))[:size]

        (self.tree / "one-line.py").write_text("import" + " " * (size - 8) + "\n", encoding="ascii")
        (self.tree / "imports.py").write_text(fill(("import " * 300)[:2047] + "\n"), encoding="ascii")
        (self.tree / "spaces.py").write_text(fill("import" + " " * 2040 + "\n"), encoding="ascii")
        (self.tree / "blank-lines.py").write_text("import" + " \n" * (size // 2 - 4), encoding="ascii")
        (self.tree / "froms.py").write_text(fill(("from " * 400)[:2047] + "\n"), encoding="ascii")
        start = time.monotonic()
        doc = self.resolve(timeout=60)
        self.assertLess(time.monotonic() - start, 60)
        self.assertEqual(sorted((u["path"], u["reason"]) for u in doc["undecided"]),
                         [("one-line.py", "line_over_bound")] * 3)
        self.assertEqual(doc["units"], [])

    def test_a_long_line_is_read_while_its_work_is_within_the_budget(self) -> None:
        """Lines over 2,048 characters are read while the squares of their lengths add up to at most 2**28; past that
        the three Python kinds whose patterns scan lines are undecided for the file, and the others are still read."""
        (self.tree / "a").mkdir()
        (self.tree / "b").mkdir()
        (self.tree / "c").mkdir()
        (self.tree / "a" / "client.py").write_text("import ssl\nBLOB = '" + "A" * 3000 + "'\n", encoding="ascii")
        (self.tree / "a" / "data.py").write_text("TABLE = '" + "B" * 3000 + "'\n", encoding="ascii")
        (self.tree / "b" / "hostile.py").write_text(("import " * 3000)[:16384] + "\n", encoding="ascii")
        (self.tree / "c" / "client.py").write_text("import ssl\nimport boto3\nkms = 1\nBLOB = '" + "C" * 16384
                                                   + "'\n", encoding="ascii")
        start = time.monotonic()
        doc = self.resolve(timeout=60)
        self.assertLess(time.monotonic() - start, 60)
        self.assertEqual([(u["kind"], u["path"]) for u in doc["units"]],
                         [("python", "a/client.py"), ("kms-python", "c/client.py")])
        self.assertEqual(sorted((u["kind"], u["path"], u["reason"]) for u in doc["undecided"]),
                         [(k, "c/client.py", "line_over_bound") for k in ("pycrypto", "pyjwt", "python")])

    def test_unit_memory_is_bounded_with_a_large_companion(self) -> None:
        """One 4 MiB openssl.cnf beside 200 Python files: every unit is over its cap and none is built in memory."""
        folder = self.tree / "d"
        folder.mkdir()
        (folder / "openssl.cnf").write_bytes(b"#" * (4 << 20))
        for i in range(200):
            (folder / ("a%04d.py" % i)).write_bytes(b"import ssl\n")
        probe = ("import resource, subprocess, sys\n"
                 "r = subprocess.run(sys.argv[1:], capture_output=True)\n"
                 "peak = resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss\n"
                 "print(r.returncode, peak if sys.platform == 'darwin' else peak * 1024)\n")
        out = Path(self._td.name) / "o.json"
        done = subprocess.run([sys.executable, "-I", "-B", "-c", probe, sys.executable, "-I", "-B", str(TOOL),
                               "resolve", "--repo", str(ROOT), "--tree", str(self.tree), "--out", str(out)],
                              capture_output=True, text=True, timeout=300)
        rc, peak = (int(v) for v in done.stdout.split())
        self.assertEqual(rc, 0, done.stderr)
        self.assertLess(peak, 200 * 1024 * 1024)
        units = json.loads(out.read_bytes())["units"]
        self.assertEqual(len(units), 201)
        self.assertTrue(all(u["over_cap"] and u["input_sha256"] is None for u in units))

    def test_a_file_left_out_marks_the_unit_that_would_have_carried_it(self) -> None:
        db, app, web = self.tree / "db", self.tree / "app", self.tree / "web"
        for folder in (db, app, web):
            folder.mkdir()
        (db / "postgresql.conf").write_text("ssl = on\n", encoding="ascii")
        (db / "pg_hba.conf").write_text("hostssl all all 0.0.0.0/0 cert\n", encoding="ascii")
        (db / "client.dsn").write_text("sslmode=verify-full\n", encoding="ascii")
        (db / "postgresql.auto.conf").write_bytes(b"# caf\xe9\nssl = off\n")
        (app / "client.py").write_text("import ssl\n", encoding="ascii")
        (self.tree / "real.cnf").write_text("MinProtocol = TLSv1.3\n", encoding="ascii")
        (app / "openssl.cnf").symlink_to(self.tree / "real.cnf")
        (web / "nginx.conf").write_text("ssl_protocols TLSv1.3;\n" + "#" * 200, encoding="ascii")
        (web / "site.conf").write_text("ssl_protocols TLSv1.3;\n" + "#" * 200, encoding="ascii")
        (self.tree / "big").mkdir()
        (self.tree / "big" / "nginx.conf").write_bytes(b"#" * ((1 << 20) + 1))
        doc = self.resolve("--max-file-bytes", "128")
        units = {(u["kind"], u["path"]): u for u in doc["units"]}
        pg = units[("pg", "db/pg_hba.conf")]
        self.assertEqual((pg["incomplete"], pg["input_sha256"]), ([["db/postgresql.auto.conf", "not_utf8"]], None))
        python = units[("python", "app/client.py")]
        self.assertEqual(python["incomplete"], [["app/openssl.cnf", "symbolic_link"]])
        nginx = units[("nginx", "web/nginx.conf")]
        self.assertEqual((nginx["over_cap"], nginx["incomplete"]), (False, [["web/nginx.conf", "file_over_bound"]]))
        big = units[("nginx", "big/nginx.conf")]
        self.assertEqual((big["over_cap"], big["input_bytes"], big["incomplete"]),
                         (True, 8 + len("nginx.conf") + (1 << 20) + 1, [["big/nginx.conf", "file_over_bound"]]))
        self.assertIn({"stack": "pqc-tls", "kind": "nginx", "path": "web/site.conf", "reason": "file_over_bound"},
                      doc["undecided"])


class Messages(unittest.TestCase):
    def test_help_describes_each_verb_and_flag(self) -> None:
        top = subprocess.run([sys.executable, "-I", "-B", str(TOOL), "--help"], capture_output=True, text=True)
        self.assertIn("form the units the roads select from a repository tree", top.stdout)
        sub = subprocess.run([sys.executable, "-I", "-B", str(TOOL), "resolve", "--help"], capture_output=True,
                             text=True)
        self.assertIn("most directory entries of any type", sub.stdout)
        self.assertIn("most bytes hashed into units in all", sub.stdout)


if __name__ == "__main__":
    unittest.main()
