# A profile of your own, as data

This folder is a whole profile that is not built into the kernel. It asks one thing of a made-up service: **every
listener takes TLS.** Nothing in the kernel knows about listeners. The profile is five JSON files, and the facts
come from a collector that is thirty lines of Python.

It is a sample and no more. Its kinds files each name a Lean definition that nobody has written, it rests on no
premise, and nothing checks its collector. No vocabulary row and no profile folder of the tree lists its files.

| File | What it is |
|---|---|
| `KINDS.facts.json` | The one kind of fact the collector makes: `sv.listener`, with a `name` and a `tls`. |
| `KINDS.answers.json` | The kinds the rules write: one answer a listener, one answer for the obligation. |
| `WORDS.json` | The words an answer may carry and how each is read: holds, disproven or not established. |
| `RULES.json` | Two rows. `tls_each` reads each listener: `tls` true holds, false fails, unknown is not observed. `fold.tls` folds those into one word for `TLS-ALL`. |
| `CLAIMS-TABLE.json` | The profile's obligations: `TLS-ALL`, answered by `fold.tls`. It names no premise. |
| `collect.py` | The collector: a list of listeners in, the facts document out. |
| `run.sh` | The five steps in order. |

Run it from the tree's root, after building the kernel:

```sh
sh kernel/samples/own-profile/run.sh all-tls out-a
sh kernel/samples/own-profile/run.sh one-plain out-b
```

The first reads `TLS-ALL: holds`, the second `TLS-ALL: disproven`, each with the chain down to the listener's row.

What the kernel does here is two of its words, `eval` and `claims`. `eval` holds every fact and every rule to the
kinds files, applies the rules and writes the answer with its evidence. `claims` reads each obligation's word from
the answer and holds it to the footings of the premises the table names.

## What this sample does not have

It is the smallest thing that runs, and it is honest about that.

- **No premise.** The word rests only on the collector's facts and the rule. A real profile's facts come from a
  server or a library, and what that server or library does is a premise with a footing.
- **No proof that the collector is right.** The kernel holds the facts to their kinds. It cannot know the collector
  read the service truthfully. In a profile built into the kernel, the fact-makers are the kernel's own code.
- **No Lean.** Each kind names a Lean definition (`lean`), and none is written for these. The statement of what the
  rule means is owed.
