"""List a profile's fact makers, create a seven-file obligation draft, or check a finished pack.

A new draft deliberately fails the contribution checks until its author supplies the rule and
two meaningful witnesses. Run with --check after editing. --list needs only --profile.
With --barred-words, apply an open-cut wording file (one 'word TERM' or 'text TERM' per line).
"""
import argparse
import fcntl
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile


TOOLS = Path(__file__).resolve().parent
SLUG = re.compile(r"[a-z][a-z0-9]*(?:-[a-z0-9]+)*")
WORD = re.compile(r"[A-Za-z0-9][A-Za-z0-9_.-]{0,63}")
LIMIT = 4 * 1024 * 1024
GRADE = r"(?:checked|verified|proven)"
SUBJECT = r"(?:runs?|profiles?)"
QUALIFIERS = r"(?:a|an|the|this|these|that|those|our|your|its|each|every|all|last|latest|current|new|production)"
PASSIVE = r"(?:is|are|was|were|be|been|being|has|have|had|now|fully|already|successfully|independently|marked|labeled|labelled|as|also)"
PUBLIC_RAIL = re.compile(
    rf"\b(?:open|secure)[\s-]+tiers?\b"
    rf"|\b{GRADE}\s+(?:{QUALIFIERS}\s+)*(?:[\w-]+\s+)?{SUBJECT}\b"
    rf"|\b{SUBJECT}\s+(?:{PASSIVE}\s+)+{GRADE}\b"
    rf"|\b{SUBJECT}\s*[:=–—-]\s*{GRADE}\b"
    rf"|\b{SUBJECT}\s+{GRADE}(?=\s*(?:[.!?;,:]|$))",
    re.IGNORECASE,
)


def safe(path):
    path = path.absolute()
    if ".." in path.parts or ".git" in path.parts:
        raise ValueError("restricted or ambiguous path")
    if any(p.is_symlink() for p in (*reversed(path.parents), path)):
        raise ValueError(f"symbolic link in {path}")
    return path


def raw(path, limit=LIMIT):
    if not safe(path).is_file():
        raise ValueError(f"expected a regular file at {path}")
    with path.open("rb") as stream:
        data = stream.read(limit + 1)
    if len(data) > limit:
        raise ValueError(f"file exceeds the read limit at {path}")
    return data


def document(path):
    return json.loads(raw(path))


def encoded(value):
    return (json.dumps(value, indent=1, allow_nan=False) + "\n").encode("ascii")


def tool(script, *args, data=None):
    return subprocess.run([sys.executable, "-I", "-B", script, *args], input=data,
                          stdout=subprocess.PIPE, check=True).stdout


def makers(repo, profile):
    table = document(repo / "kernel/src/trunk/BUILT-MAKERS.json")["lines"]
    registry = {row["kind"]: row for row in table}
    name = profile.relative_to(repo / "kernel/profiles").as_posix()
    shipped = repo / "kernel/cases" / (name + "-entry") / "BUILT-MAKERS.json"
    if name in ("http-observed", "pg-observed", "mysql-declared") and safe(shipped).is_file():
        for row in document(shipped)["lines"]:
            registry.setdefault(row["kind"], row)
    items = {}
    for entry in document(profile / "PROFILE.json")["files"]:
        if entry["part"] != "maker_kinds":
            continue
        group = entry["group"]
        if not SLUG.fullmatch(group) or entry["file"] != "KINDS.maker.json":
            raise ValueError("invalid maker group in the native profile")
        content = raw(profile / group / entry["file"])
        if hashlib.sha256(content).hexdigest() != entry["sha256"]:
            raise ValueError(f"maker declarations differ from the native profile for {group}")
        for kind in json.loads(content)["kinds"]:
            binding = registry.get(kind["id"], {})
            if kind["writer"] == "fact_maker" and binding.get("state") == "built":
                items[kind["id"]] = binding["maker"]
    return dict(sorted(items.items()))


