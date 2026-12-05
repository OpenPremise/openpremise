#!/usr/bin/env python3
"""Write or check the Flask signing-key profile group and its entries in the shared tables.

Usage: make_profile.py TREE [--check]
The profile manifest is made separately with tools/profile_folder.py.
"""

import argparse
import json
from pathlib import Path


OBLIGATION = "IDENT-8"
MAKER = "flask.signing_key"
QUESTION = "flaska.q_ident8"
ANSWER = "flaska.ident8_obligation"
QUESTION_RULE = "flask_ident8_key"
ANSWER_RULE = "flask_ident8_obligation"
STATES = ["ident8_environment", "ident8_literal", "ident8_unread", "ident8_choice", "ident8_missing"]
PREMISE_ALIASES = (
    "P-LIB-FLASK-SRC-SECRET-KEY-SESSION-3-1-2",
    "P-LIB-FLASK-SRC-SECRET-KEY-CONFIG-LOADS-3-1-2",
)
KEY = "the key that signs the application's session and the tokens made from it"


def operand(name, sort="value", nullable=False, words=None, value_type="string", kind_operand=None):
    spec = {"name": name, "type": value_type, "nullable": nullable}
    if words is not None:
        spec["words"] = words
    if kind_operand is not None:
        spec["kind_operand"] = kind_operand
    spec["sort"] = sort
    return spec


def kind(kind_id, lean, writer, operands):
    return {"id": kind_id, "lean": lean, "writer": writer, "operands": operands}


def kinds(name, lean, prefix, max_id_length, specs):
    return {
        "schema": "assure-core.vocab.kind-file/v1",
        "name": name,
        "lean": lean,
        "prefix": prefix,
        "max_id_length": max_id_length,
        "kinds": specs,
    }


def stamp():
    return {"entries": [{"out": {"name": "obligation"}, "from_field": None, "literal": OBLIGATION}]}


def rule(rule_id, priority, order, source, output, rows, expects):
    return {
        "rule_id": rule_id,
        "profile": "python-flask",
        "schema_version": 1,
        "phase": "parse_binding",
        "priority": priority,
        "source_order": order,
        "input_kind": [source],
        "bindings": [{"name": "over", "fact_kind": source, "key": "id"}],
        "selector": [],
        "operation": "O14",
        "parameters": {
            "relation": {"facts": "over", "order": "source"},
            "keys": [],
            "table": {"rows": [
                {
                    "rank": rank,
                    "when": [{"kind": "literal", "field": {"name": field}, "value": value}],
                    "outcome": "selection",
                    "reason_ref": reading,
                }
                for rank, (field, value, reading) in enumerate(rows)
            ]},
            "stamp": stamp(),
            "expects": expects,
        },
        "domain": None,
        "cap": 4096,
        "coverage_required": False,
        "question": "other",
        "unknown": "unread",
        "refusal": None,
        "scope": "scoped",
        "emit": output,
        "evidence": [],
        "order": [],
        "literal_refs": [],
        "policy_refs": [],
    }


def rules(word_order):
    # An unresolved selection, unread source, or missing slot has no matching row.
    return [
        rule(QUESTION_RULE, 0, 3, MAKER, QUESTION,
             [("state", "ident8_environment", "holds"), ("state", "ident8_literal", "fails"),
              ("subject_condition", "assumed", "holds")], []),
        rule(ANSWER_RULE, 2, 4, QUESTION, ANSWER,
             [("word", word, word) for word in word_order],
             [{"rule_id": QUESTION_RULE, "stamp": stamp()}]),
    ]


def premise_ids(tree):
    rows = json.loads((tree / "premises/PREMISES.json").read_bytes())["premises"]
    ids = []
    for alias in PREMISE_ALIASES:
        matched = [row["id"] for row in rows if row.get("alias") == alias]
        if len(matched) != 1:
            raise ValueError(f"Expected one premise with alias {alias}")
        ids.extend(matched)
    return ids


