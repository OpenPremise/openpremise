"""Bounded static composition for StructuredV2 collectors.

Pass the complete declared slice of sibling files, its anchor path, and
the matching trusted ultra3c collector module. No imports from the slice,
filesystem searches or evaluation of supplied expressions. Every supplied
file must be accounted for. None means no observation, including when
the slice exceeds the grammar. This does not attest snapshot completeness.
"""
import ast
import json
import keyword
import re
import warnings


def _require(ok):
    if not ok:
        raise ValueError("outside project subset")


def _all(rows):
    _require(rows)
    return list(map(all, zip(*rows, strict=True)))


_PY = {"argon2id-params", "tls-client-verify", "sqlalchemy-binds"}
_TF = {"terraform-kms-state", "s3-public-block", "s3-tls-only", "aws-iam-read"}


def resolve(slug, target, files, collector):
    """Resolve an explicit project slice. Returns a full Bool vector or None."""
    try:
        _require(collector.KIND == slug + "-v2" and collector.POLICY == slug and type(target) is str)
        _require(type(files) is dict and 2 <= len(files) <= 32 and target in files)
        sources, total = {}, 0
        for path, raw in files.items():
            _require(type(path) is str and len(path) <= 256)
            _require(re.fullmatch(r"(?:[\w-][\w.-]*/){0,16}[\w-][\w.-]*", path, re.ASCII))
            _require(path.rpartition("/")[0] == target.rpartition("/")[0])
            _require(type(raw) is bytes and 0 < len(raw) <= 32768)
            total += len(raw)
            _require(total <= 262144)
            source = raw.decode("ascii").replace("\r\n", "\n")
            _require(re.fullmatch(r"[\t\n -~]+", source) and len(source.splitlines()) <= 512)
            sources[path.rpartition("/")[2]] = source
        _require(len({f.lower() for f in sources}) == len(files))
        anchor = target.rpartition("/")[2]
        ordered = dict(sorted(sources.items()))
        extensions = {f.rpartition(".")[2] for f in ordered}
        if extensions == {"tf", "tfbackend"} and slug == "terraform-kms-state":
            # An explicit target names exactly the selected -backend-config.
            # Never discover an unapplied backend configuration by proximity.
            _require(anchor.endswith(".s3.tfbackend"))
            suffix = "tf"
        else:
            suffix, = extensions
        if suffix == "py" and slug in _PY:
            checks = _Python(ordered, anchor[:-3], collector).project()
        elif suffix == "sql" and slug == "postgres-tenant-rls":
            checks = _sql(ordered, collector)
        elif suffix == "json" and slug == "aws-iam-read":
            checks = _iam_json(ordered, collector)
        elif suffix == "tf" and slug in _TF:
            checks = _terraform(ordered, anchor, collector)
        else:
            return None
        _require(len(checks) == len(collector.PREDICATES) > 0)
        _require(all(type(v) is bool for v in checks))
        return list(checks)
    except (ValueError, TypeError, KeyError, IndexError, AttributeError, SyntaxError,
            RecursionError, OverflowError, MemoryError, StopIteration):
        return None


# Only scalar bindings may cross module boundaries, plus explicitly registered
# handlers. Validate the original module before interpreting its registration.
_EXTERNAL = {"ssl", "socket", "argon2", "sqlalchemy", "fastapi", "flask", "starlette"}
_LIB = {"argon2": {"PasswordHasher", "Type"}, "argon2.low_level": {"Type"},
        "ssl": {"CERT_REQUIRED", "CERT_NONE", "CERT_OPTIONAL", "create_default_context"},
        "sqlalchemy": {"text"}, "sqlalchemy.sql": {"text"},
        "socket": {"socket", "create_connection"}}
_APP = {"fastapi": "FastAPI", "flask": "Flask"}


def _assignment(stmt):
    _require(type(stmt) is ast.Assign and len(stmt.targets) == 1)
    name, = stmt.targets
    _require(type(name) is ast.Name)
    return name.id


def _constant(node):
    return type(node) is ast.Constant and type(node.value) in (int, str, bool)


