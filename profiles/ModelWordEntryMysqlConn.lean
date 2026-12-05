import profiles.ModelWordEntry
import profiles.MysqlDeclaredConnRules
import profiles.PgDeclaredSu1Word

/-! One entry of the table of profiles/ModelWordTable.lean, in a file of its own: declared MySQL's connection group
(kernel/profiles/mysql-declared/conn), the requirements CONN-2, CONN-4 and CONN-10, at the answer kind
`mya.obligation`, which the rows `profile-entry/mysql-declared/answer-kind/CONN-2`,
`profile-entry/mysql-declared/answer-kind/CONN-4` and `profile-entry/mysql-declared/answer-kind/CONN-10` of the
vocabulary-agreement gate (ci/spec/vocab/ROWS.json) hold. It holds the entry (`mysqlConnEntry`), the line that shows
its ids (`mysqlConnEntry_ids`), the line that its own rows are the rows of its run (`mysqlConnEntry_own`) and its
lines (`mysqlConnEntry_lines`, the `EntryLines` of profiles/ModelWordEntry.lean). Its run is its own group's rows
alone: no row of the printed term reads a kind that another group's rows emit, so its run and its own printed term
are one list, the forty-two rows in the rule file's order, which is the order the scheduler's model runs them in
(profiles/MysqlDeclaredConnLoad.lean, `scheduled`; the entry's line of it stands in
profiles/ModelWordEntryMysqlConnScheduled.lean).

THE GAP KINDS AND THE CAP are the tree's own gap kind and the evaluator's one cap, written by hand in
profiles/PgDeclaredSu1Word.lean (`gapKinds`, `lookupCap`); the entry takes those two names. The cap is held to the
evaluator by the row `pg-declared/lookup-cap` of the vocabulary-agreement gate; the gap kinds are a copy that no gate
holds to the vocabulary yet.

WHAT AN ENTRY SAYS: only that the program's word for these ids is the model's word on the facts.

NOT ESTABLISHED HERE: that an evaluator's run is the model's; that the term is what the evaluator's load decodes
from the group's four files; that this entry's `run` is the scheduler model's schedule (that is the line of
profiles/ModelWordEntryMysqlConnScheduled.lean); and anything of what a word means.

THE TABLE lists this entry under `mysql-declared` (`mysqlDeclaredWord`, profiles/ModelWordProfiles.lean), in
`entries` of profiles/ModelWordTable.lean. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- The entry of declared MySQL's connection group: the printed term as both its run and its own rows, with the
term's member lookups and kinds, the tree's gap kinds and cap, at the answer kind `mya.obligation`. -/
def mysqlConnEntry : Entry where
  run := MysqlDeclaredConnRules.rules
  own := MysqlDeclaredConnRules.rules
  members := MysqlDeclaredConnRules.members
  lookups := MysqlDeclaredConnRules.lookups
  decls := MysqlDeclaredConnRules.makerKinds ++ MysqlDeclaredConnRules.answerKinds
  gaps := PgDeclaredSu1.gapKinds
  cap := PgDeclaredSu1.lookupCap
  answer := mysqlDeclaredAnswerKind
  decided := mysqlDeclaredHoldsWords ++ mysqlDeclaredDisprovenWords

/-- The ids computed from the entry's own rules are `CONN-2`, `CONN-4` and `CONN-10`, in the run's order. -/
theorem mysqlConnEntry_ids : idsOf mysqlConnEntry = ["CONN-2", "CONN-4", "CONN-10"] := by decide

/-- The rows of the entry's run that bear the rule id of a row of its `own` are the list `own`, row for row. -/
theorem mysqlConnEntry_own : mysqlConnEntry.run.filter (inOwn mysqlConnEntry) = mysqlConnEntry.own := by
  rfl

/-- The entry's lines hold: it passes the check, its own rows are its run's, no row names `word` or `missing`, and no
member lookup is on an answer; and every id a row of its own stamps is stamped by a row of its own that emits its answer
kind.
Its decided words hold no repeat and not `neither`. -/
theorem mysqlConnEntry_lines : EntryLines mysqlConnEntry where
  ok := by decide
  own := mysqlConnEntry_own
  answer_names := by
    show ∀ r ∈ mysqlConnEntry.run,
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

/-- `mysqlConnEntry` CARRIES NO COPY: its lookups hold no copy in the one form the model carries, so the
table's word for its ids is the word over the run with no copy filled (`modelWord_of_entry_no_copies`); if this were
false, the corollaries at no copies would not speak of its ids. -/
theorem mysqlConnEntry_copies : mysqlConnEntry.copies = [] := by decide

end Assure.ModelWord
