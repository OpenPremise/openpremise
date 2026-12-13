"""Research extension for release PQC declarations. Never execute submitted code.

Call extract only with native evidence for exactly this input. None delegates
to that result. Strings and boolean triples are research evidence for replay.
"""
import ast
import io
import ipaddress
import json
import re
import shlex
import tokenize

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pqc_syntax
from collectors._stdlib_ast import validate_tree
from collectors._stdlib_yaml import documents as yaml_documents

UNKNOWN = "unknown"
BAD = "disallowed"
MIXED = "transition"
STRICT = "strict"
NO_SITE = (False, False, False)
PROHIBITED = (True, False, True)
LEGACY = {"SSLv3", "TLSv1", "TLSv1.0", "TLSv1.1", "TLSv1.2"}
PQ = {"X25519MLKEM768", "SecP256r1MLKEM768", "SecP384r1MLKEM1024", "MLKEM768", "MLKEM1024"}
CLASSICAL = {"X25519", "X448", "prime256v1", "secp256r1", "secp384r1", "secp521r1",
             "P-256", "P-384", "P-521"}
KMS_BAD = {"RSA_2048", "RSA_3072", "RSA_4096", "SM2", "ECC_NIST_P256",
           "ECC_NIST_P384", "ECC_NIST_P521", "ECC_SECG_P256K1", "ECC_NIST_EDWARDS25519"}


def require(predicate):
    if not predicate:
        raise ValueError("unsupported declaration")


def unique(pairs):
    result = {}
    for key, value in pairs:
        require(isinstance(key, str) and key not in result)
        result[key] = value
    return result


def tokens(items):
    require(items and all(isinstance(s, str) and s for s in items))
    require(len(set(items)) == len(items))
    return set(items)


def tls(versions, groups, pq=PQ, classical=CLASSICAL):
    versions = tokens(versions) if versions is not None else set()
    require(versions <= LEGACY | {"TLSv1.3"})
    curves = tokens(groups) if groups is not None else set()
    require(curves <= pq | classical)
    if versions & LEGACY or (curves and not curves & pq):
        return BAD
    if curves & classical:
        return MIXED
    return STRICT if versions and curves else UNKNOWN


def refute(observations):
    # Partial inventory can witness a literal counterexample, never compliance.
    sites = list(observations)
    if BAD in sites:
        return BAD
    return MIXED if MIXED in sites else UNKNOWN


def syntax(language, data):
    root = pqc_syntax.parse(language, data)
    require(not root.has_error)
    return root


def children(node):
    return [n for n in node.named_children if not n.is_extra]


def walk(root, *types):
    stack = [root]
    while stack:
        node = stack.pop()
        if node.type in types:
            yield node
        stack.extend(reversed(children(node)))


def field(node, name):
    return node.child_by_field_name(name)


def text(node):
    return node.text.decode() if node else ""


def literal(node):
    s = text(node)
    require(node.type in {"string", "string_literal", "string_lit", "interpreted_string_literal"})
    require(len(s) >= 2 and s[0] in "'\"" and s[0] == s[-1] and "\\" not in s and s[0] not in s[1:-1])
    return s[1:-1]


