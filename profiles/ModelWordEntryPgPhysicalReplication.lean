import profiles.ModelWordEntry
import profiles.PgDeclaredPhysicalReplicationRules
import profiles.PgDeclaredSu1Word

/-! One entry for the table of profiles/ModelWordTable.lean: declared PostgreSQL, the group
kernel/profiles/pg-declared/physical-replication, whose printed rule set is
profiles/PgDeclaredPhysicalReplicationRules.lean (four rows); its ids (`REP-1`, `REP-2`, `REP-3-CONFIG`, `REP-3`) as
computed from its own rows (`pgPhysicalReplicationEntry_ids`), and the lines the table proves of every entry
(`pgPhysicalReplicationEntry_lines`). The answer kind of `REP-1` and of `REP-3` is held by the rows
`profile-entry/pg-declared/answer-kind/REP-1` and `profile-entry/pg-declared/answer-kind/REP-3`; `REP-2` and
`REP-3-CONFIG` have no built claims line: their answer kind has no row, and the change that builds an id's line adds
its row. The group's rows read no kind another group's rows emit, so its run and its own
rows are one list, the term's rows in the order the scheduler's model runs them, which is the rule file's order
(profiles/PgDeclaredPhysicalReplicationLoad.lean, `scheduled`; the entry's line of it is in
profiles/ModelWordEntryPgPhysicalReplicationScheduled.lean). The table lists this entry under `pg-declared`
(`pgDeclaredWord`, profiles/ModelWordProfiles.lean), in `entries` of profiles/ModelWordTable.lean.

AN ENTRY SAYS ONLY that the word program's word for these ids is the model's word on a run's facts.

THE GAP KINDS AND THE CAP are `PgDeclaredSu1.gapKinds` and `PgDeclaredSu1.lookupCap`
(profiles/PgDeclaredSu1Word.lean): the tree's own gap kind and the evaluator's one cap for a member lookup, written
there by hand; this entry takes a copy of them. The cap is held to the kernel by the row `pg-declared/lookup-cap`
of the vocabulary-agreement gate (ci/spec/vocab/ROWS.json); the gap kinds are a copy that no gate holds to the
kernel yet.

NOT ESTABLISHED HERE: that an evaluator's run is the model's run; that the term is what the evaluator's load decodes
from the group's four files; and anything of what a word means. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- The entry of the group physical-replication: its printed rows as both run and own rows, at the first entry's gap
kinds and cap, answering with `pda.obligation`. -/
def pgPhysicalReplicationEntry : Entry where
  run := PgDeclaredPhysicalReplicationRules.rules
  own := PgDeclaredPhysicalReplicationRules.rules
  members := PgDeclaredPhysicalReplicationRules.members
  lookups := PgDeclaredPhysicalReplicationRules.lookups
  decls := PgDeclaredPhysicalReplicationRules.makerKinds ++ PgDeclaredPhysicalReplicationRules.answerKinds
  gaps := PgDeclaredSu1.gapKinds
  cap := PgDeclaredSu1.lookupCap
  answer := pgDeclaredAnswerKind
  decided := pgDeclaredHoldsWords ++ pgDeclaredDisprovenWords

/-- The ids computed from the entry's own rows are `REP-1`, `REP-2`, `REP-3-CONFIG`, `REP-3`, in the run's order. -/
theorem pgPhysicalReplicationEntry_ids :
    idsOf pgPhysicalReplicationEntry =
      ["REP-1", "REP-2", "REP-3-CONFIG", "REP-3"] := by
  decide

/-- The rows of the entry's run that bear the rule id of a row of its own are its own rows, row for row. -/
theorem pgPhysicalReplicationEntry_own :
    pgPhysicalReplicationEntry.run.filter (inOwn pgPhysicalReplicationEntry) = pgPhysicalReplicationEntry.own := by
  rfl

/-- The entry passes the check, its own rows are its run's, no answer names `word` or `missing`, and no lookup is on an
answer; and every id a row of its own stamps is stamped by a row of its own that emits its answer kind.
Its decided words hold no repeat and not `neither`. -/
theorem pgPhysicalReplicationEntry_lines : EntryLines pgPhysicalReplicationEntry where
  ok := by decide
  own := pgPhysicalReplicationEntry_own
  answer_names := by
    show ∀ r ∈ pgPhysicalReplicationEntry.run,
      "word" ∉ answerLeadNames r.keys r.stamp r.expects ∧ "missing" ∉ answerLeadNames r.keys r.stamp r.expects
    decide
  answers_unasked := by decide
  answer_stamped := by decide
  decided_closed := by decide
  lookups :=
    { carried := by decide
      members := by decide
      declared := by decide
      names := by decide
      unasked := by decide
      reads := by decide }

/-- `pgPhysicalReplicationEntry` CARRIES NO COPY: its lookups hold no copy in the one form the model carries, so the
table's word for its ids is the word over the run with no copy filled (`modelWord_of_entry_no_copies`); if this were
false, the corollaries at no copies would not speak of its ids. -/
theorem pgPhysicalReplicationEntry_copies : pgPhysicalReplicationEntry.copies = [] := by decide

end Assure.ModelWord
