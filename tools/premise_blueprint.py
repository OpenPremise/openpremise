"""Generate the contributor blueprint from the checkout's public manifests."""
import os
import argparse
from collections import defaultdict
from hashlib import sha256
import json
from pathlib import Path
import re
import sys
import tempfile

# Isolated file entry points resolve sibling modules through the installed directory.
if __name__ == "__main__" and sys.flags.isolated:
    os.execv(sys.executable, [sys.executable, "-I", "-S", "-B", str(Path(__file__).resolve().parent),
                             "premise_blueprint", *sys.argv[1:]])
import open_entry_catalog
from public_inputs import permitted_name


LEDGER = "premises/PREMISES.json"
HEX = re.compile(r"[0-9a-f]{64}")
GATES = {
    "sealed-rules": (".github/workflows/build.yml",
                     "The base's build rules inspect the head's Rust inputs and reject forbidden build forms. "
                     "This constrains the program whose answers the kernel rows examine."),
    "spec-lean-rows": (".github/workflows/spec.yml",
                       "The base runner replays the deferred Lean rows with the pinned toolchain. "
                       "The lean/claims/exact row expects statement_mismatch for a theorem of True whose "
                       "elaborated statement differs from the expected digest (ci/spec/lean/ROWS.json)."),
    "spec-kernel-rows": (".github/workflows/spec.yml",
                         "The workflow assigns deferred kernel rows to the separate pre-landing runner. Its execution receipt establishes whether the candidate passed. "
                         "The interp-premises-item-general and interp-premises-item-strict cases preserve the floor-specific answers "
                         "(ci/spec/kernel_claims/ROWS.json)."),
}


def local(root, rel, exclude=()):
    path = Path(rel)
    if not permitted_name(str(rel), exclude):
        raise ValueError(f"outside blueprint inputs: {rel}")
    current = root
    for part in path.parts:
        current = current / part
        if current.is_symlink():
            raise ValueError(f"linked blueprint path: {rel}")
    return current


def unique(items):
    obj = {}
    for key, value in items:
        if key in obj:
            raise ValueError(f"duplicate key: {key}")
        obj[key] = value
    return obj


def parse(raw):
    return json.loads(raw, object_pairs_hook=unique)


def read(root, rel, exclude=()):
    return parse(local(root, rel, exclude).read_bytes())


def profile_dirs(root, folder=Path("kernel/profiles"), exclude=()):
    children = sorted(local(root, folder, exclude).iterdir())
    if any(child.name == "HEAD.json" and permitted_name(str(folder / child.name), exclude) for child in children):
        yield folder
    else:
        for child in children:
            rel = folder / child.name
            if permitted_name(str(rel), exclude) and local(root, rel, exclude).is_dir():
                yield from profile_dirs(root, rel, exclude)


def excerpt(statement):
    # The numbered releases share a long C0 scope. Show a substantive clause.
    text = re.split(r"\bC1\.\s+", statement, maxsplit=1)[-1].strip()
    conclusion = re.search(r"\bCONCLUSION[.:]\s+", statement)
    if conclusion:
        text = statement[conclusion.end():].strip()
    if len(text) <= 550:
        return text
    sentence = re.search(r"[.!?](?:\s|$)", text[:551])
    if sentence and sentence.end() >= 40:
        return text[:sentence.end()].rstrip()
    return text[:550].rsplit(" ", 1)[0] + "…"


# One original review limit quotes a Python callable whose spelling is reserved
# in this delivery. Link its exact wording in the source footing beside the synopsis.
LIMIT_DISPLAYS = {
    "0da38e28c36ba8fbcfa53b546cbe00a405485d7bcabbd6eda0f537b25dfc01eb":
        "The reader did not inspect the three interpreter-library callables named in the "
        "parenthesis of clause 2. Their behavior remains open.",
}


def review_limit(item):
    raw = item["what"].encode()
    digest = sha256(raw).hexdigest()
    if digest in LIMIT_DISPLAYS:
        return {"what": LIMIT_DISPLAYS[digest], "work": item["work"],
                "what_sha256": digest}
    return {"what": item["what"], "work": item["work"]}