def claims(table, premises):
    for subject in table["under"]:
        if subject["subject"] == "interpreter.release":
            subject["premises"].extend(pid for pid in premises if pid not in subject["premises"])
            break
    else:
        raise ValueError("Flask claims table has no interpreter.release subject")

    line = {
        "obligation_id": OBLIGATION,
        "answer_kind": ANSWER,
        "answer_rule": ANSWER_RULE,
        "premise_ids": premises,
        "disproven_premise_ids": premises,
        "disproven_rests_on_nothing": None,
        "release": None,
        "theorem": None,
        "unproved": [{
            "what": "A statement with its proof that this rule's answers follow for every application its facts describe.",
            "work": "State and prove what the rule's answers say about those applications.",
        }],
        "work": (
            f"Show where {KEY} is set. For an environment read, supply the form with no literal default. "
            "If several configurations are possible, name the one the application loads. "
            "On Enterprise: read the source that sets the key and the configuration the application loads."
        ),
        "limits": [
            {
                "what": (
                    f"This answer reads {KEY}. It follows the selected configuration of the application when that "
                    "selection can be read. It names a literal or a literal default by its place alone."
                ),
                "work": "On Enterprise: read the environment or external configuration file that supplies the key.",
            },
            {
                "what": (
                    "This answer covers the key source. It leaves open the value supplied at delivery, its strength, "
                    "who can read it, later changes in a running process, and keys supplied separately to token issuers "
                    "or to session verification."
                ),
                "work": (
                    "On Enterprise: read the configuration used in the running application, who can read or change "
                    "the key, and the separately supplied keys."
                ),
            },
        ],
    }
    set_entry(table["lines"], "obligation_id", line)
    return table


def set_entry(entries, key, item):
    for index, existing in enumerate(entries):
        if existing[key] == item[key]:
            entries[index] = item
            return
    entries.append(item)


def words(table):
    for name in (QUESTION, ANSWER):
        set_entry(table["answer_kinds"], "kind", {
            "kind": name,
            "stamp": [{"field": "obligation", "literals": [OBLIGATION]}],
        })
    return table


def files(tree):
    base = tree / "kernel/profiles/python/flask"
    group = base / "signing-key"
    claims_path, words_path = base / "CLAIMS-TABLE.json", base / "WORDS.json"
    word_table = json.loads(words_path.read_bytes())
    maker = kinds("flask_signing_key_maker", "FlaskSigningKeyMaker", "flask", 180, [
        kind(MAKER, "flaskSigningKey", "fact_maker", [
            operand("state", words=STATES),
            operand("places"),
            operand("subject_condition", words=["assumed", "none"]),
        ]),
        kind("flask.signing_key_assumption", "flaskSigningKeyAssumption", "fact_maker", [
            operand("shape", sort="identity"),
            operand("path", sort="identity"),
            operand("line", sort="identity", value_type="integer"),
            operand("on_kind", sort="identity", value_type="kind"),
            operand("on", sort="identity", value_type="reference", kind_operand="on_kind"),
        ]),
    ])
    answer_operands = [
        operand("obligation", sort="identity", words=[OBLIGATION]),
        operand("word", nullable=True, words=word_table["words"]),
        operand("missing", sort="note", nullable=True),
    ]
    answers = kinds("flask_signing_key_answers", "FlaskSigningKeyAnswers", "flaska", 250, [
        kind(QUESTION, "flaskaQIdent8", "evaluator", answer_operands),
        kind(ANSWER, "flaskaIdent8Obligation", "evaluator", answer_operands),
    ])
    return {
        group / "KINDS.maker.json": maker,
        group / "KINDS.answers.json": answers,
        group / "RULES.json": rules(word_table["order"]),
        claims_path: claims(json.loads(claims_path.read_bytes()), premise_ids(tree)),
        words_path: words(word_table),
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("tree", type=Path)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    differs = False
    for path, obj in files(args.tree).items():
        data = (json.dumps(obj, indent=1) + "\n").encode("ascii")
        if args.check:
            if not path.is_file() or path.read_bytes() != data:
                print(f"differs: {path.relative_to(args.tree)}")
                differs = True
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(data)
    return int(differs)


if __name__ == "__main__":
    raise SystemExit(main())
