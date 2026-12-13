"""Syntax interface for the research PQC reader.

The trusted offline host may supply its own parser before starting workers.
Standalone runs use a separate digest-pinned syntax executable. Only source
bytes and a fixed language name enter it. Observations are always computed
here from the current bytes, never accepted from an input bundle.
"""
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
from types import SimpleNamespace

_PROVIDER = None
_MANIFEST = "9f3c99d1fcdd901fb518b67ae54285883b994678c3d3a366159a97c0715eb8d5"


def install(provider):
    global _PROVIDER
    if not callable(provider) or _PROVIDER is not None:
        raise ValueError("invalid or repeated syntax provider")
    _PROVIDER = provider


def executable(libraries=()):
    root = Path(os.environ.get("OP_PQC_SYNTAX", ""))
    if not root.is_absolute() or not root.is_dir() or root.is_symlink():
        raise OSError("set OP_PQC_SYNTAX to the qualified syntax directory")
    entries = []
    for file in sorted(root.rglob("*")):
        if file.is_symlink():
            raise OSError("link in syntax directory")
        if file.is_dir():
            continue
        if not file.is_file() or file.stat().st_size > 32 << 20 or len(entries) >= 16:
            raise OSError("unexpected syntax input")
        name = file.relative_to(root)
        with file.open("rb") as stream:
            digest = hashlib.file_digest(stream, "sha256").hexdigest()
        entries.append(f"{digest} {name}\n")
        # The historical CLI also accepts trusted library roots. Require
        # byte identity with the installed adapter, never import from them.
        if libraries and name.parts[0].startswith("tree_sitter"):
            if not any((base / name).is_file() and
                       hashlib.sha256((base / name).read_bytes()).hexdigest() == digest
                       for base in libraries):
                raise OSError("syntax library mismatch")
    if hashlib.sha256("".join(entries).encode()).hexdigest() != _MANIFEST:
        raise OSError("unexpected syntax adapter digest")
    return root


class Node:
    """Only the syntax and byte coordinates consumed by the readers."""
    __slots__ = ("parent", "type", "named_children", "fields", "_span", "is_extra",
                 "start_point", "end_point", "has_error")

    @property
    def text(self):
        data, start, end = self._span
        return data[start:end]

    def child_by_field_name(self, name):
        return self.fields.get(name, (None,))[0]

    def children_by_field_name(self, name):
        return self.fields.get(name, ())


def parse(language, data):
    if len(data) > 1048576 or language not in ("go", "java", "javascript", "hcl", "rust", "c"):
        raise ValueError("unsupported syntax request")
    if _PROVIDER is not None:
        return _PROVIDER(language, data)
    output = subprocess.run([sys.executable, "-IBS", executable(), language],
                            input=data, stdout=subprocess.PIPE, timeout=30, check=True,
                            env={}).stdout
    if len(output) > 32 << 20:
        raise ValueError("syntax response limit")
    lang, digest, errors, rows = json.loads(output)
    if lang != language or digest != hashlib.sha256(data).hexdigest() or not 0 < len(rows) <= 200000:
        raise OSError("mismatched syntax response")
    nodes = []
    for parent, field, kind, named, extra, start, end, line, last in rows:
        if not (0 <= start <= end <= len(data) and
                (0 <= parent < len(nodes) if nodes else parent == -1)):
            raise OSError("invalid syntax coordinates")
        node = Node()
        node.type, node.is_extra = kind, extra
        node._span = data, start, end
        node.start_point = SimpleNamespace(row=line)
        node.end_point = SimpleNamespace(row=last)
        node.fields, node.named_children = {}, []
        node.parent = nodes[parent] if nodes else None
        if node.parent:
            if named:
                node.parent.named_children.append(node)
            if field:
                node.parent.fields.setdefault(field, []).append(node)
        nodes.append(node)
    nodes[0].has_error = errors
    return nodes[0]