def ledger_and_targets(root, exclude):
    raw = local(root, LEDGER, exclude).read_bytes()
    ledger = {}
    for row in parse(raw)["premises"]:
        key = row["id"]
        if not HEX.fullmatch(key) or key in ledger:
            raise ValueError(f"invalid or duplicate ledger id: {key}")
        ledger[key] = row

    # Link to the precise JSON row when the ledger uses its usual pretty print.
    locations = {}
    for n, line in enumerate(raw.decode().splitlines(), 1):
        match = re.fullmatch(r'\s*"id"\s*:\s*"([a-f0-9]{64})"\s*,?\s*', line)
        if match:
            locations[match[1]] = n

    targets = {}
    for path in sorted(local(root, "premises/footings", exclude).iterdir()):
        if not path.name.endswith(".json") or not permitted_name(path.relative_to(root).as_posix(), exclude):
            continue
        if not HEX.fullmatch(path.stem) or path.stem not in ledger:
            raise ValueError(f"footing without a ledger row: {path.name}")
        rel = path.relative_to(root).as_posix()
        data = local(root, rel, exclude).read_bytes()
        record = parse(data)
        key = record["premise"]
        if key != path.stem:
            raise ValueError(f"footing id differs: {rel}")
        row = ledger[key]
        if record.get("grade") != "genesis" or row["status"] == "proved":
            continue
        if not record["not_established"] or not (record.get("releases") or record.get("sources") or record.get("pinned")):
            raise ValueError(f"genesis footing lacks its scope or discharge work: {rel}")
        target = {
            "id": key, "alias": row["alias"], "scope": row["scope"], "ledger_status": row["status"],
            "statement_excerpt": excerpt(row["statement"]), "statement_line": locations.get(key),
            "statement_sha256": sha256(row["statement"].encode()).hexdigest(), "artefact": row["artefact"],
            "footing": rel, "footing_sha256": sha256(data).hexdigest(), "kind": record["kind"],
            "grade": record["grade"], "releases": record.get("releases", []), "sources": record.get("sources", []),
            "under": record.get("under", []),
            "evidence": {name: record[name] for name in ("read", "case", "result") if name in record},
            "not_established": [review_limit(item) for item in record["not_established"]],
            "used_by": [],
        }
        if "pinned" in record:
            target["pinned"] = record["pinned"]
        targets[key] = target
    return ledger, targets


def linked_terms(root, exclude=()):
    if not permitted_name("packs", exclude):
        return {}
    packs = local(root, "packs", exclude)
    if not packs.is_dir() or not Path(__file__).resolve().with_name("oppack.py").is_file():
        return {}
    import oppack
    with tempfile.TemporaryDirectory(prefix="blueprint-oppack-") as td:
        products = oppack.collect(root, Path(td))
    return {k: v for k, v in products.items() if k.startswith("profiles/") and k.endswith(".lean")}


