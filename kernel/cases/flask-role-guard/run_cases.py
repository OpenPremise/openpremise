"""Check the Flask AUTH-2 manifest against a served pin and a supplied kernel."""
import argparse
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory


HERE = Path(__file__).resolve().parent
REPO = HERE.parents[2]


def load(path):
    return json.loads(path.read_text(encoding="utf-8"))


def exactly_one(rows, label):
    if len(rows) != 1:
        raise ValueError(f"expected one {label}, found {len(rows)}")
    return rows[0]


def grade(row, floor, claims, answer):
    floor = floor or "general"
    expected = {**row, **row.get(floor, {})}
    claim = exactly_one([c for c in claims["claims"] if c.get("obligation_id") == "AUTH-2"], "AUTH-2 claim")
    facts = answer if isinstance(answer, list) else answer["facts"]
    decision = exactly_one([f for f in facts if f.get("kind") == "flaska.obligation"
                            and f["values"].get("obligation") == "AUTH-2"], "AUTH-2 answer")
    if floor and claims.get("premise_floor") != floor:
        return f"requested {floor} floor, got {claims.get('premise_floor')}"
    word = claim.get("word")
    if word != expected["expected_claim_word"]:
        return f"expected {expected['expected_claim_word']}, got {word}"
    if expected.get("expected_reason") and claim.get("reason") != expected["expected_reason"]:
        return f"expected {expected['expected_reason']}, got {claim.get('reason')}"
    detail = expected.get("expected_detail")
    raw = decision["values"].get("word") if decision.get("status") == "known" else None
    if detail is not None and raw != detail:
        return f"expected raw answer {detail}, got {raw}"
    if detail == "no_case" and claim.get("reason") != "no_case":
        return f"expected no_case reason, got {claim.get('reason')}"
    if word == "holds_on_assumed_code":
        items = claim.get("assumed_code") or []
        if not any(item.get("places") and item.get("closer", "").startswith("On Enterprise:") for item in items):
            return "premised result lacks a source place or Enterprise closer"
    return None


def check(row, args, work):
    case = HERE / "apps" / row["id"]
    src = work / "src"
    src.mkdir()
    for name, lines in load(case / "SOURCES.json").items():
        rel = Path(name)
        if rel.is_absolute() or ".." in rel.parts:
            raise ValueError(f"invalid fixture path {name}")
        dest = src / rel
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_text("".join(lines), encoding="utf-8")
    snapshot = work / "snapshot.json"
    out = work / "out"
    out.mkdir()
    commands = [
        [sys.executable, "-I", "-B", REPO / "tools" / "py_ast_snapshot.py", "--input", src, "--out", snapshot],
        [args.kernel, "check", "--profile", "python/flask", "--pinned", args.pinned, "--snapshot", snapshot,
         "--declaration", case / "declaration.json", "--out", out / "claims.json"],
    ]
    if args.premise_floor:
        commands[1].extend(("--premise-floor", args.premise_floor))
    for command in commands:
        completed = subprocess.run(command, capture_output=True, text=True, timeout=180, cwd=work,
                                   stdin=subprocess.DEVNULL, env={"PATH": "/usr/bin:/bin", "TMPDIR": str(work)})
        if completed.returncode:
            raise RuntimeError(f"{Path(command[0]).name} returned {completed.returncode}: {completed.stderr[-400:]}")
    order = [(fact["kind"], fact["id"]) for fact in load(out / "facts.json")]
    if any(left >= right for left, right in zip(order, order[1:])):
        return "Flask facts must be strictly ordered by kind and fact ID"
    return grade(row, args.premise_floor, load(out / "claims.json"), load(out / "answer.json"))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--kernel", type=Path, required=True)
    parser.add_argument("--pinned", type=Path, required=True)
    parser.add_argument("--work", type=Path, required=True)
    parser.add_argument("--premise-floor", choices=("general", "strict"))
    parser.add_argument("cases", nargs="*")
    args = parser.parse_args()
    args.kernel = args.kernel.resolve()
    args.pinned = args.pinned.resolve()
    args.work.mkdir(parents=True, exist_ok=True)
    manifest = load(HERE / "MANIFEST.json")
    rows = manifest["cases"]
    ids = {row["id"] for row in rows}
    if len(ids) != len(rows) or set(args.cases) - ids:
        parser.error("duplicate or unknown case ID")
    selected = [row for row in rows if not args.cases or row["id"] in args.cases]
    errors = differences = 0
    for row in selected:
        with TemporaryDirectory(dir=args.work.resolve(), prefix="flask-role-guard-") as tmp:
            try:
                mismatch = check(row, args, Path(tmp))
            except (OSError, ValueError, KeyError, TypeError, RuntimeError, subprocess.TimeoutExpired) as exc:
                errors += 1
                print(f"ERROR {row['id']} {exc}")
                continue
        differences += int(mismatch is not None)
        print(f"{'DIFFERS' if mismatch else 'EQUAL'} {row['id']}" + (f" {mismatch}" if mismatch else ""))
    print(f"{len(selected) - differences - errors} equal, {differences} differ, {errors} errors")
    return 2 if errors else int(bool(differences))


if __name__ == "__main__":
    sys.exit(main())
