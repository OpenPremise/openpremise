"""Rehearse the three public contribution decisions in independent local Git histories."""
import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

from tools.public_inputs import permitted_name

IDENTITY = "Veloc1tyE"
EMAIL = "45901181+Veloc1tyE@users.noreply.github.com"
UNIT = "route-access"
SUBJECT = "7f57ef642d369649115c01edacb8667f68012a3dcf0b9d54c2287a964ac101ea"
PROFILE = "http-observed"
SLOT = "ci/open-entry/slots/route-access.json"
SOURCE = "profiles/OpenRouteAccess.lean"
PAGES = ("premises/blueprint/PREMISE-BLUEPRINT.json", "premises/blueprint/PREMISE-BLUEPRINT.md")
BASE_FILES = {
    "ci/tools/__main__.py", "ci/tools/spec_run.py", "tools/__main__.py", "tools/public_inputs.py",
    SLOT, SOURCE, "ci/lean/MODEL-WORD.json", "kernel/profiles/TERMS.json", "kernel/src/trunk/BUILT-MAKERS.json",
    "premises/PREMISES.json", "premises/FLOOR.json", "premises/SHARED-LIMITS.json", "ci/spec/open_entry/ROWS.json",
    ".github/CODEOWNERS",
    "ci/boundary/BOUNDARY.json", "ci/tools/library_side.py", "tools/js_snapshot.mjs",
    "ci/tools/contributed_admit.py", "ci/tools/open_entry_decider.py", "ci/tools/open_entry_views.py",
    "ci/tools/spec_shard_format.py", "ci/tools/spec_shards.py", "tools/open_entry_catalog.py",
    "tools/profile_folder.py", "tools/premise_blueprint.py", "tools/cut_makers_table.py",
    "premises/blueprint/CONTRIBUTING.md", "ci/tools/premise_footings.py", "ci/tools/tree_check.py",
    "ci/clean-history/ALLOWED-EMAIL-DOMAINS.txt",
}
TOOLS = ("ci/tools/__main__.py", "tools/__main__.py", "tools/public_inputs.py", "tools/profile_folder.py", "tools/cut_makers_table.py", "tools/premise_blueprint.py",
         "tools/open_entry_catalog.py", "ci/tools/open_entry_decider.py", "ci/tools/open_entry_views.py",
         "ci/tools/spec_shards.py", "ci/tools/spec_shard_format.py", "ci/tools/premise_footings.py",
         "ci/tools/tree_check.py", "ci/tools/contributed_admit.py", "ci/tools/iplit.py", "ci/tools/boundary.py",
         "ci/tools/clean_history.py", "ci/tools/public_wording.py", "ci/tools/open_entry_transport.py",
         "ci/tools/publish_carry.py", "ci/tools/open_cut.py", "ci/tools/open_entry_activate.py")
FILES = tuple(f"contributed/{SUBJECT}/{name}" for name in ("CITES.json", "READ.txt", "RECORD.json", "ROW.json"))


def digest(data):
    return sha256(data).hexdigest()


def run(args, *, cwd=None, data=None, env=None, rc=0):
    result = subprocess.run(args, cwd=cwd, input=data, env=env, capture_output=True)
    if result.returncode != rc:
        raise ValueError(f"{Path(args[0]).name} returned {result.returncode}, expected {rc}: "
                         + (result.stderr + result.stdout).decode(errors="replace")[:900])
    return result.stdout


