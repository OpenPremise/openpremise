# OpenPremise

OpenPremise checks software requirements and shows the evidence behind each answer.
The Rust kernel runs offline. Lean models describe parts of the reasoning.
[Run a sample](#run-one-evaluation) or [read a verdict](.github/skills/read-a-verdict/SKILL.md).
Assure uses this engine for hosted checks. In an agent with the v1 `assure` tool, use `/assure` to check a question or the repository requirements. Review the files and get permission before sharing them.

## Read the result

| Result | What to inspect |
| --- | --- |
| **Holds** | The check supports the requirement in the stated scope. Read the basis, dependencies and limits. |
| **Disproven** | Follow the deciding fact back to the input that contradicts the requirement. |
| **Not established** | Read `reason` and `work`. The check may lack an input, evidence or a rule for this requirement. |

A claim can cite a theorem and still rest on judgement. The [kernel](kernel/src/claims.rs) assigns
`basis: "theorem"` only when the claim names a theorem, has no outstanding `unproved` items and
has a matching verification record. For `judgement`, inspect what remains to be shown.

For example, the Python route-guard proof in [profiles/PythonRouteGuardEvidence.lean](profiles/PythonRouteGuardEvidence.lean)
establishes that every positive route word rests on declared fact evidence in the published rule
tables. Connecting that fact document to a deployed application still requires the declared
framework, inventory and code premises of the public claim. See [what the profile can establish](.github/LIMITS.md#what-an-answer-carries).

## What a premise is

A premise describes an external dependency at a specific release. Its [ledger entry](premises/PREMISES.json)
identifies the statement. A [footing](premises/footings/) records the evidence, such as a source read
or an isolated run. A missing or insufficient footing cannot support a claim.

A repository assumption describes the code under review. Look for an inferred interpreter release
(`assumed`) or a code pattern the reader could not inspect directly (`assumed_code`). Each code item
identifies the location, whether it concerns the subject or surrounding code, why it matters and
what would resolve it. These assumptions stay out of the library ledger.

### Configurations and premise floors

- **General** is the default. It can admit single-reviewer genesis evidence while the
  [floor](premises/FLOOR.json) permits it. Claims depending on repository assumptions have qualified
  outcomes such as `holds_on_assumed_code`. Report them separately.
- **Strict** (`--premise-floor strict`) leaves a claim unresolved if it depends on a repository
  assumption or a footing below the floor. Read the stated reason and next step.

## Find your way

| I want to… | Start here |
|---|---|
| Run an evaluation | [kernel/RUN-YOUR-OWN-CHECKER.md](kernel/RUN-YOUR-OWN-CHECKER.md): build the binary and run it on a sample. |
| Understand a verdict | [read-a-verdict](.github/skills/read-a-verdict/SKILL.md): outcome words ([ANSWER-WORDS.json](kernel/lists/ANSWER-WORDS.json)), reasons, and premises. |
| Inspect a premise | [premises/](premises/README.md): each premise, its pinned release, and its footing record. |
| Change a rule | [kernel/profiles/](kernel/profiles/): each profile's rules, fact types, vocabulary, and claims table. |
| Decompile tests | [decompile-tests](.github/skills/decompile-tests/SKILL.md): convert eligible property tests into `.oppack` rules and witnesses. |
| Read a proof | [grammar/](grammar/README.md): Lean models and theorems; [profiles/](profiles/README.md) holds profile proofs. |
| Reproduce the CI gates | [ci/](ci/README.md): validation tools and specification rows. |
| Contribute | [CONTRIBUTING.md](.github/CONTRIBUTING.md): add a premise, a pack, a profile, or a theorem. |

Top-level folders and short labels are mapped in [READING-THE-TREE.md](.github/READING-THE-TREE.md). [requirements.md](requirements.md) states what this repository is for; each major folder carries its own `requirements.md` beneath it.

## Build

You need Rust 1.99.1, Lean 4.35.0, and Python 3.14 ([rust-toolchain.toml](rust-toolchain.toml), [lean-toolchain](lean-toolchain)).

```sh
cargo build --locked --offline --release -p assure-kernel
lake build
```

`cargo build` needs no network (zero external crate dependencies) and writes `target/release/assure-kernel`. `lake build` compiles every Lean file in the repository; if a proof fails, the build fails.

## Run one evaluation

This walkthrough runs `pg-declared` (declared PostgreSQL) on the sample bundles in [kernel/samples/pg-declared/](kernel/samples/pg-declared/). See [kernel/RUN-YOUR-OWN-CHECKER.md](kernel/RUN-YOUR-OWN-CHECKER.md) for Python and other profiles.

**1. Lay the pinned profile folder.**

```sh
python3.14 -I -B tools/profile_folder.py lay --repo "$PWD" --profile pg-declared --served yes --out "$PWD/pinned"
```

`--repo` must be an absolute path; the command prints the SHA-256 of each laid file.

**2. Run the kernel.**

```sh
mkdir out
target/release/assure-kernel check --profile pg-declared \
    --snapshot kernel/samples/pg-declared/collected/administrators-only/bundle/raw/catalog_snapshot.json \
    --declaration kernel/samples/pg-declared/collected/administrators-only/declaration.json \
    --side-file kernel/samples/pg-declared/collected/administrators-only/bundle/COLLECTION-SIDECAR.json \
    --pinned pinned --out out/claims.json
```

The kernel reads only the passed files and `--pinned`, opens no network connection, spawns no subprocess, reads no environment variable or clock, and never executes its input.

| Exit | Outcome | Output |
|---|---|---|
| `0` | An answer. | Writes `claims.json`, `answer.json`, `facts.json`, and `names.json` into `out/`. |
| `3` | Declaration refused. | Writes one refusal document at `--out` and `check: ended: declaration_refused` on stderr. |
| `2` | Input or setup stop. | One line on stderr; nothing written. |

Exit `70` or `101` signals an internal kernel fault. The parent folder for `--out` must exist.

**3. Read the verdict.**

- **`claims.json`**: one claim per obligation (`3` holds: `SU-1`, `SU-2`, `SU-3`; `0` disproven; `37` not established on `administrators-only`), with outcome words, premises, footings, and `unproved` work.
- **`answer.json` / `facts.json` / `names.json`**: the rule derivation chain, extracted facts, and SHA-256 digests of every input and rule file read.

Run the same command on `kernel/samples/pg-declared/collected/extra-superuser/` to see `SU-1` flip to `disproven` (`2` holds, `1` disproven, `37` not established). Run any command twice: output files are byte-for-byte identical.

## Check coverage on this revision

Run the [coverage counter](tools/coverage_counts.py) from the repository root.

```sh
python3.14 -I -B tools/coverage_counts.py --repo "$PWD"
```

The report lists [built profiles](kernel/lists/PROFILE-WORDS.json), obligations with a rule, theorem
references, premises with evidence and available samples. A rule can still leave a specific input
unresolved. Use `--claims PATH_TO_CLAIMS_JSON` to inspect an actual run.
See the [limits](.github/LIMITS.md) before extrapolating from a sample.

## Extend it

- **Add a premise:** state what a public library release does, attach a footing, and submit it.
- **Add a pack or profile:** declare fact types, makers, rules, footed premises, and test cases as data.
- **Add a theorem:** prove in Lean what a requirement's outcome means or what a premise states, and wire it into the gate.

All paths are documented in [CONTRIBUTING.md](.github/CONTRIBUTING.md).

## Licence

Apache License 2.0. See [LICENSE](LICENSE).

Copyright 2026 Symbolia Assurance Pty Ltd.

The premises in this repository describe public releases of external projects. Each premise cites the release and public archive by file, line range, and digest. Those projects are not part of OpenPremise and are not distributed with it; each remains under its own licence.
