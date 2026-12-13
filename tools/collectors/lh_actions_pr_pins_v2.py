#!/usr/bin/env python3
"""Structured v2. The workflow enables pull_request without pull_request_target. Each job grants contents read and no writes. External actions use 40 hex pins and at least one checkout step is declared with all checkouts disabling credential persistence.

One complete bounded file per invocation. Unsupported inputs abstain.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import hashlib
import json
import re
import sys

# The single-program road digest transitively pins the shared reader.
_helper = Path(__file__).resolve().with_name("_stdlib_yaml.py")
if hashlib.sha256(_helper.read_bytes()).hexdigest() != "3c0743e5be3cd3a447eb7941b5a3f56ac88cf8e29b37033720e8ebc317b6a875":
    raise RuntimeError("untrusted collector dependency")
sys.path.insert(0, str(Path(__file__).resolve().parent))
import _stdlib_yaml
if Path(_stdlib_yaml.__file__).resolve() != _helper:
    raise RuntimeError("wrong collector dependency")

MAX_BYTES = 32768
KIND = "actions-pr-pins-v2"
POLICY = "actions-pr-pins"
FACT = "l13677.site"
PRODUCER = "actions_pr_pins_v2_sites"


from decimal import Decimal


def require(condition):
    if not condition:
        raise ValueError("outside the structured subset")


def _pairs(entries):
    out = {}
    for k, v in entries:
        require(type(k) is str and k and k not in out and k != "<<")
        out[k] = v
    return out


def _literal(x, depth=0):
    require(depth <= 40)
    if type(x) is dict:
        for k, v in x.items():
            _literal(k, depth + 1)
            _literal(v, depth + 1)
    elif type(x) is list:
        for v in x:
            _literal(v, depth + 1)
    elif type(x) is str:
        require(x.isascii() and all(c not in x for c in ("$", "{{", "%{", "<%", chr(127))))
        require(all(ord(c) >= 32 or c == "\n" for c in x))
    else:
        require(x is None or type(x) in (bool, int, Decimal))
    return x


def strict_json(s):
    return _literal(json.loads(s, object_pairs_hook=_pairs, parse_constant=lambda _: require(False)))


# YAML_SUBSET
def strict_yaml_documents(s):
    """Use only representation nodes. Never use YAML object construction."""
    if s.lstrip().startswith(("{", "[")):
        return [strict_json(s)]
    return [_literal(doc) for doc in _stdlib_yaml.documents(s)]


def strict_yaml(s):
    doc, = strict_yaml_documents(s)
    return doc

def _fields(obj, mandatory="", optional=""):
    """Reject unknown/missing fields, including unsupported control paths."""
    require(type(obj) is dict)
    needed = set(mandatory.split())
    require(needed <= obj.keys() <= needed.union(optional.split()))
    return obj


def _str(value, pattern=r"[^\x00-\x1f\x7f]+"):
    require(type(value) is str and re.fullmatch(pattern, value, re.ASCII))
    require("$" not in value and "{{" not in value and "%{" not in value)
    return value


def _bool(value):
    require(type(value) is bool)
    return value


def _list(value):
    require(type(value) is list and value)
    return value


def _strings(value, pattern=r"[^\x00-\x1f\x7f]+"):
    items = [_str(v, pattern) for v in _list(value)]
    require(len(items) == len(set(items)))
    return items


def _mapping(obj):
    require(type(obj) is dict and obj)
    return obj.items()

FIELDS_actions = {
    "actions-pr-pins": ("prWithoutTarget", "contentsReadOnly", "allActionsPinned", "checkoutNoPersist"),
}


def _pr_events(events):
    if type(events) is str:
        events = [events]
    if type(events) is list:
        require("schedule" not in events)
        names = set(_strings(events))
    else:
        for name, config in _mapping(events):
            if name == "schedule":
                for event in _list(config):
                    cron = _fields(event, "cron")["cron"]
                    values = _str(cron, r"[\d* ]+").split()
                    require(len(values) == 5)
                    for value, low, high in zip(values, [0, 0, 1, 1, 0], [59, 23, 31, 12, 6]):
                        require(value == "*" or (value.isdigit() and low <= int(value) <= high))
            elif config is not None:
                _fields(config, optional="branches branches-ignore paths paths-ignore types tags tags-ignore")
                for patterns in config.values():
                    _strings(patterns)
        names = set(events)
    require(names <= {"pull_request", "pull_request_target", "push", "workflow_dispatch", "schedule"})
    return "pull_request" in names and "pull_request_target" not in names


def _pr_permissions(obj):
    if type(obj) is str:
        require(obj in ("read-all", "write-all"))
        return obj == "read-all"
    _fields(obj, optional="actions attestations checks contents deployments discussions id-token "
            "issues models packages pages pull-requests security-events statuses")
    for key, value in obj.items():
        require(value in ("read", "write", "none"))
        require(key != "id-token" or value != "read")
        require(key != "models" or value != "write")
    return obj.get("contents") == "read" and "write" not in obj.values()


def _pr_options(obj):
    require(type(obj) is dict)
    for key, value in obj.items():
        _str(key, r"[A-Za-z_][\w-]*")
        require(type(value) in (bool, int, str))
    require(len({key.lower() for key in obj}) == len(obj))
    return obj


def _pr_common(node):
    for field in ("name", "id", "working-directory", "shell"):
        if field in node:
            _str(node[field])
    if "timeout-minutes" in node:
        n = node["timeout-minutes"]
        require(type(n) is int and n > 0)
    if "env" in node:
        _pr_options(node["env"])


def parse_actions_pr_pins(s):
    """All jobs and every external action, including all checkout steps."""
    wf = _fields(strict_yaml(s), "on jobs", "name permissions env")
    _pr_common(wf)
    pull = _pr_events(wf["on"])
    inherited = _pr_permissions(wf.get("permissions", {}))
    readonly = pinned = ephemeral = True
    checkout = False
    jobs = wf["jobs"]
    for key, job in _mapping(jobs):
        _str(key, r"[a-zA-Z_][\w-]*")
        _fields(job, "runs-on steps", "name permissions env timeout-minutes needs")
        _pr_common(job)
        _str(job["runs-on"], r"[\w.-]+")
        if "needs" in job:
            deps = job["needs"]
            deps = _strings(deps if type(deps) is list else [deps])
            require(set(deps) <= jobs.keys() and key not in deps)
        readonly &= _pr_permissions(job["permissions"]) if "permissions" in job else inherited
        ids = set()
        for step in _list(job["steps"]):
            _pr_common(step)
            if "id" in step:
                require(step["id"].lower() not in ids)
                ids.add(step["id"].lower())
            if "run" in step:
                _fields(step, "run", "shell working-directory name id env timeout-minutes")
                _str(step["run"], r"[ -~\n]+")
                require("`" not in step["run"] and "%" not in step["run"])
                continue
            _fields(step, "uses", "name id with env timeout-minutes")
            uses = _str(step["uses"], r"[\w-]+/[\w.-]+(?:/[\w.-]+)*@[\w./-]+")
            path, ref = uses.lower().split("@")
            require(not set(path.split("/")) & {".", "..", ".github"})
            pinned &= bool(re.fullmatch(r"[a-f0-9]{40}", ref))
            opts = _pr_options(step.get("with", {}))
            if path == "actions/checkout":
                checkout = True
                _fields(opts, optional="persist-credentials fetch-depth fetch-tags lfs "
                        "submodules show-progress clean path")
                for flag in ("fetch-tags", "lfs", "show-progress", "clean"):
                    if flag in opts:
                        _bool(opts[flag])
                if "path" in opts:
                    _str(opts["path"])
                if "submodules" in opts:
                    require(opts["submodules"] is False)
                if "fetch-depth" in opts:
                    require(type(opts["fetch-depth"]) is int and opts["fetch-depth"] >= 0)
                persist = opts.get("persist-credentials", True)
                require(type(persist) is bool or persist in ("true", "false"))
                ephemeral &= persist is False or persist == "false"
    require(len({k.lower() for k in jobs}) == len(jobs))
    return pull, readonly, pinned, checkout and ephemeral


PREDICATES = FIELDS_actions[POLICY]


def project(source: bytes):
    """Return a complete vector of policy checks, or None outside the grammar."""
    if not (0 < len(source) <= MAX_BYTES and source.isascii()):
        return None
    text = source.decode("ascii").replace("\r\n", "\n")
    if not re.fullmatch(r"[\t\n -~]+", text) or len(text.splitlines()) > 512:
        return None
    try:
        checks = parse_actions_pr_pins(text)
        require(type(checks) is tuple and len(checks) == len(PREDICATES) > 0)
        require(all(type(x) is bool for x in checks))
        return checks
    except (ValueError, TypeError, KeyError, IndexError, AttributeError,
            SyntaxError, RecursionError, OverflowError, MemoryError, StopIteration):
        return None


def facts(source: bytes) -> list[dict[str, object]]:
    bounded = source[:MAX_BYTES + 1]
    checks = project(source)
    value = "unknown" if checks is None else "satisfies" if all(checks) else "violates"
    site = ("source:" if len(source) <= MAX_BYTES else "over-limit:") + hashlib.sha256(bounded).hexdigest()
    identity = json.dumps([site], separators=(",", ":")).encode("ascii")
    witness = hashlib.sha256(identity).hexdigest()
    return [{
        "certificate": None, "evidence": [], "id": FACT + ":" + witness,
        "kind": FACT, "producer": PRODUCER, "reason": None, "status": "known",
        "values": {"site": site, "decision": value},
    }]


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--kind", choices=[KIND], required=True)
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    data = sys.stdin.buffer.read(MAX_BYTES + 1)
    with args.out.open("x", encoding="ascii") as output:
        json.dump(facts(data), output)
        output.write("\n")


if __name__ == "__main__":
    main()