class Objects:
    def __init__(self, repo, env, exclude=()):
        self.repo = repo
        self.env = env
        self.exclude = exclude

    def git(self, *args, data=None):
        return run(["git", "--no-replace-objects", "-c", "core.hooksPath=/dev/null",
                    "-c", "protocol.allow=never", *args], cwd=self.repo, env=self.env, data=data)

    def file(self, commit, name):
        if not permitted_name(name, self.exclude):
            raise ValueError("protected projection input")
        # Inspect the path entry's mode before reading a regular blob.
        info = self.git("ls-tree", "-z", commit, "--", name)
        if not info or b"\t" not in info:
            raise ValueError("missing projection input: " + name)
        entry, path = info.rstrip(b"\0").split(b"\t", 1)
        mode, kind, oid = entry.split()
        if path.decode() != name or mode not in (b"100644", b"100755") or kind != b"blob":
            raise ValueError("projection input is not a regular file: " + name)
        return self.git("cat-file", "blob", oid)

    def names(self, commit, path):
        if not permitted_name(path, self.exclude):
            raise ValueError("protected projection prefix")
        pending = [path]
        names = []
        while pending:
            selected = pending.pop()
            for row in self.git("ls-tree", "-z", commit, "--", selected).split(b"\0"):
                if not row:
                    continue
                entry, raw = row.split(b"\t", 1)
                name = raw.decode()
                if not permitted_name(name, self.exclude):
                    continue
                if entry.split()[1] == b"tree":
                    pending.append(name + "/")
                else:
                    names.append(name)
        return sorted(names)

    def commit(self, parent, files, message):
        self.git("read-tree", parent or "--empty")
        for name, content in sorted(files.items()):
            if not permitted_name(name, self.exclude):
                raise ValueError("protected fixture")
            if content is None:
                self.git("update-index", "--force-remove", "--", name)
                continue
            oid = self.git("hash-object", "-w", "--stdin", data=content).strip().decode()
            self.git("update-index", "--add", "--cacheinfo", "100644", oid, name)
        tree = self.git("write-tree").strip().decode()
        args = ["-p", parent] if parent else []
        return self.git("commit-tree", tree, *args, "-m", message).strip().decode()


def projection(store, commit, root, profile, additional):
    selected = set(BASE_FILES) | set(additional)
    selected.update(store.names(commit, ".github/workflows"))
    prefix = "kernel/profiles/" + profile
    selected.update(store.names(commit, prefix))
    manifest = json.loads(store.file(commit, prefix + "/PROFILE.json"))
    selected.update(e["path"] for e in manifest["tree_files"])
    table = json.loads(store.file(commit, prefix + "/CLAIMS-TABLE.json"))
    ids = set(table.get("reading_tool_premise_ids", []))
    for row in table["lines"] + table["under"]:
        for name in ("premise_ids", "disproven_premise_ids"):
            ids.update(row.get(name, []))
    # Copy each actual profile footing, its attached evidence and pinned in-tree
    # source. Publications here use one complete profile in a fresh directory.
    pending = list(sorted(ids))
    inspected = set()
    while pending:
        pid = pending.pop()
        if pid in inspected:
            continue
        inspected.add(pid)
        if not re.fullmatch("[0-9a-f]{64}", pid):
            raise ValueError("unexpected premise identifier")
        prefix = "premises/footings/" + pid
        if not store.names(commit, prefix + ".json"):
            continue
        selected.add(prefix + ".json")
        selected.update(store.names(commit, prefix))
        record = json.loads(store.file(commit, prefix + ".json"))
        if isinstance(record.get("pinned"), dict):
            selected.add(record["pinned"]["path"])
        for entry in record.get("carried", []):
            if isinstance(entry, dict) and isinstance(entry.get("from"), str):
                pending.append(entry["from"])
        if isinstance(record.get("footed"), dict):
            pending.append(record["footed"]["premise"])
    terms = json.loads(store.file(commit, "kernel/profiles/TERMS.json"))["groups"]
    selected.update(item["term"] for item in terms if item["folder"].startswith("kernel/profiles/" + profile + "/"))
    pending = [p for p in selected if p.endswith(".lean")]
    seen = set(pending)
    while pending:
        for module in re.findall(rb"^import ((?:profiles|grammar)\.[A-Za-z0-9_.]+)$", store.file(commit, pending.pop()), re.M):
            name = module.decode().replace(".", "/") + ".lean"
            if name not in seen:
                seen.add(name)
                pending.append(name)
    selected.update(seen)
    for name in sorted(selected):
        content = store.file(commit, name)
        target = root / name
        target.parent.mkdir(exist_ok=True, parents=True)
        target.write_bytes(content)


def child_environment():
    return {
        "PATH": os.environ["PATH"], "LC_ALL": "C", "TZ": "UTC", "GIT_CONFIG_NOSYSTEM": "1",
        "GIT_CONFIG_GLOBAL": os.devnull, "GIT_NO_REPLACE_OBJECTS": "1", "GIT_ALLOW_PROTOCOL": "",
        "GIT_AUTHOR_NAME": IDENTITY, "GIT_AUTHOR_EMAIL": EMAIL,
        "GIT_COMMITTER_NAME": IDENTITY, "GIT_COMMITTER_EMAIL": EMAIL,
        "GIT_AUTHOR_DATE": "2001-01-01T00:00:00+0000",
        "GIT_COMMITTER_DATE": "2001-01-01T00:00:00+0000",
    }