def go(kind, data):
    root = syntax("go", data)
    require(children(root)[0].type == "package_clause")
    modules = {}
    for imp in walk(root, "import_spec"):
        package = literal(field(imp, "path"))
        if package in {"crypto/tls", "crypto/rsa", "crypto/ecdsa", "crypto/ed25519"}:
            binding = text(field(imp, "name")) or package.split("/")[-1]
            require(binding not in modules and binding not in {".", "_"})
            modules[binding] = package

    results = []
    for n in walk(root, "short_var_declaration", "parameter_declaration", "var_spec",
                  "const_spec", "function_declaration"):
        target = field(n, "left") or field(n, "name")
        if target:
            require(not any(text(v) in modules for v in walk(target, "identifier")))
    if kind != "go-tls":
        for n in walk(root, "call_expression"):
            fn = field(n, "function")
            if fn.type != "selector_expression" or text(field(fn, "field")) != "GenerateKey":
                continue
            package = modules.get(text(field(fn, "operand")))
            if package in {"crypto/rsa", "crypto/ecdsa", "crypto/ed25519"}:
                ed = package == "crypto/ed25519"
                require(len(children(field(n, "arguments"))) == (1 if ed else 2))
                if n.parent.type == "expression_list" and n.parent.parent.type == "var_spec":
                    require(len(n.parent.parent.children_by_field_name("name")) == (3 if ed else 2))
                results.append(BAD)
    if kind == "go-keygen":
        return refute(results)
    for n in walk(root, "composite_literal"):
        typ = field(n, "type")
        if typ.type != "qualified_type" or text(field(typ, "name")) != "Config":
            continue
        alias = text(field(typ, "package"))
        if modules.get(alias) != "crypto/tls":
            continue
        entries = children(field(n, "body"))
        require(all(v.type == "keyed_element" for v in entries))
        fields = unique((text(field(v, "key")), children(field(v, "value"))[0]) for v in entries)
        require(fields.keys().isdisjoint({"GetConfigForClient", "VerifyConnection", "VerifyPeerCertificate"}))
        if "CipherSuites" in fields:
            suite = fields["CipherSuites"]
            require(suite.type == "composite_literal" and text(field(suite, "type")) == "[]uint16")
            for item in children(field(suite, "body")):
                require(re.fullmatch(re.escape(alias) + r"\.TLS_[A-Z0-9_]+", text(item)))
        skip = text(fields.get("InsecureSkipVerify")) or "false"
        require(skip in ("true", "false"))
        versions = []
        for key in ("MinVersion", "MaxVersion"):
            if key in fields:
                v = text(fields[key])
                require(v in {alias + ".Version" + tail for tail in ("TLS10", "TLS11", "TLS12", "TLS13", "SSL30")})
                versions.append("TLSv1.3" if v.endswith("TLS13") else "TLSv1.2")
        groups = None
        if "CurvePreferences" in fields:
            curves = fields["CurvePreferences"]
            require(curves.type == "composite_literal" and text(field(curves, "type")) == "[]" + alias + ".CurveID")
            names = [text(e) for e in children(field(curves, "body"))]
            require(all(s.startswith(alias + ".") for s in names))
            groups = [s.split(".", 1)[1] for s in names]
        result = tls(sorted(set(versions)) or None, groups, {"X25519MLKEM768"},
                     {"CurveP256", "CurveP384", "CurveP521", "X25519"})
        results.append(BAD if skip == "true" else result)
    return refute(results)


def java(data):
    root = syntax("java", data)
    require(b"\\u" not in data)
    imports = {text(children(i)[0]) for i in children(root) if i.type == "import_declaration"}
    families = {"KeyPairGenerator": "java.security.", "SSLContext": "javax.net.ssl."}
    shadow = {text(field(n, "name")) for n in walk(root, "class_declaration", "variable_declarator",
                                                  "formal_parameter", "interface_declaration")}
    decisions = []
    for call in walk(root, "method_invocation"):
        if text(field(call, "name")) != "getInstance":
            continue
        receiver = text(field(call, "object"))
        name = receiver.split(".")[-1]
        if name not in families:
            continue
        full = families[name] + name
        if receiver != full and (receiver != name or full not in imports or name in shadow):
            continue
        args = children(field(call, "arguments"))
        require(1 <= len(args) <= 2)
        value = literal(args[0])
        if name == "KeyPairGenerator" and value.upper() in {
                "RSA", "RSASSA-PSS", "EC", "ED25519", "ED448", "EDDSA", "DSA", "DH",
                "DIFFIEHELLMAN", "XDH", "X25519", "X448"}:
            decisions.append(BAD)
        if name == "SSLContext" and value in LEGACY | {"SSLv2", "SSLv2Hello"}:
            decisions.append(BAD)
    return refute(decisions)


