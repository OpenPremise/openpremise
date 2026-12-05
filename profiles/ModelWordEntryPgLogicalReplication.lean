import profiles.ModelWordEntry
import profiles.PgDeclaredLogicalReplicationRules
import profiles.PgDeclaredSu1Word

/-! One entry for the table of profiles/ModelWordTable.lean: declared PostgreSQL, the group
kernel/profiles/pg-declared/logical-replication, whose printed rule set is
profiles/PgDeclaredLogicalReplicationRules.lean (six rows); its ids (`LR-1`, `LR-1-SCOPE`, `LR-2`, `LR-2-APPLY`,
`LR-3`, `LR-4`) as computed from its own rows (`pgLogicalReplicationEntry_ids`), and the lines the table proves of
every entry (`pgLogicalReplicationEntry_lines`). The answer kind of `LR-2-APPLY` and of `LR-3` is held by the rows
`profile-entry/pg-declared/answer-kind/LR-2-APPLY` and `profile-entry/pg-declared/answer-kind/LR-3`; `LR-1`,
`LR-1-SCOPE`, `LR-2` and `LR-4` have no built claims line: their answer kind has no row, and the change that builds
an id's line adds its row. The group's rows read no kind another group's rows emit, so its run
and its own rows are one list, the term's rows in the order the scheduler's model runs them, which is the rule file's
order (profiles/PgDeclaredLogicalReplicationLoad.lean, `scheduled`; the entry's line of it is in
profiles/ModelWordEntryPgLogicalReplicationScheduled.lean). The table lists this entry under `pg-declared`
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

/-- The entry of the group logical-replication: its printed rows as both run and own rows, at the first entry's gap
kinds and cap, answering with `pda.obligation`. -/
def pgLogicalReplicationEntry : Entry where
  run := PgDeclaredLogicalReplicationRules.rules
  own := PgDeclaredLogicalReplicationRules.rules
  members := PgDeclaredLogicalReplicationRules.members
  lookups := PgDeclaredLogicalReplicationRules.lookups
  decls := PgDeclaredLogicalReplicationRules.makerKinds ++ PgDeclaredLogicalReplicationRules.answerKinds
  gaps := PgDeclaredSu1.gapKinds
  cap := PgDeclaredSu1.lookupCap
  answer := pgDeclaredAnswerKind
  decided := pgDeclaredHoldsWords ++ pgDeclaredDisprovenWords

/-- The ids computed from the entry's own rows are `LR-1`, `LR-1-SCOPE`, `LR-2`, `LR-2-APPLY`, `LR-3`, `LR-4`, in the
run's order. -/
theorem pgLogicalReplicationEntry_ids :
    idsOf pgLogicalReplicationEntry =
      ["LR-1", "LR-1-SCOPE", "LR-2", "LR-2-APPLY", "LR-3", "LR-4"] := by
  decide

/-- The rows of the entry's run that bear the rule id of a row of its own are its own rows, row for row. -/
theorem pgLogicalReplicationEntry_own :
    pgLogicalReplicationEntry.run.filter (inOwn pgLogicalReplicationEntry) = pgLogicalReplicationEntry.own := by
  rfl

/-- The entry passes the check, its own rows are its run's, no answer names `word` or `missing`, and no lookup is on an
answer; and every id a row of its own stamps is stamped by a row of its own that emits its answer kind.
Its decided words hold no repeat and not `neither`. -/
theorem pgLogicalReplicationEntry_lines : EntryLines pgLogicalReplicationEntry where
  ok := by decide
  own := pgLogicalReplicationEntry_own
  answer_names := by
    show ∀ r ∈ pgLogicalReplicationEntry.run,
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

/-- `pgLogicalReplicationEntry` CARRIES NO COPY: its lookups hold no copy in the one form the model carries, so the
table's word for its ids is the word over the run with no copy filled (`modelWord_of_entry_no_copies`); if this were
false, the corollaries at no copies would not speak of its ids. -/
theorem pgLogicalReplicationEntry_copies : pgLogicalReplicationEntry.copies = [] := by decide

end Assure.ModelWord