def profile_record(root, folder, ledger, targets, pinned_terms, terms, exclude, linked=None):
    profile = folder.relative_to("kernel/profiles").as_posix()
    manifest = read(root, folder / "PROFILE.json", exclude)
    table_bytes = local(root, folder / "CLAIMS-TABLE.json", exclude).read_bytes()
    table = parse(table_bytes)
    claim_pins = [entry["sha256"] for entry in manifest["parts"]
                  if entry["part"] == "claims_table" and entry["file"] == "CLAIMS-TABLE.json"]
    if (manifest["profile"] != profile or table["profile_id"] != profile or
            claim_pins != [sha256(table_bytes).hexdigest()]):
        raise ValueError(f"{profile}: claims table differs from profile manifest")
    groups = {}
    for entry in manifest["files"]:
        if entry["part"] == "rules":
            group = entry["group"]
            term = terms[(folder / group).as_posix()]
            raw_term = linked.get(term) if linked else None
            source_hash = sha256(raw_term if raw_term is not None else local(root, term, exclude).read_bytes()).hexdigest()
            pin = pinned_terms.get(term)
            groups[group] = {"rules_sha256": entry["sha256"], "term": term,
                             "term_sha256": source_hash, "recorded_model_pin": pin,
                             "model_pin": pin if pin == source_hash else None}

    rules = defaultdict(list)
    genesis_rules = set()
    tool_ids = table.get("reading_tool_premise_ids", [])
    def check_ids(ids):
        unknown = set(ids) - ledger.keys()
        if unknown:
            raise ValueError(f"{profile}: unresolved premise {min(unknown)}")
        return sorted(set(ids) & targets.keys())

    for key in check_ids(tool_ids):
        targets[key]["used_by"].append(f"{profile} · eligible reading tool")
    for condition in table["under"]:
        for key in check_ids(condition["premises"] or []):
            targets[key]["used_by"].append(f"{profile} · under {condition['subject']}")
    for n, line in enumerate(table["lines"], 1):
        rule = line["answer_rule"]
        by_word = {"holds": check_ids(line["premise_ids"] or []),
                   "disproven": check_ids(line["disproven_premise_ids"] or [])}
        if rule is None:
            continue
        for word, keys in by_word.items():
            for key in keys:
                targets[key]["used_by"].append(f"{profile} · {line['obligation_id']} · {rule} · {word}")
        if any(by_word.values()):
            genesis_rules.add(rule)
        rules[rule].append({
            "line": n, "obligation": line["obligation_id"], "release": line["release"], "theorem": line["theorem"],
            "theorem_eligible": bool(line["theorem"]) and not line["unproved"],
            "genesis_by_word": by_word,
        })
    return {
        "profile": profile, "table": (folder / "CLAIMS-TABLE.json").as_posix(), "groups": groups,
        "rules": dict(sorted(rules.items())), "answer_rules": len(rules), "genesis_rules": sorted(genesis_rules),
        "theorem_rules": sorted(rule for rule, variants in rules.items() if all(v["theorem_eligible"] for v in variants)),
        "unimplemented_lines": sum(line["answer_rule"] is None for line in table["lines"]),
        "stated": table["stated"],
        "conditional_words": {w: v for w, v in table["word_readings"].items()
                              if "_on_assumed_" in w or "_on_stated_" in w},
    }


def release_obligation(root, name, original, native_present, exclude):
    path = ".github/workflows/contributed-private-results.yml"
    workflow = local(root, path, exclude)
    if not workflow.is_file():
        if native_present:
            return None
        raise ValueError(f"missing gate {name} in {original}")
    text = workflow.read_text()
    declarations = re.findall(r"(?m)^          REQUIRED_RESULTS: \|\n((?:            [^\s]+\n)+)", text)
    expected = f"release/{Path(original).stem}/{name}"
    if len(declarations) == 1 and expected not in declarations[0].split() and native_present:
        return None
    if len(declarations) != 1 or declarations[0].split().count(expected) != 1:
        raise ValueError(f"missing release result {expected} in {path}")
    return {"workflow": path, "required_result": expected, "execution_observed": False,
            "checks": f"The prepared release workflow requires `{expected}` for the public commit. "
                      "This inventory records the requirement. A matching private job receipt supplies the result."}


