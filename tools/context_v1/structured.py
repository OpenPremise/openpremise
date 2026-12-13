"""Additional single-file declarations for the opt-in context reader.

m is the original trusted collector for one profile. Never execute input.
The caller first attempts the pinned reader and the earlier refutation route.
"""
import json
import re


def need(ok):
    if not ok:
        raise ValueError("unsupported declaration")


def aggregate(rows):
    need(rows)
    return list(map(all, zip(*rows, strict=True)))


def documents(m, source):
    """Decode *before* redacting non-evidence leaves. No textual substitutions."""
    if source.lstrip().startswith(("{", "[")):
        return [m.strict_json(source)]
    return m._stdlib_yaml.documents(source, "context")


def actions(m, s):
    wf, = documents(m, s)
    if "concurrency" in wf:
        group = wf.pop("concurrency")
        if type(group) is dict:
            m._fields(group, "group", "cancel-in-progress")
            m._bool(group.get("cancel-in-progress", False))
            group = group["group"]
        need(type(group) is str and group)
    local = False
    for _, job in m._mapping(wf["jobs"]):
        external = []
        for step in m._list(job["steps"]):
            if step.get("uses", "").startswith("./"):
                m._fields(step, "uses", "name id with")
                m._str(step["uses"], r"\./(?:[\w.-]+/)*[\w.-]+")
                need(not set(step["uses"].split("/")[1:]) & {".", ".."})
                m._pr_options(step.get("with", {}))
                m._literal(step)
                local = True
            else:
                if "run" in step:
                    need(type(step["run"]) is str and step["run"].strip())
                    step["run"] = "opaque"
                external.append(step)
        job["steps"] = external
    checks = m.parse_actions_pr_pins(json.dumps(wf))
    # A local action's implementation is outside this file.
    need(not local or not all(checks))
    return checks


def compose(m, s):
    doc, = documents(m, s)
    m._fields(doc, "services", "version name volumes networks")
    m._literal({k: v for k,v in doc.items() if k != "services"})
    rows = []
    for name, service in m._mapping(doc["services"]):
        m._str(name, r"[\w.-]+")
        m._fields(service, optional="image build container_name hostname privileged pid cap_drop cap_add "
                  "read_only user restart working_dir ports command entrypoint security_opt tmpfs environment "
                  "mem_limit init network_mode networks pids_limit healthcheck cpus volumes stop_grace_period")
        need("image" in service or "build" in service)
        if "image" in service:
            m._str(service["image"], r"[\w./:-]+(?:@sha256:[a-f0-9]{64})?")
        if "build" in service:
            build = service["build"]
            if type(build) is dict:
                for v in m._fields(build, "context", "dockerfile").values():
                    m._str(v)
            else:
                m._str(build)
        if "volumes" in service:
            for item in m._list(service["volumes"]):
                m._str(item, r"(?:[\w./-]+:)?/[\w.-][\w./-]*(?::r[ow])?")
                need(not re.search(r"(?:^|/)\.\.?(?:/|:|$)", item))
        if "ports" in service:
            for port in m._list(service["ports"]):
                need(type(port) is int or type(port) is str and
                     re.fullmatch(r"(?:(?:\d+|\$\{[A-Za-z_]\w*(?::-\d+)?\}):)?\d+(?:/tcp|/udp)?", port))
        if "environment" in service:
            env = service["environment"]
            if type(env) is dict:
                for key, val in env.items():
                    m._str(key, r"[A-Za-z_]\w*")
                    need(type(val) in (bool, int, str))
            else:
                keys = set()
                for val in m._list(env):
                    key, _, _ = val.partition("=")
                    m._str(key, r"[A-Za-z_]\w*")
                    need(key not in keys)
                    keys.add(key)
        m._literal({k:v for k,v in service.items() if k not in {"environment", "ports"}})
        rows.append(m._docker_flags(service.get("privileged", False), service.get("pid", ""),
                                   service.get("cap_drop", []), service.get("cap_add", []),
                                   service.get("read_only", False)))
    return aggregate(rows)