def starter_inputs(repo, profile):
    if profile == "mysql-declared":
        # Preserve the shipped filter binding to these exact submission bytes in both draft rows.
        case = repo / "kernel/cases/check-mysql-declared/not-established"
        sent = raw(case / "submission.json")
        flags = raw(case / "FLAGS.txt").decode().splitlines()
        pairs = iter(flags)
        options = [name for name, _ in zip(pairs, pairs, strict=True)]
        if options != ["--filter-word", "--filter-sha256", "--filter-revision", "--filter-submission-sha256"
                          ] or flags[-1] != "@sha256:submission.json":
            raise ValueError("unknown native submission filter fixture shape")
        flags[-1] = hashlib.sha256(sent).hexdigest()
        return ["--submission", "{{tree}}/submission.json", *flags], {"submission.json": sent.decode()}
    inputs = (("--snapshot", "SNAPSHOT.json"), ("--declaration", "DECLARATION.json"))
    if profile == "http-observed":
        inputs = (("--facts-file", "HTTP-FACTS.json"), ("--sidecar", "COLLECTION-SIDECAR.json"), ("--intake", "INTAKE.json"))
    args = [value for flag, file in inputs for value in (flag, "{{tree}}/" + file)]
    return args, {file: "{}\n" for _, file in inputs}


def draft(repo, profile, name, slug, obligation, dest):
    stack = name.replace("/", "-")
    head = document(profile / "HEAD.json")
    header = document(profile / "CLAIMS-TABLE.json")
    existing = header.pop("lines")
    if any(row["obligation_id"] == obligation for row in existing) or safe(profile / slug).exists():
        raise ValueError("the native profile already owns this obligation or group")
    stem = "".join(s.capitalize() for s in (stack + "-" + slug).split("-"))
    # The pack's own words: the profile's served words, readings and order, and no answer kind's stamp but the ones
    # the pack adds for its own answer kinds. Its term prints this file (tools/profile_rules_lean.py, OWNED WORDS), so
    # a sibling's stamps copied here would be carried in the pack's term for good.
    words = encoded(dict(document(profile / "WORDS.json"), answer_kinds=[]))
    manifest = dict(schema="assure-core.oppack/v1", stack=stack, pack_id=slug, profile=name, group=slug,
                    obligation=obligation, head=head, inputs=[], premises=[], term=f"profiles/{stem}Rules.lean",
                    proof_module=f"profiles.{stem}Rules")
    sentence = "Supply the rule, its evidence and its footing."
    line = dict(obligation_id=obligation, answer_rule="fold." + slug, answer_kind="ans.obligation", premise_ids=[],
                disproven_premise_ids=[], disproven_rests_on_nothing="The draft supplies no contrary evidence.",
                release=None, theorem=None,
                unproved=[dict(what="The obligation is open.", work=sentence)], work=sentence)
    def kind_doc(label, prefix):
        return dict(schema="assure-core.vocab.kind-file/v1", name=slug.replace("-", "_") + "_" + label,
                    prefix=prefix, lean=stem + label.capitalize(), max_id_length=96, kinds=[])
    kinds = dict(makers=kind_doc("makers", "src"), answers=kind_doc("answers", "ans"), built_makers=[])
    files = {"OPPACK.json": encoded(manifest), "KINDS.json": encoded(kinds), "WORDS.json": words,
             "CLAIMS.json": encoded(dict(profile=header, line=line, rules=[]))}
    arguments, overlay = starter_inputs(repo, name)
    hashes = [f"tree 100644 {hashlib.sha256(v.encode()).hexdigest()} {key}" for key, v in overlay.items()]
    fixture_hash = hashlib.sha256(("\n".join(sorted(hashes)) + "\n").encode()).hexdigest()
    for side, grade in (("positive", "holds"), ("negative", "disproven")):
        rid = f"oppack/{stack}/{slug}/{side}"
        row = dict(id=rid, plant=rid, tool="kernel_oppack", formal="none yet", fixture_sha256=fixture_hash,
                   fixture=dict(kind="git-tree", overlay=overlay),
                   args=["check", "--profile", name, "--pinned", "{{laid}}/" + name, "--out", "{{state}}/claims.json",
                         *arguments],
                   expect=dict(exit=0, state_count=1, claim_words={obligation: grade}))
        files[f"cases/{side}.json"] = encoded(row)
    # A draft carries the real printer output for its empty rule set.
    with tempfile.TemporaryDirectory(dir=repo, prefix=".oppack-new-") as tmp:
        group = Path(tmp) / "kernel/profiles" / name / slug
        group.mkdir(parents=True)
        for filename, data in (("RULES.json", encoded([])), ("KINDS.maker.json", encoded(kinds["makers"])),
                               ("KINDS.answers.json", encoded(kinds["answers"]))):
            (group / filename).write_bytes(data)
        (group.parent / "WORDS.json").write_bytes(words)
        files["Proof.lean"] = tool(TOOLS / "profile_rules_lean.py", group)
        ready = Path(tmp) / "pack"
        (ready / "cases").mkdir(parents=True)
        for filename, data in files.items():
            (ready / filename).write_bytes(data)
        dest.parent.mkdir(parents=True, exist_ok=True)
        lock = os.open(dest.parent, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW)
        try:
            fcntl.flock(lock, fcntl.LOCK_EX)
            if safe(dest).exists():
                raise ValueError(f"pack exists: {dest}")
            ready.rename(dest)
        finally:
            os.close(lock)


