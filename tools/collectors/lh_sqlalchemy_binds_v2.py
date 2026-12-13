#!/usr/bin/env python3
"""Structured v2. Every recognized connection execute site uses a literal SQLAlchemy text SELECT with named equality predicates and a separate mapping from exactly the bind names to function parameters.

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
_helper = Path(__file__).resolve().with_name("_stdlib_ast.py")
if hashlib.sha256(_helper.read_bytes()).hexdigest() != "634c7bb7d41948db14cbd0229b40e7903dd01bef5e8349de9c3092eb98d2193f":
    raise RuntimeError("untrusted collector dependency")
sys.path.insert(0, str(Path(__file__).resolve().parent))
import _stdlib_ast
if Path(_stdlib_ast.__file__).resolve() != _helper:
    raise RuntimeError("wrong collector dependency")

MAX_BYTES = 32768
KIND = "sqlalchemy-binds-v2"
POLICY = "sqlalchemy-binds"
FACT = "la0db3.site"
PRODUCER = "sqlalchemy_binds_v2_sites"


from decimal import Decimal


def require(condition):
    if not condition:
        raise ValueError("outside the structured subset")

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

import ast
import warnings

FIELDS_python_calls = {
    "argon2id-params": ("argon2id", "timeCost", "memoryKiB", "parallelism", "digestBytes", "saltBytes"),
    "tls-client-verify": ("hostnameCheck", "requireCertificates", "literalDnsName"),
    "sqlalchemy-binds": ("parameterMappingMatches",),
}


def _constant(node, kind):
    require(type(node) is ast.Constant and type(node.value) is kind)
    return node.value


def _name(node):
    require(type(node) is ast.Name and node.id != "__debug__")
    return node.id


def _dotted(node):
    if type(node) is ast.Attribute:
        return _dotted(node.value) + "." + node.attr
    return _name(node)


def _signature(node, signature):
    """Bind positional and keyword arguments without calling the target."""
    names = signature.split()
    require(type(node) is ast.Call and len(node.args) <= len(names))
    out = dict(zip(names, node.args))
    for keyword in node.keywords:
        require(keyword.arg in names and keyword.arg not in out)
        out[keyword.arg] = keyword.value
    return out


_FUNCTION = (ast.FunctionDef, ast.AsyncFunctionDef)
_SCOPE = _FUNCTION + (ast.Module, ast.ClassDef, ast.Lambda)
_DYNAMIC = set("""exec eval compile getattr setattr delattr globals locals vars __import__ __builtins__
                  __dict__ __getattribute__ __setattr__ __delattr__ patch monkeypatch reload import_module
                  attrgetter methodcaller""".split())


def _binding(node):
    if isinstance(node, ast.Name) and isinstance(node.ctx, ast.Store):
        return node.id
    if isinstance(node, ast.alias):
        return node.asname or node.name.split(".")[0]
    if isinstance(node, _FUNCTION + (ast.ClassDef, ast.ExceptHandler)):
        return node.name
    if isinstance(node, ast.arg):
        return node.arg


def _target(stmt):
    if isinstance(stmt, ast.AnnAssign):
        return stmt.target
    require(isinstance(stmt, ast.Assign) and len(stmt.targets) == 1)
    return stmt.targets[0]


def _tail(node):
    return getattr(node, "attr", getattr(node, "id", None))


class _Module:
    """File-wide inventory. Every protected load and every site needs an owner."""

    def __init__(self, source, roots, members):
        require(not re.search(r"coding[=:]", "\n".join(source.splitlines()[:2])))
        with warnings.catch_warnings():
            warnings.simplefilter("error", SyntaxWarning)
            try:
                self.tree = ast.parse(source)
                # Reject invalid scopes, duplicate keywords etc. Never run source.
                _stdlib_ast.validate_tree(self.tree, source)
            except SyntaxWarning:
                raise ValueError("ambiguous Python literal") from None
        self.nodes = list(ast.walk(self.tree))
        require(len(self.nodes) <= 10000)
        self.parent = {c: n for n in self.nodes for c in ast.iter_child_nodes(n)}
        self.writes = {}
        self.reads = {}
        self.touched = set()
        self.calls = set()
        self.roots = set(roots.split())
        self.members = set(members.split())
        self.protected = self.roots | self.members
        self.objects = set()
        for n in self.nodes:
            require(not isinstance(n, (ast.Global, ast.Nonlocal, ast.Delete, ast.NamedExpr,
                                       ast.AugAssign, ast.Match, ast.TypeAlias)))
            require(not getattr(n, "type_params", None))
            if _tail(n) in _DYNAMIC:
                require(isinstance(n, ast.Attribute) and n.attr == "compile"
                        and isinstance(n.value, ast.Name) and n.value.id == "re")
            if isinstance(n, ast.alias):
                require(n.name != "*" and not _DYNAMIC.intersection(n.name.split(".")))
                # A renamed function or policy module could mask another site.
                if n.asname:
                    require(isinstance(self.parent[n], ast.Import) and
                            n.name.split(".")[0] not in self.roots and n.asname not in self.protected)
            if isinstance(n, ast.Name) and isinstance(n.ctx, ast.Load):
                self.reads.setdefault(n.id, []).append(n)
            name = _binding(n)
            if name:
                self.writes.setdefault(name, []).append(n)
                if name in self.protected:
                    require(name in self.roots and isinstance(n, ast.alias))
            if isinstance(n, ast.Call):
                require(isinstance(n.func, (ast.Name, ast.Attribute)))
            if isinstance(n, _FUNCTION):
                for dec in n.decorator_list:
                    require(isinstance(dec, ast.Name) and dec.id in ("staticmethod", "classmethod", "contextmanager"))

        # Reject aliases of protected symbols even in enclosing scopes. The
        # exact canonical import is also checked at each use below.
        for name in self.roots:
            for alias in self.writes.get(name, ()):
                stmt = self.parent[alias]
                if isinstance(stmt, ast.ImportFrom):
                    require(not stmt.level and stmt.module in ("argon2", "argon2.low_level",
                                                               "ssl", "sqlalchemy", "sqlalchemy.sql"))
                else:
                    require(isinstance(stmt, ast.Import) and name in ("argon2", "ssl", "sqlalchemy"))
        for n in self.nodes:
            if isinstance(n, ast.Attribute) and n.attr == "compile":
                require(self.resolve(n) == "re.compile")
            if isinstance(n, ast.Call) and isinstance(n.func, ast.Name):
                for binding in self.writes.get(n.func.id, ()):
                    require(isinstance(binding, _FUNCTION + (ast.ClassDef, ast.alias)))
                    require(not isinstance(binding, ast.alias) or binding.asname is None)

    def scope(self, node):
        # The declaration itself binds in its parent, the body in this scope.
        if isinstance(node, _FUNCTION + (ast.ClassDef,)):
            node = self.parent[node]
        while not isinstance(node, _SCOPE):
            node = self.parent[node]
        return node

    def unique(self, name, scope):
        node, = [n for n in self.writes[name] if self.scope(n) is scope]
        return node

    def suite(self, node):
        while not isinstance(node, ast.stmt):
            node = self.parent[node]
        return self.parent[node]

    def origin(self, ref):
        """One unconditional binding in the enclosing suite or the module."""
        name = _name(ref)
        scope = self.scope(ref)
        local = [n for n in self.writes[name] if self.scope(n) is scope]
        if local:
            first = local[0]
            if len(local) > 1:
                # Plain imports of a module and its submodules bind the same root.
                require(all(isinstance(n, ast.alias) and isinstance(self.parent[n], ast.Import)
                            and not n.asname for n in local))
                first = min(local, key=lambda n: n.lineno)
        else:
            first = self.unique(name, self.tree)
            require(all(self.scope(n) is self.tree or
                        (isinstance(n, ast.alias) and ast.dump(self.parent[n]) == ast.dump(self.parent[first]))
                        for n in self.writes[name]))
        stmt = self.parent[first]
        require(stmt.lineno < ref.lineno)
        suite = self.suite(ref)
        while isinstance(suite, ast.With) and suite is not self.parent[stmt]:
            suite = self.parent[suite]
        require(self.parent[stmt] is self.tree or self.parent[stmt] is suite)
        return first

    def resolve(self, node):
        path = _dotted(node).split(".")
        while isinstance(node, ast.Attribute):
            self.touched.add(node)
            node = node.value
        self.touched.add(node)
        symbol = self.origin(node)
        require(isinstance(symbol, ast.alias) and not symbol.asname)
        stmt = self.parent[symbol]
        require(not getattr(stmt, "level", 0))
        if isinstance(stmt, ast.ImportFrom):
            path.insert(0, stmt.module)
        return ".".join(path)

    def literal(self, node):
        if isinstance(node, ast.Name):
            definition = self.origin(node)
            stmt = self.parent[definition]
            require(isinstance(definition, ast.Name) and _target(stmt) is definition)
            require(len(self.writes[node.id]) == 1)
            node = stmt.value
        require(isinstance(node, ast.Constant))
        return node

    def param(self, node):
        owner = self.scope(node)
        if not isinstance(owner, _FUNCTION) or not isinstance(node, ast.Name) or node.id in ("self", "cls"):
            return False
        args = owner.args
        return self.unique(node.id, owner) in args.args + args.posonlyargs + args.kwonlyargs

    def sites(self, member):
        for n in self.nodes:
            if isinstance(n, ast.Call) and _tail(n.func) == member:
                self.calls.add(n)
                yield n

    def finish(self, rows):
        require(rows)
        result = tuple(map(all, zip(*rows, strict=True)))
        self.object_names = {name for _, name in self.objects}
        for n in self.nodes:
            if isinstance(n, ast.Attribute) and n.attr in ("SSLError", "get_default_verify_paths", "VerificationError"):
                require(self.resolve(n) in ("ssl.SSLError", "ssl.get_default_verify_paths",
                                            "argon2.exceptions.VerificationError"))
        for n in self.nodes:
            if isinstance(n, ast.Name) and (n.id in self.protected or (self.scope(n), n.id) in self.objects):
                require(n in self.touched)
            if isinstance(n, ast.Attribute) and n.attr in self.members:
                require(n in self.touched)
            if isinstance(n, (ast.Subscript, ast.Attribute)) and isinstance(n.ctx, ast.Store):
                if n not in self.touched:
                    # A separate helper may write unrelated application state.
                    require(isinstance(n, ast.Attribute) and n.attr not in self.protected
                            and not all(result) and isinstance(self.scope(n), _FUNCTION)
                            and not any(self.scope(c) is self.scope(n) for c in self.calls)
                            and not any(isinstance(x, ast.Name) and
                                        (x.id in self.protected or x.id in self.object_names)
                                        for x in ast.walk(n)))
        # A literal counterexample refutes the declaration regardless of unrelated
        # helper bodies. An affirmative certificate also closes the whole grammar.
        if all(result):
            self.closed()
        return result

    def closed(self):
        for n in self.nodes:
            require(not isinstance(n, (ast.Lambda, ast.Try, ast.TryStar, ast.For, ast.AsyncFor, ast.While,
                                        ast.If, ast.IfExp, ast.comprehension, ast.Starred, ast.Yield,
                                        ast.YieldFrom, ast.JoinedStr, getattr(ast, 'TemplateStr', ast.JoinedStr))))
            if isinstance(n, ast.Call):
                require(n in self.calls)
            if isinstance(n, ast.ImportFrom):
                require(not n.level)
            if isinstance(n, (ast.Assign, ast.AnnAssign)):
                target = _target(n)
                if isinstance(target, ast.Name):
                    require(self.unique(target.id, self.scope(n)) is target)
                    require(isinstance(n.value, ast.Constant) or n.value in self.calls)
                else:
                    require(target in self.touched)
            if isinstance(n, ast.Constant) and isinstance(n.value, str):
                require(not any(t in n.value for t in ("$", "{{", "%{")))
            if isinstance(n, ast.ClassDef):
                require(not n.decorator_list and not n.keywords and
                        (not n.bases or len(n.bases) == 1 and _name(n.bases[0]) == "object"))
            if isinstance(n, _FUNCTION):
                require(not n.args.vararg and not n.args.kwarg)
                for d in n.args.defaults + n.args.kw_defaults:
                    if d is not None:
                        self.literal(d)
                for d in n.decorator_list:
                    require(d.id in ("staticmethod", "classmethod") and d.id not in self.writes)
            if isinstance(n, ast.withitem):
                require(n.context_expr in self.calls and
                        (n.optional_vars is None or isinstance(n.optional_vars, ast.Name)))
            if isinstance(n, ast.Name) and isinstance(n.ctx, ast.Load) and n not in self.touched:
                if n.id in ("staticmethod", "classmethod", "int", "str", "float", "bytes", "bool", "dict",
                            "list", "tuple", "object", "set"):
                    require(n.id not in self.writes)
                    continue
                definitions = self.writes[n.id]
                here = [x for x in definitions if self.scope(x) is self.scope(n)]
                if not here:
                    here = [x for x in definitions if self.scope(x) is self.tree]
                require(here)
                for x in here:
                    if isinstance(x, ast.alias):
                        require(isinstance(self.parent[n], (ast.arg, ast.AnnAssign, *_FUNCTION, ast.Subscript)))
                    else:
                        require(isinstance(x, (ast.arg, ast.Name)))


def parse_argon2id_params(s):
    m = _Module(s, "argon2 PasswordHasher Type", "PasswordHasher from_parameters")
    rows = []
    for call in m.sites("PasswordHasher"):
        require(m.resolve(call.func) == "argon2.PasswordHasher")
        args = _signature(call, "time_cost memory_cost parallelism hash_len salt_len encoding type")
        kind = None
        if "type" in args:
            base, kind = m.resolve(args["type"]).rsplit(".", 1)
            require(base in ("argon2.low_level.Type", "argon2.Type") and kind in ("ID", "I", "D"))
        if "encoding" in args:
            require(_constant(m.literal(args["encoding"]), str) == "utf-8")
        checks = [kind == "ID"]
        for field, lo, hi in (("time_cost", 3, 6), ("memory_cost", 65536, 262144),
                              ("parallelism", 1, 4), ("hash_len", 32, 64), ("salt_len", 16, 32)):
            if field not in args:
                checks.append(False)
                continue
            number = _constant(m.literal(args[field]), int)
            require(number >= 0)
            checks.append(lo <= number <= hi)
        rows.append(checks)
        out = m.parent[call]
        if isinstance(out, (ast.Assign, ast.AnnAssign)):
            target = _target(out)
            name = _name(target)
            owner = m.scope(out)
            require(m.unique(name, owner) is target)
            m.objects.add((owner, name))
            m.touched.add(target)
            for ref in m.reads.get(name, ()):
                if m.scope(ref) is not owner and any(m.scope(n) is m.scope(ref) for n in m.writes[name]):
                    continue
                use = m.parent[ref]
                require(isinstance(use, ast.Return) or
                        (isinstance(use, ast.Attribute) and use.attr in ("hash", "verify", "check_needs_rehash")
                         and isinstance(m.parent[use], ast.Call) and m.parent[use].func is use))
                if isinstance(use, ast.Attribute):
                    m.calls.add(m.parent[use])
                m.touched.add(ref)
        elif isinstance(out, ast.Attribute):
            require(out.attr in ("hash", "verify") and isinstance(m.parent[out], ast.Call)
                    and m.parent[out].func is out)
            m.calls.add(m.parent[out])
        else:
            require(isinstance(out, (ast.Expr, ast.Return)))
    return m.finish(rows)


def _socket(m, node):
    """Recognise a supplied socket, or a directly constructed one."""
    if m.param(node):
        return
    if isinstance(node, ast.Name):
        decl = m.parent[m.unique(node.id, m.scope(node))]
        if isinstance(decl, ast.withitem):
            node = decl.context_expr
        else:
            require(decl is m.parent[m.origin(node)] and _target(decl).id == node.id)
            node = decl.value
    require(isinstance(node, ast.Call) and
            m.resolve(node.func) in ("socket.socket", "socket.create_connection"))
    m.calls.add(node)


def _hostname(m, host):
    node = m.literal(host)
    require(node.value is None or type(node.value) is str)
    name = node.value or ""
    if name:
        _str(name, r"[a-zA-Z0-9.-]+")
        require(len(name) <= 253 and all(
            re.fullmatch(r"[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?", part)
            for part in name.split(".")))
    return "." in name and not name.split(".")[-1].isdigit()


def parse_tls_client_verify(s):
    m = _Module(s, "ssl create_default_context CERT_REQUIRED CERT_NONE CERT_OPTIONAL",
                "create_default_context wrap_socket SSLContext check_hostname verify_mode")
    rows = []
    for init in m.sites("create_default_context"):
        require(m.resolve(init.func) == "ssl.create_default_context" and not _signature(init, ""))
        stmt = m.parent[init]
        target = _target(stmt)
        ctx = _name(target)
        owner = m.scope(stmt)
        require(m.unique(ctx, owner) is target)
        suite = m.parent[stmt]
        require(isinstance(suite, _FUNCTION + (ast.Module, ast.With)))
        m.touched.add(target)
        m.objects.add((owner, ctx))
        attrs = {}
        wrapped = False
        refs = [n for n in m.nodes if isinstance(n, ast.Name) and n.id == ctx and n is not target]
        for ref in sorted(refs, key=lambda n: (n.lineno, n.col_offset)):
            if m.scope(ref) is not owner:
                require(any(m.scope(n) is m.scope(ref) for n in m.writes[ctx]))
                continue
            attr = m.parent[ref]
            require(isinstance(attr, ast.Attribute) and m.suite(ref) is suite and stmt.lineno < ref.lineno)
            m.touched.update((ref, attr))
            item = m.parent[attr]
            if attr.attr in ("check_hostname", "verify_mode"):
                require(not wrapped and attr.attr not in attrs and _target(item) is attr)
                if attr.attr == "check_hostname":
                    attrs[attr.attr] = _constant(m.literal(item.value), bool)
                else:
                    mode = m.resolve(item.value)
                    require(mode in ("ssl.CERT_REQUIRED", "ssl.CERT_NONE", "ssl.CERT_OPTIONAL"))
                    attrs[attr.attr] = mode == "ssl.CERT_REQUIRED"
                continue
            require(attr.attr == "wrap_socket" and isinstance(item, ast.Call) and item.func is attr)
            m.calls.add(item)
            args = _signature(item, "sock server_side do_handshake_on_connect suppress_ragged_eofs server_hostname")
            _socket(m, args["sock"])
            for key in ("server_side", "do_handshake_on_connect", "suppress_ragged_eofs"):
                if key in args:
                    require(_constant(m.literal(args[key]), bool) == (key != "server_side"))
            dns = "server_hostname" in args and _hostname(m, args["server_hostname"])
            rows.append((attrs.get("check_hostname", False), attrs.get("verify_mode", False), dns))
            wrapped = True
        require(wrapped)
    return m.finish(rows)


_SQL_NAME = r"[a-zA-Z_]\w*"
_SQL_COLUMN = rf"{_SQL_NAME}(?:\.{_SQL_NAME})?"
_SQL_QUERY = re.compile(
    rf"\s*SELECT\s+{_SQL_COLUMN}(?:\s*,\s*{_SQL_COLUMN})*\s+FROM\s+{_SQL_COLUMN}"
    rf"\s+WHERE\s+{_SQL_COLUMN}\s*=\s*:{_SQL_NAME}"
    rf"(?:\s+AND\s+{_SQL_COLUMN}\s*=\s*:{_SQL_NAME})*\s*;?\s*",
    re.IGNORECASE | re.ASCII)
_SQL_OTHER = re.compile(
    r"\s*(?:CREATE\s+(?:OR\s+REPLACE\s+)?(?:TABLE|VIEW)|INSERT\s+INTO|REFRESH\s+TABLE|"
    r"SELECT(?=\s)(?![^;]*\bWHERE\b))\s+[\w\s(),.:*]+;?\s*",
    re.IGNORECASE | re.ASCII)


def _connection(m, conn):
    name = _name(conn)
    origin = [n for n in m.writes[name] if m.scope(n) is m.scope(conn)]
    if len(origin) == 1 and m.param(conn):
        return True
    require(origin and all(isinstance(m.parent[n], ast.withitem) for n in origin))
    suite = m.suite(conn)
    if isinstance(suite, ast.For):
        suite = m.parent[suite]
    item, = [m.parent[n] for n in origin if m.parent[m.parent[n]] is suite]
    require(item.optional_vars.id == conn.id)
    call = item.context_expr
    require(isinstance(call, ast.Call) and _tail(call.func) in ("connect", "begin")
            and not _signature(call, ""))
    m.calls.add(call)
    engine = call.func.value
    if m.param(engine):
        return True
    # A direct library engine creation supports literal counterexamples only.
    init = m.parent[m.origin(engine)].value
    require(isinstance(init, ast.Call) and m.resolve(init.func) == "sqlalchemy.create_engine")
    return False


def _static_mappings(m, mapping):
    if isinstance(mapping, ast.Name):
        loop = m.parent[m.unique(mapping.id, m.scope(mapping))]
        require(isinstance(loop, ast.For) and loop.target.id == mapping.id and
                m.suite(mapping) is loop and m.reads[mapping.id] == [mapping])
        require(len(loop.body) == 1 and isinstance(loop.body[0], ast.Expr)
                and loop.body[0].value is m.parent[mapping])
        sequence = loop.iter
        decl = m.parent[m.origin(sequence)]
        require(_target(decl).id == sequence.id)
        mapping = decl.value
        require(m.reads[sequence.id] == [sequence])
    items = mapping.elts if isinstance(mapping, ast.List) else [mapping]
    require(items)
    for item in items:
        require(isinstance(item, ast.Dict))
        keys = set()
        for key, value in zip(item.keys, item.values):
            name = _str(_constant(key, str), _SQL_NAME)
            require(name not in keys and isinstance(value, ast.Constant))
            keys.add(name)


def parse_sqlalchemy_binds(s):
    m = _Module(s, "sqlalchemy text", "text execute executemany exec_driver_sql")
    rows = []
    supplied = True
    for call in m.sites("execute"):
        require(isinstance(call.func, ast.Attribute))
        m.touched.add(call.func)
        conn = call.func.value
        supplied &= _connection(m, conn)
        args = _signature(call, "statement parameters")
        text = args["statement"]
        literal = _signature(text, "text")
        require(m.resolve(text.func) in ("sqlalchemy.text", "sqlalchemy.sql.text"))
        m.calls.add(text)
        result = call
        while isinstance(m.parent[result], ast.Attribute):
            method = m.parent[result]
            require(method.attr in ("mappings", "scalars", "first", "one", "one_or_none",
                                    "all", "fetchone", "fetchall", "scalar"))
            result = m.parent[method]
            require(not _signature(result, "") and result.func is method)
            m.calls.add(result)
        query = _constant(m.literal(literal["text"]), str)
        mapping = args.get("parameters")
        if not _SQL_QUERY.fullmatch(query):
            require(query.isascii() and _SQL_OTHER.fullmatch(" ".join(query.split())))
            if mapping is not None:
                _static_mappings(m, mapping)
            rows.append((False,))
            continue
        names = set(re.findall(r":(" + _SQL_NAME + ")", query, re.ASCII))
        provided = set()
        if mapping is not None:
            require(isinstance(mapping, ast.Dict))
            for key, value in zip(mapping.keys, mapping.values):
                key = _str(_constant(key, str), _SQL_NAME)
                require(key not in provided and m.param(value) and value.id != conn.id)
                provided.add(key)
        rows.append((provided == names,))
    require(supplied or not all(all(row) for row in rows))
    return m.finish(rows)


PREDICATES = FIELDS_python_calls[POLICY]


def project(source: bytes):
    """Return a complete vector of policy checks, or None outside the grammar."""
    if not (0 < len(source) <= MAX_BYTES and source.isascii()):
        return None
    text = source.decode("ascii").replace("\r\n", "\n")
    if not re.fullmatch(r"[\t\n -~]+", text) or len(text.splitlines()) > 512:
        return None
    try:
        checks = parse_sqlalchemy_binds(text)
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
