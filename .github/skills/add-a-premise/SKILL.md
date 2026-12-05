---
name: add-a-premise
description: Prepare an add-only premise contribution under `contributed/<ID>/` for a public library release (PyPI, npm, crates.io, or CPython standard library) and validate it with `ci/tools/contributed_admit.py`. Use when a requirement depends on what a pinned library release does and no premise in `premises/PREMISES.json` states it yet.
---

# Add a premise by reading a release

A **premise** states what a pinned external library release does. It never describes your private application: no path, symbol, or byte from your repository is needed.

Before starting, note how contributed premises stand today:

- Under root requirement P7, a contributor's footing takes effect only after this repository's own gate rebuilds it.
- Validate add-only premise data locally with the [admission requirements](/ci/tools/contributed_admit.requirements.md). The public workflows do not merge or rebuild contributed premises.
- The `remake` subcommand (`ci/tools/contributed_admit.py remake`) that rebuilds a contribution into the ledger is not built yet.

The entry tool ([ci/tools/contributed_admit.py](/ci/tools/contributed_admit.py)) admits only add-only folders under `contributed/<ID>/` and refuses any edit outside `contributed/` (including edits to `premises/PREMISES.json` or `premises/footings/`). See [ci/tools/contributed_admit.requirements.md](/ci/tools/contributed_admit.requirements.md) (sections 1 to 3) and [CONTRIBUTING.md](/.github/CONTRIBUTING.md) for the complete specification.

## Steps

1. **Pin the release.** Locate the public source archive and its published SHA-256 for an admitted scope (`library/<pypi|npm|crates>/<package>`, or `library/cpython/cpython` for Python's standard library). Download the archive into an empty directory and confirm its SHA-256 locally.

2. **Read in memory without running code.** Inspect the archive using Python's `tarfile` or `zipfile` in memory — do not extract, install, import, or execute anything from it. Identify the code and documentation lines that establish the behaviour and compute the SHA-256 of each cited archive member.

3. **Write the statement and compute `<ID>`.** Write clauses `C1.` through `Cn.` (`1` to `64` clauses) on a single line of printable ASCII, naming the release, API surface, inputs, output, error behaviour, and explicit exclusions. Compute `<ID>` (64 lowercase hex digits) as the SHA-256 of the UTF-8 bytes of `{"pin": <archive sha256>, "statement": <statement>}` with sorted keys and `,` / `:` separators (no spaces).

4. **Write `READ.txt` (and optional `SECOND.txt`).** Use printable ASCII and `\n` line endings (ending in one `\n`). List the stored path, member SHA-256, and line range for each clause:

   ```
   FIRST READ. <package> <release>. Source archive <file>, sha256 <hex>.
   CLAUSE 1
     members and lines:
       <member> | <member sha256> | <first>-<last>
   ```

   You may optionally add `SECOND.txt` in the same format if an independent second reader reviewed the archive, though it carries no extra weight at entry.

5. **Create `contributed/<ID>/`.** Place only regular files (git mode `100644`) inside `contributed/<ID>/` and modify nothing outside `contributed/`. Format every JSON file canonically (`json.dumps(obj, sort_keys=True, indent=1, ensure_ascii=True) + "\n"`, no duplicate keys):

   - `ROW.json` (required): exact keys `id` (`<ID>`), `artefact` (`{"kind": "external", "path": null, "sha": <archive sha256>}`), `statement`, `scope` (`library/<pypi|npm|crates>/<package>` or `library/cpython/cpython`), `source` (one line of printable ASCII), `status` (`"premised"`), and `proof` (`null`). Omit `alias` and `limit_items`.
   - `CITES.json` (required): `schema` (`"openpremise.contributed-cites/v1"`), `premise` (`<ID>`), `scope`, `archive` (`{"name": ..., "sha256": ...}`), and `cites` (non-empty list covering `C1` through `C<clauses>` and nothing beyond, sorted by clause number, member, lines (`null` before `[first, last]`), and SHA-256).
   - `RECORD.json` (required): `schema` (`"openpremise.contributed-read/v1"`), `premise` (`<ID>`), `release`, `clauses` (`1` to `64`), `read` (`{"path": "READ.txt", "sha256": ...}`), `second` (`null` or `{"path": "SECOND.txt", "sha256": ...}`), and `not_established` (non-empty list of `{what, work}`, each one non-empty line of printable ASCII).
   - `READ.txt` (required) and `SECOND.txt` (optional; must agree with `RECORD.json`'s `second`).

6. **Validate locally.** Commit `contributed/<ID>/` on your branch and run `admit` from the repository root, writing the report outside the checkout:

   ```sh
   BASE_SHA="$(git merge-base HEAD refs/remotes/origin/main)"
   HEAD_SHA="$(git rev-parse HEAD)"
   report_dir="$(mktemp -d)"
   python3.14 -I -S -B ci/tools/contributed_admit.py admit \
       --repo "$PWD" --base "$BASE_SHA" --head "$HEAD_SHA" \
       --out "$report_dir/admit-report.json"
   ```

   Pass full 40-character hex commit IDs or full `refs/...` ref names (short IDs, bare branch names, and `HEAD` exit `2` as setup errors). `--out` must lie outside `--repo` in an existing writable directory and must not already exist, and the local git store must hold one copy of each requested object. The tool runs on both Linux (enforcing `RLIMIT_AS` on git children) and macOS (recording macOS's `RLIMIT_AS` refusal). All thirteen refusal codes are documented in [ci/tools/contributed_admit.requirements.md](/ci/tools/contributed_admit.requirements.md), section 2.

7. **Open a pull request** containing only `contributed/<ID>/` (at most `8` contributions per PR).

## Done looks like

`contributed_admit.py admit` exits `0`, prints `ADMIT 1 <id>` on stdout, and writes `admit-report.json` with `"admit": true` and `"refused": []`. The pull request touches only `contributed/<ID>/`.

## What this does not do

This step does not write to `premises/PREMISES.json`, does not make any requirement hold, and does not judge whether the statement is true, whether the citations match `READ.txt`, or whether the archive exists. A premise supports a `holds` only after this repository's own gate rebuilds its footing, adds it to the ledger, and a profile's claims table references it under a ruled obligation.
