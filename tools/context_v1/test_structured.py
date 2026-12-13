"""Single-file structured grammar successes, refusals and violations."""
import json
from pathlib import Path
import sys
import unittest


sys.path.insert(0, str(Path(__file__).resolve().parent))
from reader import load, project, structured

here = Path(__file__).resolve().parent
repo = Path(sys.argv.pop(1)).resolve() if len(sys.argv) > 1 else here.parent.parent


class Structured(unittest.TestCase):
    def examples(self, slug, source, *edits):
        m = load(repo / "tools/collectors" / ("lh_" + slug.replace("-", "_") + "_v2.py"))
        files = [(source, "H")]
        for key, replacement, expected in edits:
            self.assertIn(key, source)
            files.append((source.replace(key, replacement, 1), expected))
        for document, expected in files:
            with self.subTest(slug=slug, expected=expected):
                checks = structured.collect(m, document.encode())
                outcome = "U" if checks is None else "H" if all(checks) else "D"
                self.assertEqual(outcome, expected, (checks, document))

    def test_iam(self):
        policy = json.dumps({"Statement": [{
            "Effect": "Allow", "Principal": "*", "Action": ["s3:GetObject", "s3:GetObjectVersion"],
            "Resource": "arn:aws:s3:::examples-storage/reference.txt",
            "Condition": {"Bool": {"aws:SecureTransport": "true"}}}]})
        for source in (policy, 'resource "aws_iam_policy" "reader" {\n  policy = jsonencode('
                       + policy + ')\n}', 'resource "aws_iam_policy" "reader" {\n  policy = <<END\n'
                       + policy + '\nEND\n}\n'):
            self.examples("aws-iam-read", source,
                          ("GetObjectVersion", "*", "D"), ("reference.txt", "*", "D"),
                          ("reference.txt", "$" + "{var.key}", "U"),
                          ('"Allow"', '"Deny","Effect":"Allow"', "U"),
                          (source, source + "\n" + source, "U"))
        self.examples("aws-iam-read", source, ("  policy", "  count = 0\n  policy", "U"))

    def test_rls(self):
        sql = """BEGIN;
CREATE TABLE public.orders (
  reference uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL
);
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.orders FORCE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS gate ON public.orders;
CREATE POLICY gate ON public.orders AS RESTRICTIVE FOR ALL
USING (tenant_id = current_setting('example.tenant_id')::uuid)
WITH CHECK (tenant_id = current_setting('example.tenant_id')::uuid);
COMMIT;
"""
        self.examples("postgres-tenant-rls", sql,
                      (sql, sql.replace("orders", "customers"), "H"),
                      (" AS RESTRICTIVE", "", "D"), (" FORCE", " NO FORCE", "D"),
                      ("'example.", "'another.", "D"), ("'example.tenant_id'", "'example.tenant_id', true", "U"),
                      ("current_setting", "tenant_function", "U"),
                      ("COMMIT;", "COMMIT; DROP POLICY gate ON public.orders;", "U"),
                      ("COMMIT;", "ROLLBACK;", "U"), ("COMMIT;", "", "U"))

    def test_transport(self):
        bucket = "arn:aws:s3:::example-files"
        policy = json.dumps({"Statement": [
            {"Effect": "Deny", "Action": "s3:*", "Resource": [bucket, bucket+"/*"], "Principal": "*",
             "Condition": {"Bool": {"aws:SecureTransport": "false"}}},
            {"Effect": "Allow", "Action": "s3:GetObject", "Resource": bucket+"/welcome", "Principal": "*",
             "Condition": {"StringEquals": {"aws:SourceVpce": "vpce-example"}}}]})
        self.examples("s3-tls-only", policy,
                      ("files/welcome", "archive/welcome", "D"),
                      ('"Bool":', '"StringEquals":{"aws:SourceVpce":"vpce"}, "Bool":', "D"),
                      ("vpce-example", "$vpce", "U"))

    def test_actions(self):
        wf = """on: pull_request
concurrency:
  group: $GITHUB_REF
  cancel-in-progress: true
permissions:
  contents: read
jobs:
  lint:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@a123456789abcdef0123456789abcdef01234567
        with:
          persist-credentials: false
      - run: echo "$MESSAGE"
"""
        self.examples("actions-pr-pins", wf, ("read", "write", "D"),
                      ("false", "$PERSIST", "U"), ("read", "write\n  contents: read", "U"))

    def test_compose(self):
        service = """services:
  ui:
    build: .
    environment:
      - APP_MODE=$MODE
    volumes:
      - ui-data:/data
    cap_drop: [ALL]
    read_only: true
volumes:
  ui-data:
"""
        self.examples("docker-isolation", service, ("true", "false", "D"),
                      ("true", "$MODE", "U"), ("true", "true\n    extends: demo", "U"),
                      ("build: .", "build: &base .", "U"))

    def test_pod(self):
        pod = """apiVersion: v1
kind: Pod
metadata:
  name: chart
spec:
  containers:
  - name: view
    image: chart:1.0
    args: ["$URL"]
    securityContext:
      readOnlyRootFilesystem: true
      allowPrivilegeEscalation: false
  securityContext:
    runAsNonRoot: true
    seccompProfile:
      type: RuntimeDefault
"""
        self.examples("k8s-pod-secctx", pod, ("chart:1.0", "chart:latest", "D"),
                      ("false", "$URL", "U"), ("false", "false\n      runAsUser: 0", "D"))

    def test_rbac(self):
        role = """kind: ServiceAccount
apiVersion: v1
metadata:
  name: report
---
kind: Role
apiVersion: rbac.authorization.k8s.io/v1
metadata:
  name: reader
rules:
- apiGroups: [""]
  resources: [services]
  verbs: [list]
"""
        self.examples("k8s-rbac-reader", role,
                      ("[list]", "[list,create]", "D"), ("[list]", "[$verb]", "U"))

    def test_access_block(self):
        file = """resource "aws_s3_bucket" "photos" {
  bucket = "example-photos"
  lifecycle {
    ignore_changes = [tags]
  }
}
resource "aws_s3_bucket_public_access_block" "block" {
  bucket = aws_s3_bucket.photos.id
  block_public_acls = true
  block_public_policy = true
  ignore_public_acls = true
  restrict_public_buckets = true
}
"""
        self.examples("s3-public-block", file, ("true", "false", "D"),
                      ("photos.id", "unknown.id", "U"), ("true", "local.flag", "U"),
                      ("aws_s3_bucket.photos.id", '["aws_s3_bucket","photos","id"]', "U"))

    def test_state(self):
        file = """provider "aws" {
  region = var.region
}
terraform {
  backend "s3" {
    bucket = "example-records"
    region = "us-east-2"
    key = "data/records.tfstate"
    encrypt = true
    kms_key_id = "arn:aws:kms:us-east-2:000000000000:key/00000000-aaaa-bbbb-cccc-000000000000"
  }
}
"""
        self.examples("terraform-kms-state", file,
                      ("true", "false", "D"), ("true", "var.encrypt", "U"), (file, file + file, "U"))


if __name__ == "__main__":
    unittest.main()
