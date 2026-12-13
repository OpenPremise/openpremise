#!/usr/bin/env python3
"""Experimental PQC declaration reader. Results are research observations only."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile


def evaluate(pq, extract, kind, raw, bins):
    profile = pq.PROFILE[kind]
    pinned = pq.PROFILES_DIR / profile
    payload = pq.frame_sources(raw) if isinstance(raw, dict) else raw
    digest = hashlib.sha256(payload).hexdigest()
    with tempfile.TemporaryDirectory() as tmp:
        original = pq.check_source(kind, raw, bins, pinned, Path(tmp))
        fact, = json.loads((Path(tmp) / "facts.json").read_bytes())
    flags = ("prohibited", "complete", "nonempty")
    values = fact["values"]
    native = values["state"] if "state" in values else tuple(values[k] for k in flags)
    new = extract(kind, raw, native)
    claim = original
    if new is not None:
        if isinstance(native, str):
            if new not in {"strict", "disallowed", "transition", "symmetric", "unknown"}:
                raise ValueError("invalid state")
            values["state"] = new
        else:
            if not isinstance(new, tuple) or len(new) != 3 or not all(type(v) is bool for v in new):
                raise ValueError("invalid summary")
            values.update(zip(flags, new, strict=True))
        # The release checks externally supplied facts in this mode. Its collector
        # metadata does not certify the research parser or bind it to the file.
        with tempfile.TemporaryDirectory() as tmp:
            src = Path(tmp) / "input.json"
            src.write_text(json.dumps([fact], separators=(",", ":")))
            output = Path(tmp) / "claims.json"
            subprocess.run([bins / "assure-kernel", "check", "--profile", profile,
                            "--pinned", pinned, "--facts-file", src, "--out", output],
                           check=True, timeout=30, stdout=subprocess.PIPE)
            claim, = json.loads(output.read_bytes())["claims"]
            if claim["obligation_id"] != pq.OBLIGATION[profile]:
                raise ValueError("unexpected policy")
    return dict(kind=kind, source_sha256=digest, obligation=pq.OBLIGATION[profile],
                mode="native" if new is None else "structured", evidence=values,
                native=pq.WORDS[original["word"]], verdict=pq.WORDS[claim["word"]],
                premises=claim["premise_ids"], unproved=claim["unproved"],
                limits=claim.get("limits", []), work=claim.get("work"))


def main():
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    import pqc_syntax
    import pqc_check as pq
    extra = {"rustls", "openssh", "fips"}
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("kind", choices=sorted(set(pq.PROFILE) | extra))
    parser.add_argument("files", nargs="+", metavar="FILE", help="path or ROLE=PATH for framed readers")
    parser.add_argument("--lib", type=Path, action="append", default=[], help="trusted parser dependency directory")
    target = Path(os.environ.get("CARGO_TARGET_DIR", pq.REPO / "target"))
    parser.add_argument("--bin-dir", type=Path, default=target / "debug")
    args = parser.parse_args()
    try:
        if args.lib:
            pqc_syntax.executable(args.lib)
        if args.kind in extra:
            from pqc_structured_inventory import inventory
            if len(args.files) != 1:
                raise ValueError("inventory takes one file")
            path = Path(args.files[0])
            with path.open("rb") as f:
                data = f.read(1048577)
            if len(data) > 1048576:
                raise ValueError("inventory input too large")
            result = inventory(args.kind, data, path.suffix)
        else:
            from pqc_structured import extract
            raw = pq.read_source(args.kind, args.files)
            result = evaluate(pq, extract, args.kind, raw, args.bin_dir.resolve())
        result["research_only"] = True
        print(json.dumps(result, sort_keys=True))
        return {"HOLDS": 0, "DISPROVEN": 1, "NOT ESTABLISHED": 3}[result["verdict"]]
    except (ImportError, OSError, KeyError, TypeError, ValueError, subprocess.SubprocessError) as exc:
        parser.exit(2, f"pqc-structured: {exc}\n")


if __name__ == "__main__":
    sys.exit(main())

