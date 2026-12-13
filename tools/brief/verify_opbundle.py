#!/usr/bin/env python3
"""Re-collect every observation and replay every claim with the pinned Linux kernel."""
import argparse
import base64
import binascii
from contextlib import contextmanager, nullcontext
import hashlib
from functools import cache
import io
import json
import os
from pathlib import Path
import re
import select
import socket
import stat
import subprocess
import sys
import tempfile
import zipfile

# This trusted verifier is the root of trust. Never take a program pin from a bundle.
KIT_SHA256 = "f802134f3ed9b5ac17e717dd38c1d2321038ba2f3a065ab5619fc051da2cbba6"
UNIFIED_SHA256 = "66e227ec00668ba39bfb8dfb39735a744e3da4b125b4852ca98d7c2fdd5f6d8e"
KERNEL_SHA256 = "fbec2e239ed23a073fad41c4dfbb17ab5a28cf590e0617259b42f1274a4b3a4e"
MAX_BUNDLE = 256 << 20
MAX_SELECTED = 96 << 20
LIMIT = 32768
WORDS = {"satisfies": "holds", "violates": "disproven", "unknown": "not_established"}
LABELS = {"holds": "HOLDS UNDER NAMED PREMISES", "disproven": "DISPROVEN",
          "not_established": "NOT ESTABLISHED"}
sys.dont_write_bytecode = True


def require(condition, why):
    if not condition:
        raise ValueError(why)


def canonical(data):
    return (json.dumps(data, sort_keys=True, separators=(",", ":"), allow_nan=False) + "\n").encode()


def sha(raw):
    return hashlib.sha256(raw).hexdigest()


def b64(raw):
    return base64.b64encode(raw).decode("ascii")


def decode(data):
    return base64.b64decode(data, validate=True)


def checksum(filename, digest):
    return f"{digest}  {filename}\n".encode()


def valid_label(name, revision):
    require(re.fullmatch(r"[a-zA-Z0-9_][a-zA-Z0-9_.-]{0,119}", name), "invalid report name")
    require(re.fullmatch(r"(?:[0-9a-f]{40}|[0-9a-f]{64})?", revision), "invalid revision")


def valid_path(path):
    require(type(path) is str and path.isprintable() and
            not set(path.split("/")) & {"", ".", "..", ".git"}, "invalid inventory path")


def read(path):
    return json.loads(path.read_bytes())


def collector_registry(slugs):
    """Static imports from the authenticated kit. Resolve only selected profiles."""
    if "actions-pr-pins" in slugs:
        from tools.collectors import lh_actions_pr_pins
        yield lh_actions_pr_pins
    if "actions-pr-pins-v2" in slugs:
        from tools.collectors import lh_actions_pr_pins_v2
        yield lh_actions_pr_pins_v2
    if "argon2id-params" in slugs:
        from tools.collectors import lh_argon2id_params
        yield lh_argon2id_params
    if "argon2id-params-v2" in slugs:
        from tools.collectors import lh_argon2id_params_v2
        yield lh_argon2id_params_v2
    if "aws-iam-read" in slugs:
        from tools.collectors import lh_aws_iam_read
        yield lh_aws_iam_read
    if "aws-iam-read-v2" in slugs:
        from tools.collectors import lh_aws_iam_read_v2
        yield lh_aws_iam_read_v2
    if "django-drf-perms" in slugs:
        from tools.collectors import lh_django_drf_perms
        yield lh_django_drf_perms
    if "docker-isolation" in slugs:
        from tools.collectors import lh_docker_isolation
        yield lh_docker_isolation
    if "docker-isolation-v2" in slugs:
        from tools.collectors import lh_docker_isolation_v2
        yield lh_docker_isolation_v2
    if "etcd-raft-auth" in slugs:
        from tools.collectors import lh_etcd_raft_auth
        yield lh_etcd_raft_auth
    if "express-jwt-router" in slugs:
        from tools.collectors import lh_express_jwt_router
        yield lh_express_jwt_router
    if "flask-blueprint-auth" in slugs:
        from tools.collectors import lh_flask_blueprint_auth
        yield lh_flask_blueprint_auth
    if "hmac-timing-safe" in slugs:
        from tools.collectors import lh_hmac_timing_safe
        yield lh_hmac_timing_safe
    if "http-cookie-flags" in slugs:
        from tools.collectors import lh_http_cookie_flags
        yield lh_http_cookie_flags
    if "jwt-alg-none" in slugs:
        from tools.collectors import lh_jwt_alg_none
        yield lh_jwt_alg_none
    if "k8s-network-policy" in slugs:
        from tools.collectors import lh_k8s_network_policy
        yield lh_k8s_network_policy
    if "k8s-pod-secctx" in slugs:
        from tools.collectors import lh_k8s_pod_secctx
        yield lh_k8s_pod_secctx
    if "k8s-pod-secctx-v2" in slugs:
        from tools.collectors import lh_k8s_pod_secctx_v2
        yield lh_k8s_pod_secctx_v2
    if "k8s-rbac-reader" in slugs:
        from tools.collectors import lh_k8s_rbac_reader
        yield lh_k8s_rbac_reader
    if "k8s-rbac-reader-v2" in slugs:
        from tools.collectors import lh_k8s_rbac_reader_v2
        yield lh_k8s_rbac_reader_v2
    if "linux-nftables-chain" in slugs:
        from tools.collectors import lh_linux_nftables_chain
        yield lh_linux_nftables_chain
    if "linux-openat2-beneath" in slugs:
        from tools.collectors import lh_linux_openat2_beneath
        yield lh_linux_openat2_beneath
    if "linux-posix-cred-drop" in slugs:
        from tools.collectors import lh_linux_posix_cred_drop
        yield lh_linux_posix_cred_drop
    if "linux-seccomp-bpf" in slugs:
        from tools.collectors import lh_linux_seccomp_bpf
        yield lh_linux_seccomp_bpf
    if "nextjs-csrf-origin" in slugs:
        from tools.collectors import lh_nextjs_csrf_origin
        yield lh_nextjs_csrf_origin
    if "nextjs-server-action" in slugs:
        from tools.collectors import lh_nextjs_server_action
        yield lh_nextjs_server_action
    if "nginx-access-order" in slugs:
        from tools.collectors import lh_nginx_access_order
        yield lh_nginx_access_order
    if "nginx-path-norm" in slugs:
        from tools.collectors import lh_nginx_path_norm
        yield lh_nginx_path_norm
    if "openssh-allow-users" in slugs:
        from tools.collectors import lh_openssh_allow_users
        yield lh_openssh_allow_users
    if "openssl-tls13-strict" in slugs:
        from tools.collectors import lh_openssl_tls13_strict
        yield lh_openssl_tls13_strict
    if "pg-hba-strict" in slugs:
        from tools.collectors import lh_pg_hba_strict
        yield lh_pg_hba_strict
    if "posixpath-traversal" in slugs:
        from tools.collectors import lh_posixpath_traversal
        yield lh_posixpath_traversal
    if "postgres-tenant-rls" in slugs:
        from tools.collectors import lh_postgres_tenant_rls
        yield lh_postgres_tenant_rls
    if "postgres-tenant-rls-v2" in slugs:
        from tools.collectors import lh_postgres_tenant_rls_v2
        yield lh_postgres_tenant_rls_v2
    if "redis-acl-keys" in slugs:
        from tools.collectors import lh_redis_acl_keys
        yield lh_redis_acl_keys
    if "requests-redirect-auth" in slugs:
        from tools.collectors import lh_requests_redirect_auth
        yield lh_requests_redirect_auth
    if "runc-oci-caps" in slugs:
        from tools.collectors import lh_runc_oci_caps
        yield lh_runc_oci_caps
    if "s3-public-block" in slugs:
        from tools.collectors import lh_s3_public_block
        yield lh_s3_public_block
    if "s3-public-block-v2" in slugs:
        from tools.collectors import lh_s3_public_block_v2
        yield lh_s3_public_block_v2
    if "s3-tls-only" in slugs:
        from tools.collectors import lh_s3_tls_only
        yield lh_s3_tls_only
    if "s3-tls-only-v2" in slugs:
        from tools.collectors import lh_s3_tls_only_v2
        yield lh_s3_tls_only_v2
    if "sqlalchemy-binds" in slugs:
        from tools.collectors import lh_sqlalchemy_binds
        yield lh_sqlalchemy_binds
    if "sqlalchemy-binds-v2" in slugs:
        from tools.collectors import lh_sqlalchemy_binds_v2
        yield lh_sqlalchemy_binds_v2
    if "stripe-webhook-hmac" in slugs:
        from tools.collectors import lh_stripe_webhook_hmac
        yield lh_stripe_webhook_hmac
    if "terraform-kms-state" in slugs:
        from tools.collectors import lh_terraform_kms_state
        yield lh_terraform_kms_state
    if "terraform-kms-state-v2" in slugs:
        from tools.collectors import lh_terraform_kms_state_v2
        yield lh_terraform_kms_state_v2
    if "tls-client-verify" in slugs:
        from tools.collectors import lh_tls_client_verify
        yield lh_tls_client_verify
    if "tls-client-verify-v2" in slugs:
        from tools.collectors import lh_tls_client_verify_v2
        yield lh_tls_client_verify_v2
    if "werkzeug-safe-join" in slugs:
        from tools.collectors import lh_werkzeug_safe_join
        yield lh_werkzeug_safe_join


