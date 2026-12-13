"""Additional full-file projections. Never supplies an affirmative verdict.

These are properties of written declarations. Resolve the shape of every
relevant site. Do not evaluate an argument to decide whether it is literal.
"""
import ast
import io
import tokenize
import json
import re
import warnings


def need(condition):
    if not condition:
        raise ValueError("unresolved declaration")


def name(node):
    if isinstance(node, ast.Name):
        return node.id
    if isinstance(node, ast.Attribute):
        return name(node.value) + "." + node.attr
    return "?"


class Sites:
    def __init__(self, m, src):
        encoding, _ = tokenize.detect_encoding(io.BytesIO(src.encode('utf8')).readline)
        need(encoding == 'utf-8')
        with warnings.catch_warnings():
            warnings.simplefilter("ignore")
            self.tree = ast.parse(src)
            m._stdlib_ast.validate_tree(self.tree, src)
        self.nodes = list(ast.walk(self.tree))
        self.up = {c: n for n in self.nodes for c in ast.iter_child_nodes(n)}
        self.calls = [x for x in self.nodes if isinstance(x, ast.Call)]
        self.assign = {}
        for n in self.nodes:
            if isinstance(n, ast.Assign) and len(n.targets) == 1 and isinstance(n.targets[0], ast.Name):
                self.assign.setdefault(n.targets[0].id, []).append(n.value)
            if isinstance(n, ast.ImportFrom):
                need(n.module != "importlib" and all(a.name != "*" for a in n.names))
            if isinstance(n, ast.Import):
                need(all(a.name.split('.')[0] != 'importlib' for a in n.names))
        for c in self.calls:
            need(name(c.func).split('.')[-1] not in ('exec','eval','__import__','import_module'))
            if name(c.func).split('.')[-1]=='setattr':
                need(c.args and name(c.args[0]) not in ('ssl','argon2','sqlalchemy'))
                for arg in c.args[:2]:
                    if isinstance(arg,ast.Constant) and isinstance(arg.value,str):
                        need(arg.value.split('.')[-1] not in ('PasswordHasher','text','create_default_context','check_hostname','verify_mode'))

    def enclosing(self, node):
        while node in self.up:
            node = self.up[node]
            yield node

    def owner(self, node):
        return next(n for n in self.enclosing(node) if isinstance(n, (
            ast.Module, ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef, ast.Lambda)))

    def imported(self, call, path):
        parts = path.split(".")
        key = parts[0]
        hits = []
        for n in self.nodes:
            if isinstance(n, (ast.Import, ast.ImportFrom)):
                for a in n.names:
                    if (a.asname or a.name.split('.')[0]) == key:
                        need(not getattr(n,'level',0))
                        hits.append((n, (n.module+'.' if isinstance(n,ast.ImportFrom) else '') + a.name))
            if isinstance(n, ast.Name) and not isinstance(n.ctx, ast.Load):
                need(n.id != key)
            if isinstance(n, ast.Attribute) and not isinstance(n.ctx, ast.Load):
                need(name(n) != path)
            if isinstance(n, ast.arg):
                need(n.arg != key)
            if isinstance(n, (ast.FunctionDef,ast.AsyncFunctionDef,ast.ClassDef,ast.ExceptHandler)):
                need(n.name != key)
        (decl, base), = hits
        need(self.up[decl] in (self.tree,self.owner(call)) and decl.lineno < call.lineno)
        return '.'.join([base]+parts[1:])

    def value(self, n):
        if isinstance(n, ast.Name):
            choices = self.assign[n.id]
            local = [v for v in choices if self.owner(v) is self.owner(n)]
            v, = local or choices
            need(v.lineno < n.lineno and self.owner(v) in (self.tree,self.owner(n)))
            return v
        return n

    def argon(self):
        # Each aggregate flag needs either all known passes, a written
        # omission or an out-of-range literal. Never default unknown values.
        fields = "time_cost memory_cost parallelism hash_len salt_len encoding type".split()
        missing = set()
        known = set()
        unknown = set()
        for c in self.calls:
            path = name(c.func)
            if path.split('.')[-1] != 'PasswordHasher':
                continue
            need(self.imported(c,path) == 'argon2.PasswordHasher')
            need(len(c.args)<=len(fields) and not any(isinstance(a,ast.Starred) for a in c.args))
            keys = fields[:len(c.args)] + [k.arg for k in c.keywords]
            need(len(keys)==len(set(keys)) and set(keys)<=set(fields))
            missing.update(set(fields)-set(keys))
            limits = [(3,6),(65536,262144),(1,4),(32,64),(16,32)]
            for key,value in zip(keys,c.args+[k.value for k in c.keywords],strict=True):
                i = fields.index(key)
                if i<len(limits) and isinstance(value,ast.Constant) and type(value.value) is int:
                    lo,hi = limits[i]
                    known.add(key)
                    if not lo<=value.value<=hi:
                        missing.add(key)
                elif i<len(limits):
                    unknown.add(key)
        required = set(fields)-{'encoding'}
        need('type' in missing and not (unknown-missing) and required <= missing|known)
        return tuple(f not in missing for f in ['type'] + fields[:5])

    def binds(self):
        failed = False
        for c in self.calls:
            if not isinstance(c.func,ast.Attribute) or c.func.attr != 'execute':
                continue
            conn = name(c.func.value)
            need(conn.isidentifier() and len(c.args) in (1,2) and not c.keywords)
            fn = self.owner(c)
            params = {p.arg for p in fn.args.posonlyargs+fn.args.args+fn.args.kwonlyargs} if hasattr(fn,'args') else set()
            opened = [w.context_expr for a in self.enclosing(c) if isinstance(a,(ast.With,ast.AsyncWith))
                      for w in a.items if name(w.optional_vars)==conn]
            if opened:
                value, = opened
                need((isinstance(value,ast.Call) and isinstance(value.func,ast.Attribute)
                      and value.func.attr in ('connect','begin') and not value.args and not value.keywords)
                     or (isinstance(value,ast.Attribute) and value.attr=='session'))
            else:
                need(conn in params and any(p.arg==conn and name(p.annotation) in ('Connection','AsyncConnection')
                                            for p in fn.args.args))
            text = c.args[0]
            need(isinstance(text,ast.Call) and len(text.args)==1 and not text.keywords)
            need(self.imported(c,name(text.func)) in ('sqlalchemy.text','sqlalchemy.sql.text'))
            expr = self.value(text.args[0])
            if isinstance(expr,ast.JoinedStr):
                expr = expr.values[0]
            elif isinstance(expr,ast.BinOp) and isinstance(expr.op,ast.Mod):
                expr = expr.left
            need(isinstance(expr,ast.Constant) and isinstance(expr.value,str))
            verb = expr.value.lstrip().split()[0].upper()
            need(verb in ('CREATE','ALTER','INSERT','UPDATE','DELETE','DROP','GRANT','REVOKE','SELECT'))
            if len(c.args)==1 or verb!='SELECT':
                failed = True
            else:
                mapping = c.args[1]
                need(isinstance(mapping,ast.Dict) and all(isinstance(k,ast.Constant) for k in mapping.keys))
                failed |= any(name(v) not in params for v in mapping.values)
        need(failed)
        return (False,)

    def tls(self):
        # Exact client producer, optional return and one positional forwarding edge.
        clients, servers = [], set()
        explicit_client = False
        for c in self.calls:
            if name(c.func)=='ssl.SSLContext':
                need(self.imported(c,'ssl')=='ssl' and not c.keywords)
                protocol, = c.args
                if name(protocol)=='ssl.PROTOCOL_TLS_CLIENT':
                    clients.append(c)
                    explicit_client = True
                else:
                    need(name(protocol)=='ssl.PROTOCOL_TLS_SERVER')
                    target, = self.up[c].targets
                    servers.add(name(target))
            if name(c.func) == 'ssl.create_default_context':
                need(self.imported(c,'ssl')=='ssl' and not c.args)
                for k in c.keywords:
                    need(k.arg in ('cafile','purpose') and (k.arg!='purpose' or name(k.value)=='ssl.Purpose.SERVER_AUTH'))
                clients.append(c)
        source, = clients
        assign = self.up[source]
        need(isinstance(assign,ast.Assign))
        target, = assign.targets
        key = name(target)
        need(key.isidentifier() and self.assign[key]==[source])
        wraps = [c for c in self.calls if isinstance(c.func,ast.Attribute) and c.func.attr=='wrap_socket'
                 and not any(k.arg=='server_side' and isinstance(k.value,ast.Constant)
                             and k.value.value is True for k in c.keywords)]
        wrap, = wraps
        var = name(wrap.func.value)
        if var != key:
            factory, = [n for n in self.nodes if isinstance(n,ast.Return) and name(n.value)==key]
            owner = self.owner(factory)
            need(owner is self.owner(source))
            result, = [c for c in self.calls if name(c.func)==owner.name]
            fn = self.owner(wrap)
            invoke, = [c for c in self.calls if name(c.func)==fn.name]
            i = [a.arg for a in fn.args.args].index(var)
            need(self.value(invoke.args[i]) is result and result.lineno < invoke.lineno)
        else:
            need(self.owner(wrap) is self.owner(source) and source.lineno<wrap.lineno)
        need(not servers.intersection({key,var}))
        disabled = set()
        for a in self.nodes:
            if isinstance(a,ast.Name) and a.id in (key,var) and isinstance(a.ctx,ast.Load):
                need(isinstance(self.up[a],(ast.Attribute,ast.Return)) or (var!=key and self.up[a] is invoke))
            if not isinstance(a,ast.Attribute) or a.attr not in ('check_hostname','verify_mode'):
                continue
            if name(a.value) in servers:
                continue
            need(explicit_client and name(a.value)==key and isinstance(a.ctx,ast.Store))
            line = self.up[a]
            need(self.up[line] is self.up[assign] and source.lineno<line.lineno<wrap.lineno)
            if a.attr=='check_hostname':
                need(isinstance(line.value,ast.Constant) and line.value.value is False)
            else:
                need(name(line.value)=='ssl.CERT_NONE')
            disabled.add(a.attr)
        need(not explicit_client or len(disabled)==2)
        need(len(wrap.args)==1 and [k.arg for k in wrap.keywords]==['server_hostname'])
        host = self.value(wrap.keywords[0].value)
        need(isinstance(host,ast.Constant) and type(host.value) is str)
        labels = host.value.split('.')
        need(len(host.value)<=253 and all(re.fullmatch(r'[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?',s) for s in labels))
        return False, False, len(labels)>1 and not labels[-1].isdigit()


