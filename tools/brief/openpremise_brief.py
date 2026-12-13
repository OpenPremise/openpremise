#!/usr/bin/env python3
"""Generate a private offline Executive Proof Brief and self-contained .opbundle.json."""
import argparse
import os
from pathlib import Path
import re
import sys
import tempfile

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(Path(__file__).resolve().parent))
from verify_opbundle import (MAX_BUNDLE, canonical, checksum, require,
                             recompute, sha, valid_label)
from render_brief import render


def generate(target, out, name, revision, unified=False):
    valid_label(name, revision)
    require(not out.resolve().is_relative_to(target.resolve()),
            "choose an output directory outside the target")
    kit = "unified.opkit" if unified else "brief.opkit"
    result = recompute((HERE / kit).read_bytes(), dict(name=name, revision=revision),
                       target, generate=True, unified=unified)
    raw = canonical(result)
    require(len(raw) <= MAX_BUNDLE, "bundle exceeds the 256 MiB verifier limit")
    digest = sha(raw)
    report = {k: v for k, v in result.items() if k not in {"kit_b64", "sources", "inventory"}}
    report.update(schema="openpremise.brief/v2" if unified else "openpremise.brief/v1", bundle_sha256=digest,
                  files=len(result["inventory"]), selected=len(result["sources"]))
    bundle_name = name + ".opbundle.json"
    files = {bundle_name: raw, bundle_name + ".sha256": checksum(bundle_name, digest),
             name + ".html": render(result, digest).encode("utf-8"), name + ".json": canonical(report)}
    out.mkdir(mode=0o700, parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=out) as stage:
        for filename, data in files.items():
            (Path(stage) / filename).write_bytes(data)
        for filename in files:
            os.replace(Path(stage) / filename, out / filename)
    return dict(bundle=bundle_name, sha256=digest, counts=result["counts"],
                files=report["files"], selected=report["selected"])


def main():
    parser = argparse.ArgumentParser(description=__doc__, epilog=(
        "Bundles contain all selected source bytes and the file inventory. Keep them private. "
        "Only complete supported single-file inputs can produce a judgment."))
    parser.add_argument("target", type=Path)
    parser.add_argument("--out", type=Path, required=True, help="output directory outside the target")
    parser.add_argument("--name", help="report basename (default: target directory name)")
    parser.add_argument("--revision", default="", help="optional caller-supplied Git commit label")
    parser.add_argument("--unified", action="store_true",
                        help="use the versioned enterprise and structured PQC research readers")
    args = parser.parse_args()
    os.umask(0o077)
    try:
        default = re.sub("[^a-zA-Z0-9_.-]+", "-", args.target.resolve().name).lstrip(".-")
        summary = generate(args.target, args.out, args.name or default[:120] or "brief", args.revision, args.unified)
    except Exception as exc:
        parser.exit(1, f"Brief refused. {exc}\n")
    sys.stdout.buffer.write(canonical(summary))


if __name__ == "__main__":
    main()