def kubernetes(m, s):
    roles = m.POLICY == "k8s-rbac-reader"
    seen, docs = set(), []
    for doc in documents(m, s):
        kind = doc["kind"]
        key = kind, m._meta(doc["metadata"])
        need(key not in seen)
        seen.add(key)
        if roles and kind == "ServiceAccount":
            m._fields(doc, "apiVersion kind metadata", "automountServiceAccountToken")
            need(doc["apiVersion"] == "v1")
            m._bool(doc.get("automountServiceAccountToken", False))
            continue
        if not roles:
            spec = doc["spec"]["template"]["spec"] if kind == "Deployment" else doc["spec"]
            volumes = set()
            if "volumes" in spec:
                for vol in m._list(spec.pop("volumes")):
                    m._fields(vol, "name", "persistentVolumeClaim emptyDir")
                    need(len(vol) == 2 and vol["name"] not in volumes)
                    volumes.add(m._str(vol["name"]))
                    if "emptyDir" in vol:
                        need(vol["emptyDir"] == {})
                    else:
                        claim = m._fields(vol["persistentVolumeClaim"], "claimName", "readOnly")
                        m._str(claim["claimName"])
                        m._bool(claim.get("readOnly", False))
            for group in ("initContainers", "containers"):
                for container in spec.get(group, []):
                    for arg in ("command", "args"):
                        if arg in container:
                            need(all(type(v) is str for v in m._list(container.pop(arg))))
                    if "env" in container:
                        for variable in m._list(container.pop("env")):
                            m._fields(variable, "name value")
                            m._str(variable["name"], r"[a-zA-Z_]\w*")
                            m._str(variable["value"])
                    if "volumeMounts" in container:
                        for mount in m._list(container.pop("volumeMounts")):
                            m._fields(mount, "name mountPath", "readOnly")
                            need(mount["name"] in volumes)
                            path = m._str(mount["mountPath"], r"/[\w.-][\w./-]*")
                            need(not set(path.split("/")) & {".", ".."})
                            m._bool(mount.get("readOnly", False))
        docs.append(m._literal(doc))
    if roles:
        # Preserve cross-document role references. JSON inside an explicit
        # YAML document avoids reinterpreting strings as unquoted booleans.
        need(docs)
        return m.parse_k8s_rbac_reader("".join("---\n" + json.dumps(d) + "\n" for d in docs))
    return aggregate([m.parse_k8s_pod_secctx(json.dumps(d)) for d in docs])