def _symbol(node, name):
    return type(node) is ast.Name and node.id == name


def _method(node, name, attr):
    return type(node) is ast.Attribute and _symbol(node.value, name) and node.attr == attr


def _parameters(fn, arity):
    a = fn.args
    _require(not (fn.returns or fn.type_params or a.posonlyargs or a.defaults or a.kwonlyargs
                  or a.vararg or a.kwarg) and len(a.args) == arity)
    _require(all(not x.annotation for x in a.args))
    return [x.arg for x in a.args]


def _middleware(dec, framework, app):
    if framework == "Flask":
        return _method(dec, app, "before_request")
    return (type(dec) is ast.Call and _method(dec.func, app, "middleware")
            and not dec.keywords and len(dec.args) == 1
            and _constant(dec.args[0]) and dec.args[0].value == "http")


class _Settings(ast.NodeTransformer):
    def __init__(self, modules, values):
        self.modules, self.values = modules, values
        self.used = set()
        self.budget = 32768

    def literal(self, name, value):
        self.used.add(name)
        self.budget -= len(repr(value.value))
        _require(self.budget >= 0)
        return ast.Constant(value.value)

    def visit_Name(self, node):
        _require(node.id not in self.modules)
        if node.id in self.values:
            _require(type(node.ctx) is ast.Load)
            return self.literal(node.id, self.values[node.id])
        return node

    def visit_Attribute(self, node):
        if type(node.value) is ast.Name and node.value.id in self.modules:
            _require(type(node.ctx) is ast.Load)
            return self.literal(node.value.id, self.modules[node.value.id][node.attr])
        return self.generic_visit(node)


