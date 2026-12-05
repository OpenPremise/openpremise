# Looked-At Record Acceptance Suite

Acceptance rows for `tools/looked_record.py` (`assure-core.looked/v1` construction, true-or-silent invariants against symlinks, unreadable entries, `__pycache__`, and snapshot caps, plus end-to-end kernel rows beside the three interpreter-absent movers under `general` and `strict` floors).

```sh
python3.14 -I -B tools/looked_record_rows/run_rows.py
```

With the built Linux kernel, pass `--kernel BIN --repo CORE` to include the four integration rows. The Flask controls compare the same source as a package and as a single-file app root. Only the package directory supplies a complete scan of its interpreter-file locations. A symbolic link at one of those locations leaves that location unread.
