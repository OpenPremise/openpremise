"""Compare the six complete dispatched-source members in two local Next.js npm releases."""
import argparse
import base64
from hashlib import sha256
import json
from pathlib import Path
import tarfile

MEMBERS = (
    "package/dist/lib/find-pages-dir.js",
    "package/dist/server/route-modules/app-route/helpers/auto-implement-methods.js",
    "package/dist/server/route-modules/app-route/module.js",
    "package/dist/server/web/http.js",
    "package/dist/shared/lib/router/utils/app-paths.js",
    "package/dist/shared/lib/router/utils/middleware-route-matcher.js",
)


def fingerprint(path):
    wanted = {*MEMBERS, "package/package.json"}
    members = {}
    with tarfile.open(path, "r:*") as archive:
        for entry in archive:
            if entry.name not in wanted:
                continue
            if entry.name in members or not entry.isfile() or not 0 < entry.size <= 8_000_000:
                raise ValueError(f"ambiguous, oversized or unsupported member {entry.name}")
            stream = archive.extractfile(entry)
            if stream is None:
                raise ValueError(entry.name)
            with stream:
                members[entry.name] = stream.read()
    if set(members) != wanted:
        raise ValueError(f"release lacks {sorted(wanted.difference(members))}")
    package = json.loads(members.pop("package/package.json"))
    if package.get("name") != "next" or not isinstance(package.get("version"), str):
        raise ValueError("expected a Next.js package manifest")
    with path.open("rb") as handle:
        import hashlib
        archive_hash = hashlib.file_digest(handle, "sha256").hexdigest()
    with path.open("rb") as handle:
        sri = "sha512-" + base64.b64encode(hashlib.file_digest(handle, "sha512").digest()).decode("ascii")
    return {"version": package["version"], "archive_sha256": archive_hash, "npm_integrity": sri,
            "members": {key: sha256(members[key]).hexdigest() for key in MEMBERS}}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("reference", type=Path)
    parser.add_argument("candidate", type=Path)
    args = parser.parse_args()
    a, b = (fingerprint(p) for p in (args.reference, args.candidate))
    equal = a["members"] == b["members"]
    print(json.dumps({"reference": a, "candidate": b, "all_six_identical": equal}, indent=2))
    return 0 if equal else 1


if __name__ == "__main__":
    raise SystemExit(main())