def js_bindings(root, module):
    bindings = {}
    for declaration in children(root):
        if declaration.type != "lexical_declaration" or text(field(declaration, "kind")) != "const":
            continue
        for var in children(declaration):
            call, name = field(var, "value"), field(var, "name")
            if not call or call.type != "call_expression" or text(field(call, "function")) != "require":
                continue
            args = children(field(call, "arguments"))
            if len(args) != 1 or args[0].type != "string" or literal(args[0]) not in (module, "node:" + module):
                continue
            if name.type == "identifier":
                bindings[text(name)] = module
            elif name.type == "object_pattern":
                for item in children(name):
                    if item.type == "shorthand_property_identifier_pattern":
                        bindings[text(item)] = module + "." + text(item)
                    elif item.type == "pair_pattern" and field(item, "value").type == "identifier":
                        bindings[text(field(item, "value"))] = module + "." + text(field(item, "key"))
    targets = {}
    for decl in walk(root, "variable_declarator"):
        for ident in walk(field(decl, "name"), "identifier", "shorthand_property_identifier_pattern"):
            key = text(ident)
            targets[key] = targets.get(key, 0) + 1
    require("require" not in targets and all(targets.get(k) == 1 for k in bindings))
    for n in walk(root, "formal_parameters", "assignment_expression", "function_declaration", "catch_clause"):
        bind = field(n, "left") or field(n, "name") or n
        require(not any(text(v) in bindings or text(v) == "require" for v in walk(bind, "identifier")))
    return bindings


def node(kind, files):
    module = kind.split("-")[1]
    name = "crypto.cjs" if module == "crypto" else "client.cjs"
    require(set(files) == {name})
    root = syntax("javascript", files[name])
    bindings = js_bindings(root, module)
    decisions = []
    for call in walk(root, "call_expression"):
        fn = text(field(call, "function"))
        base, sep, method = fn.partition(".")
        if base not in bindings:
            continue
        target = bindings[base] + sep + method
        args = children(field(call, "arguments"))
        if target in ("crypto.generateKeyPair", "crypto.generateKeyPairSync"):
            require(len(args) == (2 if target.endswith("Sync") else 3))
            require(args[1].type == "object")
            if literal(args[0]) in {"rsa", "rsa-pss", "ec", "dh", "ed25519", "ed448", "x25519", "x448"}:
                decisions.append(BAD)
        elif target in {"crypto.createHmac", "crypto.createCipheriv", "crypto.hkdf", "crypto.scrypt"}:
            raise ValueError("mixed cryptographic operations")
        elif target in ("tls.connect", "https.request", "https.get"):
            require(args and args[0].type == "object")
            items = children(args[0])
            require(all(n.type == "pair" and field(n, "key").type == "property_identifier" for n in items))
            # Keep ambiguous/interrupted option pairs outside the grammar.
            require(all(not any(c.is_extra for c in n.named_children) for n in items))
            opts = unique((text(field(n, "key")), field(n, "value")) for n in items)
            require(opts.keys().isdisjoint({"secureContext", "secureProtocol", "checkServerIdentity", "maxVersion"}))
            if module == "https":
                require(text(opts.get("agent")) == "false")
            for key in {"ciphers", "sigalgs", "secureOptions"} & opts.keys():
                literal(opts[key])
            reject = text(opts.get("rejectUnauthorized")) or "true"
            require(reject in {"true", "false"})
            versions = [literal(opts["minVersion"])] if "minVersion" in opts else None
            curves = literal(opts["ecdhCurve"]).split(":") if "ecdhCurve" in opts else None
            result = tls(versions, curves)
            decisions.append(BAD if reject == "false" else result)
    return refute(decisions)


