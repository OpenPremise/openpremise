# The check word's case folders

This page is for the four folders `check-http-observed`, `check-pg-observed`, `check-mysql-declared` and
`check-python-django`. It says how one case is run by hand and how its lines are read, so that a second hand can hold the folders without the job's
own runner. The runner the jobs use is a holder of the lines below and decides nothing of its own. It is not in
the tree.
A part near its end is for a fifth folder, `check-says-pinned`.

## What a folder holds

`check-WORD` is the cases of the check word's line for the profile WORD (`http-observed`, `pg-observed`,
`mysql-declared`), and `check-python-django` for the profile `python/django`. The folder holds `EXPECTED.txt` and one sub-folder per case, named by the case. A case folder
holds the bundle's files under fixed names, and may also hold `FLAGS.txt` and `PINNED.txt`. Nothing else in a case
folder is read.

## The pinned folder

Every case runs against the profile's pinned folder, laid from the tree at the head under test:

    python3.14 -I -B tools/profile_folder.py lay --repo . --profile WORD --served yes --out PIN

`PIN` is a fresh folder outside the tree. It is the flat folder the check word reads with `--pinned`: the
manifest `MANIFEST.json`, the tree's kind files, the group's kinds and rules (joined where the profile has two
groups), the cut table of built makers, the claims table, the words file, the roster where the profile has one,
and the printed footings. Lay it again whenever a profile file, a group file or a footing moves.

## How one case is run

    target/release/assure-kernel check --profile WORD --pinned PIN --out OUT/claims.json FLAGS...

`OUT` is an empty folder for the case. On an answer, the word writes `claims.json` and, beside it, `answer.json`,
`facts.json` and `names.json`. On a stop it writes nothing and prints one line on standard error.

`FLAGS...` are made, in this order:

1. Each file of the case folder whose name is in the folder's table below, as that flag with the file's path, in
   the order of the file names (bytes, ascending).
2. Then the pairs of `FLAGS.txt`, where the case has one.

The files and their flags:

| folder | file | flag |
|---|---|---|
| check-http-observed | `HTTP-FACTS.json` | `--facts-file` |
| check-http-observed | `COLLECTION-SIDECAR.json` | `--sidecar` |
| check-http-observed | `INTAKE.json` | `--intake` |
| check-pg-observed | `catalog_snapshot.json` | `--snapshot` |
| check-pg-observed | `COLLECTION-SIDECAR.json` | `--sidecar` |
| check-pg-observed | `TIMING.json` | `--timing` |
| check-pg-observed | `command_line.json` | `--command-line` |
| check-pg-observed | `declaration.json` | `--declaration` |
| check-pg-observed | `clients.json` | `--clients-file` |
| check-pg-observed | `pg_hba.conf` | `--access-file` |
| check-pg-observed | `postgresql.conf` | `--postgresql-conf` |
| check-pg-observed | `postgresql.auto.conf` | `--postgresql-auto-conf` |
| check-mysql-declared | `submission.json` | `--submission` |
| check-python-django | `declaration.json` | `--declaration` |
| check-python-django | `snapshot.json` | `--snapshot` |

A file the table does not name is not handed, and a flag whose file a case lacks is not given.

## FLAGS.txt

`FLAGS.txt` is lines taken two at a time: a flag, then its value, each pair added after the files' flags in the
file's order. A value is passed as written, except for three forms:

- `@path:NAME`: the path of the case's own file NAME.
- `@big:N`: the path of a file of N spaces, made in the case's work folder outside the tree (a file over a bound).
- `@sha256:NAME`: the sha256, 64 lower-case hex digits, of the case's own file NAME.

So a flag may be given twice, a flag of another line may be given, or a file over its bound may be handed; the case
says which.

## PINNED.txt

`PINNED.txt` holds the two words `roster null` and nothing else. The case then runs against a copy of `PIN` in
its work folder, in which the roster's file is removed and the manifest's `roster` is null, written as one JSON line.
No other content is taken.

