"""Supplementary syntax inventory. No shipped policy evaluates these observations."""
import re
import shlex
from hashlib import sha256
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pqc_syntax


def ssh(raw):
    """Collect only literal directives. Never expand Includes or infer defaults."""
    result = []
    conditional = False
    for number, line in enumerate(raw.decode().splitlines(), 1):
        if not line.strip() or line.lstrip().startswith("#"):
            continue
        match = re.fullmatch(r"\s*([a-zA-Z][a-zA-Z0-9]*)(?:\s*=\s*|\s+)(.*)", line)
        if not match:
            raise ValueError("unparsed directive")
        name, args = match.groups()
        name = name.lower()
        parts = shlex.split(args, comments=True)
        if not parts or name == "include":
            raise ValueError("incomplete SSH configuration")
        if name in {"host", "match"}:
            conditional = True
        if name in {"kexalgorithms", "hostkeyalgorithms", "pubkeyacceptedalgorithms"}:
            if len(parts) != 1 or not re.fullmatch(r"[+^-]?[\w.@-]+(?:,[\w.@-]+)*", parts[0], re.ASCII):
                raise ValueError("unresolved SSH list")
            modifier = parts[0][0] if parts[0][0] in "+^-" else ""
            result.append(dict(line=number, directive=name, conditional=conditional,
                               modifier=modifier, algorithms=parts[0][len(modifier):].split(",")))
    return result


def syntax(kind, raw, suffix):
    if suffix not in (".rs", ".c", ".h") or (kind == "rustls" and suffix != ".rs"):
        raise ValueError("unsupported syntax")
    root = pqc_syntax.parse("rust" if suffix == ".rs" else "c", raw)
    if root.has_error and kind != "fips":
        raise ValueError("incomplete syntax tree")
    todo = [root]
    observations = []
    while todo:
        node = todo.pop()
        if node.type in {"comment", "line_comment", "block_comment"}:
            if kind == "fips":
                for number in re.findall(rb"\bFIPS[ -]+(20[345])\b", node.text, re.I):
                    observations.append(dict(line=node.start_point.row+1, comment_reference=number.decode()))
        elif kind == "rustls" and node.type in {"const_item", "static_item"}:
            name = node.child_by_field_name("name")
            value = node.child_by_field_name("value")
            if value is not None and value.type == "reference_expression":
                value = value.child_by_field_name("value")
            if value is None or value.type != "array_expression" or name is None:
                continue
            terms = [n for n in value.named_children if not n.type.endswith("comment")]
            if terms and all(n.type in {"identifier", "scoped_identifier"} for n in terms):
                groups = [n.text.decode() for n in terms]
                if any("MLKEM" in g.upper() for g in groups):
                    observations.append(dict(line=node.start_point.row+1, binding=name.text.decode(),
                                             identifiers=groups))
        else:
            todo.extend(reversed(node.named_children))
    return observations, root.has_error


def inventory(kind, raw, suffix=""):
    if kind not in {"rustls", "openssh", "fips"}:
        raise ValueError("unexpected inventory kind")
    result = dict(kind=kind, supported_policy=False, verdict="NOT ESTABLISHED",
                  source_sha256=sha256(raw).hexdigest())
    try:
        if len(raw) > 1048576 or b"\0" in raw:
            raise ValueError("unsupported input")
        raw.decode()
        if kind == "openssh":
            result["observations"] = ssh(raw)
        else:
            result["observations"], errors = syntax(kind, raw, suffix)
            if errors:
                result["limitation"] = "partial syntax tree, comment references only"
    except ValueError as exc:
        result.update(observations=[], refusal=str(exc))
    return result

