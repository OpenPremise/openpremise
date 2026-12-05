# holds_premise: the rows of the static judge that a holds rests on a premise

Each row hands `ci/tools/holds_premise.py` a planted profile folder (a claims table and its rules, with a planted
ledger), and for some rows a base folder or an answer document made by hand, and pins its exit, its refusals (rule
and path), its listing and, where it names them, its setup lines.

The planted rows show the tool's side alone. No planted folder here is one the kernel loads, and no row starts the
kernel: the tool reads the tree's files as data. The kernel's own words of a round, held to each line's derived set,
are a later step's, not these rows'.

What the rows hold, each red with its twin green where a twin makes sense:
- the three refusals and the passes beside them: `holds-no-premise`, `theorem-no-premise` (a theorem of the kernel's
  form, passes) and `theorem-off-form` (a theorem of no form names none), `disproven-no-premise`, `rests-off-form`,
  `rests-in-form`, `rests-counts`, `rests-gains-holds`, `rests-beside-disproven` (a derived disproven beside a text
  whose counts are otherwise the derived ones), `rests-other-id` and `rests-other-word` (the sentence's id and its
  list of other words, each held), `rests-verb-off` (a text the form does not write again: off form);
- the chain: `fold-part-holds` and `fold-no-part-holds`; every emitter of the answer kind enters unless its stamp
  names another id by literal: `other-emitter-relation-key` (two emitters keyed on a relation operand, the second
  writing a word read holds: refused), `other-emitter-stamps-this` (refused), `other-emitter-stamps-another`
  (passes), `other-emitter-other-operation` (a setup error);
- the reading, never the name: `vacuous-reads-holds` (a table that reads vacuous as holds, no premise: refused) and
  `vacuous-reads-holds-premised` (passes);
- the pruning: `prune-no-writer` (no rule writes the kind: no test set aside, refused), `prune-writer-not-word`
  (passes), `prune-member` (passes) and `prune-member-meets` (refused);
- the setup errors, one a check of the form the tool reads: `setup-operation`, `setup-test`, `chain-reads-itself`
  and each `form-*` row, with `form-clean` the fixture they break;
- the listing: `listing-*` (`listing-premise-changed`: a premise list changed beside moved rows, not listed) and the
  two faults that happened, `fault-*`;
- answer documents by hand: `kernel-word-in-set`, `kernel-word-outside`, `kernel-word-other-line` (a fact of another
  line or kind: not read), and each `answers-*` row, a document not of its form (one setup line naming it, exit 2).
- the class assumed (`assumed-*`): `assumed-none` (no item: the count line reads 0) and `assumed-two` (the plant
  two: two items, each with its carried, raising and overturning kernel rows in a planted ci/spec/kernel_plant, and
  each row's claims document in a file beside that rows file), the twin every other `assumed-*` row breaks once: the
  form of an item (`assumed-with-*`, `assumed-class-*`, `assumed-no-*`, `assumed-id-*`, `assumed-raised-*`,
  `assumed-over-*` of the form, `assumed-not-seen-*`, `assumed-carried-by-*`), the naming by `condition_words`, never a
  premise (`assumed-premise-*`, `assumed-disproven-premise-alone`), the rows file (`assumed-rows-*`, and
  `assumed-unopened`: a tree with no item opens none), a named row standing and its document file, the carried, raising
  and overturning rows, what is not seen (`assumed-seen-*`), the count line on every road (`assumed-count-*`) and the
  base's listing line (`assumed-base-listing`). No planted kernel row is run.
- the plant two stands once as a base tree, BASES/plant-two/, and each `assumed-*` row that lays every file of it
  names that base and holds in its overlay only the files it changes or adds; a row's pin is taken over the laid
  tree, so it is the pin it had with the whole plant in its overlay. Six rows lack a file of the plant and keep their
  overlays whole, since a base cannot take a file away: `assumed-none`, `assumed-unopened`, `assumed-rows-link`,
  `assumed-raise-no-file`, `assumed-over-no-file` and `assumed-claims-link`. Every `assumed-*` row breaks the plant
  once but eight that expect exit 0: the two twins (`assumed-none`, `assumed-two`), a tree with no item that opens no
  rows file (`assumed-unopened`), three overturns that stand (`assumed-over-gap` and `assumed-over-answer-word`, a
  reason of the answer's own; `assumed-over-local`, one line overturned alone) and the two rows against a base
  (`assumed-base-listing`, `assumed-base-not-judged`); and of the rows of the mend, `assumed-flag-at-value-place` (a
  flag's word at a value's place is no flag) and `assumed-word-shown-each` (the twin of `assumed-word-not-shown`).
- the mend's rows: a word in two entries (`assumed-word-twice-*`); a named row's fixture path in another form
  (`assumed-path-off-form-*`); the fixture compare held within one group (`assumed-plus-line-other-group`) and of a
  member beside the overlay (`assumed-plus-line-member`); the raising row that is the carried row
  (`assumed-raise-is-carried`); a claims file through a link, with a key twice, empty and its pin, whose claim's
  obligation is no text (`assumed-claims-*`), or with two claims of one obligation
  (`assumed-over-two-claims-one-obligation`); a rows file's row with a key twice (`assumed-rows-key-twice`); a reason
  no list names (`assumed-over-later-reason`); an empty exception (`assumed-over-exception-empty`); a row id holding
  a line feed, printed as one line (`assumed-carried-row-line-feed`); an item shown once for each of its words
  (`assumed-word-not-shown`, `assumed-word-shown-each`); the report's `assumed.listed` and `assumed.not_read`
  (`assumed-report-*`).
- checks of the class assumed with no row, and why: the two size bounds (a claims file over `8388608` bytes, a rows
  file over `67108864`: a row would carry 8 MiB and 64 MiB of overlay); a not established with no reason text, and an
  expected exit that is `false`: neither is a thing the kernel or a rows writer makes; a rows file or a claims file
  that cannot be read: a git tree carries no mode, so no fixture can plant one.