_batch = None


@contextmanager
def batch(root, unified):
    """Serve up to four independent reader streams in one kernel process."""
    global _batch
    if not unified:
        yield
        return
    import multiprocessing
    count = min(len(os.sched_getaffinity(0)), 4)
    counter = multiprocessing.get_context("fork").Value("i", 0)
    channels = []
    with subprocess.Popen([root / "batch", str(count)], cwd=root, stdin=subprocess.DEVNULL,
                          stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
                          env={"LC_ALL": "C", "HOME": root, "TMPDIR": root}) as child:
        try:
            require(select.select([child.stdout], [], [], 10)[0]
                    and child.stdout.readline(7) == b"READY\n", "batch setup failed")
            for _ in range(count):
                stream = socket.socket(socket.AF_UNIX)
                channels.append(stream)
                stream.settimeout(10)
                stream.connect(str(root / "batch.sock"))
            _batch = channels, counter, channels[0]
            yield
            for stream in channels:
                stream.close()
            require(child.wait(timeout=10) == 0 and child.stdout.read(1) == b"",
                    "kernel batch did not finish cleanly")
        except BaseException:
            child.kill()
            raise
        finally:
            _batch = None
            for stream in channels:
                stream.close()


def replay_worker(syntax):
    """Private directory entry point for a fresh, isolated Python interpreter."""
    root = Path(__file__).resolve().parent
    try:
        args = read(root / "request.json")
        digest = args["digest"]
        source = Path(args["source"]) if args["source"] is not None else None
        replay = Replay(root, digest, syntax)
        compact = (root / "input.json").read_bytes()
        request = json.loads(compact)
        if not args["generate"]:
            # The trusted parent computes selectors independently of loading
            # this interpreter. No schedule is read from the bundle itself.
            # Use declared names only to preload static authenticated readers.
            # Require exact set equality against independently selected jobs
            # before processing. No dynamic paths come from these hints.
            replay.load_readers({row["stack"] for row in request["entries"]})
            require(sys.stdin.buffer.read(1) == b"R", "incomplete routing")
            replay.routes = read(root / "routes.json")
        selected = (snapshot(source, replay) if args["generate"] else
                    (request["inventory"], request["sources"], request["skipped"]))
        result = replay.build(request["name"], request["revision"], *selected,
                              source=None if args["generate"] else source, attached=True)
        if args["generate"]:
            (root / "answer.json").write_bytes(canonical(result))
        else:
            require(canonical(result) == compact, "recomputed bundle differs")
        print("verified")
    except Exception as exc:
        sys.exit(str(exc) or "reader failed")


