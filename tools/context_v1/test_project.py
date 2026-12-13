"""Author tests. Run python3.14 -BS -m tools.context_v1.test_project PATH_TO_TRUSTED_CHECKOUT."""
from pathlib import Path
import sys
import unittest


sys.path.insert(0, str(Path(__file__).resolve().parent))
from reader import load, project, structured

here = Path(__file__).resolve().parent
repo = Path(sys.argv.pop(1)).resolve()
resolve = project.resolve


PH = "PasswordHasher(type=Type.ID,time_cost=TIME,memory_cost=65536,parallelism=1,hash_len=32,salt_len=16)"
LIB = "from argon2 import PasswordHasher, Type\n"
APP = """from fastapi import FastAPI
from hooks import audit
def create_app():
    app = FastAPI()
    app.middleware('http')(audit)
    return app
"""
HANDLER = """async def audit(request, call_next):
    h = """ + PH + """
    return await call_next(request)
"""
KMS = "arn:aws:kms:eu-west-2:123456789012:key/12345678-1111-2222-aaaa-bbcccccccccc"
BUCKET = 'resource "aws_s3_bucket" "state" { bucket = "company-state" }\n'
BACKEND = """terraform {
  backend "s3" {
    bucket = "company-state"
    region = "eu-west-2"
    key = "terraform.tfstate"
    encrypt = true
    kms_key_id = "%s"
  }
}
""" % KMS
SSE = """resource "aws_s3_bucket_server_side_encryption_configuration" "state" {
  bucket = aws_s3_bucket.state.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "aws:kms"
      kms_master_key_id = local.arn
    }
  }
}
"""
VAR = """variable "flag" {
  type = bool
  default = true
  validation {
    condition = var.flag == true
    error_message = "Must be enabled"
  }
}
"""
PAB = """resource "aws_s3_bucket_public_access_block" "state" {
  bucket = aws_s3_bucket.state.id
  block_public_acls = local.setting
  block_public_policy = true
  ignore_public_acls = true
  restrict_public_buckets = true
}
"""
TLS_DOC = """data "aws_iam_policy_document" "secure" {
  statement {
    effect = "Deny"
    actions = ["s3:*"]
    resources = ["arn:aws:s3:::company-state", "arn:aws:s3:::company-state/*"]
    principals {
      type = "*"
      identifiers = ["*"]
    }
    condition {
      test = "Bool"
      variable = "aws:SecureTransport"
      values = ["false"]
    }
  }
}
"""
TLS_POLICY = """resource "aws_s3_bucket_policy" "state" {
  bucket = aws_s3_bucket.state.id
  policy = data.aws_iam_policy_document.secure.json
}
"""
READ = '{"Statement":{"Effect":"Allow","Action":"s3:GetObject","Resource":"arn:aws:s3:::company-state/a"}}'
IAM = """data "aws_iam_policy_document" "readonly" {
  statement {
    effect = "Allow"
    actions = ["s3:GetObject"]
    resources = ["arn:aws:s3:::company-state/a"]
  }
  statement {
    effect = "Deny"
    actions = ["s3:*"]
    resources = ["*"]
  }
}
"""
MANAGED = """resource "aws_iam_policy" "access" {
  name = "read"
  policy = data.aws_iam_policy_document.readonly.json
}
"""
SET = "ALTER TABLE docs ENABLE ROW LEVEL SECURITY;\nALTER TABLE docs FORCE ROW LEVEL SECURITY;"
CLAUSE = "(tenant_id = current_setting('app.tenant', true)::uuid)"
POLICY = f"CREATE POLICY tenant ON docs AS RESTRICTIVE FOR ALL USING {CLAUSE} WITH CHECK {CLAUSE};"