ASYM = "cryptography.hazmat.primitives.asymmetric."
PROHIBITED_CALLS = {ASYM + name for name in (
    "rsa.generate_private_key", "ec.generate_private_key", "ec.SECP256R1", "ec.SECP384R1",
    "ec.SECP521R1", "ec.SECP256K1", "ec.ECDSA", "ec.ECDH", "padding.PKCS1v15", "padding.PSS",
    "ed25519.Ed25519PrivateKey.generate", "ed448.Ed448PrivateKey.generate",
    "x25519.X25519PrivateKey.generate", "x448.X448PrivateKey.generate",
    "dh.generate_parameters", "dh.DHParameterNumbers")}
CLASSICAL_JWT = {"RS256", "RS384", "RS512", "PS256", "PS384", "PS512",
                 "ES256", "ES256K", "ES384", "ES512", "EdDSA"}


def dotted(node, bindings):
    if isinstance(node, ast.Name):
        return bindings.get(node.id, "")
    if isinstance(node, ast.Attribute):
        return dotted(node.value, bindings) + "." + node.attr
    return ""


def py_scopes(scope, inherited):
    names = inherited.copy()
    bound = {}
    clients = {}
    calls = []
    sub = []
    stack = list(ast.iter_child_nodes(scope))
    while stack:
        n = stack.pop()
        if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
            bound[n.name] = ""
            sub.append(n)
            continue
        if isinstance(n, ast.Lambda):
            continue
        if isinstance(n, (ast.Import, ast.ImportFrom)):
            first = n.module + "." if isinstance(n, ast.ImportFrom) and not n.level and n.module else ""
            for a in n.names:
                require(a.name != "*")
                target = a.asname or a.name.split(".")[0]
                path = first + a.name if first or a.asname else target
                if isinstance(n, ast.ImportFrom) and not first:
                    path = ""
                bound[target] = "" if target in bound else path
        if isinstance(n, ast.arg):
            bound[n.arg] = ""
        if isinstance(n, ast.Name) and isinstance(n.ctx, (ast.Store, ast.Del)):
            bound[n.id] = ""
        if isinstance(n, ast.Assign) and isinstance(n.value, ast.Call) and len(n.targets) == 1:
            if isinstance(n.targets[0], ast.Name):
                clients[n.targets[0].id] = n.value
        if isinstance(n, ast.Call):
            calls.append(n)
        stack.extend(ast.iter_child_nodes(n))
    names.update(bound)
    for target, call in clients.items():
        if (dotted(call.func, names) == "boto3.client" and call.args
                and isinstance(call.args[0], ast.Constant) and call.args[0].value == "kms"):
            stores = [v for v in ast.walk(scope) if isinstance(v, ast.Name)
                      and isinstance(v.ctx, ast.Store) and v.id == target]
            if len(stores) == 1:
                names[target] = "boto3.kms"
    for n in calls:
        yield dotted(n.func, names), n
    for child in sub:
        yield from py_scopes(child, inherited if isinstance(scope, ast.ClassDef) else names)


def python_source(kind, data):
    require(tokenize.detect_encoding(io.BytesIO(data).readline)[0] == "utf-8")
    tree = ast.parse(data)
    validate_tree(tree, data.decode("utf-8"))
    for target, call in py_scopes(tree, {}):
        if kind == "pycrypto" and target in PROHIBITED_CALLS:
            return BAD
        options = {kw.arg: kw.value for kw in call.keywords}
        if None in options:
            continue
        if kind == "kms-python" and target == "boto3.kms.create_key" and "CustomerMasterKeySpec" not in options:
            spec = options.get("KeySpec")
            if isinstance(spec, ast.Constant) and spec.value in KMS_BAD:
                return BAD

        if kind == "pyjwt" and target in ("jwt.encode", "jwt.decode"):
            if target == "jwt.decode":
                selection = options.get("algorithms")
                values = selection.elts if isinstance(selection, (ast.List, ast.Tuple)) else []
            else:
                values = [options.get("algorithm")]
            if any(isinstance(v, ast.Constant) and v.value in CLASSICAL_JWT for v in values):
                return BAD
    return UNKNOWN