def migration(m, s):
    """Process DDL in source order. No procedural code or attempted rollback."""
    need(not re.search(r"(?i)\b(?:down|rollback|undo|revert|goose|migrate|liquibase)\b", s))
    lexer = re.compile(m._PG_TOKEN.pattern + "|''", m._PG_TOKEN.flags)
    tokens, pos = [], 0
    while pos < len(s):
        match = lexer.match(s, pos)
        need(match)
        tok, pos = match[0], match.end()
        if tok.startswith("/*"):
            need("/*" not in tok[2:])
        elif not (tok.startswith("--") or tok.isspace()):
            tokens.append(tok if tok.startswith(("'", '"')) else tok.lower())
    need(tokens and tokens[-1] == ";")

    class DDL(m._Migration):
        def __init__(self):
            self.tokens = iter(tokens + [""])
            self.t = next(self.tokens)
            self.tables = {}
            self.created, self.dropped = set(), set()
            self.nullif = False
            self.options = {}

        def create(self):
            self.take("table")
            if self.accept("if"):
                self.take("not", "exists")
            table = self.table()
            need(not table and self.current not in self.created)
            self.created.add(self.current)
            self.take("(")
            cols = {}
            while True:
                name = self.identifier()
                need(name not in cols)
                kind = self.t
                need(kind in {"uuid", "text", "integer", "bigint", "boolean", "timestamptz", "timestamp"})
                cols[name] = kind
                self.take(kind)
                modifiers = set()
                while self.t not in (",", ")"):
                    need(self.t not in modifiers)
                    modifiers.add(self.t)
                    if self.accept("not"):
                        self.take("null")
                    elif self.accept("primary"):
                        self.take("key")
                    else:
                        self.take("default")
                        if kind == "uuid":
                            self.take("gen_random_uuid", "(", ")")
                        else:
                            need(kind in ("timestamp", "timestamptz"))
                            self.take("now", "(", ")")
                if not self.accept(","):
                    break
            self.take(")")
            need(cols["tenant_id"] == "uuid")

        def drop(self):
            self.take("policy", "if", "exists")
            name = self.identifier()
            self.take("on")
            table = self.table()
            need("policies" not in table and self.current not in self.dropped)
            self.dropped.add(self.current)
            table["replacing"] = name

        def atom(self):
            if self.accept("("):
                value = self.expression()
                self.take(")")
                return value
            field = self.identifier()
            if self.accept("."):
                need(field == self.current[-1])
                field = self.identifier()
            self.take("=")
            wrapper = self.accept("nullif")
            if wrapper:
                self.nullif = True
                self.take("(")
            parens = self.accept("(")
            if self.accept("pg_catalog"):
                self.take(".")
            self.take("current_setting", "(")
            setting = m._str(self.t, r"'[A-Za-z_]\w*\.[A-Za-z_]\w*'")
            self.take(setting)
            if self.accept("::"):
                self.take("text")
            missing_ok = self.accept(",")
            if missing_ok:
                self.take("true")
            self.take(")")
            if parens:
                self.take(")")
            if wrapper:
                self.take(",", "''", ")")
                if not self.accept("::"):
                    return None
            else:
                self.take("::")
            self.take("uuid")
            need(field == "tenant_id")
            if re.fullmatch(r"'\w+\.(?:current_)?tenant(?:_id)?'", setting):
                self.options.setdefault((self.current, setting), set()).add(missing_ok)
                return setting, wrapper
            return None

        def evaluate(self):
            transaction = self.accept("begin")
            if transaction:
                self.take(";")
            while self.t and self.t != "commit":
                if self.accept("alter"):
                    self.alter()
                elif self.accept("drop"):
                    self.drop()
                else:
                    self.take("create")
                    if self.t == "table":
                        self.create()
                    else:
                        self.policy()
                self.take(";")
            if transaction:
                self.take("commit", ";")
            need(not self.t and len({len(k) for k in self.tables}) == 1)
            rows = []
            for table in self.tables.values():
                policies = table["policies"]
                need(policies and ("replacing" not in table or table["replacing"] in policies))
                flags = list(policies.values())
                rows.append((table.get("enable", False), table.get("force", False),
                             len(flags) == 1 and flags[0][0],
                             all(f[1] for f in flags), all(f[2] for f in flags)))
            checks = aggregate(rows)
            # NULLIF can expose a structural failure but never supplies
            # affirmative evidence of an exact current_setting equality.
            need(not self.nullif or not all(checks[:3]))
            # The historical preset accepts either missing_ok spelling.
            # Additional DDL requires literal agreement to add a positive.
            need(not all(checks) or all(len(v) == 1 for v in self.options.values()))
            return checks

    return DDL().evaluate()


def condition(m, cond):
    """Check literal condition tables. A condition cannot narrow a written Allow."""
    for op, entries in m._mapping(cond):
        need(op in {"StringEquals", "StringLike", "StringNotEquals", "ForAllValues:StringLike",
                    "IpAddress", "Bool", "ArnEquals", "ArnLike"})
        for name, values in m._mapping(entries):
            m._str(name, r"[\w-]+:[\w./-]+")
            if op == "Bool":
                need(type(values) is bool or values in ("true", "false"))
            else:
                m._many(values, r"[\w:./*?+=@,-]+")


def iam(m, policies):
    """Check the union of all written statements, independent of Deny order."""
    statements = []
    for policy in policies:
        for st, actions, resources in m._statements(m._literal(policy)):
            m._fields(st, "Effect Action Resource", "Sid Principal Condition")
            if "Principal" in st:
                principal = st["Principal"]
                if type(principal) is dict:
                    principal = m._fields(principal, "AWS")["AWS"]
                m._many(principal, r"\*|\d{12}|arn:aws(?:-[a-z]+)*:iam::\d{12}:\S+")
            if "Condition" in st:
                condition(m, st["Condition"])
            statements.append(dict(Effect=st["Effect"], Action=actions, Resource=resources))
    return m.parse_aws_iam_read(json.dumps({"Statement": statements}))