class _Python:
    def __init__(self, sources, root, collector):
        self.root, self.c = root, collector
        self.body, self.read = {}, set()
        for path, source in sources.items():
            name = path[:-3]
            _require(name.isidentifier() and not keyword.iskeyword(name)
                     and name not in _EXTERNAL and not name.startswith("__"))
            _require(not re.search(r"coding[=:]", "\n".join(source.splitlines()[:2])))
            with warnings.catch_warnings():
                warnings.simplefilter("error", SyntaxWarning)
                try:
                    tree = ast.parse(source)
                    collector._stdlib_ast.validate_tree(tree, source)
                except SyntaxWarning:
                    raise ValueError("invalid declaration") from None
            _require(tree.body and sum(1 for _ in ast.walk(tree)) <= 10000)
            self.body[name] = tree.body

    def settings(self, module):
        _require(module != self.root)
        values = {}
        for stmt in self.body[module]:
            name = _assignment(stmt)
            _require(_constant(stmt.value) and name not in values and not name.startswith("__"))
            values[name] = stmt.value
        self.read.add(module)
        return values

    def imports(self, module):
        self.read.add(module)
        imports, handlers, modules, values = [], {}, {}, {}
        framework, bindings = None, set()
        body = self.body[module]
        for pos, stmt in enumerate(body):
            if type(stmt) not in (ast.ImportFrom, ast.Import):
                break
            _require(not getattr(stmt, "level", 0))
            namespace = getattr(stmt, "module", None)
            for item in stmt.names:
                name = item.asname or item.name
                _require(name.isidentifier() and name not in bindings and not name.startswith("__"))
                bindings.add(name)
                if namespace is None and item.name in self.body:
                    modules[name] = self.settings(item.name)
                elif namespace in self.body:
                    _require(namespace != module)
                    if all(type(x) is ast.Assign for x in self.body[namespace]):
                        values[name] = self.settings(namespace)[item.name]
                    else:
                        _require(module == self.root)
                        handlers[name] = (namespace, item.name)
                else:
                    _require(not item.asname)
                    if namespace in _APP:
                        _require(module == self.root and not framework and item.name == _APP[namespace])
                        framework = item.name
                    elif namespace == "starlette.middleware.base":
                        _require(module != self.root and item.name == "BaseHTTPMiddleware")
                    else:
                        _require((not namespace and name in _LIB) or name in _LIB.get(namespace, ()))
                        imports.append(ast.ImportFrom(namespace, [item], 0)
                                       if namespace else ast.Import([item]))
        else:
            raise ValueError("empty entry point")
        rest = ast.Module(body[pos:], [])
        for n in ast.walk(rest):
            _require(not isinstance(n, (ast.Import, ast.ImportFrom, ast.Global, ast.Nonlocal,
                                         ast.Delete, ast.Match, ast.NamedExpr, ast.AugAssign)))
            binding = self.c._binding(n)
            _require(not binding or binding not in bindings and not binding.startswith("__"))
        settings = _Settings(modules, values)
        settings.visit(rest)
        _require(settings.used == modules.keys() | values.keys())
        return imports, rest.body, handlers, framework

    def check(self, imports, body):
        normalized = ast.unparse(ast.fix_missing_locations(ast.Module(imports + body, [])))
        result = self.c.project(normalized.encode("ascii"))
        _require(result is not None)
        return result

    def handler(self, imports, fn, framework, is_class=False):
        if is_class:
            _require(type(fn) is ast.ClassDef and not fn.decorator_list and not fn.keywords
                     and not fn.type_params and framework == "FastAPI")
            base, = fn.bases
            _require(_symbol(base, "BaseHTTPMiddleware"))
            fn, = fn.body
            _require(fn.name == "dispatch")
        _require(not fn.decorator_list and len(fn.body) >= 2)
        work, last = fn.body[:-1], fn.body[-1]
        _require(type(last) is ast.Return)
        if framework == "FastAPI":
            _require(type(fn) is ast.AsyncFunctionDef)
            args = _parameters(fn, 3 if is_class else 2)
            request, call_next = args[-2:]
            _require(type(last.value) is ast.Await)
            call = last.value.value
            _require(type(call) is ast.Call and _symbol(call.func, call_next)
                     and not call.keywords and len(call.args) == 1 and _symbol(call.args[0], request))
            # Never remove a policy call or a reassignment of dispatch arguments.
            for stmt in work:
                for n in ast.walk(stmt):
                    _require(self.c._binding(n) not in args and not _symbol(n, call_next))
        else:
            _require(type(fn) is ast.FunctionDef and not _parameters(fn, 0))
            _require(last.value is None or type(last.value) is ast.Constant and last.value.value is None)
        _require(all(type(stmt) in (ast.Assign, ast.Expr) for stmt in work))
        fn.body = work
        return self.check(imports, [fn])

    def project(self):
        imports, stmts, handlers, framework = self.imports(self.root)
        if framework is None:
            _require(not handlers)
            rows = [self.check(imports, stmts)]
        else:
            is_factory = len(stmts) == 1 and type(stmts[0]) is ast.FunctionDef
            if is_factory:
                fn = stmts[0]
                _require(not _parameters(fn, 0) and not fn.decorator_list)
                stmts = fn.body
            app = _assignment(stmts[0])
            _require(app not in handlers and not app.startswith("__"))
            init = stmts[0].value
            _require(type(init) is ast.Call and _symbol(init.func, framework) and not init.keywords)
            if framework == "Flask":
                mod, = init.args
                _require(_symbol(mod, "__name__"))
            else:
                _require(not init.args)
            if is_factory:
                _require(type(stmts[-1]) is ast.Return and _symbol(stmts[-1].value, app))
                stmts = stmts[:-1]
            rows, names = [], set()
            for stmt in stmts[1:]:
                if type(stmt) in (ast.AsyncFunctionDef, ast.FunctionDef):
                    dec, = stmt.decorator_list
                    _require(_middleware(dec, framework, app) and stmt.name not in names | {app})
                    stmt.decorator_list = []
                    rows.append(self.handler(imports, stmt, framework))
                    names.add(stmt.name)
                else:
                    _require(type(stmt) is ast.Expr and type(stmt.value) is ast.Call)
                    call = stmt.value
                    ref, = call.args
                    _require(not call.keywords and type(ref) is ast.Name)
                    is_class = framework == "FastAPI" and _method(call.func, app, "add_middleware")
                    _require(is_class or _middleware(call.func, framework, app))
                    module, name = handlers.pop(ref.id)
                    local, declarations, _, _ = self.imports(module)
                    fn, = declarations
                    _require(fn.name == name)
                    if is_class:
                        _require(any(type(x) is ast.ImportFrom and x.module == "starlette.middleware.base"
                                     for x in self.body[module]))
                    rows.append(self.handler(local, fn, framework, is_class))
            _require(not handlers)
        _require(self.read == self.body.keys())
        return _all(rows)


