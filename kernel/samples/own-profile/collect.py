"""A collector for the sample profile: it turns a list of listeners into the facts document the kernel's `eval` reads.

    python3.14 -I -B kernel/samples/own-profile/collect.py --input LISTENERS.json --out FACTS.json

LISTENERS.json is a JSON list of objects, each with a text `name` and, where it is known, a true or false `tls`.
The facts document is a JSON list, one fact a listener of the kind `sv.listener`, in the input's order. A fact's id
is written as its kind, a colon, and the sha256 of the JSON list of its identity operands' values (here the name
alone) with no spaces; that is the writer's rule, and the kernel holds an id only to its greatest length. A `tls`
that is left out or is not true or false is written as null: the rule then reads not observed. It decides nothing.
Stdlib only.
"""
import hashlib
import json
import sys


def main(argv):
    opts = {argv[i]: argv[i + 1] for i in range(0, len(argv) - 1, 2)}
    if set(opts) != {"--input", "--out"} or len(argv) != 4:
        print("usage: collect.py --input LISTENERS.json --out FACTS.json", file=sys.stderr)
        return 2
    facts = []
    for row in json.load(open(opts["--input"], encoding="utf-8")):
        name = row["name"]
        tls = row.get("tls")
        identity = json.dumps([name], separators=(",", ":"), ensure_ascii=False)
        facts.append({
            "certificate": None,
            "evidence": [],
            "id": "sv.listener:" + hashlib.sha256(identity.encode("utf-8")).hexdigest(),
            "kind": "sv.listener",
            "producer": "sample_collector",
            "reason": None,
            "status": "known",
            "values": {"name": name, "tls": tls if isinstance(tls, bool) else None},
        })
    with open(opts["--out"], "w", encoding="utf-8") as out:
        json.dump(facts, out, indent=1)
        out.write("\n")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
