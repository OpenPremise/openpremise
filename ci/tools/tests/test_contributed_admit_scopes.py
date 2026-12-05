"""The contributed-premise door's scopes beyond the registries it first held, and git's address limit by platform.

The scopes: Go modules, Maven coordinates, NuGet ids, OS packages, kernel.org releases and language runtimes, each
held whole to a closed form (`scope_fault`), with the archive's name and the record's release bound to the scope where
the scope fixes them. Each new scope is admitted end to end by `admit` over a real store (exit 0), and a malformed or
hostile one is refused with its deterministic code and place (exit 1), the same report bytes on a second run. The
limit: off darwin a refusal of git's address limit still ends the run; on darwin it is held and git runs.

    python3.14 -B -m unittest ci.tools.tests.test_contributed_admit_scopes      (from the tree's root)
"""
import hashlib
import json
import os
import resource
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

from ci.tools import contributed_admit as door

TOOL = Path(door.__file__).resolve()

ADMITTED = [
    "library/go/golang.org/x/net",
    "library/go/github.com/Masterminds/semver/v3",
    "library/go/gopkg.in/yaml.v3",
    "library/maven/org.apache.logging.log4j/log4j-core",
    "library/maven/com.fasterxml.jackson.core/jackson-databind",
    "library/nuget/Newtonsoft.Json",
    "library/nuget/System.Text.Json",
    "os/debian/libssl3",
    "os/ubuntu/openssh-server",
    "os/alpine/musl",
    "os/fedora/OpenEXR-libs",
    "os/arch/python-requests",
    "os/rhel/glibc",
    "kernel/linux/6.6",
    "kernel/linux/6.6.12",
    "kernel/linux/2.6.32.271",                      # four numbers, as the 2.6 series wrote them (a form, no release)
    "runtime/go/1.22.3",
    "runtime/node/20.11.1",
    "runtime/openjdk/21.0.2",
    "runtime/cpython/3.12.4",
    # the four the door held before, unchanged
    "library/pypi/flask",
    "library/npm/@scope/name",
    "library/crates/serde",
    "library/cpython/cpython",
]

FORMS = "scope is not " + door.SCOPE_FORMS
GO = "the package is not of its registry's name form"
MAVEN = "the group or the artifact is not of Maven's coordinate form"
DISTRO = "the distribution is not one of almalinux, alpine, amazonlinux, arch, centos, debian, fedora, opensuse, rhel, " \
    "rocky, ubuntu"
OS_NAME = "the package is not of its distribution's name form"
LINUX = "the release is not a kernel.org release: two to four whole numbers joined by full stops, each of at most nine " \
    "digits with no leading zero"
RUNTIME = "the runtime is not one of bun, cpython, deno, dotnet, erlang-otp, go, node, openjdk, php, pypy, ruby, rust"
RELEASE = "the release is not one to four whole numbers joined by full stops, each of at most nine digits with no " \
    "leading zero"

REFUSED = [
    ("library/go/golang.org/x/../../etc", GO),          # a climbing element
    ("library/go/golang.org/x/.hidden", GO),            # an element beginning with a full stop
    ("library/go/golang.org/x/net.", GO),               # an element ending with one
    ("library/go/golang.org//net", GO),                 # an empty element
    ("library/go/Golang.org/x/net", GO),                # an upper-case host
    ("library/go/localhost/x", GO),                     # a host with no full stop
    ("library/go/golang.org/x~1", GO),                  # a tilde
    ("library/go/golang.org/x/net\n", FORMS),           # a line feed, written escaped in the JSON: off every form
    ("library/go/golang.org/x/nét", GO),           # a byte outside ASCII
    ("library/go/", FORMS),
    ("library/maven/org..apache/core", MAVEN),
    ("library/maven/org.apache/.core", MAVEN),
    ("library/maven/org.apache", FORMS),
    ("library/maven/org.apache/core/extra", FORMS),
    ("library/nuget/" + "a" * 101, GO),
    ("library/nuget/Bad..Name", GO),
    ("os/gentoo/openssl", DISTRO),
    ("os/Debian/openssl", DISTRO),
    ("os/debian/A", OS_NAME),
    ("os/debian/x", OS_NAME),                           # Debian policy: at least two characters
    ("os/debian/libssl3/../../x", OS_NAME),
    ("os/arch/-x", OS_NAME),
    ("kernel/linux/6", LINUX),
    ("kernel/linux/06.6", LINUX),
    ("kernel/linux/6.6-rc1", LINUX),
    ("kernel/linux/6.6.1.2.3", LINUX),
    ("kernel/linux/1234567890.1", LINUX),
    ("kernel/k1", FORMS),                               # the tree's own kernel scopes are no door scope
    ("kernel/linux", FORMS),
    ("runtime/java/21", RUNTIME),
    ("runtime/openjdk/21.0.2+13", RELEASE),
    ("runtime/node/v20.11.1", RELEASE),
    ("runtime/go/", FORMS),
    ("library/pip/flask", FORMS),
    ("hardware/datasheet/x", FORMS),
    ("", FORMS),
]


