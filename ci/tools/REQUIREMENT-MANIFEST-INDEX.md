# Requirements placement index

The live claims are in the manifests the table below marks with claims; the other entries are cited documentary requirements. This page gives no count: the tree gate prints the claims of the tree it reads, at every push.

| Owner | Holds |
|---|---|
| [.](/requirements.md) | claims |
| [ci/closure](/ci/closure/requirements.md) | requirements |
| [ci/tools](/ci/tools/requirements.md) | requirements |
| [grammar](/grammar/requirements.md) | requirements |
| [grammar/h7](/grammar/h7/requirements.md) | claims |
| [grammar/proposers](/grammar/proposers/requirements.md) | requirements |
| [grammar/proposers/django](/grammar/proposers/django/requirements.md) | requirements |
| [grammar/proposers/fastapi](/grammar/proposers/fastapi/requirements.md) | requirements |
| [grammar/proposers/flask](/grammar/proposers/flask/requirements.md) | requirements |
| [kernel](/kernel/requirements.md) | claims |
| [kernel/src](/kernel/src/requirements.md) | requirements |
| [oracle/projections](/oracle/projections/requirements.md) | no entry yet |
| [premises](/premises/requirements.md) | requirements |
| [premises/nodes](/premises/nodes/requirements.md) | requirements |
| [tools](/tools/requirements.md) | requirements |

One owner name is short. `grammar/h7` is Python name resolution: tracking the origin of a value. The other short names are in
[READING-THE-TREE.md](/.github/READING-THE-TREE.md).

The manifest keeps schema/source_sha256/claims and adds the optional requirements array; a claim may carry `work` in place of a certificate or premises. IDs retain the existing lowercase grammar and exact owner prefix. Requirements have the same checked documentary fields but cannot declare a root; their children and basis metadata do not enter claim reachability, proof status or premise debt. Their citation sidecars must provide a nonempty source reference for each entry, in both report and strict modes.

The 26 uppercase-owner entries now live in grammar or premises/nodes. No source directory was renamed. Not established in this tree: a record of each move and id rename. Work that would establish it: the rename and placement tables committed in the tree with a row that reads them.

Not established in this tree: that the 53 statement projections are still exact copies of 53 of the kernel manifest's live statements (the projections were made from an earlier manifest and hold no claim added since), now including main's parse-split qualification, and their current owner/ID mapping. Work that would establish it: the projection map committed in the tree and a tool that a workflow or row runs over it. Historical sidecar pins remain historical; citation_check measures drift against HEAD.

Documentary refinement edges remain proposed, not proofs. Not established in this tree: the list of those edges. Work that would establish it: the edge list committed in the tree with a row that reads it. A manifest placed in `kernel/src/k1` or `kernel/src/eval` moves the git-tree pin of premises, and needs them re-keyed in the same change. Not established in this tree: the remaining gate results. Work that would establish it: the hosted runs of this change. Gate changes require a hosted run and review before they land.
