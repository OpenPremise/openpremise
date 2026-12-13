# Input roads

A pack says what facts its rules read (`inputs` in `OPPACK.json`) and which collector makes them (`built_makers` in `KINDS.json`). It does not say which files of a repository the collector reads, or in what form. An input road says that, as data, so a program that binds repositories to packs can find a stack's files without carrying its own table of file names, patterns and byte forms.

A stack has at most one road, at `kernel/roads/<stack>.json` (schema `openpremise.input-road/v1`). It sits beside the kernel and not inside `packs/<stack>/`, because a pack stack folder holds only `.oppack` folders and `tools/oppack.py check` refuses any other entry there. A road is added in a change of its own, after the stack's first pack has landed: the contribution gate (`tools/oppack.py check --base ... --pack <stack>/<name>`) accepts edits inside the pack's folder only. Until then `tools/input_road.py check` lists the stack as having no road; that is not a fault, and the release kit is built without it.

## What a road holds

- `stack`, `profile`: the pack stack and the profile its packs serve.
- `fact_kinds`: the fact kinds the stack's collector makes; equal to the union of the `inputs` of the stack's packs.
- `collector`: `name` and `sha256` (equal to the collector every pack of the stack pins for each of its inputs), and how the facts are made:
  - `facts`: `kernel_subcommand` when the kernel makes the facts, or `facts_file` when the named collector writes a facts file that the kernel's check reads.
  - `program`: for `facts_file`, the path in this tree of the collector program, whose bytes have the pinned sha256, or null when the program is not in the tree. Null for `kernel_subcommand`. For `collector_not_written`, the sha256 the packs pin is the digest of the document that binds the stack's fact kinds, not of a program; the road can name a program only after the packs pin that program's bytes.
  - `argv`: the argument template. For the kernel it is exactly `pqc-check --kind {kind} --pinned {pinned} --out {out}`. For a collector program it places `{program}` and `{out}` (and may place `{kind}`); null when no program is named.
  - `stdin`: `raw` (one file's bytes) or `framed-roles` (for each role in sorted order, the role name and then the file's bytes, each preceded by its length as a 4-byte big-endian number).
  - `snapshot`: the syntax tool a kind needs, by path and sha256, with its argument template (for the kernel, exactly `--python {python} --snapshot {snapshot}`), or null.
- `units`: per kind, the `select` list (a file is taken when any selector matches; a kind with an empty list is never selected by `resolve`, and a caller must name the kind for a file itself), its `role` name in a frame, its size cap `max_bytes`, its `companions` (sibling files added under their own role) and whether it needs the syntax tool.
- `groups`: kinds whose unit is several files of one folder: the `roles` (file names), the `triggers` (a file of one of these names forms the unit) and the size cap.
- `limits.max_roles`: the most roles one unit may carry.
- `not_derivable`: null, or one word from a closed list saying why the tree's own data cannot state the road: `observed_service_not_repository_files`, `file_roles_not_stated_in_tree`, or `collector_not_written`. Such a road states no unit, no group and no role limit. Its `collector` is null, or names the collector the packs pin (`name`, `sha256`, `facts: facts_file`, every other member null).

Obligations are not listed; they are read from the packs. A second pack that reads the same fact kinds needs no change to the stack's road. A pack that reads a further fact kind adds it to `fact_kinds`.

A selector's conditions all have to hold: `names` (exact file names), `exclude_names`, `name_prefixes` and `suffixes` are compared with the file name in lower case; `all_of` lists patterns that must all be found in the text, and `none_of` lists groups of patterns of which no group may be found whole. Group triggers and role names keep their case.

Patterns are Python regular expressions read without regard to case, at most 512 characters each, and the work of matching them is bounded by their form. A pattern uses only literals, character classes, groups, alternation and repeats; no repeat holds another repeat, and a bounded repeat repeats at most 64 times. A repeat without an upper bound repeats one character class, and either it is atomic (`(?>\s+)`) and directly follows literal characters it cannot match, or it cannot match a line feed (`.*`, a line-scanning repeat). A pattern holds at most one line-scanning repeat, and no atomic repeat that can match a line feed comes after it.

Every other choice the matcher can make is counted, and the count may not pass 64. Parts in sequence multiply their counts; an alternation adds the counts of its alternatives; a bounded repeat from m to n times adds its part's count raised to each power from m to n, so `?` on one character counts 2 and `{m,n}` on one character counts n-m+1; an atomic group that is not one repeated class counts as its contents. So `(?:a|aa){1,5}c` (count 62) holds, and `(?:a|aa){1,6}c` (count 126) and seven `a?` in a row (count 128) are refused. From one place in the text the matcher follows at most 64 ways, and each way scans at most one line with the line-scanning repeat.

A pattern with a line-scanning repeat runs over a file only when the file's lines longer than 2,048 characters are short enough in total: the squares of their lengths may add up to at most 2^28, which is one line of 16,384 characters. Past that, the file is listed under `undecided` with reason `line_over_bound` for each kind such a pattern decides (today `python`, `pyjwt` and `pycrypto`), and the other kinds are still decided. So the work of one pattern on one file is at most a factor fixed by the pattern times the file's length times 2,048, plus the same factor times 2^28. A consumer that treats each undecided file as a refusal refuses such a file; Assure's own selection reads it however long its lines are.

## One worked example

`kernel/roads/pqc-mysql.json` declares one group:

```json
{"kind": "mysql", "roles": ["my.cnf", "openssl.cnf", "client.dsn"], "triggers": ["my.cnf"], "max_bytes": 1048576}
```

In a repository holding `db/my.cnf` and `db/client.dsn`, the road forms one unit of kind `mysql` whose roles are `my.cnf` and `client.dsn`. The kernel reads it with `assure-kernel pqc-check --kind mysql --pinned <laid pqc/mysql> --out <dir>/claims.json`, the two files framed on standard input, and writes `facts.json` with one fact of kind `pqm.bundle`, the fact kind the stack's packs read.

## What a consumer does

No released consumer reads the roads yet. A program that binds repositories to packs changes once to read them; after that, a new stack or a new pack reading the same fact kinds needs no change of its own.

