# Executive Proof Brief for Linux x86-64

Use a trusted distribution of the three Python programs in this folder and place the separately delivered runtime kits beside them. Use CPython 3.14 with standard Zstandard support, a writable private executable temporary directory and a read-only input snapshot. Check the separately supplied manifest digest and the manifest before running anything.

```sh
umask 077
python3.14 -IBS openpremise_brief.py "$SNAPSHOT" --out "$OUT" --name review --unified
python3.14 -IBS verify_opbundle.py "$OUT/review.opbundle.json" --source "$SNAPSHOT"
```

For a detached check take the trusted verifier alone, the bundle and its sidecar. Supply a trusted external bundle digest with `--expected-sha256` to authenticate a specific snapshot. An adjacent checksum alone cannot authenticate an author. Without `--source` the verifier recomputes the included observations but cannot establish inventory completeness. The optional `--revision` is a caller label. Keep the HTML and JSON private. The bundle includes the selected files, an inventory, all replay programs, the Linux kernel and versioned profiles.

The default command and `brief.opkit` retain the original 37 profiles and v1 encoding. The `--unified` command uses `unified.opkit` and the v2 encoding. The catalog has 25 enterprise profiles, twelve distinct `lh/*-v2` profiles and eleven PQC profiles. Neither mode changes the installed CLI or native readers. The trusted verifier pins both kit hashes. It reconstructs all statements and checks canonical bytes.

* Selection uses a file's basename and its first 32,769 bytes. Each enterprise check uses a single file. A context fallback is labelled with its actual reader route. Where the research extension supplies the predicates, its extraction is a separate assumption. An original maker reference in a served result cannot certify research extraction.
* Each matched PQC kind produces a separate row under its profile. A file with two Node roles can produce two checks. Only the selected role is submitted. Sibling files and deployment settings stay outside scope. The database trigger names are evaluated individually. Exceeding a PQC input limit records an exclusion and earns no verdict. Framed input limits include the framing bytes. The included source and complete bundle limits remain 96 and 256 MiB.
* Every PQC observation starts with the shipped native command. Only native evidence can yield a conditional hold. Extended facts are evaluated separately by the same kernel. Unproved assumptions retain their text. IDs for unproved and research assumptions are local hashes of grade and text, distinct from premise ledger IDs. The Lean references address composition on extracted facts. Conformity with NIST FIPS 203, 204 or 205 is outside these eleven profiles.

The tools perform no network requests and execute no target programs. Run them unprivileged under network isolation. A parser, integrity or kernel failure terminates the operation. See the external handover for the exact dependencies, build recipe, timings, controls and outstanding release decisions.

## Replay mechanics

The verifier hashes the bundle while reading bounded chunks. It validates the entire kit digest before opening its archive. A fresh isolated Python process imports only statically named readers from that private directory. The unified kit includes a pinned syntax provider, standard-library YAML and Python scope checks, and a whole-file citation rule for the 25 original policies. A legacy bundle retains its pinned source locator.

Every native PQC observation uses the original executable with a fresh stdin stream. Unified facts-file checks share one Rust process. The batch entry point in `batch.rs` links the same kernel modules and calls `check::run` for each request with independent inputs, profile pins and output directories. Each reader uses one private Unix stream and verifies every response. Up to four kernel threads run in this one process. Keep the temporary directory path short enough for a Unix socket. The kit hash covers both executables. The kernel hash in a bundle names the original executable. The external audit repeats the whole population using that executable alone.