def documents(kind, data):
    if kind.endswith("-json") or data.lstrip().startswith(b"{"):
        docs = [json.loads(data, object_pairs_hook=unique)]
    else:
        docs = yaml_documents(data.decode("utf-8"), "pqc")
    require(docs and all(isinstance(d, dict) for d in docs))
    return docs


def transport(socket):
    if socket.get("name") != "envoy.transport_sockets.tls":
        return UNKNOWN
    config = socket["typed_config"]
    if config["@type"] != "type.googleapis.com/envoy.extensions.transport_sockets.tls.v3.DownstreamTlsContext":
        return UNKNOWN
    params = config["common_tls_context"]["tls_params"]
    versions = [params[k] for k in ("tls_minimum_protocol_version", "tls_maximum_protocol_version") if k in params]
    groups = params.get("ecdh_curves")
    require(groups is None or isinstance(groups, list))
    levels = sorted({s.replace("_", ".") for s in versions})
    return tls(levels or None, groups, {"X25519MLKEM768"})


def kubernetes(kind, data):
    results = []
    for doc in documents(kind, data):
        if kind == "k8s-envoy":
            if "static_resources" not in doc:
                results.append(transport(doc))
                continue
            for listener in doc["static_resources"]["listeners"]:
                for chain in listener.get("filter_chains", []):
                    if "transport_socket" in chain:
                        results.append(transport(chain["transport_socket"]))
            continue
        api = doc.get("apiVersion"), doc.get("kind")
        if kind == "k8s-ingress-nginx-configmap":
            require(api == ("v1", "ConfigMap"))
            require(doc["metadata"]["name"] and doc["metadata"]["namespace"])
            cfg = doc["data"]
            require(not any("snippet" in k for k in cfg))
            results.append(tls(cfg["ssl-protocols"].split(), cfg["ssl-ecdh-curve"].split(":"), {"X25519MLKEM768"}))
        elif api == ("cert-manager.io/v1", "Certificate"):
            algorithm = doc["spec"].get("privateKey", {}).get("algorithm", "RSA")
            if algorithm in ("RSA", "ECDSA", "Ed25519"):
                results.append(BAD)
    return refute(results)


def hcl_body(block):
    body = next((n for n in children(block) if n.type == "body"), None)
    entries = children(body) if body else []
    for a, b in zip(entries, entries[1:]):
        require(a.end_point.row < b.start_point.row)
    if len(entries) > 1:
        require(block.start_point.row < entries[0].start_point.row)
        require(block.end_point.row > entries[-1].end_point.row)
    return entries


def hcl_attributes(entries):
    return unique((text(children(n)[0]), children(n)[1]) for n in entries if n.type == "attribute")


def hcl_value(fields, name, default=None):
    if name not in fields:
        return default
    expr, = children(fields[name])
    require(expr.type == "literal_value")
    val, = children(expr)
    if val.type == "bool_lit":
        return text(val) == "true"
    return literal(val)


EDGE_CLASSICAL = {"RSA_1024", "RSA_2048", "RSA_3072", "RSA_4096",
                  "EC_prime256v1", "EC_secp384r1", "EC_secp521r1"}
EDGE_OLD = {"SSLv3", "TLSv1", "TLSv1_2016", "TLSv1.1", "TLSv1.1_2016", "TLSv1.2",
            "TLSv1.2_2018", "TLSv1.2_2019", "TLSv1.2_2021", "TLSv1.2_2025"}