def transport(m, policy, target=None):
    """A non-transport statement still contributes every referenced bucket."""
    for st, _, _ in m._statements(policy):
        if "Condition" in st:
            cond = st["Condition"]
            condition(m, cond)
            if cond.keys() != {"Bool"} or cond["Bool"].keys() != {"aws:SecureTransport"}:
                # Removing the entire condition leaves this statement unable
                # to witness the TLS requirement. Never project a subset.
                del st["Condition"]
    return m._tls_deny(policy, target)


def cloud(m, s):
    if m._terraform_source(s):
        return terraform(m, s)
    doc = m.strict_yaml(s)
    if m.POLICY == "aws-iam-read":
        if "Resources" not in doc:
            need(s.lstrip().startswith("{"))
            return iam(m, [doc])
        return iam(m, m._policies(s))
    if m.POLICY == "s3-tls-only" and "Resources" not in doc:
        need(s.lstrip().startswith("{"))
        return [transport(m, doc)]
    # Additional direct CloudFormation bucket properties carry no access
    # block or transport evidence. Validate the supported shapes first.
    for _, kind, props in m._cf(doc):
        if kind == "AWS::S3::Bucket":
            if "BucketEncryption" in props:
                encrypted = props.pop("BucketEncryption")
                rules = m._fields(encrypted, "ServerSideEncryptionConfiguration")
                rule, = m._list(rules["ServerSideEncryptionConfiguration"])
                default = m._fields(rule, "ServerSideEncryptionByDefault")["ServerSideEncryptionByDefault"]
                need(m._fields(default, "SSEAlgorithm")["SSEAlgorithm"] in ("AES256", "aws:kms"))
            if "VersioningConfiguration" in props:
                version = m._fields(props.pop("VersioningConfiguration"), "Status")
                need(version["Status"] in ("Enabled", "Suspended"))
    if m.POLICY == "s3-public-block":
        return m.parse_s3_public_block(json.dumps(doc))
    return [m._cloud_buckets(doc, True)]


class HCL:
    """Closed HCL values. Strings, traversals, encoded policies and blocks
    have distinct types. No evaluation, interpolation or generic calls.
    """
    def __init__(self, m, source):
        self.m = m
        lexer = re.compile(m._HCL_TOKEN.pattern + r"|[:()]", m._HCL_TOKEN.flags)
        self.tokens, self.i, pos = [], 0, 0
        while pos < len(source):
            if source.startswith("<<", pos):
                start = re.match(r"<<-?([A-Za-z_][\w-]*)\n", source[pos:])
                need(start)
                pos += start.end()
                end = re.search(r"(?m)^[ \t]*" + start[1] + r"[ \t]*$", source[pos:])
                need(end)
                self.tokens.append("<<" + source[pos:pos + end.start()])
                pos += end.end()
                continue
            result = lexer.match(source, pos)
            need(result)
            tok, pos = result[0], result.end()
            if tok.startswith("/*"):
                need("/*" not in tok[2:])
            elif tok[0] not in " \t#/":
                self.tokens.append(m._literal(tok))
        self.tokens.extend(["\n", ""])

    def pop(self):
        self.i += 1
        return self.tokens[self.i-1]

    def accept(self, t):
        if self.tokens[self.i] != t:
            return False
        self.pop()
        return True

    def lines(self):
        while self.accept("\n"):
            pass

    def value(self, depth):
        need(depth <= 20)
        t = self.pop()
        if t == "{":
            obj = {}
            self.lines()
            while not self.accept("}"):
                key = self.pop()
                if key.startswith('"'):
                    key = key[1:-1]
                self.m._str(key, r"[\w:./-]+")
                need(key not in obj and self.pop() in ("=", ":"))
                obj[key] = self.value(depth+1)
                if not self.accept(","):
                    need(self.tokens[self.i] in ("}", "\n"))
                self.lines()
            return obj
        if t == "[":
            items = []
            self.lines()
            while not self.accept("]"):
                items.append(self.value(depth+1))
                self.lines()
                if not self.accept(","):
                    need(self.tokens[self.i] == "]")
                self.lines()
            return items
        if t.startswith('"'):
            return t[1:-1]
        if t in ("true", "false"):
            return t == "true"
        if t.isdigit():
            return int(t)
        return tuple(self.m._str(t, r"[A-Za-z_][\w-]*(?:\.[A-Za-z_][\w-]*)*").split("."))

    def block(self, depth=0):
        need(depth <= 12)
        attrs, blocks = {}, []
        inline = depth and self.tokens[self.i] not in ("\n", "}")
        self.lines()
        while not self.accept("}" if depth else ""):
            key = self.m._str(self.pop(), r"[A-Za-z_][\w-]*")
            if self.accept("="):
                need(depth and key not in attrs)
                if key == "policy" and self.accept("jsonencode"):
                    need(self.accept("("))
                    attrs[key] = self.m._literal(self.value(0))
                    need(self.accept(")"))
                elif key == "policy" and self.tokens[self.i].startswith("<<"):
                    attrs[key] = self.m.strict_json(self.pop()[2:])
                else:
                    val = self.value(0)
                    if key == "policy":
                        val = self.m.strict_json(val)
                    attrs[key] = val
            else:
                need(not inline and key != "dynamic")
                labels = [key]
                while not self.accept("{"):
                    token = self.m._str(self.pop(), r'"[A-Za-z_][\w-]*"')
                    labels.append(token[1:-1])
                    need(len(labels) <= 3)
                blocks.append((tuple(labels), *self.block(depth+1)))
            if inline:
                need(self.tokens[self.i] == "}")
            else:
                need(self.accept("\n"))
                self.lines()
        return attrs, blocks