def recompute(data, request, source, generate=False, unified=None, encoded=None):
    """Authenticate before extracting. Standard imports see only these pins and stdlib."""
    digest = sha(data)
    require(digest in (KIT_SHA256, UNIFIED_SHA256), "untrusted runtime")
    if generate:
        require((digest == UNIFIED_SHA256) == unified, "wrong kit for requested mode")
    require(sys.platform == "linux" and os.uname().machine == "x86_64", "requires Linux x86-64")
    require(sys.flags.isolated and sys.flags.no_site and not sys.flags.optimize,
            "run with python3 -IBS and no optimization")
    with tempfile.TemporaryDirectory(prefix="opbrief-") as temp:
        root = Path(temp).resolve()
        from concurrent.futures import ThreadPoolExecutor

        parents = {root}

        def unpack(archive, item):
            valid_path(item.filename)
            dst = root / item.filename
            if dst.parent not in parents:
                dst.parent.mkdir(parents=True, exist_ok=True)
                parents.add(dst.parent)
            with dst.open("xb") as f:
                f.write(archive.read(item))
            if item.filename == "assure-kernel":
                with dst.open("rb") as stream:
                    require(hashlib.file_digest(stream, "sha256").hexdigest() == KERNEL_SHA256,
                            "unexpected ELF")
            if item.filename in executables:
                dst.chmod(0o500)

        executables = {"assure-kernel"}
        if digest == UNIFIED_SHA256:
            executables.add("batch")
        program = root / ("verify_opbundle.py" if digest == UNIFIED_SHA256 else "__main__.py")
        with zipfile.ZipFile(io.BytesIO(data)) as archive, ThreadPoolExecutor(3) as pool:
            require(sum(f.file_size for f in archive.infolist()) <= 128 << 20, "kit too large")
            pending = [pool.submit(unpack, archive, archive.getinfo(name))
                       for name in sorted(executables)]
            # Private kit files used only by the kernel can be extracted
            # while the Python reader loads. The existing barrier below
            # still checks every future before allowing any kernel request.
            delayed = []
            for item in archive.infolist():
                if item.filename.startswith(("pins/", "kernel/", "claims/")):
                    delayed.append(item)
                elif item.filename not in executables:
                    unpack(archive, item)

            def unpack_remaining():
                for item in delayed:
                    unpack(archive, item)

            pending.append(pool.submit(unpack_remaining))
            with program.open("xb") as f:
                f.write(Path(__file__).read_bytes())
            supplied = None if source is None else str(source.absolute())
            (root / "input.json").write_bytes(canonical(request) if generate else request)
            (root / "request.json").write_bytes(canonical(dict(generate=generate,
                                                               digest=digest, source=supplied)))
            # Directory execution gives this trusted kit a private import root.
            with subprocess.Popen([sys.executable, "-IBS", root], stdin=subprocess.PIPE,
                                  stdout=subprocess.PIPE, stderr=subprocess.PIPE, cwd=root,
                                  env={"LC_ALL": "C", "HOME": root, "TMPDIR": root}) as child:
                try:
                    result = None if generate else json.loads(request)
                    if not generate:
                        selector = Selector(root)
                        routes = {}
                        for path, encoded_source in result["sources"].items():
                            # A multiple of four decodes to complete triples.
                            # The child verifies the entire base64 string, length,
                            # digest and inventory before dispatching any job.
                            prefix = decode(encoded_source[:4 * ((LIMIT + 3) // 3)])
                            routes[path] = selector.select(path, prefix[:LIMIT+1])
                        (root / "routes.json").write_bytes(canonical(routes))
                        child.stdin.write(b"R")
                        child.stdin.flush()
                    for task in pending:
                        task.result()
                    child.stdin.write(b"1")
                    child.stdin.flush()
                    # Decode the original transport spelling in parallel with
                    # replay. Canonical alphabet and pad bits were checked first.
                    kit_text = b64(data) if generate else str(encoded, "ascii")
                    stdout, stderr = child.communicate()
                except BaseException:
                    child.kill()
                    raise
                require(child.returncode == 0 and stdout == b"verified\n",
                        stderr.decode("utf-8", "replace")[:500])
        if generate:
            result = read(root / "answer.json")
        result["kit_b64"] = kit_text
        return result


def fail_walk(exc):
    raise exc


def snapshot(target, replay):
    """Bind all regular file contents. Never traverse links, import or run target code."""
    require(target.is_dir() and not target.is_symlink(), "expected a directory, not a symlink")
    target = target.resolve()
    require(not replay.root.is_relative_to(target), "set TMPDIR outside the target")
    inventory, sources, skipped = {}, {}, []
    total = 0
    for directory, dirs, files, fd in os.fwalk(target, onerror=fail_walk, follow_symlinks=False):
        for name in sorted(dirs + files):
            if name == ".git":
                if name in dirs:
                    dirs.remove(name)
                continue
            path = (Path(directory) / name).relative_to(target).as_posix()
            valid_path(path)
            mode = os.stat(name, dir_fd=fd, follow_symlinks=False).st_mode
            if stat.S_ISDIR(mode):
                continue
            if not stat.S_ISREG(mode):
                if name in dirs:
                    dirs.remove(name)
                skipped.append(path)
                continue
            with os.fdopen(os.open(name, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK,
                                   dir_fd=fd), "rb") as stream:
                before = os.fstat(stream.fileno())
                require(stat.S_ISREG(before.st_mode), "file type changed")
                prefix = stream.read(LIMIT + 1)
                h = hashlib.sha256(prefix)
                selected = bool(replay.select(path, prefix))
                if selected:
                    total += before.st_size
                    require(total <= MAX_SELECTED, "selected source exceeds 96 MiB")
                    body = stream.read(before.st_size + 1)
                    require(len(prefix) + len(body) == before.st_size, "source changed")
                    h.update(body)
                    sources[path] = b64(prefix + body)
                else:
                    for chunk in iter(lambda: stream.read(1 << 20), b""):
                        h.update(chunk)
                after = os.fstat(stream.fileno())
                require((before.st_size, before.st_ctime_ns) == (after.st_size, after.st_ctime_ns),
                        "source changed during read")
                inventory[path] = h.hexdigest()
    return inventory, sources, sorted(skipped)


def describe_stop(fn, state, statement, text):
    """Explain the failing guard. Do not quote values from the input."""
    if fn == "_fields" and {"obj", "mandatory", "optional"}.issubset(state):
        obj = state["obj"]
        if type(obj) is not dict:
            return "Expected a mapping of named fields."
        needed = set(state["mandatory"].split())
        missing = sorted(needed - obj.keys())
        if missing:
            return "Required fields are missing. Expected " + ", ".join(missing) + "."
        extra = sorted(obj.keys() - needed - set(state["optional"].split()))
        if extra:
            safe = [k for k in extra if re.fullmatch(r"[a-z][a-zA-Z_-]{0,31}", k)]
            if len(safe) == len(extra):
                return "Unsupported fields in this mapping include " + ", ".join(safe[:5]) + "."
            return f"This mapping has {len(extra)} unsupported fields."
    if fn == "_units":
        if "allowed_imports" in statement:
            return "An import is outside the supported set or rebinds a name."
        if "Import" in statement or "symbol" in statement:
            return "The reader requires direct, unaliased imports."
        if "ast.JoinedStr" in statement:
            return "The reader excludes f-strings, starred terms and trees above 10,000 nodes."
    if fn == "module" and "#" in text and "#" in statement:
        return "The Python reader excludes comment markers."
    if fn == "_literal" and "x.isascii" in statement:
        return "A string contains a non-ASCII character or a substitution marker."
    if fn == "_hcl_tokens" and "pos" in state:
        return f"The literal HCL grammar stopped at character {state['pos'] + 1}."
    common = {"_bool": "Expected a literal Boolean.",
              "_list": "Expected a nonempty list.",
              "_mapping": "Expected a nonempty mapping.",
              "_str": "A string is missing, dynamic or outside the accepted pattern.",
              "_pairs": "A mapping key is empty, repeated, nonliteral or a merge directive.",
              "_constant": "Expected a typed literal argument.",
              "strict_yaml": "Expected a single supported YAML or JSON document.",
              "strict_json": "Expected strict JSON with distinct keys.",
              "strict_yaml_documents": "The YAML stream is malformed or uses unsupported features."}
    return common.get(fn, "The input is outside the reader’s supported grammar.")


def trace_guard(module, exc):
    """Keep a single collector coordinate, never a traceback or a target value."""
    location = None
    chain = exc.__traceback__
    while chain:
        frame = chain.tb_frame
        if frame.f_globals is module.__dict__ and frame.f_code.co_name != "require":
            state = {k: frame.f_locals[k] for k in ("mandatory", "optional", "obj", "pos")
                     if k in frame.f_locals}
            location = chain.tb_lineno, frame.f_code.co_name, state
        chain = chain.tb_next
    return location


def refusal(module, raw, lines, guard):
    """Locate a rejection without changing the collector or its adjudicated fact."""
    if len(raw) > LIMIT:
        return f"The {len(raw)}-byte file exceeds the 32768-byte limit."
    if not raw:
        return "The selected file is empty."
    bad = re.search(rb"[^\t\r\n -~]|\r(?!\n)", raw)
    if bad:
        return f"Byte {bad.start()+1} is outside the permitted ASCII and line-ending grammar."
    text = raw.decode("ascii").replace("\r\n", "\n")
    if len(text.splitlines()) > 512:
        return "Line 513 exceeds the single-file grammar."
    location = [guard] if guard else []
    parser = getattr(module, "parse_" + module.KIND.replace("-", "_"), None)
    if parser is None:
        parser = module.decide

    def trace(frame, event, arg):
        if frame.f_code is parser.__code__:
            if event == "return":
                location.append((frame.f_lineno, frame.f_code.co_name, {}))
            return trace
        return None

    previous = sys.gettrace()
    try:
        if parser is getattr(module, "decide", None):
            sys.settrace(trace)
        if not guard:
            parser(text)
    except (ValueError, TypeError, KeyError, IndexError, AttributeError,
            SyntaxError, RecursionError, OverflowError, MemoryError, StopIteration) as exc:
        seen = trace_guard(module, exc)
        if seen:
            location.append(seen)
    finally:
        sys.settrace(previous)
    if location:
        n, fn, state = location[-1]
        statement = lines[n-1].strip()
        if statement.startswith(("return None", "raise ")) and n > 1:
            statement = lines[n-2].strip() + " " + statement
        reason = describe_stop(fn, state, statement, text)
        return f"{reason} Reader guard at {Path(module.__file__).name}:{n} — {statement}"
    return f"{module.KIND} returned unknown without a complete observation."


def run_kernel(command, work, profile, stdin=subprocess.DEVNULL):
    if command[1] == "check" and _batch is not None:
        require(command[2 : : 2] == ["--profile", "--pinned", "--facts-file", "--out"]
                and stdin == subprocess.DEVNULL, "invalid facts request")
        fields = [os.fsencode(field) for field in command[3 : : 2]]
        require(all(0 < len(v) <= 4096 and b"\0" not in v for v in fields), "invalid batch field")
        stream = _batch[2]
        stream.sendall(b"\0".join(fields) + b"\0")
        response = bytearray()
        while len(response) < 3:
            chunk = stream.recv(3 - len(response))
            require(chunk, "kernel refused " + profile)
            response.extend(chunk)
        require(response == b"OK\n", "invalid kernel response")
        return
    with subprocess.Popen(command, stdin=stdin, stdout=subprocess.DEVNULL,
                          stderr=subprocess.DEVNULL, close_fds=True,
                          env={"LC_ALL": "C", "HOME": work, "TMPDIR": work}) as child:
        try:
            # Wait for actual process exit without CPython's exponential sleep.
            fd = os.pidfd_open(child.pid)
            try:
                poll = select.poll()
                poll.register(fd, select.POLLIN)
                if not poll.poll(10000):
                    raise subprocess.TimeoutExpired(command, 10)
            finally:
                os.close(fd)
            require(child.wait() == 0, "kernel refused " + profile)
        except BaseException:
            child.kill()
            raise


@contextmanager
def claim_directory(root):
    """Fresh private directory per call. Never reuse outputs, even on failure."""
    folder = Path(tempfile.mkdtemp(dir=root))
    try:
        yield folder
    finally:
        # These directories contain only flat outputs of the pinned kernel.
        # Refuse unexpected directories instead of walking recursive trees.
        for name in os.listdir(folder):
            os.unlink(os.path.join(folder, name))
        os.rmdir(folder)


def kernel_claim(root, slug, info, facts):
    profile = "lh/" + slug
    encoded = (json.dumps(facts, allow_nan=False) + "\n").encode("ascii")
    digest = sha(encoded)
    with claim_directory(root) as folder:
        work = str(folder)
        original, output = folder / "collector.json", folder / "claims.json"
        original.write_bytes(encoded)
        command = [root / "assure-kernel", "check", "--profile", profile,
                   "--pinned", root / "pins" / slug, "--facts-file", original, "--out", output]
        run_kernel(command, work, profile)
        claim_raw = output.read_bytes()
        claims = json.loads(claim_raw)
        answer = read(folder / "answer.json")
        stamp = answer["stamp"]
        maker = info["maker"]
        require(stamp["mode"] == "served" and
                stamp["facts_sha256"] == digest == sha((folder / "facts.json").read_bytes()) and
                [f for f in answer["facts"] if f["producer"] != "evaluator"] == facts and
                read(folder / "names.json") == dict(
                    schema="assure-core.check.collected/v1", profile=profile, facts_sha256=digest,
                    collectors=[dict(kind=maker["kind"], **maker["maker"]["collector"])]),
                "kernel input or collector mismatch")
    line, = claims["claims"]
    footing, = claims["premises"]
    pid = info["premise"]["id"]
    word = line["word"]
    judged = word != "not_established"
    refs = [pid] if judged else []
    require(claims["schema"] == "assure-core.claims/v3" and claims["profile_id"] == profile
            and claims["counts"]["claims"] == claims["counts"][word] == 1
            and claims["judged_claims"] == int(judged) and claims["premise_floor"] == "general"
            and line["obligation_id"] == "HARVEST-" + slug.upper() and line["theorem"] is None
            and word == WORDS[facts[0]["values"]["decision"]], "kernel claim mismatch")
    require(footing["id"] == pid and footing["meets_floor"] is True and
            footing["footing"]["grade"] == "genesis" and line["premise_ids"] == refs
            and [r["premise_id"] for r in line["held_at"]] == refs
            and all(r["grade"] == "genesis" for r in line["held_at"]), "unbound premise")
    if word == "disproven":
        require(any(w["id"] == facts[0]["id"] for w in line["counterexample"]["facts"]),
                "missing counterexample")
    return dict(kernel_word=word, verdict=LABELS[word], kernel_claim=line,
                fact_sha256=digest, claim_sha256=sha(claim_raw))


def start_worker(replay):
    """Only forked workers install this read-only CPython observer.

    Capture the exception handled by project() during facts(), saving a
    second parse for diagnostics. Neither the program nor its fact changes.
    """
    global _worker, _batch
    if _batch is not None:
        channels, counter, _ = _batch
        with counter.get_lock():
            index = counter.value
            counter.value += 1
        require(index < len(channels), "unexpected replacement reader")
        os.sched_setaffinity(0, {sorted(os.sched_getaffinity(0))[index]})
        _batch = channels, counter, channels[index]
    _worker = replay
    replay.monitored = None
    if not replay.unified and hasattr(sys, "monitoring"):
        mon = sys.monitoring
        if mon.get_tool(4) is None:
            def observe(code, offset, exc):
                m = replay.monitored
                if m is not None and code is m.project.__code__:
                    replay.guard = trace_guard(m, exc)

            mon.use_tool_id(4, "brief")
            mon.register_callback(4, mon.events.EXCEPTION_HANDLED, observe)
            mon.set_events(4, mon.events.EXCEPTION_HANDLED)


def run_group(group):
    """Give identical source bytes to the same worker. Keep every kernel call."""
    _worker.group_cache = {}
    try:
        return [_worker.entry(*args) for args in _worker.tasks[group]]
    finally:
        _worker.group_cache = None


def check_source():
    return snapshot(_worker.reference[0], _worker) == _worker.reference[1]


@cache
def keywords(pattern):
    """Sound ASCII fast rejection for the simple literal alternatives in this kit."""
    text = pattern.removeprefix(r"\b").removesuffix(r"\b")
    if text.startswith("(?:") and text.endswith(")"):
        text = text[3:-1]
    if re.fullmatch(r'[a-zA-Z0-9_: "]+(?:\|[a-zA-Z0-9_: "]+)*', text):
        return text.lower().split("|")
    return ()



# Each listed pattern requires at least one of the indicated ASCII strings.
# Always run the complete rule when a match remains possible.
PQC_HINTS = {
    r"(?:^|\s)-Djdk\.tls\.": ("-djdk.tls.",),
    r"AWS::(?:ElasticLoadBalancingV2|CloudFront|CertificateManager)::": ("aws::",),
    r"\bserver(?>\s*):": ("server",),
    r"\bssl(?>\s*):": ("ssl",),
    r"envoy\.extensions\.transport_sockets\.tls": ("envoy.extensions.",),
    r'(?:"?apiVersion"?(?>\s*):|envoy\.extensions\.transport_sockets\.tls)':
        ("apiversion", "envoy.extensions."),
}


def pqc_selected(rule, name, text, folded):
    if name in rule.get("exclude_names", ()):
        return False
    if "names" in rule and name not in rule["names"]:
        return False
    if "suffixes" in rule and not name.endswith(tuple(rule["suffixes"])):
        return False

    def matches(patterns):
        for pattern in patterns:
            keys = PQC_HINTS.get(pattern) or keywords(pattern)
            if folded is not None and keys and not any(k in folded for k in keys):
                return False
            if not re.search(pattern, text, re.IGNORECASE):
                return False
        return True

    return matches(rule.get("all_of", ())) and not any(map(matches, rule.get("none_of", ())))


def pqc_routes(catalog, name, text, folded):
    """Match one declaration at a time. Never infer a project or merge siblings."""
    for slug, info in catalog.items():
        if text:
            units = info["units"]
        else:
            units = info["_named"]
        for unit in units:
            if any(pqc_selected(rule, name, text, folded) for rule in unit["select"]):
                yield slug, unit["kind"], unit["role"], unit["max_bytes"]
        for group in info["groups"]:
            if name in group["triggers"]:
                yield slug, group["kind"], name, group["max_bytes"]


def assumption(statement, grade):
    return dict(id=sha(canonical([grade, statement])), statement=statement, grade=grade)


def pqc_entry(replay, path, raw, slug, kind, role, limit):
    """Reproduce the native evidence. Never accept a caller-supplied native verdict."""
    pq, extract = replay.pq, replay.extract
    info = replay.catalog[slug]
    profile = pq.PROFILE[kind]
    require(profile == info["profile"] and bool(role) == (profile in pq.FRAMED), "PQC route")
    source = {role: raw} if role else raw
    payload = pq.frame_sources(source) if role else raw
    require(len(payload) <= limit, "PQC declaration exceeds input limit")
    pinned = pq.PROFILES_DIR / profile
    with claim_directory(replay.root) as folder:
        d = str(folder)
        # Same native invocation and framing as pqc_check.check_source.
        # A regular private file avoids a pipe and a polling sleep per observation.
        output = folder / "claims.json"
        command = [replay.root / "assure-kernel", "pqc-check", "--kind", kind,
                   "--pinned", pinned, "--out", output]
        if kind in pq.PYTHON_ROOTS:
            command.extend(["--python", sys.executable,
                            "--snapshot", replay.root / "tools/pqc_ast_snapshot.py"])
        with tempfile.TemporaryFile(dir=folder) as src:
            src.write(payload)
            src.seek(0)
            run_kernel(command, d, profile, src)
        native_claim_raw = output.read_bytes()
        native_claim = json.loads(native_claim_raw)
        original, = native_claim["claims"]
        require(original["obligation_id"] == pq.OBLIGATION[profile]
                and original["word"] in LABELS, "native PQC claim")
        facts = (folder / "facts.json").read_bytes()
        claim_raw = native_claim_raw
        receipt = read(folder / "names.json")
    fact, = json.loads(facts)
    native_digest = sha(facts)
    raw_digest = replay.inventory[path]
    site = sha(kind.encode() + b"\0" + payload) if role else raw_digest
    require(receipt == dict(schema="assure-core.check.collected/v1", profile=profile,
            facts_sha256=native_digest, collectors=[dict(kind=fact["kind"], name="pqc-native-reader",
            sha256="e33a8c93049edf437fba9d9338a640300400fae3d32de8ef291587b161e0d4c5")])
            and fact["status"] == "known" and fact["values"]["site"] == site and not fact["evidence"],
            "unbound native observation")
    keys = ("prohibited", "complete", "nonempty")
    values = fact["values"]
    native = values["state"] if "state" in values else tuple(values[k] for k in keys)
    proposed = extract(kind, source, native)
    if proposed is not None:
        if isinstance(native, str):
            require(proposed in {"unknown", "transition", "disallowed"}, "unexpected structured state")
            values["state"] = proposed
        else:
            require(proposed in ((False, False, False), (True, False, True))
                    and all(type(v) is bool for v in proposed), "unexpected structured summary")
            values.update(zip(keys, proposed, strict=True))
        facts = json.dumps([fact], separators=(",", ":")).encode()
        with claim_directory(replay.root) as folder:
            d = str(folder)
            submitted, output = folder / "input.json", folder / "claims.json"
            submitted.write_bytes(facts)
            run_kernel([replay.root / "assure-kernel", "check", "--profile", profile,
                        "--pinned", pinned, "--facts-file", submitted, "--out", output], d, profile)
            require((folder / "facts.json").read_bytes() == facts, "PQC observation changed")
            claim_raw = output.read_bytes()
    result = native_claim if proposed is None else json.loads(claim_raw)
    claim, = result["claims"]
    word = claim["word"]
    require(result["profile_id"] == profile and claim["obligation_id"] == pq.OBLIGATION[profile]
            and word in LABELS and result["counts"][word] == result["counts"]["claims"] == 1
            and (proposed is None or word != "holds"), "invalid PQC claim")
    known = word != "not_established"
    premises = []
    if claim["premise_ids"]:
        pid, = claim["premise_ids"]
        require(info["premise"]["id"] == pid, "PQC premise mismatch")
        premises.append(dict(info["premise"], grade="genesis"))
    if known:
        for p in claim["unproved"] + claim.get("limits", []):
            premises.append(assumption(p["what"] + " " + p["work"], "unproved"))
        if proposed is not None:
            premises.append(assumption("The research reader correctly extracted this declaration. "
                                       "The kernel evaluated external facts.", "research"))
        require(word != "holds" or premises, "unqualified PQC hold")
    lean = info["lean"]
    row = dict(stack=slug, path=path, line=1,
               end_line=max(1, raw.count(b"\n") + int(not raw.endswith(b"\n"))),
               source_sha256=raw_digest, claim=info["claim"], scope=info["scope"], checks={},
               gap="" if known else "The single-file declaration leaves this policy unresolved.",
               facts=[fact], fact_sha256=native_digest if proposed is None else sha(facts), claim_sha256=sha(claim_raw),
               kernel_claim=claim, kernel_word=word, verdict=LABELS[word], premises=premises,
               input_kind=kind, role=role, profile=profile, native_word=original["word"],
               native_fact_sha256=native_digest, framed_input_sha256=sha(payload) if role else raw_digest,
               reader_mode="native" if proposed is None else "structured",
               theorems=lean["judged" if known else "unknown"],
               lean_source=lean["path"], lean_sha256=lean["sha256"],
               collector_sha256=info["collector_sha256"], rule_pack_sha256=info["rule_pack_sha256"],
               manifest_sha256=info["manifest_sha256"])
    return dict(id=sha(canonical(row)), **row)


class Selector:
    def __init__(self, root):
        self.catalog = read(root / "catalog.json")
        self.names, self.suffixes = {}, {}
        self.pqc = {s: info for s, info in self.catalog.items() if s.startswith("pqc-")}
        self.named_pqc = set()
        self.empty_pqc = False
        for slug, info in self.catalog.items():
            if slug in self.pqc:
                info["_named"] = [u for u in info["units"] if any("names" in r for r in u["select"])]
                self.named_pqc.update(name for unit in info["_named"]
                                      for rule in unit["select"] for name in rule.get("names", ()))
                # A named unit can include additional rules. Keep the full
                # matcher if any unnamed rule can pass on empty content.
                for unit in info["_named"]:
                    for rule in unit["select"]:
                        if "names" not in rule and all(re.search(p, "", re.IGNORECASE)
                                                      for p in rule.get("all_of", ())):
                            self.empty_pqc = True
                self.named_pqc.update(name for group in info["groups"] for name in group["triggers"])
                continue
            for rule in info["select"]:
                for name in rule.get("names", []):
                    self.names.setdefault(name.lower(), set()).add(slug)
                patterns = [(re.compile(p, re.IGNORECASE), keywords(p)) for p in rule.get("all_of", [])]
                for suffix in rule.get("suffixes", []):
                    self.suffixes.setdefault(suffix.lower(), []).append((slug, patterns))

    def select(self, path, prefix):
        name = path.rsplit("/", 1)[-1].lower()
        matches = set(self.names.get(name, ()))
        suffix = "." + name.rsplit(".", 1)[-1] if "." in name else ""
        check_pqc = self.pqc and (prefix or self.empty_pqc or name in self.named_pqc)
        if check_pqc or suffix in self.suffixes:
            text = prefix.decode("utf-8", "replace")
            # The fast test can only reject impossible literal matches.
            # Defer Unicode variants of ASCII i/s/k to the exact regex.
            folded = None if any(c in text for c in "İıſK") else text.lower()
        if suffix in self.suffixes:
            for slug, patterns in self.suffixes[suffix]:
                if all((folded is None or not keys or any(k in folded for k in keys))
                       and p.search(text) for p, keys in patterns):
                    matches.add(slug)
        routes = [(slug,) for slug in sorted(matches)]
        if check_pqc:
            routes.extend(pqc_routes(self.pqc, name, text, folded))
        return routes


class Replay(Selector):
    def __init__(self, root, digest, syntax):
        super().__init__(root)
        self.digest = digest
        self.unified = digest == UNIFIED_SHA256
        self.root = root
        from citations import cite
        self.cite = cite
        self.syntax = syntax
        self.routes = None
        self.group_cache = None

    def load_readers(self, slugs):
        self.loaded = slugs
        self.modules = {Path(m.__file__): m for m in collector_registry(slugs)}
        if any(s.endswith("-v2") for s in slugs):
            from tools.context_v1 import reader
            self.context = reader
        if slugs & self.pqc.keys() and not hasattr(self, "extract"):
            from tools import pqc_check, pqc_structured
            pqc_structured.pqc_syntax.install(self.syntax)
            self.pq = pqc_check
            self.extract = pqc_structured.extract

    @cache
    def collector(self, slug):
        program = self.root / self.catalog[slug]["collector"]
        return self.modules[program], program.read_text(encoding="utf-8").splitlines()

    def entry(self, path, raw, slug, *route):
        if route:
            return pqc_entry(self, path, raw, slug, *route)
        info = self.catalog[slug]
        module, lines = self.collector(slug)
        self.monitored = module if not self.unified and hasattr(module, "project") else None
        self.guard = None
        context = None
        if slug.endswith("-v2"):
            # A group contains exactly one byte string. The pinned collector
            # takes only the module and those bytes. Each path still gets an
            # independent kernel check, claim hash and observation identifier.
            if self.group_cache is None:
                context = self.context.collect(module, raw)
            else:
                if module not in self.group_cache:
                    self.group_cache[module] = self.context.collect(module, raw)
                context = self.group_cache[module]
        raw_digest = self.inventory[path]
        if context:
            require(context["sha256"] == raw_digest, "research observation digest")
        facts = context["facts"] if context else module.facts(raw)
        self.monitored = None
        fact, = facts
        site = ("source:" + raw_digest if len(raw) <= LIMIT else
                "over-limit:" + sha(raw[:LIMIT+1]))
        require(fact["values"]["site"] == site and fact["status"] == "known"
                and fact["kind"] == info["maker"]["kind"] and
                fact["id"] == fact["kind"] + ":" + sha(json.dumps([site]).encode()),
                "collector did not bind the observed bytes")
        answer = kernel_claim(self.root, slug, info, facts)
        known = answer["kernel_word"] != "not_established"
        checks = {}
        if known and hasattr(module, "project"):
            vector = context["checks"] if context else module.project(raw)
            checks = dict(zip(module.PREDICATES, vector, strict=True))
            require(bool(checks) and all(checks.values()) == (answer["kernel_word"] == "holds"),
                    "model predicates disagree")
        gap = ""
        if not known:
            if context:
                gap = ("The input exceeds the 32768-byte file limit." if len(raw) > LIMIT else
                       "No complete decision was available from the v2 single-file readers.")
            else:
                gap = refusal(module, raw, lines, self.guard)
        count = max(1, raw.count(b"\n") + int(not raw.endswith(b"\n")))
        a, b = self.cite(slug, raw, checks) if known and not context else (1, count)
        require(1 <= a <= b <= count, "citation outside source")
        lean = info["lean"]
        row = dict(stack=slug, path=path, line=a, end_line=b, source_sha256=raw_digest,
                   claim=info["claim"], scope=info["scope"], gap=gap, checks=checks, facts=facts,
                   rule_pack_sha256=info["rule_pack_sha256"], manifest_sha256=info["manifest_sha256"],
                   collector_sha256=info["collector_sha256"],
                   premises=[dict(info["premise"], grade="genesis")] if known else [],
                   theorems=lean["judged" if known else "unknown"],
                   lean_source=lean["path"], lean_sha256=lean["sha256"], **answer)
        if context:
            row.update(reader_mode=context["route"], reader_sha256=info["reader_sha256"],
                       profile="lh/" + slug)
            if known and context["route"] != "file":
                row["premises"].append(assumption(
                    "The research reader correctly mapped this declaration to the v2 predicates. "
                    "The pinned profile describes the original collector only.", "research"))
        return dict(id=sha(canonical(row)), **row)

    def build(self, name, revision, inventory, sources, skipped, source=None, *, attached=False):
        valid_label(name, revision)
        require(isinstance(inventory, dict) and isinstance(sources, dict)
                and isinstance(skipped, list) and skipped == sorted(set(skipped))
                and not set(skipped) & set(inventory) and sources.keys() <= inventory.keys(),
                "invalid source inventory")
        for path in skipped:
            valid_path(path)
        for path, digest in inventory.items():
            valid_path(path)
            require(re.fullmatch("[a-f0-9]{64}", digest), "invalid source digest")
            if path not in sources:
                require(not self.select(path, b""), "missing named source")
        jobs, excluded = [], []
        total = 0
        for path in sorted(sources):
            payload = sources[path]
            require(isinstance(payload, str), "invalid source encoding")
            raw = canonical_kit(payload.encode("ascii")) if payload else b""
            total += len(raw)
            require(total <= MAX_SELECTED and sha(raw) == inventory[path],
                    "selected source length or digest mismatch")
            slugs = self.routes[path] if self.routes is not None else self.select(path, raw[:LIMIT+1])
            require(slugs, "source has no applicable selector")
            for route in slugs:
                if len(route) > 1:
                    slug, kind, role, limit = route
                    size = len(raw) + (8 + len(role.encode()) if role else 0)
                    if size > limit:
                        excluded.append(dict(path=path, stack=slug, input_kind=kind,
                                             max_bytes=limit, actual_bytes=size))
                        continue
                jobs.append((path, raw, *route))
        # The selected bytes are immutable. Every job above has already passed
        # the full digest and canonical transport checks, including repeats.
        self.inventory = inventory
        slugs = {job[2] for job in jobs}
        if self.routes is None:
            self.load_readers(slugs)
        else:
            require(slugs == self.loaded, "recomputed bundle differs")
        if attached:
            # Only start kernel work once our parent confirms that both
            # executable files are complete and independently checked.
            require(sys.stdin.buffer.read(1) == b"1", "incomplete runtime")
        with batch(self.root, self.unified) if attached else nullcontext():
            entries = self.replay_jobs(jobs, source, (inventory, sources, skipped))
        counts = dict.fromkeys(["HOLDS", *LABELS.values()], 0)
        for row in entries:
            counts[row["verdict"]] += 1
        extra = {"excluded": excluded} if self.unified else {}
        schema = "openpremise.opbundle/v2" if self.unified else "openpremise.opbundle/v1"
        return dict(schema=schema, name=name, revision=revision, **extra,
                    tree_sha256=sha(canonical(dict(inventory=inventory, skipped=skipped))),
                    lean_version="4.35.0", kernel_sha256=KERNEL_SHA256,
                    kit_b64="", kit_sha256=self.digest, profiles=len(self.catalog),
                    inventory=inventory, skipped=skipped, sources=sources,
                    entries=entries, counts=counts)


    def replay_jobs(self, jobs, source, inventory_tuple):
        workers = min(len(os.sched_getaffinity(0)), 4)
        if len(jobs) >= 40 and workers > 1:
            import multiprocessing
            self.reference = source, inventory_tuple
            groups = {}
            for job in jobs:
                groups.setdefault(job[1], []).append(job)
            # Queue expensive multi-reader groups early. Each worker still
            # replays every observation and submits every kernel request.
            def cost(group):
                weight = sum(3 if job[2].startswith("pqc-") else 1 for job in group)
                return -weight * (4096 + min(len(group[0][1]), LIMIT))

            self.tasks = sorted(groups.values(), key=cost)
            with multiprocessing.get_context("fork").Pool(
                    workers, initializer=start_worker, initargs=(self,)) as pool:
                scan = pool.apply_async(check_source) if source is not None else None
                blocks = pool.map(run_group, range(len(self.tasks)), chunksize=1)
                entries = sorted((row for block in blocks for row in block),
                                 key=lambda row: (row["path"], row["stack"]))
                if scan:
                    require(scan.get(), "source tree or selection mismatch")
        else:
            if source is not None:
                require(snapshot(source, self) == inventory_tuple,
                        "source tree or selection mismatch")
            entries = [self.entry(*args) for args in jobs]
            if len(jobs) >= 40:
                entries.sort(key=lambda row: (row["path"], row["stack"]))
        return entries


def canonical_kit(encoded):
    # Each complete quartet is bijective under strict RFC 4648 decoding.
    # Enforce exact length and re-encode the final quartet to check pad bits.
    data = binascii.a2b_base64(encoded, strict_mode=True)
    require(data and len(encoded) == 4 * ((len(data) + 2) // 3), "invalid kit length")
    tail = len(data) % 3 or 3
    require(base64.b64encode(data[-tail:]) == encoded[-4:], "noncanonical kit padding")
    return data


def verify(path, expected_sha256=None, source=None):
    path = Path(path)
    require(path.is_file() and path.stat().st_size <= MAX_BUNDLE, "invalid bundle size or type")
    with path.open("rb", buffering=0) as stream:
        size = os.fstat(stream.fileno()).st_size
        require(0 < size <= MAX_BUNDLE, "invalid bundle size")
        raw = stream.read(size)
        require(len(raw) == size, "short bundle")
        require(not stream.read(1), "oversized bundle")
    # Hash the entire immutable transport while decoding the kit. Neither
    # extraction nor execution is permitted until both trust checks pass.
    from concurrent.futures import ThreadPoolExecutor
    with ThreadPoolExecutor(1) as pool:
        pending = pool.submit(sha, raw)
        marker = b'},"kernel_sha256":"' + KERNEL_SHA256.encode("ascii") + b'","kit_b64":"'
        start = raw.index(marker) + len(marker)
        end = raw.index(b'"', start)
        encoded = memoryview(raw)[start:end]
        kit = canonical_kit(encoded)
        digest = pending.result()
    if expected_sha256 is not None:
        require(digest == expected_sha256, "trusted SHA-256 mismatch")
    sidecar = path.with_name(path.name + ".sha256")
    if expected_sha256 is None or sidecar.exists():
        expected = checksum(path.name, digest)
        require(sidecar.is_file() and sidecar.stat().st_size == len(expected)
                and sidecar.read_bytes() == expected, "SHA-256 manifest mismatch")
    compact = raw[:start] + raw[end:]
    result = recompute(kit, compact, source, encoded=encoded)
    return result, digest


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("bundle", type=Path)
    parser.add_argument("--expected-sha256", help="trusted digest from outside the package")
    parser.add_argument("--source", type=Path, help="also recompute inventory and source selection")
    args = parser.parse_args()
    try:
        bundle, digest = verify(args.bundle, args.expected_sha256, args.source)
    except Exception as exc:
        parser.exit(1, f"Verification refused. {exc}\n")
    print(canonical(dict(verified=True, sha256=digest, counts=bundle["counts"],
                         replayed=len(bundle["entries"]), source_checked=args.source is not None,
                         externally_anchored=args.expected_sha256 is not None)).decode(), end="")


if __name__ == "__main__":
    if __spec__ is not None and __spec__.name == "__main__":
        # Legacy kit. Only the trusted copy in the private import root uses this entry point.
        replay_worker(None)
    else:
        main()
