# Static project slices

Use `resolve(slug, target, files, collector)` to check an explicit set of sibling files. The return value is a list of Booleans in the matching StructuredV1 collector's predicate order. Return value `None` means no observation. A decision covers only the declarations in the supplied slice. The caller owns source provenance, completeness of the slice, selection of the anchor, and digest verification of the implementation and collector. Runtime behavior, deployment, package identity, live cloud settings and effects outside the slice remain unverified.

- Pass a trusted collector module from ultra3c matching the assigned policy.
- Supply a plain dictionary from relative sibling paths to complete source bytes. Include the anchor path itself. Paths must be unique after case folding. The resolver never searches disk for dependencies and never executes the input.
- Pass 2 to 32 files, at most 32 KiB and 512 lines each and 256 KiB total. The reader accepts printable ASCII, tabs and LF or CRLF. Missing, empty, mixed-format and unsupported members cause refusal. A selected S3 backend config and its Terraform module have a dedicated mixed-format route.
- Keep the complete input set, paths, anchor, policy and version bound to any saved result. Replay with fresh facts when any of them change. Outside this API the original single-file reader has its own narrower input boundary.

## Python

The anchor may import scalar settings from sibling modules with immutable assignments. Both direct imports and module attribute reads are supported. The reader resolves names and checks for conflicting writes before replacing literal loads in the parsed tree. It delegates the resulting declarations to the original collector. Dynamic imports, evaluation, rebindings, cycles, imports from unknown packages and unused siblings cannot support an affirmative observation. Package hierarchies and arbitrary Python dependencies remain outside this grammar.

The optional application grammar accepts one module-level or no-argument factory construction of FastAPI or Flask. The factory must return that same instance. Supported hooks include a direct decorator on an inline function, an explicit middleware registration of a sibling function, and a Starlette BaseHTTPMiddleware subclass registered with add_middleware. Each registration must bind to one handler. The parser checks the function signature and terminal return before projecting the intervening straight-line declarations. FastAPI dispatch must end by awaiting the next handler with the same request. Flask before-request hooks must return None. Conditional, stale or unapplied middleware cannot supply evidence. Each handler must have an observation for the assigned policy. The three supported Python policies still concern declared PasswordHasher calls, TLS client wrapping and SQLAlchemy bindings. No separate middleware security property is claimed.

## Cloud declarations

Terraform input is a small HCL subset. Lexing and block boundaries are checked separately for every file. Supported scalar expressions can refer to literals in locals or to a variable with a matching type, default and explicit singleton equality validation. A default alone cannot establish a value used as evidence. References to missing or duplicate names, cycles, override files, tfvars and computed expressions abstain. The S3 block and transport policies retain the original checks for complete coverage of buckets and linkage to the corresponding policy document.

For state, require one literal S3 backend. An optional server-side encryption resource must match its bucket and key ARN. Its encryption declaration cannot discharge the backend requirements. Backend references to variables or locals abstain. HashiCorp's [backend configuration guide](https://developer.hashicorp.com/terraform/language/backend) describes this restriction and how initialization supplies partial configuration. A caller selecting one `*.s3.tfbackend` as the **anchor** explicitly requests the composition corresponding to that file as the backend-config argument. The two sources must have disjoint fields. A sibling config file alone never establishes its use.

IAM evaluates the aggregate written Allow statements across complete JSON documents or Terraform policy document blocks. A Deny cannot excuse a broad Allow. The bounded Terraform route follows explicit managed policy links and acyclic, unshared source document lists. It rejects overrides, missing dependencies and conflicting statement IDs. This checks the text of the declarations and does not infer which principals receive permissions.

## SQL

Only forward, independently closed SQL files are accepted. Each may have its own matched transaction. The parser combines the declarations in lexical path order. Repeated version prefixes, mixed name qualification, direction directives and conflicting declarations abstain. A supported schema prefix creates tables with a UUID tenant_id column and only elementary column definitions. If present, that prefix must account for all tables in the RLS chain. Otherwise the slice describes pre-existing relations. Every table needs explicit RLS evidence and a policy. Procedural SQL, dynamic statements and unrecognized functions are outside the grammar.

## Replay

Run the author tests from this directory with a trusted checkout as the argument. The tests compare both insertion orders and include compliant declarations, explicit counterexamples and unsupported input. These tests are development evidence. Independent controls and matched public populations are evaluated separately.

~~~sh
python3.14 -I -B test_project.py "$TRUSTED_CHECKOUT" -v
~~~
