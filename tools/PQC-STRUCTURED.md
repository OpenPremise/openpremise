# Research PQC declaration readers

Use `tools/pqc_structured_check.py` for explicit local research. The original
`tools/pqc_check.py`, kernel and released profiles remain unchanged. The unit is
one submitted source or named input set under a single caller-selected policy.
A counterexample concerns a declaration, including declarations in examples and
tests. It says nothing about which code executes, configuration precedence at
deployment, runtime negotiation, or the security of a repository.

## Run

Use the pinned release build, CPython 3.14 and a trusted parser environment.
Tested dependencies were PyYAML 6.0.1, tree-sitter 0.25.2, tree-sitter-go
0.25.0, tree-sitter-java 0.23.5, tree-sitter-javascript 0.25.0 and
tree-sitter-hcl 1.2.0. Inventory uses tree-sitter-rust and tree-sitter-c
0.24.2. The optional repeatable `--lib` flag adds trusted dependency paths.
Do not supply paths from the corpus as libraries.

With dependencies installed in the isolated interpreter's site packages and
the debug kernel in `target/debug`, run from the repository root.

```sh
python3.14 -IB tools/test_pqc_structured.py -v
python3.14 -IB tools/pqc_structured_check.py --help
```

The command uses the same kinds, named roles and size limits as the original
reader. For example, assign a Node TLS example to the `client.cjs` role and a
Node key generation example to `crypto.cjs`. The exit codes are 0 for HOLDS,
1 for DISPROVEN, 3 for NOT ESTABLISHED and 2 for invocation or dependency
errors. The additional `rustls`, `openssh` and `fips` modes are inventories
without matching released policies.

## Trust and refusal boundary

`extract(kind, raw, native)` is an internal interface. Use a released kind and
fresh native evidence bound to the exact bytes. For a framed kind, pass a
mapping of role names to bytes. For other kinds, pass bytes. State evidence is
`strict`, `transition`, `disallowed`, `symmetric` (Node only) or `unknown`.
Summary evidence is the Boolean triple of prohibited, complete, nonempty in
that order. The caller is responsible for checking the original receipt. Never
accept the third argument from an untrusted source.

Only a decided native result can take the `None` delegation path. For Go, YAML,
HCL and JavaScript, a failed additional parse guard instead returns a refusal.
When the native result is unknown or absent, this extension can supply
counterexample evidence or abstain. It cannot invent a HOLDS. Unknown source
forms and parser failures produce `unknown` or an all-false summary. Import
errors, invalid invocation and failed kernel calls are operational errors.
The kernel's external fact interface evaluates the supplied evidence. Neither
that evaluation nor matching Lean composition certifies source extraction.

## Structured extension scope

| Released family | Counterexample evidence beyond the native grammar |
| --- | --- |
| Go | Tree-sitter import-bound TLS struct literals and selected classical GenerateKey calls. Unknown version and curve expressions and config callbacks refuse. |
| Java | Tree-sitter explicit import or fully qualified JCA KeyPairGenerator or JSSE SSLContext factories with literal algorithm names. |
| Node | Tree-sitter top-level const CommonJS imports including destructured key generation. Direct literal TLS and HTTPS options reject spreads, interrupted option pairs and computed cipher strings. |
| Python cryptography | CPython module and nested function imports and direct classical primitive calls. |
| PyJWT | Direct imported encode or decode calls with explicit classical algorithm arguments. |
| AWS KMS | CPython boto3 client binding, CloudFormation key properties or Terraform literal key spec. Missing spec cannot establish compliance. |
| Kubernetes | Strict mapping and multi-document YAML/JSON for cert-manager certificates, scoped ingress ConfigMaps and Envoy downstream sockets in listener chains. |
| AWS edge | Tree-sitter HCL resource and nested viewer certificate attributes or CloudFormation properties. ACM default follows the shipped rule. |
| TLS | OpenSSL sections follow the complete system-default reference chain. NGINX block parsing scopes protocol settings to TLS listeners. |
| PostgreSQL | Partial input can refute a server setting or an explicit non-TLS-only host permission. |
| MySQL | Partial input can refute a literal mysqld TLS version or secure transport switch. |

Other submodes, including Caddy and Java property bundles, retain their native
decisions and abstentions. Database partial inputs cannot prove a complete
bundle. A syntactically unrelated helper or dynamic endpoint value need not
invalidate a literal prohibited declaration. Python summary profiles give such
a witness precedence over incomplete coverage. Selected imports are syntactic
bindings. Full type checking, computed dispatch, alias propagation, schema
validation and global data flow remain outside these readers. Recheck on any
source, grammar, interpreter, collector, profile or policy change.
