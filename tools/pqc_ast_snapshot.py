"""Pinned CPython syntax adapter for the native PQC reader."""
import ast
import io
import json
from pathlib import Path
import py_compile
import sys
import tempfile
import tokenize


def encode(node):
    if isinstance(node, ast.AST):
        return {"_type": type(node).__name__,
                **{field: encode(value) for field, value in ast.iter_fields(node)}}
    if isinstance(node, list):
        return [encode(item) for item in node]
    if isinstance(node, bytes):
        return {"bytes_hex": node.hex()}
    if node is None or type(node) in (int, str, bool):
        return node
    raise ValueError("unsupported scalar")


def snapshot(raw):
    if len(raw) > 262144:
        return None
    encoding, _ = tokenize.detect_encoding(io.BytesIO(raw).readline)
    if encoding != "utf-8" or len(raw.decode("utf-8")) > 65536:
        return None
    tree = ast.parse(raw)
    if sum(1 for _ in ast.walk(tree)) > 2048:
        return None
    # The AST parser does not enforce every compile-time language constraint.
    # Compile only to a private temporary file, without importing or running it.
    with tempfile.TemporaryDirectory(prefix="pqc-syntax-") as temporary:
        directory = Path(temporary)
        source = directory / "source.py"
        source.write_bytes(raw)
        py_compile.compile(
            source, cfile=directory / "source.pyc", dfile="<source>",
            doraise=True, optimize=0,
        )
    return encode(tree)


if __name__ == "__main__":
    try:
        result = snapshot(sys.stdin.buffer.read(262145))
        print(json.dumps(result, allow_nan=False, separators=(",", ":")))
    except (SyntaxError, ValueError, RecursionError, UnicodeError, OverflowError, py_compile.PyCompileError):
        print("null")
