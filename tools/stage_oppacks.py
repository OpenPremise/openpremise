"""Prepare a disposable production checkout for the native proof, spec and release readers."""
import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile


def destination(root, relative):
    node = root
    for part in relative.parts:
        node = node / part
        if node.is_symlink():
            raise ValueError(f"linked destination contains a symlink: {relative}")
    if node.exists() and not node.is_file():
        raise ValueError(f"linked destination is not a regular file: {relative}")
    return node


def stage(repo, generated, scope, *, check_only=False):
    """Install verified products in a job-private checkout; leave unrelated source files alone."""
    files = []
    for source in sorted(generated.rglob("*")):
        if source.is_symlink():
            raise ValueError(f"link output contains a symlink: {source.name}")
        if source.is_dir():
            continue
        rel = source.relative_to(generated)
        if str(rel) == "OPPACK-LINK.json":
            continue
        spec = rel.parts[:3] == ("ci", "spec", "shards")
        lean = rel.suffix == ".lean" and (rel.parts[0] == "profiles" or
                                          rel.parts[:2] == ("claims", "OppackSources"))
        # the list of the words file each pack-profile group's term is printed over, and the profiles' committed words
        # files it carries (tools/profile_rules_lean.py, OWNED WORDS): read by the printer, compiled by nobody
        owned = str(rel) == "profiles/RULE-TERMS-WORDS.json" or (
            rel.parts[:2] == ("profiles", "RULE-TERMS-WORDS") and rel.name == "WORDS.json")
        if scope == "spec" and not spec or scope == "lean" and not lean:
            continue
        if not (spec or lean or owned or rel.parts[:2] == ("kernel", "profiles") or
                str(rel) == "kernel/src/trunk/BUILT-MAKERS.json"):
            raise ValueError(f"unexpected link output: {rel}")
        files.append((source, destination(repo, rel)))
    if check_only:
        return len(files)
    for source, target in files:
        target.parent.mkdir(parents=True, exist_ok=True)
        if target.is_file() and target.read_bytes() == source.read_bytes():
            continue
        with tempfile.NamedTemporaryFile(dir=target.parent, delete=False) as f:
            temporary = Path(f.name)
        try:
            shutil.copyfile(source, temporary)
            temporary.chmod(0o644)
            os.replace(temporary, target)
        finally:
            temporary.unlink(missing_ok=True)
    return len(files)


def base_rows(repo, revision, spec):
    """Restore the base's owned case rows for the existing add-only spec comparison."""
    if not re.fullmatch(r"[0-9a-f]{40}", revision):
        raise ValueError("base must be a full Git commit ID")
    def git(*args):
        return subprocess.check_output(["git", "-C", str(repo), *args])
    owners = {}
    listing = git("ls-tree", "-r", "-z", revision, "--", "packs")
    for line in filter(None, listing.split(b"\0")):
        info, name = line.split(b"\t", 1)
        matched = re.fullmatch(rb"packs/([a-z][a-z0-9-]*)/([a-z][a-z0-9-]*)\.oppack/(OPPACK\.json|cases/(?:positive|negative)\.json)", name)
        if matched is None:
            continue
        mode, kind, digest = info.split()
        if mode != b"100644" or kind != b"blob":
            raise ValueError("invalid base pack file mode")
        stack, pack, leaf = (x.decode("ascii") for x in matched.groups())
        owners.setdefault((stack, pack), {})[leaf] = digest.decode("ascii")
    for (stack, pack), items in sorted(owners.items()):
        if set(items) != {"OPPACK.json", "cases/positive.json", "cases/negative.json"}:
            raise ValueError(f"incomplete base pack: {stack}/{pack}")
        rows = [json.loads(git("cat-file", "blob", items["cases/" + side + ".json"]))
                for side in ("positive", "negative")]
        relative = Path("shards", stack, pack)
        for filename in ("ROWS.json", "REPLACED.json"):
            destination(spec, relative / filename)
        shard = spec / relative
        if shard.exists():
            raise ValueError(f"base shard already exists: {stack}/{pack}")
        shard.mkdir(parents=True)
        (shard / "ROWS.json").write_text(json.dumps(rows, indent=1) + "\n", encoding="utf-8")
        (shard / "REPLACED.json").write_bytes(b"[]\n")



