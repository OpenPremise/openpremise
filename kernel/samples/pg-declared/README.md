# Samples: declared PostgreSQL

Four inputs for the `pg-declared` profile: two a collector wrote, and two written by hand.

How to run one is in the [README](/README.md) at the root, under "Run one evaluation".

## Collected: `collected/`

| Folder | The server | `SU-1` reads |
|---|---|---|
| `collected/administrators-only/` | PostgreSQL 16.15. `postgres` is the one superuser and is a declared administrator. | holds |
| `collected/extra-superuser/` | The same cluster after `app` was made a superuser. No declaration says it should be. | disproven |

Each folder holds two things:

| Path | What it is |
|---|---|
| `bundle/` | Twelve files, byte for byte as the published collector wrote them. Nobody edits a file of a sample. |
| `declaration.json` | What is meant to be true: the server's major release, its administrators and its applications, under an `id`, a label that the declaration's form asks of every declaration. Written by hand; a collector writes no declaration. |

The check reads three of them: `bundle/raw/catalog_snapshot.json` as the snapshot, `bundle/COLLECTION-SIDECAR.json`
as the side file, and `declaration.json`.

What the files say of the collection, each from the files themselves:

- **The collector.** The side file's `collector` names the program and its sha256. `SU-1` can hold only for a bundle
  whose side file states the collector that one of its premises is footed for. That statement is the collector's
  own, written by its own run.
- **The cluster.** A cluster a job made for the purpose, under the server's default install prefix, on port 5416 with
  its socket folder under the same prefix. Its roles are `postgres`, `app`, the collection role `assure_collector`,
  and the server's predefined roles: seventeen rows. The side file shows the collector's session reaching the server
  over a local socket: `session.client_address_class` reads `unix_socket`.
- **When.** `bundle/TIMING.json` holds the times: 15 November 2026, 07:52 UTC.
- **It is incomplete, as a customer's own collection is.** Three catalog views are open only to a superuser:
  `pg_file_settings`, `pg_hba_file_rules` and `pg_ident_file_mappings`. The collection role holds
  `pg_read_all_settings` and `pg_read_all_stats`, which do not open them, so each is a gap with the status
  `unreadable`. The side file reads `"complete": false` and `"gap_count": 3`. `SU-1` reads the roles, which were
  read whole.
- **One entry more was not asked for.** `jsonb_columns` reads `not_observed`: the declaration names nothing for it.

These two bundles are the published collector's output at its present release. They carry fields and names that
leave the collector at its next release, and the samples are made again by that release.

## Written by hand

| Folder | The server | `SU-1` reads |
|---|---|---|
| `administrators-only/` | PostgreSQL 16.15. `postgres` is a superuser and is a declared administrator. `app` is not a superuser. | not established |
| `extra-superuser/` | The same server, but `app` holds the superuser attribute and is not a declared administrator. | not established |

Each is three small JSON files: `declaration.json`, `snapshot.json` and `sidecar.json`. No collector made them, and
their side files state none. So the claim reads not established on both, with the reason `premise_unfooted`: one
of the premises `SU-1` rests on is footed for a named collector, and these inputs name none. They are kept to show
that: the same two roles as the collected pair, and no word, because nothing says what collected them.

Of the 40 obligations, 27 have a rule and 13 have none. At the general floor SU-2 and SU-3 hold on both collected bundles. With SU-1, that gives 3 holds and 37 open for the collected administrators-only case, and 2 holds, 1 disproven and 37 open for the collected extra-superuser case. All 40 stay open on each handwritten fixture. At the strict floor all 40 stay open on each of the four fixtures.