def wording(pack, policy):
    rules = []
    if policy is not None:
        for n, line in enumerate(raw(policy).decode().splitlines(), 1):
            if not line.strip() or line.startswith("#"):
                continue
            match = re.fullmatch(r"(text|word) ((?! )[^\x00-\x1f\x7f]+(?<! ))", line)
            if not match:
                raise ValueError(f"invalid barred-word rule at line {n}")
            pattern = re.escape(match[2].encode().lower())
            if match[1] == "word":
                pattern = rb"(?<![a-z0-9_])" + pattern + rb"(?![a-z0-9_])"
            rules.append(re.compile(pattern))
        if not rules:
            raise ValueError("wording file contains no rules")
    checked = 0
    for name in ("CLAIMS.json", "KINDS.json", "WORDS.json"):
        records = json.loads(tool(TOOLS.parent / "ci/tools/public_wording.py", "pack", name, data=raw(pack / name)))
        for item in records:
            if PUBLIC_RAIL.search(item["text"]) or any(rule.search(item["text"].encode().lower()) for rule in rules):
                raise ValueError(f"barred wording at {name}{item['place']}")
        checked += len(records)
    if policy is None:
        print(f"served wording: {checked} strings passed the public wording rules; no external policy supplied")
    else:
        print(f"served wording: {checked} strings; public wording rules plus {len(rules)} additional rules passed")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo", type=Path, default=Path.cwd())
    parser.add_argument("--profile", required=True)
    parser.add_argument("--slug")
    parser.add_argument("--id", dest="obligation")
    parser.add_argument("--barred-words", type=Path)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--list", action="store_true", help="list native built maker bindings as JSON")
    mode.add_argument("--check", action="store_true", help="preflight a completed pack without writing to it")
    a = parser.parse_args()
    repo = safe(a.repo)
    if not all(SLUG.fullmatch(part) and len(part) <= 64 for part in a.profile.split("/")):
        parser.error("invalid profile name")
    profile = safe(repo / "kernel/profiles" / a.profile)
    inventory = makers(repo, profile)
    if a.list:
        print(json.dumps(inventory, indent=1))
        return 0
    if not a.slug or not SLUG.fullmatch(a.slug) or not a.obligation or not WORD.fullmatch(a.obligation):
        parser.error("supply a valid --slug and --id")
    stack = a.profile.replace("/", "-")
    if stack == "legacy" or len(f"oppack--{stack}--{a.slug}--positive") > 64:
        parser.error("invalid stack or pack name too long for its witness IDs")
    dest = safe(repo / "packs" / stack / (a.slug + ".oppack"))
    if not a.check:
        if dest.exists():
            raise ValueError(f"pack exists: {dest}")
        draft(repo, profile, a.profile, a.slug, a.obligation, dest)
        print(f"Created {dest.relative_to(repo)}. Built inputs: {', '.join(inventory)}", flush=True)
        print("Author the rule and both observations, regenerate Proof.lean, then rerun with --check.", flush=True)
    manifest = document(dest / "OPPACK.json")
    if (manifest["profile"], manifest["pack_id"], manifest["obligation"]) != (a.profile, a.slug, a.obligation):
        raise ValueError("pack manifest differs from the requested profile, slug or obligation")
    if a.profile == "mysql-declared":
        flags = document(TOOLS.parent / "ci/spec/TOOLS.json")["tools"]["kernel_oppack"]["kernel_flags"]
        if "--submission" not in flags or "--filter-submission-sha256" not in flags:
            print("The installed pack witness view lacks the MySQL submission and filter arguments.", file=sys.stderr)
    wording(dest, a.barred_words)
    print(tool(TOOLS / "stage_oppacks.py", "--repo", repo, "--check").decode(), end="")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (OSError, ValueError, KeyError, TypeError, subprocess.CalledProcessError) as exc:
        sys.exit(f"oppack_new: {exc}")