def listener(protocol, policy):
    if protocol != "HTTPS":
        return UNKNOWN
    if policy in {"ELBSecurityPolicy-TLS13-1-3-PQ-2025-09", "ELBSecurityPolicy-TLS13-1-3-FIPS-PQ-2025-09"}:
        return MIXED
    if policy in {"ELBSecurityPolicy-2015-05", "ELBSecurityPolicy-2016-08", "ELBSecurityPolicy-FS-2018-06",
                  "ELBSecurityPolicy-TLS-1-1-2017-01", "ELBSecurityPolicy-TLS-1-2-2017-01",
                  "ELBSecurityPolicy-TLS-1-2-Ext-2018-06", "ELBSecurityPolicy-TLS13-1-3-2021-06",
                  "ELBSecurityPolicy-TLS13-1-2-2021-06", "ELBSecurityPolicy-TLS13-1-2-Res-2021-06",
                  "ELBSecurityPolicy-TLS13-1-2-PQ-2025-09", "ELBSecurityPolicy-TLS13-1-2-Res-PQ-2025-09",
                  "ELBSecurityPolicy-TLS13-1-2-Ext1-PQ-2025-09", "ELBSecurityPolicy-TLS13-1-2-Ext2-PQ-2025-09",
                  "ELBSecurityPolicy-TLS13-1-0-PQ-2025-09"}:
        return BAD
    return UNKNOWN


def terraform(kind, data):
    root = syntax("hcl", data)
    seen = set()
    results = []
    body, = children(root)
    for block in children(body):
        if block.type != "block" or text(children(block)[0]) != "resource":
            continue
        name, label = map(literal, children(block)[1:3])
        require((name, label) not in seen)
        seen.add((name, label))
        if kind == "kms-terraform" and name != "aws_kms_key":
            continue
        if kind == "aws-edge-tf" and name not in {
                "aws_lb_listener", "aws_cloudfront_distribution", "aws_acm_certificate"}:
            continue
        entries = hcl_body(block)
        attrs = hcl_attributes(entries)
        require(attrs.keys().isdisjoint({"count", "for_each"}))
        nested = [n for n in entries if n.type == "block"]
        require(not any(text(children(n)[0]) == "dynamic" for n in nested))
        if name == "aws_kms_key":
            require("key_spec" not in attrs)
            if hcl_value(attrs, "customer_master_key_spec") in KMS_BAD:
                results.append(BAD)
        elif name == "aws_acm_certificate":
            require(attrs.keys().isdisjoint({"private_key", "certificate_body", "certificate_chain"}))
            if hcl_value(attrs, "key_algorithm", "RSA_2048") in EDGE_CLASSICAL:
                results.append(BAD)
        elif name == "aws_lb_listener":
            results.append(listener(hcl_value(attrs, "protocol"), hcl_value(attrs, "ssl_policy")))
        elif name == "aws_cloudfront_distribution":
            viewer, = [n for n in nested if text(children(n)[0]) == "viewer_certificate"]
            view = hcl_attributes(hcl_body(viewer))
            minimum = hcl_value(view, "minimum_protocol_version")
            if hcl_value(view, "cloudfront_default_certificate") is True or minimum in EDGE_OLD:
                results.append(BAD)
    return refute(results)


def cloudformation(kind, data):
    doc, = documents(kind, data)
    require("Transform" not in doc)
    results = []
    for obj in doc["Resources"].values():
        require("Condition" not in obj)
        resource = obj["Type"]
        props = obj.get("Properties", {})
        if kind == "kms-cfn":
            if resource == "AWS::KMS::Key":
                require(props.keys().isdisjoint({"CustomerMasterKeySpec", "KeySpecification", "Usage"}))
                if props.get("KeySpec") in KMS_BAD:
                    results.append(BAD)
        elif resource == "AWS::CertificateManager::Certificate":
            if props.get("KeyAlgorithm", "RSA_2048") in EDGE_CLASSICAL:
                results.append(BAD)
        elif resource == "AWS::ElasticLoadBalancingV2::Listener":
            results.append(listener(props.get("Protocol"), props.get("SslPolicy")))
        elif resource == "AWS::CloudFront::Distribution":
            view = props["DistributionConfig"]["ViewerCertificate"]
            if view.get("CloudFrontDefaultCertificate") is True or view.get("MinimumProtocolVersion") in EDGE_OLD:
                results.append(BAD)
    return refute(results)