def cloud(s, slug, m):
    if slug=='aws-iam-read':
        doc = json.loads(s,object_pairs_hook=m._pairs,parse_constant=lambda _:need(False))
        m._fields(doc,'Version Statement')
        need(doc['Version']=='2012-10-17')
        allowed = []
        for st in m._list(doc['Statement']):
            m._fields(st,'Effect Resource','Action NotAction Sid')
            need(st['Effect'] in ('Allow','Deny'))
            key, = st.keys() & {'Action','NotAction'}
            actions = st[key]
            resources = st['Resource']
            if isinstance(actions,str):
                actions = [actions]
            if isinstance(resources,str):
                resources = [resources]
            for a in m._list(actions):
                m._str(a,r'(?:\*|s3:[A-Za-z*]+)')
            for r in m._list(resources):
                need(re.fullmatch(r'arn:aws:s3:::[a-z0-9.-]+/(?:[A-Za-z0-9_./*-]|\$\{aws:username\})+',r))
            if st['Effect']=='Allow':
                need(key=='Action')
                allowed.append((actions,resources))
        need(any('*' in a for actions,_ in allowed for a in actions))
        need(any('*' in r for _,resources in allowed for r in resources))
        return True, False, False
    if slug=='s3-public-block':
        if s.lstrip().startswith('{'):
            buckets = []
            for _,kind,props in m._cf(m.strict_json(s)):
                need(kind=='AWS::S3::Bucket')
                m._fields(props,'BucketName','AccessControl LoggingConfiguration BucketEncryption')
                need(set(props)-{'BucketName'})
                buckets.append(m._bucket(props['BucketName']))
            need(buckets and len(buckets)==len(set(buckets)))
            return (False,)*4
        # Missing account flags and explicit false bucket flags fail
        # independently. Do not resolve a dangling ref to an invented name.
        account = bucket = False
        keys = ('block_public_acls','ignore_public_acls','block_public_policy','restrict_public_buckets')
        for label,(attrs,children) in m._hcl(s).items():
            need(label[0]=='resource' and not children)
            if label[1]=='aws_s3_account_public_access_block':
                m._fields(attrs,'account_id')
                m._str(attrs['account_id'],r'\d{12}')
                account = True
            else:
                need(label[1]=='aws_s3_bucket_public_access_block')
                ref = attrs.pop('bucket')
                need(isinstance(ref,tuple) and ref[0]=='bucket' and set(attrs)==set(keys))
                need(not any(m._flags(attrs,keys)))
                bucket = True
        need(account and bucket)
        return (False,)*4
    if slug=='s3-tls-only':
        if s.lstrip().startswith('{'):
            named, linked = {}, {}
            for logical,kind,props in m._cf(m.strict_json(s)):
                if kind=='AWS::S3::Bucket':
                    m._fields(props,'BucketName','AccessControl LoggingConfiguration BucketEncryption')
                    named[logical] = m._bucket(props['BucketName'])
                else:
                    need(kind=='AWS::S3::BucketPolicy')
                    m._fields(props,'Bucket PolicyDocument')
                    key = m._fields(props['Bucket'],'Ref')['Ref']
                    need(key not in linked)
                    linked[key] = props['PolicyDocument']
            need(named and named.keys()==linked.keys() and len(set(named.values()))==len(named))
            for key,doc in linked.items():
                m._fields(doc,'Statement','Version Id')
                for st in m._list(doc['Statement']):
                    m._fields(st,'Principal Action Effect Resource','Condition Sid')
                    need(st['Effect'] in ('Allow','Deny'))
                    need(st['Resource']=='arn:aws:s3:::'+named[key]+'/*')
                    # Object-only resources cannot cover the bucket ARN.
            return (False,)
        resources = m._hcl(s)
        need(len(resources)==2)
        (label,(attrs,children)),(pol,(binding,inner)) = resources.items()
        need(label[:2]==('resource','aws_s3_bucket') and not children and not inner)
        m._bucket(m._fields(attrs,'bucket')['bucket'])
        need(pol[:2]==('resource','aws_s3_bucket_policy'))
        m._fields(binding,'bucket policy')
        need(binding['bucket']==('bucket',label[2]))
        doc = m._fields(binding['policy'],'Version Statement','Id')
        need(doc['Version']=='2012-10-17')
        for st in m._list(doc['Statement']):
            m._fields(st,'Effect Action Principal Resource Condition','Sid')
            need(st['Effect']=='Deny' and st['Action']=='s3:*' and st['Principal']=='*')
            need(st['Condition']=={'Bool':{'aws:SecureTransport':'false'}})
            for resource in m._list(st['Resource']):
                # A bare traversal inside a JSON string is not interpolation.
                need(re.fullmatch(r'aws_s3_bucket\.[\w-]+\.arn(?:/\*)?',resource))
        return (False,)