class ResolverTests(unittest.TestCase):
    def expect(self, slug, files, expected=True):
        c = load(repo / "tools" / "collectors" / ("lh_" + slug.replace("-", "_") + "_v2.py"))
        target = next(iter(files))
        raw = {f: v.encode() for f, v in files.items()}
        v = resolve(slug, target, raw, c)
        self.assertEqual(v, resolve(slug, target, dict(reversed(raw.items())), c))
        self.assertIs(None if v is None else all(v), expected, v)

    def test_constants(self):
        entry = LIB + "from settings import TIME\nh = " + PH
        for value, verdict in [("3", True), ("1", False), ("3\nTIME = 1", None), ("eval('4')", None)]:
            self.expect("argon2id-params", {"main.py": entry, "settings.py": "TIME = " + value}, verdict)

    def test_middleware(self):
        files = {"app.py": APP, "hooks.py": LIB + "from settings import TIME\n" + HANDLER,
                 "settings.py": "TIME = 5"}
        self.expect("argon2id-params", files)
        for app in (APP.replace("app.middleware", "if debug: app.middleware"),
                    APP.replace("(audit)", "(stale)"), APP.replace("return app", "return FastAPI()"),
                    APP.replace("from hooks", "from missing"), APP + "import importlib\n"):
            self.expect("argon2id-params", {**files, "app.py": app}, None)
        self.expect("argon2id-params", {**files, "stale.py": HANDLER}, None)
        self.expect("argon2id-params", {**files, "argon2.py": "Type = 'ID'"}, None)

    def test_decorator(self):
        app = "from fastapi import FastAPI\nfrom settings import TIME\napp = FastAPI()\n"
        body = LIB + app + '@app.middleware("http")\n' + HANDLER
        self.expect("argon2id-params", {"app.py": body, "settings.py": "TIME = 5"})
        self.expect("argon2id-params", {"app.py": body.replace("@app", "@other"), "settings.py": "TIME = 5"}, None)

    def test_class(self):
        app = APP.replace("middleware('http')(audit)", "add_middleware(audit)")
        hook = (LIB + "from starlette.middleware.base import BaseHTTPMiddleware\n"
                "class audit(BaseHTTPMiddleware):\n"
                "    async def dispatch(self, request, call_next):\n"
                "        h = " + PH.replace("TIME", "3") + "\n"
                "        return await call_next(request)")
        self.expect("argon2id-params", {"app.py": app, "hooks.py": hook})
        self.expect("argon2id-params", {"app.py": app, "hooks.py": hook.replace("dispatch", "unused")}, None)

    def test_flask(self):
        app = APP.replace("fastapi", "flask").replace("FastAPI()", "Flask(__name__)")
        app = app.replace("FastAPI", "Flask").replace("middleware('http')", "before_request")
        hook = LIB + "def audit():\n    h = " + PH.replace("TIME", "3") + "\n    return None\n"
        self.expect("argon2id-params", {"app.py": app, "hooks.py": hook})

    def test_tls(self):
        entry = """import ssl
import settings
def connect(sock):
    ctx = ssl.create_default_context()
    ctx.check_hostname = settings.VERIFY
    ctx.verify_mode = ssl.CERT_REQUIRED
    return ctx.wrap_socket(sock, server_hostname=settings.HOST)
"""
        for v, result in [("True", True), ("False", False), ("getattr(x, 'flag')", None)]:
            self.expect("tls-client-verify", {"main.py": entry,
                        "settings.py": f"VERIFY = {v}\nHOST = 'mail.example.org'"}, result)

    def test_bindings(self):
        entry = """from sqlalchemy import text
from queries import LOOKUP
def lookup(conn, uid):
    return conn.execute(text(LOOKUP), {"id":uid}).first()
"""
        for name, result in [("id", True), ("other", False)]:
            self.expect("sqlalchemy-binds", {"main.py": entry,
                        "queries.py": f"LOOKUP = 'SELECT name FROM people WHERE id = :{name}'"}, result)
        self.expect("sqlalchemy-binds", {"main.py": entry.replace("uid):", "LOOKUP, uid):"),
                    "queries.py": "LOOKUP = 'SELECT name FROM people WHERE id = :id'"}, None)

    def test_kms(self):
        files = {"backend.tf": BACKEND, "sse.tf": SSE, "buckets.tf": BUCKET,
                 "locals.tf": 'locals { arn = "' + KMS + '" }'}
        self.expect("terraform-kms-state", files)
        self.expect("terraform-kms-state", {**files, "backend.tf": BACKEND.replace("true", "false")}, False)
        self.expect("terraform-kms-state", {**files, "backend.tf": BACKEND.replace(f'"{KMS}"', "local.arn")}, None)
        self.expect("terraform-kms-state", {**files, "buckets.tf": BUCKET.replace("company", "other")}, None)

    def test_provider(self):
        provider = ('provider "aws" {\n region = "eu-west-2"\n default_tags {\n'
                    '  tags = { "Source" : "Build", Environment = "Test" }\n }\n}\n')
        versions = ('terraform {\n required_version = ">= 1.6"\n required_providers {\n'
                    '  aws = {\n   source = "hashicorp/aws"\n  }\n }\n}\n')
        files = {"main.tf": BACKEND, "provider.tf": provider, "versions.tf": versions}
        self.expect("terraform-kms-state", files)
        self.expect("terraform-kms-state", {**files, "other.tf": provider}, None)
        self.expect("terraform-kms-state", {**files, "provider.tf": provider.replace("Environment", "Source")}, None)
        self.expect("terraform-kms-state", {**files, "versions.tf": versions.replace("hashicorp", "other")}, None)

    def test_backend_config(self):
        fields = 'encrypt = true\nkms_key_id = "' + KMS + '"'
        part = BACKEND.replace("    encrypt = true\n", "").replace('    kms_key_id = "' + KMS + '"\n', "")
        self.expect("terraform-kms-state", {"test.s3.tfbackend": fields, "main.tf": part})
        self.expect("terraform-kms-state", {"main.tf": part, "test.s3.tfbackend": fields}, None)
        self.expect("terraform-kms-state", {"test.s3.tfbackend": fields, "main.tf": BACKEND}, None)
        self.expect("terraform-kms-state", {"test.s3.tfbackend": fields.replace("true", "false"),
                                          "main.tf": part}, False)

    def test_public(self):
        files = {"flags.tf": PAB, "buckets.tf": BUCKET, "locals.tf": "locals { setting = var.flag }",
                 "variables.tf": VAR}
        self.expect("s3-public-block", files)
        self.expect("s3-public-block", {**files, "override.tf": VAR}, None)
        self.expect("s3-public-block", {**files, "variables.tf": VAR.replace("==", "= /* note */ =")}, None)
        self.expect("s3-public-block", {**files, "variables.tf": 'variable "flag" { default = true }'}, None)
        self.expect("s3-public-block", {**files, "locals.tf": "locals { setting = local.setting }"}, None)
        self.expect("s3-public-block", {**files, "locals.tf": "locals { setting = false }"}, False)

    def test_s3(self):
        files = {"main.tf": TLS_POLICY, "buckets.tf": BUCKET, "docs.tf": TLS_DOC}
        self.expect("s3-tls-only", files)
        self.expect("s3-tls-only", {**files, "docs.tf": TLS_DOC.replace("false", "true")}, False)
        self.expect("s3-tls-only", {**files, "docs.tf": TLS_DOC.replace("company", "other")}, None)

    def test_policy(self):
        self.expect("aws-iam-read", {"main.tf": MANAGED, "docs.tf": IAM})
        self.expect("aws-iam-read", {"main.tf": MANAGED, "docs.tf": IAM.replace("GetObject", "*")}, False)
        self.expect("aws-iam-read", {"main.tf": MANAGED.replace("readonly", "stale"), "docs.tf": IAM}, None)
        self.expect("aws-iam-read", {"a.json": READ, "b.json": READ.replace("Allow", "Deny")})
        self.expect("aws-iam-read", {"a.json": READ, "b.json": READ.replace("GetObject", "*")}, False)

    def test_document_sources(self):
        link = ('data "aws_iam_policy_document" "group" {\n'
                ' source_policy_documents = [data.aws_iam_policy_document.readonly.json]\n}\n')
        files = {"main.tf": MANAGED.replace("readonly", "group"), "group.tf": link, "read.tf": IAM}
        self.expect("aws-iam-read", files)
        self.expect("aws-iam-read", {**files, "read.tf": IAM.replace("GetObject", "*")}, False)
        self.expect("aws-iam-read", {**files, "group.tf": link.replace("readonly", "group")}, None)
        self.expect("aws-iam-read", {**files, "group.tf": link.replace("source_", "override_")}, None)

    def test_rls(self):
        for mig, verdict in [(SET, True), (SET.replace("ENABLE", "DISABLE"), False),
                             (SET[:-1], None), (SET + SET.replace("docs", "other"), None)]:
            self.expect("postgres-tenant-rls", {"001.sql": mig, "002.sql": "BEGIN;" + POLICY + "COMMIT;"}, verdict)
        self.expect("postgres-tenant-rls", {"001.sql": SET, "rollback.sql": POLICY}, None)
        self.expect("postgres-tenant-rls", {"001.sql": SET, "002.sql": "-- +goose Down\n" + POLICY}, None)
        self.expect("postgres-tenant-rls", {"001.sql": SET, "002.sql": POLICY.replace("true", "", 1)}, None)

    def test_schema_prefix(self):
        create = "CREATE TABLE docs (id bigint PRIMARY KEY, tenant_id uuid NOT NULL, name text);"
        files = {"001.sql": create, "002.sql": SET, "003.sql": POLICY}
        self.expect("postgres-tenant-rls", files)
        self.expect("postgres-tenant-rls", {**files, "001.sql": create + create.replace("docs", "more")}, None)
        self.expect("postgres-tenant-rls", {**files, "001.sql": create.replace("uuid", "text")}, None)

    def test_bounds(self):
        for f in [str(Path("..") / "b.json"), "extra/b.json", "A.json", "b.tf", ".hidden.json", "b.JSON"]:
            self.expect("aws-iam-read", {"a.json": READ, f: READ}, None)
        for text in ["", " " * 32769, "\n" * 513, "♟", "\x00"]:
            self.expect("aws-iam-read", {"a.json": READ, "b.json": text}, None)
        self.expect("aws-iam-read", {str(i) + ".json": READ for i in range(33)}, None)


if __name__ == "__main__":
    unittest.main()
