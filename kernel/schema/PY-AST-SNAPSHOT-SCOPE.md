# Application-root snapshot receipt

The Python snapshot producer can attach an optional `app_root_scope` object to a v2 snapshot when the ordinary encoding exceeds the kernel's 24 MiB input bound. Pass the same declaration file to the snapshot producer with `--scope-declaration` and to the checker with `--declaration`. The producer also recognizes an in-tree `declaration.json`. When both are present their bytes must agree.

| Member | Meaning |
|---|---|
| `schema` | `assure.py-ast-snapshot.app-root-scope/v1` |
| `declaration_sha256` | SHA-256 of the original declaration bytes |
| `app_roots` | Ordered application roots from that declaration |
| `snapshot_bytes_limit` | 25,165,824 serialized bytes |
| `whole_snapshot_bytes` | Exact length of the ordinary snapshot, including its terminating newline |
| `media_file_bytes_limit` | 65,536 raw bytes per eligible file |
| `unread_media_bytes` | Object mapping each budgeted file's retained path to its observed size in raw bytes |

Each receipt path has an `over_size_cap` outcome in the ordinary file inventory. The producer holds the file's payload unread and records its observed size. The receipt carries no content hash for that file. Files eligible for this budget have a PNG, JPEG, GIF, WOFF or WOFF2 extension. Explicit application roots, declared paths and matching Python string literals retain their payloads. With a repository-wide root both profiles admit files under a directory component named `tests`, `examples` or `docs`. Django additionally admits `static`, `staticfiles` and `vendor` components. A separately named application root protects the files below it even when another root is `.`. Every Python source keeps its ordinary entry and any parser refusal.

The producer retains the ordinary encoding when the inventory or declarations disagree, another file already reached its raw size cap, an aggregate raw input budget governs the walk, or the budgeted encoding would still exceed the transport bound. The facts reader checks the receipt against the original declaration, the complete set of size-capped rows and the reconstructed wire length before it releases facts. The AST node schema and existing unscoped snapshot format retain their original pins.

## Lossless Django AST position encoding

For an oversized snapshot bound to a typed Django declaration, the producer can append `"ast_position_encoding":"four-positions-v1"`. Within each file's `tree` only, an AST node with all four canonical trailing position fields can carry one `@pos` array. The elements in order are `lineno`, `col_offset`, `end_lineno` and `end_col_offset`. Each value is null or a nonnegative signed 64-bit integer. Nodes without the four trailing fields retain their ordinary form.

The receiver expands the array back to those four fields in order and removes the top-level encoding marker before fact extraction. Paths, file bytes, AST fields, refusal records and source locations survive the round trip. The restored serialization, including its terminating newline, has a 67,108,864-byte bound. The on-wire serialization retains its 25,165,824-byte bound and admits up to 256 nested JSON objects or arrays, counting the root and the packed array.

An ordinary or media-scoped snapshot that already fits keeps its original bytes. When a media receipt and the position encoding share a document, its scoped serialization after position expansion is the one used for receipt validation. Its receipt still describes the length of the original full snapshot with ordinary positions and all media payloads.