1. Verify the roads and `tools/input_road.py` like any other member of the release kit (`tools/oppack.py kit-build` lists the roads that exist, and every program a road names, in `RELEASE-KIT.json`). `kit-build` needs `tools/input_road.py` in the tree it builds from, so it refuses a tree from before the roads were added.
2. Run `python3 -I -B tools/input_road.py resolve --repo <kit> --tree <repository>` and take its units: stack, kind, files with roles, and the sha256 of the exact bytes to hand the collector. The tool marks a unit and does not refuse it: refuse a unit marked `over_cap` (do not cut it down) and a unit marked `incomplete` (a file it would carry was left unread; the mark names the file and why). Read `skipped` (files left unread: links, files over the size bound, files that are not UTF-8, `.git` folders, and entries that are neither files nor folders) and `undecided` (files whose selection could not be decided, with the reason); treat each as a refusal or decide it yourself.
3. Run the collector the road names on each unit and hand the facts to the kernel's check for the stack's packs. For a kernel road that needs the laid profile of the stack (the `{pinned}` folder). For a `facts_file` road it needs the collector program, which the kit carries when the road names it in the tree.
4. Run `catalog` and `check` on a source checkout. A release kit carries the roads and this tool but not the packs or the kernel source, and both verbs stop there. `tools/input_road.py catalog --repo <checkout>` says per stack and per pack whether a consumer can bind it, with one reason word: `kernel_collects`, `collector_in_tree`, `collector_not_in_tree`, `no_selector`, `no_road`, a `not_derivable` word, or the word of a check fault.

`tools/input_road.py check --repo <checkout>` ties each road to the tree: the packs' collector pins and inputs; for a collector that has the kernel's identity, the kind table, fact kinds, byte forms, syntax-tool use, role names, size caps, role limit, argument templates and collector identity read from `kernel/src/pqc_collect.rs`; for a collector program, its bytes.

## What it does not cover