def canonical(obj) -> bytes:
    return door.canonical(obj)


def contribution(scope, archive, release, tag="0"):
    """One contribution folder's five files, of the closed form, for the scope: its id, and the files by path."""
    pin = hashlib.sha256(("archive " + scope + tag).encode("utf-8")).hexdigest()
    statement = "C1. The release named in the record behaves as its source text says (%s, %s)." % (
        hashlib.sha256(scope.encode("utf-8")).hexdigest()[:16], tag)
    fid = door.content_key(pin, statement)
    read = ("FIRST READ. %s %s.\nCLAUSE 1\n  member src/a.txt, lines 1-2\n" % (scope, release)).encode("ascii")
    files = {
        "ROW.json": {"id": fid, "artefact": {"kind": "external", "path": None, "sha": pin}, "statement": statement,
                     "scope": scope, "source": "%s src/a.txt lines 1-2" % archive, "status": "premised",
                     "proof": None},
        "CITES.json": {"schema": door.CITES_SCHEMA, "premise": fid, "scope": scope,
                       "archive": {"name": archive, "sha256": pin},
                       "cites": [{"clause": "C1", "member": "src/a.txt", "lines": [1, 2],
                                  "sha256": hashlib.sha256(b"member").hexdigest()}]},
        "RECORD.json": {"schema": door.RECORD_SCHEMA, "premise": fid, "release": release, "clauses": 1,
                        "read": {"path": "READ.txt", "sha256": hashlib.sha256(read).hexdigest()}, "second": None,
                        "not_established": [{"what": "Behaviour at run time.", "work": "Run it on a clean host."}]},
        "READ.txt": read,
    }
    return fid, {"contributed/%s/%s" % (fid, n): (b if isinstance(b, bytes) else canonical(b)) for n, b in files.items()}


class ScopeForms(unittest.TestCase):
    def test_each_admitted_form(self):
        for scope in ADMITTED:
            self.assertIsNone(door.scope_fault(scope), scope)

    def test_each_refusal_is_its_one_line(self):
        for scope, why in REFUSED:
            self.assertEqual(door.scope_fault(scope), why, repr(scope))
        self.assertEqual(door.scope_fault(None), "scope is not a text")
        self.assertEqual(door.scope_fault(["library/pypi/x"]), "scope is not a text")

    def test_the_release_a_scope_names(self):
        self.assertEqual(door.scope_release("kernel/linux/6.6.12"), "6.6.12")
        self.assertEqual(door.scope_release("runtime/node/20.11.1"), "20.11.1")
        for scope in ("library/go/golang.org/x/net", "os/debian/libssl3", "library/cpython/cpython"):
            self.assertIsNone(door.scope_release(scope), scope)

    def test_the_archive_name_a_scope_fixes(self):
        def fault(scope, name):
            _, files = contribution(scope, name, "1.0")
            cites = json.loads(next(b for p, b in files.items() if p.endswith("CITES.json")))
            return door.cites_fault(cites)
        self.assertIsNone(fault("library/go/golang.org/x/net", "v0.17.0.zip"))
        self.assertIsNone(fault("library/go/golang.org/x/net", "v0.0.0-20231102201530-6f9a0e3c5d0e.zip"))
        self.assertIsNone(fault("library/go/github.com/x/y", "v2.0.1+incompatible.zip"))
        for name in ("net-0.17.0.zip", "v0.17.zip", "v01.2.3.zip", "v0.17.0.tar.gz"):
            self.assertEqual(fault("library/go/golang.org/x/net", name), "under library/go/<module> the archive's "
                             "name is not the module proxy's v<major>.<minor>.<patch>[-<pre-release>][+incompatible]"
                             ".zip", name)
        self.assertIsNone(fault("kernel/linux/6.6.12", "linux-6.6.12.tar.xz"))
        self.assertIsNone(fault("kernel/linux/6.6.12", "linux-6.6.12.tar.gz"))
        for name in ("linux-6.6.11.tar.xz", "linux-6.6.12.tar.bz2", "linux-6.6.12.tar.xz.sign", "6.6.12.tar.xz"):
            self.assertEqual(fault("kernel/linux/6.6.12", name), "under kernel/linux/<release> the archive's name is "
                             "not linux-<release>.tar.xz or .tar.gz of the scope's release", name)
        # the other new scopes take the door's one archive form, as the registries did before; a Debian version's `~`
        # is off that form (the archive check joins the name into an address), so such an archive is refused
        self.assertIsNone(fault("os/debian/libssl3", "openssl_3.0.11-1.dsc"))
        self.assertEqual(fault("os/debian/libssl3", "openssl_3.0.11-1~deb12u2.dsc"), "archive is not exactly {name of "
                         "the form [A-Za-z0-9][A-Za-z0-9._+-]{0,254}, sha256 64 lower-case hex}")
        self.assertIsNone(fault("library/maven/org.apache.logging.log4j/log4j-core", "log4j-core-2.21.1.jar"))


