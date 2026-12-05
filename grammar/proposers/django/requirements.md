# Requirements: grammar/proposers/django

This folder holds the declarative tables (`ENUMS.json`, `WORDS.json`, `RECORD.json`, `POINTERS.json`, `REPAIR.json`) for the Django declaration proposer. The seven documentary requirements below are tracked in [requirements.json](requirements.json); open debts live in [ci/tools/GAPS.md](/ci/tools/GAPS.md).

| Requirement ID | Plain-English Requirement | Primary Files |
|---|---|---|
| `grammar/proposers/django/g1a-django-data` | Holds the pinned Django drafter data tables transcribed under `P-G1A-DRAFTER-TRANSCRIPTION`. | [requirements.json](requirements.json) |
| `grammar/proposers/django/enum-tables` | Uses the exact typed enumerations declared in `ENUMS.json`. | [ENUMS.json](ENUMS.json) |
| `grammar/proposers/django/word-tables` | Uses the exact word tables and refusal/withholding wording in `WORDS.json`, preserving order and spelling. | [WORDS.json](WORDS.json) |
| `grammar/proposers/django/record-contract` | Uses `RECORD.json` for schema markers, fallback required fields, flags, record fields, source seeds, and confirmation fields. | [RECORD.json](RECORD.json) |
| `grammar/proposers/django/pointer-dialect` | Builds pointers from raw names without escaping; decoding splits then replaces `~1` followed by `~0`. | [POINTERS.json](POINTERS.json) |
| `grammar/proposers/django/repair-policy` | Follows the validator keyword/type dialect, skip policy, drop order, and source/confirm rewrite rules in `REPAIR.json`. | [REPAIR.json](REPAIR.json) |
| `grammar/proposers/django/required-drop` | Drops the whole list item on a `required` error targeting a numeric final token; source filtering resolves containers without backfilling missing sources. | [REPAIR.json](REPAIR.json) |

Entries under `requirements` in [requirements.json](requirements.json) are documentary requirements; only entries under `claims` participate in reachability and debt accounting.
