#!/usr/bin/env python3
"""Read one bounded Python source unit from stdin and write harvest facts.

A site is one complete, straight-line source unit. Exact AST shapes leave imports,
assignments, calls and control flow outside the recognized model unknown. Source
is parsed as data and is never imported or executed.
"""
from __future__ import annotations

import argparse
import ast
from copy import deepcopy
import hashlib
import io
import json
from pathlib import Path
import posixpath
import re
import sys
import tokenize

MAX_SOURCE_BYTES = 524288
PATH_CHECK = """\
prefix = root if root.endswith('/') else root + '/'
inside = path == root or (path.startswith(prefix) and path[len(prefix):].split('/')[0] != '..')
"""
WAL_SETUP = """\
    writer = sqlite3.connect(directory + '/model.db', autocommit=True)
    if writer.execute('PRAGMA journal_mode=WAL').fetchone() != ('wal',):
        raise RuntimeError('WAL unavailable')
    writer.execute('CREATE TABLE kv (k INTEGER PRIMARY KEY, v INTEGER NOT NULL)')
    reader = sqlite3.connect(directory + '/model.db', autocommit=True)
"""
WAL_CLOSE = """\
    reader.close()
    writer.close()
"""
WITH_DIRECTORY = "with tempfile.TemporaryDirectory() as directory:\n"
SQL_FLAGS = re.ASCII | re.IGNORECASE
WS = r"[ \t\r\n]"
READ = re.compile(rf"SELECT{WS}+v{WS}+FROM{WS}+kv{WS}+WHERE{WS}+k{WS}*={WS}*([1-3])", SQL_FLAGS)
WRITE = re.compile(
    rf"INSERT{WS}+OR{WS}+REPLACE{WS}+INTO{WS}+kv{WS}+VALUES{WS}*"
    rf"\({WS}*([1-3]){WS}*,{WS}*(0|[1-9][0-9]{{0,2}}){WS}*\)",
    SQL_FLAGS,
)
DELETE = re.compile(rf"DELETE{WS}+FROM{WS}+kv{WS}+WHERE{WS}+k{WS}*={WS}*([1-3])", SQL_FLAGS)
TRANSACTION = re.compile(rf"BEGIN{WS}+(DEFERRED|IMMEDIATE)|COMMIT|ROLLBACK", SQL_FLAGS)


def shape(nodes: list[ast.stmt]) -> list[str]:
    return [ast.dump(node) for node in nodes]


PATH_SUFFIX = shape(ast.parse(PATH_CHECK).body)
WAL_BLOCK = ast.parse(WITH_DIRECTORY + WAL_SETUP + WAL_CLOSE).body[0]
WAL_START = shape(WAL_BLOCK.body[:-2])
WAL_END = shape(WAL_BLOCK.body[-2:])


def alias(stmt: ast.stmt, module: str) -> str | None:
    if isinstance(stmt, ast.Import) and len(stmt.names) == 1 and stmt.names[0].name == module:
        return stmt.names[0].asname or module
    return None


def target(stmt: ast.stmt) -> str | None:
    if isinstance(stmt, ast.Assign) and len(stmt.targets) == 1 and isinstance(stmt.targets[0], ast.Name):
        return stmt.targets[0].id
    return None


def canonical(nodes: list[ast.stmt], names: tuple[str | None, ...], expected: tuple[str, ...],
              reserved: str) -> list[ast.stmt]:
    if None in names or reserved in names or len(set(names)) != len(names):
        return []
    mapping = dict(zip(names, expected))

    class LocalNames(ast.NodeTransformer):
        def visit_Name(self, node):
            # Only observed local bindings can be referred to by their canonical name.
            if node.id in mapping:
                node.id = mapping[node.id]
            elif node.id in expected:
                node.id = "<unbound>"
            return node

    normalize = LocalNames()
    return [normalize.visit(deepcopy(node)) for node in nodes]


def named(node: ast.AST, name: str) -> bool:
    return isinstance(node, ast.Name) and node.id == name


def method(node: ast.AST, receiver: str, name: str, argc: int) -> bool:
    return (
        isinstance(node, ast.Call)
        and isinstance(node.func, ast.Attribute)
        and node.func.attr == name
        and named(node.func.value, receiver)
        and len(node.args) == argc
        and not node.keywords
    )


def path_operand(node: ast.AST, name: str) -> str | None:
    if not (isinstance(node, ast.Assign) and len(node.targets) == 1
            and named(node.targets[0], name) and method(node.value, "posixpath", "normpath", 1)):
        return None
    arg = node.value.args[0]
    if not isinstance(arg, ast.Constant) or not isinstance(arg.value, str):
        return None
    val = arg.value
    if len(val) <= 48 and all(" " <= char <= "~" for char in val):
        return posixpath.normpath(val)
    return None


def path_result(body: list[ast.stmt]) -> str:
    if len(body) != 5:
        return "unknown"
    bindings = (alias(body[0], "posixpath"), *(target(stmt) for stmt in body[1:]))
    normalized = canonical(body[1:], bindings, ("posixpath", "root", "path", "prefix", "inside"), "len")
    if not normalized or shape(normalized[2:]) != PATH_SUFFIX:
        return "unknown"
    root = path_operand(normalized[0], "root")
    path = path_operand(normalized[1], "path")
    if root is None or path is None:
        return "unknown"
    prefix = root if root.endswith("/") else root + "/"
    inside = path == root or (path.startswith(prefix) and path[len(prefix):].split("/", 1)[0] != "..")
    return "inside" if inside else "outside"