Or it holds the four words `rank RULE FROM TO`, and nothing else. The case then runs against a copy of `PIN` in its
work folder, in which the one row of the rule RULE in `RULES.json` whose `rank` is FROM is given the rank TO, a rank
no row of that rule holds; its place in the rule's list, its tests, its outcome and its word are kept. `RULES.json` is
written again in the folder's own form (one space a level, one line feed last) and the manifest's `rules` sha256 is
that file's new sum, the manifest written again in the same form. No other content is taken.

## EXPECTED.txt

Each line is `CASE KIND ...`, and a case's lines are held in the order they stand. The cases run in the order of
their first line. A line holds where the text made from the run below is that line exactly:

- `CASE counts K=V ...`: the claims document's `counts`, its members in name order.
- `CASE claim ID WORD`: the `word` of each claim whose `claim_id`, before its first `:`, is ID, joined by commas
  in the document's order (`absent` where there is none).
- `CASE reason ID WORD`: the same, of each such claim's `reason`.
- `CASE answer ID WORD`: the same, of each such claim's `answer_word`, written `null` where the claim has none.
- `CASE keys K,...`: the claims document's top-level members, in name order.
- `CASE beside F,...`: the files in `OUT` after the run, in name order.
- `CASE names intake=V`: `names.json`'s `inputs.intake`. It is written `sha256:INTAKE.json` where it is the sum of
  the case's `INTAKE.json`, and `null` where it is null.
- `CASE stop RC LINE`: the exit code and the first line of standard error. Where that line is a usage stop
  (`check: usage: ...`) it is held only up to the usage text the word adds in brackets (`(assure-kernel ...)`).
  Any file left in `OUT` after a stop fails the line.

Every line but `stop` needs an answer: a run that stops fails each of them. The folder holds where every line holds.
A case's lines are written before the case is first run, and a line is never changed to meet a run.

## What a pass shows

A case shows what the check word, built at the head and run against the profile's pinned folder laid at that head,
writes for those bytes. It shows nothing of a served product's run, of a collector, or of any other head.

## The Cache-Control line of check-http-observed

The cache-sts rule set (kernel/profiles/http-observed/cache-sts/RULES.json) answers two requirements in its rows,
HTTP-STS-PRESENT and HTTP-CACHE-NO-STORE. The claims table's line for HTTP-CACHE-NO-STORE reads the answer of
`fold.http-cache-no-store`. The rule `cache_no_store` never writes holds: an endpoint with any entry whose
`no_store` is true reads `representation`, since the collector's true does not show the response is marked
no-store; the line's unproved item says why, and what work lets it hold.

The case `no-store-held` keeps this. Its bundle is the `holds` case's with one Cache-Control field whose entry is
observed with `no_store` true, a bundle on which those rows once wrote `holds`. Its HTTP-CACHE-NO-STORE claim reads
not established, reason `answer_word`, answer word `representation`.

## The two nosniff shapes of check-http-observed

The collector keeps one nosniff entry per X-Content-Type-Options line: status `observed` where the line's value is
the word itself, else status `representation` with no value. The value of a representation line is not kept, so a
line holding the word twice in a list and a line holding another value give the same facts. The nosniff rule reads
an endpoint with any representation entry `representation` (not established), before its holds row; an endpoint
with no such line keeps `deviates`, and one whose every entry is observed keeps `holds`.

The case `nosniff-doubled` is one line whose entry is representation (the served reader read it deviates). The case
`nosniff-other-then-nosniff` is two lines, representation then observed (the served reader read it holds). Each
HTTP-NOSNIFF-PRESENT claim reads not established, reason `answer_word`, answer word `representation`.

