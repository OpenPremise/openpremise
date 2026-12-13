#!/usr/bin/env python3
"""Structured v2. Each explicit account or bucket public access block request or resource enables all four flags independently. A named bucket in the file needs its own block.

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
KIND = "s3-public-block-v2"
POLICY = "s3-public-block"
FACT = "l0ae39.site"
PRODUCER = "s3_public_block_v2_sites"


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

# HCL subset. Tokens preserve attribute boundaries. Traversals carry a distinct
# type and are only resolved to a single literal declaration in this file.
_HCL_TOKEN = re.compile(
    r'[ \t]+|\n|#[^\n]*|//[^\n]*|/\*.*?\*/|"[^"\\\n]*"|[A-Za-z_][\w-]*(?:\.[A-Za-z_][\w-]*)*|\d+|[{}=,\[\]]',
    re.ASCII | re.DOTALL)


def _hcl_tokens(s):
    pos = 0
    while pos < len(s):
        if s.startswith("<<", pos):
            start = re.match(r"<<-?([A-Za-z_][\w-]*)\n", s[pos:], re.ASCII)
            require(start)
            pos += start.end()
            end = re.search(r"(?m)^[ \t]*" + start[1] + r"[ \t]*$", s[pos:])
            require(end)
            yield "<<" + s[pos:pos + end.start()]
            pos += end.end()
            continue
        token = _HCL_TOKEN.match(s, pos)
        require(token)
        pos = token.end()
        t = token.group()
        if t[0] not in " \t#/":
            yield t
    yield ""


def _hcl_value(tokens, key, val):
    if val.startswith("<<"):
        require(key == "policy")
        return strict_json(val[2:])
    if val.startswith('"'):
        if key == "kms_key_id" and val == '""':
            return ""  # explicitly empty is a failed ARN check
        return _str(val[1:-1])
    if val == "[":
        items = []
        need_item = True
        for t in tokens:
            if t == "]":
                return _strings(items)
            if t == "\n":
                continue
            if need_item:
                require(t.startswith('"'))
                items.append(t[1:-1])
            else:
                require(t == ",")
            need_item = not need_item
        require(False)
    if val in ("true", "false"):
        return val == "true"
    if key == "account_id" and val.isdigit():
        return _str(val, r"[1-9]\d{11}")
    if val == "{" and key == "aws":
        attrs, blocks = _hcl_body(tokens, "aws")
        require(not blocks)
        return attrs
    if key == "bucket":
        m = re.fullmatch(r"aws_s3_bucket\.([\w-]+)\.(?:id|bucket)", val)
        require(m)
        return ("bucket", m[1])
    if key == "policy":
        m = re.fullmatch(r"data\.aws_iam_policy_document\.([\w-]+)\.json", val)
        require(m)
        return ("policy", m[1])
    raise ValueError("unsupported attribute")


def _hcl_body(tokens, parent=None):
    attrs, blocks = {}, {}
    t = next(tokens)
    inline = parent and t not in ("\n", "}")
    kinds = {None: {"resource": 2, "data": 2, "terraform": 0, "provider": 1},
             "terraform": {"required_providers": 0, "backend": 1},
             "data": {"statement": 0},
             "statement": {"principals": 0, "condition": 0}}
    while t != ("}" if parent else ""):
        if t == "\n":
            t = next(tokens)
            continue
        key = _str(t, r"[A-Za-z_][\w-]*")
        t = next(tokens)
        if t == "=":
            require(parent and key not in attrs)
            attrs[key] = _hcl_value(tokens, key, next(tokens))
        else:
            require(not inline)
            labels = [key]
            for _ in range(kinds[parent][key]):
                labels.append(_str(t, r'"[a-zA-Z_][\w-]*"')[1:-1])
                t = next(tokens)
            if key == "statement":
                labels.append(len(blocks))
            require(t == "{" and tuple(labels) not in blocks)
            blocks[tuple(labels)] = _hcl_body(tokens, key)
        t = next(tokens)
        if inline:
            require(t == "}")
        else:
            require(t == "\n" or (not parent and not t))
    return attrs, blocks


def _hcl(s):
    try:
        return _hcl_body(_hcl_tokens(s))[1]
    except StopIteration:
        raise ValueError("unfinished HCL block") from None


def _document(attrs, children):
    """No implicit defaults, merge operations or dynamic statements."""
    require(not attrs)
    statements = []
    for label, (row, blocks) in _mapping(children):
        require(label[0] == "statement")
        _fields(row, "effect actions resources", "sid")
        st = {"Effect": row["effect"], "Action": _list(row["actions"]),
              "Resource": _list(row["resources"])}
        if "sid" in row:
            st["Sid"] = row["sid"]
        for (key,), (v, nested) in blocks.items():
            require(not nested)
            if key == "principals":
                _fields(v, "type identifiers")
                ids = _list(v["identifiers"])
                require(v["type"] == "AWS" or (v["type"] == "*" and ids == ["*"]))
                st["Principal"] = {"AWS": ids} if v["type"] == "AWS" else "*"
            else:
                _fields(v, "test variable values")
                value, = _strings(v["values"])
                st["Condition"] = {_str(v["test"]): {_str(v["variable"]): value}}
        statements.append(st)
    return {"Statement": statements}


def _infra(label, attrs, children):
    if label == ("provider", "aws"):
        require(not children)
        _fields(attrs, optional="region")
        if attrs:
            _str(attrs["region"], r"[a-z]{2}(?:-[a-z]+)+-\d+")
    else:
        require(label == ("terraform",) and not attrs and len(children) == 1)
        providers, nested = children[("required_providers",)]
        require(not nested)
        aws = _fields(providers, "aws")["aws"]
        _fields(aws, "source", "version")
        require(aws["source"] == "hashicorp/aws")
        if "version" in aws:
            _str(aws["version"], r"[<>=!~\d., ]+")


def _resources(s, kind):
    buckets, documents, items = {}, {}, []
    account = "aws_s3_account_public_access_block"
    pab = kind == "aws_s3_bucket_public_access_block"
    for label, (attrs, children) in _mapping(_hcl(s)):
        if label[:2] == ("data", "aws_iam_policy_document"):
            require(not pab)
            documents[label[2]] = _document(attrs, children)
        elif label[0] == "resource":
            require(not children)
            resource = label[1]
            if resource == "aws_s3_bucket":
                _fields(attrs, "bucket", "policy" if not pab else "")
                buckets[label[2]] = _bucket(attrs["bucket"])
                if "policy" in attrs:
                    items.append((kind, attrs))
            else:
                require(resource == kind or (pab and resource in (account, "aws_s3_bucket_acl")))
                items.append((resource, attrs))
        else:
            _infra(label, attrs, children)
    require(len(set(buckets.values())) == len(buckets))
    out, seen, used = [], set(), set()
    for resource, attrs in items:
        if resource == account:
            name = _str(attrs.pop("account_id"), r"\d{12}") if "account_id" in attrs else "default"
            require("bucket" not in attrs)
            require(name != "default" or len([r for r, _ in items if r == account]) == 1)
        else:
            value = attrs["bucket"]
            name = buckets[value[1]] if type(value) is tuple else _bucket(value)
            attrs["bucket"] = name
        require((resource, name) not in seen)
        seen.add((resource, name))
        if resource == "aws_s3_bucket_acl":
            _fields(attrs, "bucket acl")
            _str(attrs["acl"])
            require(name in buckets.values())
            continue
        if not pab and type(attrs["policy"]) is tuple:
            doc = attrs["policy"][1]
            attrs["policy"] = documents[doc]
            used.add(doc)
        out.append(attrs)
    require(used == documents.keys() and out)
    require(all((kind, name) in seen for name in buckets.values()))
    return out

FIELDS_aws = {
    "aws-iam-read": ("hasAllow", "onlyReadAllows", "onlyObjectAllows"),
    "s3-public-block": ("blockPublicAcls", "ignorePublicAcls",
                        "blockPublicPolicy", "restrictPublicBuckets"),
    "s3-tls-only": ("allBucketsHaveTlsDeny",),
    "terraform-kms-state": ("encrypted", "regionalKeyArn"),
}


def _bucket(name):
    _str(name, r"[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]")
    require(".." not in name and not re.fullmatch(r"\d+(?:\.\d+){3}", name))
    return name


def _many(val, pattern):
    return _strings(val if type(val) is list else [val], pattern)


def _statements(policy):
    _fields(policy, "Statement", "Version Id")
    require(policy.get("Version", "2012-10-17") in ("2012-10-17", "2008-10-17"))
    if "Id" in policy:
        _str(policy["Id"])
    items = policy["Statement"]
    seen = set()
    for st in ([items] if type(items) is dict else _list(items)):
        if "Sid" in st:
            sid = _str(st["Sid"])
            require(sid not in seen)
            seen.add(sid)
        require(st["Effect"] in ("Allow", "Deny"))
        actions = _many(st["Action"], r"\*|[\w-]+:[\w*?-]+")
        resources = _many(st["Resource"], r"\*|arn:aws(?:-[a-z]+)*:[\w-]+:[\w*?-]*:[\w*?-]*:\S+")
        yield st, actions, resources


def _cf(doc):
    _fields(doc, "Resources", "AWSTemplateFormatVersion Description")
    if "AWSTemplateFormatVersion" in doc:
        require(doc["AWSTemplateFormatVersion"] == "2010-09-09")
    if "Description" in doc:
        _str(doc["Description"])
    for logical, resource in _mapping(doc["Resources"]):
        _str(logical, r"[A-Za-z][A-Za-z0-9]*")
        _fields(resource, "Type Properties", "DeletionPolicy UpdateReplacePolicy")
        for name in ("DeletionPolicy", "UpdateReplacePolicy"):
            if name in resource:
                require(resource[name] in ("Delete", "Retain"))
        yield logical, resource["Type"], resource["Properties"]


def _policies(s):
    if _terraform_source(s):
        for label, (attrs, children) in _mapping(_hcl(s)):
            require(label[:2] == ("data", "aws_iam_policy_document"))
            yield _document(attrs, children)
        return
    doc = strict_yaml(s)
    if "Resources" not in doc:
        require(s.lstrip().startswith("{"))
        yield doc
        return
    for _, kind, props in _cf(doc):
        require(kind in ("AWS::IAM::Policy", "AWS::IAM::ManagedPolicy"))
        _fields(props, "PolicyDocument", "PolicyName Roles Groups Users ManagedPolicyName Description Path")
        for key, value in props.items():
            if key in ("Roles", "Groups", "Users"):
                _strings(value, r"[\w+=,.@-]+")
            elif key != "PolicyDocument":
                _str(value)
        yield props["PolicyDocument"]


def _allows(s):
    for policy in _policies(s):
        for st, actions, resources in _statements(policy):
            _fields(st, "Effect Action Resource", "Sid Condition")
            # This is a universal property of written Allows. A literal
            # condition never narrows an Action or Resource for this check.
            if "Condition" in st:
                for op, tests in _mapping(st["Condition"]):
                    require(op in ("StringEquals", "StringLike", "ForAllValues:StringLike", "IpAddress"))
                    for name, values in _mapping(tests):
                        _str(name, r"[\w-]+:[\w./-]+")
                        _many(values, r"[\w:./*?-]+")
            yield st, actions, resources


def _cloud_buckets(doc, tls):
    buckets, policies, names = {}, [], set()
    for logical, kind, props in _cf(doc):
        if kind == "AWS::S3::Bucket":
            _fields(props, "BucketName", "PublicAccessBlockConfiguration")
            name = _bucket(props["BucketName"])
            require(name not in names)
            names.add(name)
            flags = props.get("PublicAccessBlockConfiguration", {})
            _flags(flags, ("BlockPublicAcls", "IgnorePublicAcls", "BlockPublicPolicy", "RestrictPublicBuckets"))
            buckets[logical] = (name, flags)
        else:
            require(tls and kind == "AWS::S3::BucketPolicy")
            policies.append(_fields(props, "Bucket PolicyDocument"))
    if not tls:
        return [flags for name, flags in buckets.values()]
    seen, rows = set(), []
    for policy in policies:
        target = policy["Bucket"]
        if type(target) is dict:
            name = buckets[_fields(target, "Ref")["Ref"]][0]
        else:
            name = _bucket(target)
        require(name not in seen)
        seen.add(name)
        rows.append(_tls_deny(policy["PolicyDocument"], name))
    require(names <= seen and rows)
    return all(rows)


def _terraform_source(s):
    # Dispatch only. Both readers independently require a complete file.
    return re.search(r'(?m)^[ \t]*(?:resource|provider|data|terraform)\s+["{]', s)


def parse_aws_iam_read(s):
    """Written Allow clauses only. An explicit Deny never cancels a broad Allow here."""
    allow = False
    read = concrete = True
    for st, actions, resources in _allows(s):
        if st["Effect"] == "Allow":
            allow = True
            read &= all(a.lower() in ("s3:getobject", "s3:getobjectversion") for a in actions)
            for arn in resources:
                match = re.fullmatch(r"arn:aws(?:-cn|-us-gov)?:s3:::([^/]+)/([^*?]+)", arn)
                if match and "*" not in match[1] and "?" not in match[1]:
                    _bucket(match[1])
                else:
                    concrete = False
    return allow, read, concrete


def _flags(obj, keys):
    _fields(obj, optional=" ".join(keys))
    return tuple(_bool(obj.get(k, False)) for k in keys)


def parse_s3_public_block(s):
    camel = ("BlockPublicAcls", "IgnorePublicAcls", "BlockPublicPolicy", "RestrictPublicBuckets")
    if not _terraform_source(s):
        request = strict_yaml(s)
        if "Resources" in request:
            return tuple(map(all, zip(*[_flags(row, camel) for row in _cloud_buckets(request, False)])))
        if "AccountId" in request:
            _fields(request, "AccountId PublicAccessBlockConfiguration")
            _str(request["AccountId"], r"\d{12}")
            return _flags(request["PublicAccessBlockConfiguration"], camel)
        require(s.lstrip().startswith("{"))
        _fields(request, "Bucket PublicAccessBlockConfiguration", "ExpectedBucketOwner")
        _bucket(request["Bucket"])
        if "ExpectedBucketOwner" in request:
            _str(request["ExpectedBucketOwner"], r"\d{12}")
        return _flags(request["PublicAccessBlockConfiguration"], camel)
    snake = ("block_public_acls", "ignore_public_acls", "block_public_policy", "restrict_public_buckets")
    rows = []
    for attrs in _resources(s, "aws_s3_bucket_public_access_block"):
        rows.append(_flags({k: v for k, v in attrs.items() if k != "bucket"}, snake))
    return tuple(map(all, zip(*rows)))


def _tls_deny(policy, target=None):
    seen = set()
    covered = set()
    for st, actions, resources in _statements(policy):
        _fields(st, "Effect Principal Action Resource", "Condition Sid")
        principal = st["Principal"]
        if type(principal) is dict:
            _fields(principal, "AWS")
            principal = principal["AWS"]
        principals = _many(principal, r"\*|\d{12}|arn:aws(?:-[a-z]+)*:iam::\d{12}:\S+")
        secure = None
        if "Condition" in st:
            _fields(st["Condition"], "Bool")
            cond = _fields(st["Condition"]["Bool"], "aws:SecureTransport")
            secure = cond["aws:SecureTransport"]
            require(secure in ("false", "true") or type(secure) is bool)
        bucket_arns = set()
        for arn in resources:
            m = re.fullmatch(r"(arn:aws(?:-cn|-us-gov)?:s3:::([^/]+))(?:/.*)?", arn)
            require(m)
            name = _bucket(m[2])
            require(target is None or name == target)
            bucket_arns.add(m[1])
        seen.update(bucket_arns)
        if (st["Effect"] == "Deny" and principals == ["*"]
                and any(a.lower() in ("s3:*", "*") for a in actions)
                and (secure == "false" or secure is False)):
            for arn in bucket_arns:
                if arn in resources and arn + "/*" in resources:
                    covered.add(arn)
    return bool(seen) and seen == covered


def parse_s3_tls_only(s):
    if not _terraform_source(s):
        doc = strict_yaml(s)
        if "Resources" in doc:
            return (_cloud_buckets(doc, True),)
        require(s.lstrip().startswith("{"))
        return (_tls_deny(doc),)
    rows = []
    for attrs in _resources(s, "aws_s3_bucket_policy"):
        _fields(attrs, "bucket policy")
        rows.append(_tls_deny(attrs["policy"], attrs["bucket"]))
    return (all(rows),)


def parse_terraform_kms_state(s):
    if s.lstrip().startswith("{"):
        config = _fields(strict_json(s), "terraform")["terraform"]
        _fields(config, "backend", "required_version")
        attrs = _fields(config["backend"], "s3")["s3"]
    else:
        blocks = _hcl(s)
        require(len(blocks) == 1)
        config, children = blocks[("terraform",)]
        _fields(config, optional="required_version")
        require(len(children) == 1)
        attrs, nested = children[("backend", "s3")]
        require(not nested)
    if "required_version" in config:
        _str(config["required_version"], r"[<>=!~\d., ]+")
    _fields(attrs, "bucket key region", "encrypt kms_key_id dynamodb_table use_lockfile workspace_key_prefix acl profile")
    _bucket(attrs["bucket"])
    region = _str(attrs["region"], r"[a-z]{2}(?:-[a-z]+)+-\d+")
    _str(attrs["key"], r"[^/\s][^\s]*")
    for name in ("dynamodb_table", "workspace_key_prefix", "profile"):
        if name in attrs:
            _str(attrs[name])
    if "acl" in attrs:
        _str(attrs["acl"])
    if "use_lockfile" in attrs:
        _bool(attrs["use_lockfile"])
    arn = _str(attrs.get("kms_key_id", ""), r"\S*")
    kms = re.fullmatch(r"arn:aws(?:-cn|-us-gov)?:kms:([a-z0-9-]+):\d{12}:key/"
                       r"(?:[a-f0-9]{8}-(?:[a-f0-9]{4}-){3}[a-f0-9]{12}|mrk-[a-f0-9]{32})", arn)
    return _bool(attrs.get("encrypt", False)), bool(kms and kms[1] == region)


PREDICATES = FIELDS_aws[POLICY]


def project(source: bytes):
    """Return a complete vector of policy checks, or None outside the grammar."""
    if not (0 < len(source) <= MAX_BYTES and source.isascii()):
        return None
    text = source.decode("ascii").replace("\r\n", "\n")
    if not re.fullmatch(r"[\t\n -~]+", text) or len(text.splitlines()) > 512:
        return None
    try:
        checks = parse_s3_public_block(text)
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
