# oracle: comparison against reference outputs

The harness that runs a new checker and a pinned reference over the same inputs and compares what they write.
[public/](public/) holds the public comparison sets, [projections/](projections/) the projections each comparison
reads, and [PROVENANCE-FIELDS.json](PROVENANCE-FIELDS.json) the fields that are named but never compared.
`run_oracle.py` drives a run and `compare.py` holds the comparison; the old outputs are the pinned reference the new
results are compared with.