def migration(s):
    # Allow a guarded, literal CREATE ROLE block only. Tokenize before
    # splitting so quoted comments, DDL text and delimiters cannot count.
    s = re.sub(r"(?is)\bdo\s+\$\$\s*begin\s+if\s+not\s+exists\s*\(\s*select\s+1\s+from\s+pg_roles\s+where\s+rolname\s*=\s*'\w+'\s*\)\s+then\s+create\s+role\s+\w+(?:\s+no\w+)+;\s*end\s+if;\s*end\s*\$\$;",' ',s)
    lexer = re.compile(r"""--[^\n]*|'(?:[^'\\]|'')*'|"[\w-]+"|[A-Za-z_]\w*|\d+|::|<>|[=().,;]|\s+""",re.ASCII)
    statements, tokens, depth, pos = [], [], 0, 0
    while pos<len(s):
        match = lexer.match(s,pos)
        need(match)
        pos = match.end()
        token = match[0]
        if token.isspace() or token.startswith('--'):
            continue
        if token==';':
            need(tokens and depth==0)
            statements.append(tokens)
            tokens = []
            continue
        depth += (token=='(')-(token==')')
        need(0<=depth<=48)
        tokens.append(token if token.startswith(('"',"'")) else token.lower())
    need(not tokens)
    tables = {}
    public = False
    def table(row):
        key = row.pop(0)
        if row[:1]==['.']:
            row.pop(0)
            key += '.'+row.pop(0)
        elif public:
            key = 'public.'+key
        need(re.fullmatch(r'\w+(?:\.\w+)?',key))
        return tables.setdefault(key,dict(flags=set(),policies={}))
    for row in statements:
        op = ' '.join(row[:2])
        tail = row[2:]
        if op=='set search_path':
            need(not tables and tail==['=','public'])
            public = True
        elif op=='create table':
            if tail[:3]==['if','not','exists']:
                del tail[:3]
            table(tail)
            need(tail[0]=='(' and tail[-1]==')')
        elif op=='alter table':
            obj = table(tail)
            need(tail[0] in ('enable','force') and tail[1:]==['row','level','security'])
            obj['flags'].add(tail[0])
        elif op in ('drop policy','create policy'):
            if op=='drop policy':
                need(tail[:2]==['if','exists'])
                del tail[:2]
            key = tail.pop(0)
            need(tail.pop(0)=='on')
            policies = table(tail)['policies']
            need(key not in policies)
            if op=='create policy':
                need('using' in tail or 'check' in tail)
                policies[key] = tail
            else:
                need(not tail)
        else:
            need(op in ('create index','create extension') or row[0] in ('grant','revoke'))
    need(tables)
    rows = []
    for obj in tables.values():
        policies = list(obj['policies'].values())
        # Zero policies lacks the required USING and CHECK. For multiple
        # policies require at least one that cannot meet either equality.
        need(not policies or (len(policies)>1 and all('uuid' not in p for p in policies)))
        rows.append(('enable' in obj['flags'],'force' in obj['flags'],False,False,False))
    return tuple(map(all,zip(*rows)))


def refute(m, raw):
    try:
        need(0<len(raw)<=32768)
        s = raw.decode('utf8').replace('\r\n','\n')
        need(len(s.splitlines())<=512 and not re.search(r'[\x00-\x08\x0b-\x1f\x7f]',s))
        slug = m.POLICY
        methods = {'argon2id-params':'argon','sqlalchemy-binds':'binds','tls-client-verify':'tls'}
        if slug in methods:
            checks = getattr(Sites(m, s),methods[slug])()
        elif slug=='postgres-tenant-rls':
            checks = migration(s)
        elif slug in ('s3-public-block','s3-tls-only','aws-iam-read'):
            checks = cloud(s,slug,m)
        else:
            return None
        need(checks and len(checks)==len(m.PREDICATES) and all(type(x) is bool for x in checks) and not all(checks))
        return checks
    except (ValueError,TypeError,KeyError,IndexError,AttributeError,SyntaxError,RecursionError,OverflowError,StopIteration):
        return None
