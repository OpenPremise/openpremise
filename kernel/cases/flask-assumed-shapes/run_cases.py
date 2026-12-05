"""Flask assumed-shape case runner, held to EXPECTED.txt line by line.

    python3.14 -I -B kernel/cases/flask-assumed-shapes/run_cases.py --kernel BIN --work DIR [CASE ...]

For each case in EXPECTED.txt (or the named cases), lays the case's SOURCES.json and declaration.json
under DIR, checks every SHA256SUMS line, snapshots the app with tools/py_ast_snapshot.py, and invokes
`assure-kernel check --profile python/flask` under each requested premise floor (`general`, `strict`,
and `none` for no `--premise-floor` flag).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent.parent


def sha256_bytes(b: bytes) -> str:
    return hashlib.sha256(b).hexdigest()


def lay_case(case_dir: Path, dst: Path) -> Path:
    dst.mkdir(parents=True, exist_ok=True)
    sources = json.loads((case_dir / "SOURCES.json").read_text(encoding="utf-8"))
    decl_bytes = (case_dir / "declaration.json").read_bytes()
    (dst / "declaration.json").write_bytes(decl_bytes)
    expected_sums: dict[str, str] = {}
    for line in sources["SHA256SUMS"]:
        if not line:
            continue
        digest, fname = line.split("  ", 1)
        expected_sums[fname] = digest
    written: set[str] = {"declaration.json"}
    for key, lines in sources.items():
        if key == "SHA256SUMS":
            continue
        out_path = dst / key
        out_path.parent.mkdir(parents=True, exist_ok=True)
        out_path.write_bytes("\n".join(lines).encode("utf-8"))
        written.add(key)
    if written != set(expected_sums):
        raise RuntimeError(f"{case_dir.name}: file set mismatch: {written} vs {set(expected_sums)}")
    for fname, want in expected_sums.items():
        got = sha256_bytes((dst / fname).read_bytes())
        if got != want:
            raise RuntimeError(f"{case_dir.name}: sha256 mismatch on {fname}: {got} != {want}")
    return dst


def run_check(
    kernel: Path,
    pinned: Path,
    snap: Path,
    decl: Path,
    footings: Path,
    out_dir: Path,
    floor: str,
) -> tuple[int, str, dict | None]:
    out_dir.mkdir(parents=True, exist_ok=True)
    out_claims = out_dir / "claims.json"
    cmd = [
        str(kernel),
        "check",
        "--profile", "python/flask",
        "--pinned", str(pinned),
        "--snapshot", str(snap),
        "--declaration", str(decl),
        "--footings", str(footings),
        "--out", str(out_claims),
    ]
    if floor != "none":
        cmd.extend(["--premise-floor", floor])
    proc = subprocess.run(cmd, env={}, capture_output=True, text=True)
    if proc.returncode != 0:
        first_err = proc.stderr.splitlines()[0] if proc.stderr.splitlines() else ""
        return proc.returncode, first_err, None
    doc = json.loads(out_claims.read_text(encoding="utf-8"))
    # The check entry writes its raw maker output beside the claim document.
    # Read the actual records independently of the claim's assumption projection.
    facts = json.loads((out_dir / "facts.json").read_text(encoding="utf-8"))
    doc["_case_raw_shapes"] = sorted({
        f["values"]["shape"] for f in facts if f["kind"] == "flask.assumed_shape"
    })
    return 0, "", doc


def eval_line(doc: dict | None, rc: int, err: str, kind: str, arg1: str, want: str) -> tuple[bool, str]:
    if rc != 0 or doc is None:
        return False, f"stop rc={rc} err={err}"
    claims = [c for c in doc.get("claims", []) if c.get("obligation_id") == arg1]
    if kind == "raw_shapes":
        got = ",".join(doc["_case_raw_shapes"]) or "none"
        return got == want, got
    if kind == "counts":
        counts = doc.get("counts", {})
        parts = []
        ok = True
        for kv in want.split(","):
            k, v = kv.split("=", 1)
            def contribution(row):
                return "assumed_code" in row if k == "assumed_code" else row.get("word") == k
            total = sum(contribution(row) for row in doc["claims"])
            if counts.get(k) != total:
                return False, f"document counts.{k} differs from its {total} contributing claims"
            got_s = str(sum(contribution(row) for row in claims))
            parts.append(f"{k}={got_s}")
            if got_s != v:
                ok = False
        return ok, ",".join(parts)
    if not claims:
        return False, "absent"
    c = claims[0]
    if kind == "word":
        got = str(c.get("word"))
        return got == want, got
    if kind == "reason":
        got = c.get("reason")
        got_s = "none" if got is None else str(got)
        if want == "not_assumed_code":
            return got_s != "assumed_code_not_read", got_s
        return got_s == want, got_s
    if kind == "classes":
        ac = c.get("assumed_code")
        if not ac:
            got = "none"
        else:
            got = ",".join(f"{it['class']}:{it['kind']}" for it in ac)
        return got == want, got
    if kind == "places":
        ac = c.get("assumed_code") or []
        parts = []
        for it in ac:
            pts = ",".join(f"{p['path']}:{p['line']}" for p in it.get("places", []))
            parts.append(f"{it['class']}={pts}")
        got = ";".join(parts) if parts else "none"
        return got == want, got
    if kind == "work_closer":
        w = c.get("work")
        if isinstance(w, list):
            got = " || ".join(str(x) for x in w)
        else:
            got = str(w)
        return got == want, got
    if kind == "bearing":
        ac = c.get("assumed_code") or []
        if not ac:
            return False, "none"
        bearings = sorted({f"{it.get('bearing')}:{it.get('grade')}" for it in ac})
        got = ",".join(bearings)
        return got == f"{want}:assumed", got
    raise ValueError(f"unknown line kind: {kind}")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--kernel", required=True)
    ap.add_argument("--work", required=True)
    ap.add_argument("cases", nargs="*")
    args = ap.parse_args()

    kernel = Path(args.kernel).resolve()
    work = Path(args.work).resolve()
    if work.exists():
        print(f"error: work directory already exists: {work}", file=sys.stderr)
        return 2
    work.mkdir(parents=True)

    pinned = work / "pinned"
    subprocess.run(
        [sys.executable, "-I", "-B", str(ROOT / "tools" / "profile_folder.py"), "lay", "--repo", str(ROOT), "--profile", "python/flask", "--served", "yes", "--out", str(pinned)],
        check=True,
    )

    expected_lines = (HERE / "EXPECTED.txt").read_text(encoding="utf-8").splitlines()
    by_case: dict[str, list[tuple[str, str, str, str]]] = {}
    order: list[str] = []
    for raw in expected_lines:
        line = raw.strip()
        if not line or line.startswith("#"):
            continue
        case, floor, kind, arg1, want = line.split(" ", 4)
        if case not in by_case:
            by_case[case] = []
            order.append(case)
        by_case[case].append((floor, kind, arg1, want))

    selected = args.cases if args.cases else order
    footings = HERE / "FOOTINGS.json"
    total_lines = 0
    same_lines = 0
    same_cases = 0

    for case in selected:
        rows = by_case[case]
        case_work = work / "cases" / case
        app_dir = lay_case(HERE / "apps" / case, case_work / "app")
        snap = case_work / "snapshot.json"
        subprocess.run(
            [sys.executable, "-I", "-B", str(ROOT / "tools" / "py_ast_snapshot.py"), "--input", str(app_dir), "--out", str(snap)],
            check=True,
        )
        floors_needed = []
        for floor, _, _, _ in rows:
            if floor not in floors_needed:
                floors_needed.append(floor)
        runs: dict[str, tuple[int, str, dict | None]] = {}
        for floor in floors_needed:
            runs[floor] = run_check(
                kernel, pinned, snap, app_dir / "declaration.json", footings, case_work / f"out-{floor}", floor
            )
        case_ok = True
        for floor, kind, arg1, want in rows:
            total_lines += 1
            rc, err, doc = runs[floor]
            ok, got = eval_line(doc, rc, err, kind, arg1, want)
            tag = "SAME" if ok else "DIFFER"
            if ok:
                same_lines += 1
                print(f"{tag} {case} {floor} {kind} {arg1} {want}")
            else:
                case_ok = False
                print(f"{tag} {case} {floor} {kind} {arg1} {want} | got: {got}")
        if case_ok:
            same_cases += 1
        print(f"CASE {case} {'SAME' if case_ok else 'DIFFER'}")

    print(f"summary: {same_lines}/{total_lines} lines same, {same_cases}/{len(selected)} cases same")
    return 0 if same_lines == total_lines else 1


if __name__ == "__main__":
    raise SystemExit(main())
