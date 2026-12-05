# P-TOOLCHAIN: narrowed into two external pins and two checked relations

Premise `cecece564ec362e29e4dc014b19633583aa83bbac66dbaf2727c11c98e5845eb` (alias P-TOOLCHAIN), as
premises/PREMISES.json records it at base `8b2966f165339dfcdf30e1ebcd79191e61b22fe0`:

- artefact: `{"kind": "external", "path": null, "sha": "7289597a44543246c9227b8cae501767e095ce17f6d448b95fc4a8dc97268f6d"}`
- statement: "Lean 4.35.0 with lean_check at its pinned sha decides the Lean; cargo builds the crate offline with an
  empty CARGO_HOME."
- scope: `kernel/`; source: "K1-SK landing record (P4)"; status `premised`; cited by claims kernel/k1, kernel/k0-r,
  kernel/e1.

Delivery: **narrowed**. ROW.json replaces it with four premised children (ids by tree_check's content_key):

| alias | id | pin | kind |
|---|---|---|---|
| P-TOOLCHAIN-LEAN-RELEASE | `4bc17a924585d8acd280ce7e63d2e2b330bb118206ab0b22753a8803dab31f8b` | file ci/lean/TOOLCHAIN.json | external pin |
| P-TOOLCHAIN-LEAN-CHECK | `7960ef3ff960c1d73a623331e5e1756b7f2b7a3eae3203db78fc58c82357e8bb` | file ci/tools/lean_check.py | checked relation (spec_run over the lean rows) |
| P-TOOLCHAIN-CARGO-CLOSURE | `f85f7405ad4c4343d07bd5834c8de58ff95d764368ee1a0e94284935c0f3b7d9` | file Cargo.lock | checked relation (cargo_closure.py) |
| P-TOOLCHAIN-RUST-RELEASE | `583a49ef1679cbd09204c5d902528b563134b8c2a5a9e9154f51ae030ef9d604` | file rust-toolchain.toml | external pin |

Each child's statement is inside the parent's; together (pin(Lean) and lean_check decides, no dependency and
pin(Rust)) they give the parent's two sentences. The lean_check child's statement is the plan's, made exact where the
tool is narrower than the plan's words: lean_check skips paths naming heldout, held_out or sealed (so "every grammar/
and premises/ file" holds outside those paths), and it checks the Lean binary by its version line only. The
cargo-closure child is pinned by Cargo.lock: with `cargo build --locked` a manifest change that alters the dependency
set without the lock fails the build, and cargo_closure reads both manifests and the lock on every run.

## Relation 1: lean_check decides the Lean (rows under ci/spec/lean/ and ci/spec/lean_axioms/)

| sentence of the statement | rows that turn red when it breaks |
|---|---|
| runs the pinned Lean (`--lean` must report `version 4.35.0,`) | **none stateable as a row**: spec_run fills `{{lean}}` itself and refuses a row that names `--lean` (META-LEAN case lean-row-names-lean). Reading outside the rows: a stand-in printing `version 4.34.0` gives exit 2 (`is not Lean 4.35.0`). A stand-in printing `version 4.35.0` with another commit passes the version check; every file then fails closed (`the axiom check did not complete`). The archive digest is checked by rebuild-lean and spec-lean-rows before the binary runs. |
| on every grammar/ and premises/ file | lean/roots/whole-tree, lean/roots/outside-refused, lean/roots/strays-removed, lean/planted/tree (its skipped-path file is not read: the exception the statement names), lean/premises/c2, lean/premises/preC2 |
| refuses any axiom outside propext, Quot.sound, Classical.choice | lean/token/Axiom, lean/token/PremisesOutside, lean/token/Opaque (the pre-Lean `axiom`/`opaque` tokens outside premises/); lean/premises/c2, lean/premises/preC2 (Premises.* axioms through the manifest); **new**: lean_axioms/sorryax-by-name, lean_axioms/native-option (an outside axiom reached in a file outside premises/ with no forbidden token, so only the axiom check from Lean's environment refuses it) |
| refuses sorry | lean/token/Sorry, lean/prelean/first-hit, lean/pr-edited (and lean/token/Admit) |
| refuses #eval | lean/token/Eval (and lean/token/ElabClaim, lean/token/Prelude for the other compile-time commands) |
| refuses native_decide | lean/token/Native; **new**: lean_axioms/native-option (`decide +native` reaches the native evaluation without the token; refused by its auxiliary axiom) |
| reports a file passed only when lean exits 0 on it | lean/rejected (Cert/Broken lean_rejected, Cert/OnBroken import_failed), lean/clean; a cached pass (lean/cache/trust, lean/cache/claim-unlisted) is a pass lean gave on a main push for byte-identical content; axiom_check_incomplete stays a DEFECTIVE entry at the base |

Before the two new rows, no lean row reached `axioms_outside` from a file outside premises/: under a copy of the base's
lean_check whose allow-list also admits sorryAx and the native auxiliary axiom, every base lean row still reads as
stated, and both new rows read ROW-DIFFERS.

## Relation 2: the dependency closure (ci/tools/cargo_closure.py)

Input channels: argv only (`--root`, `--out`, `--meta`); the files TREE/Cargo.toml, each member's Cargo.toml, TREE/Cargo.lock
and the entry names of every directory under the tree but the top-level .git (a cargo config anywhere: an entry whose
compared name is `config` or `configtoml` inside a directory or link whose compared name is `cargo`, or a link whose
compared name is `cargo`, the name compared after NFKD, upper- then lower-casing and dropping every character that is
not an ASCII letter or digit); no environment variable; the working directory only as `--root`'s default. Every
prefix of a relative path as written must fold inside the tree, or to the tree itself; a prefix that folds above the
tree, or an absolute path as written, makes the path outside, refused as leaving the tree (exit 1). Every path
the tool takes from a manifest or reads is folded as text, as cargo folds it, and no segment of it under the tree may
be a symlink, so the path read is the path cargo reads. Malformed input is exit 2, never a verdict: a missing,
unreadable, non-UTF-8 or invalid TOML file, a manifest with no [workspace], a member directory without Cargo.toml, a
member name read twice, a member [package] without string name and version, a symlink at any segment under the tree of
a member line, a member pattern's prefix or expansion, a dependency path, a manifest or the lock, a glob form other
than a whole `*` segment in workspace.members, and any other fault reading the inputs (caught and reported as a setup
error). Plants: ci/spec/cargo_closure/META.json (75 cases, must exit 0; each exit-1 case names the [file, where] pairs
it must give and each exit-2 case a phrase its error must hold), META-CONTROL.json (two rows, must exit 1 with both
not as stated: one whose exit differs, one whose exit agrees and whose [file, where] pair is wrong). The CI reading the
gate stands beside is rebuild-build's `cargo build --locked --offline` with an empty CARGO_HOME, then
`git diff --exit-code -- Cargo.lock`. CARGO_* environment variables are outside its sight; the build job sets
CARGO_HOME to an empty directory.

Not established: that no manifest key other than a dependency makes cargo compile a file from outside the tree (a
target's `path`, the build script's path); cargo_closure reads neither, and the closure gate's cargo arm refuses them for
the kernel crate only. Work that would establish it: a manifest rule in a follow-up gate unit, or the compiler's own
file list on the host build.

Not established: that no cargo config sits in a directory above the checkout on the runner (cargo reads every parent's
.cargo/; the tool walks the tree only). Work that would establish it: an assertion in the build job, before it builds,
that no directory above the checkout holds a cargo config.

Not established: that every source file cargo compiles for a member is a regular file inside the tree. Work that would
establish it: the build tool's refusal, shown by a row; or a link refusal in this gate's walk.

The cost the prefix rule accepts: a path that rises above the tree and returns is refused although cargo reads it
wholly inside the tree by text. The two shapes, written as the cases write them (`{{up}}` a parent step), are a
member line such as `{{up}}/outside/l/{{up}}/{{up}}/tree/a` (case r5-member-above) and a dependency `path` such as
`{{up}}/{{up}}/outside/l/{{up}}/{{up}}/tree/b` from `a/Cargo.toml` (case r5-dep-above); cargo 1.99.1, read directly
in scratch copies, builds TREE/a and TREE/b from both, and the gate refuses both as leaving the tree.

Follow-up for a later unit, not done here: the walk refusing any symbolic link anywhere under the tree, with a case per
shape (a linked `src`, a linked source file, a link elsewhere).

Follow-up for a later unit, not done here: dropping the guard that skips the tree's own top directory when the walk
decides whether a directory is a cargo config directory (a top-level file named `config` or `config.toml` when the
checkout directory itself compares as `cargo`).

## The pins

EVIDENCE.json: what the tree pins (file, field, value), what stays outside the core and the findings. lean-toolchain
(`leanprover/lean4:v4.35.0`), ci/lean/TOOLCHAIN.json (version 4.35.0) and the host Lean (4.35.0, commit
eb6cafb7290e8bd5f2937522d8d804f58f02bafc) agree on the version; TOOLCHAIN.json has no commit field, so the commit is
not pinned in the tree. rust-toolchain.toml names 1.99.1.
