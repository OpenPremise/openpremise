#!/usr/bin/env python3
"""Structured v2. Each declared Pod or Deployment container including init containers uses private PID, effective non-root and RuntimeDefault, a non-latest tag or digest, no privilege or capability additions, disabled escalation and a read-only root.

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
KIND = "k8s-pod-secctx-v2"
POLICY = "k8s-pod-secctx"
FACT = "l29cf5.site"
PRODUCER = "k8s_pod_secctx_v2_sites"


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

FIELDS_k8s = {
    "k8s-rbac-reader": ("corePodOrServiceRules", "onlyReadVerbs", "referencesMatch"),
    "k8s-pod-secctx": ("privatePid", "nonRoot", "runtimeDefault",
                       "pinnedImage", "noEscalation", "readOnlyRoot"),
}


def _labels(labels):
    require(type(labels) is dict)
    for k, v in labels.items():
        _str(k, r"[\w./-]+")
        _str(v, r"[\w.-]*")


def _meta(meta, template=False):
    _fields(meta, "" if template else "name", "name namespace labels annotations")
    if "annotations" in meta:
        for k, v in _mapping(meta["annotations"]):
            _str(k, r"container\.apparmor\.security\.beta\.kubernetes\.io/[a-z0-9-]+")
            require(v == "runtime/default")
    if "labels" in meta:
        _labels(meta["labels"])
    for k in ("namespace", "name"):
        if k in meta:
            _str(meta[k], r"[a-z0-9][a-z0-9.-]*")
    return meta.get("namespace", "default"), meta.get("name")


def parse_k8s_rbac_reader(s):
    roles, bindings = {}, []
    core = read = True
    for doc in _list(strict_yaml_documents(s)):
        require(doc["apiVersion"] == "rbac.authorization.k8s.io/v1")
        ns, name = _meta(doc["metadata"])
        kind = doc["kind"]
        if kind in ("ClusterRole", "ClusterRoleBinding"):
            require("namespace" not in doc["metadata"])
            ns = None
        key = kind, ns, name
        if kind in ("Role", "ClusterRole"):
            _fields(doc, "apiVersion kind metadata rules")
            require(key not in roles)
            roles[key] = True
            for rule in _list(doc["rules"]):
                _fields(rule, "apiGroups resources verbs", "resourceNames")
                groups = _strings(rule["apiGroups"], r"[\w.*-]*")
                resources = _strings(rule["resources"], r"[\w.*\/-]+")
                verbs = _strings(rule["verbs"], r"[\w*-]+")
                if "resourceNames" in rule:
                    _strings(rule["resourceNames"])
                core &= groups == [""] and set(resources) <= {"pods", "services"}
                read &= set(verbs) <= {"get", "list", "watch"}
        else:
            require(kind in ("RoleBinding", "ClusterRoleBinding"))
            _fields(doc, "apiVersion kind metadata roleRef subjects")
            for subject in _list(doc["subjects"]):
                _fields(subject, "kind name namespace", "apiGroup")
                require(subject["kind"] == "ServiceAccount" and subject.get("apiGroup", "") == "")
                _str(subject["name"], r"[a-z0-9][a-z0-9.-]*")
                _str(subject["namespace"], r"[a-z0-9][a-z0-9.-]*")
            ref = _fields(doc["roleRef"], "apiGroup kind name")
            require(ref["apiGroup"] == "rbac.authorization.k8s.io")
            require(ref["kind"] in ("Role", "ClusterRole"))
            _str(ref["name"])
            bindings.append((key, (ref["kind"], None if ref["kind"] == "ClusterRole" else ns, ref["name"])))
    require(roles and len({k for k, ref in bindings}) == len(bindings))
    return core, read, all(ref in roles for _, ref in bindings)


def _number(x):
    require(type(x) is int and 0 <= x < 2**31)
    return x


def _context(ctx, pod=False):
    extra = ("fsGroup supplementalGroups" if pod else
             "privileged allowPrivilegeEscalation readOnlyRootFilesystem capabilities")
    _fields(ctx, optional="runAsNonRoot runAsUser runAsGroup seccompProfile " + extra)
    for key in ("runAsNonRoot", "privileged", "allowPrivilegeEscalation", "readOnlyRootFilesystem"):
        if key in ctx:
            _bool(ctx[key])
    for key in ("runAsUser", "runAsGroup", "fsGroup"):
        if key in ctx:
            _number(ctx[key])
    if "supplementalGroups" in ctx:
        for group in _list(ctx["supplementalGroups"]):
            _number(group)
    if "seccompProfile" in ctx:
        profile = _fields(ctx["seccompProfile"], "type")
        require(profile["type"] in ("RuntimeDefault", "Unconfined"))
    if "capabilities" in ctx:
        caps = _fields(ctx["capabilities"], optional="drop add")
        for items in caps.values():
            _strings(items, r"[A-Z0-9_]+")
    return ctx


def _containers(spec):
    _fields(spec, "containers", "initContainers securityContext serviceAccountName nodeSelector "
            "automountServiceAccountToken hostPID hostIPC hostNetwork restartPolicy dnsPolicy "
            "terminationGracePeriodSeconds enableServiceLinks")
    for flag in ("automountServiceAccountToken", "hostPID", "hostIPC", "hostNetwork", "enableServiceLinks"):
        if flag in spec:
            _bool(spec[flag])
    for key in ("serviceAccountName", "restartPolicy", "dnsPolicy"):
        if key in spec:
            _str(spec[key])
    if "terminationGracePeriodSeconds" in spec:
        _number(spec["terminationGracePeriodSeconds"])
    if "nodeSelector" in spec:
        _labels(spec["nodeSelector"])
    pod = _context(spec.get("securityContext", {}), True)
    names = set()
    for group in ("containers", "initContainers"):
        if group not in spec:
            continue
        for container in _list(spec[group]):
            _fields(container, "name image", "securityContext args command ports imagePullPolicy resources")
            name = _str(container["name"], r"[a-z0-9][a-z0-9-]*")
            require(name not in names)
            names.add(name)
            if "imagePullPolicy" in container:
                require(container["imagePullPolicy"] in ("Always", "IfNotPresent", "Never"))
            for field in ("args", "command"):
                if field in container:
                    for item in _list(container[field]):
                        _str(item)
            if "ports" in container:
                for port in _list(container["ports"]):
                    _fields(port, "containerPort", "name protocol")
                    require(0 < _number(port["containerPort"]) <= 65535)
                    require(port.get("protocol", "TCP") in ("TCP", "UDP", "SCTP"))
                    if "name" in port:
                        _str(port["name"])
            if "resources" in container:
                resources = _fields(container["resources"], optional="requests limits")
                for mapping in resources.values():
                    for value in _fields(mapping, optional="memory cpu ephemeral-storage").values():
                        _str(value, r"[\d.]+[a-zA-Z]*") if type(value) is str else _number(value)
            image = _str(container["image"], r"[\w./:-]+(?:@sha256:[a-f0-9]{64})?")
            pinned = re.search(r"(?::(?!latest$)[\w.-]+|@sha256:[a-f0-9]{64})$", image) is not None
            ctx = {**pod, **_context(container.get("securityContext", {}))}
            normal = not ctx.get("privileged", False)
            added = ctx.get("capabilities", {}).get("add", [])
            yield (not spec.get("hostPID", False),
                   ctx.get("runAsNonRoot", False) and ctx.get("runAsUser") != 0,
                   normal and ctx.get("seccompProfile", {}).get("type") == "RuntimeDefault",
                   pinned, normal and not added and ctx.get("allowPrivilegeEscalation") is False,
                   ctx.get("readOnlyRootFilesystem", False))


def parse_k8s_pod_secctx(s):
    rows = []
    seen = set()
    for doc in _list(strict_yaml_documents(s)):
        _fields(doc, "apiVersion kind metadata spec")
        key = doc["kind"], _meta(doc["metadata"])
        require(key not in seen)
        seen.add(key)
        spec = doc["spec"]
        if doc["kind"] == "Deployment":
            require(doc["apiVersion"] == "apps/v1")
            _fields(spec, "template selector", "replicas")
            if "replicas" in spec:
                _number(spec["replicas"])
            match = _fields(spec["selector"], "matchLabels")["matchLabels"]
            _labels(match)
            template = _fields(spec["template"], "metadata spec")
            _meta(template["metadata"], True)
            require(match and match.items() <= template["metadata"]["labels"].items())
            spec = template["spec"]
        else:
            require(doc["kind"] == "Pod" and doc["apiVersion"] == "v1")
        rows.extend(_containers(spec))
    return tuple(map(all, zip(*rows)))


PREDICATES = FIELDS_k8s[POLICY]


def project(source: bytes):
    """Return a complete vector of policy checks, or None outside the grammar."""
    if not (0 < len(source) <= MAX_BYTES and source.isascii()):
        return None
    text = source.decode("ascii").replace("\r\n", "\n")
    if not re.fullmatch(r"[\t\n -~]+", text) or len(text.splitlines()) > 512:
        return None
    try:
        checks = parse_k8s_pod_secctx(text)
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