def sections(source, *, mysql=False, pg=False):
    require("\\" not in source and "\x00" not in source)
    sections = {"": {}}
    current = sections[""]
    for line in source.splitlines():
        if mysql and line.lstrip().startswith(";"):
            continue
        words = shlex.split(line, comments=True)
        if not words:
            continue
        value = line.partition("#")[0].strip()
        section = re.fullmatch(r"\[\s*([A-Za-z0-9_.-]+)\s*\]", value)
        if section and not pg:
            name = section[1]
            require(name not in sections and name.lower() != "default")
            current = sections[name] = {}
            continue
        key, sep, raw = value.partition("=")
        key = key.strip()
        if mysql:
            key = key.replace("-", "_").lower()
        require(sep and re.fullmatch(r"[\w.-]+", key) and key not in current)
        require(key not in ("include", "include_if_exists", "include_dir") and not key.startswith("."))
        parts = shlex.split(raw)
        require(len(parts) == 1 and "$" not in raw and "{" not in raw and "#" not in parts[0])
        current[key] = parts[0]
    return sections


def openssl(source):
    table = sections(source)
    root = table.pop("")
    start = table.pop(root["openssl_conf"])
    conf = table.pop(start["ssl_conf"])
    target = table.pop(conf["system_default"])
    require(target.keys() <= {"MinProtocol", "MaxProtocol", "Groups", "CipherString", "SignatureAlgorithms"})
    versions = [target[k] for k in ("MinProtocol", "MaxProtocol") if k in target]
    groups = target["Groups"].split(":") if "Groups" in target else None
    return refute([tls(sorted(set(versions)) or None, groups)])


def blocks(tokens, depth=0):
    require(depth <= 32)
    result, args = [], []
    for token in tokens:
        if token == "}":
            require(depth and not args)
            return result
        if token in (";", "{"):
            require(args)
            result.append((args[0], args[1:], blocks(tokens, depth+1) if token == "{" else None))
            args = []
        else:
            args.append(token)
    require(not args and depth == 0)
    return result


def nginx_tokens(source):
    # Quotes delimit an argument. Escaped punctuation is data, never a block
    # delimiter. Do not canonicalise escaped settings into accepted literals.
    pos = 0
    while pos < len(source):
        char = source[pos]
        if char.isspace():
            pos += 1
        elif char == "#":
            pos = source.find("\n", pos)
            if pos < 0:
                break
        elif char in "{};":
            yield char
            pos += 1
        else:
            start = pos
            quote = None
            while pos < len(source):
                char = source[pos]
                if char == "\\":
                    pos += 2
                    require(pos <= len(source))
                    continue
                if quote:
                    if char == quote:
                        quote = None
                elif char in "'\"":
                    quote = char
                elif char.isspace() or char in "{};":
                    break
                pos += 1
            require(not quote)
            yield source[start:pos]


def nginx(source):
    require("\x00" not in source)
    tree = blocks(nginx_tokens(source))
    contexts = [tree] + [body for key, _, body in tree if key == "http" and body is not None]
    decisions = []
    for scope in contexts:
        for label, _, body in scope:
            if label != "server" or body is None:
                continue
            listen = [args for k, args, _ in body if k == "listen"]
            require(not any(k in {"include", "ssl_conf_command"} for k, _, _ in body))

            fields = unique((k, args) for k, args, _ in body if k == "ssl" or k.startswith("ssl_"))
            require(not any("$" in v for args in fields.values() for v in args))
            if not (any("ssl" in args for args in listen) or (listen and fields.get("ssl") == ["on"])):
                continue
            curves = None
            if "ssl_ecdh_curve" in fields:
                groups, = fields["ssl_ecdh_curve"]
                curves = groups.split(":")
            decisions.append(tls(fields.get("ssl_protocols"), curves))
    return refute(decisions)


