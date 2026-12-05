# OpenPremise

Only designated administrators should be PostgreSQL superusers. In the first saved catalog below, the application role `app` is a superuser. In the second, only the declared administrator has that attribute. Run the same requirement on both and inspect the role row that changes the verdict.

For a local check, build the native kernel below. To connect an agent to hosted Assure, download the v0.2.0 [MCP client](https://github.com/Symbolia-Assurance/assure-action/releases/download/v0.2.0/assure-mcp.pyz) and its [SHA-256 checksum](https://github.com/Symbolia-Assurance/assure-action/releases/download/v0.2.0/assure-mcp.pyz.sha256). Save both together and run `shasum -a 256 -c assure-mcp.pyz.sha256` before starting the client.

## Run one evaluation

Start in the checkout root with Rust 1.99.1 and Python 3.14. The two PostgreSQL 16.15 bundles are tracked [sample inputs](kernel/samples/pg-declared/). The check runs offline.

```sh
cargo build --locked --offline --release -p assure-kernel
work="$(mktemp -d)"
python3.14 -IB tools/profile_folder.py lay --repo "$PWD" --profile pg-declared --served yes --out "$work/pinned-pg"
for sample in extra-superuser administrators-only; do
    input="kernel/samples/pg-declared/collected/$sample"
    output="$work/out-pg/$sample"
    mkdir -p "$output"
    target/release/assure-kernel check --profile pg-declared \
        --snapshot "$input/bundle/raw/catalog_snapshot.json" --declaration "$input/declaration.json" \
        --side-file "$input/bundle/COLLECTION-SIDECAR.json" --pinned "$work/pinned-pg" --out "$output/claims.json"
    python3.14 -IB tools/read_verdict.py --out "$output" --claim SU-1
done
```

| PostgreSQL fixture | SU-1 at the general floor | Holds | Disproven | Not established |
|---|---|---:|---:|---:|
| Collected, `extra-superuser` | Disproven. The undeclared `app` role has `superuser=true`. | 2 | 1 | 37 |
| Collected, `administrators-only` | Holds. Only `postgres` has the attribute. | 3 | 0 | 37 |
| Handwritten, `extra-superuser` | Not established. The sidecar names no collector. | 0 | 0 | 40 |
| Handwritten, `administrators-only` | Not established for the same reason. | 0 | 0 | 40 |

Of 40 obligations, 27 have rules. SU-2 and SU-3 hold on both collected samples. All 40 stay open on all four fixtures at the strict floor. See the [native checker guide](kernel/RUN-YOUR-OWN-CHECKER.md) for the Python example, output files and exit codes.

## What the result establishes

`claims.json` gives the result for each requirement examined, the premises it depends on and any remaining work. `answer.json` traces a decision to the facts. A claim can hold under a named repository assumption, which appears separately in the totals. A check covers the supplied inputs and the requirements its profile examines.

Across the ten built-in profiles, none of the 443 claim lines names a theorem. A decided line such as SU-1 records `basis: judgement`. A Lean-backed pack can also ship a theorem about its rule under stated hypotheses. Applying that theorem to a particular application requires evidence for those hypotheses and a binding to that run. [Pack guide](.github/skills/build-a-pack/SKILL.md)

The repository ships the inputs for these native checks and a [Flask/Django fixture replay tool](tools/flask_integrated_replay.py). The harness expects staged snapshots, declarations and discovery records for its 19 archived applications. A hosted receipt can involve other inputs and evidence.

## What a premise is

Software rests on library releases, programming languages, external servers, and tools. An evaluation of your repository cannot prove what PostgreSQL 16 does with a role flag. Instead, that statement about PostgreSQL is written down once as a **premise**, pinned to its release.

A **footing** is evidence tied to a specific dependency release. It can record a run, independent source readings, or a model checked against that release. Single-hand `grade: "genesis"` footings are admitted only while [premises/FLOOR.json](premises/FLOOR.json) is `"open"`, state that up front, and carry the work needed to raise them (see [premises/](premises/README.md)).

Every premise sits in [premises/PREMISES.json](premises/PREMISES.json) with its footing in [premises/footings/](premises/footings/). When a proof lands beneath a premise, its debt falls; when a counterexample is found, every requirement resting on it turns to `not_established`. What your own code does is a requirement to establish, not a library premise.

### What an assumption is

A **premise** describes something pinned outside your repository and lives in the ledger. A **repository assumption** describes the repository being evaluated: an unstated interpreter release (`assumed`) or a code shape the reader does not inspect directly (`assumed_code`). A repository assumption is not a library premise, adds no footing, lowers no premise debt, and never enters the ledger.

Code assumptions come in two kinds, listed with `subject` before `surroundings`:

- **`subject`**: the code the claim is about uses a form the reader does not inspect directly.
- **`surroundings`**: other code (such as an indirect store) that could change the answer.

Each code-assumption item carries its plain sentence, locations (`path` and `line`), why it applies (`bearing`), and its **closer** (`On Enterprise: ...`, the action on Enterprise that establishes it without assuming it).

### Configurations and premise floors

OpenPremise uses the **general** floor (`--premise-floor general`) by default. When the evidence otherwise supports a decision, this floor can report `holds` or `disproven` under a named repository assumption or an admitted genesis footing, keeping assumption-qualified results out of plain totals.

The **strict** floor (`--premise-floor strict`) reports `not_established` whenever a decision depends on any repository assumption or any library footing below the floor. Read the `reason` and `work` fields for the exact actions needed to establish the claim without assuming it.

## Native performance

An earlier release build (`8ef21041`) took roughly 8–42 ms per native `check` in an Express and Next.js rehearsal with profiles already laid. On the Express block-body `POST /admin` example, the unguarded case took 10.3 ms and the external-guard case took 8.1 ms. On Next.js App Router fixture `W01`, the general-floor run took 42.0 ms and the warm strict-floor run took 10.7 ms. These wall times cover local kernel evaluation. The rehearsal measured the cold Rust build separately at 49.51 s and excluded browser navigation and upload from the kernel clock.

The native evaluator uses indexed lookups. Its default facts input limit is 16 MiB, and the per-file limit for rules and vocabulary is 64 MiB. See the [evaluation entry point](kernel/src/entries/eval.rs) for the bounds and the local facts-limit option.

## What is served today

Ten profiles live in [kernel/profiles/](kernel/profiles/) and are built into `assure-kernel check`. `pg-declared` ships collected sample bundles (where `SU-1`, `SU-2`, and `SU-3` decide on the collected PostgreSQL `16.15` samples at `general`, and `0/40` decide at `strict` or on hand-written samples; see [LIMITS.md](.github/LIMITS.md) for per-profile gaps and footing status).

| Profile | Obligations | Ruled | Footed premises |
|---|---:|---:|---:|
| `pg-declared` | 40 | 27 | 107 / 107 |
| `pg-observed` | 72 | 39 | 40 / 40 |
| `mysql-declared` | 50 | 3 | 3 / 3 |
| `http-observed` | 16 | 9 | 9 / 10 |
| `python/django` | 11 | 11 | 355 / 355 |
| `python/flask` | 8 | 8 | 25 / 27 |
| `python/fastapi` | 11 | 1 | 7 / 7 |
| `python/stdlib-http` | 11 | 1 | 18 / 19 |
| `javascript/express` | 1 | 1 | 2 / 2 |
| `javascript/nextjs` | 1 | 1 | 1 / 1 |

Across all ten profiles: `443` claim lines (`0` naming a theorem), `922` ledger premises (`0` proved), `798` footing records (`643` reads, `155` runs; `599` at `grade: "genesis"`, `199` non-genesis), `15` `.oppack` directories, and `37` rule files. Print live counts at any commit:

```sh
python3.14 -I -B tools/coverage_counts.py --repo "$PWD"
```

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

## Extend it

- **Add a premise:** state what a public library release does, attach a footing, and submit it.
- **Add a pack or profile:** declare fact types, makers, rules, footed premises, and test cases as data.
- **Add a theorem:** prove in Lean what a requirement's outcome means or what a premise states, and wire it into the gate.

All paths are documented in [CONTRIBUTING.md](.github/CONTRIBUTING.md).

## Licence

Apache License 2.0. See [LICENSE](LICENSE).

Copyright 2026 Symbolia Assurance Pty Ltd.

The premises in this repository describe public releases of external projects. Each premise cites the release and public archive by file, line range, and digest. Those projects are not part of OpenPremise and are not distributed with it; each remains under its own licence.
