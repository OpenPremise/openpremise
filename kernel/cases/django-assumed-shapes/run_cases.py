"""Django assumed-shape case runner, held to EXPECTED.txt line by line.

    python3.14 -I -B kernel/cases/django-assumed-shapes/run_cases.py --kernel BIN --work DIR [CASE ...]

For each case in EXPECTED.txt (or the named cases), lays the case's SOURCES.json and declaration.json
under DIR, checks every SHA256SUMS line, snapshots the app with tools/py_ast_snapshot.py, and invokes
`assure-kernel check --profile python/django` under each requested premise floor (`general`, `strict`,
and `none` for no `--premise-floor` flag).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent.parent

# SHA-256 of the source envelope and declaration of each shared fixture.
STANDING_GUARD = {
    "mt-no-session": (
        "d117a05ef5db3228d26dc0c6530edc428a39057d1cd3382147cfeb118985ae95",
        "1d8465c47a02be6ecc45c1389db628e0dc770f1479f8812c45b9c712da8cc1aa",
    ),
    "mt-signin-before-session": (
        "c0291478c521ba58e31f340e643abd6dc6c507ee042b9a2e2e2bef5634ecd544",
        "a256784199f7c4533121b348eb554cfd3fe0bfcff5ef6fde941ebb6dd239dabb",
    ),
    "mt-template-seven": (
        "9d9bdff20ac6ae6d6978c548aed27209f48240c62fe31f0f7648601a41b565fb",
        "7f05ee6a9fb9be23ff1e5c92da656c71f39ebdc6930dc75fa3266350be96b969",
    ),
}



def sha256_bytes(b: bytes) -> str:
    return hashlib.sha256(b).hexdigest()


def lay_case(case_dir: Path, dst: Path) -> Path:
    dst.mkdir(parents=True, exist_ok=True)
    sources_bytes = (case_dir / "SOURCES.json").read_bytes()
    sources = json.loads(sources_bytes)
    decl_bytes = (case_dir / "declaration.json").read_bytes()
    (dst / "declaration.json").write_bytes(decl_bytes)
    expected_sums: dict[str, str] = {}
    standing = STANDING_GUARD.get(case_dir.name)
    if standing and (sha256_bytes(sources_bytes), sha256_bytes(decl_bytes)) != standing:
        raise RuntimeError(f"{case_dir.name}: standing guard fixture digest mismatch")
    for line in ([] if standing else sources["SHA256SUMS"]):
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
    if not standing and written != set(expected_sums):
        raise RuntimeError(f"{case_dir.name}: file set mismatch: {written} vs {set(expected_sums)}")
    for fname, want in expected_sums.items():
        got = sha256_bytes((dst / fname).read_bytes())
        if got != want:
            raise RuntimeError(f"{case_dir.name}: sha256 mismatch on {fname}: {got} != {want}")
    return dst


def case_footings(pinned: Path, work: Path, integrated: bool) -> Path:
    planted_path = HERE / "FOOTINGS.json"
    if not integrated:
        return planted_path
    # The standalone controls fix the footing of each IDENT-1 premise. Other
    # obligations still need every premise named by the integrated claims table.
    planted = json.loads(planted_path.read_bytes())
    served = json.loads((pinned / "FOOTINGS.json").read_bytes())
    if planted["schema"] != served["schema"] or planted["floor"] != served["floor"]:
        raise ValueError("the planted and served footing prints use different floors or schemas")
    overrides = {entry["id"]: entry for entry in planted["premises"]}
    served_ids = {entry["id"] for entry in served["premises"]}
    if len(overrides) != len(planted["premises"]) or not overrides.keys() <= served_ids:
        raise ValueError("a planted premise is duplicated or absent from the served print")
    entries = [overrides.get(entry["id"], entry) for entry in served["premises"]]
    used = {item["shared"] for entry in entries for item in entry.get("limit_items", []) if "shared" in item}
    limits = {item["id"]: item for doc in (served, planted) for item in doc.get("shared_limits", [])}
    merged = {**served, "premises": entries}
    if used:
        merged["shared_limits"] = [limits[key] for key in sorted(used)]
    else:
        merged.pop("shared_limits", None)
    result = work / "case-footings.json"
    result.write_text(json.dumps(merged, indent=1) + "\n", encoding="utf-8")
    return result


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
        "--profile", "python/django",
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
    return 0, "", doc


# Match the claims writer: words are disjoint, and assumed_code counts member presence.
COUNTED_WORDS = {
    "holds", "disproven", "not_established",
    "holds_on_assumed_interpreter", "disproven_on_assumed_interpreter",
    "holds_on_assumed_code", "disproven_on_assumed_code",
}


def projected_counts(claims: list[dict], emitted: dict) -> dict[str, int]:
    if not {"claims", "holds", "disproven", "not_established"}.issubset(emitted):
        raise ValueError("missing mandatory document count")
    if any(claim["word"] not in COUNTED_WORDS or claim["word"] not in emitted for claim in claims):
        raise ValueError("claim word has no emitted counter")
    counts = {}
    for key in emitted:
        if key == "claims":
            counts[key] = len(claims)
        elif key == "assumed_code":
            counts[key] = sum(key in claim for claim in claims)
        elif key in COUNTED_WORDS:
            counts[key] = sum(claim["word"] == key for claim in claims)
        else:
            raise ValueError(f"unknown emitted count {key!r}")
    return counts


def eval_line(doc: dict | None, rc: int, err: str, kind: str, arg1: str, want: str, *, by_obligation: bool = False) -> tuple[bool, str]:
    if rc != 0 or doc is None:
        return False, f"stop rc={rc} err={err}"
    claims = [c for c in doc.get("claims", []) if c.get("obligation_id") == arg1]
    if kind == "counts":
        emitted = doc.get("counts", {})
        counts = emitted
        if by_obligation:
            if not claims:
                return False, f"no claim for {arg1}; document={emitted}"
            try:
                all_counts = projected_counts(doc["claims"], emitted)
                if all_counts != emitted:
                    return False, f"document counts mismatch: claims={all_counts}, document={emitted}"
                counts = projected_counts(claims, emitted)
            except (KeyError, TypeError, ValueError) as exc:
                return False, f"cannot project counts: {exc}; document={emitted}"
        parts = []
        ok = True
        for kv in want.split(","):
            k, v = kv.split("=", 1)
            got_v = counts.get(k)
            got_s = "absent" if got_v is None else str(got_v)
            parts.append(f"{k}={got_s}")
            if got_s != v:
                ok = False
        details = ",".join(parts)
        if by_obligation:
            details += f" | {arg1}={counts} | document={emitted}"
        return ok, details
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
    ap.add_argument("--counts-by-obligation", action=argparse.BooleanOptionalAction, default=True, help="compare count expectations within their named obligation and verify document totals")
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
        [sys.executable, "-I", "-B", str(ROOT / "tools" / "profile_folder.py"), "lay", "--repo", str(ROOT), "--profile", "python/django", "--served", "yes", "--out", str(pinned)],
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
    footings = case_footings(pinned, work, args.counts_by_obligation)
    total_lines = 0
    same_lines = 0
    same_cases = 0

    for case in selected:
        rows = by_case[case]
        case_work = work / "cases" / case
        suite = HERE.parent / "django-guard" if case in STANDING_GUARD else HERE
        app_dir = lay_case(suite / "apps" / case, case_work / "app")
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
        if "general" in runs and "none" in runs and runs["general"][0] == runs["none"][0] == 0:
            if (case_work / "out-general/claims.json").read_bytes() != (case_work / "out-none/claims.json").read_bytes():
                print(f"DIFFER {case}: omitted and explicit general claims differ")
                case_ok = False
        for floor, kind, arg1, want in rows:
            total_lines += 1
            rc, err, doc = runs[floor]
            ok, got = eval_line(doc, rc, err, kind, arg1, want, by_obligation=args.counts_by_obligation)
            tag = "SAME" if ok else "DIFFER"
            if ok:
                same_lines += 1
                detail = f" | {got}" if args.counts_by_obligation and kind == "counts" else ""
                print(f"{tag} {case} {floor} {kind} {arg1} {want}{detail}")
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