class Admit(unittest.TestCase):
    """`admit` over a real store: a base holding an empty ledger, a head adding contributions."""

    def setUp(self):
        space = tempfile.TemporaryDirectory()
        self.addCleanup(space.cleanup)
        self.space = Path(space.name).resolve()
        self.repo = self.space / "repo"
        self.repo.mkdir()
        self.git("init", "-q", "-b", "main")
        for k, v in (("user.name", "Contributor"), ("user.email", "contributor@example.invalid"),
                     ("commit.gpgsign", "false"), ("core.hooksPath", os.devnull)):
            self.git("config", k, v)
        self.write({"README.txt": b"base\n", "premises/PREMISES.json": canonical({"premises": []})})
        self.base = self.commit("base")

    def git(self, *args):
        return subprocess.check_output(["git", "-C", str(self.repo), *args], text=True).strip()

    def write(self, files):
        for path, raw in files.items():
            target = self.repo / path
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(raw)

    def commit(self, message):
        self.git("add", "-A")
        self.git("commit", "-qm", message)
        return self.git("rev-parse", "HEAD")

    def admit(self, contributions):
        """A head of these contributions on the base, run twice: the exit, the report and whether both runs wrote
        the same bytes."""
        self.git("checkout", "-q", "--detach", self.base)
        for files in contributions:
            self.write(files)
        head = self.commit("contribute")
        runs = []
        for n in (1, 2):
            out = self.space / ("report-%s-%d.json" % (head, n))
            p = subprocess.run([sys.executable, "-I", "-S", "-B", str(TOOL), "admit", "--repo", str(self.repo),
                                "--base", self.base, "--head", head, "--out", str(out)], capture_output=True)
            self.assertIn(p.returncode, (0, 1), p.stderr.decode("utf-8", "replace"))
            runs.append((p.returncode, out.read_bytes(), p.stdout))
        self.assertEqual(runs[0], runs[1], "the second run's exit, report or lines differ from the first's")
        return runs[0][0], json.loads(runs[0][1])

    def test_go_os_and_linux_kernel_admitted_together(self):
        made = [contribution("library/go/golang.org/x/net", "v0.17.0.zip", "0.17.0"),
                contribution("os/debian/libssl3", "openssl_3.0.11-1.debian.tar.xz", "3.0.11"),
                contribution("kernel/linux/6.6.12", "linux-6.6.12.tar.xz", "6.6.12")]
        code, report = self.admit([f for _, f in made])
        self.assertEqual(code, 0, report)
        self.assertIs(report["admit"], True)
        self.assertEqual(report["refused"], [])
        self.assertEqual(sorted(report["ids"]), sorted(fid for fid, _ in made))

    def test_maven_nuget_and_runtime_admitted_together(self):
        made = [contribution("library/maven/org.apache.logging.log4j/log4j-core", "log4j-core-2.21.1-sources.jar",
                             "2.21.1"),
                contribution("library/nuget/Newtonsoft.Json", "newtonsoft.json.13.0.3.nupkg", "13.0.3"),
                contribution("runtime/go/1.22.3", "go1.22.3.src.tar.gz", "1.22.3")]
        code, report = self.admit([f for _, f in made])
        self.assertEqual(code, 0, report)
        self.assertEqual(sorted(report["ids"]), sorted(fid for fid, _ in made))

    def refused(self, scope, archive, release):
        fid, files = contribution(scope, archive, release)
        code, report = self.admit([files])
        self.assertEqual(code, 1, report)
        self.assertIs(report["admit"], False)
        return fid, sorted((r["code"], r["at"]) for r in report["refused"])

    def test_a_climbing_go_module_is_refused_in_both_files(self):
        fid, got = self.refused("library/go/golang.org/x/../../etc", "v0.17.0.zip", "0.17.0")
        self.assertEqual(got, [("keys", "contributed/%s/CITES.json" % fid), ("keys", "contributed/%s/ROW.json" % fid)])

    def test_an_unknown_distribution_is_refused(self):
        fid, got = self.refused("os/gentoo/openssl", "openssl-3.0.11.tar.gz", "3.0.11")
        self.assertEqual(got, [("keys", "contributed/%s/CITES.json" % fid), ("keys", "contributed/%s/ROW.json" % fid)])

    def test_a_kernel_archive_of_another_release_is_refused(self):
        fid, got = self.refused("kernel/linux/6.6.12", "linux-6.6.11.tar.xz", "6.6.12")
        self.assertEqual(got, [("keys", "contributed/%s/CITES.json" % fid)])

    def test_a_record_of_another_release_than_its_scope_names_is_refused(self):
        fid, got = self.refused("runtime/go/1.22.3", "go1.22.3.src.tar.gz", "1.22.2")
        self.assertEqual(got, [("files_disagree", "contributed/%s/RECORD.json" % fid)])
        fid, got = self.refused("kernel/linux/6.6.12", "linux-6.6.12.tar.xz", "6.6.13")
        self.assertEqual(got, [("files_disagree", "contributed/%s/RECORD.json" % fid)])

    def test_the_tree_s_own_kernel_scope_is_no_door_scope(self):
        fid, got = self.refused("kernel/k1", "k1.tar.gz", "1")
        self.assertEqual(got, [("keys", "contributed/%s/CITES.json" % fid), ("keys", "contributed/%s/ROW.json" % fid)])

    def test_a_go_module_with_a_line_feed_is_refused(self):
        fid, got = self.refused("library/go/golang.org/x/net\nrm", "v0.17.0.zip", "0.17.0")
        self.assertEqual(got, [("keys", "contributed/%s/CITES.json" % fid), ("keys", "contributed/%s/ROW.json" % fid)])