`nosniff-continued-then-nosniff` and `nosniff-control-then-nosniff` are the `holds` case's bundle with one more
X-Content-Type-Options field before its nosniff line, a line the collector could not read: in the first a folded
line (the field's line continued on the next, which begins with a space), its withheld row `HEADER-CONTINUATION`;
in the second a control byte in the line, its withheld row `CONTROL-CHARACTER`. The unread line has no
`facts.nosniff` item, and the nosniff line keeps the `holds` case's item. HTTP-NOSNIFF-PRESENT reads `holds` on
each, a claim held, by the nosniff rule's holds row, which stands before its row on a withheld line of the name: the
line is of a parsed nosniff line's presence alone, and its third unproved item says beside the holds that it does
not show which line a browser acts on where there is more than one, or one the collector could not read.

## The Cache-Control cases of check-http-observed

The collector writes one `facts.cache_control` entry for each Cache-Control field line it reads, in its loop over
the head's logical lines: a parsed line is an entry `observed` with `no_store` true where its value, cut at every
comma, has a part that is no-store alone or followed by an equals sign (the part's text before its first equals
sign, or the whole part where it has none, spaces and tabs trimmed and letter case aside, is exactly no-store),
and false otherwise; an allowlisted line it does not parse is an entry `not_observed` with no value. A false is sound (no real no-store is missed by the cut); a true is not, since the
cut reads no quote and lets an argument follow the word. So on the line HTTP-CACHE-NO-STORE an endpoint whose
observed entries are all false reads `deviates`, any true entry reads `representation` (not established), and an
entry not observed, or a line withheld unread, reads `not_observed`.

Each case is the `holds` case's bundle with the Cache-Control facts below; its nosniff line still holds.

| case | Cache-Control facts | answer word | claim |
|---|---|---|---|
| `no-store-false` | one field, its entry observed, `no_store` false | `deviates` | disproven |
| `no-store-true` | one field, its entry observed, `no_store` true | `representation` | not established, `answer_word` |
| `no-store-no-line` | no field, `cache_control` an empty list, the head complete | `deviates` | disproven |
| `no-store-two-lines` | two fields, entries false then true | `representation` | not established, `answer_word` |
| `no-store-withheld` | one field, its entry not observed, a withheld row of the name not read | `not_observed` | not established, `answer_word` |

`no-store-no-line` reads an empty list as no line of the name in a complete head (the premise on a field line's
absence), not as the entry word `absent`, which the maker writes only on an entry not observed.

`sts-none-https` is the `holds` case's bundle with the endpoint's `scheme` https and `facts.hsts` an empty list, no
field of the name and nothing withheld: HTTP-STS-PRESENT reads `deviates` by the rule `sts_present`, a claim
disproven.

`sts-unread-then-valid` and `sts-valid-then-unread` are the `sts-two-valid` case's bundle with one of its two
Strict-Transport-Security lines one the collector could not read, a control byte in it: that line's entry is
`not_observed` with no value, and its withheld row reads `CONTROL-CHARACTER`. In the first case the unread line
stands first and the valid line after it; in the second the valid line stands first. HTTP-STS-PRESENT reads
`holds` on each, a claim held: the line is of a parsed line's presence alone, and its second unproved item says
beside the holds that it does not show which line a browser acts on where there is more than one, or one the
collector could not read.

## The planted cases of check-pg-observed

Nineteen cases of `check-pg-observed` are observed PostgreSQL bundles covering an access-list item the collector cut at
its equals sign or replaced by fixed text, and the whole-item controls beside them: `i2454-*`, `i7348-*`, `P1*`, `V1*`,
`V2*`, `S1*` and `S2*`.

Each holds those of the bundle's files that the table above names, copied byte for byte but for the names, which are
made plain: the application's role is written `app_login` and its database `app_db`, the same in every file that
holds them, so that the declaration and the snapshot still agree. The declaration's trusted addresses name the
documentation range `192.0.2.0/24`. The bundles hold no `clients.json`, so it is not handed. Files the core does not
read (`pg_ident.conf`, `pg_settings.json`, the redaction manifest, the digests and the served product's own expected
readings) are not copied.

Three cases are synthetic, one per release: `cve-2021-23214-fixed-18` (release 180006), `cve-2021-23214-fixed-17`
(170011) and `cve-2021-23214-affected-14` (140000, below the first fixed release of its major, 140001). Each holds a
side file alone, whose one member is `server.server_version_num`: the one key CVE-2021-23214's line reads, and every
file of the bundle is optional on this line. They name no role, database, address or path.

Seven cases more are synthetic in the same form, a side file alone, each named by its release: `cve-letters-140008`,
`cve-letters-150003` and `cve-letters-140001`, the first release counted fixed of a major where two letters of the
pinned record disagree about that release (CVE-2023-2454 at majors 14 and 15) or a letter of the pinned record and
the vendor's release notes disagree about it (CVE-2021-23214 at major 14), each read not
established, answer word `missing_baseline`; `cve-letters-140007`, `cve-letters-150002` and `cve-letters-140000`,
the release beneath each, read not established, answer word `missing_method`; and `cve-letters-160010`, a release of
major 16, where every letter allows a holds, answer word `holds` on both lines. Each of the two rows' statements
carries a footing record of one hand's read at genesis grade, so the claim at `cve-letters-160010` holds on
both lines.

The lines pin, for each case, the claim word, the reason and the answer word of each built line the bundle touches:
CVE-2024-7348, CVE-2023-2454, CVE-2025-8713 and CVE-2018-1058 on the PR bundles, CVE-2021-23214 on the synthetic
three. Every rule of those lines reads the release number alone, so a cut, fixed-text or whole item reads the same.
A release below the first fixed release reads not established, reason `answer_word`, answer word `missing_method`;
`not_observed` arises only where the release number is not read, never through an item. A release at or above the
first fixed release reads holds whatever the grant. The whole-item controls that the served product reads as fails
read not established here, not disproven: no row of these lines writes a word that reads disproven.

## The framing cases of check-http-observed

The collector writes one `facts.content_length` entry for each Content-Length field line and one
`facts.transfer_encoding` entry for each Transfer-Encoding field line it meets: `observed` where it parsed the line,
`representation` where it parsed it but could not hold its value (a length past its bound, a coding it does not
know), `not_observed` where it did not parse the line (folded, a control character, over a bound); it writes
`content_length_and_transfer_encoding` true or false only in a complete head, from the names of the head's fields,
and null otherwise. It cuts an interim (1xx) head as not complete, and still parses its field lines.

Each case is the `holds` case's bundle with the framing facts below; where its head is complete its nosniff line
still holds. Each case stands beside a near case, named with `-near`, one header line or one fact away, that reads
another word on the line the case is for. The words are those of HTTP-FRAMING-CL-TE, HTTP-FRAMING-TE-STATUS and
HTTP-FRAMING-CL-STATUS, in that order.

| case | framing facts | words |
|---|---|---|
| `framing-cl-te-200` | status 200, one Content-Length and one Transfer-Encoding line, both observed | fails, holds, holds |
| `framing-cl-te-200-near` | the Transfer-Encoding line gone | holds, holds, holds |
| `framing-cl-200` | status 200, one Content-Length line observed | holds, holds, holds |
| `framing-cl-200-near` | status 204 | holds, holds, fails |
| `framing-te-204` | status 204, one Transfer-Encoding line observed | holds, fails, holds |
| `framing-te-204-near` | status 200 | holds, holds, holds |
| `framing-cl-101` | status 101, the head not complete, one Content-Length line observed | not_observed, not_observed, fails |
| `framing-cl-101-near` | status 200, the head still not complete | not_observed, not_observed, not_observed |
| `framing-cl-representation` | status 200, the Content-Length entry `representation` | representation (all three) |
| `framing-cl-representation-near` | the entry observed | holds, holds, holds |
| `framing-cl-withheld` | status 200, the Content-Length line folded: its entry not observed, its two lines withheld unread | not_observed (all three) |
| `framing-cl-withheld-near` | the line not folded, its entry observed, nothing withheld | holds, holds, holds |
| `framing-cl-te-presence` | as `framing-cl-withheld`, with a Transfer-Encoding line observed and the presence word true | fails, not_observed, not_observed |
| `framing-cl-te-presence-near` | the field identity not complete (so the head's coverage is not) | not_observed (all three) |
| `framing-status-700` | status 700, one Content-Length line observed, the head complete and every other word clean | not_observed (all three) |
| `framing-status-700-near` | status 599 | holds, holds, holds |
| `framing-status-600` | as `framing-status-700`, status 600, the first past the range | not_observed (all three) |
| `framing-status-99` | as `framing-status-700`, status 99, the last below the range | not_observed (all three) |

A fails on a 1xx head stands on the line the collector parsed in it and the status it read, not on the head being
complete: a Content-Length line sent in an interim response is a sender's fault whatever follows it. The served
reader reads such a head not observed on every line.

The collector writes an integer status only from 100 to 599. A record whose status is an integer outside that
range is not that collector's record, so every maker reads its status `unread` and no line holds on it, the
nosniff line and the Strict-Transport-Security presence line among them: `status_code` of the endpoint kinds and
the status words of ho.framing and ho.sts_syntax read the range by one function. The `framing-status-700` case
reads not observed on the three framing lines and `cookie-status-700` on HTTP-NO-SET-COOKIE, each beside a near
case at 599 that reads as status 200 does; the cases at 600 and 99 read as those at 700. Each of these cases, and
`sts-700` with its cases at 600 and 99, counts no holds, and its HTTP-NOSNIFF-PRESENT claim reads not established
(on `sts-700` and its two, HTTP-STS-PRESENT also).

## The Set-Cookie cases of check-http-observed

The collector writes one `facts.cookies` entry for each Set-Cookie field line: its `capture_status` `observed`
where it parsed the line in a complete head, else `not_observed`; and `cookie_coverage` `complete` only where the
head is complete, every field's name was read and every Set-Cookie line was parsed. It never keeps a Set-Cookie
line's value, so every such line stands withheld: `HEADER-SENSITIVE` (read, its value withheld) where it was
parsed, and another reason (not read) where it was not.

Each case is the `holds` case's bundle with the Set-Cookie facts below and no framing list (its three framing
lines read not observed); each stands beside a near case named with `-near`, one header line or one fact away.
The word is that of HTTP-NO-SET-COOKIE.

| case | Set-Cookie facts | word |
|---|---|---|
| `cookie-none` | no Set-Cookie line, `cookie_coverage` complete | holds |
| `cookie-none-near` | one Set-Cookie line, parsed, withheld as read | deviates |
| `cookie-one` | one Set-Cookie line, parsed, withheld as read | deviates |
| `cookie-one-near` | the line gone | holds |
| `cookie-coverage-unknown` | no Set-Cookie line, `cookie_coverage` unknown | not_observed |
| `cookie-coverage-unknown-near` | `cookie_coverage` complete | holds |
| `cookie-withheld` | one Set-Cookie line folded: its entry not observed, its two lines withheld unread, the coverage unknown | not_observed |
| `cookie-withheld-near` | the line not folded: parsed, withheld as read, the coverage complete | deviates |
| `cookie-405` | status 405, no Set-Cookie line | not_observed |
| `cookie-405-near` | status 200 | holds |
| `cookie-status-700` | status 700, no Set-Cookie line, `cookie_coverage` complete and every other word clean | not_observed |
| `cookie-status-700-near` | status 599 | holds |
| `cookie-status-600` | as `cookie-status-700`, status 600 | not_observed |
| `cookie-status-99` | as `cookie-status-700`, status 99 | not_observed |

## The Strict-Transport-Security grammar and multiplicity cases of check-http-observed

The collector writes one `facts.hsts` entry for each Strict-Transport-Security field line. Where it parsed the line,
the entry's `syntax` is its reading of the value split at the semicolons that stand outside a quoted string:
`valid`; or `invalid` on any of six causes: a quote left open, a directive that is neither a bare name nor a name
with a value (a quoted value that holds a tab, bare or after a backslash, among them), a max-age value that is not
digits, an includeSubDomains directive with a value, max-age absent or more than once, or a name twice; or `unknown`
with the status `representation` on a max-age past its bound. The tab in a quoted value is one the syntax and
section 6.1's requirements allow. The record's top-level `collector_generation` tells the collector's releases
apart: absent, it reads as 1. A record of generation 1 does not tell the tab from the other causes, so the grammar
line reads an observed `invalid` line of it as `collector_cannot_tell_cause`. A generation that a collector premise of the
profile names as one its file writes, for the collector that reads the tab as the standard does, reads such a line
as fails; any other generation, or one that is not a positive whole number, reads it as not observed. The premise
that names generation 2 has no footing record yet, so the claim of that fails reads not established: the answer is
fails and the claim is not disproven. Where it did not parse the line, the entry
is `not_observed`. It never keeps the value, so every such line stands withheld: `HEADER-SENSITIVE` (read, its
value withheld) where it was parsed, and another reason (not read) where it was not.

Each case is one https endpoint of status 200 with a complete head and the nosniff line of the `holds` case, with
the Strict-Transport-Security facts below; each stands beside a near case named with `-near`, one header line or
one fact away. The two words are those of HTTP-STS-GRAMMAR and HTTP-STS-MULTIPLICITY.

| case | Strict-Transport-Security facts | grammar | multiplicity |
|---|---|---|---|
| `sts-one-valid` | one line, parsed, `valid` | holds | holds |
| `sts-one-valid-near` | a second such line | holds | fails |
| `sts-two-valid` | two lines, each parsed and `valid` | holds | fails |
| `sts-two-valid-near` | the second line's max-age past its bound (`representation`, `unknown`) | representation | representation |
| `sts-one-invalid` | one line, parsed, `invalid`, in a record with no `collector_generation` (generation 1) | collector_cannot_tell_cause | holds |
| `sts-one-invalid-near` | the line `valid` | holds | holds |
| `sts-one-unknown` | one line, its max-age past its bound (`representation`, `unknown`) | representation | representation |
| `sts-one-unknown-near` | the line `observed` with the syntax `unknown` (an entry the collector does not write) | not_observed | holds |
| `sts-http` | the endpoint's scheme http, one `valid` line | vacuous | vacuous |
| `sts-http-near` | the scheme https | holds | holds |
| `sts-no-line` | no Strict-Transport-Security line | vacuous | vacuous |
| `sts-no-line-near` | the head's header coverage unknown | not_observed | not_observed |
| `sts-withheld` | one line folded: its entry not observed, its two lines withheld unread | not_observed | not_observed |
| `sts-withheld-near` | the line not folded: parsed, `valid`, withheld as read | holds | holds |
| `sts-404` | status 404, one `valid` line | not_observed | not_observed |
| `sts-404-near` | status 200 | holds | holds |
| `sts-700` | status 700, outside 100 to 599, one `valid` line: the status reads unread | not_observed | not_observed |
| `sts-700-near` | status 599, the last in the range | not_observed | not_observed |
| `sts-600` | as `sts-700`, status 600, the first past the range | not_observed | not_observed |
| `sts-99` | as `sts-700`, status 99, the last below the range | not_observed | not_observed |
| `sts-directive-twice` | one line `max-age=3600; max-age=3600`, which the collector reads `invalid`: a directive twice | collector_cannot_tell_cause | holds |
| `sts-directive-twice-near` | the line `max-age=3600`, `valid` | holds | holds |
| `sts-no-max-age` | one line `includeSubDomains`, which the collector reads `invalid`: no max-age | collector_cannot_tell_cause | holds |
| `sts-no-max-age-near` | the line `max-age=3600; includeSubDomains`, `valid` | holds | holds |
| `sts-subdomains-value` | one line `max-age=3600; includeSubDomains=1`, which the collector reads `invalid`: includeSubDomains with a value | collector_cannot_tell_cause | holds |
| `sts-subdomains-value-near` | the line `max-age=3600; includeSubDomains`, `valid` | holds | holds |
| `sts-quoted-semicolon` | one line `max-age=31536000; ext="a;b"`, which the collector reads `valid`: the quoted semicolon is data | holds | holds |
| `sts-quoted-semicolon-near` | the quote left open, which the collector reads `invalid` | collector_cannot_tell_cause | holds |
| `sts-generation-1` | the line of `sts-one-invalid` in a record whose `collector_generation` is 1 | collector_cannot_tell_cause | holds |
| `sts-generation-1-near` | the line `valid` | holds | holds |
| `sts-generation-2` | the same, `collector_generation` 2, which a collector premise of the profile names | fails | holds |
| `sts-generation-2-near` | the line `valid` | holds | holds |
| `sts-generation-3` | the same, `collector_generation` 3, which no collector premise names | not_observed | holds |
| `sts-generation-3-near` | the line `valid` | holds | holds |
| `sts-generation-0` | the same, `collector_generation` 0, not a positive whole number | not_observed | holds |
| `sts-generation-0-near` | the line `valid` | holds | holds |
| `sts-generation-negative` | the same, `collector_generation` -1 | not_observed | holds |
| `sts-generation-negative-near` | the line `valid` | holds | holds |
| `sts-generation-text` | the same, `collector_generation` the text "2" | not_observed | holds |
| `sts-generation-text-near` | the line `valid` | holds | holds |
| `sts-generation-fraction` | the same, `collector_generation` 2.5 | not_observed | holds |
| `sts-generation-fraction-near` | the line `valid` | holds | holds |
| `sts-generation-twice` | the same, `collector_generation` written twice: the folder's reader reads no object with a name twice, so the file is not read | no answer (not established) | no answer (not established) |
| `sts-generation-twice-near` | the line `valid` | no answer (not established) | no answer (not established) |

The two near cases of the max-age past its bound read `representation` on both lines: the served reader reads a
`representation` entry so before it counts the lines, and so does this core.

## The --say-pinned folder, check-says-pinned

`check-says-pinned` holds the cases of the check word's `--say-pinned`, on the http-observed line: the one line
on standard error that names the pinned folder the word loaded and the sums of what it took. Its case folders hold
the files of check-http-observed's rows of the table above, under those names, and are run as that folder's are,
with five differences:

1. The case runs with its work folder `W` as the current folder. `PIN` is copied to `W/pin` and the word is given
   `--pinned pin`, the argument as typed; `OUT` is `W/out`.
2. A line of `FLAGS.txt` that is `--say-pinned` is that flag alone, taken where it stands; the other lines are
   pairs, as above, and a value may also be `@pinned:NAME`, the path of the file NAME in the copy `W/pin`.
3. `PINNED.txt` holds one line: `absent` (no copy is made, so `pin` names nothing); `manifest malformed` (the
   copy's `MANIFEST.json` is the two bytes `{}`); `differs NAME` (one line feed is added to the end of the copy's
   file NAME); or `name HEX` (the copy is made at the name whose bytes are HEX, and that name is the --pinned
   argument).
4. `EXPECTED.txt` holds, beside `stop` and `beside`, these lines: `CASE exit RC`, the exit code; `CASE errlines N`,
   the count of lines on standard error; `CASE err N TEXT`, line N of standard error exactly, where in TEXT
   `@sha256:MANIFEST` is the sum of the copy's `MANIFEST.json` and `@sha256:FOOTINGS` that of the file handed
   with `--footings`;
   `CASE as-without`, the case run again without `--say-pinned` writes the same exit, standard output and files
   in `OUT`, and on standard error the lines of this run after its first; `CASE base-equal`, the same command run
   by the word built at the base writes the same exit, standard output, standard error and files in `OUT`.
5. A run that ends other than 0 fails the case where any file is left in `OUT`.

The line has four forms. The fields before `folder` are the word's own and of fixed form, and are read from the
front; everything after `folder as typed: ` to the line's end is the --pinned argument as typed:

    check: pinned: manifest sha256 <64 hex>; footings: the manifest's own; folder as typed: <the --pinned argument>
    check: pinned: manifest sha256 <64 hex>; footings: the manifest's own; folder: beside the program, no --pinned given
    check: pinned: manifest sha256 <64 hex>; footings: given by --footings, sha256 <64 hex>; folder as typed: <the --pinned argument>
    check: pinned: manifest sha256 <64 hex>; footings: given by --footings, sha256 <64 hex>; folder: beside the program, no --pinned given

The manifest's sum is of the manifest's bytes as the word read them to load the folder; the footings' sum is of
the bytes of `--footings P` as taken. The argument is written by the one-line rule: byte by byte, a byte from
0x20 to 0x7E other than the backslash stands as itself, the backslash is written `\\`, and every other byte (a
line break, and each byte of an argument that is not UTF-8, among them) is written `\xHH`, two lower-case hex
digits. So the line is one line whatever is typed.

The cases: `with-pinned` the line, then the run as without the flag; `with-footings` the line naming the
footings' sum; `with-footings-made` the same over a footings file of its own, `FOOTINGS.json`, made of the
print's form and handed by `--footings @path:FOOTINGS.json`, whose bytes differ from the pinned folder's footings,
its line holding that file's sum written out in full, so that a line carrying the pinned folder's footings' sum
fails it (the run then ends on the claims word's refusal; only the line is held); `refused-pinned-absent`,
`refused-manifest-malformed` and `refused-pinned-file-differs` a refusal
of the folder, written alone with no line; `flag-twice` the usage stop for a flag given twice, with no line;
`beside-unknown-flag` and `beside-other-line` the flag beside another usage fault, the usage stop alone;
`later-refusal` the folder accepted and the facts file then refused (check-http-observed's `nested` bundle), the
line first and then the refusal, each once; `typed-line-break` and `typed-high-byte` a --pinned argument holding
a line feed and a backslash, and one holding a byte outside printable ASCII, the line one line; `without-flag`
case one's inputs without the flag, byte-equal to the base's run. The two forms of a folder beside the program
are held by the word's own tests: a case cannot place a folder beside the built program.

## The answer item's term case of check-python-django

The claims table of `python/django` keys an item to rows of its answer rule `dj_guard1_obligation`, each key the
rule and a rank (the table's `answer_items`). The check word holds every key to the rules it is served with before
any claim is made: the key's rank names exactly one row of the rule, and that row is the one row writing the key's
word. A move of a keyed row's rank that leaves its key stays a refusal, never a claim carrying an item of a row the
key does not name.

The case `rank-moved-under-key` is the inputs of the Django case `g-launcher-named` (kernel/cases/django-guard; its
IDENT-1 claim reads `settings_not_declared`, the word of the row at rank 3), its snapshot made by
tools/py_ast_snapshot.py from that case's files, with `PINNED.txt` `rank dj_guard1_obligation 3 26`: the row of
rank 3 given rank 26, its key left at rank 3. The rank is read by no step of the decision, so the rules are admitted
and the answer read as before; the word then stops, exit 2, `claims: refused: answer_item_row_not_held:
dj_guard1_obligation 3`, and writes nothing.