def verify(condition, message):
    if not condition:
        raise ValueError(message)


def checkout_files(root, exclude=()):
    files = {}
    pending = [root]
    while pending:
        for path in sorted(pending.pop().iterdir()):
            name = path.relative_to(root).as_posix()
            verify(permitted_name(name, exclude) and not path.is_symlink(), "unexpected path in rehearsal projection")
            if path.is_dir():
                pending.append(path)
            elif path.is_file():
                files[name] = path.read_bytes()
    return files


def public_terms_report(store, commit, term_bytes):
    """Inspect the complete published fixture, including ancillary files and names."""
    terms = sorted({line.lower() for line in term_bytes.splitlines() if line})
    verify(terms, "empty private terms file")
    tree = store.git("rev-parse", commit + "^{tree}").decode().strip()
    rows = store.git("ls-tree", "-rz", tree).split(b"\0")
    objects = set()
    files = 0
    for row in rows:
        if not row:
            continue
        entry, name = row.split(b"\t", 1)
        mode, kind, oid = entry.split()
        verify(permitted_name(name.decode(), store.exclude) and mode in (b"100644", b"100755")
               and kind == b"blob", "unreadable entry in published tree")
        verify(not any(term in name.lower() for term in terms), "private term in a published path")
        files += 1
        objects.add(oid)
    for oid in sorted(objects):
        data = store.git("cat-file", "blob", oid).lower()
        verify(not any(term in data for term in terms), "private term in a published blob")
    return {"tree": tree, "files": files, "unique_blobs": len(objects), "hits": 0,
            "terms": len(terms), "terms_sha256": digest(term_bytes)}