- Whether a file is the one the deployed system uses. A road selects files by name and text; it can pick a file nothing loads, and miss one built at run time. `tools/tests/test_input_road.py` lists the regression fixtures whose file the selectors do not pick for the case's kind.
- Kinds with no selector (`go-tls`, `go-keygen`, `java`, `java-yml`, `k8s`, `aws-edge-cfn-json`, `aws-edge-cfn-yaml`): `resolve` never forms them, and a consumer needs its own rule for which file is one.
- Inputs that are not repository files, and collectors not yet written. The roads of `http-observed` (responses observed from a running service) and `pg-declared` (the tree names no rule for which file fills which of the kernel's flags) are `not_derivable`.
- Which files a consumer may read at all: secret files, size of the whole repository and private folders are the consumer's own policy.
- `tools/pqc_check.py` keeps its own tables; `tools/tests/test_input_road.py` holds them equal to the roads.

### Python harvest roads

The `lh-path-jail` and `lh-sqlite-wal` roads select UTF-8 `.py` files
mentioning `posixpath` and `sqlite3`, respectively. Each file is a raw source
unit. The collector uses its byte digest as the site identity. It parses the
whole unit as Python syntax without importing or running it. Unsupported
syntax, unresolved values, and out-of-scope source shapes yield an
`unknown` fact, which the decision pack reads as `not_established` unless
another unit disproves the obligation.

The path unit has a direct `posixpath` import, two consecutive assignments
normalizing literal root and candidate strings, an assignment to the root
prefix, then an assignment comparing the candidate to the root or testing for
the prefix and rejecting a first remaining component of `..`. Each input
string is bounded to 48 printable ASCII characters. The decision uses POSIX
lexical normalization and assumes the standard-library import binds
`posixpath`. Filesystem state, resolved paths, and file opens are outside the
claim.

The SQLite unit has direct `sqlite3` and `tempfile` imports, a
`TemporaryDirectory` block containing two connections to its fresh
`model.db` with `autocommit=True`, a checked `journal_mode=WAL` setup, and
one initially empty `kv(k, v)` table with integer keys and values. The
collector reads 1–24 literal SQL statements between setup and connection
cleanup. It supports deferred reader transactions, immediate writer
transactions, commits and writer rollbacks, point selects consumed with
`fetchall()`, writer inserts or replacements, and writer deletes. A schedule
must contain at least one reader read, use keys 1–3 and values 0–999, and close
transactions before closing the connections. The decision assumes standard
library imports and successful operations on the modeled SQLite build. It
compares the reader's values against the latest committed values in that
schedule. Durability, checkpoint behavior, concurrent processes, and
dynamically constructed SQL are outside the claim.

Both forms allow consistent names for imported modules and local bindings.
The SQLite schedule also allows ASCII case and whitespace variation in the
supported SQL. The tests in `tools/tests/test_harvest_collectors.py` show
complete source units for the two readers.

A release kit contains the harvest roads and their collector. Lay each
external harvest profile with `tools/stage_oppacks.py --repo <disposable-checkout>`
followed by `tools/profile_folder.py lay --repo <disposable-checkout> --profile
<lh/profile> --served yes --out <pinned-directory>`. Combine the harvested
JSON facts into one list, retaining one copy of identical rows with the same
ID. Hand the list to `assure-kernel check --profile <lh/profile> --pinned <pinned-directory>
--facts-file <facts.json> --out <claims.json>`.

### Bounded enterprise units

Each road reads one complete ASCII unit of at most 32,768 bytes and 512 lines.
A digest identifies the source. Each collector returns one of three words.
The pack maps `satisfies` to `holds`, `violates` to `disproven`, and `unknown` to
`not_established`. Any violation dominates unknown. Unknown dominates a positive.
A missing unit supplies no evidence. Check the selection report for skipped or
undecided files before drawing conclusions about coverage.

The premise pins a comparison between generated source readings and corresponding
typed inputs evaluated by Lean. Each profile has genesis footing. Its Lean companion
relates the printed rules to the model for a single site conditional on extraction.
No pack establishes that a repository file is loaded, that dependencies resolve as
expected, or that the entire deployment satisfies a policy.

Use the staging, profile lay and `check --facts-file` commands above. The road names
the collector and its argument template. Run the collector on raw bytes under an
isolated Python interpreter. Never use a claimant-supplied facts file in its place.
Run `python3 -B -m tools.tests.test_enterprise_harvest` for positive, negative and
unsupported source controls. Each linked example includes complete input text.

#### `lh/jwt-alg-none`

The PyJWT call checks the signature and fixes a nonempty algorithm list that excludes none in every letter case.

One import of jwt, optionally renamed, and a decode(token, key) function returning jwt.decode with positional token and key. Algorithms are at most eight distinct literal names in a list or tuple. Only the verify_signature Boolean option is supported.

The result concerns the written policy. It assumes PyJWT and the supplied key and does not establish key provenance, family compatibility, issuer, audience or token acceptance.

[Example units and expected outcomes](tests/harvest/jwt-alg-none.json)

#### `lh/stripe-webhook-hmac`

The Stripe verification adapter passes a raw payload and signature to the SDK with a positive or default tolerance and propagates failure.

One Python verify(request, signing_key) function calling stripe.Webhook.construct_event, or a Node ES module calling client.webhooks.constructEvent. Explicit tolerances are integer seconds in the range 0 to 86400. Zero violates the stated policy.

The check assumes the genuine SDK, the expected request interface and unmodified raw inputs. It cannot establish registration, upstream middleware, key validity, clock accuracy or replay protection.

[Example units and expected outcomes](tests/harvest/stripe-webhook-hmac.json)

#### `lh/pg-hba-strict`

Every non-loopback TCP record uses SCRAM, a client certificate on hostssl, or reject. This also checks shadowed entries.

An entire pg_hba.conf of at most 64 records. Supported records are local and host, hostssl or hostnossl with literal database and user names and all or canonical IPv4 or IPv6 network addresses. Whole comment lines are ignored. Backslash continuations abstain. At least one outside TCP record is required.

This policy excludes MD5 even though the source model groups it with strong methods. It does not establish which file PostgreSQL loaded, TLS negotiation or server role membership.

[Example units and expected outcomes](tests/harvest/pg-hba-strict.json)

#### `lh/django-drf-perms`

The explicit Django REST Framework permission list refuses anonymous requests on both safe and write methods.

One APIView class with an explicit list or tuple of at most eight permission expressions. Supported leaves are IsAuthenticated, IsAdminUser, IsAuthenticatedOrReadOnly, BasePermission and AllowAny. The reader evaluates bitwise AND, OR and inversion on both method classes.

The claim concerns the declared permission expression under standard DRF semantics. Dispatch, custom permissions, authentication backends, URL routing and per-object policy remain open.

[Example units and expected outcomes](tests/harvest/django-drf-perms.json)

#### `lh/express-jwt-router`

Every route on the mounted Express router has an earlier required express-jwt guard with one pinned algorithm.

One ES module with create(key, handler), one app and one router mounted at /api. The guard may be on the mount, an earlier router.use or the route. Up to twelve GET, POST, PUT, PATCH or DELETE routes with distinct literal single-segment paths are supported.

The result assumes the named Express packages, uncompromised key and normal error propagation. It does not cover other mounts, request rewriting, key suitability or issuer policy.

[Example units and expected outcomes](tests/harvest/express-jwt-router.json)

#### `lh/nextjs-server-action`

Every exported action checks an awaited nullable session and terminates signed-out calls before the store write.

A complete use-server module imports auth and save from fixed sibling modules and exports one to eight named async functions. Each has one save(data), optionally a session binding and a whole-session or optional-user guard.

The nullable contract of auth and the effect of save are premises. This does not establish identity, resource ownership, CSRF protection or what any other module exports.

[Example units and expected outcomes](tests/harvest/nextjs-server-action.json)

#### `lh/flask-blueprint-auth`

Every registered blueprint view wraps the function with login_required before route registration and LOGIN_DISABLED is explicitly false.

One self-contained Flask application with Flask-Login, one account blueprint and up to twelve distinct GET or POST paths. The view body is a literal string return. Registration, imports, decorators and configuration are checked as one Python syntax tree.

This checks the wrapper chain under the normal Flask-Login contract for non-exempt requests. It does not check login setup, loaders, other modules, framework overrides, role checks or returned data.

[Example units and expected outcomes](tests/harvest/flask-blueprint-auth.json)

#### `lh/http-cookie-flags`

The session cookie has Secure and HttpOnly flags and exactly one SameSite value of Lax or Strict.

One Set-Cookie response header for the case-sensitive name session. Token values, bare security flags, explicit SameSite, a simple Path and bounded Max-Age are understood. Unsupported attributes, duplicate names and multiple headers abstain.

The result describes these header bytes. It cannot establish transport security, browser behavior, host scope, cache policy or which headers a proxy emits. Use synthetic or redacted cookie values.

[Example units and expected outcomes](tests/harvest/http-cookie-flags.json)

#### `lh/hmac-timing-safe`

The Python verifier uses hmac.compare_digest on both full 64-character tags and a nonempty validity window of at most five minutes.

One Python module imports hmac and defines verify(provided, expected, issued, now). Both lengths, the ordered time interval and the comparison expression must match the closed grammar. Compares whole tags against equality, self-comparison and prefix controls.

Assumes trusted hmac, immutable ASCII hexadecimal SHA-256 tags, a genuine expected tag and integer seconds. The model covers aggregate tag equality and validity bounds. It cannot prove machine timing, key management, scope or revocation at a deployment.

[Example units and expected outcomes](tests/harvest/hmac-timing-safe.json)

#### `lh/posixpath-traversal`

The normalized absolute POSIX path starts with the complete segment sequence of its non-root jail.

One tab-separated root and absolute candidate exported to posixpath.tsv. The root is canonical. The candidate can contain empty, dot and parent segments. Plain ASCII path components only. The jail itself counts as contained.

This is lexical containment of the final normalized result. No decoding, symlink resolution, mount checks, filesystem access or guarantee of staying inside during intermediate traversal is implied.

[Example units and expected outcomes](tests/harvest/posixpath-traversal.json)

#### `lh/k8s-network-policy`

A single Kubernetes NetworkPolicy selects every pod in its namespace and has no ingress or egress allows in either explicitly selected direction.

One networking.k8s.io/v1 JSON manifest with name, explicit namespace, simple podSelector, explicit policyTypes and omitted or empty rule arrays. Empty rule objects grant traffic. A nonempty matchLabels selector is scoped.

This is a default-deny declaration. Kubernetes combines grants across policies. Effective isolation also depends on the network plugin, exceptions, policy selection and the rest of the cluster.

[Example units and expected outcomes](tests/harvest/k8s-network-policy.json)

#### `lh/runc-oci-caps`

The OCI process requests no new privileges, no ambient or inheritable capabilities and at most CAP_NET_BIND_SERVICE, with effective contained in permitted and permitted in bounding.

An oci-process.json projection containing exactly noNewPrivileges and capabilities from process. All five arrays are explicit. Only the nineteen capability names represented in the model are accepted.

This describes the supplied process fields and the modeled transitions. It does not inspect the runtime, namespaces, UID mapping, mounts, other processes or the Linux capability implementation.

[Example units and expected outcomes](tests/harvest/runc-oci-caps.json)

#### `lh/nginx-path-norm`

A prefix location and its alias destination both name non-root, normalized directories with trailing slash boundaries.

One literal nginx location block containing one alias directive. Absolute paths use ASCII letters, digits, hyphens, underscores and dots. Empty interior segments, dot segments or unmatched directory boundaries fail the check.

The formal alias model normalizes the suffix after prefix removal. The result checks the declaration. It does not model arbitrary nginx decoding, rewrites, regex captures, later location selection, symlinks or the deployed server.

[Example units and expected outcomes](tests/harvest/nginx-path-norm.json)

#### `lh/etcd-raft-auth`

At the applied authorization revision, authentication is enabled, both opaque references are live and an assigned role covers the requested key.

An etcd-authz.json decision export for one resolved principal and operation. Numeric, order-preserving keys use half-open ranges. Roles already refer to permissions for this operation. Lease references are optional. Supply numeric surrogate references only.

This checks one redacted authorization projection. It neither authenticates a request nor proves the exporter, Raft agreement, freshness of the supplied revision, key mapping, grant type or completeness of revocations.

[Example units and expected outcomes](tests/harvest/etcd-raft-auth.json)

#### `lh/linux-seccomp-bpf`

The seccomp profile defaults to errno or process termination and its unconditional allow rules stay within a narrow I/O and memory baseline.

A seccomp.json OCI field with one explicit X86_64 or AARCH64 architecture. The allowed baseline is read, write, close, fstat, lseek, mmap, mprotect, munmap, brk, exit and exit_group. Other supported allow names violate the baseline.

This compares symbolic syscall names and action precedence in the model. It does not verify BPF compilation, syscall numbers, process installation, argument filters or that an application can run with these restrictions.

[Example units and expected outcomes](tests/harvest/linux-seccomp-bpf.json)

#### `lh/linux-openat2-beneath`

A sole openat2 wrapper requests read-only close-on-exec and explicitly sets BENEATH, NO_SYMLINKS and NO_MAGICLINKS without a fallback.

One complete C unit with the fixed system headers, one open_how initializer using symbolic flags and one direct return of syscall. Flag order is free. NO_XDEV, O_DIRECTORY and O_NOFOLLOW may also be requested.

The model establishes a descendant result for a successful modeled walk under BENEATH. The source check assumes the system definitions, correct ABI, trusted directory descriptor and caller handling of failures.

[Example units and expected outcomes](tests/harvest/linux-openat2-beneath.json)

#### `lh/linux-nftables-chain`

The inet input chain has a drop policy and its first matching verdict drops both new and invalid traffic.

One nft input table and base chain at priority zero. At most 32 ordered rules test new, established or invalid connection states, or match unconditionally. Only accept and drop verdicts are read. The base policy handles fallthrough.

The result covers this chain for the two connection states. It cannot establish how packets are classified, who loaded the rules or what happens at other hooks, tables or namespaces.

[Example units and expected outcomes](tests/harvest/linux-nftables-chain.json)

#### `lh/linux-posix-cred-drop`

A checked UID transition from the modeled privileged start removes all root user IDs and CAP_SETUID on success and terminates on error.

One C translation unit with a fixed unistd header and drop_uid helper. It invokes setuid, seteuid or setresuid with literal decimal identifiers. An unchanged component in setresuid is read as minus one. The explicit nonzero result branch calls _exit(1).

This is the LinuxCred UID and CAP_SETUID model with default securebits, a root start and ordinary exec. It does not establish call reachability, group or supplementary group removal, other capabilities, namespaces or file privileges.

[Example units and expected outcomes](tests/harvest/linux-posix-cred-drop.json)

#### `lh/openssl-tls13-strict`

OpenSSL system_default explicitly pins the protocol floor and ceiling to TLS 1.3.

One OpenSSL configuration with a complete chain from openssl_conf through ssl_conf to system_default. Section names are literal local identifiers. Exactly one MinProtocol and MaxProtocol are required, using TLSv1, TLSv1.1, TLSv1.2 or TLSv1.3.

The check covers explicit version bounds in this file. It does not guarantee that a process loads the file, uses this library build, retains the defaults, negotiates a connection or validates certificates.

[Example units and expected outcomes](tests/harvest/openssl-tls13-strict.json)

#### `lh/openssh-allow-users`

An explicit AllowUsers list admits at least one literal non-root account while the combined user filters exclude the name root.

One OpenSSH user-access fragment with at most one AllowUsers and one DenyUsers directive. Each list contains one to 32 distinct, literal, lowercase names. DenyUsers takes precedence regardless of order. No wildcards, groups, patterns or host qualifiers.

The result concerns the name root. It cannot rule out other UID-zero identities or establish group rules, account validity, authentication methods, includes or the effective configuration on a host.

[Example units and expected outcomes](tests/harvest/openssh-allow-users.json)

#### `lh/redis-acl-keys`

After the last resetkeys, the Redis ACL selector retains at least one scoped read grant and no write or allkeys grant.

Read a single line of key rules from a Redis 7 ACL selector. Start with resetkeys. Literal namespace prefixes ending in colon-star, read, write, read-write, resetkeys and allkeys are supported in order. Command, identity and authentication fields are omitted.

The reader covers one selector and the model treats key patterns symbolically. This does not check command permissions, other selectors, the full ACL or which production keys match a namespace.

[Example units and expected outcomes](tests/harvest/redis-acl-keys.json)

#### `lh/requests-redirect-auth`

At every redirect, observed Authorization presence matches the Requests model, including default port equivalence, HTTP upgrade and permanent removal after stripping.

One requests-redirect.json trace with an initial origin, a presence bit and one to twelve hops. Each hop records status, a resolved origin and a presence bit. Origins must use lowercase HTTP or HTTPS, ASCII DNS names and an explicit integer or null port.

No header values, URLs or credentials are needed. This checks exact agreement, so an extra removal also disagrees. Relative parsing, proxy headers, cookies, netrc reinjection and transport behavior are outside the model.

[Example units and expected outcomes](tests/harvest/requests-redirect-auth.json)

#### `lh/nginx-access-order`

The nginx IPv4 access list ends with deny all, grants at most a /24 per allow and honors each explicit host denial under first-match order.

An nginx-access.conf fragment of one to 32 literal allow or deny directives. Allowed networks must be canonical IPv4 CIDRs or hosts. Deny exceptions are single-host rules. Only the terminal rule can target all.

The model checks the access module in directive order. It cannot establish the client address seen by nginx, inherited or replaced locations, IPv6 behavior, satisfy composition or total access across multiple grants.

[Example units and expected outcomes](tests/harvest/nginx-access-order.json)

#### `lh/nextjs-csrf-origin`

A Server Action request has a nonempty origin host which exactly matches the effective host or a literal allowed origin.

One nextjs-origin.json projection after header and URL parsing. Lowercase DNS labels only. A single trusted forwarded host has priority. The literal allowlist can contain up to sixteen names. The policy rejects a missing or empty Origin even when the framework would warn and continue.

The model covers the host gate only. Trusted proxy sanitization, URL parsing, scheme and port validation, wildcard patterns, authentication and application CSRF checks are outside this reading.

[Example units and expected outcomes](tests/harvest/nextjs-csrf-origin.json)

#### `lh/werkzeug-safe-join`

Each pathname passed to POSIX safe_join is relative and normalizes without climbing above its own starting point.

One werkzeug-join.json call projection. The directory is canonical, absolute and non-root. One to sixteen literal POSIX pathnames are checked independently, including dot and parent components. Empty components and empty arguments are allowed.

This checks the modeled Werkzeug POSIX lexical decision on the supplied, already-decoded components. It does not inspect symlinks, Windows device names, file types, mounts or mutations between a check and a file open.

[Example units and expected outcomes](tests/harvest/werkzeug-safe-join.json)

### Closed enterprise configuration examples

Each check reads one complete ASCII example. Start with a linked fixture, join
its lines without separators and save under the indicated basename. Preserve
spacing, field order and the final newline. The reader normalizes CRLF to LF.
A source outside the bounded template yields `not_established`. The digest
covers the raw input. The fixtures include conforming and failing examples.

The exhaustive comparisons cover the finite combinations of field choices in
each template. These checks cannot establish whether any example is deployed,
whether a separate policy overrides it, or how a runtime interprets it. Use the
pinned collector and inspect the selection report before relying on an answer.

#### `lh/actions-pr-pins`

The workflow uses pull_request, grants contents read, pins checkout to a listed 40-digit hex revision and disables persisted credentials.

A single GitHub Actions YAML job with one checkout step on a fixed runner label. The closed template accepts only its enumerated literals, field order and spacing, with a final line break. The grid exhausts 120 LF forms. CRLF normalizes to LF.

The revision is a literal pin. Commit provenance, runner integrity, repository settings and other workflows are unverified.

[Source examples and expected outcomes for `pull-request.yml`](tests/harvest/actions-pr-pins.json)

#### `lh/argon2id-params`

The argon2 PasswordHasher call selects Argon2id with the specified bounds for iterations, memory, parallelism, digest length and salt length.

One Python constructor with iterations 3 to 6, memory 65536 to 262144 KiB, parallelism 1 to 4, hash length 32 to 64 and salt length 16 to 32 required. The closed template accepts only its enumerated literals, field order and spacing, with a final line break. The grid exhausts 2304 LF forms. CRLF normalizes to LF.

The bounds are a local policy. They do not establish entropy, deployed cost, package provenance or use of this instance for authentication.

[Source examples and expected outcomes for `password-hasher.py`](tests/harvest/argon2id-params.json)

#### `lh/aws-iam-read`

The single Allow statement grants only s3:GetObject or s3:GetObjectVersion on one of two named report objects.

One IAM JSON policy with one action and one resource. The closed template accepts only its enumerated literals, field order and spacing, with a final line break. The grid exhausts 70 LF forms. CRLF normalizes to LF.

The result excludes inherited rights, attached policies, resource contents and runtime authorization.

[Source examples and expected outcomes for `read-policy.json`](tests/harvest/aws-iam-read.json)

#### `lh/azure-storage-guard`

The Azure storage properties disable public blob access and shared key authorization and require HTTPS with TLS 1.2.

One JSON properties fragment with a network default of Deny and one listed bypass setting required. The closed template accepts only its enumerated literals, field order and spacing, with a final line break. The grid exhausts 144 LF forms. CRLF normalizes to LF.

These fields do not establish effective network rules, endpoint access, identity grants, API version support or deployed account settings.

[Source examples and expected outcomes for `storage-properties.json`](tests/harvest/azure-storage-guard.json)

#### `lh/cors-trusted-origin`

The Nginx header fragment uses one fixed allowlisted origin with credentialed CORS and explicitly varies by Origin.

Three ordered add_header directives with literal values or an origin variable. The closed template accepts only its enumerated literals, field order and spacing, with a final line break. The grid exhausts 60 LF forms. CRLF normalizes to LF.

The pattern does not check response cache behavior, duplicate headers from other scopes, upstream headers or authorization.

[Source examples and expected outcomes for `cors-headers.conf`](tests/harvest/cors-trusted-origin.json)

#### `lh/csp-script-src`

The CSP header limits script-src to self or none and forbids objects and base URI changes.

One HTTP header with default-src, script-src, object-src and base-uri directives. The closed template accepts only its enumerated literals, field order and spacing, with a final line break. The grid exhausts 216 LF forms. CRLF normalizes to LF.

The header alone does not establish delivery, script trust, inline handler behavior in older clients or absence of other script sources.

[Source examples and expected outcomes for `script-policy.txt`](tests/harvest/csp-script-src.json)

#### `lh/docker-daemon-socket`

The Docker daemon configuration lists a single local Unix socket and enables no-new-privileges and live restore.

One daemon.json object with hosts, no-new-privileges and live-restore fields. The closed template accepts only its enumerated literals, field order and spacing, with a final line break. The grid exhausts 32 LF forms. CRLF normalizes to LF.

This does not establish socket ownership, group membership, systemd flags, effective runtime defaults or network isolation.

[Source examples and expected outcomes for `daemon.json`](tests/harvest/docker-daemon-socket.json)

#### `lh/docker-isolation`

The Docker create request leaves privileged mode off, requests a private PID namespace, drops all capabilities and sets a read-only root filesystem.

One container JSON request with a listed image label and four HostConfig fields. The closed template accepts only its enumerated literals, field order and spacing, with a final line break. The grid exhausts 108 LF forms. CRLF normalizes to LF.

This does not establish image provenance, runtime interpretation, mount security, sandbox strength or actual process privileges.

[Source examples and expected outcomes for `container-create.json`](tests/harvest/docker-isolation.json)

#### `lh/ec2-imdsv2`

The EC2 metadata options require tokens, limit PUT responses to one hop, disable IPv6 metadata and select a listed instance.

One JSON ModifyInstanceMetadataOptions request with the HTTP endpoint enabled. The closed template accepts only its enumerated literals, field order and spacing, with a final line break. The grid exhausts 72 LF forms. CRLF normalizes to LF.

The request does not establish actual instance settings, token confinement, credential scope or resistance to arbitrary relays.

[Source examples and expected outcomes for `metadata-options.json`](tests/harvest/ec2-imdsv2.json)

#### `lh/egress-ipv4`

The fetch record selects a listed documentation address, HTTPS on port 443 and zero redirects.

One JSON fetch record with a tagged destination, scheme, numeric port and redirect limit. The tags distinguish documented examples, private CIDRs, loopback and link-local classes. The closed template accepts only its enumerated literals, field order and spacing, with a final line break. The grid exhausts 480 LF forms. CRLF normalizes to LF.

The supplied classification is assumed. This example does not derive CIDR membership or verify DNS responses, IPv6, proxies or network reachability.

[Source examples and expected outcomes for `fetch-target.json`](tests/harvest/egress-ipv4.json)

#### `lh/gcp-bucket-access`

The Cloud Storage bucket record selects a listed bucket, enables uniform bucket-level access, enforces public access prevention and enables versioning.

One JSON bucket resource fragment with name, iamConfiguration and versioning. The closed template accepts only its enumerated literals, field order and spacing, with a final line break. The grid exhausts 32 LF forms. CRLF normalizes to LF.

The fields do not establish IAM grants, signed URL exposure, retention, object history or actual cloud configuration.

[Source examples and expected outcomes for `bucket-controls.json`](tests/harvest/gcp-bucket-access.json)

#### `lh/graphql-limits`

The GraphQL policy requires authorization on each field, disables introspection and sets finite depth and complexity budgets.

One application JSON contract with depth 1 to 8 and complexity 1 to 500 required. The closed template accepts only its enumerated literals, field order and spacing, with a final line break. The grid exhausts 384 LF forms. CRLF normalizes to LF.

This policy record does not establish resolver coverage, fragment expansion costs or behavior of a GraphQL implementation.

[Source examples and expected outcomes for `graphql-policy.json`](tests/harvest/graphql-limits.json)

#### `lh/jwt-key-headers`

The protected JWT header selects RS256 with a listed local key identifier and contains no jku or embedded jwk.

One decoded JSON header with typ, alg, kid and optional remote or embedded key fields. The closed template accepts only its enumerated literals, field order and spacing, with a final line break. The grid exhausts 216 LF forms. CRLF normalizes to LF.

The header is untrusted data. No signature, key lookup, token claim, encoding or key provenance is verified.

[Source examples and expected outcomes for `protected-header.json`](tests/harvest/jwt-key-headers.json)

#### `lh/k8s-pod-secctx`

The Pod disables host PID sharing, requests non-root execution and RuntimeDefault seccomp, disables privilege escalation and sets a read-only root.

One Kubernetes YAML Pod with one named container, a listed image tag and explicit security contexts. The closed template accepts only its enumerated literals, field order and spacing, with a final line break. The grid exhausts 96 LF forms. CRLF normalizes to LF.

This does not cover admission mutations, host volumes, image contents, capabilities, container runtime behavior or effective UID.

[Source examples and expected outcomes for `reports-pod.yaml`](tests/harvest/k8s-pod-secctx.json)

#### `lh/k8s-rbac-reader`

The namespaced Role lists one read verb on pods or services and the RoleBinding targets that Role instead of cluster-admin.

Two ordered Kubernetes YAML documents for a Role and a RoleBinding in reports, binding the report-reader service account. The closed template accepts only its enumerated literals, field order and spacing, with a final line break. The grid exhausts 210 LF forms. CRLF normalizes to LF.

Other bindings, resource sensitivity, aggregation, namespace contents and effective privileges are outside this check.

[Source examples and expected outcomes for `reader-role.yaml`](tests/harvest/k8s-rbac-reader.json)

#### `lh/nginx-proxy-framing`

The proxy fragment buffers requests, fixes the upstream, clears Connection and Transfer-Encoding and leaves Content-Length to the proxy.

One Nginx location with HTTP/1.1, fixed proxy_set_header directives and a proxy_pass target. The closed template accepts only its enumerated literals, field order and spacing, with a final line break. The grid exhausts 216 LF forms. CRLF normalizes to LF.

The fragment does not establish parser agreement, effective upstream framing, inheritance, request rejection or resistance to request smuggling.

[Source examples and expected outcomes for `proxy-location.conf`](tests/harvest/nginx-proxy-framing.json)

#### `lh/oidc-pkce`

The client record selects authorization code, requires S256 PKCE and lists exactly one approved HTTPS callback without wildcards.

One application JSON record containing a response type, PKCE settings and one redirect URI. The closed template accepts only its enumerated literals, field order and spacing, with a final line break. The grid exhausts 90 LF forms. CRLF normalizes to LF.

The record is a local contract. It does not establish verifier entropy, server enforcement, exact matching at runtime or state and nonce validation.

[Source examples and expected outcomes for `oidc-client.json`](tests/harvest/oidc-pkce.json)

#### `lh/postgres-tenant-rls`

The migration enables and forces row security and adds a restrictive all-command policy with tenant equality comparisons in USING and WITH CHECK.

A SQL migration on public.invoices with one policy for app_user and a UUID tenant_id column. The closed template accepts only its enumerated literals, field order and spacing, with a final line break. The grid exhausts 128 LF forms. CRLF normalizes to LF.

This does not establish a trustworthy session setting, permissive policy availability, role inheritance, owner behavior or bypass rights.

[Source examples and expected outcomes for `tenant-policy.sql`](tests/harvest/postgres-tenant-rls.json)

#### `lh/psycopg-binds`

The psycopg cursor call keeps the lookup value in a singleton parameter tuple and uses a fixed query with one placeholder.

One Python function taking a cursor and lookup value with a single execute call. The closed template accepts only its enumerated literals, field order and spacing, with a final line break. The grid exhausts 405 LF forms. CRLF normalizes to LF.

The check assumes the supplied cursor implements psycopg binding. It does not establish query authorization or database role policy.

[Source examples and expected outcomes for `lookup_psycopg.py`](tests/harvest/psycopg-binds.json)

#### `lh/redis-local-auth`

The Redis fragment binds only loopback, enables protected mode and uses one of two designated nonempty requirepass test markers.

A three-line Redis configuration with literal bind, protected-mode and requirepass values. The closed template accepts only its enumerated literals, field order and spacing, with a final line break. The grid exhausts 48 LF forms. CRLF normalizes to LF.

The markers are synthetic examples and provide no secrecy. This does not check other files, ACLs, effective binds or password strength.

[Source examples and expected outcomes for `reports-redis.conf`](tests/harvest/redis-local-auth.json)

#### `lh/s3-public-block`

The S3 request sets all four public access block flags on a listed report bucket.

One JSON PutPublicAccessBlock request with a bucket and four Boolean flags. The closed template accepts only its enumerated literals, field order and spacing, with a final line break. The grid exhausts 48 LF forms. CRLF normalizes to LF.

The request does not establish applied settings or effective access via account policies or access points.

[Source examples and expected outcomes for `public-block.json`](tests/harvest/s3-public-block.json)

#### `lh/s3-tls-only`

The bucket policy denies all S3 actions to all principals on the reports bucket and its objects when SecureTransport is false.

One JSON policy containing one Boolean transport condition and one statement. The closed template accepts only its enumerated literals, field order and spacing, with a final line break. The grid exhausts 96 LF forms. CRLF normalizes to LF.

This checks a written deny pattern. Policy installation and transport on any endpoint remain unverified.

[Source examples and expected outcomes for `transport-policy.json`](tests/harvest/s3-tls-only.json)

#### `lh/sqlalchemy-binds`

The SQLAlchemy text call uses a fixed query and passes the lookup value separately in the parameter mapping.

One text import and one Python function taking a connection and lookup value. The closed template accepts only its enumerated literals, field order and spacing, with a final line break. The grid exhausts 405 LF forms. CRLF normalizes to LF.

The connection, imported module, backend, transaction context and data access policy are assumed.

[Source examples and expected outcomes for `lookup_sqlalchemy.py`](tests/harvest/sqlalchemy-binds.json)

#### `lh/terraform-kms-state`

The Terraform S3 backend enables encryption, names a listed KMS key ARN and uses a designated state object.

One literal terraform backend block in us-east-1 for the reports-state bucket. The closed template accepts only its enumerated literals, field order and spacing, with a final line break. The grid exhausts 32 LF forms. CRLF normalizes to LF.

The text does not establish initialization inputs, bucket permissions, applied key policy or encryption of historical versions.

[Source examples and expected outcomes for `backend.tf`](tests/harvest/terraform-kms-state.json)

#### `lh/tls-client-verify`

The Python client requests a default TLS context, enables hostname checks, requires certificates and supplies an approved reference hostname.

One ssl.create_default_context call, two property assignments and one wrap_socket call on a supplied socket. The closed template accepts only its enumerated literals, field order and spacing, with a final line break. The grid exhausts 36 LF forms. CRLF normalizes to LF.

The source does not establish trust-store content, module provenance, name resolution or a successful handshake.

[Source examples and expected outcomes for `client_tls.py`](tests/harvest/tls-client-verify.json)

### Structured enterprise profiles (v2)

Each profile below checks one complete bounded file. Select its full name to request the structured policy. The original names retain their closed grammars, selectors and terms. The two families have separate fact kinds and premise IDs. Never use a result for one to discharge the other.

The [optional context reader](context_v1/README.md) supplies separate external observations. It is outside the pinned single-file collectors.

Structured v2 adds twelve separately named policies. It deliberately drops
fixture-specific name lists, account lists, host lists and revision lists.
Review each new claim before switching profiles. Where those lists are
requirements, use the original unsuffixed profile. A syntactically
valid identifier or pin says nothing about who approved it.

For these profiles pass one full ASCII file (up to 32768 bytes, 512 lines)
per invocation. The selector uses the original example name or an extension
and content hint. A missed, incomplete or undecided selection provides no
evidence. Never merge independent file results into a repository verdict.
A missing required declaration can fail an explicit presence check.
Structured v2 requires explicit Argon2id settings and explicit hostname and
certificate checks. In fully understood static calls omissions refute the
declaration even if an installed library would supply safe defaults.
The previous build at e772a7aa abstained on some of these omissions.
For Python the claim quantifies over matching sites, not over reachability.
Connections, socket endpoints and password inputs are outside the checked
settings. SQLAlchemy checks the stated SELECT lookup shape, not SQL safety.
Only a closed subset can establish a positive. A literal counterexample in
a larger module still requires resolving every relevant site.
Each S3 account or bucket block stands on its own. An account declaration
cannot establish the flags of a separate bucket. A response with no target
is unresolved. Only literal declarations and supported in-file references
are resolved. IAM checks written Allows even in the presence of conditions.
Tenant policies require one restrictive ALL policy per table. Transaction
wrappers are supported, procedural code and unknown functions abstain.
A supported file with a failed predicate is disproven. Unsupported syntax,
missing evidence and unrecognized references give no verdict. No file is
executed. Commands in supported literal configuration fields are opaque data.

Use Python 3.14 with PyYAML 6.0.1 on its isolated interpreter path. Without
this YAML reader the YAML forms abstain. The reader consumes representation
nodes only, refuses explicit tags, anchors, aliases and duplicate keys, and
recognizes a narrow scalar grammar. JSON uses unique keys at every depth.
Each standalone program contains all its policy logic so its digest includes
the shared reader. Neither the interpreter nor dependencies are proved.

The checks below describe declarations only. They do not validate installed
software, external resources, runtime defaults beyond the stated subset,
cross-file composition or live access. The Lean proofs in
`claims/StructuredV2.lean` begin after extraction of the Boolean fields.
The original enterprise profiles retain the closed example grammar.
Use the linked fixtures for complete input and refusal examples.

#### `lh/actions-pr-pins-v2`

The workflow enables pull_request without pull_request_target. Each job grants contents read and no writes. External actions use 40 hex pins and at least one checkout step is declared with all checkouts disabling credential persistence.

[Source examples](tests/harvest/actions-pr-pins-v2.json) · [Collector](collectors/lh_actions_pr_pins_v2.py)

#### `lh/argon2id-params-v2`

All explicit PasswordHasher calls specify Argon2id, time cost 3 to 6, memory 65536 to 262144 KiB, parallelism 1 to 4, digest length 32 to 64 and salt length 16 to 32 bytes.

[Source examples](tests/harvest/argon2id-params-v2.json) · [Collector](collectors/lh_argon2id_params_v2.py)

#### `lh/aws-iam-read-v2`

At least one written Allow exists and every Allow specifies only S3 GetObject or GetObjectVersion on concrete object ARNs. A Deny cannot excuse a broad written Allow.

[Source examples](tests/harvest/aws-iam-read-v2.json) · [Collector](collectors/lh_aws_iam_read_v2.py)

#### `lh/docker-isolation-v2`

Every Compose service or Docker create request uses private PID, no privilege, all capabilities dropped with none added and a read-only root. OCI requires noNewPrivileges, its own PID namespace, five empty capability sets and read-only root.

[Source examples](tests/harvest/docker-isolation-v2.json) · [Collector](collectors/lh_docker_isolation_v2.py)

#### `lh/k8s-pod-secctx-v2`

Each declared Pod or Deployment container including init containers uses private PID, effective non-root and RuntimeDefault, a non-latest tag or digest, no privilege or capability additions, disabled escalation and a read-only root.

[Source examples](tests/harvest/k8s-pod-secctx-v2.json) · [Collector](collectors/lh_k8s_pod_secctx_v2.py)

#### `lh/k8s-rbac-reader-v2`

All Role and ClusterRole rules are restricted to get, list or watch on core pods or services. Any included service account bindings reference included roles.

[Source examples](tests/harvest/k8s-rbac-reader-v2.json) · [Collector](collectors/lh_k8s_rbac_reader_v2.py)

#### `lh/postgres-tenant-rls-v2`

Each named table enables and forces RLS and declares exactly one policy, a restrictive ALL policy with matching USING and WITH CHECK tenant_id equality to a UUID current_setting. The setting ends in tenant, tenant_id, current_tenant or current_tenant_id.

[Source examples](tests/harvest/postgres-tenant-rls-v2.json) · [Collector](collectors/lh_postgres_tenant_rls_v2.py)

#### `lh/s3-public-block-v2`

Each explicit account or bucket public access block request or resource enables all four flags independently. A named bucket in the file needs its own block.

[Source examples](tests/harvest/s3-public-block-v2.json) · [Collector](collectors/lh_s3_public_block_v2.py)

#### `lh/s3-tls-only-v2`

For every named bucket a single Deny covers all principals and all S3 actions on the bucket and all objects when aws:SecureTransport is false.

[Source examples](tests/harvest/s3-tls-only-v2.json) · [Collector](collectors/lh_s3_tls_only_v2.py)

#### `lh/sqlalchemy-binds-v2`

Every recognized connection execute site uses a literal SQLAlchemy text SELECT with named equality predicates and a separate mapping from exactly the bind names to function parameters.

[Source examples](tests/harvest/sqlalchemy-binds-v2.json) · [Collector](collectors/lh_sqlalchemy_binds_v2.py)

#### `lh/terraform-kms-state-v2`

A literal S3 backend names a bucket, state key and region, enables encryption and uses a KMS key ARN in that region.

[Source examples](tests/harvest/terraform-kms-state-v2.json) · [Collector](collectors/lh_terraform_kms_state_v2.py)

#### `lh/tls-client-verify-v2`

Each recognized default client SSL context explicitly enables hostname checks and requests CERT_REQUIRED before every wrap with a literal multi-label DNS name.

[Source examples](tests/harvest/tls-client-verify-v2.json) · [Collector](collectors/lh_tls_client_verify_v2.py)
