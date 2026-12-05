# Requirements: grammar/proposers

This folder holds shared data-driven proposer rules for the FastAPI, Django, and Flask declaration drafters ([fastapi/](fastapi/requirements.md), [django/](django/requirements.md), [flask/](flask/requirements.md)). The four documentary requirements below are tracked in [grammar/proposers/requirements.json](requirements.json); open debts live in [ci/tools/GAPS.md](/ci/tools/GAPS.md).

| Requirement ID | Plain-English Requirement | Primary Sites |
|---|---|---|
| `grammar/proposers/p-g1a-drafter-transcription` | Premise: `fastapi/`, `django/`, and `flask/` faithfully transcribe the pinned constants, enum literals, word tables, pointer dialects, and repair policies (`P-G1A-DRAFTER-TRANSCRIPTION`). | [PREMISES.json](/premises/PREMISES.json), [G1.lean](/grammar/G1.lean) |
| `grammar/proposers/repair-no-schema` | Across all three proposers, an absent schema performs no repair and returns an empty dropped list. | [G1.lean](/grammar/G1.lean) |
| `grammar/proposers/repair-unique-items` | Across all three proposers, `uniqueItems` validation errors are skipped by repair. | [G1.lean](/grammar/G1.lean) |
| `grammar/proposers/repair-bounded-loop` | Across all three proposers, repair runs at most 500 passes, acts on the first non-skipped error per pass, revalidates, and halts when a pass makes no change. | [G1.lean](/grammar/G1.lean) |

Entries under `requirements` in [requirements.json](requirements.json) are documentary requirements; only entries under `claims` participate in reachability and debt accounting.
