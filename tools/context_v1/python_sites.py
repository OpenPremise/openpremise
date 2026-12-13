"""Full-file declaration inventory for a bounded set of Python API idioms.

Only syntax is inspected. A typed receiver is a declaration, not runtime identity.
All relevant sites must belong to the same supported grammar.
"""
import ast
import io
import re
import tokenize
import warnings


def require(ok):
    if not ok:
        raise ValueError("unresolved Python site")


def path(n):
    if isinstance(n, ast.Attribute):
        return path(n.value) + "." + n.attr
    return n.id if isinstance(n, ast.Name) else "?"


def constant(n, t):
    require(isinstance(n, ast.Constant) and type(n.value) is t)
    return n.value


FUN = (ast.FunctionDef, ast.AsyncFunctionDef)
SCOPE = (ast.Module, ast.ClassDef, *FUN)


class Inventory:
    def __init__(self, m, raw):
        self.m = m
        require(tokenize.detect_encoding(io.BytesIO(raw).readline)[0] == "utf-8")
        src = raw.decode("utf8").replace("\r\n", "\n")
        require(len(src.splitlines()) <= 512 and not re.search(r"[\0-\x08\x0b-\x1f\x7f]", src))
        with warnings.catch_warnings():
            warnings.simplefilter("error", SyntaxWarning)
            self.root = ast.parse(src)
            m._stdlib_ast.validate_tree(self.root, src)
        self.nodes = list(ast.walk(self.root))
        require(len(self.nodes) <= 10000)
        self.up = {c: n for n in self.nodes for c in ast.iter_child_nodes(n)}
        self.defs = {}
        self.calls = []
        for n in self.nodes:
            require(not isinstance(n, (ast.Nonlocal, ast.Delete, ast.AugAssign, ast.NamedExpr,
                                       ast.Lambda, ast.Match, ast.TypeAlias, ast.Starred)))
            require(not getattr(n, "type_params", None))
            if isinstance(n, ast.alias):
                require(not n.asname and n.name != "*" and not m._DYNAMIC.intersection(n.name.split(".")))
                require(self.up[self.up[n]] is self.root and not getattr(self.up[n], "level", 0))
            if isinstance(n, ast.ImportFrom):
                require(n.module and n.module.split(".")[0] != "importlib")
            if isinstance(n, ast.Global):
                require(m.POLICY == "argon2id-params" and all(s.startswith("_") for s in n.names))
            if isinstance(n, (ast.Name, ast.Attribute)):
                require(m._tail(n) not in m._DYNAMIC and not m._tail(n).startswith("__get"))
            if isinstance(n, ast.Subscript):
                require(isinstance(n.ctx, ast.Load))
            if isinstance(n, ast.Call):
                require(isinstance(n.func, (ast.Name, ast.Attribute)))
                require(all(k.arg is not None and k.arg != "verify" for k in n.keywords))
                self.calls.append(n)
            identifier = m._binding(n)
            if identifier:
                self.defs.setdefault(identifier, []).append(n)

    def owner(self, n):
        n = self.up[n]
        while not isinstance(n, SCOPE):
            n = self.up[n]
        return n

    def resolve(self, ref):
        parts = path(ref).split(".")
        defs = self.defs[parts[0]]
        require(all(isinstance(d, ast.alias) and d.lineno < ref.lineno for d in defs))
        alias, = [d for d in defs if d.name == parts[0]]
        parent = self.up[alias]
        if isinstance(parent, ast.ImportFrom):
            require(len(defs) == 1)
            parts.insert(0, parent.module)
        return ".".join(parts)

    def literal(self, node):
        if isinstance(node, ast.Name):
            target, = self.defs[node.id]
            stmt = self.up[target]
            require(self.m._target(stmt) is target and self.up[stmt] is self.root and stmt.lineno < node.lineno)
            node = stmt.value
        return node

    def param(self, node, fn):
        require(isinstance(node, ast.Name) and node.id not in ("self", "cls"))
        arg, = [d for d in self.defs[node.id] if self.owner(d) is fn]
        require(arg in fn.args.args + fn.args.kwonlyargs + fn.args.posonlyargs)
        return arg

    def direct(self, key):
        for n in self.nodes:
            if self.m._tail(n) == key:
                call = self.up[n]
                require(isinstance(call, ast.Call) and call.func is n)
                yield call

    def stores(self, allowed=()):
        for n in self.nodes:
            if isinstance(n, ast.Attribute) and not isinstance(n.ctx, ast.Load):
                require(n in allowed)

    def argon(self):
        self.stores()
        require(not any(isinstance(n, FUN) and n.decorator_list for n in self.nodes))
        require(not any(isinstance(n, ast.ClassDef) or self.m._tail(n) == "from_parameters" for n in self.nodes))
        rows = []
        allowed = set()
        for call in self.direct("PasswordHasher"):
            require(self.resolve(call.func) == "argon2.PasswordHasher")
            require(isinstance(call.func, ast.Name))
            stmt = self.up[call]
            target = self.m._target(stmt)
            require(self.up[stmt] is self.root and self.defs[target.id] == [target])
            refs = [n for n in self.nodes if isinstance(n, ast.Name) and n.id == target.id and n is not target]
            require(refs)
            for n in refs:
                use = self.up[n]
                require(isinstance(use, ast.Attribute) and use.attr in ("hash","verify","check_needs_rehash"))
                require(isinstance(self.up[use], ast.Call) and self.up[use].func is use and n.lineno > stmt.lineno)
            args = self.m._signature(call, "time_cost memory_cost parallelism hash_len salt_len encoding type")
            require(self.resolve(args["type"]) in ("argon2.low_level.Type.ID", "argon2.Type.ID"))
            allowed.add(args["type"].value)
            if "encoding" in args:
                require(constant(args["encoding"], str) == "utf-8")
            row = [True]
            for key, lo, hi in (("time_cost",3,6), ("memory_cost",65536,262144), ("parallelism",1,4),
                                ("hash_len",32,64), ("salt_len",16,32)):
                value = self.literal(args[key])
                if isinstance(value, ast.BinOp) and isinstance(value.op, ast.Mult):
                    a, b = constant(value.left, int), constant(value.right, int)
                    require(0 < a <= hi and 0 < b <= hi)
                    number = a * b
                else:
                    number = constant(value, int)
                row.append(lo <= number <= hi)
            rows.append(row)
        for n in self.nodes:
            if isinstance(n, ast.Name) and n.id in ("Type", "argon2"):
                require(n in allowed)
        require(rows)
        return tuple(map(all, zip(*rows, strict=True)))

    def tls(self):
        # One factory, a linear sequence of explicit checks, and one use.
        create, = self.direct("create_default_context")
        wrap, = self.direct("wrap_socket")
        require(self.resolve(create.func) == "ssl.create_default_context")
        require(path(create.func) == "ssl.create_default_context")
        require(not any(self.m._tail(n) in ("SSLContext", "_create_unverified_context", "verify")
                        or isinstance(n, (ast.Global,ast.ClassDef)) for n in self.nodes))
        opts = self.m._signature(create, "purpose")
        if opts:
            require(self.resolve(opts["purpose"]) == "ssl.Purpose.SERVER_AUTH")
        stmt = self.up[create]
        target = self.m._target(stmt)
        owner = self.up[stmt]
        require(isinstance(owner, (ast.Module,*FUN)) and isinstance(target,ast.Name))
        obj = wrap.func.value
        require(isinstance(obj, ast.Name))
        final = self.owner(wrap)
        require(create.lineno < wrap.lineno)
        allowed = {target,obj}
        sources = {target}
        if final is not owner:
            require(isinstance(owner, ast.FunctionDef) and self.up[owner] is self.root and not owner.decorator_list)
            ret, = [n for n in self.nodes if isinstance(n,ast.Return) and self.owner(n) is owner]
            require(self.up[ret] is owner and ret is owner.body[-1] and path(ret.value) == target.id)
            use, = [n for n in self.nodes if isinstance(n,ast.Name) and n.id == owner.name]
            caller = self.up[use]
            require(isinstance(caller, ast.Call) and caller.func is use and self.defs[owner.name] == [owner])
            forward = self.up[caller]
            receiver = self.m._target(forward)
            require(self.up[forward] is final and path(receiver) == obj.id and ret.lineno < caller.lineno < wrap.lineno)
            allowed.update((ret.value,receiver))
            sources.add(receiver)
        else:
            require(target.id == obj.id)
        for key in {target.id, obj.id}:
            require(set(self.defs[key]) <= sources)
        attrs = {}
        stores = set()
        auxiliary = False
        for n in self.nodes:
            if isinstance(n, ast.Name) and n.id in (target.id,obj.id) and n not in allowed:
                access = self.up[n]
                require(isinstance(access, ast.Attribute) and self.owner(n) is owner and n.id == target.id)
                require(stmt.lineno < n.lineno < wrap.lineno)
                action = self.up[access]
                if access.attr in ("load_verify_locations","load_cert_chain","load_default_certs"):
                    require(isinstance(action,ast.Call) and action.func is access)
                    auxiliary = True
                    continue
                require(self.up[action] is owner and self.m._target(action) is access)
                stores.add(access)
                require(access.attr not in attrs)
                if access.attr == "check_hostname":
                    attrs[access.attr] = constant(action.value,bool)
                elif access.attr == "verify_mode":
                    mode = self.resolve(action.value)
                    require(mode in ("ssl.CERT_REQUIRED","ssl.CERT_NONE","ssl.CERT_OPTIONAL"))
                    attrs[access.attr] = mode == "ssl.CERT_REQUIRED"
                else:
                    require(access.attr == "minimum_version" and self.resolve(action.value) in
                            ("ssl.TLSVersion.TLSv1_2","ssl.TLSVersion.TLSv1_3"))
                    attrs[access.attr] = True
                    auxiliary = True
            if isinstance(n,ast.Name) and n.id == "ssl":
                require(isinstance(self.up[n],ast.Attribute) and self.up[n].attr in
                        ("create_default_context","Purpose","TLSVersion","CERT_REQUIRED","CERT_NONE","CERT_OPTIONAL","SSLError"))
        self.stores(stores)
        require(len(wrap.args) == 1 and [k.arg for k in wrap.keywords] == ["server_hostname"])
        sock = wrap.args[0]
        binding, = self.defs[sock.id]
        if isinstance(binding,ast.arg):
            require(auxiliary and self.param(sock,final) is binding)
        else:
            source = self.up[binding]
            if isinstance(source, ast.withitem):
                require(source.optional_vars is binding)
                opened = self.up[source]
                ancestor = wrap
                while ancestor is not final and ancestor is not opened:
                    ancestor = self.up[ancestor]
                require(ancestor is opened)
                call = source.context_expr
            else:
                require(self.m._target(source) is binding and self.up[source] is final)
                call = source.value
            require(isinstance(call,ast.Call) and self.resolve(call.func) in ("socket.create_connection","socket.socket"))
            require(call.lineno < wrap.lineno)
        host = constant(self.literal(wrap.keywords[0].value),str)
        require(len(host) <= 253 and all(re.fullmatch(r"[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?",part)
                                         for part in host.split(".")))
        dns = "." in host and not host.split(".")[-1].isdigit()
        return attrs["check_hostname"], attrs["verify_mode"], dns

    def sql(self):
        # Recognise declared SQLAlchemy session parameters or constructor injection.
        stores = set()
        used = set()
        answers = []
        typed = True
        for call in self.direct("execute"):
            fn = self.owner(call)
            require(isinstance(fn,FUN) and not call.keywords and len(call.args) in (1,2))
            obj = call.func.value
            stmt = call.args[0]
            if isinstance(obj,ast.Attribute):
                cls = self.owner(fn)
                require(isinstance(cls,ast.ClassDef) and not cls.bases and not cls.decorator_list)
                require(path(obj.value) == "self" and fn.args.args[0].arg == "self")
                init, = [f for f in cls.body if isinstance(f,ast.FunctionDef) and f.name == "__init__"]
                for method in (init,fn):
                    first = (method.args.posonlyargs + method.args.args)[0]
                    require(first.arg == "self")
                    require([d for d in self.defs["self"] if self.owner(d) is method] == [first])
                require(self.up[init] is cls and self.up[fn] is cls and not cls.keywords)
                require(sum(getattr(n,"name",None)=="__init__" for n in cls.body)==1)
                require(not any(isinstance(n,ast.Name) and n.id == obj.attr and
                                self.owner(n) is cls for n in self.nodes))
                write, = [n for n in self.nodes if isinstance(n,ast.Attribute) and path(n)==path(obj) and
                          isinstance(n.ctx,ast.Store)]
                set_attr = self.up[write]
                require(self.up[set_attr] is init and self.m._target(set_attr) is write)
                stores.add(write)
                arg = self.param(set_attr.value,init)
                require(not fn.decorator_list and not init.decorator_list)
            elif isinstance(obj,ast.Name):
                bindings = [n for n in self.defs[obj.id] if self.owner(n) is fn]
                symbol, = bindings
                if isinstance(symbol,ast.arg):
                    arg = self.param(obj,fn)
                    require(not fn.decorator_list)
                else:
                    item = self.up[symbol]
                    require(isinstance(item,ast.withitem) and item.optional_vars is symbol)
                    connect = item.context_expr
                    require(isinstance(connect,ast.Call) and connect.func.attr == "connect")
                    engine = self.literal(connect.func.value)
                    require(isinstance(engine,ast.Call) and self.resolve(engine.func) == "sqlalchemy.create_engine")
                    require(not connect.args and not connect.keywords)
                    require(self.up[item] is self.up[self.up[call]])
                    typed = False
                    arg = None
            else:
                raise ValueError("receiver")
            if arg is not None:
                require(self.resolve(arg.annotation) in ("sqlalchemy.ext.asyncio.AsyncSession",
                        "sqlalchemy.ext.asyncio.AsyncConnection","sqlalchemy.orm.Session","sqlalchemy.engine.Connection"))
            if isinstance(stmt,ast.Name):
                definition, = self.defs[stmt.id]
                assignment = self.up[definition]
                require(self.up[assignment] is fn and assignment.lineno < call.lineno and
                        self.m._target(assignment) is definition)
                stmt = assignment.value
            require(isinstance(stmt,ast.Call) and self.resolve(stmt.func) in ("sqlalchemy.text","sqlalchemy.sql.text"))
            require(len(stmt.args) == 1 and not stmt.keywords)
            used.add(stmt)
            sql = constant(self.literal(stmt.args[0]),str)
            sql = re.sub(r"\A-- name: \w+ \\:one\r?\n", "", sql, flags=re.ASCII)
            sql = re.sub(r"^\s*SELECT\s+(?:1|\*)\s+FROM\s+", "SELECT column FROM ", sql, flags=re.I|re.ASCII)
            if self.m._SQL_OTHER.fullmatch(sql) and len(call.args) == 1:
                answers.append(False)
                continue
            require(self.m._SQL_QUERY.fullmatch(sql) and len(call.args) == 2)
            mapping = call.args[1]
            require(isinstance(mapping,ast.Dict))
            keys = [constant(k,str) for k in mapping.keys]
            require(len(keys)==len(set(keys)))
            for value in mapping.values:
                require(self.param(value,fn) is not arg)
            answers.append(set(keys)==set(re.findall(r":(\w+)",sql)))
        require(answers and set(self.direct("text")) == used)
        self.stores(stores)
        require(typed or not all(answers))
        return (all(answers),)


ROUTES = {"argon2id-params":"argon", "sqlalchemy-binds":"sql", "tls-client-verify":"tls"}


def collect(m, raw):
    if not 0 < len(raw) <= m.MAX_BYTES or m.POLICY not in ROUTES:
        return None
    try:
        return getattr(Inventory(m,raw),ROUTES[m.POLICY])()
    except (ValueError, TypeError, AttributeError, KeyError, IndexError, SyntaxError,
            SyntaxWarning, RecursionError, OverflowError, StopIteration):
        return None
