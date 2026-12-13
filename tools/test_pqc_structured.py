"""Small paired source tests for the research extension, independent of kernel invocation."""
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parent))
from pqc_structured import BAD, NO_SITE, PROHIBITED, UNKNOWN, extract


class Cases(unittest.TestCase):
    def pair(self, kind, source, replace, role=None, summary=False):
        def classify(content):
            data = content.encode()
            if role:
                data = {role: data}
            return extract(kind, data, NO_SITE if summary else UNKNOWN)

        changed = source.replace(*replace)
        self.assertNotEqual(source, changed)
        self.assertEqual(classify(source), PROHIBITED if summary else BAD)
        self.assertEqual(classify(changed), NO_SITE if summary else UNKNOWN)

    def test_go(self):
        src = '''package sample
import t "crypto/tls"
func cfg() *t.Config {
  return &t.Config{MinVersion:t.VersionTLS12}
}
'''
        self.pair("go", src, ("t.VersionTLS12", "version()"))
        self.pair("go-tls", src, ("crypto/tls", "local/tls"))
        self.pair("go", src, ("TLS12}", "TLS12, CipherSuites:[]uint16{pick()}}"))

    def test_java(self):
        src = '''import java.security.KeyPairGenerator;
class Sample {
  Object build() throws Exception {
    return KeyPairGenerator.getInstance("EC");
  }
}
'''
        self.pair("java-code", src, ('"EC"', 'algorithm'))
        self.pair("java", src, ('java.security', 'local'))

    def test_node(self):
        src = '''const t = require('tls');
function connect() {
  return t.connect({port: 443, minVersion: 'TLSv1.2'});
}'''
        self.pair("node-tls", src, ("'TLSv1.2'", "process.env.MIN"), "client.cjs")
        self.pair("node-tls", src, ("'TLSv1.2'", "/* legacy */ 'TLSv1.2'"), "client.cjs")
        self.pair("node-tls", src, ("return t.connect", "const t = mock; return t.connect"), "client.cjs")
        self.pair("node-tls", src, ("port: 443", "ciphers: process.env.SUITES"), "client.cjs")

    def test_pycrypto(self):
        src = '''from cryptography.hazmat.primitives.asymmetric import rsa
def f():
    return rsa.generate_private_key(public_exponent=65537, key_size=2048)
'''
        self.pair("pycrypto", src, ("def f()", "def f(rsa)"), summary=True)

    def test_jwt(self):
        src = '''import jwt as token
def f(data, key):
    return token.decode(data, key, algorithms=["PS256"])
'''
        self.pair("pyjwt", src, ('"PS256"', 'configured'), summary=True)

    def test_kms(self):
        src = '''Resources:
  Key:
    Type: AWS::KMS::Key
    Properties:
      KeySpec: RSA_3072
      EnableKeyRotation: false
'''
        self.pair("kms-cfn", src, ("RSA_3072", "!Ref Spec"), summary=True)
        self.pair("kms-cfn", src, ("RSA_3072", "RSA_3072\n      KeySpec: ML_DSA_65"), summary=True)
        sdk = '''import boto3
def f():
    service = boto3.client("kms")
    return service.create_key(KeySpec="RSA_3072")
'''
        self.pair("kms-python", sdk, ('"kms"', '"other"'), summary=True)

    def test_k8s(self):
        src = '''apiVersion: v1
kind: Namespace
---
apiVersion: cert-manager.io/v1
kind: Certificate
spec:
  privateKey:
    algorithm: Ed25519
'''
        self.pair("k8s-yaml", src, ("Ed25519", "unknown"))
        self.pair("k8s-yaml", src, ("kind: Certificate", "kind: CertificateRequest"))

    def test_envoy(self):
        src = '''static_resources:
  listeners:
  - filter_chains:
    - transport_socket:
        name: envoy.transport_sockets.tls
        typed_config:
          "@type": type.googleapis.com/envoy.extensions.transport_sockets.tls.v3.DownstreamTlsContext
          common_tls_context:
            tls_params:
              tls_minimum_protocol_version: TLSv1_2
'''
        self.pair("k8s-envoy", src, ("Downstream", "Upstream"))
        self.pair("k8s-envoy", src, ("TLSv1_2", "TLSv1_3"))

    def test_edge(self):
        src = '''resource "aws_lb_listener" "main" {
  port = 443
  protocol = "HTTPS"
  ssl_policy = "ELBSecurityPolicy-2016-08"
}
'''
        self.pair("aws-edge-tf", src, ('"ELBSecurityPolicy-2016-08"', 'var.policy'))
        self.pair("aws-edge-tf", src, ('port = 443', 'count = 0'))

    def test_db(self):
        self.pair("pg", "host all all ::/0 scram-sha-256", ("host", "hostssl"), "pg_hba.conf")
        self.pair("mysql", "[mysqld]\ntls-version=TLSv1.2,TLSv1.3",
                  ("TLSv1.2,", ""), "my.cnf")


    def test_tls(self):
        src = '''server {
  listen 443 ssl;
  ssl_protocols TLSv1.2 TLSv1.3;
  location / {return 204;}
}'''
        self.pair("nginx", src, ("ssl_protocols", "# ssl_protocols"), "nginx.conf")
        self.pair("nginx", src, ("TLSv1.2", "$POLICY"), "nginx.conf")
        self.pair("nginx", src, ("listen", "include other.conf; listen"), "nginx.conf")
        profile = '''openssl_conf = root
[root]
ssl_conf = ssl
[ssl]
system_default = active
[active]
MinProtocol = TLSv1.2
CipherString = DEFAULT
'''
        self.pair("openssl", profile, ("TLSv1.2", "$MIN"), "openssl.cnf")
        self.pair("openssl", profile, ("[active]", "[unused]"), "openssl.cnf")

    def test_delegation(self):
        native = b'package p\nimport "crypto/tls"\nvar c=tls.Config{MinVersion:tls.VersionTLS13,CurvePreferences:[]tls.CurveID{tls.X25519MLKEM768}}\n'
        self.assertIsNone(extract("go", native, "strict"))
        self.assertEqual(extract("go", native, UNKNOWN), UNKNOWN)
        self.assertEqual(extract("go", native.replace(b"tls.VersionTLS13", b"runtime()"), "strict"), UNKNOWN)


if __name__ == "__main__":
    unittest.main()