def rehearse(source, revision, tmp, exclude=(), term_bytes=None):
    env = child_environment()
    env["TMPDIR"] = str(tmp)
    origin = Objects(source, env, exclude)
    source_commit = origin.git("rev-parse", "--verify", revision + "^{commit}").decode().strip()
    trusted = tmp / "trusted"
    for path in (*TOOLS, SLOT, SOURCE, "ci/boundary/BOUNDARY.json", "ci/boundary/HOUSE.json",
                 "ci/clean-history/ALLOWED-EMAIL-DOMAINS.txt"):
        dest = trusted / path
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_bytes(origin.file(source_commit, path))

    def invoke(path, *args, rc=0):
        return run([sys.executable, "-I", "-B", trusted / path, *map(str, args)], env=env, rc=rc)

    def observe(working, prefix, intended):
        invoke("tools/premise_blueprint.py", "--root", working)
        invoke("tools/premise_blueprint.py", "--root", working, "--check")
        out = tmp / (prefix + "-profile")
        sidecar = tmp / (prefix + "-sidecar.json")
        invoke("tools/profile_folder.py", "lay", "--repo", working, "--profile", PROFILE, "--served", "yes",
               "--out", out, "--entry-report", sidecar)
        blueprint = json.loads((working / PAGES[0]).read_bytes())
        page = [item for item in blueprint["entry_door"] if item["subject"] == SUBJECT]
        report = json.loads(sidecar.read_bytes())
        side = [item for item in report["entry_door"] if item["subject"] == SUBJECT]
        verify(len(page) == len(side) == 1, "expected one registered finite slot")
        item = side[0]
        verify(all(page[0][k] == v for k, v in item.items()) and item["status"] == intended,
               "Blueprint and profile disagree on the registered proof")
        verify(report["manifest_sha256"] == digest((out / "MANIFEST.json").read_bytes()), "unbound profile output")
        return {"status": intended, "gate_obligations": blueprint["gates"], "proof_sha256": item["proof_sha256"], "shards": item["shards"],
                "blueprint_sha256": digest((working / PAGES[0]).read_bytes()),
                "profile_manifest_sha256": report["manifest_sha256"], "sidecar_sha256": digest(sidecar.read_bytes())}

    native_workflows = origin.names(source_commit, ".github/workflows")
    templates = origin.names(source_commit, "ci/workflows-closed")
    cut_dir = tmp / "execution-data"
    projection(origin, source_commit, cut_dir, PROFILE, [])
    execution = observe(cut_dir, "execution", "open")
    base_files = checkout_files(cut_dir, exclude)
    bare = tmp / "store.git"
    bare.mkdir()
    store = Objects(bare, env, exclude)
    store.git("init", "--bare", "-q", "--template=", "--initial-branch=main")
    verify(not (bare / "objects/info/alternates").exists(), "expected an independent object store")
    marker = "release-comment.txt"
    release_note = "premises/blueprint/release-note.md"
    private_files = {**base_files, marker: b"Private release observation.\n",
                     "ci/boundary/HOUSE.json": origin.file(source_commit, "ci/boundary/HOUSE.json")}
    embedded = "ci/tools/open_entry_release.py"
    recovery = "ci/tools/open_entry_recovery.sh"
    for path in [*templates, embedded, recovery]:
        private_files[path] = origin.file(source_commit, path)
    source_private = store.commit(None, private_files, "Private source")
    writer = tmp / "writer.txt"
    writer.write_text(f"{IDENTITY} <{EMAIL}>\n", encoding="ascii")
    drop = tmp / "cut-list.txt"
    dropped = sorted([marker, embedded, recovery, "ci/boundary/HOUSE.json", "ci/workflows-closed/", *native_workflows])
    drop.write_text("".join(path + "\n" for path in dropped), encoding="utf-8")
    cut_args = ["--list", drop, "--list-sha256", digest(drop.read_bytes())]
    activated = json.loads(invoke("ci/tools/open_entry_activate.py", "--repo", bare, "--commit", source_private,
                                  *cut_args, "--timestamp", "999999995", "--name", IDENTITY, "--email", EMAIL))
    active = activated["private_release_commit"]
    release_data = tmp / "release-data"
    projection(store, active, release_data, PROFILE, [])
    before = observe(release_data, "release", "open")
    obligations = sorted(g["required_result"] for g in before["gate_obligations"].values())
    verify(set(obligations) <= set(activated["required_private_results"]), "unmapped public Blueprint obligation")
    prepared = store.commit(active, {p: (release_data / p).read_bytes() for p in PAGES}, "Refresh the release blueprint")
    message = tmp / "cut-message.txt"
    message.write_text("Public release\n", encoding="ascii")
    report = tmp / "public-cut.json"
    public = invoke("ci/tools/open_cut.py", "--repo", bare, "--commit", prepared, *cut_args, "--writer", writer,
                    "--date", "999999996", "--message", message, "--report", report).decode().strip()
    verify(not json.loads(report.read_bytes())["refused"] and not store.git("ls-tree", public, "--", marker),
           "private data crossed the initial cut")
    first_cut = tmp / "public-data"
    projection(store, public, first_cut, PROFILE, PAGES)
    invoke("tools/premise_blueprint.py", "--root", first_cut, "--check")
    private = store.commit(prepared, {release_note: b"Publication rehearsal.\n"}, "Advance the release note")
    public_ref = "refs/heads/main"
    store.git("update-ref", public_ref, public)

    def pin(ref):
        return store.git("rev-parse", ref).decode().strip()

    def prepare(model, label):
        directory = tmp / label
        directory.mkdir()
        result = json.loads(invoke("ci/tools/open_entry_decider.py", "prepare", "--root", directory,
                                   "--unit", UNIT, "--outputs", model))
        files = checkout_files(directory, exclude)
        verify(set(result["paths"]) == set(FILES) == set(files), "preparation changed the public file set")
        return files

    def decide(head, decision, reason):
        args = ["admit", "--repo", bare, "--base", public, "--head", head]
        status = int(decision == "REFUSED")
        one = invoke("ci/tools/open_entry_decider.py", *args, rc=status)
        verify(one == invoke("ci/tools/open_entry_decider.py", *args, rc=status), "decision changed on replay")
        doc = json.loads(one)
        verify(doc["decision"] == decision and doc["reason"] == reason, f"unexpected decision: {doc}")
        return {**doc, "report_sha256": digest(one)}

    stranger = dict(env)
    for role in ("AUTHOR", "COMMITTER"):
        stranger[f"GIT_{role}_NAME"] = "Example Contributor"
        stranger[f"GIT_{role}_EMAIL"] = "contributor@example.org"
    fork = Objects(bare, stranger, exclude)
    files = prepare("true,true,false,true", "accepted")
    candidate = fork.commit(public, files, "Supply the finite certificate and contrasting witnesses")
    first = decide(candidate, "ADMITTED", "admitted")
    hostile = fork.commit(public, prepare("true,true,true,true", "hostile"), "Propose unconditional access")
    refused = decide(hostile, "REFUSED", "finite_model_counterexample")
    verify(refused["path"].endswith("/RECORD.json") and pin(public_ref) == public, "refusal moved the public ref")

    transport = "ci/tools/open_entry_transport.py"
    def transport_args(action, head, ref, date):
        return [action, "--repo", bare, "--head", head, "--ref", ref, "--timestamp", str(date),
                "--gates", trusted]

    def native(command, public_tip, *args):
        report = tmp / (command + ".json")
        output = invoke("ci/tools/publish_carry.py", command, "--repo", bare, "--public-tip", public_tip,
                        "--writer", writer, "--report", report, *args).decode().strip()
        detail = json.loads(report.read_bytes())
        verify(detail["refused"] == [], "native publication refused")
        return output, detail

    fresh, _ = native("publish", public, "--private-commit", private, *cut_args, "--date", "999999998")
    prior_hold, _ = native("hold", public, "--private-commit", private, *cut_args, "--publish-commit", fresh)
    verify(prior_hold == "HOLD " + fresh + " " + public, "independent publication hold failed")
    store.git("update-ref", public_ref, fresh, public)
    landed = json.loads(invoke(transport, *transport_args("land", candidate, public_ref, 1000000000)))
    landing = landed["landing"]
    verify(pin(public_ref) == landing and pin(landing + "^") == fresh and landing != candidate,
           "local landing did not reconstruct the submitted bytes on the current tip")
    verify(landed["second_admission_ok"] is True and landed["landing_gates_ok"] is True, "landing lacks gates")
    verify(set(landed["paths"]) == set(files), "landing paths differ")
    verify(landed["branchpoint"] == public and landed["base"] == fresh
           and store.file(landing, release_note) == store.file(fresh, release_note),
           "the reconstructed landing lost the intervening publication")
    carried, carry_report = native("carry", landing, "--private-commit", private, "--date", "1000000001")
    verify(carry_report["carried"] == [{"id": SUBJECT, "tree": pin(landing + ":contributed/" + SUBJECT),
                                        "landing_commit": landing}], "private carry differs from landing")
    refreshed = tmp / "carried-data"
    projection(store, carried, refreshed, PROFILE, FILES)
    after = observe(refreshed, "carried", "discharged")
    generated = {path: (refreshed / path).read_bytes() for path in PAGES}
    changed = store.commit(carried, generated, "Refresh the finite contribution blueprint")
    publish_args = ["--private-commit", changed, "--list", drop, "--list-sha256", digest(drop.read_bytes())]
    published, pub_report = native("publish", landing, *publish_args, "--date", "1000000002")
    hold, hold_report = native("hold", landing, *publish_args, "--publish-commit", published)
    verify(hold == "HOLD " + published + " " + landing, "native hold bound to the wrong cut or parent")
    store.git("update-ref", public_ref, published, landing)
    verify(not store.git("ls-tree", published, "--", marker), "private release file crossed the cut")
    verify(set(store.git("diff", "--name-only", landing, published).decode().splitlines()) == set(PAGES),
           "new publication differs outside the regenerated Blueprint")
    for path, contents in files.items():
        verify(all(store.file(commit, path) == contents for commit in [candidate, landing, carried, changed, published]),
               "native carry or publication changed a submitted file")
    final = tmp / "published-data"
    projection(store, published, final, PROFILE, [*FILES, *PAGES])
    invoke("tools/premise_blueprint.py", "--root", final, "--check")
    verify(observe(final, "final", "discharged") == after, "published profile or Blueprint differs from carry")
    record = json.loads(files[f"contributed/{SUBJECT}/RECORD.json"])
    verify(after["proof_sha256"] == digest(record["certificate"].encode()), "displayed certificate differs")
    witness_data = json.loads(invoke("ci/tools/open_entry_views.py", "shards", "--root", final))
    rows = {}
    for leaf in witness_data:
        text = json.dumps(leaf, ensure_ascii=False, separators=(",", ":"), sort_keys=True) + "\n"
        rows[digest(text.encode())] = leaf["row"]
    verify({path.split("/")[-1][:-5] for path in after["shards"]} == set(rows), "witness hashes differ")
    spec, manifest, compat = final / "ci/spec", tmp / "portable/manifest.oppack", tmp / "compat"
    invoke("ci/tools/spec_shards.py", "--spec", spec, "--unit", UNIT, "--write-pack", manifest)
    invoke("ci/tools/spec_shards.py", "--spec", spec, "--group", "open_entry", "--pack", manifest, "--out", compat)
    standing = json.loads(store.file(published, "ci/spec/open_entry/ROWS.json"))
    verify(json.loads(manifest.read_bytes())["shards"] == sorted(rows), "portable pack omitted a witness")
    verify(json.loads((compat / "ROWS.json").read_bytes()) == standing + sorted(rows.values(), key=lambda r: r["id"]),
           "compatibility export differs from standing and admitted witnesses")

    undo_ref = "refs/heads/undo-rehearsal"
    store.git("update-ref", undo_ref, landing)
    undo_report = json.loads(invoke(transport, *transport_args("rollback", landing, undo_ref, 1000000003)))
    undo = pin(undo_ref)
    verify(pin(undo + "^") == landing and pin(undo + "^{tree}") == pin(fresh + "^{tree}"),
           "append-only rollback failed to remove exactly the admitted additions")
    verify(pin(public_ref) == published, "rollback rehearsal moved a different ref")

    hygiene = {} if term_bytes is None else {"public_tree_hygiene": public_terms_report(store, published, term_bytes)}
    return {**hygiene, "schema": "openpremise.entry-publication-rehearsal/v2", "source": source_commit,
            "scope": "Local standalone public-cut fixture, one complete profile, exact enrolled rule and protected tools",
            "hosted_run_observed": False, "alternate_object_stores": 0,
            "execution_profile": execution, "activated_cut": activated, "release_blueprint_obligations": obligations,
            "row_1": {"admission": first, "constructed_landing": landed, "fork": public, "fresh_public_tip": fresh,
                      "stranger": "Example Contributor <contributor@example.org>"},
            "row_2": {**refused, "base": public, "head": hostile, "unchanged_ref": public},
            "row_3": {"private_root": private, "native_carry": carry_report, "native_publish": pub_report,
                      "native_hold": hold_report, "published": published, "public_tip": pin(public_ref),
                      "refreshed": changed, "hold": hold, "private_path_filtered": True,
                      "admitted_bytes": {path: digest(data) for path, data in sorted(files.items())},
                      "before": before, "after": after, "published_row_count": len(standing) + len(rows),
                      "oppack_sha256": digest(manifest.read_bytes())},
            "append_only_rollback": undo_report}


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--repo", type=Path, default=Path(__file__).resolve().parents[3])
    ap.add_argument("--base", default="HEAD")
    ap.add_argument("--scratch-parent", type=Path)
    ap.add_argument("--workspace", type=Path, help="keep a new directory of rehearsal inputs and reports")
    ap.add_argument("--exclude-pattern", action="append", default=[], metavar="GLOB",
                    help="exclude a name or relative path from projection inputs (repeatable)")
    ap.add_argument("--private-terms-file", type=Path, help="scan the published tree for one literal per line")
    args = ap.parse_args()
    terms = args.private_terms_file.read_bytes() if args.private_terms_file is not None else None
    if args.workspace:
        root = args.workspace.resolve()
        root.mkdir()
        report = rehearse(args.repo.resolve(), args.base, root, args.exclude_pattern, terms)
    else:
        with tempfile.TemporaryDirectory(prefix="entry-publication-", dir=args.scratch_parent) as tmp:
            report = rehearse(args.repo.resolve(), args.base, Path(tmp).resolve(), args.exclude_pattern, terms)
    print(json.dumps(report, indent=2, sort_keys=True))


if __name__ == "__main__":
    main()