def git(repo, *args):
    return subprocess.check_output(["git", "-C", str(repo), *args], text=True).strip()


def contribution_base(repo, base):
    """Return the parent for an ordinary single-pack comparison, if packs changed."""
    diff = subprocess.run(["git", "-C", str(repo), "diff", "--quiet", base, "HEAD", "--", "packs"])
    if diff.returncode == 1:
        if not (repo / "packs").exists():
            raise ValueError("a contribution removed the entire pack collection")
        return ["--base", base]
    if diff.returncode:
        raise ValueError("cannot identify changed packs")
    return []


def main_push_contributions(repo, base, compiler):
    """Use the held compiler to judge every adjacent commit of a linear main push."""
    head = git(repo, "rev-parse", "HEAD")
    if head == base:
        return contribution_base(repo, base)
    ancestry = git(repo, "rev-list", "--reverse", "--parents", f"{base}..{head}")
    parent = base
    commits = []
    for line in ancestry.splitlines():
        commit, *parents = line.split()
        if parents != [parent]:
            raise ValueError("main push contributions must form a linear fast-forward")
        commits.append(commit)
        parent = commit
    if parent != head:
        raise ValueError("main push contribution history is incomplete")
    if len(commits) == 1:
        return contribution_base(repo, base)

    parent = base
    with tempfile.TemporaryDirectory(prefix="oppack-contributions-") as temp:
        checkout = Path(temp).resolve() / "tree"
        git(repo, "-c", "core.hooksPath=/dev/null", "worktree", "add", "--quiet", "--detach",
            str(checkout), base)
        try:
            for commit in commits:
                git(checkout, "-c", "core.hooksPath=/dev/null", "checkout", "--quiet", "--detach", commit)
                compare = contribution_base(checkout, parent)
                if compare:
                    print(f"oppack contribution: {parent}..{commit}", flush=True)
                    subprocess.run(compiler + ["check", "--repo", str(checkout), "--no-lay"] + compare,
                                   check=True)
                parent = commit
        finally:
            git(repo, "worktree", "remove", "--force", str(checkout))
    return []


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo", required=True, type=Path, help="disposable checkout to receive linked files")
    parser.add_argument("--scope", choices=("spec", "lean", "all"), default="all")
    parser.add_argument("--base", help="full base commit ID for historical pack rows")
    parser.add_argument("--base-spec", type=Path, help="writable copy of the trusted base spec for the add-only gate")
    parser.add_argument("--contribution", help="base commit for checking the single-pack contribution boundary")
    parser.add_argument("--check", action="store_true", help="validate products and destinations without installing files")
    args = parser.parse_args()
    repo = args.repo.resolve(strict=True)
    if bool(args.base) != bool(args.base_spec):
        parser.error("--base and --base-spec are used together")
    if args.check and args.base_spec:
        parser.error("--base-spec writes a baseline; use --check on the source checkout alone")
    if args.base:
        base_rows(repo, args.base, args.base_spec.resolve(strict=True))
    compiler = [sys.executable, "-I", "-B", str(Path(__file__).with_name("oppack.py"))]
    packs = repo / "packs"
    if packs.is_symlink():
        raise ValueError("pack root is a symlink")
    validate = compiler + ["check", "--repo", str(repo), "--no-lay"]
    if args.contribution:
        if not re.fullmatch(r"[0-9a-f]{40}", args.contribution):
            raise ValueError("contribution base must be a full Git commit ID")
        if os.environ.get("GITHUB_EVENT_NAME") == "push" and os.environ.get("GITHUB_REF") == "refs/heads/main":
            validate.extend(main_push_contributions(repo, args.contribution, compiler))
        else:
            validate.extend(contribution_base(repo, args.contribution))
    if not packs.exists():
        return
    subprocess.run(validate, check=True)
    with tempfile.TemporaryDirectory(prefix="oppack-link-") as temp:
        generated = Path(temp).resolve() / "overlay"
        link = compiler + ["link", "--repo", str(repo), "--out", str(generated)]
        subprocess.run(link, check=True)
        subprocess.run(link + ["--check"], check=True)
        count = stage(repo, generated, args.scope, check_only=args.check)
        action = "verified" if args.check else "staged"
        print(f"{action} {count} linked files ({args.scope})")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        sys.exit(f"stage_oppacks: {error}")
