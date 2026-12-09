"""Unit tests and an explicit release-kit-to-kernel test for the harvest roads.

Run the kernel test with python3 -B -m tools.tests.test_harvest_collectors
--kernel /path/to/assure-kernel.
"""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import shutil
import sys
import tempfile
import unittest

from tools.collectors import harvest_python

ROOT = Path(__file__).resolve().parents[2]
PYTHON = [sys.executable, "-I", "-B"]


def path_source(path="samples/current.txt"):
    return f"""\
import posixpath
root = posixpath.normpath('samples')
path = posixpath.normpath({path!r})
prefix = root if root.endswith('/') else root + '/'
inside = path == root or (path.startswith(prefix) and path[len(prefix):].split('/')[0] != '..')
""".encode()


def wal_source(*schedule):
    prefix = """\
import sqlite3
import tempfile
with tempfile.TemporaryDirectory() as directory:
    writer = sqlite3.connect(directory + '/model.db', autocommit=True)
    if writer.execute('PRAGMA journal_mode=WAL').fetchone() != ('wal',):
        raise RuntimeError('WAL unavailable')
    writer.execute('CREATE TABLE kv (k INTEGER PRIMARY KEY, v INTEGER NOT NULL)')
    reader = sqlite3.connect(directory + '/model.db', autocommit=True)
"""
    body = "".join("    " + stmt + "\n" for stmt in schedule)
    return (prefix + body + "    reader.close()\n    writer.close()\n").encode()


BEGIN_READER = "reader.execute('BEGIN DEFERRED')"
READ_ONE = "reader.execute('SELECT v FROM kv WHERE k=1').fetchall()"
WRITE_ONE = "writer.execute('INSERT OR REPLACE INTO kv VALUES (1, 20)')"
END_READER = "reader.execute('COMMIT')"


class HarvestCollectorTests(unittest.TestCase):
    def word(self, kind, source):
        row, = harvest_python.facts(kind, source)
        operand = "jail" if kind == "path-jail" else "reader_view"
        return row["values"][operand]

    def test_literal_path_operands(self):
        self.assertEqual(self.word("path-jail", path_source()), "inside")
        self.assertEqual(self.word("path-jail", path_source("other/current.txt")), "outside")
        self.assertEqual(self.word("path-jail", path_source("samples-work/current.txt")), "outside")

    def test_path_accepts_consistent_import_and_local_names(self):
        aliased = path_source().replace(b"import posixpath", b"import posixpath as paths").replace(
            b"posixpath.normpath", b"paths.normpath")
        aliased = aliased.replace(b"root", b"base").replace(b"prefix", b"base_prefix").replace(
            b"inside", b"permitted")
        self.assertEqual(self.word("path-jail", aliased), "inside")

    def test_unsupported_path_source_is_unknown(self):
        original = path_source()
        variants = [
            original.replace(b"import posixpath", b"import posixpath\nposixpath = local_paths"),
            original.replace(b"'samples/current.txt'", b"configured_path"),
            original.replace(b"normpath", b"realpath"),
            original.replace(b"inside = path", b"# inside = path"),
            original + b"\ninside = external_check()\n",
            path_source("a" * 49),
            path_source("\u00e9"),
            b"import posixpath\nvalue = (",
            b"import posixpath\n#\xff",
            b"# coding: latin-1\n" + original,
            original + b"#" * harvest_python.MAX_SOURCE_BYTES,
        ]
        for index, source in enumerate(variants):
            with self.subTest(index=index):
                self.assertEqual(self.word("path-jail", source), "unknown")

    def test_wal_snapshot_begins_at_first_read(self):
        self.assertEqual(self.word("sqlite-wal", wal_source(BEGIN_READER, WRITE_ONE, READ_ONE, END_READER)),
                         "latest")
        self.assertEqual(self.word("sqlite-wal", wal_source(BEGIN_READER, READ_ONE, WRITE_ONE, READ_ONE, END_READER)),
                         "lagged")
        rollback = "writer.execute('ROLLBACK')"
        start_write = "writer.execute('BEGIN IMMEDIATE')"
        self.assertEqual(self.word("sqlite-wal", wal_source(BEGIN_READER, READ_ONE, start_write, WRITE_ONE,
                                                            rollback, READ_ONE, END_READER)), "latest")
        write_other = WRITE_ONE.replace("(1, 20)", "(2, 20)")
        self.assertEqual(self.word("sqlite-wal", wal_source(BEGIN_READER, READ_ONE, write_other, READ_ONE,
                                                            END_READER)), "latest")

    def test_wal_accepts_consistent_import_and_local_names_and_sql_spacing(self):
        aliased = wal_source("reader.execute(' select v from kv where k = 1 ').fetchall()")
        aliased = aliased.replace(b"import sqlite3", b"import sqlite3 as db").replace(
            b"sqlite3.connect", b"db.connect").replace(b"reader", b"source").replace(
            b"writer", b"publisher").replace(b"directory", b"workspace")
        self.assertEqual(self.word("sqlite-wal", aliased), "latest")

    def test_unsupported_wal_source_is_unknown(self):
        original = wal_source(BEGIN_READER, READ_ONE, END_READER)
        variants = [
            original.replace(b"journal_mode=WAL", b"journal_mode=DELETE"),
            original.replace(b"    reader.execute", b"    reader = local_connection\n    reader.execute", 1),
            original.replace(b".fetchall()", b".fetchone()"),
            wal_source("writer.execute('PRAGMA busy_timeout=1000')",
                       "writer.execute('PRAGMA synchronous=FULL')", READ_ONE),
            wal_source(BEGIN_READER, READ_ONE),
            wal_source(BEGIN_READER, BEGIN_READER, READ_ONE, END_READER),
            wal_source(WRITE_ONE),
            wal_source("reader.execute('SELECT\\v v FROM kv WHERE k=1').fetchall()"),
            wal_source(*([READ_ONE] * 25)),
        ]
        for index, source in enumerate(variants):
            with self.subTest(index=index):
                self.assertEqual(self.word("sqlite-wal", source), "unknown")

    def test_cli_preserves_declared_operand_order(self):
        with tempfile.TemporaryDirectory() as temp:
            for kind, operand, source in [("path-jail", "jail", path_source()),
                                          ("sqlite-wal", "reader_view", wal_source(READ_ONE))]:
                out = Path(temp) / f"{kind}.json"
                run(*PYTHON, ROOT / "tools/collectors/harvest_python.py", "--kind", kind, "--out", out,
                    source=source)
                fact, = json.loads(out.read_bytes())
                self.assertEqual(list(fact["values"]), ["site", operand])

    def test_fact_identity_is_stable_for_equal_bytes(self):
        for kind, source in [("path-jail", path_source()), ("sqlite-wal", wal_source(READ_ONE))]:
            fact, = harvest_python.facts(kind, source)
            self.assertEqual([fact], harvest_python.facts(kind, source))
            site = fact["values"]["site"]
            expected = hashlib.sha256(f'["{site}"]'.encode("ascii")).hexdigest()
            self.assertEqual(fact["id"], f'{fact["kind"]}:{expected}')
            self.assertNotEqual(fact["id"],
                                harvest_python.facts(kind, source + b"\n")[0]["id"])


