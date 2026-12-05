# K1-CLI: the kernel's K1 entry

The contract K1-SK's kernel implements and P0-3b's `comparator-public` job calls. K1 is the old core's FastAPI ingest
and parse: the inventory with its refusals, the parser pins, the parsed trees and the source-span hashes.

## Build

The workspace crate `assure-kernel` (kernel/Cargo.toml) has a binary target named `assure-kernel`. It is built by
`cargo build --locked --offline --release -p assure-kernel` and run as `target/release/assure-kernel`.

## Command

    assure-kernel k1 --snapshot SNAPSHOT.json --declaration DECLARATION.json --out ARTIFACT.json
                     [--repository REPOSITORY.json] [--parser-pins PINS.json]

**Inputs:**
- `--snapshot` is a `tools/py_ast_snapshot.py` document of one input directory (schema `assure.py-ast-snapshot/v1`,
  or its next schema word `assure.py-ast-snapshot/v2`, under which each .py file's entry, and each capped file's,
  carries its one outcome; node form in kernel/schema/PY-AST-SNAPSHOT.json).
- `--declaration` is that input's declaration.json, as bytes.

The kernel forms the old core's input triple exactly as `oracle/projections/k1.py` `fixture_triple` does:
- **files:** every snapshot entry except the one at path `declaration.json`, each with the bytes of its `content_b64`;
- **declaration:** the JSON value of the `--declaration` bytes;
- **repository:** `{"files": [{"path": p, "mode": "100644"} for p in sorted(files)], "declaration_sha256": sha256 of
  the --declaration bytes}`, with no `commit` and no `tree`.

**Two optional inputs.** Neither is a comparator input today. With neither given, the artifact is byte-identical to the
one the command above writes.
- `--repository R` is a repository document. The kernel reads only `files[].path` and `files[].mode`, as the old
  ingest reads them (pipeline.py:102-105, :110):
  - an entry that is not an object, or whose path is not a string, is skipped;
  - a later entry for the same path wins;
  - the mode is `str(mode or "100644")`: a string as itself, an integer in decimal. Any other truthy value is a setup
    error (exit 2, by name), because the old core reads it by its `str()`;
  - a mode applies only to a path the snapshot lists.
  - R's `commit`, `tree` and `declaration_sha256` are not read. The stored declaration digest is always the sha256 of
    the --declaration bytes.
- `--parser-pins P` is the call-time parser pin list, the kernel's form of the old core's `_pins` swap
  (pipeline.py:168-171). Without P, the pins are the package constant.

It reads nothing else: no other path, no environment variable, no network. It never executes the input.

## Output

ARTIFACT.json is one UTF-8 JSON object, `{"ingest": I, "parse": P, "trees": T, "spans": S}`. Its key order is free,
because k1.py projects it.

- **I** is the old core's `ingest(files, declaration, repository)` record, `assure.codeauth.ingest/v1`. Its keys are
  `schema, run_id, stack, repository{commit, tree}, roots, source_files[], declaration_sha256, declaration,
  requirements_sha256, refusals[], charged` and the seven flags, each value as the old core computes it:
  - `source_files` rows are `{path, bytes, sha256, mode, in_root[, skipped]}`;
  - refusals are `{class, rule, expected, actual, stage, path | pointer}`;
  - FILE_BYTES_BOUND is 524288;
  - every row and refusal is in the old core's order.
- **P** is the old core's `parse(I)` record, with keys:
  - `ingest_sha256`: sha256 of the canonical `_hashed(I)`, as k1.py defines both;
  - `parser_pins`;
  - `trees`: `{path: file sha256}`;
  - `refusals`;
  - `gaps`, present only when non-empty.

  SyntaxError, NUL-byte and too-deep cases are taken from the snapshot's `error`, worded as the old core words them.
- **T** is `{path: Module}` for every path in `P.trees`. Each Module is the snapshot's `tree` for that path,
  unchanged.
- **S** is `{path: [{kind, name, line, end_line, sha256}]}` for the same paths. The targets are `k1.span_targets`, in
  that order. Each sha256 is over exactly those source lines, as the old core's `readset.span` hashes them.

## Exit and determinism

- **Exit 0:** the artifact is written. Refusals inside it are data, not errors.
- **Exit 2:** a usage or setup error, such as a bad flag, an unreadable input, a snapshot schema other than
  `assure.py-ast-snapshot/v1` and `assure.py-ast-snapshot/v2`, or a snapshot `python` that is not 3.14. Under
  `assure.py-ast-snapshot/v2`, also each of these lines: `k1: snapshot: a file whose name is not UTF-8 is outside
  the K1 subset` (a `files_path_form` list that is not empty); `k1: snapshot: no files_path_form list (a malformed
  snapshot)`; `k1: snapshot: a .py entry without its outcome (a corrupt snapshot)`; `k1: snapshot: an entry's
  outcome is not of its form (a corrupt snapshot)`; `k1: snapshot: an entry's members disagree with its outcome
  word (a corrupt snapshot)`; `k1: snapshot: an entry's outcome word disagrees with its own decode (a corrupt
  snapshot)`; and `k1: snapshot: an entry with a member its schema word does not list (a corrupt snapshot)`. One
  line goes to stderr, and nothing is written.
- **Any other exit:** a crash. The comparator reads it as an absent reading.
- **Determinism:** two runs on the same inputs write byte-identical files. The comparator's rerun counts anything
  else as nondeterminism, and that fails.
- **No input bytes** are ever printed to stdout or stderr.

## Conformance

For every input of every set under `oracle/public/`:
1. `python3.14 -m oracle.projections.k1 --fixture DIR --artifact ARTIFACT.json --out k1.json` exits 0, so the
   derived digests are consistent with the facts.
2. The projection equals `oracle/public/<set>/old/<id>.json` byte for byte.

`comparator-public` (P0-3b) runs exactly this on a hosted runner at the head. Its snapshot interpreter is pinned to the
set's recorded `python` (SET-MANIFEST.json), and any other version is a refusal, never a diff.