class GitLimit(unittest.TestCase):
    """git's address limit (`git_child`): strict off darwin, the kernel's refusal held on darwin."""

    def refusing(self, *args):
        raise ValueError("current limit exceeds maximum limit")

    def test_off_darwin_a_refusal_of_the_limit_still_ends_the_run(self):
        with mock.patch.object(door, "DARWIN", False), mock.patch.object(door.resource, "setrlimit", self.refusing):
            with self.assertRaises(ValueError):
                door.git_child()

    def test_on_darwin_the_refusal_is_held(self):
        with mock.patch.object(door, "DARWIN", True), mock.patch.object(door.resource, "setrlimit", self.refusing):
            self.assertIsNone(door.git_child())

    def test_the_limit_asked_is_the_tool_s_own(self):
        asked = []
        with mock.patch.object(door.resource, "getrlimit", lambda r: (resource.RLIM_INFINITY, resource.RLIM_INFINITY)), \
                mock.patch.object(door.resource, "setrlimit", lambda r, v: asked.append((r, v))):
            door.git_child()
        self.assertEqual(asked, [(resource.RLIMIT_AS, (door.GIT_LIMIT, door.GIT_LIMIT))])

    def test_a_git_child_runs_and_holds_the_limit_where_the_kernel_takes_it(self):
        probe = "import resource; print(resource.getrlimit(resource.RLIMIT_AS)[1])"
        out = subprocess.run([sys.executable, "-I", "-S", "-c", probe], preexec_fn=door.git_child,
                             capture_output=True, text=True, check=True).stdout.strip()
        if sys.platform == "darwin":
            self.assertEqual(int(out), resource.getrlimit(resource.RLIMIT_AS)[1])
        else:
            self.assertEqual(int(out), door.GIT_LIMIT)


if __name__ == "__main__":
    unittest.main()