def blueprint(root, exclude=()):
    ledger, targets = ledger_and_targets(root, exclude)
    terms = {g["folder"]: g["term"] for g in read(root, "kernel/profiles/TERMS.json", exclude)["groups"]}
    pins = {t["path"]: t["sha256"] for t in read(root, "ci/lean/MODEL-WORD.json", exclude)["terms"]}
    linked = linked_terms(root, exclude)
    profiles = [profile_record(root, folder, ledger, targets, pins, terms, exclude, linked) for folder in profile_dirs(root, exclude=exclude)]
    gates = {}
    for name, (path, description) in GATES.items():
        source = local(root, path, exclude)
        required = release_obligation(root, name, path, source.is_file(), exclude)
        if required is not None:
            gates[name] = required
            continue
        lines = source.read_text().splitlines()
        if name == "spec-kernel-rows":
            active = any(line.lstrip().startswith("python3 ") and
                         "kernel=seat:spec-kernel-rows" in line.split() for line in lines)
        else:
            active = f"  {name}:" in lines
        if not active:
            raise ValueError(f"missing gate {name} in {path}")
        gates[name] = {"workflow": path, "checks": description}
    for target in targets.values():
        target["used_by"] = sorted(set(target["used_by"]))
    catalog = {}
    if local(root, "ci/open-entry/slots", exclude).is_dir():
        catalog["entry_door"] = open_entry_catalog.entries(root)
        for entry in catalog["entry_door"]:
            row = ledger[entry["subject"]]
            if (row["statement"] != entry["statement"] or row["artefact"] !=
                    {"kind": "file", "path": entry["source"], "sha": entry["source_sha256"]}):
                raise ValueError("finite contribution differs from the ledger statement")
            entry.update(ledger_alias=row["alias"], ledger_status=row["status"])
    return {**catalog, "schema": "premise-blueprint/v1", "genesis_floor": read(root, "premises/FLOOR.json", exclude).get("genesis", "refused"),
            "ledger_rows": len(ledger), "profiles": profiles, "gates": gates,
            "targets": sorted(targets.values(), key=lambda t: (t["scope"], t["alias"], t["id"]))}