def sql_statement(stmt: ast.stmt) -> tuple[str, str, bool] | None:
    if not isinstance(stmt, ast.Expr) or not isinstance(stmt.value, ast.Call):
        return None
    call = stmt.value
    fetch = isinstance(call.func, ast.Attribute) and call.func.attr == "fetchall"
    if fetch:
        if call.args or call.keywords:
            return None
        call = call.func.value
    for connection in ("reader", "writer"):
        if method(call, connection, "execute", 1):
            arg = call.args[0]
            if isinstance(arg, ast.Constant) and isinstance(arg.value, str):
                return connection, arg.value, fetch
    return None


def wal_schedule(stmts: list[ast.stmt]) -> str:
    if not 1 <= len(stmts) <= 24:
        return "unknown"
    committed: dict[str, int] = {}
    pending: dict[str, int] | None = None
    snapshot: dict[str, int] | None = None
    reading = False
    saw_read = False
    lagged = False
    for stmt in stmts:
        statement = sql_statement(stmt)
        if statement is None:
            return "unknown"
        connection, sql, fetch = statement
        sql = sql.strip(" \t\n\r")
        if TRANSACTION.fullmatch(sql):
            sql = " ".join(sql.upper().split())
        read = READ.fullmatch(sql)
        if fetch and read:
            if connection == "reader":
                saw_read = True
                if reading and snapshot is None:
                    snapshot = committed.copy()
                if snapshot is not None:
                    key = read[1]
                    lagged |= snapshot.get(key) != committed.get(key)
            continue
        if fetch or read:
            return "unknown"
        if connection == "reader":
            if sql == "BEGIN DEFERRED" and not reading:
                reading = True
            elif sql == "COMMIT" and reading:
                reading = False
                snapshot = None
            else:
                return "unknown"
            continue
        if sql == "BEGIN IMMEDIATE" and pending is None:
            pending = committed.copy()
        elif sql in ("COMMIT", "ROLLBACK") and pending is not None:
            if sql == "COMMIT":
                committed = pending
            pending = None
        else:
            target = pending if pending is not None else committed
            write = WRITE.fullmatch(sql)
            delete = DELETE.fullmatch(sql)
            if write:
                target[write[1]] = int(write[2])
            elif delete:
                target.pop(delete[1], None)
            else:
                return "unknown"
    if not saw_read or reading or pending is not None:
        return "unknown"
    return "lagged" if lagged else "latest"


def wal_result(body: list[ast.stmt]) -> str:
    if len(body) != 3 or not isinstance(body[2], ast.With):
        return "unknown"
    block = body[2]
    if len(block.items) != 1 or len(block.body) < len(WAL_START) + len(WAL_END):
        return "unknown"
    directory = block.items[0].optional_vars
    if not isinstance(directory, ast.Name):
        return "unknown"
    bindings = (alias(body[0], "sqlite3"), alias(body[1], "tempfile"), directory.id,
                target(block.body[0]), target(block.body[len(WAL_START) - 1]))
    normalized = canonical([block], bindings, ("sqlite3", "tempfile", "directory", "writer", "reader"), "RuntimeError")
    if not normalized:
        return "unknown"
    block, = normalized
    if ast.dump(block.items[0]) != ast.dump(WAL_BLOCK.items[0]):
        return "unknown"
    if shape(block.body[:len(WAL_START)]) != WAL_START or shape(block.body[-len(WAL_END):]) != WAL_END:
        return "unknown"
    return wal_schedule(block.body[len(WAL_START):-len(WAL_END)])


COLLECTORS = {
    "path-jail": ("l1912b.site", "path_jail_sites", "jail", path_result),
    "sqlite-wal": ("l6f9b9.site", "sqlite_wal_sites", "reader_view", wal_result),
}


def facts(kind: str, source: bytes) -> list[dict[str, object]]:
    fact_kind, producer, operand, decide = COLLECTORS[kind]
    value = "unknown"
    if len(source) <= MAX_SOURCE_BYTES:
        try:
            encoding, _ = tokenize.detect_encoding(io.BytesIO(source).readline)
            if encoding in ("utf-8", "utf-8-sig"):
                value = decide(ast.parse(source.decode(encoding)).body)
        except (SyntaxError, UnicodeDecodeError, RecursionError, ValueError):
            pass
    # The road supplies raw bytes and no repository path.
    bounded = source[:MAX_SOURCE_BYTES + 1]
    digest = hashlib.sha256(bounded).hexdigest()
    prefix = "python-source:" if len(source) <= MAX_SOURCE_BYTES else "python-source-over-limit:"
    site = prefix + digest
    identity = json.dumps([site], separators=(",", ":")).encode("ascii")
    witness = hashlib.sha256(identity).hexdigest()
    return [{
        "certificate": None,
        "evidence": [],
        "id": f"{fact_kind}:{witness}",
        "kind": fact_kind,
        "producer": producer,
        "reason": None,
        "status": "known",
        "values": {"site": site, operand: value},
    }]


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--kind", choices=COLLECTORS, required=True)
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    source = sys.stdin.buffer.read(MAX_SOURCE_BYTES + 1)
    # A collector receives a fresh output path from the consumer.
    with args.out.open("x", encoding="ascii") as sink:
        json.dump(facts(args.kind, source), sink)
        sink.write("\n")


if __name__ == "__main__":
    main()