def run(*args, source=None):
    result = subprocess.run(args, input=source, capture_output=True, timeout=120)
    if result.returncode:
        raise AssertionError(f"{args!r} returned {result.returncode}\n"
                             + result.stdout.decode(errors="replace")
                             + result.stderr.decode(errors="replace"))
    return result.stdout


def verify_kernel(kernel):
    """Build the public kit, resolve tree units, run the pinned program and grade its facts."""
    cases = {
        "path-jail": (path_source(), path_source("other/current.txt"), b"import posixpath\n"),
        "sqlite-wal": (wal_source(BEGIN_READER, WRITE_ONE, READ_ONE, END_READER),
                       wal_source(BEGIN_READER, READ_ONE, WRITE_ONE, READ_ONE, END_READER),
                       wal_source(WRITE_ONE)),
    }
    with tempfile.TemporaryDirectory() as temp:
        scratch = Path(temp)
        kit = scratch / "kit"
        run(*PYTHON, ROOT / "tools/oppack.py", "kit-build", "--repo", ROOT, "--out", kit)
        seal = json.loads((kit / "RELEASE-KIT.json").read_bytes())
        # The kit ships the collector; the external packs also need to be laid.
        staged = scratch / "staged"
        shutil.copytree(ROOT, staged, symlinks=True,
                        ignore=shutil.ignore_patterns(".git", ".lake", "target", "__pycache__"))
        run(*PYTHON, ROOT / "tools/stage_oppacks.py", "--repo", staged)
        for kind, (positive, negative, unknown) in cases.items():
            stack = "lh-" + kind
            rel = f"kernel/roads/{stack}.json"
            road = json.loads((kit / rel).read_bytes())
            program = road["collector"]["program"]
            digest = hashlib.sha256((kit / program).read_bytes()).hexdigest()
            assert digest == seal["files"][program]["sha256"] == road["collector"]["sha256"]
            pinned = scratch / stack
            run(*PYTHON, ROOT / "tools/profile_folder.py", "lay", "--repo", staged,
                "--profile", road["profile"], "--served", "yes", "--out", pinned)
            for index, (sources, expected) in enumerate([
                ([positive], "holds"), ([negative], "disproven"), ([unknown], "not_established"),
                ([positive, unknown], "not_established"), ([positive, negative, unknown], "disproven"),
                ([positive, positive], "holds"),
            ]):
                case = scratch / f"{stack}-{index}"
                source_tree = case / "tree"
                source_tree.mkdir(parents=True)
                for n, source in enumerate(sources):
                    (source_tree / f"unit{n}.py").write_bytes(source)
                (source_tree / "unselected.py.txt").write_bytes(positive)
                selection = json.loads(run(*PYTHON, kit / "tools/input_road.py", "resolve",
                                           "--repo", kit, "--tree", source_tree))
                units = [unit for unit in selection["units"] if unit["stack"] == stack]
                assert len(units) == len(sources), selection
                facts = {}
                for n, unit in enumerate(units):
                    data = (source_tree / unit["path"]).read_bytes()
                    assert hashlib.sha256(data).hexdigest() == unit["input_sha256"], unit
                    temporary = case / f"unit-{n}.json"
                    argv = {"program": str(kit / program), "kind": unit["kind"], "out": str(temporary)}
                    run(*(part.format_map(argv) for part in road["collector"]["argv"]), source=data)
                    for fact in json.loads(temporary.read_bytes()):
                        assert facts.setdefault(fact["id"], fact) == fact
                facts_file = case / "facts.json"
                facts_file.write_text(json.dumps(list(facts.values())), encoding="ascii")
                claims = case / "claims.json"
                run(kernel, "check", "--profile", road["profile"], "--pinned", pinned, "--out", claims,
                    "--facts-file", facts_file)
                obligation = "HARVEST-" + kind.upper()
                result, = [row["word"] for row in json.loads(claims.read_bytes())["claims"]
                           if row["obligation_id"] == obligation]
                assert result == expected, (stack, index, result, expected)
                print(f"{stack} case {index + 1}: {result}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--kernel", type=Path)
    args, remaining = parser.parse_known_args()
    if args.kernel is None:
        unittest.main(argv=[sys.argv[0], *remaining])
    else:
        verify_kernel(args.kernel.resolve(strict=True))