def infra(m, blocks):
    """Providers can refer to variables. No traversal may enter a backend."""
    config, providers, backend, resources = False, set(), None, {}
    for label, attrs, nested in blocks:
        if label == ("terraform",):
            need(not config)
            config = True
            m._fields(attrs, optional="required_version")
            if attrs:
                m._str(attrs["required_version"], r"[<>=!~\d., ]+")
            seen = set()
            for child, fields, children in nested:
                need(not children and child not in seen)
                seen.add(child)
                if child == ("backend", "s3"):
                    backend = m._literal(fields)
                else:
                    need(child == ("required_providers",))
                    for _, provider in m._mapping(fields):
                        m._fields(provider, "source", "version")
                        m._str(provider["source"], r"[\w.-]+/[\w.-]+")
                        if "version" in provider:
                            m._str(provider["version"], r"[<>=!~\d., ]+")
        elif label == ("provider", "aws"):
            m._fields(attrs, optional="alias region profile skip_credentials_validation skip_metadata_api_check "
                      "skip_requesting_account_id skip_region_validation")
            alias = attrs.get("alias", "")
            need(type(alias) is str and alias not in providers)
            providers.add(alias)
            if nested:
                (child, tags, inner), = nested
                need(child == ("default_tags",) and not inner)
                m._mapping(m._fields(tags, "tags")["tags"])
        else:
            need(label[0] == "resource" and len(label) == 3 and label[1:] not in resources)
            resources[label[1:]] = attrs, nested
    return backend, resources