def db(kind, files):
    # Incomplete supplied bundles only refute a directly written server rule.
    role, = files
    source = files[role].decode()
    if kind == "pg" and role == "pg_hba.conf":
        denied = False
        for line in source.splitlines():
            items = shlex.split(line, comments=True)
            if not items or items[0] in ("local", "hostssl"):
                continue
            require(len(items) >= 5 and items[0] in ("host", "hostnossl"))
            require(items[4] in {"trust", "md5", "password", "scram-sha-256", "reject"})
            if items[1:3] == ["all", "all"] and items[4] != "reject":
                ipaddress.ip_network(items[3])
                denied = True
        return BAD if denied else UNKNOWN
    if kind == "pg" and role == "postgresql.conf":
        conf = sections(source, pg=True)[""]
        require("ssl_groups" not in conf or "ssl_ecdh_curve" not in conf)
        group = conf.get("ssl_groups") or conf.get("ssl_ecdh_curve")
        versions = [conf["ssl_min_protocol_version"]] if "ssl_min_protocol_version" in conf else None
        return BAD if conf.get("ssl") == "off" else refute([tls(versions, group.split(":") if group else None)])
    if kind == "mysql" and role == "my.cnf":
        cfg = sections(source, mysql=True)["mysqld"]
        version = cfg.get("tls_version")
        if version is not None:
            versions = tokens(version.split(","))
            require(versions <= {"TLSv1.2", "TLSv1.3"})
            if "TLSv1.2" in versions:
                return BAD
        if cfg.get("require_secure_transport", "").upper() in ("OFF", "FALSE", "0"):
            return BAD
    return UNKNOWN


def inspect(kind, raw):
    if isinstance(raw, dict):
        if kind.startswith("node-"):
            return node(kind, raw)
        if kind in ("pg", "mysql"):
            return db(kind, raw)
        role, = raw
        if (kind, role) == ("openssl", "openssl.cnf"):
            return openssl(raw[role].decode())
        if (kind, role) == ("nginx", "nginx.conf"):
            return nginx(raw[role].decode())
        return UNKNOWN
    if kind in ("go", "go-tls", "go-keygen"):
        return go(kind, raw)
    if kind in ("java", "java-code"):
        return java(raw)

    if kind in ("kms-python", "pycrypto", "pyjwt"):
        return python_source(kind, raw)
    if kind.startswith("k8s"):
        return kubernetes(kind, raw)
    if kind in ("aws-edge-tf", "kms-terraform"):
        return terraform(kind, raw)
    if kind.startswith("aws-edge-cfn") or kind == "kms-cfn":
        return cloudformation(kind, raw)
    return UNKNOWN


def extract(kind, raw, native=None):
    """Combine fresh native evidence and a conservative counterexample search."""
    summary = kind in ("pyjwt", "pycrypto", "kms-cfn", "kms-terraform", "kms-python")
    abstain = NO_SITE if summary else UNKNOWN
    try:
        if isinstance(raw, dict):
            require(len(raw) <= 4 and sum(map(len, raw.values())) <= 1048576)
        else:
            require(len(raw) <= (524288 if summary else 131072))
            raw.decode()
        if native is not None and native != abstain:
            if kind in ("go", "go-tls", "go-keygen"):
                go(kind, raw)
            elif kind in ("k8s", "k8s-json", "k8s-yaml", "k8s-envoy", "k8s-ingress-nginx-configmap", "kms-cfn"):
                documents(kind, raw)
            elif kind in ("kms-terraform", "aws-edge-tf"):
                syntax("hcl", raw)
            elif kind.startswith("node-"):
                syntax("javascript", next(iter(raw.values())))
            return None
        state = inspect(kind, raw)
        if summary:
            return PROHIBITED if state == BAD else NO_SITE
        return state
    except (ValueError, TypeError, KeyError, IndexError, AttributeError, SyntaxError, RecursionError,
            OverflowError, StopIteration):
        return abstain