def _create_table(tokens, c):
    """Small non-procedural schema prefix, without defaults or expressions."""
    schema = c._Migration(" ".join(tokens))
    schema.take("create", "table")
    schema.table()
    schema.take("(")
    columns, primary = {}, False
    while True:
        name = schema.identifier()
        _require(name not in columns)
        kind = schema.t
        _require(kind in {"uuid", "integer", "bigint", "text", "boolean"})
        schema.take(kind)
        columns[name] = kind
        if schema.accept("not"):
            schema.take("null")
        if schema.accept("primary"):
            _require(not primary)
            primary = True
            schema.take("key")
        if not schema.accept(","):
            break
    schema.take(")", ";")
    _require(not schema.t and columns["tenant_id"] == "uuid")
    return schema.current


def _sql(files, c):
    # Every file is independently tokenized, closed at a statement boundary
    # and stripped of at most one matched transaction wrapper. Nobody may
    # finish a dangling statement or open transaction in a different file.
    seen, created, statements, exact = set(), set(), [], True
    for path, source in files.items():
        _require(not re.search(r"(?i)(?:^|[._-])(down|rollback|undo|revert)(?:[._-]|$)|^u\d", path))
        # Tool-specific direction markers are not SQL and would disappear
        # in the lexer. Accept ordinary comments, refuse migration directives.
        _require(not re.search(r"(?i)\b(?:down|rollback|undo|revert|goose|migrate|liquibase)\b", source))
        version = re.match(r"\d+", path)
        if version:
            number = int(version[0])
            _require(number not in seen)
            seen.add(number)
        tokens = list(c._pg_tokens(source))[:-1]
        if tokens[:2] == ["begin", ";"]:
            _require(tokens[-2:] == ["commit", ";"])
            tokens = tokens[2:-2]
        _require(tokens and tokens[-1] == ";")
        current = []
        for t in tokens:
            current.append(t)
            if t == ";":
                if current[:2] == ["create", "table"]:
                    name = _create_table(current, c)
                    _require(not statements and name not in created)
                    created.add(name)
                    current = []
                    continue
                _require(current[:2] in (["alter", "table"], ["create", "policy"]))
                if current[:2] == ["create", "policy"] and "using" in current and "with" in current:
                    i, j = current.index("using"), current.index("with")
                    exact &= current[i + 1:j] == current[j + 2:-1]
                statements.append(" ".join(current))
                current = []
    parser = c._Migration("\n".join(statements))
    checks = parser.project()
    _require(not created or created == parser.tables.keys())
    # Do not conflate unqualified names with qualified relations or assume
    # a search_path. Refuse apparent matches with different setting options.
    _require(len({len(parts) for parts in parser.tables}) == 1 and (not all(checks) or exact))
    return checks


def _iam_json(files, c):
    # Check the union of *written* Statements. Do not merge independently
    # scored policies, because hasAllow is existential and the rest universal.
    statements = []
    for source in files.values():
        _require(source.lstrip().startswith("{"))
        for st, _, _ in c._allows(source):
            statements.append(st)
    return c.parse_aws_iam_read(json.dumps({"Statement": statements}))