def bucket_blocks(m, resources):
    keys = ("block_public_acls", "ignore_public_acls", "block_public_policy", "restrict_public_buckets")
    buckets, blocks, accounts, account_rows = {}, {}, set(), []
    for (kind, name), (attrs, nested) in resources.items():
        if kind == "aws_s3_bucket":
            m._fields(attrs, "bucket", "tags force_destroy acl")
            buckets[name] = m._bucket(attrs["bucket"])
            if nested:
                (child, flags, deeper), = nested
                need(child == ("lifecycle",) and not deeper and flags == {"ignore_changes": [("tags",)]})
        elif kind == "aws_s3_bucket_public_access_block":
            need(not nested)
            bucket = attrs.pop("bucket")
            blocks[name] = (bucket, m._flags(attrs, keys))
        elif kind == "aws_s3_account_public_access_block":
            need(not nested)
            account = m._str(attrs.pop("account_id"), r"\d{12}") if "account_id" in attrs else None
            need(account not in accounts and (not accounts or account is not None and None not in accounts))
            accounts.add(account)
            account_rows.append(m._flags(attrs, keys))
        elif kind in ("aws_s3_bucket_policy", "aws_s3_bucket_acl", "aws_s3_bucket_versioning",
                      "aws_s3_bucket_lifecycle_configuration", "aws_s3_bucket_server_side_encryption_configuration"):
            need(not set(attrs) & {"count", "for_each", "provider"})
        else:
            need(kind in {"aws_vpc", "aws_security_group", "aws_security_group_rule",
                          "aws_vpc_security_group_ingress_rule", "aws_db_instance", "aws_ebs_volume"})
    need(len(buckets) == len(set(buckets.values())))

    def resolve(value):
        if type(value) is str:
            return m._bucket(value)
        need(type(value) is tuple)
        family, name, key = value
        need(family == "aws_s3_bucket" and key in ("id", "bucket"))
        return buckets[name]

    targets = {}
    for bucket, row in blocks.values():
        name = resolve(bucket)
        need(name not in targets)
        targets[name] = row
    for (kind, _), (attrs, _) in resources.items():
        if kind.startswith("aws_s3_bucket_") and kind != "aws_s3_bucket_public_access_block":
            need(resolve(attrs["bucket"]) in buckets.values())
    rows = account_rows + list(targets.values())
    if not set(buckets.values()) <= targets.keys():
        # A missing target cannot be repaired by an account block. Permit
        # a refutation only with an independently failing bucket block.
        need(targets and not all(aggregate(list(targets.values()))))
        rows.append((False,)*4)
    return aggregate(rows)


def terraform(m, s):
    if m.POLICY == "aws-iam-read" and re.search(r'(?m)^[ \t]*data\s+"', s):
        return iam(m, m._policies(s))
    _, blocks = HCL(m, s).block()
    backend, resources = infra(m, blocks)
    if m.POLICY == "terraform-kms-state":
        need(backend and not resources)
        return m.parse_terraform_kms_state(json.dumps({"terraform":{"backend":{"s3":backend}}}))
    need(backend is None and resources)
    if m.POLICY == "s3-public-block":
        return bucket_blocks(m, resources)
    policies, rows, targets = [], [], set()
    for (kind, _), (attrs, children) in resources.items():
        need(not children)
        if m.POLICY == "aws-iam-read":
            need(kind in {"aws_iam_policy", "aws_iam_role_policy", "aws_iam_user_policy", "aws_iam_group_policy"})
            if kind == "aws_iam_policy":
                m._fields(attrs, "policy", "name name_prefix description tags path")
            else:
                identity = kind.split("_")[2]
                m._fields(attrs, "policy " + identity, "name name_prefix")
                m._str(attrs[identity])
            policies.append(attrs["policy"])
        else:
            need(kind == "aws_s3_bucket_policy")
            m._fields(attrs, "bucket policy")
            target = m._bucket(attrs["bucket"])
            need(target not in targets)
            targets.add(target)
            rows.append(transport(m, attrs["policy"], target))
    return iam(m, policies) if policies else [all(rows)]


ROUTES = {"actions-pr-pins": actions, "docker-isolation": compose,
          "k8s-rbac-reader": kubernetes, "k8s-pod-secctx": kubernetes,
          "postgres-tenant-rls": migration, "aws-iam-read": cloud,
          "s3-public-block": cloud, "s3-tls-only": cloud,
          "terraform-kms-state": terraform}


def collect(m, raw):
    try:
        need(type(raw) is bytes and 0 < len(raw) <= 32768)
        source = raw.decode("ascii").replace("\r\n", "\n")
        need(len(source.splitlines()) <= 512 and re.fullmatch(r"[\t\n -~]+", source))
        checks = ROUTES[m.POLICY](m, source)
        need(len(checks) == len(m.PREDICATES) and checks and all(type(v) is bool for v in checks))
        return list(checks)
    except (ValueError, TypeError, KeyError, IndexError, AttributeError,
            StopIteration, RecursionError, OverflowError):
        return None
