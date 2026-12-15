# OpenPremise

[Apache 2.0](LICENSE) · [Core releases](https://github.com/OpenPremise/openpremise/releases) · [Hosted checks](https://openpremise.com)

OpenPremise checks a software requirement against supplied evidence. For example, given a PostgreSQL catalog and a list of administrators, it can check whether another role has superuser access. Each result shows what the checker could establish, what it assumed and where it ran out of evidence.

- **Run a check locally.** [Try the PostgreSQL example](#run-one-evaluation) with two supplied snapshots. The Rust kernel reads local files and makes no network requests.
- **Check a pull request.** [OpenPremise Assure](https://openpremise.com) runs hosted checks. Review [which files leave the runner](#hosted-checks) before you start.
- **Cover a new requirement.** [Add a module](#extend-it) with a working example and a counterexample.

## Read a result

| Outcome | What it means for this evidence |
|---|---|
| **Holds** | The rule is satisfied within the stated scope. Check any premises and named assumptions. |
| **Disproven** | The checker found evidence against the requirement. Inspect the witness. |
| **Not established** | The evidence or rule is insufficient. Follow the reason and the work still needed. |

A qualified answer such as `holds_on_assumed_code` stays out of plain totals. Read the `basis`, `unproved` and footing information in the result. A judgement can depend on a premise even when a related Lean model has a proof. [Read a verdict](.github/skills/read-a-verdict/SKILL.md) explains the fields.

## Hosted checks

The GitHub Action and MCP clients can send selected files and requirements to Assure. The client can run on your machine while the check runs on the service. Review [the data guide](https://symbolia.ai/legal/data.md), leave out credentials and save your answer. Storage and follow-up options depend on the plan and type of check.

- For pull requests, start with the [Action guide](https://github.com/Symbolia-Assurance/assure-action). Read the file selection for the profile before enabling source uploads.
- For the remote MCP server, call `list_profiles` at `https://mcp.openpremise.com/mcp` to see the available checks without sending your files.
- For a local MCP client, get the archive and checksum from the same [Action release](https://github.com/Symbolia-Assurance/assure-action/releases). The [v0.2.11 example](https://github.com/Symbolia-Assurance/assure-action/releases/tag/v0.2.11) provides both files. Run `shasum -a 256 -c assure-mcp.pyz.sha256` beside `assure-mcp.pyz` before using it.

## What a premise is

A requirement about your application may depend on what a particular database release does. A **premise** is a statement about that release. Recording it once lets every rule that needs it refer to the same evidence.

Read the [premise ledger](premises/PREMISES.json) alongside the [footings](premises/footings/). A **footing** records evidence for a particular release, such as a source reading or a test. The [floor](premises/FLOOR.json) sets the conditions for admitting single-author evidence (`grade: "genesis"`). [How premises work](premises/README.md) describes the remaining work for each grade.

### What an assumption is

A **repository assumption** fills a gap about the project being checked. It can concern an unspecified interpreter release (`assumed`) or code the reader did not inspect directly (`assumed_code`). It belongs to the result and stays outside the library ledger.

For code assumptions, `subject` points to the code the claim concerns. `surroundings` covers other code that could affect the outcome. Look for file locations, why they matter (`bearing`) and how to resolve the assumption (`closer`).

### Configurations and premise floors

The default `--premise-floor general` allows qualified answers that depend on named repository assumptions or admitted genesis footings. Use `--premise-floor strict` to keep a result open whenever a repository assumption or insufficient library evidence affects the decision. Read `reason` and `work` for the next steps.

## Find your way

| I want to… | Start here |
|---|---|
| Run an evaluation | [kernel/RUN-YOUR-OWN-CHECKER.md](kernel/RUN-YOUR-OWN-CHECKER.md) to build the binary and run it on a sample. |
| Understand a verdict | [read-a-verdict](.github/skills/read-a-verdict/SKILL.md) for outcome words ([ANSWER-WORDS.json](kernel/lists/ANSWER-WORDS.json)), reasons, and premises. |
| Inspect a premise | [premises/](premises/README.md) for each premise, its pinned release, and its footing record. |
| Change a rule | [kernel/profiles/](kernel/profiles/) for each profile's rules, fact types, vocabulary, and claims table. |
| Decompile tests | [decompile-tests](.github/skills/decompile-tests/SKILL.md) to convert eligible property tests into `.oppack` rules and witnesses. |
| Read a proof | [grammar/](grammar/README.md) for Lean models and theorems. [profiles/](profiles/README.md) holds profile proofs. |
| Reproduce the CI gates | [ci/](ci/README.md) for validation tools and specification rows. |
| Contribute | [CONTRIBUTING.md](.github/CONTRIBUTING.md) to add a premise, a pack, a profile, or a theorem. |

Top-level folders and short labels are mapped in [READING-THE-TREE.md](.github/READING-THE-TREE.md). [requirements.md](requirements.md) states what this repository is for. Each major folder carries its own `requirements.md` beneath it.

## Build

You need Rust 1.99.1, Lean 4.35.0, and Python 3.14 ([rust-toolchain.toml](rust-toolchain.toml), [lean-toolchain](lean-toolchain)).

```sh
cargo build --locked --offline --release -p assure-kernel
lake build
```

`cargo build` needs no network (zero external crate dependencies) and writes `target/release/assure-kernel`. `lake build` checks the configured Lean targets.

## Run one evaluation

This walkthrough runs `pg-declared` (declared PostgreSQL) on the sample bundles in [kernel/samples/pg-declared/](kernel/samples/pg-declared/). See [kernel/RUN-YOUR-OWN-CHECKER.md](kernel/RUN-YOUR-OWN-CHECKER.md) for Python and other profiles.

**1. Prepare the profile files.**

```sh
python3.14 -I -B tools/profile_folder.py lay --repo "$PWD" --profile pg-declared --served yes --out "$PWD/pinned"
```

`--repo` must be an absolute path. The command prints the SHA-256 of each laid file.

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
| `2` | Input or setup stop. | One line on stderr and no output file. |

Exit `70` or `101` signals an internal kernel fault. The parent folder for `--out` must exist.

**3. Read the verdict.**

The file `claims.json` contains one claim per obligation. On the `administrators-only` sample at the general floor, three hold (`SU-1`, `SU-2`, `SU-3`), none are disproven and 37 remain open. Follow the rule derivations, extracted facts and input digests in `answer.json`, `facts.json` and `names.json`.

Run the check again with `extra-superuser` in all three input paths and a fresh output directory. The additional superuser disproves `SU-1`. Two obligations still hold and 37 remain open.

For a stricter comparison, add `--premise-floor strict` to the check command for either sample. All 40 obligations remain open because the available evidence falls short of that floor. A successful exit means the checker returned an answer. Read each obligation before relying on it.

## Local coverage

Inspect the [built-in profiles](kernel/profiles/), [packs](packs/) and [known limits](.github/LIMITS.md) in your checkout. Run this command from the repository root for its profile, rule and premise counts.

```sh
python3.14 -I -B tools/coverage_counts.py --repo "$PWD"
```

Check the hosted catalogue separately with `list_profiles`. The service can offer a different set of profiles from this checkout.

## Extend it

First read the reason for any open result. If the rule already exists, supply the missing evidence. If the rule is missing, add an OpenPremise module.

1. Choose one requirement and a profile that provides the facts it needs. A new input format may also need a reader.
2. Follow the [pack guide](.github/skills/build-a-pack/SKILL.md) to add a folder under `packs/<stack>/<name>.oppack/`. The [HTTP header example](packs/http-observed/nosniff.oppack/) shows how to describe the facts and rules.
3. Give the rule a passing example and a counterexample. Show what stays open when evidence is missing. Use invented inputs without customer data.
4. Run the pack checks from the repository root.

```sh
python3.14 -I -B tools/oppack.py check --repo "$PWD"
```

See [Contributing](.github/CONTRIBUTING.md) to propose the module, attach evidence for a library premise or add a proof. Hosted availability needs separate review and release.

## Licence

Apache License 2.0. See [LICENSE](LICENSE).

Copyright 2026 Symbolia Assurance Pty Ltd.

The premises in this repository describe public releases of external projects. Each premise cites the release and public archive by file, line range, and digest. Those projects are not part of OpenPremise and are not distributed with it; each remains under its own licence.