# Terraform. Segment complete token streams, including comments and quoted
# text, before substitution. Never interpolate inside literal strings.
def _blocks(source, c):
    _require(not re.search(r"=(?:\s+=|\s*(?:/\*|//|#))", source))
    # Extend only the object separator token for literal provider tags.
    # The ordinary reader still parses every policy-bearing block.
    lexer = re.compile(c._HCL_TOKEN.pattern + "|:", c._HCL_TOKEN.flags)
    tokens, pos = [], 0
    while pos < len(source):
        token = lexer.match(source, pos)
        _require(token)
        pos = token.end()
        item = token.group()
        if item[0] not in " \t#/":
            tokens.append(item)
    depth, current = 0, []
    for t in tokens + ["\n"]:
        if t == "\n" and not depth:
            if current:
                _require(current[-1] == "}")
                yield current
                current = []
            continue
        if t == "{":
            _require(depth or "}" not in current)
            depth += 1
            _require(depth <= 16)
        if t == "}":
            depth -= 1
            _require(depth >= 0)
        current.append(t)
    _require(not depth and not current)


_NAME = r"[a-zA-Z_][\w-]*"
_REF = rf"(?:var|local)\.{_NAME}"


def _literal(token):
    return token in ("true", "false") or re.fullmatch(r'"[^"$%\\{}\n]+"', token)


def _attributes(tokens, with_validation=False):
    # locals, variable declarations, or one of the two strict supporting
    # resource shapes below. Multi-attribute blocks must be multiline.
    _require(tokens[0] == "{" and tokens[-1] == "}")
    body = tokens[1:-1]
    inline = not body or body[0] != "\n"
    if inline:
        _require(len(body) == 3)
    attrs = {}
    pos = 0
    while pos < len(body):
        if body[pos] == "\n":
            pos += 1
            continue
        name = body[pos]
        _require(name not in attrs and re.fullmatch(_NAME, name))
        if with_validation and name == "validation":
            end = body.index("}", pos + 1)
            test = [x for x in body[pos + 1:end + 1] if x != "\n"]
            _require(test[:3] == ["{", "condition", "="] and test[4:6] == ["=", "="]
                     and test[7:9] == ["error_message", "="] and len(test) == 11)
            _require(test[9].startswith('"') and _literal(test[9]))
            _require(body[pos + 2] == "\n" and body[end - 1] == "\n")
            _require(body[body.index("error_message", pos + 2) - 1] == "\n")
            attrs[name] = test[3], test[6]
            pos = end + 1
        else:
            _require(body[pos + 1] == "=")
            attrs[name] = body[pos + 2]
            pos += 3
        _require(inline or body[pos] == "\n")
    _require(attrs)
    return attrs


def _definitions(block, definitions):
    if block[0] == "variable":
        _require(re.fullmatch(rf'"{_NAME}"', block[1]))
        name = "var." + block[1][1:-1]
        attrs = _attributes(block[2:], True)
        _require(attrs.keys() <= {"default", "type", "description", "validation"})
        value = attrs["default"]
        _require(_literal(value))
        kind = "string" if value.startswith('"') else "bool"
        _require(attrs.get("type", kind) == kind)
        if "description" in attrs:
            _require(attrs["description"].startswith('"') and _literal(attrs["description"]))
        _require(name not in definitions)
        # An ordinary default does not prove the variable's value. Only a
        # type-matched singleton validation constraint can discharge a use.
        if "validation" in attrs:
            _require(attrs["validation"] == (name, value) and "type" in attrs)
            definitions[name] = value
        else:
            definitions[name] = None
    else:
        for attr, value in _attributes(block[1:]).items():
            name = "local." + attr
            _require(name not in definitions and (_literal(value) or re.fullmatch(_REF, value)))
            definitions[name] = value


def _substitute(blocks, definitions):
    def resolve(name):
        seen = set()
        while re.fullmatch(_REF, name):
            _require(name not in seen and len(seen) <= 32)
            seen.add(name)
            name = definitions[name]
            _require(name is not None)
        return name

    for name in definitions:
        if name.startswith("local."):
            resolve(name)
    budget = 262144
    for block in blocks:
        for i, t in enumerate(block):
            if re.fullmatch(_REF, t):
                # Backend configuration cannot depend on named values.
                _require(block[0] != "terraform" and i and block[i - 1] in ("=", "[", ","))
                block[i] = resolve(t)
            budget -= len(block[i]) + 1
            _require(budget >= 0)


