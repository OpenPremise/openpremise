# premises: what an answer assumes, and why

A premise is a statement about what one public release of a library or system does. An answer that holds names every
premise it rests on.

- [PREMISES.json](PREMISES.json) is the ledger. Each entry's `id` is the content key of its artefact and statement,
  so an entry is never edited in place: a changed statement is a new premise. Each entry names its `scope` (the
  library or system), its `statement` and, where it has them, its `limit_items` (what it does not establish, with
  the work that would).
- [footings/](footings/) holds the footing records: `footings/<id>.json` says how the premise was shown and at which
  releases, and the folder of the same name holds the reads it cites.
- [FLOOR.json](FLOOR.json) is the floor a footing must meet; [SHARED-LIMITS.json](SHARED-LIMITS.json) holds limit
  items several premises share.
- [nodes/](nodes/) holds the node records of library models; [blueprint/](blueprint/PREMISE-BLUEPRINT.md) describes
  how a new premise is laid out.

To add a premise, follow [CONTRIBUTING.md](/.github/CONTRIBUTING.md).