def markdown(doc):
    lines = ["# Premise blueprint", "", "## Profile scoreboard", "",
             "Counts are distinct answer-rule IDs in each profile claims table. A theorem-eligible rule names a theorem "
             "and has an empty unproved list on every variant. A decided answer still needs a matching model word on "
             "the same facts. A genesis-dependent rule lists a genesis premise on a holds or disproven branch of at "
             "least one variant. These columns can overlap. Pinned groups count current Lean rule terms whose bytes match MODEL-WORD. The model executable still needs a release build on the complete source tree.",
             "", "| Profile | Answer rules | Theorem-eligible | Genesis-dependent | Model-pinned groups / groups |",
             "| --- | ---: | ---: | ---: | ---: |"]
    for p in doc["profiles"]:
        groups = p["groups"].values()
        lines.append(f"| [{p['profile']}](/{p['table']}) | {p['answer_rules']} | {len(p['theorem_rules'])} "
                     f"| {len(p['genesis_rules'])} | {sum(bool(g['model_pin']) for g in groups)} / {len(groups)} |")
    lines += ["", "The [JSON summary](/premises/blueprint/PREMISE-BLUEPRINT.json) lists each rule, obligation, table line, theorem reference and dependent premise ID. "
              "Genesis describes a footing. A profile can also read stated values from input facts or distinguish "
              "answers resting on a stated or assumed condition. The claims tables specify these uses below.", ""]
    for p in doc["profiles"]:
        slots = [f"`{item['subject']}` from `{item['kind']}.{item['operand']}`" for item in p["stated"]]
        words = [f"`{w}` → `{v}`" for w, v in sorted(p["conditional_words"].items())]
        if slots or words:
            lines.append(f"- **{p['profile']}** — " + ", ".join(slots + words))
    lines += ["", "## Checks protecting a contribution", ""]
    for name, gate in doc["gates"].items():
        lines.append(f"- [`{name}`](/{gate['workflow']}) — {gate['checks']}")
    lines += ["", "A frozen test can detect changed behavior within its cases. To review meaning, compare the "
              "original scoped statement and pinned inputs with the proposed theorem, and exercise a case that "
              "would fail if the conclusion were unconditional.", "", "## Claim a genesis premise", "",
              f"{len(doc['targets'])} open genesis records across {doc['ledger_rows']} ledger rows. "
              f"The configured genesis floor is `{doc['genesis_floor']}`. Claim one by its full ID in a contribution. "
              "Use the linked statement, every pinned release or source and the footing's required independent work. "
              "Submit the evidence for replay and retain each remaining limit. Raising the footing keeps the "
              "semantic premise open until a proof discharges its entire scoped statement.", "",
              "This inventory measures recorded evidence. Real-software gains require a replay comparing decided "
              "answers and actionable findings on the same applications and floors.", ""]
    if doc.get("entry_door"):
        lines += ["## Finite model contributions", "",
                  "| Model | Premise ID | Status | Scope |", "| --- | --- | --- | --- |"]
        for row in doc["entry_door"]:
            lines.append(f"| {row['unit']} | `{row['subject']}` | {row['status']} | {row['statement']} |")
        lines += ["", "The status covers the four model inputs in the statement. "
                  "[Contribute a certificate and its witnesses](/premises/blueprint/CONTRIBUTING.md).", ""]
    scope = None
    for t in doc["targets"]:
        if t["scope"] != scope:
            scope = t["scope"]
            lines += [f"### {scope}", ""]
        anchor = f"#L{t['statement_line']}" if t["statement_line"] else ""
        pins = [r["release"] for r in t["releases"]] + [s["name"] for s in t["sources"]]
        if t.get("pinned"):
            pins.append(t["pinned"]["path"])
        uses = t["used_by"] or ["No named dependency in the profile tables."]
        lines += [f"#### {t['alias']}", "", f"`{t['id']}`", "", t["statement_excerpt"], "",
                  f"- [Full statement](/{LEDGER}{anchor}) · [Genesis {t['kind']}](/{t['footing']}) "
                  f"· SHA-256 `{t['footing_sha256']}`",
                  "- Pinned scope — " + ", ".join(pins),
                  "- To raise this footing — " + t["not_established"][0]["what"] + " "
                  + t["not_established"][0]["work"],
                  "- Used by — " + " / ".join(uses), ""]
        remaining = t["not_established"][1:]
        if remaining:
            lines += ["<details>", f"<summary>Further limits and work ({len(remaining)})</summary>", ""]
            for n, item in enumerate(remaining, start=2):
                description = item["what"]
                if "what_sha256" in item:
                    description += (f" [Exact wording, item {n}](/{t['footing']})"
                                    f" · SHA-256 `{item['what_sha256']}`.")
                lines += [f"{n - 1}. {description}", "", "   **Work** — " + item["work"], ""]
            lines += ["</details>", ""]
    lines += ["`python3 tools/premise_blueprint.py` writes both files. "
              "With `--check`, it compares both files byte for byte with the generated outputs and reports missing or stale files.", ""]
    return "\n".join(lines)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path(__file__).absolute().parents[1])
    parser.add_argument("--check", action="store_true", help="report missing or stale outputs without writing")
    parser.add_argument("--exclude-pattern", action="append", default=[], metavar="GLOB",
                        help="exclude a name or relative path from Blueprint inputs (repeatable)")
    args = parser.parse_args()
    root = args.root.absolute()
    if not permitted_name(root.relative_to(root.anchor).as_posix()):
        raise ValueError("outside blueprint root")
    for ancestor in (*reversed(root.parents), root):
        if ancestor.is_symlink():
            raise ValueError("linked blueprint root")
    doc = blueprint(root, args.exclude_pattern)
    contents = {"premises/blueprint/PREMISE-BLUEPRINT.md": markdown(doc),
                "premises/blueprint/PREMISE-BLUEPRINT.json": json.dumps(doc, ensure_ascii=False, indent=2, sort_keys=True) + "\n"}
    stale = []
    for rel, output in contents.items():
        path = local(root, rel)
        data = output.encode()
        if args.check:
            if not path.is_file() or path.read_bytes() != data:
                stale.append(rel)
        else:
            path.parent.mkdir(exist_ok=True)
            path.write_bytes(data)
    for rel in stale:
        print(f"stale: {rel}", file=sys.stderr)
    return int(bool(stale))


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (KeyError, ValueError, OSError, TypeError) as exc:
        sys.exit(f"blueprint input error: {exc}")