def _render(blocks):
    return "\n".join(" ".join(b) for b in blocks)


def _sources(block):
    # A single explicit list of document references at the beginning of a
    # policy. Merges with overrides or computed sources are not supported.
    _require(block[3] == "{")
    i = 4
    while block[i] == "\n":
        i += 1
    if block[i] != "source_policy_documents":
        return [], block
    _require(i > 4 and block[i + 1:i + 3] == ["=", "["])
    end = block.index("]", i + 3)
    _require(block[end + 1] == "\n")
    items = [t for t in block[i + 3:end] if t != "\n"]
    _require(items and all(t == "," for t in items[1 : : 2]))
    links = []
    for ref in items[ : : 2]:
        m = re.fullmatch(rf"data\.aws_iam_policy_document\.({_NAME})\.json", ref)
        _require(m)
        links.append(m[1])
    rest = block[:i] + block[end + 1:]
    return links, rest if "statement" in rest else _empty_doc(rest)


def _empty_doc(block):
    _require([t for t in block[4:] if t != "\n"] == ["}"])
    return None


def _tf_iam(blocks, c):
    docs, attachments, edges, referenced = {}, {}, {}, set()
    for block in blocks:
        if block[:2] == ["resource", '"aws_iam_policy"']:
            _require(re.fullmatch(rf'"{_NAME}"', block[2]) and block[2] not in attachments)
            attrs = _attributes(block[3:])
            _require(attrs.keys() == {"name", "policy"} and re.fullmatch(r'"[\w+=,.@-]+"', attrs["name"]))
            ref = re.fullmatch(rf"data\.aws_iam_policy_document\.({_NAME})\.json", attrs["policy"])
            _require(ref)
            attachments[block[2]] = ref[1]
        else:
            _require(block[:2] == ["data", '"aws_iam_policy_document"'])
            _require(re.fullmatch(rf'"{_NAME}"', block[2]))
            name = block[2][1:-1]
            _require(name not in edges)
            children, rest = _sources(block)
            for child in children:
                _require(child not in referenced)
                referenced.add(child)
            edges[name] = children
            if rest:
                doc, = c._policies(_render([rest]))
                docs[name] = json.dumps(doc)
    roots = edges.keys() - referenced
    _require(roots and (not attachments or set(attachments.values()) == roots))
    visited = set()
    todo = sorted(roots)
    while todo:
        name = todo.pop()
        _require(name not in visited)
        visited.add(name)
        todo.extend(edges[name])
    _require(visited == edges.keys())
    # Source edges form a forest. No statement can be replaced because the
    # aggregate reader rejects duplicate Sids over the entire slice.
    return _iam_json(docs, c)


def _provider(block, c):
    """AWS provider region and optional static default_tags map."""
    _require(block[1:3] == ['"aws"', "{"])
    if "default_tags" in block:
        start = block.index("default_tags")
        _require(block[start - 1] == "\n")
        _require(block[start:start + 6] == ["default_tags", "{", "\n", "tags", "=", "{"])
        end = block.index("}", start + 6)
        fields = block[start + 6:end]
        _require(fields and block[end:end + 4] == ["}", "\n", "}", "\n"])
        pos, keys = 0, set()
        while pos < len(fields):
            if fields[pos] == "\n":
                pos += 1
                continue
            name, sep, value = fields[pos:pos + 3]
            _require(re.fullmatch(rf'"{_NAME}"|{_NAME}', name) and name.strip('"') not in keys)
            _require(sep in ("=", ":") and value.startswith('"') and _literal(value))
            keys.add(name.strip('"'))
            pos += 3
            if pos < len(fields):
                _require(fields[pos] in (",", "\n"))
                pos += 1
        _require(keys)
        block = block[:start] + block[end + 3:]
    label, = c._hcl(_render([block])).items()
    c._infra(label[0], *label[1])


