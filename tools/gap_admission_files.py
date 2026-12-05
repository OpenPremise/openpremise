#!/usr/bin/env python3
"""Check the Lean admission declarations against the same manifest and ordered files used by profile_folder lay."""
from pathlib import Path
import argparse
import json
from itertools import groupby
import sys

import profile_folder as folder
import profile_rules_lean as printer

ROOT = Path(__file__).resolve().parents[1]

PROFILES = ("pg-declared", "mysql-declared", "http-observed", "python/fastapi",
            "python/django", "python/flask", "python/stdlib-http", "pg-observed",
            "javascript/express", "javascript/nextjs")


def fields(raw, name):
    # Lookups and empty-relation rules are interpreted by the separate evaluator stages.
    document = json.loads(raw)
    for kind in document["kinds"]:
        kind.pop("lookups", None)
        kind.pop("empty", None)
    kinds, _, _, constructs, operands = printer.kinds_file(document, name)
    return kinds, operands, constructs


def segment(expression, start, end, total):
    if end == start:
        return "[]"
    if start:
        expression = f"({expression}.drop {start})"
    if end != total:
        expression = f"({expression}.take {end - start})"
    return expression


def checked_term(term, expected, imports):
    source = (ROOT / term).read_text()
    if source != expected:
        raise ValueError(f"{term}: source term differs")
    imports.add(term[:-5].replace("/", "."))
    return next(line.split()[1] for line in source.splitlines() if line.startswith("namespace "))


def source_parts(group, term, label, imports, body):
    parts = [fields((group / path).read_bytes(), path) for path in folder.KINDS_PARTS]
    if term is not None:
        ns = checked_term(term, printer.emit(str(group)), imports)
        sources = []
        for i, kind in enumerate(("makerKinds", "answerKinds")):
            exprs = [ns + "." + kind]
            for col, field in ((1, "operandKeys"), (2, "gapConstructs")):
                first, second = len(parts[0][col]), len(parts[1][col])
                start, end = ((0, first), (first, first + second))[i]
                exprs.append(segment(ns + "." + field, start, end, first + second))
            sources.append(exprs)
    else:
        # A group without a rule term can still contribute declarations to the joined file.
        sources = []
        for part, suffix in zip(parts, ("Maker", "Answers")):
            name = label + suffix
            body.append(f"private def {name} : HandedFile where")
            fields_in_order = ("kinds", "operands", "constructs")
            for field, values in zip(fields_in_order, part):
                body.extend(line.replace("<", "⟨").replace(">", "⟩")
                            for line in printer.block(field + " := ", values, 2))
            body.append("")
            sources.append([name + "." + field for field in fields_in_order])
    return list(zip(parts, sources))


def joined_field(sources, column, expected):
    # Reuse consecutive spans of the source term. The loader keeps the first declaration.
    emitted, ordered, expressions = set(), [], []
    for fields_in_order, term_fields in sources:
        items = fields_in_order[column]
        indices = []
        for i, item in enumerate(items):
            if item not in emitted:
                emitted.add(item)
                ordered.append(item)
                indices.append(i)
        for _, run in groupby(enumerate(indices), key=lambda indexed: indexed[1] - indexed[0]):
            positions = [i for _, i in run]
            expressions.append(segment(term_fields[column], positions[0], positions[-1] + 1, len(items)))
    if ordered != expected:
        raise ValueError("source terms do not reproduce the loader's joined declarations in order")
    return " ++ ".join(expressions) or "[]"


def render():
    catalog = json.loads((ROOT / "kernel/profiles/TERMS.json").read_bytes())
    vocab = {item["file"]: item["term"] for item in catalog["vocabulary"]}
    groups = {item["folder"]: item["term"] for item in catalog["groups"]}
    imports = {"profiles.GapAdmission"}
    body = []
    dispatch = []
    for word in PROFILES:
        manifest, directory, names, _, head, _, _, joined, _ = folder.make_manifest(str(ROOT), word)
        if manifest != (Path(directory) / folder.PROFILE).read_bytes():
            raise ValueError(f"{word}: profile manifest differs")
        name = "".join(w.title() for w in word.replace("/", "-").split("-"))
        dispatch.append(f'  | "{word}" => {name}')
        files = []
        for row in head["tree_vocabulary"]:
            path = row["path"]
            term = vocab[path]
            ns = checked_term(term, printer.emit_vocabulary(str(ROOT / path)), imports)
            files.append(f"⟨{ns}.kinds, {ns}.operandKeys, {ns}.gapConstructs⟩")
        sources = []
        for group_name in names:
            group = Path(directory) / group_name
            term = groups[str(group.relative_to(ROOT))]
            label = name + "".join(w.title() for w in group_name.split("-"))
            sources.append(source_parts(group, term, label, imports, body))
        for i, path in enumerate(folder.KINDS_PARTS):
            expected = fields(joined[path], path)
            file_terms = [s[i] for s in sources]
            expressions = [joined_field(file_terms, column, values) for column, values in enumerate(expected)]
            files.append("⟨" + ", ".join(expressions) + "⟩")
        body.extend([f"def {name} : Files :=", "  [" + ",\n   ".join(files) + "]", ""])
    body.extend(["def forProfile : String → Files", *dispatch, "  | _ => []", ""])
    header = [f"import {m}" for m in sorted(imports)]
    return "\n".join(header + ["", "/-! Ordered admission files from the profile loader. Regenerate with",
        "`python3 tools/gap_admission_files.py --write`. -/", "", "namespace Assure.GapAdmission.Declarations",
        "", "open Assure.Ops Assure.RuleSet", ""] + body + ["end Assure.GapAdmission.Declarations", ""])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--write", action="store_true")
    mode.add_argument("--check", action="store_true", help="compare the generated declarations (the default)")
    args = parser.parse_args()
    path = ROOT / "profiles/GapAdmissionFiles.lean"
    source = render().encode()
    if args.write:
        path.write_bytes(source)
    elif path.read_bytes() != source:
        sys.exit("admission file declarations differ from the loader")
    print(f"gap admission files: {len(PROFILES)} profile manifests agree")


if __name__ == "__main__":
    main()
