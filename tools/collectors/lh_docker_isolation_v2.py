#!/usr/bin/env python3
"""Structured v2. Every Compose service or Docker create request uses private PID, no privilege, all capabilities dropped with none added and a read-only root. OCI requires noNewPrivileges, its own PID namespace, five empty capability sets and read-only root.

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
KIND = "docker-isolation-v2"
POLICY = "docker-isolation"
FACT = "lf61d5.site"
PRODUCER = "docker_isolation_v2_sites"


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

from decimal import Decimal

FIELDS_docker = {
    "docker-isolation": ("unprivileged", "privatePid", "dropAll", "readOnlyRoot"),
}


def _caps(items):
    if type(items) is list and not items:
        return []
    return _strings(items, r"[A-Z0-9_]+")


def _docker_flags(priv, pid, dropped, added, ro):
    _str(pid, r"|private|host|(?:container|service):[\w.-]+")
    drops, adds = _caps(dropped), _caps(added)
    return (not _bool(priv), pid in ("", "private"),
            "ALL" in drops and not adds, _bool(ro))


def _compose_service(obj):
    _fields(obj, "image", "container_name hostname privileged pid cap_drop cap_add read_only "
            "user restart working_dir ports command entrypoint security_opt tmpfs environment "
            "mem_limit init network_mode pids_limit healthcheck cpus")
    _str(obj["image"], r"[\w./:-]+(?:@sha256:[a-f0-9]{64})?")
    for key in ("container_name", "hostname", "user", "restart", "working_dir", "mem_limit", "network_mode"):
        if key in obj:
            _str(obj[key])
    if "pids_limit" in obj:
        require(type(obj["pids_limit"]) is int and obj["pids_limit"] >= -1)
    if "cpus" in obj:
        require(type(obj["cpus"]) in (int, Decimal) and obj["cpus"] > 0)
    if "healthcheck" in obj:
        check = _fields(obj["healthcheck"], "test", "interval timeout retries start_period")
        command = _list(check["test"])
        require(command[0] in ("CMD", "CMD-SHELL") and len(command) > 1)
        for token in command:
            _str(token)
        for key in ("interval", "timeout", "start_period"):
            if key in check:
                _str(check[key], r"[0-9]+(?:ms|s|m|h)")
        if "retries" in check:
            require(type(check["retries"]) is int and check["retries"] > 0)
    if "init" in obj:
        _bool(obj["init"])
    for key in ("command", "entrypoint", "tmpfs", "ports", "security_opt"):
        if key in obj:
            vals = obj[key]
            items = _list(vals) if type(vals) is list else [vals]
            for value in items:
                if key == "security_opt":
                    require(value in ("no-new-privileges", "no-new-privileges:true", "no-new-privileges=true"))
                elif key == "ports":
                    require(type(value) is int or _str(value, r"[\d.:/-]+(?:tcp|udp)?"))
                else:
                    _str(value)
    if "environment" in obj:
        env = obj["environment"]
        if type(env) is dict:
            for key, value in _mapping(env):
                _str(key, r"[a-zA-Z_]\w*")
                require(type(value) in (int, str, bool))
        else:
            names = [item.split("=")[0] for item in _strings(env, r"[a-zA-Z_]\w*=.*")]
            require(len(names) == len(set(names)))
    return _docker_flags(obj.get("privileged", False), obj.get("pid", ""),
                         obj.get("cap_drop", []), obj.get("cap_add", []), obj.get("read_only", False))


def _oci_runtime(obj):
    """OCI runtime spec has no privileged flag. Require noNewPrivileges explicitly."""
    _fields(obj, "ociVersion process linux root", "hostname")
    _str(obj["ociVersion"], r"1\.[0-9]+\.[0-9]+")
    if "hostname" in obj:
        _str(obj["hostname"])
    proc = _fields(obj["process"], "args cwd user capabilities", "noNewPrivileges terminal env")
    for val in _list(proc["args"]):
        _str(val)
    _str(proc["cwd"], r"/.*")
    for ident in _fields(proc["user"], "uid gid").values():
        require(type(ident) is int and ident >= 0)
    if "terminal" in proc:
        _bool(proc["terminal"])
    if "env" in proc:
        _strings(proc["env"], r"[a-zA-Z_]\w*=.*")
    caps = _fields(proc["capabilities"], "bounding effective inheritable permitted ambient")
    sets = [_caps(v) for v in caps.values()]
    root = _fields(obj["root"], "path", "readonly")
    _str(root["path"])
    linux = _fields(obj["linux"], "namespaces")
    seen = set()
    for item in _list(linux["namespaces"]):
        kind = _fields(item, "type")["type"]
        require(kind in ("pid", "network", "mount", "ipc", "uts", "user", "cgroup", "time") and kind not in seen)
        seen.add(kind)
    return (_bool(proc.get("noNewPrivileges", False)), "pid" in seen,
            not any(sets), _bool(root.get("readonly", False)))


def parse_docker_isolation(s):
    obj = strict_yaml(s)
    if "services" in obj:
        _fields(obj, "services", "name version volumes")
        if "volumes" in obj:
            for name, vol in _mapping(obj["volumes"]):
                _str(name, r"[\w.-]+")
                if vol is not None:
                    _fields(vol, optional="external")
                    require(vol.get("external", False) is False)
        if "version" in obj:
            _str(obj["version"], r"[23](?:\.\d+)?")
        if "name" in obj:
            _str(obj["name"])
        rows = []
        for name, service in _mapping(obj["services"]):
            _str(name, r"[\w.-]+")
            rows.append(_compose_service(service))
        return tuple(map(all, zip(*rows)))
    require(s.lstrip().startswith("{"))
    if "ociVersion" in obj:
        return _oci_runtime(obj)
    _fields(obj, "Image HostConfig", "Cmd User WorkingDir")
    for key in ("Image", "User", "WorkingDir"):
        if key in obj:
            _str(obj[key])
    if "Cmd" in obj:
        for v in _list(obj["Cmd"]):
            _str(v)
    host = _fields(obj["HostConfig"], optional="Privileged PidMode CapDrop CapAdd ReadonlyRootfs")
    return _docker_flags(host.get("Privileged", False), host.get("PidMode", ""),
                         host.get("CapDrop", []), host.get("CapAdd", []), host.get("ReadonlyRootfs", False))


PREDICATES = FIELDS_docker[POLICY]


def project(source: bytes):
    """Return a complete vector of policy checks, or None outside the grammar."""
    if not (0 < len(source) <= MAX_BYTES and source.isascii()):
        return None
    text = source.decode("ascii").replace("\r\n", "\n")
    if not re.fullmatch(r"[\t\n -~]+", text) or len(text.splitlines()) > 512:
        return None
    try:
        checks = parse_docker_isolation(text)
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