def _kms(blocks, c, partial):
    configs, buckets, encryption, labels = [], {}, [], set()
    version = None
    for block in blocks:
        if block[0] == "provider":
            _require("provider" not in labels)
            labels.add("provider")
            _provider(block, c)
            continue
        if block[0] == "terraform":
            if "backend" in block:
                configs.append(block)
            else:
                _require("requirements" not in labels)
                labels.add("requirements")
                attrs, nested = c._hcl(_render([block]))[("terraform",)]
                if "required_version" in attrs:
                    version = c._str(attrs.pop("required_version"), r"[<>=!~\d., ]+")
                _require(not attrs and (nested or version))
                if nested:
                    c._infra(("terraform",), attrs, nested)
            continue
        _require(block[0] == "resource" and re.fullmatch(rf'"{_NAME}"', block[2]))
        label = block[2][1:-1]
        key = (block[1], label)
        _require(key not in labels)
        labels.add(key)
        if block[1] == '"aws_s3_bucket"':
            attrs = _attributes(block[3:])
            _require(attrs.keys() == {"bucket"} and attrs["bucket"].startswith('"'))
            buckets[label] = c._bucket(attrs["bucket"][1:-1])
        else:
            _require(block[1] == '"aws_s3_bucket_server_side_encryption_configuration"')
            # One unconditional rule, a literal bucket or a single local
            # bucket resource, and one explicit regional CMK. Reject other
            # shapes instead of treating encryption at rest as backend proof.
            body = re.fullmatch(
                r'\{ *\n[ \n]*bucket = ("[^"\n]+"|aws_s3_bucket\.[\w-]+\.(?:id|bucket)) *\n'
                r'[ \n]*rule \{ *\n[ \n]*apply_server_side_encryption_by_default \{ *\n'
                r'[ \n]*sse_algorithm = "aws:kms" *\n[ \n]*kms_master_key_id = "([^"\n]+)" *\n'
                r'[ \n]*\} *\n[ \n]*\} *\n[ \n]*\}', " ".join(block[3:]))
            _require(body)
            encryption.append(body.groups())
    config, = configs
    s = _render([config])
    parsed = c._hcl(s)
    config, children = parsed[("terraform",)]
    attrs, nested = children[("backend", "s3")]
    _require(len(parsed) == len(children) == 1 and not nested)
    _require(version is None or "required_version" not in config)
    if partial:
        _require(config.keys() <= {"required_version"})
        _require(attrs.keys().isdisjoint(partial))
        attrs.update(partial)
        s = json.dumps({"terraform": {**config, "backend": {"s3": attrs}}})
    checks = c.parse_terraform_kms_state(s)
    _require(len(encryption) <= 1 and len(buckets) <= 1 and (not buckets or encryption))
    for bucket, arn in encryption:
        if bucket.startswith('"'):
            _require(not buckets)
            name = bucket[1:-1]
        else:
            name = buckets[bucket.split(".")[1]]
        _require(name == attrs["bucket"] and arn == attrs["kms_key_id"])
    return checks


def _terraform(files, anchor, c):
    definitions, blocks, partial = {}, [], {}
    for filename, source in files.items():
        _require(not re.search(r"(?:^|_)override\.tf$", filename, re.I))
        if filename.endswith(".tfbackend"):
            _require(filename == anchor and filename.endswith(".s3.tfbackend"))
            tokens = list(c._hcl_tokens(source))[:-1]
            attrs = _attributes(["{", "\n", *tokens, "\n", "}"])
            _require(all(_literal(t) for t in attrs.values()))
            partial = {k: json.loads(t) for k, t in attrs.items()}
            continue
        unit = list(_blocks(source, c))
        _require(unit)
        declarations = 0
        for block in unit:
            if block[0] in ("variable", "locals"):
                _definitions(block, definitions)
            else:
                blocks.append(block)
                declarations += 1
        _require(filename != anchor or declarations)
    _substitute(blocks, definitions)
    if c.POLICY == "terraform-kms-state":
        return _kms(blocks, c, partial)
    if c.POLICY == "aws-iam-read":
        return _tf_iam(blocks, c)
    if c.POLICY == "s3-public-block":
        return c.parse_s3_public_block(_render(blocks))
    return c.parse_s3_tls_only(_render(blocks))
