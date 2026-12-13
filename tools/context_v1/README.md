# StructuredV2 research reader

Use Python 3.14 with a clean environment in the trusted checkout root. The CLI imports only the fixed collector list from this checkout. Clear PYTHONPATH and PYTHONHOME first, then give the CLI one complete file on stdin, or supply an explicit project as JSON. Capture the entire input and output together with the commit, pack and toolchain for review. This is an opt-in adapter. The adapter accepts only v2 kinds. It supplements the separately pinned single-file collectors for research. Original unsuffixed profiles retain the Wave 2 policies.

~~~sh
python3.14 -BS -m tools.context_v1.reader --kind argon2id-params-v2 --project <<'JSON'
{"target":"app.py","files":{"app.py":"from settings import T\nfrom argon2 import PasswordHasher, Type\nph = PasswordHasher(type=Type.ID,time_cost=T,memory_cost=65536,parallelism=1,hash_len=32,salt_len=16)\n","settings.py":"T = 3\n"}}
JSON
python3.14 -BS -m tools.context_v1.test_project .
python3.14 -BS -m tools.context_v1.test_reader
~~~

The first example gives six true predicates. Change the imported name to an absent binding and the vector becomes null. Missing evidence has priority in project mode. The explicit project digest is SHA-256 of the compact sorted ASCII JSON encoding of [target, files]. The separate raw file route hashes the unedited bytes. [Project grammar](PROJECT.md) gives the bounds and deployment assumptions.

For a single file the original projection has priority. If it abstains, a second parser may disprove a written declaration. This extends the grammar to UTF-8 Python, static import and call shapes, direct client forwarding, literal policy structure, object-only resources, and simple DDL surrounding RLS statements. The file limit is 32 KiB and 512 lines. This path accepts only a complete Boolean vector with a false predicate. For example, a nonliteral DDL expression passed to text without any parameter mapping cannot be the required literal SELECT lookup. A wildcard suffix cannot be a concrete object ARN regardless of a policy variable earlier in the string. The rules are about declarations. Unrelated calls, data values and runtime reachability can remain unknown. Refutations do not diagnose exploits, deployed state or library defaults.

Output contains the route, digest, Boolean vector and an external fact following the existing schema. The decision is unknown, satisfies or violates. The fact is for downstream differential testing only. Never attribute its extraction to a served maker or use it to replace a release receipt. Lean and kernel comparisons begin after extraction. There is no automatic discovery of a repository boundary and no inference of whole-repository compliance from a target or directory.

## Additional whole-file declarations

Only after both earlier file paths abstain, the reader tries an inventory of Python declarations or the structured data reader. Both can now supply an affirmative vector. Inputs keep the same 32 KiB and 512 line bounds. The project path and all served collectors are unchanged. To exercise the new pairs run `python3.14 -BS -m tools.context_v1.test_inventory`.

The Python inventory checks the syntax tree, symbol table and control scopes without generating bytecode. It checks all direct relevant uses in a bounded grammar and rejects unrecognized object flows. A declared type is evidence of written intent. It does not establish runtime identity, call reachability, or the behavior of an import.

* A module-level PasswordHasher with direct method uses can take literal integers, unique earlier module constants and one bounded multiplication of two positive literal integers. All six fields are required. The module may contain unrelated helper functions.
* A single default SSL client context may travel through one local factory return. The producer sets both fields once in its own suite before the wrap. The host is a literal or a single module constant. A supplied socket parameter needs additional recognized context setup on this route. Dynamic settings, aliases and repeated assignments refuse.
* SQLAlchemy execute sites can use a declared connection or session parameter or a single constructor injection into a method receiver. The check accepts a static query including a restricted sqlc name header, exact equality binds, and a separate dictionary of parameters. It excludes the connection itself as a bound value. A direct engine context manager is supported for counterexamples only.

Do not treat this reader as a Python interpreter. It cannot validate dependencies or exclude effects hidden outside the inspected syntax. Keep independent negative controls when widening any site rule.

The structured route parses the whole document before isolating evidence-bearing fields. A command string, a concurrency group or an environment value cannot supply a missing policy value. It checks every recognized service, rule, bucket and statement. An IAM condition cannot turn a wildcard Allow into a concrete read. The migration reader uses a bounded SQL token grammar with an ordered inventory per table. Unsupported syntax, an unresolved backend or an incomplete projected vector supplies no affirmative. Run `python3.14 -BS -m tools.context_v1.test_structured` for paired examples covering nine packs.
