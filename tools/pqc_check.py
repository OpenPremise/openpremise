#!/usr/bin/env python3
"""Read a declared cryptographic policy from the source files you select."""
import argparse
import json
import os
from pathlib import Path
import struct
import subprocess
import sys
import tempfile


REPO = Path(__file__).resolve().parents[1]
PROFILES_DIR = REPO / "kernel" / "cases" / "pqc-regression" / "profiles"
PROFILE = {
    "pyjwt": "pqc-pyjwt", "pycrypto": "pqc-pycrypto",
    **dict.fromkeys(("kms-python", "kms-cfn", "kms-terraform"), "pqc-awskms"),
    **dict.fromkeys(("openssl", "nginx", "caddy", "python"), "pqc/tls"),
    "pg": "pqc/pg", "mysql": "pqc/mysql",
    **dict.fromkeys(("node-tls", "node-https", "node-crypto"), "pqc/nodetls"),
    **dict.fromkeys(("go", "go-tls", "go-keygen"), "pqc/go"),
    **dict.fromkeys(("java", "java-code", "java-jvm", "java-spring-bundle",
                    "java-properties", "java-yaml", "java-yml"), "pqc/java"),
    **dict.fromkeys(("k8s", "k8s-yaml", "k8s-json", "k8s-envoy",
                    "k8s-ingress-nginx-configmap"), "pqc/k8s"),
    **dict.fromkeys(("aws-edge-tf", "aws-edge-cfn", "aws-edge-cfn-json",
                    "aws-edge-cfn-yaml"), "pqc/aws-edge"),
}
OBLIGATION = {
    "pqc-pyjwt": "PQC-JWT-1", "pqc-pycrypto": "PQC-PYCRYPTO-1", "pqc-awskms": "PQC-KMS-1",
    "pqc/tls": "PQC-TLS-1", "pqc/pg": "PQC-PG-TLS-1", "pqc/mysql": "PQC-MYSQL-TLS-1",
    "pqc/nodetls": "PQC-NODE-TLS-1", "pqc/go": "PQC-GO-TLS-1", "pqc/java": "PQC-JAVA-TLS-1",
    "pqc/k8s": "PQC-K8S-TLS-1", "pqc/aws-edge": "PQC-AWS-EDGE-1",
}
FRAMED = {"pqc/tls", "pqc/pg", "pqc/mysql", "pqc/nodetls"}
PYTHON_ROOTS = {"pyjwt", "pycrypto", "kms-python"}
WORDS = {"holds": "HOLDS", "disproven": "DISPROVEN", "not_established": "NOT ESTABLISHED"}
EXIT_CODE = {"holds": 0, "disproven": 1, "not_established": 3}


def frame_sources(files):
    """Encode role names and source bytes in the native reader's order."""
    fields = bytearray()
    for role, content in sorted(files.items()):
        for raw in (role.encode("utf-8"), content):
            fields.extend(struct.pack(">I", len(raw)))
            fields.extend(raw)
    return bytes(fields)


def check_source(kind, raw, bin_dir, pinned, out_dir):
    """Return the single claim written by the kernel."""
    if any(out_dir.iterdir()):
        raise ValueError("kernel output directory must be empty")
    out = out_dir / "claims.json"
    cmd = [bin_dir / "assure-kernel", "pqc-check", "--kind", kind, "--pinned", pinned, "--out", out]
    if kind in PYTHON_ROOTS:
        cmd.extend(["--python", sys.executable, "--snapshot", REPO / "tools" / "pqc_ast_snapshot.py"])
    payload = frame_sources(raw) if isinstance(raw, dict) else raw
    subprocess.run(cmd, input=payload, stdout=subprocess.PIPE, check=True, timeout=30)
    claim, = json.loads(out.read_bytes())["claims"]
    if claim["obligation_id"] != OBLIGATION[PROFILE[kind]] or claim["word"] not in WORDS:
        raise ValueError("unexpected kernel claim")
    return claim


def read_source(kind, filenames):
    named = PROFILE[kind] in FRAMED
    if not named and len(filenames) != 1:
        raise ValueError(f"{kind} takes one complete source file")
    if named:
        limit = 1048576
    elif PROFILE[kind].startswith("pqc/"):
        limit = 131072
    else:
        limit = 524288
    files = {}
    total = 0
    for name in filenames:
        if named and "=" in name:
            role, name = name.split("=", 1)
        else:
            role = Path(name).name
        if not role or role in files:
            raise ValueError("expected distinct nonempty role names")
        with Path(name).open("rb") as stream:
            raw = stream.read(limit + 1)
        total += len(raw) + (len(role.encode()) + 8 if named else 0)
        if total > limit:
            raise ValueError("submitted source exceeds native input limit")
        files[role] = raw
    return files if named else next(iter(files.values()))


def render_claim(claim):
    word = claim["word"]
    line = f"{claim['obligation_id']}  {WORDS[word]}"
    items = claim["unproved"] + claim.get("limits", [])
    if word == "holds" and (claim["basis"] != "proof" or items or claim["premise_ids"]):
        line += f" (under named premises, basis: {claim['basis']})"
    lines = [line]
    for item in items:
        lines.extend(["  " + item["what"], "    " + item["work"]])
    if word == "not_established":
        work = claim["work"]
        lines.extend("  " + item for item in (work if isinstance(work, list) else [work]))
    return "\n".join(lines)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("kind", choices=sorted(PROFILE))
    parser.add_argument("files", nargs="+", metavar="FILE", help="path or ROLE=PATH for named-file readers")
    target = Path(os.environ.get("CARGO_TARGET_DIR", REPO / "target"))
    parser.add_argument("--bin-dir", type=Path, default=target / "debug", help="directory containing assure-kernel")
    parser.add_argument("--profiles-dir", type=Path, default=PROFILES_DIR, help="directory of laid policy profiles")
    parser.add_argument("--json", action="store_true", help="print the complete kernel claim as a JSON object")
    args = parser.parse_args()
    try:
        raw = read_source(args.kind, args.files)
        with tempfile.TemporaryDirectory(prefix="pqc-check-") as tmp:
            claim = check_source(args.kind, raw, args.bin_dir.resolve(),
                                 args.profiles_dir.resolve() / PROFILE[args.kind], Path(tmp))
        print(json.dumps(claim, ensure_ascii=False) if args.json else render_claim(claim))
        return EXIT_CODE[claim["word"]]
    except (OSError, ValueError, TypeError, KeyError, subprocess.SubprocessError) as error:
        parser.exit(2, f"pqc-check: {error}\n")


if __name__ == "__main__":
    sys.exit(main())
